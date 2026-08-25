# Calculateurs Électriques

Application mobile Flutter regroupant 10 calculateurs électriques indispensables,
basés sur la norme française NF C 15-100 pour les calculs d'installation.

## Les 10 calculateurs

1. **Loi d'Ohm** — U, I, R (calcule la grandeur manquante)
2. **Puissance électrique** — mono/triphasé, P = U×I×cosφ ou √3×U×I×cosφ
3. **Consommation électrique** — kWh et coût (jour/mois/an)
4. **Chute de tension** — ΔU = b×ρ×(L/S)×I×cosφ, avec seuils NF C 15-100 (3%/5%)
5. **Section de câble** — combine contrainte de chute de tension et ampacité
6. **Choix du disjoncteur** — calibre normalisé selon Ib ≤ In ≤ Iz
7. **Dimensionnement moteur** — courant nominal mono/triphasé
8. **Calcul des batteries** — capacité Ah selon consommation, autonomie, DoD
9. **Dimensionnement solaire** — puissance crête et nombre de panneaux
10. **Convertisseur d'unités** — puissance, énergie, courant, tension, résistance, section

## Lancer le projet

```
flutter pub get
flutter pub run flutter_launcher_icons
flutter pub run flutter_native_splash:create
flutter run
```

Pour l'APK :
```
flutter build apk --release
```

## Icône et splash

`assets/icon/app_icon.png` : ton image d'origine (calculatrice + pictogrammes).
`assets/icon/app_icon_foreground.png` : version à coins transparents pour
l'icône adaptive Android (fond `#151E2C` appliqué séparément).

## ⚠️ Important — à vérifier avant usage professionnel

Les formules utilisées (chute de tension, sections de câble, calibres de
disjoncteur) suivent les principes de la NF C 15-100, mais :
- La table de courants admissibles (ampacité) utilisée pour la section de
  câble est **indicative** — elle correspond à une méthode de pose usuelle
  mais ne remplace pas le tableau complet de la norme (qui varie selon le
  mode de pose, le nombre de circuits groupés, la température ambiante...).
- La résistivité du cuivre/aluminium utilisée est une valeur standard à
  température de service ; les cas particuliers ne sont pas couverts.
- Cette application est un outil d'aide au calcul rapide, **pas un logiciel
  de certification réglementaire**. Pour un dossier officiel (Consuel, etc.),
  fais valider les calculs par un professionnel ou un logiciel dédié.
