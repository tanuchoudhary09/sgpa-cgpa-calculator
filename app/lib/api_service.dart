import 'dart:convert';

import 'package:http/http.dart' as http;

const String baseUrl = 'http://127.0.0.1:8000';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
}

String _errorMessage(String body) {
  try {
    final data = jsonDecode(body);
    return data['detail'][0]['msg'].toString();
  } catch (e) {
    return 'The server rejected the input.';
  }
}

Future<Map<String, dynamic>> postToApi(
  String path,
  Map<String, dynamic> body,
) async {
  final http.Response response;

  try {
    response = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
  } catch (e) {
    throw ApiException('Could not reach the server. Is the backend running?');
  }

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  }
  throw ApiException(_errorMessage(response.body));
}
