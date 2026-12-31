// Lo que se cuenta en un combate de cada deporte: frases suyas y de nadie más.
//
// El jugador (diciembre de 2026): "que en texto no digan cosas que no son de ese
// deporte (...), además haz más diálogos para esas disciplinas que no sean
// repetitivas y sean solo de esas".
//
// Las frases están en tool/bancos/deportes/*.txt (tres idiomas) y llegan aquí por
// lib/deportes_banco.dart. [ajenaA] dice si una frase habla de otro deporte: la
// usa el narrador con lo que comparten todos y test/voz_de_deporte_test.dart con
// todo lo demás.
//
// Sin interfaz.
import 'dart:math';

import 'azar.dart';
import 'deportes_banco.dart';
import 'disciplinas.dart';
import 'variador.dart';

class VozDeDeporte {
  final Deporte deporte;
  final Variador _v;

  /// Con su propio azar: lo que se cuenta no cambia lo que pasa.
  VozDeDeporte(this.deporte, [Random? r]) : _v = Variador.suelto(r ?? nuevoAzar());

  static List<String> frases(Deporte d, String clave) => kBancoDeportes['${d.name}|$clave'] ?? const [];

  bool tiene(String clave) => frases(deporte, clave).isNotEmpty || _prestada(clave) != null;

  /// Una frase para [clave], sin repetir las últimas; null si el deporte no tiene
  /// nada de eso. {0} es quien actúa y {1}, el otro.
  String? di(String clave, [List<String> args = const []]) {
    if (frases(deporte, clave).isNotEmpty) {
      return fraseDeBanco(_v, kBancoDeportes, kBancoDeportesHuecos, '${deporte.name}|$clave', args);
    }
    final String? k = _prestada(clave);
    if (k == null) return null;
    // La del hermano, saltando las que cuentan algo que aquí no se hace.
    final List<String> l = kBancoDeportes[k]!;
    for (int n = 0; n < l.length * 2; n++) {
      final int i = _v.indice(k, l.length);
      if (_vale(l[i])) return rellenarHuecos(l[i], kBancoDeportesHuecos['$k#$i'], args);
    }
    return null;
  }

  /// Los torneos de golpeo se pelean con el motor de la jaula: lo que se cuenta
  /// de cada golpe lo toman de su hermano profesional.
  static const Map<Deporte, Deporte> _hermano = {
    Deporte.boxeoAmateur: Deporte.boxeo,
    Deporte.muayAmateur: Deporte.muayThai,
    Deporte.fullContact: Deporte.kickboxing,
    Deporte.sanda: Deporte.kickboxing,
  };

  static const Set<String> _delMotor = {
    'arbitro', 'cabeza', 'cae', 'clinch', 'combo', 'contra', 'contrako', 'cruce', 'cuerpo', 'estudio', 'falla', 'final.asalto', //
    'grada', 'nollega', 'paliza', 'piernas', 'sangre', 'tercera', 'tiempo',
  };

  static final RegExp _sinRodillasNiCodos = RegExp(r'rodill|\bcodo', caseSensitive: false);
  static final RegExp _sinPatadasBajas = RegExp(r'patada baja|pierna|muslo|espinilla', caseSensitive: false);

  bool _vale(String f) {
    if (ajenaA(deporte, f) != null) return false;
    if (deporte == Deporte.fullContact) return !_sinRodillasNiCodos.hasMatch(f) && !_sinPatadasBajas.hasMatch(f);
    if (deporte == Deporte.sanda) return !_sinRodillasNiCodos.hasMatch(f);
    return true;
  }

  /// La clave del banco del hermano de la que tirar; null, no hay.
  String? _prestada(String clave) {
    final Deporte? h = _hermano[deporte];
    if (h == null || !(_delMotor.contains(clave) || clave.startsWith('ko.'))) return null;
    if (deporte == Deporte.boxeoAmateur && clave == 'piernas') return null;
    if (deporte == Deporte.fullContact && (clave == 'piernas' || clave == 'clinch' || clave == 'ko.codo' || clave == 'ko.rodilla' || clave == 'ko.patadaBaja')) return null;
    if (deporte == Deporte.sanda && (clave == 'clinch' || clave == 'ko.codo' || clave == 'ko.rodilla')) return null;
    final String k = '${h.name}|$clave';
    return (kBancoDeportes[k]?.any(_vale) ?? false) ? k : null;
  }

  /// Lo que se dice siempre igual: un botón, el nombre de una falta.
  static String? fija(Deporte d, String clave) => frases(d, clave).firstOrNull;
}

const _ring = {Deporte.boxeo, Deporte.sinGuantes, Deporte.kickboxing, Deporte.muayThai, Deporte.lethwei};
const _conCuerdas = {..._ring, Deporte.boxeoAmateur, Deporte.muayAmateur, Deporte.fullContact};
const _estrangulan = {Deporte.callejera, Deporte.jiujitsu, Deporte.sinGi, Deporte.judo, Deporte.combatSambo, Deporte.soloSumision, Deporte.combateDeSuelo};
const _aLasPiernas = {Deporte.sinGi, Deporte.sambo, Deporte.combatSambo, Deporte.soloSumision, Deporte.combateDeSuelo};
const _patean = {
  Deporte.callejera, //
  Deporte.kickboxing, Deporte.muayThai, Deporte.lethwei, Deporte.sanda, Deporte.karate, Deporte.taekwondo, //
  Deporte.combatSambo, Deporte.muayAmateur, Deporte.fullContact,
};

const _guantes = {
  Deporte.boxeo, Deporte.kickboxing, Deporte.muayThai, Deporte.sanda, Deporte.combatSambo, Deporte.boxeoAmateur, Deporte.muayAmateur, Deporte.fullContact, //
};

/// Se compite con guantes.
bool conGuantes(Deporte d) => _guantes.contains(d);

/// Qué versión de una frase vale para quien compite en [d] (`Variador.claveEn`),
/// de la más suya a la de cualquiera.
List<String> sufijosDe(Deporte d, {bool? porVeladas}) {
  final bool velada = porVeladas ?? disciplina(d).formato == Formato.velada, cuerdas = _conCuerdas.contains(d);
  return [
    cuerdas || d == Deporte.sanda || d == Deporte.callejera ? 'golpeo' : 'tapiz',
    if (!velada) 'torneo' else if (cuerdas || d == Deporte.callejera) 'velada',
    'otro',
  ];
}

/// Palabras que solo pueden salir donde existen. Lo que no está aquí vale en
/// todos.
final List<(RegExp, Set<Deporte>)> _soloDe = [
  (r'\bjaula|octógono|\breja\b|\bMMA\b', <Deporte>{}),
  (r'\bcuerdas?\b|\bring\b|\blona\b|\bcampana\b', _conCuerdas),
  (r'\bplataforma\b', {Deporte.sanda}),
  (r'\btatami', {Deporte.judo, Deporte.karate, Deporte.jiujitsu}),
  (r'\btapiz\b', {Deporte.libre, Deporte.greco, Deporte.universitaria, Deporte.sambo, Deporte.combatSambo, Deporte.sinGi, Deporte.soloSumision, Deporte.combateDeSuelo}),
  (r'\bippon\b|waza-ari|\byuko\b|\bhajime\b', {Deporte.judo, Deporte.karate}),
  (r'\bshidos?\b|uchi-mata|seoi-nage|osoto-gari|judogi|osaekomi|ne-waza', {Deporte.judo}),
  (r'gam-jeom|\bsensor|\bchagi\b', {Deporte.taekwondo}),
  (r'\bpetos?\b', {Deporte.taekwondo, Deporte.sanda, Deporte.muayAmateur}),
  (r'\bpatad|\bpatea|\bespinilla\b', _patean),
  (r'\brodillaz|rodilla en salto|rodilla al (estómago|hígado)', {Deporte.kickboxing, Deporte.muayThai, Deporte.lethwei, Deporte.combatSambo, Deporte.muayAmateur, Deporte.callejera}),
  (r'\bcodazo|(?<=^|[.!] )codo (de|corto)\b|\bcodo giratorio', {Deporte.muayThai, Deporte.lethwei, Deporte.combatSambo, Deporte.muayAmateur, Deporte.callejera}),
  (r'\bcabezazo', {Deporte.lethwei, Deporte.callejera}),
  (r'lekkha moun|\bhne\b|birmania', {Deporte.lethwei}),
  (r'mongkol|wai kru|\bteep\b', {Deporte.muayThai, Deporte.muayAmateur}),
  (r'estrangula|mataleón|guillotina|\btriángulo', _estrangulan),
  (r'llave de (pierna|talón)', _aLasPiernas),
  (r'\bkimono', {Deporte.jiujitsu}),
  (r'\bsolapa', {Deporte.jiujitsu, Deporte.judo, Deporte.sambo, Deporte.combatSambo}),
  (r'\braspad|pase de guardia|\bmontada\b', {Deporte.jiujitsu, Deporte.sinGi, Deporte.soloSumision, Deporte.combateDeSuelo}),
  (r'\bpalmas\b', {Deporte.combateDeSuelo}),
  (r'\bsuplex\b', {Deporte.greco, Deporte.libre}),
  (r'muerte súbita|\bfacultad\b', {Deporte.universitaria}),
  (r'\bcuenta de (ocho|diez)\b|\bjab(?!\p{L})|\bcrochet\b|\buppercut\b', {..._conCuerdas, Deporte.sanda, Deporte.combatSambo, Deporte.callejera}),
  (r'\bclinch\b', {Deporte.muayThai, Deporte.lethwei, Deporte.muayAmateur, Deporte.callejera}),
  (r'\bderribos?\b', {Deporte.jiujitsu, Deporte.sinGi, Deporte.soloSumision, Deporte.combateDeSuelo, Deporte.libre, Deporte.greco, Deporte.universitaria, Deporte.combatSambo, Deporte.sambo, Deporte.callejera}),
].map((x) => (RegExp(x.$1, caseSensitive: false, unicode: true), x.$2)).toList();

/// Lo primero que [texto] (en español) dice y no es de [d]; null, si todo vale.
String? ajenaA(Deporte d, String texto) {
  for (final (RegExp re, Set<Deporte> de) in _soloDe) {
    if (de.contains(d)) continue;
    final String? m = re.firstMatch(texto)?.group(0);
    if (m != null) return m;
  }
  return null;
}
