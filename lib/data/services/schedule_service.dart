import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nailuxe/core/constants/api_constants.dart';
import 'package:nailuxe/core/network/auth_interceptor.dart';
import 'package:nailuxe/data/models/weekly_schedule_model.dart';
import 'package:nailuxe/data/models/schedule_exception_model.dart';

class ScheduleService {
  final String baseUrl = ApiConstants.schedules;
  final http.Client _client = AuthInterceptor(http.Client());

  // WEEKLY SCHEDULE
  // CREATE weekly schedule
  Future<WeeklyScheduleModel> createWeeklySchedule(
    WeeklyScheduleModel schedule,
  ) async {
    final response = await _client.post(
      Uri.parse("$baseUrl/weekly"),
      body: jsonEncode(schedule.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return WeeklyScheduleModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Error creando horario semanal: ${response.body}");
    }
  }

  // UPDATE weekly schedule
  Future<WeeklyScheduleModel> updateWeeklySchedule(
    int id,
    WeeklyScheduleModel schedule,
  ) async {
    final response = await _client.put(
      Uri.parse("$baseUrl/weekly/$id"),
      body: jsonEncode(schedule.toJson()),
    );

    if (response.statusCode == 200) {
      return WeeklyScheduleModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Error actualizando horario semanal: ${response.body}");
    }
  }

  // DELETE (disable) weekly schedule
  Future<void> disableWeeklySchedule(int id) async {
    final response = await _client.delete(Uri.parse("$baseUrl/weekly/$id"));

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception("Error eliminando horario semanal");
    }
  }

  // GET schedules by day
  Future<List<WeeklyScheduleModel>> getSchedulesByDay(String dayOfWeek) async {
    final response = await _client.get(
      Uri.parse("$baseUrl/weekly?dayOfWeek=$dayOfWeek"),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => WeeklyScheduleModel.fromJson(e)).toList();
    } else {
      throw Exception("Error obteniendo horarios semanales");
    }
  }

  // EXCEPTIONS
  // BLOCK exception
  Future<ScheduleExceptionModel> createBlockException(
    ScheduleExceptionModel exception,
  ) async {
    final response = await _client.post(
      Uri.parse("$baseUrl/exceptions/block"),
      body: jsonEncode(exception.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return ScheduleExceptionModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Error creando bloqueo: ${response.body}");
    }
  }

  // CUSTOM AVAILABLE exception
  Future<ScheduleExceptionModel> createCustomAvailableException(
    ScheduleExceptionModel exception,
  ) async {
    final response = await _client.post(
      Uri.parse("$baseUrl/exceptions/available"),
      body: jsonEncode(exception.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return ScheduleExceptionModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Error creando disponibilidad custom: ${response.body}");
    }
  }

  // DELETE exception
  Future<void> deleteException(int id) async {
    final response = await _client.delete(Uri.parse("$baseUrl/exceptions/$id"));

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception("Error eliminando excepción");
    }
  }
}
