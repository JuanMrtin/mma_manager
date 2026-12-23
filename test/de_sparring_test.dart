// Ir de sparring con otro (lib/de_sparring.dart): cuesta días, cansa, puede
// lesionar, y lo que se gana se queda. Y que las mejoras de los sucesos no se
// borren en el siguiente entrenamiento.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/de_sparring.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/historias.dart';
import 'package:mma_manager/historias_escenas.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/name_overrides.dart';
import 'package:mma_manager/random_events.dart' show Efecto;
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/traduccion/traducir.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'flutter_test_config.dart' show ponerPaqueteDeNombresReales;

Future<Manager> _abrir([String nombre = 'peleador']) async {
  final bytes = File('test/partidas/v8/$nombre.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  final m = (await SaveGame.load())!;
  m
    ..scheduledFight = null
    ..currentOffer = null
    ..pendingEvent = null
    ..fatigue = 0
    ..injuredWeeks = 0
    ..isProfessional = true;
  return m;
}

Fighter _otro(Manager m) => m
    .getLeagueRanking(m.currentLeague!)
    .where((f) => f.name != m.currentFighter.name && !m.companeros.contains(f.name))
    .map((f) => m.delMundo(f.name))
    .whereType<Fighter>()
    .first;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    NameOverrides.ponerCapa(const CapaDeNombres());
    sembrarAzar(1);
  });
  tearDown(() {
    sembrarAzar(null);
    setLang('es');
  });
  tearDownAll(ponerPaqueteDeNombresReales);

  test('aceptar el campamento te lleva ocho días y cobras por sesión', () async {
    final m = await _abrir();
    final Fighter r = _otro(m);
    m.recordarPelea(m.currentFighter, r, resultado: 'W', metodo: 'KO', asalto: 1, titulo: false);
    expect(m.empezarHistoria(TipoDeHistoria.campamento), isTrue);
    final int dinero = m.money;
    m.resolveEvent(optionA: true);
    final DiasDeSparring s = m.deSparring!;
    expect(m.money, dinero, reason: 'se cobra allí, no al aceptar');
    expect((s.total, s.quien), (4, m.historias.abiertas.single.quien));
    final int antes = m.currentAbsWeek;
    String fin = '';
    m.currentFighter.injuryProneness = 99;
    while (m.deSparring != null) {
      m.fatigue = 0;
      fin = m.sesionDeSparring(Ritmo.conCabeza);
    }
    if (m.injuredWeeks == 0) {
      expect(m.currentAbsWeek - antes, 4);
      expect(s.cobrado, s.pago * 4);
      expect(fin, contains('Has cobrado'));
    }
  });

  test('a tope se aprende más, se cansa más y se lesiona más', () async {
    sembrarAzar(5);
    final m = await _abrir();
    final Fighter r = _otro(m);
    final Map<Ritmo, List<double>> x = {};
    for (final ritmo in Ritmo.values) {
      double puntos = 0, fatiga = 0, lesiones = 0;
      for (int i = 0; i < 400; i++) {
        // Desde abajo se mejora a menudo: con sus habilidades de verdad eran diez
        // puntos en total, y ganaba uno u otro según la suerte.
        final Map<String, int> suyas = {for (final k in m.currentFighter.subSkills.keys) k: 60};
        m.currentFighter.subSkills = {...suyas};
        m
          ..scheduledFight = null
          ..currentOffer = null
          ..pendingEvent = null
          ..injuredWeeks = 0
          ..fatigue = 20
          ..irDeSparring(r.id, sesiones: 2);
        m.sesionDeSparring(ritmo);
        if (m.injuredWeeks > 0) {
          lesiones++;
          expect(m.deSparring, isNull, reason: 'lesionado, a casa');
        } else {
          fatiga += m.fatigue;
          for (final e in m.currentFighter.subSkills.entries) {
            puntos += e.value - (suyas[e.key] ?? e.value);
          }
        }
        m.currentFighter
          ..subSkills = suyas
          ..chronicInjuries.clear()
          ..syncStatsFromSubSkills();
      }
      x[ritmo] = [puntos, fatiga, lesiones];
    }
    // ignore: avoid_print
    print('puntos, fatiga y lesiones en 400 sesiones: $x');
    for (int i = 0; i < 3; i++) {
      expect(x[Ritmo.aTope]![i], greaterThan(x[Ritmo.conCabeza]![i]));
    }
    expect(x[Ritmo.aTope]![2], inInclusiveRange(4, 60));
  });

  test('irse antes: ni se cobra lo que falta ni se olvida', () async {
    final m = await _abrir();
    final Fighter r = _otro(m);
    m.recordarPelea(m.currentFighter, r, resultado: 'W', metodo: 'KO', asalto: 1, titulo: false);
    m.empezarHistoria(TipoDeHistoria.campamento);
    m.resolveEvent(optionA: true);
    final int quien = m.deSparring!.quien, antes = m.relacion(quien, m.tuId).afecto;
    m.dejarElSparring();
    expect(m.deSparring, isNull);
    expect(m.historias.abiertas, isEmpty);
    expect(m.relacion(quien, m.tuId).afecto, lessThan(antes));
  });

  test('si los días se van en otra cosa, ya no estás de sparring', () async {
    final m = await _abrir();
    m.irDeSparring(_otro(m).id, sesiones: 3);
    m.restFighter();
    expect(m.deSparring, isNull);
  });

  test('se guarda a medias, y entrenando a otros no se va', () async {
    final m = await _abrir();
    m.irDeSparring(_otro(m).id, sesiones: 3, pago: 400);
    m.currentFighter.injuryProneness = 99;
    m.sesionDeSparring(Ritmo.conCabeza);
    if (m.deSparring != null) {
      await SaveGame.save(m);
      final Manager c = (await SaveGame.load())!;
      expect(c.deSparring!.toJson(), m.deSparring!.toJson());
    }
    final e = await _abrir('entrenador');
    e.irDeSparring(5, sesiones: 2);
    expect(e.deSparring, isNull);
    expect(DiasDeSparring.fromJson(null), isNull);
  });

  test('lo que da un suceso se queda después de entrenar', () async {
    final m = await _abrir();
    final Fighter yo = m.currentFighter..potentialCap = 99;
    for (final k in yo.subSkills.keys.toList()) {
      yo.subSkills[k] = 70;
    }
    yo.syncStatsFromSubSkills();
    String dice = '';
    for (final f in <void Function(Efecto)>[
      (e) => e.pegada(2), (e) => e.lucha(1), (e) => e.sumisiones(1), (e) => e.defensaDerribo(1), (e) => e.iq(1), //
    ]) {
      m.mejorasDeSucesos = (0, 0);
      final e = Efecto(m);
      f(e);
      dice += '${dice.isEmpty ? '' : ' · '}${e.texto}';
    }
    // Lo que dice es lo que ha pasado, habilidad por habilidad.
    expect(yo.subSkills.values.reduce((a, b) => a + b), 70 * yo.subSkills.length + 6, reason: dice);
    expect(dice.split(' · '), hasLength(5));
    final Map<String, int> antes = {...yo.subSkills};
    yo.syncStatsFromSubSkills();
    expect(yo.subSkills, antes);
    for (final l in ['en', 'pt']) {
      setLang(l);
      expect(traducir(dice), isNot(matches(RegExp(r'Cruzado|Patadas|Derribos|Suelo|Juego|Sumision|Estrangulaciones'))), reason: l);
    }
    setLang('es');

    // Tres al año, y ya: lo demás, moral.
    m
      ..mejorasDeSucesos = (0, 0)
      ..currentFighter.morale = 50;
    for (int i = 0; i < 6; i++) {
      Efecto(m).lucha(1);
    }
    expect(yo.subSkills.values.reduce((a, b) => a + b), 70 * yo.subSkills.length + 9);
    expect(yo.morale, 59);
    antes
      ..clear()
      ..addAll(yo.subSkills);

    // Y por encima de tu techo no regala nada.
    m.mejorasDeSucesos = (0, 0);
    yo.potentialCap = 60;
    expect(Efecto(m).pegada(1).deHoy, '');
    expect(yo.subSkills, antes);
  });

  test('lo que se lee, en los tres idiomas', () async {
    final m = await _abrir();
    final Fighter r = _otro(m);
    final Set<String> textos = {};
    for (int i = 0; i < 60; i++) {
      m
        ..scheduledFight = null
        ..injuredWeeks = 0
        ..fatigue = 60
        ..irDeSparring(r.id, sesiones: 1, pago: 500);
      textos.addAll(m.sesionDeSparring(Ritmo.aTope).split('\n'));
    }
    m.injuredWeeks = 0;
    m.irDeSparring(r.id, sesiones: 1);
    textos.addAll(m.dejarElSparring().split('\n'));
    for (final l in ['en', 'pt']) {
      setLang(l);
      for (final x in textos) {
        expect(traducir(x), isNot(x), reason: '$l: $x');
        expect(traducir(x), isNot(matches(RegExp(r'\b(días|días de baja|LESIÓN|RECAÍDA|Derribo|Patadas|vuelves)\b'))));
      }
    }
  });
}
