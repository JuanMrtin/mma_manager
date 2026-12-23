// Sexta tanda: el informe del rival (lib/informe.dart) y la nota de la
// actuación con el tirón (lib/actuacion.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/actuacion.dart';
import 'package:mma_manager/estadisticas.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/informe.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n, {int pie = 72, int suelo = 72, int edad = 29}) => Fighter(
      name: n, nickname: '', age: edad, weightClass: 'Lightweight (155 lbs)',
      striking: pie, grappling: suelo, submissions: suelo, takedownDefense: 72,
      power: 72, cardio: 72, chin: 72, discipline: 70,
      injuryProneness: 75, fightIq: 72, charisma: 60,
    );

FightRecord _r(String res, String metodo, {int asalto = 1}) =>
    FightRecord(opponentName: 'X', result: res, method: metodo, round: asalto, leagueName: 'AFL');

EstadisticasPelea _s({int g = 40, int rg = 20, int c = 0, int rc = 0, int ct = 0, int rct = 0, int d = 0, int rd = 0}) =>
    EstadisticasPelea(
      golpes: g, golpesLanzados: g * 2, derribos: d, derribosIntentados: d, caidas: c, sumisiones: 0,
      controlSeg: ct, golpesRival: rg, golpesLanzadosRival: rg * 2, derribosRival: rd,
      derribosIntentadosRival: rd, caidasRival: rc, sumisionesRival: 0, controlSegRival: rct,
    );

Manager _pro() {
  final l = availableLeagues.firstWhere((x) => x.acronym == 'UFA');
  final m = Manager(name: 'P', currentFighter: _f('Yo')..wins = 10)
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

void main() {
  group('el informe del rival', () {
    test('cómo gana, cómo pierde, su forma y lo que hay que saber', () {
      final rival = _f('Rival', pie: 85, suelo: 60)
        ..wins = 12
        ..losses = 3
        ..kos = 9
        ..subs = 1
        ..history = [
          _r('W', 'KO/TKO'),
          _r('W', 'KO/TKO'),
          _r('W', 'DEC', asalto: 3),
          _r('L', 'SUB'),
          _r('W', 'KO/TKO'),
          _r('L', 'DEC', asalto: 3),
          _r('W', 'KO/TKO', asalto: 2),
        ];
      final inf = informeDe(rival, _f('Yo', pie: 70, suelo: 82));
      expect((inf.ganaKo, inf.ganaSub, inf.ganaDec), (9, 1, 2));
      expect(inf.pctFinalizador, 83);
      expect(inf.forma, ['W', 'W', 'W', 'L', 'W']);
      expect((inf.pierdeKo, inf.pierdeSub, inf.pierdeDec), (0, 1, 1));
      expect(inf.conocidas, 7);
      final textos = inf.datos.map((d) => d.texto).join(' | ');
      expect(textos, contains('Finalizador'));
      expect(textos, contains('nadie le ha noqueado'));
      expect(textos, contains('3 victorias seguidas'));
      expect(inf.choque, contains('Él de pie y tú abajo'));
      expect(inf.estilo, isNotEmpty);
    });

    test('un debutante y un veterano que llega tocado', () {
      final nuevo = _f('Nuevo')..wins = 1;
      expect(informeDe(nuevo, _f('Yo')).datos.map((d) => d.texto).join(), contains('Apenas tiene peleas'));
      final viejo = _f('Viejo', edad: 37)
        ..wins = 20
        ..losses = 9
        ..kos = 4
        ..subs = 2
        ..history = [_r('L', 'KO/TKO'), _r('L', 'KO/TKO'), _r('W', 'DEC', asalto: 3)];
      final textos = informeDe(viejo, _f('Yo')).datos.map((d) => d.texto).join(' | ');
      expect(textos, contains('2 derrotas seguidas'));
      expect(textos, contains('Le han noqueado 2 veces'));
      expect(textos, contains('37 años'));
    });

    test('el choque de estilos cubre todos los cruces', () {
      expect(choqueDeEstilos(_f('a', pie: 85, suelo: 85), _f('b', pie: 60, suelo: 60)), contains('mejor en todas'));
      expect(choqueDeEstilos(_f('a', pie: 60, suelo: 60), _f('b', pie: 85, suelo: 85)), contains('mejor que tú'));
      expect(choqueDeEstilos(_f('a'), _f('b')), contains('parecidos'));
    });
  });

  group('la nota de la actuación', () {
    test('un KO en el primer asalto sin recibir nada es casi un 10', () {
      final n = notaDeActuacion(resultado: 'W', metodo: 'KO/TKO', asalto: 1, maxAsaltos: 3, stats: _s(g: 25, rg: 2, rc: 1));
      expect(n.nota, greaterThanOrEqualTo(9));
      expect(n.etiqueta, 'Actuación de época');
    });

    test('ganar siempre aprueba; perder nunca es sobresaliente', () {
      final ganaMal = notaDeActuacion(resultado: 'W', metodo: 'DEC', asalto: 3, maxAsaltos: 3, stats: _s(g: 20, rg: 40));
      expect(ganaMal.nota, greaterThanOrEqualTo(5.5));
      final pierdeBien = notaDeActuacion(resultado: 'L', metodo: 'DEC', asalto: 3, maxAsaltos: 3, stats: _s(g: 60, rg: 30, ct: 200));
      expect(pierdeBien.nota, lessThanOrEqualTo(6.8));
      final noqueado = notaDeActuacion(resultado: 'L', metodo: 'KO/TKO', asalto: 1, maxAsaltos: 3, stats: _s(g: 3, rg: 20, c: 1));
      expect(noqueado.nota, lessThan(3.5));
      expect(noqueado.defensa, lessThanOrEqualTo(3));
      // Sin estadísticas (pelea recuperada) también hay nota.
      expect(notaDeActuacion(resultado: 'W', metodo: 'SUB', asalto: 2, maxAsaltos: 3).nota, greaterThan(6));
    });
  });

  group('el tirón', () {
    test('se mueve con la nota, los finales y los cinturones', () {
      expect(cambioDeTiron(nota: 9.5, resultado: 'W', finalizo: true, tituloGanado: false), greaterThan(8));
      expect(cambioDeTiron(nota: 3, resultado: 'L', finalizo: true, tituloGanado: false), lessThan(-5));
      expect(cambioDeTiron(nota: 7, resultado: 'W', finalizo: false, tituloGanado: true),
          greaterThan(cambioDeTiron(nota: 7, resultado: 'W', finalizo: false, tituloGanado: false)));
      expect(taquillaPorTiron(bolsa: 100000, tiron: 50, prestigio: 99), 0);
      expect(taquillaPorTiron(bolsa: 100000, tiron: 90, prestigio: 99), 20000);
      expect(taquillaPorTiron(bolsa: 100000, tiron: 90, prestigio: 20), 0, reason: 'en una liga pequeña no hay taquilla');
      expect(tironInicial(_f('Campeón')..rank = 0..wins = 20..socialMediaFollowers = 900000), greaterThan(60));
      expect(nombreDelTiron(90), 'Estrella');
    });

    test('calificar una pelea la anota, cobra la taquilla y mueve el tirón', () {
      final m = _pro();
      m.tiron = 80;
      m.currentFighter.history.insert(0, _r('W', 'KO/TKO'));
      m.currentFighter.history.first.opponentName = 'Rival';
      final int dinero = m.money;
      final c = m.calificarPelea(
          resultado: 'W', metodo: 'KO/TKO', asalto: 1, maxAsaltos: 3, rival: 'Rival',
          stats: _s(g: 30, rg: 3, rc: 1), bolsa: 100000);
      expect(m.currentFighter.history.first.nota, c.nota.nota);
      expect(c.tironAntes, 80);
      // La grada de cada uno la mueve un poco (lib/aficion_de_la_partida.dart).
      expect(c.taquilla, closeTo(15000, 1500));
      expect(m.money, dinero + c.taquilla);
      expect(m.tiron, greaterThan(80));
      expect(m.notaMedia, c.nota.nota);
      expect(m.unlockedAchievements, contains('box_office'));
    });

    test('sin pelear, el público se olvida', () {
      final m = _pro();
      m.tiron = 60;
      m.weeksSinceLastFight = 40;
      final int mes = m.month;
      for (int i = 0; i < 40 && m.month == mes; i++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        m.scheduledFight = null;
        m.advanceWeek();
      }
      expect(m.tiron, lessThan(60));
    });

    test('la nota y el tirón se guardan', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      final m = _pro();
      m.tiron = 67;
      m.currentFighter.history.insert(0, _r('W', 'DEC', asalto: 3)..nota = 7.4);
      await SaveGame.save(m);
      final c = (await SaveGame.load())!;
      expect(c.tiron, 67);
      expect(c.currentFighter.history.first.nota, 7.4);
    });
  });
}
