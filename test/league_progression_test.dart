// Regresión de la progresión entre promotoras.
//
// El fallo: los requisitos de entrada de `_playerFitsLeague` estaban calibrados
// contra una escala de stats que ya no existía. Medido, un jugador que cumplía
// justo el umbral se encontraba rivales 8-19 puntos por encima y ganaba entre
// el 1% y el 20% de sus peleas. La UFA exigía 73 y te emparejaba con alguien de
// 85. No era el motor de pelea: las ligas te fichaban mucho antes de que
// estuvieras listo.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/fight_engine.dart';

int _media(Fighter f) =>
    ((f.striking + f.grappling + f.cardio + f.fightIq) / 4).round();

Fighter _peleador(int m, String n) => Fighter(
      name: n, nickname: '', age: 26, weightClass: 'Lightweight (155 lbs)',
      striking: m, grappling: m, submissions: m, takedownDefense: m,
      power: m, cardio: m, chin: m, discipline: 70,
      injuryProneness: 70, fightIq: m, charisma: 60,
    );

/// Nivel medio del rival que [liga] ofrece a un recién llegado.
double _rivalDeDebut(League liga, int nivel, int n) {
  final medias = <int>[];
  for (int i = 0; i < n; i++) {
    final m = Manager(name: 'P', currentFighter: _peleador(nivel, 'Yo'))
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..currentLeague = liga
      ..fightsLeftOnContract = 3
      ..currentContractPurse = liga.basePurse;
    int g = 0;
    while (m.currentOffer == null && g < 150) {
      m.pendingEvent = null;
      m.advanceWeek();
      g++;
    }
    if (m.currentOffer != null) medias.add(_media(m.currentOffer!.opponent));
  }
  return medias.isEmpty ? -1 : medias.reduce((a, b) => a + b) / medias.length;
}

double _tasaVictoria(int mio, int rival, int n) {
  int g = 0;
  for (int i = 0; i < n; i++) {
    final e = FightEngine();
    final a = _peleador(mio, 'Yo');
    final b = _peleador(rival, 'Rival');
    int t = 0;
    while (!e.isFinished && t < 400) {
      e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
      t++;
    }
    if (e.fightWinner?.name == 'Yo') g++;
  }
  return g * 100 / n;
}

/// Mismo escalón que aplica `_playerFitsLeague` en manager.dart.
int _minStat(int p) => p >= 95 ? 80 : p >= 80 ? 76 : p >= 72 ? 75
    : p >= 65 ? 71 : p >= 48 ? 63 : p >= 25 ? 58 : p >= 10 ? 56 : 40;

void main() {
  group('progresión entre promotoras', () {
    test('entrar en una liga cumpliendo el mínimo no es una condena', () {
      // Se comprueban las grandes, que es donde el desajuste era brutal.
      for (final ac in ['UFA', 'PFC', 'KSV', 'ACL']) {
        final liga = availableLeagues.firstWhere((x) => x.acronym == ac);
        final ms = _minStat(liga.prestige);
        final rival = _rivalDeDebut(liga, ms, 10);
        expect(rival, greaterThan(0), reason: '$ac debe ofrecer peleas');
        expect(rival - ms, lessThan(9.0),
            reason: '$ac te empareja con alguien ${(rival - ms).round()} puntos '
                'por encima del requisito de entrada: entras a perder');
      }
    });

    test('con el nivel justo se compite, no se pierde siempre', () {
      final liga = availableLeagues.firstWhere((x) => x.acronym == 'UFA');
      final ms = _minStat(liga.prestige);
      final rival = _rivalDeDebut(liga, ms, 14);
      // 120 peleas dejaban la tasa rozando el límite inferior y el test
      // parpadeaba. Se subió a 300 y volvió a fallar una vez de cada veinte
      // en la suite completa: con una tasa real cercana al 18% y un umbral
      // en el 15%, 300 muestras siguen dejando margen al ruido. Con 900 la
      // desviación se reduce a la mitad y el margen pasa a ser real.
      final tasa = _tasaVictoria(ms, rival.round(), 900);
      expect(tasa, greaterThan(15.0),
          reason: 'llegar a la UFA cumpliendo el requisito daba un 7% de '
              'victorias: era imposible progresar');
      expect(tasa, lessThan(70.0),
          reason: 'pero tampoco puede ser un paseo');
    });

    test('los umbrales suben con el prestigio, sin saltos absurdos', () {
      final prest = [8, 12, 28, 50, 65, 80, 95];
      final umbrales = prest.map(_minStat).toList();
      for (int i = 1; i < umbrales.length; i++) {
        expect(umbrales[i], greaterThanOrEqualTo(umbrales[i - 1]),
            reason: 'una liga más prestigiosa no puede exigir menos');
        expect(umbrales[i] - umbrales[i - 1], lessThan(17),
            reason: 'un salto de más de 16 puntos entre escalones deja al '
                'jugador atascado sin liga a la que subir');
      }
    });
  });
}
