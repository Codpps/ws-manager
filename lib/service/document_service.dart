import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api.dart';

class DocumentService {
  Future<Map<String, dynamic>> getAllDocuments() async {
    final url = Uri.parse(Api.documents);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        return {
          'success': false,
          'message': 'Token tidak ditemukan. Silakan login ulang.'
        };
      }

      final headers = {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        return body;
      } else if (response.statusCode == 401) {
        await prefs.remove('token');
        return {
          'success': false,
          'message': 'Token tidak valid. Silakan login ulang.'
        };
      } else {
        return {
          'success': false,
          'message': 'HTTP Error: ${response.statusCode}',
          'body': response.body,
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Exception: $e',
      };
    }
  }
}
