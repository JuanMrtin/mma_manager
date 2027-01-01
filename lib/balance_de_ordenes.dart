// Lo que mandas y lo que sale: al acabar cada asalto se cuenta, con los
// contadores del motor, qué ha hecho tu peleador con tu orden y con el plan del
// campamento. Sin interfaz y sin adornos: solo números que han pasado.
import 'fight_engine.dart';
import 'plan_de_pelea.dart';

/// Los contadores de tu lado (el A), en un momento o en un tramo.
class CuentasDeLaOrden {
  final int intentos, derribos, limpios, limpiosSuyos, cabeza, llaves, caidas;
  const CuentasDeLaOrden(
      {this.intentos = 0,
      this.derribos = 0,
      this.limpios = 0,
      this.limpiosSuyos = 0,
      this.cabeza = 0,
      this.llaves = 0,
      this.caidas = 0});

  factory CuentasDeLaOrden.de(FightEngine e) => CuentasDeLaOrden(
      intentos: e.derribosIntentadosA,
      derribos: e.takedownsA,
      limpios: e.sigStrikesA,
      limpiosSuyos: e.sigStrikesB,
      cabeza: e.zonasA[0],
      llaves: e.subAttemptsA,
      caidas: e.knockdownsA);

  CuentasDeLaOrden menos(CuentasDeLaOrden antes) => CuentasDeLaOrden(
      intentos: intentos - antes.intentos,
      derribos: derribos - antes.derribos,
      limpios: limpios - antes.limpios,
      limpiosSuyos: limpiosSuyos - antes.limpiosSuyos,
      cabeza: cabeza - antes.cabeza,
      llaves: llaves - antes.llaves,
      caidas: caidas - antes.caidas);
}

/// Lo que ha salido de la orden [orden] en el tramo [d]; null si no se pidió
/// nada concreto.
String? loQuePediste(Tactic orden, CuentasDeLaOrden d) => switch (orden) {
      Tactic.takedownHeavy => 'Pediste derribo. Entradas: ${d.intentos}. Al suelo: ${d.derribos}.',
      Tactic.seekKnockout => 'Pediste presión. Golpes limpios: tú ${d.limpios}, él ${d.limpiosSuyos}.',
      Tactic.keepDistance => 'Pediste distancia. Golpes limpios: tú ${d.limpios}, él ${d.limpiosSuyos}.',
      Tactic.balanced => null,
    };

/// Cómo va el plan del campamento en el tramo [d]. [aireSuyo], el aguante del
/// rival ahora mismo.
String loDelPlan(PlanDePelea plan, CuentasDeLaOrden d, double aireSuyo) => switch (plan) {
      PlanDePelea.derribo => 'Tu plan, llevarle al suelo. Entradas: ${d.intentos}. Al suelo: ${d.derribos}.',
      PlanDePelea.ritmo => 'Tu plan, hacerle correr. Su aguante: ${aireSuyo.round().clamp(0, 100)}%.',
      PlanDePelea.barbilla => 'Tu plan, ir a por su barbilla. Golpes a la cabeza: ${d.cabeza}. Caídas: ${d.caidas}.',
      PlanDePelea.sumision => 'Tu plan, buscar la sumisión. Al suelo: ${d.derribos}. Llaves: ${d.llaves}.',
      PlanDePelea.engano => 'Tu plan, engañarle. Golpes limpios: tú ${d.limpios}, él ${d.limpiosSuyos}.',
    };

/// El parte del asalto: el plan, si lo hay, y la orden que más se ha dado si
/// pide algo distinto que el plan. [ordenes], minutos con cada orden.
List<String> parteDeOrdenes(
    {required Map<Tactic, int> ordenes, required PlanDePelea? plan, required CuentasDeLaOrden d, required double aireSuyo}) {
  Tactic mandada = Tactic.balanced;
  int veces = 0;
  for (final MapEntry<Tactic, int> x in ordenes.entries) {
    if (x.key != Tactic.balanced && x.value > veces) {
      mandada = x.key;
      veces = x.value;
    }
  }
  final String? pedida = loQuePediste(mandada, d);
  return [
    if (plan != null) loDelPlan(plan, d, aireSuyo),
    if (pedida != null && (plan == null || mandada != tacticaDelPlan(plan))) pedida,
  ];
}
