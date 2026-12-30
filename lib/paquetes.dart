// Paquetes de la comunidad: un archivo JSON que cambia los nombres de los
// peleadores (y sus apodos) y los de las promotoras (nombre y siglas).
//
// El jugador (noviembre de 2026): "los nombres reales guárdalos para sacarlos
// como paquete de la comunidad, y con las compañías igual; mira el sistema de
// paquetes de Draft to Glory (BeStar Football) y, si funciona bien,
// incorpóralo". Es el de BeStar (logic/content_packs.dart y
// models/content_pack.dart): lectura que nunca rompe el juego, vista previa
// antes de instalar, paquetes que se activan, ordenan y quitan, y los cambios
// propios del editor por encima de todos. Lo que aquí no hace falta es su
// paso de "Aplicar y reiniciar": en este juego la capa de nombres ya sabe
// renombrar una partida guardada al cargarla (`nombreOriginal` y
// `Manager.renombrarPeleadores`).
//
// Formato (versión 1):
//
// {
//   "format": "mma-manager-pack", "formatVersion": 1,
//   "id": "autor.nombre-del-paquete", "name": "Mi paquete", "version": "1.0",
//   "author": "Yo", "description": "…", "language": "es",
//   "fighters": [ {"id": "Ilia Topurava", "name": "…", "nickname": "…"} ],
//   "leagues":  [ {"id": "UFA", "name": "…", "acronym": "…"} ]
// }
//
// El `id` de un peleador es su nombre en el juego, tal como sale en la base;
// el de una promotora, sus siglas en el juego. Todo lo demás es opcional y los
// campos desconocidos se ignoran, para que un paquete de una versión futura se
// siga abriendo.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'compresion_web.dart' if (dart.library.io) 'compresion_io.dart';
import 'fighter_database.dart';
import 'league.dart';
import 'atletas_banco.dart';
import 'historicos.dart';
import 'name_overrides.dart';

const String kFormatoPaquete = 'mma-manager-pack';
const int kVersionFormatoPaquete = 1;

const int kMaxCaracteresPaquete = 4000000;
const int kMaxPeleadoresPaquete = 40000;
const int kMaxLigasPaquete = 200;
const int kMaxLargoNombre = 40;
const int kMaxLargoSiglas = 8;

/// Caracteres que no se admiten en un nombre: rompen el guardado, los textos
/// con huecos o las claves internas (`UFA_Lightweight`, `liga|peso`).
final RegExp _caracteresMalos = RegExp(r'[\u0000-\u001F\u007F"\\|{}<>$~^`_]');

/// Limpia un nombre propuesto: quita caracteres no admitidos, junta espacios y
/// recorta. Devuelve null si no queda nada.
String? limpiarNombre(String? crudo, {List<String>? avisos, String que = 'nombre', int maximo = kMaxLargoNombre}) {
  if (crudo == null) return null;
  var s = crudo.replaceAll(_caracteresMalos, '').replaceAll(RegExp(r'\s+'), ' ').trim();
  if (s != crudo.trim()) avisos?.add('Se han quitado caracteres no admitidos de un $que.');
  if (s.length > maximo) {
    s = s.substring(0, maximo).trim();
    avisos?.add('Un $que era demasiado largo y se ha recortado a $maximo caracteres.');
  }
  return s.isEmpty ? null : s;
}

class PaquetePeleador {
  final String id;
  final String? nombre;
  final String? apodo;
  const PaquetePeleador({required this.id, this.nombre, this.apodo});

  Map<String, dynamic> toJson() => {
        'id': id,
        if (nombre != null) 'name': nombre,
        if (apodo != null) 'nickname': apodo,
      };
}

class PaqueteLiga {
  /// Siglas de la promotora en el juego (UFA, PFC…).
  final String id;
  final String? nombre;
  final String? siglas;
  const PaqueteLiga({required this.id, this.nombre, this.siglas});

  Map<String, dynamic> toJson() => {
        'id': id,
        if (nombre != null) 'name': nombre,
        if (siglas != null) 'acronym': siglas,
      };
}

class Paquete {
  final String id;
  final String nombre;
  final String version;
  final String autor;
  final String descripcion;
  final String idioma;
  final List<PaquetePeleador> peleadores;
  final List<PaqueteLiga> ligas;

  const Paquete({
    required this.id,
    required this.nombre,
    this.version = '1.0',
    this.autor = '',
    this.descripcion = '',
    this.idioma = '',
    this.peleadores = const [],
    this.ligas = const [],
  });

  int get entradas => peleadores.length + ligas.length;

  Map<String, dynamic> toJson() => {
        'format': kFormatoPaquete,
        'formatVersion': kVersionFormatoPaquete,
        'id': id,
        'name': nombre,
        'version': version,
        if (autor.isNotEmpty) 'author': autor,
        if (descripcion.isNotEmpty) 'description': descripcion,
        if (idioma.isNotEmpty) 'language': idioma,
        if (peleadores.isNotEmpty) 'fighters': [for (final p in peleadores) p.toJson()],
        if (ligas.isNotEmpty) 'leagues': [for (final l in ligas) l.toJson()],
      };

  /// Lee y valida un paquete. Nunca lanza: lo grave va a `errores` (y no hay
  /// paquete) y lo leve a `avisos`.
  static LecturaPaquete leer(String texto) {
    final errores = <String>[];
    final avisos = <String>[];
    if (texto.trim().isEmpty) return LecturaPaquete(null, ['El texto está vacío.'], avisos);
    if (texto.length > kMaxCaracteresPaquete) {
      return LecturaPaquete(null, ['El paquete es demasiado grande (más de ${kMaxCaracteresPaquete ~/ 1000000} MB).'], avisos);
    }
    dynamic raiz;
    try {
      raiz = jsonDecode(texto.trim().replaceFirst('﻿', ''));
    } catch (_) {
      return LecturaPaquete(null, ['No es un JSON válido. Comprueba que has copiado el paquete entero.'], avisos);
    }
    if (raiz is! Map) return LecturaPaquete(null, ['El paquete tiene que ser un objeto JSON.'], avisos);
    final j = Map<String, dynamic>.from(raiz);
    if (j['format'] != kFormatoPaquete) {
      return LecturaPaquete(null, ['No parece un paquete de BeStar MMA (falta «"format": "$kFormatoPaquete"»).'], avisos);
    }
    final fv = j['formatVersion'];
    if (fv is int && fv > kVersionFormatoPaquete) {
      avisos.add('Este paquete es de una versión más nueva del formato (v$fv): puede que parte no se aplique.');
    }
    final nombre = limpiarNombre(j['name']?.toString(), avisos: avisos, que: 'nombre del paquete');
    if (nombre == null) errores.add('El paquete no tiene nombre.');
    var id = (j['id']?.toString() ?? '').trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9.-]'), '-');
    if (id.isEmpty && nombre != null) id = nombre.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    if (id.isEmpty) errores.add('El paquete no tiene identificador.');
    if (errores.isNotEmpty) return LecturaPaquete(null, errores, avisos);

    List<Map<String, dynamic>> lista(String k, int maximo) {
      final crudo = j[k];
      if (crudo == null) return const [];
      if (crudo is! List) {
        avisos.add('La sección «$k» no es una lista: se ignora.');
        return const [];
      }
      var l = crudo.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      if (l.length > maximo) {
        avisos.add('La sección «$k» tiene ${l.length} entradas; solo se leen las primeras $maximo.');
        l = l.sublist(0, maximo);
      }
      return l;
    }

    // Los avisos de limpieza se cuentan una vez, no uno por peleador.
    final avisosNombres = <String>{};
    var malos = 0;
    final peleadores = <PaquetePeleador>[];
    for (final e in lista('fighters', kMaxPeleadoresPaquete)) {
      final pid = e['id']?.toString().trim();
      final notas = <String>[];
      final n = limpiarNombre(e['name']?.toString(), avisos: notas, que: 'nombre de peleador');
      final a = e['nickname'] == null ? null : (limpiarNombre(e['nickname'].toString(), avisos: notas, que: 'apodo') ?? '');
      avisosNombres.addAll(notas);
      if (pid == null || pid.isEmpty || (n == null && a == null)) {
        malos++;
        continue;
      }
      peleadores.add(PaquetePeleador(id: pid, nombre: n, apodo: a));
    }
    final ligas = <PaqueteLiga>[];
    for (final e in lista('leagues', kMaxLigasPaquete)) {
      final lid = e['id']?.toString().trim().toUpperCase();
      final notas = <String>[];
      final n = limpiarNombre(e['name']?.toString(), avisos: notas, que: 'nombre de promotora');
      final s = limpiarNombre(e['acronym']?.toString(), avisos: notas, que: 'siglas de promotora', maximo: kMaxLargoSiglas);
      avisosNombres.addAll(notas);
      if (lid == null || lid.isEmpty || (n == null && s == null)) {
        malos++;
        continue;
      }
      ligas.add(PaqueteLiga(id: lid, nombre: n, siglas: s));
    }
    avisos.addAll(avisosNombres);
    if (malos > 0) avisos.add('$malos entradas incompletas o con datos no válidos se han descartado.');
    final desc = (j['description']?.toString() ?? '').replaceAll(_caracteresMalos, '').trim();
    final p = Paquete(
      id: id,
      nombre: nombre!,
      version: limpiarNombre(j['version']?.toString(), que: 'versión') ?? '1.0',
      autor: limpiarNombre(j['author']?.toString(), que: 'autor') ?? '',
      descripcion: desc.length > 600 ? desc.substring(0, 600) : desc,
      idioma: limpiarNombre(j['language']?.toString(), que: 'idioma') ?? '',
      peleadores: peleadores,
      ligas: ligas,
    );
    if (p.entradas == 0) {
      return LecturaPaquete(null, ['El paquete no cambia nada (no trae peleadores ni promotoras válidos).'], avisos);
    }
    return LecturaPaquete(p, errores, avisos);
  }
}

class LecturaPaquete {
  final Paquete? paquete;
  final List<String> errores;
  final List<String> avisos;
  const LecturaPaquete(this.paquete, this.errores, this.avisos);
  bool get ok => paquete != null && errores.isEmpty;
}

// ── Fusión ───────────────────────────────────────────────────────────────────

/// Lo que ha pasado al fusionar: cuánto se aplica, cuánto no existe en el
/// juego y qué nombres chocaban.
class InformeFusion {
  int peleadores = 0, apodos = 0, ligas = 0;
  int peleadoresDesconocidos = 0, ligasDesconocidas = 0;
  final List<String> choques = [];
  int get aplicadas => peleadores + apodos + ligas;
}

/// Los nombres de la base tal como vienen en el juego (sin capa) y sus
/// apodos. Se generan una vez: son once mil peleadores.
class BaseDeNombres {
  BaseDeNombres._();
  static Map<String, String>? _apodos;

  /// nombre en el juego → apodo en el juego.
  static Map<String, String> get apodos =>
      _apodos ??= {for (final f in generateDatabase(conNombresVisibles: false)) f.name: f.nickname};

  static Set<String> get nombres => apodos.keys.toSet();

  static Set<String>? _atletas;

  /// Los de los otros deportes y sus leyendas (lib/atletas_banco.dart).
  static Set<String> get atletas => _atletas ??= {
        for (final l in [...kAtletasDeSalida.values, ...kLeyendasDeDeportes.values])
          for (final x in l) x.split('|').first,
        // Y los de «Los más grandes» y sus salones (lib/historicos.dart).
        for (final l in kMejoresDeSiempre.values) for (final y in l) y.nombre,
        for (final s in kSalonesDeVerdad.values) ...s.miembros,
      };
}

/// Fusiona los paquetes en orden (el último manda sobre los anteriores). Los
/// ids que el juego no conoce se cuentan y se ignoran. Un nombre que ya lleva
/// otro peleador se descarta: el juego distingue a los peleadores por nombre,
/// y dos con el mismo serían uno solo (historial y cinturón mezclados).
(CapaDeNombres, InformeFusion) fusionarPaquetes(List<Paquete> enOrden) {
  final informe = InformeFusion();
  final base = BaseDeNombres.apodos;
  final siglasJuego = {for (final l in availableLeagues) l.acronym};
  final nombres = <String, String>{};
  final apodos = <String, String>{};
  final ligaNombre = <String, String>{};
  final ligaSiglas = <String, String>{};
  for (final p in enOrden) {
    for (final f in p.peleadores) {
      if (!base.containsKey(f.id) && !BaseDeNombres.atletas.contains(f.id)) {
        informe.peleadoresDesconocidos++;
        continue;
      }
      if (f.nombre != null) nombres[f.id] = f.nombre!;
      if (f.apodo != null) apodos[f.id] = f.apodo!;
    }
    for (final l in p.ligas) {
      if (!siglasJuego.contains(l.id)) {
        informe.ligasDesconocidas++;
        continue;
      }
      if (l.nombre != null) ligaNombre[l.id] = l.nombre!;
      if (l.siglas != null) ligaSiglas[l.id] = l.siglas!;
    }
  }
  // Igual que el original es "no cambiar".
  nombres.removeWhere((k, v) => v == k);
  apodos.removeWhere((k, v) => v == base[k]);
  for (final l in availableLeagues) {
    if (ligaSiglas[l.acronym] == l.acronym) ligaSiglas.remove(l.acronym);
  }
  // Nombres únicos en todo el mundo.
  final usados = <String>{
    for (final n in {...base.keys, ...BaseDeNombres.atletas})
      if (!nombres.containsKey(n)) n.toLowerCase(),
  };
  for (final id in nombres.keys.toList()..sort()) {
    final quiere = nombres[id]!;
    if (!usados.add(quiere.toLowerCase())) {
      informe.choques.add('«$quiere» ya lo lleva otro peleador: «$id» no se cambia.');
      nombres.remove(id);
    }
  }
  informe
    ..peleadores = nombres.length
    ..apodos = apodos.length
    ..ligas = {...ligaNombre.keys, ...ligaSiglas.keys}.length;
  return (
    CapaDeNombres(peleadores: nombres, apodos: apodos, ligaNombre: ligaNombre, ligaSiglas: ligaSiglas),
    informe,
  );
}

// ── Servicio ─────────────────────────────────────────────────────────────────

class PaqueteInstalado {
  final Paquete paquete;
  bool activo;
  PaqueteInstalado(this.paquete, {this.activo = true});
}

/// Lo que se ve antes de instalar un paquete.
class VistaPreviaPaquete {
  final Paquete paquete;
  final List<String> avisos;
  final InformeFusion informe;

  /// Ya hay uno con el mismo id (con su versión): instalarlo lo sustituye.
  final String? sustituyeVersion;
  const VistaPreviaPaquete(this.paquete, this.avisos, this.informe, this.sustituyeVersion);
}

class ServicioPaquetes extends ChangeNotifier {
  ServicioPaquetes._();
  static final ServicioPaquetes instancia = ServicioPaquetes._();

  static const String _clave = 'mma_manager_paquetes_v1';

  final List<PaqueteInstalado> paquetes = [];

  /// El informe de la última fusión (lo que se está aplicando ahora).
  InformeFusion informe = InformeFusion();

  /// Solo para tests: vuelve al estado de fábrica en memoria.
  @visibleForTesting
  void reiniciarParaTest() {
    paquetes.clear();
    informe = InformeFusion();
    NameOverrides.ponerCapa(CapaDeNombres.vacia);
  }

  /// Lee lo instalado y aplica la capa. Se llama antes de `runApp`.
  Future<void> cargar() async {
    paquetes.clear();
    try {
      final p = await SharedPreferences.getInstance();
      final crudo = p.getString(_clave);
      if (crudo != null && crudo.isNotEmpty) {
        final j = jsonDecode(_descomprimir(crudo)) as Map<String, dynamic>;
        for (final e in (j['paquetes'] as List? ?? const [])) {
          final m = Map<String, dynamic>.from(e as Map);
          final r = Paquete.leer(jsonEncode(m['paquete']));
          if (r.paquete != null) paquetes.add(PaqueteInstalado(r.paquete!, activo: m['activo'] != false));
        }
      }
    } catch (_) {
      // Un almacén dañado nunca impide abrir el juego: se empieza sin paquetes.
      paquetes.clear();
    }
    aplicar();
  }

  /// Junta los paquetes activos y los pone en la capa de nombres. Las ligas
  /// cambian en el acto; los peleadores, al generar el mundo o al cargar una
  /// partida (es cuando el juego reparte los nombres).
  void aplicar() {
    final activos = [for (final p in paquetes) if (p.activo) p.paquete];
    if (activos.isEmpty) {
      informe = InformeFusion();
      NameOverrides.ponerCapa(CapaDeNombres.vacia);
    } else {
      final (capa, inf) = fusionarPaquetes(activos);
      informe = inf;
      NameOverrides.ponerCapa(capa);
    }
    NameOverrides.aplicarALigas();
    notifyListeners();
  }

  Future<void> _guardar() async {
    try {
      final p = await SharedPreferences.getInstance();
      final j = jsonEncode({
        'paquetes': [
          for (final e in paquetes) {'activo': e.activo, 'paquete': e.paquete.toJson()},
        ],
      });
      await p.setString(_clave, _comprimir(j));
    } catch (_) {}
    aplicar();
  }

  LecturaPaquete leer(String texto) => Paquete.leer(texto);

  VistaPreviaPaquete vistaPrevia(Paquete p, {List<String> avisos = const []}) {
    final (_, inf) = fusionarPaquetes([p]);
    final mismo = paquetes.where((e) => e.paquete.id == p.id).toList();
    return VistaPreviaPaquete(p, avisos, inf, mismo.isEmpty ? null : mismo.first.paquete.version);
  }

  /// Instala el paquete (sustituyendo al que tenga el mismo id, en su sitio).
  Future<void> instalar(Paquete p, {bool activo = true}) async {
    final i = paquetes.indexWhere((e) => e.paquete.id == p.id);
    if (i >= 0) {
      paquetes[i] = PaqueteInstalado(p, activo: activo);
    } else {
      paquetes.add(PaqueteInstalado(p, activo: activo));
    }
    await _guardar();
  }

  Future<void> quitar(String id) async {
    paquetes.removeWhere((e) => e.paquete.id == id);
    await _guardar();
  }

  Future<void> activar(String id, bool si) async {
    for (final e in paquetes) {
      if (e.paquete.id == id) e.activo = si;
    }
    await _guardar();
  }

  /// Sube (−1) o baja (+1) un paquete: los de más abajo mandan sobre los de
  /// arriba.
  Future<void> mover(String id, int delta) async {
    final i = paquetes.indexWhere((e) => e.paquete.id == id);
    final j = i + delta;
    if (i < 0 || j < 0 || j >= paquetes.length) return;
    final t = paquetes.removeAt(i);
    paquetes.insert(j, t);
    await _guardar();
  }

  /// Los enlaces de compartir llevan a una página, no al archivo: los de los
  /// sitios de siempre se convierten solos.
  static Uri? enlaceDirecto(String enlace) {
    final String limpio = enlace.trim();
    final Uri? u = Uri.tryParse(limpio.contains('://') ? limpio : 'https://$limpio');
    if (u == null || u.host.isEmpty) return null;
    final List<String> s = u.pathSegments.where((x) => x.isNotEmpty).toList();
    switch (u.host) {
      case 'github.com' when s.length > 4 && s[2] == 'blob':
        return Uri.https('raw.githubusercontent.com', [s[0], s[1], ...s.skip(3)].join('/'));
      case 'gist.github.com' when s.length >= 2 && !s.contains('raw'):
        return Uri.https('gist.githubusercontent.com', '${s[0]}/${s[1]}/raw');
      case 'drive.google.com' when s.length >= 3 && s[0] == 'file':
        return Uri.https('drive.usercontent.google.com', 'download', {'id': s[2], 'export': 'download'});
      case 'www.dropbox.com' || 'dropbox.com':
        return u.replace(queryParameters: {...u.queryParameters, 'dl': '1'});
      case 'pastebin.com' when s.length == 1:
        return Uri.https('pastebin.com', 'raw/${s[0]}');
    }
    return u;
  }

  /// El texto de un archivo elegido, o un mensaje para el jugador.
  static String textoDeArchivo(List<int> bytes) {
    if (bytes.length > kMaxCaracteresPaquete * 2) throw 'El archivo es demasiado grande para ser un paquete.';
    return utf8.decode(bytes, allowMalformed: true);
  }

  /// Descarga el texto de un paquete. Solo https, con tiempo y tamaño
  /// acotados. Devuelve el texto o lanza un mensaje para el jugador.
  static Future<String> descargar(String enlace) async {
    final uri = enlaceDirecto(enlace);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw 'El enlace tiene que empezar por https://';
    }
    final http.Response r;
    try {
      r = await http.get(uri).timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw 'La descarga ha tardado demasiado. Prueba otra vez.';
    } catch (_) {
      throw 'No se ha podido descargar. Comprueba el enlace y la conexión.';
    }
    if (r.statusCode != 200) throw 'El enlace no lleva a un paquete (error ${r.statusCode}).';
    if (r.bodyBytes.length > kMaxCaracteresPaquete * 2) throw 'El archivo es demasiado grande para ser un paquete.';
    final String texto = utf8.decode(r.bodyBytes, allowMalformed: true);
    if (texto.trimLeft().startsWith('<')) {
      throw 'Ese enlace abre una página, no el archivo. Busca el de descarga directa, o baja el archivo y elígelo aquí.';
    }
    return texto;
  }

  // Un paquete con once mil peleadores son casi 700 KB de JSON: se guarda
  // comprimido.
  static String _comprimir(String s) => comprimirTexto(s);

  static String _descomprimir(String s) => descomprimirTexto(s);
}
