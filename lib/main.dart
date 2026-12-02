import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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

    final baseText = GoogleFonts.plusJakartaSansTextTheme();

    return MaterialApp(
      title: 'Freya',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: creamBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: crimson,
          primary: crimson,
          surface: creamBg,
          onSurface: ink,
        ),
        textTheme: baseText.copyWith(
          headlineMedium: GoogleFonts.playfairDisplay(
            color: ink,
            fontWeight: FontWeight.w700,
          ),
          titleLarge: GoogleFonts.playfairDisplay(
            color: ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}