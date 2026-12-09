// El peso de un peleador como en el MMA de verdad: el límite de cada
// categoría, un cuerpo hecho de músculo y grasa, la dieta del campamento, el
// corte de agua de la semana de pelea y la rehidratación hasta la noche del
// combate, donde cuenta lo que pesa cada uno.
//
// Avisos del jugador: "un sistema muy detallado para subir y bajar de peso,
// con riesgos, realista", y después "haz más realista lo de subidas y bajadas
// de peso, mucho". La primera versión movía un solo número dos kilos al mes
// según la dieta y el pesaje lo comparaba con el límite: no había campamento,
// ni agua, ni rehidratación, ni músculo, ni rival en la báscula.
import 'dart:math';

import 'fighter.dart' show DietPlan, LifestyleChoice;
import 'fighter_database.dart' show weightClasses;

/// Límite de cada categoría en kilos, el de las reglas unificadas.
const Map<String, double> kLimiteKg = {
  'Flyweight (125 lbs)': 56.7,
  'Bantamweight (135 lbs)': 61.2,
  'Featherweight (145 lbs)': 65.8,
  'Lightweight (155 lbs)': 70.3,
  'Welterweight (170 lbs)': 77.1,
  'Middleweight (185 lbs)': 83.9,
  'Light Heavyweight (205 lbs)': 93.0,
  'Heavyweight (265 lbs)': 120.2,
};

double limiteKg(String peso) => kLimiteKg[peso] ?? 120.2;

bool esPesoPesado(String peso) => peso.startsWith('Heavyweight');

/// El margen de las peleas sin título: una libra, como en la UFC. En las de
/// título hay que dar el límite exacto.
const double kToleranciaKg = 0.45;

/// La categoría de al lado: [paso] 1 arriba, -1 abajo. Null si no hay.
String? categoriaVecina(String peso, int paso) {
  final int i = weightClasses.indexOf(peso);
  if (i < 0) return null;
  final int j = i + paso;
  return j >= 0 && j < weightClasses.length ? weightClasses[j] : null;
}

// ── EL CUERPO ────────────────────────────────────────────────────────────────
// Un peleador pesa su músculo (masa magra: músculo, hueso, órganos) más su
// grasa. El músculo cambia despacio: unos 0,4 kg al mes en el mejor caso. La
// grasa, deprisa: hasta un kilo por semana a dieta, y algo menos al revés.

/// Por debajo de esta grasa el cuerpo se come el músculo para seguir bajando.
const double kGrasaMinima = 0.06;

/// La grasa con la que se llega a la semana de pelea apurando de verdad.
const double kGrasaDeCompeticion = 0.08;

/// La grasa de calle de un peleador que se cuida.
const double kGrasaDeCalle = 0.13;

/// Lo que pesa alguien con [magra] kilos de músculo y un [grasa] de grasa.
double pesoConGrasa(double magra, double grasa) => magra / (1 - grasa);

/// La grasa de quien pesa [peso] con [magra] de músculo, de 0 a 1.
double grasaDe(double peso, double magra) => peso <= 0 ? 0 : max(0.0, (peso - magra) / peso);

/// El peso de calle típico de quien pelea en [peso]: un 10% por encima del
/// límite. En el pesado se pelea con lo que se pesa.
double pesoNaturalTipico(String peso) => esPesoPesado(peso) ? 112.0 : limiteKg(peso) * 1.10;

/// El músculo típico de la categoría: el peso de calle con un 13% de grasa. Un
/// ligero, 67 kg.
double masaMagraTipica(String peso) => pesoNaturalTipico(peso) * (1 - kGrasaDeCalle);

/// Lo más ligero que se puede llegar a la semana de pelea con [magra] de
/// músculo sin comérselo.
double pesoMinimoDeSemana(double magra) => pesoConGrasa(magra, kGrasaDeCompeticion);

/// La grasa a la que tiende el cuerpo fuera del campamento: la dieta, la vida
/// que lleva, la disciplina, la edad y si está parado por una lesión.
double grasaDeFondo({
  required DietPlan dieta,
  required LifestyleChoice vida,
  required int disciplina,
  required int edad,
  bool lesionado = false,
}) {
  double g = switch (dieta) {
    DietPlan.normal => 0.13,
    DietPlan.bulk => 0.16,
    DietPlan.cutting => 0.09,
    DietPlan.keto => 0.10,
  };
  g += switch (vida) {
    LifestyleChoice.socialLife => 0.02,
    LifestyleChoice.isolated => -0.01,
    _ => 0.0,
  };
  // Con poca disciplina, después de cada pelea se come de todo.
  g += (65 - disciplina) / 1000;
  if (edad > 30) g += (edad - 30) * 0.002;
  if (lesionado) g += 0.015;
  return g.clamp(0.07, 0.24);
}

/// El músculo que gana una sesión de entrenamiento, en kilos. Con volumen y
/// pesas, un joven gana unos 0,4 kg al mes; pasados los 30, bastante menos. A
/// dieta no se gana.
double musculoPorSesion(DietPlan dieta, int edad, {required bool aDieta}) {
  if (aDieta) return 0;
  final double base = switch (dieta) {
    DietPlan.bulk => 0.028,
    DietPlan.normal => 0.010,
    DietPlan.keto => 0.006,
    DietPlan.cutting => 0.0,
  };
  final double porEdad = edad <= 25 ? 1.2 : (edad <= 30 ? 1.0 : (edad <= 34 ? 0.7 : 0.4));
  return base * porEdad;
}

// ── LA DIETA DEL CAMPAMENTO ──────────────────────────────────────────────────
// En el campamento se baja grasa para llegar a la semana de pelea a unos
// kilos del límite; esos últimos kilos son agua y se sacan los últimos días.
// Bajar más en la dieta deja menos agua que sacar, pero cuesta: deprisa, o con
// poca grasa ya, se entrena peor, se acaba más cansado y se pierde músculo.

enum RitmoDeCorte { suave, normal, duro }

/// A cuánto por encima del límite se quiere llegar a la semana de pelea.
double factorDeLlegada(RitmoDeCorte r) => switch (r) {
      RitmoDeCorte.suave => 1.09,
      RitmoDeCorte.normal => 1.07,
      RitmoDeCorte.duro => 1.05,
    };

/// Lo máximo que se baja a la semana, en % del peso.
double ritmoSemanal(RitmoDeCorte r) => switch (r) {
      RitmoDeCorte.suave => 0.5,
      RitmoDeCorte.normal => 1.0,
      RitmoDeCorte.duro => 1.5,
    };

String nombreDelRitmo(RitmoDeCorte r) => switch (r) {
      RitmoDeCorte.suave => 'Suave',
      RitmoDeCorte.normal => 'Normal',
      RitmoDeCorte.duro => 'Duro',
    };

String explicacionDelRitmo(RitmoDeCorte r) => switch (r) {
      RitmoDeCorte.suave =>
        'Medio kilo a la semana como mucho. Entrenas entero y llegas con más agua que sacar.',
      RitmoDeCorte.normal => 'Hasta un 1% a la semana: lo que planifica cualquier nutricionista.',
      RitmoDeCorte.duro =>
        'Hasta un 1,5% a la semana. Llegas más seco al pesaje, pero entrenas cansado y pierdes músculo.',
    };

/// Una sesión de dieta del campamento (dos días): cuánto se baja y lo que se
/// pierde de músculo por el camino.
({double peso, double magra, double ritmo}) diaDeDieta({
  required double peso,
  required double magra,
  required double objetivo,
  required int avancesQuedan,
  required RitmoDeCorte ritmo,
  required double adherencia,
}) {
  final double falta = peso - objetivo;
  if (falta <= 0) return (peso: peso, magra: magra, ritmo: 0);
  // El nutricionista reparte lo que falta y deja libres los últimos días.
  final double necesario = falta / max(1, avancesQuedan - 2);
  final double tope = peso * ritmoSemanal(ritmo) / 100 * (2 / 7);
  final double baja = min(necesario, tope) * adherencia;
  double m = magra;
  // Bajar deprisa se come algo de músculo, y más cuanto menos grasa queda.
  final double semanal = baja / peso * 350;
  if (semanal > 0.8) m -= baja * (semanal - 0.8) * 0.35;
  if (grasaDe(peso, magra) < 0.09) m -= baja * 0.15;
  // Sin grasa que quitar, lo que se baja es músculo, y cuesta el doble.
  double nuevo = peso - baja;
  final double suelo = pesoConGrasa(m, kGrasaMinima);
  if (nuevo < suelo) {
    final double deMusculo = (suelo - nuevo) * 0.5;
    m -= deMusculo;
    nuevo = max(nuevo + deMusculo, pesoConGrasa(m, kGrasaMinima));
  }
  return (peso: nuevo, magra: m, ritmo: (peso - nuevo) / peso * 350);
}

// ── EL CORTE DE AGUA ─────────────────────────────────────────────────────────

/// Cómo de duro es el corte de agua de la semana de pelea, en % del peso.
/// Hasta un 7% es lo normal en el MMA; pasado el 9,5% hay quien acaba en el
/// hospital, y por encima del 12% casi nadie lo da.
enum Corte { ninguno, normal, duro, peligroso, imposible }

Corte gravedadDelCorte(double porcentaje) {
  if (porcentaje < 2) return Corte.ninguno;
  if (porcentaje < 7) return Corte.normal;
  if (porcentaje < 9.5) return Corte.duro;
  if (porcentaje < 12) return Corte.peligroso;
  return Corte.imposible;
}

String nombreDelCorte(Corte c) => switch (c) {
      Corte.ninguno => 'sin corte',
      Corte.normal => 'corte normal',
      Corte.duro => 'corte duro',
      Corte.peligroso => 'corte peligroso',
      Corte.imposible => 'corte casi imposible',
    };

/// Lo que hay que sacar de agua, en % del peso, para pesar [objetivo].
double porcentajeDeCorte(double peso, double objetivo) =>
    peso <= objetivo ? 0 : (peso - objetivo) / peso * 100;

double _tramo(double x, double x0, double y0, double x1, double y1) =>
    y0 + (y1 - y0) * ((x - x0) / (x1 - x0)).clamp(0.0, 1.0);

/// Probabilidad base, en %, de dar el peso con un corte de agua de [pct]%,
/// antes de la disciplina, la edad, el cansancio y el nutricionista.
double probabilidadBaseDePeso(double pct) {
  if (pct <= 3) return 100;
  if (pct <= 7) return _tramo(pct, 3, 100, 7, 93);
  if (pct <= 9.5) return _tramo(pct, 7, 93, 9.5, 74);
  if (pct <= 12) return _tramo(pct, 9.5, 74, 12, 46);
  if (pct <= 15) return _tramo(pct, 12, 46, 15, 16);
  return 10;
}

/// Riesgo base, en %, de acabar en el hospital: deshidratación, riñones.
double riesgoDeHospitalBase(double pct) {
  if (pct < 8) return 0;
  if (pct < 10) return _tramo(pct, 8, 0, 10, 2);
  if (pct < 12) return _tramo(pct, 10, 2, 12, 6);
  if (pct < 15) return _tramo(pct, 12, 6, 15, 15);
  return min(35, 15 + (pct - 15) * 3);
}

/// Qué parte del agua se recupera entre el pesaje y la pelea: unas treinta
/// horas, sin gotero (la UFC lo prohíbe desde 2015). Cuanto más se saca, peor
/// se recupera; la sauna y la edad, también.
double recuperacionDelAgua(double pct, {required bool sauna, required int edad}) {
  double r = 1.0 - max(0.0, pct - 4) * 0.03;
  if (sauna) r -= 0.06;
  if (edad > 30) r -= (edad - 30) * 0.01;
  return r.clamp(0.55, 1.0);
}

/// Lo que cuesta subir a la jaula sin estar del todo rehidratado. [pct] es el
/// corte de agua; [deficit], el agua que no se ha recuperado, en % del peso. El
/// cerebro, mal hidratado, aguanta peor los golpes: de ahí la barbilla.
({int cardio, int barbilla}) desgasteDelCorte(double pct, double deficit) => (
      cardio: min(25, (deficit * 4 + max(0.0, pct - 7) * 1.2).round()),
      barbilla: min(18, (deficit * 3 + max(0.0, pct - 8) * 1.0).round()),
    );

// ── LOS DEMÁS ────────────────────────────────────────────────────────────────

int _hash(String s) {
  int h = 7;
  for (final c in s.codeUnits) {
    h = (h * 31 + c) & 0x3fffffff;
  }
  return h;
}

/// Con cuánto sube a la jaula un peleador del mundo en [peso]: entre un 5,5 y
/// un 13% por encima del límite, algo más los que más pegan. Sale de su nombre:
/// es siempre el mismo.
double pesoEnLaJaulaDe(String nombre, int potencia, String peso) {
  final int h = _hash(nombre);
  if (esPesoPesado(peso)) {
    return min(limiteKg(peso) + 1.5, 103.0 + h % 15 + (potencia - 70) * 0.15);
  }
  return limiteKg(peso) * (1.055 + (h % 9) * 0.009 + (potencia - 70) * 0.0006);
}

/// Si un peleador del mundo corta mucho (sube a la jaula muy por encima del
/// límite), falla el peso más a menudo: el 3% de las veces, o el 7%.
int probabilidadDeFallarDe(String nombre, String peso) {
  if (esPesoPesado(peso)) return 1;
  return _hash(nombre) % 9 >= 7 ? 7 : 3;
}

/// Lo que cambia en la pelea por el tamaño en la jaula: [diferencia] son los
/// kilos de más (positivo) o de menos que el rival esa noche.
///
/// Más grande: pegas más y encajas mejor, pero mover más peso cansa. Más
/// pequeño: al revés.
class EfectoDeTamano {
  final int potencia;
  final int barbilla;
  final int cardio;
  const EfectoDeTamano(this.potencia, this.barbilla, this.cardio);
  bool get hayEfecto => potencia != 0 || barbilla != 0 || cardio != 0;
}

EfectoDeTamano efectoDeTamano(double diferencia, String peso) {
  final double rel = diferencia / limiteKg(peso) * 100;
  if (rel.abs() < 1.5) return const EfectoDeTamano(0, 0, 0);
  if (rel > 0) {
    return EfectoDeTamano(min(8, (rel * 0.9).round()), min(5, (rel * 0.5).round()), -min(3, (rel * 0.3).round()));
  }
  final double d = -rel;
  return EfectoDeTamano(-min(8, (d * 0.9).round()), -min(5, (d * 0.5).round()), min(4, (d * 0.4).round()));
}

/// Kilos con un decimal y coma, como se escriben en español.
String kg(double v) => '${v.toStringAsFixed(1).replaceAll('.', ',')} kg';

/// Un porcentaje con un decimal y coma.
String pct1(double v) => '${v.toStringAsFixed(1).replaceAll('.', ',')}%';

// ── EL PESAJE ────────────────────────────────────────────────────────────────

/// Lo que costaría el pesaje de hoy con un método: lo enseña el diálogo antes
/// de elegir y lo usa el pesaje de verdad.
class PlanDePesaje {
  /// El agua que hay que sacar, en % del peso y en kilos.
  final double pct;
  final double aSacar;
  final Corte grado;

  /// Probabilidad de dar el peso y riesgo de hospital, en %.
  final int prob;
  final int hospital;

  /// Lo que cuesta en la pelea: el agua que no se recupera. Deshidratado se
  /// cansa antes, se encaja peor y se pega con menos fuerza (un estudio de la
  /// Universidad del Fraser Valley con 60 peleadores midió menos fuerza en el
  /// tren superior, peor función cognitiva y peor capacidad cardiovascular).
  final int cardio;
  final int barbilla;
  final int potencia;

  /// Lo que marcaría la báscula y lo que pesaríais cada uno en la jaula.
  final double bascula;
  final double jaula;
  final double rivalJaula;
  final EfectoDeTamano tam;

  final double limite;
  final double tolerancia;
  final bool titulo;

  const PlanDePesaje({
    required this.pct,
    required this.aSacar,
    required this.grado,
    required this.prob,
    required this.hospital,
    required this.cardio,
    required this.barbilla,
    this.potencia = 0,
    required this.bascula,
    required this.jaula,
    required this.rivalJaula,
    required this.tam,
    required this.limite,
    required this.tolerancia,
    required this.titulo,
  });
}

/// Lo que queda por decidir después de subir a la báscula.
enum DecisionDePeso {
  ninguna,

  /// Te has pasado por poco: una hora más de sauna o aceptar la multa.
  reintentar,

  /// Tu rival no ha dado el peso: pelear igualmente o no pelear.
  rivalFuera,
}

/// Cómo fue el pesaje de la pelea que viene. Se guarda con la partida: cerrar
/// la app no repite un pesaje fallado.
class Pesaje {
  /// Lo que pesabas al empezar la semana de pelea y lo que marcó la báscula.
  double antes;
  double bascula;
  double limite;
  double tolerancia;

  /// El agua sacada, en % del peso.
  double pct;

  /// Lo que pesaréis cada uno en la jaula, ya rehidratados.
  double jaula;
  double rivalJaula;

  /// Kilos por encima del límite; 0 si se dio el peso.
  double sobra;
  double rivalSobra;

  bool titulo;

  /// Quién no puede ganar el cinturón por no dar el peso.
  String? sinTitulo;

  DecisionDePeso pendiente;

  /// Lo que contó el pesaje, para enseñarlo otra vez.
  String texto;

  /// Lo que el agua que no se recupera quita esta noche (solo si se cortó).
  int quitaCardio;
  int quitaBarbilla;
  int quitaPotencia;

  /// Ya pasó por la rehidratación con el nutricionista (anuncio).
  bool rehidratado;

  Pesaje({
    required this.antes,
    required this.bascula,
    required this.limite,
    required this.tolerancia,
    required this.pct,
    required this.jaula,
    required this.rivalJaula,
    this.sobra = 0,
    this.rivalSobra = 0,
    this.titulo = false,
    this.sinTitulo,
    this.pendiente = DecisionDePeso.ninguna,
    this.texto = '',
    this.quitaCardio = 0,
    this.quitaBarbilla = 0,
    this.quitaPotencia = 0,
    this.rehidratado = false,
  });

  bool get diste => sobra <= 0;

  Map<String, dynamic> toJson() => {
        'antes': antes,
        'bascula': bascula,
        'limite': limite,
        'tolerancia': tolerancia,
        'pct': pct,
        'jaula': jaula,
        'rivalJaula': rivalJaula,
        'sobra': sobra,
        'rivalSobra': rivalSobra,
        'titulo': titulo,
        'sinTitulo': sinTitulo,
        'pendiente': pendiente.index,
        'texto': texto,
        'qc': quitaCardio,
        'qb': quitaBarbilla,
        'qp': quitaPotencia,
        'rehidratado': rehidratado,
      };

  static Pesaje fromJson(Map<String, dynamic> d) {
    double n(String k) => (d[k] as num?)?.toDouble() ?? 0;
    final int p = (d['pendiente'] as num?)?.toInt() ?? 0;
    return Pesaje(
      antes: n('antes'),
      bascula: n('bascula'),
      limite: n('limite'),
      tolerancia: n('tolerancia'),
      pct: n('pct'),
      jaula: n('jaula'),
      rivalJaula: n('rivalJaula'),
      sobra: n('sobra'),
      rivalSobra: n('rivalSobra'),
      titulo: d['titulo'] as bool? ?? false,
      sinTitulo: d['sinTitulo'] as String?,
      pendiente: DecisionDePeso.values[p.clamp(0, DecisionDePeso.values.length - 1)],
      texto: d['texto'] as String? ?? '',
      quitaCardio: (d['qc'] as num?)?.toInt() ?? 0,
      quitaBarbilla: (d['qb'] as num?)?.toInt() ?? 0,
      quitaPotencia: (d['qp'] as num?)?.toInt() ?? 0,
      rehidratado: d['rehidratado'] as bool? ?? false,
    );
  }
}

/// Nombre de la categoría de peso para enseñar. La base guarda el inglés.
String nombrePeso(String w) {
  if (w.startsWith('Flyweight')) return 'Peso mosca';
  if (w.startsWith('Bantamweight')) return 'Peso gallo';
  if (w.startsWith('Featherweight')) return 'Peso pluma';
  if (w.startsWith('Lightweight')) return 'Peso ligero';
  if (w.startsWith('Welterweight')) return 'Peso wélter';
  if (w.startsWith('Middleweight')) return 'Peso medio';
  if (w.startsWith('Light Heavyweight')) return 'Peso semipesado';
  if (w.startsWith('Heavyweight')) return 'Peso pesado';
  return w;
}
