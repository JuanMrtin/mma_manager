// El resultado tiene que salir del plan de pelea, de las stats y del
// emparejamiento —no de la suerte.
//
// Al quitar la ventaja oculta del jugador quedó a la vista que casi nada
// decidía la pelea salvo golpeo y lucha. Medido subiendo +12 puntos sobre un
// clon: golpeo 74%, lucha 66%... pero pegada 46%, mandíbula 51%, defensa de
// derribo 47% y IQ 55%. Es decir, ruido. Y en la matriz de planes de pelea
// mantener distancia le ganaba a TODO (65%, 71%, 69%): no era una decisión,
// era el botón correcto.
//
// La causa de fondo era que las tarjetas se decidían por RECUENTO de golpes
// (volumen 1,55 contra daño 0,55), y las decisiones son el 70% de las peleas.
// Con eso, todo lo que no fuera acumular golpes daba igual.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';

Fighter _f(String nombre, int base, {Map<String, int>? sube}) {
  final f = Fighter(
    name: nombre, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
    striking: base, grappling: base, submissions: base,
    takedownDefense: base, power: base, cardio: base,
    chin: base, discipline: 60, injuryProneness: 70,
    fightIq: base, charisma: 60,
  );
  // Se les da historial a proposito. Sin peleas encima, `consistency` baja y
  // la "noche" de cada uno mete una varianza del +-14% que tapa justo lo que
  // estos tests quieren medir: el efecto de UNA stat. Aqui se controla esa
  // variable; la forma de la noche se prueba aparte, en
  // fighter_variance_test.dart.
  f.wins = 16;

  sube?.forEach((k, v) {
    switch (k) {
      case 'striking': f.striking = v; break;
      case 'grappling': f.grappling = v; break;
      case 'power': f.power = v; break;
      case 'chin': f.chin = v; break;
      case 'takedownDefense': f.takedownDefense = v; break;
      case 'fightIq': f.fightIq = v; break;
    }
  });
  return f;
}

class _R {
  int gana = 0, koFavor = 0, koContra = 0, n = 0;
  double get pctGana => gana * 100 / n;
  double get pctKoContra => koContra * 100 / n;
  double get pctKoFavor => koFavor * 100 / n;
}

_R _duelo(
  int n, {
  Map<String, int>? mejora,
  Map<String, int>? rival,
  Tactic ta = Tactic.balanced,
  Tactic tb = Tactic.balanced,
}) {
  final r = _R()..n = n;
  for (int i = 0; i < n; i++) {
    final e = FightEngine();
    final a = _f('A', 75, sube: mejora);
    final b = _f('B', 75, sube: rival);
    int g = 0;
    while (!e.isFinished && g < 400) {
      e.playNextMinute(a, ta, b, tb);
      g++;
    }
    final esA = e.fightWinner?.name == 'A';
    if (esA) r.gana++;
    if (isKoMethod(e.winMethod)) {
      if (esA) {
        r.koFavor++;
      } else {
        r.koContra++;
      }
    }
  }
  return r;
}

void main() {
  // Con semilla: si algo falla, es por el motor y no por la suerte.
  setUp(() => sembrarAzar(21));
  tearDown(() => sembrarAzar(null));

  group('las stats se notan', () {
    test('la pegada gana peleas por KO', () {
      // El techo de daño por combo iba de 6 a 20 y el daño medio a pegada 75
      // ya era 16,8: recortaba la mitad de los golpes y aplastaba justo la
      // diferencia. Y la probabilidad de derribo saturaba en su tope en
      // cualquier golpe limpio. Con las dos fórmulas saturadas, +12 de pegada
      // no cambiaba el KO ni un punto.
      //
      // 1.100 muestras por lado. Las tasas de KO son pequeñas (~8% y ~15%) y
      // se comparan DOS medidas, así que el error se suma: con 500 por lado
      // el cociente bailaba lo suficiente como para caer por azar.
      final normal = _duelo(1100);
      final pegador = _duelo(1100, mejora: {'power': 92});
      expect(pegador.pctKoFavor, greaterThan(normal.pctKoFavor * 1.30),
          reason: 'pegar más fuerte tiene que noquear más. Normal: '
              '${normal.pctKoFavor.toStringAsFixed(1)}%, pegador: '
              '${pegador.pctKoFavor.toStringAsFixed(1)}%');
    });

    test('la mandíbula es la respuesta a un pegador', () {
      // La mandíbula solo dividía el daño recibido y no se notaba. Ahora
      // cuenta también para aguantar de pie cuando ya te han tocado, que es
      // lo que decide si el árbitro para.
      final pegador = {'power': 92};
      final cristal = _duelo(500, rival: pegador);
      final granito = _duelo(500, mejora: {'chin': 99}, rival: pegador);
      expect(granito.pctKoContra, lessThan(cristal.pctKoContra * 0.70),
          reason: 'una gran mandíbula tiene que reducir los KO recibidos '
              'contra un pegador. Cristal: '
              '${cristal.pctKoContra.toStringAsFixed(1)}%, granito: '
              '${granito.pctKoContra.toStringAsFixed(1)}%');
    });

    test('la defensa de derribo importa contra un luchador y no contra otros',
        () {
      // Es una stat de emparejamiento: contra alguien que no entra a por el
      // derribo no puede servir de nada, y contra un luchador tiene que
      // decidir la pelea. Eso es lo que hace que dos peleadores del mismo
      // nivel general den peleas distintas según con quién les toque.
      //
      // Medido con 2.500 peleas por punto y peleadores con historial:
      // defensa 75 → 42,2%, defensa 87 → 49,0%, defensa 99 → 53,6%. Once
      // puntos y medio de diferencia entre los extremos, así que exigir 5 con
      // 700 muestras por lado deja margen de sobra.
      final luchador = {'grappling': 92, 'striking': 60};
      final sinDefensa =
          _duelo(700, rival: luchador, tb: Tactic.takedownHeavy);
      final conDefensa = _duelo(700,
          mejora: {'takedownDefense': 99},
          rival: luchador,
          tb: Tactic.takedownHeavy);
      expect(conDefensa.pctGana, greaterThan(sinDefensa.pctGana + 5),
          reason: 'saber defender el derribo tiene que cambiar la pelea '
              'contra un luchador. Sin: '
              '${sinDefensa.pctGana.toStringAsFixed(1)}%, con: '
              '${conDefensa.pctGana.toStringAsFixed(1)}%');
    });

    test('el IQ de combate es una stat de verdad', () {
      // Antes solo decidía quién llevaba el ritmo del minuto y valía un 5%.
      // Ahora también cuenta para encontrar el hueco y no estar donde va el
      // golpe, que es en lo que consiste leer una pelea.
      final listo = _duelo(500, mejora: {'fightIq': 92});
      expect(listo.pctGana, greaterThan(58.0),
          reason: 'leer la pelea tiene que valer tanto como pegar. Medido: '
              '${listo.pctGana.toStringAsFixed(1)}%');
    });
  });

  group('el plan de pelea es una decisión', () {
    test('ningún plan gana a todos los demás', () {
      // Mantener distancia daba la mejor defensa de pie Y +10 a la defensa
      // del derribo Y puntos de presión en la tarjeta. No tenía a quién
      // perder: 65%, 71% y 69% contra los otros tres.
      const n = 260;
      final medias = <Tactic, double>{};
      for (final propio in Tactic.values) {
        double suma = 0;
        for (final rival in Tactic.values) {
          suma += _duelo(n, ta: propio, tb: rival).pctGana;
        }
        medias[propio] = suma / Tactic.values.length;
      }
      final mejor = medias.values.reduce((a, b) => a > b ? a : b);
      final peor = medias.values.reduce((a, b) => a < b ? a : b);
      expect(mejor, lessThan(60.0),
          reason: 'si un plan gana el 60% contra cualquier cosa deja de ser '
              'una decisión: $medias');
      expect(mejor - peor, lessThan(16.0),
          reason: 'la distancia entre el mejor y el peor plan no puede ser '
              'tan grande que solo haya una opción sensata: $medias');
    });

    test('buscar el derribo castiga al que pelea hacia atrás', () {
      // El que retrocede va con el peso en el pie de atrás y no puede
      // plantarse a hacer el sprawl. Antes era al revés: mantener distancia
      // defendía MEJOR el derribo, y por eso no perdía contra nada.
      final contraDistancia =
          _duelo(600, ta: Tactic.takedownHeavy, tb: Tactic.keepDistance);
      expect(contraDistancia.pctGana, greaterThan(47.0),
          reason: 'salir a por el derribo contra alguien que se dedica a '
              'mantener la distancia no puede ser mal plan. Medido: '
              '${contraDistancia.pctGana.toStringAsFixed(1)}%');
    });
  });

  test('el médico no revisa siempre primero al jugador', () {
    // El chequeo médico de fin de asalto miraba a A —siempre el jugador—
    // antes que a B. En las guerras en las que los dos acaban destrozados, al
    // jugador le paraban la pelea antes de mirar al rival. Se veía con los
    // dos saliendo a por el KO, que es el plan que más cortes produce: dos
    // peleadores idénticos daban 45%-55% en vez de 50%-50%.
    final d = _duelo(700, ta: Tactic.seekKnockout, tb: Tactic.seekKnockout);
    expect(d.pctGana, greaterThan(43.0),
        reason: 'dos peleadores idénticos con el mismo plan reparten al 50%. '
            'Medido: ${d.pctGana.toStringAsFixed(1)}%');
    expect(d.pctGana, lessThan(57.0),
        reason: 'medido: ${d.pctGana.toStringAsFixed(1)}%');
  });
}
