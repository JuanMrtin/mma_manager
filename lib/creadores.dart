// Los creadores de contenido de MMA que salen en el juego con su nombre, su
// foto y sus cifras: son reales y han dado su permiso (el jugador, diciembre
// de 2026). Son la única excepción a "ni un nombre real" (CLAUDE.md, regla 12)
// junto a MMARC, que va aquí con ellos.
//
// Dónde sale cada uno:
//   - Tubo: su canal (lib/videos.dart, `kCanales`), con su foto y su cabecera.
//   - Redes: su cuenta de X; dan las noticias, los hilos y las exclusivas.
//   - Prensa: firman las piezas de los medios (lib/medios.dart).
//   - Plátano (cuenta parodia de X), como los demás: lo pidió el jugador el
//     11 de diciembre de 2026, con la foto y la cabecera que retocó él (sin
//     marca, también en el nombre). No tiene canal de verdad: el de Tubo es
//     pequeño y sus cifras, inventadas.
//   - SPANISH MMA (@spanish_mma), la cuenta de información del MMA español:
//     la pidió el jugador el 15 de diciembre de 2026, con su calavera en llamas
//     y la cabecera negra. Habla sobre todo de los españoles (resultados,
//     rankings) y firma en la prensa lo que va de ellos. Su canal de Tubo es
//     pequeño y sus cifras, inventadas (tiene 33,6 mil en Instagram).
//   - Alexandre Zurawski, solo en Redes y en los comentarios de Tubo, como
//     aficionado.
//   - UFACombis (en X, @UFCombis; en el juego, con la A de la promotora): lo
//     pidió el jugador el 17 de diciembre de 2026, con su serpiente de foto y
//     la cabecera del cinturón (borradas las siglas de verdad). Solo en Redes y
//     en Tubo, y solo con su opinión: en X también publica de apuestas, y eso
//     en el juego no sale nunca (CLAUDE.md, regla 14). No firma en la prensa
//     (`prensa: false`; el jugador lo repitió el 23 de diciembre). Escribe en mayúsculas, con ✅ y «EVENTAZO #LIGA». No
//     tiene canal de verdad: el de Tubo es pequeño y sus cifras, inventadas.
//   - Gonzalo Campos (@campos_gon), periodista y comentarista: lo pidió el
//     jugador el 17 de diciembre de 2026, en Prensa, Redes y Tubo. Su canal
//     (17,4 mil) es el de verdad; sus títulos imitan los del programa que
//     presenta (mayúsculas en lo que importa, «PREVIA … - …», «¡…!», «REVIEW»,
//     «EXPLICADO»), sin nombrar el programa ni sus marcas. Es el periodista
//     del juego: te escribe para las exclusivas, pregunta en la rueda de prensa
//     y firma crónicas, previas, fichajes y breves.
//   - Desde La Jaula MMA (Alberto, @desdelajaulamma) y El Rookie de las MMA
//     (@RageCageBossMMA): los pidió el jugador el 23 de diciembre de 2026, con
//     sus capturas. Alberto, en Redes y en Tubo (con un canal inventado): dice en
//     su perfil que no es periodista y no firma en la prensa. El Rookie, solo en
//     Redes (el jugador: «solo en redes»): ni canal ni prensa. La cabecera de Alberto es la
//     suya sin los dos peleadores ni la marca del guante. La foto y la cabecera
//     de El Rookie son dibujos hechos para el juego (el jugador pidió otra
//     foto: la suya era una cara).
//   - David, A Sobre Limpio (@asobrelimpio): lo pidió el jugador el 17 de
//     diciembre de 2026, en Redes y en Tubo (no firma en la prensa). Abre
//     sobres de cartas de MMA, enseña su colección, busca cambiar repetidas y
//     opina de las actuaciones («BRUTAL …🙌», «lo siento por …, pero voy con
//     …»). Su foto y su cabecera son las suyas, sin el nombre de la promotora
//     de verdad ni el de ninguna marca de cartas. No tiene canal de verdad:
//     el de Tubo es pequeño y sus cifras, inventadas. Más adelante tendrá un
//     evento de cartas entre semana (el jugador, 17 de diciembre de 2026).
// Pidió también que en las redes y en la prensa no haya cuentas inventadas:
// los medios y las cuentas de antes (La Jaula, Álex Herrera...) llevan a uno
// de estos (`kAliasDeMedio`, `creadorDeCuenta`). Solo se inventan los que
// comentan en Tubo.
//
// Las fotos salen de sus perfiles (assets/canales/<id>_foto.webp, 384 px);
// donde se veía una marca (una camiseta, un guante), está borrada. La de
// MMARC es la que mandó el jugador, tal cual: lo pidió así.

class Creador {
  final String id;

  /// Su nombre en X, tal cual lo tiene.
  final String nombreX;
  final String handleX;
  final int seguidoresX;

  /// Cómo firma en la prensa y cómo se llama su medio.
  final String firma;
  final String medio;

  /// diario | revista | web | opinion | agencia | aficionado
  final String tipo;

  /// Su canal en Tubo (`kCanales`), si tiene.
  final String? canal;
  final String foto;

  /// La cabecera de su canal, si tiene canal.
  final String? cabecera;
  final int color;

  /// Si firma en la prensa. UFACombis, A Sobre Limpio, Desde La Jaula y El Rookie
  /// no.
  final bool prensa;

  const Creador(this.id, this.nombreX, this.handleX, this.seguidoresX,
      {required this.firma,
      required this.medio,
      required this.tipo,
      required this.foto,
      required this.color,
      this.canal,
      this.cabecera,
      this.prensa = true});

  bool get tieneMedio => tipo != 'aficionado' && prensa;
}

const String kCreadorMmarc = 'mmarc';

/// La cuenta del MMA español: cuenta los resultados y los rankings de los
/// españoles y firma sus noticias.
const String kCreadorSpanishMma = 'spanishmma';

/// Sus cifras en X el 11 de diciembre de 2026 (las de Tubo, en `kCanales`).
const List<Creador> kCreadores = [
  Creador(kCreadorMmarc, 'MMARC', '@marcmma_', 10280,
      firma: 'MMARC',
      medio: 'MMARC',
      tipo: 'opinion',
      canal: 'mmarc',
      foto: 'assets/canales/mmarc_foto.webp',
      cabecera: 'assets/canales/mmarc_cabecera.jpg',
      color: 0xFFE10600),
  Creador('sinlimites', 'Cristian', '@MMASINLIMITES', 20695,
      firma: 'Cristian',
      medio: 'MMA Sin Límites',
      tipo: 'opinion',
      canal: 'sinlimites',
      foto: 'assets/canales/sinlimites_foto.webp',
      cabecera: 'assets/canales/sinlimites_cabecera.webp',
      color: 0xFFE53935),
  Creador('diegoortiz', 'Diego Ortiz MMA Español', '@MatadorDeMMA', 202,
      firma: 'Diego Ortiz',
      medio: 'MMA con Diego Ortiz',
      tipo: 'revista',
      canal: 'diegoortiz',
      foto: 'assets/canales/diegoortiz_foto.webp',
      cabecera: 'assets/canales/diegoortiz_cabecera.webp',
      color: 0xFFC62828),
  Creador('cesaralonso', 'Cesar Alonso MMA', '@CesarAlonsoM', 4028,
      firma: 'Cesar Alonso',
      medio: 'Cesar Alonso Fight',
      tipo: 'web',
      canal: 'cesaralonso',
      foto: 'assets/canales/cesaralonso_foto.webp',
      cabecera: 'assets/canales/cesaralonso_cabecera.webp',
      color: 0xFF4FC3F7),
  Creador('luisrodriguez', 'Luis Rodríguez MMA', '@luisrguez_mma', 1083,
      firma: 'Luis Rodríguez',
      medio: 'Luis Rodríguez MMA',
      tipo: 'diario',
      canal: 'luisrodriguez',
      foto: 'assets/canales/luisrodriguez_foto.webp',
      cabecera: 'assets/canales/luisrodriguez_cabecera.webp',
      color: 0xFFF5C518),
  Creador('doberdan', 'El_doberdan', '@eldoberdanMMA', 1385,
      firma: 'El_doberdan',
      medio: 'Doberdan MMA',
      tipo: 'agencia',
      canal: 'doberdan',
      foto: 'assets/canales/doberdan_foto.webp',
      cabecera: 'assets/canales/doberdan_cabecera.webp',
      color: 0xFFD84315),
  Creador('platano', 'Plátano 🍌', '@Platano', 3497,
      firma: 'Plátano',
      medio: 'Plátano',
      tipo: 'opinion',
      canal: 'platano',
      foto: 'assets/canales/platano_foto.webp',
      cabecera: 'assets/canales/platano_cabecera.webp',
      color: 0xFFF2C230),
  Creador(kCreadorSpanishMma, 'SPANISH MMA', '@spanish_mma', 2185,
      firma: 'SPANISH MMA',
      medio: 'SPANISH MMA',
      tipo: 'agencia',
      canal: kCreadorSpanishMma,
      foto: 'assets/canales/spanishmma_foto.webp',
      cabecera: 'assets/canales/spanishmma_cabecera.webp',
      color: 0xFFD32F2F),
  // Sus cifras en X el 17 de diciembre de 2026.
  Creador('ufacombis', 'UFACombis', '@UFACombis', 1293,
      firma: 'UFACombis',
      medio: 'UFACombis',
      tipo: 'opinion',
      canal: 'ufacombis',
      prensa: false,
      foto: 'assets/canales/ufacombis_foto.webp',
      cabecera: 'assets/canales/ufacombis_cabecera.webp',
      color: 0xFFD3202A),
  Creador('gonzalocampos', 'Gonzalo Campos MMA', '@campos_gon', 21500,
      firma: 'Gonzalo Campos',
      medio: 'Gonzalo Campos MMA',
      tipo: 'diario',
      canal: 'gonzalocampos',
      foto: 'assets/canales/gonzalocampos_foto.webp',
      cabecera: 'assets/canales/gonzalocampos_cabecera.webp',
      color: 0xFF1E88E5),
  Creador('asobrelimpio', 'David', '@asobrelimpio', 5,
      firma: 'David',
      medio: 'A Sobre Limpio',
      tipo: 'opinion',
      canal: 'asobrelimpio',
      prensa: false,
      foto: 'assets/canales/asobrelimpio_foto.webp',
      cabecera: 'assets/canales/asobrelimpio_cabecera.webp',
      color: 0xFFFF6A13),
  // Sus cifras en X el 23 de diciembre de 2026.
  Creador('desdelajaula', 'Desde La Jaula MMA | Alberto', '@desdelajaulamma', 1630,
      firma: 'Alberto',
      medio: 'Desde La Jaula MMA',
      tipo: 'opinion',
      canal: 'desdelajaula',
      prensa: false,
      foto: 'assets/canales/desdelajaula_foto.webp',
      cabecera: 'assets/canales/desdelajaula_cabecera.webp',
      color: 0xFF2F9BFF),
  Creador('elrookie', 'EL ROOKIE DE LAS MMA EN RRSS', '@RageCageBossMMA', 39,
      firma: 'El Rookie',
      medio: 'El Rookie de las MMA',
      tipo: 'opinion',
      prensa: false,
      foto: 'assets/canales/elrookie_foto.webp',
      cabecera: 'assets/canales/elrookie_cabecera.webp',
      color: 0xFF2FBF8F),
  Creador('zurawski', 'Alexandre Zurawski', '@eldiammante', 580,
      firma: 'Alexandre Zurawski',
      medio: '',
      tipo: 'aficionado',
      foto: 'assets/canales/zurawski_foto.webp',
      color: 0xFF7E57C2),
];

Creador? creadorDe(String id) => kCreadores.where((c) => c.id == id).firstOrNull;

/// El creador de un canal de Tubo.
Creador? creadorDelCanal(String canal) => kCreadores.where((c) => c.canal == canal).firstOrNull;

/// Los medios inventados de antes y a quién llevan ahora: las noticias
/// guardadas y las que siguen pidiendo esos medios salen con su firma.
const Map<String, String> kAliasDeMedio = {
  'ultimahora': 'doberdan',
  'lajaula': 'luisrodriguez',
  'octagono': 'diegoortiz',
  'cuerpo': 'cesaralonso',
  'golpebajo': 'sinlimites',
  'datos': 'sinlimites',
  'cagereport': 'luisrodriguez',
  'arena': 'doberdan',
  'local': 'diegoortiz',
};

/// Las cuentas de X de antes (medios, el periodista, el pódcast, el analista)
/// y la de MMARC que se puso a ojo: las publicaciones guardadas con ellas
/// salen ahora con su creador.
const Map<String, String> _kHandlesDeAntes = {
  '@ultimahoramma': 'doberdan',
  '@lajauladiario': 'luisrodriguez',
  '@revistaoctagono': 'diegoortiz',
  '@cuerpoacuerpo': 'cesaralonso',
  '@golpebajo_mma': 'sinlimites',
  '@recordmma': 'sinlimites',
  '@cagereport': 'luisrodriguez',
  '@arenatv_mma': 'doberdan',
  '@cronicalocal': 'diegoortiz',
  '@mmarctw': kCreadorMmarc,
  '@alexherrera_mma': 'luisrodriguez',
  '@elvestuariopod': 'doberdan',
  '@crismontero_analiza': 'sinlimites',
};

/// Cada creador por su @ en minúsculas. Hecho una vez: se pregunta miles de
/// veces por avance.
final Map<String, Creador> _porHandle = {for (final c in kCreadores.reversed) c.handleX.toLowerCase(): c};

/// Quién escribe una publicación de las redes, por su @ o por su nombre (el
/// aficionado lleva una @ hecha de su nombre).
Creador? creadorDeCuenta(String autor, String handle) {
  final String h = handle.toLowerCase();
  final Creador? suyo = _porHandle[h];
  if (suyo != null) return suyo;
  final String? antes = _kHandlesDeAntes[h];
  if (antes != null) return creadorDe(antes);
  for (final c in kCreadores) {
    if (c.nombreX == autor || (c.tieneMedio && c.medio == autor)) return c;
  }
  return null;
}

/// El creador que firma con [firma] (también por su nombre de X: las
/// exclusivas las firma el periodista con el nombre de su cuenta).
Creador? creadorDeFirma(String firma) =>
    kCreadores.where((c) => c.tieneMedio && (c.firma == firma || c.nombreX == firma)).firstOrNull;
