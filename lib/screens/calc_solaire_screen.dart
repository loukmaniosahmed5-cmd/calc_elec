import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/calc_widgets.dart';

class CalcSolaireScreen extends StatefulWidget {
  const CalcSolaireScreen({super.key});
  @override
  State<CalcSolaireScreen> createState() => _CalcSolaireScreenState();
}

class _CalcSolaireScreenState extends State<CalcSolaireScreen> {
  final _conso = TextEditingController(); // Wh/jour
  final _irradiation = TextEditingController(text: "4"); // heures équivalentes / jour
  final _rendement = TextEditingController(text: "75"); // %
  final _puissancePanneau = TextEditingController(text: "400"); // Wc/panneau
  static const color = AppColors.yellow;

  @override
  Widget build(BuildContext context) {
    final conso = parseField(_conso);
    final irradiation = parseField(_irradiation) ?? 4;
    final rendement = parseField(_rendement) ?? 75;
    final pPanneau = parseField(_puissancePanneau) ?? 400;

    double? puissanceCrete;
    double? nbPanneaux;
    if (conso != null && irradiation != 0 && rendement != 0) {
      puissanceCrete = conso / (irradiation * (rendement / 100));
      if (pPanneau != 0) {
        nbPanneaux = (puissanceCrete / pPanneau);
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Dimensionnement solaire")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const InfoBanner(
            text: "Puissance crête (Wc) = Consommation journalière / (Irradiation moyenne × "
                "Rendement du système). L'irradiation s'exprime en heures d'ensoleillement "
                "équivalent par jour (varie selon la région, 3 à 5,5 h/j en France).",
            color: color,
          ),
          CalcField(label: "Consommation journalière", unit: "Wh/j", controller: _conso, color: color, onChanged: () => setState(() {})),
          CalcField(label: "Irradiation moyenne (ensoleillement)", unit: "h/j", controller: _irradiation, color: color, onChanged: () => setState(() {})),
          CalcField(label: "Rendement global du système", unit: "%", controller: _rendement, color: color, onChanged: () => setState(() {})),
          CalcField(label: "Puissance d'un panneau", unit: "Wc", controller: _puissancePanneau, color: color, onChanged: () => setState(() {})),
          const SizedBox(height: 8),
          if (puissanceCrete != null) ...[
            ResultCard(label: "Puissance crête nécessaire", value: "${fmt(puissanceCrete)} Wc (${fmt(puissanceCrete / 1000, decimals: 2)} kWc)", color: color, primary: true),
            if (nbPanneaux != null)
              ResultCard(label: "Nombre de panneaux (arrondi supérieur)", value: "${nbPanneaux.ceil()} panneaux", color: color),
          ],
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              "💡 Rendement système indicatif : onduleur + câblage + pertes ≈ 70-85% selon l'installation.",
              style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11.5, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
