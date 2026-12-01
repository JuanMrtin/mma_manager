// El juego no lleva nada de apuestas (ni casa, ni cuotas, ni patrocinios), ni de
// drogas, dopaje, alcohol o tabaco. Es lo que se declara en Google Play
// (clasificación de contenido); si vuelve a entrar algo, hay que repetir el
// cuestionario antes de publicar.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/favoritos.dart';
import 'package:mma_manager/traduccion/traducir.dart';

final RegExp _prohibido = RegExp(
    r'(?<![a-záéíóúñãç])(apuest|apost(ar|as|é|ó|ado|ou|ei|avam)|aposta|casino|cassino|amañ|bookmak|betting|gambl)|\b(bet|bets|odds)\b'
    r'|(?<![a-záéíóúñãç])(dopa[jdr]|doping|antidop|cerveza|cerveja|vodka|whisk|alcohol|álcool|borrach|bêbad|drunk|beer|cripto(moned|moed)|crypto|droga|steroid|esteroid|tabaco|tobacco|cigarr|cigarett)|\bCBD\b',
    caseSensitive: false);

void main() {
  test('ningún texto del juego habla de apuestas ni de sustancias, en ningún idioma', () {
    for (final d in kDiccionarios.entries) {
      for (final e in d.value.entries) {
        expect(_prohibido.hasMatch(e.key), isFalse, reason: 'es: ${e.key}');
        expect(_prohibido.hasMatch(e.value), isFalse, reason: '${d.key}: ${e.value}');
      }
    }
  });

  test('ni el código, en lo que se enseña', () {
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart') || f.path.contains('traduccion') || f.path.contains('fighter_database')) continue;
      for (final linea in f.readAsLinesSync()) {
        if (linea.trimLeft().startsWith('//')) continue;
        expect(_prohibido.hasMatch(linea), isFalse, reason: '${f.path}: ${linea.trim()}');
      }
    }
  });

  test('en vez de cuotas, palabras', () {
    expect(comoTeVen(0.95), 'Eres muy favorito');
    expect(comoTeVen(0.6), 'Eres favorito');
    expect(comoTeVen(0.5), 'Pelea igualada');
    expect(comoTeVen(0.2), 'Eres el tapado');
    expect(comoTeVen(0.05), 'Casi nadie cuenta contigo');
    // Lo que se lee de uno encaja con lo del otro.
    expect(comoLeVen(0.8), 'gran favorito');
    expect(comoLeVen(0.2), 'el tapado');
  });
}
