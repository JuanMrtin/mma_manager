// Las páginas de los atlas 3D que carga cada momento, con los de verdad
// (assets/sprites3d): todas las que se pintan y ninguna de sobra. Cada página
// ocupa de 8 a 17 MB de memoria.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/firma.dart';
import 'package:mma_manager/momentos.dart';
import 'package:mma_manager/widgets/resumen_animado.dart';

/// Los MB que ocupa decodificada una página (VP8X, VP8 o VP8L).
double _mb(String pagina) {
  final Uint8List b = File('assets/sprites3d/$pagina').readAsBytesSync();
  final String tipo = String.fromCharCodes(b.sublist(12, 16));
  int u24(int i) => b[i] | b[i + 1] << 8 | b[i + 2] << 16;
  final (int w, int h) = switch (tipo) {
    'VP8X' => (u24(24) + 1, u24(27) + 1),
    'VP8 ' => ((b[26] | b[27] << 8) & 0x3fff, (b[28] | b[29] << 8) & 0x3fff),
    _ => throw StateError('$pagina: $tipo'),
  };
  return w * h * 4 / 1e6;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Aparcadas, no van en el paquete del juego (pubspec.yaml): del disco.
  setUpAll(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler('flutter/assets',
      (m) async => ByteData.sublistView(File(utf8.decode(m!.buffer.asUint8List(m.offsetInBytes, m.lengthInBytes))).readAsBytesSync())));

  test('cada momento carga las páginas que se ven, y solo esas', () async {
    double antes = 0, ahora = 0, peorAntes = 0, peorAhora = 0;
    int n = 0;
    for (final (TipoDeMomento tipo, ArmaDeFinal? arma) in [
      for (final t in [
        TipoDeMomento.intercambio,
        TipoDeMomento.paliza,
        TipoDeMomento.patadas,
        TipoDeMomento.clinch,
        TipoDeMomento.caida,
        TipoDeMomento.decision,
        TipoDeMomento.derribos,
      ])
        (t, null),
      for (final a in [ArmaDeFinal.gancho, ArmaDeFinal.patadaAlta, ArmaDeFinal.patadaBaja, ArmaDeFinal.higado, ArmaDeFinal.gnp])
        (TipoDeMomento.ko, a),
      (TipoDeMomento.sumisionFinal, ArmaDeFinal.armbar),
    ]) {
      for (int asalto = 1; asalto <= 8; asalto++) {
        for (final int tono in [1, -1]) {
          final r = (await Sprites3d.probarPaginas(MomentoClave(asalto, 'm$asalto', tono, tipo: tipo), arma: arma))!;
          expect(r.carga.containsAll(r.pinta), isTrue,
              reason: '${tipo.name} asalto $asalto: se pintan sin cargar ${r.pinta.difference(r.carga)}');
          final double a = r.clips.fold(0, (s, p) => s + _mb(p)), b = r.carga.fold(0, (s, p) => s + _mb(p));
          antes += a;
          ahora += b;
          if (a > peorAntes) peorAntes = a;
          if (b > peorAhora) peorAhora = b;
          n++;
        }
      }
    }
    // ignore: avoid_print
    print('MB por momento: los clips enteros ${(antes / n).toStringAsFixed(0)} (peor ${peorAntes.toStringAsFixed(0)}); '
        'lo que se ve ${(ahora / n).toStringAsFixed(0)} (peor ${peorAhora.toStringAsFixed(0)})');
    expect(ahora, lessThanOrEqualTo(antes));
  });
}
