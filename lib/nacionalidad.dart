// La nacionalidad de cada peleador. La base no la traía: se deduce una vez, de
// forma estable, y se guarda con el peleador.
//
//  · Por el nombre: si el nombre de pila es claramente de una cultura (las
//    listas de `name_pools.dart`), es de allí.
//  · Por la liga: quien pelea en una liga regional es, casi siempre, del país
//    de esa liga, salvo que su nombre diga otra cosa (un brasileño en Japón).
//  · En las grandes, que fichan de todo el mundo, si el nombre no lo dice, se
//    reparte como reparten las grandes de verdad: muchos estadounidenses y
//    brasileños, rusos, británicos, mexicanos...
//
// Sin interfaz (test/nacionalidad_test.dart).
import 'fighter.dart';
import 'name_pools.dart';
import 'sede.dart' show kPaisDeRegion;

/// Las culturas de nombres que son "de casa" en cada región.
const Map<String, Set<String>> _culturasDeRegion = {
  'España': {'es'},
  'Japón': {'jp'},
  'Brasil': {'br', 'pt'},
  'Rusia': {'sl', 'ar'},
  'Asia Central': {'sl', 'ar'},
  'Corea del Sur': {'kr'},
  'China': {'cn'},
  'Francia': {'fr'},
  'Polonia': {'pl', 'sl'},
  'Reino Unido': {'en'},
  'EE.UU.': {'en', 'es'},
  'Latam/EE.UU.': {'es', 'br'},
  'Balcanes': {'sl'},
  'Golfo Pérsico': {'ar'},
  'Rep. Checa/Eslovaquia': {'sl', 'pl'},
  'Singapur/Asia': {'cn', 'en'},
  'África': {'fr', 'ar', 'en'},
};

/// Países posibles de cada cultura, con su peso.
const Map<String, List<(String, int)>> _paisesDeCultura = {
  'es': [('México', 50), ('España', 25), ('Argentina', 15), ('Colombia', 10)],
  'br': [('Brasil', 100)],
  'pt': [('Portugal', 60), ('Brasil', 40)],
  'jp': [('Japón', 100)],
  'kr': [('Corea del Sur', 100)],
  'cn': [('China', 100)],
  'en': [('EE.UU.', 65), ('Reino Unido', 20), ('Australia', 8), ('Irlanda', 7)],
  'fr': [('Francia', 80), ('Bélgica', 10), ('Canadá', 10)],
  'it': [('Italia', 100)],
  'de': [('Alemania', 80), ('Austria', 20)],
  'nl': [('Países Bajos', 100)],
  'tr': [('Turquía', 100)],
  'pl': [('Polonia', 100)],
  'sl': [('Rusia', 50), ('Ucrania', 15), ('Serbia', 15), ('Croacia', 10), ('Chequia', 10)],
  'ar': [('Rusia', 45), ('Georgia', 15), ('Marruecos', 15), ('Egipto', 10), ('Emiratos', 15)],
  'sc': [('Suecia', 60), ('Noruega', 20), ('Dinamarca', 20)],
  'ge': [('Georgia', 100)],
  'am': [('Armenia', 100)],
  'ie': [('Irlanda', 60), ('Reino Unido', 40)],
  'bk': [('Serbia', 40), ('Croacia', 35), ('Bosnia', 25)],
};

/// Nombres de pila que dicen mucho y no están en las listas.
const Map<String, String> _pilasConocidas = {
  'magomed': 'ar', 'khabib': 'ar', 'islam': 'ar', 'shamil': 'ar', 'zabit': 'ar', 'umar': 'ar', 'abubakar': 'ar',
  'khamzat': 'ar', 'muslim': 'ar', 'said': 'ar', 'akhmed': 'ar', 'salahdine': 'ar', 'ikram': 'ar', 'tagir': 'ar',
  'paddy': 'ie', 'conor': 'ie', 'seamus': 'ie', 'ciaran': 'ie', 'darragh': 'ie',
  'benoit': 'fr', 'jean': 'fr', 'pierre': 'fr', 'cyril': 'fr', 'ciryl': 'fr',
  'mateusz': 'pl', 'kamil': 'pl', 'mamed': 'pl',
  'charles': 'en', 'max': 'en', 'justin': 'en', 'dustin': 'en', 'colby': 'en',
  'ilia': 'ge', 'merab': 'ge', 'giga': 'ge',
  'petr': 'sl', 'pyotr': 'sl', 'vadim': 'sl', 'timur': 'ar', 'ivan': 'sl', 'dmitry': 'sl', 'dmitri': 'sl',
  'sergei': 'sl', 'sergey': 'sl', 'artem': 'sl', 'vladimir': 'sl', 'andrei': 'sl', 'mikhail': 'sl', 'oleg': 'sl',
  'yuri': 'sl', 'nikita': 'sl', 'alexey': 'sl', 'aleksei': 'sl', 'maxim': 'sl', 'denis': 'sl', 'pavel': 'sl',
  'ruslan': 'ar', 'rustam': 'ar', 'ramazan': 'ar', 'movsar': 'ar', 'aslan': 'ar', 'askar': 'ar',
  'arman': 'am', 'gor': 'am',
  'mauricio': 'es', 'rodrigo': 'es', 'alexandre': 'br', 'deiveson': 'br', 'jailton': 'br', 'thiago': 'br', 'renato': 'br',
};

/// Apellidos de una sílaba que son coreanos o chinos.
const Set<String> _coreanos = {'kim', 'lee', 'park', 'choi', 'jung', 'kang', 'cho', 'yoon', 'jang', 'lim', 'han', 'shin', 'oh'};
const Set<String> _chinos = {
  'li', 'wang', 'zhang', 'liu', 'chen', 'yang', 'zhao', 'huang', 'zhou', 'wu', 'xu', 'sun', 'zhu', 'hu', 'guo',
  'lin', 'luo', 'song', 'yan', 'su', 'jiang', 'deng', 'feng', 'cao', 'peng', 'zeng',
};

/// La cultura que delata el apellido: terminaciones georgianas, armenias,
/// eslavas, balcánicas, portuguesas, italianas, irlandesas, japonesas...
String? culturaDelApellido(String nombre) {
  final List<String> partes = nombre.trim().toLowerCase().split(_espacios);
  if (partes.length < 2) return null;
  final String a = partes.sublist(1).join(' ');
  final String ultimo = partes.last;
  // De un apellido compuesto con guion, la última mitad (`generarNombre`).
  final String cola = ultimo.split('-').last;
  final (int, String)? entero = _culturasDeApellido[ultimo];
  final (int, String)? mitad = cola == ultimo ? null : _culturasDeApellido[cola];
  // Si salen los dos, la lista que va antes.
  final (int, String)? suya = entero == null || (mitad != null && mitad.$1 < entero.$1) ? mitad : entero;
  if (suya != null) return suya.$2;
  if (_coreanos.contains(ultimo)) return 'kr';
  if (_chinos.contains(ultimo)) return 'cn';
  if (a.startsWith('mc') || a.startsWith('mac') || a.startsWith("o'")) return 'ie';
  if (partes.contains('saint') || a.startsWith('le ') || a.startsWith('du ')) return 'fr';
  bool acaba(List<String> t) => t.any(ultimo.endsWith);
  if (ultimo.length > 5 && acaba(['shvili', 'dze', 'ava', 'uri', 'ia'])) return 'ge';
  if (ultimo.length > 5 && acaba(['yan', 'ian'])) return 'am';
  if (acaba(['ić', 'vić', 'vic', 'ovic', 'evic'])) return 'bk';
  if (acaba(['ski', 'cki', 'wicz', 'czyk'])) return 'pl';
  if (acaba(['ov', 'ova', 'ev', 'eva', 'enko', 'chuk', 'sky', 'skiy', 'yev', 'aev', 'iev'])) return 'sl';
  if (acaba(['inho', 'ão', 'eira', 'eiro', 'ilva', 'ouza', 'ntos'])) return 'br';
  if (acaba(['ini', 'elli', 'etti', 'ucci', 'otti', 'ano', 'one'])) return 'it';
  if (acaba(['ez', 'oz', 'és', 'ín'])) return 'es';
  if (acaba(['sson', 'sen', 'strom', 'berg'])) return 'sc';
  if (acaba(['mann', 'meier', 'müller', 'schmidt'])) return 'de';
  if (ultimo.length >= 4 &&
      _silabasJaponesas.hasMatch(ultimo) &&
      acaba(['moto', 'mura', 'yama', 'kawa', 'hara', 'ta', 'shi', 'ki', 'ko', 'da', 'no', 'zaki', 'saki'])) {
    return 'jp';
  }
  return null;
}

/// Cómo se reparte una grande cuando el nombre no dice nada.
const List<(String, int)> _repartoDeLasGrandes = [
  ('EE.UU.', 34), ('Brasil', 15), ('Rusia', 8), ('México', 6), ('Reino Unido', 5), ('Canadá', 3),
  ('Australia', 3), ('Polonia', 3), ('Francia', 3), ('Japón', 3), ('China', 3), ('Kazajistán', 3),
  ('Georgia', 2), ('Nigeria', 2), ('España', 2), ('Suecia', 2), ('Irlanda', 2), ('Corea del Sur', 1),
];

/// El código de tres letras que se enseña junto al nombre.
const Map<String, String> kCodigoDePais = {
  'España': 'ESP', 'México': 'MEX', 'Argentina': 'ARG', 'Colombia': 'COL', 'Brasil': 'BRA', 'Portugal': 'POR',
  'Japón': 'JPN', 'Corea del Sur': 'KOR', 'China': 'CHN', 'EE.UU.': 'USA', 'Reino Unido': 'GBR',
  'Australia': 'AUS', 'Irlanda': 'IRL', 'Francia': 'FRA', 'Bélgica': 'BEL', 'Canadá': 'CAN', 'Italia': 'ITA',
  'Alemania': 'GER', 'Austria': 'AUT', 'Países Bajos': 'NED', 'Turquía': 'TUR', 'Polonia': 'POL',
  'Rusia': 'RUS', 'Ucrania': 'UKR', 'Serbia': 'SRB', 'Croacia': 'CRO', 'Chequia': 'CZE', 'Georgia': 'GEO',
  'Marruecos': 'MAR', 'Egipto': 'EGY', 'Emiratos': 'UAE', 'Suecia': 'SWE', 'Noruega': 'NOR',
  'Dinamarca': 'DEN', 'Kazajistán': 'KAZ', 'Nigeria': 'NGR', 'Kirguistán': 'KGZ', 'Uzbekistán': 'UZB',
  'Mongolia': 'MGL', 'Bosnia': 'BIH', 'Eslovaquia': 'SVK', 'Arabia Saudí': 'KSA', 'Filipinas': 'PHI',
  'Tailandia': 'THA', 'Indonesia': 'INA', 'Singapur': 'SGP', 'Senegal': 'SEN', 'Sudáfrica': 'RSA',
  'Kenia': 'KEN', 'Perú': 'PER', 'Malasia': 'MAS', 'Armenia': 'ARM',
};

String codigoDePais(String pais) => kCodigoDePais[pais] ?? (pais.length >= 3 ? pais.substring(0, 3).toUpperCase() : pais);

int _semilla(String t) => t.codeUnits.fold(7, (a, c) => (a * 31 + c) & 0x7fffffff);

String _elegir(List<(String, int)> lista, String nombre) {
  final int total = lista.fold(0, (a, x) => a + x.$2);
  int tirada = _semilla(nombre) % total;
  for (final (pais, peso) in lista) {
    if (tirada < peso) return pais;
    tirada -= peso;
  }
  return lista.first.$1;
}

final RegExp _espacios = RegExp(r'\s+');
final RegExp _silabasJaponesas = RegExp(r'^(?:[kstnhmyrwgzdbpj]?[aeiou]|n|sh|ch|ts)+$');

/// La primera lista de [kExtraLastNames] en la que sale cada apellido, con su
/// orden. Hecho una vez: recorrerlas todas por cada peleador eran 0,35 s al
/// crear una carrera (22-12-2026).
final Map<String, (int, String)> _culturasDeApellido = () {
  final Map<String, (int, String)> m = {};
  int orden = 0;
  for (final e in kExtraLastNames.entries) {
    for (final String x in e.value) {
      m.putIfAbsent(x.toLowerCase(), () => (orden, e.key));
    }
    orden++;
  }
  return m;
}();

/// En qué listas de [kExtraFirstNames] sale cada nombre de pila, en su orden.
/// Hecho una vez: buscarlo lista por lista para cada peleador nuevo era lo que
/// más tardaba de dar nacionalidades al cerrar el año.
final Map<String, List<String>> _culturasDePila = () {
  final Map<String, List<String>> m = {};
  for (final e in kExtraFirstNames.entries) {
    for (final String pila in e.value.toSet()) {
      (m[pila] ??= []).add(e.key);
    }
  }
  return m;
}();

/// La cultura de un nombre de pila, si está en las listas. Si sale en varias,
/// la que se prefiera de [preferidas].
String? culturaDelNombre(String nombre, {Set<String> preferidas = const {}}) {
  final String pila = nombre.trim().split(_espacios).first;
  final List<String> en = _culturasDePila[pila] ?? const [];
  if (en.isEmpty) return null;
  return en.firstWhere(preferidas.contains, orElse: () => en.first);
}

/// El país de un peleador que se llama [nombre] y pelea en una liga de
/// [region]. [deGira]: su liga ficha de todo el mundo.
String paisInferido(String nombre, {required String? region, required bool deGira}) {
  final Set<String> casa = region == null ? const {} : (_culturasDeRegion[region] ?? const {});
  final String pila = nombre.trim().split(_espacios).first.toLowerCase();
  final String? cultura =
      culturaDelApellido(nombre) ?? _pilasConocidas[pila] ?? culturaDelNombre(nombre, preferidas: casa);
  if (!deGira && region != null) {
    final String? suPais = kPaisDeRegion[region];
    if (suPais != null && (cultura == null || casa.contains(cultura))) return suPais;
  }
  final List<(String, int)>? porCultura = cultura == null ? null : _paisesDeCultura[cultura];
  if (porCultura != null) return _elegir(porCultura, nombre);
  return _elegir(_repartoDeLasGrandes, nombre);
}

/// Sube cuando cambian las reglas: las partidas guardadas con otra versión
/// vuelven a deducir los países.
const int kVersionPaises = 3;

/// La nacionalidad de [f]: la que tiene, o la que se le deduce y se le queda.
String nacionalidadDe(Fighter f, {required String? region, required bool deGira}) {
  if (f.pais.isEmpty) f.pais = paisInferido(f.name, region: region, deGira: deGira);
  return f.pais;
}
