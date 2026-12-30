// El mercado de promotoras vivo (lib/mercado.dart) y las opciones avanzadas de
// la partida (lib/opciones_partida.dart): quiebras, fondos, fusiones y
// asaltos con su efecto en el mundo y en tu carrera; las ligas que no se
// tocan; que cada partida empieza con las ligas de fábrica; y que las
// opciones mueven de verdad el juego.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/mercado.dart';
import 'package:mma_manager/opciones_partida.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart' show ligaDeEtiqueta;
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: 72, grappling: 72, submissions: 72, takedownDefense: 72,
      power: 72, cardio: 72, chin: 72, discipline: 70,
      injuryProneness: 75, fightIq: 72, charisma: 60,
    );

League _liga(String acr) => availableLeagues.firstWhere((l) => l.acronym == acr);

void _coronar(Manager m, String acr) {
  final String peso = m.currentFighter.weightClass;
  m.leagueChampions['${acr}_$peso'] = LeagueChampion(acr, peso, m.currentFighter.name, monthWon: m.month, yearWon: m.year);
  m.currentFighter.rank = 0;
}

Manager _mgr(String liga) {
  final m = Manager(name: 'P', currentFighter: _f('Yo'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = _liga(liga)
    ..fightsLeftOnContract = 3
    ..money = 100000;
  m.currentLeagueOffer = null;
  m.rellenarPlantillas();
  return m;
}

int _plantilla(Manager m, String acr) => m.mundo.where((f) => ligaDeEtiqueta(f.leagueTag) == acr).length;

void main() {
  tearDown(() => Manager(name: 'P', currentFighter: _f('X'))); // las ligas, de fábrica

  test('una quiebra reparte la plantilla, deja libre al jugador y la liga vuelve', () {
    final m = _mgr('OKT');
    expect(_plantilla(m, 'OKT'), greaterThan(0));
    m.quebrarLiga(_liga('OKT'));
    expect(m.ligaActiva(_liga('OKT')), isFalse);
    expect(_plantilla(m, 'OKT'), 0, reason: 'sus peleadores se van a otras ligas');
    expect(m.currentLeague, isNull, reason: 'tu promotora ha cerrado: agente libre');
    expect(m.avisosDeTemporada.join(), contains('cerrado'));
    expect(m.objetivosActivos.keys.any((k) => k.startsWith('OKT|')), isFalse, reason: 'el mundo no la rellena');
    // Vuelve en dos o tres años.
    final int vuelve = m.estadoDeLigas['OKT']!.vuelve;
    expect(vuelve, inInclusiveRange(m.year + 2, m.year + 3));
  });

  test('en enero, con la carrera en marcha, vuelve la quebrada y se acaba el dinero del fondo', () {
    final m = _mgr('UFA');
    m.quebrarLiga(_liga('OKT'));
    m.comprarLiga(_liga('KSV'));
    final int fin = [m.estadoDeLigas['OKT']!.vuelve, m.estadoDeLigas['KSV']!.hasta].reduce((a, b) => a > b ? a : b);
    for (int i = 0; i < 1200 && (m.year < fin || m.month < 2); i++) {
      m
        ..pendingEvent = null
        ..currentOffer = null
        ..currentLeagueOffer = null;
      m.advanceWeek();
    }
    final tipos = [for (final x in m.movimientosDelMercado) (x.tipo, x.liga)];
    expect(tipos, contains((TipoDeMovimiento.relanzamiento, 'OKT')));
    expect(tipos, contains((TipoDeMovimiento.finDelDinero, 'KSV')));
    expect(m.movimientosDelMercado.every((x) => x.mes >= 1 && x.mes <= 12), isTrue);
    expect(m.noticias.every((x) => x.mes >= 1 && x.mes <= 12), isTrue);
  });

  test('un fondo compra una liga: más prestigio, bolsas dobles y ficha estrellas', () {
    final m = _mgr('UFA');
    final League l = _liga('KSV');
    final int prestigio = l.prestige;
    final int bolsa = l.basePurse;
    final int antes = _plantilla(m, 'KSV');
    m.comprarLiga(l);
    expect(l.prestige, greaterThan(prestigio));
    expect(l.basePurse, bolsa * 2);
    expect(_plantilla(m, 'KSV'), greaterThanOrEqualTo(antes));
    expect(m.movimientosDelMercado.first.tipo, TipoDeMovimiento.fondo);
  });

  test('una fusión: la grande absorbe a la chica y tu contrato sigue', () {
    final m = _mgr('MPL');
    m.fusionarLigas(_liga('MPL'), _liga('OCG'));
    expect(m.ligaActiva(_liga('MPL')), isFalse);
    expect(m.estadoDeLigas['MPL']!.absorbidaPor, 'OCG');
    expect(m.currentLeague?.acronym, 'OCG');
    expect(m.fightsLeftOnContract, 3);
    expect(_plantilla(m, 'MPL'), 0);
  });

  test('campeón de la absorbida: llegas de aspirante y lo siguiente es la unificación', () {
    final m = _mgr('MPL');
    m.getLeagueRanking(_liga('OCG'));
    final String? campeon = m.getChampion('OCG', m.currentFighter.weightClass)?.fighterName;
    expect(campeon, isNotNull);
    _coronar(m, 'MPL');
    m.fusionarLigas(_liga('MPL'), _liga('OCG'));
    expect(m.currentFighter.rank, 1);
    expect(m.currentFighter.rankString, 'CAMPEÓN DE ${_liga('MPL').siglas}');
    expect(m.avisosDeTemporada.join(), contains(campeon!));
    for (int i = 0; i < 80 && m.currentOffer == null; i++) {
      m.pendingEvent = null;
      m.advanceWeek();
    }
    expect(m.currentOffer?.opponent.name, campeon);
    expect(m.unificacionContra(m.currentOffer!.opponent), _liga('MPL').siglas);
  });

  test('campeón de la grande: el campeón de la absorbida viene a unificar', () {
    final m = _mgr('OCG');
    m.getLeagueRanking(_liga('MPL'));
    final String? otro = m.getChampion('MPL', m.currentFighter.weightClass)?.fighterName;
    expect(otro, isNotNull);
    _coronar(m, 'OCG');
    m.fusionarLigas(_liga('MPL'), _liga('OCG'));
    expect(m.currentFighter.rank, 0);
    for (int i = 0; i < 80 && m.currentOffer == null; i++) {
      m.pendingEvent = null;
      m.advanceWeek();
    }
    expect(m.currentOffer?.opponent.name, otro,
        reason: 'pelea ${m.scheduledFight?.opponent.name}, baja ${m.injuredWeeks}, suspensión ${m.suspensionMedica}, '
            'peleas de contrato ${m.fightsLeftOnContract}, liga ${m.currentLeague?.acronym}, puesto ${m.currentFighter.rank}');
    expect(m.unificacionContra(m.currentOffer!.opponent), _liga('MPL').siglas);
    expect(m.delMundo(otro!)!.rankString, 'CAMPEÓN DE ${_liga('MPL').siglas}');
  });

  test('las ligas que sostienen la carrera no quiebran ni se fusionan', () {
    final Map<String, EstadoDeLiga> estado = {};
    for (int s = 0; s < 400; s++) {
      final mov = elegirMovimiento(estado, Random(s));
      if (mov == null) continue;
      final (tipo, l, otra) = mov;
      if (tipo == TipoDeMovimiento.quiebra || tipo == TipoDeMovimiento.fusion) {
        expect(kLigasProtegidas.contains(l.acronym), isFalse, reason: '${l.acronym} no puede ${tipo.name}');
        if (otra != null) expect(otra.region, l.region);
      }
      if (tipo == TipoDeMovimiento.fondo) expect(kLigasNoComprables.contains(l.acronym), isFalse);
    }
  });

  test('cada partida empieza con las ligas de fábrica, y la cargada con las suyas', () async {
    SharedPreferences.setMockInitialValues({});
    final m = _mgr('UFA');
    final int fabrica = _liga('ACL').basePurse;
    m.comprarLiga(_liga('ACL'));
    expect(_liga('ACL').basePurse, fabrica * 2);
    await SaveGame.save(m);
    Manager(name: 'Otra', currentFighter: _f('Otro'));
    expect(_liga('ACL').basePurse, fabrica, reason: 'una partida nueva no hereda el mercado de otra');
    final c = (await SaveGame.load())!;
    expect(_liga('ACL').basePurse, fabrica * 2, reason: 'al cargar vuelve su mercado');
    expect(c.estadoDeLigas['ACL']!.multBolsa, 2.0);
    expect(c.movimientosDelMercado, isNotEmpty);
  });

  test('con el mercado apagado no se mueve nada', () {
    final m = _mgr('UFA')..mercadoVivo = false;
    for (int i = 0; i < 200; i++) {
      m.advanceWeek();
      m.pendingEvent = null;
    }
    expect(m.movimientosDelMercado, isEmpty);
    expect(m.estadoDeLigas, isEmpty);
  });

  group('opciones avanzadas', () {
    test('la economía mueve las bolsas de todas las ligas', () {
      final m = _mgr('UFA');
      final int normal = _liga('UFA').basePurse;
      m
        ..opciones = OpcionesDePartida(economia: Grado.alto)
        ..aplicarLigas();
      expect(_liga('UFA').basePurse, (normal * 1.25).round());
      m
        ..opciones = OpcionesDePartida(economia: Grado.bajo)
        ..aplicarLigas();
      expect(_liga('UFA').basePurse, (normal * 0.8).round());
    });

    test('la carrera larga retrasa el declive y la retirada', () {
      final m = _mgr('UFA');
      m.currentFighter.age = 41;
      expect(m.forcedRetirementReason, isNotNull);
      m.opciones = OpcionesDePartida(carreraLarga: true);
      expect(m.forcedRetirementReason, isNull);
      final a = _f('A')..age = 36;
      final b = _f('B')..age = 36;
      a.applyAgeDecline();
      b.applyAgeDecline(retraso: 3);
      expect(a.cardio, lessThan(b.cardio));
    });

    test('se guardan, y una partida de antes tiene las de siempre', () async {
      SharedPreferences.setMockInitialValues({});
      final m = _mgr('UFA')
        ..opciones = OpcionesDePartida(lesiones: Grado.alto, tentaciones: false, mercadoVivo: false);
      await SaveGame.save(m);
      final c = (await SaveGame.load())!;
      expect(c.opciones.lesiones, Grado.alto);
      expect(c.opciones.tentaciones, isFalse);
      expect(c.mercadoVivo, isFalse);
      expect(OpcionesDePartida.fromJson(null).porDefecto, isTrue);
    });
  });
}
