// El plan de pelea del campamento. Se estudia al rival y se prepara una idea:
// llevarle al suelo, hacerle correr, ir a por su barbilla o buscar la
// sumisión. Si el plan ataca su punto débil y tú tienes con qué ejecutarlo,
// llegas a la pelea mejor; si ataca lo que mejor hace, has entrenado para otra
// pelea. Y un plan necesita días: elegido la víspera apenas cuenta.
//
// No hay pistas escondidas: el jugador ve sus números y los del rival y
// decide (test/plan_de_pelea_test.dart).
import 'fight_engine.dart' show Tactic;
import 'fighter.dart';

enum PlanDePelea { derribo, ritmo, barbilla, sumision, engano }

/// Los de la jaula, y los de un ring donde no hay lucha ni suelo.
const List<PlanDePelea> kPlanesDeJaula = [PlanDePelea.derribo, PlanDePelea.ritmo, PlanDePelea.barbilla, PlanDePelea.sumision];
const List<PlanDePelea> kPlanesDePie = [PlanDePelea.ritmo, PlanDePelea.barbilla, PlanDePelea.engano];

/// Avances de campamento con el plan para que cuente entero.
const int kAvancesParaElPlan = 6;

/// Lo que da (o quita) el plan, en forma de la noche.
const double kPremioDelPlan = 0.045;
const double kCastigoDelPlan = 0.02;

/// Lo que da un señuelo que el rival se traga.
const double kPremioDelSenuelo = 0.025;

String nombreDelPlan(PlanDePelea p) => switch (p) {
      PlanDePelea.derribo => 'Llevarle al suelo',
      PlanDePelea.ritmo => 'Hacerle correr',
      PlanDePelea.barbilla => 'A por su barbilla',
      PlanDePelea.sumision => 'Buscar la sumisión',
      PlanDePelea.engano => 'Engañarle con fintas',
    };

/// La orden con la que se pelea ese plan: con la que sales si no dices otra.
Tactic tacticaDelPlan(PlanDePelea p) => switch (p) {
      PlanDePelea.derribo || PlanDePelea.sumision => Tactic.takedownHeavy,
      PlanDePelea.ritmo => Tactic.keepDistance,
      PlanDePelea.barbilla => Tactic.seekKnockout,
      PlanDePelea.engano => Tactic.balanced,
    };

/// Con cuánto trabajo detrás sales, de 0,3 a 1, por los [avances] de
/// campamento que lleva el plan.
double trabajoDelPlan(int avances) => (avances / kAvancesParaElPlan).clamp(0.3, 1.0).toDouble();

/// Qué se le mira al rival para cada plan.
String queSeLeMira(PlanDePelea p) => switch (p) {
      PlanDePelea.derribo => 'defensa de derribo',
      PlanDePelea.ritmo => 'cardio',
      PlanDePelea.barbilla => 'barbilla',
      PlanDePelea.sumision => 'lucha',
      PlanDePelea.engano => 'lectura del combate',
    };

/// Lo que tiene el rival en lo que ataca el plan.
int suNumero(PlanDePelea p, Fighter rival) => switch (p) {
      PlanDePelea.derribo => rival.takedownDefense,
      PlanDePelea.ritmo => rival.cardio,
      PlanDePelea.barbilla => rival.chin,
      PlanDePelea.sumision => rival.grappling,
      PlanDePelea.engano => rival.fightIq,
    };

/// Lo que tienes tú para ejecutarlo.
int tuNumero(PlanDePelea p, Fighter yo) => switch (p) {
      PlanDePelea.derribo => yo.grappling,
      PlanDePelea.ritmo => yo.cardio,
      PlanDePelea.barbilla => yo.power,
      PlanDePelea.sumision => yo.submissions,
      PlanDePelea.engano => yo.fightIq,
    };

/// Si el plan ataca el punto más débil del rival (1), el segundo (0,5), su
/// punto fuerte (-1) o nada especial (0).
double acierto(PlanDePelea p, Fighter rival, {bool dePie = false}) {
  final List<PlanDePelea> orden = [...dePie ? kPlanesDePie : kPlanesDeJaula]
    ..sort((a, b) => suNumero(a, rival).compareTo(suNumero(b, rival)));
  final int i = orden.indexOf(p);
  if (i == 0) return 1;
  if (i == 1) return 0.5;
  if (i == orden.length - 1) return -1;
  return 0;
}

/// Lo que gana (positivo) o pierde (negativo) de forma esta noche quien llega
/// con el plan [p] contra [rival], después de [avances] de campamento con él.
double efectoDelPlan(PlanDePelea p, Fighter yo, Fighter rival, int avances, {bool dePie = false}) {
  final double a = acierto(p, rival, dePie: dePie);
  if (a < 0) return -kCastigoDelPlan;
  if (a == 0) return 0;
  // Atacar un punto débil con algo que no tienes no sirve de mucho.
  final double ejecucion = ((tuNumero(p, yo) - suNumero(p, rival) + 15) / 30).clamp(0.2, 1.0);
  final double trabajo = trabajoDelPlan(avances);
  return kPremioDelPlan * a * ejecucion * trabajo;
}

// --- El sparring que pelea como tu rival ---

/// Lo que te ahorra en la jaula haber entrenado contra alguien como él: es como
/// un 2,5% de forma.
const double kVentajaDelDoble = 0.025;

/// Lo que cansa: son sesiones a tope.
const int kFatigaDelDoble = 6;

/// Avances que tienen que quedar para traerlo (seis días).
const int kAvancesParaElDoble = 3;
