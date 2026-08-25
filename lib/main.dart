import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const CalcElecApp());
}

/// Palette reprise du logo : bleu marine profond + accents violets/bleus,
/// avec le jaune du bouton "=" de la calculatrice comme couleur d'accent
/// pour les résultats.
class AppColors {
  static const background = Color(0xFF151E2C); // couleur exacte du logo
  static const surface = Color(0xFF1F2A3D);
  static const accent = Color(0xFF8B7CFF); // violet
  static const blue = Color(0xFF5BB8FF);
  static const green = Color(0xFF3ED9A6);
  static const orange = Color(0xFFFFA857);
  static const yellow = Color(0xFFF5C542); // jaune du bouton "="
}

class CalcElecApp extends StatelessWidget {
  const CalcElecApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculateurs Électriques',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.accent,
          brightness: Brightness.dark,
          surface: AppColors.surface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.white70),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
