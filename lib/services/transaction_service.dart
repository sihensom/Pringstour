import 'package:pringstour/services/api_service.dart';

/// Service untuk mengelola Transaction data
class TransactionService {
  /// Get user transactions
  static Future<Map<String, dynamic>> getUserTransactions(int userId) async {
    return await ApiService.get('/transactions/user/$userId');
  }

  /// Get transaction detail
  static Future<Map<String, dynamic>> getTransactionDetail(
      int transactionId) async {
    return await ApiService.get('/transactions/$transactionId');
  }

  /// Create transaction (usually auto-called by payment)
  static Future<Map<String, dynamic>> createTransaction({
    required int userId,
    required int bookingId,
    required int paymentId,
    required String transactionType,
    required double amount,
    required String status,
    String? description,
  }) async {
    return await ApiService.post('/transactions', {
      'userId': userId,
      'bookingId': bookingId,
      'paymentId': paymentId,
      'transactionType': transactionType,
      'amount': amount,
      'status': status,
      'description': description,
    });
  }
}
