import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nailuxe/core/constants/api_constants.dart';
import 'package:nailuxe/core/network/auth_interceptor.dart';
import 'package:nailuxe/data/models/review_model.dart';

class ReviewService {
  final String baseUrl = ApiConstants.reviews;
  final http.Client _client = AuthInterceptor(http.Client());

  // CREATE REVIEW
  Future<ReviewModel> createReview(ReviewModel review) async {
    final response = await _client.post(
      Uri.parse(baseUrl),
      body: jsonEncode(review.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return ReviewModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Error creando review: ${response.body}");
    }
  }

  // GET PUBLIC REVIEWS
  Future<List<ReviewModel>> getPublicReviews() async {
    final response = await _client.get(Uri.parse("$baseUrl/public"));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => ReviewModel.fromJson(e)).toList();
    } else {
      throw Exception("Error obteniendo reviews públicas");
    }
  }

  // DELETE REVIEW
  Future<void> deleteReview(int id) async {
    final response = await _client.delete(Uri.parse("$baseUrl/$id"));

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception("Error eliminando review: ${response.body}");
    }
  }

  // UPLOAD IMAGE
  Future<String> uploadImage(String filePath) async {
    var request = http.MultipartRequest(
      "POST",
      Uri.parse("$baseUrl/upload-image"),
    );

    request.files.add(await http.MultipartFile.fromPath("file", filePath));

    final streamedResponse = await _client.send(request);
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return response.body; // path de la imagen
    } else {
      throw Exception("Error subiendo imagen de review");
    }
  }

  // CAN REVIEW VALIDATION
  Future<bool> canReview(int reservationId) async {
    final response = await _client.get(
      Uri.parse("$baseUrl/can-review/$reservationId"),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as bool;
    } else {
      throw Exception("Error validando si puede reseñar");
    }
  }
}
