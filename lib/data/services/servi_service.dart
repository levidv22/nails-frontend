import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:nailuxe/core/constants/api_constants.dart';
import 'package:nailuxe/core/network/auth_interceptor.dart';
import 'package:nailuxe/data/models/servi_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ServiService {
  final String baseUrl = ApiConstants.servi;

  final http.Client _client = AuthInterceptor(http.Client());

  // GET ACTIVE SERVICES
  Future<List<ServiModel>> getActiveServices() async {
    final response = await _client.get(Uri.parse("$baseUrl/active"));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => ServiModel.fromJson(e)).toList();
    } else {
      throw Exception("Error cargando servicios: ${response.statusCode}");
    }
  }

  // GET BY ID
  Future<ServiModel> getById(int id) async {
    final response = await _client.get(Uri.parse("$baseUrl/$id"));

    if (response.statusCode == 200) {
      return ServiModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Error obteniendo servicio: ${response.statusCode}");
    }
  }

  // CREATE SERVICE (MULTIPART)
  Future<ServiModel> createService({
    required String name,
    required String description,
    required int durationMinutes,
    required double basePrice,
    File? image,
  }) async {
    final request = http.MultipartRequest("POST", Uri.parse(baseUrl));

    // headers manuales (MultipartRequest NO usa AuthInterceptor)
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("accessToken");

    request.headers['Accept'] = 'application/json';
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    request.fields["name"] = name;
    request.fields["description"] = description;
    request.fields["durationMinutes"] = durationMinutes.toString();
    request.fields["basePrice"] = basePrice.toString();

    if (image != null) {
      request.files.add(await http.MultipartFile.fromPath("image", image.path));
    }

    final response = await request.send();
    final respStr = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      return ServiModel.fromJson(jsonDecode(respStr));
    } else {
      throw Exception("Error creando servicio: $respStr");
    }
  }

  // UPDATE SERVICE (MULTIPART)
  Future<ServiModel> updateService({
    required int id,
    required String name,
    required String description,
    required int durationMinutes,
    required double basePrice,
    File? image,
  }) async {
    final request = http.MultipartRequest("PUT", Uri.parse("$baseUrl/$id"));

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("accessToken");

    request.headers['Accept'] = 'application/json';
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    request.fields["name"] = name;
    request.fields["description"] = description;
    request.fields["durationMinutes"] = durationMinutes.toString();
    request.fields["basePrice"] = basePrice.toString();

    if (image != null) {
      request.files.add(await http.MultipartFile.fromPath("image", image.path));
    }

    final response = await request.send();
    final respStr = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      return ServiModel.fromJson(jsonDecode(respStr));
    } else {
      throw Exception("Error actualizando servicio: $respStr");
    }
  }

  // DELETE SERVICE
  Future<void> deleteService(int id) async {
    final response = await _client.delete(Uri.parse("$baseUrl/$id"));

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception("Error eliminando servicio: ${response.statusCode}");
    }
  }
}
