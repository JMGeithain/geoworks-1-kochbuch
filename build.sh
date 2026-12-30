#!/bin/sh
# Kochbuch 1.4.3 (GeoWorks 1) bauen: Daten erzeugen, Host-Tests, SDK-Build
# plus Nachbearbeitung mit echtem Datei-/Kochbuch-/Hilfe-Menue,
# Hilfefenster und Info-Dialog.
# Aufruf: sh build.sh
#   -> KOCHBUCH.GEO im Projektordner (gehoert auf dem Zielsystem nach WORLD)
# Das SDK wird neben dem Projektordner gesucht (../pcgeos-1-sdk-v2);
# mit SDK=/pfad/zu/pcgeos-1-sdk-v2 laesst sich ein anderer Ort angeben.
# (Eine Versionsnummer kennt project.json nicht; 1.4.3 steht hier und in
# tools/postbuild.pl, die Anzeige im Info-Dialog macht der NASM-Teil.)
set -eu
cd "$(dirname "$0")"
HERE=$(pwd)
SDK=${SDK:-"$HERE/../pcgeos-1-sdk-v2"}
if [ ! -f "$SDK/sdk.pl" ]; then
    echo "SDK nicht gefunden: $SDK" >&2
    echo "SDK auf das pcgeos-1-sdk-v2-Verzeichnis setzen." >&2
    exit 2
fi
mkdir -p "$HERE/out"

# Rezeptdaten (data.inc und die beiden Datenblobs) aus rezepte.json
# erzeugen und die Logik auf dem Host pruefen, bevor gebaut wird.
python3 "$HERE/tools/gen_data.py"
python3 "$HERE/tests/test_logic.py"

# Hilfetext und Formatlaeufe fuer das echte Hilfefenster erzeugen
# (Chunks 0x70/0x74 sind die Attribut-Tabellen im Interface-Block,
# siehe Chunk-Tabelle in tools/postbuild.pl).
python3 "$HERE/tools/gen_helptext.py" 70 74 "$HERE/out"

# SDK-Build: erst die Projektpruefung, dann der eigentliche Bau.
# Ergebnis ist $SDK/build/kochbuch/kochbuch.geo mit minimalem Fenster.
(cd "$SDK" && perl sdk.pl check --project "$HERE" && perl sdk.pl build --project "$HERE")

# Nachbearbeitung: Ressource 3 (Interface-Block) durch den erweiterten
# Objektbaum ersetzen, alles andere bleibt aus dem SDK-Build.
SDK="$SDK" perl "$HERE/tools/postbuild.pl" \
    "$SDK/build/kochbuch/kochbuch.geo" "$HERE/KOCHBUCH.GEO" "$HERE/out"

echo "Gebaut: Kochbuch 1.4.3, $HERE/KOCHBUCH.GEO ($(wc -c < "$HERE/KOCHBUCH.GEO") Byte)"
ls -l "$HERE/KOCHBUCH.GEO"
