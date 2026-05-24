import 'package:jwt_decoder/jwt_decoder.dart';

class JwtHelper {
  static Map<String, dynamic> decode(String token) {
    return JwtDecoder.decode(token);
  }

  static bool isExpired(String token) {
    return JwtDecoder.isExpired(token);
  }

  static String getRole(String token) {
    return JwtDecoder.decode(token)["role"] ?? "";
  }

  static int getUserId(String token) {
    return JwtDecoder.decode(token)["userId"] ?? 0;
  }
}
