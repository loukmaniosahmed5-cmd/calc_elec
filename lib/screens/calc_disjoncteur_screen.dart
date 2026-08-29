import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/calc_widgets.dart';

class CalcDisjoncteurScreen extends StatefulWidget {
  const CalcDisjoncteurScreen({super.key});
  @override
  State<CalcDisjoncteurScreen> createState() => _CalcDisjoncteurScreenState();
}

class _CalcDisjoncteurScreenState extends State<CalcDisjoncteurScreen> {
  final _ib = TextEditingController();
  final _iz = TextEditingController();
  static const color = AppColors.blue;

  // Calibres normalisés (série usuelle des disjoncteurs domestiques/tertiaires)
  static const List<double> calibres = [2.0, 4.0, 6.0, 10.0, 16.0, 20.0, 25.0, 32.0, 40.0, 50.0, 63.0, 80.0, 100.0];

  @override
  void dispose() {
    _ib.dispose();
    _iz.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ib = parseField(_ib); // courant d'emploi
    final iz = parseField(_iz); // courant admissible du câble (optionnel)

    String? error;
    if (ib != null && ib < 0) {
      error = "Le courant d'emploi (Ib) ne peut pas être négatif.";
    } else if (iz != null && iz < 0) {
      error = "Le courant admissible du câble (Iz) ne peut pas être négatif.";
    }

    double? inCalibre;
    String? warning;
    if (error == null && ib != null) {
      for (final c in calibres) {
        if (c >= ib) {
          inCalibre = c;
          break;
        }
      }
      if (iz != null && inCalibre != null && inCalibre > iz) {
        warning = "⚠️ Le calibre choisi (${fmt(inCalibre, decimals: 0)} A) dépasse le courant "
            "admissible du câble (${fmt(iz, decimals: 1)} A) : In ≤ Iz n'est pas respecté. "
            "Augmente la section du câble ou vérifie Iz.";
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Choix du disjoncteur")),
      body: ResponsiveCalcBody(
        children: [
          const InfoBanner(
            text: "Règle NF C 15-100 : Ib ≤ In ≤ Iz — le calibre du disjoncteur (In) doit être "
                "supérieur ou égal au courant d'emploi du circuit (Ib) et inférieur ou égal au "
                "courant admissible du câble (Iz).",
            color: color,
          ),
          CalcField(label: "Courant d'emploi du circuit (Ib)", unit: "A", controller: _ib, color: color, onChanged: () => setState(() {})),
          CalcField(label: "Courant admissible du câble (Iz) — optionnel", unit: "A", controller: _iz, color: color, onChanged: () => setState(() {})),
          const SizedBox(height: 8),
          if (error != null) ErrorBanner(text: error),
          if (inCalibre != null)
            ResultCard(label: "Calibre de disjoncteur à choisir (In)", value: "${fmt(inCalibre, decimals: 0)} A", color: color, primary: true),
          if (warning != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(warning, style: const TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.w600, height: 1.4)),
            ),
          const SizedBox(height: 12),
          Text("Série normalisée disponible", style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: calibres.map((c) {
              final isSelected = c == inCalibre;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? color.withOpacity(0.25) : AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: isSelected ? color : Colors.white12),
                ),
                child: Text("${fmt(c, decimals: 0)} A",
                    style: TextStyle(color: isSelected ? color : Colors.white54, fontWeight: FontWeight.w700, fontSize: 12.5)),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}