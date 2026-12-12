// El calendario de tu establo. Aviso del jugador: "en el modo entrenador
// parece que tú eres el peleador; que no sea así: puedes coger varios
// peleadores, aunque muchos no, y lo ves desde tu perspectiva, la del
// entrenador".
//
// Cada peleador de tu establo tiene su carrera en el mundo (su promotora, su
// puesto) y ahora también sus peleas con fecha: la promotora le busca rival,
// la pelea entra en tu agenda y, el día que toca, decides si vas tú a su
// esquina (la pelea se juega en la pantalla de combate, tú das las órdenes)
// o manda a tu ayudante (se disputa sola). Como en un gimnasio de verdad, el
// entrenador cobra un diez por ciento de la bolsa de los suyos.
//
// Sin interfaz (test/establo_test.dart).

/// Lo que se lleva el entrenador de cada bolsa de los suyos.
const double kParteDelEntrenador = 0.10;

/// Avances (de dos días) entre que se firma la pelea y la fecha: de cinco a
/// nueve semanas de campamento.
const int kAvisoMinimoDelEstablo = 18;
const int kAvisoMaximoDelEstablo = 32;

/// Una pelea con fecha de alguien de tu establo.
class PeleaDelEstablo {
  final String peleador;
  final String rival;

  /// Siglas internas de la promotora (`League.acronym`).
  final String liga;

  final int ano;
  final int mes;
  final int semana;

  /// Por el cinturón: a cinco asaltos.
  final bool titulo;

  /// La bolsa del peleador (el doble si gana). Tu parte sale de aquí.
  final int bolsa;

  const PeleaDelEstablo({
    required this.peleador,
    required this.rival,
    required this.liga,
    required this.ano,
    required this.mes,
    required this.semana,
    this.titulo = false,
    this.bolsa = 0,
  });

  /// El avance absoluto de la fecha, en la misma escala que
  /// `Manager.currentAbsWeek`.
  int get avance => semana + mes * 15 + ano * 180;

  /// Lo que cobras tú si gana o si pierde.
  int parteTuya({required bool gana}) => ((gana ? bolsa * 2 : bolsa) * kParteDelEntrenador).round();

  Map<String, dynamic> toJson() => {
        'p': peleador,
        'r': rival,
        'l': liga,
        'a': ano,
        'm': mes,
        's': semana,
        't': titulo,
        'b': bolsa,
      };

  static PeleaDelEstablo? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final String p = raw['p'] as String? ?? '', r = raw['r'] as String? ?? '', l = raw['l'] as String? ?? '';
    if (p.isEmpty || r.isEmpty || l.isEmpty) return null;
    int i(String k) => (raw[k] as num?)?.toInt() ?? 0;
    return PeleaDelEstablo(
      peleador: p,
      rival: r,
      liga: l,
      ano: i('a'),
      mes: i('m'),
      semana: i('s'),
      titulo: raw['t'] == true,
      bolsa: i('b'),
    );
  }
}

/// La bolsa de un peleador de tu establo en una promotora de [base] (la bolsa
/// base de la liga), según su puesto: el campeón cobra cuatro veces más que
/// un debutante.
int bolsaDelEstablo(int base, int puesto, {bool titulo = false}) {
  final double k = puesto == 0
      ? 4.0
      : puesto >= 1 && puesto <= 5
          ? 2.0
          : puesto >= 1 && puesto <= 15
              ? 1.4
              : 1.0;
  return ((base * k * (titulo ? 1.5 : 1.0)) / 50).round() * 50;
}

/// El puesto en una línea: "campeón", "#4" o "sin ranking".
String puestoEnTexto(int rank) => rank == 0 ? 'campeón' : (rank >= 1 && rank <= 15 ? '#$rank' : 'sin ranking');

// ── EL GIMNASIO, SEMANA A SEMANA ────────────────────────────────────────────
//
// Aviso del jugador: "que en el modo entrenador salgan todos los peleadores
// por igual aunque tengas un principal, y les pongas fácilmente a cada uno qué
// entrenar esa semana en el gimnasio". Cada uno lleva un enfoque; los del
// establo entrenan solos cada avance según ese enfoque y tu especialidad, se
// cansan, se pueden lesionar si se les aprieta demasiado y tienen su ánimo.

/// Lo que trabaja un peleador esta semana.
enum Enfoque { golpeo, lucha, sumisiones, defensa, descanso }

String nombreDelEnfoque(Enfoque e) => switch (e) {
      Enfoque.golpeo => 'Golpeo',
      Enfoque.lucha => 'Lucha',
      Enfoque.sumisiones => 'Sumisiones',
      Enfoque.defensa => 'Defensa',
      Enfoque.descanso => 'Descanso',
    };

/// La categoría de habilidades (`kSubSkillsByCategory`) de cada enfoque; null
/// en el descanso.
String? categoriaDelEnfoque(Enfoque e) => switch (e) {
      Enfoque.golpeo => 'striking',
      Enfoque.lucha => 'grappling',
      Enfoque.sumisiones => 'submissions',
      Enfoque.defensa => 'defense',
      Enfoque.descanso => null,
    };

/// Fatiga a partir de la cual un peleador puede lesionarse entrenando.
const double kFatigaDePeligro = 70;

/// Ánimo con el que llega alguien nuevo al establo, y por debajo del que se va.
const int kAnimoInicial = 65;
const int kAnimoParaIrse = 20;

/// Cómo está en el gimnasio cada peleador del establo.
class EstadoEnElGimnasio {
  Enfoque enfoque;

  /// 0-100. Sube entrenando, baja descansando.
  double fatiga;

  /// Avances que le quedan de baja; 0 si está sano.
  int baja;

  /// 0-100. Sube al ganar y al pelear; baja al perder, al lesionarse y sin pelear.
  int animo;

  /// Las técnicas elegidas a mano (como mucho dos). Vacío: reparto automático
  /// a las más flojas de su enfoque.
  Set<String> detalle;

  EstadoEnElGimnasio(
      {this.enfoque = Enfoque.golpeo, this.fatiga = 15, this.baja = 0, this.animo = kAnimoInicial, Set<String>? detalle})
      : detalle = detalle ?? {};

  bool get lesionado => baja > 0;

  Map<String, dynamic> toJson() =>
      {'e': enfoque.index, 'f': fatiga, 'b': baja, 'a': animo, if (detalle.isNotEmpty) 'd': [...detalle]};

  static EstadoEnElGimnasio fromJson(Object? raw) {
    if (raw is! Map) return EstadoEnElGimnasio();
    final int e = ((raw['e'] as num?)?.toInt() ?? 0).clamp(0, Enfoque.values.length - 1);
    return EstadoEnElGimnasio(
      enfoque: Enfoque.values[e],
      fatiga: ((raw['f'] as num?)?.toDouble() ?? 15).clamp(0, 100),
      baja: (raw['b'] as num?)?.toInt() ?? 0,
      animo: ((raw['a'] as num?)?.toInt() ?? kAnimoInicial).clamp(0, 100),
      detalle: {for (final x in (raw['d'] as List? ?? const [])) '$x'},
    );
  }
}

/// Cómo se le ve, en una palabra, por su fatiga.
String estadoFisico(double fatiga, {bool lesionado = false}) {
  if (lesionado) return 'Lesionado';
  if (fatiga >= kFatigaDePeligro) return 'Sobrecargado';
  if (fatiga >= 45) return 'Cansado';
  if (fatiga >= 20) return 'En forma';
  return 'Fresco';
}

/// El ánimo en una palabra.
String estadoDeAnimo(int animo) {
  if (animo >= 80) return 'Motivado';
  if (animo >= 55) return 'Contento';
  if (animo >= 35) return 'Dudoso';
  return 'Quiere irse';
}

// ── LA TÉCNICA, UNA A UNA ───────────────────────────────────────────────────
//
// Aviso del jugador: "la selección detallada, que lo permita en todos los
// peleadores; y que también haya en general, striking, sumisión..., para ir
// más rápido, y que se reparta óptimamente según las stats más bajas en lo que
// entrenes". Todos entrenan igual que el pupilo principal: técnica a técnica
// (`kSubSkillsByCategory`), dos a la vez, con la misma curva, y las hermanas de
// la disciplina a la mitad de ritmo.

/// Lo que cuesta subir un punto de técnica que vale [v]: la misma curva para
/// todos (la usa también `Manager._subSkillImproveChance`).
double curvaDeMejora(int v) {
  if (v < 58) return 0.85;
  if (v < 62) return 0.65;
  if (v < 66) return 0.48;
  if (v < 70) return 0.34;
  if (v < 73) return 0.23;
  if (v < 76) return 0.21;
  if (v < 79) return 0.19;
  if (v < 82) return 0.14;
  if (v < 85) return 0.065;
  if (v < 88) return 0.040;
  if (v < 91) return 0.016;
  return 0.008;
}

/// Probabilidad (de 0 a 28, en puntos porcentuales) de que alguien del
/// establo suba un punto de una técnica que vale [valor] en una sesión.
/// [multiplicador]: lo que sabes enseñar de eso, el gimnasio y la dificultad.
double probDeMejoraDelEstablo(
  int valor, {
  required double multiplicador,
  required double fatiga,
  required int fightIq,
  bool pasaDelTecho = false,
  bool campamento = false,
}) {
  double p = (100 - valor).clamp(1.0, 32.0) * curvaDeMejora(valor) * multiplicador;
  p *= 0.60 + fightIq / 100.0 * 0.90;
  p *= (1 - fatiga / 200).clamp(0.1, 1.0);
  if (campamento) p *= 1.15;
  if (pasaDelTecho) p *= 0.20;
  return p.clamp(0.0, 28.0);
}

/// Las dos técnicas más flojas de una disciplina: el reparto automático del
/// modo general.
List<String> masFlojasDe(String categoria, Map<String, int> tecnicas, Map<String, List<String>> porCategoria) {
  final List<String> claves = [...porCategoria[categoria] ?? const <String>[]]
    ..sort((a, b) => (tecnicas[a] ?? 60).compareTo(tecnicas[b] ?? 60));
  return claves.take(2).toList();
}
