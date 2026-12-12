// Los torneos de las promotoras que los hacen de verdad:
//
//  · La PFC (Pro Fighters Championship) monta cada año su temporada por
//    eliminatorias, con un millón para el campeón, como la liga que la inspira.
//  · Rizen FF monta su Grand Prix: ocho en el cuadro y la final a fin de año.
//
// Ocho peleadores de un peso, cuartos, semifinales y final. Las peleas del
// jugador cuentan en el récord, pero no en el ranking: el torneo va aparte. Si
// rechaza o se cae de una pelea del cuadro, queda fuera. Las demás llaves se
// resuelven por nivel. El campeón vigente no
// entra: defiende su cinturón aparte.
//
// Sin interfaz (test/grand_prix_test.dart).
import 'dart:math';

/// Cómo es el torneo de cada promotora.
class FormatoGP {
  final String nombre;
  final int premio;

  /// Mes en que se anuncia y se invita a los peleadores.
  final int mes;

  const FormatoGP(this.nombre, this.premio, this.mes);
}

const Map<String, FormatoGP> kGrandPrix = {
  'PFC': FormatoGP('la temporada de la PFC', 1000000, 3),
  'RIZ': FormatoGP('el Grand Prix de Rizen', 400000, 6),
};

/// Las rondas, por su nombre.
const List<String> kRondasGP = ['Cuartos', 'Semifinal', 'Final'];

class GrandPrix {
  final String liga;
  final String peso;
  final int ano;

  /// Los ocho del cuadro, en orden de llave: 0-1, 2-3, 4-5 y 6-7 en cuartos.
  /// Quien cae se queda en su sitio; [vivos] dice quién sigue.
  final List<String> cuadro;
  final Set<String> vivos;

  /// 0 cuartos, 1 semifinal, 2 final, 3 terminado.
  int ronda;

  String campeon;

  /// Tu pelea de esta ronda está firmada: si se cae sin pelearse, quedas fuera.
  bool firmada;

  GrandPrix({
    required this.liga,
    required this.peso,
    required this.ano,
    required this.cuadro,
    Set<String>? vivos,
    this.ronda = 0,
    this.campeon = '',
    this.firmada = false,
  }) : vivos = vivos ?? cuadro.toSet();

  bool get terminado => ronda >= 3;

  /// El nombre de la ronda que se está peleando.
  String get nombreRonda => terminado ? 'Terminado' : kRondasGP[ronda];

  /// Los cruces de la ronda actual, en orden de llave.
  List<(String, String)> get cruces {
    final List<String> siguen = [for (final n in cuadro) if (vivos.contains(n)) n];
    return [for (int i = 0; i + 1 < siguen.length; i += 2) (siguen[i], siguen[i + 1])];
  }

  /// El rival de [nombre] en esta ronda, si sigue vivo.
  String? rivalDe(String nombre) {
    for (final (a, b) in cruces) {
      if (a == nombre) return b;
      if (b == nombre) return a;
    }
    return null;
  }

  /// Apunta que [perdedor] queda fuera.
  void elimina(String perdedor) => vivos.remove(perdedor);

  /// Pasa de ronda si ya no queda ningún cruce pendiente de esta. Con uno solo
  /// en pie, ese es el campeón.
  void cerrarRonda() {
    if (vivos.length <= 1) {
      ronda = 3;
      campeon = vivos.isEmpty ? '' : vivos.first;
      return;
    }
    ronda++;
  }

  Map<String, dynamic> toJson() => {
        'liga': liga,
        'peso': peso,
        'ano': ano,
        'cuadro': cuadro,
        'vivos': vivos.toList(),
        'ronda': ronda,
        'campeon': campeon,
        'firmada': firmada,
      };

  static GrandPrix? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final List<String> cuadro = [for (final n in (raw['cuadro'] as List? ?? const [])) '$n'];
    if (cuadro.length != 8) return null;
    return GrandPrix(
      liga: raw['liga'] as String? ?? '',
      peso: raw['peso'] as String? ?? '',
      ano: (raw['ano'] as num?)?.toInt() ?? 0,
      cuadro: cuadro,
      vivos: {for (final n in (raw['vivos'] as List? ?? cuadro)) '$n'},
      ronda: (raw['ronda'] as num?)?.toInt() ?? 0,
      campeon: raw['campeon'] as String? ?? '',
      firmada: raw['firmada'] == true,
    );
  }
}

/// Coloca a ocho por su puesto (de mejor a peor) en un cuadro de tenis: el
/// primero contra el octavo, y los dos mejores solo se cruzan en la final.
List<String> sembrar(List<String> porPuesto) {
  assert(porPuesto.length == 8);
  const orden = [0, 7, 3, 4, 1, 6, 2, 5];
  return [for (final i in orden) porPuesto[i]];
}

/// Quién gana una llave entre dos del mundo, por su nivel: el mejor gana más a
/// menudo, no siempre.
bool ganaElPrimero(double nivelA, double nivelB, Random rng) =>
    rng.nextDouble() < (0.5 + (nivelA - nivelB) * 0.03).clamp(0.15, 0.85);
