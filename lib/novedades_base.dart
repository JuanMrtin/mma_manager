// Novedades de la base de peleadores que tienen que llegar también a las
// partidas ya empezadas. El mundo de una partida se guarda aparte y no vuelve
// a leer la base: sin esto, un peleador añadido después (o uno que cambia de
// promotora) solo existiría en las carreras nuevas.
//
// Cada novedad se aplica una sola vez por partida (`Manager.novedadesAplicadas`).
// Los nombres son los de la base (retocados); con un paquete de nombres puesto,
// el mundo los recuerda en `nombreOriginal`.

class NovedadDeLaBase {
  /// Única: se apunta en la partida al aplicarla.
  final String clave;

  /// Peleadores de la base que entran en el mundo si no están.
  final List<String> altas;

  /// Peleador → siglas de la promotora a la que se muda.
  final Map<String, String> mudanzas;

  const NovedadDeLaBase(this.clave, {this.altas = const [], this.mudanzas = const {}});
}

const List<NovedadDeLaBase> kNovedadesDeLaBase = [
  // El jugador (noviembre de 2026): "añade a Pepe Torres en WOW, todos los del
  // Climent que hay donde estén, Enrique Marín muévelo a WOW".
  NovedadDeLaBase(
    'climent-2026-11',
    altas: [
      'Pepe Torrejón',
      'Ahmed El Idrissy',
      'Raul Guzmano',
      'Giorgi Kachadze',
      'Javier Albentosa Garces',
      'Jose Javier Perez Negoiu',
      'Juan Luis Molina Corts',
      'Mario Molina Corts',
      'Ruben Galvao',
    ],
    mudanzas: {'Enrique Marinas': 'WOW'},
  ),
  // Los treinta españoles del jugador (diciembre de 2026): Gabriel Gómez entra
  // en la AFL; Jonathan García pelea en la AFL y David Mora en la PFL.
  NovedadDeLaBase(
    'espanoles-2026-12',
    altas: ['Gabriel Gomar'],
    mudanzas: {'Jonathan Garcés': 'AFL', 'David Moraes': 'PFC'},
  ),
];
