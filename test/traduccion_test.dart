// El juego genera su texto en español y lo traduce al pintarlo (`Tx`, ver
// lib/traduccion/traducir.dart). Estos tests impiden que un texto nuevo se
// quede sin traducir: sacan del código las mismas plantillas que
// tool/traduccion/extraer.py y comprueban que cada una tiene su entrada en
// inglés y en portugués.
//
// Si falla: escribir el bloque ES/EN/PT en tool/traduccion/*.txt y correr
// `python tool/traduccion/generar.py`. Ver tool/traduccion/LEEME.md.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/traduccion/es_en.dart';
import 'package:mma_manager/traduccion/es_pt.dart';
import 'package:mma_manager/traduccion/traducir.dart';

// ── La extracción: la misma que tool/traduccion/extraer.py ───────────────────

const Set<String> _excluir = {
  'fighter_database.dart', 'atletas_banco.dart', 'historicos.dart', 'app_lang.dart', 'eventos_texto.dart', 'narrativa.dart', 'name_pools.dart',
  'medidas.dart', // solo para las pruebas: no se enseña nunca
  'es_en.dart', 'es_pt.dart', 'traducir.dart', 'tx.dart', 'nombres_abril.dart', 'prensa_claves.dart',
  'prospectos.dart', 'cercanos_nombres.dart', 'continentes.dart',
  // Trozos de las técnicas y de las frases para elegir su dibujo: no se pintan.
  'tipos.dart', 'gestos.dart',
  // Las palabras de cada deporte: patrones para vigilar, no texto.
  'voz_de_deporte.dart',
  // Los luchadores en 3D: solo nombres de clips y avisos de depuración.
  'resumen_3d.dart',
  // Los nombres de lo que trae el navegador para comprimir.
  'compresion_web.dart',
};

final RegExp _letra = RegExp(r'[A-Za-zÁÉÍÓÚÑÜáéíóúñü]');
final RegExp _acento = RegExp(r'[ÁÉÍÓÚÑÜáéíóúñü¿¡]');
final RegExp _ident = RegExp(r'^[a-z][A-Za-z0-9]*$');
final RegExp _palabras = RegExp(r'^[a-záéíóúñü]{3,}( [a-záéíóúñü]+)*$');
final RegExp _alnum = RegExp(r'[\p{L}\p{N}]', unicode: true);
final RegExp _variable = RegExp(r'\$[A-Za-z_][A-Za-z0-9_]*');

bool _esComilla(String c) => c == "'" || c == '"';
bool _esPalabra(String c) => c == '_' || _alnum.hasMatch(c);

int _saltarEspacio(String src, int i) {
  final int n = src.length;
  while (i < n) {
    if (' \t\r\n'.contains(src[i])) {
      i++;
    } else if (src.startsWith('//', i)) {
      final int j = src.indexOf('\n', i);
      i = j < 0 ? n : j;
    } else if (src.startsWith('/*', i)) {
      final int j = src.indexOf('*/', i);
      i = j < 0 ? n : j + 2;
    } else {
      break;
    }
  }
  return i;
}

/// El literal que empieza en [i] (la comilla o la r): su texto, con lo
/// interpolado como \u0001, y dónde acaba. Los literales de dentro de las
/// interpolaciones van a [anidados].
(String, int) _unLiteral(String src, int i, List<String> anidados) {
  final bool raw = src[i] == 'r';
  if (raw) i++;
  final String c = src[i];
  final String q = src.startsWith(c * 3, i) ? c * 3 : c;
  int j = i + q.length;
  final int n = src.length;
  final StringBuffer out = StringBuffer();
  while (j < n) {
    if (src.startsWith(q, j)) return (out.toString(), j + q.length);
    final String ch = src[j];
    if (!raw && ch == r'\') {
      final String s = j + 1 < n ? src[j + 1] : '';
      out.write(s == 'n' ? '\n' : (s == 't' ? '\t' : s));
      j += 2;
      continue;
    }
    if (!raw && ch == r'$') {
      if (src.startsWith(r'${', j)) {
        int k = j + 2;
        int d = 1;
        while (k < n && d > 0) {
          if (_esComilla(src[k])) {
            final (t, fin) = _unLiteral(src, k, anidados);
            anidados.add(t);
            k = fin;
            continue;
          }
          if (src[k] == '{') {
            d++;
          } else if (src[k] == '}') {
            d--;
          }
          k++;
        }
        out.write('\u0001');
        j = k;
        continue;
      }
      final Match? m = _variable.matchAsPrefix(src, j);
      if (m != null) {
        out.write('\u0001');
        j = m.end;
        continue;
      }
    }
    out.write(ch);
    j++;
  }
  return (out.toString(), n);
}

/// Las cadenas del archivo, con los literales seguidos ya unidos. Las de
/// dentro de una interpolación llevan delante \u0002.
List<String> _literales(String src) {
  final List<String> res = [];
  final List<String> anidados = [];
  int i = 0;
  final int n = src.length;
  while (i < n) {
    if (src.startsWith('//', i)) {
      final int j = src.indexOf('\n', i);
      i = j < 0 ? n : j;
      continue;
    }
    if (src.startsWith('/*', i)) {
      final int j = src.indexOf('*/', i);
      i = j < 0 ? n : j + 2;
      continue;
    }
    final String ch = src[i];
    final bool esLit = _esComilla(ch) ||
        (ch == 'r' && i + 1 < n && _esComilla(src[i + 1]) && (i == 0 || !_esPalabra(src[i - 1])));
    if (esLit) {
      final int inicioLinea = i == 0 ? 0 : src.lastIndexOf('\n', i - 1) + 1;
      final String cabeza = src.substring(inicioLinea, i).trimLeft();
      var (texto, fin) = _unLiteral(src, i, anidados);
      int k = _saltarEspacio(src, fin);
      while (k < n && (_esComilla(src[k]) || (src[k] == 'r' && k + 1 < n && _esComilla(src[k + 1])))) {
        final (t2, fin2) = _unLiteral(src, k, anidados);
        texto += t2;
        fin = fin2;
        k = _saltarEspacio(src, fin);
      }
      if (!['import ', 'export ', 'part ', 'part of'].any(cabeza.startsWith)) res.add(texto);
      res.addAll(anidados.map((t) => '\u0002$t'));
      anidados.clear();
      i = fin;
      continue;
    }
    if (_esPalabra(ch)) {
      int j = i;
      while (j < n && _esPalabra(src[j])) {
        j++;
      }
      i = j;
      continue;
    }
    i++;
  }
  return res;
}

String _plantilla(String texto) {
  int k = 0;
  return texto.replaceAllMapped('\u0001', (_) => '{${k++}}');
}

String _sinPuntosAlBorde(String t) => t.replaceAll(RegExp(r'^\.+|\.+$'), '');

bool _esVisible(String linea) {
  final String t = linea.trim();
  if (t.isEmpty || !_letra.hasMatch(t)) return false;
  // Claves («judo|un uchi-mata») y patrones («Lo tienes|Vas ganando»): no se enseñan.
  if (RegExp(r'\S\|\S').hasMatch(t)) return false;
  final String sinHuecos = t.replaceAll(RegExp(r'\{\d+\}'), '');
  if (_letra.allMatches(sinHuecos).length < 2) return false;
  if (['package:', 'dart:', 'assets/', 'http', 'mma_', 'ca-app-pub'].any(t.startsWith)) return false;
  if (!t.contains(' ')) {
    if (_acento.hasMatch(t)) return true;
    if (_ident.hasMatch(t) || t.contains('_') || t.contains('/') || _sinPuntosAlBorde(t).contains('.')) return false;
    final List<String> letras = _letra.allMatches(t).map((m) => m.group(0)!).toList();
    if (letras.every((l) => l == l.toUpperCase()) && letras.length <= 5) return false;
    final String p = t[0];
    final bool mayuscula = p != p.toLowerCase();
    if (!mayuscula) return false;
  }
  return true;
}

/// {plantilla: archivo} de todo lib/.
Map<String, String> _plantillasDelCodigo() {
  final Map<String, String> todas = {};
  final List<File> archivos = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart') && !_excluir.contains(f.uri.pathSegments.last))
      .toList();
  for (final f in archivos) {
    final String src = f.readAsStringSync().replaceAll('\r\n', '\n');
    for (String lit in _literales(src)) {
      final bool anidado = lit.startsWith('\u0002');
      if (anidado) lit = lit.substring(1);
      for (String linea in _plantilla(lit).split('\n')) {
        int k = 0;
        linea = linea.replaceAllMapped(RegExp(r'\{\d+\}'), (_) => '{${k++}}');
        if (_esVisible(linea) || (anidado && _palabras.hasMatch(linea.trim()))) {
          todas.putIfAbsent(linea, () => f.path);
        }
      }
    }
  }
  return todas;
}

/// La clave como la guarda generar.py: los huecos con nombre (`{el}`) pasan
/// a numerados y los espacios de los bordes no cuentan.
String _clave(String es) {
  int n = RegExp(r'\{\d+\}').allMatches(es).length;
  final Map<String, int> nombres = {};
  final String r = es.replaceAllMapped(RegExp(r'\{([a-zA-Z_]+)\}'), (m) => '{${nombres.putIfAbsent(m.group(1)!, () => n++)}}');
  return r.trim();
}

void main() {
  final Map<String, String> codigo = _plantillasDelCodigo();

  test('se extrae el texto del juego (el extractor no se ha roto)', () {
    expect(codigo.length, greaterThan(4000));
    expect(codigo, contains('{0} gana a {1} por {2}.'));
  });

  for (final (idioma, dic) in [('inglés', kEsEn), ('portugués', kEsPt)]) {
    test('todo el texto del código tiene traducción al $idioma', () {
      final List<String> faltan = [
        for (final e in codigo.entries)
          if (!dic.containsKey(_clave(e.key))) '${e.value}: ${e.key}',
      ];
      expect(faltan, isEmpty,
          reason: 'sin traducir al $idioma (${faltan.length}); añadir el bloque en '
              'tool/traduccion/*.txt y correr generar.py:\n${faltan.take(40).join('\n')}');
    });
  }

  test('las traducciones solo usan los huecos que hay en español', () {
    final RegExp hueco = RegExp(r'\{(\d+)(\?[^:{}]*:[^{}]*)?\}');
    final List<String> mal = [];
    for (final dic in [kEsEn, kEsPt]) {
      dic.forEach((es, otro) {
        final int n = RegExp(r'\{\d+\}').allMatches(es).length;
        for (final m in hueco.allMatches(otro)) {
          if (int.parse(m.group(1)!) >= n) mal.add('$es → $otro');
        }
      });
    }
    expect(mal, isEmpty);
  });

  group('traducir()', () {
    test('en español no toca nada', () {
      expect(traducirA('es', 'Pesaje oficial'), 'Pesaje oficial');
    });

    test('frase entera, y en mayúsculas si el original lo está', () {
      expect(traducirA('en', 'Pesaje oficial'), 'Official weigh-in');
      expect(traducirA('en', 'PESAJE OFICIAL'), 'OFFICIAL WEIGH-IN');
      expect(traducirA('pt', 'Pesaje oficial'), 'Pesagem oficial');
    });

    test('una palabra en minúscula no sale con las mayúsculas al revés', () {
      expect(traducirA('en', 'muay thai'), 'muay thai');
      expect(traducirA('pt', 'muay thai'), 'muay thai');
    });

    test('plantilla con datos', () {
      expect(traducirA('en', 'Faltan 12 días para la pelea'), isNot(contains('Faltan')));
      expect(traducirA('en', 'Quedan 12 días para la pelea'), '12 days until the fight');
      expect(traducirA('pt', 'Quedan 12 días para la pelea'), 'Faltam 12 dias para a luta');
    });

    test('plurales que en español van dentro de la interpolación', () {
      expect(traducirA('en', 'Tienes 1 método por aprender en la app Equipo.'),
          'You have 1 method to learn in the Team app.');
      expect(traducirA('en', 'Tienes 3 métodos por aprender en la app Equipo.'),
          'You have 3 methods to learn in the Team app.');
    });

    test('lo que cae en un hueco se traduce si es del diccionario', () {
      // "Golpeo" es una palabra del diccionario; un nombre no.
      expect(traducirA('en', 'Especialidad: Golpeo  ·  45 años'), 'Specialty: Striking  ·  45 years old');
      expect(traducirA('en', 'Tu compañero Juan Pérez gana a Iván Ruiz en UFA. En el gimnasio se nota.'),
          'Your teammate Juan Pérez beats Iván Ruiz in UFA. You can feel it in the gym.');
    });

    test('frases dentro de frases: la crónica del boxeo', () {
      expect(traducirA('en', 'Asalto 3: Ward te lee: jab, paso atrás, jab. Asalto suyo.'),
          'Round 3: Ward reads you: jab, step back, jab. His round.');
    });

    test('el ordinal de la prensa', () {
      expect(traducirA('en', 'Pérez noquea a Ruiz en el 2º asalto'), 'Pérez knocks out Ruiz in round 2');
      expect(traducirA('pt', 'Pérez noquea a Ruiz en el 2º asalto'), 'Pérez nocauteia Ruiz no 2º round');
    });

    test('trozos separados por " · " y espacios de los bordes', () {
      expect(traducirA('en', '  Pesaje oficial  '), '  Official weigh-in  ');
      expect(traducirA('en', 'Pesaje oficial · Próxima pelea'), 'Official weigh-in · Next fight');
    });

    test('lo que no está en el diccionario se queda igual', () {
      expect(traducirA('en', 'Ilia Topuria'), 'Ilia Topuria');
    });
  });

  test('las listas de habilidades y lo que dice la esquina', () {
    expect(traducirA('en', 'Jab + Movimiento'), 'Jab + Movement');
    expect(traducirA('pt', 'Jab + Movimiento'), 'Jab + Movimentação');
    expect(traducirA('en', 'Derribos o Clinch'), 'Takedowns or Clinch');
    expect(traducirA('en', 'Juan y Pedro'), 'Juan y Pedro', reason: 'los nombres no son del diccionario');
  });

  test('la narración: el reloj delante y, detrás, otra frase ya traducida', () {
    const r = '¡REVERSIÓN! Leo hace un puente con las caderas y barre a Marko, invirtiendo posiciones.';
    expect(traducirA('pt', '[R1 | 04:00] $r'), '[R1 | 04:00] ${traducirA('pt', r)}');
    expect(traducirA('en', '[R1 | 04:00] $r\nThe crowd roars.'), '[R1 | 04:00] ${traducirA('en', r)}\nThe crowd roars.');
    expect(traducirA('pt', '[R2 | 01:00] Leo explota con las caderas y logra ponerse de pie. Clima elétrico. Já era.'),
        '[R2 | 01:00] Leo explode com o quadril e consegue ficar de pé. Clima elétrico. Já era.');
  });

  // Las plantillas se buscan por un índice (lib/traduccion/traducir.dart): si se
  // dejara alguna, su frase saldría en español.
  test('cada plantilla encuentra su frase, y al momento', () {
    final hueco = RegExp(r'\{(\d+)(\?([^:{}]*):([^{}]*))?\}');
    final letra = RegExp('[A-Za-zÁÉÍÓÚÑÜáéíóúñü]');
    for (final l in const ['en', 'pt']) {
      final sinTraducir = <String>[];
      int cuantas = 0;
      final reloj = Stopwatch()..start();
      kDiccionarios[l]!.forEach((es, otro) {
        final letras = letra.allMatches(es.replaceAll(hueco, '')).length;
        if (!es.contains(hueco) || letras < 4 || es.contains('\n')) return;
        cuantas++;
        final frase = es.replaceAll(hueco, '7');
        if (traducirA(l, frase) == frase && otro.replaceAll(hueco, '7') != frase) sinTraducir.add(frase);
      });
      reloj.stop();
      expect(sinTraducir, isEmpty, reason: '$l: ${sinTraducir.take(10).join('\n')}');
      // Recorriéndolas todas eran de 0,4 a 4 ms por frase.
      expect(reloj.elapsedMicroseconds / cuantas, lessThan(300), reason: '$l: $cuantas frases en ${reloj.elapsedMilliseconds} ms');
    }
  });
}
