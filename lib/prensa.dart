// La prensa: noticias de verdad sobre tu carrera, como en BeStar Football. El
// jugador (noviembre de 2026): "mejores noticias de prensa, como en BeStar".
// Antes eran frases sueltas en una lista.
//
// Cada noticia la publica un medio (medios.dart) y la firma un periodista;
// lleva importancia (de breve a histórica), antetítulo, titular, entradilla,
// cuerpo, cifras reales de la pelea y lo que dicen otros medios. Aquí solo
// vive el modelo y quien redacta (sin UI); `Manager` decide cuándo se publica
// y la app Prensa del móvil la enseña.
import 'dart:math';

import 'medios.dart';
import 'prensa_banco.dart';
import 'prensa_claves.dart';
import 'variador.dart';

/// Lo que opina otro medio de la misma historia.
class ReaccionMedio {
  final String medio;
  final String linea;

  /// -1 en contra, 0 matiza, 1 a favor.
  final int postura;
  const ReaccionMedio(this.medio, this.linea, [this.postura = 0]);

  List<Object> toRow() => [medio, linea, postura];
  factory ReaccionMedio.fromRow(List<dynamic> r) =>
      ReaccionMedio(r[0] as String, r[1] as String, (r.length > 2 ? r[2] : 0) as int);
}

class Noticia {
  /// Orden de publicación: dice cuáles son nuevas.
  final int numero;

  /// Quién la publica; se puede cambiar antes de publicarla (lo que va de
  /// los españoles lo firma SPANISH MMA, `Manager._publicar`).
  String medio;
  String firma;

  /// cronica | previa | fichaje | breve
  final String tipo;

  /// 1 breve, 2 noticia, 3 destacada, 4 importante, 5 histórica.
  final int importancia;
  final String antetitulo;
  final String titular;
  final String entradilla;
  final String cuerpo;

  /// Cifras de apoyo: [etiqueta, valor]. Solo datos reales.
  final List<List<String>> cifras;
  final List<ReaccionMedio> reacciones;
  final int dia;
  final int mes;
  final int ano;
  bool leida;

  /// De quién va, para la foto: el que gana primero y, si son dos, el otro.
  /// Vacío en las noticias de antes (la foto sale entonces del titular).
  final List<String> quien;

  Noticia({
    required this.numero,
    required this.medio,
    required this.firma,
    required this.tipo,
    required this.importancia,
    required this.titular,
    required this.dia,
    required int mes,
    required int ano,
    this.antetitulo = '',
    this.entradilla = '',
    this.cuerpo = '',
    List<List<String>>? cifras,
    List<ReaccionMedio>? reacciones,
    this.leida = false,
    this.quien = const [],
  })  : // Lo que sale al pasar de diciembre a enero llega como mes 13.
        mes = mes > 12 ? mes - 12 : mes,
        ano = mes > 12 ? ano + 1 : ano,
        cifras = cifras ?? [],
        reacciones = reacciones ?? [];

  String get fecha => '$dia ${kMesesCortos[(mes - 1).clamp(0, 11)]} $ano';

  Map<String, dynamic> toJson() => {
        'n': numero,
        'm': medio,
        'f': firma,
        't': tipo,
        'i': importancia,
        if (antetitulo.isNotEmpty) 'a': antetitulo,
        'h': titular,
        if (entradilla.isNotEmpty) 'e': entradilla,
        if (cuerpo.isNotEmpty) 'c': cuerpo,
        if (cifras.isNotEmpty) 'ci': cifras,
        if (reacciones.isNotEmpty) 'r': [for (final r in reacciones) r.toRow()],
        'd': [dia, mes, ano],
        if (leida) 'l': 1,
        if (quien.isNotEmpty) 'q': quien,
      };

  factory Noticia.fromJson(Map<String, dynamic> j) {
    final List<dynamic> d = (j['d'] as List?) ?? const [1, 1, 2026];
    return Noticia(
      numero: j['n'] as int? ?? 0,
      medio: j['m'] as String? ?? 'ultimahora',
      firma: j['f'] as String? ?? 'Redacción',
      tipo: j['t'] as String? ?? 'breve',
      importancia: j['i'] as int? ?? 1,
      antetitulo: j['a'] as String? ?? '',
      titular: j['h'] as String? ?? '',
      entradilla: j['e'] as String? ?? '',
      cuerpo: j['c'] as String? ?? '',
      cifras: (j['ci'] as List?)?.map((e) => (e as List).map((x) => '$x').toList()).toList(),
      reacciones: (j['r'] as List?)?.map((e) => ReaccionMedio.fromRow(e as List)).toList(),
      dia: d[0] as int,
      mes: d[1] as int,
      ano: d[2] as int,
      leida: (j['l'] as int? ?? 0) == 1,
      quien: [for (final x in (j['q'] as List?) ?? const []) '$x'],
    );
  }
}

const List<String> kMesesCortos = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];

String etiquetaImportancia(int i) => switch (i) {
      5 => 'HISTÓRICA',
      4 => 'IMPORTANTE',
      3 => 'DESTACADA',
      2 => 'NOTICIA',
      _ => 'BREVE',
    };

/// Cuántas noticias guarda el archivo: las grandes se quedan más.
const int kNoticiasEnArchivo = 60;

/// Recorta el archivo: primero se van las breves viejas, después las demás.
void recortarArchivo(List<Noticia> noticias) {
  while (noticias.length > kNoticiasEnArchivo) {
    final int i = noticias.lastIndexWhere((n) => n.importancia <= 2);
    noticias.removeAt(i >= 0 ? i : noticias.length - 1);
  }
}

// ── Lo que hace falta saber de una pelea para contarla ─────────────────────

class DatosPelea {
  final String yo;
  final String rival;
  final bool gana;
  final bool empate;

  /// KO, TKO, SUB, UD, SD, MD, DQ, NC...
  final String metodo;
  final int asalto;

  /// Segundos del asalto en que acabó (0 si llegó a los puntos).
  final int segundo;
  final String liga;
  final int prestigio;
  final bool porTitulo;

  /// Antes de la pelea: 0 campeón, 1-15 en el ranking, 99 sin ranking.
  final int puestoAntes;
  final int puestoDespues;
  final String recordYo;
  final String recordRival;
  final int racha;

  /// El rival era claramente mejor (sorpresa si gana el jugador).
  final bool sorpresa;
  final String bono;
  final int seguidoresGanados;
  final bool polemica;

  const DatosPelea({
    required this.yo,
    required this.rival,
    required this.gana,
    required this.empate,
    required this.metodo,
    required this.asalto,
    required this.liga,
    required this.prestigio,
    required this.porTitulo,
    required this.puestoAntes,
    required this.puestoDespues,
    required this.recordYo,
    required this.recordRival,
    required this.racha,
    this.segundo = 0,
    this.sorpresa = false,
    this.bono = '',
    this.seguidoresGanados = 0,
    this.polemica = false,
  });

  // El motor escribe "KO", "TKO (Cortes)", "TKO (Toalla)", "SUB", "DEC"...;
  // los tests y la base, "KO/TKO", "UD", "SD".
  bool get ko => metodo.toUpperCase().contains('KO') && !sumision;
  bool get sumision => metodo.toUpperCase().contains('SUB');
  bool get decision => const ['DEC', 'UD', 'SD', 'MD'].contains(metodo.toUpperCase()) || metodo.toUpperCase().startsWith('DEC');
  bool get ganaTitulo => porTitulo && gana && puestoAntes != 0;
  bool get defiende => porTitulo && gana && puestoAntes == 0;
  bool get pierdeTitulo => porTitulo && !gana && !empate && puestoAntes == 0;
}

T _uno<T>(Random r, List<T> l) => l[r.nextInt(l.length)];

String _ordinal(int n) => '$nº';

String _metodoLargo(DatosPelea d) => switch (d.metodo.toUpperCase()) {
      'KO' || 'KO/TKO' => 'KO',
      'UD' => 'decisión unánime',
      'SD' => 'decisión dividida',
      'MD' => 'decisión mayoritaria',
      'DQ' => 'descalificación',
      final String x when x.startsWith('TKO') => 'KO técnico',
      _ when d.sumision => 'sumisión',
      _ when d.decision => 'decisión',
      _ => d.metodo,
    };

String _cuando(DatosPelea d) {
  if (d.decision) return 'tras los ${d.asalto} asaltos';
  if (d.segundo > 0) {
    final int m = d.segundo ~/ 60, s = d.segundo % 60;
    return 'en el ${_ordinal(d.asalto)} asalto ($m:${s.toString().padLeft(2, '0')})';
  }
  return 'en el ${_ordinal(d.asalto)} asalto';
}

String _puesto(int p) => p == 0 ? 'campeón' : (p <= 15 ? 'número $p' : 'sin ranking');

/// Importancia de una pelea: la liga, el cinturón y lo que tenga de especial.
int importanciaDePelea(DatosPelea d) {
  int i = d.prestigio >= 95 ? 3 : (d.prestigio >= 48 ? 2 : (d.prestigio >= 20 ? 2 : 1));
  if (d.porTitulo) i += 2;
  if (d.gana && d.sorpresa) i += 1;
  if (d.gana && d.ko && d.asalto == 1 && d.prestigio >= 48) i += 1;
  return i.clamp(1, 5);
}

/// Una frase del banco de la prensa, sin repetir las últimas.
String _b(Variador v, String clave, [List<String> args = const []]) =>
    fraseDeBanco(v, kBancoPrensa, kBancoPrensaHuecos, clave, args);

/// La crónica de tu pelea, en el medio que toca: la UFA y los títulos los
/// cuenta el diario grande; lo regional, la web o el periódico local.
///
/// Se arma con piezas de muchos bancos (titular, apertura, desarrollo,
/// declaraciones, ambiente y lo que viene) y el [Variador] no repite las que
/// ha usado hace poco: el jugador pidió que "no sean repetitivas".
Noticia cronicaDePelea(DatosPelea d, Random r,
    {required int numero, required int dia, required int mes, required int ano, Variador? v}) {
  v ??= Variador.suelto(r);
  final int imp = importanciaDePelea(d);
  final String medioId = imp >= 4
      ? _uno(r, ['lajaula', 'arena', 'gonzalocampos'])
      : d.prestigio >= 48
          ? _uno(r, ['lajaula', 'cuerpo', 'octagono', 'gonzalocampos'])
          : _uno(r, ['cuerpo', 'local', 'gonzalocampos']);
  final Medio medio = medioDe(medioId);
  final String yo = d.yo, rival = d.rival, liga = d.liga;
  final List<String> a = [yo, rival, liga, _cuando(d), _metodoLargo(d)];

  final String ante;
  final String claveTitular;
  if (d.empate) {
    ante = 'EMPATE';
    claveTitular = 'cronica.titular.empate';
  } else if (d.ganaTitulo) {
    ante = d.prestigio >= 95 ? 'HISTÓRICO' : '¡NUEVO CAMPEÓN!';
    claveTitular = 'cronica.titular.titulo';
  } else if (d.defiende) {
    ante = 'DEFENSA DEL TÍTULO';
    claveTitular = 'cronica.titular.defensa';
  } else if (d.pierdeTitulo) {
    ante = 'CAMBIO DE CAMPEÓN';
    claveTitular = 'cronica.titular.pierde_titulo';
  } else if (d.gana && d.sorpresa && r.nextBool()) {
    ante = 'SORPRESA';
    claveTitular = 'cronica.titular.sorpresa';
  } else if (d.gana && d.ko) {
    ante = d.sorpresa ? 'SORPRESA' : 'KO';
    claveTitular = 'cronica.titular.ko';
  } else if (d.gana && d.sumision) {
    ante = d.sorpresa ? 'SORPRESA' : 'SUMISIÓN';
    claveTitular = 'cronica.titular.sub';
  } else if (d.gana) {
    ante = d.metodo == 'SD' ? 'DECISIÓN DIVIDIDA' : (d.sorpresa ? 'SORPRESA' : 'A LOS PUNTOS');
    claveTitular = d.metodo == 'SD' ? 'cronica.titular.split' : 'cronica.titular.dec';
  } else {
    ante = 'DERROTA';
    claveTitular = 'cronica.titular.derrota';
  }
  final String titular = _b(v, claveTitular, a);

  // Entradilla: el récord y lo que cambia.
  final String entradilla = d.empate
      ? '$yo se queda en ${d.recordYo} y $rival, en ${d.recordRival}. Ninguno de los dos sale contento.'
      : d.gana
          ? '${d.racha >= 2 ? 'Es su ${d.racha}ª victoria seguida' : 'Vuelve a ganar'} y deja su récord en ${d.recordYo}. '
              '$rival se queda en ${d.recordRival}.'
          : '$yo se queda en ${d.recordYo}. $rival suma y llega a ${d.recordRival}.';

  // El cuerpo: qué pasó, cómo, lo que dijeron, qué significa y qué viene.
  final List<String> p = [];
  if (d.empate) {
    p.add(_b(v, 'cronica.desarrollo.empate', a));
  } else {
    p.add(_b(v, d.gana ? 'cronica.abre.gana' : 'cronica.abre.pierde', a));
    final String desarrollo = d.gana
        ? (d.ko ? 'cronica.desarrollo.ko' : (d.sumision ? 'cronica.desarrollo.sub' : 'cronica.desarrollo.dec'))
        : 'cronica.desarrollo.derrota';
    p.add(_b(v, desarrollo, a));
    if (imp >= 3 && r.nextBool()) p.add(_b(v, desarrollo, a));
    p.add(_b(v, d.gana ? 'cronica.cita.gana' : 'cronica.cita.pierde', a));
    if (r.nextInt(3) > 0) p.add(_b(v, d.gana ? 'cronica.cita.rival' : 'cronica.cita.rival_gana', a));
  }
  if (r.nextInt(5) < 3) p.add(_b(v, 'cronica.ambiente', a));
  // Lo que significa.
  if (d.ganaTitulo) {
    p.add('Con el cinturón llega también la diana: a partir de ahora, todos los aspirantes de $liga miran hacia $yo.');
  } else if (d.defiende) {
    p.add('Otra defensa en la cuenta del campeón, que manda en su peso y empieza a quedarse sin rivales en $liga.');
  } else if (d.pierdeTitulo) {
    p.add('Se acaba el reinado de $yo. Ahora toca reconstruir y ganarse otra oportunidad por el cinturón.');
  } else if (d.gana && d.puestoDespues < d.puestoAntes && d.puestoDespues <= 15) {
    p.add('La victoria le hace subir del ${_puesto(d.puestoAntes)} al ${_puesto(d.puestoDespues)} del ranking de $liga.');
  } else if (d.gana && d.puestoDespues <= 5) {
    p.add('Desde el ${_puesto(d.puestoDespues)} del ranking, el siguiente paso solo puede ser el título.');
  } else if (!d.gana && !d.empate && d.puestoAntes <= 15) {
    p.add('La derrota le cuesta sitio en el ranking de $liga, donde ahora aparece como ${_puesto(d.puestoDespues)}.');
  }
  if (d.polemica) {
    p.add('La decisión no convenció a todos: buena parte de la prensa la vio de otra manera y ya se pide la revancha.');
  }
  if (d.bono.isNotEmpty) p.add('Además, se lleva el bono de ${d.bono.toLowerCase()} de la noche.');
  // Lo que viene.
  if (!d.empate) {
    if (d.gana && d.prestigio < 48 && d.racha >= 3) {
      p.add('Con esta racha, las promotoras grandes empiezan a preguntar por su contrato.');
    } else if (d.gana && d.prestigio >= 95 && d.puestoDespues <= 5 && !d.porTitulo) {
      p.add('En la $liga ya se habla de él para una pelea por el título.');
    } else {
      p.add(_b(v, d.gana ? 'cronica.futuro.gana' : 'cronica.futuro.pierde', [yo, liga]));
    }
  }

  final List<List<String>> cifras = [
    ['Récord', d.recordYo],
    ['Método', d.empate ? 'Empate' : _metodoLargo(d)],
    ['Asalto', '${d.asalto}'],
    if (d.gana && d.racha >= 2) ['Racha', '${d.racha} victorias'],
    if (d.puestoAntes != d.puestoDespues) ['Ranking', '${_puestoCorto(d.puestoAntes)} a ${_puestoCorto(d.puestoDespues)}'],
    if (d.seguidoresGanados > 0) ['Seguidores', '+${_corto(d.seguidoresGanados)}'],
  ];

  return Noticia(
    numero: numero,
    medio: medio.id,
    firma: _uno(r, medio.firmas),
    tipo: 'cronica',
    importancia: imp,
    antetitulo: ante,
    titular: titular,
    entradilla: entradilla,
    cuerpo: p.join('\n\n'),
    cifras: cifras,
    reacciones: _reacciones(d, r, medio.id, v),
    quien: d.gana || d.empate ? [yo, rival] : [rival, yo],
    dia: dia,
    mes: mes,
    ano: ano,
  );
}

String _puestoCorto(int p) => p == 0 ? 'C' : (p <= 15 ? '#$p' : 'NR');

String _corto(int n) => n >= 1000000
    ? '${(n / 1000000).toStringAsFixed(1).replaceAll('.', ',')}M'
    : n >= 1000
        ? '${(n / 1000).toStringAsFixed(1).replaceAll('.', ',')}K'
        : '$n';

/// Lo que dicen otros medios: la local, la crítica y, si la pelea importa,
/// la mirada de fuera; y los datos.
List<ReaccionMedio> _reacciones(DatosPelea d, Random r, String propio, Variador v) {
  final List<String> a = [d.yo, d.recordYo];
  final List<ReaccionMedio> l = [];
  if (d.empate) {
    l.add(ReaccionMedio('golpebajo', _b(v, 'reac.empate', a), -1));
  } else if (d.gana) {
    if (propio != 'local') l.add(ReaccionMedio('local', _b(v, 'reac.local.gana', a), 1));
    l.add(ReaccionMedio('golpebajo', _b(v, d.ko || d.sumision ? 'reac.critico.final' : 'reac.critico.dec', a), -1));
    if (d.prestigio >= 75 || d.porTitulo) l.add(ReaccionMedio('cagereport', _b(v, 'reac.inter', a), 1));
  } else {
    l.add(ReaccionMedio('local', _b(v, 'reac.local.pierde', a), 1));
    l.add(ReaccionMedio('golpebajo', _b(v, 'reac.critico.pierde', a), -1));
  }
  l.add(ReaccionMedio('datos', _b(v, 'reac.datos', a), 0));
  return l.take(3).toList();
}

/// Victorias + derrotas de un récord "12-3-1".
int _peleas(String record) => record.split('-').fold(0, (s, x) => s + (int.tryParse(x.trim()) ?? 0));

/// La previa: cuando firmas una pelea. Solo cifras que se saben.
Noticia previaDePelea({
  required String yo,
  required String rival,
  required String liga,
  required int prestigio,
  required bool porTitulo,
  required String recordYo,
  required String recordRival,
  required int puestoYo,
  required int puestoRival,
  required int edadYo,
  required int edadRival,
  required String fechaPelea,
  required Random r,
  required int numero,
  required int dia,
  required int mes,
  required int ano,
  Variador? v,
}) {
  v ??= Variador.suelto(r);
  final List<String> a = [yo, rival, liga];
  final int imp = ((prestigio >= 95 ? 3 : 2) + (porTitulo ? 1 : 0)).clamp(1, 5);
  final Medio medio = medioDe(prestigio >= 48 ? _uno(r, ['lajaula', 'octagono', 'gonzalocampos']) : _uno(r, ['cuerpo', 'local', 'gonzalocampos']));
  final int py = _peleas(recordYo), pr = _peleas(recordRival);
  final String claves = pr >= py + 6 ? 'previa.claves.veterano' : (py >= pr + 6 ? 'previa.claves.novato' : 'previa.claves.igual');
  final String cuerpo = [
    'Es oficial: $yo y $rival se verán las caras en $liga el $fechaPelea.',
    puestoRival == 0
        ? '$rival llega como campeón; $yo, con la oportunidad que llevaba tiempo buscando.'
        : puestoRival <= 15
            ? '$rival aparece como ${_puesto(puestoRival)} del ranking de $liga, una prueba seria para $yo.'
            : 'Sobre el papel es una pelea para seguir sumando, pero en este deporte nadie regala nada.',
    _b(v, claves, a),
    if ((edadYo - edadRival).abs() >= 5)
      edadYo < edadRival
          ? '$yo tiene ${edadRival - edadYo} años menos que su rival: juventud contra oficio.'
          : '$rival es ${edadYo - edadRival} años más joven: la experiencia tendrá que pesar.',
    _b(v, 'previa.cita', a),
    if (r.nextBool()) _b(v, 'previa.cita.rival', a),
    'Llegan con $recordYo y $recordRival como profesionales.',
    _b(v, 'previa.cierre', a),
  ].join('\n\n');
  return Noticia(
    numero: numero,
    medio: medio.id,
    firma: _uno(r, medio.firmas),
    tipo: 'previa',
    importancia: imp,
    quien: [yo, rival],
    antetitulo: porTitulo ? 'POR EL TÍTULO' : 'PREVIA',
    titular: _b(v, porTitulo ? 'previa.titular.titulo' : 'previa.titular', a),
    entradilla: 'Duelo en $liga entre $yo ($recordYo) y $rival ($recordRival).',
    cuerpo: cuerpo,
    cifras: [
      ['Récord', '$recordYo / $recordRival'],
      ['Edad', '$edadYo / $edadRival'],
      ['Ranking', '${_puestoCorto(puestoYo)} / ${_puestoCorto(puestoRival)}'],
    ],
    dia: dia,
    mes: mes,
    ano: ano,
  );
}

/// El fichaje por una promotora nueva.
Noticia fichaje({
  required String yo,
  required String liga,
  required int prestigio,
  required int peleas,
  required String record,
  required Random r,
  required int numero,
  required int dia,
  required int mes,
  required int ano,
  bool vuelve = false,
  bool campeon = false,
  bool baja = false,
  Variador? v,
}) {
  v ??= Variador.suelto(r);
  // Quien vuelve no es un nuevo fichaje, y quien viene de más arriba no da un
  // paso adelante.
  final bool ufa = prestigio >= 95;
  final int imp = ufa ? 5 : (prestigio >= 75 ? 4 : (prestigio >= 48 ? 3 : 2));
  final Medio medio = medioDe(imp >= 4 ? _uno(r, ['lajaula', 'gonzalocampos']) : _uno(r, ['cuerpo', 'local', 'gonzalocampos']));
  return Noticia(
    numero: numero,
    medio: medio.id,
    firma: _uno(r, medio.firmas),
    tipo: 'fichaje',
    importancia: imp,
    quien: [yo],
    antetitulo: vuelve ? 'EL REGRESO' : ufa ? 'HISTÓRICO' : 'OFICIAL',
    titular: _b(v, vuelve ? (campeon ? 'fichaje.titular.campeon' : 'fichaje.titular.vuelve') : ufa ? 'fichaje.titular.ufa' : 'fichaje.titular', [yo, liga]),
    entradilla: 'Contrato de $peleas ${peleas == 1 ? 'pelea' : 'peleas'}. Llega con $record como profesional.',
    cuerpo: [
      '$yo ha firmado con $liga un contrato de $peleas ${peleas == 1 ? 'pelea' : 'peleas'}.',
      vuelve
          ? campeon
              ? 'Se fue con el cinturón puesto. Nadie se lo ganó en la jaula, y en la oficina lo tienen presente.'
              : 'Conoce la casa: ya ha peleado aquí. Esta vez no llega de nuevas.'
          : ufa
          ? 'Es el escalón más alto del deporte. A partir de ahora, cada pelea se ve en todo el mundo.'
          : baja
          ? 'Viene de carteles más grandes. Para la promotora es un nombre; para el resto del peso, un problema.'
          : 'Es un paso adelante en su carrera: mejores carteles, mejores rivales y más ojos encima.',
      _b(v, vuelve ? 'fichaje.cita.vuelve' : baja ? 'fichaje.cita.baja' : 'fichaje.cita', [yo, liga]),
      vuelve || baja ? 'Su récord es de $record.' : 'Llega con un récord de $record y con ganas de hacerse un sitio en el ranking cuanto antes.',
    ].join('\n\n'),
    cifras: [
      ['Récord', record],
      ['Contrato', '$peleas ${peleas == 1 ? 'pelea' : 'peleas'}'],
    ],
    dia: dia,
    mes: mes,
    ano: ano,
  );
}

/// De qué habla una breve, por sus palabras (lib/prensa_claves.dart).
String categoriaDeBreve(String texto) {
  final String l = texto.toLowerCase();
  // «Fulano gana a Mengano en la Copa de tal por KO»: el nombre del sitio no manda.
  if (kUnCombate.hasMatch(l) && !l.contains('campeón') && !l.contains('cinturón')) return 'resultado';
  if (kUnaMedalla.hasMatch(l)) return 'titulo';
  for (final (cat, palabras) in kClavesDeBreve) {
    if (palabras.any(l.contains)) return cat;
  }
  return 'general';
}

/// Una breve: lo que antes era una frase suelta. El titular es la frase, sin
/// emojis; lleva antetítulo y un párrafo según de qué habla, y el medio,
/// según el tema.
/// [prensa] es la reputación en prensa del jugador: la prensa local cubre a
/// quien empieza; a una estrella la cubren los medios grandes.
Noticia breve(String texto, Random r,
    {required int numero,
    required int dia,
    required int mes,
    required int ano,
    int prensa = 30,
    Variador? v,
    List<String> quien = const []}) {
  v ??= Variador.suelto(r);
  final String limpio = texto
      .replaceAll(RegExp(r'[\u{1F000}-\u{1FFFF}\u{2600}-\u{27BF}\u{FE0F}]', unicode: true), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  final String l = limpio.toLowerCase();
  final String cat = categoriaDeBreve(limpio);
  final String medioId = l.contains('récord') || l.contains('racha')
      ? 'datos'
      : cat == 'titulo'
          ? _uno(r, ['lajaula', 'gonzalocampos'])
          : cat == 'rivalidad' || cat == 'sancion'
              ? _uno(r, ['golpebajo', 'ultimahora', 'arena'])
              : _uno(r, prensa >= 70
                  ? ['ultimahora', 'cagereport', 'arena', 'lajaula', 'gonzalocampos']
                  : prensa >= 40
                      ? ['ultimahora', 'cuerpo', 'lajaula', 'gonzalocampos']
                      : ['ultimahora', 'cuerpo', 'local', 'gonzalocampos']);
  final Medio medio = medioDe(medioId);
  final bool grande = l.contains('campeón') ||
      l.contains('título') ||
      l.contains('contrato con la ufa') ||
      l.contains('contrato con la ufc');
  return Noticia(
    numero: numero,
    medio: medio.id,
    firma: _uno(r, medio.firmas),
    tipo: 'breve',
    importancia: grande ? 2 : 1,
    quien: quien,
    antetitulo: _b(v, 'breve.ante.$cat'),
    titular: limpio,
    cuerpo: _b(v, 'breve.cuerpo.$cat'),
    dia: dia,
    mes: mes,
    ano: ano,
  );
}
