// Smoke test de l'application Calculateurs Électriques.
//
// Vérifie que l'app se lance correctement, affiche l'écran d'accueil avec
// ses 10 calculateurs, et que la navigation vers un calculateur fonctionne.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:calc_elec_app/main.dart';

void main() {
  testWidgets('CalcElecApp affiche l\'accueil avec les 10 calculateurs', (WidgetTester tester) async {
    await tester.pumpWidget(const CalcElecApp());

    // Le titre de l'app bar est présent.
    expect(find.text('Calculateurs Électriques'), findsOneWidget);

    // Quelques calculateurs clés sont bien listés sur l'accueil.
    expect(find.text("Loi d'Ohm"), findsOneWidget);
    expect(find.text('Puissance électrique'), findsOneWidget);
    expect(find.text('Chute de tension'), findsOneWidget);
  });

  testWidgets('Navigation vers la Loi d\'Ohm depuis l\'accueil', (WidgetTester tester) async {
    await tester.pumpWidget(const CalcElecApp());

    await tester.tap(find.text("Loi d'Ohm"));
    await tester.pumpAndSettle();

    // On doit se retrouver sur l'écran du calculateur avec ses 3 champs.
    expect(find.text('Tension (U)'), findsOneWidget);
    expect(find.text('Courant (I)'), findsOneWidget);
    expect(find.text('Résistance (R)'), findsOneWidget);
  });
}