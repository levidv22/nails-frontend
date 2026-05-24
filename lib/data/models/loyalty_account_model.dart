import 'dart:convert';

import 'user_model.dart';

LoyaltyAccountModel loyaltyAccountModelFromJson(String str) =>
    LoyaltyAccountModel.fromJson(json.decode(str));

String loyaltyAccountModelToJson(LoyaltyAccountModel data) =>
    json.encode(data.toJson());

class LoyaltyAccountModel {
  final int? id;
  final int completedReservations;
  final int currentProgress;
  final bool discountAvailable;
  final int discountPercentage;
  final UserModel? client;

  LoyaltyAccountModel({
    this.id,
    required this.completedReservations,
    required this.currentProgress,
    required this.discountAvailable,
    required this.discountPercentage,
    this.client,
  });

  factory LoyaltyAccountModel.fromJson(Map<String, dynamic> json) =>
      LoyaltyAccountModel(
        id: json["id"],
        completedReservations: json["completedReservations"] ?? 0,
        currentProgress: json["currentProgress"] ?? 0,
        discountAvailable: json["discountAvailable"] ?? false,
        discountPercentage: json["discountPercentage"] ?? 0,
        client: json["client"] != null
            ? UserModel.fromJson(json["client"])
            : null,
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "completedReservations": completedReservations,
    "currentProgress": currentProgress,
    "discountAvailable": discountAvailable,
    "discountPercentage": discountPercentage,
    "client": client?.toJson(),
  };
}
