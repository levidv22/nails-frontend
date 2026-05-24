import 'dart:convert';

ServiModel serviModelFromJson(String str) =>
    ServiModel.fromJson(json.decode(str));

String serviModelToJson(ServiModel data) => json.encode(data.toJson());

class ServiModel {
  final int? id;
  final String name;
  final String description;
  final int durationMinutes;
  final double basePrice;
  final String? image;
  final bool? active;
  final String? createdAt;

  ServiModel({
    this.id,
    required this.name,
    required this.description,
    required this.durationMinutes,
    required this.basePrice,
    this.image,
    this.active,
    this.createdAt,
  });

  factory ServiModel.fromJson(Map<String, dynamic> json) => ServiModel(
    id: json["id"],
    name: json["name"] ?? '',
    description: json["description"] ?? '',
    durationMinutes: json["durationMinutes"] ?? 0,
    basePrice: (json["basePrice"] ?? 0).toDouble(),
    image: json["image"],
    active: json["active"] ?? true,
    createdAt: json["createdAt"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "description": description,
    "durationMinutes": durationMinutes,
    "basePrice": basePrice,
    "image": image,
    "active": active,
    "createdAt": createdAt,
  };
}
