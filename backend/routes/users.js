const express = require('express');
const router = express.Router();
const bcrypt = require('bcryptjs');
const db = require('../config/database');

// ==========================================
// GET /api/users - Get all users
// ==========================================
router.get('/', async (req, res) => {
    try {
        const [users] = await db.query(
            'SELECT id, name, email, phone, created_at FROM users ORDER BY created_at DESC'
        );

        res.json({
            success: true,
            message: `Found ${users.length} users`,
            data: users
        });
    } catch (error) {
        console.error('[Users] Get all error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to get users',
            error: error.message
        });
    }
});

// ==========================================
// POST /api/users/register - Register new user
// ==========================================
router.post('/register', async (req, res) => {
    try {
        const { name, email, phone, password } = req.body;

        // Validate required fields
        if (!name || !email || !password) {
            return res.status(400).json({
                success: false,
                message: 'Name, email, and password are required'
            });
        }

        // Check if email already exists
        const [existing] = await db.query('SELECT id FROM users WHERE email = ?', [email]);
        if (existing.length > 0) {
            return res.status(409).json({
                success: false,
                message: 'Email already registered'
            });
        }

        // Hash password
        const hashedPassword = await bcrypt.hash(password, 10);

        // Insert new user
        const [result] = await db.query(
            'INSERT INTO users (name, email, phone, password) VALUES (?, ?, ?, ?)',
            [name, email, phone || null, hashedPassword]
        );

        console.log(`[Users] New user registered: ${name} (${email})`);

        res.status(201).json({
            success: true,
            message: 'Registration successful',
            data: {
                id: result.insertId,
                name,
                email,
                phone
            }
        });
    } catch (error) {
        console.error('[Users] Register error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Registration failed',
            error: error.message
        });
    }
});

// ==========================================
// POST /api/users/login - Login user
// ==========================================
router.post('/login', async (req, res) => {
    try {
        const { email, password } = req.body;

        if (!email || !password) {
            return res.status(400).json({
                success: false,
                message: 'Email and password are required'
            });
        }

        // Find user by email
        const [users] = await db.query('SELECT * FROM users WHERE email = ?', [email]);
        if (users.length === 0) {
            console.log(`[Users] Login failed: Email not found - ${email}`);
            return res.status(401).json({
                success: false,
                message: 'Invalid email or password'
            });
        }

        const user = users[0];

        // Verify password
        const isValid = await bcrypt.compare(password, user.password);
        if (!isValid) {
            console.log(`[Users] Login failed: Wrong password - ${email}`);
            return res.status(401).json({
                success: false,
                message: 'Invalid email or password'
            });
        }

        console.log(`[Users] Login success: ${user.name} (${email})`);

        // Return user data (excluding password)
        res.json({
            success: true,
            message: 'Login successful',
            data: {
                id: user.id,
                name: user.name,
                email: user.email,
                phone: user.phone,
                created_at: user.created_at
            }
        });
    } catch (error) {
        console.error('[Users] Login error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Login failed',
            error: error.message
        });
    }
});

// ==========================================
// GET /api/users/:id - Get user by ID
// ==========================================
router.get('/:id', async (req, res) => {
    try {
        const [users] = await db.query(
            'SELECT id, name, email, phone, created_at FROM users WHERE id = ?',
            [req.params.id]
        );

        if (users.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'User not found'
            });
        }

        res.json({
            success: true,
            data: users[0]
        });
    } catch (error) {
        console.error('[Users] Get by ID error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to get user',
            error: error.message
        });
    }
});

// ==========================================
// PUT /api/users/:id - Update user
// ==========================================
router.put('/:id', async (req, res) => {
    try {
        const { name, phone, password } = req.body;
        const userId = req.params.id;

        // Build update query dynamically
        let updates = [];
        let values = [];

        if (name) {
            updates.push('name = ?');
            values.push(name);
        }
        if (phone) {
            updates.push('phone = ?');
            values.push(phone);
        }
        if (password) {
            updates.push('password = ?');
            values.push(await bcrypt.hash(password, 10));
        }

        if (updates.length === 0) {
            return res.status(400).json({
                success: false,
                message: 'No fields to update'
            });
        }

        values.push(userId);
        const [result] = await db.query(
            `UPDATE users SET ${updates.join(', ')} WHERE id = ?`,
            values
        );

        if (result.affectedRows === 0) {
            return res.status(404).json({
                success: false,
                message: 'User not found'
            });
        }

        console.log(`[Users] User updated: ID ${userId}`);

        res.json({
            success: true,
            message: 'User updated successfully'
        });
    } catch (error) {
        console.error('[Users] Update error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to update user',
            error: error.message
        });
    }
});

// ==========================================
// DELETE /api/users/:id - Delete user
// ==========================================
router.delete('/:id', async (req, res) => {
    try {
        const userId = req.params.id;

        const [result] = await db.query('DELETE FROM users WHERE id = ?', [userId]);

        if (result.affectedRows === 0) {
            return res.status(404).json({
                success: false,
                message: 'User not found'
            });
        }

        console.log(`[Users] User deleted: ID ${userId}`);

        res.json({
            success: true,
            message: 'User deleted successfully'
        });
    } catch (error) {
        console.error('[Users] Delete error:', error.message);
        res.status(500).json({
            success: false,
            message: 'Failed to delete user',
            error: error.message
        });
    }
});

module.exports = router;
