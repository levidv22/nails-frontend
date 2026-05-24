import 'dart:convert';

import 'reservation_model.dart';
import 'user_model.dart';

ReviewModel reviewModelFromJson(String str) =>
    ReviewModel.fromJson(json.decode(str));

String reviewModelToJson(ReviewModel data) => json.encode(data.toJson());

class ReviewModel {
  final int? id;
  final int rating;
  final String comment;
  final String? imageUrl;
  final String? createdAt;

  final ReservationModel? reservation;
  final UserModel? client;

  ReviewModel({
    this.id,
    required this.rating,
    required this.comment,
    this.imageUrl,
    this.createdAt,
    this.reservation,
    this.client,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) => ReviewModel(
    id: json["id"],
    rating: json["rating"] ?? 0,
    comment: json["comment"] ?? '',
    imageUrl: json["imageUrl"],
    createdAt: json["createdAt"],
    reservation: json["reservation"] != null
        ? ReservationModel.fromJson(json["reservation"])
        : null,
    client: json["client"] != null ? UserModel.fromJson(json["client"]) : null,
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "rating": rating,
    "comment": comment,
    "imageUrl": imageUrl,
    "createdAt": createdAt,
    "reservation": reservation?.toJson(),
    "client": client?.toJson(),
  };
}
