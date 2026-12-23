// La afición. No es una cifra: es gente distinta que quiere cosas distintas.
//
//   · Los seguidores dicen cuántos te conocen; la fidelidad, cuántos se quedan
//     cuando pierdes. Van por separado: se puede tener millones y a nadie, o
//     cuatro gatos que van contigo a todas partes.
//   · Cada público mira una cosa. Una decisión aburrida gusta a quien estudia y
//     vacía la grada de quien vino a ver un nocaut.
//   · Alrededor de peleadores, gimnasios, promotoras, países y pesos se juntan
//     peñas: nacen por algo, crecen, se enfadan, se parten y, a veces, siguen
//     cuando el suyo ya no pelea.
//   · Los rumores corren sin que nadie sepa si son verdad. El tiempo lo dice.
//
// Ser querido no te hace mejor: aquí no se toca el ranking ni el nivel de nadie.
//
// Aquí, las reglas. Lo que pasa en la partida, en lib/aficion_de_la_partida.dart.
// Sin interfaz (test/aficion_test.dart).
import 'dart:math';

/// Qué mira cada uno (§49.1). Nadie es solo una cosa: lo que te sigue es una mezcla.
enum Publico { deportivo, espectaculo, fiel, moda, tierra, gimnasio, historico, polemico, analitico, casual }

String nombreDelPublico(Publico p) => switch (p) {
      Publico.deportivo => 'Los que saben',
      Publico.espectaculo => 'Los que vienen a ver guerra',
      Publico.fiel => 'Los de siempre',
      Publico.moda => 'Los que van con quien gana',
      Publico.tierra => 'Los de tu tierra',
      Publico.gimnasio => 'Los de tu gimnasio',
      Publico.historico => 'Los que guardan las entradas',
      Publico.polemico => 'Los que vienen por la bronca',
      Publico.analitico => 'Los que lo ven dos veces',
      Publico.casual => 'Los que pasaban por ahí',
    };

String queMira(Publico p) => switch (p) {
      Publico.deportivo => 'A quién ganas y cómo de bueno era',
      Publico.espectaculo => 'Que nadie mire el reloj',
      Publico.fiel => 'Que no te rindas',
      Publico.moda => 'El cinturón',
      Publico.tierra => 'Que te acuerdes de dónde vienes',
      Publico.gimnasio => 'Que no dejes tirados a los tuyos',
      Publico.historico => 'Lo que quedará dentro de veinte años',
      Publico.polemico => 'Lo que dices cuando te ponen un micro',
      Publico.analitico => 'El plan, los pies, los números',
      Publico.casual => 'El resumen de la mañana siguiente',
    };

enum Suceso {
  victoria, derrota, empate, cinturon, pierdeElCinturon, bronca, nobleza, otraPromotora, otroGimnasio, noDaElPeso, //
  seRetira, vuelve, lesion, gesto, mentira, desplante, homenaje, promesaCumplida,
}

/// Algo que has hecho o que te ha pasado, como se ve desde la grada.
class LoQuePaso {
  final Suceso que;
  final double nota;
  final bool finalizo, sorpresa, polemica, enCasa;
  const LoQuePaso(this.que, {this.nota = 6, this.finalizo = false, this.sorpresa = false, this.polemica = false, this.enCasa = false});

  /// Perder dando la cara.
  bool get conHonor => que == Suceso.derrota && nota >= 5.4;
  bool get aburrida => que == Suceso.victoria && !finalizo && nota < 6;
}

/// Lo que le mueve a cada uno, de -14 a 14.
double loQueSiente(Publico p, LoQuePaso x) {
  final double n = x.nota;
  final double v = switch (x.que) {
    Suceso.victoria => switch (p) {
        Publico.deportivo => 2.5 + (x.sorpresa ? 6 : 0),
        Publico.espectaculo => (n - 6.4) * 2.8 + (x.finalizo ? 4 : -1),
        Publico.fiel => 2,
        Publico.moda => 5,
        Publico.tierra => 2.5 + (x.enCasa ? 5 : 0),
        Publico.gimnasio => 2.5,
        Publico.historico => x.sorpresa ? 5 : 1,
        Publico.polemico => x.polemica ? 5 : -0.5,
        Publico.analitico => (n - 5.9) * 2.2 - (x.polemica ? 5 : 0),
        Publico.casual => x.finalizo ? 5 : (n < 6 ? -4 : 1),
      },
    Suceso.derrota => switch (p) {
        Publico.deportivo => (x.conHonor ? 0.5 : -4) - (x.sorpresa ? 5 : 0),
        Publico.espectaculo => x.conHonor ? 5 : -5,
        Publico.fiel => x.conHonor ? 6 : 1,
        Publico.moda => -11,
        Publico.tierra => x.conHonor ? 3 : -1,
        Publico.gimnasio => x.conHonor ? 2 : 0,
        Publico.historico => x.conHonor ? 3 : -1,
        Publico.polemico => 1,
        Publico.analitico => x.conHonor ? 0 : -3,
        Publico.casual => x.conHonor ? -1 : -5,
      },
    Suceso.empate => p == Publico.espectaculo ? (n - 6) * 3 : (p == Publico.polemico ? 4 : -0.5),
    Suceso.cinturon => switch (p) {
        Publico.moda => 14,
        Publico.casual => 10,
        Publico.tierra => 10,
        _ => 7,
      },
    Suceso.pierdeElCinturon => switch (p) {
        Publico.moda => -12,
        Publico.casual => -6,
        Publico.fiel => 4,
        _ => -1,
      },
    Suceso.bronca => switch (p) {
        Publico.polemico => 9,
        Publico.casual => 3,
        Publico.espectaculo => 2,
        Publico.deportivo || Publico.historico => -5,
        Publico.gimnasio => -3,
        _ => -1,
      },
    Suceso.nobleza => switch (p) {
        Publico.polemico => -5,
        Publico.historico || Publico.deportivo => 5,
        Publico.fiel || Publico.gimnasio => 3,
        _ => 1,
      },
    Suceso.otraPromotora => switch (p) {
        Publico.fiel || Publico.tierra => -4,
        Publico.moda || Publico.casual => 2,
        _ => 0,
      },
    Suceso.otroGimnasio => switch (p) {
        Publico.gimnasio => -14,
        Publico.fiel => -4,
        Publico.analitico => 2,
        _ => -1,
      },
    Suceso.noDaElPeso => p == Publico.polemico ? 2 : (p == Publico.deportivo || p == Publico.analitico ? -9 : -5),
    Suceso.seRetira => p == Publico.moda ? -14 : (p == Publico.historico || p == Publico.fiel ? 10 : 2),
    Suceso.vuelve => p == Publico.analitico ? -4 : (p == Publico.fiel || p == Publico.casual ? 8 : 3),
    Suceso.lesion => p == Publico.moda ? -4 : (p == Publico.fiel ? 4 : 0),
    Suceso.gesto => switch (p) {
        Publico.fiel || Publico.tierra => 7,
        Publico.polemico || Publico.analitico => 0,
        _ => 3,
      },
    Suceso.homenaje => p == Publico.historico ? 13 : (p == Publico.polemico ? -3 : 2),
    Suceso.promesaCumplida => p == Publico.espectaculo ? 12 : 4,
    Suceso.mentira => p == Publico.polemico ? 3 : (p == Publico.fiel ? -11 : -5),
    Suceso.desplante => switch (p) {
        Publico.fiel => -8,
        Publico.polemico => 5,
        Publico.tierra => -6,
        _ => -2,
      },
  };
  return v.clamp(-14.0, 14.0);
}

/// Lo que se mueve la fidelidad: no es que gustes más, es que se queden.
double cambioDeFidelidad(LoQuePaso x) => switch (x.que) {
      Suceso.victoria => x.aburrida ? 0.1 : 0.7 + (x.finalizo ? 0.4 : 0) + (x.sorpresa ? 1.6 : 0) + (x.nota >= 8 ? 0.6 : 0),
      Suceso.derrota => x.conHonor ? 1.8 : -1.1 - (x.sorpresa ? 1.4 : 0),
      Suceso.empate => 0.2,
      Suceso.cinturon => 3,
      Suceso.pierdeElCinturon => 0.5,
      Suceso.bronca => -0.4,
      Suceso.nobleza => 1,
      Suceso.otraPromotora => -1.6,
      Suceso.otroGimnasio => -2.6,
      Suceso.noDaElPeso => -3,
      Suceso.seRetira => 6,
      Suceso.vuelve => 2,
      Suceso.lesion => 0.6,
      Suceso.gesto => 3,
      Suceso.homenaje => 1.5,
      Suceso.promesaCumplida => 3.5,
      Suceso.mentira => -7,
      Suceso.desplante => -5,
    };

/// De cada uno, qué parte de los que te siguen son. Cambia contigo: a quien no
/// conoce nadie le siguen los de su barrio.
Map<Publico, double> repartoDe({
  required int seguidores,
  required double fidelidad,
  required bool campeon,
  required int puesto,
  required int prestigio,
  required double finales,
  required int carisma,
  required int bronca,
  required int legado,
  required int prestigioDelGimnasio,
}) {
  final double tamano = (log(1 + seguidores / 500) / log(10)).clamp(0.0, 4.0) / 4;
  final Map<Publico, double> w = {
    Publico.deportivo: 6 + (puesto <= 15 ? 6 : 0) + prestigio * 0.05,
    Publico.espectaculo: 4 + finales * 14,
    Publico.fiel: 3 + fidelidad * 0.2,
    Publico.moda: 1 + (campeon ? 14 : 0) + (puesto <= 5 ? 6 : 0) + tamano * 6,
    Publico.tierra: 22 * (1 - tamano) + 5,
    Publico.gimnasio: 9 * (1 - tamano) + prestigioDelGimnasio * 0.05,
    Publico.historico: 1 + min(14, legado * 0.03),
    Publico.polemico: 1 + bronca * 0.14 + max(0, carisma - 75) * 0.12,
    Publico.analitico: 4 + prestigio * 0.03,
    Publico.casual: 2 + tamano * 26,
  };
  final double t = w.values.fold(0, (a, b) => a + b);
  return {for (final e in w.entries) e.key: e.value / t};
}

/// Cuántos irían contigo a cualquier sitio.
int fielesDe(int seguidores, double fidelidad) => (seguidores * (0.004 + pow(fidelidad / 100, 2) * 0.11)).round();

String nombreDeLaFidelidad(double f) => f >= 82
    ? 'Irían contigo al fin del mundo'
    : f >= 66
        ? 'No fallan'
        : f >= 48
            ? 'Vienen si pueden'
            : f >= 30
                ? 'Hoy sí, mañana ya se verá'
                : 'Te siguen. Nada más';

String loQuePiensan(double v) => v >= 76
    ? 'Te adoran'
    : v >= 60
        ? 'Contentos'
        : v >= 42
            ? 'Ni frío ni calor'
            : v >= 26
                ? 'Decepcionados'
                : 'Se han hartado';

/// Lo que opinan de una persona (tú, o el pupilo al que entrenas).
class TuAficion {
  /// Lo que piensan de fondo, de 0 a 100, y lo que sienten hoy, que se pasa.
  final Map<Publico, double> opinan, animo;
  double fidelidad;
  int desde;

  /// Los hechos que se cuentan de ti (números del archivo).
  final List<int> cuentan;

  TuAficion({this.fidelidad = 46, this.desde = 0, Map<Publico, double>? opinan, Map<Publico, double>? animo, List<int>? cuentan})
      : opinan = opinan ?? {for (final p in Publico.values) p: 52},
        animo = animo ?? {},
        cuentan = cuentan ?? [];

  double de(Publico p) => ((opinan[p] ?? 52) + (animo[p] ?? 0)).clamp(0.0, 100.0);

  /// En conjunto, según quién te sigue.
  double conjunto(Map<Publico, double> reparto) => reparto.entries.fold(0, (a, e) => a + e.value * de(e.key));

  void siente(LoQuePaso x, {double k = 1}) {
    for (final p in Publico.values) {
      final double v = loQueSiente(p, x) * k;
      animo[p] = ((animo[p] ?? 0) + v).clamp(-30.0, 30.0);
      opinan[p] = ((opinan[p] ?? 52) + v * 0.3).clamp(5.0, 96.0);
    }
    fidelidad = (fidelidad + cambioDeFidelidad(x) * k).clamp(8.0, 97.0);
  }

  /// Un mes más: lo de hoy se pasa, y quien lleva años aquí ya no se va.
  void unMes({required bool activo}) {
    for (final p in animo.keys.toList()) {
      final double v = animo[p]! * 0.82;
      v.abs() < 0.4 ? animo.remove(p) : animo[p] = v;
    }
    fidelidad = activo ? min(97, fidelidad + 0.05) : fidelidad + (40 - fidelidad) * 0.006;
  }

  List<Object> toRow() => [
        fidelidad, desde, [for (final p in Publico.values) (opinan[p] ?? 52).toStringAsFixed(1)], //
        {for (final e in animo.entries) e.key.name: double.parse(e.value.toStringAsFixed(1))}, cuentan,
      ];

  static TuAficion? fromRow(Object? r) {
    if (r is! List || r.length < 5 || r[0] is! num || r[1] is! num || r[2] is! List || r[3] is! Map || r[4] is! List) return null;
    final List<dynamic> o = r[2] as List;
    return TuAficion(
      fidelidad: (r[0] as num).toDouble(),
      desde: (r[1] as num).toInt(),
      opinan: {for (final p in Publico.values) p: p.index < o.length ? double.tryParse('${o[p.index]}') ?? 52 : 52},
      animo: {
        for (final e in (r[3] as Map).entries)
          if (Publico.values.asNameMap()['${e.key}'] case final Publico p when e.value is num) p: (e.value as num).toDouble(),
      },
      cuentan: [for (final x in r[4] as List) if (x is num) x.toInt()],
    );
  }
}

// ── LAS PEÑAS ───────────────────────────────────────────────────────────────

enum TipoDePena { persona, gimnasio, promotora, pais, peso }

/// Peñas de alguien a la vez, como mucho: en activo y de las que siguen sin él.
const int kPenasDePersona = 34, kPenasDeRecuerdo = 14;

/// Desde este calor, dos peñas se la tienen jurada.
const int kCalorDePenas = 45;

class Pena {
  final int id;
  final TipoDePena tipo;

  /// Número de la persona, clave del gimnasio, siglas, país o peso.
  final String clave;

  /// Cuál de los nombres le tocó, o el que le pusieron.
  int nombre;
  final int desde;

  /// Los que van de verdad.
  double gente;
  double fiel;
  Publico alma, alma2;
  final int costumbre;

  /// Con otras peñas: hacia arriba, bronca; hacia abajo, respeto.
  final Map<int, int> con;

  /// El suyo ya no pelea, ya no existe o cerró, y ellos siguen.
  bool recuerdo;

  /// Los que se quedaron con cómo era antes.
  final bool deAntes;

  /// Qué parte son veteranos, de 0 a 100.
  double viejos;

  /// El hecho del archivo por el que nació, y lo que cuentan.
  final int nacio;
  final List<int> cuentan;

  Pena(this.id, this.tipo, this.clave,
      {this.nombre = 0,
      required this.desde,
      required this.gente,
      this.fiel = 50,
      this.alma = Publico.deportivo,
      this.alma2 = Publico.casual,
      this.costumbre = 0,
      Map<int, int>? con,
      this.recuerdo = false,
      this.deAntes = false,
      this.viejos = 10,
      this.nacio = 0,
      List<int>? cuentan})
      : con = con ?? {},
        cuentan = cuentan ?? [];

  void contra(int otra, int n) {
    final int v = ((con[otra] ?? 0) + n).clamp(-100, 100);
    v == 0 ? con.remove(otra) : con[otra] = v;
  }

  List<Object> toRow() => [
        id, tipo.name, clave, nombre, desde, gente.round(), fiel.round(), alma.name, alma2.name, costumbre, //
        {for (final e in con.entries) '${e.key}': e.value}, recuerdo ? 1 : 0, deAntes ? 1 : 0, viejos.round(), nacio, cuentan,
      ];

  static Pena? fromRow(Object? r) {
    if (r is! List || r.length < 16) return null;
    final TipoDePena? t = TipoDePena.values.asNameMap()['${r[1]}'];
    if (t == null || [0, 3, 4, 5, 6, 9, 11, 12, 13, 14].any((i) => r[i] is! num) || r[10] is! Map || r[15] is! List) return null;
    int n(int i) => (r[i] as num).toInt();
    Publico p(int i) => Publico.values.asNameMap()['${r[i]}'] ?? Publico.casual;
    return Pena(n(0), t, '${r[2]}',
        nombre: n(3),
        desde: n(4),
        gente: n(5).toDouble(),
        fiel: n(6).toDouble(),
        alma: p(7),
        alma2: p(8),
        costumbre: n(9),
        con: {
          for (final e in (r[10] as Map).entries)
            if (int.tryParse('${e.key}') case final int k when e.value is num) k: (e.value as num).toInt(),
        },
        recuerdo: n(11) != 0,
        deAntes: n(12) != 0,
        viejos: n(13).toDouble(),
        nacio: n(14),
        cuentan: [for (final x in r[15] as List) if (x is num) x.toInt()]);
  }
}

const List<String> kCostumbres = [
  'Cantan en el segundo asalto, vaya como vaya.',
  'Llevan la misma bufanda desde el primer día.',
  'Quedan tres horas antes en el mismo bar.',
  'No se van hasta que apagan las luces.',
  'Nunca pitan al rival.',
  'Van en autobús, sea donde sea.',
  'Cuelgan su primera camiseta en la barandilla.',
  'Guardan un asiento vacío por uno que ya no está.',
  'Se ponen de pie en el último minuto.',
  'Llevan a los niños a hombros a la salida.',
];

String entreEllas(int v) => v >= 75
    ? 'No se sientan en la misma grada'
    : v >= kCalorDePenas
        ? 'Se la tienen jurada'
        : v >= 15
            ? 'Se pican'
            : v <= -40
                ? 'Se guardan sitio'
                : v <= -12
                    ? 'Se respetan'
                    : 'Se conocen';

String cuantoAguantan(double fiel) => fiel >= 80
    ? 'Están pase lo que pase'
    : fiel >= 60
        ? 'Aguantan una mala racha'
        : fiel >= 40
            ? 'Vienen a las grandes'
            : 'Van y vienen';

// ── LOS RUMORES ─────────────────────────────────────────────────────────────

enum TipoDeRumor { seRetira, cierra, laCompran, gimnasioCierra, ficha, teVas, dejasTuGimnasio }

enum EstadoDelRumor { enElAire, eraVerdad, eraMentira }

/// De dónde sale, y cuántas veces de cada cien tiene algo detrás. No se enseña:
/// se ve con los años, por lo que ha ido acertando.
const List<(String, int)> kFuentes = [
  ('Un foro', 30),
  ('Alguien que dice que entrena allí', 74),
  ('Una cuenta sin foto', 34),
  ('El taxista que los llevó', 52),
  ('Un vídeo que ya no está', 60),
];

/// Lo que haces con un rumor sobre ti.
enum RespuestaAlRumor { ninguna, loNiegas, callas, juegas }

class Rumor {
  final TipoDeRumor tipo;

  /// La persona, la promotora o el gimnasio del que se habla.
  final String de;

  /// Adónde (siglas), si va de un fichaje.
  final String a;
  final int mes, hasta, fuente;
  EstadoDelRumor estado;
  RespuestaAlRumor respuesta;

  Rumor(this.tipo, this.de,
      {this.a = '', required this.mes, required this.hasta, required this.fuente, this.estado = EstadoDelRumor.enElAire, this.respuesta = RespuestaAlRumor.ninguna});

  bool get tuyo => tipo == TipoDeRumor.teVas || tipo == TipoDeRumor.dejasTuGimnasio;

  List<Object> toRow() => [tipo.name, de, a, mes, hasta, fuente, estado.name, respuesta.name];

  static Rumor? fromRow(Object? r) {
    if (r is! List || r.length < 8 || r[3] is! num || r[4] is! num || r[5] is! num) return null;
    final TipoDeRumor? t = TipoDeRumor.values.asNameMap()['${r[0]}'];
    return t == null
        ? null
        : Rumor(t, '${r[1]}',
            a: '${r[2]}',
            mes: (r[3] as num).toInt(),
            hasta: (r[4] as num).toInt(),
            fuente: (r[5] as num).toInt().clamp(0, kFuentes.length - 1),
            estado: EstadoDelRumor.values.asNameMap()['${r[6]}'] ?? EstadoDelRumor.eraMentira,
            respuesta: RespuestaAlRumor.values.asNameMap()['${r[7]}'] ?? RespuestaAlRumor.ninguna);
  }
}

/// Lo que ha pasado con una peña.
enum Movida { nace, seParte, seUne, seApaga, seEnfrentan, hacenLasPaces, sigueSinEl }

class LaAficion {
  int semilla, siguiente, ultimoHecho;
  final Map<int, Pena> penas;

  /// Por número de persona: la tuya y la de quien entrenes.
  final Map<int, TuAficion> gente;
  final List<Rumor> rumores;

  /// Por fuente, lo que acertó y lo que no.
  final Map<int, (int, int)> aciertos;
  final List<({int mes, Movida que, int a, int b})> movidas;

  /// Lo que ya estaba decidido cuando alguien lo contó: retiradas y fichajes.
  final Set<int> decididos;

  /// Le prometiste una guerra a la grada.
  bool prometido;
  int ultimaDecision;

  /// Decisiones que solo pasan una vez, ya contadas.
  final Set<String> hechas;

  /// El nombre de las que ya no están, para poder contar lo que les pasó.
  final Map<int, String> apagadas;

  LaAficion({
    this.semilla = 0,
    this.siguiente = 1,
    this.ultimoHecho = 0,
    Map<int, Pena>? penas,
    Map<int, TuAficion>? gente,
    List<Rumor>? rumores,
    Map<int, (int, int)>? aciertos,
    List<({int mes, Movida que, int a, int b})>? movidas,
    this.prometido = false,
    this.ultimaDecision = 0,
    Set<String>? hechas,
    Map<int, String>? apagadas,
    Set<int>? decididos,
  })  : penas = penas ?? {},
        gente = gente ?? {},
        rumores = rumores ?? [],
        aciertos = aciertos ?? {},
        movidas = movidas ?? [],
        hechas = hechas ?? {},
        apagadas = apagadas ?? {},
        decididos = decididos ?? {};

  bool get vacia => semilla == 0;

  Pena? de(TipoDePena t, String clave) =>
      penas.values.where((p) => p.tipo == t && p.clave == clave && !p.deAntes).firstOrNull;

  void yaPitaron(int mes) => hechas
    ..remove('pitan')
    ..removeWhere((h) => h.startsWith('pitos.'))
    ..add('pitos.$mes');

  void apuntar(int mes, Movida que, int a, [int b = 0]) {
    movidas.insert(0, (mes: mes, que: que, a: a, b: b));
    if (movidas.length > 40) {
      movidas.removeLast();
      apagadas.removeWhere((id, _) => !movidas.any((x) => x.a == id || x.b == id));
    }
  }

  Map<String, dynamic> toJson() => {
        's': semilla,
        'n': siguiente,
        'h': ultimoHecho,
        'p': [for (final p in penas.values) p.toRow()],
        'g': {for (final e in gente.entries) '${e.key}': e.value.toRow()},
        'r': [for (final x in rumores) x.toRow()],
        'a': {for (final e in aciertos.entries) '${e.key}': [e.value.$1, e.value.$2]},
        'm': [for (final x in movidas) [x.mes, x.que.name, x.a, x.b]],
        if (decididos.isNotEmpty) 'c': decididos.toList(),
        if (prometido) 'w': 1,
        'u': ultimaDecision,
        if (hechas.isNotEmpty) 'd': hechas.toList(),
        if (apagadas.isNotEmpty) 'x': {for (final e in apagadas.entries) '${e.key}': e.value},
      };

  static LaAficion fromJson(Object? raw) {
    if (raw is! Map) return LaAficion();
    int n(String k, int si) => raw[k] is num ? (raw[k] as num).toInt() : si;
    List<dynamic> l(String k) => raw[k] is List ? raw[k] as List : const [];
    Map<dynamic, dynamic> m(String k) => raw[k] is Map ? raw[k] as Map : const {};
    return LaAficion(
      semilla: n('s', 0),
      siguiente: n('n', 1),
      ultimoHecho: n('h', 0),
      penas: {for (final r in l('p')) if (Pena.fromRow(r) case final Pena p) p.id: p},
      gente: {
        for (final e in m('g').entries)
          if ((int.tryParse('${e.key}'), TuAficion.fromRow(e.value)) case (final int id, final TuAficion t)) id: t,
      },
      rumores: [for (final r in l('r')) if (Rumor.fromRow(r) case final Rumor x) x],
      aciertos: {
        for (final e in m('a').entries)
          if (e.value case [final num si, final num no]) int.tryParse('${e.key}') ?? 0: (si.toInt(), no.toInt()),
      },
      movidas: [
        for (final r in l('m'))
          if (r case [final num mes, final String que, final num a, final num b])
            if (Movida.values.asNameMap()[que] case final Movida q) (mes: mes.toInt(), que: q, a: a.toInt(), b: b.toInt()),
      ],
      prometido: raw['w'] == 1,
      ultimaDecision: n('u', 0),
      hechas: {for (final x in l('d')) '$x'},
      decididos: {for (final x in l('c')) if (x is num) x.toInt()},
      apagadas: {for (final e in m('x').entries) int.tryParse('${e.key}') ?? 0: '${e.value}'},
    );
  }
}

// ── LO QUE MUEVEN ───────────────────────────────────────────────────────────

/// Los que se van con una derrota: de 1 a 28 por mil. Con una fidelidad normal,
/// los de siempre (15).
double seVanConUnaDerrota(double fidelidad, {required bool conHonor}) =>
    (0.015 + (46 - fidelidad) * 0.00026).clamp(0.002, 0.028) * (conHonor ? 0.5 : 1);

/// Lo que pesa en taquilla que vayan contigo, y que las dos gradas se piquen.
double pesoEnTaquilla(double fidelidad, {int picados = 0}) =>
    1 + ((fidelidad - 46) / 54 * 0.14).clamp(-0.1, 0.14) + (picados.clamp(0, 100) / 100 * 0.12);

/// Lo que ven las marcas: gente que no se va.
double pesoParaLasMarcas(double fidelidad, double conjunto) =>
    1 + ((fidelidad - 46) / 54 * 0.05).clamp(-0.04, 0.05) + ((conjunto - 52) / 48 * 0.04).clamp(-0.04, 0.04);
