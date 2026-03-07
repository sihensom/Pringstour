const express = require('express');
const router = express.Router();
const db = require('../config/database');
const ApiHelpers = require('../utils/apiHelpers');

// ==========================================
// GET ALL PAYMENTS
// ==========================================
router.get('/', async (req, res) => {
    try {
        const [payments] = await db.query('SELECT * FROM payments ORDER BY created_at DESC');
        res.json(ApiHelpers.successResponse(payments, 'Payments fetched successfully'));
    } catch (error) {
        console.error('[Payments] Get all error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to fetch payments'
        });
    }
});

// ==========================================
// GET PAYMENT BY ID
// ==========================================
router.get('/:id', async (req, res) => {
    try {
        const { id } = req.params;
        const [payments] = await db.query('SELECT * FROM payments WHERE id = ?', [id]);

        if (payments.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Payment not found'
            });
        }

        res.json(ApiHelpers.successResponse(payments[0], 'Payment fetched successfully'));
    } catch (error) {
        console.error('[Payments] Get by ID error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to fetch payment'
        });
    }
});

// ==========================================
// GET PAYMENT BY BOOKING ID
// ==========================================
router.get('/booking/:bookingId', async (req, res) => {
    try {
        const { bookingId } = req.params;
        const [payments] = await db.query('SELECT * FROM payments WHERE booking_id = ?', [bookingId]);

        if (payments.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Payment not found for this booking'
            });
        }

        res.json({
            success: true,
            data: payments[0]
        });
    } catch (error) {
        console.error('[Payments] Get by booking error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to fetch payment'
        });
    }
});

// ==========================================
// CREATE PAYMENT (Enhanced with auto-transaction & notification)
// ==========================================
router.post('/', async (req, res) => {
    const connection = await db.getConnection();

    try {
        await connection.beginTransaction();

        const { bookingId, amount, paymentMethod, userId } = req.body;

        if (!bookingId || !amount || !paymentMethod || !userId) {
            await connection.rollback();
            return res.status(400).json({
                success: false,
                message: 'Missing required fields: bookingId, amount, paymentMethod, userId'
            });
        }

        // Create payment
        const [paymentResult] = await connection.query(
            `INSERT INTO payments (booking_id, amount, payment_method, payment_status, paid_at)
       VALUES (?, ?, ?, 'Paid', NOW())`,
            [bookingId, amount, paymentMethod]
        );

        const paymentId = paymentResult.insertId;

        // Update booking status
        await connection.query(
            `UPDATE bookings SET booking_status = 'Confirmed' WHERE id = ?`,
            [bookingId]
        );

        // Get flight info for notification
        const [bookingInfo] = await connection.query(
            `SELECT f.flight_number, f.airline, f.origin, f.destination, f.departure_date
       FROM bookings b
       JOIN flights f ON b.flight_id = f.id
       WHERE b.id = ?`,
            [bookingId]
        );

        const flightInfo = bookingInfo[0];

        // Create transaction record
        const [transactionResult] = await connection.query(
            `INSERT INTO transactions (user_id, booking_id, payment_id, transaction_type, amount, status, description)
       VALUES (?, ?, ?, 'Payment', ?, 'Success', ?)`,
            [
                userId,
                bookingId,
                paymentId,
                amount,
                `Payment for ${flightInfo.airline} ${flightInfo.flight_number} (${flightInfo.origin} → ${flightInfo.destination})`
            ]
        );

        const transactionId = transactionResult.insertId;

        // Create notification
        await connection.query(
            `INSERT INTO notifications (user_id, transaction_id, title, message)
       VALUES (?, ?, ?, ?)`,
            [
                userId,
                transactionId,
                'Pembayaran Berhasil! ✈️',
                `Pembayaran Anda untuk penerbangan ${flightInfo.airline} ${flightInfo.flight_number} (${flightInfo.origin} → ${flightInfo.destination}) pada ${flightInfo.departure_date} telah berhasil. Selamat terbang!`
            ]
        );

        await connection.commit();

        res.json({
            success: true,
            message: 'Payment processed successfully',
            data: {
                paymentId,
                transactionId,
                bookingId,
                amount,
                paymentMethod
            }
        });
    } catch (error) {
        await connection.rollback();
        console.error('[Payments] Create payment error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to process payment'
        });
    } finally {
        connection.release();
    }
});

// ==========================================
// UPDATE PAYMENT STATUS
// ==========================================
router.put('/:id/status', async (req, res) => {
    try {
        const { id } = req.params;
        const { status } = req.body;

        if (!['Pending', 'Paid', 'Failed'].includes(status)) {
            return res.status(400).json({
                success: false,
                message: 'Invalid status. Must be: Pending, Paid, or Failed'
            });
        }

        await db.query(
            `UPDATE payments SET payment_status = ?, paid_at = ${status === 'Paid' ? 'NOW()' : 'NULL'} WHERE id = ?`,
            [status, id]
        );

        res.json({
            success: true,
            message: 'Payment status updated successfully'
        });
    } catch (error) {
        console.error('[Payments] Update status error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to update payment status'
        });
    }
});

// ==========================================
// DELETE PAYMENT
// ==========================================
router.delete('/:id', async (req, res) => {
    try {
        const { id } = req.params;
        await db.query('DELETE FROM payments WHERE id = ?', [id]);

        res.json({
            success: true,
            message: 'Payment deleted successfully'
        });
    } catch (error) {
        console.error('[Payments] Delete error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to delete payment'
        });
    }
});

module.exports = router;
