// El motor no puede favorecer al jugador.
//
// El peleador A que recibe `playNextMinute` es SIEMPRE el del jugador, y el B
// siempre el rival. Cualquier cosa que trate distinto a A y a B es, en la
// práctica, una ventaja regalada que no aparece en ninguna estadística y que
// el jugador nota como que "gano a rivales mucho mejores que yo".
//
// Habían aparecido tres, todas del mismo tipo —código duplicado para cada
// lado que se fue desincronizando:
//
//  1. La recuperación entre asaltos. A recuperaba +25 de aguante fijo; B, una
//     cantidad sacada de su ranking (+12 si no estaba clasificado). Como el
//     aguante multiplica el golpeo, la iniciativa y la resistencia al KO, la
//     diferencia se acumulaba asalto a asalto: en un duelo entre dos
//     peleadores IDÉNTICOS, el jugador ganaba el 70%.
//  2. El recuento de golpes significativos de pie: el mismo combo sumaba
//     `numStrikes - 1` si lo lanzaba A y `numStrikes - 2` si lo lanzaba B.
//  3. El castigo en el suelo: 9-13 significativos desde arriba si era A,
//     5-8 si era B.
//
// Estos tests enfrentan a dos peleadores exactamente iguales y exigen que el
// reparto sea 50/50 y que las estadísticas salgan parejas.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';

Fighter _f(String n, int stat, {int rank = 99}) => Fighter(
      name: n, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: stat, grappling: stat, submissions: stat,
      takedownDefense: stat, power: stat, cardio: stat,
      chin: stat, discipline: 60, injuryProneness: 70,
      fightIq: stat, charisma: 60, rank: rank,
    );

class _Duelo {
  int ganaA = 0, ganaB = 0;
  int sigA = 0, sigB = 0;
  double stamA = 0, stamB = 0;
  int peleas = 0;
  double get pctGanaA => ganaA * 100 / (ganaA + ganaB);
}

/// Enfrenta dos peleadores idénticos. `rankB` permite comprobar que el
/// ranking del rival no le regala ni le quita recuperación de más.
_Duelo _duelo(int n, {int stat = 70, int rankB = 99}) {
  final d = _Duelo()..peleas = n;
  for (int i = 0; i < n; i++) {
    final e = FightEngine();
    final a = _f('A', stat);
    final b = _f('B', stat, rank: rankB);
    int g = 0;
    while (!e.isFinished && g < 400) {
      e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
      g++;
    }
    if (e.fightWinner?.name == 'A') {
      d.ganaA++;
    } else if (e.fightWinner?.name == 'B') {
      d.ganaB++;
    }
    d.sigA += e.sigStrikesA;
    d.sigB += e.sigStrikesB;
    d.stamA += a.currentStamina;
    d.stamB += b.currentStamina;
  }
  return d;
}

void main() {
  group('el motor no favorece al jugador', () {
    test('dos peleadores idénticos ganan la mitad cada uno', () {
      final d = _duelo(600);
      expect(d.pctGanaA, greaterThan(42.0),
          reason: 'con la recuperación desigual el jugador ganaba el 70% de '
              'las peleas contra un clon suyo. Medido: ${d.pctGanaA.toStringAsFixed(1)}%');
      expect(d.pctGanaA, lessThan(58.0),
          reason: 'y tampoco puede irse al otro lado. Medido: '
              '${d.pctGanaA.toStringAsFixed(1)}%');
    });

    test('el aguante final es el mismo para los dos', () {
      final d = _duelo(400);
      final a = d.stamA / d.peleas;
      final b = d.stamB / d.peleas;
      // Antes: 94 el jugador contra 80 el rival. Esa era la ventaja oculta.
      expect((a - b).abs(), lessThan(6.0),
          reason: 'el jugador terminaba las peleas mucho más entero que el '
              'rival porque recuperaba el doble entre asaltos. '
              'A: ${a.toStringAsFixed(1)}, B: ${b.toStringAsFixed(1)}');
    });

    test('las estadísticas de golpeo salen parejas', () {
      // 900 peleas y margen del 12%. Los golpes por pelea varían muchísimo
      // —una pelea puede durar un asalto o cinco—, así que con 400 muestras
      // el margen de error de la comparación ronda el 4% y exigir un 10%
      // fallaba de vez en cuando por azar. Medido con 4.000 peleas, el
      // desvío real es del 1,0%.
      final d = _duelo(900);
      final a = d.sigA / d.peleas;
      final b = d.sigB / d.peleas;
      // El mismo combo puntuaba distinto según quién lo lanzara, de pie y en
      // el suelo. Eso inflaba la hoja del jugador y sus tarjetas.
      expect((a - b).abs() / ((a + b) / 2), lessThan(0.12),
          reason: 'el mismo golpe no puede contar distinto según quién lo '
              'dé. A: ${a.toStringAsFixed(1)}, B: ${b.toStringAsFixed(1)}');
    });

    test('el ranking del rival no decide la pelea por sí solo', () {
      // La recuperación del rival sale de su ranking, que es su equivalente
      // de la esquina que el jugador compra. Es un extra, no un vuelco: entre
      // dos peleadores idénticos, tener el cinturón no puede valer la pelea.
      final campeon = _duelo(500, rankB: 0);
      expect(campeon.pctGanaA, greaterThan(38.0),
          reason: 'un rival campeón recupera mejor, pero contra un clon del '
              'jugador eso no puede valer la pelea. Medido: '
              '${campeon.pctGanaA.toStringAsFixed(1)}%');
    });
  });

  group('la curva de dificultad deja sitio a la sorpresa', () {
    // El jugador avisó de que ganaba a rivales muy superiores. Al quitar la
    // ventaja oculta apareció el problema contrario: la curva era tan
    // empinada que cinco puntos de diferencia valían 72-28 y diez puntos
    // 86-14, casi todo por decisión. En UFA los peleadores están entre 79 y
    // 91, así que con esa curva el ranking sería una losa y no habría
    // sorpresas nunca.
    //
    // Referencia real: un underdog de +300 gana una de cada cuatro y uno de
    // +600 una de cada ocho.
    test('cinco puntos por debajo todavía se gana a veces', () {
      int gana = 0;
      const int n = 500;
      for (int i = 0; i < n; i++) {
        final e = FightEngine();
        final a = _f('A', 70);
        final b = _f('B', 75);
        int g = 0;
        while (!e.isFinished && g < 400) {
          e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
          g++;
        }
        if (e.fightWinner?.name == 'A') gana++;
      }
      final pct = gana * 100 / n;
      expect(pct, greaterThan(20.0),
          reason: 'con cinco puntos de desventaja se gana una de cada tres. '
              'Medido: ${pct.toStringAsFixed(1)}%');
      expect(pct, lessThan(45.0),
          reason: 'pero el mejor tiene que ser favorito claro. Medido: '
              '${pct.toStringAsFixed(1)}%');
    });

    test('el mejor gana casi siempre cuando la diferencia es enorme', () {
      int gana = 0;
      const int n = 300;
      for (int i = 0; i < n; i++) {
        final e = FightEngine();
        final a = _f('A', 90);
        final b = _f('B', 65);
        int g = 0;
        while (!e.isFinished && g < 400) {
          e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
          g++;
        }
        if (e.fightWinner?.name == 'A') gana++;
      }
      expect(gana * 100 / n, greaterThan(85.0),
          reason: 'aplanar la curva no puede llegar al punto de que el nivel '
              'no importe');
    });
  });
}
