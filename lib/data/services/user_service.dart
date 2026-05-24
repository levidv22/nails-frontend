import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:nailuxe/core/constants/api_constants.dart';
import 'package:nailuxe/core/network/auth_interceptor.dart';
import 'package:nailuxe/data/models/user_model.dart';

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

    request.headers['Accept'] = 'application/json';

    // JSON del usuario como string (porque backend usa @RequestPart("user"))
    request.fields["user"] = jsonEncode(user.toJson());

    if (image != null) {
      request.files.add(await http.MultipartFile.fromPath("image", image.path));
    }

    final response = await request.send();
    final respStr = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      return UserModel.fromJson(jsonDecode(respStr));
    } else {
      throw Exception("Error actualizando perfil: $respStr");
    }
  }
}
