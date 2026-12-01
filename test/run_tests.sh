#!/bin/sh
# Tests des Rechenwerks und der Rechenlogik im 8086-Emulator (pip: unicorn mpmath pillow).
# Aufruf: SDK=/pfad/zu/pcgeos-1-sdk-v2 test/run_tests.sh
set -eu
cd "$(dirname "$0")"
SDK=${SDK:-"../../pcgeos-1-sdk-v2"}
nasm -f bin -I ../app/ -o harness.bin harness.nasm
nasm -f bin -I "$SDK/tools/ensemble12/" -I ../app/ -o app.bin app_wrap.nasm
python3 test_math.py | tail -30
python3 test_fmt.py | grep Formatfehler
python3 test_app.py | tail -1
python3 fuzz.py | tail -1
