import 'dart:math';
import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/calc_widgets.dart';

class CalcPuissanceScreen extends StatefulWidget {
  const CalcPuissanceScreen({super.key});
  @override
  State<CalcPuissanceScreen> createState() => _CalcPuissanceScreenState();
}

class _CalcPuissanceScreenState extends State<CalcPuissanceScreen> {
  final _u = TextEditingController(text: "230");
  final _i = TextEditingController();
  final _cos = TextEditingController(text: "1");
  int _phase = 0; // 0 = mono, 1 = tri
  static const color = AppColors.yellow;

  @override
  void dispose() {
    _u.dispose();
    _i.dispose();
    _cos.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final u = parseField(_u);
    final i = parseField(_i);
    final cos = parseField(_cos) ?? 1;

    String? error;
    if (u != null && u <= 0) {
      error = "La tension (U) doit être strictement positive.";
    } else if (i != null && i < 0) {
      error = "Le courant (I) ne peut pas être négatif.";
    } else if (cos <= 0 || cos > 1) {
      error = "Le facteur de puissance (cos φ) doit être compris entre 0 (exclu) et 1.";
    }

    double? p;
    if (error == null && u != null && i != null) {
      p = _phase == 0 ? u * i * cos : sqrt(3) * u * i * cos;
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Puissance électrique")),
      body: ResponsiveCalcBody(
        children: [
          InfoBanner(
            text: _phase == 0
                ? "Monophasé : P = U × I × cos φ"
                : "Triphasé : P = √3 × U × I × cos φ",
            color: color,
          ),
          CalcSegmented(
            label: "Type d'installation",
            options: const ["Monophasé", "Triphasé"],
            selected: _phase,
            color: color,
            onChanged: (v) => setState(() => _phase = v),
          ),
          CalcField(label: "Tension (U)", unit: "V", controller: _u, color: color, onChanged: () => setState(() {})),
          CalcField(label: "Courant (I)", unit: "A", controller: _i, color: color, onChanged: () => setState(() {})),
          CalcField(label: "Facteur de puissance (cos φ)", unit: "", controller: _cos, color: color, onChanged: () => setState(() {})),
          const SizedBox(height: 8),
          if (error != null) ErrorBanner(text: error),
          if (p != null) ...[
            ResultCard(label: "Puissance active (P)", value: "${fmt(p)} W", color: color, primary: true),
            ResultCard(label: "En kW", value: "${fmt(p / 1000, decimals: 3)} kW", color: color),
          ],
        ],
      ),
    );
  }
}