// Las fotos de las apps (tool/imagenes/ia.py y elegir.py): que estén todas
// las que la app pide y que a cada nombre le toque siempre la misma.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/medios.dart';
import 'package:mma_manager/videos.dart';
import 'package:mma_manager/widgets/canal_ui.dart';
import 'package:mma_manager/widgets/imagenes_apps.dart';
import 'package:mma_manager/widgets/imagenes_cuentas.dart';
import 'package:mma_manager/widgets/recortes_datos.dart';

void main() {
  test('están todas las imágenes que pide la app', () {
    final List<String> rutas = [
      for (final e in Escena.values)
        for (int i = 0; i < 60; i++) ...[rutaDeEscena(e, i), rutaDeEscena(e, 'Peleador $i')],
      for (int i = 0; i < 60; i++) ...[rutaDeRetrato('Persona $i'), rutaDeRetrato('Persona${i}a'), rutaDeCaraDePeleador('P $i')],
      // Los peleadores recortados de las miniaturas (tool/imagenes/recortes.py).
      for (int i = 0; i < kRecortes.length; i++) 'assets/imagenes/recorte_$i.webp',
      // Los creadores reales (lib/creadores.dart): su foto y la cabecera de
      // su canal; los medios son ellos.
      for (final c in kCreadores) ...[c.foto, ?c.cabecera],
      for (final c in kCanales.where((c) => c.real)) creadorDelCanal(c.id)!.foto,
      for (final m in kMedios) creadorDe(m.id)!.foto,
    ];
    final List<String> faltan = rutas.toSet().where((r) => !File(r).existsSync()).toList();
    expect(faltan, isEmpty, reason: 'correr python tool/imagenes/elegir.py');
    // Los recuentos son los de la carpeta: ninguna que sobre sin usar.
    for (final MapEntry<String, int> e in kCuentasDeImagenes.entries) {
      final String prefijo = Escena.values.any((x) => x.name == e.key) ? 'escena_${e.key}_' : '${e.key}_';
      final int hay = Directory('assets/imagenes').listSync().where((f) => f.uri.pathSegments.last.startsWith(prefijo)).length;
      expect(hay, e.value, reason: e.key);
    }
    expect(kRecortes, isNotEmpty, reason: 'correr python tool/imagenes/recortes.py');
    expect(Directory('assets/imagenes').listSync().where((f) => f.uri.pathSegments.last.startsWith('recorte_')).length, kRecortes.length);
    // En Tubo solo hay canales de verdad: los inventados se quitaron.
    expect(kCanales.where((c) => !c.real).map((c) => c.id), isEmpty);
    // Y van en el paquete.
    expect(File('pubspec.yaml').readAsStringSync(), contains('assets/imagenes/'));
  });

  test('a cada nombre, siempre la misma imagen; retratos de mujer para nombres de mujer', () {
    expect(rutaDeEscena(Escena.guardia, 'Iker Ramos'), rutaDeEscena(Escena.guardia, 'Iker Ramos'));
    expect(rutaDeCaraDePeleador('Iker Ramos'), rutaDeCaraDePeleador('Iker Ramos'));
    if (cuantasDe('persona_m') > 0) {
      expect(rutaDeRetrato('Marta Ruiz'), contains('persona_m'));
      expect(rutaDeRetrato('Inés Soler'), contains('persona_m'));
    }
    expect(rutaDeRetrato('Iván Soler'), contains('persona_h'));
    expect(rutaDeRetrato('@sergio_mma'), contains('persona_h'));
    // Todas las fotos de la escena salen con nombres variados.
    final Set<String> vistos = {for (int i = 0; i < 300; i++) rutaDeEscena(Escena.guardia, 'Nombre $i')};
    expect(vistos.length, cuantasDe('guardia'));
  });
}
