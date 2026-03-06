const express = require('express');
const router = express.Router();
const db = require('../config/database');

// ==========================================
// GET ALL SEATS FOR A FLIGHT
// ==========================================
router.get('/flight/:flightId', async (req, res) => {
    try {
        const { flightId } = req.params;

        const [seats] = await db.query(
            `SELECT id, seat_number, seat_class, is_occupied, booking_id
       FROM seats 
       WHERE flight_id = ?
       ORDER BY 
         CAST(SUBSTRING(seat_number, 1, LENGTH(seat_number)-1) AS UNSIGNED),
         SUBSTRING(seat_number, -1)`,
            [flightId]
        );

        res.json({
            success: true,
            data: seats
        });
    } catch (error) {
        console.error('[Seats] Get flight seats error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to fetch seats'
        });
    }
});

// ==========================================
// BOOK SEATS
// ==========================================
router.post('/book', async (req, res) => {
    try {
        const { flightId, seatNumbers, bookingId } = req.body;

        if (!flightId || !seatNumbers || !Array.isArray(seatNumbers) || seatNumbers.length === 0) {
            return res.status(400).json({
                success: false,
                message: 'Flight ID and seat numbers are required'
            });
        }

        // Check if seats are available
        const placeholders = seatNumbers.map(() => '?').join(',');
        const [existingSeats] = await db.query(
            `SELECT seat_number, is_occupied 
       FROM seats 
       WHERE flight_id = ? AND seat_number IN (${placeholders})`,
            [flightId, ...seatNumbers]
        );

        const occupiedSeats = existingSeats.filter(s => s.is_occupied);
        if (occupiedSeats.length > 0) {
            return res.status(400).json({
                success: false,
                message: `Seats already occupied: ${occupiedSeats.map(s => s.seat_number).join(', ')}`
            });
        }

        // Book the seats
        await db.query(
            `UPDATE seats 
       SET is_occupied = TRUE, booking_id = ?
       WHERE flight_id = ? AND seat_number IN (${placeholders})`,
            [bookingId, flightId, ...seatNumbers]
        );

        // Update available seats count
        await db.query(
            `UPDATE flights 
       SET available_seats = available_seats - ?
       WHERE id = ?`,
            [seatNumbers.length, flightId]
        );

        res.json({
            success: true,
            message: 'Seats booked successfully',
            data: { bookedSeats: seatNumbers }
        });
    } catch (error) {
        console.error('[Seats] Book seats error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to book seats'
        });
    }
});

// ==========================================
// GET SEATS FOR A BOOKING
// ==========================================
router.get('/booking/:bookingId', async (req, res) => {
    try {
        const { bookingId } = req.params;

        const [seats] = await db.query(
            `SELECT id, seat_number, seat_class
       FROM seats 
       WHERE booking_id = ?
       ORDER BY seat_number`,
            [bookingId]
        );

        res.json({
            success: true,
            data: seats
        });
    } catch (error) {
        console.error('[Seats] Get booking seats error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to fetch booking seats'
        });
    }
});

// ==========================================
// RELEASE SEATS (Cancel booking)
// ==========================================
router.post('/release', async (req, res) => {
    try {
        const { bookingId } = req.body;

        if (!bookingId) {
            return res.status(400).json({
                success: false,
                message: 'Booking ID is required'
            });
        }

        // Get flight ID and seat count before releasing
        const [seats] = await db.query(
            `SELECT flight_id, COUNT(*) as seat_count
       FROM seats 
       WHERE booking_id = ?
       GROUP BY flight_id`,
            [bookingId]
        );

        if (seats.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'No seats found for this booking'
            });
        }

        const { flight_id, seat_count } = seats[0];

        // Release seats
        await db.query(
            `UPDATE seats 
       SET is_occupied = FALSE, booking_id = NULL
       WHERE booking_id = ?`,
            [bookingId]
        );

        // Update available seats count
        await db.query(
            `UPDATE flights 
       SET available_seats = available_seats + ?
       WHERE id = ?`,
            [seat_count, flight_id]
        );

        res.json({
            success: true,
            message: 'Seats released successfully'
        });
    } catch (error) {
        console.error('[Seats] Release seats error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to release seats'
        });
    }
});

module.exports = router;
