const express = require('express');
const router = express.Router();
const db = require('../config/database');

// ==========================================
// GET /api/bookings - Get all bookings
// ==========================================
router.get('/', async (req, res) => {
    try {
        const [bookings] = await db.query(
            `SELECT b.*, 
              f.origin, f.destination, f.departure_date, f.departure_time, f.price as flight_price,
              u.name as user_name, u.email as user_email
       FROM bookings b
       LEFT JOIN flights f ON b.flight_id = f.id
       LEFT JOIN users u ON b.user_id = u.id
       ORDER BY b.created_at DESC`
        );

        res.json({
            success: true,
            message: `Found ${bookings.length} bookings`,
            data: bookings
        });
    } catch (error) {
        console.error('[Bookings] Get all error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to get bookings',
            error: error.message
        });
    }
});

// ==========================================
// GET /api/bookings/user/:userId - Get bookings by user ID
// ==========================================
router.get('/user/:userId', async (req, res) => {
    try {
        const [bookings] = await db.query(
            `SELECT b.*, f.origin, f.destination, f.departure_date, f.departure_time, f.price as flight_price
       FROM bookings b
       LEFT JOIN flights f ON b.flight_id = f.id
       WHERE b.user_id = ?
       ORDER BY b.created_at DESC`,
            [req.params.userId]
        );

        res.json({
            success: true,
            message: `Found ${bookings.length} bookings for user ${req.params.userId}`,
            data: bookings
        });
    } catch (error) {
        console.error('[Bookings] Get by user error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to get bookings',
            error: error.message
        });
    }
});

// ==========================================
// GET /api/bookings/:id - Get booking by ID
// ==========================================
router.get('/:id', async (req, res) => {
    try {
        const [bookings] = await db.query(
            `SELECT b.*, 
              f.origin, f.destination, f.departure_date, f.departure_time, f.price as flight_price,
              u.name as user_name, u.email as user_email, u.phone as user_phone
       FROM bookings b
       LEFT JOIN flights f ON b.flight_id = f.id
       LEFT JOIN users u ON b.user_id = u.id
       WHERE b.id = ?`,
            [req.params.id]
        );

        if (bookings.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Booking not found'
            });
        }

        // Get passengers for this booking
        const [passengers] = await db.query(
            'SELECT * FROM passenger_data WHERE booking_id = ?',
            [req.params.id]
        );

        // Get payment for this booking
        const [payments] = await db.query(
            'SELECT * FROM payments WHERE booking_id = ?',
            [req.params.id]
        );

        res.json({
            success: true,
            data: {
                ...bookings[0],
                passengers,
                payment: payments.length > 0 ? payments[0] : null
            }
        });
    } catch (error) {
        console.error('[Bookings] Get by ID error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to get booking',
            error: error.message
        });
    }
});

// ==========================================
// POST /api/bookings - Create new booking
// ==========================================
router.post('/', async (req, res) => {
    try {
        const { user_id, flight_id, passengers } = req.body;

        if (!user_id || !flight_id || !passengers) {
            return res.status(400).json({
                success: false,
                message: 'user_id, flight_id, and passengers are required'
            });
        }

        // Verify flight exists
        const [flights] = await db.query('SELECT * FROM flights WHERE id = ?', [flight_id]);
        if (flights.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Flight not found'
            });
        }

        const [result] = await db.query(
            'INSERT INTO bookings (user_id, flight_id, passengers, booking_status) VALUES (?, ?, ?, ?)',
            [user_id, flight_id, passengers, 'Pending']
        );

        console.log(`[Bookings] New booking created: ID ${result.insertId} (User: ${user_id}, Flight: ${flight_id})`);

        res.status(201).json({
            success: true,
            message: 'Booking created successfully',
            data: {
                id: result.insertId,
                user_id,
                flight_id,
                passengers,
                booking_status: 'Pending',
                flight: flights[0]
            }
        });
    } catch (error) {
        console.error('[Bookings] Create error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to create booking',
            error: error.message
        });
    }
});

// ==========================================
// PUT /api/bookings/:id - Update booking
// ==========================================
router.put('/:id', async (req, res) => {
    try {
        const { flight_id, passengers, booking_status } = req.body;
        const bookingId = req.params.id;

        let updates = [];
        let values = [];

        if (flight_id) {
            updates.push('flight_id = ?');
            values.push(flight_id);
        }
        if (passengers) {
            updates.push('passengers = ?');
            values.push(passengers);
        }
        if (booking_status) {
            const validStatuses = ['Pending', 'Confirmed', 'Cancelled'];
            if (!validStatuses.includes(booking_status)) {
                return res.status(400).json({
                    success: false,
                    message: 'Invalid status. Must be: Pending, Confirmed, or Cancelled'
                });
            }
            updates.push('booking_status = ?');
            values.push(booking_status);
        }

        if (updates.length === 0) {
            return res.status(400).json({
                success: false,
                message: 'No fields to update'
            });
        }

        values.push(bookingId);
        const [result] = await db.query(
            `UPDATE bookings SET ${updates.join(', ')} WHERE id = ?`,
            values
        );

        if (result.affectedRows === 0) {
            return res.status(404).json({
                success: false,
                message: 'Booking not found'
            });
        }

        console.log(`[Bookings] Booking updated: ID ${bookingId}`);

        res.json({
            success: true,
            message: 'Booking updated successfully'
        });
    } catch (error) {
        console.error('[Bookings] Update error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to update booking',
            error: error.message
        });
    }
});

// ==========================================
// PUT /api/bookings/:id/status - Update booking status
// ==========================================
router.put('/:id/status', async (req, res) => {
    try {
        const { booking_status } = req.body;
        const validStatuses = ['Pending', 'Confirmed', 'Cancelled'];

        if (!validStatuses.includes(booking_status)) {
            return res.status(400).json({
                success: false,
                message: 'Invalid status. Must be: Pending, Confirmed, or Cancelled'
            });
        }

        const [result] = await db.query(
            'UPDATE bookings SET booking_status = ? WHERE id = ?',
            [booking_status, req.params.id]
        );

        if (result.affectedRows === 0) {
            return res.status(404).json({
                success: false,
                message: 'Booking not found'
            });
        }

        console.log(`[Bookings] Status updated: ID ${req.params.id} → ${booking_status}`);

        res.json({
            success: true,
            message: 'Booking status updated successfully'
        });
    } catch (error) {
        console.error('[Bookings] Update status error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to update booking status',
            error: error.message
        });
    }
});

// ==========================================
// DELETE /api/bookings/:id - Delete booking
// ==========================================
router.delete('/:id', async (req, res) => {
    try {
        const bookingId = req.params.id;

        // Delete related passengers and payments first (cascade should handle this, but explicit is safer)
        await db.query('DELETE FROM passenger_data WHERE booking_id = ?', [bookingId]);
        await db.query('DELETE FROM payments WHERE booking_id = ?', [bookingId]);

        const [result] = await db.query('DELETE FROM bookings WHERE id = ?', [bookingId]);

        if (result.affectedRows === 0) {
            return res.status(404).json({
                success: false,
                message: 'Booking not found'
            });
        }

        console.log(`[Bookings] Booking deleted: ID ${bookingId}`);

        res.json({
            success: true,
            message: 'Booking deleted successfully'
        });
    } catch (error) {
        console.error('[Bookings] Delete error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to delete booking',
            error: error.message
        });
    }
});

module.exports = router;
