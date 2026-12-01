# Patch 0.2.4 – Universelle Asset-Verwaltung

Basis: Patch 0.2.3.1, veröffentlicht als Commit 67eef5b. App-Version 0.2.4+6. Keine neuen Paketabhängigkeiten. Die ZIP ersetzt drei bestehende Dart-Dateien und ergänzt drei Asset-Dateien, einen Test, README, pubspec und dieses Dokument. Andere Module bleiben unverändert.

## Funktionen

- K-Bilanz: Vermögensübersicht, Auswahl sichtbarer Assets, getrennte Kennzahlen für Restbestand, Anschaffungskosten, Nettoinvestition, realisierte und unrealisierte Gewinne/Verluste, Kauf/Verkauf, manuelle Bewertung und Transaktionshistorie. Export der ausgewählten oder aller Positionen als allgemeine CSV (auch archivierte Positionen). Kein Steuerformat oder Asset-CSV-Import.
- Einstellungen: 203 Vorlagen in den 16 Originalgruppen, Suche und Gruppenfilter. Vorlage auswählen, dann konkret benennen und anlegen. Eigene Assets ohne Vorlage anlegen. Namen und Verwahrort editierbar, Einheit/Präzision/Gruppe/Kürzel nach Anlegen gesperrt. Sichtbarkeit und Einbeziehung getrennt. Archivierung erhält Historie; Reaktivierung stellt vorherige Einstellungen wieder her.
- Sieben fiktive Positionen und 13 Transaktionen: Bitcoin, Ethereum, Gold, Silber, MSCI World ETF, Sammlerstück (unbewertet), Litecoin (archiviert, vollständig verkauft). Alle Werte sind Beispiele, keine Live-Kurse.

## Rechenregeln und Grenzen

Beträge in EUR-Cent, Mengen als skalierte BigInt-Werte mit 0–18 Dezimalstellen, Kurse pro Einheit in EUR mit bis zu acht Nachkommastellen. Kaufbetrag ohne Gebühr + Gebühr ergibt Anschaffungskosten; Verkaufserlös abzüglich Gebühr. FIFO (älteste Käufe zuerst) mit centgenauer proportionaler Aufteilung, Restcent bleiben beim Restbestand; gleiche Tage in Eingabereihenfolge. Rückdatierte Verkäufe und das Löschen von Käufen werden abgelehnt, falls irgendein Verkauf ohne ausreichenden Bestand wäre. Keine Leerverkäufe, Derivate- oder Zinslogik, Transfers, Dividenden, Steuern, Splits oder Fremdwährungsumrechnung. Katalogvorlagen stellen mögliche Anlagearten dar, keine speziellen Finanzinstrumentenmodelle. Einheiten/Genauigkeiten sind editierbare Vorschläge, keine Garantie für Börsen- oder Chain-Konventionen. Keine Verknüpfung von Asset-Transaktionen und täglichen Buchungen, damit keine Doppelzählung entsteht.

Marktwert = Menge × zuletzt manuell eingetragener Preis, auf Cent gerundet. Kein Live-Kurs, kein historischer Chart. Fehlende Bewertung eines positiven Bestands wird als unvollständiger Teilwert angezeigt; eine explizite Nullbewertung ist davon getrennt. Verbleibende Anschaffungskosten sind nicht dasselbe wie Nettoinvestition (Käufe inkl. Gebühren minus Nettoverkaufserlöse). Archivierte Assets sind von der Summe ausgeschlossen, auch realisierte Gewinne dieser Positionen. Gebühren nur in EUR. Belegreferenz ist Text, keine Dateiablage. Alle Daten nur im RAM, Export unverschlüsselt; ausschließlich Demodaten verwenden.

## Installation und Prüfung

Vorher 0.2.3.1 sichern. ZIP ins Projekt entpacken; `dart format lib test`, `flutter pub get`, `flutter analyze`, `flutter test`, `flutter run -d windows`. Zehn neue Tests, insgesamt 32 vorgesehen; in der Erstellungsumgebung kein Flutter-/Dart-SDK. Tests noch nicht ausgeführt. Manuell Katalogsuche, eigenes Asset, Kauf/Verkauf, Teilverkauf, fehlende Bewertung, Sichtbarkeit/Einbeziehung/Archivierung, CSV-Ausgabe und schmale Smartphone-Ansicht prüfen. Erst danach committen und APK bauen. Keine Änderung der nativen Projektdateien oder bestehender Abhängigkeiten.
