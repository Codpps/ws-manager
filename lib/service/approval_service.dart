import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api.dart';
import '../model/approval_model.dart';

class ApprovalService {
  Future<ApprovalResponse> getAllApprovals() async {
    // Pastikan endpoint-nya sesuai dengan API kamu
    final url = Uri.parse(Api.documents);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      // Cek token
      if (token == null || token.isEmpty) {
        return ApprovalResponse(
          success: false,
          message: 'Token tidak ditemukan. Silakan login ulang.',
        );
      }

      // Header untuk request
      final headers = {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

      // Kirim request GET
      final response = await http.get(url, headers: headers);

      // Cek response
      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        return ApprovalResponse.fromJson(body);
      } else if (response.statusCode == 401) {
        await prefs.remove('token');
        return ApprovalResponse(
          success: false,
          message: 'Token tidak valid. Silakan login ulang.',
        );
      } else {
        return ApprovalResponse(
          success: false,
          message: 'HTTP Error: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ApprovalResponse(
        success: false,
        message: 'Exception: $e',
      );
    }
  }
}
