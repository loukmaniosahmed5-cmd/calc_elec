import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/calc_widgets.dart';

class CalcBatterieScreen extends StatefulWidget {
  const CalcBatterieScreen({super.key});
  @override
  State<CalcBatterieScreen> createState() => _CalcBatterieScreenState();
}

class _CalcBatterieScreenState extends State<CalcBatterieScreen> {
  final _conso = TextEditingController(); // Wh/jour
  final _autonomie = TextEditingController(text: "1"); // jours
  final _tension = TextEditingController(text: "12"); // V
  final _dod = TextEditingController(text: "80"); // % profondeur de décharge
  static const color = AppColors.green;

  @override
  void dispose() {
    _conso.dispose();
    _autonomie.dispose();
    _tension.dispose();
    _dod.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final conso = parseField(_conso);
    final autonomie = parseField(_autonomie) ?? 1;
    final tension = parseField(_tension) ?? 12;
    final dod = parseField(_dod) ?? 80;

    String? error;
    if (conso != null && conso < 0) {
      error = "La consommation journalière ne peut pas être négative.";
    } else if (autonomie <= 0) {
      error = "L'autonomie souhaitée doit être strictement positive.";
    } else if (tension <= 0) {
      error = "La tension de la batterie doit être strictement positive.";
    } else if (dod <= 0 || dod > 100) {
      error = "La profondeur de décharge (DoD) doit être comprise entre 0 (exclu) et 100%.";
    }

    double? capaciteAh;
    double? energieTotale;
    if (error == null && conso != null && tension != 0 && dod != 0) {
      energieTotale = conso * autonomie;
      capaciteAh = energieTotale / (tension * (dod / 100));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Calcul des batteries")),
      body: ResponsiveCalcBody(
        children: [
          const InfoBanner(
            text: "Capacité (Ah) = (Consommation journalière × Autonomie souhaitée) / "
                "(Tension batterie × Profondeur de décharge admissible)",
            color: color,
          ),
          CalcField(label: "Consommation journalière", unit: "Wh/j", controller: _conso, color: color, onChanged: () => setState(() {})),
          CalcField(label: "Autonomie souhaitée", unit: "jours", controller: _autonomie, color: color, onChanged: () => setState(() {})),
          CalcField(label: "Tension de la batterie", unit: "V", controller: _tension, color: color, onChanged: () => setState(() {})),
          CalcField(label: "Profondeur de décharge (DoD)", unit: "%", controller: _dod, color: color, onChanged: () => setState(() {})),
          const SizedBox(height: 8),
          if (error != null) ErrorBanner(text: error),
          if (capaciteAh != null) ...[
            ResultCard(label: "Capacité de batterie nécessaire", value: "${fmt(capaciteAh)} Ah", color: color, primary: true),
            ResultCard(label: "Énergie totale à stocker", value: "${fmt(energieTotale!)} Wh (${fmt(energieTotale / 1000, decimals: 2)} kWh)", color: color),
          ],
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              "💡 DoD indicatif : batterie plomb-acide ≈ 50%, lithium (LiFePO4) ≈ 80-90%.",
              style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11.5, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}