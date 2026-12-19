import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/dashboard_screen.dart';

/// Har bir qurilma uchun bir marta yaratiladigan tasodifiy ID.
Future<String> loadUserId() async {
  final prefs = await SharedPreferences.getInstance();
  var id = prefs.getString('userId');
  if (id == null) {
    id = 'u_${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(1 << 31)}';
    await prefs.setString('userId', id);
  }
  return id;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final userId = await loadUserId();
  runApp(MyApp(userId: userId));
}

class MyApp extends StatelessWidget {
  final String userId;
  const MyApp({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MYOFFICE AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF0F1115),
      ),
      home: DashboardScreen(userId: userId),
    );
  }
}
