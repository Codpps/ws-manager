import 'package:flutter/material.dart';
import 'package:ws_manager/screen/home.dart';
import 'package:ws_manager/screen/list_documents.dart';
import 'package:ws_manager/screen/login.dart';
import 'package:ws_manager/screen/realtime_screen.dart';
import 'package:ws_manager/screen/splash.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Inter',
        scaffoldBackgroundColor: const Color(0xFFFAFAFA),
      ),
      home: SplashScreen(),
    );
  }
}
