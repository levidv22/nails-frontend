import 'dart:convert';

import 'reservation_model.dart';
import 'user_model.dart';

ReservationHistoryModel reservationHistoryModelFromJson(String str) =>
    ReservationHistoryModel.fromJson(json.decode(str));

String reservationHistoryModelToJson(ReservationHistoryModel data) =>
    json.encode(data.toJson());

class ReservationHistoryModel {
  final int? id;
  final String oldStatus;
  final String newStatus;
  final String? reason;
  final String? changedAt;

  final ReservationModel? reservation;
  final UserModel? changedBy;

  ReservationHistoryModel({
    this.id,
    required this.oldStatus,
    required this.newStatus,
    this.reason,
    this.changedAt,
    this.reservation,
    this.changedBy,
  });

  factory ReservationHistoryModel.fromJson(Map<String, dynamic> json) =>
      ReservationHistoryModel(
        id: json["id"],
        oldStatus: json["oldStatus"] ?? '',
        newStatus: json["newStatus"] ?? '',
        reason: json["reason"],
        changedAt: json["changedAt"],
        reservation: json["reservation"] != null
            ? ReservationModel.fromJson(json["reservation"])
            : null,
        changedBy: json["changedBy"] != null
            ? UserModel.fromJson(json["changedBy"])
            : null,
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "oldStatus": oldStatus,
    "newStatus": newStatus,
    "reason": reason,
    "changedAt": changedAt,
    "reservation": reservation?.toJson(),
    "changedBy": changedBy?.toJson(),
  };
}
