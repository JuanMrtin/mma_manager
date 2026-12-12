// Vuelca los guiones del resumen animado para la pelea en 3D (tool/pelea3d).
// Solo escribe el archivo con EXPORTAR_3D=1; si no, comprueba que salen.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/widgets/resumen_animado.dart';

void main() {
  test('los guiones salen para el 3D', () {
    final Map<String, dynamic> g = guionesParaEl3D();
    expect(g.keys, containsAll(['ko', 'paliza', 'derribos', 'fin_mataleon', 'decision']));
    for (final v in g.values) {
      expect((v['a'] as List).length, greaterThan(10));
    }
    if (Platform.environment['EXPORTAR_3D'] == '1') {
      File('tool/pelea3d/guiones.json').writeAsStringSync(jsonEncode(g));
    }
  });
}
