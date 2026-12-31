// Las estadísticas oficiales de cada pelea y de la carrera, como las que
// publican las promotoras: golpes significativos conectados y lanzados,
// derribos conseguidos e intentados, caídas, intentos de sumisión y tiempo de
// control. Las de cada pelea quedan en su `FightRecord`; las de la carrera
// salen de sumarlas.
//
// Sin interfaz (test/estadisticas_test.dart).

/// Lo que hizo cada uno en una pelea, desde el lado de quien la guarda.
class EstadisticasPelea {
  final int golpes, golpesLanzados, derribos, derribosIntentados, caidas, sumisiones, controlSeg;
  final int golpesRival, golpesLanzadosRival, derribosRival, derribosIntentadosRival, caidasRival,
      sumisionesRival, controlSegRival;

  const EstadisticasPelea({
    required this.golpes,
    required this.golpesLanzados,
    required this.derribos,
    required this.derribosIntentados,
    required this.caidas,
    required this.sumisiones,
    required this.controlSeg,
    required this.golpesRival,
    required this.golpesLanzadosRival,
    required this.derribosRival,
    required this.derribosIntentadosRival,
    required this.caidasRival,
    required this.sumisionesRival,
    required this.controlSegRival,
    this.zonas = const [],
    this.zonasRival = const [],
  });

  /// Golpes limpios por zona: cabeza, cuerpo y piernas. Vacío en las peleas de
  /// antes de que se contaran.
  final List<int> zonas, zonasRival;

  /// Lo mismo, visto desde el otro lado.
  EstadisticasPelea get delRival => EstadisticasPelea(
        golpes: golpesRival,
        golpesLanzados: golpesLanzadosRival,
        derribos: derribosRival,
        derribosIntentados: derribosIntentadosRival,
        caidas: caidasRival,
        sumisiones: sumisionesRival,
        controlSeg: controlSegRival,
        golpesRival: golpes,
        golpesLanzadosRival: golpesLanzados,
        derribosRival: derribos,
        derribosIntentadosRival: derribosIntentados,
        caidasRival: caidas,
        sumisionesRival: sumisiones,
        controlSegRival: controlSeg,
        zonas: zonasRival,
        zonasRival: zonas,
      );

  static const List<String> _claves = [
    'g', 'gl', 'd', 'di', 'c', 's', 'ct', 'rg', 'rgl', 'rd', 'rdi', 'rc', 'rs', 'rct',
  ];

  List<int> get _valores => [
        golpes, golpesLanzados, derribos, derribosIntentados, caidas, sumisiones, controlSeg,
        golpesRival, golpesLanzadosRival, derribosRival, derribosIntentadosRival, caidasRival,
        sumisionesRival, controlSegRival,
      ];

  Map<String, Object> toJson() => {
        for (int i = 0; i < _claves.length; i++) _claves[i]: _valores[i],
        if (zonas.isNotEmpty) 'z': zonas,
        if (zonasRival.isNotEmpty) 'rz': zonasRival,
      };

  static List<int> _lista(Object? o) => o is List ? [for (final x in o) x is num ? x.toInt() : 0] : const [];

  static EstadisticasPelea? fromJson(Object? raw) {
    if (raw is! Map) return null;
    int v(String k) => (raw[k] as num?)?.toInt() ?? 0;
    return EstadisticasPelea(
      golpes: v('g'), golpesLanzados: v('gl'), derribos: v('d'), derribosIntentados: v('di'),
      caidas: v('c'), sumisiones: v('s'), controlSeg: v('ct'),
      golpesRival: v('rg'), golpesLanzadosRival: v('rgl'), derribosRival: v('rd'),
      derribosIntentadosRival: v('rdi'), caidasRival: v('rc'), sumisionesRival: v('rs'), controlSegRival: v('rct'),
      zonas: _lista(raw['z']), zonasRival: _lista(raw['rz']),
    );
  }
}

/// Precisión: conectados entre intentados, en %. null si no lo intentó.
int? porcentaje(int hechos, int intentos) => intentos <= 0 ? null : (hechos * 100 / intentos).round();

/// "42%" o "—".
String textoPct(int? p) => p == null ? '—' : '$p%';

/// "3:40" a partir de segundos.
String textoControl(int seg) => '${seg ~/ 60}:${(seg % 60).toString().padLeft(2, '0')}';

/// Lo de toda la carrera, sumando las peleas que tienen estadísticas.
class EstadisticasCarrera {
  final int peleas;
  final int golpes, golpesLanzados, golpesRecibidos, golpesLanzadosRival;
  final int derribos, derribosIntentados, derribosRival, derribosIntentadosRival;
  final int caidas, caidasRecibidas, sumisiones, controlSeg, segundos;

  const EstadisticasCarrera({
    required this.peleas,
    required this.golpes,
    required this.golpesLanzados,
    required this.golpesRecibidos,
    required this.golpesLanzadosRival,
    required this.derribos,
    required this.derribosIntentados,
    required this.derribosRival,
    required this.derribosIntentadosRival,
    required this.caidas,
    required this.caidasRecibidas,
    required this.sumisiones,
    required this.controlSeg,
    required this.segundos,
  });

  /// Suma [lista], con lo que duró cada pelea en [duraciones] (segundos).
  factory EstadisticasCarrera.de(List<(EstadisticasPelea, int)> lista) {
    int s(int Function(EstadisticasPelea e) f) => lista.fold(0, (a, x) => a + f(x.$1));
    return EstadisticasCarrera(
      peleas: lista.length,
      golpes: s((e) => e.golpes),
      golpesLanzados: s((e) => e.golpesLanzados),
      golpesRecibidos: s((e) => e.golpesRival),
      golpesLanzadosRival: s((e) => e.golpesLanzadosRival),
      derribos: s((e) => e.derribos),
      derribosIntentados: s((e) => e.derribosIntentados),
      derribosRival: s((e) => e.derribosRival),
      derribosIntentadosRival: s((e) => e.derribosIntentadosRival),
      caidas: s((e) => e.caidas),
      caidasRecibidas: s((e) => e.caidasRival),
      sumisiones: s((e) => e.sumisiones),
      controlSeg: s((e) => e.controlSeg),
      segundos: lista.fold(0, (a, x) => a + x.$2),
    );
  }

  double get _minutos => segundos <= 0 ? 1 : segundos / 60;

  /// Golpes significativos conectados por minuto.
  double get golpesPorMinuto => golpes / _minutos;

  /// Golpes significativos recibidos por minuto.
  double get recibidosPorMinuto => golpesRecibidos / _minutos;

  int? get precisionGolpeo => porcentaje(golpes, golpesLanzados);

  /// Lo que no le conectaron de lo que le lanzaron.
  int? get defensaGolpeo =>
      golpesLanzadosRival <= 0 ? null : 100 - (golpesRecibidos * 100 / golpesLanzadosRival).round();

  int? get precisionDerribo => porcentaje(derribos, derribosIntentados);

  int? get defensaDerribo => derribosIntentadosRival <= 0
      ? null
      : 100 - (derribosRival * 100 / derribosIntentadosRival).round();

  /// Derribos cada quince minutos, como se miden en la lucha.
  double get derribosCada15 => derribos / _minutos * 15;
}
