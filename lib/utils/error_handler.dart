import 'package:flutter/material.dart';

class ErrorHandler {
  // Show success toast message
  static void showSuccessToast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  // Show warning toast message
  static void showWarningToast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  // Show error toast message
  static void showErrorToast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  // Show fatal error dialog
  static void showFatalErrorDialog(BuildContext context, {
    required String title,
    required String message,
    String? buttonText,
    VoidCallback? onPressed,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title, style: TextStyle(color: Colors.red)),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              onPressed: onPressed ?? () => Navigator.of(context).pop(),
              child: Text(buttonText ?? 'OK'),
            ),
          ],
        );
      },
    );
  }

  // Handle API errors with appropriate UI feedback
  static void handleApiError(BuildContext context, dynamic error, {
    String? customMessage,
    bool showDialog = false,
  }) {
    final String message = customMessage ?? _getErrorMessage(error);
    
    if (showDialog) {
      showFatalErrorDialog(
        context,
        title: 'Error',
        message: message,
      );
    } else {
      showErrorToast(context, message);
    }
  }

  // Extract error message from various error types
  static String _getErrorMessage(dynamic error) {
    if (error is String) return error;
    if (error is Map<String, dynamic>) {
      return error['message'] ?? 'Terjadi kesalahan yang tidak diketahui';
    }
    if (error is Exception) {
      return error.toString().replaceFirst('Exception: ', '');
    }
    return 'Terjadi kesalahan yang tidak diketahui';
  }

  // Network error handler
  static void handleNetworkError(BuildContext context) {
    showFatalErrorDialog(
      context,
      title: 'Koneksi Error',
      message: 'Tidak dapat terhubung ke server. Pastikan koneksi internet Anda aktif.',
      buttonText: 'Coba Lagi',
      onPressed: () {
        Navigator.of(context).pop();
        // Add retry logic here if needed
      },
    );
  }

  // Validation error handler
  static void handleValidationError(BuildContext context, String field) {
    showWarningToast(context, 'Harap isi $field dengan benar');
  }

  // Success handler
  static void handleSuccess(BuildContext context, String message) {
    showSuccessToast(context, message);
  }
}