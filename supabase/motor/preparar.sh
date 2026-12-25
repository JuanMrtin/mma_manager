#!/bin/sh
# Deja en $1 una copia de lib/ que compila sin Flutter, para el servidor. No
# toca el juego: las pocas piezas de Flutter se cambian en la copia por las de
# supabase/motor/sin_flutter.
set -e
aqui=$(cd "$(dirname "$0")" && pwd)
destino=${1:?falta la carpeta de destino}
mkdir -p "$destino"
cp -r "$aqui/../../lib" "$destino/"
cp -r "$aqui/sin_flutter" "$destino/lib/_sin_flutter"
sed -i "s#'package:flutter/widgets.dart'#'_sin_flutter/flutter.dart'#; s#'package:shared_preferences/shared_preferences.dart'#'_sin_flutter/prefs.dart'#; s#'dart:ui'#'_sin_flutter/flutter.dart'#" \
  "$destino/lib/app_lang.dart" "$destino/lib/name_overrides.dart" "$destino/lib/aspecto.dart"
printf 'name: mma_manager\nenvironment:\n  sdk: ^3.11.4\n' > "$destino/pubspec.yaml"
