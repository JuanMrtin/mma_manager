// "La Casa de la UFA": el reality de la UFA, inventado para el juego. Cada
// enero hay casting para promesas que aún no han llegado a las grandes. Se
// entra ganando una pelea, se vive en una casa con otros quince, y las
// eliminatorias se pelean a dos asaltos, como exhibiciones que no cuentan en el
// récord. La final se pelea en directo en la UFA: esa sí es oficial, y quien la
// gana firma por la UFA.
//
// Sin interfaz (test/reality_test.dart). El `Manager` lo engancha en la sección
// del mismo nombre.

/// El nombre del programa.
const String kNombreReality = 'La Casa de la UFA';

/// Las fases, por su nombre: la de entrada se pelea antes de entrar en la casa.
const List<String> kFasesReality = ['Pelea de entrada', 'Cuartos', 'Semifinal', 'Final'];

/// De dónde son los aspirantes del casting, para sus nombres.
const List<String> kRegionesParaNombres = ['EE.UU.', 'Brasil', 'España', 'Rusia', 'Reino Unido', 'Latam/EE.UU.'];

/// Mes del casting.
const int kMesCasting = 1;

/// Asaltos de las eliminatorias de la casa; la final, a tres.
const int kAsaltosEnLaCasa = 2;

/// Seguidores que da cada fase vivida en la tele.
const List<int> kFamaPorFase = [3000, 12000, 20000, 40000];

/// Probabilidad (0-100) de que la UFA te fiche igualmente si caes en la fase:
/// a los finalistas casi siempre; a un semifinalista, alguna vez.
const List<int> kFichaAunqueCaigas = [0, 0, 20, 55];

class Reality {
  /// 0 entrada, 1 cuartos, 2 semifinal, 3 final.
  int fase;

  /// Los entrenadores de los dos equipos de la casa, peleadores de la UFA.
  final String entrenador;
  final String entrenadorRival;

  Reality({this.fase = 0, required this.entrenador, required this.entrenadorRival});

  String get nombreFase => kFasesReality[fase.clamp(0, 3)];

  /// Ya está dentro de la casa (ganó la de entrada y no ha llegado a la final).
  bool get enLaCasa => fase >= 1 && fase <= 2;

  bool get esLaFinal => fase == 3;

  Map<String, dynamic> toJson() => {'fase': fase, 'entrenador': entrenador, 'rival': entrenadorRival};

  static Reality? fromJson(Object? raw) {
    if (raw is! Map) return null;
    return Reality(
      fase: (raw['fase'] as num?)?.toInt() ?? 0,
      entrenador: raw['entrenador'] as String? ?? '',
      entrenadorRival: raw['rival'] as String? ?? '',
    );
  }
}

/// Si a un peleador así le llaman al casting: profesional con algo de récord,
/// joven, fuera de las grandes y sin haberlo ganado ya.
bool puedeIrAlCasting({
  required int edad,
  required int peleasPro,
  required int prestigioDeSuLiga,
  required bool enLaUfa,
  required bool yaLoGano,
}) =>
    !yaLoGano && !enLaUfa && edad >= 21 && edad <= 32 && peleasPro >= 3 && prestigioDeSuLiga < 48;
