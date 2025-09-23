import 'package:flutter/material.dart';
import 'features/auth/presentation/login_page.dart';


void main() {
  runApp(const LogisticaApp());
}


class LogisticaApp extends StatelessWidget {
  const LogisticaApp({super.key});


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Logística',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF006699)),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}