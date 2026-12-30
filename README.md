# Kochbuch 1.4.3 für GeoWorks 1

Kochbuch-App für GeoWorks 1 (Ensemble 1.2), gebaut mit dem
pcgeos-1-sdk-v2, analog zum Backbuch. Alle Texte in Berkeley
(Font-ID 0202h), Maus und Tastatur, korrekte Umlaute.

## Installation

1. `fertig/KOCHBUCH.GEO` (65.208 Byte) nach `GEOWORKS\WORLD` kopieren
   und eine vorhandene ältere Fassung damit ersetzen.
2. GeoWorks starten, im GeoManager `WORLD` öffnen und das
   Kochbuch-Symbol (Topf über offenem Buch) doppelt anklicken.

Mehr ist nicht nötig: Alle Rezepte stecken komprimiert in der
einen Datei. Eigene Rezepte und die Einkaufsliste legt das
Programm selbst unter `GEOWORKS\DOCUMENT\KOCHBUCH` an
(`EIGEN.DAT`, `EINKAUF.DAT`).

## Inhalt

Neun Rezeptkategorien, insgesamt 68 Rezepte, jedes mit
Portionen, Zeit, Zutaten mit Mengen, vollständiger
Schritt-für-Schritt-Anleitung bis zum Servieren und Tipp:

- Kalte Küche: 7
- Suppen: 6
- Salate: 7
- Sättigungsreiche Beilagen: 7
- Gemüse: 7 (gebraten, gedünstet, geschmort, überbacken)
- Fleisch - Braten - Kurzgebratenes - Soßen: 15
  (3 Braten, 6 Kurzgebratenes, 6 Soßen, in dieser Reihenfolge
  gegliedert; die Gruppe steht in der Liste hinter dem Titel)
- Fischgerichte: 6
- Eintöpfe: 6
- Desserts: 7

Dazu 6 Menüvorschläge (komplette Menüs aus den vorhandenen
Rezepten, mit Ablaufplan), eine Gewürzkunde mit 16 Einträgen
und eine Kräuterkunde mit 16 Einträgen. Zusammen 106
eingebaute Einträge.

## Neu in 1.4.3

Echte Skalierung: Johannes meldete, 1.4.2 wachse maximiert
nicht mit (Inhalt gleiche Größe, zentriert). Die Haupt-View
hat jetzt die Expand-Bevorzugung 0x8000 (Uki-Muster), feste
große Dokumentgrenzen statt Rückkopplung mit der sichtbaren
Größe und die Knopfleiste Expand-Breite. Maximiert füllen
Ansicht und Inhalt jetzt das Fenster, Knöpfe unten; ab
920×540 Ansicht Berkeley 18 Punkt wie 1.4.2. Johannes hat
1.4.3 auf seinem System bestätigt („phantastisch geworden.
Alles gut.“) und den Upload freigegeben.

## Neu in 1.4.2

Bildschirmfüllend passt sich der Inhalt jetzt an: Ab
920×540 Pixel Ansicht (z. B. maximiert auf einer
1024er-Fläche) wächst die Berkeley-Schrift von 14 auf
18 Punkt (größte Bitmap-Stufe), Anzahl- und Info-Spalten
rücken mit der Fensterbreite nach rechts und die
Editor-Wertspalte ebenfalls. Start- und kleine Fenster
sehen aus wie 1.4.1. Die Infobox nennt jetzt 106 statt
68 Rezepte und zeigt „Version 1.4.2“.

## Neu in 1.4.1

Nur die Infobox: Unter Copyright und Autor steht jetzt
zusätzlich „Programmiert mit Hilfe von KI (Muse, ChatGPT und
Claude)“. Dafür ist die Info-Ansicht 18 Pixel höher
(420×270 statt 420×252, auch bei 640×480 vollständig
sichtbar). Alle übrigen Info-Inhalte, das Logo, Esc/OK,
Hilfe, Menüs, Knöpfe, Rollbalken und die Daten bleiben
unverändert wie in 1.4; die Info zeigt „Version 1.4.1“.

## Neu in 1.4

Das Startfenster ist größer, weil es Johannes etwas zu klein
startete (Hinweiszeile rechts abgeschnitten, Anzahlen eng an
der Roll-Leiste): Der Fenstergroessen-Hinweis `0x4041` an der
Primary steht jetzt auf 70 % × 70 % der Arbeitsfläche
(SpecWinSizeSpec-Verhältnisse `0x82CC`/`0x82CC`) statt
60 % × 60 % (`0x8266`). Als Verhältnis passt sich die
Startgröße dem Bildschirm an und ragt nie über ihn hinaus.
Alle 13 Startzeilen sind sichtbar, die Hinweiszeile ist
vollständig, Suche-Feld und echte Knopfleiste passen ganz
ins Fenster. Schrift exakt wie 1.3, Infobox unverändert nur
mit „Version 1.4“, Hilfe, Esc, Menüs, echte Knöpfe und
Rollbalken erhalten, Daten aus 1.0 bis 1.3 unverändert
lesbar.

## Neu in 1.3

Die Inhaltsschrift ist eine Stufe kleiner, weil sie Johannes
etwas zu groß war (wie beim Backbuch 1.3): Berkeley jetzt
10/11/12/14 statt 11/12/14/15 Punkt je nach Fensterbreite,
Zeilenhöhe Schriftgröße + 6 statt + 8. Die Schwellen
(400/520/760 Pixel) bleiben wie in 1.2, damit es bei jeder
Fensterbreite genau eine Stufe kleiner wird. Dadurch sind
mehr Zeilen sichtbar: im kleinen Startfenster 10 statt 8
Kategorien, maximiert 18 statt 14 Zeilen (alle 15
Fleisch-/Soßen-Rezepte auf einmal). Auch die Hilfe ist eine
Stufe kleiner (Text 11 statt 12, Überschrift 12 statt 14,
Titel 16 statt 18 Punkt) und zeigt mehr Text pro Seite.
Die Status-Hinweise unten sind gekürzt und werden im kleinen
Fenster nicht mehr rechts abgeschnitten; die
Kategorie-Nummern für eigene Rezepte stehen jetzt im Editor
selbst. Der Rezept-Umbruch ist neu kalibriert, damit der
Text maximiert nicht unter den Rollbalken läuft.

Infobox, Menüs, echte Knöpfe und Rollbalken sind unverändert
wie in 1.2 (Info nur mit „Version 1.3“), Hilfe und Esc
bleiben. Daten aus 1.0 bis 1.2 (`EIGEN.DAT`, `EINKAUF.DAT`
in `GEOWORKS\DOCUMENT\KOCHBUCH`) bleiben unverändert
lesbar; einfach die neue `KOCHBUCH.GEO` in `WORLD` über die
alte kopieren. Die Druckdatei bleibt
`GEOWORKS\DOCUMENT\KOCHEINK.TXT`.

## Neu in 1.2

Info wie bei den anderen GeoWorks-1-Programmen: grauer Dialog
mit Möllerjaner-Logo (exakt aus dem PDF-Betrachter übernommen,
`logo.inc`), „Version 1.2 für GeoWorks Ensemble 1.*“,
Beschreibung, „2026 © by Möllerjaner / Johannes Möller, Syhra“,
OK-Knopf, mit Esc zu schließen. „Info über Kochbuch“ steht
jetzt im Datei-Menü (wie beim PDF-Betrachter), nicht mehr im
Hilfe-Menü.

Alle Knöpfe sind echte PC/GEOS-Knöpfe (GenTrigger im
Interface-Block, keine selbst gezeichneten Rechtecke): feste
Knopfleiste unter der Ansicht (Zurück, Suche, Einkauf,
Einkauf+, Neu, Auf, Ab) wie bei PDF-Betrachter und Net, dazu
die echten Knöpfe im Hilfe- und Info-Dialog. Eine je Ansicht
wechselnde Beschriftung ist in GeoWorks 1 nicht belegt
möglich (Moniker-Wechsel-Nachrichten in Basebox wirkungslos
getestet), darum stehen die Modus-Aktionen zusätzlich in den
Menüs: „Rezept speichern“ im Datei-Menü, „Haken
setzen/entfernen“ und „Eintrag löschen“ im Kochbuch-Menü;
Druckdatei steht wie bisher im Datei-Menü. Nach einem
Knopfklick liegt der Tastaturfokus auf dem Knopf (echtes
PC/GEOS-Verhalten, Tab geht die Knöpfe durch); zum Tippen
einmal in die Ansicht klicken.

- Datei-Menü: Neues eigenes Rezept, Rezept speichern,
  Einkaufsliste, Druckdatei schreiben, Info über Kochbuch,
  Verlassen (F3).
- Kochbuch-Menü: Startseite, Menüvorschläge, Gewürzkunde,
  Kräuterkunde, Eigene Rezepte, Haken setzen/entfernen,
  Eintrag löschen.
- Hilfe-Menü: Hilfe zum Kochbuch (F1-Beschleuniger am
  Menüpunkt).

Daten aus 1.0 bis 1.2 (`EIGEN.DAT`, `EINKAUF.DAT`) bleiben
unverändert lesbar; einfach die neue `KOCHBUCH.GEO` in
`WORLD` über die alte kopieren.

## Bedienung

- Kategorie wählen, Eingabe oder Klick öffnet sie; in der Liste
  öffnet Eingabe den Eintrag, Esc geht zurück.
- Im Rezept blättern die Pfeiltasten (rechts/links seitenweise),
  Klick in die obere/untere Texthälfte geht auch.
- Suche: unten ein Wort eingeben und Eingabe drücken. Gesucht
  wird in Titeln, Zutaten und Anleitungen, auch in Menüs,
  Gewürz- und Kräuterkunde und eigenen Rezepten. Umlaute gehen
  auch als ae, oe, ue und ss.
- Einkaufsliste: „Einkauf+“ im Rezept übernimmt alle Zutaten.
  Eigene Einträge unten eingeben, Haken markiert Erledigtes,
  Löschen entfernt den gewählten Eintrag. Die Liste bleibt
  nach dem Neustart erhalten (`DOCUMENT\KOCHBUCH\EINKAUF.DAT`).
- Drucken: „Druckdatei“ schreibt
  `GEOWORKS\DOCUMENT\KOCHEINK.TXT` (CP850, mit Haken). Diese
  Datei im GeoManager doppelt anklicken (Notizblock) oder in
  GeoWrite öffnen und dort über Datei – Drucken ausdrucken.
  Ein direkter Druckknopf aus der App ist in GeoWorks 1 nicht
  belegt möglich, deshalb dieser ehrliche Umweg.
- Eigene Rezepte: „Neu“ führt durch Titel, Kategorie (Zahl
  1–9), Portionen/Zeit, Zutaten und Anleitungsschritte
  (jeweils mit Semikolon getrennt) und Tipp. Gespeichert wird
  in `GEOWORKS\DOCUMENT\KOCHBUCH\EIGEN.DAT`; die Datei wächst
  mit jedem Rezept. Eigene Rezepte erscheinen in ihrer
  Kategorie, unter „Eigene Rezepte“ und in der Suche und
  bleiben nach dem Neustart erhalten. Eine beschädigte
  `EIGEN.DAT` wird gemeldet und nicht überschrieben.

Kategorien für eigene Rezepte: 1 Kalte Küche, 2 Suppen,
3 Salate, 4 Sättigungsreiche Beilagen, 5 Gemüse,
6 Fleisch - Braten - Kurzgebratenes - Soßen, 7 Fischgerichte,
8 Eintöpfe, 9 Desserts.

## Dateien

- `fertig/KOCHBUCH.GEO` – die fertige App (eine Datei nach `WORLD`),
  hashgleich mit `KOCHBUCH.GEO` im Projektordner
- `kochbuch.nasm` – Quellcode (NASM, ein Modul)
- `rezepte.json` – alle Inhalte als Quelle
- `tools/gen_data.py` – erzeugt `data.inc` und die beiden
  Datenblobs `kochbuch-daten1.bin` / `kochbuch-daten2.bin`
  (LZ77-komprimiert in die App eingebettet)
- `data.inc` – generierte komprimierte Daten
- `icon.txt`, `icon-preview.png` – eigenes Icon
- `logo.inc` – Möllerjaner-Logo für den Info-Dialog (aus dem
  PDF-Betrachter übernommen)
- `tests/test_logic.py` – Host-Tests
- `tools/postbuild.pl` – ersetzt den Interface-Block durch
  den echten Objektbaum (Menüs, GenView, Hilfefenster)
- `tools/gen_helptext.py`, `tools/help_de.txt` – Hilfetext
- `build.sh` – Generator + Host-Tests + SDK-Build + Postbuild
- `LIESMICH.TXT` – Kurzanleitung fürs DOS-System
- `TESTBERICHT.md` – Prüfmatrix und Dateigrößen
- `vorschau/` – Screenshots aus der laufenden App (Basebox)

Bauen: `sh build.sh` (SDK-Pfad ggf. per `SDK=...` angeben).

Repository: https://github.com/JMGeithain/geoworks-1-kochbuch

## Vorschau

![Startseite mit Kategorien](vorschau/01-startseite.png)
![Datei-Menü mit Info](vorschau/09-datei-menue-info.png)
![Hilfe im Systemfenster](vorschau/06-hilfe.png)
![Rezept mit Rollbalken](vorschau/03-rezept.png)
![Maximiert](vorschau/08-maximiert.png)
![Info mit Logo](vorschau/07-info.png)
