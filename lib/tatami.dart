// Un combate en el tapiz o en el tatami, con las reglas de su deporte
// (lib/disciplinas.dart): lo que vale cada técnica, cuándo se acaba y cómo se
// deshace un empate. Se juega por tramos: en cada uno, tu esquina te pide que
// ataques, que esperes o que guardes lo que llevas.
//
// Nada es gratis: atacar cansa y deja huecos; esperar castiga al que entra
// mal, pero el árbitro amonesta; guardar la ventaja solo sirve si la hay.
//
// Sin interfaz (test/tatami_test.dart). La pantalla, en lib/tatami_screen.dart.
import 'dart:math';

import 'azar.dart';
import 'disciplinas.dart';

enum PlanDeTapiz {
  atacar('Ir a por él', 'Marcas más. Te cansas y dejas huecos.'),
  esperar('Esperar el fallo', 'Le castigas cuando entra mal. El árbitro mira.'),
  guardar('Guardar la ventaja', 'Cierras el combate. Solo vale si vas por delante.');

  const PlanDeTapiz(this.titulo, this.texto);
  final String titulo, texto;
}

enum FormaDeGanar {
  puntos('Puntos'),
  final_('Antes del final'),
  superioridad('Superioridad'),
  oro('Punto de oro'),
  arbitro('Decisión'),
  faltas('Descalificación');

  const FormaDeGanar(this.nombre);
  final String nombre;

  static FormaDeGanar de(Object? n) => values.where((f) => f.name == n).firstOrNull ?? puntos;
}

class EnElTapiz {
  final int id;
  final String nombre;

  /// Lo que sabe de este deporte (0-100) y el fondo que tiene.
  final double nivel, cardio;
  int puntos = 0, faltas = 0, periodos = 0;

  /// Las puntuaciones de las que dos bastan (los waza-ari).
  int grandes = 0;

  /// Con qué marcó, para contarlo y para las estadísticas.
  int marcados = 0;
  double gas = 100;

  /// Cuándo marcó por primera y por última vez (el segundo del combate).
  int primera = -1, ultima = -1;

  EnElTapiz(this.id, this.nombre, this.nivel, {this.cardio = 75});

  double get hoy => nivel - (100 - gas) * 0.14;
}

class CombateDeTapiz {
  final Disciplina disciplina;
  final EnElTapiz a, b;
  final Random rng;

  int periodo = 1;

  /// Lo que lleva el periodo, en segundos.
  int reloj = 0;
  bool oro = false;

  /// De pie, null; en el suelo, quien está encima.
  EnElTapiz? arriba;

  bool acabado = false;
  EnElTapiz? ganador;
  FormaDeGanar forma = FormaDeGanar.puntos;

  /// La técnica con la que se acabó, si la hubo.
  String tecnica = '';

  /// El marcador de cada periodo cerrado.
  final List<(int, int)> cerrados = [];

  /// Lo que ha pasado, línea a línea.
  final List<String> lineas = [];

  CombateDeTapiz(this.disciplina, this.a, this.b, {Random? rng}) : rng = rng ?? nuevoAzar();

  ReglasDeTapiz get r => disciplina.tapiz!;

  /// Seis tramos por combate, más o menos.
  int get tramosPorPeriodo => max(2, (6 / r.periodos).round());
  int get _tramo => r.segundos ~/ tramosPorPeriodo;
  int get _ahora => (periodo - 1) * r.segundos + reloj;

  EnElTapiz _otro(EnElTapiz x) => identical(x, a) ? b : a;

  /// En el grappling, la primera mitad no puntúa.
  bool get aunNoPuntua => disciplina.deporte == Deporte.sinGi && !oro && reloj < r.segundos / 2;

  /// Quién va por delante ahora mismo; null, nadie.
  EnElTapiz? get delante {
    if (r.porPeriodos && a.periodos != b.periodos) return a.periodos > b.periodos ? a : b;
    if (a.puntos != b.puntos) return a.puntos > b.puntos ? a : b;
    return null;
  }

  void _cierra(EnElTapiz g, FormaDeGanar f, [String con = '']) {
    acabado = true;
    ganador = g;
    forma = f;
    tecnica = con;
  }

  String get marcador => '${a.puntos}-${b.puntos}';

  /// Lo que haría la esquina de quien no lleva nadie.
  PlanDeTapiz planDe(EnElTapiz x) {
    final EnElTapiz? d = delante;
    if (identical(d, x) && _queda < 0.4) return PlanDeTapiz.guardar;
    if (d != null && !identical(d, x)) return PlanDeTapiz.atacar;
    return x.gas < 45 || rng.nextInt(100) < 30 ? PlanDeTapiz.esperar : PlanDeTapiz.atacar;
  }

  /// Lo que queda de combate, de 0 a 1.
  double get _queda => 1 - _ahora / (r.periodos * r.segundos);

  /// Un tramo del combate, con el plan de cada uno.
  void tramo(PlanDeTapiz planA, PlanDeTapiz planB) {
    if (acabado) return;
    final int veces = 2 + rng.nextInt(2);
    for (int i = 0; i < veces && !acabado; i++) {
      reloj = min(r.segundos, reloj + _tramo ~/ veces);
      _intercambio(planA, planB);
    }
    if (acabado) return;
    _cansa(a, planA);
    _cansa(b, planB);
    _amonesta(a, planA);
    if (!acabado) _amonesta(b, planB);
    if (acabado) return;
    final int hechos = (reloj / _tramo).round();
    if (oro) {
      // El punto de oro no dura para siempre: el árbitro acaba decidiendo.
      if (hechos >= tramosPorPeriodo) _decideElArbitro();
    } else if (hechos >= tramosPorPeriodo) {
      _acabaElPeriodo();
    }
  }

  void _cansa(EnElTapiz x, PlanDeTapiz p) {
    final double fondo = 1.6 - x.cardio / 100;
    x.gas = (x.gas - switch (p) { PlanDeTapiz.atacar => 9.5, PlanDeTapiz.esperar => 4.5, PlanDeTapiz.guardar => 6 } * fondo).clamp(15, 100);
  }

  void _amonesta(EnElTapiz x, PlanDeTapiz p) {
    if (r.faltas == 0) return;
    final int prob = switch (p) { PlanDeTapiz.atacar => 3, PlanDeTapiz.esperar => 16, PlanDeTapiz.guardar => 20 };
    if (rng.nextInt(100) >= prob) return;
    x.faltas++;
    if (x.faltas >= r.faltas) {
      lineas.add('Otra amonestación para ${x.nombre}. Era la última: descalificado.');
      _cierra(_otro(x), FormaDeGanar.faltas);
    } else {
      lineas.add('Amonestación para ${x.nombre} por no buscar el combate.');
    }
  }

  void _intercambio(PlanDeTapiz planA, PlanDeTapiz planB) {
    double empuje(PlanDeTapiz p) => switch (p) { PlanDeTapiz.atacar => 4.5, PlanDeTapiz.esperar => -4, PlanDeTapiz.guardar => -7 };
    final double dif = (a.hoy + empuje(planA)) - (b.hoy + empuje(planB));
    final EnElTapiz va = rng.nextDouble() < 1 / (1 + exp(-dif / 16)) ? a : b;
    final EnElTapiz otro = _otro(va);
    final PlanDeTapiz plan = identical(va, a) ? planA : planB, suyo = identical(va, a) ? planB : planA;
    // Entrar es una cosa y marcar, otra.
    double p = (disciplina.deporte == Deporte.judo ? 0.24 : r.porPeriodos || disciplina.deporte == Deporte.karate ? 0.46 : 0.36) + (va.hoy - otro.hoy) / 130;
    if (plan == PlanDeTapiz.guardar) p -= 0.14;
    // Guardar cierra la puerta solo a quien va por delante.
    if (suyo == PlanDeTapiz.guardar) p += identical(delante, otro) ? -0.16 : 0.08;
    if (rng.nextDouble() < p.clamp(0.08, 0.80)) {
      _marca(va);
      return;
    }
    // Quien esperaba, castiga.
    final double contra = suyo == PlanDeTapiz.esperar ? 0.30 : 0.10;
    if (rng.nextDouble() < contra + (otro.hoy - va.hoy) / 160) {
      lineas.add('${va.nombre} entra mal y ${otro.nombre} lo estaba esperando.');
      _marca(otro);
      return;
    }
    if (arriba != null && rng.nextInt(100) < 45) {
      arriba = null;
      lineas.add('El árbitro los pone de pie.');
    } else if (rng.nextInt(100) < 45) {
      lineas.add(switch (rng.nextInt(4)) {
        0 => '${va.nombre} prueba. ${otro.nombre} no se mueve del sitio.',
        1 => 'Pelea de manos. Nadie regala nada.',
        2 => '${otro.nombre} lee la entrada de ${va.nombre} antes de que llegue.',
        _ => '${va.nombre} busca el hueco y no lo encuentra.',
      });
    }
  }

  Accion? _elige(EnElTapiz x) {
    final bool suelo = arriba != null;
    final double mejor = (x.hoy - _otro(x).hoy) / 20;
    final l = <(Accion, double)>[
      for (final c in r.acciones)
        if (c.enElSuelo == null || c.enElSuelo == suelo)
          // Acabarlo es cosa de quien es claramente mejor o de quien pilla al
          // otro sin aire.
          (c, c.veces * (c.acaba ? (0.30 + mejor * 0.7 + (100 - _otro(x).gas) / 200).clamp(0.10, 2.0) : 1)),
    ];
    if (l.isEmpty) return null;
    double t = rng.nextDouble() * l.fold(0.0, (s, e) => s + e.$2);
    for (final e in l) {
      t -= e.$2;
      if (t <= 0) return e.$1;
    }
    return l.last.$1;
  }

  void _marca(EnElTapiz x) {
    final Accion? c = _elige(x);
    if (c == null) return;
    if (c.acaba) {
      if (r.porPeriodos) {
        x.puntos += c.puntos;
        _apunta(x);
        lineas.add('${x.nombre}: ${c.que}. El otro no sigue.');
      } else {
        lineas.add('${x.nombre}: ${c.que}. Se acabó.');
      }
      x.marcados++;
      _cierra(x, FormaDeGanar.final_, c.que);
      return;
    }
    if (c.alSuelo) arriba = x;
    if (aunNoPuntua) {
      lineas.add('${x.nombre}: ${c.que}. Todavía no puntúa.');
      return;
    }
    x.puntos += c.puntos;
    x.marcados++;
    _apunta(x);
    lineas.add('${x.nombre}: ${c.que}. Marcador, $marcador.');
    if (r.dosDe > 0 && c.puntos >= r.dosDe && ++x.grandes >= 2) {
      lineas.add('Son dos. ${x.nombre} gana antes del final.');
      _cierra(x, FormaDeGanar.final_, c.que);
      return;
    }
    if (oro) {
      _cierra(x, FormaDeGanar.oro, c.que);
      return;
    }
    if (r.superioridad > 0 && x.puntos - _otro(x).puntos >= r.superioridad) {
      if (r.porPeriodos) {
        lineas.add('Demasiada ventaja: el asalto se cierra aquí.');
        reloj = r.segundos;
      } else {
        lineas.add('Demasiada ventaja: el árbitro lo para.');
        _cierra(x, FormaDeGanar.superioridad, c.que);
      }
    }
  }

  void _apunta(EnElTapiz x) {
    if (x.primera < 0) x.primera = _ahora;
    x.ultima = _ahora;
  }

  void _acabaElPeriodo() {
    arriba = null;
    if (r.porPeriodos) {
      final EnElTapiz g = a.puntos != b.puntos ? (a.puntos > b.puntos ? a : b) : _elMejor();
      cerrados.add((a.puntos, b.puntos));
      g.periodos++;
      lineas.add('Asalto $periodo para ${g.nombre}: $marcador.');
      if (g.periodos > r.periodos ~/ 2) {
        _cierra(g, FormaDeGanar.puntos);
        return;
      }
      a.puntos = 0;
      b.puntos = 0;
    }
    if (periodo < r.periodos) {
      periodo++;
      reloj = 0;
      for (final x in [a, b]) {
        x.gas = min(100, x.gas + 8);
      }
      return;
    }
    if (!r.porPeriodos) cerrados.add((a.puntos, b.puntos));
    final EnElTapiz? d = delante;
    if (d != null) {
      _cierra(d, FormaDeGanar.puntos);
      return;
    }
    switch (r.desempate) {
      case Desempate.oro:
        oro = true;
        reloj = 0;
        lineas.add('Empate al final del tiempo. Punto de oro: quien marque, gana.');
      case Desempate.ultimoEnMarcar when a.ultima != b.ultima:
        final g = a.ultima > b.ultima ? a : b;
        lineas.add('Empate a puntos. Gana ${g.nombre}, que marcó el último.');
        _cierra(g, FormaDeGanar.puntos);
      case Desempate.primeroEnMarcar when a.primera != b.primera:
        final g = a.primera >= 0 && (b.primera < 0 || a.primera < b.primera) ? a : b;
        lineas.add('Empate a puntos. Gana ${g.nombre}, que marcó el primero.');
        _cierra(g, FormaDeGanar.puntos);
      default:
        _decideElArbitro();
    }
  }

  /// A quien el árbitro ha visto mejor.
  EnElTapiz _elMejor() {
    if (a.marcados != b.marcados && rng.nextInt(100) < 70) return a.marcados > b.marcados ? a : b;
    return rng.nextDouble() < 1 / (1 + exp(-(a.hoy - b.hoy) / 9)) ? a : b;
  }

  void _decideElArbitro() {
    final EnElTapiz g = _elMejor();
    lineas.add('Nadie ha podido con el otro. El árbitro levanta la mano de ${g.nombre}.');
    _cierra(g, FormaDeGanar.arbitro);
  }

  /// Entero, sin que nadie mande.
  void resolver() {
    for (int i = 0; i < 60 && !acabado; i++) {
      tramo(planDe(a), planDe(b));
    }
    if (!acabado) _decideElArbitro();
  }

  /// "Un uchi-mata", "7-2", "Decisión".
  String get resumen => switch (forma) {
        FormaDeGanar.final_ => tecnica,
        FormaDeGanar.puntos => cerrados.length > 1 ? [for (final c in cerrados) '${c.$1}-${c.$2}'].join(', ') : marcador,
        FormaDeGanar.superioridad => marcador,
        _ => forma.nombre,
      };
}
