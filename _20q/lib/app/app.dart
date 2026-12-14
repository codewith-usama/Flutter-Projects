import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'router.dart';

class TwentyQApp extends StatelessWidget {
  const TwentyQApp({super.key});

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF17223B);
    const amber = Color(0xFFFFC857);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: '20Q',
      routerConfig: appRouter,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: ink,
          primary: ink,
          secondary: amber,
          surface: const Color(0xFFFFFBF2),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5EFE3),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          // Dark status bar icons on the light background.
          systemOverlayStyle: SystemUiOverlayStyle.dark,
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: -3,
            color: ink,
          ),
          headlineMedium: TextStyle(fontWeight: FontWeight.w800, color: ink),
          titleLarge: TextStyle(fontWeight: FontWeight.w700, color: ink),
          bodyLarge: TextStyle(height: 1.5, color: ink),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ),
      ),
    );
  }
}
