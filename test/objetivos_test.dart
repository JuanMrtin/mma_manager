// Objetivos de la temporada (lib/objetivos.dart) y deberes tras la pelea
// (lib/deberes.dart): que salgan según dónde estás, que se cumplan y paguen,
// que caduquen al cerrar el año, que cuenten para el entrenador y que se
// guarden.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/deberes.dart';
import 'package:mma_manager/estadisticas.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/objetivos.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n, {int nivel = 75}) => Fighter(
      name: n, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: nivel, charisma: 70,
    )
      ..wins = 8
      ..losses = 2;

Manager _pro() {
  final l = availableLeagues.firstWhere((x) => x.acronym == 'AFL');
  final m = Manager(name: 'P', currentFighter: _f('Yo'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 6
    ..money = 100000;
  m.currentLeagueOffer = null;
  m.advanceWeek();
  m.pendingEvent = null;
  return m;
}

void _ganar(Manager m, {String metodo = 'DEC'}) {
  m.resolveProfessionalFight(
      opponent: _f('Rival${m.currentFighter.history.length}', nivel: 60)..rank = 99,
      playerWon: true,
      isDraw: false,
      winMethod: metodo,
      round: 3,
      finalPurse: 1000,
      originalContractSize: 6,
      saludCabeza: 95);
  m.revisarObjetivos();
}

EstadisticasPelea _stats({int g = 30, int gl = 70, int d = 0, int di = 0, int rg = 30, int rd = 0, int ct = 0, int rct = 0}) =>
    EstadisticasPelea(
      golpes: g, golpesLanzados: gl, derribos: d, derribosIntentados: di, caidas: 0, sumisiones: 0,
      controlSeg: ct, golpesRival: rg, golpesLanzadosRival: 70, derribosRival: rd,
      derribosIntentadosRival: rd, caidasRival: 0, sumisionesRival: 0, controlSegRival: rct,
    );

void main() {
  group('objetivos', () {
    test('salen según dónde estás', () {
      final campeon = objetivosPara(const MarcadorDeTemporada(rango: 0, seguidores: 10000),
          mes: 1, ligaMaxima: false, rng: Random(1));
      expect(campeon.map((o) => o.tipo), contains(TipoObjetivo.defensas));
      final top3 = objetivosPara(const MarcadorDeTemporada(rango: 3), mes: 1, ligaMaxima: false, rng: Random(1));
      expect(top3.map((o) => o.tipo), contains(TipoObjetivo.titulo));
      final top10 = objetivosPara(const MarcadorDeTemporada(rango: 10), mes: 1, ligaMaxima: false, rng: Random(1));
      expect(top10.first.tipo, TipoObjetivo.top);
      expect(top10.first.meta, 5);
      for (int s = 0; s < 20; s++) {
        final nadie = objetivosPara(const MarcadorDeTemporada(rango: 99), mes: 1, ligaMaxima: true, rng: Random(s));
        expect(nadie.map((o) => o.tipo), isNot(contains(TipoObjetivo.ascenso)),
            reason: 'en la liga más alta no hay a dónde subir');
        expect(nadie, hasLength(3));
      }
      // Empezados tarde, piden menos.
      final tarde = objetivosPara(const MarcadorDeTemporada(rango: 10), mes: 9, ligaMaxima: false, rng: Random(1));
      expect(tarde.firstWhere((o) => o.tipo == TipoObjetivo.victorias).meta, 1);
    });

    test('cuándo se cumplen', () {
      const m = MarcadorDeTemporada(victorias: 2, peleas: 2, finalizaciones: 1, rango: 4, seguidores: 5000);
      expect(cumpleObjetivo(Objetivo(TipoObjetivo.victorias, 2), m), isTrue);
      expect(cumpleObjetivo(Objetivo(TipoObjetivo.top, 5), m), isTrue);
      expect(cumpleObjetivo(Objetivo(TipoObjetivo.titulo, 1), m), isFalse);
      expect(cumpleObjetivo(Objetivo(TipoObjetivo.invicto, 2), m), isFalse, reason: 'solo al cerrar el año');
      expect(cumpleObjetivo(Objetivo(TipoObjetivo.invicto, 2), m, finDeAno: true), isTrue);
      expect(objetivoImposible(Objetivo(TipoObjetivo.invicto, 2), const MarcadorDeTemporada(derrotas: 1)), isTrue);
      expect(cumpleObjetivo(Objetivo(TipoObjetivo.ascenso, 1, base: 30), const MarcadorDeTemporada(prestigio: 45)),
          isTrue);
      for (final t in TipoObjetivo.values) {
        expect(textoDelObjetivo(Objetivo(t, 2)), isNotEmpty);
        expect(premioDelObjetivo(t, 3000), greaterThan(0));
      }
    });

    test('un profesional tiene objetivos, ganando se cumplen y pagan', () {
      final m = _pro();
      expect(m.objetivos, hasLength(3));
      expect(m.objetivosAno, m.year);
      m.objetivos = [Objetivo(TipoObjetivo.victorias, 2), Objetivo(TipoObjetivo.finalizaciones, 1)];
      _ganar(m);
      expect(m.objetivos.first.cumplido, isFalse);
      final int antes = m.money;
      final int rep = m.bonusReputation;
      _ganar(m, metodo: 'KO/TKO');
      expect(m.objetivos.every((o) => o.cumplido), isTrue);
      expect(m.money, greaterThan(antes));
      expect(m.bonusReputation, greaterThan(rep));
      expect(m.avisosDeTemporada, hasLength(2));
    });

    test('al cerrar el año, lo pendiente se falla y llegan los del año siguiente', () {
      final m = _pro();
      final Objetivo pendiente = Objetivo(TipoObjetivo.victorias, 5);
      m.objetivos = [pendiente];
      final int ano = m.year;
      for (int i = 0; i < 400 && m.year == ano; i++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        m.scheduledFight = null;
        m.injuredWeeks = 0;
        m.advanceWeek();
      }
      expect(m.year, ano + 1);
      // La noticia del cierre puede quedar fuera del feed (20) entre las del mundo.
      expect(pendiente.fallado, isTrue);
      expect(m.objetivosAno, m.year);
      expect(m.objetivos, hasLength(3));
    });

    test('tres cumplidos en un año: logro', () {
      final m = _pro();
      m.objetivos = [Objetivo(TipoObjetivo.victorias, 1)];
      _ganar(m);
      final int ano = m.year;
      for (int i = 0; i < 400 && m.year == ano; i++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        m.scheduledFight = null;
        m.injuredWeeks = 0;
        m.advanceWeek();
      }
      expect(m.temporadasRedondas, 1);
      expect(m.unlockedAchievements, contains('season_perfect'));
    });

    test('entrenando, cuentan para tu carrera de entrenador y la confianza', () {
      final m = _pro();
      m.retire('Se retira', voluntaria: true);
      m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(5)).first);
      m.currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'AFL');
      m.isProfessional = true;
      m.revisarObjetivos();
      expect(m.objetivos, isNotEmpty, reason: 'el pupilo nuevo se marca los suyos');
      m.objetivos = [Objetivo(TipoObjetivo.victorias, 1)];
      m.entrenador!.confianza = 50;
      final int exp = m.entrenador!.experiencia;
      _ganar(m);
      expect(m.entrenador!.objetivosCumplidos, 1);
      expect(m.entrenador!.confianza, greaterThan(50));
      expect(m.entrenador!.experiencia, greaterThan(exp));
    });
  });

  group('deberes', () {
    test('salen de cómo acabó y de las estadísticas', () {
      expect(deberesTrasLaPelea(resultado: 'L', metodo: 'SUB (Armbar)')!.claves, contains(kDefSub));
      expect(deberesTrasLaPelea(resultado: 'L', metodo: 'KO/TKO')!.claves, contains(kMovimiento));
      expect(deberesTrasLaPelea(resultado: 'L', metodo: 'DEC', stats: _stats(rd: 4))!.claves, contains(kSprawl));
      expect(deberesTrasLaPelea(resultado: 'W', metodo: 'DEC', stats: _stats(rct: 300))!.claves, contains(kGuardWork));
      expect(deberesTrasLaPelea(resultado: 'L', metodo: 'DEC', stats: _stats(g: 20, rg: 60))!.foco, 'defensa de pie');
      expect(deberesTrasLaPelea(resultado: 'W', metodo: 'DEC', stats: _stats(g: 20, gl: 90, rg: 15))!.foco, 'precisión');
      expect(deberesTrasLaPelea(resultado: 'W', metodo: 'DEC', stats: _stats(d: 0, di: 5, rg: 20))!.claves,
          contains(kDerribo));
      expect(deberesTrasLaPelea(resultado: 'W', metodo: 'KO/TKO', stats: _stats()), isNull,
          reason: 'una victoria limpia antes del límite no deja deberes');
      expect(deberesTrasLaPelea(resultado: 'NC', metodo: 'NC'), isNull);
    });

    test('hacerlos sube lo trabajado; si no, caducan', () {
      final m = _pro();
      expect(m.ponerDeberes(resultado: 'L', metodo: 'DEC', stats: _stats(rd: 4)), contains('defensa del derribo'));
      final int sprawl = (m.currentFighter..initSubSkills()).subSkills[kSprawl]!;
      int sesiones = 0;
      while (m.deberes != null && sesiones < 30) {
        m.pendingEvent = null;
        m.fatigue = 0;
        m.injuredWeeks = 0;
        m.trainSubSkills([kSprawl]);
        sesiones++;
      }
      expect(m.deberes, isNull);
      expect(m.deberesHechos, 1);
      expect(m.currentFighter.subSkills[kSprawl]!, greaterThan(sprawl));
      // Al buzón: no hace falta parar la partida para leerlo.
      expect(m.buzon.any((c) => c.texto.startsWith('Deberes hechos')), isTrue);

      m.ponerDeberes(resultado: 'L', metodo: 'KO/TKO');
      for (int i = 0; i < kAvancesDeDeberes + 1 && m.deberes != null; i++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        m.advanceWeek();
      }
      expect(m.deberes, isNull, reason: 'sin hacerlos, caducan');
      expect(m.deberesHechos, 1);
    });
  });

  test('objetivos y deberes se guardan', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final m = _pro();
    m.objetivos = [Objetivo(TipoObjetivo.top, 5)..cumplido = true, Objetivo(TipoObjetivo.victorias, 2)];
    m.ponerDeberes(resultado: 'L', metodo: 'SUB');
    m.deberes!.sesiones = 2;
    m.temporadasRedondas = 2;
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.objetivos, hasLength(2));
    expect(c.objetivos.first.cumplido, isTrue);
    expect(c.objetivosAno, m.objetivosAno);
    expect(c.deberes!.sesiones, 2);
    expect(c.deberes!.claves, contains(kDefSub));
    expect(c.temporadasRedondas, 2);
  });
}
