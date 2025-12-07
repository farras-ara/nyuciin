import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api.dart';

class AdminService {
  /// Remove BOM from response if present
  static String _cleanBOM(String response) {
    if (response.startsWith('\u{FEFF}')) {
      return response.substring(1);
    }
    return response;
  }

  /// Get all admins
  Future<List<Map<String, dynamic>>> getAdmins({String? token}) async {
    try {
      final url = "${ApiConfig.baseUrl}admins";
      final headers = {
        "Accept": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      };
      final res = await http.get(Uri.parse(url), headers: headers);
      final data = jsonDecode(_cleanBOM(res.body));

      if (data["status"] == true) {
        final list = data["data"] as List<dynamic>;
        return list.cast<Map<String, dynamic>>();
      } else {
        throw Exception(data["message"] ?? "Failed to fetch admins");
      }
    } catch (e) {
      print("Error fetching admins: $e");
      return [];
    }
  }

  /// Create a new admin
  Future<bool> createAdmin({
    required String email,
    required String nama,
    required String password,
    String? alamat,
    String? noHp,
    String? token,
  }) async {
    try {
      final url = "${ApiConfig.baseUrl}admins";
      final headers = {
        "Content-Type": "application/json",
        "Accept": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      };
      final body = jsonEncode({
        "email": email,
        "nama": nama,
        "password": password,
        "alamat": alamat,
        "no_hp": noHp,
        "role": "admin", // Default role for new admins
      });

      final res = await http.post(Uri.parse(url), headers: headers, body: body);

      final data = jsonDecode(_cleanBOM(res.body));
      return data["status"] == true;
    } catch (e) {
      print("Error creating admin: $e");
      return false;
    }
  }

  /// Update admin
  Future<bool> updateAdmin({
    required int id,
    required String email,
    required String nama,
    String? alamat,
    String? noHp,
    String? token,
  }) async {
    try {
      final url = "${ApiConfig.baseUrl}admins/$id";
      final headers = {
        "Content-Type": "application/json",
        "Accept": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      };
      final body = jsonEncode({
        "email": email,
        "nama": nama,
        "alamat": alamat,
        "no_hp": noHp,
      });

      final res = await http.put(Uri.parse(url), headers: headers, body: body);

      final data = jsonDecode(_cleanBOM(res.body));
      return data["status"] == true;
    } catch (e) {
      print("Error updating admin: $e");
      return false;
    }
  }

  /// Delete admin
  Future<bool> deleteAdmin({required int id, String? token}) async {
    try {
      final url = "${ApiConfig.baseUrl}admins/$id";
      final headers = {
        "Accept": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      };

      final res = await http.delete(Uri.parse(url), headers: headers);
      final data = jsonDecode(_cleanBOM(res.body));
      return data["status"] == true;
    } catch (e) {
      print("Error deleting admin: $e");
      return false;
    }
  }
}
