// "La Casa de la UFA": el reality de la UFA, inventado para el juego. Cada
// enero hay casting para promesas que aún no han llegado a las grandes. Se
// entra ganando una pelea, se vive en una casa con otros quince, y las
// eliminatorias se pelean a tres asaltos y sin empates, como exhibiciones que no
// cuentan en el récord. La final se pelea en directo en la UFA: esa sí es oficial, y quien la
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

/// Asaltos de las peleas de la casa, también la final.
const int kAsaltosEnLaCasa = 3;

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

/// Si a un peleador así le llaman al casting. La Casa no llama a cualquiera: a
/// un buen prospecto, joven, que gana casi siempre y llega en racha, fuera de
/// las grandes y sin haberlo ganado ya.
bool puedeIrAlCasting({
  required int edad,
  required int victorias,
  required int derrotas,
  required int racha,
  required int prestigioDeSuLiga,
  required bool enLaUfa,
  required bool yaLoGano,
}) =>
    !yaLoGano && !enLaUfa && edad >= 21 && edad <= 28 && victorias >= 4 && derrotas * 3 <= victorias && racha >= 2 && prestigioDeSuLiga < 48;

// --- Entrenar en La Casa ---
//
// A las estrellas de la UFA a veces les ofrecen ser el entrenador de un equipo
// del programa contra otra estrella de su peso. Sus chicos pelean durante la
// temporada y, al acabar, los dos entrenadores se miden en un estelar.
// (test/reality_entrenador_test.dart)

/// Mes en que se ofrece (no el del casting).
const int kMesDeEntrenadores = 7;

/// De cada cien años en que podrías, los que te llaman.
const int kProbDeEntrenador = 35;

/// Años que pasan antes de volver a llamarte.
const int kAnosEntreTemporadas = 3;

/// Avances hasta la pelea de entrenadores: unos cuatro meses.
const int kAvancesHastaLosEntrenadores = 60;

/// Avances entre un momento de la temporada y el siguiente.
const int kAvancesEntreMomentos = 14;

/// Combates entre los dos equipos.
const int kCombatesDeEquipo = 4;

class TemporadaDeEntrenador {
  /// El entrenador del otro equipo.
  final String rival;

  /// 0 elegir equipo, 1 cómo entrenar, 2 el que quiere irse, 3 los combates.
  int fase;

  /// El avance del próximo momento.
  int proximo;

  /// Lo que suman tus decisiones: cada punto, un 6% más por combate.
  int ventaja;

  /// Cómo se llama el equipo de casa y el chico que quiere irse.
  String chico;

  TemporadaDeEntrenador({required this.rival, this.fase = 0, this.proximo = 0, this.ventaja = 0, this.chico = ''});

  Map<String, dynamic> toJson() => {'r': rival, 'f': fase, 'p': proximo, 'v': ventaja, if (chico.isNotEmpty) 'c': chico};

  static TemporadaDeEntrenador? fromJson(Object? d) {
    if (d is! Map || d['r'] is! String) return null;
    int n(String k) => (d[k] as num?)?.toInt() ?? 0;
    return TemporadaDeEntrenador(
        rival: d['r'] as String, fase: n('f'), proximo: n('p'), ventaja: n('v'), chico: d['c'] as String? ?? '');
  }
}

/// La probabilidad de que tu chico gane su combate.
double probDeTuEquipo(int ventaja) => (0.5 + ventaja * 0.06).clamp(0.2, 0.8);
