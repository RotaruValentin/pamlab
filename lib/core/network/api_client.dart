import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiClient {
  final http.Client httpClient;

  ApiClient({http.Client? client}) : httpClient = client ?? http.Client();

  Future<Map<String, dynamic>> getJson(String url) async {
    try {
      final response = await httpClient
          .get(Uri.parse(url), headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 60));

      if (response.statusCode == 200) {
        return json.decode(utf8.decode(response.bodyBytes))
            as Map<String, dynamic>;
      } else {
        throw Exception(
          'Serverul a răspuns cu codul de eroare HTTP ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Eroare de conexiune HTTP: $e');
    }
  }
}
