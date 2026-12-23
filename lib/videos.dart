// Tubo, la app de vídeos del móvil: canales que suben análisis, reacciones,
// previas, polémicas, rankings y listas sobre lo que pasa en la partida. Aquí
// solo viven los datos y quien los escribe (sin UI); `Manager` anota los temas
// (sección "LOS VÍDEOS") y la app `lib/phone/app_tubo.dart` los enseña.
//
// Aviso del jugador (diciembre de 2026): "una app como YouTube, con creadores
// inventados que suben vídeos con títulos típicos, como «X ya es el GOAT»; no
// solo sobre ti: análisis, previas, polémicas, rankings y reacciones a peleas
// del mundo; suscriptores y visitas realistas que crecen con el tiempo".
//
// MMARC es un youtuber real que ha dado permiso para salir con su nombre, su
// foto y sus cifras: es la única excepción a "ni un nombre real". Sube más a
// menudo que los demás, publica en las redes y firma columnas en la Prensa.
// Todos los demás canales son inventados.
//
// Cómo crecen las cifras: cada vídeo tiene un objetivo de visitas (los
// suscriptores del canal por el interés del tema, con algo de suerte) y las
// alcanza con la curva de un vídeo de verdad: casi todo la primera semana y
// una cola larga después. Los suscriptores crecen cada mes con lo que se ha
// visto. Nada se calcula al pintar salvo esa curva, que es una cuenta.
import 'dart:math';

import 'variador.dart';
import 'videos_banco.dart';

// ── LOS CANALES ────────────────────────────────────────────────────────────

class Canal {
  final String id;
  final String nombre;
  final String handle;

  /// mmarc | analisis | noticias | reacciones | polemica | datos | resumen |
  /// internacional | streamer | historia | tecnica
  final String estilo;

  /// Las cifras con las que empieza la partida.
  final int suscriptores;
  final int videos;
  final int visitas;
  final int color;
  final String descripcion;
  final String pais;

  /// Día, mes y año en que se abrió.
  final int altaDia, altaMes, altaAno;

  /// Vídeos al mes, de media, sin contar los de lo que pasa.
  final double ritmo;
  final bool real;

  const Canal(this.id, this.nombre, this.handle, this.estilo, this.suscriptores, this.videos, this.visitas, this.color,
      this.descripcion,
      {required this.pais,
      required this.altaDia,
      required this.altaMes,
      required this.altaAno,
      this.ritmo = 1,
      this.real = false});

  bool get esMmarc => id == kIdMmarc;
}

const String kIdMmarc = 'mmarc';

/// MMARC en las otras redes (de su canal: "Enlaces").
const String kMmarcX = '@marcmma_';
const String kMmarcInstagram = 'instagram.com/marc_mma';
const String kMmarcTwitch = 'twitch.tv/marcmma';

/// Seguidores de su cuenta en X (captura del 11 de diciembre de 2026).
const int kMmarcSeguidoresX = 10280;

/// La foto y la cabecera de MMARC. La foto es la que mandó el jugador, tal
/// cual (384 px); la cabecera, de las capturas de su canal.
const String kFotoMmarc = 'assets/canales/mmarc_foto.webp';
const String kCabeceraMmarc = 'assets/canales/mmarc_cabecera.jpg';

const List<Canal> kCanales = [
  // Las cifras de su canal el 9 de diciembre de 2026: 165 K suscriptores, 283
  // vídeos y 24.781.972 visualizaciones; abierto el 29 de abril de 2023.
  Canal(kIdMmarc, 'MMARC', '@MARC_MMA', 'mmarc', 165000, 283, 24781972, 0xFFE10600,
      'Análisis, listas e historia de las MMA en español. Vídeo nuevo cada semana.',
      pais: 'España', altaDia: 29, altaMes: 4, altaAno: 2023, ritmo: 4, real: true),
  // Los creadores reales con su permiso (lib/creadores.dart): sus cifras de
  // Tubo el 11 de diciembre de 2026 y su descripción. Las visitas totales y el
  // alta, aproximadas (no salen en las capturas).
  Canal('sinlimites', 'MMA SIN LÍMITES', '@MMASINLIMITES', 'analisis', 28800, 81, 2100000, 0xFFE53935,
      'Canal dedicado a las MMA: la historia de los peleadores, tops, análisis y opiniones.',
      pais: 'España', altaDia: 12, altaMes: 3, altaAno: 2022, ritmo: 1, real: true),
  Canal('diegoortiz', 'MMA con Diego Ortiz', '@MatadorMMA', 'noticias', 39500, 732, 6500000, 0xFFC62828,
      'Escritor, articulista y narrador de MMA. Previas, análisis y entrevistas a los peleadores.',
      pais: 'España', altaDia: 6, altaMes: 10, altaAno: 2019, ritmo: 3, real: true),
  Canal('cesaralonso', 'Cesar Alonso Fight', '@CesarAlonsoFight', 'tecnica', 211000, 441, 38000000, 0xFF4FC3F7,
      'Contenido sobre artes marciales: tutoriales, reportajes y entrevistas.',
      pais: 'España', altaDia: 18, altaMes: 1, altaAno: 2017, ritmo: 1.5, real: true),
  Canal('luisrodriguez', 'Luis Rodriguez MMA', '@luisrodriguezMMA', 'historia', 161, 50, 9000, 0xFFF5C518,
      'Toda la actualidad de las artes marciales mixtas alrededor del globo, con especial prioridad al deporte nacional.',
      pais: 'España', altaDia: 2, altaMes: 9, altaAno: 2024, ritmo: 1, real: true),
  Canal('doberdan', 'eldoberdanMMA', '@eldoberdan13', 'reacciones', 17600, 598, 4200000, 0xFFD84315,
      'El lado humano del MMA. Información, análisis de las peleas y entrevistas en español.',
      pais: 'España', altaDia: 25, altaMes: 5, altaAno: 2020, ritmo: 2.5, real: true),
  // Plátano no tiene canal de verdad (solo su cuenta de X): este es pequeño,
  // con cifras inventadas, porque el jugador lo quería también en Tubo.
  Canal('platano', 'Plátano', '@Platano', 'polemica', 2400, 64, 310000, 0xFFF2C230,
      'Cuenta parodia. Las ememea como nadie te las cuenta: reacciones, predicciones que fallan y la velada en directo. No coja.',
      pais: 'España', altaDia: 14, altaMes: 6, altaAno: 2022, ritmo: 1, real: true),
  // SPANISH MMA vive en X e Instagram (33,6 mil): el canal es pequeño y con
  // cifras inventadas, porque el jugador lo quería también en Tubo.
  Canal('spanishmma', 'SPANISH MMA', '@spanish_mma', 'noticias', 3100, 140, 420000, 0xFFD32F2F,
      'Noticias y medios de comunicación. Toda la información del MMA español: carteles, resultados y última hora.',
      pais: 'España', altaDia: 8, altaMes: 3, altaAno: 2022, ritmo: 1.5, real: true),
  // UFACombis vive en X (alta en noviembre de 2024): canal pequeño, cifras
  // inventadas. Solo su opinión de cada evento: nada de apuestas.
  Canal('ufacombis', 'UFACombis', '@UFACombis', 'reacciones', 950, 38, 61000, 0xFFD3202A,
      'Unos apasionados de las MMA comentando cada evento: lo que pasó, lo que viene y nuestra opinión. EVENTAZO tras EVENTAZO.',
      pais: 'España', altaDia: 21, altaMes: 11, altaAno: 2024, ritmo: 1, real: true),
  // Gonzalo Campos: su canal el 17 de diciembre de 2026, 17,4 mil suscriptores
  // y 78 vídeos; su descripción. Las visitas y el alta, aproximadas.
  Canal('gonzalocampos', 'Gonzalo Campos MMA', '@GonzaloCamposMMA', 'analisis', 17400, 78, 1900000, 0xFF1E88E5,
      'Bienvenido a este espacio dedicado a las Artes Marciales Mixtas, el deporte más espectacular del planeta.',
      pais: 'España', altaDia: 3, altaMes: 2, altaAno: 2016, ritmo: 2, real: true),
  // David, A Sobre Limpio, vive en X (cartas de MMA y su opinión): canal
  // pequeño, cifras inventadas. Abre sobres y comenta las actuaciones.
  Canal('asobrelimpio', 'A Sobre Limpio', '@asobrelimpio', 'reacciones', 310, 24, 21000, 0xFFFF6A13,
      'Soy David. Abro sobres, comparto mi colección de cartas de MMA y opino sobre MMA. ¿Quieres cambiar cromos? ¡Escríbeme!',
      pais: 'España', altaDia: 12, altaMes: 10, altaAno: 2025, ritmo: 1, real: true),
  // Desde La Jaula vive en X: canal pequeño, cifras inventadas.
  Canal('desdelajaula', 'Desde La Jaula MMA', '@desdelajaulamma', 'analisis', 1240, 71, 118000, 0xFF2F9BFF,
      'Soy Alberto, casual hardcore de MMA. Actualidad contrastada, opinión y debate en español.',
      pais: 'España', altaDia: 9, altaMes: 12, altaAno: 2017, ritmo: 1.5, real: true),
];

Canal canalDe(String id) => kCanales.firstWhere((c) => c.id == id, orElse: () => kCanales.first);

/// Qué canales hacen cada tipo de vídeo.
const Map<String, List<String>> kCanalesPorTipo = {
  'reaccion': ['doberdan', 'sinlimites', 'platano', 'diegoortiz', 'spanishmma', 'ufacombis', 'asobrelimpio', 'desdelajaula'],
  'analisis': ['cesaralonso', 'diegoortiz', 'sinlimites', 'doberdan', 'gonzalocampos', 'desdelajaula'],
  'polemica': ['sinlimites', 'diegoortiz', 'platano', 'doberdan', 'gonzalocampos', 'ufacombis', 'desdelajaula'],
  'previa': ['doberdan', 'diegoortiz', 'sinlimites', 'luisrodriguez', 'platano', 'spanishmma', 'gonzalocampos', 'ufacombis', 'asobrelimpio', 'desdelajaula'],
  'ranking': ['sinlimites', 'diegoortiz', 'doberdan', 'gonzalocampos', 'desdelajaula'],
  'lista': ['sinlimites', 'cesaralonso', 'platano', 'gonzalocampos', 'asobrelimpio'],
  'historia': ['sinlimites', 'luisrodriguez', 'diegoortiz', 'gonzalocampos', 'asobrelimpio'],
  'tecnica': ['cesaralonso', 'sinlimites', 'gonzalocampos'],
  'noticias': ['doberdan', 'luisrodriguez', 'platano', 'diegoortiz', 'spanishmma', 'gonzalocampos', 'desdelajaula'],
  'directo': ['sinlimites', 'diegoortiz', 'platano', 'ufacombis', 'asobrelimpio'],
  'perfil': ['luisrodriguez', 'doberdan', 'diegoortiz', 'sinlimites', 'spanishmma', 'gonzalocampos', 'asobrelimpio'],
};

/// El título de un creador en su estilo: la clave `v.<canal>.<qué>` si el
/// banco la tiene (siete de cada diez veces); si no, la de todos.
String _claveDe(Canal c, String que, String general, Random r) {
  if (!c.real || c.esMmarc) return general;
  final String propia = 'v.${c.id}.$que';
  // Los que solo hablan de lo suyo (las cartas de A Sobre Limpio), siempre.
  final bool tiene = kBancoVideos[propia]?.isNotEmpty ?? false;
  final String clave = tiene && (kSoloLoSuyo.contains(c.id) || r.nextInt(10) < 7) ? propia : general;
  _ultimaClave = clave;
  return clave;
}

/// La última clave de título que ha salido de `_claveDe`: si es la propia del
/// canal, el vídeo va de lo suyo (las cartas de A Sobre Limpio).
String? _ultimaClave;

/// Los canales que solo suben lo suyo: A Sobre Limpio, solo cartas y
/// openings (el jugador, 17 de diciembre de 2026). Siempre sus títulos, sus
/// palabras de miniatura y sus descripciones; en Redes opina de todo.
const Set<String> kSoloLoSuyo = {'asobrelimpio'};

// ── LOS VÍDEOS ─────────────────────────────────────────────────────────────

class Video {
  final int numero;
  final String canal;

  /// analisis | reaccion | polemica | previa | ranking | lista | historia |
  /// tecnica | noticias | directo | perfil
  final String tipo;
  final String titulo;

  /// El texto grande de la miniatura.
  final String miniatura;
  final String descripcion;

  /// De quién habla (para los comentarios); vacío si de nadie.
  final String protagonista;

  /// El otro de la pelea, si va de dos (la miniatura los enfrenta); vacío si
  /// no. Los vídeos guardados antes no lo tienen.
  final String rival;
  final int segundos;

  /// Día absoluto de la partida en que se subió (`Manager.diaAbsoluto`).
  final int dia;

  /// Las visitas a las que llega con el tiempo.
  final int objetivo;
  final bool sobreTi;
  final int semilla;

  const Video({
    required this.numero,
    required this.canal,
    required this.tipo,
    required this.titulo,
    required this.miniatura,
    required this.descripcion,
    required this.protagonista,
    this.rival = '',
    required this.segundos,
    required this.dia,
    required this.objetivo,
    required this.sobreTi,
    required this.semilla,
  });

  /// Las visitas el día [hoy]: casi todo la primera semana y una cola larga.
  int visitasA(int hoy) {
    final int d = max(0, hoy - dia);
    final double f = 0.78 * (1 - exp(-(d + 0.5) / 3.5)) + 0.22 * (1 - exp(-d / 120));
    return max(1, (objetivo * f).round());
  }

  /// Me gusta: del 2,8% al 5,7% de quien lo ve.
  int meGustaA(int hoy) => max(0, (visitasA(hoy) * (0.028 + (semilla % 30) / 1000)).round());

  int comentariosA(int hoy) => max(0, (visitasA(hoy) * (0.0016 + (semilla % 13) / 10000)).round());

  bool get directo => tipo == 'directo';

  Map<String, dynamic> toJson() => {
        'n': numero,
        'c': canal,
        't': tipo,
        'h': titulo,
        'm': miniatura,
        if (descripcion.isNotEmpty) 'e': descripcion,
        if (protagonista.isNotEmpty) 'p': protagonista,
        if (rival.isNotEmpty) 'b': rival,
        's': segundos,
        'd': dia,
        'o': objetivo,
        if (sobreTi) 'y': 1,
        'r': semilla,
      };

  factory Video.fromJson(Map<String, dynamic> j) => Video(
        numero: (j['n'] as num?)?.toInt() ?? 0,
        canal: j['c'] as String? ?? kIdMmarc,
        tipo: j['t'] as String? ?? 'analisis',
        titulo: j['h'] as String? ?? '',
        miniatura: j['m'] as String? ?? '',
        descripcion: j['e'] as String? ?? '',
        protagonista: j['p'] as String? ?? '',
        rival: j['b'] as String? ?? '',
        segundos: (j['s'] as num?)?.toInt() ?? 600,
        dia: (j['d'] as num?)?.toInt() ?? 0,
        objetivo: (j['o'] as num?)?.toInt() ?? 1000,
        sobreTi: (j['y'] as num? ?? 0) == 1,
        semilla: (j['r'] as num?)?.toInt() ?? 0,
      );
}

/// Algo que ha pasado y da para vídeos.
/// En `TemaDeVideo.b` de un fichaje: vuelve a una casa donde ya estuvo.
const String kVuelve = '*vuelve';

class TemaDeVideo {
  /// tuPelea | tuPrevia | tuFichaje | titulo | pelea
  final String tipo;

  /// El protagonista (o el ganador) y el otro.
  final String a;
  final String b;

  /// Siglas de la promotora.
  final String liga;

  /// KO | SUB | DEC | SD...
  final String metodo;
  final bool gana;
  final bool titulo;

  /// Defensa del título (el campeón gana).
  final bool defensa;
  final bool sorpresa;
  final bool polemica;

  /// Cuánto interesa (de 0 a 1,5): la promotora, el cinturón y la fama.
  final double interes;
  final int dia;

  /// Hay un español dentro: lo cubre SPANISH MMA (lib/creadores.dart).
  final bool espanol;

  const TemaDeVideo({
    required this.tipo,
    required this.a,
    required this.b,
    required this.liga,
    required this.interes,
    required this.dia,
    this.metodo = '',
    this.gana = true,
    this.titulo = false,
    this.defensa = false,
    this.sorpresa = false,
    this.polemica = false,
    this.espanol = false,
  });

  /// El mismo tema, marcado como de un español.
  TemaDeVideo conEspanol() => TemaDeVideo(
      tipo: tipo, a: a, b: b, liga: liga, interes: interes, dia: dia, metodo: metodo, gana: gana,
      titulo: titulo, defensa: defensa, sorpresa: sorpresa, polemica: polemica, espanol: true);

  bool get ko => metodo.toUpperCase().contains('KO');
  bool get sub => metodo.toUpperCase().contains('SUB');

  Map<String, dynamic> toJson() => {
        't': tipo,
        'a': a,
        'b': b,
        'l': liga,
        'm': metodo,
        'g': gana ? 1 : 0,
        'f': [titulo ? 1 : 0, defensa ? 1 : 0, sorpresa ? 1 : 0, polemica ? 1 : 0, espanol ? 1 : 0],
        'i': interes,
        'd': dia,
      };

  factory TemaDeVideo.fromJson(Map<String, dynamic> j) {
    final List<dynamic> f = (j['f'] as List?) ?? const [0, 0, 0, 0];
    bool bit(int i) => i < f.length && f[i] == 1;
    return TemaDeVideo(
      tipo: j['t'] as String? ?? 'pelea',
      a: j['a'] as String? ?? '',
      b: j['b'] as String? ?? '',
      liga: j['l'] as String? ?? '',
      metodo: j['m'] as String? ?? '',
      gana: (j['g'] as num? ?? 1) == 1,
      titulo: bit(0),
      defensa: bit(1),
      sorpresa: bit(2),
      polemica: bit(3),
      espanol: bit(4),
      interes: (j['i'] as num?)?.toDouble() ?? 0.2,
      dia: (j['d'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Lo que hace falta saber del mundo para hacer vídeos de él. Lo arma
/// `Manager.mundoDeVideos` una vez y se pasa a quien escribe.
class MundoDeVideos {
  final int hoy;

  /// Tú, si peleas (null entrenando o retirado).
  final String? yo;
  final String yoLiga;
  final int yoPrestigio;

  /// 0 campeón, 1-15 en el ranking, 99 sin ranking.
  final int yoPuesto;
  final int yoDefensas;
  final int yoTitulos;
  final int yoRacha;
  final int yoDerrotasSeguidas;
  final int yoSeguidores;
  final int yoVictorias;

  /// La promotora grande, con sus siglas visibles.
  final String ligaGrande;

  /// "peso ligero".
  final String peso;

  /// Las promotoras con cinturón: (campeón, aspirante, siglas, defensas, prestigio).
  final List<(String, String, String, int, int)> cinturones;

  /// Los españoles con puesto (nombre y siglas de su liga): de ellos habla el
  /// canal de SPANISH MMA.
  final List<(String, String)> espanoles;

  const MundoDeVideos({
    required this.hoy,
    required this.ligaGrande,
    required this.peso,
    this.yo,
    this.yoLiga = '',
    this.yoPrestigio = 0,
    this.yoPuesto = 99,
    this.yoDefensas = 0,
    this.yoTitulos = 0,
    this.yoRacha = 0,
    this.yoDerrotasSeguidas = 0,
    this.yoSeguidores = 0,
    this.yoVictorias = 0,
    this.cinturones = const [],
    this.espanoles = const [],
  });

  /// Cuánto interesas tú: tus seguidores y tu promotora.
  double get interesDeTi {
    if (yo == null) return 0;
    return interesDeSeguidores(yoSeguidores, yoPrestigio);
  }

  bool get yoCampeon => yoPuesto == 0;

  /// Un GOAT de verdad: campeón de la grande con defensas o muchos títulos.
  bool get yoGoat =>
      yo != null &&
      ((yoCampeon && yoPrestigio >= 95 && yoDefensas >= 2) || (yoTitulos >= 3 && yoPrestigio >= 85) || (yoVictorias >= 25 && yoRacha >= 10));
}

/// Interés de una pelea del mundo según su promotora.
double interesDePelea(int prestigio, {bool titulo = false, bool sorpresa = false}) {
  double i = prestigio >= 95
      ? 0.45
      : prestigio >= 85
          ? 0.22
          : prestigio >= 75
              ? 0.14
              : prestigio >= 48
                  ? 0.07
                  : 0.03;
  if (titulo) i *= 2;
  if (sorpresa) i += 0.12;
  return i.clamp(0.02, 1.2);
}

/// Lo que sube MMARC en un mes, para que lo cuente en las redes, y la pelea
/// de la que puede escribir su columna.
class MesDeTubo {
  final List<Video> deMmarc;
  final TemaDeVideo? temaFuerte;
  const MesDeTubo(this.deMmarc, this.temaFuerte);
}

// ── EL ESTADO DE LA APP ────────────────────────────────────────────────────

class Tubo {
  /// Cifras de cada canal (las de `Canal` al empezar).
  final Map<String, int> suscriptores = {};
  final Map<String, int> numVideos = {};
  final Map<String, int> visitas = {};

  /// Los vídeos guardados, el más reciente primero.
  List<Video> videos = [];

  /// Lo que ha pasado este mes y aún no tiene vídeo.
  List<TemaDeVideo> temas = [];

  /// Los canales a los que te has suscrito.
  Set<String> suscripciones = {};

  /// Los vídeos que has abierto (la barra roja de lo visto).
  Set<int> vistos = {};

  void ver(Video x) {
    vistos.add(x.numero);
    if (vistos.length > 300) vistos.remove(vistos.reduce(min));
  }

  /// Cuánto has visto de un vídeo abierto: cada uno se queda donde lo dejaste.
  double vistoDe(Video x) => vistos.contains(x.numero) ? 0.3 + (x.semilla % 65) / 100 : 0;
  int contador = 0;

  /// El último vídeo sobre ti que has visto (el globo de la app).
  int ultimoVisto = 0;

  /// Ya tiene los vídeos con los que se abre por primera vez.
  bool sembrado = false;

  /// El último día en que se contaron las visitas del mes.
  int diaDeLasCuentas = -1;

  static const int kGuardados = 140;
  static const int kTemas = 30;

  int subsDe(String id) => suscriptores[id] ?? canalDe(id).suscriptores;
  int videosDe(String id) => numVideos[id] ?? canalDe(id).videos;
  int visitasDe(String id) => visitas[id] ?? canalDe(id).visitas;

  /// Los vídeos sobre ti que aún no has visto.
  int nuevosSobreTi() {
    int n = 0;
    for (final v in videos) {
      if (v.numero <= ultimoVisto) break;
      if (v.sobreTi) n++;
    }
    return n;
  }

  void marcarVistos() {
    if (videos.isNotEmpty) ultimoVisto = max(ultimoVisto, videos.first.numero);
  }

  void anotar(TemaDeVideo t) {
    temas.add(t);
    if (temas.length > kTemas) {
      temas.sort((a, b) => b.interes.compareTo(a.interes));
      temas = temas.sublist(0, kTemas);
    }
  }

  // ── Escribir un vídeo ──────────────────────────────────────────────────

  String _b(Variador v, String clave, [List<String> args = const []]) =>
      fraseDeBanco(v, kBancoVideos, kBancoVideosHuecos, clave, args);

  /// Duración según el canal y el tipo: los directos duran horas; las
  /// noticias, unos minutos; los documentales, casi una hora.
  int _duracion(Canal c, String tipo, Random r) {
    int entre(int a, int b) => a + r.nextInt(b - a + 1);
    if (tipo == 'directo') return entre(5400, 11400);
    return switch (c.estilo) {
      'mmarc' => entre(15 * 60, 31 * 60),
      'historia' => entre(24 * 60, 58 * 60),
      'noticias' => entre(6 * 60, 15 * 60),
      'resumen' => entre(8 * 60, 12 * 60),
      'streamer' => entre(14 * 60, 42 * 60),
      'reacciones' => entre(11 * 60, 33 * 60),
      'datos' => entre(7 * 60, 16 * 60),
      'tecnica' => entre(9 * 60, 19 * 60),
      'polemica' => entre(10 * 60, 24 * 60),
      _ => entre(13 * 60, 29 * 60),
    };
  }

  /// Las visitas a las que llega: los suscriptores del canal por el interés
  /// del tema y algo de suerte (lognormal: de vez en cuando, uno pega).
  int _objetivo(Canal c, double interes, Random r, {String tipo = ''}) {
    final int s = subsDe(c.id);
    double tasa = 0.05 + 0.32 * interes.clamp(0.0, 1.4);
    if (tipo == 'lista') tasa += 0.06;
    if (tipo == 'directo') tasa *= 0.45;
    if (c.estilo == 'internacional') tasa *= 0.7;
    // Normal de Box-Muller para la suerte.
    final double u1 = max(1e-9, r.nextDouble()), u2 = r.nextDouble();
    final double z = sqrt(-2 * log(u1)) * cos(2 * pi * u2);
    final double suerte = exp(0.42 * z.clamp(-2.5, 3.2));
    return max(120 + r.nextInt(300), (s * tasa * suerte).round());
  }

  Video _nuevo(Canal c, String tipo, String titulo, String miniatura, String descripcion,
      {required String protagonista,
      String rival = '',
      required double interes,
      required int dia,
      required bool sobreTi,
      required Variador v,
      required Random r,
      bool contar = true}) {
    final String cierre = _b(v, 'd.cierre');
    // Cada creador real tiene sus palabras de miniatura (`m.<canal>`, como
    // rotula él): a veces van las suyas. El «VS» de las previas y el «TOP» de
    // las listas, no: la miniatura se compone con ellos.
    final String suya = 'm.${c.id}';
    final bool tituloSuyo = _ultimaClave?.startsWith('v.${c.id}.') ?? false;
    _ultimaClave = null;
    final bool soloLoSuyo = kSoloLoSuyo.contains(c.id);
    if (c.real &&
        (tituloSuyo || !soloLoSuyo) &&
        miniatura != 'VS' &&
        !miniatura.startsWith('TOP ') &&
        (kBancoVideos[suya]?.isNotEmpty ?? false) &&
        (soloLoSuyo || r.nextInt(100) < 35)) {
      miniatura = _b(v, suya);
    }
    if (soloLoSuyo && (kBancoVideos['d.${c.id}']?.isNotEmpty ?? false)) descripcion = _b(v, 'd.${c.id}');
    final Video x = Video(
      numero: ++contador,
      canal: c.id,
      tipo: tipo,
      titulo: titulo,
      miniatura: miniatura,
      descripcion: [descripcion, cierre].where((s) => s.isNotEmpty).join('\n\n'),
      protagonista: protagonista,
      rival: rival,
      segundos: _duracion(c, tipo, r),
      dia: dia,
      objetivo: _objetivo(c, interes, r, tipo: tipo),
      sobreTi: sobreTi,
      semilla: r.nextInt(1 << 30),
    );
    videos.add(x);
    if (contar) numVideos[c.id] = videosDe(c.id) + 1;
    return x;
  }

  /// Un canal de los que hacen [tipo] y llegan a un tema de [interes]: los
  /// grandes solo cubren lo que interesa; los pequeños, todo.
  ///
  /// SPANISH MMA solo cubre lo de los españoles ([espanol]); con [solo], solo
  /// ese canal, si le toca y puede.
  Canal? _canalPara(String tipo, double interes, Random r,
      {Set<String> ya = const {}, bool espanol = false, String? solo}) {
    // Lo que ha subido cada uno en los últimos treinta días.
    final int ultimo = videos.fold<int>(0, (a, x) => max(a, x.dia));
    final Map<String, int> recientes = {};
    for (final x in videos) {
      if (x.dia > ultimo - 30) recientes[x.canal] = (recientes[x.canal] ?? 0) + 1;
    }
    final List<Canal> l = [
      for (final id in kCanalesPorTipo[tipo] ?? const <String>[])
        if (!ya.contains(id) && (solo == null || id == solo) && (id != 'spanishmma' || espanol))
          if (_llega(canalDe(id), interes) && (recientes[id] ?? 0) < _topeAlMes(canalDe(id))) canalDe(id),
    ];
    if (l.isEmpty) return null;
    return l[r.nextInt(l.length)];
  }

  /// Cuántos vídeos sube como mucho al mes cada creador, según su ritmo:
  /// son personas, no una redacción, y ninguno sube más que MMARC (4-6).
  int _topeAlMes(Canal c) => min(4, (c.ritmo * 1.5).ceil() + 1);

  bool _llega(Canal c, double interes) {
    final int s = subsDe(c.id);
    if (s >= 1000000) return interes >= 0.3;
    if (s >= 400000) return interes >= 0.16;
    if (s >= 150000) return interes >= 0.07;
    return true;
  }

  /// Lo que dice la miniatura de un tema.
  String _mini(Variador v, TemaDeVideo t) {
    if (t.polemica) return _b(v, 'm.polemica');
    if (t.tipo == 'tuPelea' && !t.gana) return _b(v, 'm.pierde');
    if (t.titulo) return _b(v, t.defensa ? 'm.defensa' : 'm.titulo');
    if (t.sorpresa) return _b(v, 'm.sorpresa');
    if (t.ko) return _b(v, 'm.ko');
    if (t.sub) return _b(v, 'm.sub');
    return _b(v, 'm.dec');
  }

  /// La clave del título para una pelea tuya.
  String _claveTuya(TemaDeVideo t) {
    if (t.titulo && t.gana && t.defensa) return 'v.tuyo.defensa';
    if (t.titulo && t.gana) return 'v.tuyo.titulo';
    if (t.titulo && !t.gana) return 'v.tuyo.pierde_titulo';
    if (!t.gana) return 'v.tuyo.pierde';
    if (t.polemica) return 'v.tuyo.polemica';
    if (t.ko) return 'v.tuyo.ko';
    if (t.sub) return 'v.tuyo.sub';
    return 'v.tuyo.dec';
  }

  /// La clave del título para una pelea del mundo (a gana a b).
  String _claveMundo(TemaDeVideo t) {
    if (t.titulo) return t.defensa ? 'v.mundo.titulo_defensa' : 'v.mundo.titulo_nuevo';
    if (t.sorpresa) return 'v.mundo.sorpresa';
    if (t.ko) return 'v.mundo.ko';
    if (t.sub) return 'v.mundo.sub';
    return 'v.mundo.dec';
  }

  /// Los vídeos de un tema: el título según quién y cómo, el canal según el
  /// tipo de vídeo y el interés.
  List<Video> _videosDelTema(TemaDeVideo t, int cuantos, Variador v, Random r, {required int dia}) {
    final List<Video> hechos = [];
    final Set<String> ya = {};
    final bool tuyo = t.tipo == 'tuPelea' || t.tipo == 'tuPrevia' || t.tipo == 'tuFichaje';
    for (int i = 0; i < cuantos; i++) {
      final String tipo = switch (t.tipo) {
        'tuPrevia' => 'previa',
        'tuFichaje' => i == 0 ? 'reaccion' : 'perfil',
        _ when t.polemica => i == 0 ? 'polemica' : (r.nextBool() ? 'polemica' : 'analisis'),
        _ => i == 0 ? 'reaccion' : (i == 1 ? 'analisis' : (r.nextInt(3) == 0 ? 'polemica' : 'analisis')),
      };
      // Lo de un español, primero en SPANISH MMA.
      final Canal? c = (t.espanol && i == 0
              ? _canalPara(tipo, t.interes, r, ya: ya, espanol: true, solo: 'spanishmma')
              : null) ??
          _canalPara(tipo, t.interes, r, ya: ya) ??
          _canalPara('analisis', t.interes, r, ya: ya);
      if (c == null) break;
      ya.add(c.id);
      final String titulo;
      final String mini;
      final String desc;
      switch (t.tipo) {
        case 'tuPrevia':
          titulo = _b(v, _claveDe(c, 'previa', 'v.tuyo.previa', r), [t.a, t.b, t.liga]);
          mini = _b(v, 'm.previa');
          desc = _b(v, 'd.previa', [t.a, t.b]);
        case 'tuFichaje':
          // Quien vuelve no es «el nuevo»: los títulos de fichaje no le valen.
          final bool vuelve = t.b == kVuelve;
          titulo = _b(v, vuelve ? 'v.tuyo.vuelta' : _claveDe(c, 'fichaje', 'v.tuyo.fichaje', r), [t.a, t.liga]);
          mini = _b(v, vuelve ? 'm.vuelta' : 'm.fichaje');
          desc = _b(v, vuelve ? 'd.vuelta' : 'd.perfil', [t.a, t.liga]);
        case 'tuPelea':
          // El ganador primero en los títulos de los creadores.
          final String propia = _claveDe(c, 'pelea', '', r);
          titulo = propia.isEmpty
              ? _b(v, _claveTuya(t), [t.a, t.b, t.liga])
              : _b(v, propia, t.gana ? [t.a, t.b, t.liga] : [t.b, t.a, t.liga]);
          mini = _mini(v, t);
          desc = _b(v, tipo == 'reaccion' ? 'd.reaccion' : (tipo == 'polemica' ? 'd.polemica' : 'd.analisis'), [t.a, t.b]);
        default:
          titulo = _b(v, _claveDe(c, 'pelea', _claveMundo(t), r), [t.a, t.b, t.liga]);
          mini = _mini(v, t);
          desc = _b(v, tipo == 'reaccion' ? 'd.reaccion' : (tipo == 'polemica' ? 'd.polemica' : 'd.analisis'), [t.a, t.b]);
      }
      hechos.add(_nuevo(c, tipo, titulo, mini, desc,
          protagonista: t.a, rival: t.b == kVuelve ? '' : t.b, interes: t.interes, dia: dia, sobreTi: tuyo, v: v, r: r));
    }
    return hechos;
  }

  Video _deMmarcSobrePelea(TemaDeVideo t, Variador v, Random r, {required int dia}) {
    final Canal c = canalDe(kIdMmarc);
    // El ganador primero: en una derrota tuya, el ganador es el rival.
    final (String g, String p) = t.tipo == 'tuPelea' && !t.gana ? (t.b, t.a) : (t.a, t.b);
    return _nuevo(c, 'analisis', _b(v, 'v.mmarc.pelea', [g, p, t.liga]), _b(v, 'm.mmarc'), _b(v, 'd.analisis', [g, p]),
        protagonista: g, rival: p, interes: max(t.interes, 0.35), dia: dia, sobreTi: t.tipo.startsWith('tu'), v: v, r: r);
  }

  // ── Lo que pasa al momento ─────────────────────────────────────────────

  /// Un tema que no espera al mes: tu pelea, tu previa, tu fichaje y las
  /// peleas por un cinturón. Los demás se guardan para el mes. Devuelve el
  /// vídeo de MMARC, si sube uno (para contarlo en las redes).
  Video? alPasar(TemaDeVideo t, Variador v, Random r) {
    final bool inmediato = t.tipo.startsWith('tu') || (t.titulo && t.interes >= 0.15);
    if (!inmediato) {
      anotar(t);
      return null;
    }
    final double i = t.interes;
    int cuantos;
    if (i < 0.05) {
      cuantos = r.nextInt(10) < 4 ? 1 : 0;
    } else if (i < 0.2) {
      cuantos = 1 + r.nextInt(2);
    } else if (i < 0.5) {
      cuantos = 2 + r.nextInt(2);
    } else {
      cuantos = 3 + r.nextInt(3);
    }
    if (t.tipo == 'tuPrevia' || t.tipo == 'tuFichaje') cuantos = min(cuantos, 2);
    _videosDelTema(t, cuantos, v, r, dia: t.dia);
    Video? deMmarc;
    final bool merece = t.tipo == 'tuPelea' ? i >= 0.25 : (t.titulo && i >= 0.4);
    if (merece && r.nextInt(100) < 55) deMmarc = _deMmarcSobrePelea(t, v, r, dia: t.dia);
    // Lo grande también se queda para el mes: más análisis y la columna.
    if (t.tipo == 'tuPelea' || t.titulo) anotar(t);
    _recortar();
    _ordenar();
    return deMmarc;
  }

  // ── Lo que pasa cada mes ───────────────────────────────────────────────

  /// El mes: los vídeos de lo que pasó, los de siempre (listas, rankings,
  /// historia, técnica, noticias), los de MMARC y el crecimiento de cada
  /// canal. [desde] es el primer día del mes que se cierra.
  MesDeTubo mes(MundoDeVideos m, Variador v, Random r) {
    final int hoy = m.hoy;
    final int desde = diaDeLasCuentas < 0 ? hoy - 30 : diaDeLasCuentas;
    final int antes = videos.length;
    int diaEntre(int a) => (a + 1 + r.nextInt(max(1, hoy - a))).clamp(a, hoy);

    // Lo que ha pasado: lo que más interesa, primero.
    final List<TemaDeVideo> ts = [...temas]..sort((a, b) => b.interes.compareTo(a.interes));
    TemaDeVideo? fuerte;
    for (final t in ts.take(6)) {
      if (t.tipo == 'tuPrevia' || t.tipo == 'tuFichaje') continue;
      fuerte ??= t;
      // Lo que ya tuvo sus reacciones al momento, ahora un análisis más.
      final int n = t.interes >= 0.4 ? 2 : 1;
      _videosDelTema(t, n, v, r, dia: diaEntre(t.dia));
    }
    temas = [];

    // Tú, aunque no hayas peleado: el GOAT, la estrella, la promesa o la crisis.
    final String? yo = m.yo;
    if (yo != null) {
      final double i = m.interesDeTi;
      String? clave;
      String mini = 'm.estrella';
      if (m.yoGoat && r.nextInt(100) < 75) {
        clave = 'v.tuyo.goat';
        mini = 'm.goat';
      } else if (m.yoDerrotasSeguidas >= 2 && r.nextInt(100) < 55) {
        clave = 'v.tuyo.crisis';
        mini = 'm.crisis';
      } else if (m.yoPuesto >= 1 && m.yoPuesto <= 5 && m.yoPrestigio >= 75 && m.yoRacha >= 2 && r.nextInt(100) < 50) {
        clave = 'v.tuyo.estrella';
      } else if (m.yoRacha >= 3 && m.yoPrestigio < 95 && m.yoSeguidores >= 2500 && r.nextInt(100) < 40) {
        clave = 'v.tuyo.prospecto';
        mini = 'm.prospecto';
      }
      if (clave != null) {
        final int veces = clave == 'v.tuyo.goat' ? 1 + r.nextInt(3) : 1;
        final Set<String> ya = {};
        for (int k = 0; k < veces; k++) {
          final Canal? c = _canalPara('perfil', max(i, 0.05), r, ya: ya);
          if (c == null) break;
          ya.add(c.id);
          _nuevo(c, 'perfil', _b(v, _claveDe(c, 'perfil', clave, r), [yo, m.yoLiga, m.ligaGrande]), _b(v, mini), _b(v, 'd.perfil', [yo, m.yoLiga]),
              protagonista: yo, interes: i, dia: diaEntre(desde), sobreTi: true, v: v, r: r);
        }
      }
    }

    // Los cinturones: el campeón y su aspirante.
    final List<(String, String, String, int, int)> cint = [...m.cinturones]..sort((a, b) => b.$5.compareTo(a.$5));
    for (final (camp, asp, liga, _, prestigio) in cint.take(3)) {
      if (camp == yo) continue;
      final double i = interesDePelea(prestigio, titulo: true) * 0.7;
      if (asp.isNotEmpty && r.nextInt(100) < 55) {
        final Canal? c = _canalPara('previa', i, r);
        if (c != null) {
          _nuevo(c, 'previa', _b(v, _claveDe(c, 'previa', 'v.mundo.previa', r), [camp, asp, liga]), _b(v, 'm.previa'),
              _b(v, 'd.previa', [camp, asp]),
              protagonista: camp, rival: asp, interes: i, dia: diaEntre(desde), sobreTi: false, v: v, r: r);
        }
      }
      if (r.nextInt(100) < 30) {
        final Canal? c = _canalPara('perfil', i, r);
        // Este título no es de nadie: quien solo sube lo suyo, no lo hace.
        if (c != null && !kSoloLoSuyo.contains(c.id)) {
          _nuevo(c, 'perfil', _b(v, 'v.mundo.campeon', [camp, liga]), _b(v, 'm.defensa'), _b(v, 'd.perfil', [camp, liga]),
              protagonista: camp, interes: i, dia: diaEntre(desde), sobreTi: false, v: v, r: r);
        }
      }
    }

    // Los de siempre: listas, rankings, noticias, historia, técnica y algún
    // directo, con los nombres de lo que ha pasado este mes.
    final String grande = m.ligaGrande;
    final String ligaRanking = cint.isNotEmpty ? cint.first.$3 : grande;
    for (int k = 0, n = 1 + r.nextInt(2); k < n; k++) {
      _deSiempre(m, ts, 'ranking', 'v.ranking', 'm.ranking', 'd.ranking', 0.3, diaEntre(desde), v, r, liga: ligaRanking);
    }
    for (int k = 0, n = 1 + r.nextInt(3); k < n; k++) {
      _deSiempre(m, ts, 'noticias', 'v.noticias', 'm.noticias', 'd.noticias', 0.28, diaEntre(desde), v, r);
    }
    for (int k = 0, n = 1 + r.nextInt(3); k < n; k++) {
      _deSiempre(m, ts, 'lista', 'v.lista', 'm.lista', 'd.lista', 0.45, diaEntre(desde), v, r);
    }
    if (r.nextInt(100) < 55) _deSiempre(m, ts, 'historia', 'v.historia', 'm.historia', 'd.lista', 0.4, diaEntre(desde), v, r);
    if (r.nextInt(100) < 70) _deSiempre(m, ts, 'tecnica', 'v.tecnica', 'm.tecnica', 'd.tecnica', 0.2, diaEntre(desde), v, r);
    final TemaDeVideo? noche = ts.where((t) => t.titulo).firstOrNull;
    if (noche != null || r.nextInt(100) < 35) {
      _deSiempre(m, ts, 'directo', 'v.directo', 'm.directo', 'd.directo', 0.35, diaEntre(desde), v, r,
          liga: noche?.liga, pareja: noche == null ? null : (noche.a, noche.b));
    }

    // MMARC: de cuatro a seis al mes, el que más sube. Si ha pasado algo
    // gordo, uno va de eso.
    final Canal mmarc = canalDe(kIdMmarc);
    final List<Video> deMmarc = [];
    final int nMmarc = 4 + r.nextInt(3);
    final TemaDeVideo? gordo = ts.where((t) => t.interes >= 0.3 && t.tipo != 'tuPrevia' && t.tipo != 'tuFichaje').firstOrNull;
    for (int k = 0; k < nMmarc; k++) {
      // Repartidos por el mes, uno por semana más o menos.
      final int dia = (desde + ((k + 0.5) * (hoy - desde) / nMmarc).round() + r.nextInt(3) - 1).clamp(desde, hoy);
      if (k == 0 && gordo != null) {
        deMmarc.add(_deMmarcSobrePelea(gordo, v, r, dia: max(dia, gordo.dia)));
      } else if (k == 1 && yo != null && m.interesDeTi >= 0.35 && r.nextInt(100) < 30) {
        deMmarc.add(_nuevo(mmarc, 'perfil', _b(v, 'v.mmarc.tuyo', [yo, m.yoLiga]), _b(v, m.yoGoat ? 'm.goat' : 'm.mmarc'),
            _b(v, 'd.perfil', [yo, m.yoLiga]),
            protagonista: yo, interes: max(0.4, m.interesDeTi), dia: dia, sobreTi: true, v: v, r: r));
      } else {
        deMmarc.add(_deSiempre(m, ts, 'lista', 'v.mmarc.lista', 'm.lista', 'd.lista', 0.5, dia, v, r, canal: mmarc)!);
      }
    }

    _cuentasDelMes(hoy, desde, videos.sublist(antes));
    _recortar();
    _ordenar();
    return MesDeTubo(deMmarc, fuerte);
  }

  /// Los huecos de los vídeos de siempre: la promotora, un número, dos
  /// nombres de lo que ha pasado (o de los cinturones), el mes y el peso.
  /// Con ellos, los títulos de cada mes no son los del anterior.
  List<String> _huecos(MundoDeVideos m, List<TemaDeVideo> ts, Random r, {String? liga, (String, String)? pareja}) {
    const List<String> numeros = ['5', '7', '7', '10', '10', '6', '8', '12', '15'];
    const List<String> meses = [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
    ];
    final List<String> nombres = [
      for (final t in ts.take(8)) ...[t.a, t.b],
      for (final c in m.cinturones) ...[c.$1, c.$2],
    ].where((x) => x.isNotEmpty && x != m.yo).toSet().toList();
    String n1, n2;
    if (pareja != null) {
      (n1, n2) = pareja;
    } else if (nombres.length >= 2) {
      n1 = nombres[r.nextInt(min(nombres.length, 6))];
      final List<String> otros = [for (final x in nombres) if (x != n1) x];
      n2 = otros[r.nextInt(otros.length)];
    } else {
      n1 = nombres.isEmpty ? 'el campeón' : nombres.first;
      n2 = 'el aspirante';
    }
    return [
      liga ?? m.ligaGrande,
      numeros[r.nextInt(numeros.length)],
      n1,
      n2,
      meses[((m.hoy - 1) ~/ 30) % 12],
      m.peso,
    ];
  }

  /// Un vídeo de los de siempre, en un canal que los hace (o en [canal]).
  Video? _deSiempre(MundoDeVideos m, List<TemaDeVideo> ts, String tipo, String clave, String mini, String desc, double interes,
      int dia, Variador v, Random r,
      {String? liga, (String, String)? pareja, Canal? canal, bool contar = true}) {
    final Canal? c = canal ?? _canalPara(tipo, interes, r);
    if (c == null) return null;
    // SPANISH MMA solo habla de españoles: dos de la misma liga si puede.
    if (c.id == 'spanishmma' && m.espanoles.length >= 2) {
      final (String n1, String l1) = m.espanoles[r.nextInt(m.espanoles.length)];
      final List<(String, String)> misma = [for (final e in m.espanoles) if (e.$2 == l1 && e.$1 != n1) e];
      final List<(String, String)> otros = misma.isNotEmpty ? misma : [for (final e in m.espanoles) if (e.$1 != n1) e];
      pareja = (n1, otros[r.nextInt(otros.length)].$1);
      liga = l1;
    }
    final List<String> a = _huecos(m, ts, r, liga: liga, pareja: pareja);
    final String titulo = _b(v, _claveDe(c, tipo, clave, r), a);
    // Si el título nombra a alguien, de eso va el vídeo (para los comentarios
    // y lo que viene a continuación).
    final String prota = titulo.contains(a[2]) ? a[2] : '';
    // Una lista con número lleva su número en la miniatura, la mitad de las
    // veces; nunca otro que el del título.
    final bool conNumero = RegExp('(^|[^0-9])${a[1]}([^0-9]|\$)').hasMatch(titulo);
    final String m2 = conNumero && r.nextBool() ? 'TOP ${a[1]}' : _b(v, mini);
    return _nuevo(c, tipo, titulo, m2, _b(v, desc, a),
        protagonista: prota, rival: prota.isNotEmpty && titulo.contains(a[3]) ? a[3] : '', interes: interes, dia: dia, sobreTi: false, v: v, r: r, contar: contar);
  }

  /// Crecen los canales: los suscriptores con lo que se ha visto este mes, y
  /// las visitas totales con los vídeos nuevos y el catálogo de siempre.
  void _cuentasDelMes(int hoy, int desde, List<Video> nuevos) {
    final Map<String, int> vistas = {};
    for (final x in videos) {
      if (hoy - x.dia > 400) continue;
      final int antes = x.dia >= desde ? 0 : x.visitasA(desde);
      vistas[x.canal] = (vistas[x.canal] ?? 0) + max(0, x.visitasA(hoy) - antes);
    }
    for (final c in kCanales) {
      final int s = subsDe(c.id);
      final int delMes = vistas[c.id] ?? 0;
      // El catálogo de siempre: lo viejo se sigue viendo.
      final int catalogo = (s * 2.2).round();
      visitas[c.id] = visitasDe(c.id) + delMes + catalogo;
      // Uno de cada 250 que ve un vídeo se suscribe; y algo se va.
      final int ganados = (delMes * 0.004 + catalogo * 0.0006).round();
      final int perdidos = (s * 0.002).round();
      suscriptores[c.id] = max(min(1000, c.suscriptores), s + ganados - perdidos);
    }
    diaDeLasCuentas = hoy;
  }

  void _recortar() {
    if (videos.length <= kGuardados) return;
    videos.sort((a, b) => b.dia != a.dia ? b.dia.compareTo(a.dia) : b.numero.compareTo(a.numero));
    videos = videos.sublist(0, kGuardados);
  }

  /// El más reciente primero; el mismo día, el último subido.
  void _ordenar() =>
      videos.sort((a, b) => b.dia != a.dia ? b.dia.compareTo(a.dia) : b.numero.compareTo(a.numero));

  /// Los vídeos con los que se abre la app la primera vez (partidas nuevas y
  /// viejas): dos meses de listas, historia, técnica, previas y los de MMARC.
  /// No cuentan en el total de cada canal, que ya los incluye.
  void sembrar(MundoDeVideos m, Variador v, Random r) {
    if (sembrado) return;
    sembrado = true;
    final int hoy = m.hoy;
    final String grande = m.ligaGrande;
    final Canal mmarc = canalDe(kIdMmarc);
    for (int k = 0; k < 8; k++) {
      _deSiempre(m, const [], 'lista', 'v.mmarc.lista', 'm.lista', 'd.lista', 0.5, hoy - 2 - k * 7 - r.nextInt(3), v, r,
          canal: mmarc, contar: false);
    }
    for (int k = 0; k < 14; k++) {
      final int dia = hoy - 1 - r.nextInt(60);
      final String liga = m.cinturones.isNotEmpty ? m.cinturones.first.$3 : grande;
      final (String tipo, String clave, String mini, String desc, double i) = switch (k % 7) {
        0 || 4 => ('lista', 'v.lista', 'm.lista', 'd.lista', 0.45),
        1 => ('historia', 'v.historia', 'm.historia', 'd.lista', 0.4),
        2 => ('tecnica', 'v.tecnica', 'm.tecnica', 'd.tecnica', 0.2),
        3 || 6 => ('noticias', 'v.noticias', 'm.noticias', 'd.noticias', 0.28),
        _ => ('ranking', 'v.ranking', 'm.ranking', 'd.ranking', 0.3),
      };
      _deSiempre(m, const [], tipo, clave, mini, desc, i, dia, v, r, liga: tipo == 'ranking' ? liga : null, contar: false);
    }
    for (final (camp, asp, liga, _, prestigio) in m.cinturones.take(2)) {
      if (asp.isEmpty || camp == m.yo) continue;
      final double i = interesDePelea(prestigio, titulo: true) * 0.7;
      final Canal? c = _canalPara('previa', i, r);
      if (c == null) continue;
      _nuevo(c, 'previa', _b(v, _claveDe(c, 'previa', 'v.mundo.previa', r), [camp, asp, liga]), _b(v, 'm.previa'),
          _b(v, 'd.previa', [camp, asp]),
          protagonista: camp, rival: asp, interes: i, dia: hoy - 1 - r.nextInt(20), sobreTi: false, v: v, r: r, contar: false);
    }
    // Ningún canal se abre vacío: los que no han salido, con un par de
    // vídeos de los suyos (o una lista, que hacen todos).
    const List<(String, String, String, String, double)> deSiempre = [
      ('lista', 'v.lista', 'm.lista', 'd.lista', 0.45),
      ('historia', 'v.historia', 'm.historia', 'd.lista', 0.4),
      ('tecnica', 'v.tecnica', 'm.tecnica', 'd.tecnica', 0.2),
      ('noticias', 'v.noticias', 'm.noticias', 'd.noticias', 0.28),
      ('ranking', 'v.ranking', 'm.ranking', 'd.ranking', 0.3),
    ];
    for (final c in kCanales) {
      if (c.esMmarc || videos.any((x) => x.canal == c.id)) continue;
      final List<(String, String, String, String, double)> suyos = [
        for (final d in deSiempre)
          if (kCanalesPorTipo[d.$1]?.contains(c.id) ?? false) d,
      ];
      for (int k = 0; k < 2; k++) {
        final (tipo, clave, mini, desc, i) = suyos.isEmpty ? deSiempre.first : suyos[k % suyos.length];
        _deSiempre(m, const [], tipo, clave, mini, desc, i, hoy - 2 - r.nextInt(50), v, r,
            canal: c, liga: tipo == 'ranking' && m.cinturones.isNotEmpty ? m.cinturones.first.$3 : null, contar: false);
      }
    }
    // Si ya eres alguien, ya hay quien habla de ti.
    final String? yo = m.yo;
    if (yo != null && m.interesDeTi >= 0.08) {
      final String clave = m.yoGoat ? 'v.tuyo.goat' : (m.yoPuesto <= 5 && m.yoPrestigio >= 75 ? 'v.tuyo.estrella' : 'v.tuyo.prospecto');
      final Canal? c = _canalPara('perfil', m.interesDeTi, r);
      if (c != null) {
        _nuevo(c, 'perfil', _b(v, _claveDe(c, 'perfil', clave, r), [yo, m.yoLiga, grande]), _b(v, m.yoGoat ? 'm.goat' : 'm.estrella'),
            _b(v, 'd.perfil', [yo, m.yoLiga]),
            protagonista: yo, interes: m.interesDeTi, dia: hoy - 3 - r.nextInt(20), sobreTi: true, v: v, r: r, contar: false);
      }
    }
    diaDeLasCuentas = hoy;
    _ordenar();
    // Lo sembrado no avisa: no es nuevo.
    marcarVistos();
  }

  // ── Guardar ────────────────────────────────────────────────────────────

  Map<String, dynamic> toJson() => {
        's': suscriptores,
        'nv': numVideos,
        'vt': visitas,
        'v': [for (final x in videos) x.toJson()],
        't': [for (final x in temas) x.toJson()],
        'u': suscripciones.toList(),
        if (vistos.isNotEmpty) 'vi': vistos.toList(),
        'c': contador,
        'uv': ultimoVisto,
        'se': sembrado ? 1 : 0,
        'dc': diaDeLasCuentas,
      };

  static Tubo fromJson(Object? raw) {
    final Tubo t = Tubo();
    if (raw is! Map) return t;
    Map<String, int> mapa(Object? m) =>
        m is Map ? {for (final e in m.entries) if (e.value is num) '${e.key}': (e.value as num).toInt()} : {};
    // Solo los canales que siguen: los inventados se quitaron en diciembre de
    // 2026 y una partida de antes aún trae sus vídeos y sus cifras.
    final Set<String> siguen = {for (final c in kCanales) c.id};
    Map<String, int> deLosQueSiguen(Map<String, int> m) => {for (final e in m.entries) if (siguen.contains(e.key)) e.key: e.value};
    t.suscriptores.addAll(deLosQueSiguen(mapa(raw['s'])));
    t.numVideos.addAll(deLosQueSiguen(mapa(raw['nv'])));
    t.visitas.addAll(deLosQueSiguen(mapa(raw['vt'])));
    t.videos = [
      for (final x in (raw['v'] as List?) ?? const [])
        if (x is Map) Video.fromJson(Map<String, dynamic>.from(x)),
    ]..removeWhere((v) => !siguen.contains(v.canal));
    t.temas = [
      for (final x in (raw['t'] as List?) ?? const [])
        if (x is Map) TemaDeVideo.fromJson(Map<String, dynamic>.from(x)),
    ];
    t.suscripciones = {for (final x in (raw['u'] as List?) ?? const []) if (siguen.contains('$x')) '$x'};
    t.vistos = {for (final x in (raw['vi'] as List?) ?? const []) if (x is num) x.toInt()};
    t.contador = (raw['c'] as num?)?.toInt() ?? t.videos.fold<int>(0, (a, x) => max(a, x.numero));
    t.ultimoVisto = (raw['uv'] as num?)?.toInt() ?? t.contador;
    t.sembrado = (raw['se'] as num? ?? 0) == 1;
    t.diaDeLasCuentas = (raw['dc'] as num?)?.toInt() ?? -1;
    return t;
  }
}

// ── LO QUE SE CALCULA AL ABRIR UN VÍDEO ────────────────────────────────────

/// Un comentario: quién, qué, cuántos me gusta y hace cuántos días.
typedef Comentario = ({String autor, String texto, int meGusta, int dias, bool fijado});

/// La @ con la que comenta Alexandre Zurawski (la de su cuenta).
const String kComentaristaZurawski = '@eldiammante';

const List<String> _comentaristas = [
  '@raulgarcia_mma', '@sergio.octogono', '@laurapena', '@kikefighter', '@dani_jaula', '@mariobjj', '@pabloruiz88',
  '@anallorente', '@javiko', '@toni_grappler', '@ruben.jiujitsu', '@beamorales', '@elnegro_mma', '@luciaboxeo',
  '@nachokombat', '@cris_wrestling', '@manu.patadas', '@ivan_ko', '@sofi.mma', '@alvaro.cage', '@hugo_guardia',
  '@marta.lucha', '@diegoct', '@pau_sparring', '@juanma.fight', '@elprofe_mma', '@noe.palancas', '@gonzalo_ufa',
];

/// Los comentarios de un vídeo: siempre los mismos para el mismo vídeo
/// (salen de su semilla) y sin repetir frase en el mismo vídeo.
List<Comentario> comentariosDe(Video x, int hoy, {int cuantos = 6}) {
  final Random r = Random(x.semilla);
  final Variador v = Variador.suelto(r);
  final String prota = x.protagonista.isEmpty ? 'este' : x.protagonista;
  final int dias = max(0, hoy - x.dia);
  final int megustas = max(4, x.meGustaA(hoy) ~/ 40);
  final List<String> autores = [..._comentaristas]..shuffle(r);
  // Alexandre Zurawski, aficionado real con su permiso (lib/creadores.dart),
  // comenta en uno de cada tres vídeos, con lo suyo.
  final int zurawski = r.nextInt(3) == 0 ? 1 + r.nextInt(max(1, cuantos - 1)) : -1;
  // Los creadores tienen comentarios que les hablan a ellos (`c.<canal>`).
  final String suyos = 'c.${x.canal}';
  final bool conSuyos = kBancoVideos[suyos]?.isNotEmpty ?? false;
  final List<Comentario> l = [];
  for (int i = 0; i < cuantos; i++) {
    final bool esZurawski = i == zurawski;
    final String clave = esZurawski
        ? 'c.zurawski'
        : conSuyos && i.isEven
            ? suyos
            : (x.sobreTi && i % 3 == 1 ? 'c.tuyo' : 'c.general');
    final String texto = fraseDeBanco(v, kBancoVideos, kBancoVideosHuecos, clave, [prota]);
    l.add((
      autor: esZurawski ? kComentaristaZurawski : autores[i % autores.length],
      texto: texto,
      meGusta: (megustas / (1 + i * 0.9) * (0.6 + r.nextDouble() * 0.8)).round(),
      dias: (dias * r.nextDouble()).floor(),
      fijado: false,
    ));
  }
  l.sort((a, b) => b.meGusta.compareTo(a.meGusta));
  return l;
}

/// Los capítulos de un vídeo, según su tipo y su duración.
List<(int, String)> capitulosDe(Video x) {
  if (x.directo || x.segundos < 300) return const [];
  final List<String> partes = switch (x.tipo) {
    'lista' => ['Introducción', 'Menciones de honor', 'El número uno', 'Conclusión'],
    'historia' => ['Introducción', 'El contexto', 'El momento decisivo', 'Conclusión'],
    'previa' => ['Introducción', 'Los números', 'Las claves', 'Mi pronóstico'],
    'ranking' => ['Introducción', 'Los números', 'El número uno', 'Conclusión'],
    'noticias' => ['Introducción', 'Las claves', 'Lo que viene ahora'],
    'tecnica' => ['Introducción', 'Las claves', 'Conclusión'],
    _ => ['Introducción', 'El contexto', 'Asalto por asalto', 'El momento decisivo', 'Lo que viene ahora'],
  };
  final Random r = Random(x.semilla ^ 0x5bd1);
  final List<(int, String)> l = [(0, partes.first)];
  for (int i = 1; i < partes.length; i++) {
    final double base = i / partes.length;
    final int s = (x.segundos * (base + (r.nextDouble() - 0.5) * 0.08)).round().clamp(l.last.$1 + 30, x.segundos - 20);
    l.add((s, partes[i]));
  }
  return l;
}

// ── CIFRAS COMO LAS ENSEÑA UNA APP DE VÍDEOS ───────────────────────────────

/// 845, 12 K, 165 K, 1,2 M.
String cifraDeVideo(int n) {
  if (n < 1000) return '$n';
  if (n < 10000) return '${(n / 1000).toStringAsFixed(1).replaceAll('.', ',').replaceAll(',0', '')} K';
  if (n < 1000000) return '${n ~/ 1000} K';
  if (n < 10000000) return '${(n / 1000000).toStringAsFixed(1).replaceAll('.', ',').replaceAll(',0', '')} M';
  return '${n ~/ 1000000} M';
}

/// 24.781.972.
String cifraConPuntos(int n) {
  final String s = '$n';
  final StringBuffer b = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return b.toString();
}

/// 9:05, 1:02:33.
String duracionDeVideo(int s) {
  final int h = s ~/ 3600, m = (s % 3600) ~/ 60, x = s % 60;
  final String ss = x.toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$ss' : '$m:$ss';
}

/// "hace 3 días", "hace 2 semanas"... en español; se traduce al pintar.
String haceCuanto(int dias) {
  if (dias <= 0) return 'hace un momento';
  if (dias == 1) return 'hace 1 día';
  if (dias < 7) return 'hace $dias días';
  if (dias < 14) return 'hace 1 semana';
  if (dias < 30) return 'hace ${dias ~/ 7} semanas';
  if (dias < 60) return 'hace 1 mes';
  if (dias < 365) return 'hace ${dias ~/ 30} meses';
  if (dias < 730) return 'hace 1 año';
  return 'hace ${dias ~/ 365} años';
}

/// Cuánto interesa un peleador con [seguidores] en una promotora de
/// [prestigio]: un regional con cinco mil, casi nada; una estrella de la
/// grande, más que cualquier pelea.
double interesDeSeguidores(int seguidores, int prestigio) {
  final double base = sqrt(seguidores / 1500000).clamp(0.02, 1.3);
  return base * (prestigio >= 95 ? 1.15 : (prestigio >= 75 ? 1.0 : 0.85));
}
