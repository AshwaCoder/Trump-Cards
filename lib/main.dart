import 'package:flutter/material.dart';
import 'package:trump_cards_clash/screens/home_screen.dart';

void main() => runApp(const TrumpCardGameApp());

class TrumpCardGameApp extends StatelessWidget {
  const TrumpCardGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WWF Trump Cards',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0B10),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFFB300),
          secondary: Color(0xFF40C4FF),
          surface: Color(0xFF141622),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF12141E),
          elevation: 0,
          foregroundColor: Colors.white,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
