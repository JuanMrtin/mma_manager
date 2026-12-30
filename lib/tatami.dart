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
import 'esquina.dart';
import 'voz_de_deporte.dart';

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
  oro('Técnica de oro'),
  arbitro('Decisión'),
  prorroga('Prórroga'),
  faltas('Descalificación'),
  abandono('Abandono');

  const FormaDeGanar(this.nombre);
  final String nombre;

  static FormaDeGanar de(Object? n) => values.where((f) => f.name == n).firstOrNull ?? puntos;
}

/// De qué va una línea del relato: la pantalla le pone icono y color.
enum TipoDeLance { ambiente, tanteo, marca, falta, reloj, final_ }

typedef CuentasDelLance = ({int puntosA, int puntosB, int totalA, int totalB, int marcadosA, int marcadosB, int faltasA, int faltasB});

/// Una línea del relato.
class Lance {
  final String texto;
  final TipoDeLance tipo;

  /// A favor de quién: 1, tuyo; -1, del otro; 0, de nadie.
  final int lado;

  /// Cuándo: el periodo y el segundo.
  final int periodo, segundo;

  /// Lo que va aparte de la frase: el marcador, o que todavía no puntúa.
  final String nota;

  /// Con el tiempo cumplido y empate: el reloj ya no descuenta.
  final bool oro;

  /// La técnica del reglamento de la que habla, si habla de una (para dibujarla).
  final String tecnica;

  /// Los contadores al contar la línea, para enseñarlos a la vez que ella.
  final CuentasDelLance? cuentas;

  /// Cómo están al acabar la línea: 0, de pie; 1, en el suelo y tú encima; -1,
  /// en el suelo y el otro encima. Null, no se sabe.
  final int? suelo;

  /// De quién habla la frase primero: 1, tú; -1, el otro; 0, de nadie en
  /// particular. Para que el dibujo lo haga quien se lee que lo hace.
  final int quien;

  const Lance(this.texto, this.tipo, this.lado, this.periodo, this.segundo, this.nota, {this.oro = false, this.tecnica = '', this.suelo, this.cuentas, this.quien = 0});
}

class EnElTapiz {
  final int id;
  final String nombre;

  /// Lo que sabe de este deporte (0-100) y el fondo que tiene.
  final double nivel, cardio;
  int puntos = 0, faltas = 0, periodos = 0;

  /// Los puntos de todo el combate (el marcador se pone a cero en cada asalto).
  int total = 0;

  /// Las amonestaciones de este asalto.
  int faltasAhora = 0;

  /// Las puntuaciones de las que dos bastan (los waza-ari).
  int grandes = 0;

  /// Con qué marcó, para contarlo y para las estadísticas.
  int marcados = 0;

  /// Lo último que le ha entrado.
  String tecnica = '';
  double gas = 100;

  /// Lo que le da este asalto lo que le han dicho en la esquina.
  double empuje = 0;

  /// Cuándo marcó por primera y por última vez (el segundo del combate).
  int primera = -1, ultima = -1;

  EnElTapiz(this.id, this.nombre, this.nivel, {this.cardio = 75});

  double get hoy => nivel - (100 - gas) * 0.14 + empuje;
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

  /// Con cinco jueces: lo que lleva sumado cada uno en la tarjeta de cada juez.
  final List<(int, int)> tarjetas = List.filled(5, (0, 0));

  /// Cuántos jueces ven ganar a cada uno.
  (int, int) get votos => (a.periodos, b.periodos);

  /// Lo que ha pasado, línea a línea.
  final List<Lance> relato = [];
  List<String> get lineas => [for (final l in relato) l.texto];

  /// Quien lo cuenta, con las palabras de su deporte (lib/voz_de_deporte.dart).
  late final VozDeDeporte voz = VozDeDeporte(disciplina.deporte, Random(rng.nextInt(1 << 30)));

  /// Los que ya se han contado sin aire.
  final Set<int> _sinAire = {};

  int _lado(EnElTapiz? x) => x == null ? 0 : (identical(x, a) ? 1 : -1);

  void _cuenta(String? texto, TipoDeLance tipo, {EnElTapiz? de, String nota = '', String tecnica = ''}) {
    if (texto != null && texto.isNotEmpty) {
      relato.add(Lance(texto, tipo, _lado(de), periodo, reloj, nota,
          quien: _dicho?.$1 == texto ? _lado(_dicho?.$2) : 0, oro: oro, tecnica: tecnica, suelo: arriba == null ? 0 : (identical(arriba, a) ? 1 : -1), cuentas: (
            puntosA: a.puntos,
            puntosB: b.puntos,
            totalA: a.total,
            totalB: b.total,
            marcadosA: a.marcados,
            marcadosB: b.marcados,
            faltasA: a.faltas,
            faltasB: b.faltas,
          )));
    }
  }

  /// Lo que dice su deporte para [clave], con [x] de protagonista.
  /// Con jueces, sin cantar puntos.
  String? _dice(String clave, EnElTapiz x) {
    final args = [x.nombre, _otro(x).nombre];
    final String? frase = (r.jueces ? voz.di('ver.$clave', args) : null) ?? voz.di(clave, args);
    _dicho = (frase, x);
    return frase;
  }

  /// La última frase sacada del banco y con quién de protagonista.
  (String?, EnElTapiz)? _dicho;

  /// Lo que se le dice en el descanso, con los mismos cuatro mensajes que en
  /// la jaula (lib/esquina.dart). Vale hasta que acaba el asalto.
  void aconsejar(EnElTapiz x, ConsejoDeEsquina c) {
    final (double aire, double empuje) = switch (c) {
      ConsejoDeEsquina.respira => (10, -1),
      ConsejoDeEsquina.presion => (-5, 4),
      ConsejoDeEsquina.cuidado => (4, 1),
      ConsejoDeEsquina.ajuste => (0, 2.5),
    };
    x.gas = (x.gas + aire).clamp(15, 100);
    x.empuje = empuje;
  }

  /// Dejarlo a medias: el combate es del otro.
  void abandonar() {
    if (acabado) return;
    _cuenta('${a.nombre} no sigue. Se acabó.', TipoDeLance.final_, de: b);
    _cierra(b, FormaDeGanar.abandono);
  }

  /// El saludo. Se cuenta una vez.
  void empezar() {
    if (relato.isEmpty) _cuenta(_dice('inicio', a), TipoDeLance.reloj);
  }

  /// Si en este deporte se pelea también en el suelo.
  bool get haySuelo => r.haySuelo;

  /// Cómo se llama marcar cuando ya se ha acabado el tiempo.
  String get nombreDelOro => disciplina.deporte == Deporte.universitaria ? 'Muerte súbita' : 'Técnica de oro';

  /// Las de quien lo organiza, si tiene las suyas.
  final ReglasDeTapiz? reglas;

  CombateDeTapiz(this.disciplina, this.a, this.b, {Random? rng, this.reglas}) : rng = rng ?? nuevoAzar();

  late final ReglasDeTapiz r = reglas ?? disciplina.tapiz!;

  /// Seis tramos por combate, más o menos.
  int get tramosPorPeriodo => max(2, (6 / r.periodos).round());
  int get _tramo => r.segundos ~/ tramosPorPeriodo;
  int get _ahora => (periodo - 1) * r.segundos + reloj;

  EnElTapiz _otro(EnElTapiz x) => identical(x, a) ? b : a;

  /// En el grappling, la primera mitad no puntúa.
  bool get aunNoPuntua => disciplina.deporte == Deporte.sinGi && !r.jueces && !oro && reloj < r.segundos / 2;

  /// Donde solo vale acabarlo.
  bool get sinPuntos => r.jueces || r.acciones.every((c) => c.puntos == 0);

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
    empezar();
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
    _ambiente();
    final int hechos = (reloj / _tramo).round();
    if (oro) {
      if (hechos >= tramosPorPeriodo) {
        // En judo no hay límite: se sigue hasta que uno marque o sobre.
        if (disciplina.deporte == Deporte.judo) {
          reloj = 0;
          _cuenta(_dice('siguen', a), TipoDeLance.reloj);
        } else {
          _decideElArbitro();
        }
      }
    } else if (hechos >= tramosPorPeriodo) {
      _acabaElPeriodo();
    }
  }

  void _cansa(EnElTapiz x, PlanDeTapiz p) {
    final double fondo = 1.6 - x.cardio / 100;
    x.gas = (x.gas - switch (p) { PlanDeTapiz.atacar => 9.5, PlanDeTapiz.esperar => 4.5, PlanDeTapiz.guardar => 6 } * fondo).clamp(15, 100);
  }

  /// La silla, la grada, el que ya no puede: una cosa por tramo como mucho.
  void _ambiente() {
    for (final x in [a, b]) {
      if (x.gas < 45 && _sinAire.add(x.id)) {
        _cuenta(_dice('cansado', x), TipoDeLance.ambiente, de: _otro(x));
        return;
      }
    }
    final int d = rng.nextInt(100);
    if (d < 14) {
      _cuenta(_dice('esquina', rng.nextInt(3) > 0 ? a : b), TipoDeLance.ambiente);
    } else if (d < 24) {
      _cuenta(_dice('grada', a), TipoDeLance.ambiente);
    }
  }

  void _amonesta(EnElTapiz x, PlanDeTapiz p) {
    if (r.faltas == 0 && r.porFalta.isEmpty) return;
    final int prob = switch (p) { PlanDeTapiz.atacar => 3, PlanDeTapiz.esperar => 16, PlanDeTapiz.guardar => 20 } * (disciplina.deporte == Deporte.judo ? 3 : 2) ~/ 2;
    if (rng.nextInt(100) >= prob) return;
    x.faltas++;
    x.faltasAhora++;
    if (r.faltas > 0 && x.faltas >= r.faltas) {
      _cuenta(_dice('faltafin', x), TipoDeLance.falta, de: _otro(x));
      _cierra(_otro(x), FormaDeGanar.faltas);
      return;
    }
    final EnElTapiz otro = _otro(x);
    final int da = r.porFalta.isEmpty || aunNoPuntua ? 0 : r.porFalta[min(x.faltas, r.porFalta.length) - 1];
    if (da == 0) {
      _cuenta(_dice('falta', x), TipoDeLance.falta, de: otro);
      return;
    }
    otro.puntos += da;
      otro.total += da;
    _cuenta(_dice('falta', x), TipoDeLance.falta, de: otro, nota: marcador);
    if (oro) {
      _cierra(otro, FormaDeGanar.oro);
    } else if (r.faltasPorAsalto > 0 && x.faltasAhora >= r.faltasPorAsalto) {
      _cuenta(_dice('faltasasalto', otro), TipoDeLance.falta, de: otro);
      final int antes = otro.puntos;
      otro.puntos = max(otro.puntos, x.puntos + 1);
      otro.total += otro.puntos - antes;
      reloj = r.segundos;
    } else {
      _miraLaVentaja(otro);
    }
  }

  /// Si lleva tanta que ya no tiene sentido seguir.
  void _miraLaVentaja(EnElTapiz x) {
    if (r.superioridad == 0 || x.puntos - _otro(x).puntos < r.superioridad) return;
    if (r.porPeriodos && !r.acabaElCombate) {
      _cuenta(_dice('superior', x), TipoDeLance.reloj, de: x, nota: marcador);
      reloj = r.segundos;
    } else {
      _cuenta(_dice('superior', x), TipoDeLance.final_, de: x, nota: marcador);
      _cierra(x, FormaDeGanar.superioridad, x.tecnica);
    }
  }

  void _intercambio(PlanDeTapiz planA, PlanDeTapiz planB) {
    double empuje(PlanDeTapiz p) => switch (p) { PlanDeTapiz.atacar => 4.5, PlanDeTapiz.esperar => -4, PlanDeTapiz.guardar => -7 };
    final double dif = (a.hoy + empuje(planA)) - (b.hoy + empuje(planB));
    final EnElTapiz va = rng.nextDouble() < 1 / (1 + exp(-dif / 16)) ? a : b;
    final EnElTapiz otro = _otro(va);
    final PlanDeTapiz plan = identical(va, a) ? planA : planB, suyo = identical(va, a) ? planB : planA;
    // Entrar es una cosa y marcar, otra.
    // En judo se marca poco: uno de cada diez se va a la técnica de oro.
    final bool judo = disciplina.deporte == Deporte.judo;
    double p = (judo ? 0.09 : r.porPeriodos || disciplina.deporte == Deporte.karate ? 0.46 : 0.36) + (va.hoy - otro.hoy) / 130;
    if (plan == PlanDeTapiz.guardar) p -= 0.14;
    // Guardar cierra la puerta solo a quien va por delante.
    if (suyo == PlanDeTapiz.guardar) p += identical(delante, otro) ? -0.16 : 0.08;
    if (rng.nextDouble() < p.clamp(judo ? 0.03 : 0.08, 0.80)) {
      _marca(va);
      return;
    }
    // Quien esperaba, castiga.
    final double contra = (suyo == PlanDeTapiz.esperar ? 0.30 : 0.10) * (judo ? 0.4 : 1);
    if (rng.nextDouble() < contra + (otro.hoy - va.hoy) / (judo ? 300 : 160)) {
      _cuenta(_dice('contra', va), TipoDeLance.tanteo, de: otro);
      _marca(otro);
      return;
    }
    if (arriba != null && rng.nextInt(100) < 45) {
      arriba = null;
      _cuenta(_dice('enpie', va), TipoDeLance.tanteo);
    } else {
      // Aunque no haya puntos, se cuenta lo que hacen: la pelea se sigue entera.
      // El dado se tira siempre: con la misma semilla, el mismo combate.
      final bool aVeces = rng.nextInt(100) < 45;
      if (aVeces || !kRingDeTorneo.containsKey(disciplina.deporte)) {
        _cuenta(arriba == null ? _dice('tanteo', va) : _dice('suelo', arriba!), TipoDeLance.tanteo);
      }
    }
  }

  /// Lo que solo puede hacer quien está encima, y quien está debajo.
  static const Set<String> _soloArriba = {
    'un pase de guardia', 'la montada', 'la rodilla en el vientre', 'un volteo', 'una cadena de volteos',
    'un volteo desde el suelo', 'la espalda pegada al tapiz', 'una inmovilización de veinte segundos',
    'una inmovilización de diez segundos', 'una inmovilización de cinco segundos', 'una inmovilización corta',
    'una inmovilización', 'golpes desde arriba', 'palmas desde arriba', 'palmas que obligan a parar',
    'un control casi con la espalda en el tapiz', 'un minuto de más encima',
  };
  static const Set<String> _soloDebajo = {'un raspado', 'una escapada', 'una inversión'};
  /// Sacarlo del círculo es cosa de dos que están de pie.
  static const Set<String> _soloDePie = {'un paso atrás que lo saca del círculo', 'un empujón que lo saca del círculo'};

  bool _cabe(String que, EnElTapiz x) {
    if (arriba == null) return true;
    if (_soloDePie.contains(que)) return false;
    return identical(arriba, x) ? !_soloDebajo.contains(que) : !_soloArriba.contains(que);
  }

  Accion? _elige(EnElTapiz x) {
    final bool suelo = arriba != null;
    final double mejor = (x.hoy - _otro(x).hoy) / 20;
    final l = <(Accion, double)>[
      for (final c in r.acciones)
        if ((c.enElSuelo == null || c.enElSuelo == suelo) && _cabe(c.que, x))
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
    if (c == null) {
      if (arriba != null) _cuenta(_dice('suelo', arriba!), TipoDeLance.tanteo);
      return;
    }
    if (c.acaba) {
      if (r.porPeriodos) {
        x.puntos += c.puntos;
      x.total += c.puntos;
        _apunta(x);
      }
      _cuenta(_dice(c.que, x), TipoDeLance.final_, de: x, tecnica: c.que);
      x.marcados++;
      _cierra(x, FormaDeGanar.final_, c.que);
      return;
    }
    // Quien pasa, raspa o invierte acaba encima; quien se escapa, de pie los dos.
    if (c.que == 'una escapada') {
      arriba = null;
    } else if (c.alSuelo || c.enElSuelo == true) {
      arriba = x;
    }
    if (aunNoPuntua) {
      _cuenta(_dice(c.que, x), TipoDeLance.tanteo, de: x, nota: 'Todavía no puntúa', tecnica: c.que);
      return;
    }
    x.puntos += c.puntos;
      x.total += c.puntos;
    x.marcados++;
    x.tecnica = c.que;
    _apunta(x);
    _cuenta(_dice(c.que, x), TipoDeLance.marca, de: x, nota: sinPuntos || r.cincoJueces ? '' : marcador, tecnica: c.que);
    if (r.dosDe > 0 && c.puntos >= r.dosDe && ++x.grandes >= 2) {
      _cuenta(_dice('doses', x), TipoDeLance.final_, de: x);
      _cierra(x, FormaDeGanar.final_, c.que);
      return;
    }
    if (oro) {
      _cierra(x, FormaDeGanar.oro, c.que);
      return;
    }
    _miraLaVentaja(x);
  }

  void _apunta(EnElTapiz x) {
    if (x.primera < 0) x.primera = _ahora;
    x.ultima = _ahora;
  }

  void _acabaElPeriodo() {
    arriba = null;
    if (r.cincoJueces) {
      _puntuanLosJueces();
      return;
    }
    if (r.porPeriodos) {
      final EnElTapiz g = a.puntos != b.puntos ? (a.puntos > b.puntos ? a : b) : _elMejor();
      cerrados.add((a.puntos, b.puntos));
      g.periodos++;
      _cuenta(r.jueces ? 'Fin del asalto. Los jueces apuntan sin mirar a nadie.' : _dice('asalto', g), TipoDeLance.reloj, de: r.jueces ? null : g, nota: r.jueces ? '' : marcador);
      if (r.jueces ? periodo == r.periodos : g.periodos > r.periodos ~/ 2) {
        final EnElTapiz g = a.periodos > b.periodos ? a : b;
        if (r.jueces) {
          _cuenta('Leen las tarjetas: gana ${g.nombre}.', TipoDeLance.final_, de: g);
          _cierra(g, FormaDeGanar.arbitro);
          return;
        }
        _cierra(g, FormaDeGanar.puntos);
        return;
      }
      a.puntos = 0;
      b.puntos = 0;
      a.faltasAhora = 0;
      b.faltasAhora = 0;
    }
    a.empuje = 0;
    b.empuje = 0;
    if (periodo < r.periodos) {
      if (!r.porPeriodos) _cuenta(_dice('descanso', a), TipoDeLance.reloj, nota: marcador);
      periodo++;
      reloj = 0;
      for (final x in [a, b]) {
        x.gas = min(100, x.gas + 8);
      }
      return;
    }
    if (!r.porPeriodos) cerrados.add((a.puntos, b.puntos));
    final EnElTapiz? d = delante;
    if (d != null && r.jueces) {
      _cuenta('Leen las tarjetas: gana ${d.nombre}.', TipoDeLance.final_, de: d);
      _cierra(d, FormaDeGanar.arbitro);
      return;
    }
    if (d != null) {
      _cierra(d, FormaDeGanar.puntos);
      return;
    }
    switch (r.desempate) {
      case Desempate.oro:
        _cuenta(_dice('empate', a), TipoDeLance.reloj, nota: marcador);
        oro = true;
        reloj = 0;
      case Desempate.ultimoEnMarcar when a.ultima != b.ultima:
        final g = a.ultima > b.ultima ? a : b;
        _cuenta('Empate a puntos. Gana ${g.nombre}, que marcó el último.', TipoDeLance.final_, de: g);
        _cierra(g, FormaDeGanar.puntos);
      case Desempate.primeroEnMarcar when a.primera != b.primera:
        final g = a.primera >= 0 && (b.primera < 0 || a.primera < b.primera) ? a : b;
        _cuenta('Empate a puntos. Gana ${g.nombre}, que marcó el primero.', TipoDeLance.final_, de: g);
        _cierra(g, FormaDeGanar.puntos);
      case Desempate.prorroga:
        _prorroga();
      default:
        _decideElArbitro();
    }
  }

  /// Cada juez da el asalto a uno (10) y 9 al otro, u 8 si le pasó por encima.
  /// No ven lo mismo: con un asalto igualado se reparten.
  void _puntuanLosJueces() {
    final int dif = a.puntos - b.puntos;
    cerrados.add((a.puntos, b.puntos));
    for (int j = 0; j < tarjetas.length; j++) {
      final double visto = dif + (a.hoy - b.hoy) / 25 + rng.nextDouble() * 3.2 - 1.6;
      final bool paraA = visto >= 0;
      final int menos = dif.abs() >= 4 ? 8 : 9;
      final int na = (paraA ? 10 : menos) - a.faltasAhora, nb = (paraA ? menos : 10) - b.faltasAhora;
      tarjetas[j] = (tarjetas[j].$1 + na, tarjetas[j].$2 + nb);
    }
    a.periodos = 0;
    b.periodos = 0;
    for (final t in tarjetas) {
      // Un empate en la tarjeta lo rompe el juez por lo que ha visto en total.
      final bool deA = t.$1 != t.$2 ? t.$1 > t.$2 : (periodo < r.periodos || a.marcados >= b.marcados);
      if (periodo < r.periodos && t.$1 == t.$2) continue;
      deA ? a.periodos++ : b.periodos++;
    }
    final String lista = [for (final t in tarjetas) '${t.$1}-${t.$2}'].join('  ·  ');
    if (periodo < r.periodos) {
      _cuenta('Fin del asalto $periodo. Las cinco tarjetas:', TipoDeLance.reloj, nota: lista);
      periodo++;
      reloj = 0;
      for (final x in [a, b]) {
        x.gas = min(100, x.gas + 8);
        x.puntos = 0;
        x.faltasAhora = 0;
        x.empuje = 0;
      }
      return;
    }
    final EnElTapiz g = a.periodos > b.periodos ? a : b;
    _cuenta('Las tarjetas finales:', TipoDeLance.reloj, nota: lista);
    _cuenta('Gana ${g.nombre}: ${g.periodos} jueces de 5.', TipoDeLance.final_, de: g);
    _cierra(g, FormaDeGanar.arbitro);
  }

  /// Tres rondas por turnos: uno empieza con la espalda del otro y el otro tiene
  /// que soltarse. Si nadie se rinde, gana quien menos tardó en total.
  void _prorroga() {
    _cuenta('Diez minutos y nadie lo ha acabado. Prórroga: por turnos, uno empieza con la espalda del otro cogida.', TipoDeLance.reloj);
    bool rinde(EnElTapiz x, EnElTapiz y) => rng.nextDouble() < (0.12 + (x.hoy - y.hoy) / 130).clamp(0.03, 0.40);
    int tarda(EnElTapiz x, EnElTapiz y) => (45 - (x.hoy - y.hoy) * 1.3 + rng.nextInt(50) - 25).round().clamp(4, 119);
    int deA = 0, deB = 0;
    for (int i = 1; i <= 3; i++) {
      final bool ra = rinde(a, b), rb = rinde(b, a);
      if (ra != rb) {
        final EnElTapiz g = ra ? a : b;
        _cuenta('Ronda $i: ${g.nombre} cierra el brazo en el cuello y ${_otro(g).nombre} se rinde.', TipoDeLance.final_, de: g);
        g.marcados++;
        _cierra(g, FormaDeGanar.final_, 'una estrangulación por la espalda');
        return;
      }
      final int ta = tarda(a, b), tb = tarda(b, a);
      deA += ta;
      deB += tb;
      _cuenta('Ronda $i: ${a.nombre} se suelta en $ta segundos y ${b.nombre} en $tb.', TipoDeLance.tanteo, de: ta == tb ? null : (ta < tb ? a : b));
    }
    if (deA == deB) {
      _decideElArbitro();
      return;
    }
    final EnElTapiz g = deA < deB ? a : b;
    _cuenta('${g.nombre} ha tardado menos en soltarse. Gana la prórroga.', TipoDeLance.final_, de: g);
    _cierra(g, FormaDeGanar.prorroga);
  }

  /// A quien el árbitro ha visto mejor.
  EnElTapiz _elMejor() {
    if (a.marcados != b.marcados && rng.nextInt(100) < 70) return a.marcados > b.marcados ? a : b;
    return rng.nextDouble() < 1 / (1 + exp(-(a.hoy - b.hoy) / 9)) ? a : b;
  }

  void _decideElArbitro() {
    final EnElTapiz g = _elMejor();
    _cuenta(_dice('decide', g) ?? 'Nadie ha podido con el otro. El árbitro levanta la mano de ${g.nombre}.', TipoDeLance.final_, de: g);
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
        FormaDeGanar.arbitro when r.cincoJueces => 'Decisión ${max(a.periodos, b.periodos)}-${min(a.periodos, b.periodos)}',
        FormaDeGanar.final_ => tecnica,
        FormaDeGanar.puntos => cerrados.length > 1 ? [for (final c in cerrados) '${c.$1}-${c.$2}'].join(', ') : marcador,
        FormaDeGanar.superioridad => marcador,
        FormaDeGanar.oro => nombreDelOro,
        _ => forma.nombre,
      };
}
