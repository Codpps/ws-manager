import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api.dart';

class ProfileService {
  /// ============================================================
  /// CACHE PROFILE TO LOCAL STORAGE
  /// ============================================================
  Future<void> cacheProfileUpdate(Map<String, dynamic> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('cached_profile', json.encode(data));
    } catch (e) {
      // Ignore cache errors
    }
  }

  /// ============================================================
  /// GET CACHED PROFILE FROM LOCAL STORAGE
  /// ============================================================
  Future<Map<String, dynamic>?> getCachedProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString('cached_profile');
      if (cached != null) {
        return json.decode(cached);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// ============================================================
  /// GET USER PROFILE
  /// ============================================================
  Future<Map<String, dynamic>?> getProfile({bool forceRefresh = false}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        return await getCachedProfile();
      }

      // ✅ Cek cache dulu
      final cached = await getCachedProfile();

      // ✅ Tambahkan timestamp untuk cache busting
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final url = Uri.parse("${Api.profile}?lang=id&t=$timestamp");

      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          if (forceRefresh) 'Cache-Control': 'no-cache',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final Map<String, dynamic> jsonBody = json.decode(response.body);

        if (jsonBody['success'] == true && jsonBody['data'] != null) {
          final serverData = jsonBody['data'];

          // ✅ Merge dengan cached data (prioritas cached username & email)
          if (cached != null) {
            return {
              ...serverData,
              'username': cached['username'] ?? serverData['username'],
              'email': cached['email'] ?? serverData['email'],
            };
          }

          return serverData;
        }
      }

      // ✅ Fallback ke cache jika API gagal
      return await getCachedProfile();
    } on TimeoutException {
      // ✅ Return cache jika timeout
      return await getCachedProfile();
    } catch (e) {
      // ✅ Return cache jika error
      return await getCachedProfile();
    }
  }

  /// ============================================================
  /// UPDATE USER PROFILE
  /// ============================================================
  Future<Map<String, dynamic>?> updateProfile(
      String username, String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        return null;
      }

      if (username.isEmpty || email.isEmpty) {
        return null;
      }

      final url =
          Uri.parse("${Api.baseUrl}/api/ApiSetting/v1/FPostUpdateAccount");

      final bodyData = {
        'Username': username,
        'Email': email,
      };

      final response = await http
          .post(
            url,
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: json.encode(bodyData),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final jsonBody = json.decode(response.body);

        if (jsonBody['success'] == true) {
          // ✅ Kembalikan data yang sudah diupdate
          final updatedData = {
            'username': username,
            'email': email,
            'id': jsonBody['data']?['id'],
          };

          // ✅ Simpan ke local cache
          await cacheProfileUpdate(updatedData);

          return updatedData;
        }
      }

      return null;
    } on TimeoutException {
      return null;
    } catch (e) {
      return null;
    }
  }

  /// ============================================================
  /// LOGOUT USER
  /// ============================================================
  Future<bool> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      // Jika ada token, lakukan API call untuk logout
      if (token != null && token.isNotEmpty) {
        final url = Uri.parse("${Api.baseUrl}/api/Auth/v1/FPostLogout");
        
        try {
          await http
              .post(
                url,
                headers: {
                  'Authorization': 'Bearer $token',
                  'Content-Type': 'application/json',
                },
              )
              .timeout(const Duration(seconds: 3));
        } catch (e) {
          // Ignore API errors, focus on clearing local data
        }
      }

      // ✅ Hapus semua data lokal
      await _clearLocalData();
      return true;
    } on TimeoutException {
      // ✅ Jika timeout, tetap hapus data lokal
      await _clearLocalData();
      return true;
    } catch (e) {
      // ✅ Jika error, tetap hapus data lokal
      await _clearLocalData();
      return true;
    }
  }

  /// ============================================================
  /// CLEAR LOCAL DATA (PRIVATE METHOD)
  /// ============================================================
  Future<void> _clearLocalData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Hapus semua data yang terkait dengan user
      await prefs.remove('token');
      await prefs.remove('cached_profile');
      await prefs.remove('user_id');
      await prefs.remove('username');
      await prefs.remove('email');
      
    } catch (e) {
      // Ignore errors when clearing data
    }
  }
}