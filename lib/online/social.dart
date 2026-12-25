/// Lo social del online: misiones, gimnasios, guerras, salón y repeticiones,
/// con la forma que devuelven las funciones de la base de datos.
library;

/// Colores de pantalón (ARGB) y la división a la que se abre cada uno.
const List<int> kColoresDeCalzon = [
  0, // el de la esquina
  0xFF15151A, 0xFFEDEDF0, 0xFF1F7A45, 0xFF5B1FA8, 0xFFD96A1B, 0xFFC9962B, 0xFFE0468C,
];
const List<int> kDivisionDelCalzon = [1, 1, 1, 1, 3, 4, 5, 7];

/// Los títulos que se pueden lucir, con cómo se gana cada uno.
const Map<String, (String, String)> kTitulos = {
  'novato': ('Novato', 'Desde el primer día'),
  'noqueador': ('Noqueador', '10 victorias por KO'),
  'sumisionador': ('Sumisionador', '10 victorias por sumisión'),
  'imparable': ('Imparable', '5 victorias seguidas'),
  'veterano': ('Veterano', '50 peleas'),
  'mundialista': ('Mundialista', 'Llegar a Mundial'),
  'campeon': ('Campeón', 'Ganar una corona o una temporada'),
};

/// Las formas de salir a pelear.
const List<String> kEntradas = ['Clásica', 'Fuego', 'Oro', 'Sombra'];

/// Con cuántas victorias seguidas se está en racha, y lo que dan de más.
const int kRacha = 3, kPuntosDeRacha = 5, kPuntosDeRevancha = 10;

/// Misiones: tipo, meta, premio y el texto.
const List<(String, int, int, String)> kMisiones = [
  ('ganar', 5, 120, 'Gana 5 peleas'),
  ('antes', 2, 100, 'Gana 2 antes del límite'),
  ('pelear', 10, 100, 'Pelea 10 veces'),
  ('sumision', 1, 80, 'Gana 1 por sumisión'),
  ('ko', 2, 100, 'Gana 2 por KO'),
  ('puntos', 2, 80, 'Gana 2 a los puntos'),
  ('guerra', 2, 100, 'Lanza 2 ataques de guerra'),
  ('racha', 3, 120, 'Gana 3 seguidas'),
];

class Mision {
  Mision(this.j);
  final Map<String, dynamic> j;
  int get n => (j['n'] as num).toInt();
  String get texto => kMisiones[n].$4;
  int get meta => (j['meta'] as num).toInt();
  int get hecho => (j['hecho'] as num).toInt();
  int get premio => (j['premio'] as num).toInt();
  bool get cobrada => j['cobrada'] as bool;
  bool get lista => !cobrada && hecho >= meta;
}

class Gimnasio {
  Gimnasio(this.j);

  /// Con la forma de `mi_gimnasio()`.
  final Map<String, dynamic> j;

  String get nombre => j['nombre'] as String;
  int get insignia => (j['insignia'] as num).toInt();
  int get trofeos => (j['trofeos'] as num).toInt();
  int get ganadas => (j['ganadas'] as num).toInt();
  int get perdidas => (j['perdidas'] as num).toInt();
  bool get soyLider => j['soyLider'] as bool? ?? false;
  List<Miembro> get miembros => [for (final m in j['miembros'] as List) Miembro(m as Map<String, dynamic>)];
  Guerra? get guerra => j['guerra'] == null ? null : Guerra(j['guerra'] as Map<String, dynamic>);
}

class Miembro {
  Miembro(this.j);
  final Map<String, dynamic> j;
  String get id => j['id'] as String;
  String get nombre => j['nombre'] as String;
  String get apodo => j['apodo'] as String? ?? '';
  int get division => (j['division'] as num).toInt();
  int get victorias => (j['victorias'] as num).toInt();
  int get derrotas => (j['derrotas'] as num).toInt();
  bool get lider => j['lider'] as bool? ?? false;
  bool get yo => j['yo'] as bool? ?? false;
}

class Guerra {
  Guerra(this.j);
  final Map<String, dynamic> j;

  bool get buscando => j['estado'] == 'buscando';
  bool get enCurso => j['estado'] == 'en_curso';
  bool get acabada => j['estado'] == 'acabada';
  int get tamano => (j['tamano'] as num).toInt();
  Duration get quedan => Duration(seconds: (j['quedanSegundos'] as num?)?.toInt() ?? 0);
  String get rival => j['rival']?['nombre'] as String? ?? '';
  int get insigniaRival => (j['rival']?['insignia'] as num?)?.toInt() ?? 0;
  bool get rivalBot => j['rival']?['bot'] as bool? ?? false;
  int get estrellas => (j['estrellas'] as num?)?.toInt() ?? 0;
  int get suyas => (j['suyas'] as num?)?.toInt() ?? 0;

  /// V, D o E; null mientras no acabe.
  String? get resultado => j['resultado'] as String?;

  /// Los ataques que ya has gastado, de dos.
  int get ataques => (j['ataques'] as num?)?.toInt() ?? 0;
  bool get alineado => j['alineado'] as bool? ?? false;
  List<Objetivo> get rivales => [
    for (final r in j['rivales'] as List? ?? const []) Objetivo(r as Map<String, dynamic>),
  ];
  List<Companero> get mios => [for (final m in j['mios'] as List? ?? const []) Companero(m as Map<String, dynamic>)];
}

/// Uno del gimnasio rival: a quién puedes atacar.
class Objetivo {
  Objetivo(this.j);
  final Map<String, dynamic> j;
  int get pos => (j['pos'] as num).toInt();
  String get nombre => j['nombre'] as String;
  int get media => (j['media'] as num).toInt();
  String get estilo => j['estilo'] as String;

  /// Las que ya le ha sacado tu gimnasio (su mejor ataque).
  int get estrellas => (j['estrellas'] as num).toInt();
  bool get atacado => j['atacado'] as bool;
}

class Companero {
  Companero(this.j);
  final Map<String, dynamic> j;
  String get nombre => j['nombre'] as String;
  bool get sparring => j['sparring'] as bool;
  int get hechos => (j['hechos'] as num).toInt();
  int get estrellas => (j['estrellas'] as num).toInt();
}

typedef FilaGimnasio = ({String id, String nombre, int insignia, int trofeos, int miembros});

typedef TemporadaDelSalon = ({
  int temporada,
  List<({int puesto, String nombre, String apodo, int division, int puntos})> filas,
  List<({String nombre, int insignia, int trofeos})> gimnasios,
});

List<TemporadaDelSalon> salonDeJson(List<dynamic> l) => [
  for (final t in l)
    (
      temporada: (t['temporada'] as num).toInt(),
      filas: [
        for (final f in t['filas'] as List)
          (
            puesto: (f['puesto'] as num).toInt(),
            nombre: f['nombre'] as String,
            apodo: f['apodo'] as String? ?? '',
            division: (f['division'] as num).toInt(),
            puntos: (f['puntos'] as num).toInt(),
          ),
      ],
      gimnasios: [
        for (final g in t['gimnasios'] as List? ?? const [])
          (
            nombre: g['nombre'] as String,
            insignia: (g['insignia'] as num).toInt(),
            trofeos: (g['trofeos'] as num).toInt(),
          ),
      ],
    ),
];

/// Lo que se sabe de cada uno en una pelea, además del nombre.
class Cartel {
  Cartel(this.j);
  final Map<String, dynamic> j;
  String get nombre => j['nombre'] as String;
  String get apodo => j['apodo'] as String? ?? '';
  String get titulo => j['titulo'] as String? ?? 'novato';
  int get calzon => (j['calzon'] as num?)?.toInt() ?? 0;
  int get entrada => (j['entrada'] as num?)?.toInt() ?? 0;
}
