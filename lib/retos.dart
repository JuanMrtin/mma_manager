// Los retos de la semana: tres objetivos que cambian cada lunes (la semana de
// verdad, no la del juego) y se cobran al cumplirlos. Salen de lo que haces:
// peleando, de tu carrera; con promotora o agencia, también de ellas.
//
// Propuesta elegida por el jugador (diciembre de 2026): "retos de la semana".
// Sin UI: el Manager guarda los de esta semana y lo que llevabas al empezar
// cada uno (`Manager.retos`), y la tarjeta del Inicio los enseña.
import 'dart:math';

/// Un reto: llegar a [objetivo] más de lo que marcaba [clave] al empezar la
/// semana ([desde]).
class Reto {
  final String clave;
  final String texto;
  final int desde;
  final int objetivo;
  final int premio;
  bool cobrado;

  Reto({
    required this.clave,
    required this.texto,
    required this.desde,
    required this.objetivo,
    required this.premio,
    this.cobrado = false,
  });

  /// Lo que llevas, de 0 a [objetivo].
  int llevas(int ahora) => (ahora - desde).clamp(0, objetivo);

  bool cumplido(int ahora) => llevas(ahora) >= objetivo;

  /// Si el objetivo es dinero (se escribe con el símbolo).
  bool get deDinero => clave == 'ingresos' || clave == 'comisiones';

  Map<String, dynamic> toJson() => {'c': clave, 't': texto, 'd': desde, 'o': objetivo, 'p': premio, 'k': cobrado};

  static Reto fromJson(Map raw) => Reto(
        clave: '${raw['c']}',
        texto: '${raw['t']}',
        desde: (raw['d'] as num?)?.toInt() ?? 0,
        objetivo: (raw['o'] as num?)?.toInt() ?? 1,
        premio: (raw['p'] as num?)?.toInt() ?? 0,
        cobrado: raw['k'] == true,
      );
}

class RetosDeLaSemana {
  /// Semanas desde el lunes 1 de enero de 2024.
  final int semana;
  final List<Reto> retos;
  RetosDeLaSemana(this.semana, this.retos);

  Map<String, dynamic> toJson() => {'s': semana, 'r': [for (final r in retos) r.toJson()]};

  static RetosDeLaSemana? fromJson(Object? raw) {
    if (raw is! Map) return null;
    return RetosDeLaSemana((raw['s'] as num?)?.toInt() ?? -1, [
      for (final r in (raw['r'] as List? ?? const []))
        if (r is Map) Reto.fromJson(r),
    ]);
  }
}

/// La semana de [dia]: cuántos lunes han pasado desde el 1 de enero de 2024
/// (que fue lunes).
int semanaDe(DateTime dia) => DateTime.utc(dia.year, dia.month, dia.day).difference(DateTime.utc(2024, 1, 1)).inDays ~/ 7;

/// Un tipo de reto: de qué contador sale, el texto (con {n} para el
/// objetivo) y cuánto pedir según lo que ya tienes.
class TipoDeReto {
  final String clave;
  final String texto;
  final int Function(int actual) objetivo;
  const TipoDeReto(this.clave, this.texto, this.objetivo);
}

int _redondo(num x) => x < 1000 ? (x / 50).round() * 50 : (x / 500).round() * 500;

/// Los retos del peleador.
final List<TipoDeReto> kRetosDePeleador = [
  TipoDeReto('victorias', 'Gana una pelea', (_) => 1),
  TipoDeReto('finales', 'Acaba una pelea antes del límite', (_) => 1),
  TipoDeReto('entrenos', 'Entrena {n} veces', (_) => 6),
  TipoDeReto('seguidores', 'Gana {n} seguidores', (a) => max(500, _redondo(a * 0.04))),
  TipoDeReto('ingresos', 'Ingresa {n}', (a) => max(2000, _redondo(a * 0.1))),
];

/// Los del promotor.
final List<TipoDeReto> kRetosDePromotor = [
  TipoDeReto('eventos', 'Celebra un evento de tu promotora', (_) => 1),
  TipoDeReto('fichajes', 'Ficha a un peleador para tu promotora', (_) => 1),
  TipoDeReto('fans', 'Gana {n} aficionados para tu promotora', (a) => max(200, _redondo(a * 0.05))),
];

/// Los del agente.
final List<TipoDeReto> kRetosDeAgente = [
  TipoDeReto('comisiones', 'Cobra {n} en comisiones', (a) => max(1000, _redondo(a * 0.05 + 1000))),
];

/// Los del entrenador.
final List<TipoDeReto> kRetosDeEntrenador = [
  TipoDeReto('establo', 'Que los de tu establo ganen una pelea', (_) => 1),
];

/// Los tres retos de la [semana], de entre [tipos], con lo que marca cada
/// contador ahora ([contadores]). El premio, según [escala] (lo que se mueve
/// en tu carrera).
List<Reto> generarRetos(int semana, List<TipoDeReto> tipos, Map<String, int> contadores, int escala) {
  final Random r = Random(semana * 7919 + tipos.length);
  final List<TipoDeReto> l = [...tipos]..shuffle(r);
  final int premio = (escala.clamp(2000, 60000) / 500).round() * 500;
  return [
    for (final t in l.take(3))
      Reto(
        clave: t.clave,
        texto: t.texto,
        desde: contadores[t.clave] ?? 0,
        objetivo: t.objetivo(contadores[t.clave] ?? 0),
        // Los de una vez valen más que los de ir sumando.
        premio: t.objetivo(contadores[t.clave] ?? 0) == 1 ? premio * 2 : premio,
      ),
  ];
}
