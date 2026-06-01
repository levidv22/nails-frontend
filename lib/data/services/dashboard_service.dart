import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nailuxe/core/constants/api_constants.dart';
import 'package:nailuxe/core/network/auth_interceptor.dart';
import 'package:nailuxe/core/utils/dashboard_summary_model.dart';
import 'package:nailuxe/core/utils/icome_model.dart';
import 'package:nailuxe/core/utils/top_service_model.dart';
import 'package:nailuxe/data/models/reservation_model.dart';

class DashboardService {
  final http.Client _client = AuthInterceptor(http.Client());

  Future<DashboardSummaryModel> getSummary() async {
    final response = await _client.get(
      Uri.parse("${ApiConstants.dashboard}/summary"),
    );

    if (response.statusCode == 200) {
      return DashboardSummaryModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw Exception("Error summary: ${response.body}");
  }

  Future<List<ReservationModel>> getTodayReservations() async {
    final response = await _client.get(
      Uri.parse("${ApiConstants.dashboard}/today-reservations"),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);

      return data
          .map((e) => ReservationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception("Error today reservations: ${response.body}");
  }

  Future<IncomeModel> getIncome() async {
    final response = await _client.get(
      Uri.parse("${ApiConstants.dashboard}/income"),
    );

    if (response.statusCode == 200) {
      return IncomeModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw Exception("Error income: ${response.body}");
  }

  Future<List<TopServiceModel>> getTopServices() async {
    final response = await _client.get(
      Uri.parse("${ApiConstants.dashboard}/top-services"),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);

      return data
          .map((e) => TopServiceModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception("Error top services: ${response.body}");
  }
}
