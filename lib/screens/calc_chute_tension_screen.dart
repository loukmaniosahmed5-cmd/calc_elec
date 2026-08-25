import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/calc_widgets.dart';

class CalcChuteTensionScreen extends StatefulWidget {
  const CalcChuteTensionScreen({super.key});
  @override
  State<CalcChuteTensionScreen> createState() => _CalcChuteTensionScreenState();
}

class _CalcChuteTensionScreenState extends State<CalcChuteTensionScreen> {
  final _l = TextEditingController();
  final _i = TextEditingController();
  final _s = TextEditingController();
  final _u = TextEditingController(text: "230");
  final _cos = TextEditingController(text: "1");
  int _phase = 0; // 0 mono, 1 tri
  int _materiau = 0; // 0 cuivre, 1 alu
  static const color = AppColors.accent;

  // Résistivité en Ω·mm²/m à la température de service (valeurs NF C 15-100 usuelles)
  double get _rho => _materiau == 0 ? 0.023 : 0.037;

  @override
  Widget build(BuildContext context) {
    final l = parseField(_l);
    final i = parseField(_i);
    final s = parseField(_s);
    final u = parseField(_u) ?? 230;
    final cos = parseField(_cos) ?? 1;
    final b = _phase == 0 ? 2 : 1; // coefficient aller-retour (mono) / triphasé équilibré

    double? deltaU, deltaUPct;
    if (l != null && i != null && s != null && s != 0) {
      deltaU = b * _rho * (l / s) * i * cos;
      deltaUPct = (deltaU / u) * 100;
    }

    Color statusColor = color;
    String? statusText;
    if (deltaUPct != null) {
      if (deltaUPct <= 3) {
        statusColor = AppColors.green;
        statusText = "✓ Conforme (limite éclairage 3%)";
      } else if (deltaUPct <= 5) {
        statusColor = AppColors.orange;
        statusText = "✓ Conforme pour usage \"autres\" (limite 5%) — trop élevé pour l'éclairage";
      } else {
        statusColor = Colors.redAccent;
        statusText = "✗ Chute de tension excessive — augmente la section du câble";
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Chute de tension")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const InfoBanner(
            text: "ΔU = b × ρ × (L/S) × I × cos φ — NF C 15-100 : limite 3% pour l'éclairage, "
                "5% pour les autres usages, depuis l'origine de l'installation.",
            color: color,
          ),
          CalcSegmented(
            label: "Type d'installation",
            options: const ["Monophasé", "Triphasé"],
            selected: _phase,
            color: color,
            onChanged: (v) => setState(() => _phase = v),
          ),
          CalcSegmented(
            label: "Matériau du conducteur",
            options: const ["Cuivre", "Aluminium"],
            selected: _materiau,
            color: color,
            onChanged: (v) => setState(() => _materiau = v),
          ),
          CalcField(label: "Tension nominale (U)", unit: "V", controller: _u, color: color, onChanged: () => setState(() {})),
          CalcField(label: "Longueur simple du câble (L)", unit: "m", controller: _l, color: color, onChanged: () => setState(() {})),
          CalcField(label: "Courant (I)", unit: "A", controller: _i, color: color, onChanged: () => setState(() {})),
          CalcField(label: "Section du câble (S)", unit: "mm²", controller: _s, color: color, onChanged: () => setState(() {})),
          CalcField(label: "Facteur de puissance (cos φ)", unit: "", controller: _cos, color: color, onChanged: () => setState(() {})),
          const SizedBox(height: 8),
          if (deltaU != null) ...[
            ResultCard(label: "Chute de tension", value: "${fmt(deltaU)} V", color: statusColor, primary: true),
            ResultCard(label: "En pourcentage", value: "${fmt(deltaUPct!)} %", color: statusColor),
            if (statusText != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(statusText, style: TextStyle(color: statusColor, fontSize: 13, fontWeight: FontWeight.w600)),
              ),
          ],
        ],
      ),
    );
  }
}
