// Los entrenadores de los demás: cada peleador del mundo tiene su esquina,
// con nombre y gimnasio. Los de élite (pocos, y repetidos: llevan a muchos)
// están en las ligas grandes; los demás, en las regionales. Siempre el mismo
// para el mismo peleador.
//
// En el modo entrenador, cada pelea de tu pupilo es también un duelo contra
// el entrenador de enfrente, y se lleva la cuenta.
//
// Nombres inventados (test/tanda11_test.dart).

class EntrenadorRival {
  final String nombre;
  final String gimnasio;
  final bool elite;

  const EntrenadorRival(this.nombre, this.gimnasio, {this.elite = false});
}

const List<EntrenadorRival> kEntrenadoresDeElite = [
  EntrenadorRival('Víctor Salas', 'Salas Fight Team', elite: true),
  EntrenadorRival('Duke Morrow', 'Morrow MMA', elite: true),
  EntrenadorRival('Anatoli Vorontsov', 'Escuela Vorontsov', elite: true),
  EntrenadorRival('Paulo Mendes', 'Mendes Jiu-Jitsu', elite: true),
  EntrenadorRival('Ray Calloway', 'Calloway Combat Club', elite: true),
  EntrenadorRival('Kenji Arata', 'Arata Dojo', elite: true),
  EntrenadorRival('Hugo Lemaire', 'Lemaire Boxe & MMA', elite: true),
  EntrenadorRival('Murad Aliev', 'Aliev Wrestling', elite: true),
  EntrenadorRival('Tom Brenner', 'Brenner Performance', elite: true),
  EntrenadorRival('Ramiro Ortega', 'Ortega Team', elite: true),
];

const List<String> _nombres = [
  'Álex', 'Bruno', 'César', 'Dani', 'Emilio', 'Félix', 'Gonzalo', 'Héctor', 'Iker', 'Jorge', 'Kevin',
  'Leo', 'Mario', 'Nico', 'Óscar', 'Pablo', 'Quique', 'Raúl', 'Samu', 'Tino', 'Ulises', 'Vicente',
];
const List<String> _apellidos = [
  'Arenas', 'Bravo', 'Cano', 'Duarte', 'Escobar', 'Fuentes', 'Galán', 'Hidalgo', 'Ibarra', 'Jurado',
  'Lozano', 'Marín', 'Navas', 'Olmedo', 'Pastor', 'Quintana', 'Robles', 'Segura', 'Tovar', 'Vallejo',
];
const List<String> _gimnasios = [
  'Fight Club', 'Team', 'Academia', 'Gym', 'Combat', 'Garage', 'Box', 'Dojo',
];

int _hash(String s) => s.codeUnits.fold(11, (a, c) => (a * 31 + c) & 0x7fffffff);

/// El entrenador de un peleador: de élite si pelea en una liga grande
/// ([prestigio] 80 o más), regional si no. Siempre el mismo.
EntrenadorRival entrenadorDe(String peleador, {required int prestigio}) {
  final int h = _hash(peleador);
  if (prestigio >= 80) return kEntrenadoresDeElite[h % kEntrenadoresDeElite.length];
  final String nombre = _nombres[h % _nombres.length];
  final String apellido = _apellidos[(h ~/ 7) % _apellidos.length];
  final String tipo = _gimnasios[(h ~/ 13) % _gimnasios.length];
  final String gimnasio = switch (tipo) {
    'Academia' => 'Academia $apellido',
    'Garage' || 'Box' || 'Dojo' => '$tipo $apellido',
    _ => '$apellido $tipo',
  };
  return EntrenadorRival('$nombre $apellido', gimnasio);
}

/// La cuenta de duelos contra un entrenador: [victorias, derrotas].
String textoDelDuelo(List<int> d) => '${d[0]}-${d[1]}';
