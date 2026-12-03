import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FreyaApp());
}

class FreyaApp extends StatelessWidget {
  const FreyaApp({super.key});

  @override
  Widget build(BuildContext context) {
    const creamBg = Color(0xFFFBF8F5);
    const crimson = Color(0xFF9E1B24);
    const ink = Color(0xFF1A1817);

    return MaterialApp(
      title: 'Freya',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Plus Jakarta Sans',
        scaffoldBackgroundColor: creamBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: crimson,
          primary: crimson,
          surface: creamBg,
          onSurface: ink,
        ),
        textTheme: const TextTheme().apply(
          fontFamily: 'Plus Jakarta Sans',
          bodyColor: ink,
          displayColor: ink,
        ).copyWith(
          headlineMedium: const TextStyle(
            fontFamily: 'Playfair Display',
            color: ink,
            fontWeight: FontWeight.w700,
          ),
          titleLarge: const TextStyle(
            fontFamily: 'Playfair Display',
            color: ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}