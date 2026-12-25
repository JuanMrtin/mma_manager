#!/bin/sh
# Rehace supabase/functions/pelea/motor.js a partir del motor del juego. Correrlo
# tras cualquier cambio en el motor o en lib/online. Necesita `dart` en el PATH.
set -e
aqui=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
"$aqui/preparar.sh" "$tmp"
cp "$aqui/entrada.dart" "$tmp/lib/_entrada.dart"
(cd "$tmp" && dart pub get >/dev/null && dart compile js -O2 --no-source-maps -o motor.js lib/_entrada.dart)
destino="$aqui/../functions/pelea/motor.js"
{ echo "globalThis.self = globalThis;"; cat "$tmp/motor.js"; } > "$destino"
rm -rf "$tmp"
echo "Hecho: $destino"
