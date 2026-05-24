import 'dart:convert';

import 'user_model.dart';

WeeklyScheduleModel weeklyScheduleModelFromJson(String str) =>
    WeeklyScheduleModel.fromJson(json.decode(str));

String weeklyScheduleModelToJson(WeeklyScheduleModel data) =>
    json.encode(data.toJson());

class WeeklyScheduleModel {
  final int? id;
  final String dayOfWeek;
  final String startTime;
  final String endTime;
  final bool? active;
  final UserModel? admin;

  WeeklyScheduleModel({
    this.id,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.active,
    this.admin,
  });

  factory WeeklyScheduleModel.fromJson(Map<String, dynamic> json) =>
      WeeklyScheduleModel(
        id: json["id"],
        dayOfWeek: json["dayOfWeek"] ?? '',
        startTime: json["startTime"] ?? '',
        endTime: json["endTime"] ?? '',
        active: json["active"] ?? true,
        admin: json["admin"] != null ? UserModel.fromJson(json["admin"]) : null,
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "dayOfWeek": dayOfWeek,
    "startTime": startTime,
    "endTime": endTime,
    "active": active,
    "admin": admin?.toJson(),
  };
}
