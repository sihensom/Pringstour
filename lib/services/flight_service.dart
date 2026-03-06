import 'api_service.dart';

/// Service untuk mengelola data penerbangan
class FlightService {
  /// Get semua penerbangan
  static Future<Map<String, dynamic>> getAllFlights() async {
    return await ApiService.get('/flights');
  }

  /// Search penerbangan dengan filter
  static Future<Map<String, dynamic>> searchFlights({
    String? origin,
    String? destination,
    String? date,
  }) async {
    String endpoint = '/flights?';
    List<String> params = [];

    if (origin != null) params.add('origin=$origin');
    if (destination != null) params.add('destination=$destination');
    if (date != null) params.add('date=$date');

    endpoint += params.join('&');
    return await ApiService.get(endpoint);
  }

  /// Get penerbangan by ID
  static Future<Map<String, dynamic>> getFlightById(int id) async {
    return await ApiService.get('/flights/$id');
  }

  /// Create penerbangan baru (admin)
  static Future<Map<String, dynamic>> createFlight({
    required String origin,
    required String destination,
    required String departureDate,
    required String departureTime,
    required double price,
  }) async {
    return await ApiService.post('/flights', {
      'origin': origin,
      'destination': destination,
      'departure_date': departureDate,
      'departure_time': departureTime,
      'price': price,
    });
  }
}
