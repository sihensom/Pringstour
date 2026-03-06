const express = require('express');
const router = express.Router();
const db = require('../config/database');

// ==========================================
// GET USER NOTIFICATIONS
// ==========================================
router.get('/user/:userId', async (req, res) => {
    try {
        const { userId } = req.params;
        const { unreadOnly } = req.query;

        let query = `
      SELECT 
        n.id,
        n.title,
        n.message,
        n.is_read,
        n.created_at,
        n.transaction_id
      FROM notifications n
      WHERE n.user_id = ?
    `;

        if (unreadOnly === 'true') {
            query += ' AND n.is_read = FALSE';
        }

        query += ' ORDER BY n.created_at DESC LIMIT 50';

        const [notifications] = await db.query(query, [userId]);

        // Get unread count
        const [countResult] = await db.query(
            `SELECT COUNT(*) as unread_count
       FROM notifications
       WHERE user_id = ? AND is_read = FALSE`,
            [userId]
        );

        res.json({
            success: true,
            data: notifications,
            unreadCount: countResult[0].unread_count
        });
    } catch (error) {
        console.error('[Notifications] Get user notifications error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to fetch notifications'
        });
    }
});

// ==========================================
// MARK NOTIFICATION AS READ
// ==========================================
router.put('/:id/read', async (req, res) => {
    try {
        const { id } = req.params;

        await db.query(
            `UPDATE notifications
       SET is_read = TRUE
       WHERE id = ?`,
            [id]
        );

        res.json({
            success: true,
            message: 'Notification marked as read'
        });
    } catch (error) {
        console.error('[Notifications] Mark as read error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to mark notification as read'
        });
    }
});

// ==========================================
// MARK ALL NOTIFICATIONS AS READ
// ==========================================
router.put('/user/:userId/read-all', async (req, res) => {
    try {
        const { userId } = req.params;

        await db.query(
            `UPDATE notifications
       SET is_read = TRUE
       WHERE user_id = ? AND is_read = FALSE`,
            [userId]
        );

        res.json({
            success: true,
            message: 'All notifications marked as read'
        });
    } catch (error) {
        console.error('[Notifications] Mark all as read error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to mark all notifications as read'
        });
    }
});

// ==========================================
// CREATE NOTIFICATION
// (Auto-called when transaction occurs)
// ==========================================
router.post('/', async (req, res) => {
    try {
        const { userId, transactionId, title, message } = req.body;

        if (!userId || !title || !message) {
            return res.status(400).json({
                success: false,
                message: 'Missing required fields'
            });
        }

        const [result] = await db.query(
            `INSERT INTO notifications (user_id, transaction_id, title, message)
       VALUES (?, ?, ?, ?)`,
            [userId, transactionId, title, message]
        );

        res.json({
            success: true,
            message: 'Notification created successfully',
            data: { notificationId: result.insertId }
        });
    } catch (error) {
        console.error('[Notifications] Create notification error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to create notification'
        });
    }
});

module.exports = router;
