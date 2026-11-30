// Los torneos de grappling y jiu-jitsu: campeonatos sin golpes, de un día, en
// cuadro de eliminatorias. No cuentan en el récord de MMA, pero foguean en el
// suelo, dan medallas, algo de dinero y fama en otro circuito. Hay tres
// niveles, del open de la ciudad a la copa mundial, que es por invitación.
//
// En modo entrenador también va tu establo: es la forma de foguear a la gente
// sin arriesgar su récord. Sin interfaz (test/grappling_test.dart).
import 'dart:math';

import 'fighter.dart';

enum NivelDeTorneo { open, nacional, mundial }

class TorneoDeGrappling {
  final NivelDeTorneo nivel;
  final String nombre;

  /// El nivel medio del cuadro: los rivales salen alrededor y suben ronda a
  /// ronda.
  final int campo;
  final int inscripcion;
  final int premioOro, premioPlata, premioBronce;

  const TorneoDeGrappling(this.nivel, this.nombre, this.campo, this.inscripcion, this.premioOro, this.premioPlata,
      this.premioBronce);

  bool get porInvitacion => nivel == NivelDeTorneo.mundial;
}

const List<TorneoDeGrappling> kTorneosDeGrappling = [
  TorneoDeGrappling(NivelDeTorneo.open, 'Open de Jiu-Jitsu', 58, 60, 600, 200, 0),
  TorneoDeGrappling(NivelDeTorneo.nacional, 'Campeonato Nacional de Grappling', 67, 150, 2500, 800, 300),
  TorneoDeGrappling(NivelDeTorneo.mundial, 'Copa Mundial de Grappling', 78, 0, 15000, 5000, 2000),
];

/// Lo que vale [f] sin golpes: sumisiones, lucha y algo de defensa.
int nivelDeGrappler(Fighter f) =>
    (f.submissions * 0.45 + f.grappling * 0.40 + f.takedownDefense * 0.15).round();

/// El torneo que le toca a [f]: el mundial solo invita a los mejores.
TorneoDeGrappling torneoPara(Fighter f) {
  final int n = nivelDeGrappler(f);
  if (n >= 76) return kTorneosDeGrappling[2];
  if (n >= 64) return kTorneosDeGrappling[1];
  return kTorneosDeGrappling[0];
}

const List<String> kRondasDelCuadro = ['Octavos', 'Cuartos', 'Semifinal', 'Final'];

const List<String> kLlavesDeGrappling = [
  'estrangulación por la espalda',
  'triángulo',
  'llave de brazo',
  'guillotina',
  'kimura',
  'llave de talón',
  'estrangulación de brazo',
];

enum Medalla { ninguna, bronce, plata, oro }

String nombreDeMedalla(Medalla m) => switch (m) {
      Medalla.oro => 'Oro',
      Medalla.plata => 'Plata',
      Medalla.bronce => 'Bronce',
      Medalla.ninguna => 'Sin medalla',
    };

class CombateDeGrappling {
  final String ronda;
  final String rival;
  final bool gano;

  /// Por sumisión (con qué llave) o, si es vacía, por puntos.
  final String llave;

  const CombateDeGrappling(this.ronda, this.rival, this.gano, this.llave);

  bool get porSumision => llave.isNotEmpty;
}

class ResultadoDeGrappling {
  final TorneoDeGrappling torneo;
  final List<CombateDeGrappling> combates;
  final Medalla medalla;
  final bool lesion;

  const ResultadoDeGrappling(this.torneo, this.combates, this.medalla, this.lesion);

  int get victorias => combates.where((c) => c.gano).length;
  int get sumisiones => combates.where((c) => c.gano && c.porSumision).length;

  int get premio => switch (medalla) {
        Medalla.oro => torneo.premioOro,
        Medalla.plata => torneo.premioPlata,
        Medalla.bronce => torneo.premioBronce,
        Medalla.ninguna => 0,
      };
}

/// Disputa el torneo [t] con [f]: un cuadro de cuatro rondas. [fatiga] (0 a
/// 100) le quita algo; [nombres] da los nombres de los rivales.
ResultadoDeGrappling disputarTorneo(TorneoDeGrappling t, Fighter f, Random rng,
    {double fatiga = 0, required String Function() nombres}) {
  final double yo = nivelDeGrappler(f) * (1 - fatiga / 300);
  final List<CombateDeGrappling> combates = [];
  Medalla medalla = Medalla.oro;
  for (int r = 0; r < kRondasDelCuadro.length; r++) {
    final double rival = t.campo + r * 2.5 + rng.nextInt(11) - 5;
    final double p = 1 / (1 + exp(-(yo - rival) / 5));
    final bool gano = rng.nextDouble() < p;
    final String nombre = nombres();
    // Por sumisión más a menudo cuanto más se sabe de llaves.
    final bool porSumision = rng.nextDouble() < (gano ? 0.30 + (f.submissions - 60) / 100 : 0.40);
    final String llave = porSumision ? kLlavesDeGrappling[rng.nextInt(kLlavesDeGrappling.length)] : '';
    combates.add(CombateDeGrappling(kRondasDelCuadro[r], nombre, gano, llave));
    if (!gano) {
      // En jiu-jitsu los dos que caen en semifinales se llevan el bronce.
      medalla = r == 3 ? Medalla.plata : (r == 2 ? Medalla.bronce : Medalla.ninguna);
      break;
    }
  }
  return ResultadoDeGrappling(t, combates, medalla, rng.nextInt(100) < 4);
}

/// Cómo fue cada combate, en una línea.
String lineaDeCombate(CombateDeGrappling c) {
  if (c.gano) {
    return c.porSumision ? '${c.ronda}: ganas a ${c.rival} por ${c.llave}.' : '${c.ronda}: ganas a ${c.rival} por puntos.';
  }
  return c.porSumision ? '${c.ronda}: caes con ${c.rival} por ${c.llave}.' : '${c.ronda}: caes con ${c.rival} por puntos.';
}
