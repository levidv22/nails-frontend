import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthInterceptor extends http.BaseClient {
  final http.Client _client;

  AuthInterceptor(this._client);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken');

    request.headers['Accept'] = 'application/json';

    if (request is! http.MultipartRequest) {
      // Forzar Content-Type con la capitalización exacta
      request.headers['Content-Type'] = 'application/json';
    }

    print("TOKEN EN INTERCEPTOR => $token");
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    print("REQUEST => ${request.method} ${request.url}");
    print("HEADERS => ${request.headers}");

    return _client.send(request);
  }
}
