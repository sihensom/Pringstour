const express = require('express');
const router = express.Router();
const db = require('../config/database');

// ==========================================
// GET /api/flights - Get all flights with optional filters
// ==========================================
router.get('/', async (req, res) => {
    try {
        const { origin, destination, date, min_price, max_price, sort } = req.query;

        let query = 'SELECT * FROM flights WHERE 1=1';
        const params = [];

        if (origin) {
            query += ' AND origin LIKE ?';
            params.push(`%${origin}%`);
        }
        if (destination) {
            query += ' AND destination LIKE ?';
            params.push(`%${destination}%`);
        }
        if (date) {
            query += ' AND departure_date = ?';
            params.push(date);
        }
        if (min_price) {
            query += ' AND price >= ?';
            params.push(parseFloat(min_price));
        }
        if (max_price) {
            query += ' AND price <= ?';
            params.push(parseFloat(max_price));
        }

        // Sorting
        switch (sort) {
            case 'price_asc':
                query += ' ORDER BY price ASC';
                break;
            case 'price_desc':
                query += ' ORDER BY price DESC';
                break;
            case 'time_asc':
                query += ' ORDER BY departure_time ASC';
                break;
            case 'time_desc':
                query += ' ORDER BY departure_time DESC';
                break;
            default:
                query += ' ORDER BY departure_date, departure_time';
        }

        const [flights] = await db.query(query, params);

        res.json({
            success: true,
            message: `Found ${flights.length} flights`,
            filters: { origin, destination, date, min_price, max_price, sort },
            data: flights
        });
    } catch (error) {
        console.error('[Flights] Get all error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to get flights',
            error: error.message
        });
    }
});

// ==========================================
// GET /api/flights/routes - Get unique routes
// ==========================================
router.get('/routes', async (req, res) => {
    try {
        const [origins] = await db.query('SELECT DISTINCT origin FROM flights ORDER BY origin');
        const [destinations] = await db.query('SELECT DISTINCT destination FROM flights ORDER BY destination');

        res.json({
            success: true,
            data: {
                origins: origins.map(r => r.origin),
                destinations: destinations.map(r => r.destination)
            }
        });
    } catch (error) {
        console.error('[Flights] Get routes error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to get routes',
            error: error.message
        });
    }
});

// ==========================================
// GET /api/flights/:id - Get flight by ID
// ==========================================
router.get('/:id', async (req, res) => {
    try {
        const [flights] = await db.query('SELECT * FROM flights WHERE id = ?', [req.params.id]);

        if (flights.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Flight not found'
            });
        }

        res.json({
            success: true,
            data: flights[0]
        });
    } catch (error) {
        console.error('[Flights] Get by ID error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to get flight',
            error: error.message
        });
    }
});

// ==========================================
// POST /api/flights - Create new flight
// ==========================================
router.post('/', async (req, res) => {
    try {
        const { origin, destination, departure_date, departure_time, price, airline, flight_number } = req.body;

        if (!origin || !destination || !departure_date || !departure_time || !price) {
            return res.status(400).json({
                success: false,
                message: 'origin, destination, departure_date, departure_time, and price are required'
            });
        }

        const totalSeats = req.body.available_seats || 180;

        const [result] = await db.query(
            `INSERT INTO flights (origin, destination, departure_date, departure_time, price, airline, flight_number, available_seats) 
             VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
            [origin, destination, departure_date, departure_time, price, airline || null, flight_number || null, totalSeats]
        );

        console.log(`[Flights] New flight created: ID ${result.insertId} (${origin} → ${destination})`);

        res.status(201).json({
            success: true,
            message: 'Flight created successfully',
            data: {
                id: result.insertId,
                origin,
                destination,
                departure_date,
                departure_time,
                price,
                airline,
                flight_number
            }
        });
    } catch (error) {
        console.error('[Flights] Create error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to create flight',
            error: error.message
        });
    }
});

// ==========================================
// POST /api/flights/bulk - Create multiple flights
// ==========================================
router.post('/bulk', async (req, res) => {
    try {
        const { flights } = req.body;

        if (!flights || !Array.isArray(flights) || flights.length === 0) {
            return res.status(400).json({
                success: false,
                message: 'flights array is required'
            });
        }

        const values = flights.map(f => [
            f.origin,
            f.destination,
            f.departure_date,
            f.departure_time,
            f.price,
            f.airline || null,
            f.flight_number || null,
            f.available_seats || 180
        ]);

        const [result] = await db.query(
            `INSERT INTO flights (origin, destination, departure_date, departure_time, price, airline, flight_number, available_seats) VALUES ?`,
            [values]
        );

        console.log(`[Flights] Bulk insert: ${result.affectedRows} flights added`);

        res.status(201).json({
            success: true,
            message: `${result.affectedRows} flights created successfully`,
            data: {
                inserted_count: result.affectedRows,
                first_id: result.insertId
            }
        });
    } catch (error) {
        console.error('[Flights] Bulk create error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to create flights',
            error: error.message
        });
    }
});

// ==========================================
// PUT /api/flights/:id - Update flight
// ==========================================
router.put('/:id', async (req, res) => {
    try {
        const { origin, destination, departure_date, departure_time, price } = req.body;
        const flightId = req.params.id;

        let updates = [];
        let values = [];

        if (origin) {
            updates.push('origin = ?');
            values.push(origin);
        }
        if (destination) {
            updates.push('destination = ?');
            values.push(destination);
        }
        if (departure_date) {
            updates.push('departure_date = ?');
            values.push(departure_date);
        }
        if (departure_time) {
            updates.push('departure_time = ?');
            values.push(departure_time);
        }
        if (price) {
            updates.push('price = ?');
            values.push(price);
        }

        if (updates.length === 0) {
            return res.status(400).json({
                success: false,
                message: 'No fields to update'
            });
        }

        values.push(flightId);
        const [result] = await db.query(
            `UPDATE flights SET ${updates.join(', ')} WHERE id = ?`,
            values
        );

        if (result.affectedRows === 0) {
            return res.status(404).json({
                success: false,
                message: 'Flight not found'
            });
        }

        console.log(`[Flights] Flight updated: ID ${flightId}`);

        res.json({
            success: true,
            message: 'Flight updated successfully'
        });
    } catch (error) {
        console.error('[Flights] Update error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to update flight',
            error: error.message
        });
    }
});

// ==========================================
// DELETE /api/flights/:id - Delete flight
// ==========================================
router.delete('/:id', async (req, res) => {
    try {
        const flightId = req.params.id;

        // Check if flight has bookings
        const [bookings] = await db.query('SELECT COUNT(*) as count FROM bookings WHERE flight_id = ?', [flightId]);
        if (bookings[0].count > 0) {
            return res.status(409).json({
                success: false,
                message: `Cannot delete flight. It has ${bookings[0].count} booking(s).`,
                hint: 'Delete or reassign the bookings first'
            });
        }

        const [result] = await db.query('DELETE FROM flights WHERE id = ?', [flightId]);

        if (result.affectedRows === 0) {
            return res.status(404).json({
                success: false,
                message: 'Flight not found'
            });
        }

        console.log(`[Flights] Flight deleted: ID ${flightId}`);

        res.json({
            success: true,
            message: 'Flight deleted successfully'
        });
    } catch (error) {
        console.error('[Flights] Delete error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to delete flight',
            error: error.message
        });
    }
});

module.exports = router;
