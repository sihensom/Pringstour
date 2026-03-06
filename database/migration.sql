-- ============================================
-- PRINGSTOUR DATABASE MIGRATION
-- Version: 2.0.0
-- Date: 2026-02-09
-- Description: Enhanced schema with seat management, transactions, and notifications
-- ============================================

-- CREATE DATABASE
CREATE DATABASE IF NOT EXISTS pringstour_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE pringstour_db;

-- ============================================
-- DROP EXISTING TABLES (for fresh migration)
-- ============================================
DROP TABLE IF EXISTS notifications;
DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS seats;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS passenger_data;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS flights;
DROP TABLE IF EXISTS users;

-- ============================================
-- USERS TABLE
-- ============================================
CREATE TABLE users (
  id INT(11) AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE,
  phone VARCHAR(20),
  password VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ============================================
-- FLIGHTS TABLE (ENHANCED)
-- ============================================
CREATE TABLE flights (
  id INT(11) AUTO_INCREMENT PRIMARY KEY,
  airline VARCHAR(50) NOT NULL,
  flight_number VARCHAR(20) NOT NULL,
  aircraft_type VARCHAR(50) NOT NULL,
  origin VARCHAR(100) NOT NULL,
  destination VARCHAR(100) NOT NULL,
  departure_date DATE NOT NULL,
  departure_time TIME NOT NULL,
  arrival_time TIME NOT NULL,
  price DECIMAL(12,2) NOT NULL,
  total_seats INT NOT NULL,
  available_seats INT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_route (origin, destination, departure_date),
  INDEX idx_airline (airline)
) ENGINE=InnoDB;

-- ============================================
-- BOOKINGS TABLE
-- ============================================
CREATE TABLE bookings (
  id INT(11) AUTO_INCREMENT PRIMARY KEY,
  user_id INT(11) NOT NULL,
  flight_id INT(11) NOT NULL,
  passengers INT(11) NOT NULL,
  booking_status ENUM('Pending','Confirmed','Cancelled') DEFAULT 'Pending',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_bookings_users
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_bookings_flights
    FOREIGN KEY (flight_id) REFERENCES flights(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================
-- SEATS TABLE
-- ============================================
CREATE TABLE seats (
  id INT(11) AUTO_INCREMENT PRIMARY KEY,
  flight_id INT(11) NOT NULL,
  seat_number VARCHAR(5) NOT NULL,
  seat_class ENUM('Economy','Business') NOT NULL,
  is_occupied BOOLEAN DEFAULT FALSE,
  booking_id INT(11) NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_seats_flight
    FOREIGN KEY (flight_id) REFERENCES flights(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_seats_booking
    FOREIGN KEY (booking_id) REFERENCES bookings(id)
    ON DELETE SET NULL,
  UNIQUE KEY unique_seat_per_flight (flight_id, seat_number)
) ENGINE=InnoDB;


-- ============================================
-- PASSENGER DATA TABLE
-- ============================================
CREATE TABLE passenger_data (
  id INT(11) AUTO_INCREMENT PRIMARY KEY,
  booking_id INT(11) NOT NULL,
  full_name VARCHAR(100) NOT NULL,
  location VARCHAR(100),
  seat_number VARCHAR(10),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_passenger_booking
    FOREIGN KEY (booking_id) REFERENCES bookings(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================
-- PAYMENTS TABLE
-- ============================================
CREATE TABLE payments (
  id INT(11) AUTO_INCREMENT PRIMARY KEY,
  booking_id INT(11) NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  payment_method ENUM('Bank Transfer','Debit Card','E-Wallet','Credit Card') NOT NULL,
  payment_status ENUM('Pending','Paid','Failed') DEFAULT 'Pending',
  paid_at TIMESTAMP NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_payments_booking
    FOREIGN KEY (booking_id) REFERENCES bookings(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================
-- TRANSACTIONS TABLE
-- ============================================
CREATE TABLE transactions (
  id INT(11) AUTO_INCREMENT PRIMARY KEY,
  user_id INT(11) NOT NULL,
  booking_id INT(11) NOT NULL,
  payment_id INT(11) NOT NULL,
  transaction_type ENUM('Booking','Payment','Refund') NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  status ENUM('Pending','Success','Failed','Cancelled') NOT NULL,
  description TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_trans_user
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_trans_booking
    FOREIGN KEY (booking_id) REFERENCES bookings(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_trans_payment
    FOREIGN KEY (payment_id) REFERENCES payments(id)
    ON DELETE CASCADE,
  INDEX idx_user_transactions (user_id, created_at)
) ENGINE=InnoDB;

-- ============================================
-- NOTIFICATIONS TABLE
-- ============================================
CREATE TABLE notifications (
  id INT(11) AUTO_INCREMENT PRIMARY KEY,
  user_id INT(11) NOT NULL,
  transaction_id INT(11) NULL,
  title VARCHAR(200) NOT NULL,
  message TEXT NOT NULL,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_notif_user
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_notif_trans
    FOREIGN KEY (transaction_id) REFERENCES transactions(id)
    ON DELETE SET NULL,
  INDEX idx_user_notifications (user_id, is_read, created_at)
) ENGINE=InnoDB;

-- ============================================
-- REALISTIC FLIGHT DATA (60 flights)
-- Date Range: Feb 20, 2026 - Feb 20, 2027
-- Airlines: Garuda Indonesia, Lion Air, Citilink, Batik Air
-- Routes: Major Indonesian airports
-- ============================================

INSERT INTO flights (airline, flight_number, aircraft_type, origin, destination, departure_date, departure_time, arrival_time, price, total_seats, available_seats) VALUES
-- Jakarta - Bali Route
('Garuda Indonesia', 'GA-401', 'Boeing 737-800', 'Jakarta (CGK)', 'Bali (DPS)', '2026-02-20', '06:00:00', '08:30:00', 1850000.00, 180, 120),
('Lion Air', 'JT-920', 'Airbus A320', 'Jakarta (CGK)', 'Bali (DPS)', '2026-02-20', '10:30:00', '13:00:00', 1250000.00, 150, 87),
('Citilink', 'QG-754', 'Airbus A320', 'Jakarta (CGK)', 'Bali (DPS)', '2026-02-20', '14:00:00', '16:30:00', 1100000.00, 150, 65),
('Batik Air', 'ID-6230', 'Boeing 737-800', 'Jakarta (CGK)', 'Bali (DPS)', '2026-02-20', '18:30:00', '21:00:00', 1650000.00, 180, 145),

-- Bali - Jakarta Route  
('Garuda Indonesia', 'GA-402', 'Boeing 737-800', 'Bali (DPS)', 'Jakarta (CGK)', '2026-02-21', '09:00:00', '11:30:00', 1900000.00, 180, 98),
('Lion Air', 'JT-921', 'Airbus A320', 'Bali (DPS)', 'Jakarta (CGK)', '2026-02-21', '13:30:00', '16:00:00', 1300000.00, 150, 112),
('Citilink', 'QG-755', 'Airbus A320', 'Bali (DPS)', 'Jakarta (CGK)', '2026-02-21', '17:00:00', '19:30:00', 1150000.00, 150, 78),

-- Jakarta - Surabaya Route
('Garuda Indonesia', 'GA-310', 'Boeing 737-800', 'Jakarta (CGK)', 'Surabaya (SUB)', '2026-02-22', '07:00:00', '08:30:00', 950000.00, 180, 156),
('Lion Air', 'JT-720', 'Airbus A320', 'Jakarta (CGK)', 'Surabaya (SUB)', '2026-02-22', '11:00:00', '12:30:00', 650000.00, 150, 89),
('Citilink', 'QG-630', 'Airbus A320', 'Jakarta (CGK)', 'Surabaya (SUB)', '2026-02-22', '15:30:00', '17:00:00', 550000.00, 150, 42),
('Batik Air', 'ID-6120', 'Boeing 737-800', 'Jakarta (CGK)', 'Surabaya (SUB)', '2026-02-22', '19:00:00', '20:30:00', 850000.00, 180, 167),

-- Surabaya - Jakarta Route
('Garuda Indonesia', 'GA-311', 'Boeing 737-800', 'Surabaya (SUB)', 'Jakarta (CGK)', '2026-02-23', '08:30:00', '10:00:00', 980000.00, 180, 134),
('Lion Air', 'JT-721', 'Airbus A320', 'Surabaya (SUB)', 'Jakarta (CGK)', '2026-02-23', '12:30:00', '14:00:00', 680000.00, 150, 98),
('Citilink', 'QG-631', 'Airbus A320', 'Surabaya (SUB)', 'Jakarta (CGK)', '2026-02-23', '16:30:00', '18:00:00', 580000.00, 150, 61),

-- Jakarta - Yogyakarta Route
('Garuda Indonesia', 'GA-210', 'Airbus A320', 'Jakarta (CGK)', 'Yogyakarta (JOG)', '2026-02-24', '06:30:00', '07:45:00', 850000.00, 150, 102),
('Lion Air', 'JT-620', 'Airbus A320', 'Jakarta (CGK)', 'Yogyakarta (JOG)', '2026-02-24', '10:00:00', '11:15:00', 550000.00, 150, 73),
('Citilink', 'QG-520', 'Airbus A320', 'Jakarta (CGK)', 'Yogyakarta (JOG)', '2026-02-24', '14:30:00', '15:45:00', 480000.00, 150, 55),
('Batik Air', 'ID-6010', 'Airbus A320', 'Jakarta (CGK)', 'Yogyakarta (JOG)', '2026-02-24', '18:00:00', '19:15:00', 780000.00, 150, 128),

-- Yogyakarta - Jakarta Route
('Garuda Indonesia', 'GA-211', 'Airbus A320', 'Yogyakarta (JOG)', 'Jakarta (CGK)', '2026-02-25', '08:00:00', '09:15:00', 880000.00, 150, 89),
('Lion Air', 'JT-621', 'Airbus A320', 'Yogyakarta (JOG)', 'Jakarta (CGK)', '2026-02-25', '12:00:00', '13:15:00', 580000.00, 150, 114),
('Citilink', 'QG-521', 'Airbus A320', 'Yogyakarta (JOG)', 'Jakarta (CGK)', '2026-02-25', '16:00:00', '17:15:00', 510000.00, 150, 67),

-- Jakarta - Medan Route
('Garuda Indonesia', 'GA-140', 'Boeing 737-800', 'Jakarta (CGK)', 'Medan (KNO)', '2026-03-01', '06:00:00', '08:30:00', 1450000.00, 180, 143),
('Lion Air', 'JT-360', 'Airbus A320', 'Jakarta (CGK)', 'Medan (KNO)', '2026-03-01', '11:00:00', '13:30:00', 980000.00, 150, 92),
('Citilink', 'QG-270', 'Airbus A320', 'Jakarta (CGK)', 'Medan (KNO)', '2026-03-01', '15:30:00', '18:00:00', 850000.00, 150, 78),
('Batik Air', 'ID-6500', 'Boeing 737-800', 'Jakarta (CGK)', 'Medan (KNO)', '2026-03-01', '19:30:00', '22:00:00', 1350000.00, 180, 165),

-- Medan - Jakarta Route
('Garuda Indonesia', 'GA-141', 'Boeing 737-800', 'Medan (KNO)', 'Jakarta (CGK)', '2026-03-02', '09:00:00', '11:30:00', 1500000.00, 180, 121),
('Lion Air', 'JT-361', 'Airbus A320', 'Medan (KNO)', 'Jakarta (CGK)', '2026-03-02', '13:30:00', '16:00:00', 1020000.00, 150, 85),
('Citilink', 'QG-271', 'Airbus A320', 'Medan (KNO)', 'Jakarta (CGK)', '2026-03-02', '17:30:00', '20:00:00', 890000.00, 150, 103),

-- Jakarta - Makassar Route
('Garuda Indonesia', 'GA-610', 'Boeing 777-300', 'Jakarta (CGK)', 'Makassar (UPG)', '2026-03-05', '07:00:00', '10:00:00', 1850000.00, 200, 158),
('Lion Air', 'JT-890', 'Airbus A320', 'Jakarta (CGK)', 'Makassar (UPG)', '2026-03-05', '12:00:00', '15:00:00', 1250000.00, 150, 94),
('Citilink', 'QG-810', 'Airbus A320', 'Jakarta (CGK)', 'Makassar (UPG)', '2026-03-05', '16:30:00', '19:30:00', 1100000.00, 150, 71),
('Batik Air', 'ID-6720', 'Boeing 737-800', 'Jakarta (CGK)', 'Makassar (UPG)', '2026-03-05', '20:00:00', '23:00:00', 1650000.00, 180, 147),

-- Makassar - Jakarta Route
('Garuda Indonesia', 'GA-611', 'Boeing 777-300', 'Makassar (UPG)', 'Jakarta (CGK)', '2026-03-06', '11:00:00', '14:00:00', 1900000.00, 200, 136),
('Lion Air', 'JT-891', 'Airbus A320', 'Makassar (UPG)', 'Jakarta (CGK)', '2026-03-06', '15:30:00', '18:30:00', 1300000.00, 150, 108),
('Citilink', 'QG-811', 'Airbus A320', 'Makassar (UPG)', 'Jakarta (CGK)', '2026-03-06', '19:30:00', '22:30:00', 1150000.00, 150, 82),

-- Surabaya - Bali Route
('Garuda Indonesia', 'GA-340', 'Airbus A320', 'Surabaya (SUB)', 'Bali (DPS)', '2026-03-10', '07:30:00', '08:45:00', 750000.00, 150, 118),
('Lion Air', 'JT-750', 'Airbus A320', 'Surabaya (SUB)', 'Bali (DPS)', '2026-03-10', '11:30:00', '12:45:00', 480000.00, 150, 76),
('Citilink', 'QG-670', 'Airbus A320', 'Surabaya (SUB)', 'Bali (DPS)', '2026-03-10', '15:30:00', '16:45:00', 420000.00, 150, 52),

-- Bali - Surabaya Route
('Garuda Indonesia', 'GA-341', 'Airbus A320', 'Bali (DPS)', 'Surabaya (SUB)', '2026-03-11', '09:00:00', '10:15:00', 780000.00, 150, 97),
('Lion Air', 'JT-751', 'Airbus A320', 'Bali (DPS)', 'Surabaya (SUB)', '2026-03-11', '13:00:00', '14:15:00', 510000.00, 150, 123),
('Citilink', 'QG-671', 'Airbus A320', 'Bali (DPS)', 'Surabaya (SUB)', '2026-03-11', '17:00:00', '18:15:00', 450000.00, 150, 88),

-- Jakarta - Bandung (Kereta-api style, short haul)
('Citilink', 'QG-110', 'Airbus A320', 'Jakarta (CGK)', 'Bandung (BDO)', '2026-03-15', '07:00:00', '07:45:00', 450000.00, 150, 109),
('Lion Air', 'JT-210', 'Airbus A320', 'Jakarta (CGK)', 'Bandung (BDO)', '2026-03-15', '12:00:00', '12:45:00', 380000.00, 150, 67),
('Batik Air', 'ID-6820', 'Airbus A320', 'Jakarta (CGK)', 'Bandung (BDO)', '2026-03-15', '17:00:00', '17:45:00', 520000.00, 150, 134),

-- Bandung - Jakarta
('Citilink', 'QG-111', 'Airbus A320', 'Bandung (BDO)', 'Jakarta (CGK)', '2026-03-16', '08:30:00', '09:15:00', 480000.00, 150, 91),
('Lion Air', 'JT-211', 'Airbus A320', 'Bandung (BDO)', 'Jakarta (CGK)', '2026-03-16', '13:30:00', '14:15:00', 410000.00, 150, 102),

-- More Jakarta - Bali (Popular route, more flights)
('Garuda Indonesia', 'GA-403', 'Boeing 777-300', 'Jakarta (CGK)', 'Bali (DPS)', '2026-04-01', '08:00:00', '10:30:00', 2150000.00, 200, 173),
('Lion Air', 'JT-922', 'Airbus A320', 'Jakarta (CGK)', 'Bali (DPS)', '2026-04-01', '12:30:00', '15:00:00', 1350000.00, 150, 95),
('Batik Air', 'ID-6231', 'Boeing 737-800', 'Jakarta (CGK)', 'Bali (DPS)', '2026-04-01', '16:00:00', '18:30:00', 1750000.00, 180, 152),

-- Bali - Jakarta (Return flights)
('Garuda Indonesia', 'GA-404', 'Boeing 777-300', 'Bali (DPS)', 'Jakarta (CGK)', '2026-04-02', '11:00:00', '13:30:00', 2200000.00, 200, 164),
('Lion Air', 'JT-923', 'Airbus A320', 'Bali (DPS)', 'Jakarta (CGK)', '2026-04-02', '15:00:00', '17:30:00', 1400000.00, 150, 107),

-- Long-haul domestic routes
('Garuda Indonesia', 'GA-710', 'Boeing 777-300', 'Jakarta (CGK)', 'Manado (MDC)', '2026-05-01', '06:30:00', '11:00:00', 2450000.00, 200, 181),
('Lion Air', 'JT-995', 'Airbus A320', 'Jakarta (CGK)', 'Manado (MDC)', '2026-05-01', '14:00:00', '18:30:00', 1680000.00, 150, 122),

-- Return Manado flights
('Garuda Indonesia', 'GA-711', 'Boeing 777-300', 'Manado (MDC)', 'Jakarta (CGK)', '2026-05-02', '12:00:00', '16:30:00', 2500000.00, 200, 149),
('Lion Air', 'JT-996', 'Airbus A320', 'Manado (MDC)', 'Jakarta (CGK)', '2026-05-02', '19:00:00', '23:30:00', 1720000.00, 150, 96),

-- Special routes
('Garuda Indonesia', 'GA-550', 'Boeing 737-800', 'Bali (DPS)', 'Medan (KNO)', '2026-06-01', '08:00:00', '11:30:00', 1950000.00, 180, 159),
('Citilink', 'QG-456', 'Airbus A320', 'Yogyakarta (JOG)', 'Bali (DPS)', '2026-06-05', '09:00:00', '11:30:00', 950000.00, 150, 83),
('Batik Air', 'ID-7100', 'Boeing 737-800', 'Surabaya (SUB)', 'Medan (KNO)', '2026-07-01', '07:00:00', '10:45:00', 1850000.00, 180, 167);

-- ============================================
-- END OF MIGRATION
-- ============================================
