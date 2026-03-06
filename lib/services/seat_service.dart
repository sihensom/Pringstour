import 'package:pringstour/services/api_service.dart';

/// Service untuk mengelola Seat data
class SeatService {
  /// Get all seats for a flight
  static Future<Map<String, dynamic>> getFlightSeats(int flightId) async {
    return await ApiService.get('/seats/flight/$flightId');
  }

  /// Book seats for a booking
  static Future<Map<String, dynamic>> bookSeats({
    required int flightId,
    required List<String> seatNumbers,
    required int bookingId,
  }) async {
    return await ApiService.post('/seats/book', {
      'flightId': flightId,
      'seatNumbers': seatNumbers,
      'bookingId': bookingId,
    });
  }

  /// Get seats for a booking
  static Future<Map<String, dynamic>> getBookingSeats(int bookingId) async {
    return await ApiService.get('/seats/booking/$bookingId');
  }

  /// Release seats (cancel booking)
  static Future<Map<String, dynamic>> releaseSeats(int bookingId) async {
    return await ApiService.post('/seats/release', {
      'bookingId': bookingId,
    });
  }
}
