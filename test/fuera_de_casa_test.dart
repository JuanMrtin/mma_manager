// Medio año en las montañas (lib/fuera_de_casa.dart y
// lib/historias_de_las_montanas.dart): que mientras dura no estés en tu
// gimnasio, ni con los tuyos, ni con tu equipo; que nada de lo de aquí te pase
// allí, y que al volver te espere lo tuyo. Y lo demás que te tiene sin entrenar
// o te cambia de sitio (lib/consecuencias.dart).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cercanos.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fuera_de_casa.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/historias.dart';
import 'package:mma_manager/historias_escenas.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/tecnicos_de_la_partida.dart';
import 'package:mma_manager/traduccion/traducir.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/vida.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Manager> _partida() async {
  final bytes = File('test/partidas/v8/peleador.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  final m = (await SaveGame.load())!;
  m
    ..scheduledFight = null
    ..currentOffer = null
    ..currentLeagueOffer = null
    ..pendingSponsorOffer = null
    ..pendingEvent = null
    ..playerGym = null
    ..injuredWeeks = 0
    ..fatigue = 10
    ..money = 200000
    ..fightsLeftOnContract = 4
    ..isProfessional = true
    ..currentGym = availableGyms.firstWhere((g) => g.clave == 'gimnasio.iberia')
    ..currentStaff = availableStaff.lastWhere((s) => s.monthlyCost > 0)
    ..historias = Historias()
    ..consecuencias = Consecuencias()
    ..vida = Vida(estado: EstadoSentimental.pareja, pareja: 'Laura', tension: 20);
  m.currentFighter
    ..age = 27
    ..potentialCap = 85;
  m.tecnicos
    ..oferta = null
    ..acabo = null;
  m.rehacerElEquipo(const []);
  m.asegurarLosTuyos();
  for (final c in m.casa.todos) {
    c.cerca = 60;
  }
  m.mesesEnElGimnasio;
  m.consecuencias.gimnasioDesde = m.mesDeHoy - 20;
  return m;
}

/// Te vas, y contestas la primera.
void _irse(Manager m) {
  expect(m.puedesIrteLejos, isTrue);
  expect(m.empezarHistoria(TipoDeHistoria.lejos), isTrue);
  m.resolveEvent(optionA: true);
}

void _limpiar(Manager m) => m
  ..pendingEvent = null
  ..injuredWeeks = 0
  ..tecnicos.oferta = null
  ..tecnicos.acabo = null;

void main() {
  setUp(() => sembrarAzar(11));
  tearDown(() {
    sembrarAzar(null);
    setLang('es');
  });

  test('al irte cambia todo: gimnasio, compañeros, entrenador y equipo', () async {
    final m = await _partida();
    final Gym antes = m.currentGym!;
    final List<String> gente = [...m.companeros];
    final String? entrenador = m.entrenadorPrincipal?.nombre;
    final int dinero = m.money;
    _irse(m);
    expect(m.fuera, isNotNull);
    expect(m.mesesLejos, 6);
    expect(m.money, lessThanOrEqualTo(dinero));
    expect(m.currentGym!.clave, kEscuelaDeLasMontanas.clave);
    expect(m.currentGym!.clave, isNot(antes.clave));
    expect(m.companeros.toSet().intersection(gente.toSet()), isEmpty);
    expect(m.companeros, isNotEmpty);
    expect(m.entrenadorPrincipal?.nombre, isNot(entrenador));
    expect(m.currentStaff.monthlyCost, 0, reason: 'tu equipo se queda y no cobra');
    expect(m.scheduledFight, isNull);
    expect(m.puedesLlamarAlAgente, isFalse);
  });

  test('allí solo pasa lo de allí, y al volver te espera lo tuyo menos uno', () async {
    final m = await _partida();
    final Gym antes = m.currentGym!;
    final String staff = m.currentStaff.name;
    final List<String> gente = [...m.companeros];
    _irse(m);
    final Set<String> alli = {};
    int avances = 0;
    while (m.fuera != null && avances++ < 200) {
      m.advanceWeek();
      if (m.fuera == null) break;
      expect(m.currentOffer, isNull);
      expect(m.scheduledFight, isNull);
      expect(m.currentGym!.clave, kEscuelaDeLasMontanas.clave, reason: 'avance $avances');
      if (m.pendingEvent case final ev?) {
        alli.add(ev.title);
        // Llamar a casa deja su marca, y no es otra escena.
        expect(m.fuera!.contadas.where((x) => x != 'llamas').length, alli.length - 1, reason: '«${ev.title}» no es de allí');
        // La de volver antes, no: aquí se mira medio año entero.
        m.resolveEvent(optionA: !ev.optionA.contains('volver') && !ev.optionA.contains('más'));
      }
      m
        ..injuredWeeks = 0
        ..tecnicos.oferta = null
        ..tecnicos.acabo = null;
    }
    expect(avances, inInclusiveRange(85, 95));
    expect(alli.length, inInclusiveRange(4, 8), reason: '$alli');
    expect(m.currentGym!.clave, antes.clave);
    expect(m.currentStaff.name, staff);
    final int siguen = gente.where(m.companeros.contains).length;
    expect(siguen, inInclusiveRange(gente.length - 2, gente.length - 1));
    // Y lo cuentas al llegar.
    _limpiar(m);
    for (int i = 0; i < 20 && m.pendingEvent == null; i++) {
      m.advanceWeek();
      m.tecnicos
        ..oferta = null
        ..acabo = null;
    }
    expect(m.historias.abiertas.where((h) => h.tipo == TipoDeHistoria.lejos).length, lessThanOrEqualTo(1));
  });

  test('se guarda estando allí, y sigue igual al abrir', () async {
    final m = await _partida();
    _irse(m);
    for (int i = 0; i < 10; i++) {
      _limpiar(m);
      m.advanceWeek();
    }
    _limpiar(m);
    await SaveGame.save(m);
    final otra = (await SaveGame.load())!;
    expect(otra.fuera, isNotNull);
    expect(otra.fuera!.hasta, m.fuera!.hasta);
    expect(otra.fuera!.gente, m.fuera!.gente);
    expect(otra.currentGym!.clave, kEscuelaDeLasMontanas.clave);
    expect(otra.companeros, m.companeros);
    expect(otra.entrenadorPrincipal?.nombre, m.entrenadorPrincipal?.nombre);
  });

  test('las nueve de allí tienen efecto y se leen en los tres idiomas', () async {
    final m = await _partida();
    _irse(m);
    final Cercano c = m.casa.estan.firstWhere((x) => x.papel == Papel.pareja);
    final List<String> sin = [];
    for (final cual in ['primera', 'maestro', 'barro', 'cobertura', 'nieve', 'boda', 'cuchillo', 'quedarte', 'recado']) {
      for (final a in [true, false]) {
        if (m.fuera == null) _limpiar(m);
        if (m.fuera == null) m.irteLejos(m.casa.estan.isEmpty ? 0 : 1);
        m.fuera!.contadas.clear();
        final ev = m.escenaDeLasMontanas(cual, c);
        m.pendingEvent = ev;
        final String dice = m.resolveEvent(optionA: a);
        expect(m.fuera == null || m.fuera!.contadas.contains(cual), isTrue);
        for (final frase in [ev.title, ev.description, ev.optionA, ev.optionB, dice].expand((x) => x.split('\n'))) {
          expect(frase, isNot(contains('null')));
          if (RegExp(r'^[+-]').hasMatch(frase)) continue;
          for (final l in ['en', 'pt']) {
            setLang(l);
            if (traducir(frase) == frase && RegExp('[a-zñáéíóú]{4}').hasMatch(frase)) sin.add(frase);
          }
          setLang('es');
        }
      }
    }
    expect(sin, isEmpty, reason: sin.join('\n'));
  });

  test('no te vas con algo a medias', () async {
    final m = await _partida();
    expect(m.puedesIrteLejos, isTrue);
    m.injuredWeeks = 3;
    expect(m.puedesIrteLejos, isFalse);
    m.injuredWeeks = 0;
    m.pagarCadaMes('Tu otro trabajo', 900, 12);
    expect(m.puedesIrteLejos, isFalse, reason: 'tienes un trabajo');
    m.dejarDePagar('Tu otro trabajo');
    m.casa.estan.first.cosas.add('enCasa');
    expect(m.puedesIrteLejos, isFalse, reason: 'alguien vive contigo y te necesita');
  });

  test('un rodaje: ni entrenas ni peleas esos días, y luego todo sigue', () async {
    final m = await _partida();
    m.parar(10, 'Un rodaje', lejos: true);
    expect(m.parado, isNotNull);
    expect(m.estasFuera, isTrue);
    expect(m.motivoParaNoEntrenar([kJab]), isNotNull);
    expect(m.puedesLlamarAlAgente, isFalse);
    for (final t in TipoDeHistoria.values.where((t) => t.entreCompaneros)) {
      expect(m.empezarHistoria(t), isFalse, reason: '${t.name} no pasa si no estás');
    }
    final Map<String, int> antes = {...m.currentFighter.subSkills};
    int dias = 0;
    while (m.parado != null && dias++ < 30) {
      _limpiar(m);
      m.trainSubSkills([kJab]);
    }
    expect(dias, 10);
    for (final e in antes.entries) {
      expect(m.currentFighter.subSkills[e.key], lessThanOrEqualTo(e.value), reason: '${e.key} no mejora sin entrenar');
    }
    _limpiar(m);
    expect(m.motivoParaNoEntrenar([kJab]), isNull);
  });

  test('la pelea firmada se retrasa si te coge parado', () async {
    final m = await _partida();
    final rival = m.getLeagueRanking(m.currentLeague!).firstWhere((x) => x.name != m.currentFighter.name);
    final int mes = m.month == 12 ? 1 : m.month + 1;
    m.scheduledFight = ScheduledFight(rival, 1, mes, m.month == 12 ? m.year + 1 : m.year, 10000);
    final int faltaban = m.weeksUntilFight();
    final String dice = m.parar(20, 'Un mes en casa');
    expect(dice, contains(rival.name));
    expect(m.weeksUntilFight(), greaterThan(faltaban));
    expect(m.weeksUntilFight(), greaterThanOrEqualTo(27));
  });

  test('un compañero de baja no está, y vuelve; si te fuiste, no', () async {
    final m = await _partida();
    final f = m.equipo.first;
    m.quedaDeBaja(f, 2);
    expect(m.companeros, isNot(contains(f.name)));
    void mes() {
      if (++m.month > 12) {
        m
          ..month = 1
          ..year += 1;
      }
      m.mesDeLasConsecuencias();
    }

    mes();
    expect(m.companeros, isNot(contains(f.name)));
    mes();
    expect(m.companeros, contains(f.name));

    m.quedaDeBaja(f, 1);
    m.irseA(availableGyms.firstWhere((g) => g.clave == 'gimnasio.barrio'));
    final bool yaEstaba = m.companeros.contains(f.name);
    mes();
    expect(m.companeros.contains(f.name), yaEstaba, reason: 'ya no entrenáis en el mismo sitio');
  });

  test('si te mudas, el de antes queda a horas; y todo ello se guarda', () async {
    final m = await _partida();
    final Gym g = m.currentGym!;
    m.consecuencias.lejosDeAqui[g.clave] = m.mesDeHoy + 12;
    expect(m.sePuedeEntrenarEn(g), isFalse);
    expect(m.gimnasiosAbiertos.map((x) => x.clave), isNot(contains(g.clave)));
    m
      ..parar(5, 'De mudanza')
      ..pelearPeor(4, 3, 'a')
      ..pelearPeor(4, 3, 'b')
      ..quedaDeBaja(m.equipo.first, 3);
    expect(m.castigoPorLoQueArrastras, 0.05, reason: 'con tope');
    final Consecuencias c = Consecuencias.fromJson(jsonDecode(jsonEncode(m.consecuencias.toJson())));
    expect(jsonEncode(c.toJson()), jsonEncode(m.consecuencias.toJson()));
    m.dejarDePelearPeor('a');
    expect(m.castigoPorLoQueArrastras, 0.04);
  });
}
