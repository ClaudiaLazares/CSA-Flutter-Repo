import 'package:flutter/material.dart';
import 'core/config/service_locator.dart';
import 'features/auth/presentation/login_page.dart';


void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setupLocator();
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