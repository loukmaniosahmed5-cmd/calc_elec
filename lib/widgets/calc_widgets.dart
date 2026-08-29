import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';

/// Champ de saisie numérique stylé, utilisé par tous les calculateurs.
class CalcField extends StatelessWidget {
  final String label;
  final String unit;
  final TextEditingController controller;
  final Color color;
  final VoidCallback? onChanged;

  const CalcField({
    super.key,
    required this.label,
    required this.unit,
    required this.controller,
    required this.color,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
            onChanged: (_) => onChanged?.call(),
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              suffixText: unit,
              suffixStyle: TextStyle(color: color, fontWeight: FontWeight.w700),
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: color.withOpacity(0.25)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: color, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sélecteur à choix multiples (ex. monophasé/triphasé) en boutons segmentés.
class CalcSegmented extends StatelessWidget {
  final String label;
  final List<String> options;
  final int selected;
  final Color color;
  final ValueChanged<int> onChanged;

  const CalcSegmented({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Row(
            children: List.generate(options.length, (i) {
              final isSelected = i == selected;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onChanged(i),
                  child: Container(
                    margin: EdgeInsets.only(right: i < options.length - 1 ? 8 : 0),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? color.withOpacity(0.2) : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: isSelected ? color : Colors.white12),
                    ),
                    child: Text(
                      options[i],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isSelected ? color : Colors.white54,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

/// Carte affichant un résultat de calcul, avec libellé et valeur mise en avant.
class ResultCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool primary;

  const ResultCard({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.symmetric(vertical: primary ? 18 : 12, horizontal: 16),
      decoration: BoxDecoration(
        color: primary ? color.withOpacity(0.15) : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(primary ? 0.5 : 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: primary ? 26 : 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

/// En-tête d'info explicative (formule utilisée, norme de référence, etc.)
class InfoBanner extends StatelessWidget {
  final String text;
  final Color color;
  const InfoBanner({super.key, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: color, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: const TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.4)),
          ),
        ],
      ),
    );
  }
}

/// Centre le contenu et limite sa largeur maximale sur grand écran
/// (tablette, écran large en paysage) pour éviter que les champs de
/// saisie ne s'étirent excessivement. Sur téléphone (largeur < 480),
/// le comportement est identique à un ListView classique pleine largeur.
class ResponsiveCalcBody extends StatelessWidget {
  final List<Widget> children;
  const ResponsiveCalcBody({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: children,
        ),
      ),
    );
  }
}

/// Bandeau d'erreur affiché quand une valeur saisie est physiquement
/// incohérente (négative, hors plage, etc.), à la place du résultat.
class ErrorBanner extends StatelessWidget {
  final String text;
  const ErrorBanner({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.redAccent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.redAccent.withOpacity(0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: const TextStyle(color: Colors.redAccent, fontSize: 12.5, height: 1.4, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

/// Parse une valeur numérique depuis un champ, retourne null si vide/invalide.
double? parseField(TextEditingController c) {
  if (c.text.trim().isEmpty) return null;
  return double.tryParse(c.text.trim().replaceAll(',', '.'));
}

String fmt(double v, {int decimals = 2}) {
  if (v.isNaN || v.isInfinite) return "—";
  return _trimZeros(v, decimals);
}

String _trimZeros(double v, int decimals) {
  String s = v.toStringAsFixed(decimals);
  if (s.contains('.')) {
    s = s.replaceAll(RegExp(r'0+$'), '');
    s = s.replaceAll(RegExp(r'\.$'), '');
  }
  return s;
}