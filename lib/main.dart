import 'package:flutter/material.dart';
import 'package:simas_mobile/app/theme/app_theme.dart';
import 'package:simas_mobile/features/auth/presentation/pages/onboarding_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SIMAS',
      theme: AppTheme.lightTheme,
      home: const OnboardingPage(),
    );
  }
}
