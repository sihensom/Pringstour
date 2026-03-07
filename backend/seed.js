/**
 * ============================================
 * ⚠️  DEPRECATED SEED SCRIPT - PringsTour Flight Database
 * ============================================
 * ❗ THIS FILE IS DEPRECATED AND WILL BE REMOVED IN FUTURE VERSIONS
 * ❗ Please use migration.sql and seat_seeder.sql instead for database setup
 * 
 * Generates 7 months of flight data from TODAY with seats for every flight.
 * 
 * ⚠️  WARNING: Running this script may cause data inconsistency
 * ⚠️  Use migration system instead for production environments
 * 
 * Run: node seed.js (NOT RECOMMENDED FOR PRODUCTION)
 * ============================================
 */

require('dotenv').config();
const db = require('./config/database');

// ===== AIRPORTS =====
const airports = [
    'Jakarta (CGK)',
    'Surabaya (SUB)',
    'Bali (DPS)',
    'Yogyakarta (JOG)',
    'Medan (KNO)',
    'Makassar (UPG)',
    'Bandung (BDO)',
    'Semarang (SRG)',
    'Balikpapan (BPN)',
    'Manado (MDC)',
    'Palembang (PLM)',
    'Lombok (LOP)',
    'Padang (PDG)',
    'Pekanbaru (PKU)',
];

// ===== AIRLINES with flight number prefixes & price ranges =====
const airlines = [
    { name: 'Garuda Indonesia', prefix: 'GA', minPrice: 900000, maxPrice: 2500000, seats: 180 },
    { name: 'Lion Air', prefix: 'JT', minPrice: 500000, maxPrice: 1500000, seats: 189 },
    { name: 'Citilink', prefix: 'QG', minPrice: 450000, maxPrice: 1200000, seats: 180 },
    { name: 'Batik Air', prefix: 'ID', minPrice: 800000, maxPrice: 2200000, seats: 180 },
    { name: 'AirAsia', prefix: 'QZ', minPrice: 400000, maxPrice: 1100000, seats: 180 },
    { name: 'Sriwijaya Air', prefix: 'SJ', minPrice: 550000, maxPrice: 1400000, seats: 150 },
    { name: 'Super Air Jet', prefix: 'IU', minPrice: 350000, maxPrice: 900000, seats: 189 },
];

// ===== TIME SLOTS =====
const departureTimes = [
    '05:30', '06:00', '06:45', '07:30', '08:15',
    '09:00', '10:00', '11:30', '12:00', '13:30',
    '14:00', '15:30', '16:00', '17:00', '18:30',
    '19:00', '20:00', '21:00', '22:00',
];

// ===== POPULAR ROUTES (high frequency) =====
const popularRoutes = [
    ['Jakarta (CGK)', 'Bali (DPS)'],
    ['Jakarta (CGK)', 'Surabaya (SUB)'],
    ['Jakarta (CGK)', 'Yogyakarta (JOG)'],
    ['Jakarta (CGK)', 'Medan (KNO)'],
    ['Jakarta (CGK)', 'Makassar (UPG)'],
    ['Jakarta (CGK)', 'Balikpapan (BPN)'],
    ['Surabaya (SUB)', 'Bali (DPS)'],
    ['Surabaya (SUB)', 'Jakarta (CGK)'],
    ['Bali (DPS)', 'Jakarta (CGK)'],
    ['Yogyakarta (JOG)', 'Jakarta (CGK)'],
    ['Medan (KNO)', 'Jakarta (CGK)'],
    ['Makassar (UPG)', 'Jakarta (CGK)'],
];

// ===== UTILITY FUNCS =====
function randomInt(min, max) {
    return Math.floor(Math.random() * (max - min + 1)) + min;
}

function randomPrice(min, max) {
    // Round to nearest 50000
    const price = randomInt(min, max);
    return Math.round(price / 50000) * 50000;
}

function formatDate(date) {
    return date.toISOString().split('T')[0]; // YYYY-MM-DD
}

function generateFlightNumber(prefix) {
    return `${prefix}-${randomInt(100, 999)}`;
}

function generateSeatsForFlight(flightId, totalSeats) {
    const seats = [];
    // Business Class: Rows 1-3, seats A-D (4 per row = 12)
    const businessRows = 3;
    const businessCols = ['A', 'B', 'C', 'D'];
    for (let row = 1; row <= businessRows; row++) {
        for (const col of businessCols) {
            seats.push([flightId, `${row}${col}`, 'Business', false, null]);
        }
    }
    // Economy Class: fill remaining seats, rows 4+, seats A-F (6 per row)
    const businessTotal = businessRows * businessCols.length;
    const economyTotal = totalSeats - businessTotal;
    const economyCols = ['A', 'B', 'C', 'D', 'E', 'F'];
    const economyRows = Math.ceil(economyTotal / economyCols.length);
    let economyCount = 0;
    for (let row = businessRows + 1; row <= businessRows + economyRows && economyCount < economyTotal; row++) {
        for (const col of economyCols) {
            if (economyCount >= economyTotal) break;
            seats.push([flightId, `${row}${col}`, 'Economy', false, null]);
            economyCount++;
        }
    }
    return seats;
}

// ===== MAIN SEED =====
async function seed() {
    console.log('\n🌱 ============================================');
    console.log('   PringsTour Flight Seeder');
    console.log('   ============================================\n');

    try {
        // First ensure tables exist
        console.log('📋 Ensuring tables exist...');
        await db.query(`
            CREATE TABLE IF NOT EXISTS flights (
                id INT AUTO_INCREMENT PRIMARY KEY,
                origin VARCHAR(100) NOT NULL,
                destination VARCHAR(100) NOT NULL,
                departure_date DATE NOT NULL,
                departure_time TIME NOT NULL,
                price DECIMAL(12,2) NOT NULL,
                airline VARCHAR(100),
                flight_number VARCHAR(20),
                available_seats INT DEFAULT 180,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        `);

        await db.query(`
            CREATE TABLE IF NOT EXISTS seats (
                id INT AUTO_INCREMENT PRIMARY KEY,
                flight_id INT NOT NULL,
                seat_number VARCHAR(10) NOT NULL,
                seat_class ENUM('Business', 'Economy') DEFAULT 'Economy',
                is_occupied BOOLEAN DEFAULT FALSE,
                booking_id INT,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (flight_id) REFERENCES flights(id) ON DELETE CASCADE,
                UNIQUE KEY unique_seat (flight_id, seat_number)
            )
        `);

        await db.query(`
            CREATE TABLE IF NOT EXISTS bookings (
                id INT AUTO_INCREMENT PRIMARY KEY,
                user_id INT NOT NULL,
                flight_id INT NOT NULL,
                passengers INT DEFAULT 1,
                booking_status ENUM('pending', 'confirmed', 'cancelled') DEFAULT 'pending',
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (flight_id) REFERENCES flights(id) ON DELETE CASCADE
            )
        `);

        await db.query(`
            CREATE TABLE IF NOT EXISTS payments (
                id INT AUTO_INCREMENT PRIMARY KEY,
                booking_id INT NOT NULL,
                amount DECIMAL(12,2) NOT NULL,
                payment_method VARCHAR(50),
                payment_status ENUM('pending', 'completed', 'failed') DEFAULT 'pending',
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE CASCADE
            )
        `);

        await db.query(`
            CREATE TABLE IF NOT EXISTS notifications (
                id INT AUTO_INCREMENT PRIMARY KEY,
                user_id INT NOT NULL,
                transaction_id INT,
                title VARCHAR(200),
                message TEXT,
                is_read BOOLEAN DEFAULT FALSE,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        `);

        // Clear old flight + seat data
        console.log('🗑️  Clearing old flights & seats...');
        await db.query('DELETE FROM seats');
        await db.query('DELETE FROM flights');

        // Generate 7 months of flights starting from today
        const today = new Date();
        const endDate = new Date(today);
        endDate.setMonth(endDate.getMonth() + 7);

        const allFlights = [];
        let flightCount = 0;

        const currentDate = new Date(today);
        while (currentDate <= endDate) {
            const dateStr = formatDate(currentDate);
            const dayOfWeek = currentDate.getDay(); // 0=Sun, 6=Sat

            // Popular routes: 2-3 flights/day with different airlines
            for (const [origin, destination] of popularRoutes) {
                const flightsPerDay = dayOfWeek === 0 || dayOfWeek === 6 ? 3 : 2;
                const usedTimes = new Set();

                for (let f = 0; f < flightsPerDay; f++) {
                    const airlineIdx = randomInt(0, airlines.length - 1);
                    const airline = airlines[airlineIdx];

                    let timeIdx;
                    do {
                        timeIdx = randomInt(0, departureTimes.length - 1);
                    } while (usedTimes.has(timeIdx));
                    usedTimes.add(timeIdx);

                    allFlights.push([
                        origin,
                        destination,
                        dateStr,
                        departureTimes[timeIdx],
                        randomPrice(airline.minPrice, airline.maxPrice),
                        airline.name,
                        generateFlightNumber(airline.prefix),
                        airline.seats,
                    ]);
                    flightCount++;
                }
            }

            // Secondary routes: 1 flight/day on ~30% of non-popular pairs
            const secondaryPairs = [];
            for (let i = 0; i < airports.length; i++) {
                for (let j = 0; j < airports.length; j++) {
                    if (i === j) continue;
                    const pair = [airports[i], airports[j]];
                    const isPopular = popularRoutes.some(
                        r => r[0] === pair[0] && r[1] === pair[1]
                    );
                    if (!isPopular && Math.random() < 0.08) {
                        secondaryPairs.push(pair);
                    }
                }
            }

            for (const [origin, destination] of secondaryPairs) {
                const airlineIdx = randomInt(0, airlines.length - 1);
                const airline = airlines[airlineIdx];
                const timeIdx = randomInt(0, departureTimes.length - 1);

                allFlights.push([
                    origin,
                    destination,
                    dateStr,
                    departureTimes[timeIdx],
                    randomPrice(airline.minPrice, airline.maxPrice),
                    airline.name,
                    generateFlightNumber(airline.prefix),
                    airline.seats,
                ]);
                flightCount++;
            }

            currentDate.setDate(currentDate.getDate() + 1);
        }

        // Batch insert flights (500 at a time)
        console.log(`✈️  Inserting ${allFlights.length} flights...`);
        const BATCH_SIZE = 500;
        for (let i = 0; i < allFlights.length; i += BATCH_SIZE) {
            const batch = allFlights.slice(i, i + BATCH_SIZE);
            await db.query(
                `INSERT INTO flights (origin, destination, departure_date, departure_time, price, airline, flight_number, available_seats)
                 VALUES ?`,
                [batch]
            );
            process.stdout.write(`   ✅ ${Math.min(i + BATCH_SIZE, allFlights.length)}/${allFlights.length} flights inserted\r`);
        }
        console.log(`\n   ✅ All ${allFlights.length} flights inserted!`);

        // Get all flight IDs to generate seats
        console.log('💺 Generating seats for each flight...');
        const [insertedFlights] = await db.query('SELECT id, available_seats FROM flights');

        let seatCount = 0;
        const SEAT_BATCH = 200; // flights per batch
        for (let i = 0; i < insertedFlights.length; i += SEAT_BATCH) {
            const flightBatch = insertedFlights.slice(i, i + SEAT_BATCH);
            const allSeats = [];

            for (const flight of flightBatch) {
                const seats = generateSeatsForFlight(flight.id, flight.available_seats);
                allSeats.push(...seats);
            }

            if (allSeats.length > 0) {
                // Insert seats in sub-batches of 2000
                for (let s = 0; s < allSeats.length; s += 2000) {
                    const seatBatch = allSeats.slice(s, s + 2000);
                    await db.query(
                        `INSERT INTO seats (flight_id, seat_number, seat_class, is_occupied, booking_id)
                         VALUES ?`,
                        [seatBatch]
                    );
                }
                seatCount += allSeats.length;
            }

            process.stdout.write(`   💺 ${Math.min(i + SEAT_BATCH, insertedFlights.length)}/${insertedFlights.length} flights processed (${seatCount} seats)\r`);
        }

        console.log(`\n   ✅ ${seatCount} seats generated!`);

        // Summary
        console.log('\n🎉 ============================================');
        console.log('   SEEDING COMPLETE!');
        console.log('   ============================================');
        console.log(`   ✈️  Flights : ${allFlights.length}`);
        console.log(`   💺 Seats   : ${seatCount}`);
        console.log(`   📅 Range   : ${formatDate(today)} → ${formatDate(endDate)}`);
        console.log(`   🏙️  Airports: ${airports.length}`);
        console.log(`   🛫 Airlines: ${airlines.length}`);
        console.log('   ============================================\n');

    } catch (error) {
        console.error('❌ Seeding failed:', error.message);
        console.error(error);
    } finally {
        process.exit(0);
    }
}

seed();
