import 'package:flutter/material.dart';
import 'package:ws_manager/screen/home.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // hilangkan banner debug
      theme: ThemeData(
        fontFamily: 'Inter', // pasang font Inter dari pubspec.yaml
        scaffoldBackgroundColor: const Color(0xFFFAFAFA), // putih agak soft
      ),
      home: const HomeScreen(),
    );
  }
}
