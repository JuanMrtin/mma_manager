// Los cinturones de todos los pesos (lib/cinturones.dart). Antes, fuera de la
// categoría del jugador nadie heredaba el título: a los veinte años quedaba un
// campeón entre las otras siete categorías.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cinturones.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/premios.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _lw = 'Lightweight (155 lbs)';
const _ww = 'Welterweight (170 lbs)';
const _bw = 'Bantamweight (135 lbs)';

Fighter _f(String n, int rank, {String peso = _ww, int nivel = 80}) => Fighter(
      name: n, nickname: '', age: 28, weightClass: peso,
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel, power: nivel, cardio: nivel,
      chin: nivel, discipline: 70, injuryProneness: 75, fightIq: nivel, charisma: 60,
    )
      ..rank = rank
      ..leagueTag = 'UFA';

Manager _mundo() {
  final l = availableLeagues.firstWhere((x) => x.acronym == 'UFA');
  final m = Manager(name: 'P', currentFighter: _f('Yo', 99, peso: _lw, nivel: 70))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 500
    ..contractSize = 500
    ..currentContractPurse = l.basePurse
    ..mercadoVivo = false;
  m.currentLeagueOffer = null;
  return m;
}

void _meses(Manager m, int n, {void Function()? cada}) {
  for (int i = 0; i < n * 15; i++) {
    m
      ..pendingEvent = null
      ..currentOffer = null
      ..currentLeagueOffer = null
      ..injuredWeeks = 0;
    m.currentFighter.age = 26;
    m.advanceWeek();
    if (m.week == 1) cada?.call();
  }
}

/// Divisiones con al menos seis clasificados, y su campeón si lo hay.
Map<String, Fighter?> _campeones(Manager m) => {
      for (final e in clasificadosPorDivision(m.mundo).entries)
        if (e.value.length >= 6 &&
            Manager.ligaTieneTitulo(availableLeagues.firstWhere((l) => l.acronym == e.key.split('|').first)))
          e.key: e.value.where((f) => f.rank == 0).firstOrNull,
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    sembrarAzar(22);
  });
  tearDown(() => sembrarAzar(null));

  group('las reglas', () {
    test('un cinturón vacante lo pelean los dos mejores que estén listos', () {
      final gente = [for (int i = 1; i <= 8; i++) _f('N$i', i)];
      gente[0].history.insert(0, FightRecord(
          opponentName: 'X', result: 'L', method: 'DEC', round: 5, leagueName: 'UFA', ano: 2027, mes: 1, porTitulo: true));
      PeleaPorElTitulo? p;
      for (int i = 0; p == null; i++) {
        p = tituloDelMes(gente, ano: 2027, mes: 8, rng: Random(i), libre: (f) => f.name != 'N3');
      }
      expect((p.a.name, p.b.name, p.defensa), ('N2', 'N4', false),
          reason: 'el #1 perdió por el título hace siete meses y el #3 tiene fecha');
    });

    test('un vacante no espera más de seis meses, aunque todos vengan de perder', () {
      final gente = [for (int i = 1; i <= 8; i++) _f('N$i', i)];
      for (final f in gente) {
        f.history.insert(0, FightRecord(
            opponentName: 'X', result: 'L', method: 'DEC', round: 3, leagueName: 'UFA', ano: 2026, mes: 6));
      }
      PeleaPorElTitulo? en(int meses, int semilla) => tituloDelMes(gente,
          ano: 2027, mes: 8, rng: Random(semilla), libre: (f) => f.name != 'N1', mesesVacante: meses);
      for (int s = 0; s < 50; s++) {
        expect(en(5, s), isNull, reason: 'todavía puede esperar a que alguien gane');
        final p = en(6, s)!;
        expect((p.a.name, p.b.name, p.defensa), ('N2', 'N3', false));
      }
      expect([for (int s = 0; s < 50; s++) en(60, s)].whereType<PeleaPorElTitulo>().length, inInclusiveRange(5, 35),
          reason: 'los de una partida de antes, a su ritmo');
    });

    test('los puestos quedan sin huecos ni repetidos, gane quien gane', () {
      for (final defensa in [true, false]) {
        for (final ganaA in [true, false]) {
          for (int rival = 1; rival <= 10; rival++) {
            final gente = [if (defensa) _f('C', 0), for (int i = 1; i <= 15; i++) _f('N$i', i)];
            final a = defensa ? gente.first : gente[rival == 1 ? 1 : 0];
            final b = gente.firstWhere((f) => f.name == 'N$rival');
            puestosTrasElTitulo(gente, ganaA ? a : b, ganaA ? b : a, defensa: defensa);
            final puestos = [for (final f in gente) f.rank]..sort();
            expect(puestos, List.generate(gente.length, (i) => i), reason: 'defensa $defensa, gana A $ganaA, #$rival');
            expect((ganaA ? a : b).rank, 0);
          }
        }
      }
    });
  });

  test('en seis años de mundo, los demás pesos tienen campeón, historia y registro de acuerdo', () {
    final m = _mundo();
    _meses(m, 72, cada: () {
      // Nunca dos coronas en la misma división.
      final vistas = <String>{};
      for (final f in m.mundo) {
        if (f.rank == 0 && ligaDeEtiqueta(f.leagueTag) != null) {
          expect(vistas.add('${ligaDeEtiqueta(f.leagueTag)}|${f.weightClass}'), isTrue,
              reason: '${f.name} ${f.leagueTag} ${f.weightClass} ${m.month}/${m.year}');
        }
      }
    });
    _meses(m, 5);
    final c = _campeones(m);
    final con = c.values.whereType<Fighter>().length;
    expect(con / c.length, greaterThan(0.85), reason: '$con de ${c.length}');
    int cambios = 0;
    c.forEach((clave, f) {
      final [liga, peso] = clave.split('|');
      if (f == null || peso == _lw) return;
      expect(m.getChampion(liga, peso)?.fighterName, f.name, reason: clave);
      final List<Reinado> r = m.historiaTitulos['${liga}_$peso']!;
      expect(r.last.nombre, f.name, reason: clave);
      expect(r.where((x) => x.vigente), hasLength(1), reason: clave);
      for (int i = 1; i < r.length; i++) {
        expect(r[i].desdeAno * 12 + r[i].desdeMes, greaterThanOrEqualTo(r[i - 1].hastaAno * 12 + r[i - 1].hastaMes),
            reason: '$clave: los reinados no se pisan');
      }
      cambios += r.length - 1;
    });
    expect(cambios, greaterThan(100), reason: 'los títulos cambian de manos');
  });

  test('las peleas que rellena el año no caen en un mes ocupado', () {
    for (final ocupados in [[6], [4, 8], [1, 12], [11], <int>[]]) {
      for (int n = 1; n + ocupados.length <= 3; n++) {
        final libres = mesesLibres(ocupados, n);
        final todos = [...ocupados, ...libres]..sort();
        expect(libres, hasLength(n));
        for (int i = 1; i < todos.length; i++) {
          expect(todos[i] - todos[i - 1], greaterThanOrEqualTo(2), reason: '$ocupados + $n: $libres');
        }
      }
    }
  });

  test('un cinturón tuyo de otro peso no te lo quita nadie sin pelear contigo', () {
    final m = _mundo();
    final antes = m.mundo.where((f) => f.leagueTag == 'UFA' && f.weightClass == _ww && f.rank == 0).toList();
    for (final f in antes) {
      f.rank = 1;
    }
    m.leagueChampions['UFA_$_ww'] = LeagueChampion('UFA', _ww, 'Yo', monthWon: 1, yearWon: m.year);
    m.rangosEnOtrosPesos[_ww] = 0;
    m.caducaRangoEnOtroPeso[_ww] = (m.year + 1) * 12 + m.month;
    _meses(m, 10);
    expect(m.leagueChampions['UFA_$_ww']?.fighterName, 'Yo');
    expect(m.mundo.where((f) => f.leagueTag == 'UFA' && f.weightClass == _ww && f.rank == 0), isEmpty);
  });

  test('preguntar por el campeón de otro peso no apunta al del tuyo', () {
    final m = _mundo();
    final gallo = m.mundo.firstWhere((f) => f.leagueTag == 'UFA' && f.weightClass == _bw && f.rank == 0);
    expect(m.getChampion('UFA', _bw)?.fighterName, gallo.name);
  });

  test('en los negocios también se mueven, y tu gente solo pelea cuando tú dices', () {
    // Con semilla y volviendo a firmarle cada mes: a veces otra agencia se lo
    // lleva, y ya no es tu gente.
    sembrarAzar(1);
    addTearDown(() => sembrarAzar(null));
    final m = _mundo()
      ..isRetired = true
      ..segundaVida = SegundaVida(desde: 2026, fama: 40);
    m.empezarComoManager(clientesIniciales: 2);
    final cliente = m.mundo.firstWhere((f) => f.leagueTag == 'UFA' && f.weightClass == _bw && f.rank == 0);
    // Siete meses: al octavo sin pelea se va de la agencia, y ya va por libre.
    for (int i = 0; i < kMesesSinPelearParaIrse - 1; i++) {
      m.segundaVida!.agencia!.representados[cliente.name] ??= Representado(comision: 10, desde: 0, hasta: 999999);
      m.pasarElMes();
    }
    expect(cliente.rank, 0, reason: 'el campeón al que representas espera a que le busques pelea');
    expect(cliente.history.where((r) => r.porTitulo && r.ano == m.year), isEmpty);
    expect(m.historiaTitulos.keys.where((k) => k.endsWith(_ww)), isNotEmpty);
  });
}
