import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nailuxe/core/constants/api_constants.dart';
import 'package:nailuxe/data/models/auth_response.dart';
import 'package:nailuxe/data/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class AuthService {
  final http.Client client;

  AuthService({http.Client? client}) : client = client ?? http.Client();

  Future<AuthResponse> login(String email, String password) async {
    final url = Uri.parse("${ApiConstants.auth}/login");

    final response = await client.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({"email": email.trim(), "password": password.trim()}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final auth = AuthResponse.fromJson(data);
      final token = auth.accessToken;
      print("TOKEN RECIBIDO => $token");

      if (token.isEmpty) {
        throw Exception("Token no recibido del backend");
      }

      // Decode JWT
      final decoded = JwtDecoder.decode(token);
      final role = decoded["role"] ?? "";
      final userId = decoded["userId"] ?? 0;
      final fullName = decoded["fullName"] ?? "";

      // Save session
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("accessToken", token);
      await prefs.setString("role", role);
      await prefs.setInt("userId", userId);
      await prefs.setString("fullName", fullName);

      return auth;
    } else {
      throw Exception("Login failed: ${response.body}");
    }
  }

  Future<UserModel> register(UserModel user) async {
    final url = Uri.parse("${ApiConstants.auth}/register");

    final response = await client.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(user.toJson()),
    );

    if (response.statusCode == 200) {
      return UserModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Register failed: ${response.body}");
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString("accessToken");

    try {
      if (token != null && token.isNotEmpty) {
        final url = Uri.parse("${ApiConstants.auth}/logout");

        await client.post(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        );
      }
    } catch (_) {
      // ignorar errores del backend
    }

    // SIEMPRE limpiar sesión local
    await prefs.clear();
  }

  Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("role");
  }

  Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt("userId");
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("accessToken");
  }

  Future<bool> isTokenValid() async {
    final token = await getToken();

    if (token == null) return false;
    if (JwtDecoder.isExpired(token)) return false;

    return true;
  }

  Future<bool> isAdmin() async {
    final role = await getRole();
    return role == "ADMIN";
  }

  Future<bool> isClient() async {
    final role = await getRole();
    return role == "CLIENT";
  }
}
