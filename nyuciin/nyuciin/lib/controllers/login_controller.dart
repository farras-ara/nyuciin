import '../services/auth_service.dart';

class LoginController {
  final AuthService _authService = AuthService();

  /// Login and return a map with `role`, `user`, and `token` on success.
  /// Returns `null` when login fails.
  Future<Map<String, dynamic>?> login(String email, String password) async {
    final res = await _authService.login(email, password);

    if (res["status"] == true) {
      final user = res["user"];
      final token = res["token"];
      return {"role": user["role"], "user": user, "token": token};
    } else {
      return null; // login gagal
    }
  }
}
