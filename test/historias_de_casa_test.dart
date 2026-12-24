// Las decisiones de lib/historias_de_casa.dart: que cada una nazca de algo que
// encaja, que siga según lo que hiciste, que se cierre, que se lea entera en
// los tres idiomas y que nadie falle sin motivo.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/caracter.dart';
import 'package:mma_manager/cercanos.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/historias.dart';
import 'package:mma_manager/historias_escenas.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/traduccion/traducir.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/vida.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Manager> _abrir() async {
  final bytes = File('test/partidas/v8/peleador.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  return (await SaveGame.load())!;
}

final List<TipoDeHistoria> _deCasa = [for (final t in TipoDeHistoria.values) if (t.deCasa && !t.nueva && !t.deLaVida && !t.aLaLarga) t];

/// Deja la partida lista para que [t] pueda empezar.
void _preparar(Manager m, TipoDeHistoria t, int n) {
  final f = m.currentFighter;
  m
    ..pendingEvent = null
    ..week = 5
    ..currentOffer = null
    ..scheduledFight = null
    ..rivalPedido = null
    ..fatigue = 10
    ..injuredWeeks = 0
    ..money = 200000
    ..isRetired = false
    ..isProfessional = true;
  m.historias = Historias();
  m.consecuencias = Consecuencias();
  m.rehacerElEquipo(const []);
  // Otro mes: el archivo no apunta dos veces el mismo hecho en el mismo mes.
  if (++m.month > 12) {
    m
      ..month = 1
      ..year += 1;
  }
  f.age = 34;
  if (f.socialMediaFollowers < 90000) f.socialMediaFollowers = 90000;
  // Una casa nueva cada vez: otra familia, otra gente.
  m.casa = TuGente();
  m.vida = Vida(estado: EstadoSentimental.casado, pareja: 'Laura', hijos: 1, nacimientos: [m.year - 10], tension: n * 17 % 90);
  m.asegurarLosTuyos();
  for (final c in m.casa.todos) {
    if (c.papel.padres) c.salud = 20;
    if (c.papel != Papel.hijo) c.cerca = 45 + (c.semilla + n) % 45;
  }
  Fighter rival([int i = 0]) => m
      .getLeagueRanking(m.currentLeague!)
      .where((x) => x.name != f.name && !m.companeros.contains(x.name) && m.delMundo(x.name) != null)
      .map((x) => m.delMundo(x.name)!)
      .elementAt(i);
  switch (t) {
    case TipoDeHistoria.prometeme:
      f.history.insert(0, FightRecord(opponentName: rival().name, result: 'L', method: 'KO', round: 1, leagueName: '', ano: m.year, mes: m.month));
    case TipoDeHistoria.nadieLoVeLimpio:
      m.scheduledFight = ScheduledFight(rival(n % 5), 1, m.month + 1 > 12 ? 1 : m.month + 1, m.month + 1 > 12 ? m.year + 1 : m.year, 10000);
    case TipoDeHistoria.vivirSolo:
      m.casa.todos.removeWhere((c) => c.papel == Papel.padre);
      if (!m.casa.todos.any((c) => c.papel == Papel.madre)) {
        m.casa.todos.add(Cercano(clave: 'cerca.madre', nombre: 'Rosa', papel: Papel.madre, nacio: m.year - 75, oficio: Oficio.jubilado, semilla: 5, salud: 40));
      }
    case TipoDeHistoria.amigoCampeon:
      final c = m.equipo.first
        ..weightClass = f.weightClass
        ..leagueTag = rival().leagueTag;
      final bool tuyo = n.isOdd;
      c.rank = tuyo ? 2 : 0;
      f.rank = tuyo ? 0 : 3;
    default:
      break;
  }
}

/// Lo que pasa entre etapa y etapa: el tiempo, y las peleas que haya.
void _pasanMeses(Manager m, Historia h, int n) {
  final f = m.currentFighter;
  h.toca = 0;
  final Fighter? otro = m.persona(h.quien);
  final int dentro = m.month + 1;
  FightRecord una(String contra, String r, String como) => FightRecord(
      opponentName: contra, result: r, method: como, round: 2, leagueName: '', ano: dentro > 12 ? m.year + 1 : m.year, mes: dentro > 12 ? 1 : dentro);
  final bool gana = n % 3 != 0;
  switch (h.tipo) {
    case TipoDeHistoria.prometeme:
      f.history.insert(0, una('Uno Cualquiera', gana ? 'W' : 'L', gana ? 'DEC' : 'KO'));
    case TipoDeHistoria.nadieLoVeLimpio:
      m.scheduledFight = null;
      f.history.insert(0, una(otro!.name, gana ? 'W' : 'L', n % 2 == 0 ? 'KO' : 'DEC'));
    case TipoDeHistoria.secreto:
      otro!.history.insert(0, una('Uno Cualquiera', gana ? 'W' : 'L', 'DEC'));
    case TipoDeHistoria.amigoCampeon:
      if (n % 4 < 2) {
        otro!.rank = 4;
        f.rank = 5;
      }
    case TipoDeHistoria.paraQue:
      if (n.isEven) {
        f
          ..rank = 0
          ..winStreak = 3
          ..titleWins = 3;
      }
      m.money = n.isEven ? 1500000 : 20000;
    default:
      break;
  }
}

void main() {
  tearDown(() {
    sembrarAzar(null);
    setLang('es');
  });

  test('las dieciséis nacen, siguen, se cierran y se leen en los tres idiomas', () async {
    sembrarAzar(4);
    final m = await _abrir();
    final Map<TipoDeHistoria, Set<String>> titulos = {for (final t in _deCasa) t: {}};
    final Set<String> sin = {};
    void leer(RandomEvent ev, String resultado) {
      for (final parte in [ev.title, ev.description, ev.optionA, ev.optionB, resultado]) {
        for (final frase in parte.split('\n')) {
          // Los efectos («+3 moral») se escriben igual en portugués.
          if (RegExp(r'^[+-]').hasMatch(frase)) continue;
          expect(frase, isNot(contains('null')));
          expect(frase.contains('  '), isFalse, reason: frase);
          for (final l in ['en', 'pt']) {
            setLang(l);
            if (traducir(frase) == frase && RegExp('[a-zñáéíóú]{4}').hasMatch(frase)) sin.add('$l · $frase');
          }
          setLang('es');
        }
      }
    }

    for (final t in _deCasa) {
      for (int n = 0; n < 60; n++) {
        _preparar(m, t, n);
        // A veces hay que insistir: el hospital, solo si la salud lo pide.
        bool sale = false;
        for (int i = 0; i < 40 && !sale; i++) {
          sale = m.empezarHistoria(t);
        }
        expect(sale, isTrue, reason: '${t.name} no encuentra con quién');
        final Historia h = m.historias.abiertas.single;
        for (int paso = 0; paso < 5 && m.historias.abiertas.contains(h); paso++) {
          final RandomEvent? ev = m.pendingEvent;
          if (ev == null) {
            _pasanMeses(m, h, n + paso);
            m.contarHistoria(h);
            if (m.pendingEvent == null) break;
            continue;
          }
          titulos[t]!.add(ev.title.replaceAll(m.nombreDeId(h.quien), 'X'));
          leer(ev, m.resolveEvent(optionA: (n >> paso).isEven));
          if (m.isRetired) break;
        }
        if (h.tipo != TipoDeHistoria.prometeme && h.tipo != TipoDeHistoria.nadieLoVeLimpio) {
          // Si os habéis separado, queda por decidir con quién viven tus hijos.
          expect(m.historias.abiertas.where((x) => x.tipo != TipoDeHistoria.laCustodia), isEmpty, reason: '${t.name} se queda a medias ($n)');
        }
      }
    }
    if (Platform.environment['VER'] != null) {
      // ignore: avoid_print
      titulos.forEach((t, s) => print('${t.name}: ${s.length} $s'));
    }
    for (final t in _deCasa) {
      expect(titulos[t]!.length, greaterThanOrEqualTo(3), reason: t.name);
    }
    expect(sin, isEmpty, reason: sin.take(40).join('\n'));
  });

  test('quien te vende tenía un motivo a la vista, y a veces no fue', () async {
    sembrarAzar(9);
    final m = await _abrir();
    int culpables(void Function(Cercano) como) {
      int n = 0;
      for (int i = 0; i < 80; i++) {
        _preparar(m, TipoDeHistoria.exclusiva, i);
        m.casa.todos.forEach(como);
        m.empezarHistoria(TipoDeHistoria.exclusiva);
        n += m.historias.abiertas.single.datos['f'] ?? 0;
        m.pendingEvent = null;
      }
      return n;
    }

    final int buenos = culpables((c) => c.cerca = 92);
    final int malos = culpables((c) => c
      ..cerca = 15
      ..cosas.add('resentido'));
    expect(buenos, lessThan(malos - 30));
    // Ni siquiera el peor lo hace siempre: preguntar sirve de algo.
    expect(malos, lessThan(80));
  });

  test('la promesa se cumple o se rompe, y cumplirla es dejarlo', () async {
    final m = await _abrir();
    _preparar(m, TipoDeHistoria.prometeme, 1);
    expect(m.empezarHistoria(TipoDeHistoria.prometeme), isTrue);
    m.resolveEvent(optionA: true);
    final h = m.historias.abiertas.single;
    _pasanMeses(m, h, 0);
    m.contarHistoria(h);
    expect(m.pendingEvent!.title, 'La promesa');
    m.resolveEvent(optionA: true);
    expect(m.isRetired, isTrue);
    expect(comoEres(m.casa.manera).map((x) => x.$1), contains(Rasgo.lealtad));
  });

  test('con la vida apagada no hay historias de casa, y sola no pregunta', () async {
    sembrarAzar(2);
    final m = await _abrir();
    _preparar(m, TipoDeHistoria.coartada, 0);
    m.opciones.realismo.poner(Sistema.vida, const Ajuste(activo: false));
    expect(m.empezarHistoria(TipoDeHistoria.coartada), isFalse);
    m.opciones.realismo.poner(Sistema.vida, const Ajuste(gestion: Gestion.automatica));
    final int correos = m.buzon.length;
    expect(m.empezarHistoria(TipoDeHistoria.coartada), isTrue);
    expect(m.pendingEvent, isNull);
    expect(m.buzon.length, correos + 1);
  });

  test('si no peleas, lo tuyo no se le carga a tu pupilo', () async {
    final m = await _abrir();
    _preparar(m, TipoDeHistoria.hospital, 0);
    m.isRetired = true;
    final int moral = m.currentFighter.morale;
    final double fatiga = m.fatigue;
    for (int i = 0; i < 40 && m.pendingEvent == null; i++) {
      m.empezarHistoria(TipoDeHistoria.hospital);
    }
    m.resolveEvent(optionA: true);
    expect(m.currentFighter.morale, moral);
    expect(m.fatigue, fatiga);
  });
}
