// Regresión del reparto de resultados del motor de pelea.
//
// Dos fallos que arreglan estos tests:
//  1. El motor generaba "TKO (Cortes)" pero todo el juego comparaba con
//     `== 'KO'` exacto, así que un TKO no sumaba al récord ni contaba como
//     finalización para entrar en ligas o romper techo.
//  2. Conectar un golpe exigía ganar la comparación de striking Y superar una
//     tirada con suelo del 15%. Medido: 0,6 combos limpios a la cabeza por
//     pelea y los dos peleadores acababan los 15 minutos con 98 de 100 de
//     vida. Los KO eran casi imposibles, sobre todo entre peleadores flojos.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';

Fighter _f(String n, int stat, {int? power, int? chin}) => Fighter(
      name: n, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: stat, grappling: stat, submissions: stat,
      takedownDefense: stat, power: power ?? stat, cardio: stat,
      chin: chin ?? stat, discipline: 60, injuryProneness: 70,
      fightIq: stat, charisma: 60,
    );

class _Resultado {
  int ko = 0, sub = 0, ganaA = 0, total = 0;
  double get pctKo => ko * 100 / total;
  double get pctGanaA => ganaA * 100 / total;
}

_Resultado _simular(
  Fighter Function() a,
  Fighter Function() b,
  int n, {
  Tactic ta = Tactic.balanced,
  Tactic tb = Tactic.balanced,
}) {
  final r = _Resultado()..total = n;
  for (int i = 0; i < n; i++) {
    final e = FightEngine();
    final fa = a();
    final fb = b();
    int guard = 0;
    while (!e.isFinished && guard < 400) {
      e.playNextMinute(fa, ta, fb, tb);
      guard++;
    }
    if (isKoMethod(e.winMethod)) r.ko++;
    if (e.winMethod.toUpperCase().contains('SUB')) r.sub++;
    if (e.fightWinner?.name == 'A') r.ganaA++;
  }
  return r;
}

void main() {
  group('métodos de victoria', () {
    test('un TKO cuenta como KO para el récord', () {
      expect(isKoMethod('KO'), isTrue);
      expect(isKoMethod('TKO (Cortes)'), isTrue,
          reason: 'la parada médica es el método que generaba el motor y '
              'quedaba fuera del récord');
      expect(isKoMethod('TKO (R2, 03:00)'), isTrue);
      expect(isKoMethod('DEC'), isFalse);
      expect(isKoMethod('DRAW'), isFalse);
      expect(isKoMethod('SUB'), isFalse);
      expect(isKoMethod('Sumision por Tap'), isFalse);
    });

    test('KO y sumisión cuentan como finalización', () {
      expect(isFinishMethod('TKO (Cortes)'), isTrue);
      expect(isFinishMethod('SUB'), isTrue);
      expect(isFinishMethod('DEC'), isFalse);
    });
  });

  group('reparto de KO', () {
    test('dos peleadores malos también pueden noquearse', () {
      final r = _simular(() => _f('A', 55), () => _f('B', 55), 250);
      expect(r.pctKo, greaterThan(6.0),
          reason: 'entre dos peleadores flojos tiene que haber KO; antes de '
              'arreglarlo era el 1%');
      expect(r.pctKo, lessThan(45.0),
          reason: 'pero tampoco puede ser una carnicería');
    });

    test('la pegada contra la barbilla decide, no un umbral fijo', () {
      // 250 por rama daba demasiada varianza y el test parpadeaba en la
      // suite completa: el ratio real ronda 3-4, pero de vez en cuando caia
      // por debajo del 1,8 exigido. Con 500 el margen es real.
      final pegador = _simular(
          () => _f('A', 70, power: 92), () => _f('B', 70, chin: 50), 500);
      final flojo = _simular(
          () => _f('A', 70, power: 50), () => _f('B', 70, chin: 92), 500);
      // Se compara la DIFERENCIA en puntos, no el cociente. Un cociente de
      // dos tasas pequeñas (8% contra 21%) tiene una varianza enorme y hacía
      // parpadear el test aunque el motor estuviera bien; la diferencia mide
      // lo mismo y es estable.
      expect(pegador.pctKo - flojo.pctKo, greaterThan(6.0),
          reason: 'un pegador contra una barbilla frágil debe noquear mucho '
              'más que un manos-blandas contra una barbilla de hierro');
    });

    test('el mejor peleador sigue ganando: esto no es una lotería', () {
      // Al abrir la probabilidad de conectar hay que asegurarse de no haber
      // convertido el motor en una moneda al aire.
      final r = _simular(() => _f('A', 90), () => _f('B', 58), 200);
      expect(r.pctGanaA, greaterThan(85.0),
          reason: 'una diferencia de 32 puntos de nivel tiene que notarse');
    });

    test('la táctica pesa más que el nivel en cómo acaba la pelea', () {
      // Mismos dos peleadores, solo cambia lo que deciden hacer.
      final guerra = _simular(() => _f('A', 72), () => _f('B', 72), 250,
          ta: Tactic.seekKnockout, tb: Tactic.seekKnockout);
      final ajedrez = _simular(() => _f('A', 72), () => _f('B', 72), 250,
          ta: Tactic.keepDistance, tb: Tactic.keepDistance);
      expect(guerra.pctKo, greaterThan(ajedrez.pctKo * 3),
          reason: 'salir los dos a por el KO tiene que acabar en KO mucho más '
              'a menudo que quedarse los dos a distancia, con los MISMOS '
              'peleadores: la finalización no puede depender solo de tus stats');
    });

    test('un rival defensivo es mucho más difícil de finalizar', () {
      final contraDefensivo = _simular(() => _f('A', 78), () => _f('B', 72), 250,
          ta: Tactic.seekKnockout, tb: Tactic.keepDistance);
      final contraAgresivo = _simular(() => _f('A', 78), () => _f('B', 72), 250,
          ta: Tactic.seekKnockout, tb: Tactic.seekKnockout);
      expect(contraAgresivo.pctKo, greaterThan(contraDefensivo.pctKo),
          reason: 'la táctica DEL RIVAL tiene que contar');
    });

    test('ni el mejor peleador finaliza siempre', () {
      final r = _simular(() => _f('A', 88), () => _f('B', 70), 250,
          ta: Tactic.balanced, tb: Tactic.keepDistance);
      expect(r.pctGanaA, greaterThan(70.0),
          reason: 'el mejor debe ganar la mayoría');
      expect(r.ko + r.sub, lessThan(r.total * 0.85),
          reason: 'pero un rival que se protege tiene que poder llegar vivo a '
              'la decisión: ser un prospecto no es finalizar siempre');
    });

    test('tras un derribo la pelea va al suelo: esto es MMA, no boxeo', () {
      // En boxeo hay conteo y el caído se levanta. En MMA el que tumba se
      // lanza encima. Antes el motor devolvía a los dos de pie.
      int golpazos = 0, alSuelo = 0, frasesDeBoxeo = 0;
      for (int i = 0; i < 120; i++) {
        final e = FightEngine();
        final a = _f('A', 80, power: 92);
        final b = _f('B', 68, chin: 55);
        int guard = 0;
        while (!e.isFinished && guard < 400) {
          final txt = e.playNextMinute(
              a, Tactic.seekKnockout, b, Tactic.seekKnockout);
          if (txt.contains('GOLPAZO')) {
            golpazos++;
            if (txt.contains('SE LANZA ENCIMA')) alSuelo++;
            if (txt.contains('la pelea continua') ||
                txt.contains('permite que se recupere')) {
              frasesDeBoxeo++;
            }
          }
          guard++;
        }
      }
      expect(golpazos, greaterThan(0), reason: 'debe haber derribos que medir');
      expect(frasesDeBoxeo, 0,
          reason: 'no puede haber conteo de protección ni "se levanta y la '
              'pelea continua": eso es boxeo');
      expect(alSuelo, golpazos,
          reason: 'todo derribo que no acaba la pelea debe mandarla al suelo');
    });

    test('cada peleador tiene su propia forma de rematar', () {
      // Sin esto la probabilidad de finalizar salía de constantes iguales para
      // todos. En la vida real hay quien casi siempre finaliza y quien casi
      // nunca, y se nota en su récord: de ahí lo deduce el juego.
      Fighter pegador() => _f('A', 80, power: 92)
        ..wins = 20
        ..kos = 17
        ..fightingStyle = FightingStyle.striker;
      Fighter puntos() => _f('A', 80, power: 68)
        ..wins = 20
        ..kos = 1
        ..fightingStyle = FightingStyle.wrestler;

      expect(pegador().koInstinct, greaterThan(puntos().koInstinct * 1.8),
          reason: 'un peleador con 17 KO en 20 victorias tiene que rematar '
              'mucho más que uno con 1');

      // 250 peleas por rama daba demasiada varianza: medido, el ratio real
      // oscila entre 2,0 y 3,5, pero con esa muestra bajaba del 1,5 exigido
      // cada bastantes ejecuciones y el test parpadeaba.
      final rKo = _simular(pegador, () => _f('B', 74), 500);
      final rPts = _simular(puntos, () => _f('B', 74), 500);
      // Diferencia en puntos por el mismo motivo que arriba.
      expect(rKo.pctKo - rPts.pctKo, greaterThan(5.0),
          reason: 'y eso tiene que verse en cómo acaban sus peleas');
    });

    test('el sumisionista remata por abajo, no por arriba', () {
      final grappler = _f('A', 80, power: 66)
        ..wins = 20
        ..kos = 0
        ..subs = 14
        ..fightingStyle = FightingStyle.bjj;
      expect(grappler.subInstinct, greaterThan(grappler.koInstinct),
          reason: 'quien vive de las sumisiones no puede tener perfil de '
              'noqueador');
    });

    test('el instinto de los rivales se deduce solo, sin datos extra', () {
      // finisherGene = -1 significa "sin asignar": debe salir del récord.
      final sinDatos = _f('X', 75)..finisherGene = -1;
      expect(sinDatos.koInstinct, greaterThan(0.0),
          reason: 'un peleador sin historial no puede romper el cálculo');
      final conRecord = _f('Y', 75)
        ..finisherGene = -1
        ..wins = 12
        ..kos = 11;
      expect(conRecord.koInstinct, greaterThan(sinDatos.koInstinct));
    });

    test('los peleadores se hacen daño de verdad a lo largo del combate', () {
      double vidaFinal = 0;
      const n = 60;
      for (int i = 0; i < n; i++) {
        final e = FightEngine();
        final a = _f('A', 65);
        final b = _f('B', 65);
        int guard = 0;
        while (!e.isFinished && guard < 400) {
          e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
          guard++;
        }
        vidaFinal += (a.currentHeadHealth + b.currentHeadHealth) / 2;
      }
      expect(vidaFinal / n, lessThan(96.0),
          reason: 'antes acababan los 15 minutos con 98 de 100: no se daban');
    });
  });
}
