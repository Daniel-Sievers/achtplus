# 8+1 – Version 0.1.0 | Interface-Prototyp

Native Flutter-Oberfläche für Windows und Android. Kein Webprojekt. Maximal 400 logische Pixel breit, zentriert auf schwarzen Außenflächen; auf schmalen Geräten passt sich die Breite an. Die Höhe ist flexibel, Inhalte scrollen vertikal.

**Wichtig:** Quellcode, keine fertige APK oder EXE. In der Erstellungsumgebung war kein Flutter-/Dart-SDK vorhanden, daher konnten weder Compiler noch Widgettests ausgeführt werden. Die beiliegenden Tests sind vorbereitet, nicht als bestanden zu verstehen. Bitte keine echten Finanzdaten, Passwörter oder Dokumente eingeben. Diese Version speichert nichts dauerhaft und hat noch keine Verschlüsselung. Alle Beispiele sind fiktiv und werden beim Neustart zurückgesetzt.

## Einrichtung auf Windows (einmalig)

1. ZIP in einen normalen Ordner entpacken, z. B. `C:\Projekte\achtplus` (nicht direkt im ZIP arbeiten).
2. Flutter SDK (aktuelle stabile Version) installieren und `flutter\bin` zu PATH hinzufügen: https://docs.flutter.dev/install
3. Für den Windows-Build Visual Studio (nicht nur VS Code) mit dem Workload „Desktopentwicklung mit C++“ installieren: https://docs.flutter.dev/platform-integration/windows/setup
4. Für Android Android Studio und Android SDK einrichten: https://docs.flutter.dev/platform-integration/android/setup . `flutter doctor --android-licenses` ausführen und SDK-Lizenzen prüfen/akzeptieren.
5. `01_Projekt_vorbereiten.bat` doppelklicken. Erzeugt die nativen Projektdateien, lädt SDK-Abhängigkeiten, formatiert den Code und ruft Analyse und Tests auf. Bei einem Fehler nicht blind fortfahren; Fehlermeldung prüfen. Flutter SDK, Android SDK und Build-Abhängigkeiten benötigen bei der Einrichtung Internet. Die fertige Demo-App selbst benötigt kein Internet.
6. `02_Windows_starten.bat` doppelklicken. Es öffnet sich die native Windows-Anwendung. Das Fenster lässt sich mit Windows-Taste + Pfeil rechts anheften. Code-Datei: `lib/main.dart`.
7. `03_Android_APK_bauen.bat` erzeugt bei erfolgreichem Build `build\app\outputs\flutter-apk\app-release.apk`. Für einen ersten privaten Test kann die von Flutter erzeugte APK verwendet werden; für spätere dauerhafte Updates ist ein eigener stabiler Signaturschlüssel erforderlich. Die APK auf das Handy übertragen, über den Dateimanager öffnen und gegebenenfalls die Installation aus dieser Quelle erlauben. Keine Sicherheitswarnungen ungeprüft ignorieren. Alternativ nach Aktivierung von USB-Debugging `flutter devices` und `flutter run -d <Geräte-ID>` verwenden.

## Was in Version 0.1 vorhanden ist

- Startseite: acht Module, +1 Assistent, Einstellungen, Monatsauswahl.
- Bilanz: Demo-Buchungen hinzufügen, Kategorien, Bar/Digital, Datumswahl, Monatsdetails mit kumuliertem Monatssaldo (kein Anfangsbestand).
- Jahresbilanz: berechnet Monats- und Jahresbewegungen aus den gleichen Demo-Buchungen.
- EK/AG: separater IST-/SOLL-Finanzplan, aufklappbare Gruppen, Ausgabenstruktur als Balken. Werte sind fiktive Planwerte, noch nicht editierbar oder mit Buchungen gekoppelt.
- K-Bilanz: Asset-Auswahl und Platzhalter für Transaktionen, Kursdaten und CSV-Export.
- Jahresnotizen und 7T-Notizen: gemeinsame Notizen, mehrere pro Tag, verschieben, bearbeiten, löschen, abhaken. Heute/letzte und nächste sieben Tage; offene alte Notizen bleiben sichtbar. Datumsfilter werden beim nächsten Rendern berechnet, kein Hintergrunddienst.
- Routinen: Beispielaufgaben abhaken; wiederkehrende Berechnung folgt.
- Dokumente: Navigationskonzept mit Schnellzugriff und Ordnern, keine Dateioperationen.
- Assistent: getrennte Jobs/Wohnungen, Wischen oder Ja/Nein, Demo-Freigabe, Suchquellen hinzufügen. Kein Login, keine echte Suche, keine KI und kein Versand.
- Einstellungen: Auswahlvorschau für Offline, Upload, Download und beidseitige Synchronisierung; Sicherheits- und Freigabemodus als Platzhalter.

## Architektur für die nächsten Schritte

1. Datenmodell und verschlüsselte lokale Speicherung implementieren (SQLite-basierte Lösung mit überprüfter Verschlüsselungsbibliothek, Schlüsselverwaltung für Android und Windows). App-Sperre optional; Verschlüsselung nicht optional. Wiederherstellung vor echter Nutzung testen. Keine selbst erfundene Kryptografie.
2. Finanzbuchungen, Planwerte, wiederkehrende Zahlungen, Transfers, Belege und Asset-Transaktionen trennen; Beträge als ganze Cent bzw. exakte Dezimalwerte, nicht als binäre Gleitkommazahlen. CSV-Export erst nach Festlegung der konkreten Zielformate. Originalbelege und verwendete Dokumentversionen erhalten.
3. Verschlüsselter, versionierter JSON-Export; Dropbox OAuth PKCE, Upload zuerst, dann Wiederherstellung und Synchronisierung mit Revisionsprüfung, Konfliktbehandlung und Löschmarkierungen. Dokumente separat verschlüsseln. Keine Klartext-Passwörter im JSON.
4. Assistent modular mit erlaubten Quellen (Suchauftragsmails, manuell geteilte Links, zulässige APIs). Portalname/URL ist eine Konfiguration, kein universeller Login. Zugangsdaten nicht an KI weitergeben. KI-Ausgaben auf Fakten, Anhänge und Empfänger prüfen; automatischer Versand erst nach explizit festgelegten Regeln. Zuverlässige 24/7-Automatisierung benötigt ggf. einen separaten Dienst.

## Prüfen

`flutter analyze` und `flutter test` nach Einrichtung. Die Tests decken Cent-Parsing, Datumswechsel, 400px-Desktop-Layout, Navigation und Notizdialog ab. Zusätzlich manuell auf dem Samsung A40 prüfen: Startzeit, Scrollen, Zurück-Taste, Tastatur, schmale Ansicht, APK-Installation. Der Code ist ein erster Prototyp und noch nicht für produktive Daten geeignet.
