// El aspecto que el jugador elige para su peleador al crear la carrera (piel,
// pelo, peinado, barba y tatuajes). El jugador (diciembre de 2026): "que al
// crear el personaje deje personalizar el tuyo, aunque sea mínimo, pelo, piel y
// poco más". A los demás el aspecto les sale de su nombre
// (`_Aspecto.de` en widgets/resumen_animado.dart); al tuyo, de esto.
//
// Sin UI: lo pinta la creación de carrera (main.dart) y lo usa el resumen
// animado de la pelea.
import 'dart:ui' show Color;

class AspectoElegido {
  /// Índices en [kColoresDePiel], [kColoresDePelo], [kNombresDePeinado],
  /// [kNombresDeBarba] y [kNombresDeTatuajes].
  final int piel, pelo, peinado, barba, tatuajes;

  /// Tu pantalón: color (0, el de tu esquina; los demás, [kColoresDeRopa] de
  /// imagen.dart más uno), el segundo color igual y el corte
  /// ([kCortesDePantalon]).
  final int pantalon, franja, corte;

  const AspectoElegido(
      {this.piel = 1, this.pelo = 1, this.peinado = 1, this.barba = 1, this.tatuajes = 0, this.pantalon = 0, this.franja = 0, this.corte = 0});

  AspectoElegido con({int? piel, int? pelo, int? peinado, int? barba, int? tatuajes, int? pantalon, int? franja, int? corte}) => AspectoElegido(
        piel: piel ?? this.piel,
        pelo: pelo ?? this.pelo,
        peinado: peinado ?? this.peinado,
        barba: barba ?? this.barba,
        tatuajes: tatuajes ?? this.tatuajes,
        pantalon: pantalon ?? this.pantalon,
        franja: franja ?? this.franja,
        corte: corte ?? this.corte,
      );

  Map<String, int> toJson() => {
        'piel': piel,
        'pelo': pelo,
        'peinado': peinado,
        'barba': barba,
        'tatuajes': tatuajes,
        'pantalon': pantalon,
        'franja': franja,
        'corte': corte,
      };

  static AspectoElegido? fromJson(Object? j) {
    if (j is! Map) return null;
    int v(String k, int n) => ((j[k] as num?)?.toInt() ?? 0).clamp(0, n - 1);
    return AspectoElegido(
      piel: v('piel', kColoresDePiel.length),
      pelo: v('pelo', kColoresDePelo.length),
      peinado: v('peinado', kNombresDePeinado.length),
      barba: v('barba', kNombresDeBarba.length),
      tatuajes: v('tatuajes', kNombresDeTatuajes.length),
      // El de tu esquina y los de la ropa: uno más que colores.
      pantalon: v('pantalon', kColoresDeRopa.length + 1),
      franja: v('franja', kColoresDeRopa.length + 1),
      corte: v('corte', kCortesDePantalon.length),
    );
  }

  /// Uno al azar que quede bien (el pelo, acorde con la piel).
  static AspectoElegido alAzar(int semilla) {
    int h = semilla & 0x3fffffff;
    int sig(int n) {
      h = (h * 1103515245 + 12345) & 0x3fffffff;
      return (h >> 8) % n;
    }

    final int piel = sig(kColoresDePiel.length);
    return AspectoElegido(
      piel: piel,
      pelo: piel <= 1 ? sig(6) : sig(3),
      peinado: sig(kNombresDePeinado.length),
      barba: sig(kNombresDeBarba.length),
      tatuajes: sig(kNombresDeTatuajes.length),
    );
  }

  /// El que le sale a alguien de su nombre cuando no ha elegido: el mismo que
  /// pintan los vídeos (`_Aspecto.de`).
  static AspectoElegido delNombre(String nombre) {
    int h = 7;
    for (final int c in nombre.trim().toLowerCase().codeUnits) {
      h = (h * 31 + c) & 0x3fffffff;
    }
    final int piel = h % kColoresDePiel.length;
    final int tatuajes = (h ~/ 977) % 6;
    return AspectoElegido(
      piel: piel,
      pelo: piel <= 1 ? (h ~/ 53) % (kColoresDePelo.length - 1) : ((h ~/ 53) % 9 == 0 ? 6 : (h ~/ 53) % 3),
      peinado: (h ~/ 7) % kNombresDePeinado.length,
      barba: (h ~/ 211) % kNombresDeBarba.length,
      tatuajes: tatuajes < kNombresDeTatuajes.length ? tatuajes : 0,
    );
  }

  /// El aspecto elegido de cada peleador, por su nombre. Lo rellena
  /// `Fighter.aspecto`; lo lee el resumen animado.
  static final Map<String, AspectoElegido> registro = {};
}

/// Los tonos de piel, de claro a oscuro.
const List<Color> kColoresDePiel = [
  Color(0xFFE3BEA4),
  Color(0xFFCFA084),
  Color(0xFFB48463),
  Color(0xFF936549),
  Color(0xFF6E4833),
  Color(0xFF4B3123),
];

/// Negro, castaño oscuro, castaño, castaño claro, rubio oscuro, pelirrojo,
/// canoso y platino.
const List<Color> kColoresDePelo = [
  Color(0xFF15110F),
  Color(0xFF2C1E15),
  Color(0xFF4F3321),
  Color(0xFF79522F),
  Color(0xFFA77A43),
  Color(0xFF7E3418),
  Color(0xFF8E8A84),
  Color(0xFFD9CFB8),
];

const List<String> kNombresDePelo = [
  'Negro',
  'Castaño oscuro',
  'Castaño',
  'Castaño claro',
  'Rubio',
  'Pelirrojo',
  'Canoso',
  'Platino',
];

/// En el orden de `_Peinado` (widgets/resumen_animado.dart).
const List<String> kNombresDePeinado = ['Rapado', 'Corto', 'Calvo', 'Cresta', 'Moño', 'Rizado', 'Trenzas', 'Coleta'];

/// En el orden de `_Barba`.
const List<String> kNombresDeBarba = ['Sin barba', 'De tres días', 'Perilla', 'Barba completa'];

const List<String> kNombresDeTatuajes = ['Sin tatuajes', 'Hombro', 'Antebrazo', 'Hombro y antebrazo', 'Pecho'];

/// Los colores de tu camiseta y de tu pantalón, además del de tu esquina.
const List<Color> kColoresDeRopa = [
  Color(0xFF1B1B1F),
  Color(0xFFF1EFEA),
  Color(0xFFC62828),
  Color(0xFF1E4FBF),
  Color(0xFF1E7A3C),
  Color(0xFFF2B21B),
  Color(0xFF6A2C9B),
  Color(0xFFE86A10),
  Color(0xFFE05591),
];

const List<String> kNombresDeColores = [
  'Negro', 'Blanco', 'Rojo', 'Azul', 'Verde', 'Amarillo', 'Morado', 'Naranja', 'Rosa',
];

/// Los cortes del pantalón.
const List<String> kCortesDePantalon = ['De competición', 'Dos franjas', 'Cintura ancha', 'A dos colores'];
