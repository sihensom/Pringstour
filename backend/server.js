require('dotenv').config();
const express = require('express');
const cors = require('cors');

// Import routes
const usersRoutes = require('./routes/users');
const flightsRoutes = require('./routes/flights');
const bookingsRoutes = require('./routes/bookings');
const passengersRoutes = require('./routes/passengers');
const paymentsRoutes = require('./routes/payments');
const seatsRoutes = require('./routes/seats');
const transactionsRoutes = require('./routes/transactions');
const notificationsRoutes = require('./routes/notifications');

// Import advanced monitoring system
const {
    monitoringMiddleware,
    errorHandlingMiddleware,
    dashboardMiddleware,
    metricsMiddleware
} = require('./middleware/monitoring');

const logger = require('./utils/logger');

const app = express();
const PORT = process.env.PORT || 3000;

// Auto-refresh dashboard every 10 seconds
if (process.env.NODE_ENV !== 'production') {
    setInterval(() => {
        if (process.stdout.isTTY) {
            // Clear console and show dashboard
            process.stdout.write('\x1Bc'); // Clear terminal
            logger.displayDashboard();
        }
    }, 10000);
}

// ==========================================
// ⚙️  MIDDLEWARE
// ==========================================
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// 📊 Advanced monitoring middleware
app.use(monitoringMiddleware);
app.use(dashboardMiddleware);
app.use(metricsMiddleware);

// ==========================================
// ROUTES
// ==========================================
app.use('/api/users', usersRoutes);
app.use('/api/flights', flightsRoutes);
app.use('/api/bookings', bookingsRoutes);
app.use('/api/passengers', passengersRoutes);
app.use('/api/payments', paymentsRoutes);
app.use('/api/seats', seatsRoutes);
app.use('/api/transactions', transactionsRoutes);
app.use('/api/notifications', notificationsRoutes);

// Health check endpoint
app.get('/api/health', (req, res) => {
    res.json({
        status: 'OK',
        message: 'Pringstour API is running',
        version: '1.0.0',
        timestamp: new Date().toISOString(),
        endpoints: {
            users: '/api/users',
            flights: '/api/flights',
            bookings: '/api/bookings',
            passengers: '/api/passengers',
            payments: '/api/payments'
        }
    });
});

// Monitoring endpoints
app.get('/api/monitor/dashboard', (req, res) => {
    logger.displayDashboard();
    res.json({
        status: 'Dashboard displayed in console',
        timestamp: new Date().toISOString()
    });
});

app.get('/api/monitor/metrics', (req, res) => {
    res.json({
        system: logger.getSystemMetrics(),
        api: logger.metrics,
        requests: {
            total: logger.requestCount,
            success: logger.successCount,
            errors: logger.errorCount,
            live: logger.getLiveRequests().length
        },
        latestError: logger.getLatestError(),
        timestamp: new Date().toISOString()
    });
});

// Error handling middleware (must be last)
app.use(errorHandlingMiddleware);

// API documentation endpoint
app.get('/api', (req, res) => {
    res.json({
        name: 'Pringstour Flight Booking API',
        version: '1.0.0',
        endpoints: {
            users: {
                'POST /api/users/register': 'Register new user',
                'POST /api/users/login': 'Login user',
                'GET /api/users/:id': 'Get user by ID',
                'PUT /api/users/:id': 'Update user',
                'DELETE /api/users/:id': 'Delete user'
            },
            flights: {
                'GET /api/flights': 'Get all flights (with filters)',
                'GET /api/flights/:id': 'Get flight by ID',
                'POST /api/flights': 'Create new flight',
                'PUT /api/flights/:id': 'Update flight',
                'DELETE /api/flights/:id': 'Delete flight'
            },
            bookings: {
                'GET /api/bookings': 'Get all bookings',
                'GET /api/bookings/:id': 'Get booking by ID',
                'GET /api/bookings/user/:userId': 'Get bookings by user',
                'POST /api/bookings': 'Create new booking',
                'PUT /api/bookings/:id': 'Update booking',
                'PUT /api/bookings/:id/status': 'Update booking status',
                'DELETE /api/bookings/:id': 'Delete booking'
            },
            passengers: {
                'GET /api/passengers': 'Get all passengers',
                'GET /api/passengers/:id': 'Get passenger by ID',
                'GET /api/passengers/booking/:bookingId': 'Get passengers by booking',
                'POST /api/passengers': 'Create new passenger',
                'POST /api/passengers/bulk': 'Create multiple passengers',
                'PUT /api/passengers/:id': 'Update passenger',
                'DELETE /api/passengers/:id': 'Delete passenger'
            },
            payments: {
                'GET /api/payments': 'Get all payments',
                'GET /api/payments/:id': 'Get payment by ID',
                'GET /api/payments/booking/:bookingId': 'Get payment by booking',
                'POST /api/payments': 'Create new payment',
                'PUT /api/payments/:id/status': 'Update payment status',
                'DELETE /api/payments/:id': 'Delete payment'
            }
        }
    });
});

// 404 handler
app.use((req, res) => {
    log('warning', `404 Not Found: ${req.method} ${req.path}`);
    res.status(404).json({
        success: false,
        message: `Endpoint not found: ${req.method} ${req.path}`,
        hint: 'Visit /api for available endpoints'
    });
});

// Error handler
app.use((err, req, res, next) => {
    log('error', err.message, err.stack);
    res.status(500).json({
        success: false,
        message: 'Internal server error',
        error: process.env.NODE_ENV === 'development' ? err.message : undefined
    });
});

// ==========================================
// START SERVER
// ==========================================
// Bind to 0.0.0.0 agar bisa diakses dari device lain di jaringan
app.listen(PORT, '0.0.0.0', () => {
    console.log('\n');
    console.log(`${logger.colors.bright}╔═══════════════════════════════════════════════════════════╗${logger.colors.reset}`);
    console.log(`${logger.colors.bright}║${logger.colors.reset}                                                           ${logger.colors.bright}║${logger.colors.reset}`);
    console.log(`${logger.colors.bright}║${logger.colors.reset}   ${logger.colors.cyan}✈️  PRINGSTOUR API SERVER${logger.colors.reset}                              ${logger.colors.bright}║${logger.colors.reset}`);
    console.log(`${logger.colors.bright}║${logger.colors.reset}                                                           ${logger.colors.bright}║${logger.colors.reset}`);
    console.log(`${logger.colors.bright}╠═══════════════════════════════════════════════════════════╣${logger.colors.reset}`);
    console.log(`${logger.colors.bright}║${logger.colors.reset}                                                           ${logger.colors.bright}║${logger.colors.reset}`);
    console.log(`${logger.colors.bright}║${logger.colors.reset}   ${logger.colors.green}●${logger.colors.reset} Server running on: ${logger.colors.yellow}http://0.0.0.0:${PORT}${logger.colors.reset}             ${logger.colors.bright}║${logger.colors.reset}`);
    console.log(`${logger.colors.bright}║${logger.colors.reset}   ${logger.colors.green}●${logger.colors.reset} Environment: ${logger.colors.magenta}${process.env.NODE_ENV || 'development'}${logger.colors.reset}                    ${logger.colors.bright}║${logger.colors.reset}`);
    console.log(`${logger.colors.bright}║${logger.colors.reset}   ${logger.colors.green}●${logger.colors.reset} Health check: ${logger.colors.cyan}http://0.0.0.0:${PORT}/api/health${logger.colors.reset}          ${logger.colors.bright}║${logger.colors.reset}`);
    console.log(`${logger.colors.bright}║${logger.colors.reset}   ${logger.colors.green}●${logger.colors.reset} API Monitor: ${logger.colors.cyan}http://0.0.0.0:${PORT}/api/monitor/dashboard${logger.colors.reset}  ${logger.colors.bright}║${logger.colors.reset}`);
    console.log(`${logger.colors.bright}║${logger.colors.reset}                                                           ${logger.colors.bright}║${logger.colors.reset}`);
    console.log(`${logger.colors.bright}╚═══════════════════════════════════════════════════════════╝${logger.colors.reset}`);
    console.log('\n');
    console.log(`${logger.colors.green}✅ Server started successfully${logger.colors.reset}`);
     console.log(`${logger.colors.cyan}ℹ️  Environment: ${process.env.NODE_ENV || 'development'}${logger.colors.reset}`);
     console.log(`${logger.colors.cyan}ℹ️  Database: ${process.env.DB_NAME}@${process.env.DB_HOST}:${process.env.DB_PORT}${logger.colors.reset}`);
    console.log('\n');
});

