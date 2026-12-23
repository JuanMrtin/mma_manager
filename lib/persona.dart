// Quién es cada uno, pase lo que pase con su nombre. Hasta la versión 9 la
// identidad era el nombre: valía mientras nadie se llamara igual, pero a los
// quince años de partida más de mil debutantes estrenaban el nombre de un
// retirado, y el mundo no podía recordar a nadie sin confundirlo.
//
//   · Cada persona lleva un número que no cambia al renombrarla y no se
//     reutiliza nunca, ni cuando se retira.
//   · Los del catálogo (entrenadores, esquinas, técnicos, agentes) reciben el
//     suyo la primera vez que hacen falta, por su clave.
//   · Dentro de una partida el nombre sigue siendo único (`nombresOcupados`
//     en Manager): por eso lo que ya se guardaba por nombre sigue valiendo, y
//     al renombrar a alguien se renombra en toda la partida (`renombrarTodo`).
//
// Sin interfaz (test/identidad_test.dart).
import 'fighter.dart';

/// El reparto de números de una partida.
class Personas {
  int _siguiente;
  final Map<String, int> _catalogo;

  Personas({int siguiente = 1, Map<String, int>? catalogo})
      : _siguiente = siguiente < 1 ? 1 : siguiente,
        _catalogo = {...?catalogo};

  int get siguiente => _siguiente;

  int nuevo() => _siguiente++;

  /// Este número ya es de alguien: el siguiente va detrás.
  void ocupado(int id) {
    if (id >= _siguiente) _siguiente = id + 1;
  }

  /// El número de alguien del catálogo ('esquina.nombre', 'agente.nombre'...).
  int delCatalogo(String clave) => _catalogo[clave] ??= nuevo();

  /// Quien antes peleaba con el número [id] es ahora [clave]: la misma persona.
  void esElMismo(String clave, int id) => _catalogo[clave] = id;

  /// De quién del catálogo es [id], o null si no es de ninguno.
  String? claveDelCatalogo(int id) {
    for (final e in _catalogo.entries) {
      if (e.value == id) return e.key;
    }
    return null;
  }

  /// Da número a quien no lo tiene. Dos con el mismo (una partida tocada a
  /// mano): se lo queda el primero. Devuelve cuántos ha dado.
  int repartir(Iterable<Fighter> gente) {
    int dados = 0;
    final Set<int> vistos = {};
    final Set<Fighter> ya = Set.identity();
    for (final f in gente) {
      if (f.id > 0) ocupado(f.id);
    }
    for (final f in gente) {
      if (!ya.add(f)) continue;
      if (f.id <= 0 || !vistos.add(f.id)) {
        f.id = nuevo();
        vistos.add(f.id);
        dados++;
      }
    }
    return dados;
  }

  Map<String, dynamic> toJson() => {'sig': _siguiente, if (_catalogo.isNotEmpty) 'cat': _catalogo};

  static Personas fromJson(Object? raw) {
    if (raw is! Map) return Personas();
    final Object? c = raw['cat'];
    return Personas(
      siguiente: (raw['sig'] as num?)?.toInt() ?? 1,
      catalogo: {
        if (c is Map)
          for (final e in c.entries)
            if (e.value is num) '${e.key}': (e.value as num).toInt(),
      },
    );
  }
}

/// Buscar a alguien del mundo sin recorrer quince mil peleadores. La lista
/// cambia por muchos sitios (retiradas, promesas, fichajes), así que el índice
/// no se fía de sí mismo: guarda la posición y comprueba que siga siendo él. Si
/// no, busca como siempre.
class IndiceDelMundo {
  List<Fighter>? _de;
  int _largo = -1;
  final Map<String, int> _nombre = {};
  final Map<int, int> _id = {};

  void _rehacer(List<Fighter> mundo) {
    _de = mundo;
    _largo = mundo.length;
    _nombre.clear();
    _id.clear();
    for (int i = 0; i < mundo.length; i++) {
      _nombre.putIfAbsent(mundo[i].name, () => i);
      if (mundo[i].id > 0) _id.putIfAbsent(mundo[i].id, () => i);
    }
  }

  Fighter? porNombre(List<Fighter> mundo, String nombre) =>
      _buscar(mundo, _nombre, nombre, (f) => f.name == nombre);

  Fighter? porId(List<Fighter> mundo, int id) => id <= 0 ? null : _buscar(mundo, _id, id, (f) => f.id == id);

  Fighter? _buscar<K>(List<Fighter> mundo, Map<K, int> indice, K clave, bool Function(Fighter) es) {
    if (!identical(_de, mundo) || _largo != mundo.length) _rehacer(mundo);
    final int? i = indice[clave];
    if (i != null && i < mundo.length && es(mundo[i])) return mundo[i];
    for (int j = 0; j < mundo.length; j++) {
      if (es(mundo[j])) {
        indice[clave] = j;
        return mundo[j];
      }
    }
    return null;
  }
}

/// Un nombre después de los [cambios]; también dentro de una clave compuesta
/// («Fulano|Mengano»).
String nombreCambiado(String s, Map<String, String> cambios) {
  final String? directo = cambios[s];
  if (directo != null) return directo;
  if (s.length > 160 || !s.contains('|')) return s;
  return s.split('|').map((x) => cambios[x] ?? x).join('|');
}

/// Renombra a la gente en todo lo guardado, esté donde esté: claves, valores y
/// listas. Solo textos que son un nombre entero; lo que se escribió en una
/// noticia se queda como se escribió.
Object? renombrarTodo(Object? x, Map<String, String> cambios) {
  if (cambios.isEmpty) return x;
  if (x is String) return nombreCambiado(x, cambios);
  if (x is List) return [for (final v in x) renombrarTodo(v, cambios)];
  if (x is Map) {
    return <String, dynamic>{
      for (final e in x.entries) nombreCambiado('${e.key}', cambios): renombrarTodo(e.value, cambios),
    };
  }
  return x;
}
