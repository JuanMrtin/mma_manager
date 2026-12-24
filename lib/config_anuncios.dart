// Los ID de los anuncios, en un solo sitio. No son secretos (van dentro de la
// app), pero tienen que ser los de tu cuenta de AdMob.
//
// DÓNDE VA CADA COSA
// - Los bloques de anuncios (los que llevan "/"): aquí abajo. En AdMob, Apps,
//   tu app, Bloques de anuncios.
// - El ID de la aplicación (el que lleva "~") lo leen Android y iOS antes de
//   que arranque el juego, así que no puede ir aquí:
//     Android: android/app/build.gradle.kts, `admobDeLaApp`.
//     iOS:     ios/Runner/Info.plist, `GADApplicationIdentifier`.
// - Las claves de AppLovin, Unity y Pangle (SDK key, Game ID, placement...) NO
//   van en el código: se escriben en el panel de AdMob, en Mediación. AdMob se
//   las pasa a cada red.
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

class AdIds {
  // ── Los tuyos ──
  static const String _recompensado = 'ca-app-pub-1268808441017292/4841902054';
  static const String _intersticial = 'ca-app-pub-1268808441017292/2407310406';
  static const String _recompensadoIos = 'ca-app-pub-1268808441017292/6342685987';
  static const String _intersticialIos = 'ca-app-pub-1268808441017292/8675663296';

  // ── Los de prueba de Google: no se tocan ──
  static const String _pruebaRecompensado = 'ca-app-pub-3940256099942544/5224354917';
  static const String _pruebaIntersticial = 'ca-app-pub-3940256099942544/1033173712';
  static const String _pruebaRecompensadoIos = 'ca-app-pub-3940256099942544/1712485313';
  static const String _pruebaIntersticialIos = 'ca-app-pub-3940256099942544/4411468910';

  /// Los de verdad, solo en lo que se publica: ni en depuración ni en las
  /// versiones de medida (--profile). Pedir los tuyos mientras pruebas puede
  /// costarte la cuenta.
  static const bool dePrueba = !kReleaseMode;

  static String get recompensado => Platform.isIOS
      ? (dePrueba ? _pruebaRecompensadoIos : _recompensadoIos)
      : (dePrueba ? _pruebaRecompensado : _recompensado);

  static String get intersticial => Platform.isIOS
      ? (dePrueba ? _pruebaIntersticialIos : _intersticialIos)
      : (dePrueba ? _pruebaIntersticial : _intersticial);
}
