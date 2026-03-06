const express = require('express');
const router = express.Router();
const db = require('../config/database');

// ==========================================
// GET USER TRANSACTIONS
// ==========================================
router.get('/user/:userId', async (req, res) => {
    try {
        const { userId } = req.params;

        const [transactions] = await db.query(
            `SELECT 
        t.id,
        t.transaction_type,
        t.amount,
        t.status,
        t.description,
        t.created_at,
        b.id as booking_id,
        f.flight_number,
        f.airline,
        f.origin,
        f.destination,
        f.departure_date,
        f.departure_time,
        p.payment_method,
        p.payment_status
       FROM transactions t
       JOIN bookings b ON t.booking_id = b.id
       JOIN flights f ON b.flight_id = f.id
       JOIN payments p ON t.payment_id = p.id
       WHERE t.user_id = ?
       ORDER BY t.created_at DESC`,
            [userId]
        );

        res.json({
            success: true,
            data: transactions
        });
    } catch (error) {
        console.error('[Transactions] Get user transactions error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to fetch transactions'
        });
    }
});

// ==========================================
// GET TRANSACTION DETAIL
// ==========================================
router.get('/:id', async (req, res) => {
    try {
        const { id } = req.params;

        const [transactions] = await db.query(
            `SELECT 
        t.*,
        b.passengers,
        b.booking_status,
        f.flight_number,
        f.airline,
        f.aircraft_type,
        f.origin,
        f.destination,
        f.departure_date,
        f.departure_time,
        f.arrival_time,
        f.price,
        p.payment_method,
        p.payment_status,
        p.paid_at,
        u.name as user_name,
        u.email as user_email
       FROM transactions t
       JOIN bookings b ON t.booking_id = b.id
       JOIN flights f ON b.flight_id = f.id
       JOIN payments p ON t.payment_id = p.id
       JOIN users u ON t.user_id = u.id
       WHERE t.id = ?`,
            [id]
        );

        if (transactions.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Transaction not found'
            });
        }

        // Get seats for this booking
        const [seats] = await db.query(
            `SELECT seat_number, seat_class
       FROM seats
       WHERE booking_id = ?
       ORDER BY seat_number`,
            [transactions[0].booking_id]
        );

        // Get passenger data
        const [passengers] = await db.query(
            `SELECT full_name, location, seat_number
       FROM passenger_data
       WHERE booking_id = ?`,
            [transactions[0].booking_id]
        );

        res.json({
            success: true,
            data: {
                ...transactions[0],
                seats,
                passengers
            }
        });
    } catch (error) {
        console.error('[Transactions] Get transaction detail error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to fetch transaction detail'
        });
    }
});

// ==========================================
// CREATE TRANSACTION
// (Auto-called when payment is made)
// ==========================================
router.post('/', async (req, res) => {
    try {
        const { userId, bookingId, paymentId, transactionType, amount, status, description } = req.body;

        if (!userId || !bookingId || !paymentId || !transactionType || !amount || !status) {
            return res.status(400).json({
                success: false,
                message: 'Missing required fields'
            });
        }

        const [result] = await db.query(
            `INSERT INTO transactions (user_id, booking_id, payment_id, transaction_type, amount, status, description)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
            [userId, bookingId, paymentId, transactionType, amount, status, description]
        );

        res.json({
            success: true,
            message: 'Transaction created successfully',
            data: { transactionId: result.insertId }
        });
    } catch (error) {
        console.error('[Transactions] Create transaction error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to create transaction'
        });
    }
});

module.exports = router;
