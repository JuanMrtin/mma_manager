// Lesiones durante la pelea. Hasta ahora las lesiones venían de entrenar y de
// los eventos; en la jaula solo había cortes y daño. En MMA real una mano se
// rompe contra una frente en el primer asalto, una rodilla cede en un derribo,
// una costilla se fisura con una patada al cuerpo. Se sigue peleando, peor, y
// la factura llega después: semanas o meses de baja, ganes o pierdas.
//
// Aquí están los datos y las reglas (test/lesion_pelea_test.dart). El motor
// tira el dado cada minuto (`FightEngine`) y el `Manager` aplica la baja.
import 'dart:math';

import 'fighter.dart' show InjuryLocation;

enum ZonaLesionPelea { mano, pie, rodilla, costillas, hombro }

/// Lo que se ha hecho un peleador en la pelea.
class LesionDePelea {
  final ZonaLesionPelea zona;
  final int asalto;

  /// La lesión ha parado la pelea (una rodilla que no aguanta el peso).
  final bool paraLaPelea;

  const LesionDePelea(this.zona, this.asalto, {this.paraLaPelea = false});

  Map<String, dynamic> toJson() => {'zona': zona.index, 'asalto': asalto, 'para': paraLaPelea};

  static LesionDePelea? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final int z = (raw['zona'] as num?)?.toInt() ?? 0;
    return LesionDePelea(ZonaLesionPelea.values[z.clamp(0, ZonaLesionPelea.values.length - 1)],
        (raw['asalto'] as num?)?.toInt() ?? 1,
        paraLaPelea: raw['para'] == true);
  }
}

/// Cómo se cuenta: "se rompe la mano".
String queSeHace(ZonaLesionPelea z) => switch (z) {
      ZonaLesionPelea.mano => 'se rompe la mano',
      ZonaLesionPelea.pie => 'se lesiona el pie',
      ZonaLesionPelea.rodilla => 'se lesiona la rodilla',
      ZonaLesionPelea.costillas => 'se fisura una costilla',
      ZonaLesionPelea.hombro => 'se lesiona el hombro',
    };

/// El nombre de la lesión, para la ficha y las noticias.
String nombreDeLaLesion(ZonaLesionPelea z) => switch (z) {
      ZonaLesionPelea.mano => 'mano rota',
      ZonaLesionPelea.pie => 'pie lesionado',
      ZonaLesionPelea.rodilla => 'rodilla lesionada',
      ZonaLesionPelea.costillas => 'costilla fisurada',
      ZonaLesionPelea.hombro => 'hombro lesionado',
    };

/// Lo que le queda de golpeo con la lesión, en tanto por uno.
double golpeoConLesion(ZonaLesionPelea z) => switch (z) {
      ZonaLesionPelea.mano => 0.82,
      ZonaLesionPelea.pie => 0.90,
      ZonaLesionPelea.hombro => 0.92,
      _ => 1.0,
    };

/// Lo que le queda de iniciativa (llevar el ritmo, ir hacia delante).
double ritmoConLesion(ZonaLesionPelea z) => switch (z) {
      ZonaLesionPelea.rodilla => 0.90,
      ZonaLesionPelea.pie => 0.94,
      ZonaLesionPelea.costillas => 0.95,
      ZonaLesionPelea.hombro => 0.94,
      ZonaLesionPelea.mano => 0.97,
    };

/// Lo que cuesta de aire cada minuto: con una costilla fisurada no se respira.
double aireConLesion(ZonaLesionPelea z) => switch (z) {
      ZonaLesionPelea.costillas => 2.5,
      ZonaLesionPelea.rodilla => 1.5,
      _ => 0.5,
    };

/// Probabilidad por minuto de lesionarse, según la resistencia a lesiones
/// (`injuryProneness`, 45-85: más es mejor). Con 70, cerca del 5% de los
/// peleadores se lesiona en una pelea de tres asaltos que llega al final.
double probPorMinuto(int resistencia) => 0.0034 * (1 + (70 - resistencia) / 40).clamp(0.5, 1.8);

/// Qué se lesiona según lo que estaba pasando: de pie se rompen manos y pies;
/// en el clinch y en el suelo, rodillas, costillas y hombros.
ZonaLesionPelea zonaSegunElMomento(Random rng, {required bool dePie, required bool enElSuelo}) {
  final double d = rng.nextDouble();
  if (dePie) {
    if (d < 0.55) return ZonaLesionPelea.mano;
    if (d < 0.80) return ZonaLesionPelea.pie;
    if (d < 0.92) return ZonaLesionPelea.costillas;
    return ZonaLesionPelea.rodilla;
  }
  if (enElSuelo) {
    if (d < 0.40) return ZonaLesionPelea.hombro;
    if (d < 0.75) return ZonaLesionPelea.rodilla;
    return ZonaLesionPelea.costillas;
  }
  if (d < 0.45) return ZonaLesionPelea.rodilla;
  if (d < 0.75) return ZonaLesionPelea.costillas;
  return ZonaLesionPelea.mano;
}

/// Si la lesión para la pelea en el acto: una rodilla a veces no aguanta.
bool paraLaPelea(ZonaLesionPelea z, Random rng) => z == ZonaLesionPelea.rodilla && rng.nextInt(100) < 25;

/// La baja que deja, en avances (de dos días): (mínimo, máximo).
(int, int) bajaDeLaLesion(ZonaLesionPelea z) => switch (z) {
      ZonaLesionPelea.mano => (30, 50),
      ZonaLesionPelea.pie => (15, 30),
      ZonaLesionPelea.rodilla => (40, 90),
      ZonaLesionPelea.costillas => (12, 20),
      ZonaLesionPelea.hombro => (25, 45),
    };

/// La zona de las lesiones crónicas que puede dejar.
InjuryLocation zonaCronica(ZonaLesionPelea z) => switch (z) {
      ZonaLesionPelea.mano => InjuryLocation.mano,
      ZonaLesionPelea.pie => InjuryLocation.tobillo,
      ZonaLesionPelea.rodilla => InjuryLocation.rodilla,
      ZonaLesionPelea.costillas => InjuryLocation.costillas,
      ZonaLesionPelea.hombro => InjuryLocation.hombro,
    };
