import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/calc_widgets.dart';

class CalcOhmScreen extends StatefulWidget {
  const CalcOhmScreen({super.key});
  @override
  State<CalcOhmScreen> createState() => _CalcOhmScreenState();
}

class _CalcOhmScreenState extends State<CalcOhmScreen> {
  final _u = TextEditingController();
  final _i = TextEditingController();
  final _r = TextEditingController();
  static const color = AppColors.blue;

  void _recalc() => setState(() {});

  @override
  void dispose() {
    _u.dispose();
    _i.dispose();
    _r.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final u = parseField(_u);
    final i = parseField(_i);
    final r = parseField(_r);

    String? error;
    if ((u != null && u < 0) || (i != null && i < 0) || (r != null && r < 0)) {
      error = "Les valeurs de U, I et R ne peuvent pas être négatives.";
    } else if (r != null && r == 0) {
      error = "La résistance (R) doit être strictement supérieure à 0.";
    }

    String? resultLabel;
    double? resultVal;
    String? resultUnit;
    double? power;

    // On calcule la grandeur manquante à partir des deux autres.
    if (error != null) {
      // Entrées invalides : on n'affiche aucun résultat.
    } else if (u == null && i != null && r != null) {
      resultLabel = "Tension U";
      resultVal = i * r;
      resultUnit = "V";
      power = resultVal * i;
    } else if (i == null && u != null && r != null && r != 0) {
      resultLabel = "Courant I";
      resultVal = u / r;
      resultUnit = "A";
      power = u * resultVal;
    } else if (r == null && u != null && i != null && i != 0) {
      resultLabel = "Résistance R";
      resultVal = u / i;
      resultUnit = "Ω";
      power = u * i;
    } else if (u != null && i != null && r != null) {
      resultLabel = "Vérification (U = R×I)";
      resultVal = r * i;
      resultUnit = "V (attendu : ${fmt(u)} V)";
      power = u * i;
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Loi d'Ohm")),
      body: ResponsiveCalcBody(
        children: [
          const InfoBanner(
            text: "Renseigne deux valeurs parmi U, I et R : la troisième se calcule "
                "automatiquement avec U = R × I.",
            color: color,
          ),
          CalcField(label: "Tension (U)", unit: "V", controller: _u, color: color, onChanged: _recalc),
          CalcField(label: "Courant (I)", unit: "A", controller: _i, color: color, onChanged: _recalc),
          CalcField(label: "Résistance (R)", unit: "Ω", controller: _r, color: color, onChanged: _recalc),
          const SizedBox(height: 8),
          if (error != null) ErrorBanner(text: error),
          if (resultLabel != null && resultVal != null)
            ResultCard(label: resultLabel, value: "${fmt(resultVal)} ${resultUnit!.split(' ').first}", color: color, primary: true),
          if (power != null)
            ResultCard(label: "Puissance dissipée (P = U × I)", value: "${fmt(power)} W", color: AppColors.yellow),
        ],
      ),
    );
  }
}