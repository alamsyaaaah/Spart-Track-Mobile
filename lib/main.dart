
import 'package:flutter/material.dart';
import 'features/auth/presentation/login_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SpartTrackApp());
}

class SpartTrackApp extends StatelessWidget {
  const SpartTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spart-Track',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF6B2C),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F8F8),
      ),
      home: const LoginPage(),
    );
  }
}
