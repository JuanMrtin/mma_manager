// La mediación de anuncios: a cada red se le dice lo que el jugador contestó de
// verdad, nunca un "sí" puesto a mano, y antes de arrancar los anuncios.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/config_anuncios.dart';
import 'package:mma_manager/consentimiento_redes.dart';

String _lista(int cuantos, Iterable<int> si) => [for (int i = 1; i <= cuantos; i++) si.contains(i) ? '1' : '0'].join();

/// La sección nacional del GPP con las tres respuestas (vender, compartir, a medida).
String _nacional(int vender, int compartir, int aMedida) {
  String b = '000001${'01' * 6}';
  for (final v in [vender, compartir, aMedida]) {
    b += v.toRadixString(2).padLeft(2, '0');
  }
  b = b.padRight(72, '0');
  const String l = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_';
  return [for (int i = 0; i < b.length; i += 6) l[int.parse(b.substring(i, i + 6), radix: 2)]].join();
}

void main() {
  bool? appLovin(RespuestaDePrivacidad r) => r.acepta(enGoogle: kAppLovinEnGoogle);
  bool? unity(RespuestaDePrivacidad r) => r.acepta(enGoogle: kUnityEnGoogle, enTcf: kUnityEnTcf);
  final String todos = _lista(11, List.generate(11, (i) => i + 1));

  test('sin respuesta, o fuera de Europa, no se dice nada', () {
    for (final r in [
      const RespuestaDePrivacidad(),
      const RespuestaDePrivacidad(gdpr: 0),
      const RespuestaDePrivacidad(gdpr: 1),
      RespuestaDePrivacidad(gdpr: 0, fines: todos, adicionales: '2~1301.3234~dv.'),
    ]) {
      expect(appLovin(r), isNull);
      expect(unity(r), isNull);
    }
  });

  test('si rechaza, es que no', () {
    final r = RespuestaDePrivacidad(gdpr: 1, fines: _lista(11, []), redes: '', adicionales: '2~~dv.1301.3234');
    expect(appLovin(r), isFalse);
    expect(unity(r), isFalse);
  });

  test('si acepta todo, que sí; por la lista de Google o por la europea', () {
    final google = RespuestaDePrivacidad(gdpr: 1, fines: todos, adicionales: '2~89.1301.3234~dv.43');
    expect(appLovin(google), isTrue);
    expect(unity(google), isTrue);
    final europea = RespuestaDePrivacidad(gdpr: 1, fines: todos, redes: _lista(1600, [755, kUnityEnTcf]), adicionales: '2~~dv.');
    expect(unity(europea), isTrue);
    expect(appLovin(europea), isFalse, reason: 'no aceptó a AppLovin');
  });

  test('ver una red en la lista no es aceptarla, y sin los fines tampoco vale', () {
    expect(appLovin(RespuestaDePrivacidad(gdpr: 1, fines: todos, adicionales: '2~89~dv.1301')), isFalse);
    expect(appLovin(RespuestaDePrivacidad(gdpr: 1, fines: _lista(11, [1, 2, 7]), adicionales: '2~1301~dv.')), isFalse);
    expect(appLovin(RespuestaDePrivacidad(gdpr: 1, fines: todos, adicionales: 'roto')), isFalse);
  });

  test('Estados Unidos: no vender mis datos', () {
    bool? noVender(int a, int b, int c, {String sid = '7', String antes = ''}) =>
        RespuestaDePrivacidad(gpp: 'DBABLA~$antes${_nacional(a, b, c)}.QA', seccionesGpp: sid).noVender;
    expect(noVender(1, 1, 1), isTrue);
    expect(noVender(2, 2, 1), isTrue);
    expect(noVender(2, 2, 2), isFalse);
    expect(noVender(0, 0, 0), isNull);
    expect(noVender(1, 1, 1, sid: '7_2', antes: 'CPXxRfAPXxRfAAfKABENB~'), isTrue);
    expect(noVender(1, 1, 1, sid: '2'), isNull);
    expect(const RespuestaDePrivacidad().noVender, isNull);
    // El ejemplo de la propia especificación no se lee como un "no quiero".
    expect(const RespuestaDePrivacidad(gpp: 'DBABLA~BVVqAAAAAmA.QA', seccionesGpp: '7').noVender, isFalse);
  });

  test('el consentimiento va antes de arrancar, y nunca puesto a mano', () {
    final String m = File('lib/main.dart').readAsStringSync();
    final int arranque = m.indexOf('MobileAds.instance.initialize()');
    expect(arranque, greaterThan(0));
    expect(m.lastIndexOf('await pasarConsentimientoALasRedes();', arranque), greaterThan(m.lastIndexOf('canRequestAds()', arranque)));
    expect('MobileAds.instance.initialize()'.allMatches(m), hasLength(1));
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      expect(f.readAsStringSync(), isNot(matches(r'set(HasUserConsent|GDPRConsent|CCPAConsent|DoNotSell)\((true|false)\)')), reason: f.path);
    }
  });

  test('mientras se prueba, los de Google; los tuyos, en un solo sitio', () {
    expect(AdIds.dePrueba, isTrue);
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      if (f.path.endsWith('config_anuncios.dart')) continue;
      expect(f.readAsStringSync(), isNot(contains('ca-app-pub-')), reason: f.path);
    }
  });
}
