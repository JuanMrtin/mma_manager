// El buzón: lo que te cuentan sin que haga falta pararse. Como la bandeja de
// entrada del modo carrera de los juegos de fútbol: récords, la prensa que
// habla de ti, premios de los medios, deberes hechos y lo que pasa en tu
// promotora. Lo que pide atención sigue bajando como aviso; esto se lee cuando
// se quiere (la app Buzón del móvil).
//
// Sin interfaz (test/buzon_test.dart).

/// Cuántos correos se guardan: los más viejos se van.
const int kTopeDelBuzon = 80;

class Correo {
  /// Quién lo manda: "Prensa", "Récords", el nombre de un medio...
  final String de;
  final String texto;

  /// Para el icono: prensa, record, medios, deberes, mercado, expertos, aviso.
  final String tipo;
  final int ano;
  final int mes;
  final int dia;
  bool leido;

  Correo({
    required this.de,
    required this.texto,
    this.tipo = 'aviso',
    required this.ano,
    required this.mes,
    required this.dia,
    this.leido = false,
  });

  Map<String, dynamic> toJson() =>
      {'de': de, 'texto': texto, 'tipo': tipo, 'ano': ano, 'mes': mes, 'dia': dia, 'leido': leido};

  static Correo? fromJson(Object? raw) {
    if (raw is! Map || raw['texto'] is! String) return null;
    return Correo(
      de: raw['de'] as String? ?? '',
      texto: raw['texto'] as String,
      tipo: raw['tipo'] as String? ?? 'aviso',
      ano: (raw['ano'] as num?)?.toInt() ?? 0,
      mes: (raw['mes'] as num?)?.toInt() ?? 1,
      dia: (raw['dia'] as num?)?.toInt() ?? 1,
      leido: raw['leido'] == true,
    );
  }
}
