// Los mensajes del móvil: la gente de tu vida te escribe según lo que pasa, y
// tú contestas. Aviso del jugador: "los mensajes, que sean muy realistas y se
// parezcan a WhatsApp; que puedas contestar y, según el mensaje, haya varias
// opciones; que haya muchísimas posibilidades y no sean repetitivos".
//
// Quién escribe: tu madre, tu padre, el grupo de la familia, tu entrenador, el
// grupo del vestuario, tu rival, tu agente, Gonzalo Campos (el periodista), tu
// amigo de siempre, tu pareja, números desconocidos (aficionados y gente que
// solo quiere molestar) y, si entrenas, tus peleadores y el grupo del establo.
//
// Las palabras salen de `mensajes_banco.dart` (generado desde
// tool/bancos/mensajes.py, con su traducción) y se combinan (saludo, cuerpo,
// cierre) con el `Variador`, que no repite lo último que ha usado. Las
// respuestas tienen efecto de verdad (dudas, fatiga, tirón, reputación,
// prensa, dinero, seguidores, la tensión en casa, el ánimo de tus peleadores);
// lo aplica `Manager.responderMensaje`.
//
// Sin interfaz: la app es lib/phone/app_mensajes.dart.
import 'dart:math';

import 'mensajes_banco.dart';
import 'variador.dart';

export 'mensajes_banco.dart' show OpcionDeBanco;

/// Una respuesta que puedes dar a un mensaje.
class Respuesta {
  final String texto;

  /// Lo que cambia en la partida ("dudas:-2,fatiga:3"); "!visto" no escribe
  /// nada, "!bloquear" bloquea el número.
  final String efecto;

  /// El banco de lo que te contestan; vacío si no contestan.
  final String contestacion;

  /// A quién afecta (un peleador del establo); vacío si a ti.
  final String objetivo;

  const Respuesta(this.texto, this.efecto, this.contestacion, [this.objetivo = '']);

  /// No se escribe nada: dejar en visto, silenciar, bloquear.
  bool get silenciosa => efecto.startsWith('!visto') || efecto.startsWith('!bloquear');

  List<String> toRow() => [texto, efecto, contestacion, objetivo];

  static Respuesta? fromRow(Object? raw) {
    if (raw is! List || raw.length < 3) return null;
    return Respuesta('${raw[0]}', '${raw[1]}', '${raw[2]}', raw.length > 3 ? '${raw[3]}' : '');
  }
}

/// Quién es cada chat, para su icono y su color.
class TipoDeChat {
  static const String familia = 'familia';
  static const String grupo = 'grupo';
  static const String entrenador = 'entrenador';
  static const String rival = 'rival';
  static const String periodista = 'periodista';
  static const String agente = 'agente';
  static const String amigo = 'amigo';
  static const String pareja = 'pareja';
  static const String desconocido = 'desconocido';
  static const String pupilo = 'pupilo';
  static const String otro = 'otro';
}

class Mensaje {
  /// Quién lo escribe (en un grupo, el miembro; tuyo, "Tú").
  final String de;

  /// La conversación: el contacto o el grupo.
  final String chat;

  /// Las frases, cada una con su traducción (se pintan una a una).
  final List<String> partes;
  final int ano, mes, dia;

  /// Hora del día en minutos (0 a 1439).
  final int hora;
  bool leido;

  /// Lo has escrito tú.
  final bool mio;
  final String tipo;

  /// Lo que puedes contestar; vacío si no hay nada que contestar.
  final List<Respuesta> opciones;

  /// La respuesta que diste (índice en [opciones]); null si aún no; -1 si
  /// se pasó sin contestar (llegó otro mensaje a ese chat).
  int? elegida;

  Mensaje({
    required this.de,
    String? texto,
    List<String>? partes,
    String? chat,
    required this.ano,
    required this.mes,
    required this.dia,
    this.hora = 720,
    this.leido = false,
    this.mio = false,
    this.tipo = TipoDeChat.otro,
    List<Respuesta>? opciones,
    this.elegida,
  })  : partes = partes ?? [texto ?? ''],
        chat = chat ?? de,
        opciones = opciones ?? const [];

  String get texto => partes.join(' ');

  /// Espera respuesta tuya.
  bool get pendiente => !mio && opciones.isNotEmpty && elegida == null;

  String get horaTexto => '${(hora ~/ 60).toString().padLeft(2, '0')}:${(hora % 60).toString().padLeft(2, '0')}';

  /// Para ordenar: el día y la hora en un número.
  int get momento => ((ano * 12 + mes) * 32 + dia) * 1440 + hora;

  Map<String, dynamic> toJson() => {
        'de': de,
        if (chat != de) 'c': chat,
        if (partes.length == 1) 't': partes.single else 'p': partes,
        'a': ano,
        'm': mes,
        'd': dia,
        'h': hora,
        'l': leido,
        if (mio) 'mi': 1,
        if (tipo != TipoDeChat.otro) 'k': tipo,
        if (opciones.isNotEmpty) 'o': [for (final o in opciones) o.toRow()],
        if (elegida != null) 'e': elegida,
      };

  static Mensaje? fromJson(Object? raw) {
    if (raw is! Map || raw['de'] is! String) return null;
    final List<String>? partes =
        raw['p'] is List ? [for (final x in raw['p'] as List) _alDia('$x')] : (raw['t'] is String ? [_alDia(raw['t'] as String)] : null);
    if (partes == null) return null;
    int i(String k, [int defecto = 0]) => (raw[k] as num?)?.toInt() ?? defecto;
    return Mensaje(
      de: _alDia(raw['de'] as String),
      chat: raw['c'] is String ? _alDia(raw['c'] as String) : null,
      partes: partes,
      ano: i('a'),
      mes: i('m'),
      dia: i('d'),
      hora: i('h', 720),
      leido: raw['l'] == true,
      mio: raw['mi'] == 1,
      tipo: raw['k'] as String? ?? TipoDeChat.otro,
      opciones: [for (final o in (raw['o'] as List? ?? const [])) ?Respuesta.fromRow(o)],
      elegida: (raw['e'] as num?)?.toInt(),
    );
  }
}

/// Los contactos fijos.
const String kMama = 'Mamá';
const String kPapa = 'Papá';
const String kTuEntrenador = 'Tu entrenador';
const String kGrupoFamilia = 'Familia';
const String kGrupoVestuario = 'El vestuario';
const String kGrupoEstablo = 'El establo';
const String kPeriodista = 'Gonzalo Campos';

/// El periodista inventado de antes: sus conversaciones siguen, con quien ocupa
/// su sitio (las partidas empezadas no pierden el chat).
const String _kPeriodistaDeAntes = 'Álex Herrera';
String _alDia(String s) => s.replaceAll(_kPeriodistaDeAntes, kPeriodista);
const String kYo = 'Tú';

/// Lo que se va a escribir: quién, en qué chat, las frases y qué se puede
/// contestar (un grupo de `kOpcionesMensajes`).
class Envio {
  final String chat;
  final String de;
  final String tipo;
  final List<String> partes;
  final String opciones;

  /// A quién afectan las respuestas (un peleador del establo).
  final String objetivo;

  const Envio(this.chat, this.de, this.tipo, this.partes, {this.opciones = '', this.objetivo = ''});
}

/// Una frase del banco [clave], con sus huecos rellenos.
String frase(Variador v, String clave, [List<String> huecos = const []]) =>
    fraseDeBanco(v, kBancoMensajes, kBancoMensajesHuecos, clave, huecos);

/// Las respuestas de un grupo de opciones, cada una dicha de una forma.
List<Respuesta> opcionesDe(Variador v, String clave, {String objetivo = ''}) {
  clave = v.claveEn(kOpcionesMensajes, clave);
  return [
    for (final (i, o) in (kOpcionesMensajes[clave] ?? const <OpcionDeBanco>[]).indexed)
      Respuesta(v.elige('op.$clave.$i', o.textos), o.efecto, o.contestacion, objetivo),
  ];
}

String _nombreDePila(String nombre) => nombre.split(' ').first;

// ── TRAS LA PELEA ──────────────────────────────────────────────────────────

/// Tu madre tras la pelea: saludo, lo que siente y una despedida.
Envio mamaTrasLaPelea(Variador v, {required String yo, required bool gano, required bool ko, required bool titulo, bool empate = false}) {
  final String cuerpo = empate
      ? 'mama.empate'
      : titulo && gano
          ? 'mama.titulo'
          : gano
              ? 'mama.gana'
              : (ko ? 'mama.ko' : 'mama.pierde');
  return Envio(kMama, kMama, TipoDeChat.familia, [
    if (yo.isNotEmpty && v.r.nextInt(3) > 0) frase(v, 'mama.saludo', [_nombreDePila(yo)]),
    frase(v, cuerpo),
    if (!ko || gano) frase(v, 'mama.cierre'),
  ], opciones: gano || empate ? 'mama.gana' : 'mama.pierde');
}

/// Tu entrenador, con la nota de la actuación.
Envio entrenadorTrasLaPelea(Variador v, {required double nota, required bool gano, bool empate = false}) {
  final String clave = empate
      ? 'coach.empate'
      : nota >= 8.5 && gano
          ? 'coach.excelente'
          : gano && nota >= 6
              ? 'coach.bien'
              : gano
                  ? 'coach.gana_mal'
                  : (nota >= 5.5 ? 'coach.pierde_bien' : 'coach.pierde_mal');
  return Envio(kTuEntrenador, kTuEntrenador, TipoDeChat.entrenador, [frase(v, clave)], opciones: 'coach.tras');
}

/// El rival, después: según quién ganó y si había pique.
Envio rivalTrasLaPelea(Variador v, {required String rival, required bool ganoEl, required bool eraRival}) {
  final String clave = ganoEl
      ? (eraRival ? 'rival.gana_rival' : 'rival.gana')
      : (eraRival ? 'rival.pierde_rival' : 'rival.pierde');
  return Envio(rival, rival, TipoDeChat.rival, [frase(v, clave)], opciones: 'rival');
}

/// La familia, en su grupo: dos o tres mensajes de gente distinta.
List<Envio> familiaTrasLaPelea(Variador v, {required bool gano}) {
  final List<String> miembros = [kPapa, ...?kBancoMensajes['familia.miembros']]..shuffle(v.r);
  final int n = 2 + v.r.nextInt(2);
  final List<Envio> l = [];
  for (int i = 0; i < n && i < miembros.length; i++) {
    final String quien = miembros[i];
    final String clave = quien == kPapa ? (gano ? 'papa.gana' : 'papa.pierde') : (gano ? 'familia.gana' : 'familia.pierde');
    l.add(Envio(kGrupoFamilia, quien, TipoDeChat.familia, [frase(v, clave)], opciones: i == n - 1 ? 'familia' : ''));
  }
  return l;
}

/// El vestuario, en su grupo.
List<Envio> vestuarioTrasLaPelea(Variador v, {required bool gano, required bool titulo, required List<String> companeros}) {
  final List<String> miembros = [
    for (final c in companeros) _nombreDePila(c),
    ...?kBancoMensajes['vestuario.miembros'],
  ];
  final List<String> elegidos = [...{...miembros}]..shuffle(v.r);
  final int n = 2 + v.r.nextInt(3);
  final List<Envio> l = [];
  for (int i = 0; i < n && i < elegidos.length; i++) {
    final String clave = titulo && i == 0 ? 'vestuario.titulo' : (gano ? 'vestuario.gana' : 'vestuario.pierde');
    l.add(Envio(kGrupoVestuario, elegidos[i], TipoDeChat.grupo, [frase(v, clave)], opciones: i == n - 1 ? 'vestuario' : ''));
  }
  return l;
}

/// El periodista pide unas palabras.
Envio periodistaTrasLaPelea(Variador v, {required String yo}) =>
    Envio(kPeriodista, kPeriodista, TipoDeChat.periodista, [frase(v, 'periodista.tras', [_nombreDePila(yo)])],
        opciones: 'periodista.tras');

// ── AL FIRMAR Y LA SEMANA DE PELEA ─────────────────────────────────────────

Envio rivalAlFirmar(Variador v, {required String rival, required bool eraRival}) =>
    Envio(rival, rival, TipoDeChat.rival, [frase(v, eraRival ? 'rival.firma_rival' : 'rival.firma')], opciones: 'rival.firma');

Envio entrenadorAlFirmar(Variador v, {required String rival}) =>
    Envio(kTuEntrenador, kTuEntrenador, TipoDeChat.entrenador, [frase(v, 'coach.firma', [rival])], opciones: 'coach.firma');

Envio entrenadorSemanaDePelea(Variador v) =>
    Envio(kTuEntrenador, kTuEntrenador, TipoDeChat.entrenador, [frase(v, 'coach.semana')], opciones: 'coach.semana');

List<Envio> vestuarioSemanaDePelea(Variador v, {required List<String> companeros}) {
  final List<String> miembros = [for (final c in companeros) _nombreDePila(c), ...?kBancoMensajes['vestuario.miembros']]
    ..shuffle(v.r);
  return [
    for (int i = 0; i < 2 && i < miembros.length; i++)
      Envio(kGrupoVestuario, miembros[i], TipoDeChat.grupo, [frase(v, 'vestuario.semana')]),
  ];
}

Envio agenteConOferta(Variador v, {required String agente, required String rival, required String liga}) =>
    Envio(agente, agente, TipoDeChat.agente, [frase(v, 'agente.oferta', [rival, liga])], opciones: 'agente');

// ── LA VIDA, ENTRE SEMANA ──────────────────────────────────────────────────

/// Lo que puede pasar una semana cualquiera.
enum Charla { amigo, primo, fan, hater, periodista, pareja, papa, mama, vestuario, sparring, viaje }

/// Un número de móvil inventado (español) para quien no está en tus contactos.
String numeroDesconocido(Random r) {
  String d(int n) => [for (int i = 0; i < n; i++) r.nextInt(10)].join();
  return '+34 6${d(2)} ${d(3)} ${d(3)}';
}

/// Lo que se escribe en una charla de entre semana.
List<Envio> charla(Variador v, Charla c,
    {required String yo, required String amigo, required String pareja, required List<String> companeros}) {
  switch (c) {
    case Charla.amigo:
      return [Envio(amigo, amigo, TipoDeChat.amigo, [frase(v, 'amigo.plan')], opciones: 'amigo.plan')];
    case Charla.primo:
      return [Envio('Primo Luis', 'Primo Luis', TipoDeChat.familia, [frase(v, 'primo.entradas')], opciones: 'primo.entradas')];
    case Charla.fan:
      final String n = numeroDesconocido(v.r);
      if (v.r.nextInt(4) == 0) return [Envio(n, n, TipoDeChat.desconocido, [frase(v, 'fan.colegio')], opciones: 'fan.colegio')];
      return [Envio(n, n, TipoDeChat.desconocido, [frase(v, 'fan.firma')], opciones: 'fan')];
    case Charla.hater:
      final String n = numeroDesconocido(v.r);
      return [Envio(n, n, TipoDeChat.desconocido, [frase(v, 'hater')], opciones: 'hater')];
    case Charla.periodista:
      if (v.r.nextInt(3) == 0) {
        return [Envio(kPeriodista, kPeriodista, TipoDeChat.periodista, [frase(v, 'periodista.podcast', [_nombreDePila(yo)])], opciones: 'periodista.podcast')];
      }
      return [
        Envio(kPeriodista, kPeriodista, TipoDeChat.periodista, [frase(v, 'periodista.random', [_nombreDePila(yo)])],
            opciones: 'periodista.random'),
      ];
    case Charla.pareja:
      final String que = v.r.nextInt(5) == 0 ? 'pareja.escapada' : 'pareja.plan';
      return [Envio(pareja, pareja, TipoDeChat.pareja, [frase(v, que)], opciones: que)];
    case Charla.papa:
      return [Envio(kPapa, kPapa, TipoDeChat.familia, [frase(v, 'papa.random')], opciones: 'papa.random')];
    case Charla.mama:
      return [Envio(kMama, kMama, TipoDeChat.familia, [frase(v, 'mama.random')], opciones: 'mama.random')];
    case Charla.vestuario:
      final List<String> miembros = [for (final x in companeros) _nombreDePila(x), ...?kBancoMensajes['vestuario.miembros']];
      return [
        Envio(kGrupoVestuario, v.elige('vestuario.quien', miembros), TipoDeChat.grupo, [frase(v, 'vestuario.random')],
            opciones: 'vestuario.random'),
      ];
    case Charla.sparring:
      // Un compañero de verdad si lo tienes: con él se queda y con él se entrena.
      final List<String> miembros = companeros.isNotEmpty ? companeros : (kBancoMensajes['vestuario.miembros'] ?? const ['Kike']);
      final String quien = v.elige('sparring.quien', miembros);
      return [Envio(quien, quien, TipoDeChat.amigo, [frase(v, 'sparring.pide')], opciones: 'sparring')];
    case Charla.viaje:
      final String quien = v.elige('viaje.quien', companeros);
      return [Envio(quien, quien, TipoDeChat.amigo, [frase(v, 'viaje.pide')], opciones: 'viaje')];
  }
}

/// Felicitaciones por tu cumpleaños.
List<Envio> felicitaciones(Variador v, {required int edad, required List<String> companeros}) {
  final List<String> miembros = [for (final c in companeros) _nombreDePila(c), ...?kBancoMensajes['vestuario.miembros']]
    ..shuffle(v.r);
  return [
    Envio(kMama, kMama, TipoDeChat.familia, [frase(v, 'cumple.mama', ['$edad'])], opciones: 'cumple'),
    Envio(kGrupoFamilia, kPapa, TipoDeChat.familia, [frase(v, 'cumple.grupo')]),
    for (int i = 0; i < 2 && i < miembros.length; i++)
      Envio(kGrupoVestuario, miembros[i], TipoDeChat.grupo, [frase(v, 'cumple.grupo')], opciones: i == 1 ? 'cumple' : ''),
  ];
}

// ── EL ESTABLO (modo entrenador) ───────────────────────────────────────────

Envio pupiloTrasLaPelea(Variador v, {required String pupilo, required bool gano}) =>
    Envio(pupilo, pupilo, TipoDeChat.pupilo, [frase(v, gano ? 'pupilo.gana' : 'pupilo.pierde')],
        opciones: 'pupilo.tras', objetivo: pupilo);

/// Uno de tus peleadores te escribe entre semana.
Envio pupiloEntreSemana(Variador v, {required String pupilo, required String rivalPosible}) {
  final String tipo = v.elige('pupilo.que', ['molestia', 'dudas', 'extra']);
  return Envio(pupilo, pupilo, TipoDeChat.pupilo, [frase(v, 'pupilo.$tipo', [rivalPosible])],
      opciones: 'pupilo.$tipo', objetivo: pupilo);
}

Envio establoEntreSemana(Variador v, {required List<String> peleadores}) {
  final List<String> quien = [for (final p in peleadores) _nombreDePila(p)];
  return Envio(kGrupoEstablo, quien.isEmpty ? kTuEntrenador : v.elige('establo.quien', quien), TipoDeChat.grupo,
      [frase(v, 'establo.random')],
      opciones: 'establo.random');
}

// ── LAS FRASES SUELTAS DE SIEMPRE (las usan otras partes del juego) ────────

String mensajeDeMama(Random r, {required bool gano, required bool ko, required bool titulo}) =>
    mamaTrasLaPelea(Variador.suelto(r), yo: '', gano: gano, ko: ko, titulo: titulo).partes.where((x) => x.isNotEmpty).join(' ');

String mensajeDelEntrenador(Random r, {required double nota, required bool gano}) =>
    entrenadorTrasLaPelea(Variador.suelto(r), nota: nota, gano: gano).partes.join(' ');

String mensajeDelRival(Random r, {required bool ganoEl, required bool eraRival}) =>
    rivalTrasLaPelea(Variador.suelto(r), rival: '', ganoEl: ganoEl, eraRival: eraRival).partes.join(' ');

String mensajeDelRivalAlFirmar(Random r, {required bool eraRival}) =>
    rivalAlFirmar(Variador.suelto(r), rival: '', eraRival: eraRival).partes.join(' ');

String mensajeDelAgente(Random r, {required String rival, required String liga}) =>
    frase(Variador.suelto(r), 'agente.oferta', [rival, liga]);

String mensajeDelPupilo(Random r, {required bool gano, required double nota}) =>
    frase(Variador.suelto(r), gano ? 'pupilo.gana' : 'pupilo.pierde');

String mensajeDeCumpleanos(Random r, int edad) => frase(Variador.suelto(r), 'cumple.mama', ['$edad']);
