# Wartungspatch 0.2.3.1 (App-Version 0.2.3+5)

Basis: Patch 0.2.3, App-Version 0.2.3+4. 19 Tests vom Nutzer bestätigt. Kein neuer Funktionsumfang. Die 20 Analyzer-Infos sollen durch echte API-Migration beseitigt werden, nicht durch Unterdrückung von Hinweisen.

## Änderungen

- Offizielles Material-Paket `material_ui: 1.11.1`, bisherige direkte `flutter_localizations`-Abhängigkeit entfernt; Material-Paket bringt Lokalisierungen mit. Alle drei Material-Importe umgestellt. Die App verwendet weiterhin `GlobalMaterialLocalizations.delegates`, jetzt aus dem neuen Paket. Flutter >=3.50, Dart >=3.13.
- Drei RadioGroup-Gruppen ersetzen bisherige RadioListTile-Callbacks (10 Meldungen), Nullwerte werden ignoriert. Keine Änderung der Auswahlregeln.
- Drei DropdownButtonFormField-Initialwerte modernisiert, Kalenderfarbe mit `withValues(alpha: .22)`.
- FilePicker.saveFile: `type` und `allowedExtensions` entfernt; beim Import bleiben diese Parameter erhalten. Dateiname, Bytes und MIME-Type unverändert.
- Drei zusätzliche Widgettests: Referenzmodus, Zeitraum und deutsche Material-Lokalisierung. Insgesamt 22 vorgesehene Tests.
- Versionsname bleibt 0.2.3, Buildnummer 5 (SemVer-konform). Bezeichnung 0.2.3.1 ist die Patch-Bezeichnung.

## Anwenden

Vor dem Entpacken den bisherigen Stand mit Git sichern; keine eigenen Änderungen blind überschreiben. Dann ZIP ins Projektverzeichnis entpacken. Windows-Entwicklermodus einschalten, wenn noch nicht geschehen (`start ms-settings:developers`).

```powershell
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter run -d windows
```

Bei Fehlern nicht fortfahren, sondern vollständige Meldung prüfen. Kein `dart fix --apply` notwendig. CSV-Dateidialoge unter Windows und Android manuell testen, da Widgettests keine nativen Dialoge testen. Deutsche Kalendertexte, Dropdowns und Radio-Gruppen prüfen. APK optional erneut bauen.

## Prüfung und Grenzen

Statisch auf Basis der ausgelieferten Patch-Dateien 0.2.1 bis 0.2.3 erstellt, nicht auf einem lokalen Nutzer-Checkout. Kein Flutter/Dart-SDK im Erstellungscontainer, kein Build oder Testlauf. Die neue Paketauflösung und Kompatibilität müssen lokal bestätigt werden. Keine Änderung an GitHub, nativen Projektdateien oder Finanzdaten. Noch keine dauerhafte oder verschlüsselte Speicherung.

Referenzen: https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui ; https://docs.flutter.dev/release/breaking-changes/radio-api-redesign ; https://pub.dev/packages/file_picker/changelog ; https://pub.dev/packages/material_ui/versions/1.11.1
