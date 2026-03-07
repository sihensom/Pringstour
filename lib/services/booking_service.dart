import 'api_service.dart';

/// Service untuk mengelola booking penerbangan
class BookingService {
  /// Get semua booking by user ID
  static Future<Map<String, dynamic>> getBookingsByUserId(int userId) async {
    return await ApiService.get('/bookings/user/$userId');
  }

  /// Get booking by ID
  static Future<Map<String, dynamic>> getBookingById(int id) async {
    return await ApiService.get('/bookings/$id');
  }

  /// Create booking baru
  static Future<Map<String, dynamic>> createBooking({
    required int userId,
    required int flightId,
    required int passengers,
  }) async {
    return await ApiService.post('/bookings', {
      'user_id': userId,
      'flight_id': flightId,
      'passengers': passengers,
    });
  }

  /// Update status booking
  static Future<Map<String, dynamic>> updateBookingStatus(
      int id, String status) async {
    return await ApiService.put('/bookings/$id/status', {
      'booking_status': status,
    });
  }

  /// Delete booking
  static Future<Map<String, dynamic>> deleteBooking(int id) async {
    return await ApiService.delete('/bookings/$id');
  }
}

/// Service untuk mengelola data penumpang
class PassengerService {
  /// Get penumpang by booking ID
  static Future<Map<String, dynamic>> getPassengersByBookingId(
      int bookingId) async {
    return await ApiService.get('/passengers/booking/$bookingId');
  }

  /// Add penumpang baru
  static Future<Map<String, dynamic>> addPassenger({
    required int bookingId,
    required String fullName,
    String? location,
    String? seatNumber,
  }) async {
    return await ApiService.post('/passengers', {
      'bookingId': bookingId,
      'fullName': fullName,
      'location': location,
      'seatNumber': seatNumber,
    });
  }

  /// Add multiple penumpang
  static Future<Map<String, dynamic>> addPassengersBulk({
    required int bookingId,
    required List<Map<String, dynamic>> passengers,
  }) async {
    return await ApiService.post('/passengers/bulk', {
      'bookingId': bookingId,
      'passengers': passengers,
    });
  }
}

/// Service untuk mengelola pembayaran
class PaymentService {
  /// Get payment by booking ID
  static Future<Map<String, dynamic>> getPaymentByBookingId(
      int bookingId) async {
    return await ApiService.get('/payments/booking/$bookingId');
  }

  /// Create payment baru
  static Future<Map<String, dynamic>> createPayment({
    required int bookingId,
    required double amount,
    required String paymentMethod,
  }) async {
    return await ApiService.post('/payments', {
      'bookingId': bookingId,
      'amount': amount,
      'paymentMethod': paymentMethod,
    });
  }

  /// Update status pembayaran
  static Future<Map<String, dynamic>> updatePaymentStatus(
      int id, String status) async {
    return await ApiService.put('/payments/\$id/status', {
      'status': status,
    });
  }
}
