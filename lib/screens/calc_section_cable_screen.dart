import 'dart:math';
import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/calc_widgets.dart';

class CalcSectionCableScreen extends StatefulWidget {
  const CalcSectionCableScreen({super.key});
  @override
  State<CalcSectionCableScreen> createState() => _CalcSectionCableScreenState();
}

class _CalcSectionCableScreenState extends State<CalcSectionCableScreen> {
  final _l = TextEditingController();
  final _i = TextEditingController();
  final _u = TextEditingController(text: "230");
  final _cos = TextEditingController(text: "1");
  final _deltaMax = TextEditingController(text: "3");
  int _phase = 0;
  int _materiau = 0;
  static const color = AppColors.green;

  // Sections normalisées (mm²)
  static const List<double> sections = [1.5, 2.5, 4.0, 6.0, 10.0, 16.0, 25.0, 35.0, 50.0, 70.0, 95.0, 120.0, 150.0, 185.0, 240.0];
  // Courants admissibles indicatifs (cuivre, méthode de référence courante, à titre indicatif)
  static final Map<double, double> ampacites = {
    1.5: 17.5, 2.5: 24.0, 4.0: 32.0, 6.0: 41.0, 10.0: 57.0, 16.0: 76.0, 25.0: 96.0,
    35.0: 119.0, 50.0: 144.0, 70.0: 184.0, 95.0: 223.0, 120.0: 259.0, 150.0: 299.0,
    185.0: 341.0, 240.0: 400.0,
  };

  double get _rho => _materiau == 0 ? 0.023 : 0.037;

  @override
  void dispose() {
    _l.dispose();
    _i.dispose();
    _u.dispose();
    _cos.dispose();
    _deltaMax.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = parseField(_l);
    final i = parseField(_i);
    final u = parseField(_u) ?? 230;
    final cos = parseField(_cos) ?? 1;
    final deltaMaxPct = parseField(_deltaMax) ?? 3;
    // Coefficient : 2 (aller-retour) en monophasé, √3 en triphasé équilibré.
    final b = _phase == 0 ? 2.0 : sqrt(3);

    String? error;
    if (u <= 0) {
      error = "La tension nominale (U) doit être strictement positive.";
    } else if (l != null && l < 0) {
      error = "La longueur du câble ne peut pas être négative.";
    } else if (i != null && i < 0) {
      error = "Le courant d'emploi (I) ne peut pas être négatif.";
    } else if (cos <= 0 || cos > 1) {
      error = "Le facteur de puissance (cos φ) doit être compris entre 0 (exclu) et 1.";
    } else if (deltaMaxPct <= 0) {
      error = "La chute de tension maximale admise doit être strictement positive.";
    }

    double? sMinChuteTension;
    double? sMinAmpacite;
    double? sRetenue;

    if (error == null && l != null && i != null) {
      final deltaMaxV = (deltaMaxPct / 100) * u;
      if (deltaMaxV > 0) {
        sMinChuteTension = (b * _rho * l * i * cos) / deltaMaxV;
      }
      // section mini pour l'ampacité (cuivre, table indicative)
      for (final s in sections) {
        final amp = ampacites[s] ?? 0;
        if (amp >= i) {
          sMinAmpacite = s;
          break;
        }
      }
      final besoin = sMinChuteTension ?? 0;
      for (final s in sections) {
        if (s >= besoin && (sMinAmpacite == null || s >= sMinAmpacite)) {
          sRetenue = s;
          break;
        }
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Section de câble")),
      body: ResponsiveCalcBody(
        children: [
          const InfoBanner(
            text: "Calcul selon deux contraintes NF C 15-100 : la chute de tension maximale "
                "admissible ET le courant admissible du câble (ampacité). La section retenue "
                "est la plus grande normalisée qui respecte les deux.",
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
            label: "Matériau",
            options: const ["Cuivre", "Aluminium"],
            selected: _materiau,
            color: color,
            onChanged: (v) => setState(() => _materiau = v),
          ),
          CalcField(label: "Tension nominale (U)", unit: "V", controller: _u, color: color, onChanged: () => setState(() {})),
          CalcField(label: "Longueur simple (L)", unit: "m", controller: _l, color: color, onChanged: () => setState(() {})),
          CalcField(label: "Courant d'emploi (I)", unit: "A", controller: _i, color: color, onChanged: () => setState(() {})),
          CalcField(label: "Facteur de puissance (cos φ)", unit: "", controller: _cos, color: color, onChanged: () => setState(() {})),
          CalcField(label: "Chute de tension max admise", unit: "%", controller: _deltaMax, color: color, onChanged: () => setState(() {})),
          const SizedBox(height: 8),
          if (error != null) ErrorBanner(text: error),
          if (sMinChuteTension != null) ...[
            ResultCard(label: "Section minimale (chute de tension)", value: "${fmt(sMinChuteTension, decimals: 2)} mm²", color: color),
            if (sMinAmpacite != null)
              ResultCard(label: "Section minimale (courant admissible, table indicative)", value: "${fmt(sMinAmpacite, decimals: 1)} mm²", color: color),
            if (sRetenue != null)
              ResultCard(label: "Section normalisée à retenir", value: "${fmt(sRetenue, decimals: 1)} mm²", color: AppColors.green, primary: true),
          ],
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              "⚠️ La table de courants admissibles utilisée ici est indicative (méthode de référence "
              "courante). Pour un dimensionnement réglementaire définitif, vérifie le tableau complet "
              "NF C 15-100 selon le mode de pose exact.",
              style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11.5, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}