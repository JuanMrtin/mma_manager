// El rodaje en grandes noches. La primera vez de estelar, la primera pelea por
// un cinturón, la primera noche delante de veinte mil personas: los nervios
// pesan. Se sale tenso, se gasta más aire del que toca y se decide peor en el
// primer asalto; en el segundo ya menos. Eso se quita a base de noches: el que
// ha estado ahí cinco veces sale como si nada.
//
// Vale para el jugador y para el rival (al que se le estima por su carrera).
// En modo entrenador es una decisión de verdad: meter a un pupilo demasiado
// pronto en una noche enorme puede bloquearle. Sin interfaz
// (test/escenario_test.dart).
import 'fighter.dart';

/// Cómo de grande es una noche.
enum TamanoDeNoche { normal, grande, enorme }

String nombreDelTamano(TamanoDeNoche t) => switch (t) {
      TamanoDeNoche.normal => 'Noche normal',
      TamanoDeNoche.grande => 'Noche grande',
      TamanoDeNoche.enorme => 'Noche enorme',
    };

/// El tamaño de la noche, por lo que hay en juego y dónde.
///
/// [prestigio] es el de la liga (0 a 100); [estelar] y [coestelar], el sitio
/// en el cartel; [principal], que va en el cartel principal.
TamanoDeNoche tamanoDeNoche({
  required int prestigio,
  required bool porTitulo,
  required bool estelar,
  required bool coestelar,
  required bool principal,
  bool superpelea = false,
}) {
  if (superpelea) return TamanoDeNoche.enorme;
  if (porTitulo && prestigio >= 60) return TamanoDeNoche.enorme;
  if (estelar && prestigio >= 75) return TamanoDeNoche.enorme;
  if (porTitulo) return TamanoDeNoche.grande;
  if ((estelar || coestelar) && prestigio >= 40) return TamanoDeNoche.grande;
  if (principal && prestigio >= 75) return TamanoDeNoche.grande;
  return TamanoDeNoche.normal;
}

/// Los nervios de la noche, de 0 (ninguno) a 1 (bloqueado), según las noches
/// de ese tamaño que ya ha vivido.
///
/// [grandes] cuenta las noches grandes o enormes; [enormes], solo las
/// enormes. [carisma] alto (al que le gusta el foco) y [psicologia] (el
/// método del entrenador, o el psicólogo) los rebajan.
double nerviosDeLaNoche(TamanoDeNoche t,
    {required int grandes, required int enormes, int carisma = 60, bool psicologia = false}) {
  double n = switch (t) {
    TamanoDeNoche.normal => 0.0,
    TamanoDeNoche.grande => const [0.5, 0.25, 0.0][grandes.clamp(0, 2)],
    TamanoDeNoche.enorme => const [1.0, 0.6, 0.3, 0.0][enormes.clamp(0, 3)],
  };
  if (t == TamanoDeNoche.enorme && grandes >= 3) n *= 0.8; // ya sabe lo que es una noche grande
  if (carisma >= 80) n *= 0.7;
  if (psicologia) n *= 0.5;
  return n.clamp(0.0, 1.0);
}

/// Las noches grandes y enormes que ha vivido un peleador del mundo, por su
/// carrera: los que han peleado por un cinturón o están arriba las conocen.
({int grandes, int enormes}) rodajeEstimado(Fighter f) {
  final int titulos = f.titleWins + f.titleDefenses;
  final int enormes = titulos * 2 + (f.rank >= 0 && f.rank <= 5 ? 2 : 0);
  final int grandes = enormes + (f.rank >= 0 && f.rank <= 15 ? 3 : 0) + f.wins ~/ 6;
  return (grandes: grandes, enormes: enormes);
}

/// Lo que pierde de forma en el asalto [asalto] quien sale con [nervios]:
/// entero en el primero, la mitad en el segundo, nada después.
double castigoDeNervios(double nervios, int asalto) =>
    asalto == 1 ? 0.08 * nervios : (asalto == 2 ? 0.04 * nervios : 0.0);

/// El aire de más que se va por minuto con [nervios] en el asalto [asalto].
double aireDeNervios(double nervios, int asalto) =>
    asalto == 1 ? 0.7 * nervios : (asalto == 2 ? 0.3 * nervios : 0.0);
