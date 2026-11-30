// El juego tenía OCHO idiomas en Ajustes y estaba traducido al 2%: dos
// diccionarios distintos —uno de ellos huérfano, sin que lo importara nadie—
// con ~70 claves entre los dos, frente a 3.752 cadenas visibles. Y el idioma
// elegido ni se guardaba: volvía a español en cada arranque.
//
// Estos tests impiden que vuelva a pasar: que ninguna clave se quede coja en
// algún idioma, que el idioma se persista, y que el diccionario no encoja.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/app_lang.dart';

void main() {
  test('los textos legales existen: sin ellos el diálogo enseña la clave', () {
    expect(t('privacyBody'), isNot('privacyBody'));
    expect(t('termsBody'), isNot('termsBody'));
  });

  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await setLang('es');
  });

  test('solo se ofrecen los idiomas con la prosa terminada', () {
    expect(kIdiomas, ['es', 'en', 'pt'],
        reason: 'ofrecer un idioma a medias es peor que no ofrecerlo: el '
            'jugador se encuentra media pantalla en español');
  });

  test('ninguna clave se queda sin traducir en algún idioma', () {
    expect(clavesIncompletas, isEmpty,
        reason: 'a estas claves les falta algún idioma, así que un jugador '
            'las vería en español dentro de una pantalla en inglés: '
            '$clavesIncompletas');
  });

  test('el diccionario no encoge', () {
    // Al unificar los dos sistemas quedaron 217 claves. Si alguien borra
    // texto traducido sin querer, este test lo canta.
    expect(clavesTraducidas, greaterThanOrEqualTo(217),
        reason: 'había 217 claves traducidas y ahora hay $clavesTraducidas');
  });

  test('cambiar de idioma cambia el texto', () async {
    await setLang('es');
    final es = t('newGame');
    await setLang('en');
    final en = t('newGame');
    await setLang('pt');
    final pt = t('newGame');

    expect(es, isNotEmpty);
    expect(en, isNot(es), reason: 'el inglés tiene que diferir del español');
    expect(pt, isNot(es));
    expect(pt, isNot(en));
  });

  test('el idioma sobrevive a cerrar la app', () async {
    await setLang('pt');

    // Simula el arranque: se vuelve a leer del disco.
    await cargarIdioma();

    expect(appLang, 'pt',
        reason: 'antes no se guardaba en ningún sitio y volvía a español en '
            'cada arranque');
    expect(t('newGame'), isNot(t('settings')));
  });

  test('la primera vez, el idioma sale del móvil', () async {
    final dispatcher = TestWidgetsFlutterBinding.instance.platformDispatcher;
    addTearDown(dispatcher.clearLocaleTestValue);
    for (final (movil, esperado) in [
      (const Locale('pt', 'BR'), 'pt'),
      (const Locale('es', 'MX'), 'es'),
      (const Locale('ca', 'ES'), 'es'),
      (const Locale('en', 'GB'), 'en'),
      (const Locale('fr', 'FR'), 'en'),
    ]) {
      SharedPreferences.setMockInitialValues({});
      dispatcher.localeTestValue = movil;
      await cargarIdioma();
      expect(appLang, esperado, reason: 'móvil en $movil');
    }
    // Lo que elige el jugador manda sobre el móvil.
    await setLang('es');
    dispatcher.localeTestValue = const Locale('pt', 'BR');
    await cargarIdioma();
    expect(appLang, 'es');
  });

  test('un idioma inventado se ignora en vez de romper', () async {
    await setLang('es');
    await setLang('xx');
    expect(appLang, 'es', reason: 'no se acepta un código que no existe');
  });

  test('una clave que no existe devuelve la propia clave', () {
    expect(t('estaClaveNoExiste'), 'estaClaveNoExiste',
        reason: 'así el hueco se ve en pantalla en vez de quedar en blanco');
  });

  test('el español nunca está vacío', () async {
    await setLang('es');
    // Se comprueba a través de la API pública: toda clave incompleta ya la
    // caza el test de arriba; aquí se verifica que el texto sale.
    for (final clave in ['newGame', 'settings', 'rest2Days', 'fightDay']) {
      expect(t(clave).trim(), isNotEmpty, reason: 'clave vacía: $clave');
    }
  });
}
