// Lo que la App Store rechaza (norma 2.3.10): en un iPhone no se habla de la
// tienda de Android, y la hoja de compartir necesita de dónde salir en un iPad.
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/amigos_screen.dart';
import 'package:mma_manager/cuenta.dart';

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('invitar es solo con el código, y en un iPhone nada nombra a Google', () {
    final e = EstadoDeCuenta.nueva(20261224, Random(4));
    final p = e.perfilPublico(Cuenta.hoy);
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    // Sin enlaces en ningún móvil: se invita solo con el código.
    expect(textoDeInvitacion(e.codigo), contains(codigoFormateado(e.codigo)));
    expect(textoDeInvitacion(e.codigo), isNot(contains('http')));
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    for (final t in [textoDeInvitacion(e.codigo), qrDelPerfil(p), textoDelPerfil(p)]) {
      expect(t.toLowerCase(), isNot(contains('google')), reason: t);
    }
    expect(leerPerfil(qrDelPerfil(p))?.codigo, p.codigo);
    expect(leerCodigoDeInvitacion(textoDeInvitacion(e.codigo)), e.codigo);
  });

  test('los anuncios de iPhone llevan las redes de Google, AppLovin, Unity y Pangle', () {
    final s = File('ios/Runner/Info.plist').readAsStringSync();
    final List<String> l = [for (final m in RegExp(r'<string>([a-z0-9]{10})\.skadnetwork</string>').allMatches(s)) m[1]!];
    expect(l.length, 157);
    expect(l.toSet().length, l.length, reason: 'ninguno repetido');
    // Google, Unity y los que pide Pangle en su guía.
    expect(l, containsAll(['cstr6suwn9', '4dzt52r2t5', '22mmun2rn5', '238da6jt44', 'dbu4b84rxf', '5tjdwbrq8w']));
  });
}
