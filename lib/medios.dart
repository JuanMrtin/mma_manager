// Los medios y las cuentas que hablan de MMA en el juego: la prensa (app
// Prensa) y las redes (app Redes). Todos inventados. El jugador (noviembre de
// 2026): "mejores noticias de prensa, como en BeStar Football", y en las redes
// salían cuentas reales (ESPN, Ariel Helwani, Joe Rogan, Tapology, Sherdog).
//
// Cada medio tiene su forma de contar: el diario lo cuenta todo, la revista
// analiza, la de opinión critica, la de datos solo da cifras, la internacional
// mira desde fuera y la local te sigue desde el primer día.

/// Un medio de comunicación con cuenta en las redes.
class Medio {
  final String id;
  final String nombre;
  final String handle;
  final int seguidores;

  /// diario | revista | web | opinion | datos | internacional | tv | local | agencia
  final String tipo;

  /// Quién firma sus piezas.
  final List<String> firmas;

  const Medio(this.id, this.nombre, this.handle, this.seguidores, this.tipo, this.firmas);
}

const List<Medio> kMedios = [
  Medio('ultimahora', 'Última Hora MMA', '@ultimahoramma', 2100000, 'agencia', ['Redacción']),
  Medio('lajaula', 'La Jaula', '@lajauladiario', 480000, 'diario', ['Marta Ruiz', 'Iván Soler', 'Paula Herrero']),
  Medio('octagono', 'Octágono', '@revistaoctagono', 260000, 'revista', ['Diego Lamas', 'Sara Benítez']),
  Medio('cuerpo', 'Cuerpo a Cuerpo', '@cuerpoacuerpo', 150000, 'web', ['Javi Torres', 'Nuria Gil']),
  Medio('golpebajo', 'Golpe Bajo', '@golpebajo_mma', 95000, 'opinion', ['Ramón Ferrer']),
  Medio('datos', 'Récord MMA', '@recordmma', 210000, 'datos', ['Equipo de datos']),
  Medio('cagereport', 'Cage Report', '@cagereport', 1300000, 'internacional', ['Mike Dalton', 'Ben Harlow']),
  Medio('arena', 'Arena TV', '@arenatv_mma', 900000, 'tv', ['Lucía Prieto']),
  Medio('local', 'Crónica Local', '@cronicalocal', 30000, 'local', ['Andrés Vidal']),
  // MMARC, el youtuber (lib/videos.dart): real y con su permiso. Firma
  // columnas de opinión y opina en los pronósticos. Sus seguidores en X, por
  // confirmar (`kMmarcSeguidoresX`).
  Medio('mmarc', 'MMARC', '@mmarctw', 24000, 'opinion', ['MMARC']),
];

Medio medioDe(String id) => kMedios.firstWhere((m) => m.id == id, orElse: () => kMedios.first);

/// Una cuenta de las redes que no es un medio: el periodista que da las
/// exclusivas, el pódcast, el analista, el presidente de la UFA.
class Cuenta {
  final String nombre;
  final String handle;
  final int seguidores;
  const Cuenta(this.nombre, this.handle, this.seguidores);
}

const Cuenta kInsider = Cuenta('Álex Herrera', '@alexherrera_mma', 920000);
const Cuenta kPodcast = Cuenta('El Vestuario Podcast', '@elvestuariopod', 650000);
const Cuenta kAnalista = Cuenta('Cris Montero', '@crismontero_analiza', 140000);
const Cuenta kPresidenteUfa = Cuenta('Dana Blanco', '@danablanco_ufa', 8200000);

/// Aficionados que comentan: pocos seguidores, mucha opinión.
const List<String> kAficionados = [
  'Raúl G.', 'Sergio_MMA', 'Laura Peña', 'Kike Fighter', 'Dani Octógono', 'Mario B.',
  'Pablo Ruiz', 'Ana Llorente', 'JaviKO', 'Toni Grappler', 'Rubén_jiujitsu', 'Bea Morales',
];

/// Me gusta de una publicación de una cuenta con [seguidores]: entre el 0,4%
/// y el 3% de quienes la siguen, más si es viral. Nada de cifras al azar que no
/// tienen que ver con quién publica.
int meGustaDe(int seguidores, int azar, {bool viral = false}) {
  final double tasa = 0.004 + (azar % 1000) / 1000 * 0.026;
  final int base = (seguidores * tasa * (viral ? 3 : 1)).round();
  return base < 2 ? 2 + azar % 5 : base;
}
