/// Una pelea online, sin interfaz. Se calcula entera a partir de la semilla,
/// las dos fichas y lo que cada uno haya elegido en cada asalto: con los
/// mismos datos sale siempre la misma pelea, así que el servidor no guarda el
/// combate a medias, lo vuelve a calcular. Usa el motor de la carrera tal cual.
library;

import 'dart:math';

import '../esquina.dart';
import '../fight_engine.dart';
import '../fighter.dart';
import '../firma.dart';
import 'reglas_online.dart';

/// La calidad de la esquina, la misma para los dos.
const double kEsquinaOnline = 0.6;

/// La moral con la que se pelea un asalto en equilibrado. Con 100 era la mejor
/// táctica contra todas (51-56 % entre iguales); con 97 se queda en 50-52 % y
/// elegir importa. Solo vale en el online.
const int kMoralEnEquilibrado = 97;

class FichaOnline {
  const FichaOnline(this.nombre, this.estilo, this.atributos);

  final String nombre;
  final EstiloOnline estilo;

  /// Ya con las mejoras, sin el estilo ([atributosEfectivos]).
  final List<int> atributos;
}

/// Lo que se elige para un asalto.
typedef Eleccion = ({Tactic tactica, ConsejoDeEsquina consejo});

/// Lo que ha elegido un lado, asalto a asalto. Un hueco (o faltar el asalto)
/// es seguir con lo anterior. [maquinaDesde]: el primer asalto que decide la
/// máquina (1 si no está, o el asalto en el que se fue).
class LadoOnline {
  const LadoOnline([this.elecciones = const [], this.maquinaDesde]);

  final List<Eleccion?> elecciones;
  final int? maquinaDesde;
}

/// Las barras de un lado.
typedef Barras = ({double cabeza, double cuerpo, double piernas, double aire});

/// Lo que ha pasado en un minuto del motor, para pintarlo. Las listas van por
/// lado (0 es A). Los contadores son solo los de ese minuto.
typedef Fotograma = ({
  int asalto,
  int minuto,
  List<Barras> antes,
  List<Barras> despues,
  List<int> golpes,
  List<int> fallados,
  /// Golpes que entran por zona de quien los da: cabeza, cuerpo y piernas.
  List<List<int>> zonas,
  List<int> intentosDeDerribo,
  List<int> derribos,
  List<int> sumisiones,
  List<int> caidas,
  FightState posicion,
  bool mandaA,
});

class ResultadoOnline {
  ResultadoOnline(this.fotogramas, this.terminada, this.ganador, this.metodo, this.asalto,
      {this.segundoFinal = 0, this.arma});

  final List<Fotograma> fotogramas;
  final bool terminada;

  /// 'a', 'b' o 'empate'; null si no ha terminado.
  final String? ganador;
  final String metodo;
  final int asalto;

  /// El segundo del asalto (1-300) en que se acabó antes de tiempo; 0 si no.
  final int segundoFinal;

  /// Con qué se acabó, si fue por un golpe o una llave.
  final ArmaDeFinal? arma;
}

Barras _barras(Fighter f) => (
      cabeza: f.currentHeadHealth,
      cuerpo: f.currentBodyHealth,
      piernas: f.currentLegHealth,
      aire: f.currentStamina,
    );

/// Los contadores del motor, para restar los de antes de cada minuto.
List<List<int>> _cuentas(FightEngine m) => [
      [m.sigStrikesA, m.sigStrikesB],
      [m.sigLanzadosA - m.sigStrikesA, m.sigLanzadosB - m.sigStrikesB],
      [...m.zonasA],
      [...m.zonasB],
      [m.derribosIntentadosA, m.derribosIntentadosB],
      [m.takedownsA, m.takedownsB],
      [m.subAttemptsA, m.subAttemptsB],
      [m.knockdownsA, m.knockdownsB],
    ];

Fighter _peleador(FichaOnline f) {
  final List<int> v = [
    for (int i = 0; i < f.atributos.length; i++) (f.atributos[i] + f.estilo.ajustes[i]).clamp(1, 99),
  ];
  return Fighter(
    name: f.nombre,
    age: 28,
    weightClass: 'Welterweight',
    striking: v[0],
    grappling: v[1],
    submissions: v[2],
    takedownDefense: v[3],
    power: v[4],
    cardio: v[5],
    chin: v[6],
    fightIq: v[7],
    discipline: 70,
    injuryProneness: 65,
    charisma: 50,
  )
    // El estilo decide con qué se busca el final; el instinto es igual para todos.
    ..fightingStyle = FightingStyle.values[
        f.estilo == EstiloOnline.completo ? 0 : f.estilo.index]
    ..finisherGene = 40;
}

/// Pelea hasta el final del asalto [hastaAsalto].
ResultadoOnline pelearOnline(
  FichaOnline a,
  FichaOnline b, {
  required int semilla,
  LadoOnline ladoA = const LadoOnline(),
  LadoOnline ladoB = const LadoOnline(),
  int hastaAsalto = 3,
}) {
  final FightEngine motor = FightEngine(rng: Random(semilla));
  final Fighter fa = _peleador(a), fb = _peleador(b);
  final List<Fotograma> fotogramas = [];
  final List<Eleccion> vigente = List.filled(
      2, (tactica: Tactic.balanced, consejo: ConsejoDeEsquina.ajuste));
  int asaltoElegido = 0;

  Eleccion elegir(LadoOnline lado, int i, Fighter yo, Fighter rival) {
    final int asalto = motor.currentRound;
    if (lado.maquinaDesde case final int desde when asalto >= desde) {
      return (
        tactica: motor.decidirTactica(yo, rival, esLadoA: i == 0),
        consejo: yo.currentStamina < 50 ? ConsejoDeEsquina.respira : ConsejoDeEsquina.ajuste,
      );
    }
    final Eleccion? suya = asalto <= lado.elecciones.length ? lado.elecciones[asalto - 1] : null;
    return suya ?? vigente[i];
  }

  while (!motor.isFinished && motor.currentRound <= hastaAsalto) {
    if (motor.currentRound != asaltoElegido) {
      asaltoElegido = motor.currentRound;
      vigente[0] = elegir(ladoA, 0, fa, fb);
      vigente[1] = elegir(ladoB, 1, fb, fa);
      motor.aplicarConsejo(fa, vigente[0].consejo, kEsquinaOnline, ladoA: true);
      motor.aplicarConsejo(fb, vigente[1].consejo, kEsquinaOnline, ladoA: false);
    }
    final int asalto = motor.currentRound, minuto = motor.currentMinute;
    final List<Barras> antes = [_barras(fa), _barras(fb)];
    final List<List<int>> previas = _cuentas(motor);
    fa.morale = vigente[0].tactica == Tactic.balanced ? kMoralEnEquilibrado : 100;
    fb.morale = vigente[1].tactica == Tactic.balanced ? kMoralEnEquilibrado : 100;
    motor.playNextMinute(fa, vigente[0].tactica, fb, vigente[1].tactica);
    final List<List<int>> ahora = _cuentas(motor);
    // La precisión de la noche puede mover los fallados hacia atrás: nunca bajo cero.
    List<int> resta(int k) => [
          for (int i = 0; i < ahora[k].length; i++) max(0, ahora[k][i] - previas[k][i]),
        ];
    fotogramas.add((
      asalto: asalto,
      minuto: minuto,
      antes: antes,
      despues: [_barras(fa), _barras(fb)],
      golpes: resta(0),
      fallados: resta(1),
      zonas: [resta(2), resta(3)],
      intentosDeDerribo: resta(4),
      derribos: resta(5),
      sumisiones: resta(6),
      caidas: resta(7),
      posicion: motor.currentState,
      mandaA: motor.aHasInitiative,
    ));
  }

  return ResultadoOnline(
    fotogramas,
    motor.isFinished,
    !motor.isFinished
        ? null
        : motor.isDraw
            ? 'empate'
            : motor.wonBy(fa)
                ? 'a'
                : 'b',
    motor.winMethod,
    motor.asaltoFinal,
    segundoFinal: motor.segundoFinal,
    arma: motor.armaDelFinal,
  );
}
