// Regresión del sistema de puntuación y decisiones.
//
// Tres fallos que cubren estos tests:
//  1. Si dos jueces empataban y uno daba ganador, el combate se adjudicaba por
//     puntuación total. Eso contradice al jurado: en las reglas unificadas eso
//     es un EMPATE MAYORITARIO. Igual con el 1-1-1 (empate dividido).
//  2. El 10-8 usaba `knockdownsA/B`, contadores ACUMULADOS de toda la pelea:
//     un derribo en el asalto 1 puntuaba 10-8 todos los asaltos siguientes.
//  3. El umbral de dominio para el 10-8 estaba en 45 sobre una escala que lo
//     alcanzaba fácil: salía un 13,6% de rondas 10-8 (real: 4-5%). Un 10-8
//     compensado por dos 10-9 deja 28-28, y de ahí salían casi todos los
//     empates: eran el 5,3% de los combates.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';

Fighter _f(String n, int s) => Fighter(
      name: n, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: s, grappling: s, submissions: s, takedownDefense: s,
      power: s, cardio: s, chin: s, discipline: 65,
      injuryProneness: 70, fightIq: s, charisma: 60,
    );

class _Res {
  int total = 0, empates = 0, decisiones = 0;
  int rondas = 0, r1010 = 0, r108 = 0;
  double sigPorPeleador = 0;
}

_Res _simular(int nivelA, int nivelB, int n) {
  final r = _Res()..total = n;
  double sig = 0;
  int conDec = 0;
  for (int i = 0; i < n; i++) {
    final e = FightEngine();
    final a = _f('A', nivelA);
    final b = _f('B', nivelB);
    int g = 0;
    while (!e.isFinished && g < 400) {
      e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
      g++;
    }
    for (int x = 0; x < e.roundScoresA.length; x++) {
      for (int j = 0; j < e.roundScoresA[x].length; j++) {
        r.rondas++;
        final d = (e.roundScoresA[x][j] - e.roundScoresB[x][j]).abs();
        if (d == 0) r.r1010++;
        if (d >= 2) r.r108++;
      }
    }
    if (e.winMethod == 'DRAW') r.empates++;
    if (e.winMethod == 'DEC' || e.winMethod == 'DRAW') {
      r.decisiones++;
      sig += (e.sigStrikesA + e.sigStrikesB) / 2;
      conDec++;
    }
  }
  r.sigPorPeleador = conDec > 0 ? sig / conDec : 0;
  return r;
}

void main() {
  group('puntuación y decisiones', () {
    test('los empates son raros, como en el MMA real', () {
      final r = _simular(70, 70, 500);
      final pct = r.empates * 100 / r.total;
      expect(pct, lessThan(3.0),
          reason: 'antes eran el 5,3% incluso entre peleadores idénticos; '
              'en el MMA real no llegan al 1%');
    });

    test('el 10-10 casi no existe y el 10-8 es excepcional', () {
      final r = _simular(70, 70, 300);
      expect(r.r1010 * 100 / r.rondas, lessThan(2.0),
          reason: 'en MMA el 10-10 es rarísimo');
      final pct108 = r.r108 * 100 / r.rondas;
      expect(pct108, lessThan(7.0),
          reason: 'el 10-8 exige dominio aplastante; llegó a ser el 13,6%');
    });

    test('el volumen de golpes es realista', () {
      final r = _simular(70, 70, 200);
      expect(r.sigPorPeleador, greaterThan(25),
          reason: 'una pelea de 3 asaltos no puede quedarse en cuatro golpes');
      expect(r.sigPorPeleador, lessThan(90),
          reason: 'ni convertirse en un tiroteo irreal');
    });

    test('un derribo no puntúa 10-8 en los asaltos siguientes', () {
      // Con derribos frecuentes (pegador contra barbilla frágil), el ratio de
      // rondas 10-8 debe seguir siendo contenido. Antes, un solo derribo
      // marcaba 10-8 el resto del combate.
      // Medido con el arreglo puesto: 19-22% de rondas 10-8, que es coherente
      // con una diferencia de nivel de 18 puntos. Con el contador acumulado
      // se disparaba muy por encima, porque un solo derribo marcaba 10-8 el
      // resto del combate. El umbral deja margen a la varianza del muestreo.
      final r = _simular(80, 62, 250);
      expect(r.r108 * 100 / r.rondas, lessThan(32.0),
          reason: 'los derribos deben puntuar la ronda en la que ocurren, '
              'no todas las posteriores');
    });
  });

  // ══════════════════════════════════════════════════════════════════════
  // JUSTICIA DE LAS DECISIONES
  //
  // La fórmula de puntuación era `sig*2.0 + daño*0.35 + control*0.25`: puro
  // volumen, con el daño pesando seis veces menos que los golpes contados, y
  // sin que los derribos ni la presión aparecieran por ningún lado. Ahora
  // sigue el orden real de las Reglas Unificadas: daño, luego volumen, luego
  // agresividad, luego control.
  // ══════════════════════════════════════════════════════════════════════
  group('justicia de las decisiones', () {
    _Juicio juzgar(int nivelA, int nivelB, int n) {
      final j = _Juicio();
      for (int i = 0; i < n; i++) {
        final e = FightEngine();
        final a = _f('A', nivelA);
        final b = _f('B', nivelB);
        int g = 0;
        while (!e.isFinished && g < 400) {
          e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
          g++;
        }
        if (e.winMethod != 'DEC' && e.winMethod != 'DRAW') continue;
        j.decisiones++;
        final gana = e.fightWinner?.name == 'A';
        final sigG = gana ? e.sigStrikesA : e.sigStrikesB;
        final sigP = gana ? e.sigStrikesB : e.sigStrikesA;
        final tdG = gana ? e.takedownsA : e.takedownsB;
        final tdP = gana ? e.takedownsB : e.takedownsA;
        final kdG = gana ? e.knockdownsA : e.knockdownsB;
        final kdP = gana ? e.knockdownsB : e.knockdownsA;
        if (sigG > sigP) j.ganaMasSig++;
        // Robo de verdad: pierde con muchos más significativos y sin que el
        // ganador tenga NADA que lo justifique.
        if (sigP > sigG * 1.25 && tdG <= tdP && kdG <= kdP) j.robos++;
        final t = e.judgeScoresA[0] >= e.judgeScoresB[0]
            ? '${e.judgeScoresA[0]}-${e.judgeScoresB[0]}'
            : '${e.judgeScoresB[0]}-${e.judgeScoresA[0]}';
        if (t == '30-27' || t == '30-26' || t == '30-25' || t == '29-26') {
          j.barridos++;
        }
      }
      return j;
    }

    test('casi siempre gana quien conecta más significativos', () {
      // 900 peleas y no 400. `juzgar` mete los empates en el recuento y los
      // apunta siempre como "no ganó quien conectó más", así que la tasa
      // baila más de lo que parece. Medido con 2.000 decisiones: 86,1%,
      // clavado al 86% de la UFC real. Pero con 400 peleas el intervalo
      // rozaba el límite y el test caía una vez de cada cinco.
      final j = juzgar(72, 72, 900);
      final pct = j.ganaMasSig * 100 / j.decisiones;
      expect(pct, greaterThan(78.0),
          reason: 'en la UFC real gana el 86% de las veces; medido aquí '
              '${pct.toStringAsFixed(1)}%');
      expect(pct, lessThan(97.0),
          reason: 'pero no puede ser el 100%: derribos y control también '
              'ganan rondas, y eso es MMA, no kickboxing');
    });

    test('los robos son excepcionales', () {
      // Medido con 6.000 peleas: 3,4%, cerca del ~3% de la UFC (con los jueces
      // de criterio propio dejó de ser el 1,5% de antes). Con 900 peleas el
      // azar la llevaba por encima del 5% una de cada pocas veces; con 2.500
      // el límite queda a más de tres desviaciones.
      final j = juzgar(72, 72, 2500);
      expect(j.robos * 100 / j.decisiones, lessThan(5.0),
          reason: 'con la fórmula de puro volumen salía un 6,7% de peleas '
              'perdidas con un 25% más de significativos y sin que el rival '
              'tuviera derribos ni derribos-KO que lo justificaran');
    });

    test('los derribos pesan en la tarjeta', () {
      // Un luchador con ventaja de lucha tiene que poder ganar rondas
      // llevándose la pelea al suelo, no solo golpeando.
      int conDerribos = 0, sinDerribos = 0;
      for (int i = 0; i < 300; i++) {
        final e = FightEngine();
        final a = Fighter(
          name: 'Luchador', nickname: '', age: 27,
          weightClass: 'Lightweight (155 lbs)',
          striking: 64, grappling: 88, submissions: 80, takedownDefense: 84,
          power: 66, cardio: 74, chin: 72, discipline: 65,
          injuryProneness: 70, fightIq: 74, charisma: 60,
        );
        final b = Fighter(
          name: 'Golpeador', nickname: '', age: 27,
          weightClass: 'Lightweight (155 lbs)',
          striking: 84, grappling: 62, submissions: 62, takedownDefense: 62,
          power: 80, cardio: 74, chin: 72, discipline: 65,
          injuryProneness: 70, fightIq: 74, charisma: 60,
        );
        int g = 0;
        while (!e.isFinished && g < 400) {
          e.playNextMinute(a, Tactic.takedownHeavy, b, Tactic.balanced);
          g++;
        }
        if (e.winMethod != 'DEC') continue;
        if (e.fightWinner?.name == 'Luchador') {
          conDerribos++;
        } else {
          sinDerribos++;
        }
      }
      final total = conDerribos + sinDerribos;
      expect(total, greaterThan(30), reason: 'debe haber decisiones que medir');
      expect(conDerribos * 100 / total, greaterThan(30.0),
          reason: 'un luchador que derriba una y otra vez no puede perder '
              'siempre en las tarjetas contra un golpeador');
    });

    test('cuanto mayor es la diferencia, más amplia la tarjeta', () {
      // El margen exigido bajó de 12 a 7, y las muestras subieron de 250 a
      // 600. No es que el test molestara: es que el criterio de los jueces
      // cambió a propósito.
      //
      // Antes, el error de apreciación de cada juez era proporcional a la
      // diferencia de la ronda, así que una ronda ganada por dos golpes se la
      // llevaban los tres por unanimidad y las tarjetas eran casi
      // deterministas. Con jueces que discrepan de verdad en las rondas
      // apretadas, la distancia entre una pelea pareja y una desnivelada se
      // comprime: medido, 29% de barridos entre iguales y 41% con catorce
      // puntos de diferencia. Doce puntos de margen dejaba el test justo en
      // el filo y fallaba una de cada seis veces por puro azar.
      //
      // Lo que el test protege sigue siendo lo mismo: que la superioridad se
      // note en la tarjeta. Solo que ahora se mide contra el criterio nuevo.
      final parejos = juzgar(72, 72, 600);
      final desnivel = juzgar(86, 72, 600);
      final pctParejos = parejos.barridos * 100 / parejos.decisiones;
      final pctDesnivel = desnivel.barridos * 100 / desnivel.decisiones;
      expect(pctDesnivel, greaterThan(pctParejos + 7),
          reason: 'una superioridad de 14 puntos tiene que traducirse en más '
              'barridos 30-27 que un combate igualado. Parejos: '
              '${pctParejos.toStringAsFixed(1)}%, desnivel: '
              '${pctDesnivel.toStringAsFixed(1)}%');
    });
  });

  // El desglose ronda a ronda numeraba desde R0: `_scoreTheRound` puntúa
  // ANTES de `currentRound++`, así que el `- 1` que tenía sobraba. Se veía en
  // la pantalla post-combate de cualquier pelea que llegara a las tarjetas.
  test('las tarjetas de los jueces numeran las rondas desde R1', () {
    for (int intento = 0; intento < 30; intento++) {
      final a = _f('A', 75);
      final b = _f('B', 74);
      final e = FightEngine();
      int g = 0;
      while (!e.isFinished && g < 400) {
        e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
        g++;
      }
      for (int i = 0; i < e.judgesScorecards.length; i++) {
        expect(e.judgesScorecards[i].startsWith('R${i + 1}'), isTrue,
            reason: 'las rondas van correlativas desde 1, no desde 0: '
                '${e.judgesScorecards[i]}');
      }
    }
  });
}

class _Juicio {
  int decisiones = 0, ganaMasSig = 0, robos = 0, barridos = 0;
}
