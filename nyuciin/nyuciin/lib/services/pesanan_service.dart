import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api.dart';

class PesananService {
  /// Create a new order. Returns decoded response map or throws.
  Future<Map<String, dynamic>> createOrder({
    required int userId,
    required int laundryId,
    required int layananId,
    required int jumlah,
    required String paymentMethod, // "online" or "offline"
  }) async {
    final uri = Uri.parse(ApiConfig.buatPesanan);
    final body = jsonEncode({
      'user_id': userId,
      'laundry_id': laundryId,
      'layanan_id': layananId,
      'jumlah': jumlah,
      'payment_method': paymentMethod,
    });

    print('PesananService.createOrder - URI: $uri');
    print('PesananService.createOrder - Request body: $body');
    print('PesananService.createOrder - userId: $userId');

    final res = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: body,
    );

    print('PesananService.createOrder - Response status: ${res.statusCode}');
    print('PesananService.createOrder - Response body: ${res.body}');
    final data = jsonDecode(res.body);
    return Map<String, dynamic>.from(data);
  }

  /// Fetch order status list for a user.
  Future<List<dynamic>> getStatus(int userId) async {
    // Try both possible query parameter formats
    final uri = Uri.parse('${ApiConfig.statusPesanan}?user_id=$userId');
    print('PesananService.getStatus - fetching from: $uri');
    print('PesananService.getStatus - userId: $userId');
    final res = await http.get(uri);
    print('PesananService.getStatus - response status: ${res.statusCode}');
    final data = jsonDecode(res.body);
    print('PesananService.getStatus - response data: $data');
    if (data is Map && data['status'] == true) {
      final orders = data['data'] ?? [];
      print(
        'PesananService.getStatus - found ${orders.length} orders for userId=$userId',
      );
      return orders;
    }
    print('PesananService.getStatus - status not true or data is not map');
    return [];
  }

  /// Attempt to pay an order via backend. If backend doesn't support endpoint,
  /// this method will throw on error and caller may fallback to simulated success.
  Future<Map<String, dynamic>> payOrder(int orderId, String method) async {
    // Try a sensible endpoint. Backend may not implement; callers should handle errors.
    final uri = Uri.parse('${ApiConfig.baseUrl}bayar');
    final res = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'order_id': orderId, 'method': method}),
    );

    final data = jsonDecode(res.body);
    return Map<String, dynamic>.from(data);
  }

  /// Fetch all orders (admin view). If backend supports `status` without user_id, it will return all orders.
  Future<List<dynamic>> getAllOrders() async {
    final uri = Uri.parse('${ApiConfig.statusPesanan}');
    print('PesananService.getAllOrders - fetching from: $uri');
    final res = await http.get(uri);
    if (res.statusCode != 200) return [];
    final data = jsonDecode(res.body);
    if (data is Map && data['status'] == true) {
      return data['data'] ?? [];
    }
    return [];
  }
}
