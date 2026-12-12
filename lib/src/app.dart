import 'package:flutter/material.dart';
import 'screens.dart';

class HisabApp extends StatelessWidget {
  const HisabApp({super.key});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF087A4B);
    return MaterialApp(
      title: 'দোকানের হিসাব',
      locale: const Locale('bn', 'BD'),
      supportedLocales: const [Locale('bn', 'BD'), Locale('en', 'US')],
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'NotoSansBengali',
        colorScheme: ColorScheme.fromSeed(seedColor: green, surface: const Color(0xFFF7FBF8)),
        scaffoldBackgroundColor: const Color(0xFFF7FBF8),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFF7FBF8), centerTitle: false),
        cardTheme: CardThemeData(
          color: Colors.white, elevation: 1, margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE2EAE5))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE2EAE5))),
        ),
      ),
      home: const MainShell(),
    );
  }
}
