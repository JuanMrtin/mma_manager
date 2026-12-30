// Dónde vives y entrenas: tu base. Se puede uno mudar a Las Vegas, a Phuket, a
// Majachkalá, a Río o a Dubái, como hacen los peleadores de verdad. Cada sitio
// tiene sus impuestos, su coste de vida y lo que mejor se entrena allí; y lejos
// de casa los viajes cambian (el jet lag sale de donde vives), el público de
// casa te va olvidando y la pareja lo nota. Tras un año en un sitio, su
// público te adopta. En modo entrenador es abrir una sede del gimnasio fuera:
// no todos los del establo se mudan contigo. Sin interfaz (test/base_test.dart).

class BaseDeOperaciones {
  final String id;
  final String ciudad;
  final String pais;

  /// Lo que se lleva el fisco de lo que ganas, en tanto por uno.
  final double impuestos;

  /// Lo que cuesta vivir allí al mes.
  final int costeDeVida;

  /// Lo que mejor se entrena allí: 'striking', 'grappling', 'submissions',
  /// 'todo' o vacío; y cuánto más se aprende.
  final String especialidad;
  final double mejora;

  final String descripcion;

  const BaseDeOperaciones(this.id, this.ciudad, this.pais, this.impuestos, this.costeDeVida, this.especialidad,
      this.mejora, this.descripcion);
}

const List<BaseDeOperaciones> kBases = [
  BaseDeOperaciones('lasvegas', 'Las Vegas', 'EE.UU.', 0.30, 4000, 'todo', 0.05,
      'La capital del MMA: los mejores gimnasios y sparrings del mundo en veinte minutos de coche.'),
  BaseDeOperaciones('phuket', 'Phuket', 'Tailandia', 0.20, 1200, 'striking', 0.08,
      'Muay thai dos veces al día y la vida barata. Se vuelve pegando distinto.'),
  BaseDeOperaciones('majachkala', 'Majachkalá', 'Rusia', 0.13, 900, 'grappling', 0.08,
      'Lucha en cada esquina y montaña para el cardio. Duro, frío y barato.'),
  BaseDeOperaciones('rio', 'Río de Janeiro', 'Brasil', 0.27, 1500, 'submissions', 0.08,
      'La cuna del jiu-jitsu: tapiz por la mañana y por la tarde.'),
  BaseDeOperaciones('dubai', 'Dubái', 'Emiratos', 0.0, 5000, '', 0,
      'Sin impuestos y con dinero alrededor, pero lejos de todo y caro.'),
  BaseDeOperaciones('madrid', 'Madrid', 'España', 0.35, 2000, '', 0,
      'Buenos gimnasios y la familia cerca; Hacienda, también.'),
  BaseDeOperaciones('londres', 'Londres', 'Reino Unido', 0.40, 3500, 'todo', 0.02,
      'Mucho nivel en los gimnasios y una ciudad que no perdona al bolsillo.'),
];

/// Lo que se lleva el fisco en cada país, para quien vive en el suyo.
double impuestosDe(String pais) => switch (pais) {
      'España' => 0.35,
      'EE.UU.' => 0.30,
      'Brasil' => 0.27,
      'Rusia' => 0.13,
      'Tailandia' => 0.20,
      'Emiratos' => 0.0,
      'Reino Unido' => 0.40,
      'Irlanda' => 0.40,
      'Francia' => 0.41,
      'Alemania' => 0.42,
      'México' => 0.30,
      'Japón' => 0.33,
      _ => 0.28,
    };

/// La base de casa: la ciudad de tu país si está en la lista, y si no, una
/// genérica con los impuestos de allí.
BaseDeOperaciones baseDeCasa(String pais) =>
    kBases.where((b) => b.pais == pais).firstOrNull ??
    BaseDeOperaciones('casa', 'Tu ciudad', pais, impuestosDe(pais), 1500, '', 0, 'Donde empezó todo.');

/// En qué país está cada ciudad con gimnasio (lib/gimnasios_del_mundo.dart).
const Map<String, String> kPaisDeLaCiudad = {
  'Bilbao': 'España', 'Madrid': 'España', 'Valencia': 'España', 'Sevilla': 'España', 'Zaragoza': 'España',
  'Málaga': 'España', 'Barcelona': 'España', 'Vigo': 'España', 'Alicante': 'España',
  'Phuket': 'Tailandia', 'Bangkok': 'Tailandia',
  'São Paulo': 'Brasil', 'Río de Janeiro': 'Brasil', 'Curitiba': 'Brasil', 'Belo Horizonte': 'Brasil',
  'Shanghái': 'China', 'Pekín': 'China',
  'Guadalajara': 'México', 'Tijuana': 'México', 'Monterrey': 'México',
  'Florida': 'EE.UU.', 'San José': 'EE.UU.', 'Albuquerque': 'EE.UU.', 'Las Vegas': 'EE.UU.', 'Ohio': 'EE.UU.',
  'Chicago': 'EE.UU.', 'Denver': 'EE.UU.', 'Dallas': 'EE.UU.', 'Phoenix': 'EE.UU.', 'Boston': 'EE.UU.',
  'Atlanta': 'EE.UU.', 'Seattle': 'EE.UU.', 'Detroit': 'EE.UU.',
  'Montreal': 'Canadá', 'Quebec': 'Canadá', 'Toronto': 'Canadá', 'Vancouver': 'Canadá', 'Calgary': 'Canadá',
  'Ottawa': 'Canadá',
  'Ekaterimburgo': 'Rusia', 'Majachkalá': 'Rusia', 'Grozni': 'Rusia',
  'Osaka': 'Japón', 'Tokio': 'Japón', 'Seúl': 'Corea del Sur', 'Singapur': 'Singapur', 'Manila': 'Filipinas',
  'Bogotá': 'Colombia', 'Buenos Aires': 'Argentina', 'Lima': 'Perú', 'Santiago': 'Chile',
  'Almaty': 'Kazajistán', 'Tiflis': 'Georgia', 'Bakú': 'Azerbaiyán',
};

const String _kPrefijoDeCiudad = 'ciudad:';

/// La base de una ciudad con gimnasio: la de [kBases] si es una de ellas, y si
/// no, una hecha con los impuestos de su país.
BaseDeOperaciones baseDeCiudad(String ciudad, {required String paisDelJugador}) {
  final BaseDeOperaciones? fija = kBases.where((b) => b.ciudad == ciudad).firstOrNull;
  if (fija != null) return fija;
  final String pais = kPaisDeLaCiudad[ciudad] ?? paisDelJugador;
  final int coste = pais == paisDelJugador ? baseDeCasa(paisDelJugador).costeDeVida : 1800;
  return BaseDeOperaciones(
      '$_kPrefijoDeCiudad$ciudad', ciudad, pais, impuestosDe(pais), coste, '', 0, 'Donde está tu gimnasio.');
}

BaseDeOperaciones? basePorId(String? id, {String paisDelJugador = 'España'}) {
  if (id != null && id.startsWith(_kPrefijoDeCiudad)) {
    return baseDeCiudad(id.substring(_kPrefijoDeCiudad.length), paisDelJugador: paisDelJugador);
  }
  return kBases.where((b) => b.id == id).firstOrNull;
}

/// Lo que cuesta mudarse: la fianza, el viaje y el primer mes; más si
/// mudas un gimnasio entero, y menos sin salir del país.
int costeDeMudanza(BaseDeOperaciones b, {bool entrenando = false, String? desde}) => b.pais == desde
    ? (entrenando ? 6000 : 1000)
    : (entrenando ? 15000 : 3000) + b.costeDeVida;

/// Meses en un sitio para que su público te sienta de casa.
const int kMesesParaAdoptarte = 12;
