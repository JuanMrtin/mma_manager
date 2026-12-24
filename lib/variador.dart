// El variador: elige una frase de un banco sin repetir las últimas que usó.
//
// Aviso del jugador: "que ni los mensajes ni las noticias sean repetitivos,
// que haya muchas posibilidades". Cada banco (`mama.gana`, `cronica.titular.ko`)
// se acuerda de sus últimos índices; la próxima vez se elige entre los demás.
// La memoria va en la partida (`Manager.frasesRecientes`), así que tampoco se
// repite de una sesión a otra.
import 'dart:math';

import 'azar.dart';

class Variador {
  /// Banco → últimos índices usados, el más reciente al final.
  final Map<String, List<int>> recientes;
  final Random r;

  /// Para quien vive de otro deporte: si un banco tiene su versión
  /// (`cumple.grupo@tapiz`), se usa esa. Por orden: la primera que haya.
  final List<String> sufijos;

  Variador(this.recientes, this.r, {this.sufijos = const []});

  /// La clave que toca en [banco]: la de tu deporte si la hay, o la de siempre.
  String claveEn(Map<String, Object> banco, String clave) {
    for (final s in sufijos) {
      if (banco.containsKey('$clave@$s')) return '$clave@$s';
    }
    return clave;
  }

  /// Uno nuevo, sin memoria (tests y textos sueltos).
  factory Variador.suelto([Random? r]) => Variador({}, r ?? nuevoAzar());

  /// Cuántos índices recuerda un banco de [n] frases: casi todos, para que se
  /// recorra el banco entero antes de repetir.
  static int memoria(int n) => n <= 1 ? 0 : min(n - 1, 12);

  /// El índice de la frase que toca en [clave], de un banco de [n].
  int indice(String clave, int n) {
    if (n <= 1) return 0;
    final List<int> usados = recientes[clave] ?? <int>[];
    final List<int> libres = [for (int i = 0; i < n; i++) if (!usados.contains(i)) i];
    final int elegido = libres.isEmpty ? r.nextInt(n) : libres[r.nextInt(libres.length)];
    final List<int> nuevos = [...usados.where((x) => x < n && x != elegido), elegido];
    final int m = memoria(n);
    recientes[clave] = nuevos.length > m ? nuevos.sublist(nuevos.length - m) : nuevos;
    return elegido;
  }

  /// Una frase de [lista], sin repetir las últimas de [clave].
  T elige<T>(String clave, List<T> lista) => lista[indice(clave, lista.length)];

  /// Para guardar en la partida.
  Map<String, dynamic> toJson() => {for (final e in recientes.entries) e.key: e.value};

  static Map<String, List<int>> leer(Object? raw) {
    if (raw is! Map) return {};
    return {
      for (final e in raw.entries)
        if (e.value is List) '${e.key}': [for (final x in e.value as List) if (x is num) x.toInt()],
    };
  }
}

/// Una frase de un banco generado con sus huecos rellenos. [mapa] dice qué
/// argumento va en cada hueco ({0}, {1}... en el orden en que aparecen, que es
/// como los numeran las traducciones); sin mapa, el hueco k lleva el k.
String rellenarHuecos(String texto, List<int>? mapa, List<String> args) {
  return texto.replaceAllMapped(RegExp(r'\{(\d+)\}'), (m) {
    final int k = int.parse(m.group(1)!);
    final int a = mapa != null && k < mapa.length ? mapa[k] : k;
    return a < args.length ? args[a] : m.group(0)!;
  });
}

/// Una frase del banco [clave] de [banco] (con su mapa de huecos en
/// [huecos]), elegida sin repetir y rellena con [args].
String fraseDeBanco(Variador v, Map<String, List<String>> banco, Map<String, List<int>> huecos, String clave,
    [List<String> args = const []]) {
  clave = v.claveEn(banco, clave);
  final List<String>? l = banco[clave];
  if (l == null || l.isEmpty) return '';
  final int i = v.indice(clave, l.length);
  return rellenarHuecos(l[i], huecos['$clave#$i'], args);
}
