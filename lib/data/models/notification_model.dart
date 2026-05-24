import 'dart:convert';

import 'user_model.dart';

NotificationModel notificationModelFromJson(String str) =>
    NotificationModel.fromJson(json.decode(str));

String notificationModelToJson(NotificationModel data) =>
    json.encode(data.toJson());

class NotificationModel {
  final int? id;
  final String type;
  final String title;
  final String message;
  final bool sent;
  final String? createdAt;

  final UserModel? user;

  NotificationModel({
    this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.sent,
    this.createdAt,
    this.user,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      NotificationModel(
        id: json["id"],
        type: json["type"] ?? '',
        title: json["title"] ?? '',
        message: json["message"] ?? '',
        sent: json["sent"] ?? false,
        createdAt: json["createdAt"],
        user: json["user"] != null ? UserModel.fromJson(json["user"]) : null,
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "type": type,
    "title": title,
    "message": message,
    "sent": sent,
    "createdAt": createdAt,
    "user": user?.toJson(),
  };
}
