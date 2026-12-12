// Tu historia: los momentos de la carrera, en orden, para leerla de un
// vistazo. Los apunta el Manager cuando pasan (el debut, el primer KO, el
// cinturón, un récord, el día que te hiciste entrenador...); esto los guarda
// y los cuenta.
//
// Sin interfaz (test/tanda8_test.dart).

enum TipoHito { debut, victoria, finalizacion, titulo, defensa, record, actuacion, temporada, entrenador, pupilo, retirada, otro, vida }

class Hito {
  final int ano, mes;
  final TipoHito tipo;
  final String titulo;
  final String detalle;

  const Hito({required this.ano, required this.mes, required this.tipo, required this.titulo, this.detalle = ''});

  Map<String, dynamic> toJson() => {'a': ano, 'm': mes, 't': tipo.index, 'ti': titulo, 'd': detalle};

  static Hito? fromJson(Object? raw) {
    if (raw is! Map || raw['ti'] is! String) return null;
    final int t = (raw['t'] as num?)?.toInt() ?? TipoHito.otro.index;
    return Hito(
      ano: (raw['a'] as num?)?.toInt() ?? 0,
      mes: (raw['m'] as num?)?.toInt() ?? 0,
      tipo: TipoHito.values[t.clamp(0, TipoHito.values.length - 1)],
      titulo: raw['ti'] as String,
      detalle: raw['d'] as String? ?? '',
    );
  }
}

/// Los momentos del año [ano], para agrupar la línea del tiempo.
Map<int, List<Hito>> hitosPorAno(List<Hito> hitos) {
  final Map<int, List<Hito>> m = {};
  for (final h in hitos) {
    (m[h.ano] ??= []).add(h);
  }
  return m;
}
