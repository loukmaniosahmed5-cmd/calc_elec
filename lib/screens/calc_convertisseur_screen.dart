import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/calc_widgets.dart';

class _UnitCategory {
  final String nom;
  final List<String> unites;
  final List<double> versBase; // facteur multiplicatif vers l'unité de base (index 0)
  _UnitCategory(this.nom, this.unites, this.versBase);
}

class CalcConvertisseurScreen extends StatefulWidget {
  const CalcConvertisseurScreen({super.key});
  @override
  State<CalcConvertisseurScreen> createState() => _CalcConvertisseurScreenState();
}

class _CalcConvertisseurScreenState extends State<CalcConvertisseurScreen> {
  final _valeur = TextEditingController(text: "1");
  int _categorie = 0;
  int _uniteDepart = 0;
  static const color = AppColors.accent;

  @override
  void dispose() {
    _valeur.dispose();
    super.dispose();
  }

  final List<_UnitCategory> _categories = [
    _UnitCategory("Puissance", ["W", "kW", "MW", "CV/HP"], [1, 1000, 1000000, 735.5]),
    _UnitCategory("Énergie", ["Wh", "kWh", "MWh", "J"], [1, 1000, 1000000, 1 / 3600]),
    _UnitCategory("Courant", ["A", "mA", "kA"], [1, 0.001, 1000]),
    _UnitCategory("Tension", ["V", "mV", "kV"], [1, 0.001, 1000]),
    _UnitCategory("Résistance", ["Ω", "mΩ", "kΩ", "MΩ"], [1, 0.001, 1000, 1000000]),
    _UnitCategory("Section de câble", ["mm²", "cm²", "m²"], [1, 100, 1000000]),
  ];

  @override
  Widget build(BuildContext context) {
    final cat = _categories[_categorie];
    final valeur = parseField(_valeur) ?? 0;
    final valeurBase = valeur * cat.versBase[_uniteDepart];

    return Scaffold(
      appBar: AppBar(title: const Text("Convertisseur d'unités")),
      body: ResponsiveCalcBody(
        children: [
          const InfoBanner(
            text: "Choisis une catégorie et une unité de départ : les équivalences dans "
                "toutes les autres unités s'affichent automatiquement.",
            color: color,
          ),
          Text("Catégorie", style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(_categories.length, (i) {
              final isSelected = i == _categorie;
              return GestureDetector(
                onTap: () => setState(() {
                  _categorie = i;
                  _uniteDepart = 0;
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? color.withOpacity(0.2) : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isSelected ? color : Colors.white12),
                  ),
                  child: Text(_categories[i].nom,
                      style: TextStyle(color: isSelected ? color : Colors.white54, fontWeight: FontWeight.w700, fontSize: 13)),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          CalcField(label: "Valeur", unit: cat.unites[_uniteDepart], controller: _valeur, color: color, onChanged: () => setState(() {})),
          Text("Unité de départ", style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(cat.unites.length, (i) {
              final isSelected = i == _uniteDepart;
              return GestureDetector(
                onTap: () => setState(() => _uniteDepart = i),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? color.withOpacity(0.2) : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isSelected ? color : Colors.white12),
                  ),
                  child: Text(cat.unites[i],
                      style: TextStyle(color: isSelected ? color : Colors.white54, fontWeight: FontWeight.w700, fontSize: 13)),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          Text("Équivalences", style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          for (int i = 0; i < cat.unites.length; i++)
            if (i != _uniteDepart)
              ResultCard(
                label: cat.unites[i],
                value: "${fmt(valeurBase / cat.versBase[i], decimals: 6)} ${cat.unites[i]}",
                color: color,
              ),
        ],
      ),
    );
  }
}