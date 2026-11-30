// Aviso del jugador: "que se pueda ver el historial de peleas de cada
// peleador". Antes solo el jugador tenía historial; los demás eran un récord
// que subía sin que se supiera contra quién.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart';

const _lw = 'Lightweight (155 lbs)';

Manager _en(String acr, {int rank = 99}) {
  final yo = Fighter(
    name: 'Yo', nickname: '', age: 27, weightClass: _lw,
    striking: 80, grappling: 80, submissions: 80, takedownDefense: 80,
    power: 80, cardio: 80, chin: 80, discipline: 80,
    injuryProneness: 85, fightIq: 80, charisma: 70,
  )
    ..rank = rank
    ..wins = 12
    ..losses = 2;
  final l = availableLeagues.firstWhere((l) => l.acronym == acr);
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..firstLeagueOfferSent = true
    ..currentLeague = l
    ..fightsLeftOnContract = 20
    ..contractSize = 20
    ..currentContractPurse = l.basePurse;
  m.currentLeagueOffer = null;
  return m;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('en el año simulado cada pelea queda apuntada, contra uno de su división', () {
    final mundo = generateDatabase();
    final rng = Random(3);
    final objetivos = objetivosDeDivision(mundo);
    final base = nivelesDeDivision(mundo);
    rellenarPlantillasDelMundo(mundo, objetivos, rng, nivelesBase: base);
    for (int a = 0; a < 3; a++) {
      final antes = {for (final f in mundo) f.name: f.wins + f.losses};
      simularAno(
          mundo: mundo, objetivos: objetivos, intocables: {}, yaRegistradosFuera: {},
          rng: rng, nivelesBase: base, ano: 2027 + a);
      int conPeleas = 0;
      // Los que debutan este año aún no han peleado: se cuenta entre los que ya estaban.
      final int estaban = mundo.where((f) => antes.containsKey(f.name)).length;
      for (final f in mundo) {
        if (f.history.isEmpty) continue;
        if (antes.containsKey(f.name)) conPeleas++;
        expect(f.history.length, lessThanOrEqualTo(kHistorialNpc), reason: f.name);
        final del = f.history.where((r) => r.ano == 2027 + a).length;
        final sumadas = f.wins + f.losses - (antes[f.name] ?? 0);
        // Las del año son las que ha sumado al récord (o las que caben).
        if (antes.containsKey(f.name)) {
          expect(del, min(sumadas, kHistorialNpc), reason: '${f.name} en ${2027 + a}');
        }
        for (final r in f.history) {
          expect(r.opponentName, isNot(f.name), reason: 'pelea contra sí mismo');
          expect(['W', 'L'], contains(r.result));
        }
        // La más reciente primero.
        for (int i = 1; i < f.history.length; i++) {
          final x = f.history[i - 1], y = f.history[i];
          expect(x.ano * 12 + x.mes, greaterThanOrEqualTo(y.ano * 12 + y.mes), reason: f.name);
        }
      }
      expect(conPeleas, greaterThan(estaban * 0.8));
    }
    // El rival es de su división: mismo peso.
    final pesoDe = {for (final f in mundo) f.name: f.weightClass};
    final f = mundo.firstWhere((f) => f.history.isNotEmpty && f.leagueTag == 'UFA');
    final rival = f.history.first.opponentName;
    if (pesoDe.containsKey(rival)) expect(pesoDe[rival], f.weightClass);
    expect(f.history.first.leagueName, isNotEmpty);
  });

  test('tu rival recuerda la pelea contigo, con el resultado al revés', () {
    final m = _en('AFL');
    final rival = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 3);
    m.resolveProfessionalFight(
      opponent: rival, playerWon: true, isDraw: false, winMethod: 'SUB',
      round: 2, finalPurse: 1, originalContractSize: 20,
    );
    final r = m.delMundo(rival.name)!.history.first;
    expect(r.opponentName, 'Yo');
    expect(r.result, 'L');
    expect(r.method, 'SUB');
    expect(r.round, 2);
    expect(r.leagueName, m.currentLeague!.name);
  });

  test('las peleas de título y de ranking del mundo también se apuntan', () {
    final m = _en('UFA');
    for (int s = 0; s < 400; s++) {
      m.pendingEvent = null;
      m.currentOffer = null;
      m.advanceWeek();
    }
    final ranking = m.getLeagueRanking(availableLeagues.firstWhere((l) => l.acronym == 'UFA'));
    final conHistorial = ranking.where((f) => f.history.isNotEmpty).length;
    expect(conHistorial, greaterThan(ranking.length * 0.8), reason: 'casi todos han peleado en dos años');
    final todas = [for (final f in m.mundo) ...f.history];
    expect(todas.where((r) => r.porTitulo), isNotEmpty, reason: 'alguna pelea por el título');
    // Las dos caras de cada pelea de ranking cuadran.
    final f = ranking.firstWhere((f) => f.history.any((r) => r.leagueName == 'Ultimate Fighting Alliance' || r.porTitulo),
        orElse: () => ranking.first);
    for (final r in f.history.where((r) => r.porTitulo)) {
      final otro = m.delMundo(r.opponentName);
      if (otro == null || otro.history.isEmpty) continue;
      // Cada uno guarda sus cinco últimas: si el rival ha peleado más desde
      // entonces, esa ya no está en su ficha.
      final masAntigua = otro.history.last;
      if (masAntigua.ano * 12 + masAntigua.mes > r.ano * 12 + r.mes) continue;
      expect(
          otro.history.any((x) => x.opponentName == f.name && x.result == (r.result == 'W' ? 'L' : 'W')),
          isTrue,
          reason: '${f.name} contra ${r.opponentName}');
    }
  });

  test('el historial del mundo sobrevive a guardar y cargar, y la partida no se dispara', () async {
    final m = _en('AFL');
    for (int s = 0; s < 400; s++) {
      m.pendingEvent = null;
      m.currentOffer = null;
      m.advanceWeek();
    }
    final f = m.mundo.firstWhere((f) => f.history.length >= 2);
    final esperado = [for (final r in f.history) '${r.opponentName} ${r.result} ${r.method} ${r.round} ${r.leagueName} ${r.mes}/${r.ano} ${r.porTitulo}'];
    m.pedirGuardadoDelMundo();
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    final g = c.delMundo(f.name)!;
    expect([for (final r in g.history) '${r.opponentName} ${r.result} ${r.method} ${r.round} ${r.leagueName} ${r.mes}/${r.ano} ${r.porTitulo}'], esperado);

    final p = await SharedPreferences.getInstance();
    final int mayor = p.getKeys().map((k) => p.get(k)).whereType<String>().map((s) => s.length).reduce(max);
    // ignore: avoid_print
    print('el mundo guardado ocupa ${(mayor / 1024).round()} KB');
    // Con los españoles de todos los pesos (noviembre de 2026) la base pasó de
    // 4.248 a 4.795 peleadores y esto, de algo menos de 1.200 KB a 1.215-1.240
    // según la tirada: crece con el mundo, no se dispara. Con el wélter y el
    // medio enteros, 6.176 peleadores y unos 1.600 KB. Desde noviembre de 2026
    // el mundo se guarda comprimido (gzip): con los ocho pesos y 11.659
    // peleadores, la clave más grande ocupa unos 1.200 KB.
    expect(mayor, lessThan(2000 * 1024));
  });

  test('ninguna pelea del mundo lleva fecha del futuro, y van en orden', () {
    // Visto en el emulador: en febrero de 2028 la ficha de un rival enseñaba
    // peleas de marzo, junio y septiembre de 2028. El cierre de año corre ya
    // en enero y apuntaba las del año terminado con el nuevo.
    final m = _en('UFA');
    for (int s = 0; s < 400; s++) {
      m.pendingEvent = null;
      m.currentOffer = null;
      m.advanceWeek();
    }
    final int hoy = m.year * 12 + m.month;
    for (final f in m.mundo) {
      for (int i = 0; i < f.history.length; i++) {
        final r = f.history[i];
        expect(r.ano * 12 + r.mes, lessThanOrEqualTo(hoy),
            reason: '${f.name}: pelea en ${r.mes}/${r.ano} y hoy es ${m.month}/${m.year}');
        if (i > 0) {
          final x = f.history[i - 1];
          expect(x.ano * 12 + x.mes, greaterThanOrEqualTo(r.ano * 12 + r.mes), reason: f.name);
        }
      }
    }
  });

  test('en una liga sin peleas semanales el top 10 de tu peso también pelea', () {
    // Visto en el emulador: el #6 de la AFL llegaba a 2027 sin una pelea. El
    // cierre de año saltaba al top 10 de tu peso en todas las ligas, y las
    // peleas semanales solo existen desde prestigio 20.
    for (final acr in ['AFL', 'WOW']) {
      final m = _en(acr);
      final liga = m.currentLeague!;
      final top = m.getLeagueRanking(liga).where((f) => f.rank >= 1 && f.rank <= 10).toList();
      final antes = {for (final f in top) f.name: f.wins + f.losses};
      for (int s = 0; s < 200; s++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        m.advanceWeek();
      }
      final siguen = top.where((f) => m.delMundo(f.name) != null).toList();
      final pelearon = siguen.where((f) => f.wins + f.losses > antes[f.name]!).length;
      expect(pelearon, greaterThan(siguen.length * 0.8), reason: '$acr: pelearon $pelearon de ${siguen.length}');
      expect(siguen.where((f) => f.history.isNotEmpty).length, greaterThan(siguen.length * 0.8), reason: acr);
    }
  });
}
