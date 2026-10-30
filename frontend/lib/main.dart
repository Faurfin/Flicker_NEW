import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'onboarding_screen.dart';
import 'features/auth/ui/login_screen.dart';
import 'features/home/ui/main_screen.dart';
import 'features/home/ui/qr_screen.dart';
import 'features/profile/ui/my_profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final isFirstLaunch = prefs.getBool('isFirstLaunch') ?? true;

  runApp(FlickerApp(isFirstLaunch: isFirstLaunch));
}

class FlickerApp extends StatelessWidget {
  final bool isFirstLaunch;

  const FlickerApp({super.key, required this.isFirstLaunch});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flicker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        useMaterial3: true,
      ),
      home: isFirstLaunch ? const OnboardingScreen() : const LoginScreen(),
      routes: {
        '/main': (context) => const MainScreen(initialIndex: 0),
        '/search': (context) => const MainScreen(initialIndex: 1),
        '/chats': (context) => const MainScreen(initialIndex: 3),
        '/my-profile': (context) => const MainScreen(initialIndex: 4),
        '/qr': (context) => const QrScreen(),
      },
    );
  }
}