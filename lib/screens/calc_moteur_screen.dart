import 'dart:math';
import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/calc_widgets.dart';

class CalcMoteurScreen extends StatefulWidget {
  const CalcMoteurScreen({super.key});
  @override
  State<CalcMoteurScreen> createState() => _CalcMoteurScreenState();
}

class _CalcMoteurScreenState extends State<CalcMoteurScreen> {
  final _p = TextEditingController(); // puissance utile en kW
  final _u = TextEditingController(text: "400");
  final _cos = TextEditingController(text: "0.85");
  final _rendement = TextEditingController(text: "0.90");
  int _phase = 1; // 0 mono, 1 tri (les moteurs industriels sont souvent tri)
  static const color = AppColors.orange;

  @override
  void dispose() {
    _p.dispose();
    _u.dispose();
    _cos.dispose();
    _rendement.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = parseField(_p);
    final u = parseField(_u) ?? 400;
    final cos = parseField(_cos) ?? 0.85;
    final rendement = parseField(_rendement) ?? 0.9;

    String? error;
    if (p != null && p < 0) {
      error = "La puissance utile (P) ne peut pas être négative.";
    } else if (u <= 0) {
      error = "La tension (U) doit être strictement positive.";
    } else if (cos <= 0 || cos > 1) {
      error = "Le facteur de puissance (cos φ) doit être compris entre 0 (exclu) et 1.";
    } else if (rendement <= 0 || rendement > 1) {
      error = "Le rendement (η) doit être compris entre 0 (exclu) et 1 (soit 0 à 100%).";
    }

    double? inCourant;
    double? pAbsorbee;
    if (error == null && p != null && u != 0 && cos != 0 && rendement != 0) {
      final pW = p * 1000;
      pAbsorbee = pW / rendement;
      inCourant = _phase == 0
          ? pAbsorbee / (u * cos)
          : pAbsorbee / (sqrt(3) * u * cos);
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Dimensionnement moteur")),
      body: ResponsiveCalcBody(
        children: [
          InfoBanner(
            text: _phase == 0
                ? "Monophasé : In = P / (η × U × cos φ)"
                : "Triphasé : In = P / (η × √3 × U × cos φ)  — P = puissance utile (sur l'arbre)",
            color: color,
          ),
          CalcSegmented(
            label: "Alimentation du moteur",
            options: const ["Monophasé", "Triphasé"],
            selected: _phase,
            color: color,
            onChanged: (v) => setState(() => _phase = v),
          ),
          CalcField(label: "Puissance utile (P)", unit: "kW", controller: _p, color: color, onChanged: () => setState(() {})),
          CalcField(label: "Tension (U)", unit: "V", controller: _u, color: color, onChanged: () => setState(() {})),
          CalcField(label: "Facteur de puissance (cos φ)", unit: "", controller: _cos, color: color, onChanged: () => setState(() {})),
          CalcField(label: "Rendement (η)", unit: "", controller: _rendement, color: color, onChanged: () => setState(() {})),
          const SizedBox(height: 8),
          if (error != null) ErrorBanner(text: error),
          if (inCourant != null) ...[
            ResultCard(label: "Courant nominal (In)", value: "${fmt(inCourant)} A", color: color, primary: true),
            ResultCard(label: "Puissance absorbée (réseau)", value: "${fmt(pAbsorbee! / 1000, decimals: 2)} kW", color: color),
            ResultCard(label: "Courant de démarrage estimé (≈6-8×In)", value: "${fmt(inCourant * 6)} – ${fmt(inCourant * 8)} A", color: AppColors.yellow),
          ],
        ],
      ),
    );
  }
}