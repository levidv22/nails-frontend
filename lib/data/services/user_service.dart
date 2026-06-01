import 'dart:convert';
import 'dart:io';
import 'package:http_parser/http_parser.dart';
import 'package:http/http.dart' as http;
import 'package:nailuxe/core/constants/api_constants.dart';
import 'package:nailuxe/core/network/auth_interceptor.dart';
import 'package:nailuxe/data/models/user_model.dart';
import 'package:nailuxe/data/services/auth_service.dart';

class UserService {
  final String baseUrl = ApiConstants.users;

  final http.Client _client = AuthInterceptor(http.Client());

  // GET PROFILE
  Future<UserModel> getProfile(int userId) async {
    final response = await _client.get(
      Uri.parse("$baseUrl/profile?userId=$userId"),
    );

    if (response.statusCode == 200) {
      return UserModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Error obteniendo perfil: ${response.statusCode}");
    }
  }

  // SEARCH BY PHONE
  Future<UserModel> findByPhone(String phone) async {
    final response = await _client.get(
      Uri.parse("$baseUrl/search?phone=$phone"),
    );

    if (response.statusCode == 200) {
      return UserModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Error buscando usuario: ${response.statusCode}");
    }
  }

  // UPDATE PROFILE (MULTIPART)
  Future<UserModel> updateProfile({
    required int userId,
    required UserModel user,
    File? image,
  }) async {
    final request = http.MultipartRequest(
      "PUT",
      Uri.parse("$baseUrl/profile/$userId"),
    );

    // OBTENER TOKEN
    final token = await AuthService().getToken();

    // HEADERS
    request.headers.addAll({
      "Accept": "application/json",
      "Authorization": "Bearer $token",
    });

    // JSON USER
    request.files.add(
      http.MultipartFile.fromString(
        "user",
        jsonEncode(user.toJson()),
        contentType: MediaType("application", "json"),
      ),
    );

    // IMAGE
    if (image != null) {
      request.files.add(await http.MultipartFile.fromPath("image", image.path));
    }

    // SEND
    final streamedResponse = await request.send();

    final response = await http.Response.fromStream(streamedResponse);

    print("STATUS CODE: ${response.statusCode}");
    print("BODY: ${response.body}");

    if (response.statusCode == 200) {
      return UserModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Error actualizando perfil:\n${response.body}");
    }
  }
}
