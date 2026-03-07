import 'package:pringstour/services/api_service.dart';

/// Service untuk mengelola Payment data
class PaymentService {
  /// Create payment (enhanced with auto-transaction & notification)
  static Future<Map<String, dynamic>> createPayment({
    required int bookingId,
    required double amount,
    required String paymentMethod,
    required int userId,
  }) async {
    return await ApiService.post('/payments', {
      'bookingId': bookingId,
      'amount': amount,
      'paymentMethod': paymentMethod,
      'userId': userId,
    });
  }

  /// Get payment by ID
  static Future<Map<String, dynamic>> getPaymentById(int paymentId) async {
    return await ApiService.get('/payments/' + paymentId.toString());
  }

  /// Get payment by booking ID
  static Future<Map<String, dynamic>> getPaymentByBooking(int bookingId) async {
    return await ApiService.get('/payments/booking/' + bookingId.toString());
  }

  /// Update payment status
  static Future<Map<String, dynamic>> updatePaymentStatus({
    required int paymentId,
    required String status,
  }) async {
    return await ApiService.put('/payments/' + paymentId.toString() + '/status', {
      'status': status,
    });
  }
}