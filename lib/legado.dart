// Lo que eres, medido de varias maneras a la vez. Ser bueno hoy, haber hecho
// historia, llenar pabellones y que te respeten son cosas distintas: aquí van
// por separado y ninguna se suma con otra.
//
//   · El legado no baja nunca: una derrota a los cuarenta no borra lo de los
//     treinta. El nivel de hoy, sí.
//   · En cada promotora queda lo que hiciste allí, aunque te vayas diez años.
//   · A quién ganaste también cuenta, y puede contar más con el tiempo: aquel
//     chaval del pabellón de barrio luego fue campeón.
//
// `Fighter.legacyScore`, la cifra de siempre, sigue siendo la de siempre: la
// usan las bolsas de vuelta, los logros y tu salón de la fama.
//
// Sin interfaz (test/historia_partida_test.dart).
import 'dart:math';

import 'fighter.dart';
import 'vitrina.dart';

enum Dimension {
  nivel('Lo que das hoy'),
  legado('Lo que has ganado'),
  estrella('Lo que vendes'),
  aficion('Lo que te quieren'),
  prestigio('Lo que te respetan'),
  casa('Lo que eres en tu promotora'),
  division('Lo que eres en tu peso');

  const Dimension(this.titulo);
  final String titulo;
}

/// Una de ellas: la cifra (0-100), en palabras y por qué.
class Medida {
  final Dimension que;
  final int valor;
  final List<String> porque;
  const Medida(this.que, this.valor, this.porque);

  String get enPalabras {
    final int i = valor >= 88
        ? 5
        : valor >= 70
            ? 4
            : valor >= 50
                ? 3
                : valor >= 30
                    ? 2
                    : valor >= 12
                        ? 1
                        : 0;
    return switch (que) {
      Dimension.nivel => const ['Fuera de forma', 'Por debajo', 'Cumples', 'Buen nivel', 'De los mejores', 'Nadie está mejor'],
      Dimension.legado => const ['Por escribir', 'Un par de noches', 'Una carrera seria', 'Una gran carrera', 'Histórica', 'De las que se estudian'],
      Dimension.estrella => const ['No te conocen', 'Te suenan', 'Tienes tirón', 'Vendes entradas', 'Estrella', 'Te conoce hasta quien no ve esto'],
      Dimension.aficion => const ['Les das igual', 'Alguno te sigue', 'Tienes los tuyos', 'Te quieren', 'Te siguen donde vayas', 'Eres de ellos'],
      Dimension.prestigio => const ['Sin nombre', 'Te miran con dudas', 'Se te considera', 'Se te respeta', 'Eres una referencia', 'Se levantan cuando entras'],
      Dimension.casa => const ['Acabas de llegar', 'Uno más', 'De la casa', 'De los importantes', 'La cara de la casa', 'Leyenda de la casa'],
      Dimension.division => const ['Uno del montón', 'Te han visto', 'Un nombre del peso', 'De los que marcaron', 'De los mejores del peso', 'El peso tiene tu nombre'],
    }[i];
  }
}

/// Lo ganado en la jaula, en bruto. Solo suma cosas que ya no se pueden perder.
class Ganado {
  /// Por ámbito, cuántas veces campeón; y defensas en lo más alto y en el resto.
  final int mundiales, otros, defensasMundiales, defensasOtras;
  final int victorias, finalizaciones, anos;

  /// Victorias sobre quien ha sido campeón (antes o después de la noche).
  final int sobreCampeones;
  final int records;
  const Ganado({
    this.mundiales = 0,
    this.otros = 0,
    this.defensasMundiales = 0,
    this.defensasOtras = 0,
    this.victorias = 0,
    this.finalizaciones = 0,
    this.anos = 0,
    this.sobreCampeones = 0,
    this.records = 0,
  });

  double get puntos =>
      mundiales * 26 +
      otros * 9 +
      defensasMundiales * 12 +
      defensasOtras * 4 +
      sobreCampeones * 5 +
      victorias * 0.9 +
      finalizaciones * 0.6 +
      anos * 0.8 +
      records * 4;
}

/// De puntos a 0-100, cada vez más despacio: al 100 no llega nadie.
int enEscala(double puntos, {double medio = 60}) => (100 * (1 - pow(2, -max(0, puntos) / medio))).round().clamp(0, 99);

/// Lo que hiciste en una promotora, sacado de tus peleas allí.
class HistorialEnCasa {
  final String org;
  final int peleas, victorias, titulos, defensas, bonos, desde, hasta;

  /// Lo que hay entre vosotros (lib/promotoras_del_mundo.dart), de -100 a 100.
  final int saldo;
  const HistorialEnCasa(this.org,
      {this.peleas = 0, this.victorias = 0, this.titulos = 0, this.defensas = 0, this.bonos = 0, this.desde = 0, this.hasta = 0, this.saldo = 0});

  int get valor {
    if (peleas == 0) return 0;
    final double p = titulos * 24 + defensas * 11 + victorias * 2.6 + peleas * 0.8 + bonos * 3 + (hasta - desde) * 1.2;
    return (enEscala(p, medio: 42) + saldo ~/ 10).clamp(0, 99);
  }

  /// Un nombre grande de la casa: al volver no empieza de cero.
  bool get deLosGrandes => titulos > 0 && valor >= 50;
}

HistorialEnCasa historialEnCasa(String org, Iterable<FightRecord> peleas, {int titulos = 0, int defensas = 0, int saldo = 0}) {
  int n = 0, v = 0, b = 0, desde = 0, hasta = 0;
  for (final p in peleas) {
    n++;
    if (p.result == 'W') v++;
    if (p.bono.isNotEmpty) b++;
    if (p.ano > 0) {
      desde = desde == 0 ? p.ano : min(desde, p.ano);
      hasta = max(hasta, p.ano);
    }
  }
  return HistorialEnCasa(org, peleas: n, victorias: v, titulos: titulos, defensas: defensas, bonos: b, desde: desde, hasta: hasta, saldo: saldo);
}

/// Lo ganado por alguien según su vitrina y sus peleas.
Ganado loGanado(Iterable<Pieza> piezas, List<FightRecord> peleas, {int sobreCampeones = 0}) {
  int mundiales = 0, otros = 0, dm = 0, dx = 0, records = 0;
  for (final p in piezas) {
    if (p.tipo == TipoDePieza.placa && p.id.startsWith('r|')) records++;
    if (p.tipo != TipoDePieza.cinturon) continue;
    if (p.ambito == Ambito.mundial) {
      mundiales += p.reinados.length;
      dm += p.defensas;
    } else {
      otros += p.reinados.length;
      dx += p.defensas;
    }
  }
  final anos = [for (final p in peleas) if (p.ano > 0) p.ano];
  return Ganado(
    mundiales: mundiales,
    otros: otros,
    defensasMundiales: dm,
    defensasOtras: dx,
    records: records,
    victorias: peleas.where((p) => p.result == 'W').length,
    finalizaciones: peleas.where((p) => p.result == 'W' && isFinishMethod(p.method)).length,
    anos: anos.isEmpty ? 0 : anos.reduce(max) - anos.reduce(min),
    sobreCampeones: sobreCampeones,
  );
}

/// Dos carreras cara a cara, sin decir quién fue mejor.
class Comparacion {
  final List<(String, String, String)> filas;

  /// Lo que hay que tener en cuenta antes de discutirlo.
  final List<String> contexto;
  const Comparacion(this.filas, this.contexto);
}
