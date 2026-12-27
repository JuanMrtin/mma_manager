// Las peleas de los NPC de tu peso, en todas las promotoras. Aviso del jugador:
// "los peleadores NPC pelean demasiado, no es normal que en 2028 Mor Dieng
// esté 9-5; además ha peleado y perdido tres veces seguidas por el título.
// Que sean emparejamientos realistas y justos, y que se mueva el top".
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _peso = 'Lightweight (155 lbs)';

Fighter _yo() => Fighter(
      name: 'Jugador Prueba', nickname: '', age: 26, weightClass: _peso,
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 60,
    )..rank = 9;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('dos años en tu peso: pocas peleas arriba, sin repetir aspirante derrotado, y el top se mueve', () {
    final l = availableLeagues.firstWhere((x) => x.acronym == 'CWL');
    final m = Manager(name: 'P', currentFighter: _yo())
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..currentLeague = l
      ..fightsLeftOnContract = 500
      ..contractSize = 500
      ..currentContractPurse = l.basePurse
      ..mercadoVivo = false;
    m.currentLeagueOffer = null;
    // Quien está arriba en tu peso en las ligas con ranking, al empezar.
    final List<Fighter> arriba = [
      for (final f in m.mundo)
        if (f.weightClass == _peso && f.rank >= 0 && f.rank <= 5 && ligaDeEtiqueta(f.leagueTag) != null) f,
    ];
    final Map<Fighter, int> peleasAntes = {for (final f in arriba) f: f.wins + f.losses + f.draws};
    final Map<String, Set<String>> top5Antes = {};
    for (final f in arriba) {
      if (f.rank >= 1) top5Antes.putIfAbsent(ligaDeEtiqueta(f.leagueTag)!, () => {}).add(f.name);
    }
    final List<String> derrotasPorTitulo = [];
    for (int i = 0; i < 2 * 180; i++) {
      m.pendingEvent = null;
      m.currentOffer = null;
      m.injuredWeeks = 0;
      m.currentFighter.age = 26;
      m.advanceWeek();
    }
    // Peleas en dos años de los que estaban arriba y siguen en activo.
    final List<int> peleas = [
      for (final f in arriba)
        if (m.mundo.contains(f)) f.wins + f.losses + f.draws - peleasAntes[f]!,
    ];
    final double media = peleas.reduce((a, b) => a + b) / peleas.length;
    final int maximo = peleas.reduce((a, b) => a > b ? a : b);
    // Nadie encadena dos derrotas por el título (sin ganar entre medias) en
    // doce meses: el aspirante viene de ganar.
    for (final f in m.mundo.where((f) => f.weightClass == _peso)) {
      final h = f.history.where((r) => r.ano > 0).toList();
      for (int a = 0; a + 1 < h.length; a++) {
        final r1 = h[a], r2 = h[a + 1];
        final int d = (r1.ano * 12 + r1.mes) - (r2.ano * 12 + r2.mes);
        if (r1.porTitulo && r2.porTitulo && r1.result == 'L' && r2.result == 'L' && d.abs() < 12) {
          derrotasPorTitulo.add('${f.name} (${f.leagueTag}): '
              '${h.map((r) => '${r.ano}/${r.mes} ${r.result}${r.porTitulo ? 'T' : ''}').join(', ')}');
        }
      }
    }
    // El top 5 de cada liga: cuántos siguen.
    int siguen = 0, eran = 0;
    for (final e in top5Antes.entries) {
      final ahora = {
        for (final f in m.mundo)
          if (f.weightClass == _peso && ligaDeEtiqueta(f.leagueTag) == e.key && f.rank >= 1 && f.rank <= 5) f.name,
      };
      eran += e.value.length;
      siguen += e.value.where(ahora.contains).length;
    }
    // ignore: avoid_print
    print('arriba: ${peleas.length}, media ${media.toStringAsFixed(2)} peleas en dos años, máximo $maximo; '
        'repiten derrota por el título: $derrotasPorTitulo; siguen en su top 5: $siguen de $eran');
    expect(media, lessThanOrEqualTo(4.5), reason: 'el top 5 pelea dos veces al año, no tres o cuatro');
    final Fighter? elQueMas = [for (final f in arriba) if (m.mundo.contains(f) && f.wins + f.losses + f.draws - peleasAntes[f]! == maximo) f].firstOrNull;
    expect(maximo, lessThanOrEqualTo(7),
        reason: 'tres al año como mucho, y menos arriba. ${elQueMas?.name} (${elQueMas?.leagueTag}): '
            '${elQueMas?.history.where((r) => r.ano > 0).map((r) => '${r.ano}/${r.mes} ${r.opponentName} ${r.leagueName}${r.porTitulo ? ' T' : ''}').join(', ')}');
    expect(derrotasPorTitulo, isEmpty);
    expect(siguen / eran, lessThan(0.85), reason: 'el top se mueve');
  });
}
