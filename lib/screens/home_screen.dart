import 'package:flutter/material.dart';
import '../main.dart';
import 'calc_ohm_screen.dart';
import 'calc_puissance_screen.dart';
import 'calc_consommation_screen.dart';
import 'calc_chute_tension_screen.dart';
import 'calc_section_cable_screen.dart';
import 'calc_disjoncteur_screen.dart';
import 'calc_moteur_screen.dart';
import 'calc_batterie_screen.dart';
import 'calc_solaire_screen.dart';
import 'calc_convertisseur_screen.dart';

class CalcItem {
  final String titre;
  final String sousTitre;
  final IconData icone;
  final Color couleur;
  final Widget Function() builder;
  CalcItem(this.titre, this.sousTitre, this.icone, this.couleur, this.builder);
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  List<CalcItem> get _items => [
        CalcItem("Loi d'Ohm", "U = R × I", Icons.change_history_rounded, AppColors.blue,
            () => const CalcOhmScreen()),
        CalcItem("Puissance électrique", "P = U × I", Icons.bolt_rounded, AppColors.yellow,
            () => const CalcPuissanceScreen()),
        CalcItem("Consommation", "kWh & coût", Icons.speed_rounded, AppColors.orange,
            () => const CalcConsommationScreen()),
        CalcItem("Chute de tension", "NF C 15-100", Icons.trending_down_rounded, AppColors.accent,
            () => const CalcChuteTensionScreen()),
        CalcItem("Section de câble", "mm² requis", Icons.cable_rounded, AppColors.green,
            () => const CalcSectionCableScreen()),
        CalcItem("Choix du disjoncteur", "Calibre normalisé", Icons.electrical_services_rounded,
            AppColors.blue, () => const CalcDisjoncteurScreen()),
        CalcItem("Dimensionnement moteur", "Courant nominal", Icons.settings_rounded, AppColors.orange,
            () => const CalcMoteurScreen()),
        CalcItem("Calcul des batteries", "Capacité Ah", Icons.battery_charging_full_rounded,
            AppColors.green, () => const CalcBatterieScreen()),
        CalcItem("Dimensionnement solaire", "Puissance crête", Icons.solar_power_rounded,
            AppColors.yellow, () => const CalcSolaireScreen()),
        CalcItem("Convertisseur d'unités", "W, kW, A, Ω...", Icons.swap_horiz_rounded, AppColors.accent,
            () => const CalcConvertisseurScreen()),
      ];

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.accent, AppColors.blue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.calculate_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            const Text('Calculateurs Électriques'),
          ],
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Nombre de colonnes adapté à la largeur disponible :
          // téléphone (2), tablette portrait (3), tablette paysage / grand écran (4).
          final width = constraints.maxWidth;
          final crossAxisCount = width >= 900 ? 4 : (width >= 600 ? 3 : 2);

          return GridView.builder(
            padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).padding.bottom + 24),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.92,
            ),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final item = items[i];
              return _CalcCard(item: item);
            },
          );
        },
      ),
    );
  }
}

class _CalcCard extends StatelessWidget {
  final CalcItem item;
  const _CalcCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => item.builder()));
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: item.couleur.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: item.couleur.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(item.icone, color: item.couleur, size: 24),
            ),
            const Spacer(),
            Text(
              item.titre,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15, height: 1.2),
            ),
            const SizedBox(height: 4),
            Text(
              item.sousTitre,
              style: TextStyle(color: item.couleur, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}