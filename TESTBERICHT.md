# Testbericht Kochbuch 1.4.3 für GeoWorks 1

Stand: 30. Dezember 2026. Geprüft in Basebox mit
GeoWorks 1.2.8 deutsch in einer eigenen Kopie der
Referenzumgebung, Display :142, VGA 640x480
(`device = VGA: 640x480 16 Farben`, `driver = VGA.GEO`).

## Version 1.4.3 (30. Dezember 2026)

- Johannes' Screenshots: 1.4.2 maximiert Inhalt gleiche
  Größe zentriert, wuchs nicht mit. Ursache: View ohne
  Expand-Bevorzugung (720x500 fest) und Dokumentgröße als
  Rückkopplung. Fix: bevorzugte Größe 0x8000/0x8000
  (Uki-Muster, Feld 0x2A=7), feste Dokumentgrenzen
  10000x10000, Knopfleiste Expand-Breite 0x4014.
- `KOCHBUCH.GEO`: 65.208 Byte, SHA256
  `4686563d3859797737d968940a64dd7de5c6f1ef0fa7eee974be798ddbe868db`,
  hashgleich `fertig/` und Basebox-`WORLD`. Host-Tests grün.
- Basebox GeoWorks 1.2.8 SVGA 800x600 selbst angesehen:
  Start, Alt+F10 maximiert Ansicht füllt Breite und Höhe,
  Anzahlen rechts, Suche unten, Knöpfe am unteren Rand,
  Datei-Menü, Info „Version 1.4.3“, 106 Rezepte, KI-Zeile,
  ESC schließt nur Info. `vorschau/14-maximiert-143.png`.
- Ehrliche Grenze: 800x600 bleibt unter 920x540, Berkeley
  18 Punkt greift erst auf Johannes' großer Fläche;
  Probevariante 1.4.2 hatte 18 Punkt ohne Überlauf gezeigt.
  Retest maximiert auf seinem System entscheidet.
- Nichts hochgeladen.

## Version 1.4.2 (30. Dezember 2026)

- Bildschirmfüllend mitwachsend: Ab 920×540 Ansicht
  Berkeley 18 statt 14 Punkt, Anzahl-Spalte ohne
  390er-Deckel ans rechte Fensterende, Listen-Info auf
  max(390, halbe Breite), Editor-Wertspalte 280 statt
  190, Titel/Status gedeckelt (Berkeley endet bei 18).
  Infobox: „106 Rezepte“ statt 68, „Version 1.4.2“.
- `KOCHBUCH.GEO`: 65.224 Byte, SHA256
  `955d1945682f94d5026e2c020eb7fcdb7716fcb8217f96156e0aed9156cdce68`,
  hashgleich mit `fertig/KOCHBUCH.GEO` und der in
  Basebox getesteten Datei in `WORLD`. Host-Tests grün.
- Basebox GeoWorks 1.2.8, SVGA 800×600: Startansicht,
  Alt+F10 maximiert (Anzahlen rechts, nichts
  abgeschnitten), Kategorie und Rezept maximiert,
  Datei > Info über Kochbuch („Version 1.4.2“, „106
  Rezepte“, KI-Zeile vollständig), Esc schließt nur die
  Info. Screenshots `vorschau/08-maximiert.png`,
  `vorschau/07-info.png`.
- Ehrliche Grenze: GeoWorks 1 hat hier nur den
  800×600-Treiber, die Ansicht bleibt unter 920×540,
  die 18-Punkt-Stufe griff in der echten Datei darum
  nicht. Geprüft wurde sie mit einer Probevariante
  (gleicher Code, Schwelle nur für den Test gesenkt,
  nicht ausgeliefert): Start/Liste/Rezept/Editor in
  18 Punkt ohne Überlauf oder Überlagerung,
  `vorschau/13-grossbild-18pt-probe.png`. Johannes'
  System entscheidet die echte Großbild-Ansicht.
- Offen: Retest auf Johannes' System (maximiert) und
  Upload-Freigabe; nichts hochgeladen.

## Version 1.4.1 (28. Dezember 2026)

- Nur die Infobox: Unter Copyright/Autor steht jetzt
  „Programmiert mit Hilfe von KI (Muse, ChatGPT und
  Claude)“. Info-View dafür 420x270 statt 420x252
  (`tools/postbuild.pl`), Zeile in Berkeley 10 Punkt mit
  festem X-Anfang 39 (gemessene Breite 342 Pixel; in
  12 Punkt und mit der Breiten-Schätztabelle lief sie
  rechts aus der Box, in Basebox gesehen und korrigiert).
  Alle übrigen Info-Inhalte, Logo, Esc/OK unverändert.
- `KOCHBUCH.GEO`: 65.176 Byte, SHA256
  `f7af7022883b20980becca3daa6bb03c923a5385d595f12d910f6dab370c1afe`,
  hashgleich mit der in Basebox getesteten Datei in
  `WORLD` und mit `fertig/KOCHBUCH.GEO`. Bau:
  `SDK=~/workspace/pcgeos-1-sdk-v2 sh build.sh`
  (Host-Tests bestanden, Daten/Hilfe unverändert erzeugt).
- Basebox 640x480: App aus dem GeoManager (WORLD)
  gestartet, Datei > Info über Kochbuch geöffnet,
  Screenshot `vorschau/07-info.png`: „Version 1.4.1“,
  KI-Zeile vollständig und mittig lesbar, nichts
  abgeschnitten, OK-Knopf sichtbar. Esc schließt die
  Info, erneut geöffnet, OK schließt sie (je Screenshot
  im Testdrive belegt).
- Offen: Retest auf Johannes' System und Upload-Freigabe;
  nichts hochgeladen.


Stand: 16. Dezember 2026 (spät). Geprüft in Basebox mit
GeoWorks 1.2.8 deutsch in einer eigenen Kopie der
Referenzumgebung (`~/workspace/kochbuch-test`, Display :98,
800x600), ohne Dateien anderer Projekte anzufassen.
Johannes zu 1.3: „Beim Kochbuch startet das Fenster auch
etwas zu klein. Richtig wäre wie im zweiten Screenshot“
(Hinweiszeile rechts abgeschnitten, Anzahlen eng am Rand).

## Version 1.4 (16. Dezember 2026, spät)

- `KOCHBUCH.GEO`: 65.096 Byte, SHA256
  `257be7c9971e1e54d690a1af18f02fdcca4e9a8db809198e0704adae3eddc4f2`,
  hashgleich mit der in Basebox getesteten Datei in WORLD
  und mit `fertig/KOCHBUCH.GEO`. Host-Tests (`sh build.sh`)
  alle bestanden.
- Ursache: Der Fenstergroessen-Hinweis `0x4041` an der
  Primary stand auf `0x8266`/`0x8266` = SpecWinSizeSpec
  60 % × 60 % der Arbeitsfläche (PCT_60 = 0x266). Jetzt
  `0x82CC`/`0x82CC` = 70 % × 70 % (PCT_70 = 0x2CC), wie
  Johannes' groesser gezogene Groesse. 65 % Hoehe zeigte in
  Basebox nur 12 der 13 Startzeilen, darum 70 %. Als
  Verhaeltnis ragt das Fenster auf keinem Bildschirm
  hinaus. Bevorzugte View-Groesse im neuen Objektbaum
  720x500 (SDK-Grenze in project.json bleibt 640x460).
  Schrift-Schwellen und -groessen exakt wie 1.3.
- Kaltstart vom GeoManager-Icon (Screenshot
  `vorschau/01-startseite.png`, saubere Daten): Fenster
  ca. 568x434 von 800x600, alle 13 Startzeilen sichtbar,
  Hinweiszeile vollstaendig, Anzahlen mit Abstand zur
  Roll-Leiste, Suche-Feld und echte Knopfleiste ganz im
  Fenster, keine Datei-Fehlermeldung. Zeichnet sofort
  korrekt ohne Klick/Resize.
- Regression in Basebox: Kategorie/Rezept geoeffnet,
  Suche „kartoffel“ (13 Treffer sichtbar), Einkauf+
  (EINKAUF.DAT angelegt), eigenes Rezept angelegt
  (EIGEN.DAT 134 Byte), nach F3-Neustart unter Eigene
  Rezepte (1) und Desserts (8) wiedergefunden, alte
  Testdaten aus 1.3 (4 eigene Rezepte) wurden gelesen,
  Datei-Menue mit „Info ueber Kochbuch“, Info mit Logo
  und „Version 1.4“, Esc schliesst Info, Hilfe ueber
  Hilfe-Menue geoeffnet und mit Esc geschlossen,
  maximiert (alle 13 Zeilen, Knopfleiste vollstaendig)
  und minimiert/wiederhergestellt.
- Offen: F1 in Basebox weiter wirkungslos (Hilfe geht
  ueber Menue); Startgroesse, Schrift und Farben auf
  Johannes' System zu bestaetigen; Druck aus
  Notizblock/GeoWrite und Umlaut-Tastatur wie bisher.

## Version 1.3 (16. Dezember 2026, spät)

- `KOCHBUCH.GEO`: 65.096 Byte, SHA256
  `2a23183ecb3af8dc30ec3acb5b47f5cee8bd322184ccec4d2c7c28dd9f71f649`,
  hashgleich mit der in Basebox (GeoWorks 1.2.8 deutsch,
  eigene Kopie) getesteten Datei in WORLD (`sha256sum`
  verglichen). Host-Tests (`sh build.sh`) alle bestanden.
- Schrift eine Stufe kleiner wie Backbuch 1.3: Berkeley
  BODYFS 10/11/12/14 statt 11/12/14/15 Punkt. Die
  Breitenschwellen 400/520/760 bleiben wie in 1.2 (die
  Backbuch-Schwellen 360/520/900 würden Start- und
  maximiertes Fenster hier um zwei Stufen verkleinern);
  so wird es bei jeder Breite genau eine Stufe kleiner.
  Zeilenhöhe LH = BODY+6 statt BODY+8, Titel weiter
  BODY+5, Status BODY-1 (mind. 9). Menü-/Knopftexte sind
  Systemschrift des UI-Stils, Infobox feste Größen wie 1.2,
  nur „Version 1.3 für GeoWorks Ensemble 1.*“.
- Hilfe eine Stufe kleiner (`tools/gen_helptext.py` elems
  11/11/16/12/11/11/11 statt 12/12/18/14/12/12/12):
  erste Hilfeseite zeigt jetzt bis zum Fleisch-Punkt der
  Kategorien, in 1.2 nur bis zum Ende der Übersicht
  (Screenshots `vorschau/06-hilfe.png`).
- Mehr Zeilen, per Screenshot und ROWS-Rechnung belegt:
  kleines Startfenster (Ansicht ca. 438x270) 1.2 BODY 11,
  LH 19, ROWS 8 (8 Kategorien sichtbar, Status rechts
  abgeschnitten) -> 1.3 BODY 10, LH 16, ROWS 10
  (10 Kategorien bis Menüvorschläge, Status vollständig).
  Maximiert (ca. 632x435) 1.2 BODY 14, LH 22, ROWS 14 ->
  1.3 BODY 12, LH 18, ROWS 18; alle 13 Startzeilen und
  alle 15 Fleisch-/Braten-/Kurzgebratenes-/Soßen-Rezepte
  auf einmal sichtbar (`vorschau/02-fleisch-sossen.png`,
  `08-maximiert.png`). Auswahlbalken, Klickziele und
  Text sitzen sauber, nichts überlappt.
- Statuszeile im kleinen Fenster nicht mehr abgeschnitten:
  Hinweise gekürzt (Start/Liste/Rezept/Einkauf/Editor),
  Kategorie-Nummern 1-9 stehen jetzt als zwei Zeilen im
  Editor selbst (`vorschau/10-editor.png`). Alle
  Statuszeilen in den Screenshots vollständig.
- Rezept-Umbruch neu kalibriert (Faktor 58 statt 68 in
  `compute_cap`): Mit der kleineren Schrift lief der Text
  maximiert sonst rechts unter den Rollbalken (gemessen
  613 px Zeile bei 632 px Ansicht); jetzt gut 40 px Rand,
  klein wie maximiert (`vorschau/03-rezept.png`).
  Rollbalken-Schrittweite in `tools/postbuild.pl` 22 -> 18
  (eine Zeile bei Startbreite 640).
- Geprüft in Basebox, Start vom GeoManager-Icon:
  Startseite/Kategorien klein und maximiert, Rezeptliste,
  Rezeptdetail, Bild ab/auf (Liste und Rezept), Suche
  „kartoffel“ (10 Treffer sichtbar), Einkauf+ (9 Zutaten
  übernommen), Einkaufsliste, Hilfe öffnen/blättern/Esc,
  Datei-Menü mit „Info über Kochbuch“, Info mit Logo und
  Version 1.3, Esc schließt Info (vorher/nachher),
  Editor mit Kategorie-Liste, eigenes Rezept angelegt
  (EIGEN.DAT 268 -> 382 Byte), nach App-Neustart unter
  Eigene Rezepte wiedergefunden (alte 3 plus neues = 4,
  1.2-Daten gelesen), Einkaufsliste mit alten Einträgen
  erhalten (EINKAUF.DAT 462 -> 645 Byte durch Einkauf+),
  Beenden mit F3, Neustart vom Icon. Echte Menüs, Knöpfe
  und Rollbalken wie 1.2 erhalten.
- Offen: F1 löst in Basebox weiter nichts aus (Hilfe geht
  über Menü); Druckdatei in 1.3 nicht erneut geschrieben
  (Code unverändert seit 1.2); Farben/UI-Stil, Umlaut-
  Tastatur und die kleinere Schrift auf Johannes' System
  zu prüfen. Nichts hochgeladen; Upload nach Johannes'
  Freigabe („wenn umgebaut bitte alles auf GitHub
  hochladen“) durch den übergeordneten Agenten.

## Version 1.2 (16. Dezember 2026, spaet, historisch)

- `KOCHBUCH.GEO`: 65.080 Byte, SHA256
  `880a9920ac4fdb2ab999bea19e2c43af32e17b72b466e93666451e9d393991b1`,
  hashgleich mit der in Basebox (GeoWorks 1.2.8 deutsch,
  eigene Kopie) getesteten Datei in WORLD.
- Info-Dialog wie PDF-Betrachter: Logo exakt aus
  `geoworks-pdf-betrachter/app/logo.inc` uebernommen
  (JME-Spirale 72x72), „Version 1.2 fuer GeoWorks Ensemble
  1.*“, Beschreibung, Copyright-Zeilen, OK-Knopf. Per
  Screenshot belegt; Esc schliesst die Info (Screenshot
  vorher/nachher), OK-Knopf ist echter GenTrigger.
- „Info ueber Kochbuch“ im Datei-Menue (Screenshot), aus dem
  Hilfe-Menue entfernt (Hilfe-Menue zeigt nur noch Hilfe).
  Alle Menuepunkte einzeln ausgefuehrt: Datei (Neu, Rezept
  speichern im Editor, Einkaufsliste, Druckdatei schreiben,
  Info, Verlassen/F3), Kochbuch (Startseite, Menuevorschlaege,
  Gewuerz-/Kraeuterkunde, Eigene Rezepte, Haken, Loeschen),
  Hilfe.
- Alle Knoepfe echt (GenTrigger, States 0xC000): feste Leiste
  Zurueck/Suche/Einkauf/Einkauf+/Neu/Auf/Ab unter der View,
  jeder per Maus geklickt und Funktion per Screenshot belegt
  (Suche „kartoffel“, Einkauf+ uebernimmt 7 Zutaten, Auf/Ab
  blaettern, Neu oeffnet Editor, Zurueck/Einkauf wechseln die
  Ansicht). Hilfe-Knoepfe Seite hoch/runter/Schliessen gehen
  (Seite runter in 1.1 nur Klick-Versatz im Test). Keine
  selbst gezeichneten Knoepfe mehr.
- Ehrliche Grenze: Beschriftung je Modus wechseln geht in
  GeoWorks 1 nicht belegt; MSG_GEN_USE_VIS_MONIKER-Kandidaten
  0x4108-0x4110 und REPLACE_VIS_MONIKER_TEXT 0x410E in
  Basebox wirkungslos. Darum feste Leiste wie PDF-Betrachter/
  Net plus Modus-Aktionen in den Menues. Nach Knopfklick
  liegt der Fokus auf dem Knopf; zum Tippen in die Ansicht
  klicken (Tab geht die Knoepfe durch).
- Regression: Kategorie/Rezept, Suche, Einkauf+, Druckdatei
  (KOCHEINK.TXT 546 Byte im Test, Inhalt geprueft), eigenes
  Rezept angelegt und ueber Datei-Menue gespeichert
  (EIGEN.DAT 199 -> 268 Byte, 1.0/1.1-Daten gelesen), nach
  Neustart unter Eigene Rezepte wiedergefunden, Hilfe
  oeffnen/blaettern/schliessen, Bild ab, kleines und
  maximiertes Fenster (Screenshots), Beenden mit F3.
  Host-Tests alle bestanden.
- Offen wie 1.1: F1 loest in Basebox nichts aus (Hilfe geht
  ueber Menue); auf Johannes' System zu pruefen. Kleines
  Fenster: Statuszeile rechts leicht abgeschnitten.

## Gebaute Datei (1.1, historisch)

- `KOCHBUCH.GEO`: 51.892 Byte
- SHA256: `a63c00ec3b9df1489b80d1b597d26e9b52540e54b2d0a36cd502b45cf28cdbd5`
- Die in Basebox getestete Datei in
  `dosdrive/GEOWORKS/WORLD/KOCHBUCH.GEO` ist hashgleich mit
  der Paketdatei (per `sha256sum` verglichen).
- Token `G1KB`, Long-Name „Kochbuch“, Fenster 640×460,
  max. 2048×1536, eigenes Icon (Topf mit Dampf über offenem
  Buch) aus `icon.txt`, im GeoManager sichtbar und per
  Doppelklick startbar.

## Inhalt

68 Rezepte: Kalte Küche 7, Suppen 6, Salate 7,
Sättigungsreiche Beilagen 7, Gemüse 7,
Fleisch - Braten - Kurzgebratenes - Soßen 15 (3 Braten,
6 Kurzgebratenes, 6 Soßen), Fischgerichte 6, Eintöpfe 6,
Desserts 7. Dazu 6 Menüvorschläge, 16 Gewürze, 16 Kräuter.
Gesamt 106 Einträge, LZ77-komprimiert in der App
(Blob 1 roh/komprimiert 40.266/15.940 Byte,
Blob 2 roh/komprimiert 39.236/16.099 Byte).

## Host-Tests

`tests/test_logic.py`, alle bestanden: Kategorien je ≥ 6
Rezepte, gesamt ≥ 68, Menüs/Gewürze/Kräuter vorhanden, Titel
eindeutig, Rezepte vollständig (Portionen, Zeit, Zutaten,
Anleitung, Tipp), alle Menü-Gänge existieren als Rezepte,
Blob-Köpfe und Einträge gültig, Suche (Kartoffel, Paprika,
Petersilie, ae-Normalisierung, Unsinn leer), Einkaufsliste
Haken/Löschen (Logik), Eigen-Format-Roundtrip, CP850-Umlaute.
Der Generator prüft zusätzlich Kategorien, Titel-Eindeutigkeit,
Menü-Titel und Zeichensatz und testet das Entpacken selbst.

## Basebox-Laufzeittests (GeoWorks 1.2.8 deutsch)

Geprüft und per Screenshot belegt:

- Start vom GeoManager-Icon (Doppelklick), Startseite mit
  allen 13 Zeilen (9 Kategorien, Menüvorschläge, Gewürzkunde,
  Kräuterkunde, Eigene Rezepte) und Anzahlen, Berkeley,
  Umlaute korrekt. `DOCUMENT\KOCHBUCH` wird beim Start
  selbst angelegt (mkdir).
- Kategorien geöffnet: u. a. Suppen, Salate,
  Sättigungsreiche Beilagen, Gemüse (gebraten/gedünstet/
  geschmort/überbacken), Fleisch - Braten - Kurzgebratenes -
  Soßen mit sichtbarer Gliederung Braten/Kurzgebratenes/
  Soßen in der Liste, Desserts, Eintöpfe, Gewürzkunde.
- Rezept geöffnet (Zutaten, nummerierte Anleitung, Tipp),
  Blättern per Pfeil ab und Pfeil rechts (seitenweise).
- Menüvorschläge: Liste und Detail mit Menüfolge
  (Vorspeise/Hauptgang/Soße/Beilage/Gemüse/Dessert) und
  Ablaufplan.
- Gewürzkunde-Detail (Geschmack, Verwendung, Dosierung,
  Lagerung, Passt zu).
- Suche: „kartoffel“ findet Rezepte über Titel und Zutaten
  (15+ Treffer), „testsuppe“ findet das eigene Rezept,
  keine Treffer meldet „Keine Treffer gefunden.“.
  Eingabe ohne doppelte Zeichen (Entprellung), Doppel-
  buchstaben („ff“ in Kartoffel) gehen.
- Einkaufsliste: „Einkauf+“ übernimmt 8 Zutaten eines
  Rezepts, eigenen Eintrag ergänzt, abgehakt (`[x]`),
  `EINKAUF.DAT` auf dem Host geprüft, Liste und Haken nach
  App-/Basebox-Neustart noch da.
- Druckdatei: „Druckdatei“ schreibt
  `GEOWORKS\DOCUMENT\KOCHEINK.TXT` (236 Byte im Test),
  Inhalt auf dem Host geprüft: Kopf, Haken, CRLF, CP850-
  Umlaute korrekt. Kein direkter Druck aus der App; Ausdruck
  über Notizblock/GeoWrite (siehe README).
- Eigenes Rezept angelegt (alle sechs Felder), gespeichert
  in `DOCUMENT\KOCHBUCH\EIGEN.DAT` (152 Byte im Test),
  Detail sofort angezeigt; nach Neustart unter „Eigene
  Rezepte (1)“, in der Suppen-Anzahl enthalten und per
  Suche wiedergefunden.
- Beschädigte `EIGEN.DAT`: Statusmeldung „EIGEN.DAT ist
  beschädigt – eigene Rezepte werden nicht überschrieben.“,
  App läuft weiter, Datei unverändert (auf dem Host geprüft),
  danach Original wiederhergestellt.
- Maus: Listen-Klick wählt, Schaltflächen (Einkauf,
  Einkauf+, Neu, Menüs, Druckdatei) per Klick bedient,
  Fenster minimieren und aus der Taskleiste zurückholen.
- Beenden und Neustart der App mehrfach, Daten bleiben.

## Ehrliche Grenzen

- Bild-auf/ab-Tasten: Die GenView fängt sie offenbar selbst
  ab; die Ansicht wird dann leer gezeichnet und erst die
  nächste Eingabe (z. B. Esc/Pfeil) zeichnet neu. Deshalb
  steht in der App nur noch „Pfeile blättern“; Pfeil
  rechts/links blättert seitenweise und ist geprüft.
  Ob das auf echter Hardware genauso ist, kann nur
  Johannes bestätigen.
- Maximiertes Fenster: In Basebox ließ sich das Fenster
  vergrößern (größere Ansicht gezeichnet), ein echtes
  Maximieren per Fensterknopf war mit der Maus-Kalibrierung
  nicht sicher zu treffen; kleines Fenster wurde nicht
  separat erzwungen. Layout rechnet aus der Fenstergröße
  (Schrift 11–15 Punkt), ist aber nur in den gezeigten
  Größen gesehen.
- Kräuterkunde-Detail und Fischgerichte-Liste wurden nicht
  einzeln per Screenshot belegt (gleicher Listen-/Detail-
  Pfad wie Gewürzkunde bzw. andere Kategorien, Inhalte per
  Host-Test geprüft).
- Löschen in der Einkaufsliste und ungültige Kategorie im
  Editor sind per Host-Test/Code geprüft, nicht in Basebox
  geklickt.
- Umlaut-Eingabe per Tastatur: Die Basebox-Testtastatur ist
  QWERTY auf deutsches GEOS-Layout (z/y vertauscht, „;“ kam
  als „ö“ an); Umlaute in Anzeige und Suche (ae-Schreibweise)
  sind geprüft, das Tippen echter Umlauttasten nur über
  Johannes' Tastatur zu bestätigen.
- Farben: Basebox-Aufnahmen vertauschen Rot/Blau; die
  tatsächlichen Farben auf Johannes' System sind von ihm zu
  bestätigen.
- Druck aus Notizblock/GeoWrite über den Spooler wurde nicht
  ausgeführt (kein Drucker in der Testumgebung); geprüft ist
  nur die erzeugte `KOCHEINK.TXT`.
- Schreiben auf echter Hardware (mkdir, EIGEN.DAT,
  EINKAUF.DAT, KOCHEINK.TXT) ist in Basebox geprüft, auf
  Johannes' System noch zu bestätigen.

## Dateigrößen im Paket (1.1, historisch)

- `KOCHBUCH.GEO` 51.892
- `kochbuch.nasm` 93.259
- `rezepte.json` 73.986
- `data.inc` 118.715
- `kochbuch-daten1.bin` 40.266
- `kochbuch-daten2.bin` 39.236
- `tools/gen_data.py` 6.576
- `tests/test_logic.py` 3.833
- `icon.txt` 2.600
- `icon-preview.png` 1.572
- `LIESMICH.TXT` 2.449
- `README.md` und `TESTBERICHT.md` siehe Paketinhalt
- `build.sh` 540
- `project.json` 453
- `vorschau/01-startseite.png` 19.810
- `vorschau/02-fleisch-sossen.png` 25.448
- `vorschau/03-rezept.png` 20.356
- `vorschau/04-einkaufsliste.png` 18.296
- `vorschau/05-menue.png` 20.833

Nichts wurde auf GitHub hochgeladen; erst Johannes' Retest
und Freigabe.

## 1.1 (16. Dezember 2026, Basebox, GeoWorks 1.2.8 deutsch)

- Start vom GeoManager-Icon, Menüleiste Datei/Kochbuch/Hilfe.
- Datei-Menü: Neues eigenes Rezept (angelegt, EIGEN.DAT
  152 -> 199 Byte, nach Neustart wiedergefunden, 1.0-Daten
  gelesen), Einkaufsliste (1.0-Daten mit Haken), Druckdatei
  (DOCUMENT\KOCHEINK.TXT auf dem Host geprüft), Verlassen/F3.
- Kochbuch-Menü: Startseite, Menüvorschläge, Gewürzkunde,
  Kräuterkunde, Eigene Rezepte.
- Hilfe-Menü: echtes Hilfefenster mit formatiertem Text,
  eigener Bildlaufleiste, Seite hoch/runter, Schließen/Esc;
  Info über Kochbuch zeigt Version 1.1, OK/Esc.
- Echte Scroll-Leisten: Maus-Klick in die Laufbahn in Liste
  und Hilfe, Bild auf/ab in Liste und Rezeptdetail, Pfeile
  über den sichtbaren Bereich hinaus (Auswahl bleibt sichtbar).
- Suche, Einkauf+ (6 Zutaten übernommen), maximiertes
  Fenster, Beenden und Neustart.
- KOCHBUCH.GEO 61.444 Byte, SHA256
  81ce00acf4f84011c6cb90cbd7bbd682d018c31c818c659edf7d8e2bfe5a4fd9,
  hashgleich mit der in Basebox getesteten Datei.
- Ehrlich offen: F1 löste in Basebox nichts aus (Beschleuniger
  steht am Menüpunkt, Hilfe geht über Menü und Hilfe-Knopf);
  Seite-runter-Knopf im Hilfefenster ohne sichtbare Wirkung
  (Bildlaufleiste geht). Beides auf Johannes' System prüfen.
