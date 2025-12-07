import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api.dart';

class AuthService {
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final res = await http.post(
        Uri.parse(ApiConfig.login),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json", // ✅ WAJIB agar backend tahu format
        },
        body: jsonEncode({"email": email, "password": password}),
      );

      // Remove BOM if present
      String responseBody = res.body;
      if (responseBody.startsWith('\u{FEFF}')) {
        responseBody = responseBody.substring(1);
      }

      final data = jsonDecode(responseBody);
      print("Backend response: $data"); // Debug

      if (data["status"] == true) {
        // Handle nested data structure
        final userData = data["data"]["data"] ?? data["data"];
        return {
          "status": true,
          "token": userData["token"],
          "user": userData["user"],
        };
      } else {
        return {"status": false, "message": data["message"]};
      }
    } catch (e) {
      print("Login error: $e");
      return {"status": false, "message": "Terjadi kesalahan: $e"};
    }
  }
}
