import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nailuxe/core/constants/api_constants.dart';
import 'package:nailuxe/core/network/auth_interceptor.dart';

class DashboardService {
  final http.Client _client = AuthInterceptor(http.Client());

  /// RESUMEN GENERAL
  Future<Map<String, dynamic>> getSummary() async {
    final response = await _client.get(
      Uri.parse("${ApiConstants.dashboard}/summary"),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception("Error obteniendo summary: ${response.body}");
    }
  }

  /// RESERVAS DE HOY
  Future<List<dynamic>> getTodayReservations() async {
    final response = await _client.get(
      Uri.parse("${ApiConstants.dashboard}/today-reservations"),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      throw Exception("Error obteniendo reservas de hoy: ${response.body}");
    }
  }

  /// INGRESOS
  Future<Map<String, dynamic>> getIncome() async {
    final response = await _client.get(
      Uri.parse("${ApiConstants.dashboard}/income"),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception("Error obteniendo income: ${response.body}");
    }
  }

  /// TOP SERVICIOS
  Future<List<Map<String, dynamic>>> getTopServices() async {
    final response = await _client.get(
      Uri.parse("${ApiConstants.dashboard}/top-services"),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((e) => e as Map<String, dynamic>).toList();
    } else {
      throw Exception("Error obteniendo top services: ${response.body}");
    }
  }
}
