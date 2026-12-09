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

import '../app_lang.dart';
import 'es_en.dart';
import 'es_pt.dart';

/// Los diccionarios por idioma: plantilla española → traducida.
const Map<String, Map<String, String>> kDiccionarios = {'en': kEsEn, 'pt': kEsPt};

/// Texto en el idioma activo. En español, tal cual.
String traducir(String texto) {
  if (appLang == 'es' || texto.isEmpty) return texto;
  final _Idioma? i = _idioma(appLang);
  if (i == null) return texto;
  return i.traducir(texto);
}

/// Lo mismo para un idioma concreto (lo usan los tests).
String traducirA(String idioma, String texto) {
  if (idioma == 'es' || texto.isEmpty) return texto;
  final _Idioma? i = _idioma(idioma);
  return i == null ? texto : i.traducir(texto);
}

final Map<String, _Idioma> _idiomas = {};

_Idioma? _idioma(String codigo) {
  final Map<String, String>? d = kDiccionarios[codigo];
  if (d == null) return null;
  return _idiomas[codigo] ??= _Idioma(d);
}

final RegExp _hueco = RegExp(r'\{(\d+)(\?([^:{}]*):([^{}]*))?\}');
final RegExp _letra = RegExp(r'[A-Za-zÁÉÍÓÚÑÜáéíóúñü]');

class _Plantilla {
  final RegExp patron;
  final String destino;
  /// El trozo fijo más largo, en minúsculas: si no está en la frase, ni se prueba.
  final String fijo;
  /// Todo el texto fijo: las de más texto son las más concretas y van antes.
  final int largo;

  _Plantilla(this.patron, this.destino, this.fijo, this.largo);
}

class _Idioma {
  final Map<String, String> exacto;
  final Map<String, String> sinMayusculas = {};
  final List<_Plantilla> plantillas = [];
  final LinkedHashMap<String, String> _cache = LinkedHashMap();

  _Idioma(this.exacto) {
    exacto.forEach((es, otro) {
      if (!es.contains('{')) {
        sinMayusculas.putIfAbsent(es.toLowerCase(), () => otro);
        return;
      }
      // Lo fijo de la plantilla tiene que tener chicha: '{0} {1}' casaría con todo.
      final String fijo = es.replaceAll(_hueco, '');
      // Tres letras, o dos si la plantilla empieza por texto (" en {0}").
      final int letras = _letra.allMatches(fijo).length;
      if (letras < 2 || (letras < 3 && es.startsWith('{'))) return;
      final StringBuffer p = StringBuffer('^');
      int desde = 0;
      for (final m in _hueco.allMatches(es)) {
        p.write(RegExp.escape(es.substring(desde, m.start)));
        p.write('(.*?)');
        desde = m.end;
      }
      p.write(RegExp.escape(es.substring(desde)));
      p.write(r'$');
      final String clave = es.replaceAll(_hueco, '\u0000').split('\u0000').fold('', (a, b) => b.length > a.length ? b : a);
      // Una plantilla en mayúsculas ("ASALTO {0}") solo casa con texto en
      // mayúsculas; las demás, sin distinguir ("Asalto {0}" casa con "ASALTO 3").
      final bool mayusculas = _letra.allMatches(fijo).every((m) => m.group(0) == m.group(0)!.toUpperCase());
      plantillas.add(_Plantilla(RegExp(p.toString(), caseSensitive: mayusculas, dotAll: true), otro,
          clave.toLowerCase(), fijo.length));
    });
    // Las de más texto fijo primero: son las más concretas.
    plantillas.sort((a, b) => b.largo.compareTo(a.largo));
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
    final String minus = linea.toLowerCase();
    for (final p in plantillas) {
      if (p.fijo.isNotEmpty && !minus.contains(p.fijo)) continue;
      if (p.patron.hasMatch(linea)) return p.largo;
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
    final String minus = linea.toLowerCase();
    for (final p in plantillas) {
      if (p.fijo.isNotEmpty && !minus.contains(p.fijo)) continue;
      final RegExpMatch? m = p.patron.firstMatch(linea);
      if (m == null) continue;
      final List<String> valores = [
        for (int g = 1; g <= m.groupCount; g++) _valor(m.group(g) ?? '', profundidad + 1),
      ];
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
      final int i = traducido.indexOf(_letra);
      if (i >= 0) return traducido.substring(0, i) + traducido[i].toLowerCase() + traducido.substring(i + 1);
    }
    return traducido;
  }
}
