// Ruido, no suerte.
//
// La curva de dificultad se aplanó a base de dados: más ruido en el acierto,
// más en la iniciativa, más en el criterio de los jueces. Funcionaba, pero
// producía justo lo que no se quería —peleas que van y vienen sin sentido, el
// mismo peleador brillante un minuto y perdido al siguiente— y sobre todo
// repartía la varianza por igual entre todos, cuando la inconsistencia es
// precisamente una característica que distingue a unos peleadores de otros.
//
// El modelo ahora es otro: cada peleador tira UNA vez al empezar la pelea y
// esa "noche" le dura los cinco asaltos. Lo mucho o poco que se aleje de su
// nivel sale de su disciplina, sus peleas encima y su edad. Un veterano
// metódico es el que es; un chaval indisciplinado puede hacer la pelea de su
// vida o no aparecer. Los dados por minuto se bajaron a cambio.
//
// Así la sorpresa sigue existiendo —tiene que existir— pero se puede leer en
// el rival antes de firmar y se puede entrenar en el propio.
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';

Fighter _f(
  String n,
  int stat, {
  int disc = 60,
  int edad = 27,
  int peleas = 12,
  int piel = 80,
}) {
  final f = Fighter(
    name: n, nickname: '', age: edad, weightClass: 'Lightweight (155 lbs)',
    striking: stat, grappling: stat, submissions: stat,
    takedownDefense: stat, power: stat, cardio: stat,
    chin: stat, discipline: disc, injuryProneness: piel,
    fightIq: stat, charisma: 60,
  );
  f.wins = peleas;
  return f;
}

class _R {
  final List<double> sig = [];
  int gana = 0, cortes = 0, n = 0;
  double stamFinal = 0;

  double get mediaSig => sig.reduce((a, b) => a + b) / sig.length;
  double get desviacionSig {
    final m = mediaSig;
    final v = sig.map((x) => (x - m) * (x - m)).reduce((a, b) => a + b) /
        sig.length;
    return sqrt(v);
  }
}

_R _sim(Fighter Function() a, Fighter Function() b, int n) {
  final r = _R()..n = n;
  for (int i = 0; i < n; i++) {
    final e = FightEngine();
    final fa = a();
    final fb = b();
    int g = 0;
    while (!e.isFinished && g < 400) {
      e.playNextMinute(fa, Tactic.balanced, fb, Tactic.balanced);
      g++;
    }
    if (e.fightWinner?.name == 'A') r.gana++;
    r.cortes += e.cutsA.length;
    r.stamFinal += fa.currentStamina;
    // Golpes por asalto: normaliza peleas cortas y largas.
    r.sig.add(e.sigStrikesA / e.currentRound.clamp(1, 5));
  }
  return r;
}

void main() {
  group('la consistencia es una característica del peleador', () {
    test('el veterano metódico es fiable y el chaval salvaje no', () {
      final veterano = _f('V', 75, disc: 94, edad: 32, peleas: 32);
      final normal = _f('N', 75, disc: 60, edad: 27, peleas: 12);
      final chaval = _f('C', 75, disc: 28, edad: 22, peleas: 3);

      expect(veterano.consistency, greaterThan(0.85),
          reason: 'disciplina alta y treinta peleas encima: rinde a su nivel '
              'casi siempre. Medido: ${veterano.consistency}');
      expect(chaval.consistency, lessThan(0.40),
          reason: 'sin disciplina, sin peleas y con veintidós años es una '
              'lotería. Medido: ${chaval.consistency}');
      expect(normal.consistency,
          allOf(greaterThan(chaval.consistency), lessThan(veterano.consistency)),
          reason: 'el profesional del montón queda en medio');
    });

    test('la disciplina es lo que más pesa, y se entrena', () {
      final antes = _f('X', 75, disc: 40, edad: 28, peleas: 15);
      final despues = _f('X', 75, disc: 85, edad: 28, peleas: 15);
      expect(despues.consistency - antes.consistency, greaterThan(0.30),
          reason: 'subir disciplina tiene que ser la forma de dejar de ser '
              'un peleador impredecible');
    });

    test('el errático sale disparado o no aparece; el metódico, ni una cosa '
        'ni la otra', () {
      // Comprobación de que la "noche" está enganchada de verdad al motor.
      //
      // No se mide la dispersión de los golpes porque ahí la señal se pierde:
      // casi toda la variación de una pelea a otra viene de cómo se desarrolla
      // —cuántos asaltos dura, si va al suelo—, y la forma solo mueve la
      // desviación de 8,08 a 8,77. Se mide directamente el estado con el que
      // sale cada uno, que es lo que la forma controla.
      int veces(int disc, int edad, int peleas) {
        int raras = 0;
        for (int i = 0; i < 300; i++) {
          final e = FightEngine();
          e.playNextMinute(
              _f('A', 75, disc: disc, edad: edad, peleas: peleas),
              Tactic.balanced,
              _f('B', 75, disc: 94, edad: 32, peleas: 32),
              Tactic.balanced);
          final nota = e.notaDeForma.split('·').first;
          if (nota.contains('inspirado') || nota.contains('no ha salido')) {
            raras++;
          }
        }
        return raras;
      }

      final metodico = veces(94, 32, 32);
      final erratico = veces(25, 22, 2);
      expect(metodico, lessThan(15),
          reason: 'un veterano metódico sale a su nivel prácticamente '
              'siempre. Noches raras: $metodico de 300');
      expect(erratico, greaterThan(150),
          reason: 'un chaval indisciplinado sale disparado o no aparece muy a '
              'menudo. Noches raras: $erratico de 300');
    });
  });

  group('las stats que el motor ignoraba', () {
    test('la piel decide quién se abre', () {
      // `injuryProneness` no aparecía en el motor de pelea por ningún lado:
      // todo el mundo se cortaba con la misma probabilidad, un 25% fijo. En
      // este proyecto la stat funciona como RESISTENCIA —a más número, más
      // dura la piel— tal y como la usa el manager.
      const n = 600;
      final fina = _sim(() => _f('A', 75, piel: 40), () => _f('B', 75), n);
      final dura = _sim(() => _f('A', 75, piel: 95), () => _f('B', 75), n);
      expect(fina.cortes / n, greaterThan((dura.cortes / n) * 1.6),
          reason: 'hay peleadores que se abren mirándolos y otros que salen '
              'limpios de veinticinco minutos. Piel fina: '
              '${(fina.cortes / n).toStringAsFixed(2)} cortes por pelea, '
              'piel dura: ${(dura.cortes / n).toStringAsFixed(2)}');
    });

    test('al veterano se le acaba la gasolina en los asaltos finales', () {
      // La edad no entraba en el motor: un peleador de 39 años competía
      // exactamente igual que uno de 25 con las mismas stats. La técnica que
      // se pierde con los años ya la descuenta `applyAgeDecline` sobre las
      // stats, así que aquí solo se toca el depósito —que además es el único
      // eje que tienen los rivales de la base de datos, cuyas stats son una
      // foto fija.
      const n = 600;
      final joven = _sim(() => _f('A', 78, edad: 27, peleas: 25),
          () => _f('B', 78, edad: 27, peleas: 25), n);
      final viejo = _sim(() => _f('A', 78, edad: 41, peleas: 25),
          () => _f('B', 78, edad: 27, peleas: 25), n);

      expect(viejo.stamFinal / n, lessThan(joven.stamFinal / n - 5),
          reason: 'el veterano tiene que llegar más vacío al final. Joven: '
              '${(joven.stamFinal / n).toStringAsFixed(0)}, veterano: '
              '${(viejo.stamFinal / n).toStringAsFixed(0)}');
      expect(viejo.gana, lessThan(joven.gana),
          reason: 'y eso le tiene que costar peleas contra un rival de su '
              'mismo nivel pero catorce años más joven');
    });
  });
}
