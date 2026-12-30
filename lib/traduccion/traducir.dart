// La traducción de lo que se pinta.
//
// El juego genera sus textos en español: noticias, avisos, eventos, rótulos.
// Muchos se componen con datos ("{0} gana a {1}") y algunos se comparan en la
// lógica ("Rebelde", "se retiró") o se guardan en la partida (las noticias).
// Cambiarlos en origen rompería la lógica y las partidas guardadas, así que
// se traducen al pintarlos: `Tx` (lib/widgets/tx.dart) pasa cada texto por
// [traducir] antes de enseñarlo.
//
// El diccionario (lib/traduccion/es_en.dart y es_pt.dart) va de la plantilla
// en español a la traducida. Los huecos son `{0}`, `{1}`... en el orden en
// que aparecen en español; la traducción puede usarlos en cualquier orden.
// Un hueco con forma `{1?s:}` escribe "s" si lo que había en ese hueco no
// estaba vacío y nada si lo estaba: es como se resuelven los plurales que en
// español van dentro de la interpolación (`método${n == 1 ? '' : 's'}`).
//
// Cómo se busca, por orden:
//   1. la frase entera, tal cual;
//   2. la frase sin distinguir mayúsculas (se devuelve con las de la frase:
//      "NUEVO PUPILO" sale "NEW PUPIL");
//   3. las plantillas con huecos, y lo que cae en un hueco se traduce también
//      si es una palabra del diccionario ("golpeo" → "striking");
//   4. línea a línea si hay saltos, y trozo a trozo si está partida con " · ".
// Lo que no se encuentra se deja como está.
//
// El test test/traduccion_test.dart comprueba que todo el texto del código
// tiene su traducción en los dos idiomas.
import 'dart:collection';
import 'dart:typed_data';

import '../app_lang.dart';
import 'es_en.dart';
import 'es_pt.dart';

/// Los diccionarios por idioma: plantilla española → traducida.
const Map<String, Map<String, String>> kDiccionarios = {'en': kEsEn, 'pt': kEsPt};

/// Texto en el idioma activo. En español, tal cual.
/// Se está viendo una pelea en la calle: ni jaula, ni reja, ni lona. Lo pone la
/// pantalla de la pelea mientras dura.
bool peleaEnLaCalle = false;

String traducir(String texto) {
  if (texto.isEmpty) return texto;
  final String t;
  if (appLang == 'es') {
    t = pulir(texto, 'es');
  } else {
    final _Idioma? i = _idioma(appLang);
    if (i == null) return texto;
    t = pulir(i.traducir(texto), appLang);
  }
  return peleaEnLaCalle ? sinJaula(t, appLang) : t;
}

/// Las frases de la jaula, dichas en la calle.
String sinJaula(String texto, String idioma) {
  String t = texto;
  for (final (RegExp re, String por) in _deLaCalle[idioma] ?? const <(RegExp, String)>[]) {
    t = t.replaceAllMapped(re, (m) {
      final String v = m[0]!;
      // Respeta la mayúscula del principio y los rótulos en mayúsculas.
      if (v.length > 1 && v == v.toUpperCase()) return por.toUpperCase();
      return v[0] == v[0].toUpperCase() ? '${por[0].toUpperCase()}${por.substring(1)}' : por;
    });
  }
  return t;
}

final Map<String, List<(RegExp, String)>> _deLaCalle = {
  for (final e in {
    'es': {
      'de la jaula': 'del corro', 'a la jaula': 'al corro', 'la jaula': 'el corro', 'jaula': 'corro',
      'del octógono': 'del corro', 'al octógono': 'al corro', 'el octógono': 'el corro', 'octógono': 'corro',
      'contra la reja': 'contra las vallas', 'la reja': 'las vallas', 'reja': 'valla',
      'de la lona': 'del suelo', 'a la lona': 'al suelo', 'la lona': 'el suelo', 'lona': 'suelo',
    },
    'en': {'the cage': 'the circle', 'cage': 'circle', 'octagon': 'circle', 'fence': 'barriers', 'canvas': 'pavement'},
    'pt': {
      'na grade': 'nas barreiras', 'à grade': 'às barreiras', 'da grade': 'das barreiras', 'a grade': 'as barreiras', 'grade': 'barreiras',
      'do octógono': 'da roda', 'no octógono': 'na roda', 'o octógono': 'a roda', 'octógono': 'roda',
      'na lona': 'no chão', 'à lona': 'ao chão', 'da lona': 'do chão', 'a lona': 'o chão', 'lona': 'chão',
    },
  }.entries)
    e.key: [
      for (final x in e.value.entries) (RegExp('(?<![\\p{L}])${x.key}(?![\\p{L}])', caseSensitive: false, unicode: true), x.value),
    ],
};

/// Lo que solo se estropea al juntar trozos: el punto de «Jr.» y el de la frase
/// («Jr..»), «de el Grand Prix» y «1 meses». Se arregla al pintar, así vale
/// también para lo que ya estaba guardado.
String pulir(String texto, String idioma) {
  final RegExp? sobra = _sucio[idioma];
  if (sobra == null || !sobra.hasMatch(texto)) return texto;
  String t = texto.replaceAll(_dosPuntos, '.');
  if (idioma == 'es') {
    t = t
        .replaceAllMapped(_contraccion, (m) => m[1] == 'de' ? 'del' : 'al')
        .replaceAll('Han pasado 1 años', 'Ha pasado 1 año');
  }
  return t.replaceAllMapped(_plural[idioma]!, (m) => '1 ${_singular[idioma]![m[1]]}');
}

/// Dos puntos seguidos que no son puntos suspensivos.
final RegExp _dosPuntos = RegExp(r'(?<!\.)\.\.(?!\.)');
final RegExp _contraccion = RegExp(r'(?<![\p{L}])(de|a) el(?![\p{L}])', unicode: true);
const Map<String, Map<String, String>> _singular = {
  'es': {'meses': 'mes', 'años': 'año', 'combates': 'combate', 'peleas': 'pelea', 'semanas': 'semana', 'días': 'día', 'victorias': 'victoria', 'derrotas': 'derrota', 'defensas': 'defensa', 'puestos': 'puesto', 'seguidores': 'seguidor', 'cinturones': 'cinturón'},
  'en': {'months': 'month', 'years': 'year', 'fights': 'fight', 'weeks': 'week', 'days': 'day', 'wins': 'win', 'losses': 'loss', 'defenses': 'defense', 'followers': 'follower', 'belts': 'belt'},
  'pt': {'meses': 'mês', 'anos': 'ano', 'lutas': 'luta', 'semanas': 'semana', 'dias': 'dia', 'vitórias': 'vitória', 'derrotas': 'derrota', 'defesas': 'defesa', 'seguidores': 'seguidor', 'cinturões': 'cinturão'},
};
final Map<String, RegExp> _plural = {
  for (final e in _singular.entries) e.key: RegExp('(?<![\\d.,/-])1 (${e.value.keys.join('|')})(?![\\p{L}])', unicode: true),
};
final Map<String, RegExp> _sucio = {
  for (final e in _singular.entries)
    e.key: RegExp('(?<!\\.)\\.\\.(?!\\.)|${e.key == 'es' ? '(?<![\\p{L}])(?:de|a) el(?![\\p{L}])|' : ''}(?<![\\d.,/-])1 (?:${e.value.keys.join('|')})(?![\\p{L}])', unicode: true),
};

/// Lo mismo para un idioma concreto (lo usan los tests).
String traducirA(String idioma, String texto) {
  if (idioma == 'es' || texto.isEmpty) return texto;
  final _Idioma? i = _idioma(idioma);
  return i == null ? texto : i.traducir(texto);
}

/// Deja listo el idioma activo poco a poco, sin parar la pantalla: son veinte
/// mil frases. En español no hay nada que hacer.
Future<void> prepararTraduccion() async {
  final _Idioma? i = appLang == 'es' ? null : _idioma(appLang);
  while (i != null && !i.prepara(400)) {
    await Future<void>.delayed(const Duration(milliseconds: 4));
  }
}

final Map<String, _Idioma> _idiomas = {};

_Idioma? _idioma(String codigo) {
  final Map<String, String>? d = kDiccionarios[codigo];
  if (d == null) return null;
  return _idiomas[codigo] ??= _Idioma(d);
}

final RegExp _hueco = RegExp(r'\{(\d+)(\?([^:{}]*):([^{}]*))?\}');
final RegExp _letra = RegExp(r'[A-Za-zÁÉÍÓÚÑÜáéíóúñü]');
final List<int> _acentosBajos = 'áéíóúñü'.codeUnits;
final List<int> _acentosAltos = 'ÁÉÍÓÚÑÜ'.codeUnits;

class _Plantilla {
  /// La frase en español, con sus huecos.
  final String origen;
  final String destino;
  /// El trozo fijo más largo, en minúsculas: si no está en la frase, ni se prueba.
  final String fijo;
  /// Todo el texto fijo: las de más texto son las más concretas y van antes.
  final int largo;
  final bool mayusculas;

  _Plantilla(this.origen, this.destino, this.fijo, this.largo, this.mayusculas);

  /// Lo fijo de cada lado de los huecos. Se parte la primera vez que una frase
  /// puede ser suya: son miles, y en una partida se usan unas pocas.
  late final List<String> _trozos = (mayusculas ? origen : origen.toLowerCase()).split(_hueco);

  /// Lo que cae en cada hueco si [linea] es de esta plantilla; si no, null. Cada
  /// hueco se queda con lo menos posible, como `^trozo(.*?)trozo(.*?)trozo$`: si
  /// el primer sitio donde cabe un trozo no vale, los de después tampoco.
  List<String>? valoresEn(String linea, String minus) {
    final String donde = mayusculas ? linea : minus;
    final List<String> t = _trozos;
    if (!donde.startsWith(t.first)) return null;
    final int fin = donde.length - t.last.length;
    int desde = t.first.length;
    if (fin < desde || !donde.endsWith(t.last)) return null;
    final List<String> r = [];
    for (int i = 1; i < t.length - 1; i++) {
      final int n = donde.indexOf(t[i], desde);
      if (n < 0 || n + t[i].length > fin) return null;
      r.add(linea.substring(desde, n));
      desde = n + t[i].length;
    }
    return r..add(linea.substring(desde, fin));
  }
}

/// En minúsculas y con el mismo largo: hay letras (la İ turca) que en
/// minúsculas ocupan dos, y descolocarían los huecos.
String _enMinusculas(String s) {
  final String m = s.toLowerCase();
  if (m.length == s.length) return m;
  final StringBuffer b = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    final String c = s[i].toLowerCase();
    b.write(c.length == 1 ? c : s[i]);
  }
  return b.toString();
}

/// Las plantillas, buscadas por cuatro letras seguidas de su trozo fijo (las
/// menos corrientes que tenga). De una frase solo se prueban las que las llevan:
/// recorrerlas todas costaba de 2 a 4 ms por frase en un PC, y bastante más en
/// un móvil. Salen en el mismo orden, así que la traducción es la misma.
class _Plantillas {
  static const int _letras = 4, _cajones = 1 << 16;

  final List<_Plantilla> todas;

  /// La primera de cada cajón y la siguiente a cada una; -1, no hay más.
  final Int32List _primera = Int32List(_cajones)..fillRange(0, _cajones, -1);
  late final Int32List _siguiente = Int32List(todas.length)..fillRange(0, todas.length, -1);

  /// Las de un trozo fijo más corto: se prueban siempre.
  final List<int> _cortas = [];

  _Plantillas(this.todas) {
    final Int32List veces = Int32List(_cajones);
    for (final p in todas) {
      for (int i = 0; i + _letras <= p.fijo.length; i++) {
        veces[_cajon(p.fijo, i)]++;
      }
    }
    for (int n = 0; n < todas.length; n++) {
      final String f = todas[n].fijo;
      if (f.length < _letras) {
        _cortas.add(n);
        continue;
      }
      int mejor = _cajon(f, 0);
      for (int i = 1; i + _letras <= f.length; i++) {
        final int c = _cajon(f, i);
        if (veces[c] < veces[mejor]) mejor = c;
      }
      _siguiente[n] = _primera[mejor];
      _primera[mejor] = n;
    }
  }

  static int _cajon(String s, int i) =>
      (((s.codeUnitAt(i) * 31 + s.codeUnitAt(i + 1)) * 31 + s.codeUnitAt(i + 2)) * 31 + s.codeUnitAt(i + 3)) & (_cajones - 1);

  /// Las que pueden casar con [minus] (una frase en minúsculas), en orden.
  Iterable<_Plantilla> para(String minus) sync* {
    final List<int> l = [..._cortas];
    for (int i = 0; i + _letras <= minus.length; i++) {
      for (int n = _primera[_cajon(minus, i)]; n >= 0; n = _siguiente[n]) {
        l.add(n);
      }
    }
    l.sort();
    int antes = -1;
    for (final n in l) {
      if (n == antes) continue;
      antes = n;
      final _Plantilla p = todas[n];
      if (p.fijo.isEmpty || minus.contains(p.fijo)) yield p;
    }
  }
}

class _Idioma {
  final Map<String, String> exacto;
  final LinkedHashMap<String, String> _cache = LinkedHashMap();

  _Idioma(this.exacto);

  final Map<String, String> _sinMayusculas = {};
  final List<_Plantilla> _crudas = [];
  late final Iterator<MapEntry<String, String>> _porHacer = exacto.entries.iterator;
  _Plantillas? _hechas;

  /// Las frases sin distinguir mayúsculas y las plantillas. Se preparan a trozos
  /// con el menú en pantalla ([prepararTraduccion]); si hacen falta antes, enteras.
  Map<String, String> get sinMayusculas {
    if (_hechas == null) prepara(exacto.length + 1);
    return _sinMayusculas;
  }

  _Plantillas get plantillas {
    if (_hechas == null) prepara(exacto.length + 1);
    return _hechas!;
  }

  /// Prepara [cuantas] frases más. True cuando ya están todas.
  bool prepara(int cuantas) {
    if (_hechas != null) return true;
    for (int n = 0; n < cuantas; n++) {
      if (!_porHacer.moveNext()) {
        // Las de más texto fijo primero: son las más concretas.
        _crudas.sort((a, b) => b.largo.compareTo(a.largo));
        _hechas = _Plantillas(_crudas);
        return true;
      }
      final String es = _porHacer.current.key;
      if (es.contains('{')) {
        _apuntarPlantilla(es, _porHacer.current.value);
      } else {
        _sinMayusculas.putIfAbsent(es.toLowerCase(), () => _porHacer.current.value);
      }
    }
    return false;
  }

  void _apuntarPlantilla(String es, String otro) {
    // Lo fijo de la plantilla, y el trozo más largo.
    int largo = 0, letras = 0, desde = 0;
    bool minusculas = false;
    String clave = '';
    void trozo(int hasta) {
      for (int i = desde; i < hasta; i++) {
        final int c = es.codeUnitAt(i);
        final bool baja = c >= 0x61 && c <= 0x7A || _acentosBajos.contains(c);
        if (baja) minusculas = true;
        if (baja || c >= 0x41 && c <= 0x5A || _acentosAltos.contains(c)) letras++;
      }
      largo += hasta - desde;
      if (hasta - desde > clave.length) clave = es.substring(desde, hasta);
    }

    for (int i = es.indexOf('{'); i >= 0; i = es.indexOf('{', i)) {
      final Match? h = _hueco.matchAsPrefix(es, i);
      if (h == null) {
        i++;
        continue;
      }
      trozo(i);
      desde = i = h.end;
    }
    trozo(es.length);
    // Tiene que tener chicha: '{0} {1}' casaría con todo. Tres letras, o dos si
    // la plantilla empieza por texto (" en {0}").
    if (letras < 2 || (letras < 3 && es.startsWith('{'))) return;
    // Una plantilla en mayúsculas ("ASALTO {0}") solo casa con texto en
    // mayúsculas; las demás, sin distinguir ("Asalto {0}" casa con "ASALTO 3").
    _crudas.add(_Plantilla(es, otro, clave.toLowerCase(), largo, !minusculas));
  }

  String traducir(String texto) {
    final String? hecho = _cache[texto];
    if (hecho != null) return hecho;
    final String r = _frase(texto);
    _cache[texto] = r;
    if (_cache.length > 6000) _cache.remove(_cache.keys.first);
    return r;
  }

  /// El reloj de la narración del combate: "[R1 | 04:00] ".
  static final RegExp _reloj = RegExp(r'^\[R\d+ \| \d+:\d+\] ');

  String _frase(String texto) {
    // Lo narrado lleva delante el reloj, y detrás a veces otra frase que ya
    // viene traducida (el público): cada cosa por su lado.
    final String? reloj = _reloj.firstMatch(texto)?.group(0);
    if (reloj != null) return '$reloj${_narrado(texto.substring(reloj.length))}';
    if (texto.contains('\n')) {
      // Línea a línea, que es como está el diccionario: entera, una plantilla con
      // un hueco al final se tragaría las demás líneas sin traducir.
      final List<String> lineas = texto.split('\n');
      final List<String?> hechas = [for (final l in lineas) _linea(l)];
      if (Iterable<int>.generate(lineas.length).any((i) => hechas[i] != null && lineas[i].trim().isNotEmpty)) {
        return [for (int i = 0; i < lineas.length; i++) hechas[i] ?? _porTrozos(lineas[i])].join('\n');
      }
    }
    final String? una = _linea(texto);
    if (una != null) {
      // Una plantilla puede tragarse una línea hecha de trozos con " · ":
      // "-{0} moral" casaba con "-2 satisfacción de la promotora · -1 moral" y
      // el primer trozo se quedaba en español. Si cada trozo se sabe, por trozos.
      if (exacto.containsKey(texto) || sinMayusculas.containsKey(texto.toLowerCase())) return una;
      if (_seSabeCadaTrozo(texto)) return _porTrozos(texto);
      return una;
    }
    if (texto.contains('\n')) return texto.split('\n').map(_porTrozos).join('\n');
    return _porTrozos(texto);
  }

  bool _seSabeCadaTrozo(String linea) {
    for (final sep in const ['  ·  ', ' · ']) {
      if (!linea.contains(sep)) continue;
      return linea.split(sep).every((t) => _linea(t) != null);
    }
    return false;
  }

  String _narrado(String texto) {
    if (texto.contains('\n')) return texto.split('\n').map(_narrado).join('\n');
    // La que tenga más texto suyo en el diccionario, la frase entera o la primera
    // parte: "{0} con {1}" casa con casi todo.
    int mejor = _cuantoSuyo(texto);
    int corte = -1;
    for (int i = texto.indexOf('. '); i > 0; i = texto.indexOf('. ', i + 1)) {
      final int n = _cuantoSuyo(texto.substring(0, i + 1));
      if (n <= mejor) continue;
      mejor = n;
      corte = i;
    }
    if (corte > 0) {
      final String resto = texto.substring(corte + 2);
      return '${_linea(texto.substring(0, corte + 1))} ${_cuantoSuyo(resto) > 12 ? _linea(resto) : resto}';
    }
    final String? una = _linea(texto);
    if (una != null) return una;
    return _porTrozos(texto);
  }

  /// Cuánto texto fijo tiene lo que casa con [linea]. Cero, si nada.
  int _cuantoSuyo(String linea) {
    if (exacto.containsKey(linea) || sinMayusculas.containsKey(linea.toLowerCase())) return linea.length;
    final String minus = _enMinusculas(linea);
    for (final p in plantillas.para(minus)) {
      if (p.valoresEn(linea, minus) != null) return p.largo;
    }
    return 0;
  }

  /// Partida con " · ": cada trozo por su cuenta.
  String _porTrozos(String linea, {int profundidad = 0}) {
    for (final sep in const ['  ·  ', ' · ']) {
      if (!linea.contains(sep)) continue;
      return linea.split(sep).map((t) => _linea(t, profundidad: profundidad) ?? t).join(sep);
    }
    return linea;
  }

  /// Una línea: exacta, sin mayúsculas o por plantilla. Null si no se sabe.
  String? _linea(String linea, {int profundidad = 0}) {
    if (linea.trim().isEmpty) return linea;
    final String? e = exacto[linea];
    if (e != null) return e;
    // Espacios alrededor: se traducen por dentro y se conservan.
    final String recortada = linea.trim();
    if (recortada.length != linea.length) {
      final String? dentro = _linea(recortada, profundidad: profundidad);
      if (dentro == null) return null;
      final int inicio = linea.indexOf(recortada);
      return linea.substring(0, inicio) + dentro + linea.substring(inicio + recortada.length);
    }
    final String? s = sinMayusculas[linea.toLowerCase()];
    if (s != null) return _comoEl(linea, s);
    final String? lista = _enumeracion(linea);
    if (lista != null) return lista;
    // Dentro de un hueco se buscan plantillas una vez más, no más hondo.
    if (profundidad > 1) return null;
    final String minus = _enMinusculas(linea);
    for (final p in plantillas.para(minus)) {
      final List<String>? huecos = p.valoresEn(linea, minus);
      if (huecos == null) continue;
      final List<String> valores = [for (final h in huecos) _valor(h, profundidad + 1)];
      final String r = p.destino.replaceAllMapped(_hueco, (h) {
        final int n = int.parse(h.group(1)!);
        final String v = n < valores.length ? valores[n] : '';
        if (h.group(2) == null) return v;
        return v.isNotEmpty ? h.group(3)! : h.group(4)!;
      });
      return _comoEl(linea, r);
    }
    return null;
  }

  /// "Jab + Movimiento", "Derribos o Clinch": solo si se sabe cada parte.
  String? _enumeracion(String linea) {
    for (final (sep, en, pt) in const [(' + ', ' + ', ' + '), (' o ', ' or ', ' ou '), (' y ', ' and ', ' e ')]) {
      if (!linea.contains(sep)) continue;
      final List<String> hechas = [];
      for (final String parte in linea.split(sep)) {
        final String? t = exacto[parte] ?? sinMayusculas[parte.toLowerCase()];
        if (t == null) break;
        hechas.add(exacto.containsKey(parte) ? t : _comoEl(parte, t));
      }
      if (hechas.length == linea.split(sep).length) return hechas.join(identical(exacto, kEsPt) ? pt : en);
    }
    return null;
  }

  /// Lo que cae en un hueco: si es una palabra o frase del diccionario, se
  /// traduce; si no (un nombre, un número), se deja.
  String _valor(String v, int profundidad) {
    if (v.isEmpty || !_letra.hasMatch(v)) return v;
    final String? r = _linea(v, profundidad: profundidad);
    if (r != null) return r;
    // Un trozo opcional que se añade con " · " ("  ·  3 objetivos cumplidos").
    return v.contains('·') ? _porTrozos(v, profundidad: profundidad) : v;
  }

  /// Devuelve [traducido] con las mayúsculas de [original]: todo en
  /// mayúsculas, o la primera en minúscula si el original empezaba así.
  String _comoEl(String original, String traducido) {
    final Iterable<String> letras = _letra.allMatches(original).map((m) => m.group(0)!);
    if (letras.length >= 2 && letras.every((l) => l == l.toUpperCase())) return traducido.toUpperCase();
    // Empezaba en minúscula (una palabra dentro de una frase): también la traducida.
    final String? primera = letras.isEmpty ? null : letras.first;
    if (primera != null && primera != primera.toUpperCase() && original.startsWith(primera)) {
      // La del diccionario puede ser un rótulo entero en mayúsculas: bajar solo
      // la primera dejaba «mUAY THAI». Las siglas, cortas, se quedan.
      final String suyas = _letra.allMatches(traducido).map((m) => m.group(0)!).join();
      if (suyas.length >= 5 && suyas == suyas.toUpperCase()) return traducido.toLowerCase();
      final int i = traducido.indexOf(_letra);
      if (i >= 0) return traducido.substring(0, i) + traducido[i].toLowerCase() + traducido.substring(i + 1);
    }
    return traducido;
  }
}
