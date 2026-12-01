# Patch 0.2.2 – Bilanz und Buchungsinterface

Basis: Patch 0.2.1. Überschreibt nur die unten gelisteten Dateien, keine nativen Plattformdateien. Vor dem Einspielen einen sauberen Git-Stand sicherstellen. Bei eigenen lokalen Änderungen diese zuerst sichern.

## Neu
- Bilanz-Kategorie öffnen: Buchungen im gewählten Zeitraum, Referenz bearbeiten, neue Buchung mit vorausgewählter Kategorie.
- Monatsdetails: vorhandene Buchungen → Tagesübersicht; sonst direkt zum Formular. Jahresbilanz verwendet dieselben Monatsdetails. Nach endgültiger Buchung Tagesübersicht des gespeicherten Datums.
- Buchen: heutiges Datum (änderbar), einmalige kurze Hervorhebung beim Aufbau des Formulars, farbige Kategorie, leere Betrags- und Notizhinweise. Betrag öffnet Fokusansicht ohne AppBar, Richtungs- oder Zahlungswahl. Taschenrechner mit vier Grundrechenarten, Komma, Löschen, Ergebnis und separater Buchungsprüfung. Ziffern und Operatoren auch über physische Tastatur bei Rechnerfokus. Die Notiz und Kategorie bleiben im Entwurf; Zurück ohne Prüfung übernimmt den Rechnerbetrag nicht. Rechenoperationen runden auf Cent, Zwischenergebnisse dürfen negativ sein, der endgültige Betrag muss positiv sein. Kein Ausdrucksparser; Operationen werden nacheinander ausgewertet.
- Bilanz-Einstellungen: Kalendermonat oder rollierend 1–3650 Tage; heutiger Tag zählt mit. Monatsdetails bleiben kalendarisch, bei rollierender Bilanz öffnen sie den aktuellen Monat.
- Referenzwerte je Kategorie (manueller Monatsbetrag oder Mittelwert über 1–120 abgeschlossene Monate). In Bilanz und EK/AG bearbeitbar. Nur bekannte vollständige Monate zählen, einschließlich bekannter Nullmonate; neue Kategorien werden nicht rückwirkend als vollständig erfasst gewertet. Historische Ansicht: Durchschnitt bis vor den ausgewählten Monat, niemals zukünftige Monate. Rollierender Zeitraum: Monatsreferenz × Tage / 30. Keine positive Referenz wird als Strich angezeigt. EK/AG zeigt Monatsreferenzen; Bilanz skaliert auf den ausgewählten Zeitraum. Keine Doppelbuchung bei Referenzänderung.
- Budgetbalken: bis Referenz grün, darüber roter Anteil, zusätzlich Prozent und absoluter Überschreitungsbetrag. Ausgaben sind negative Buchungen in der Kategorie, Einnahmen zählen nicht als Ausgaben. Investieren bleibt für diese Demo eine Abflusskategorie, keine Steuer- oder Depotberechnung.
- Bankimport nur sichtbar als deaktivierter Platzhalter.

## Prüfung auf Windows
```powershell
dart format lib test
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter run -d windows
```
Erwartet: zwölf Tests. Bei Analysefehlern oder fehlgeschlagenen Tests nicht committen. Dieser Patch wurde nur statisch geprüft; Flutter/Dart waren in der Erstellungsumgebung nicht verfügbar.

Manuelle Tests: Kategorie öffnen; vorigen Monat ansehen; Referenz auf 100 EUR setzen und Überschreitung beobachten; 30/60 Tage umschalten; historischen Durchschnitt (12/24/36 Monate) prüfen; Monatsdetails mit leerem und bebuchtem Tag öffnen; 12,50 + 7,30 im Rechner, prüfen, Notiz/Datum/Richtung/Zahlungsart kontrollieren und endgültig buchen. Neustart setzt alle Daten zurück. Auf dem A40 Hochformat, Scrollen, Tastatur für Notizen und Zurück-Taste prüfen.

## Dateien
- lib/main.dart, lib/src/models.dart, lib/src/demo_data.dart, lib/src/workspace.dart
- lib/src/finance_logic.dart, lib/src/booking_widgets.dart (neu)
- test/widget_test.dart, pubspec.yaml, README.md, docs/PATCH_0.2.2.md

Keine echten Daten eingeben: keine dauerhafte Speicherung oder Verschlüsselung. Kein GitHub-Upload durch den Patch.
