import 'dart:convert';

ReservationLocationModel reservationLocationModelFromJson(String str) =>
    ReservationLocationModel.fromJson(json.decode(str));

String reservationLocationModelToJson(ReservationLocationModel data) =>
    json.encode(data.toJson());

class ReservationLocationModel {
  final int? id;
  final double latitude;
  final double longitude;
  final String address;
  final String referenceText;

  ReservationLocationModel({
    this.id,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.referenceText,
  });

  factory ReservationLocationModel.fromJson(Map<String, dynamic> json) =>
      ReservationLocationModel(
        id: json["id"],
        latitude: (json["latitude"] as num?)?.toDouble() ?? 0.0,
        longitude: (json["longitude"] as num?)?.toDouble() ?? 0.0,
        address: json["address"] ?? '',
        referenceText: json["referenceText"] ?? '',
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "latitude": latitude,
    "longitude": longitude,
    "address": address,
    "referenceText": referenceText,
  };
}
