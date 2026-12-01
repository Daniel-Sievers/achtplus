# 8+1 – Version 0.2.5+7 | Finanzplanung und Visualisierung

Native Flutter-Oberfläche für Windows und Android. Kein Webprojekt. Maximal 400 logische Pixel breit, zentriert auf schwarzen Außenflächen; auf schmalen Geräten passt sich die Breite an. Die Höhe ist flexibel, Inhalte scrollen vertikal.

**Wichtig:** Quellcode, keine fertige APK oder EXE. Version 0.1.1 wurde auf dem Windows-Laptop gebaut, vier Tests bestanden und die APK wurde auf dem Samsung A40 installiert. Version 0.2.1 wurde vom Nutzer erfolgreich ausprobiert. Für 0.2.3 wurden 19 Tests und ein Android-Release-Build erfolgreich ausgeführt. Für 0.2.3.1 wurden eine beanstandungsfreie Analyse, 22 bestandene Tests und der Windows-Start bestätigt (Commit 67eef5b). Version 0.2.4 wurde als Commit 3975c11 veröffentlicht; ein eigener Testnachweis für diese Version liegt hier nicht vor. Version 0.2.5 wurde statisch geprüft, aber noch nicht mit Flutter kompiliert oder getestet. Bitte keine echten Finanzdaten, Passwörter oder Dokumente eingeben. Diese Version speichert nichts dauerhaft und hat noch keine Verschlüsselung. Demodaten und alle Änderungen werden beim Neustart zurückgesetzt.

## Einrichtung auf Windows (einmalig)

1. ZIP in einen normalen Ordner entpacken, z. B. `C:\Projekte\achtplus` (nicht direkt im ZIP arbeiten).
2. Flutter SDK (aktuelle stabile Version) installieren und `flutter\bin` zu PATH hinzufügen: https://docs.flutter.dev/install
3. Für den Windows-Build Visual Studio (nicht nur VS Code) mit dem Workload „Desktopentwicklung mit C++“ installieren: https://docs.flutter.dev/platform-integration/windows/setup
4. Für Android Android Studio und Android SDK einrichten: https://docs.flutter.dev/platform-integration/android/setup . `flutter doctor --android-licenses` ausführen und SDK-Lizenzen prüfen/akzeptieren.
5. `01_Projekt_vorbereiten.bat` doppelklicken. Erzeugt die nativen Projektdateien, lädt SDK-Abhängigkeiten, formatiert den Code und ruft Analyse und Tests auf. Bei einem Fehler nicht blind fortfahren; Fehlermeldung prüfen. Flutter SDK, Android SDK und Build-Abhängigkeiten benötigen bei der Einrichtung Internet. Die fertige Demo-App selbst benötigt kein Internet.
6. `02_Windows_starten.bat` doppelklicken. Es öffnet sich die native Windows-Anwendung. Das Fenster lässt sich mit Windows-Taste + Pfeil rechts anheften. Einstieg: `lib/main.dart`; die zentrale UI liegt in `lib/src/workspace.dart`.
7. `03_Android_APK_bauen.bat` erzeugt bei erfolgreichem Build `build\app\outputs\flutter-apk\app-release.apk`. Für einen ersten privaten Test kann die von Flutter erzeugte APK verwendet werden; für spätere dauerhafte Updates ist ein eigener stabiler Signaturschlüssel erforderlich. Die APK auf das Handy übertragen, über den Dateimanager öffnen und gegebenenfalls die Installation aus dieser Quelle erlauben. Keine Sicherheitswarnungen ungeprüft ignorieren. Alternativ nach Aktivierung von USB-Debugging `flutter devices` und `flutter run -d <Geräte-ID>` verwenden.

## Neuerungen in Version 0.2.5

- Sechs aufklappbare Planungsbereiche; IST/SOLL-Positionen bearbeiten, ergänzen und entfernen. Monatliche Beträge oder Jahresprojektion, Bestände bleiben unverändert.
- Balkendiagramme für IST/SOLL, Ausgabenstruktur und Vermögensaufteilung. Sparen getrennt von laufenden Kosten.
- Optionale Zuordnung jeder Ausgaben-/Sparposition zu einer Bilanz-Kategorie über ihre ID. Buchungen und Planwerte bleiben getrennt. Monats-SOLL ausdrücklich als manuelle Bilanz-Referenz übernehmbar.
- Optionaler Ersatz des manuellen Investitionsbestands durch den bekannten Wert aus der K-Bilanz; fehlende Bewertungen werden ausgewiesen.
- Details: [Patch-Dokumentation](docs/PATCH_0.2.5.md).

## Neuerungen in Version 0.2.4

- 203 durchsuchbare Vorlagen in 16 Anlageklassen, eigene Assets, separate Sichtbarkeit und Einbeziehung, Archivierung.
- Kauf/Verkauf mit exakten Mengen (0–18 Nachkommastellen), Beträgen, Gebühren, Belegreferenz und manuellen Kursen. FIFO-Auswertung als Demo, keine Steuerberechnung.
- 7 fiktive Positionen, 13 Transaktionen, darunter eine unbewertete und eine archivierte Position.
- Separater allgemeiner Asset-CSV-Export, keine automatische Buchung in der Bilanz. Weiterhin EUR, keine Kurs-API.
- Details: [Patch-Dokumentation](docs/PATCH_0.2.4.md).

## Wartungspatch 0.2.3.1

- Flutter 3.50: Migration auf das offizielle `material_ui`-Paket 1.11.1 einschließlich deutscher Lokalisierung und Tests.
- RadioGroup, Dropdown initialValue, Color.withValues; wirkungslose CSV-Speicherparameter entfernt. Importfilter unverändert.
- Windows: Für native Plugins den Entwicklermodus aktivieren (`start ms-settings:developers`).
- Keine neue Finanzfunktion, keine Änderung der Demodaten, weiterhin keine Persistenz.
- Details: [Patch-Dokumentation](docs/PATCH_0.2.3.1.md).

## Neuerungen in Version 0.2.3

- CSV-Import mit datumsgruppierter Vorschau, Konfliktentscheidungen, Hinzufügen/Ersetzen und abschließender Freigabe.
- Export für gewähltes Jahr oder alle Buchungen, leere CSV-Vorlage und Demo-Import.
- Native Dateiauswahl über `file_picker` (Windows/Android), Internet nur für Abhängigkeitsinstallation nötig.
- CSV-Klartext: nur Testdaten. Importierte Daten bleiben im Arbeitsspeicher. Sieben neue Tests (19 vorgesehen).
- Details: [Patch-Dokumentation](docs/PATCH_0.2.3.md).

## Neuerungen in Version 0.2.2

- Bilanz: antippbare Kategorien mit Buchungsdetails, farbigen Referenzwerten, grüner/roter Budgetanzeige und prozentualer Überschreitung.
- Wahl zwischen Kalendermonat (Standard) und den letzten X Kalendertagen bis heute. Referenzen aus manuellen Monatswerten oder historischen vollständigen Monaten, in EK/AG und Bilanz bearbeitbar. Rollierende Referenz = Monatswert × Tage / 30; auf Cent gerundet. 0 oder fehlende Historie = keine positive Referenz.
- Gemeinsame Tagesübersicht für Bilanz und Jahresbilanz; bei leeren Tagen direkt zur Eingabe. Neue Buchungen landen anschließend in der Tagesübersicht.
- Betragsfokus mit Taschenrechner und separater Buchungsprüfung, farbiger Kategorie, leeren Eingabehinweisen und kurz hervorgehobenem Datum. Vier Grundrechenarten, Cent-Rundung, Eingabeprüfung, keine Buchung bis zur finalen Bestätigung.
- Die Demo-Historie aus 0.2.1 bleibt erhalten. Weitere fünf Tests vorgesehen (insgesamt zwölf). Keine neuen Paketabhängigkeiten.
- Bankanbindung bleibt ausdrücklich ein deaktivierter Platzhalter. CSV, Asset-Ausbau, EK/AG-Visualisierung, Speicherung und Verschlüsselung folgen später.

## Neuerungen in Version 0.2.1

- Vier farblich unterscheidbare Finanz-Moduleinstellungen mit anpassbarem Titel und Untertitel.
- Gemeinsame Buchungskategorien mit IDs, Namen und Farben; neue Kategorien, Archivierung und Reaktivierung. Historische Buchungen bleiben erhalten.
- Fiktive Buchungshistorie: 24 abgeschlossene Monate und laufender Monat bis heute.
- Gemeinsamer Finanzzustand im Arbeitsspeicher, EUR als feste Basiswährung; sechs Asset-Definitionen als vorbereiteter Katalog.
- `lib/main.dart` enthält den Start und die Bibliotheksteile; `lib/src/` enthält Kernfunktionen, Modelle, Demo-Daten, App, Workspace und Einstellungswidgets. Der Workspace ist noch nicht pro Bildschirm aufgeteilt.
- Neue Modell- und Widgettests, insgesamt sieben Tests vorgesehen.
- Folgepatches: CSV, Asset-Verwaltung und EK/AG. Keine Verschlüsselung, echte Persistenz oder externe Anbindung.

## Was im bisherigen Prototyp vorhanden ist

- Startseite: acht Module, +1 Assistent, Einstellungen, Monatsauswahl.
- Bilanz: Demo-Buchungen hinzufügen, Kategorien, Bar/Digital, Datumswahl, Monatsdetails mit kumuliertem Monatssaldo (kein Anfangsbestand).
- Jahresbilanz: berechnet Monats- und Jahresbewegungen aus den gleichen Demo-Buchungen.
- EK/AG: separater IST-/SOLL-Finanzplan, aufklappbare Gruppen, Ausgabenstruktur als Balken. Werte sind fiktive Planwerte, noch nicht editierbar oder mit Buchungen gekoppelt.
- K-Bilanz: Asset-Verwaltung, manuelle Bewertung, Kauf/Verkauf, FIFO-Demo und CSV-Export (seit 0.2.4).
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
