// Los entrenadores principales de los gimnasios. Cada carrera tiene los suyos:
// nacen con la partida, con su nombre, lo que hicieron antes, lo que llevan
// encima y su manera de hablar. Ser famoso, haber sido campeón y saber enseñar
// son cosas distintas, y ninguna garantiza las otras.
//
// Aquí, quién es cada uno. Cuándo se va y por qué, en
// lib/oferta_al_tecnico.dart; lo que pasa en la partida, en
// lib/tecnicos_de_la_partida.dart. Sin interfaz (test/oferta_al_tecnico_test.dart).
import 'dart:math';

import 'fighter.dart' show apellidoDe;
import 'gym.dart';

/// Lo que fue antes de entrenar.
enum Pasado {
  campeon, muchasDerrotas, nuncaPeleo, lesion, olimpismo, instituto, esquina, familia,
}

/// Lo que lleva encima. No lo cuenta a cualquiera.
enum LoQueLleva { padres, hijos, deudas, local, sinCinturon, cuerpo, plantado, nada }

enum FormaDeHablar { seca, calida, ironica, directa }

class Tecnico {
  final String clave;
  final String nombre;
  final int nacio;

  /// De dónde es (las regiones de lib/gym.dart).
  final String region;
  final Pasado pasado;
  final LoQueLleva lleva;
  final FormaDeHablar habla;

  /// Lo que sabe enseñar y lo que suena su nombre, de 0 a 100.
  int ensena;
  int fama;

  /// Lo que lleva encima ya te lo ha contado.
  bool contado;

  Tecnico({
    required this.clave,
    required this.nombre,
    required this.nacio,
    required this.region,
    required this.pasado,
    required this.lleva,
    required this.habla,
    required this.ensena,
    required this.fama,
    this.contado = false,
  });

  /// El gimnasio que montaría.
  String get suGimnasio => 'Gimnasio ${apellidoDe(nombre)}';

  List<Object> toRow() =>
      [clave, nombre, nacio, region, pasado.name, lleva.name, habla.name, ensena, fama, if (contado) 1];

  static Tecnico? fromRow(Object? r) {
    if (r is! List || r.length < 9 || r[0] is! String || r[1] is! String) return null;
    int n(int i) => (r[i] as num?)?.toInt() ?? 50;
    T de<T extends Enum>(List<T> v, Object? x) => v.where((e) => e.name == x).firstOrNull ?? v.last;
    return Tecnico(
      clave: r[0] as String,
      nombre: r[1] as String,
      nacio: n(2),
      region: '${r[3]}',
      pasado: de(Pasado.values, r[4]),
      lleva: de(LoQueLleva.values, r[5]),
      habla: de(FormaDeHablar.values, r[6]),
      ensena: n(7),
      fama: n(8),
      contado: r.length > 9,
    );
  }
}

const Map<String, (List<String>, List<String>)> _gente = {
  'España': (
    ['Paco', 'Andrés', 'Julián', 'Ramón', 'Tomás', 'Ginés', 'Hilario', 'Mateo', 'Isidro', 'Saturnino', 'Curro', 'Eusebio', 'Fermín', 'Leandro', 'Blas', 'Esteban', 'Joaquín', 'Gregorio', 'Anselmo', 'Baltasar', 'Damián', 'Matías'],
    ['Roldán', 'Cabezas', 'Valcárcel', 'Montoro', 'Sepúlveda', 'Barrientos', 'Luján', 'Ordóñez', 'Pedraza', 'Cifuentes', 'Quintanar', 'Belmonte', 'Alarcón', 'Robledo', 'Zamorano', 'Tejada', 'Galindo', 'Escudero', 'Bravo', 'Illescas'],
  ),
  'Latam': (
    ['Evandro', 'Rubén', 'Wilson', 'Everaldo', 'Osvaldo', 'Jacinto', 'Ramiro', 'Edmundo', 'Nelson', 'Aldo', 'Aurelio', 'Heriberto', 'Ezequiel', 'Lázaro', 'Gustavo', 'Fabricio', 'Horacio', 'Teodoro', 'Moacir'],
    ['Teles', 'Tablada', 'Bandeira', 'Quiroga', 'Arruda', 'Montalvo', 'Peçanha', 'Zaldívar', 'Coutinho', 'Urrutia', 'Barragán', 'Nogueira', 'Lizárraga', 'Machado', 'Olmedo', 'Farias', 'Ocampo'],
  ),
  'Asia': (
    ['Haruto', 'Somchai', 'Wenbo', 'Kenzo', 'Prasert', 'Daichi', 'Jianhong', 'Narong', 'Shigeru', 'Anurak', 'Tetsuya', 'Wichai', 'Guowei', 'Isamu', 'Kiet', 'Noboru', 'Sompong', 'Zhiming'],
    ['Nishikado', 'Rattanakorn', 'Liao', 'Morikawa', 'Suwannarat', 'Takezawa', 'Qiu', 'Phromma', 'Ishimura', 'Kuroda', 'Zhao', 'Boonmee', 'Asakura', 'Tang', 'Chaiyo', 'Hoshino'],
  ),
  'EE.UU.': (
    ['Marcus', 'Walter', 'Raymond', 'Curtis', 'Leroy', 'Vernon', 'Chester', 'Dale', 'Everett', 'Floyd', 'Otis', 'Roscoe', 'Lamar', 'Clyde', 'Wendell', 'Desmond', 'Percy', 'Emmett', 'Darnell'],
    ['Tillman', 'Pryce', 'Hollister', 'Beckford', 'Lindqvist', 'Rooke', 'Garrity', 'Whitlock', 'Mercer', 'Dunaway', 'Ashford', 'Kessler', 'Boone', 'Trask', 'Holloman', 'Vance', 'Sutter'],
  ),
  'Montañas': (
    ['Aslan', 'Murad', 'Ruslan', 'Magomed', 'Shamil', 'Zaur', 'Arsen', 'Timur', 'Dzhamal', 'Rasul', 'Gadzhi', 'Eldar'],
    ['Arslanbekov', 'Dzhabrailov', 'Tsarukov', 'Omarkhanov', 'Baysarov', 'Kurbanaliev', 'Saitov', 'Temirgaev', 'Gasanbekov'],
  ),
  'Canadá': (
    ['Luc', 'Gérard', 'Lionel', 'Alistair', 'Marcel', 'Duncan', 'Benoît', 'Normand', 'Rémi', 'Yvon', 'Angus', 'Graeme', 'Étienne', 'Réjean'],
    ['Desrosiers', 'Lachance', 'MacAlder', 'Thibodeau', 'Fairburn', 'Gauvreau', 'Pelkey', 'Beaudry', 'Kinsella', 'Rochon', 'Dunmore', 'Charlebois'],
  ),
};

/// Un entrenador nuevo para un gimnasio de [nivel] en [region]. En un gimnasio
/// grande suenan más, pero quien mejor enseña puede estar en cualquier barrio.
Tecnico crearTecnico(
  Random r, {
  required String clave,
  required String region,
  required GymTier nivel,
  required int ano,
  required bool Function(String nombre) ocupado,
  bool joven = false,
  int masEnsena = 0,
  int masFama = 0,
  String? llamado,
  Pasado? siendo,
  int? edadHoy,
}) {
  // Uno de cada cuatro no es de allí.
  final List<String> zonas = _gente.keys.toList();
  final String de = _gente.containsKey(region) && r.nextInt(4) > 0 ? region : zonas[r.nextInt(zonas.length)];
  final (List<String> nombres, List<String> apellidos) = _gente[de]!;
  String nombre = '';
  for (int i = 0; i < 40; i++) {
    nombre = '${nombres[r.nextInt(nombres.length)]} ${apellidos[r.nextInt(apellidos.length)]}';
    if (!ocupado(nombre)) break;
  }
  if (llamado != null) nombre = llamado;
  final Pasado sale = joven
      ? const [Pasado.nuncaPeleo, Pasado.lesion, Pasado.instituto, Pasado.familia][r.nextInt(4)]
      : Pasado.values[r.nextInt(Pasado.values.length)];
  final Pasado pasado = siendo ?? sale;
  final int suEdad = joven ? 29 + r.nextInt(8) : 38 + r.nextInt(16) + r.nextInt(14);
  final int edad = edadHoy ?? suEdad;
  final List<LoQueLleva> puede = [
    for (final x in LoQueLleva.values)
      if (x != LoQueLleva.cuerpo || edad >= 50)
        if (x != LoQueLleva.sinCinturon || pasado != Pasado.campeon) x,
  ];
  final (int baseE, int baseF) = switch (nivel) {
    GymTier.basico => (46, 14),
    GymTier.medio => (56, 32),
    GymTier.elite => (68, 58),
    GymTier.legendary => (76, 76),
  };
  // Un excampeón tiene el nombre hecho, pero enseñar es otro oficio.
  final (int e, int f) = switch (pasado) {
    Pasado.campeon => (r.nextInt(45) - 28, 22),
    Pasado.muchasDerrotas => (10, -8),
    Pasado.nuncaPeleo => (8, -10),
    Pasado.olimpismo => (2, 10),
    Pasado.instituto => (9, -8),
    Pasado.esquina => (5, 4),
    _ => (0, 0),
  };
  return Tecnico(
    clave: clave,
    nombre: nombre,
    nacio: ano - edad,
    region: de,
    pasado: pasado,
    lleva: puede[r.nextInt(puede.length)],
    habla: FormaDeHablar.values[r.nextInt(FormaDeHablar.values.length)],
    ensena: (baseE + e + masEnsena + r.nextInt(19) - 9).clamp(25, 96),
    fama: (baseF + f + masFama + r.nextInt(17) - 8).clamp(3, 97),
  );
}

/// Quién es, en una línea.
String quienFue(Tecnico t) => switch (t.pasado) {
      Pasado.campeon => 'Fue campeón. Su foto con el cinturón sigue colgada donde empezó.',
      Pasado.muchasDerrotas => 'Perdió más peleas de las que ganó. Por eso sabe explicar por qué se pierden.',
      Pasado.nuncaPeleo => 'Nunca ha peleado. Aprendió mirando, con una libreta y cientos de horas de vídeo.',
      Pasado.lesion => 'Iba para figura y una rodilla lo paró todo a los veintitrés.',
      Pasado.olimpismo => 'Fue a unos Juegos Olímpicos y volvió sin medalla. No suele sacar el tema.',
      Pasado.instituto => 'Daba clase de gimnasia en un instituto. Sus primeros peleadores fueron sus alumnos.',
      Pasado.esquina => 'Veinte años poniendo hielo y cerrando cortes antes de que alguien le dejara hablar.',
      Pasado.familia => 'Creció en el gimnasio de su familia. Aprendió a vendar manos antes que a leer.',
    };

/// Cómo enseña, sin números.
String comoEnsena(Tecnico t) => t.ensena >= 82
    ? 'Enseña como muy poca gente en este deporte.'
    : t.ensena >= 68
        ? 'Enseña muy bien: lo que explica, se queda.'
        : t.ensena >= 54
            ? 'Buen oficio: hace bien lo importante.'
            : t.ensena >= 42
                ? 'Cumple, sin grandes hallazgos.'
                : 'Sabe mucho más de lo que consigue explicar.';

String cuantoSuena(Tecnico t) => t.fama >= 75
    ? 'Un nombre que conoce todo el deporte.'
    : t.fama >= 50
        ? 'Un nombre respetado.'
        : t.fama >= 25
            ? 'En su zona se le conoce.'
            : 'Fuera del gimnasio, casi nadie sabe quién es.';

/// Lo que lleva encima, cuando te lo cuenta.
String loQueLleva(Tecnico t) => switch (t.lleva) {
      LoQueLleva.padres => 'Tiene a sus padres mayores lejos de aquí y nadie más que les cuide.',
      LoQueLleva.hijos => 'Ve a sus hijos un fin de semana de cada dos.',
      LoQueLleva.deudas => 'Tuvo un gimnasio y lo cerró. Todavía lo está pagando.',
      LoQueLleva.local => 'Sueña con una puerta que lleve su apellido.',
      LoQueLleva.sinCinturon => 'Nunca ha estado en la esquina de un campeón.',
      LoQueLleva.cuerpo => 'La espalda no le deja dormir. No se lo dice a nadie.',
      LoQueLleva.plantado => 'Un pupilo se fue sin despedirse la semana de la pelea más grande de los dos.',
      LoQueLleva.nada => 'Vive para esto. No ha querido nunca otra cosa.',
    };

/// Lo que vale en el mercado al mes, por lo que sabe y lo que suena.
int valorDelTecnico(Tecnico t) => redondea(700 + t.ensena * t.ensena * 0.32 + t.fama * t.fama * 0.42);

int redondea(num x) => (x / 50).round() * 50;
