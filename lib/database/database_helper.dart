import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:pringstour/database/models/user_model.dart';
import 'package:pringstour/database/models/penumpang_model.dart';
import 'package:pringstour/database/models/booking_model.dart';

/// Database Helper untuk mengelola SQLite database
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  /// Mendapatkan instance database
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('pringstour.db');
    return _database!;
  }

  /// Inisialisasi database
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  /// Membuat tabel-tabel database
  Future<void> _createDB(Database db, int version) async {
    // Tabel Users
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_lengkap TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        no_handphone TEXT,
        tanggal_lahir TEXT,
        jenis_kelamin TEXT,
        created_at TEXT
      )
    ''');

    // Tabel Penumpang
    await db.execute('''
      CREATE TABLE penumpang (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        nama_lengkap TEXT NOT NULL,
        nik TEXT NOT NULL,
        jenis_kelamin TEXT NOT NULL,
        usia INTEGER NOT NULL,
        created_at TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    // Tabel Booking
    await db.execute('''
      CREATE TABLE bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        penumpang_id INTEGER,
        kota_asal TEXT NOT NULL,
        kota_tujuan TEXT NOT NULL,
        tanggal_pergi TEXT NOT NULL,
        tanggal_pulang TEXT,
        maskapai TEXT NOT NULL,
        jam_berangkat TEXT NOT NULL,
        jam_tiba TEXT NOT NULL,
        harga REAL NOT NULL,
        jumlah_penumpang INTEGER NOT NULL,
        metode_pembayaran TEXT NOT NULL,
        status_pembayaran TEXT DEFAULT 'pending',
        created_at TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (penumpang_id) REFERENCES penumpang (id)
      )
    ''');
  }

  // ==================== USER OPERATIONS ====================

  /// Insert user baru
  Future<int> insertUser(User user) async {
    final db = await database;
    final userMap = user.toMap();
    userMap['created_at'] = DateTime.now().toIso8601String();
    return await db.insert('users', userMap);
  }

  /// Get user by email (untuk login)
  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  /// Get user by ID
  Future<User?> getUserById(int id) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  /// Login user (cek email dan password)
  Future<User?> loginUser(String email, String password) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  /// Update user
  Future<int> updateUser(User user) async {
    final db = await database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  /// Get semua users
  Future<List<User>> getAllUsers() async {
    final db = await database;
    final result = await db.query('users');
    return result.map((map) => User.fromMap(map)).toList();
  }

  // ==================== PENUMPANG OPERATIONS ====================

  /// Insert penumpang baru
  Future<int> insertPenumpang(Penumpang penumpang) async {
    final db = await database;
    final penumpangMap = penumpang.toMap();
    penumpangMap['created_at'] = DateTime.now().toIso8601String();
    return await db.insert('penumpang', penumpangMap);
  }

  /// Get semua penumpang by user ID
  Future<List<Penumpang>> getPenumpangByUserId(int userId) async {
    final db = await database;
    final result = await db.query(
      'penumpang',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return result.map((map) => Penumpang.fromMap(map)).toList();
  }

  /// Get penumpang by ID
  Future<Penumpang?> getPenumpangById(int id) async {
    final db = await database;
    final maps = await db.query(
      'penumpang',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Penumpang.fromMap(maps.first);
    }
    return null;
  }

  /// Update penumpang
  Future<int> updatePenumpang(Penumpang penumpang) async {
    final db = await database;
    return await db.update(
      'penumpang',
      penumpang.toMap(),
      where: 'id = ?',
      whereArgs: [penumpang.id],
    );
  }

  /// Delete penumpang
  Future<int> deletePenumpang(int id) async {
    final db = await database;
    return await db.delete(
      'penumpang',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== BOOKING OPERATIONS ====================

  /// Insert booking baru
  Future<int> insertBooking(Booking booking) async {
    final db = await database;
    final bookingMap = booking.toMap();
    bookingMap['created_at'] = DateTime.now().toIso8601String();
    return await db.insert('bookings', bookingMap);
  }

  /// Get semua booking by user ID
  Future<List<Booking>> getBookingsByUserId(int userId) async {
    final db = await database;
    final result = await db.query(
      'bookings',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return result.map((map) => Booking.fromMap(map)).toList();
  }

  /// Get booking by ID
  Future<Booking?> getBookingById(int id) async {
    final db = await database;
    final maps = await db.query(
      'bookings',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Booking.fromMap(maps.first);
    }
    return null;
  }

  /// Update status pembayaran
  Future<int> updateBookingStatus(int id, String status) async {
    final db = await database;
    return await db.update(
      'bookings',
      {'status_pembayaran': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Get booking dengan status tertentu
  Future<List<Booking>> getBookingsByStatus(int userId, String status) async {
    final db = await database;
    final result = await db.query(
      'bookings',
      where: 'user_id = ? AND status_pembayaran = ?',
      whereArgs: [userId, status],
      orderBy: 'created_at DESC',
    );
    return result.map((map) => Booking.fromMap(map)).toList();
  }

  /// Get semua booking (untuk admin/debug)
  Future<List<Booking>> getAllBookings() async {
    final db = await database;
    final result = await db.query('bookings', orderBy: 'created_at DESC');
    return result.map((map) => Booking.fromMap(map)).toList();
  }

  /// Delete booking
  Future<int> deleteBooking(int id) async {
    final db = await database;
    return await db.delete(
      'bookings',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== UTILITY METHODS ====================

  /// Close database
  Future<void> close() async {
    final db = await database;
    db.close();
  }

  /// Delete all data (untuk testing/reset)
  Future<void> deleteAllData() async {
    final db = await database;
    await db.delete('bookings');
    await db.delete('penumpang');
    await db.delete('users');
  }
}
