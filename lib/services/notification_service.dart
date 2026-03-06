import 'package:pringstour/services/api_service.dart';

/// Service untuk mengelola Notification data
class NotificationService {
  /// Get user notifications
  static Future<Map<String, dynamic>> getUserNotifications(
    int userId, {
    bool unreadOnly = false,
  }) async {
    final queryParam = unreadOnly ? '?unreadOnly=true' : '';
    return await ApiService.get('/notifications/user/$userId$queryParam');
  }

  /// Mark notification as read
  static Future<Map<String, dynamic>> markAsRead(int notificationId) async {
    return await ApiService.put('/notifications/$notificationId/read', {});
  }

  /// Mark all notifications as read
  static Future<Map<String, dynamic>> markAllAsRead(int userId) async {
    return await ApiService.put('/notifications/user/$userId/read-all', {});
  }

  /// Create notification (usually auto-called by transaction)
  static Future<Map<String, dynamic>> createNotification({
    required int userId,
    int? transactionId,
    required String title,
    required String message,
  }) async {
    return await ApiService.post('/notifications', {
      'userId': userId,
      'transactionId': transactionId,
      'title': title,
      'message': message,
    });
  }
}
