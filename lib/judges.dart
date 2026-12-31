// Los jueces. Antes eran tres copias de la misma fórmula con ruido encima, así
// que discrepaban por azar y nunca por criterio. Ahora cada uno mira la pelea a
// su manera y aplica las Reglas Unificadas por orden de prioridad:
//
//   1. Golpeo y lucha efectivos: manda, y los demás solo cuentan si aquí no hay
//      nada que los separe.
//   2. Agresividad efectiva.
//   3. Control de la zona de combate.
//
// Medidas de referencia, en el apartado de jueces de DATABASE_AUDIT.md.
import 'dart:math';

/// Lo que hizo un peleador en un asalto.
class LadoAsalto {
  final double dano;
  final int golpes;
  final int derribos;
  final int caidas;
  final int sumisiones;
  final int control;
  final int presion;

  /// Lo que hizo en el último minuto, que es lo que el juez tiene más fresco.
  final double ultimoMinuto;

  /// Minutos del asalto que se llevó con claridad.
  final int minutos;

  const LadoAsalto({
    required this.dano,
    required this.golpes,
    required this.derribos,
    required this.caidas,
    required this.sumisiones,
    required this.control,
    required this.presion,
    required this.ultimoMinuto,
    required this.minutos,
  });
}

/// Un asalto entero, para puntuarlo y para enseñarlo luego en la tarjeta.
class ResumenAsalto {
  final int numero;
  final LadoAsalto a;
  final LadoAsalto b;

  /// Puntos que quitó el árbitro en este asalto. Valen igual en las tres tarjetas.
  final int deduccionesA;
  final int deduccionesB;

  const ResumenAsalto({
    required this.numero,
    required this.a,
    required this.b,
    this.deduccionesA = 0,
    this.deduccionesB = 0,
  });
}

/// Un juez: en qué se fija, cuánto se equivoca y lo que le cuesta dar un 10-8.
class Juez {
  final String nombre;

  /// Cómo lo describe el circuito. Se enseña bajo la tarjeta oficial.
  final String perfil;

  final double dano;
  final double volumen;
  final double lucha;
  final double presion;

  /// Margen de error al ver un asalto, en la escala de `_efectivo`.
  final double error;

  /// Cuánto pesa el último minuto en su recuerdo del asalto.
  final double memoria;

  /// Probabilidad de dar el 10-8 cuando la regla dice que debe "considerarlo".
  final double dureza;

  const Juez({
    required this.nombre,
    required this.perfil,
    this.dano = 1.0,
    this.volumen = 1.0,
    this.lucha = 1.0,
    this.presion = 1.0,
    this.error = 40,
    this.memoria = 0.25,
    this.dureza = 0.35,
  });

  /// La plantilla es inventada: ningún nombre corresponde a un juez real.
  static const List<Juez> plantilla = [
    Juez(nombre: 'Marta Quiroga', perfil: 'Tarjetas equilibradas'),
    Juez(nombre: 'Ed Lindqvist', perfil: 'Premia el daño por encima de todo', dano: 1.3, volumen: 0.8, dureza: 0.5),
    Juez(nombre: 'Rhys Calloway', perfil: 'Cuenta golpes', dano: 0.8, volumen: 1.35, lucha: 0.9),
    Juez(nombre: 'Hana Sato', perfil: 'Valora la lucha', lucha: 1.4, volumen: 0.9, dureza: 0.3),
    Juez(nombre: 'Viktor Beck', perfil: 'Le gusta quien va hacia delante', presion: 2.0, memoria: 0.4, lucha: 0.9),
    Juez(nombre: 'Inês Moura', perfil: 'Tarjetas equilibradas', error: 34),
    Juez(nombre: 'Dale Pruitt', perfil: 'La tarjeta más discutida del circuito', lucha: 1.25, error: 56, memoria: 0.5),
    Juez(nombre: 'Noor Haddad', perfil: 'Premia el daño por encima de todo', dano: 1.25, volumen: 0.85, dureza: 0.45, error: 36),
    Juez(nombre: 'Callum Reid', perfil: 'Se acuerda sobre todo del final del asalto', memoria: 0.6, error: 42),
    Juez(nombre: 'Olga Serrano', perfil: 'Cuenta golpes', dano: 0.85, volumen: 1.3, dureza: 0.25),
    Juez(nombre: 'Tomasz Wrona', perfil: 'Le gusta quien va hacia delante', presion: 1.8, dano: 1.1, lucha: 0.85),
    Juez(nombre: 'Priya Nair', perfil: 'La más exigente con el 10-8', error: 33, dureza: 0.15),
  ];

  /// Un periodista en la grada, o la esquina: mira sin manías.
  static const Juez neutral = Juez(nombre: '', perfil: '', error: 34);

  /// Lo que le saca A a B en un asalto visto sin manías. No lleva error: es lo
  /// que pasó, no lo que ha visto nadie.
  double ventaja(ResumenAsalto r) => _efectivo(r.a) - _efectivo(r.b);

  /// [cuantos] jueces distintos para una pelea: tres, o los cinco del boxeo
  /// amateur.
  static List<Juez> sortear(Random rng, [int cuantos = 3]) {
    final copia = List<Juez>.of(plantilla)..shuffle(rng);
    return copia.sublist(0, cuantos);
  }

  String get apellido => nombre.split(' ').last;

  /// Criterio 1. Es la única vara con la que se separan la mayoría de asaltos.
  double _efectivo(LadoAsalto l) =>
      l.dano * 1.30 * dano +
      l.caidas * 26.0 * dano +
      l.golpes * 1.25 * volumen +
      l.derribos * 9.0 * lucha +
      l.sumisiones * 8.0 * lucha +
      l.control * 0.45 * lucha;

  /// Puntúa un asalto: (nota de A, nota de B), sin deducciones.
  ///
  /// [sesgo] es el público: 1 si A pelea en casa, -1 si es B. Solo cuenta en
  /// los asaltos que el primer criterio no separa, que es donde los jueces
  /// reales se dejan llevar por la grada.
  (int, int) puntuar(ResumenAsalto r, Random rng, {double sesgo = 0}) {
    final double efA = _efectivo(r.a);
    final double efB = _efectivo(r.b);
    final double real = efA - efB;

    double vista = real +
        memoria * (r.a.ultimoMinuto - r.b.ultimoMinuto) +
        (rng.nextDouble() - 0.5) * (real.abs() * 0.10 + error * 2);

    // Solo si el primer criterio no los separa se mira el siguiente.
    if (vista.abs() < _parejo) {
      vista += (r.a.presion - r.b.presion) * 1.6 * presion;
      vista += sesgo * _empujeDelPublico;
    }
    if (vista.abs() < 1.0) {
      vista += (r.a.control - r.b.control) * 0.15;
    }
    if (vista.abs() < _tablas) return (10, 10);

    final bool ganaA = vista > 0;
    final int nota = _notaDelPerdedor(
      ganador: ganaA ? r.a : r.b,
      perdedor: ganaA ? r.b : r.a,
      ventaja: vista.abs(),
      rng: rng,
    );
    return ganaA ? (10, nota) : (nota, 10);
  }

  /// 10-9, salvo que el asalto cumpla la regla del 10-8: daño, dominio y
  /// duración. Sin daño no hay 10-8, por mucho que uno controle.
  int _notaDelPerdedor({
    required LadoAsalto ganador,
    required LadoAsalto perdedor,
    required double ventaja,
    required Random rng,
  }) {
    final double ofensivaG = _efectivo(ganador);
    final double ofensivaP = _efectivo(perdedor);

    final bool hizoDano = ganador.dano >= _danoGrave || (ganador.caidas >= 1 && ganador.dano >= _danoCaida);
    if (!hizoDano || ventaja < _ventaja108) return 9;

    final bool dominio = ofensivaP <= ofensivaG * 0.12;
    final bool duracion = ganador.minutos >= 4;

    if (dominio && duracion) {
      final bool aplastante = ganador.caidas >= 2 && ventaja >= _ventaja107 && ganador.minutos == 5;
      return aplastante && rng.nextDouble() < dureza ? 7 : 8;
    }
    if (dominio || duracion) return rng.nextDouble() < dureza ? 8 : 9;
    return 9;
  }

  // Calibrados contra las tarjetas reales: el reparto está en DATABASE_AUDIT.md.
  static const double _parejo = 7;
  static const double _empujeDelPublico = 2.5;
  static const double _tablas = 0.35;
  static const double _danoGrave = 52;
  static const double _danoCaida = 30;
  static const double _ventaja108 = 108;
  static const double _ventaja107 = 170;
}

/// Una falta que el árbitro ha parado.
enum TipoFalta {
  dedoEnOjo('dedo en el ojo', puedeDejarFuera: true, accidental: true),
  golpeBajo('golpe bajo', puedeDejarFuera: true, accidental: true),
  rodillazoIlegal('rodillazo a un rival en el suelo', puedeDejarFuera: true),
  nuca('golpe a la nuca'),
  agarrarJaula('agarrarse a la jaula'),
  agarrarGuante('agarrar el guante'),

  // Las de los deportes de ring (FightEngine.deporte). Al final: se guardan por
  // su nombre, pero nadie cuenta con que cambien de sitio.
  cabezazo('cabezazo', puedeDejarFuera: true, accidental: true),
  agarrar('agarrar sin pegar'),
  agarrarCuerdas('agarrarse a las cuerdas'),
  codoIlegal('codazo ilegal');

  final String nombre;
  final bool puedeDejarFuera;
  final bool accidental;

  const TipoFalta(this.nombre, {this.puedeDejarFuera = false, this.accidental = false});
}

enum CastigoFalta { aviso, punto, descalificacion }

class Falta {
  final int asalto;
  final bool deA;
  final TipoFalta tipo;
  final CastigoFalta castigo;

  const Falta({required this.asalto, required this.deA, required this.tipo, required this.castigo});
}

/// Cómo votó un jurado.
class Veredicto {
  final int conA;
  final int conB;
  final int tablas;

  const Veredicto(this.conA, this.conB, this.tablas);

  /// El nombre oficial, de las Reglas Unificadas. `null` es que gana nadie.
  (bool?, String) leer({bool tecnica = false}) {
    final String t = tecnica ? ' Técnica' : '';
    // Cinco jueces: gana quien convence a más.
    if (conA + conB + tablas != 3 && conA != conB) {
      final int mas = max(conA, conB), menos = min(conA, conB);
      return (
        conA > conB,
        mas == conA + conB + tablas
            ? 'Decisión$t Unánime'
            : menos == 0
                ? 'Decisión$t Mayoritaria'
                : 'Decisión$t Dividida'
      );
    }
    if (conA == 3) return (true, 'Decisión$t Unánime');
    if (conB == 3) return (false, 'Decisión$t Unánime');
    if (conA == 2 && conB == 1) return (true, 'Decisión$t Dividida');
    if (conB == 2 && conA == 1) return (false, 'Decisión$t Dividida');
    if (conA == 2 && tablas == 1) return (true, 'Decisión$t Mayoritaria');
    if (conB == 2 && tablas == 1) return (false, 'Decisión$t Mayoritaria');
    if (tablas == 3) return (null, tecnica ? 'Empate Técnico' : 'Empate Unánime');
    // Dos tablas y una tarjeta con ganador, o 1-1-1: si los jueces dicen empate
    // es empate, nunca se desempata por puntos totales.
    if (tablas == 2) return (null, tecnica ? 'Empate Técnico' : 'Empate Mayoritario');
    return (null, tecnica ? 'Empate Técnico' : 'Empate Dividido');
  }
}

/// Lo que la comisión ve al repasar una derrota de A a las tarjetas, sin
/// manías ni suerte: 2, un robo claro (ganó la mayoría de los asaltos con
/// claridad y ninguno fue claramente del otro); 1, discutible (le sacó más
/// asaltos y más en total); 0, la tarjeta se sostiene.
int revisarLasImagenes(List<ResumenAsalto> asaltos) {
  if (asaltos.isEmpty) return 0;
  int mios = 0, suyos = 0;
  double a = 0, b = 0;
  for (final r in asaltos) {
    final double ea = Juez.neutral._efectivo(r.a), eb = Juez.neutral._efectivo(r.b);
    a += ea;
    b += eb;
    final double ventaja = (ea - eb) / (ea + eb + 1);
    if (ventaja > 0.12) {
      mios++;
    } else if (ventaja < -0.12) {
      suyos++;
    }
  }
  if (mios * 2 > asaltos.length && suyos == 0) return 2;
  return mios > suyos && a > b ? 1 : 0;
}
