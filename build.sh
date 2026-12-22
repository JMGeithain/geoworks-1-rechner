#!/bin/sh
# Rechner (deutsch) und Calculator (englisch) für das Ensemble-1.2-Profil bauen.
# Aufruf: SDK=/pfad/zu/pcgeos-1-sdk-v2 ./build.sh
#   -> out/RECHNER.GEO (deutsch) und out/en/CALCULAT.GEO (englisch)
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
# Programmsymbol aus dem PCX (für beide Sprachen gleich)
python3 "$HERE/tools/build_icon.py" "$HERE/icon/rechner.pcx" "$HERE/out/icon"

# ---- deutsch: Rechner -------------------------------------------------
: > "$HERE/app/lang.inc"
RECHNER_LANG=de python3 "$HERE/tools/gen_consts.py"
(cd "$SDK" && perl sdk.pl check --project "$HERE/app" && perl sdk.pl build --project "$HERE/app" >/dev/null)
# Hilfetext und Formatläufe für das echte Hilfefenster (Chunks 0x8a/0x8e).
RECHNER_LANG=de python3 "$HERE/tools/gen_helptext.py" 8a 8e "$HERE/out"
SDK="$SDK" perl "$HERE/tools/postbuild.pl" \
    "$SDK/build/rechner/rechner.geo" "$HERE/out/RECHNER.GEO" "$HERE/out/icon" 420 280 de
echo "Gebaut: $HERE/out/RECHNER.GEO"

# ---- englisch: Calculator ---------------------------------------------
# Gleiche Quelle; lang.inc schaltet Texte, Dezimalpunkt und Tausenderkomma um.
EN="$HERE/out/app_en"
rm -rf "$EN"
mkdir -p "$EN" "$HERE/out/en"
cp "$HERE"/app/*.nasm "$HERE"/app/*.inc "$EN"/
echo '%define LANG_EN 1' > "$EN/lang.inc"
sed -e 's/"name": "rechner"/"name": "calculat"/' \
    -e 's/"long_name": "Rechner"/"long_name": "Calculator"/' \
    -e 's/"token": "RECH"/"token": "RCHE"/' "$HERE/app/project.json" > "$EN/project.json"
RECHNER_LANG=en RECHNER_APP="$EN" python3 "$HERE/tools/gen_consts.py"
(cd "$SDK" && perl sdk.pl check --project "$EN" && perl sdk.pl build --project "$EN" >/dev/null)
RECHNER_LANG=en python3 "$HERE/tools/gen_helptext.py" 8a 8e "$HERE/out/en"
SDK="$SDK" perl "$HERE/tools/postbuild.pl" \
    "$SDK/build/calculat/calculat.geo" "$HERE/out/en/CALCULAT.GEO" "$HERE/out/icon" 420 280 en
echo "Gebaut: $HERE/out/en/CALCULAT.GEO"
