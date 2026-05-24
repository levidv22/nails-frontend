import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nailuxe/core/constants/api_constants.dart';
import 'package:nailuxe/core/network/auth_interceptor.dart';

class AvailabilityService {
  final http.Client _client = AuthInterceptor(http.Client());

  Future<Map<String, dynamic>> getAvailability({required String date}) async {
    final uri = Uri.parse("${ApiConstants.availability}/slots?date=$date");

    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Error obteniendo disponibilidad: ${response.body}");
    }
  }
}
