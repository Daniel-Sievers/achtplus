# Patch 0.2.1 – Individualisierung und Finanzmodell

Basis: GitHub `Daniel-Sievers/achtplus`, Commit `4a620f8f37e0d91866fc2714c1d35a2d6a68c467` (v0.1.1). Dieses ZIP ersetzt ausschließlich `lib/main.dart`, `test/widget_test.dart`, `pubspec.yaml`, `README.md` und ergänzt die neuen Dateien unter `lib/src/` sowie diese Dokumentation. Keine Änderungen an Android-/Windows-Plattformdateien, Signierung oder Git-Konfiguration.

## Bedienung

- Finanzmodul öffnen, farbiges Zahnrad antippen, Titel/Untertitel ändern und „Darstellung übernehmen“. Startseite und Titel übernehmen die Änderung.
- Bilanz-Einstellungen: Kategorie antippen, Name und Farbe bearbeiten. Über „Kategorie hinzufügen“ neue Kategorie anlegen. Archivsymbol blendet eine Kategorie aus der Eingabe aus; Reaktivierung ist möglich. Mindestens eine Kategorie bleibt aktiv. Historische Buchungen bleiben erhalten und archivierte Kategorien mit Buchungen im angezeigten Monat erscheinen weiterhin in der Bilanz.
- EK/AG zeigt zusätzlich die aktiven gemeinsamen Buchungskategorien. Die alten detaillierten Planwerte sind bewusst noch getrennte Demodaten, keine automatisch abgeleiteten Werte.
- Die Historie enthält 16 fiktive Buchungen je abgeschlossenem Monat über 24 Monate, dazu Buchungen bis zum aktuellen Tag im laufenden Monat und weitere Demo-Buchungen heute. Keine zukünftigen Demo-Buchungen. Andere Module behalten ihre bisherigen Funktionen.
- K-Bilanz bietet zusätzlich Gold und Silber. Der umfassende Asset-Katalog folgt in 0.2.4. Basiswährung bleibt EUR; keine Wechselkurse.

## Prüfen

In VS Code im Projektordner nach dem Einspielen:

```powershell
dart format lib test
flutter pub get
flutter analyze --no-fatal-infos
flutter test
```

Erwartet: sieben Tests erfolgreich, ggf. weiterhin Hinweise auf veraltete Flutter-Schnittstellen. Kein Flutter SDK in der Erstellungsumgebung; diese Tests wurden hier nicht ausgeführt. Erst nach erfolgreichem Testlauf `flutter run -d windows`. Manuell alle vier Zahnräder, Umbenennung, Kategorieerstellung/-archivierung und historische Monate testen. Anschließend optional `flutter build apk --release`.

Alle Änderungen und Demodaten befinden sich nur im RAM. Keine echten Finanzdaten, Dokumente, Zugangsdaten eingeben. Die geplanten Integrationen sind nicht aktiviert. Keine vollständige Finanz- oder Steuersoftware.
