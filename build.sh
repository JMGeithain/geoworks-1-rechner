#!/bin/sh
# Rechner für das Ensemble-1.2-Profil bauen.
# Aufruf: SDK=/pfad/zu/pcgeos-1-sdk-v2 ./build.sh
set -eu
cd "$(dirname "$0")"
HERE=$(pwd)
SDK=${SDK:-"$HERE/../pcgeos-1-sdk-v2"}
if [ ! -f "$SDK/sdk.pl" ]; then
    echo "SDK nicht gefunden: $SDK" >&2
    echo "SDK auf das pcgeos-1-sdk-v2-Verzeichnis setzen." >&2
    exit 2
fi
python3 "$HERE/tools/gen_consts.py"
cd "$SDK"
perl sdk.pl check --project "$HERE/app"
perl sdk.pl build --project "$HERE/app" >/dev/null
mkdir -p "$HERE/out"
# Hilfetext und Formatläufe für das echte Hilfefenster (Chunks 0x8a/0x8e).
python3 "$HERE/tools/gen_helptext.py" 8a 8e "$HERE/out"
python3 "$HERE/tools/build_icon.py" "$HERE/icon/rechner.pcx" "$HERE/out/icon"
SDK="$SDK" perl "$HERE/tools/postbuild.pl" \
    "$SDK/build/rechner/rechner.geo" "$HERE/out/RECHNER.GEO" "$HERE/out/icon" 420 280
echo "Gebaut: $HERE/out/RECHNER.GEO"
