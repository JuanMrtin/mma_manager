// El jugador: "todo lo que te he dicho que me pasó en una liga quizás pase en
// otras; revisa que esté solucionado en todas".
//
// Cada aviso arreglado se repite aquí en TODAS las ligas con plantilla, y los de
// campeones también en otro peso (las ligas nuevas aún no tienen wélter de la
// base y lo cubren rivales generados).
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/world_sim.dart';

import 'apoyo/mundo.dart';

const _lw = 'Lightweight (155 lbs)';
const _ww = 'Welterweight (170 lbs)';

/// Ligas con cinturón y ranking: todas menos la Contender y el torneo amateur.
final List<League> _ligas = availableLeagues
    .where((l) => Manager.ligaTieneTitulo(l))
    .toList();

Manager _en(League l, {int rank = 99, String peso = _lw, int nivel = 80}) {
  final yo = Fighter(
    name: 'Yo', nickname: '', age: 27, weightClass: peso,
    striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
    power: nivel, cardio: nivel, chin: nivel, discipline: 80,
    injuryProneness: 85, fightIq: nivel, charisma: 70,
  )
    ..rank = rank
    ..wins = 12
    ..losses = 2;
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(mundoDe({_lw, _ww}))
    ..isProfessional = true
    ..firstLeagueOfferSent = true
    ..currentLeague = l
    ..fightsLeftOnContract = 20
    ..contractSize = 20
    ..currentContractPurse = l.basePurse;
  m.currentLeagueOffer = null;
  return m;
}

void _pelea(Manager m, Fighter rival, {required bool gana}) {
  m.resolveProfessionalFight(
    opponent: rival, playerWon: gana, isDraw: false, winMethod: gana ? 'KO' : 'DEC',
    round: 2, finalPurse: 1, originalContractSize: 20,
  );
}

List<Fighter> _rk(Manager m) => m.getLeagueRanking(m.currentLeague!);
int _yo(Manager m) => _rk(m).firstWhere((f) => f.name == 'Yo').rank;
Fighter _puesto(Manager m, int r) => _rk(m).firstWhere((f) => f.rank == r && f.name != 'Yo');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('en cada liga y peso hay un campeón, el mismo en el registro y en la lista', () {
    for (final peso in [_lw, _ww]) {
      for (final l in _ligas) {
        final m = _en(l, peso: peso);
        final r = _rk(m);
        if (r.isEmpty) continue;
        // El que empieza vacante a propósito se pelea en junio
        // (`Manager.kTituloVacanteDeSalida`): hasta entonces, sin campeón.
        if (m.tituloVacanteDeSalidaPendiente(l.acronym, peso)) {
          expect(r.where((f) => f.rank == 0), isEmpty);
          continue;
        }
        final coronas = r.where((f) => f.rank == 0).toList();
        expect(coronas, hasLength(1), reason: '${l.acronym} $peso');
        expect(m.getChampion(l.acronym, peso)?.fighterName, coronas.single.name, reason: '${l.acronym} $peso');
        final puestos = r.where((f) => f.rank >= 1 && f.rank <= 15).map((f) => f.rank).toList()..sort();
        expect(puestos, List.generate(puestos.length, (i) => i + 1), reason: '${l.acronym} $peso sin huecos');
      }
    }
  });

  test('ganar al #1 te hace #1 y ganar a un sin ranking no te baja, en todas', () {
    for (final (l, peso) in [for (final p in [_lw, _ww]) for (final l in _ligas) (l, p)]) {
      final m = _en(l, peso: peso);
      if (_rk(m).where((f) => f.rank == 1).isEmpty) continue;
      // En la UFA hace falta recorrido allí para llegar arriba (ver
      // `mejorPuestoEnLaUfa`): este lleva tres victorias en ella.
      if (l.acronym == 'UFA') {
        for (int i = 0; i < 3; i++) {
          m.currentFighter.history.add(FightRecord(
              opponentName: 'X$i', result: 'W', method: 'DEC', round: 3, leagueName: l.name));
        }
      }
      final uno = _puesto(m, 1);
      _pelea(m, uno, gana: true);
      expect(_yo(m), 1, reason: '${l.acronym} $peso');
      expect(_yo(m), 1, reason: '${l.acronym} $peso: mirar el ranking lo cambiaba');
      final sinRanking = _rk(m).where((f) => f.rank == 99).toList();
      if (sinRanking.isNotEmpty) {
        _pelea(m, sinRanking.first, gana: true);
        expect(_yo(m), 1, reason: '${l.acronym} $peso: ganar a un sin ranking te bajaba');
      }
    }
  });

  test('la noticia de la derrota dice el puesto real, en todas', () {
    for (final (l, peso) in [for (final p in [_lw, _ww]) for (final l in _ligas) (l, p)]) {
      final m = _en(l, rank: 5, peso: peso);
      if (_rk(m).where((f) => f.rank == 3 && f.name != 'Yo').isEmpty) continue;
      final antes = _yo(m);
      if (antes > 12) continue;
      _pelea(m, _puesto(m, 3), gana: false);
      final yo = _yo(m);
      final noticia = m.socialNewsFeed.firstWhere((n) => n.contains('cae al puesto'));
      expect(noticia, contains('#$yo'), reason: '${l.acronym} $peso');
      // Baja dos puestos; el mismo día pelean otros de la división y puede
      // quedarse uno arriba o abajo. Lo que tiene que cuadrar es la noticia.
      expect(yo, inInclusiveRange(antes + 1, antes + 3), reason: '${l.acronym} $peso: baja unos dos puestos');
    }
  });

  test('ganar el título y defenderlo se ve en el ranking, en todas', () {
    for (final l in _ligas) {
      final m = _en(l, rank: 1);
      _pelea(m, _puesto(m, 0), gana: true);
      expect(_yo(m), 0, reason: l.acronym);
      _pelea(m, _puesto(m, 1), gana: true);
      _pelea(m, _puesto(m, 2), gana: true);
      expect(m.getChampion(l.acronym, _lw)!.defenses, 2, reason: l.acronym);
      expect(m.historiaDelCinturon(l.acronym, _lw).first.defensas, 2, reason: l.acronym);
    }
  });

  test('quien acaba de perder contigo no gana el cinturón por detrás, en todas', () {
    for (final l in _ligas) {
      for (int k = 0; k < 3; k++) {
        final m = _en(l, rank: 2);
        final campeonAntes = m.getChampion(l.acronym, _lw)!.fighterName;
        final derrotado = _puesto(m, 1);
        _pelea(m, derrotado, gana: true);
        for (int s = 0; s < 26; s++) {
          m.pendingEvent = null;
          m.currentOffer = null;
          m.advanceWeek();
          // Con el mercado vivo tu promotora puede cerrar o ser absorbida: su
          // cinturón deja de existir y esto ya no aplica.
          if (m.currentLeague?.acronym != l.acronym) break;
          final campeon = m.getChampion(l.acronym, _lw)!.fighterName;
          expect(campeon, isNot(derrotado.name), reason: l.acronym);
          if (m.currentFighter.rank == 1) {
            expect(campeon, campeonAntes, reason: '${l.acronym}: siendo tú el #1, el cinturón te espera');
          }
        }
      }
    }
  });

  test('si una liga te corta, otras te fichan; esa vuelve tras una racha', () {
    for (final l in availableLeagues.where((l) => l.prestige >= 20 && l.acronym != 'DWC')) {
      final ofertas = <String>{};
      for (int k = 0; k < 6; k++) {
        final m = _en(l, nivel: 84)
          ..currentLeague = null
          ..bonusReputation = l.minReputation + 20;
        for (int i = 0; i < 4; i++) {
          m.currentFighter.history.add(FightRecord(
              opponentName: 'R$i', result: 'W', method: 'KO', round: 1, leagueName: l.name));
        }
        m.rachaParaVolver[l.acronym] = 2;
        int g = 0;
        while (m.currentLeagueOffer == null && g < 200) {
          m.pendingEvent = null;
          m.advanceWeek();
          g++;
        }
        if (m.currentLeagueOffer != null) ofertas.add(m.currentLeagueOffer!.league.acronym);
      }
      expect(ofertas, isNotEmpty, reason: 'cortado de ${l.acronym}, nadie le ficha');
      expect(ofertas, isNot(contains(l.acronym)), reason: '${l.acronym} le vuelve a llamar sin racha');
    }
  });

  test('en cuatro años cada liga conserva a buena parte de su gente', () {
    final mundo = generateDatabase();
    final ligaInicial = {for (final f in mundo) f.name: f.leagueTag};
    final objetivos = objetivosDeDivision(mundo);
    final base = nivelesDeDivision(mundo);
    final rng = Random(5);
    // Como una carrera nueva: el mundo nace con su plantilla mínima.
    rellenarPlantillasDelMundo(mundo, objetivos, rng, nivelesBase: base);
    final ligaDe = {for (final l in availableLeagues) l.acronym: l};
    final Set<String> retirados = {};
    for (int a = 0; a < 4; a++) {
      final b = simularAno(
          mundo: mundo, objetivos: objetivos, intocables: {}, yaRegistradosFuera: {},
          rng: rng, nivelesBase: base);
      retirados.addAll(b.retirados.map((f) => f.name));
      for (final f in b.debutantes) {
        final liga = ligaDe[ligaDeEtiqueta(f.leagueTag)];
        expect(liga?.acronym, isNot('UFA'), reason: '${f.name}: inventado directo a la UFA');
        if (liga != null && liga.prestige < kPrestigioLigaDeEntrada) {
          expect(f.wins + f.losses, 0, reason: '${f.name} en ${liga.acronym} debuta con 0-0');
        }
      }
    }
    final etiquetas = ligaInicial.values.toSet();
    for (final tag in etiquetas) {
      final iniciales = ligaInicial.entries.where((e) => e.value == tag).map((e) => e.key).toList();
      if (iniciales.length < 15) continue;
      // Retirarse depende de la edad de cada plantilla; lo que mide el relevo
      // es cuántos de los que siguen en activo se quedan en su liga.
      final activos = iniciales.where((n) => !retirados.contains(n)).length;
      final siguen = mundo.where((f) => f.leagueTag == tag && ligaInicial[f.name] == tag).length;
      expect(siguen / activos, greaterThan(0.55),
          reason: '$tag: de $activos en activo siguen $siguen');
    }
  });
}
