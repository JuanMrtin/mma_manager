// Tu gimnasio propio atrae a gente: cuanto mejor es el local (nivel, lo que
// has invertido en instalaciones y el cuerpo técnico) y cuanto más nombre
// tienes tú (nivel, liga, ranking, récord), mejores peleadores quieren
// entrenar contigo. Son tus compañeros: sparring gratis, y cuanto mejores,
// más mejoras (Manager.conductCampWeekSparring multiplica por su calidad).
// Sin UI; lo usa Manager (sección "TU GIMNASIO ATRAE GENTE").
import 'dart:math';

import 'gym.dart';

/// Lo que has puesto en el local, de 0 a 70: el nivel (hasta 36), lo
/// invertido en instalaciones (hasta 20) y la calidad del cuerpo técnico
/// (hasta 14).
({int nivel, int instalaciones, int tecnicos}) puntosDelLocal(PlayerGym g) {
  final int invertido = g.facilities.fold(0, (a, f) => a + f.cost);
  return (
    nivel: ((g.level - 1) * 9).clamp(0, 36),
    instalaciones: (sqrt(invertido / 450000) * 20).round().clamp(0, 20),
    tecnicos: (g.coaches.fold(0, (a, c) => a + c.quality) * 1.2).round().clamp(0, 14),
  );
}

/// Lo que pesas tú, de 0 a 30: tu nivel (hasta 12), el prestigio de tu liga
/// (hasta 8), tu sitio en el ranking (hasta 6) y tu récord (hasta 4).
({int nivel, int liga, int ranking, int record}) puntosTuyos({
  required int media,
  required int prestigioDeLiga,
  required int rank,
  required int victorias,
  required int derrotas,
}) =>
    (
      nivel: ((media - 55) / 35 * 12).round().clamp(0, 12),
      liga: (prestigioDeLiga / 100 * 8).round().clamp(0, 8),
      ranking: rank == 0 ? 6 : (rank >= 1 && rank <= 5 ? 4 : (rank >= 6 && rank <= 15 ? 2 : 0)),
      record: ((victorias - derrotas) / 5).round().clamp(0, 4),
    );

/// De dónde viene la gente a tu gimnasio.
enum AlcanceDelGimnasio { pais, liga, mundo }

String nombreDelAlcance(AlcanceDelGimnasio a) => switch (a) {
      AlcanceDelGimnasio.pais => 'Gente de tu país',
      AlcanceDelGimnasio.liga => 'Tu país y los de tu liga',
      AlcanceDelGimnasio.mundo => 'Vienen de todo el mundo',
    };

/// Lo que da cada punto de atractivo (0-100).
class TironDelGimnasio {
  final int atractivo;

  const TironDelGimnasio(this.atractivo);

  /// Cuántos entrenan contigo: de 2 a 10, todos sparrings gratis.
  int get plazas => (2 + atractivo / 11).floor().clamp(2, 10);

  /// El nivel de los que quieren venir: de [minimo] a [maximo].
  double get maximo => min(99, 58 + atractivo * 0.41);
  double get minimo => maximo - 20;

  /// La calidad más alta de sparring que dan (1-5 estrellas).
  int get techoDeSparring => (1 + atractivo ~/ 20).clamp(1, 5);

  AlcanceDelGimnasio get alcance =>
      atractivo >= 75 ? AlcanceDelGimnasio.mundo : (atractivo >= 45 ? AlcanceDelGimnasio.liga : AlcanceDelGimnasio.pais);
}

/// Los umbrales que se enseñan: lo siguiente que se gana al subir.
const List<(int, String)> kUmbralesDelGimnasio = [
  (20, 'Sparrings de dos estrellas'),
  (40, 'Sparrings de tres estrellas'),
  (45, 'Llegan los de tu liga, sean de donde sean'),
  (60, 'Sparrings de cuatro estrellas'),
  (75, 'Vienen de todo el mundo'),
  (80, 'Sparrings de cinco estrellas'),
];
