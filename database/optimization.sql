-- ============================================
-- 📊 PRINGSTOUR DATABASE OPTIMIZATION SCRIPT
-- ============================================
-- Menambahkan indexes, optimizing queries, dan improvements
-- ============================================

USE pringstour_db;

-- ============================================
-- 🔍 ANALYZE EXISTING TABLE STRUCTURES
-- ============================================

-- Check current table sizes and indexes
SELECT 
    table_name,
    table_rows,
    data_length,
    index_length,
    round(((data_length + index_length) / 1024 / 1024), 2) as total_size_mb
FROM information_schema.tables 
WHERE table_schema = 'pringstour_db'
ORDER BY total_size_mb DESC;

-- ============================================
-- 🚀 OPTIMIZATION 1: ADD MISSING INDEXES
-- ============================================

-- Indexes for USERS table
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_created ON users(created_at);

-- Indexes for FLIGHTS table  
CREATE INDEX idx_flights_departure ON flights(departure_date, departure_time);
CREATE INDEX idx_flights_route ON flights(origin, destination);
CREATE INDEX idx_flights_airline ON flights(airline);
CREATE INDEX idx_flights_availability ON flights(available_seats, is_active);

-- Indexes for BOOKINGS table
CREATE INDEX idx_bookings_user ON bookings(user_id);
CREATE INDEX idx_bookings_flight ON bookings(flight_id);
CREATE INDEX idx_bookings_status ON bookings(booking_status);
CREATE INDEX idx_bookings_created ON bookings(created_at);
CREATE INDEX idx_bookings_user_status ON bookings(user_id, booking_status);

-- Indexes for PAYMENTS table
CREATE INDEX idx_payments_booking ON payments(booking_id);
CREATE INDEX idx_payments_status ON payments(payment_status);
CREATE INDEX idx_payments_created ON payments(created_at);
CREATE INDEX idx_payments_method ON payments(payment_method);

-- Indexes for TRANSACTIONS table
CREATE INDEX idx_transactions_user ON transactions(user_id);
CREATE INDEX idx_transactions_booking ON transactions(booking_id);
CREATE INDEX idx_transactions_payment ON transactions(payment_id);
CREATE INDEX idx_transactions_status ON transactions(status);
CREATE INDEX idx_transactions_created ON transactions(created_at);

-- Indexes for PASSENGER_DATA table
CREATE INDEX idx_passengers_booking ON passenger_data(booking_id);
CREATE INDEX idx_passengers_flight ON passenger_data(flight_id);

-- Indexes for SEATS table
CREATE INDEX idx_seats_flight ON seats(flight_id);
CREATE INDEX idx_seats_booking ON seats(booking_id);
CREATE INDEX idx_seats_number ON seats(seat_number);
CREATE INDEX idx_seats_availability ON seats(is_occupied, flight_id);

-- Indexes for NOTIFICATIONS table
CREATE INDEX idx_notifications_user ON notifications(user_id);
CREATE INDEX idx_notifications_read ON notifications(is_read);
CREATE INDEX idx_notifications_created ON notifications(created_at);

-- ============================================
-- 🎯 OPTIMIZATION 2: COMPOSITE INDEXES
-- ============================================

-- Composite index for flight search queries
CREATE INDEX idx_flights_search ON flights(origin, destination, departure_date, available_seats);

-- Composite index for booking history queries
CREATE INDEX idx_bookings_history ON bookings(user_id, created_at, booking_status);

-- Composite index for payment reporting
CREATE INDEX idx_payments_reporting ON payments(payment_status, created_at, payment_method);

-- ============================================
-- 📈 OPTIMIZATION 3: QUERY PERFORMANCE
-- ============================================

-- Analyze tables for better query optimization
ANALYZE TABLE users, flights, bookings, payments, transactions, passenger_data, seats, notifications;

-- ============================================
-- 🔧 OPTIMIZATION 4: SCHEMA IMPROVEMENTS
-- ============================================

-- Add missing foreign key constraints
ALTER TABLE seats
ADD CONSTRAINT fk_seats_flight
FOREIGN KEY (flight_id) REFERENCES flights(id)
ON DELETE CASCADE;

ALTER TABLE seats  
ADD CONSTRAINT fk_seats_booking
FOREIGN KEY (booking_id) REFERENCES bookings(id)
ON DELETE SET NULL;

-- ============================================
-- 📊 OPTIMIZATION 5: ADD USEFUL VIEWS
-- ============================================

-- View for flight availability
CREATE VIEW flight_availability AS
SELECT 
    f.id,
    f.airline,
    f.flight_number,
    f.origin,
    f.destination,
    f.departure_date,
    f.departure_time,
    f.arrival_date,
    f.arrival_time,
    f.available_seats,
    f.base_price,
    f.is_active,
    COUNT(s.id) as total_seats,
    COUNT(CASE WHEN s.is_occupied = FALSE THEN 1 END) as available_seats_count
FROM flights f
LEFT JOIN seats s ON f.id = s.flight_id
GROUP BY f.id;

-- View for booking details with passenger count
CREATE VIEW booking_details AS
SELECT 
    b.id as booking_id,
    b.user_id,
    b.flight_id,
    b.booking_status,
    b.total_price,
    b.created_at,
    u.name as user_name,
    u.email as user_email,
    f.airline,
    f.flight_number,
    f.origin,
    f.destination,
    f.departure_date,
    f.departure_time,
    COUNT(p.id) as passenger_count
FROM bookings b
JOIN users u ON b.user_id = u.id
JOIN flights f ON b.flight_id = f.id
LEFT JOIN passenger_data p ON b.id = p.booking_id
GROUP BY b.id;

-- ============================================
-- ✅ VERIFICATION QUERIES
-- ============================================

-- Verify indexes were created successfully
SELECT 
    table_name,
    index_name,
    column_name,
    non_unique
FROM information_schema.statistics
WHERE table_schema = 'pringstour_db'
ORDER BY table_name, index_name;

-- Check foreign key constraints
SELECT
    table_name,
    column_name,
    constraint_name,
    referenced_table_name,
    referenced_column_name
FROM information_schema.key_column_usage
WHERE table_schema = 'pringstour_db'
AND referenced_table_name IS NOT NULL
ORDER BY table_name, constraint_name;

-- ============================================
-- 🚨 PERFORMANCE MONITORING QUERIES
-- ============================================

-- Monitor table sizes post-optimization
SELECT 
    table_name,
    table_rows,
    round((data_length / 1024 / 1024), 2) as data_mb,
    round((index_length / 1024 / 1024), 2) as index_mb,
    round(((data_length + index_length) / 1024 / 1024), 2) as total_mb
FROM information_schema.tables
WHERE table_schema = 'pringstour_db'
ORDER BY total_mb DESC;

-- ============================================
-- 📝 OPTIMIZATION NOTES:
-- ============================================
-- 1. Indexes mempercepat query performance significantly
-- 2. Composite indexes optimal untuk frequent search queries
-- 3. Foreign keys ensure data integrity
-- 4. Views simplify complex reporting queries
-- 5. Regular ANALYZE TABLE maintains query optimization
-- ============================================