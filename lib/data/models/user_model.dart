import 'dart:convert';

UserModel userModelFromJson(String str) => UserModel.fromJson(json.decode(str));

String userModelToJson(UserModel data) => json.encode(data.toJson());

class UserModel {
  final int? id;
  final String fullName;
  final String phone;
  final String email;
  final String? password;
  final String? profileImage;
  final String role;
  final bool? active;
  final String? createdAt;

  UserModel({
    this.id,
    required this.fullName,
    required this.phone,
    required this.email,
    this.password,
    this.profileImage,
    required this.role,
    this.active,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json["id"],
    fullName: json["fullName"] ?? '',
    phone: json["phone"] ?? '',
    email: json["email"] ?? '',
    password: json["password"],
    profileImage: json["profileImage"],
    role: json["role"] ?? 'CLIENT',
    active: json["active"] ?? true,
    createdAt: json["createdAt"],
  );

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      "id": id,
      "fullName": fullName,
      "phone": phone,
      "email": email,
      "profileImage": profileImage,
      "role": role,
      "active": active,
      "createdAt": createdAt,
    };

    if (password != null) {
      data["password"] = password;
    }

    return data;
  }
}
