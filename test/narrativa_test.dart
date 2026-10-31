// La narración del combate no se traduce frase a frase sino LISTA a LISTA:
// el motor pide "dame las frases de golpe a la cabeza" y recibe las del
// idioma activo.
//
// El detalle que hay que vigilar: estas frases NO pueden usar la
// interpolación de Dart. `"$at pega a $def"` se resolvería donde está escrito
// el literal, y estos viven en un mapa. Por eso llevan huecos `{at}`/`{def}`
// que se rellenan al leerlas. Una traducción que se deje un hueco sin poner
// deja la frase coja, y eso es lo que cazan estos tests.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/narrativa.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await setLang('es');
  });

  test('ninguna lista se queda sin algún idioma', () {
    expect(listasIncompletas, isEmpty,
        reason: 'a estas listas les falta un idioma, así que ese jugador '
            'vería la narración en español: $listasIncompletas');
  });

  test('todas las listas tienen frases en los ocho idiomas', () async {
    for (final idioma in kIdiomas) {
      await setLang(idioma);
      for (final clave in ['headSingle', 'bodyStrike', 'ko', 'combo', 'legKick', 'takedown', 'mount', 'backControl', 'guard', 'crowdCheer', 'crowdBoo', 'refWarning', 'cutSpot', 'clinch', 'miss']) {
        final frases = narrativa(clave);
        expect(frases, isNotEmpty,
            reason: '$clave está vacía en $idioma');
        for (final f in frases) {
          expect(f.trim(), isNotEmpty,
              reason: 'frase vacía en $clave/$idioma');
        }
      }
    }
  });

  test('cada frase nombra al atacante', () async {
    for (final idioma in kIdiomas) {
      await setLang(idioma);
      for (final f in narrativa('headSingle')) {
        expect(f.contains('{at}'), isTrue,
            reason: 'sin {at} la frase no dice quién pega [$idioma]: $f');
      }
    }
  });

  test('rellenar los huecos no deja ninguno suelto', () async {
    for (final idioma in kIdiomas) {
      await setLang(idioma);
      for (final clave in ['headSingle', 'bodyStrike', 'ko', 'combo', 'legKick', 'takedown', 'mount', 'backControl', 'guard', 'crowdCheer', 'crowdBoo', 'refWarning', 'cutSpot', 'clinch', 'miss']) {
        for (final f in narrativa(clave)) {
          final montada =
              f.replaceAll('{at}', 'Rojo').replaceAll('{def}', 'Azul');
          expect(huecosSinRellenar(montada), isEmpty,
              reason: 'quedó un hueco sin rellenar en $clave/$idioma: '
                  '$montada');
        }
      }
    }
  });

  test('cambiar de idioma cambia la narración', () async {
    await setLang('es');
    final es = narrativa('headSingle').first;
    await setLang('en');
    final en = narrativa('headSingle').first;
    await setLang('pt');
    final pt = narrativa('headSingle').first;

    expect(en, isNot(es));
    expect(pt, isNot(es));
    expect(pt, isNot(en));
  });

  test('una clave que no existe devuelve lista vacía, no revienta', () {
    expect(narrativa('estaListaNoExiste'), isEmpty);
  });

  test('tf rellena los huecos con los nombres', () async {
    await setLang('es');
    final frase = tf('newGame', {'at': 'X'});
    expect(frase, isNotEmpty);
    // Y con una frase de narrativa de verdad:
    final n = narrativa('headSingle').first
        .replaceAll('{at}', 'Kim Pro')
        .replaceAll('{def}', 'Iker Oteros');
    expect(n.contains('Kim Pro'), isTrue);
    expect(n.contains('{'), isFalse);
  });
}
