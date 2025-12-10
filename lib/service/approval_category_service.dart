import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api.dart';

class ApprovalCategoryService {
  Future<Map<String, dynamic>?> fetchApprovalOverview() async {
    try { 
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token == null || token.isEmpty) return null;

      final startDate = DateTime(DateTime.now().year, 1, 1);
      final endDate = DateTime(DateTime.now().year, 12, 31);

      final url =
          '${Api.baseUrl}/api/ADMIN/ApiApproval/v1/FGetOverview?startDate=${startDate.toIso8601String().split('T')[0]}&endDate=${endDate.toIso8601String().split('T')[0]}';

      final response = await http.get(
        Uri.parse(url),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }
}
