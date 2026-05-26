import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nailuxe/core/constants/api_constants.dart';
import 'package:nailuxe/core/network/auth_interceptor.dart';
import 'package:nailuxe/data/models/reservation_model.dart';
import 'package:nailuxe/data/models/reservation_history_model.dart';

class ReservationService {
  final String baseUrl = ApiConstants.reservations;
  final http.Client _client = AuthInterceptor(http.Client());

  // CREATE RESERVATION
  Future<ReservationModel> createReservation(
    ReservationModel reservation,
  ) async {
    final response = await _client.post(
      Uri.parse(baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(reservation.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return ReservationModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Error creando reserva: ${response.body}");
    }
  }

  // APPROVE RESERVATION
  Future<ReservationModel> approveReservation(int id, int adminId) async {
    final response = await _client.put(
      Uri.parse("$baseUrl/approve/$id?adminId=$adminId"),
    );

    if (response.statusCode == 200) {
      return ReservationModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Error aprobando reserva: ${response.body}");
    }
  }

  // REJECT RESERVATION
  Future<ReservationModel> rejectReservation(
    int id,
    int adminId,
    String reason,
  ) async {
    final response = await _client.put(
      Uri.parse(
        "$baseUrl/reject/$id?adminId=$adminId&reason=${Uri.encodeComponent(reason)}",
      ),
    );

    if (response.statusCode == 200) {
      return ReservationModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Error rechazando reserva: ${response.body}");
    }
  }

  // CANCEL RESERVATION
  Future<ReservationModel> cancelReservation(
    int id,
    int adminId,
    String reason,
  ) async {
    final response = await _client.put(
      Uri.parse(
        "$baseUrl/cancel/$id?adminId=$adminId&reason=${Uri.encodeComponent(reason)}",
      ),
    );

    if (response.statusCode == 200) {
      return ReservationModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Error cancelando reserva: ${response.body}");
    }
  }

  // COMPLETE RESERVATION
  Future<ReservationModel> completeReservation(int id, int adminId) async {
    final response = await _client.put(
      Uri.parse("$baseUrl/complete/$id?adminId=$adminId"),
    );

    if (response.statusCode == 200) {
      return ReservationModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Error completando reserva: ${response.body}");
    }
  }

  // GET PENDING RESERVATIONS
  Future<List<ReservationModel>> getPendingReservations() async {
    final response = await _client.get(Uri.parse("$baseUrl/pending"));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => ReservationModel.fromJson(e)).toList();
    } else {
      throw Exception("Error obteniendo pendientes: ${response.body}");
    }
  }

  // GET BY CLIENT
  Future<List<ReservationModel>> getByClient(int clientId) async {
    final response = await _client.get(Uri.parse("$baseUrl/client/$clientId"));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => ReservationModel.fromJson(e)).toList();
    } else {
      throw Exception("Error obteniendo reservas del cliente");
    }
  }

  // GET HISTORY
  Future<List<ReservationHistoryModel>> getHistory(int reservationId) async {
    final response = await _client.get(
      Uri.parse("$baseUrl/history/$reservationId"),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => ReservationHistoryModel.fromJson(e)).toList();
    } else {
      throw Exception("Error obteniendo historial");
    }
  }

  // GET AVAILABLE SLOTS
  Future<List<String>> getSlots(DateTime date, int serviceId) async {
    final formattedDate = date.toIso8601String().split("T")[0];

    final response = await _client.get(
      Uri.parse("$baseUrl/slots?date=$formattedDate&serviceId=$serviceId"),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => e.toString()).toList();
    } else {
      throw Exception("Error obteniendo slots");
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
      return response.body;
    } else {
      throw Exception("Error subiendo imagen");
    }
  }

  // DELETE IMAGE
  Future<void> deleteImage(String path) async {
    final response = await _client.delete(
      Uri.parse("$baseUrl/delete-image?path=${Uri.encodeComponent(path)}"),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception("Error eliminando imagen");
    }
  }
}
