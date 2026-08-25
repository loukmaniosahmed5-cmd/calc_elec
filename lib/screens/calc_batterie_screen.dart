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
  Widget build(BuildContext context) {
    final conso = parseField(_conso);
    final autonomie = parseField(_autonomie) ?? 1;
    final tension = parseField(_tension) ?? 12;
    final dod = parseField(_dod) ?? 80;

    double? capaciteAh;
    double? energieTotale;
    if (conso != null && tension != 0 && dod != 0) {
      energieTotale = conso * autonomie;
      capaciteAh = energieTotale / (tension * (dod / 100));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Calcul des batteries")),
      body: ListView(
        padding: const EdgeInsets.all(16),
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
