import 'dart:convert';
import 'reservation_location_model.dart';
import 'servi_model.dart';
import 'user_model.dart';

ReservationModel reservationModelFromJson(String str) =>
    ReservationModel.fromJson(json.decode(str));

String reservationModelToJson(ReservationModel data) =>
    json.encode(data.toJson());

class ReservationModel {
  final int? id;
  final String reservationDate;
  final String startTime;
  final String endTime;
  final String status;
  final String serviceMode;

  final double basePrice;
  final double discountAmount;
  final double finalPrice;

  final String? rejectionReason;
  final String? cancellationReason;

  final bool? discountApplied;
  final String? createdAt;

  final UserModel? client;
  final ServiModel? servi;
  final ReservationLocationModel? location;

  ReservationModel({
    this.id,
    required this.reservationDate,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.serviceMode,
    required this.basePrice,
    required this.discountAmount,
    required this.finalPrice,
    this.rejectionReason,
    this.cancellationReason,
    this.discountApplied,
    this.createdAt,
    this.client,
    this.servi,
    this.location,
  });

  factory ReservationModel.fromJson(
    Map<String, dynamic> json,
  ) => ReservationModel(
    id: json["id"],
    reservationDate: json["reservationDate"] ?? '',
    startTime: json["startTime"] ?? '',
    endTime: json["endTime"] ?? '',
    status: json["status"] ?? 'PENDING',
    serviceMode: json["serviceMode"] ?? '',
    basePrice: (json["basePrice"] ?? 0).toDouble(),
    discountAmount: (json["discountAmount"] ?? 0).toDouble(),
    finalPrice: (json["finalPrice"] ?? 0).toDouble(),
    rejectionReason: json["rejectionReason"],
    cancellationReason: json["cancellationReason"],
    discountApplied: json["discountApplied"] ?? false,
    createdAt: json["createdAt"],
    client: json["client"] != null ? UserModel.fromJson(json["client"]) : null,
    servi: json["servi"] != null ? ServiModel.fromJson(json["servi"]) : null,
    location: json["location"] != null
        ? ReservationLocationModel.fromJson(json["location"])
        : null,
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "reservationDate": reservationDate,
    "startTime": startTime,
    "endTime": endTime,
    "status": status,
    "serviceMode": serviceMode,
    "basePrice": basePrice,
    "discountAmount": discountAmount,
    "finalPrice": finalPrice,
    "rejectionReason": rejectionReason,
    "cancellationReason": cancellationReason,
    "discountApplied": discountApplied,
    "createdAt": createdAt,
    "client": client?.toJson(),
    "servi": servi?.toJson(),
    "location": location?.toJson(),
  };
}
