import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/calc_widgets.dart';

class CalcConsommationScreen extends StatefulWidget {
  const CalcConsommationScreen({super.key});
  @override
  State<CalcConsommationScreen> createState() => _CalcConsommationScreenState();
}

class _CalcConsommationScreenState extends State<CalcConsommationScreen> {
  final _p = TextEditingController();
  final _h = TextEditingController();
  final _prix = TextEditingController(text: "0.2516"); // tarif base EDF indicatif
  static const color = AppColors.orange;

  @override
  void dispose() {
    _p.dispose();
    _h.dispose();
    _prix.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = parseField(_p); // en W
    final h = parseField(_h); // heures/jour
    final prix = parseField(_prix) ?? 0;

    String? error;
    if (p != null && p < 0) {
      error = "La puissance de l'appareil ne peut pas être négative.";
    } else if (h != null && (h < 0 || h > 24)) {
      error = "L'utilisation par jour doit être comprise entre 0 et 24 heures.";
    } else if (prix < 0) {
      error = "Le prix du kWh ne peut pas être négatif.";
    }

    double? kwhJour, kwhMois, kwhAn, coutJour, coutMois, coutAn;
    if (error == null && p != null && h != null) {
      kwhJour = (p * h) / 1000;
      kwhMois = kwhJour * 30;
      kwhAn = kwhJour * 365;
      coutJour = kwhJour * prix;
      coutMois = kwhMois * prix;
      coutAn = kwhAn * prix;
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Consommation électrique")),
      body: ResponsiveCalcBody(
        children: [
          const InfoBanner(
            text: "Énergie (kWh) = Puissance (kW) × Durée d'utilisation (h). "
                "Le prix par défaut est un tarif indicatif — modifie-le selon ton contrat.",
            color: color,
          ),
          CalcField(label: "Puissance de l'appareil", unit: "W", controller: _p, color: color, onChanged: () => setState(() {})),
          CalcField(label: "Utilisation par jour", unit: "h/j", controller: _h, color: color, onChanged: () => setState(() {})),
          CalcField(label: "Prix du kWh", unit: "€", controller: _prix, color: color, onChanged: () => setState(() {})),
          const SizedBox(height: 8),
          if (error != null) ErrorBanner(text: error),
          if (kwhJour != null) ...[
            ResultCard(label: "Consommation par jour", value: "${fmt(kwhJour)} kWh — ${fmt(coutJour!, decimals: 2)} €", color: color, primary: true),
            ResultCard(label: "Par mois (30 j)", value: "${fmt(kwhMois!)} kWh — ${fmt(coutMois!, decimals: 2)} €", color: color),
            ResultCard(label: "Par an (365 j)", value: "${fmt(kwhAn!)} kWh — ${fmt(coutAn!, decimals: 2)} €", color: color),
          ],
        ],
      ),
    );
  }
}