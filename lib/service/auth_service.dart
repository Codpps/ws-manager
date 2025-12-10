import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api.dart';

// Model User
class User {
  final String token;
  final String userId;

  User({required this.token, required this.userId});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      token: json['token'] ?? '',
      userId: json['name'] ?? '', // API pakai 'name' untuk userId
    );
  }
}

class AuthService {
  // login
  Future<User?> login(String userId, String password) async {
    try {
      final response = await http.post(
        Uri.parse(Api.login),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({
          "UserID": userId,
          "password": password,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);

        if (body["success"] == true && body["data"] != null) {
          final user = User.fromJson(body["data"]);

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString("token", user.token);
          await prefs.setString("userId", user.userId);

          return user;
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token") != null;
  }

  Future<User?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");
    final userId = prefs.getString("userId");

    if (token != null && userId != null) {
      return User(token: token, userId: userId);
    }
    return null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
