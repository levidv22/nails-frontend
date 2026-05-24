import 'dart:convert';

import 'user_model.dart';

ScheduleExceptionModel scheduleExceptionModelFromJson(String str) =>
    ScheduleExceptionModel.fromJson(json.decode(str));

String scheduleExceptionModelToJson(ScheduleExceptionModel data) =>
    json.encode(data.toJson());

class ScheduleExceptionModel {
  final int? id;
  final String date;
  final String startTime;
  final String endTime;
  final String type;
  final String reason;
  final UserModel? admin;

  ScheduleExceptionModel({
    this.id,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.type,
    required this.reason,
    this.admin,
  });

  factory ScheduleExceptionModel.fromJson(Map<String, dynamic> json) =>
      ScheduleExceptionModel(
        id: json["id"],
        date: json["date"] ?? '',
        startTime: json["startTime"] ?? '',
        endTime: json["endTime"] ?? '',
        type: json["type"] ?? '',
        reason: json["reason"] ?? '',
        admin: json["admin"] != null ? UserModel.fromJson(json["admin"]) : null,
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "date": date,
    "startTime": startTime,
    "endTime": endTime,
    "type": type,
    "reason": reason,
    "admin": admin?.toJson(),
  };
}
