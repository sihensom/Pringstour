const express = require('express');
const router = express.Router();
const db = require('../config/database');

// ==========================================
// GET /api/passengers - Get all passengers
// ==========================================
router.get('/', async (req, res) => {
    try {
        const [passengers] = await db.query(
            `SELECT p.*, b.flight_id, f.origin, f.destination
       FROM passenger_data p
       LEFT JOIN bookings b ON p.booking_id = b.id
       LEFT JOIN flights f ON b.flight_id = f.id
       ORDER BY p.created_at DESC`
        );

        res.json({
            success: true,
            message: `Found ${passengers.length} passengers`,
            data: passengers
        });
    } catch (error) {
        console.error('[Passengers] Get all error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to get passengers',
            error: error.message
        });
    }
});

// ==========================================
// GET /api/passengers/booking/:bookingId - Get passengers by booking ID
// ==========================================
router.get('/booking/:bookingId', async (req, res) => {
    try {
        const [passengers] = await db.query(
            'SELECT * FROM passenger_data WHERE booking_id = ? ORDER BY id',
            [req.params.bookingId]
        );

        res.json({
            success: true,
            message: `Found ${passengers.length} passengers for booking ${req.params.bookingId}`,
            data: passengers
        });
    } catch (error) {
        console.error('[Passengers] Get by booking error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to get passengers',
            error: error.message
        });
    }
});

// ==========================================
// GET /api/passengers/:id - Get passenger by ID
// ==========================================
router.get('/:id', async (req, res) => {
    try {
        const [passengers] = await db.query(
            'SELECT * FROM passenger_data WHERE id = ?',
            [req.params.id]
        );

        if (passengers.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Passenger not found'
            });
        }

        res.json({
            success: true,
            data: passengers[0]
        });
    } catch (error) {
        console.error('[Passengers] Get by ID error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to get passenger',
            error: error.message
        });
    }
});

// ==========================================
// POST /api/passengers - Create new passenger
// ==========================================
router.post('/', async (req, res) => {
    try {
        const { booking_id, full_name, location, seat_number } = req.body;

        if (!booking_id || !full_name) {
            return res.status(400).json({
                success: false,
                message: 'booking_id and full_name are required'
            });
        }

        // Verify booking exists
        const [bookings] = await db.query('SELECT id FROM bookings WHERE id = ?', [booking_id]);
        if (bookings.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Booking not found'
            });
        }

        const [result] = await db.query(
            'INSERT INTO passenger_data (booking_id, full_name, location, seat_number) VALUES (?, ?, ?, ?)',
            [booking_id, full_name, location || null, seat_number || null]
        );

        console.log(`[Passengers] New passenger added: ${full_name} (Booking: ${booking_id})`);

        res.status(201).json({
            success: true,
            message: 'Passenger created successfully',
            data: {
                id: result.insertId,
                booking_id,
                full_name,
                location,
                seat_number
            }
        });
    } catch (error) {
        console.error('[Passengers] Create error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to create passenger',
            error: error.message
        });
    }
});

// ==========================================
// POST /api/passengers/bulk - Create multiple passengers
// ==========================================
router.post('/bulk', async (req, res) => {
    try {
        const { booking_id, passengers } = req.body;

        if (!booking_id || !passengers || !Array.isArray(passengers)) {
            return res.status(400).json({
                success: false,
                message: 'booking_id and passengers array are required'
            });
        }

        if (passengers.length === 0) {
            return res.status(400).json({
                success: false,
                message: 'Passengers array cannot be empty'
            });
        }

        // Verify booking exists
        const [bookings] = await db.query('SELECT id FROM bookings WHERE id = ?', [booking_id]);
        if (bookings.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Booking not found'
            });
        }

        const values = passengers.map(p => [
            booking_id,
            p.full_name,
            p.location || null,
            p.seat_number || null
        ]);

        const [result] = await db.query(
            'INSERT INTO passenger_data (booking_id, full_name, location, seat_number) VALUES ?',
            [values]
        );

        console.log(`[Passengers] Bulk insert: ${result.affectedRows} passengers added (Booking: ${booking_id})`);

        res.status(201).json({
            success: true,
            message: `${result.affectedRows} passengers created successfully`,
            data: {
                booking_id,
                inserted_count: result.affectedRows
            }
        });
    } catch (error) {
        console.error('[Passengers] Bulk create error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to create passengers',
            error: error.message
        });
    }
});

// ==========================================
// PUT /api/passengers/:id - Update passenger
// ==========================================
router.put('/:id', async (req, res) => {
    try {
        const { full_name, location, seat_number } = req.body;
        const passengerId = req.params.id;

        let updates = [];
        let values = [];

        if (full_name) {
            updates.push('full_name = ?');
            values.push(full_name);
        }
        if (location !== undefined) {
            updates.push('location = ?');
            values.push(location);
        }
        if (seat_number !== undefined) {
            updates.push('seat_number = ?');
            values.push(seat_number);
        }

        if (updates.length === 0) {
            return res.status(400).json({
                success: false,
                message: 'No fields to update'
            });
        }

        values.push(passengerId);
        const [result] = await db.query(
            `UPDATE passenger_data SET ${updates.join(', ')} WHERE id = ?`,
            values
        );

        if (result.affectedRows === 0) {
            return res.status(404).json({
                success: false,
                message: 'Passenger not found'
            });
        }

        console.log(`[Passengers] Passenger updated: ID ${passengerId}`);

        res.json({
            success: true,
            message: 'Passenger updated successfully'
        });
    } catch (error) {
        console.error('[Passengers] Update error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to update passenger',
            error: error.message
        });
    }
});

// ==========================================
// DELETE /api/passengers/:id - Delete passenger
// ==========================================
router.delete('/:id', async (req, res) => {
    try {
        const passengerId = req.params.id;

        const [result] = await db.query('DELETE FROM passenger_data WHERE id = ?', [passengerId]);

        if (result.affectedRows === 0) {
            return res.status(404).json({
                success: false,
                message: 'Passenger not found'
            });
        }

        console.log(`[Passengers] Passenger deleted: ID ${passengerId}`);

        res.json({
            success: true,
            message: 'Passenger deleted successfully'
        });
    } catch (error) {
        console.error('[Passengers] Delete error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to delete passenger',
            error: error.message
        });
    }
});

// ==========================================
// DELETE /api/passengers/booking/:bookingId - Delete all passengers by booking
// ==========================================
router.delete('/booking/:bookingId', async (req, res) => {
    try {
        const bookingId = req.params.bookingId;

        const [result] = await db.query('DELETE FROM passenger_data WHERE booking_id = ?', [bookingId]);

        console.log(`[Passengers] Bulk delete: ${result.affectedRows} passengers removed (Booking: ${bookingId})`);

        res.json({
            success: true,
            message: `${result.affectedRows} passengers deleted successfully`
        });
    } catch (error) {
        console.error('[Passengers] Bulk delete error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to delete passengers',
            error: error.message
        });
    }
});

module.exports = router;
