import 'dart:math';
import 'azar.dart';
import 'cicatrices.dart';
import 'fighter.dart';
import 'plan_de_pelea.dart';
import 'huevos.dart';
import 'judges.dart';
import 'reglas.dart';
import 'esquina.dart';
import 'escenario.dart';
import 'estadisticas.dart';
import 'firma.dart';
import 'lesion_pelea.dart';
import 'mente.dart';
import 'narrativa.dart';
import 'traduccion/traducir.dart';
import 'premios.dart';
import 'shop.dart';
import 'disciplinas.dart';
import 'voz_de_deporte.dart';

enum Tactic { balanced, seekKnockout, takedownHeavy, keepDistance }
enum FightState { standing, clinch, groundGuard, groundSideControl, groundMount, groundBack }

// ============================================================
// INFORME DE RECONOCIMIENTO DEL RIVAL (Scout Report)
// ============================================================
class ScoutReport {
  Fighter fighter;

  ScoutReport(this.fighter);

  /// Genera un informe narrativo completo de las stats del rival
  String generateReport() {
    Fighter f = fighter;

    String strikingGrade  = _grade(f.striking);
    String grapplingGrade = _grade(f.grappling);
    String subGrade       = _grade(f.submissions);
    String tdDefGrade     = _grade(f.takedownDefense);
    String powerGrade     = _grade(f.power);
    String cardioGrade    = _grade(f.cardio);
    String chinGrade      = _grade(f.chin);
    String fightIqGrade   = _grade(f.fightIq);

    // Puntos fuertes y débiles
    List<String> strengths = [];
    List<String> weaknesses = [];

    if (f.striking >= 80) {
      strengths.add("Striking de élite");
    } else if (f.striking <= 55)  weaknesses.add("Striking deficiente");

    if (f.grappling >= 80) {
      strengths.add("Control y lucha dominante");
    } else if (f.grappling <= 55) weaknesses.add("Lucha débil");

    if (f.submissions >= 80) {
      strengths.add("Especialista en sumisiones");
    } else if (f.submissions <= 50) weaknesses.add("Sin amenaza real en sumisiones");

    if (f.takedownDefense >= 85) {
      strengths.add("Defensa de derribo élite");
    } else if (f.takedownDefense <= 55) weaknesses.add("Vulnerable a los derribos");

    if (f.power >= 85) {
      strengths.add("Poder de KO descomunal");
    } else if (f.power <= 55)     weaknesses.add("Sin poder de KO real");

    if (f.cardio >= 85) {
      strengths.add("Motor de resistencia infinito");
    } else if (f.cardio <= 55)    weaknesses.add("Se cansa rápido");

    if (f.chin >= 85) {
      strengths.add("Barbilla de granito");
    } else if (f.chin <= 60)      weaknesses.add("Barbilla frágil — objetivo prioritario");

    if (f.fightIq >= 85) {
      strengths.add("IQ de pelea muy alto");
    } else if (f.fightIq <= 55)   weaknesses.add("Predecible tácticamente");

    // Estilo predominante
    String style = _inferStyle(f);

    // Historial
    String record = "${f.wins}W-${f.losses}L-${f.draws}D (${f.kos} KO, ${f.subs} SUB)";
    String rank = f.rank == 0 ? "CAMPEÓN" : (f.rank <= 15 ? "Rank #${f.rank}" : "Sin ranking");

    return """
╔══════════════════════════════════════════╗
  INFORME DE RECONOCIMIENTO: ${f.name.toUpperCase()}
  "${ f.nickname.isEmpty ? 'Sin apodo' : f.nickname }"
  $rank | ${f.weightClass} | ${f.age} años
  Récord: $record
╠══════════════════════════════════════════╣
  ESTADÍSTICAS:
  Striking:         ${f.striking} ($strikingGrade)
  Grappling:        ${f.grappling} ($grapplingGrade)
  Sumisiones:       ${f.submissions} ($subGrade)
  Defensa Derribo:  ${f.takedownDefense} ($tdDefGrade)
  Poder:            ${f.power} ($powerGrade)
  Cardio:           ${f.cardio} ($cardioGrade)
  Barbilla:         ${f.chin} ($chinGrade)
  Fight IQ:         ${f.fightIq} ($fightIqGrade)
╠══════════════════════════════════════════╣
  ESTILO: $style
╠══════════════════════════════════════════╣
  PUNTOS FUERTES:
  ${strengths.isEmpty ? "• Ninguno destacable" : strengths.map((s) => "• $s").join('\n  ')}

  PUNTOS DÉBILES:
  ${weaknesses.isEmpty ? "• Sin debilidades claras" : weaknesses.map((w) => "• $w").join('\n  ')}
╚══════════════════════════════════════════╝
""";
  }

  String _grade(int stat) {
    if (stat >= 95) return "S+";
    if (stat >= 90) return "S";
    if (stat >= 82) return "A+";
    if (stat >= 74) return "A";
    if (stat >= 66) return "B+";
    if (stat >= 58) return "B";
    if (stat >= 50) return "C+";
    if (stat >= 42) return "C";
    return "D";
  }

  String _inferStyle(Fighter f) {
    bool isStriker    = f.striking > f.grappling + 12;
    bool isGrappler   = f.grappling > f.striking + 12;
    bool isSub        = f.submissions >= 80 && f.grappling >= 75;
    bool isWrestler   = f.grappling >= 80 && f.takedownDefense >= 80;
    bool isPowerful   = f.power >= 85;
    bool isCardio     = f.cardio >= 88;

    if (isSub && isGrappler) return "Especialista en Jiu-Jitsu / Cazador de Sumisiones";
    if (isWrestler && !isStriker) return "Luchador / Wrestling y Control";
    if (isStriker && isPowerful) return "Striker KO Artist";
    if (isStriker && !isPowerful) return "Boxer / Técnico de Striking";
    if (isGrappler && !isSub) return "Wrestler / Control y Ground&Pound";
    if (isCardio && !isStriker && !isGrappler) return "All-rounder / Especialista en Cardio y Presión";
    return "Peleador Completo / Sin especialidad clara";
  }
}

// ============================================================
// ENGINE DE PELEA — con realismo en resultados y varianza
// ============================================================
class FightEngine {
  final Random rng;

  /// `rng` permite reproducir una pelea entera con una semilla en los tests.
  FightEngine({Random? rng}) : rng = rng ?? nuevoAzar();

  /// Las lesiones tiran de su propio dado, sacado una sola vez del de la
  /// pelea: con semilla, la misma pelea trae la misma lesión, y cada minuto de
  /// lesión no mueve el resto de la pelea.
  late final Random _azarLesiones = Random(rng.nextInt(1 << 30));

  /// Lo que se ha hecho cada uno en la pelea (lib/lesion_pelea.dart).
  LesionDePelea? lesionA;
  LesionDePelea? lesionB;

  Fighter? _refB;

  /// Golpes significativos lanzados: los conectados entre la precisión de la
  /// noche, que sale del golpeo y la forma de quien lanza y de la lectura de
  /// quien los esquiva. El motor resuelve los intercambios por minutos y solo
  /// cuenta lo que entra; lo que se falla se deduce aquí, sin dados.
  int get sigLanzadosA => _lanzados(sigStrikesA, _refA, _refB, _formaA);
  int get sigLanzadosB => _lanzados(sigStrikesB, _refB, _refA, _formaB);

  int _lanzados(int conectados, Fighter? quien, Fighter? contra, double forma) {
    if (conectados <= 0) return conectados;
    if (quien == null || contra == null) return (conectados / 0.45).round();
    final double precision =
        (0.42 + (quien.striking * forma - contra.fightIq) / 180).clamp(0.28, 0.66).toDouble();
    return max(conectados, (conectados / precision).round());
  }

  /// Un derribo defendido casi nunca es un solo intento: se encadena la
  /// pierna, el cambio de nivel y el cuerpo a cuerpo. En la estadística oficial
  /// cuenta como dos.
  void _cadenaDeIntentos() {
    if (aHasInitiative) {
      derribosIntentadosA++;
    } else {
      derribosIntentadosB++;
    }
  }

  /// Las estadísticas oficiales de la pelea vistas desde [yo].
  EstadisticasPelea estadisticasDe(Fighter yo) {
    final e = EstadisticasPelea(
      golpes: sigStrikesA,
      golpesLanzados: sigLanzadosA,
      derribos: takedownsA,
      derribosIntentados: max(takedownsA, derribosIntentadosA),
      caidas: knockdownsA,
      sumisiones: subAttemptsA,
      controlSeg: controlTimeA * 60,
      golpesRival: sigStrikesB,
      golpesLanzadosRival: sigLanzadosB,
      derribosRival: takedownsB,
      derribosIntentadosRival: max(takedownsB, derribosIntentadosB),
      caidasRival: knockdownsB,
      sumisionesRival: subAttemptsB,
      controlSegRival: controlTimeB * 60,
      zonas: [...zonasA],
      zonasRival: [...zonasB],
    );
    return identical(yo, _refB) ? e.delRival : e;
  }

  /// Qué hiciste al ver al rival lesionado en el descanso: 1, ir a por la
  /// lesión; 2, pedir que lo miraran. 0, no te tocó decidir.
  int anteLaLesion = 0;

  /// Vas a por su lesión: lleva peor el ritmo y se queda antes sin aire.
  String irAPorLaLesion() {
    anteLaLesion = 1;
    return 'Tu esquina lo dice bajito: ahí. Todo ahí.';
  }

  /// Pides que lo mire el médico. A veces lo para, y ganas; si le deja seguir,
  /// ha descansado un buen rato gracias a ti.
  String pedirQueLoParen(Fighter yo, Fighter rival) {
    if (isFinished || lesionB == null) return '';
    anteLaLesion = 2;
    final int prob = switch (lesionB!.zona) {
      ZonaLesionPelea.rodilla => 55,
      ZonaLesionPelea.hombro => 45,
      ZonaLesionPelea.costillas => 40,
      ZonaLesionPelea.mano || ZonaLesionPelea.pie => 30,
    };
    if (_azarLesiones.nextInt(100) < prob) {
      fightWinner = yo;
      isFinished = true;
      winMethod = 'TKO (Lesión)';
      detalleFinal = 'TKO';
      _generatePostFightStats(yo, rival, 'TKO por lesión ${_final()}');
      return 'El médico niega con la cabeza y el árbitro abre los brazos. Se acabó: ganas.';
    }
    rival.currentStamina = (rival.currentStamina + 14).clamp(0.0, 100.0);
    rival.currentHeadHealth = (rival.currentHeadHealth + 8).clamp(0.0, 100.0);
    return 'El médico le deja seguir. Ha tenido dos minutos para respirar, y tú le has mirado a los ojos.';
  }

  // ── EL PARÓN DEL MÉDICO ─────────────────────────────────────────────────
  // Con un corte feo, el árbitro para y el médico mira: una vez por cada uno.
  // Sin sorteo: sigue o no según lo feo que esté, quién arbitra y lo que se le
  // diga. Lo pide la pantalla de la pelea; los combates simulados, no.
  bool medicoTeHaMirado = false, medicoLeHaMirado = false;

  /// Le dijiste que veías bien y te dejó seguir.
  bool insististeAlMedico = false;

  /// Lo que se ve en la cara: cortes, castigo en la cabeza y la vista.
  int gravedadDelCorte({bool tuyo = true}) {
    final Fighter? f = tuyo ? _refA : _refB;
    if (f == null) return 0;
    return (tuyo ? cutsA : cutsB).length * 30 +
        ((100 - f.currentHeadHealth) * 0.5).round() +
        ((tuyo ? visionImpairedA : visionImpairedB) ? 10 : 0);
  }

  /// A partir de aquí, el árbitro para a que lo miren.
  static const int kGravedadDelParon = 62;

  bool pideMedico({bool tuyo = true}) =>
      !isFinished &&
      !(tuyo ? medicoTeHaMirado : medicoLeHaMirado) &&
      (tuyo ? isBleedingA : isBleedingB) &&
      gravedadDelCorte(tuyo: tuyo) >= kGravedadDelParon;

  /// El médico mira tu corte (o el suyo, con [tuyo] a false). Diciendo que ves
  /// bien ([insisto]) es más fácil que te deje, pero el corte sigue abierto;
  /// dejando que lo mire bien, si te deja seguir sales con él cerrado y
  /// descansado. Devuelve si lo para.
  bool miraElMedico(Fighter yo, Fighter rival, {bool tuyo = true, required bool insisto}) {
    if (!pideMedico(tuyo: tuyo)) return false;
    tuyo ? medicoTeHaMirado = true : medicoLeHaMirado = true;
    final int aguanta = switch (assignedReferee?.style) {
          RefereeStyle.justiciero => 80,
          RefereeStyle.permisivo => 104,
          _ => 92,
        } +
        (insisto ? 12 : -4);
    if (gravedadDelCorte(tuyo: tuyo) > aguanta) {
      fightWinner = tuyo ? rival : yo;
      isFinished = true;
      winMethod = 'TKO (Cortes)';
      detalleFinal = 'TKO';
      _generatePostFightStats(yo, rival, 'Parada médica por cortes ${_final()}');
      return true;
    }
    if (tuyo && insisto) insististeAlMedico = true;
    if (!insisto) {
      final List<String> cortes = tuyo ? cutsA : cutsB;
      if (cortes.isNotEmpty) cortes.removeLast();
      if (!cortes.any((c) => c.contains('ceja'))) tuyo ? visionImpairedA = false : visionImpairedB = false;
      if (!cortes.any((c) => c.contains('nariz'))) tuyo ? breathingImpairedA = false : breathingImpairedB = false;
      if (cortes.isEmpty) tuyo ? isBleedingA = false : isBleedingB = false;
      final Fighter f = tuyo ? yo : rival;
      f.currentStamina = (f.currentStamina + 8).clamp(0.0, 100.0);
    }
    return false;
  }

  /// La lesión de [f] en esta pelea, si se la hizo.
  LesionDePelea? lesionDe(Fighter f) => identical(f, _refA) ? lesionA : lesionB;

  // ----------------------------------------------------------------
  // VARIABLES PÚBLICAS DE ESTADO
  // ----------------------------------------------------------------
  bool isFightOnGround = false;
  int currentRound = 1;
  int currentMinute = 1;
  int maxRounds = 3;
  bool isFinished = false;
  String matchResult = "";
  Fighter? fightWinner;
  String winMethod = "";

  /// Cómo acabó, para enseñarlo: "TKO" o el tipo de decisión de los jueces.
  String detalleFinal = "";

  /// El segundo del asalto (1-300) en que se acabó la pelea antes de tiempo; 0
  /// si llegó a las tarjetas o se paró entre asaltos. El reloj del motor va por
  /// minutos: el segundo se sortea dentro del minuto en que cae el final.
  int segundoFinal = 0;

  /// Lo que duró la pelea, en segundos.
  int get segundosDePelea => segundoFinal > 0
      ? (asaltoFinal - 1) * minutosPorAsalto * 60 + segundoFinal
      : asaltoFinal * minutosPorAsalto * 60;

  /// Huevo de Pascua: acabó en los últimos segundos del último asalto.
  bool get sobreLaBocina =>
      segundoFinal >= kSegundoBocina - (5 - minutosPorAsalto) * 60 && asaltoFinal == maxRounds;

  /// Huevo de Pascua: un KO en el primer asalto en 13 segundos o menos.
  bool get koRelampago =>
      winMethod == 'KO' && asaltoFinal == 1 && segundoFinal > 0 && segundoFinal <= kSegundosRelampago;

  /// El asalto y el segundo del final, como en el cartel: "(R1, 0:13)".
  String _final() {
    if (segundoFinal == 0) {
      // Nadie cae en los cinco primeros segundos de una pelea.
      segundoFinal = currentRound == 1 && currentMinute == 1
          ? 5 + rng.nextInt(55)
          : (currentMinute - 1) * 60 + 1 + rng.nextInt(59);
    }
    return '(R$currentRound, ${reloj(segundoFinal)})';
  }

  /// Huevo de Pascua: con el apodo "The Iceman", sus KO se cantan así.
  String _coletilla(Fighter a) {
    if (!isFinished || !identical(fightWinner, a) || winMethod != 'KO') return '';
    if (apodoEspecial(a.nickname) != Apodo.iceman) return '';
    return '\n\nFrío como el hielo. ${a.name} ni lo celebra.';
  }

  /// El desenlace, para guardarlo: una pelea terminada no se vuelve a disputar
  /// aunque la app se cierre antes de anotarla.
  Map<String, dynamic> desenlace(Fighter ladoA) => {
        'gana': isDraw ? 'nadie' : (wonBy(ladoA) ? 'a' : 'b'),
        'metodo': winMethod,
        'detalle': detalleFinal,
        'asalto': asaltoFinal,
        'segundo': segundoFinal,
        if (lesionDe(ladoA) != null) 'lesionYo': lesionDe(ladoA)!.toJson(),
      };

  void aplicarDesenlace(Map<String, dynamic> d, Fighter ladoA, Fighter ladoB) {
    final Object? gana = d['gana'];
    isFinished = true;
    fightWinner = gana == 'a' ? ladoA : (gana == 'b' ? ladoB : null);
    winMethod = d['metodo'] as String? ?? '';
    detalleFinal = d['detalle'] as String? ?? '';
    currentRound = d['asalto'] as int? ?? 1;
    segundoFinal = d['segundo'] as int? ?? 0;
    _refA = ladoA;
    lesionA = LesionDePelea.fromJson(d['lesionYo']);
  }

  /// El asalto en el que acabó. Tras una decisión `currentRound` ya vale uno más
  /// que el último disputado.
  int get asaltoFinal => min(currentRound, maxRounds);

  /// La esquina tira la toalla: el combate acaba aquí y gana el rival por TKO.
  /// Es la única salida de una pelea empezada; sin ella bastaba con pulsar
  /// atrás para borrar una derrota que venía de camino.
  void tirarToalla(Fighter rival) {
    if (isFinished) return;
    isFinished = true;
    fightWinner = rival;
    winMethod = "TKO (Toalla)";
    detalleFinal = "TKO";
  }

  /// Resultado oficial. Es lo ÚNICO que deben leer la UI, el récord y el
  /// historial. Antes cada sitio comparaba `fightWinner?.name == player.name`
  /// por su cuenta, y un final sin ganador contaba como derrota.
  bool get isDraw => isFinished && fightWinner == null;
  bool wonBy(Fighter f) => identical(fightWinner, f);

  /// Índice del juez cuya tarjeta enseña el marcador en vivo.
  ///
  /// Con tres jueces, el que marca la diferencia central es el que decide: si
  /// va con A, al menos dos van con A. Enseñar su tarjeta garantiza que lo que
  /// el jugador lee al final no contradice el veredicto. Antes se enseñaba la
  /// suma de las tres, y en un 0,6% de las decisiones el marcador te daba
  /// ganador y el resultado oficial decía derrota.
  int get _juezCentral {
    final orden = [for (int i = 0; i < judgeScoresA.length; i++) i]
      ..sort((a, b) => (judgeScoresA[a] - judgeScoresB[a])
          .compareTo(judgeScoresA[b] - judgeScoresB[b]));
    return orden[orden.length ~/ 2];
  }

  int get liveScoreA => judgeScoresA[_juezCentral];
  int get liveScoreB => judgeScoresB[_juezCentral];

  // ----------------------------------------------------------------
  // ESTADÍSTICAS DETALLADAS
  // ----------------------------------------------------------------
  int strikesA = 0;      int strikesB = 0;
  int sigStrikesA = 0;   int sigStrikesB = 0;
  int takedownsA = 0;    int takedownsB = 0;
  int knockdownsA = 0;   int knockdownsB = 0;
  int controlTimeA = 0;  int controlTimeB = 0;
  int subAttemptsA = 0;  int subAttemptsB = 0;
  int derribosIntentadosA = 0;  int derribosIntentadosB = 0;

  /// Golpes limpios de cada uno por zona: cabeza, cuerpo y piernas. Solo se
  /// cuentan para el centro de pospelea; no deciden nada.
  final List<int> zonasA = [0, 0, 0];
  final List<int> zonasB = [0, 0, 0];

  /// Anota [n] golpes limpios de un lado en [zona] y los devuelve.
  int _enZona(bool deA, int n, [int zona = 0]) {
    (deA ? zonasA : zonasB)[zona] += n;
    return n;
  }

  /// Si [f] pelea en el lado A (el de `strikesA`, `asaltos[i].a`...).
  bool esLadoA(Fighter f) => !identical(f, _refB);

  /// Los golpes por zona de [f] (los que dio) y los que recibió.
  (List<int> dados, List<int> recibidos) zonasDe(Fighter f) =>
      identical(f, _refB) ? (zonasB, zonasA) : (zonasA, zonasB);

  // ----------------------------------------------------------------
  // SISTEMA DE CORTES ESPECÍFICOS
  // ----------------------------------------------------------------
  List<String> cutsA = [];
  List<String> cutsB = [];

  /// Todos los cortes de la pelea, también los que la esquina cerró, y los
  /// minutos en el suelo: lo que queda en el cuerpo (lib/cicatrices.dart).
  final List<String> todosLosCortesA = [], todosLosCortesB = [];
  int minutosEnElSuelo = 0;

  /// Las veces que el árbitro los ha puesto de pie (para verlo en la pelea).
  int levantadosPorElArbitro = 0;

  /// Lo que lleva encima cada uno. Sin ponerlo, no cambia nada.
  Senales? senalesA, senalesB;
  void ponerSenales(Fighter a, Fighter b) {
    senalesA = senalesDe(a);
    senalesB = senalesDe(b);
    // Y la cara de cada uno, para quien los pinta.
    Senales.registro
      ..[a.name] = senalesA!
      ..[b.name] = senalesB!;
  }

  /// Dónde se abre: la ceja castigada llama a los golpes.
  String _dondeSeCorta(List<String> donde, Senales? s) {
    if (s != null && s.ceja > 0 && rng.nextInt(100) < 18 * s.ceja) {
      return s.cejaIzquierda >= s.cejaDerecha ? 'ceja izquierda' : 'ceja derecha';
    }
    return donde[rng.nextInt(donde.length)];
  }

  static bool _esLaDeSiempre(String corte, Senales? s) =>
      s != null && (corte == 'ceja izquierda' ? s.cejaIzquierda : corte == 'ceja derecha' ? s.cejaDerecha : 0) >= 2;
  bool isBleedingA = false;
  bool isBleedingB = false;
  bool visionImpairedA = false;
  bool visionImpairedB = false;
  bool breathingImpairedA = false;
  bool breathingImpairedB = false;

  // ----------------------------------------------------------------
  // PUNTUACIÓN DE JUECES
  // ----------------------------------------------------------------
  double roundDamageA = 0.0; double roundDamageB = 0.0;
  int roundControlA = 0;     int roundControlB = 0;
  // Minutos de la ronda en los que cada uno ha llevado la iniciativa. Es la
  // "agresividad efectiva" de las Reglas Unificadas.
  int roundPressureA = 0;    int roundPressureB = 0;
  // Derribos al cerrar la ronda anterior, para puntuar los DE ESA ronda.
  int _prevTdA = 0;          int _prevTdB = 0;
  // Acumulado de sig strikes al inicio de cada round (para calcular sig strikes del round)
  int _prevSigA = 0;         int _prevSigB = 0;
  // Derribos al cerrar la ronda anterior: hace falta para puntuar 10-8
  // por los derribos DE ESA RONDA y no por los de toda la pelea.
  int _prevKdA = 0;          int _prevKdB = 0;

  // Por minuto dentro del asalto, para saber cuánto duró el dominio y qué
  // recuerda el juez del final.
  final List<double> _minutosA = [];
  final List<double> _minutosB = [];
  double _minDanoA = 0, _minDanoB = 0;
  int _minSigA = 0, _minSigB = 0;
  int _minTdA = 0, _minTdB = 0;
  int _minCtrlA = 0, _minCtrlB = 0;
  int _prevSubA = 0, _prevSubB = 0;

  /// Los tres jueces de esta pelea.
  late final List<Juez> jueces = Juez.sortear(rng, numJueces);

  /// Cuántos puntúan: cinco en el boxeo amateur.
  int get numJueces => _suyo == Deporte.boxeoAmateur ? 5 : 3;
  List<String> get judgeNames => [for (final j in jueces) j.nombre];

  /// Todos los asaltos que se puntuaron, tal como los vieron los jueces.
  final List<ResumenAsalto> asaltos = [];

  // Faltas: los puntos que quita el árbitro valen en las tres tarjetas.
  final List<Falta> faltas = [];
  int _quitadosAsaltoA = 0, _quitadosAsaltoB = 0;
  int get puntosQuitadosA => _quitados(true);
  int get puntosQuitadosB => _quitados(false);
  int _quitados(bool deA) =>
      faltas.where((f) => f.deA == deA && f.castigo == CastigoFalta.punto).length;

  // Cómo vio la pelea la prensa de la grada, cuando va a las tarjetas.
  static const int medios = 10;
  int prensaA = 0, prensaB = 0, prensaTablas = 0;
  bool? _ganaAOficial;

  /// Casi toda la prensa vio otro resultado que el de los jueces.
  bool get decisionPolemica {
    if (prensaA + prensaB + prensaTablas == 0) return false;
    final bool? gana = _ganaAOficial;
    if (gana == null) return prensaA >= 8 || prensaB >= 8;
    return (gana ? prensaA : prensaB) <= 2;
  }

  /// La pelea acabó en las tarjetas y las tarjetas están: una pelea recuperada de
  /// una app cerrada solo conserva el final.
  bool get seLeenTarjetas =>
      roundScoresA.isNotEmpty && (winMethod == 'DEC' || winMethod == 'DRAW');

  /// Si esta pelea se lleva el bono de la velada. Una guerra lo da a los dos,
  /// ganen o pierdan; el final de lujo solo al que lo firma.
  String bonoDeLaNoche(Fighter yo) {
    // Huevo de Pascua: el final relámpago y el de la bocina se lo llevan seguro.
    if (wonBy(yo) && isFinishMethod(winMethod) && (koRelampago || sobreLaBocina)) return bonoActuacion;
    final int dramaA = knockdownsA * 2 + subAttemptsA;
    final int dramaB = knockdownsB * 2 + subAttemptsB;
    final bool guerra = dramaA >= 2 && dramaB >= 2 && sigStrikesA + sigStrikesB >= 40;
    if (guerra && rng.nextDouble() < 0.6) return bonoPelea;
    final bool finalDeLujo = wonBy(yo) && isFinishMethod(winMethod) && asaltoFinal == 1;
    if (finalDeLujo && rng.nextDouble() < 0.5) return bonoActuacion;
    return '';
  }

  /// Decisión y tarjetas en una línea, para el historial.
  /// Por qué una pelea se quedó sin resultado, en una frase para el jugador.
  String motivoSinResultado = '';

  String get resumenOficial {
    if (winMethod == 'NC') return detalleFinal;
    if (!seLeenTarjetas) return '';
    final tarjetas = [
      for (int j = 0; j < jueces.length; j++) '${judgeScoresA[j]}-${judgeScoresB[j]}',
    ];
    return '$detalleFinal · ${tarjetas.join(', ')}';
  }

  List<String> judgesScorecards = [];
  // Puntuación acumulada por juez [juez0, juez1, juez2]
  late List<int> judgeScoresA = List<int>.filled(numJueces, 0, growable: true);
  late List<int> judgeScoresB = List<int>.filled(numJueces, 0, growable: true);
  // Historial de puntuaciones por round para cada juez [[r1j0,r1j1,r1j2],[r2j0,...]...]
  List<List<int>> roundScoresA = [];
  List<List<int>> roundScoresB = [];
  int totalScoreA = 0;       int totalScoreB = 0;

  // ----------------------------------------------------------------
  // ESTADO INTERNO
  // ----------------------------------------------------------------
  FightState currentState = FightState.standing;
  Cornerman? playerCorner;
  Referee? assignedReferee;

  /// Cuánto más le mira el árbitro las faltas a A: cuentas pendientes
  /// (lib/arbitros.dart).
  double vigilaA = 0;
  bool aHasInitiative = true;
  int _groundStaleMinutes = 0;

  // ── MOMENTUM SYSTEM ─────────────────────────────────────────────────
  // +1.0 = A fully dominant, -1.0 = B fully dominant.
  double momentumA = 0.0;
  int _consecutiveWinsA = 0;
  int _consecutiveWinsB = 0;

  // ── CUMULATIVE FIGHT WEAR ────────────────────────────────────────────
  // Head damage that doesn't fully heal between rounds — late rounds become more dangerous.
  double cumulativeHeadDmgA = 0.0;
  double cumulativeHeadDmgB = 0.0;

  // ── LA NOCHE DE CADA UNO ─────────────────────────────────────────────
  // Un peleador no rinde igual todas las noches. El corte de peso, el viaje,
  // los nervios del debut en la jaula grande, dormir mal: eso no es un dado
  // por minuto, es un estado que dura la pelea entera.
  //
  // La varianza del motor estaba en dados sueltos —uno por intercambio, uno
  // por minuto para la iniciativa, uno por juez— y eso da peleas que van y
  // vienen sin sentido: el mismo peleador está brillante un minuto y perdido
  // al siguiente. Aquí se tira UNA vez al empezar y se mantiene, así que las
  // sorpresas tienen una explicación que el jugador puede leer en el
  // narrador: "hoy no ha salido".
  //
  // La amplitud sale de `consistency`: un veterano metódico se mueve poco de
  // su nivel, un chaval indisciplinado puede aparecer diez puntos por encima
  // o por debajo. Así lo errático deja de ser suerte repartida por igual y
  // pasa a ser una característica del peleador, que se entrena y se scoutea.
  double _formaA = 1.0;
  double _formaB = 1.0;
  bool _formaTirada = false;

  /// Las reglas de la promotora (lib/reglas.dart): golpes al suelo, ring y
  /// tarjeta de pelea completa.
  ReglasDePromotora reglas = const ReglasDePromotora();

  /// Una noche de boxeo (lib/boxeo.dart). Aviso del jugador: "que la pelea se
  /// simule igual que la de MMA pero con reglas de boxeo". El mismo motor,
  /// con lo que cambia el boxeo: solo puños, sin derribos ni suelo (el árbitro
  /// separa el clinch), asaltos de tres minutos y, tras una caída, la cuenta:
  /// quien se levanta sigue de pie. Tres caídas en un asalto, TKO.
  bool boxeo = false;

  /// Una noche de kickboxing (lib/kickboxing.dart): las reglas de boxeo (sin
  /// derribos ni suelo, la cuenta tras una caída, asaltos de tres minutos) pero
  /// con patadas y rodillas, guantes algo menores y menos peso de la técnica.
  /// Va siempre con [boxeo].
  bool kick = false;

  /// Qué deporte es (lib/disciplinas.dart), si no es MMA: de aquí salen las
  /// frases, las faltas y con qué se puede acabar.
  Deporte? deporte;
  Deporte? get _suyo => deporte ?? (boxeo ? (kick ? Deporte.kickboxing : Deporte.boxeo) : null);

  /// Quien lo cuenta con las palabras de su deporte; null, MMA. El narrador del
  /// minuto usa la misma, para no repetir la frase que acaba de decir el motor.
  late final VozDeDeporte? voz = switch (_suyo) {
    final Deporte d => VozDeDeporte(d, Random(rng.nextInt(1 << 30))),
    null => null,
  };

  /// Solo puños: el boxeo de verdad, no el kickboxing.
  bool get _soloPunos => boxeo && !kick;

  /// Dónde vale el codo.
  bool get _conCodos => _suyo == Deporte.muayThai || _suyo == Deporte.lethwei || _suyo == Deporte.muayAmateur;

  /// Con qué no se puede acabar en este deporte.
  bool _vetada(ArmaDeFinal a) => switch (_suyo) {
        Deporte.fullContact => a == ArmaDeFinal.codo || a == ArmaDeFinal.rodilla || a == ArmaDeFinal.patadaBaja,
        Deporte.sanda => a == ArmaDeFinal.codo || a == ArmaDeFinal.rodilla,
        _ => false,
      };

  /// Boxeo: solo puños (también en los vídeos de los momentos).
  bool get soloPunos => _soloPunos;

  /// Minutos de cada asalto: cinco en MMA, tres en boxeo.
  int get minutosPorAsalto => minutosPropios ?? (boxeo ? 3 : 5);

  /// Los otros deportes traen los suyos (lib/disciplinas.dart): sin guantes, el
  /// asalto es de dos minutos.
  int? minutosPropios;
  double? guantesPropios;

  /// El lethwei de siempre (lib/disciplinas.dart): nadie puntúa. Si los dos
  /// acaban de pie, empate; y una vez por combate, quien no llega a la cuenta
  /// puede pedir dos minutos y seguir (en el último asalto, no).
  bool sinJueces = false;
  bool _pidioTiempoA = false, _pidioTiempoB = false;

  /// En La Casa de la UFA alguien tiene que pasar: sin empates ni peleas sin
  /// resultado.
  bool sinEmpate = false;

  /// Lo que pega un golpe con guantes de boxeo frente a los de MMA.
  double get _guantes => guantesPropios ?? (kick ? 0.6 : (boxeo ? 0.5 : 1.0));

  /// Caídas de cada uno en el asalto de ahora (boxeo: la de tres, TKO).
  int _caidasAsaltoA = 0;
  int _caidasAsaltoB = 0;

  /// Quién tiene al público (lib/sede.dart): 1, A; -1, B; 0, nadie. El de casa
  /// pelea empujado y, en los asaltos igualados, los jueces se dejan llevar.
  int localia = 0;

  /// Lo que pierde cada uno de forma por llegar sin campamento, en tanto por
  /// uno: el sustituto de última hora, o tú si aceptas con días de aviso.
  double castigoFormaA = 0;
  double castigoFormaB = 0;
  Fighter? _refA;

  /// Lo que se odian (lib/nemesis.dart), de 0 a 1: más guerra, más finales y
  /// más desgaste para los dos.
  double intensidad = 0;

  /// Lo que se multiplica la probabilidad de lesionarse en la jaula
  /// (opciones de la partida).
  double factorLesiones = 1.0;

  /// Los nervios de la noche de cada uno (lib/escenario.dart), de 0 a 1:
  /// pesan en el primer asalto y algo en el segundo.
  double nerviosA = 0;
  double nerviosB = 0;
  bool _nerviosContados = false;

  /// Con qué arma acabó la pelea (lib/firma.dart), si acabó antes del límite
  /// por KO o sumisión. Es del ganador, `fightWinner`.
  ArmaDeFinal? armaDelFinal;

  /// El arma de [f] si ganó él antes del límite.
  ArmaDeFinal? armaDe(Fighter f) => identical(fightWinner, f) ? armaDelFinal : null;

  /// Elige con qué golpea un KO de pie [f]: su firma casi la mitad de las
  /// veces, y si no, lo que es propio de su estilo.
  ArmaDeFinal _armaDePie(Fighter f) {
    if (_soloPunos) {
      const punos = [ArmaDeFinal.cruzado, ArmaDeFinal.gancho, ArmaDeFinal.uppercut];
      final ArmaDeFinal? firma = firmaDe(f);
      if (firma != null && punos.contains(firma) && rng.nextInt(100) < 45) return firma;
      return punos[rng.nextInt(punos.length)];
    }
    // En kickboxing no hay codos.
    bool vale(ArmaDeFinal a) => !_vetada(a) && (voz?.tiene('ko.${a.name}') ?? true);
    final ArmaDeFinal? firma = firmaDe(f);
    if (firma != null && firma.esDePie && vale(firma) && rng.nextInt(100) < 45) return firma;
    final List<(ArmaDeFinal, int)> todas = switch (f.fightingStyle) {
      FightingStyle.kickboxer => const [
          (ArmaDeFinal.patadaAlta, 30), (ArmaDeFinal.cruzado, 20), (ArmaDeFinal.rodilla, 15),
          (ArmaDeFinal.gancho, 15), (ArmaDeFinal.codo, 10), (ArmaDeFinal.uppercut, 10),
        ],
      FightingStyle.striker => const [
          (ArmaDeFinal.cruzado, 35), (ArmaDeFinal.gancho, 25), (ArmaDeFinal.uppercut, 15),
          (ArmaDeFinal.patadaAlta, 10), (ArmaDeFinal.codo, 8), (ArmaDeFinal.rodilla, 7),
        ],
      FightingStyle.wrestler || FightingStyle.grappler || FightingStyle.bjj => const [
          (ArmaDeFinal.cruzado, 35), (ArmaDeFinal.gancho, 25), (ArmaDeFinal.rodilla, 15),
          (ArmaDeFinal.uppercut, 10), (ArmaDeFinal.codo, 10), (ArmaDeFinal.patadaAlta, 5),
        ],
      _ => const [
          (ArmaDeFinal.cruzado, 30), (ArmaDeFinal.gancho, 20), (ArmaDeFinal.patadaAlta, 15),
          (ArmaDeFinal.uppercut, 12), (ArmaDeFinal.rodilla, 12), (ArmaDeFinal.codo, 11),
        ],
    };
    final List<(ArmaDeFinal, int)> pesos = [for (final p in todas) if (vale(p.$1)) p];
    int tirada = rng.nextInt(pesos.fold(0, (a, p) => a + p.$2));
    for (final (arma, peso) in pesos) {
      if (tirada < peso) return arma;
      tirada -= peso;
    }
    return ArmaDeFinal.cruzado;
  }

  /// Un poco más de peligro con su arma: el que la tiene la sabe meter.
  double _conFirma(Fighter f, bool Function(ArmaDeFinal) vale, [double extra = 0.10]) {
    final ArmaDeFinal? a = firmaDe(f);
    return a != null && vale(a) ? 1 + extra : 1.0;
  }

  // Lo que se dijo en la esquina (lib/esquina.dart): dura un asalto.
  double _ajusteA = 1.0;
  double _ajusteB = 1.0;
  double _desgasteA = 0;
  double _desgasteB = 0;

  /// El consejo de cada esquina para el asalto en curso, si lo hubo.
  ConsejoDeEsquina? consejoA;
  ConsejoDeEsquina? consejoB;

  /// Aplica lo que se dice en la esquina de [a] (o del rival) para el asalto
  /// que empieza. Lo inmediato (aire, curas) se nota ya; lo demás dura hasta
  /// la campana.
  void aplicarConsejo(Fighter f, ConsejoDeEsquina c, double calidad, {required bool ladoA}) {
    final EfectoDelConsejo e = efectoDelConsejo(c, calidad, vision: f.fightIq);
    f.currentStamina = (f.currentStamina + e.aguante).clamp(0.0, 100.0);
    f.currentHeadHealth = (f.currentHeadHealth + e.cura).clamp(0.0, 100.0);
    f.currentBodyHealth = (f.currentBodyHealth + e.cura).clamp(0.0, 100.0);
    f.currentLegHealth = (f.currentLegHealth + e.cura).clamp(0.0, 100.0);
    if (ladoA) {
      consejoA = c;
      _ajusteA *= e.formaPropia;
      _ajusteB *= e.formaRival;
      _desgasteA = e.desgaste;
    } else {
      consejoB = c;
      _ajusteB *= e.formaPropia;
      _ajusteA *= e.formaRival;
      _desgasteB = e.desgaste;
    }
  }

  /// El cutman de élite en tu taburete (un anuncio, una vez por pelea; solo
  /// el jugador): cierra el corte y te da aire. Es lo que hace la mejor esquina
  /// del mundo en un minuto, no más.
  static const int kAireDelCutman = 8;
  static const int kCuraDelCutman = 5;

  /// true si hay algo que arreglar: sangras o vas justo de aire.
  bool cutmanTieneTrabajo(Fighter f) => isBleedingA || f.currentStamina < 60 || f.currentHeadHealth < 70;

  void cutmanDeElite(Fighter f) {
    isBleedingA = false;
    visionImpairedA = false;
    breathingImpairedA = false;
    cutsA.clear();
    f.currentStamina = (f.currentStamina + kAireDelCutman).clamp(0.0, 100.0);
    f.currentHeadHealth = (f.currentHeadHealth + kCuraDelCutman).clamp(0.0, 100.0);
  }

  /// La forma de esta noche del peleador que se le pase. Se guarda por
  /// identidad para que cualquier parte del motor —lucha, sumisiones, clinch—
  /// pueda consultarla sin arrastrar el dato por media docena de firmas.
  double _formaDe(Fighter f) => identical(f, _refA) ? _formaA * _ajusteA : _formaB * _ajusteB;

  /// Lo que se aleja de su nivel esta noche, en tanto por uno.
  ///
  /// Un veterano metódico (consistencia 0,93) se mueve un ±2%: es el que es.
  /// Un chaval indisciplinado y sin peleas (0,26) se mueve un ±19%, que sobre
  /// un peleador de 72 son catorce puntos arriba o abajo. Puede dar la
  /// campanada o no aparecer, y las dos cosas con la misma facilidad.
  double _tirarForma(Fighter f) {
    final double amplitud = 0.26 * (1.0 - f.consistency);
    return 1.0 + (rng.nextDouble() * 2 - 1) * amplitud;
  }

  /// Cómo ha salido cada uno, para que el narrador pueda contarlo.
  String get notaDeForma {
    String etiqueta(double x) => x > 1.06
        ? 'inspirado'
        : x > 1.02
            ? 'entonado'
            : x < 0.94
                ? 'no ha salido'
                : x < 0.98
                    ? 'espeso'
                    : 'en su nivel';
    return 'A: ${etiqueta(_formaA)} · B: ${etiqueta(_formaB)}';
  }

  // ── HELPERS TÁCTICOS ────────────────────────────────────────────────

  void _updateMomentum(bool aWon) {
    // ── EL MOMENTUM SE APAGA SOLO ────────────────────────────────────────
    // Antes no decaía nunca. El que encadenaba unos intercambios lo dejaba
    // clavado en el tope el resto de la pelea, y como el bono de iniciativa
    // es de ±7% sobre un total de unos 72 puntos, quedarse fijo en el tope
    // valía unos 10 puntos de nivel: MÁS que la diferencia real entre los
    // dos peleadores en la mayoría de los cruces.
    //
    // Peor aún, se retroalimentaba: más momentum daba más iniciativa, más
    // iniciativa daba más intercambios ganados, y eso daba más momentum. Una
    // ventaja pequeña se convertía en una paliza sola. Era la razón principal
    // de que un peleador cinco puntos mejor ganara siete de cada diez.
    //
    // Con el decaimiento, una racha buena sigue notándose mientras dura —que
    // es de lo que va el momentum— pero se apaga si el otro reacciona.
    momentumA *= 0.82;

    if (aWon) {
      _consecutiveWinsA++;
      _consecutiveWinsB = 0;
      final double shift = _consecutiveWinsA >= 3 ? 0.35 : 0.20;
      momentumA = (momentumA + shift).clamp(-1.0, 1.0);
    } else {
      _consecutiveWinsB++;
      _consecutiveWinsA = 0;
      final double shift = _consecutiveWinsB >= 3 ? 0.35 : 0.20;
      momentumA = (momentumA - shift).clamp(-1.0, 1.0);
    }
  }

  /// KO threshold multiplier by weight class. Heavyweights finish easier; flyweights rarely get KO'd.
  double _weightClassKOMod(String wc) {
    if (wc.contains('Heavyweight')) return 0.72;
    if (wc.contains('Light Heavy')) return 0.83;
    if (wc.contains('Middle')) return 0.91;
    if (wc.contains('Welter')) return 0.96;
    if (wc.contains('Feather')) return 1.10;
    if (wc.contains('Bantam')) return 1.20;
    if (wc.contains('Fly')) return 1.30;
    return 1.0;
  }

  /// Stamina cost multiplier per round — fatigue compounds as the fight progresses.
  double get _roundFatigueMult {
    // En boxeo cuenta el tiempo peleado, no el número de asalto: el tercero
    // de boxeo llega a los nueve minutos, como el segundo de MMA.
    final int r = boxeo ? ((currentRound - 1) * 3 + currentMinute - 1) ~/ 5 + 1 : currentRound;
    return r >= 5 ? 1.80 : r >= 4 ? 1.55 : r >= 3 ? 1.30 : r >= 2 ? 1.12 : 1.0;
  }

  // ----------------------------------------------------------------
  // NARRATIVAS
  // ----------------------------------------------------------------
  final List<String> crowdCheers = narrativa('crowdCheer');
  final List<String> crowdBoos = narrativa('crowdBoo');
  final List<String> refWarnings = narrativa('refWarning');

  // ================================================================
  // MÉTODO PRINCIPAL — playNextMinute
  // ================================================================
  String playNextMinute(
    Fighter fighterA, Tactic tacticA,
    Fighter fighterB, Tactic tacticB, {
    Cornerman? cornerA,
    Referee? referee,
  }) {
    if (isFinished) return "El combate ya ha terminado.";

    playerCorner = cornerA;
    assignedReferee = referee;

    if (boxeo) {
      // El árbitro separa el clinch y nadie busca derribos.
      currentState = FightState.standing;
      if (tacticA == Tactic.takedownHeavy) tacticA = Tactic.balanced;
      if (tacticB == Tactic.takedownHeavy) tacticB = Tactic.balanced;
    }

    // Se tira una sola vez, al primer minuto, y dura toda la pelea.
    if (!_formaTirada) {
      _refA = fighterA;
      _refB = fighterB;
      _formaA = _tirarForma(fighterA) * (1 - castigoFormaA);
      _formaB = _tirarForma(fighterB) * (1 - castigoFormaB);
      _formaTirada = true;
    }

    isFightOnGround = (
      currentState == FightState.groundGuard ||
      currentState == FightState.groundSideControl ||
      currentState == FightState.groundMount ||
      currentState == FightState.groundBack
    );

    // Modificadores de moral
    // Y la cabeza (dudas tras un KO, confianza en racha) y el público.
    double moraleModA = (fighterA.morale / 100).clamp(0.7, 1.0) * factorMental(fighterA) * (1 + 0.02 * localia);
    double moraleModB = (fighterB.morale / 100).clamp(0.7, 1.0) * factorMental(fighterB) * (1 - 0.02 * localia);
    // Lesionado se lleva peor el ritmo.
    if (lesionA != null) moraleModA *= ritmoConLesion(lesionA!.zona);
    if (lesionB != null) moraleModB *= ritmoConLesion(lesionB!.zona);
    if (anteLaLesion == 1) moraleModB *= 0.9;

    // Fatiga base
    double fatigueA = (fighterA.currentStamina / 100).clamp(0.3, 1.0);
    double fatigueB = (fighterB.currentStamina / 100).clamp(0.3, 1.0);

    // PERK: Motor Diesel
    if (fighterA.hasPerk(Perk.motorDiesel) && fighterA.currentStamina < 40) {
      fighterA.currentStamina = 40; fatigueA = 0.4;
    }
    if (fighterB.hasPerk(Perk.motorDiesel) && fighterB.currentStamina < 40) {
      fighterB.currentStamina = 40; fatigueB = 0.4;
    }

    // PERK: Corazon de Guerrero
    // Cumulative damage from previous rounds degrades chin durability (max −20 pts at heavy wear)
    int effectiveChinA = (fighterA.chin - (cumulativeHeadDmgA / 5).toInt()).clamp(40, 100);
    if (fighterA.hasPerk(Perk.corazonDeGuerrero) && fighterA.currentHeadHealth < 15) {
      effectiveChinA = (effectiveChinA * 1.2).toInt().clamp(1, 100);
    }
    int effectiveChinB = (fighterB.chin - (cumulativeHeadDmgB / 5).toInt()).clamp(40, 100);
    if (fighterB.hasPerk(Perk.corazonDeGuerrero) && fighterB.currentHeadHealth < 15) {
      effectiveChinB = (effectiveChinB * 1.2).toInt().clamp(1, 100);
    }

    // Con odio se pelea a otro ritmo: los dos gastan más.
    if (intensidad > 0) {
      fighterA.currentStamina = max(0.0, fighterA.currentStamina - 0.35 * intensidad);
      fighterB.currentStamina = max(0.0, fighterB.currentStamina - 0.35 * intensidad);
    }
    // Los nervios de la gran noche: aire de más en los primeros asaltos.
    if (nerviosA > 0) fighterA.currentStamina = max(0.0, fighterA.currentStamina - aireDeNervios(nerviosA, currentRound));
    if (nerviosB > 0) fighterB.currentStamina = max(0.0, fighterB.currentStamina - aireDeNervios(nerviosB, currentRound));
    if (_desgasteA > 0) fighterA.currentStamina = max(0.0, fighterA.currentStamina - _desgasteA);
    if (_desgasteB > 0) fighterB.currentStamina = max(0.0, fighterB.currentStamina - _desgasteB);
    if (isBleedingA) fighterA.currentStamina -= 0.5;
    if (isBleedingB) fighterB.currentStamina -= 0.5;
    fighterA.currentStamina -= senalesA?.aire ?? 0;
    fighterB.currentStamina -= senalesB?.aire ?? 0;
    if (breathingImpairedA) fighterA.currentStamina -= 0.8;
    if (breathingImpairedB) fighterB.currentStamina -= 0.8;

    // La forma de la noche entra aquí: multiplica lo que el peleador es capaz
    // de hacer de pie, igual que el ojo hinchado.
    double strikingModA = (visionImpairedA ? 0.75 : 1.0) * _formaA * _ajusteA * (1 - castigoDeNervios(nerviosA, currentRound));
    double strikingModB = (visionImpairedB ? 0.75 : 1.0) * _formaB * _ajusteB * (1 - castigoDeNervios(nerviosB, currentRound));
    if (lesionA != null) strikingModA *= golpeoConLesion(lesionA!.zona);
    if (lesionB != null) strikingModB *= golpeoConLesion(lesionB!.zona);

    // ── INICIATIVA: más peso en stats, menos ruido aleatorio ──
    // El ruido de 50 es demasiado para stats ~70. Reducimos a 30 y añadimos
    // más peso a las stats reales para que la superioridad se note.
    // Iniciativa: incluye grappling para que grapplers dominen el ritmo también
    double bestOffenseA = (boxeo || fighterA.striking * strikingModA > fighterA.grappling)
        ? fighterA.striking * strikingModA : fighterA.grappling.toDouble();
    double bestOffenseB = (boxeo || fighterB.striking * strikingModB > fighterB.grappling)
        ? fighterB.striking * strikingModB : fighterB.grappling.toDouble();
    // Momentum gives a subtle edge to whoever is controlling the fight
    final double momBonusA = 1.0 + momentumA.clamp(-1.0, 1.0) * 0.07;
    final double momBonusB = 1.0 - momentumA.clamp(-1.0, 1.0) * 0.07;
    // El ruido subió de 28 a 55 al aplanar la curva de dificultad. La
    // iniciativa se la lleva ENTERA uno de los dos cada minuto, así que es el
    // multiplicador más duro del motor: con ruido 28, diez puntos de
    // diferencia de nivel dejaban al peor llevando el ritmo solo 1 de cada 5
    // minutos, y encima conectaba menos cuando le tocaba. Los dos efectos se
    // multiplican, y de ahí salía que un 70 le ganara 6 peleas de cada 100 a
    // un 80. Con 55, el peor lleva el ritmo 1 de cada 3 minutos.
    double initA = (fighterA.fightIq * 0.35 + bestOffenseA * 0.40 + fighterA.cardio * 0.25)
        * fatigueA * moraleModA * momBonusA + rng.nextInt(40);
    double initB = (fighterB.fightIq * 0.35 + bestOffenseB * 0.40 + fighterB.cardio * 0.25)
        * fatigueB * moraleModB * momBonusB + rng.nextInt(40);
    final bool llevaA = initA > initB || (initA == initB && rng.nextBool());
    // En la lona manda quien está encima, y para quitarle de ahí no basta con
    // ganarle el minuto por poco: hay que ganárselo claro. Sorteado a secas, se
    // cambiaban de sitio uno de cada dos minutos sin venir a cuento.
    if (!isFightOnGround || (initA - initB).abs() > 11) aHasInitiative = llevaA;

    // PRESIÓN: quién dicta el ritmo cada minuto. Es la "agresividad efectiva"
    // de las Reglas Unificadas y hasta ahora no puntuaba en absoluto: un
    // peleador podía llevar la pelea de calle, marcando el ritmo los cinco
    // minutos, y en la tarjeta eso no valía nada.
    // Pero el que mantiene distancia NO suma presión aunque lleve el ritmo:
    // las Reglas Unificadas hablan de "agresividad EFECTIVA", y torear a un
    // rival por fuera sin arriesgar es lo contrario. Sin esto, mantener
    // distancia cobraba dos veces: la mejor defensa del juego y encima los
    // puntos de presión del juez.
    final Tactic tActiva = aHasInitiative ? tacticA : tacticB;
    if (tActiva != Tactic.keepDistance) {
      if (aHasInitiative) {
        roundPressureA++;
      } else {
        roundPressureB++;
      }
    }

    if (isFightOnGround) {
      minutosEnElSuelo++;
      _groundStaleMinutes++;
    } else {
      _groundStaleMinutes = 0;
    }

    // ÁRBITRO IMPACIENTE
    if (assignedReferee?.style == RefereeStyle.impaciente && _groundStaleMinutes >= 2) {
      if (isFightOnGround && rng.nextInt(100) < 70) {
        currentState = FightState.standing;
        isFightOnGround = false;
        _groundStaleMinutes = 0;
        levantadosPorElArbitro++;
        String timeInfo = "[R$currentRound | 0$currentMinute:00] ";
        _advanceClock(fighterA, fighterB);
        return "${timeInfo}El árbitro interrumpe: no hay acción en el suelo. Los pone de pie en el centro.";
      }
    }

    String narrative = "";
    final FightState antesDeActuar = currentState;

    // La primera vez: el narrador cuenta quién sale tenso. Va en su propia
    // línea para que se traduzca aparte.
    String tension = "";
    if (!_nerviosContados) {
      _nerviosContados = true;
      if (nerviosA >= 0.5) tension += "${fighterA.name} sale tenso: se le nota que es su primera gran noche.\n";
      if (nerviosB >= 0.5) tension += "${fighterB.name} sale tenso: se le nota que es su primera gran noche.\n";
    }

    switch (currentState) {
      case FightState.standing:
        narrative = _handleStanding(fighterA, tacticA, fatigueA, strikingModA,
            fighterB, tacticB, fatigueB, strikingModB,
            effectiveChinA, effectiveChinB);
        break;
      case FightState.clinch:
        narrative = _handleClinch(fighterA, tacticA, fatigueA,
            fighterB, tacticB, fatigueB,
            effectiveChinA, effectiveChinB);
        break;
      default:
        // Control en suelo vale más — posición dominante condiciona el round
        if (aHasInitiative) { controlTimeA++; roundControlA += 5; }
        else                 { controlTimeB++; roundControlB += 5; }
        narrative = _handleGround(fighterA, tacticA, fatigueA,
            fighterB, tacticB, fatigueB,
            effectiveChinA, effectiveChinB);
        break;
    }

    if (_checkFinalization(fighterA, fighterB, narrative)) {
      return "$tension$narrative${_coletilla(fighterA)}\n\n*** FIN DEL COMBATE ***";
    }
    narrative = "$tension$narrative";
    _correr(fighterA, tacticA, fighterB, tacticB);

    // Quien no lleva el ritmo también intenta lo suyo, en lo que deja la pelea.
    if (_suyo == null && antesDeActuar == FightState.standing && currentState == FightState.standing) {
      final String? plan = _loSuyoDelOtro(fighterA, tacticA, fighterB, tacticB);
      if (plan != null) narrative += "\n$plan";
    }

    final String? falta = _revisarFaltas(fighterA, tacticA, fighterB, tacticB);
    if (falta != null) {
      narrative += "\n$falta";
      if (isFinished) return "$narrative\n\n*** FIN DEL COMBATE ***";
    }

    final String? lesion = _quizaLesion(fighterA, fighterB);
    if (lesion != null) {
      narrative += "\n$lesion";
      if (isFinished) return "$narrative\n\n*** FIN DEL COMBATE ***";
    }

    if (rng.nextInt(100) < 10) {
      // Fuera del MMA, la grada la cuenta el narrador, con lo de su deporte.
      if (voz != null) {
      } else if (roundDamageA + roundDamageB > 30) {
        narrative += "\n${crowdCheers[rng.nextInt(crowdCheers.length)]}";
      } else if (currentState == FightState.clinch || isFightOnGround) {
        narrative += "\n${crowdBoos[rng.nextInt(crowdBoos.length)]}";
      }
    }

    String timeInfo = "[R$currentRound | 0$currentMinute:00] ";
    _advanceClock(fighterA, fighterB);

    return timeInfo + narrative;
  }

  // ── EL PLAN DEL CAMPAMENTO ─────────────────────────────────────────
  // No cambia lo que puedes: cambia lo que intentas, y que salga sigue siendo
  // cosa de los dos. Sin plan puesto, el motor no tira ni un dado de más.
  PlanDePelea? planA, planB;
  double trabajoA = 0, trabajoB = 0;

  void ponerPlan(PlanDePelea? p, {required bool deA, required double trabajo}) {
    if (deA) {
      planA = p;
      trabajoA = p == null ? 0 : trabajo.clamp(0.0, 1.0).toDouble();
    } else {
      planB = p;
      trabajoB = p == null ? 0 : trabajo.clamp(0.0, 1.0).toDouble();
    }
  }

  /// Lo que pesa el plan [p] de ese lado este minuto: entero si la orden va con
  /// él (o es «equilibrio»), y poco si mandas otra cosa.
  double _delPlan(bool deA, PlanDePelea p, Tactic orden) {
    if ((deA ? planA : planB) != p) return 0;
    final double t = deA ? trabajoA : trabajoB;
    return orden == Tactic.balanced || orden == tacticaDelPlan(p) ? t : t * 0.35;
  }

  /// Con cuánto cuentas para el plan contra lo suyo: 1 igualados, 0,25 si no
  /// tienes con qué y 1,6 si le sacas mucho.
  double _conQue(PlanDePelea p, Fighter yo, Fighter otro) =>
      (1 + (tuNumero(p, yo) - suNumero(p, otro)) / 20).clamp(0.25, 1.6).toDouble();

  /// Hacerle correr: cada minuto, al de enfrente se le va el aire (según los
  /// dos fondos), y a ti también algo.
  void _correr(Fighter a, Tactic ta, Fighter b, Tactic tb) {
    for (final bool esA in [true, false]) {
      final double peso = _delPlan(esA, PlanDePelea.ritmo, esA ? ta : tb);
      if (peso == 0) continue;
      final Fighter yo = esA ? a : b, otro = esA ? b : a;
      otro.currentStamina = max(0.0, otro.currentStamina - 0.5 * peso * _conQue(PlanDePelea.ritmo, yo, otro));
      yo.currentStamina = max(0.0, yo.currentStamina - 0.2 * peso);
    }
  }

  /// Cuánto puede [yo] imponer el plan a [otro]: 0,5 igualados, y más cuanto
  /// mejor es en lo de ese plan y en general, y cuanto más entero llega.
  double mandoDelPlan(Fighter yo, Fighter otro, Tactic plan) {
    double media(Fighter f) =>
        (f.striking + f.grappling + f.submissions + f.takedownDefense + f.power + f.cardio + f.chin + f.fightIq) / 8;
    final (double mio, double suyo) = switch (plan) {
      Tactic.takedownHeavy => (yo.grappling * 1.0, otro.takedownDefense * 1.0),
      Tactic.seekKnockout => ((yo.striking + yo.power) / 2, (otro.striking + otro.chin) / 2),
      Tactic.keepDistance => ((yo.striking + yo.fightIq) / 2, (otro.striking + otro.cardio) / 2),
      Tactic.balanced => (media(yo), media(otro)),
    };
    double ventaja = ((mio - suyo) + (media(yo) - media(otro))) / 2 + (yo.currentStamina - otro.currentStamina) / 8;
    // Con las piernas tocadas cuesta ir encima o salirse.
    if (plan != Tactic.takedownHeavy) ventaja -= (otro.currentLegHealth - yo.currentLegHealth) / 10;
    return (0.5 + ventaja / 32).clamp(0.08, 0.95).toDouble();
  }

  /// Si esta vez le sale: [base] de cada cien entre iguales.
  bool _logra(Fighter yo, Fighter otro, Tactic plan, int base) =>
      rng.nextInt(100) < min(95, (base * mandoDelPlan(yo, otro, plan) * 2).round());

  /// De pie, el que no lleva el ritmo no se queda mirando: si su plan es el
  /// derribo, lo intenta; si es buscarle, sale a por él. Mantener la distancia
  /// ya cuenta en su defensa.
  String? _loSuyoDelOtro(Fighter a, Tactic ta, Fighter b, Tactic tb) {
    final bool esA = !aHasInitiative;
    final Fighter yo = esA ? a : b, otro = esA ? b : a;
    final Tactic mio = esA ? ta : tb, suyo = esA ? tb : ta;

    if (mio == Tactic.takedownHeavy) {
      if (!_logra(yo, otro, mio, 50)) return null;
      final double entra = yo.grappling * (yo.currentStamina / 100) * _formaDe(yo) + rng.nextInt(34) + 4;
      double aguanta = otro.takedownDefense * (otro.currentStamina / 100) * (otro.currentLegHealth / 100) * _formaDe(otro) +
          rng.nextInt(34);
      if (suyo == Tactic.keepDistance) aguanta -= 10;
      if (suyo == Tactic.takedownHeavy) aguanta += 6;
      if (reglas.ring) aguanta += 4;
      yo.currentStamina -= 3.0 * _roundFatigueMult;
      esA ? derribosIntentadosA++ : derribosIntentadosB++;
      if (entra <= aguanta + 12) return "${yo.name} busca las piernas, pero ${otro.name} se defiende.";
      currentState = FightState.groundGuard;
      _groundStaleMinutes = 0;
      aHasInitiative = esA;
      _updateMomentum(esA);
      if (esA) {
        takedownsA++;
        roundControlA += 3;
      } else {
        takedownsB++;
        roundControlB += 3;
      }
      return "${yo.name} caza el hueco, cambia de nivel y lleva a ${otro.name} al suelo.";
    }

    if (mio == Tactic.seekKnockout) {
      if (!_logra(yo, otro, mio, 70)) return null;
      final int manos = 1 + rng.nextInt(3);
      final double dano = (yo.power / max(40, otro.chin)) * (0.6 + rng.nextDouble() * 1.4);
      // Toques: duelen, pero no acaban la pelea.
      otro.currentHeadHealth = max(min(otro.currentHeadHealth, 1.0), otro.currentHeadHealth - dano);
      yo.currentStamina -= 2.0 * _roundFatigueMult;
      if (esA) {
        strikesA += manos + 1;
        sigStrikesA += _enZona(true, manos);
        roundDamageA += dano;
      } else {
        strikesB += manos + 1;
        sigStrikesB += _enZona(false, manos);
        roundDamageB += dano;
      }
      return "${yo.name} no espera: sale a buscar a ${otro.name} con las dos manos.";
    }
    return null;
  }

  /// Cada minuto, cada uno puede lesionarse: según lo que estaba pasando y lo
  /// frágil que es. Quien ya se ha lesionado no tira más, pero sí paga el aire.
  String? _quizaLesion(Fighter a, Fighter b) {
    final bool dePie = currentState == FightState.standing;
    String? texto;
    for (final bool esA in [true, false]) {
      final Fighter f = esA ? a : b;
      final LesionDePelea? ya = esA ? lesionA : lesionB;
      if (ya != null) {
        f.currentStamina = (f.currentStamina - aireConLesion(ya.zona) - (!esA && anteLaLesion == 1 ? 2 : 0)).clamp(0.0, 100.0);
        continue;
      }
      final double roto = (esA ? senalesA : senalesB)?.masRoturas ?? 1;
      if (_azarLesiones.nextDouble() >= probPorMinuto(f.injuryProneness) * factorLesiones * roto) continue;
      final ZonaLesionPelea z = zonaSegunElMomento(_azarLesiones, dePie: dePie, enElSuelo: isFightOnGround);
      final bool para = paraLaPelea(z, _azarLesiones);
      final l = LesionDePelea(z, currentRound, paraLaPelea: para);
      if (esA) {
        lesionA = l;
      } else {
        lesionB = l;
      }
      if (para) {
        fightWinner = esA ? b : a;
        isFinished = true;
        winMethod = 'TKO (Lesión)';
        detalleFinal = 'TKO';
        _generatePostFightStats(a, b, 'TKO por lesión ${_final()}');
        return '¡${f.name.toUpperCase()} ${queSeHace(z).toUpperCase()}! No puede apoyar. El árbitro lo para.';
      }
      texto = '${texto == null ? '' : '$texto\n'}¡${f.name} ${queSeHace(z)}! Sigue, pero ya no es el mismo.';
    }
    return texto;
  }

  // ================================================================
  // DETECCIÓN DE FINALIZACIÓN
  // ================================================================
  bool _checkFinalization(Fighter fighterA, Fighter fighterB, String narrative) {
    if (narrative.contains("KO!") || narrative.contains("TKO!") ||
        narrative.contains("FULMINADO") || narrative.contains("APLASTA") ||
        narrative.contains("DESTRUCCION") || narrative.contains("MASACRE")) {
      if (fightWinner != null) {
        isFinished = true;
        winMethod = "KO";
        if (narrative.contains("TKO")) detalleFinal = "TKO";
        String method = narrative.contains("TKO") ? "TKO ${_final()}" : "KO ${_final()}";
        _generatePostFightStats(fighterA, fighterB, method);
        return true;
      }
    }

    if (narrative.contains("TAPEA") || narrative.contains("TAPEAAAAA")) {
      if (fightWinner != null) {
        isFinished = true;
        winMethod = "SUB";
        _generatePostFightStats(fighterA, fighterB, "Sumisión por Tap ${_final()}");
        return true;
      }
    }

    if (narrative.contains("INCONSCIENTE") || narrative.contains("QUEDA SIN SENTIDO")) {
      if (fightWinner != null) {
        isFinished = true;
        winMethod = "SUB";
        _generatePostFightStats(fighterA, fighterB, "Sumisión Técnica ${_final()}");
        return true;
      }
    }

    if (narrative.contains("PARADA MEDICA") || narrative.contains("MEDICO DETIENE")) {
      if (fightWinner != null) {
        isFinished = true;
        winMethod = "TKO (Cortes)";
        _generatePostFightStats(fighterA, fighterB, "Parada Médica ${_final()}");
        return true;
      }
    }

    if (fighterA.currentHeadHealth <= 0 && fightWinner == null) {
      fightWinner = fighterB;
      isFinished = true;
      winMethod = "KO";
      _generatePostFightStats(fighterA, fighterB, "KO ${_final()}");
      return true;
    }
    if (fighterB.currentHeadHealth <= 0 && fightWinner == null) {
      fightWinner = fighterA;
      isFinished = true;
      winMethod = "KO";
      _generatePostFightStats(fighterA, fighterB, "KO ${_final()}");
      return true;
    }

    // Red de seguridad: lo de arriba reconoce el final por las palabras de la
    // frase. Un ganador decidido cierra la pelea aunque la frase cambie, por
    // ejemplo al traducir la narración.
    if (fightWinner != null) {
      isFinished = true;
      winMethod = "KO";
      detalleFinal = "TKO";
      _generatePostFightStats(fighterA, fighterB, "TKO ${_final()}");
      return true;
    }

    return false;
  }

  /// Qué plan sigue un peleador que no maneja el jugador, según cómo va el
  /// combate. Es lo que haría su esquina entre asaltos.
  Tactic decidirTactica(Fighter yo, Fighter rival, {required bool esLadoA}) {
    final Tactic t = _decidirTacticaMma(yo, rival, esLadoA: esLadoA);
    if (!boxeo || t != Tactic.takedownHeavy) return t;
    return yo.power >= 80 ? Tactic.seekKnockout : Tactic.balanced;
  }

  Tactic _decidirTacticaMma(Fighter yo, Fighter rival, {required bool esLadoA}) {
    // Preferencia base según estilo
    final bool esGrappler = yo.grappling > yo.striking + 10;
    final bool esStriker = yo.striking > yo.grappling + 10;
    final bool tienePegada = yo.power >= 80;

    // Estado de salud
    final bool tocado = yo.currentHeadHealth < 40;
    final bool rivalTocado = rival.currentHeadHealth < 40;
    final bool cansado = yo.currentStamina < 35;

    // Si va perdiendo en los jueces y quedan 1-2 asaltos, busca el final
    final bool pierdePuntos = esLadoA ? liveScoreB > liveScoreA : liveScoreA > liveScoreB;
    if (pierdePuntos && currentRound >= maxRounds - 1 && !cansado) {
      return esGrappler ? Tactic.takedownHeavy : Tactic.seekKnockout;
    }
    if (tocado) return esGrappler ? Tactic.takedownHeavy : Tactic.keepDistance;
    if (rivalTocado && tienePegada) return Tactic.seekKnockout;
    if (rivalTocado && esGrappler) return Tactic.takedownHeavy;
    if (cansado && esStriker) return Tactic.keepDistance;
    if (esGrappler && !cansado) return Tactic.takedownHeavy;
    if (esStriker && tienePegada && !cansado) return Tactic.seekKnockout;

    // Sin nada claro: equilibrado, con algo de varianza
    final int tirada = rng.nextInt(100);
    if (tirada < 50) return Tactic.balanced;
    if (tirada < 70) return Tactic.keepDistance;
    if (tirada < 85) return Tactic.seekKnockout;
    return Tactic.takedownHeavy;
  }

  // ================================================================
  // 1. LÓGICA DE PIE (STANDING) — con varianza realista
  // ================================================================
  String _handleStanding(
    Fighter fA, Tactic tA, double fatA, double strkModA,
    Fighter fB, Tactic tB, double fatB, double strkModB,
    int chinA, int chinB,
  ) {
    Fighter attacker = aHasInitiative ? fA : fB;
    Fighter defender  = aHasInitiative ? fB : fA;
    Tactic attTactic  = aHasInitiative ? tA : tB;
    Tactic defTactic  = aHasInitiative ? tB : tA;
    double attStrkMod = aHasInitiative ? strkModA : strkModB;
    int defChin       = aHasInitiative ? chinB : chinA;

    int actionRoll = rng.nextInt(100);
    // Grapplers buscan derribo si grappling supera al striking por 5+ puntos
    int grapplingEdge = attacker.grappling - attacker.striking;
    // Frecuencia con la que se intenta el derribo. La base estaba en 10, que
    // daba 0,4 derribos conseguidos por pelea frente a los ~1,3 del MMA real:
    // el juego de suelo practicamente no aparecia y casi todo se resolvia de
    // pie. Subida para que el grappling pese lo que debe.
    int takedownUrgency = grapplingEdge >= 15 ? 60
        : grapplingEdge >= 5 ? 45
        : 32;
    if (attTactic == Tactic.takedownHeavy) takedownUrgency += (60 * mandoDelPlan(attacker, defender, attTactic)).round();
    takedownUrgency += (20 * _delPlan(aHasInitiative, PlanDePelea.derribo, attTactic) +
            9 * _delPlan(aHasInitiative, PlanDePelea.sumision, attTactic))
        .round();
    if (attacker.currentHeadHealth < 40) takedownUrgency += 20;

    if (_suyo == Deporte.sanda && rng.nextInt(100) < 24) {
      return _proyeccion(attacker, defender, attTactic, defTactic, attStrkMod, defChin);
    }
    if (!boxeo && actionRoll < takedownUrgency) {
      return _executeTakedown(
          attacker, defender, attTactic, defTactic, attStrkMod, defChin);
    } else {
      return _executeStriking(attacker, defender, attTactic, defTactic, attStrkMod, defChin);
    }
  }

String _executeStriking(
    Fighter attacker, Fighter defender,
    Tactic attTactic, Tactic defTactic,
    double attackerStrikeModifier, int defenderChin,
  ) {
    double pwrMod = attTactic == Tactic.seekKnockout ? 1.4 : (attTactic == Tactic.keepDistance ? 0.7 : 1.0);
    // La defensa de "mantener distancia" bajó de 1,35 a 1,20. Medida la
    // matriz de planes de pelea entre dos peleadores idénticos, mantener
    // distancia ganaba a TODO (65%, 71%, 69%) y todo perdía contra ella. No
    // era un plan: era el botón correcto. Un plan de pelea que siempre acierta
    // no es una decisión.
    // Guardar la distancia vale lo que puedas imponerla.
    double defMod = defTactic == Tactic.keepDistance ? 1.08 + 0.24 * mandoDelPlan(defender, attacker, defTactic)
        : defTactic == Tactic.balanced ? 1.08
        : defTactic == Tactic.seekKnockout ? 0.88 : 1.0;

    // Ruido calibrado: suficiente varianza pero los mejores stats se notan.
    // Subido de 14 a 20 al aplanar la curva de dificultad (ver `hitChance`):
    // con tan poco ruido, la diferencia de nivel salía casi idéntica en todos
    // los intercambios y la pelea se decidía en el primer minuto.
    double strAtk = attacker.striking * attackerStrikeModifier * (attacker.currentStamina / 100) + rng.nextInt(14);
    double strDef = defender.striking * (defender.currentStamina / 100) * defMod
        * _formaDe(defender) + rng.nextInt(14);

    attacker.currentStamina -= (attTactic == Tactic.seekKnockout ? 5.0 : 2.5) * _roundFatigueMult;

    // Zona de bloqueo: diff pequeña = golpe parcialmente bloqueado
    final double strikeDiff = strAtk - strDef;
    // Probabilidad de conectar.
    //
    // Antes esto era un DOBLE filtro: `strAtk > strDef && rng < hitChance`, con
    // el suelo de hitChance en 15%. Como el `defMod` de la defensa equilibrada
    // es 1,08, en un duelo parejo el atacante ya perdía la comparación cuatro
    // de cada cinco veces, y encima tenía que superar la tirada. Resultado
    // medido: ~0,6 combos limpios a la cabeza POR PELEA, y los dos peleadores
    // terminaban los 15 minutos con 98 de 100 de vida. No es que hubiera pocos
    // KO: es que no se daban.
    //
    // Ahora la ventaja de stats decide CUÁNTO conectas, no SI conectas. Un
    // peleador claramente superior sigue dominando (la diferencia mueve la
    // probabilidad 2 puntos por cada punto de ventaja), pero dos peleadores
    // malos también se pegan, que es de lo que iba esto.
    //
    // El multiplicador estuvo en 2,0 y era demasiado: diez puntos de
    // diferencia de nivel daban 64% de acierto a uno y 22% al otro, casi el
    // triple, y eso se multiplicaba minuto a minuto con la iniciativa y con
    // el daño. Medido: un 70 contra un 80 ganaba 6 de cada 100 peleas. En
    // MMA real un favorito claro gana 2 de cada 3, no 94 de cada 100.
    // Con 1,1 el mejor sigue mandando con claridad pero el peor tiene su
    // oportunidad, que es lo que hace que la pelea se mire.
    //
    // El IQ entra aquí además de en la iniciativa. Antes solo servía para
    // decidir quién llevaba el ritmo, y medido valía lo mismo que nada: +12
    // puntos de IQ movían el resultado un 5%. Pero el IQ es exactamente esto:
    // ver el hueco antes de que se abra y no estar donde va el golpe. El que
    // lee mejor conecta más y le conectan menos, y eso pasa en cada
    // intercambio de la pelea, no solo cuando arranca el minuto.
    final double iqEdge = (attacker.fightIq - defender.fightIq) * 0.45;
    // En boxeo todo es golpeo, durante 36 minutos: la técnica manda más que en
    // la jaula, donde un mal intercambio se arregla con un derribo.
    // Con fintas: entra más lo tuyo y él se come el aire.
    final double finta = 3.5 * _delPlan(aHasInitiative, PlanDePelea.engano, attTactic) *
            _conQue(PlanDePelea.engano, attacker, defender) -
        2.5 * _delPlan(!aHasInitiative, PlanDePelea.engano, defTactic) * _conQue(PlanDePelea.engano, defender, attacker);
    final double hitChance = (55.0 + (strikeDiff + iqEdge) * (kick ? 1.4 : (boxeo ? 1.8 : 1.1)) + finta)
        .clamp(boxeo ? 12.0 : 20.0, 88.0);
    if (rng.nextInt(100) < hitChance.toInt()) {
      _updateMomentum(aHasInitiative);
      // UFC real: ~100-200 golpes por pelea, ~15-25 por minuto activo
      // Volumen por combo conectado. Calibrado contra las estadisticas
      // oficiales de UFC: ~75-90 golpes totales y ~45-55 significativos
      // por peleador en una pelea de tres asaltos.
      int numStrikes = 10 + rng.nextInt(attTactic == Tactic.seekKnockout ? 12 : 10);
      // Jabs de exploración (no daño, sí conteo)
      int extraJabs = 3 + rng.nextInt(6) + (2 * _delPlan(aHasInitiative, PlanDePelea.ritmo, attTactic)).round();

      // ── Narrativa de contestación: cuando hay gran ventaja de stats, el rival
      // no se queda quieto. Con ~40% de probabilidad lanza algo antes de recibir,
      // lo que hace la pelea parecer más disputada sin cambiar el resultado.
      // Solo aplica cuando el atacante domina claramente (ventaja > 10pts).
      final double ventajaAtk = strAtk - strDef;
      if (ventajaAtk > 5 && rng.nextInt(100) < 55) {
        // El defensor responde incluso cuando pierde el intercambio
        final double cosmDmg = (defender.power * 0.15).clamp(0.5, 8.0);
        attacker.currentHeadHealth -= cosmDmg;
        // El contragolpe puede hacer daño real: hasta 8 HP si la diferencia no es abismal
        attacker.currentHeadHealth = attacker.currentHeadHealth.clamp(0.5, 100.0);
        if (aHasInitiative) {
          strikesB += 1 + rng.nextInt(2);
          sigStrikesB += _enZona(false, rng.nextBool() ? 1 : 0);
          roundDamageB += cosmDmg;
        } else {
          strikesA += 1 + rng.nextInt(2);
          sigStrikesA += _enZona(true, rng.nextBool() ? 1 : 0);
          roundDamageA += cosmDmg;
        }
        // La narrativa de este intercambio será la del golpe del atacante igualmente,
        // pero el defensor habrá sumado stats y algo de daño, haciendo la pelea parecer contestada.
      }

      // Los jabs tambien puntuan como significativos cuando van a la cabeza:
      // en las estadisticas oficiales solo quedan fuera los golpes cortos de
      // clinch y suelo. Sin contarlos salian 36 significativos por pelea
      // frente a los 45-55 reales.
      //
      // Este recuento se hacía por duplicado, una vez para cada lado, y las
      // dos copias no coincidían: el mismo combo sumaba `numStrikes - 1`
      // significativos si lo lanzaba A y `numStrikes - 2` si lo lanzaba B.
      // Como A es siempre el jugador, las tarjetas de los jueces le venían
      // dadas. Ahora se calcula una sola vez y se reparte.
      final int sigAtacante =
          (numStrikes > 2 ? numStrikes - 1 : numStrikes) + (extraJabs * 3) ~/ 4;
      // El defensor responde con jabs rápidos y movimiento
      final int defResponse = 3 + rng.nextInt(8);
      final int sigDefensor = (defResponse ~/ 2).clamp(1, 5);

      if (aHasInitiative) {
        strikesA += numStrikes + extraJabs;
        sigStrikesA += sigAtacante;
        strikesB += defResponse;
        sigStrikesB += sigDefensor;
      } else {
        strikesB += numStrikes + extraJabs;
        sigStrikesB += sigAtacante;
        strikesA += defResponse;
        sigStrikesA += sigDefensor;
      }

      // En boxeo no hay patadas a la pierna: cabeza o cuerpo.
      // En full contact no se patea por debajo de la cintura.
      int target = rng.nextInt(_soloPunos || _suyo == Deporte.fullContact ? 80 : 100);
      final double aPorElla = _delPlan(aHasInitiative, PlanDePelea.barbilla, attTactic);
      if (aPorElla > 0 && target >= 55 && rng.nextDouble() < 0.45 * aPorElla) target = rng.nextInt(55);
      _enZona(aHasInitiative, sigAtacante, target < 55 ? 0 : (target < 80 ? 1 : 2));
      _enZona(!aHasInitiative, sigDefensor);

      // Daño por combo: rango 0.6–2.6 para que peleas duren y los stats importen menos por golpe
      // Limpieza del golpe: impacto limpio (diff alta) = más daño.
      // El suelo subió de 0,40 a 0,55 primero y de 0,55 a 0,72 después. El
      // motivo del segundo cambio es que esto castigaba dos veces al peor:
      // conecta menos a menudo (`hitChance` ya sale de la misma diferencia)
      // y encima cada golpe suyo pegaba casi la mitad. Los dos efectos se
      // multiplicaban y por eso una diferencia de diez puntos daba 86-14.
      // Ahora el peor pega algo más flojo, no la mitad.
      double cleannessMod = (strikeDiff / 30.0).clamp(0.72, 1.0);
      final double staminaDiff = attacker.currentStamina - defender.currentStamina;
      double freshnessMod = staminaDiff > 25 ? 1.12 : staminaDiff > 10 ? 1.05 : staminaDiff < -25 ? 0.88 : staminaDiff < -10 ? 0.94 : 1.0;
      double baseDmgMultiplier = (0.5 + rng.nextDouble() * 1.8) * cleannessMod * freshnessMod;
      // La forma de la noche entra también en la pegada: en una mala noche no
      // es solo que falles más, es que los golpes no llevan nada detrás.
      double damage = ((attacker.power * pwrMod * _formaDe(attacker))
              / defenderChin.toDouble()) *
          baseDmgMultiplier *
          numStrikes.toDouble();

      // Techo de daño. Antes era (power * pwrMod / 100) * 16, que dejaba a un
      // peleador de pegada 55 con un máximo de 8,8 de daño por combo... contra
      // un umbral de derribo de 17. Es decir: matemáticamente incapaz de
      // tumbar a nadie. Ahora hay un suelo fijo, así que cualquiera puede
      // conectar un golpazo, pero el pegador sigue muy por encima.
      // El techo iba de 6 (pegada 0) a 20 (pegada 100), y el daño bruto medio
      // de un combo a pegada 75 es 16,8: es decir, el techo recortaba la
      // mitad de los golpes y aplastaba justo la diferencia entre pegar duro
      // y no pegar. Medido: +12 de pegada no cambiaba el KO ni un punto
      // (10% con y sin). Ahora va de 4 a 30 y solo recorta lo excepcional.
      double maxSingleStrikeDamage = 4.0 + (attacker.power * pwrMod / 100.0) * 26.0;
      damage = damage.clamp(0, maxSingleStrikeDamage);

      if (attacker.hasPerk(Perk.manosDePiedra) && damage > 20) damage += 5;
      // Los guantes de boxeo (diez onzas, no cuatro) acolchan cada golpe.
      damage *= _guantes;
      if (aPorElla > 0 && target < 55) {
        damage *= 1 + 0.08 * aPorElla * _conQue(PlanDePelea.barbilla, attacker, defender);
      }

      if (aHasInitiative) {
        roundDamageA += damage;
      } else {
        roundDamageB += damage;
      }

      if (target < 55) {
        defender.currentHeadHealth -= damage;

        // Abrirse o no abrirse depende de la piel del que la recibe. Era un
        // 25% fijo para todo el mundo, y `injuryProneness` —que en este
        // proyecto funciona como RESISTENCIA, a más número más duro, tal y
        // como lo usa el manager— no aparecía en el motor de pelea por
        // ningún lado. Hay peleadores que se abren mirándolos y otros que
        // acaban limpios después de veinticinco minutos: eso es carácter, y
        // decide peleas por parada médica.
        // Centrado en 80 y no en 70: la resistencia tipica de la base de
        // datos ronda los 80, asi que centrarlo en 70 bajaba los cortes de
        // TODO el mundo y con ellos las paradas medicas. Medido: las
        // finalizaciones en UFA cayeron de un 18% a un 13%.
        final int probCorte = ((25 + (80 - defender.injuryProneness) * 0.45) * _guantes)
            .round()
            .clamp(boxeo ? 4 : 8, 45);
        final double castigada = (aHasInitiative ? senalesB : senalesA)?.masCortes ?? 1;
        if (damage > 12 && rng.nextInt(100) < probCorte * castigada) {
          return _inflictSpecificCut(attacker, defender, damage, numStrikes);
        }

        // Weight class: heavier fighters KO easier, lighter fighters absorb more punishment
        final double wcMod = _weightClassKOMod(defender.weightClass);

        if (defender.currentHeadHealth <= 0) {
          defender.currentHeadHealth = 0;
          if (aHasInitiative) {
            knockdownsA++;
          } else {
            knockdownsB++;
          }
          fightWinner = attacker;
          return _fraseDeKO(attacker, defender);
        }

        // ── DERRIBO: depende de los DOS peleadores ─────────────────────
        // Antes esto era `damage > (22 - stopThreshold) * wcMod`, un umbral
        // fijo de ~17 de daño. Con el techo de daño de entonces, un peleador
        // necesitaba más de 107 de pegada para alcanzarlo: el derribo seco era
        // imposible para todo el mundo y los KO solo salían por acumulación de
        // daño a la cabeza. Entre dos peleadores flojos, prácticamente nunca.
        //
        // Ahora es una probabilidad con tres ingredientes:
        //   · la pegada del que golpea contra la barbilla del que la recibe
        //   · lo tocado que ya esté el que la recibe
        //   · la clase de peso y el criterio del árbitro
        // Dos peleadores malos pueden noquearse, pero un pegador contra una
        // barbilla frágil lo hará muchísimo más a menudo.
        final double punch = (attacker.power * pwrMod) / defenderChin.toDouble();
        final double hurt =
            (1.0 - defender.currentHeadHealth / 100.0).clamp(0.0, 1.0);
        // El peso del arbitro se recorto a la mitad. Medido en peleas reales
        // de UFA: el justiciero daba 35% de KO y 55% de decisiones, el
        // permisivo 11% y 76%. Es decir, un sorteo sobre el que el jugador no
        // decide nada cambiaba el caracter de la pelea mas que la pegada o la
        // mandibula de los dos peleadores juntos. El estilo tiene que notarse,
        // no mandar.
        final double refMod = assignedReferee?.style == RefereeStyle.justiciero
            ? 1.12
            : (assignedReferee?.style == RefereeStyle.permisivo ? 0.93 : 1.0);

        // La TÁCTICA DEL QUE RECIBE, que antes no pintaba nada: el que sale a
        // buscar el KO pelea con la guardia abierta y se come el contragolpe;
        // el que mantiene distancia es mucho más difícil de encontrar; el que
        // va a por el derribo entra agachado y expuesto.
        final double defTacticMod = defTactic == Tactic.seekKnockout ? 1.30
            : defTactic == Tactic.keepDistance ? 0.72
            : defTactic == Tactic.takedownHeavy ? 1.12
            : 1.0;

        // Un peleador vaciado no aguanta el golpe igual
        final double gasMod =
            (1.0 + (100.0 - defender.currentStamina) / 90.0).clamp(1.0, 2.1);

        // El daño se acumula: los finales de pelea son más peligrosos
        final double roundMod = 1.0 + (currentRound - 1) * 0.10;

        // INSTINTO DE CADA UNO. Esto es lo que evita que la probabilidad de
        // finalizar sea la misma constante para todo el mundo: el que remata
        // sale de su historial, su perfil físico y su estilo; el que aguanta,
        // de su cabeza fría y su oficio.
        final double instinctMod = attacker.koInstinct / defender.finishResistance;

        // wcMod es multiplicador de umbral (pesado 0,72 = más fácil), así que
        // aquí se divide para conservar el mismo sentido.
        // El techo estaba en 55 y el multiplicador en 3,95, que venía de
        // cuando el daño por combo estaba limitado a 8,8. Con el daño actual
        // (~16 en un combo limpio) la cuenta da más de 60 antes de aplicar
        // nada más: es decir, saturaba en el tope en CUALQUIER golpe limpio a
        // la cabeza. Y una fórmula saturada ignora todo lo que lleva dentro,
        // que es justo la pegada del que golpea y la mandíbula del que la
        // recibe. Por eso +12 de pegada no movía el KO ni un punto.
        //
        // Con el multiplicador a 2,60 y el techo a 88, los valores normales
        // caen dentro del rango y la pegada vuelve a decidir.
        // Subido de 2,60 a 3,15 al quitar dados. Parte de las finalizaciones
        // salian de la cola de los dados por minuto: al reducirlos, los KO en
        // UFA cayeron del 18% al 12%. La solucion no es devolver los dados
        // —eso es justo lo que se queria quitar— sino subir el canal que SI
        // depende de los peleadores, donde la pegada y la mandibula mandan.
        final double kdChance = (damage * 3.15 * punch * (0.60 + hurt * 1.70)
                * defTacticMod * gasMod * instinctMod * roundMod * refMod / wcMod
                * _conFirma(attacker, (a) => a.esDePie)
                * (1 + 0.12 * intensidad)
                * (boxeo ? 0.7 : 1.0))
            .clamp(0.0, 88.0);

        if (rng.nextDouble() * 100 < kdChance) {
          if (aHasInitiative) {
            knockdownsA++;
          } else {
            knockdownsB++;
          }

          // ── EL CRITERIO DEL ÁRBITRO ─────────────────────────────────
          // El estilo inclina la parada; no la decide. Cuando el árbitro se
          // conectó por fin al motor, el "justiciero" paraba en CUALQUIER
          // derribo y el "permisivo" no paraba nunca: medido en dos
          // peleadores idénticos, 53% de KO con uno y 1% con el otro. O sea
          // que el sorteo del árbitro pesaba más que los dos peleadores
          // juntos. Ahora mueve el umbral unos puntos y ya está.
          final int sesgoArbitro =
              assignedReferee?.style == RefereeStyle.justiciero ? 11
              : assignedReferee?.style == RefereeStyle.permisivo ? -7
              : 0;

          // La mandíbula entra aquí además de restar daño. Antes solo dividía
          // el daño recibido, y medido no cambiaba nada: +12 de mandíbula
          // dejaba los KO en contra exactamente igual. Pero una buena
          // mandíbula no es solo encajar: es que te tumben y estar lúcido
          // para agarrarse, girar y sobrevivir al minuto. Eso es justo lo que
          // decide si el árbitro para o no.
          final double aguante = (defenderChin - 75) / 2.2;

          // ¿Ha quedado incapaz de defenderse? Ese, y no un conteo, es el
          // criterio de parada en MMA.
          if (boxeo) return _cuentaDeBoxeo(attacker, defender, hurt, aguante, sesgoArbitro);

          final bool indefenso = defender.currentHeadHealth <= 15
              || rng.nextInt(100) < (18 + hurt * 45 + sesgoArbitro - aguante);
          if (indefenso) {
            fightWinner = attacker;
            armaDelFinal = _armaDePie(attacker);
            if (assignedReferee?.style == RefereeStyle.justiciero) {
              return "TKO! ${attacker.name} conecta un golpe demoledor y "
                  "${defender.name} se desploma. El árbitro no se lo piensa: "
                  "se tira encima y para la pelea al instante. TKO!";
            }
            return "TKO! ${attacker.name} derriba a ${defender.name}, se lanza "
                "encima y descarga sin respuesta. El árbitro se tira a pararlo. TKO!";
          }

          // ── ESTO ES MMA, NO BOXEO ──────────────────────────────────────
          // Aquí no hay conteo de protección ni el rival "se levanta y la
          // pelea continua": el que tumba se va al suelo detrás de él a
          // rematar. Antes el derribo devolvía a los dos de pie, que es
          // exactamente lo que pasa en boxeo y nunca en MMA.
          final int pos = rng.nextInt(100);
          currentState = pos < 45
              ? FightState.groundMount
              : (pos < 80 ? FightState.groundSideControl : FightState.groundGuard);
          isFightOnGround = true;
          // `aHasInitiative` no se toca: el que ha derribado queda arriba.
          final String posTxt = currentState == FightState.groundMount
              ? "monta encima"
              : currentState == FightState.groundSideControl
                  ? "cae en control lateral"
                  : "entra en su guardia";
          return "GOLPAZO! ${attacker.name} manda a ${defender.name} a la lona "
              "y SE LANZA ENCIMA: $posTxt y busca el remate en el suelo.";
        }

        return _getHeadStrikeSentence(attacker.name, defender.name, numStrikes);

      } else if (target < 80) {
        damage *= _conFirma(attacker, (a) => a == ArmaDeFinal.higado);
        defender.currentBodyHealth -= damage;
        defender.currentStamina -= (damage * 0.9);

        if (defender.currentBodyHealth <= 0) {
          fightWinner = attacker;
          armaDelFinal = ArmaDeFinal.higado;
          if (_dice('ko.higado', attacker, defender) case final String f) return f;
          return "TKO! ${attacker.name} entierra su espinilla en el higado de "
              "${defender.name}. Se retuerce de dolor. TKO por golpe al cuerpo!";
        }
        return _getBodyStrikeSentence(attacker.name, defender.name, numStrikes);

      } else {
        damage *= _conFirma(attacker, (a) => a == ArmaDeFinal.patadaBaja);
        defender.currentLegHealth -= damage;
        defender.takedownDefense = (defender.takedownDefense - 2).clamp(1, 100);

        if (defender.currentLegHealth <= 0) {
          fightWinner = attacker;
          armaDelFinal = ArmaDeFinal.patadaBaja;
          if (_dice('ko.patadaBaja', attacker, defender) case final String f) return f;
          return "TKO! ${attacker.name} conecta otra patada baja demoledora. "
              "La pierna de ${defender.name} cede. TKO por leg kicks!";
        }
        return _getLegStrikeSentence(attacker.name, defender.name);
      }

    } else {
      _updateMomentum(!aHasInitiative); // Defender wins this exchange
      defender.currentStamina -= 1.0;

      // Golpes defensivos y de exploración: el defensor puntúa con jabs y movimiento
      int incidentalHits = 4 + rng.nextInt(6); // Más volumen aunque no haga daño
      int attackerJabs = 2 + rng.nextInt(5);    // El atacante también lanza golpes de exploración
      if (aHasInitiative) {
        strikesB += incidentalHits;
        sigStrikesB += _enZona(false, 1 + rng.nextInt(3)); // 1-3 sig strikes del defensor al moverse
        strikesA += attackerJabs;
        sigStrikesA += _enZona(true, rng.nextInt(2)); // 0-1 para el atacante que falla
      } else {
        strikesA += incidentalHits;
        sigStrikesA += _enZona(true, 1 + rng.nextInt(3));
        strikesB += attackerJabs;
        sigStrikesB += _enZona(false, rng.nextInt(2));
      }

      double ventaja = strDef - strAtk;
      // Contragolpe activa desde ventaja=5 — cualquier defensor puede responder
      if (ventaja > 5) {
        double counterChance = (ventaja / 50.0).clamp(0.10, 0.70);
        if (rng.nextDouble() < counterChance) {
          // Counter proporcional a la ventaja defensiva
          double counterDmg = (defender.power.toDouble() / attacker.chin.toDouble()) * (0.8 + rng.nextDouble() * 3.5);

          if (defender.hasPerk(Perk.reflexosDeVibora)) counterDmg *= 1.25;

          attacker.currentHeadHealth -= counterDmg;
          if (!aHasInitiative) {
            strikesA++; sigStrikesA += _enZona(true, 1); roundDamageA += counterDmg;
          } else {
            strikesB++; sigStrikesB += _enZona(false, 1); roundDamageB += counterDmg;
          }

          if (attacker.currentHeadHealth <= 0) {
            attacker.currentHeadHealth = 0;
            fightWinner = defender;
            // En muay thai y en lethwei, quien espera lo hace con el codo.
            armaDelFinal = _conCodos ? ArmaDeFinal.codo : ArmaDeFinal.cruzado;
            if (_dice('contrako', attacker, defender) case final String f) return f;
            return "KO! ${attacker.name} lanza un ataque y se come un contragolpe fulminante de "
                "${defender.name}. CAE FULMINADO! KO!";
          }

          if (_dice('contra', attacker, defender) case final String f) return f;
          return "${attacker.name} lanza un ataque predicible. ${defender.name} esquiva "
              "y conecta un contragolpe directo al rostro.";
        }
      }

      if (_dice(attTactic == Tactic.keepDistance ? 'estudio' : 'falla', attacker, defender) case final String f) return f;
      final List<String> missEvents = narrativa('miss')
          .map((f) => tf2(f, attacker.name, defender.name))
          .toList();
      if (attTactic == Tactic.keepDistance) {
        return "Ambos peleadores rebotan midiendo la distancia. El defensor puntea para mantener el rango.";
      }
      return missEvents[rng.nextInt(missEvents.length)];
    }
  }

  // ================================================================
  // SISTEMA DE CORTES ESPECÍFICOS
  // ================================================================
  String _inflictSpecificCut(Fighter attacker, Fighter defender, double damage, int numStrikes) {
    // Siempre en español: de aquí sale lo que hace el corte (la vista, la
    // respiración), y se traduce al pintarse.
    const List<String> possibleCuts = ['ceja izquierda', 'ceja derecha', 'nariz', 'mejilla', 'frente'];
    final Senales? suyas = aHasInitiative ? senalesB : senalesA;
    String cutLocation = _dondeSeCorta(possibleCuts, suyas);

    bool isAttackerA = aHasInitiative;
    (isAttackerA ? todosLosCortesB : todosLosCortesA).add(cutLocation);

    if (isAttackerA) {
      cutsB.add(cutLocation);
      isBleedingB = true;
      if (cutLocation.contains('ceja')) visionImpairedB = true;
      if (cutLocation.contains('nariz')) breathingImpairedB = true;
    } else {
      cutsA.add(cutLocation);
      isBleedingA = true;
      if (cutLocation.contains('ceja')) visionImpairedA = true;
      if (cutLocation.contains('nariz')) breathingImpairedA = true;
    }

    defender.currentHeadHealth -= damage;

    String consequence = "";
    if (cutLocation.contains('ceja')) {
      consequence = "La sangre le entra en los ojos y le nubla la vista.";
    } else if (cutLocation.contains('nariz')) {
      consequence = "La nariz rota le dificulta respirar y el cardio lo nota.";
    } else if (cutLocation.contains('mejilla')) {
      consequence = "La mejilla hinchada reduce su campo visual.";
    } else {
      consequence = "La sangre cae copiosamente.";
    }

    if (isAttackerA && cutsB.length >= 2) {
      double stopChance = assignedReferee?.style == RefereeStyle.justiciero ? 0.6
          : (assignedReferee?.style == RefereeStyle.permisivo ? 0.1 : 0.3);
      if (rng.nextDouble() < stopChance) {
        fightWinner = attacker;
        return "MEDICO DETIENE la pelea. ${defender.name} sangra profusamente de la $cutLocation. "
            "$consequence El árbitro llama al medico que detiene el combate. PARADA MEDICA!";
      }
    } else if (!isAttackerA && cutsA.length >= 2) {
      double stopChance = assignedReferee?.style == RefereeStyle.justiciero ? 0.6
          : (assignedReferee?.style == RefereeStyle.permisivo ? 0.1 : 0.3);
      if (rng.nextDouble() < stopChance) {
        fightWinner = attacker;
        return "MEDICO DETIENE la pelea. ${defender.name} sangra de la $cutLocation. "
            "$consequence Parada médica ordenada. ¡PARADA MÉDICA!";
      }
    }

    if (aHasInitiative) { roundDamageA += damage; } else { roundDamageB += damage; }

    // El remate, con su frase: un hueco detrás de otro no se sabría partir al traducir.
    final bool conCodo = _suyo == null || _conCodos;
    final String otraVez = _esLaDeSiempre(cutLocation, suyas) ? '\nEs la ceja de siempre: iban a por ella.' : '';
    return conCodo && rng.nextBool()
        ? "${attacker.name} abre un corte en la $cutLocation de ${defender.name}. $consequence El codazo fue perfecto.$otraVez"
        : "${attacker.name} abre un corte en la $cutLocation de ${defender.name}. $consequence El golpe rasgó la piel.$otraVez";
  }

  // ================================================================
  // PROYECCIONES (sanda): se tumba al otro y los dos se levantan.
  // ================================================================
  String _proyeccion(Fighter at, Fighter def, Tactic attTactic, Tactic defTactic, double mod, int defChin) {
    final double entra = at.grappling * (at.currentStamina / 100) * _formaDe(at) + rng.nextInt(34);
    final double aguanta = def.takedownDefense * (def.currentStamina / 100) * _formaDe(def) + rng.nextInt(34) + 4;
    at.currentStamina -= 4.0 * _roundFatigueMult;
    def.currentStamina -= 2.5 * _roundFatigueMult;
    final bool deA = aHasInitiative;
    deA ? derribosIntentadosA++ : derribosIntentadosB++;
    if (entra > aguanta) {
      _updateMomentum(deA);
      if (deA) {
        takedownsA++;
        roundControlA += 1;
      } else {
        takedownsB++;
        roundControlB += 1;
      }
      return _dice('proyeccion', at, def) ?? "${at.name} proyecta a ${def.name}. Los dos de pie.";
    }
    final String fallo = _dice('proyeccion.no', at, def) ?? "${def.name} no se deja proyectar.";
    return '$fallo ${_executeStriking(at, def, attTactic, defTactic, mod, defChin)}';
  }

  // ================================================================
  // DERRIBOS
  // ================================================================
  String _executeTakedown(
    Fighter attacker, Fighter defender,
    Tactic attTactic, Tactic defTactic,
    double attackerStrikeModifier, int defenderChin,
  ) {
    // Ruido reducido también en derribos para mayor realismo
    // Ruido alto: derribos más impredecibles con stats similares
    double tkdAtk = attacker.grappling * (attacker.currentStamina / 100)
        * _formaDe(attacker) + rng.nextInt(34);
    double tkdDef = defender.takedownDefense * (defender.currentStamina / 100)
        * (defender.currentLegHealth / 100) * _formaDe(defender) + rng.nextInt(34);

    // ── EL TRIÁNGULO DE LOS PLANES DE PELEA ────────────────────────────
    // Aquí estaba el motivo de que mantener distancia fuera invencible: le
    // daba +10 a la defensa del derribo ADEMÁS de la mejor defensa de pie.
    // Era buena contra todo y no tenía a quién perder.
    //
    // Ahora es al revés, y además es lo que se ve en una jaula: el que pelea
    // hacia atrás va con el peso en el pie de atrás y no puede plantarse a
    // hacer el sprawl. El que retrocede en línea recta acaba en el suelo.
    // Con esto el triángulo se cierra:
    //
    //   · mantener distancia gana al que busca el KO (lo contragolpea)
    //   · buscar el derribo gana al que mantiene distancia (lo caza atrás)
    //   · buscar el KO gana al que busca el derribo (lo espera al entrar)
    //   · equilibrado no gana ni pierde por plan: es la apuesta segura
    if (defTactic == Tactic.keepDistance) tkdDef -= 18;
    if (defTactic == Tactic.takedownHeavy) tkdDef += 6; // ya está pensando en lucha
    // El que sale con el plan de llevarla al suelo entra mejor: ha preparado
    // la entrada toda la semana. Sin esto, elegir el derribo solo servía para
    // intentarlo más veces, no para conseguirlo, y era el peor plan del juego.
    if (attTactic == Tactic.takedownHeavy) tkdAtk += 9;

    attacker.currentStamina -= 5.0 * _roundFatigueMult;
    defender.currentStamina -= 3.0 * _roundFatigueMult;

    // En un ring no hay jaula contra la que empujar para terminar el derribo.
    if (reglas.ring) tkdDef += 4;

    if (aHasInitiative) {
      derribosIntentadosA++;
    } else {
      derribosIntentadosB++;
    }
    if (tkdAtk > tkdDef + 15) {
      _updateMomentum(aHasInitiative);
      currentState = FightState.groundSideControl;
      _groundStaleMinutes = 0;
      if (aHasInitiative) { takedownsA++; roundControlA += 5; }
      else                { takedownsB++; roundControlB += 5; }
      final List<String> tkdEvents = narrativa('takedown')
          .map((f) => tf2(f, attacker.name, defender.name))
          .toList();
      return tkdEvents[rng.nextInt(tkdEvents.length)];
    } else if (tkdAtk > tkdDef) {
      currentState = FightState.groundGuard;
      _groundStaleMinutes = 0;
      if (aHasInitiative) { takedownsA++; roundControlA += 3; }
      else                { takedownsB++; roundControlB += 3; }
      return "${attacker.name} agarra la pierna de ${defender.name} "
          "y tras un forcejeo lo lleva a la lona.";
    } else if (tkdAtk > tkdDef - 10) {
      _cadenaDeIntentos();
      currentState = FightState.clinch;
      return "${attacker.name} dispara el derribo. ${defender.name} defiende "
          "y terminan en el clinch contra la reja.";
    } else {
      _cadenaDeIntentos();
      // El que ha salido a buscar el KO está esperando justo esto: ve el
      // cambio de nivel y suelta el rodillazo o el uppercut. Es el lado del
      // triángulo que faltaba —buscar el KO castiga al que busca el derribo—
      // y es de las imágenes más repetidas del deporte.
      // Donde se permiten rodillazos al suelo, el que dispara y se queda a medias
      // se come más rodillas.
      final int castigo = (defTactic == Tactic.seekKnockout ? 45
          : defTactic == Tactic.keepDistance ? 10
          : 15) + (reglas.golpesAlSuelo ? 12 : 0);
      if (rng.nextInt(100) < castigo) {
        attacker.currentHeadHealth -= (defender.power / 2);
        if (!aHasInitiative) { sigStrikesA += _enZona(true, 1); } else { sigStrikesB += _enZona(false, 1); }

        if (attacker.currentHeadHealth <= 0) {
          attacker.currentHeadHealth = 0;
          fightWinner = defender;
          armaDelFinal = ArmaDeFinal.rodilla;
          return "KO! ${attacker.name} intenta un derribo y se come un rodillazo demoledor "
              "de ${defender.name}. Cae fulminado. KO!";
        }
        return "${attacker.name} intenta un derribo telegrafiado y se come "
            "un rodillazo de ${defender.name}. Ambos siguen de pie.";
      }
      _updateMomentum(!aHasInitiative);
      // Un derribo defendido con sprawl no consume el minuto entero: en el MMA
      // real la pelea vuelve al centro y se sigue golpeando. Cuando esta rama
      // devolvía solo texto, cada intento fallido borraba un minuto de golpeo,
      // y por eso subir la frecuencia de derribos hundía el volumen de golpes
      // y los KO a la vez. Ahora el resto del minuto se pelea de pie.
      final String intercambio = _executeStriking(
          attacker, defender, attTactic, defTactic,
          attackerStrikeModifier, defenderChin);
      return "${attacker.name} intenta llevar la pelea al suelo, pero "
          "${defender.name} hace un sprawl y volvemos al centro. $intercambio";
    }
  }

  // ================================================================
  // 2. LÓGICA DE CLINCH
  // ================================================================
  String _handleClinch(
    Fighter fA, Tactic tA, double fatA,
    Fighter fB, Tactic tB, double fatB,
    int chinA, int chinB,
  ) {
    // Clinch varianza: más impredecible
    double grapA = fA.grappling * fatA * _formaDe(fA) + rng.nextInt(32);
    double grapB = fB.grappling * fatB * _formaDe(fB) + rng.nextInt(32);

    bool aDominates = grapA >= grapB;
    Fighter dominator = aDominates ? fA : fB;
    Fighter dominated = aDominates ? fB : fA;
    int defChin = aDominates ? chinB : chinA;

    dominator.currentStamina -= 3.0;
    dominated.currentStamina -= 5.0;

    if (aDominates) { controlTimeA++; roundControlA += 2; }
    else            { controlTimeB++; roundControlB += 2; }

    int action = rng.nextInt(100);

    // Lo que quiere cada uno agarrados.
    final Tactic suTactica = aDominates ? tA : tB, laOtra = aDominates ? tB : tA;
    String deAbajo = '';
    if (_suyo == null) {
      // El que quiere distancia intenta soltarse; al que manda le cuesta menos.
      if (suTactica == Tactic.keepDistance && _logra(dominator, dominated, suTactica, 55)) {
        currentState = FightState.standing;
        return "${dominator.name} suelta el agarre y vuelve a su distancia.";
      }
      if (laOtra == Tactic.keepDistance && _logra(dominated, dominator, laOtra, 30)) {
        currentState = FightState.standing;
        return "${dominated.name} se zafa del agarre y vuelve a su distancia.";
      }
      if (suTactica == Tactic.takedownHeavy && action >= 35 && action < 70 && _logra(dominator, dominated, suTactica, 50)) action = 99;
      final PlanDePelea? abajo = aDominates ? planA : planB;
      if (abajo == PlanDePelea.derribo || abajo == PlanDePelea.sumision) {
        final double peso = _delPlan(aDominates, abajo!, suTactica);
        if (action >= 35 && action < 70 && rng.nextDouble() < 0.28 * peso * _conQue(abajo, dominator, dominated)) action = 99;
      }
      if (suTactica == Tactic.seekKnockout && action >= 70 && _logra(dominator, dominated, suTactica, 50)) action = 50;
      if (laOtra == Tactic.takedownHeavy && action >= 35 && _logra(dominated, dominator, laOtra, 40)) {
        aDominates ? derribosIntentadosB++ : derribosIntentadosA++;
        dominated.currentStamina -= 2.0;
        deAbajo = "\n${dominated.name} intenta tirarle desde el agarre, sin premio.";
      }
    }

    if (action < 25) {
      currentState = FightState.standing;
      return "${dominated.name} se separa con fuerza y vuelve al centro.";
    } else if (action < 35) {
      currentState = FightState.standing;
      return refWarnings[rng.nextInt(refWarnings.length)] + traducir(" Los separan.");
    } else if (action < 70) {
      double clinchDmg = (dominator.power.toDouble() / defChin.toDouble())
          * (3.0 + rng.nextDouble() * 5.0);
      dominated.currentHeadHealth -= clinchDmg;
      dominated.currentBodyHealth -= (clinchDmg / 2);

      if (aDominates) { 
        strikesA += 11 + rng.nextInt(8); sigStrikesA += _enZona(true, 4) + _enZona(true, 4, 1); roundDamageA += clinchDmg;
        strikesB += 4 + rng.nextInt(5); // Dominado conecta golpes cortos defensivos
      } else { 
        strikesB += 11 + rng.nextInt(8); sigStrikesB += _enZona(false, 4) + _enZona(false, 4, 1); roundDamageB += clinchDmg;
        strikesA += 4 + rng.nextInt(5); // Dominado conecta golpes cortos defensivos
      }

      if (dominated.currentHeadHealth <= 0) {
        dominated.currentHeadHealth = 0;
        fightWinner = dominator;
        armaDelFinal = ArmaDeFinal.rodilla;
        return "TKO! ${dominator.name} castiga en el clinch con rodillazos devastadores. "
            "${dominated.name} no puede mas. TKO!";
      }

      final List<String> clinchEvents = narrativa('clinch')
          .map((f) => tf2(f, dominator.name, dominated.name))
          .toList();
      return clinchEvents[rng.nextInt(clinchEvents.length)] + deAbajo;
    } else {
      currentState = FightState.groundSideControl;
      aHasInitiative = aDominates;
      _groundStaleMinutes = 0;
      if (aDominates) {
        takedownsA++;
        derribosIntentadosA++;
      } else {
        takedownsB++;
        derribosIntentadosB++;
      }
      return "${dominator.name} usa un barrido de Judo desde el clinch y lanza "
          "a ${dominated.name} de espaldas al suelo.";
    }
  }

  // ================================================================
  // 3. LÓGICA DE SUELO
  // ================================================================
  String _handleGround(
    Fighter fA, Tactic tA, double fatA,
    Fighter fB, Tactic tB, double fatB,
    int chinA, int chinB,
  ) {
    Fighter top    = aHasInitiative ? fA : fB;
    Fighter bottom = aHasInitiative ? fB : fA;
    int topChin    = aHasInitiative ? chinA : chinB;
    int botChin    = aHasInitiative ? chinB : chinA;

    // PERK: Cinta Negra en BJJ
    double groundStaminaCostTop = top.hasPerk(Perk.cintaNegraEnBjj) ? 2.1 : 3.0;
    double groundStaminaCostBot = bottom.hasPerk(Perk.cintaNegraEnBjj) ? 3.15 : 4.5;

    // Ruido reducido en suelo también
    // Ground control varianza: escapar/mantener más abierto
    double ctrlTop   = top.grappling    * fatA + rng.nextInt(40);
    double defBottom = bottom.grappling * fatB + rng.nextInt(40);

    top.currentStamina    -= groundStaminaCostTop;
    bottom.currentStamina -= groundStaminaCostBot;

    // Lo que quiere cada uno en el suelo.
    final Tactic arriba = aHasInitiative ? tA : tB, debajo = aHasInitiative ? tB : tA;
    final bool quiereSalir = debajo == Tactic.keepDistance || debajo == Tactic.seekKnockout;
    // Cuanto más le saca, más fácil le sale lo que quiere.
    final double mandoArriba = mandoDelPlan(top, bottom, arriba), mandoAbajo = mandoDelPlan(bottom, top, debajo);

    if (defBottom > ctrlTop + (quiereSalir ? 15 - (20 * mandoAbajo).round() : 15)) {
      currentState = FightState.standing;
      _groundStaleMinutes = 0;
      return "${bottom.name} explota con las caderas y logra ponerse de pie.";
    } else if (defBottom > ctrlTop + (debajo == Tactic.takedownHeavy ? 5 - (10 * mandoAbajo).round() : 5)) {
      currentState = FightState.groundMount;
      aHasInitiative = !aHasInitiative;
      _groundStaleMinutes = 0;
      return "¡REVERSIÓN! ${bottom.name} hace un puente con las caderas "
          "y barre a ${top.name}, invirtiendo posiciones.";
    }

    int action = rng.nextInt(100);
    // Qué se hace desde arriba. El reparto es: 25% mejorar posición, luego
    // buscar la sumisión, y el resto castigar a golpes.
    //
    // Estuvo en 20 y salían 0,2 intentos de sumisión por pelea frente a los
    // ~0,6 reales, así que se subió a 42 (62 para un especialista). Eso lo
    // pasó al otro extremo: se buscaba la llave MÁS que el castigo, y como el
    // castigo desde arriba es la vía normal de acabar una pelea en el suelo,
    // contra un luchador salían tres sumisiones por cada KO. En el MMA real
    // es al revés —33% de KO contra 20% de sumisión— porque el suelo es sobre
    // todo control y codos, con la llave como amenaza de fondo.
    int subUrgency = top.submissions > 85 ? 36 : 23;
    // Quien quiere la pelea de pie no se queda encima.
    if (arriba == Tactic.keepDistance && _logra(top, bottom, arriba, 55)) {
      currentState = FightState.standing;
      _groundStaleMinutes = 0;
      return "${top.name} se levanta: quiere la pelea de pie, y deja que ${bottom.name} se ponga en guardia.";
    }
    // El del derribo busca mejorar la posición; el del KO, pegar desde arriba.
    final int pasar = arriba == Tactic.takedownHeavy ? 25 + (30 * mandoArriba).round() : (arriba == Tactic.seekKnockout ? 12 : 25);
    if (arriba == Tactic.seekKnockout) subUrgency = subUrgency ~/ 2;
    subUrgency += (16 * _delPlan(aHasInitiative, PlanDePelea.sumision, arriba)).round();

    if (action < pasar && currentState != FightState.groundBack) {
      _groundStaleMinutes = 0;
      if (currentState == FightState.groundGuard) {
        currentState = FightState.groundSideControl;
        return "${top.name} pasa la guardia de ${bottom.name} y consolida el Control Lateral.";
      } else if (currentState == FightState.groundSideControl) {
        currentState = FightState.groundMount;
        return "${top.name} logra la Montada Completa (Full Mount). Posición dominante.";
      } else if (currentState == FightState.groundMount) {
        currentState = FightState.groundBack;
        return "${bottom.name} intenta girarse y ${top.name} le toma la espalda con los ganchos.";
      }
    } else if (action < pasar + subUrgency) {
      return _executeSubmission(top, bottom, topChin, botChin);
    } else {
      return _executeGroundAndPound(top, bottom, botChin);
    }

    _groundStaleMinutes++;
    return "${top.name} mantiene un control asfixiante, minando la energia de ${bottom.name}.";
  }

  // ================================================================
  // SUMISIONES
  // ================================================================
  String _executeSubmission(Fighter top, Fighter bottom, int topChin, int botChin) {
    if (aHasInitiative) {
      subAttemptsA++;
    } else {
      subAttemptsB++;
    }

    // Ruido reducido: las sumisiones dependen más del sub stat real
    // Varianza alta en sumisiones: el underdog puede escapar de situaciones difíciles
    // El instinto también manda en el suelo: hay peleadores que cazan el
    // cuello en cuanto lo huelen y otros que solo controlan hasta la campana.
    double subAtk = top.submissions * (top.currentStamina / 100) * top.subInstinct
        * _formaDe(top) + rng.nextInt(38);
    double subDef = bottom.submissions * (bottom.currentStamina / 100)
        * bottom.finishResistance * _formaDe(bottom) + rng.nextInt(38);

    final double buscada = _delPlan(aHasInitiative, PlanDePelea.sumision, Tactic.balanced);
    if (buscada > 0) subAtk += 5 * buscada * _conQue(PlanDePelea.sumision, top, bottom);
    top.currentStamina -= 6.0;
    _groundStaleMinutes = 0;

    String subType = "";
    bool isChoke = false;
    if (currentState == FightState.groundBack) {
      subType = "Mata-Leon (Rear-Naked Choke)";
      isChoke = true;
    } else if (currentState == FightState.groundMount) {
      if (rng.nextBool()) {
        subType = "Triangulo de Brazo"; isChoke = true;
      } else {
        subType = "Armbar"; isChoke = false;
      }
    } else {
      if (rng.nextBool()) {
        subType = "Guillotina"; isChoke = true;
      } else {
        subType = "Kimura"; isChoke = false;
      }
    }
    // Su llave de firma, si la posición la permite: la busca antes que otra.
    final ArmaDeFinal? llaveFirma = firmaDe(top);
    if (llaveFirma != null && llaveFirma.esSumision) {
      final bool cabe = switch (llaveFirma) {
        ArmaDeFinal.mataleon => currentState == FightState.groundBack,
        ArmaDeFinal.triangulo || ArmaDeFinal.armbar => currentState == FightState.groundMount,
        _ => currentState != FightState.groundBack && currentState != FightState.groundMount,
      };
      if (cabe) {
        subType = switch (llaveFirma) {
          ArmaDeFinal.mataleon => "Mata-Leon (Rear-Naked Choke)",
          ArmaDeFinal.triangulo => "Triangulo de Brazo",
          ArmaDeFinal.armbar => "Armbar",
          ArmaDeFinal.guillotina => "Guillotina",
          _ => "Kimura",
        };
        isChoke = llaveFirma != ArmaDeFinal.armbar && llaveFirma != ArmaDeFinal.kimura;
      }
    }

    // ── ¿ENTRA LA LLAVE? ───────────────────────────────────────────────
    // Antes esto era un umbral fijo: si `subAtk` superaba a `subDef` por 15,
    // el rival tapeaba. El problema es que esos 15 puntos van sobre una
    // escala en la que la diferencia de nivel por sí sola ya vale 50, así
    // que contra un rival muy inferior el umbral se superaba SIEMPRE y no
    // fallaba ni un intento. Medido: el 88% de las peleas entre un 40 y un
    // 90 acababan en sumisión, y el 79% entre un 50 y un 85. Una paliza así
    // se resuelve a golpes, no atrapando el cuello ocho veces seguidas.
    //
    // Ahora es una probabilidad con techo. El que sabe más sigue entrando
    // mucho más a menudo, pero por bueno que sea nunca pasa del 52% en un
    // intento suelto: defenderse de una llave es de las cosas que mejor se
    // le dan hasta a un peleador superado.
    final double ventajaSub = subAtk - subDef;
    // Base y techo calibrados con 6.000 peleas de la base entre rivales de la
    // misma liga: con 19/42 salía un 11% de sumisiones y un 57% de decisiones;
    // con 33/52, un 18% y un 52% (UFC: 20% y 47%). El reparto de KO no cambia.
    final bool conSuLlave = llaveFirma != null && armaDeLaSumision(subType) == llaveFirma;
    final double probSub = (33.0 + ventajaSub * 0.45 + (conSuLlave ? 6 : 0)).clamp(2.0, conSuLlave ? 56.0 : 52.0);
    final bool entra = rng.nextDouble() * 100 < probSub;

    if (entra) armaDelFinal = armaDeLaSumision(subType);
    if (entra && ventajaSub > 30) {
      fightWinner = top;
      if (isChoke) {
        if (rng.nextBool()) {
          return "${top.name} entierra el $subType. ${bottom.name} resiste unos segundos "
              "pero QUEDA SIN SENTIDO. El árbitro detiene. Sumisión técnica!";
        } else {
          return "${top.name} encaja el $subType a la perfeccion. "
              "${bottom.name} TAPEA desesperadamente antes de dormirse. Sumisión por tap!";
        }
      } else {
        return "${top.name} encaja el $subType con palanca perfecta. "
            "${bottom.name} TAPEAAAAA antes de que el brazo ceda. Sumisión!";
      }
    } else if (entra) {
      fightWinner = top;
      if (isChoke) {
        return "${top.name} cierra el $subType con toda su fuerza. "
            "${bottom.name} se niega a tapear... QUEDA INCONSCIENTE! El árbitro para. Sumisión técnica!";
      } else {
        return "${top.name} aplica el $subType al limite. El ruido es seco. "
            "${bottom.name} TAPEA por el dolor insoportable. Sumisión!";
      }
    } else if (subAtk > subDef) {
      if (aHasInitiative) {
        roundDamageA += 2;
      } else {
        roundDamageB += 2;
      }
      return "Susto inmenso! ${top.name} intenta el $subType casi lo logra, "
          "pero ${bottom.name} defiende en el ultimo segundo.";
    } else {
      return "${top.name} busca la sumision de forma precipitada. "
          "${bottom.name} defiende comodamente.";
    }
  }

  // ================================================================
  // GROUND AND POUND
  // ================================================================
String _executeGroundAndPound(Fighter top, Fighter bottom, int botChin) {
    double gnpPwr = (currentState == FightState.groundMount ||
        currentState == FightState.groundBack) ? 1.5 : 1.0;
    // Con rodillazos al suelo, desde arriba se hace mucho más daño.
    if (reglas.golpesAlSuelo) gnpPwr *= 1.25;

    // El recuento estaba duplicado y las dos copias no coincidían: el mismo
    // castigo desde arriba sumaba 9-13 golpes significativos si lo repartía A
    // y 5-8 si lo repartía B. Como A es siempre el jugador, su hoja de
    // estadísticas y sus tarjetas salían infladas. Se calcula una vez y se
    // reparte, igual que en el golpeo de pie.
    final int gnpStrikes = 14 + rng.nextInt(9);
    final int gnpSig = 9 + rng.nextInt(5);
    // El que está debajo conecta golpes cortos para defenderse
    final int abajoStrikes = 5 + rng.nextInt(6);
    final int abajoSig = 1 + rng.nextInt(3);
    final bool enGuardia = currentState == FightState.groundGuard;

    if (aHasInitiative) {
      strikesA += gnpStrikes; sigStrikesA += _enZona(true, gnpSig - gnpSig ~/ 4) + _enZona(true, gnpSig ~/ 4, 1);
      if (enGuardia) { strikesB += abajoStrikes; sigStrikesB += _enZona(false, abajoSig); }
    } else {
      strikesB += gnpStrikes; sigStrikesB += _enZona(false, gnpSig - gnpSig ~/ 4) + _enZona(false, gnpSig ~/ 4, 1);
      if (enGuardia) { strikesA += abajoStrikes; sigStrikesA += _enZona(true, abajoSig); }
    }

    // Daño con varianza también en G&P
    double damage = ((top.power * gnpPwr) / botChin.toDouble())
        * (3.0 + rng.nextDouble() * 8.0);
    bottom.currentHeadHealth -= damage;
    top.currentStamina -= 4.0;
    _groundStaleMinutes = 0;

    if (aHasInitiative) {
      roundDamageA += damage;
    } else {
      roundDamageB += damage;
    }

    // PERK: Codo de Acero
    // Misma regla que de pie: la piel del de abajo decide. Los codos desde
    // arriba son la forma más habitual de abrir a alguien.
    int cutChance = (top.hasPerk(Perk.codoDeCero) ? 45 : 30) +
        ((80 - bottom.injuryProneness) * 0.45).round();
    cutChance = cutChance.clamp(10, 60);
    final Senales? suyas = aHasInitiative ? senalesB : senalesA;
    if (rng.nextInt(100) < cutChance * (suyas?.masCortes ?? 1)) {
      List<String> gnpCuts = ['frente', 'ceja izquierda', 'ceja derecha'];
      String cutLoc = _dondeSeCorta(gnpCuts, suyas);
      (aHasInitiative ? todosLosCortesB : todosLosCortesA).add(cutLoc);
      if (aHasInitiative) {
        cutsB.add(cutLoc);
        isBleedingB = true;
        if (cutLoc.contains('ceja')) visionImpairedB = true;
      } else {
        cutsA.add(cutLoc);
        isBleedingA = true;
        if (cutLoc.contains('ceja')) visionImpairedA = true;
      }
    }

    if (bottom.currentHeadHealth <= 0) {
      bottom.currentHeadHealth = 0;
      fightWinner = top;
      armaDelFinal = ArmaDeFinal.gnp;
      return "DESTRUCCION TOTAL! ${top.name} desata codos y punos desde arriba. "
          "${bottom.name} solo se cubre sin responder. El árbitro para. TKO!";
    }

    if (assignedReferee?.style == RefereeStyle.justiciero && damage > 15 && rng.nextInt(100) < 30) {
      fightWinner = top;
      armaDelFinal = ArmaDeFinal.gnp;
      return "TKO! El árbitro ${assignedReferee!.name} detiene ante el castigo "
          "excesivo de ${top.name} desde arriba. TKO!";
    }

    if (currentState == FightState.groundMount) {
      final List<String> mountEvents = narrativa('mount')
          .map((f) => tf2(f, top.name, bottom.name))
          .toList();
      return mountEvents[rng.nextInt(mountEvents.length)];
    } else if (currentState == FightState.groundBack) {
      final List<String> backEvents = narrativa('backControl')
          .map((f) => tf2(f, top.name, bottom.name))
          .toList();
      return backEvents[rng.nextInt(backEvents.length)];
    } else {
      final List<String> guardEvents = narrativa('guard')
          .map((f) => tf2(f, top.name, bottom.name))
          .toList();
      return guardEvents[rng.nextInt(guardEvents.length)];
    }
  }

  // ================================================================
  // HELPERS NARRATIVOS — MMA auténtico (no boxeo)
  // ================================================================


  /// Rellena los huecos `{at}` y `{def}` de una frase de narrativa.dart.
  ///
  /// No se puede usar la interpolación normal de Dart porque las frases
  /// viven en un mapa: `$at` se resolvería donde está escrito el literal,
  /// no aquí.
  String tf2(String frase, String at, String def) =>
      frase.replaceAll('{at}', at).replaceAll('{def}', def);

  /// Boxeo: el que cae tiene diez segundos para levantarse. Si no llega, KO;
  /// a la tercera caída del asalto, TKO. Si se levanta, sigue de pie y el
  /// otro tiene lo que queda de asalto para rematarle.
  String _cuentaDeBoxeo(Fighter attacker, Fighter defender, double hurt, double aguante, int sesgoArbitro) {
    final bool deA = identical(defender, _refA);
    final int caidas = deA ? ++_caidasAsaltoA : ++_caidasAsaltoB;
    // Se levanta casi siempre que no esté vacío: en boxeo se protege menos
    // que en MMA, pero el conteo da aire.
    final bool noLlega = defender.currentHeadHealth <= 12 ||
        rng.nextInt(100) < (8 + hurt * 38 + sesgoArbitro - aguante);
    if (noLlega && sinJueces && currentRound < maxRounds && !(deA ? _pidioTiempoA : _pidioTiempoB)) {
      deA ? _pidioTiempoA = true : _pidioTiempoB = true;
      defender.currentHeadHealth = min(100, max(24, defender.currentHeadHealth + 12));
      currentState = FightState.standing;
      isFightOnGround = false;
      return _dice('tiempo', attacker, defender) ??
          "A LA LONA! ${defender.name} no llega a la cuenta y su esquina pide los dos minutos. "
              "Vuelve. Ya no hay otra.";
    }
    if (noLlega) {
      fightWinner = attacker;
      armaDelFinal = _armaDePie(attacker);
      // La mitad de las veces se cuenta el golpe; la otra, la cuenta.
      return (rng.nextBool() ? _dice('ko.${armaDelFinal!.name}', attacker, defender) : null) ??
          _dice('nollega', attacker, defender) ??
          "KO! ${attacker.name} lo manda a la lona y ${defender.name} no llega a la cuenta de diez. KO!";
    }
    if (caidas >= 3) {
      fightWinner = attacker;
      armaDelFinal = _armaDePie(attacker);
      return _dice('tercera', attacker, defender) ??
          "TKO! Tercera caida de ${defender.name} en el asalto: el arbitro detiene la pelea. TKO!";
    }
    // Los ocho segundos de la cuenta protectora devuelven algo de aire.
    defender.currentHeadHealth = min(100, defender.currentHeadHealth + 4);
    currentState = FightState.standing;
    isFightOnGround = false;
    return _dice('cae', attacker, defender) ??
        "A LA LONA! ${attacker.name} tumba a ${defender.name}, que se levanta a la cuenta de ocho. "
        "Sigue la pelea.";
  }

  /// Lo que dice su deporte de esto (lib/voz_de_deporte.dart); null en MMA, que
  /// tiene lo suyo en narrativa.dart.
  String? _dice(String clave, Fighter at, Fighter def) => voz?.di(clave, [at.name, def.name]);

  String _getHeadStrikeSentence(String at, String def, int strikes) {
    if (voz?.di(strikes == 1 ? 'cabeza' : 'combo', [at, def]) case final String f) return f;
    final List<String> singles = narrativa('headSingle')
        .map((f) => tf2(f, at, def))
        .toList();
    final List<String> combos = narrativa('combo')
        .map((f) => tf2(f, at, def))
        .toList();
    return strikes == 1
        ? singles[rng.nextInt(singles.length)]
        : combos[rng.nextInt(combos.length)];
  }

  String _getBodyStrikeSentence(String at, String def, int strikes) {
    if (voz?.di('cuerpo', [at, def]) case final String f) return f;
    final List<String> body = narrativa('bodyStrike')
        .map((f) => tf2(f, at, def))
        .toList();
    return body[rng.nextInt(body.length)];
  }

  String _getLegStrikeSentence(String at, String def) {
    if (voz?.di('piernas', [at, def]) case final String f) return f;
    final List<String> legs = narrativa('legKick')
        .map((f) => tf2(f, at, def))
        .toList();
    return legs[rng.nextInt(legs.length)];
  }

  /// La frase del KO, con el arma con la que entra: la firma del que golpea
  /// casi la mitad de las veces. Las frases van en paralelo en los tres
  /// idiomas, así que el arma se lee de la versión en español.
  String _fraseDeKO(Fighter atacante, Fighter defensor) {
    final ArmaDeFinal arma = _armaDePie(atacante);
    if (_dice('ko.${arma.name}', atacante, defensor) case final String f) {
      armaDelFinal = arma;
      return f;
    }
    final List<String> kos = narrativa('ko');
    final List<String> es = narrativaIdioma('es', 'ko');
    final List<int> conEsa = [
      if (es.length == kos.length)
        for (int i = 0; i < es.length; i++)
          if (armaDeLaFrase(es[i]) == arma) i,
    ];
    final int i = conEsa.isNotEmpty
        ? conEsa[rng.nextInt(conEsa.length)]
        : rng.nextInt(kos.length);
    armaDelFinal = conEsa.isEmpty && es.length == kos.length ? armaDeLaFrase(es[i]) : arma;
    return tf2(kos[i], atacante.name, defensor.name);
  }

  // ================================================================
  // RELOJ, ESQUINA Y PUNTUACIÓN
  // ================================================================
  /// Lo que recupera un peleador en el minuto de descanso.
  ///
  /// Misma regla para los dos lados. La base sale del cardio —el que tiene
  /// el motor vuelve más entero al asalto siguiente— y encima se suma lo que
  /// aporte la esquina.
  void _recuperarEnElTaburete(Fighter f, int healBonus, int stamBonus) {
    // El veterano no pierde técnica en la jaula: pierde gasolina. Se recupera
    // peor en el taburete y por eso se le ve en el cuarto y el quinto asalto,
    // no en el primero.
    //
    // La técnica que se pierde con los años ya la descuenta `applyAgeDecline`
    // sobre las stats del peleador, así que aquí NO se vuelve a penalizar:
    // sería contar dos veces lo mismo. Esto es solo el depósito, que es un
    // eje distinto —y el único que tienen los rivales de la base de datos,
    // cuyas stats son una foto fija sin importar los años que tengan.
    final double veterania =
        f.age >= 34 ? (1.0 - (f.age - 33) * 0.055).clamp(0.62, 1.0) : 1.0;

    final int stam = ((12 + f.cardio * 0.12) * veterania).round() + stamBonus;
    final int heal = 3 + (f.cardio * 0.03).round() + healBonus;

    f.currentStamina    = (f.currentStamina + stam).clamp(0, 100);
    f.currentHeadHealth = (f.currentHeadHealth + heal).clamp(0, 100);
    f.currentBodyHealth = (f.currentBodyHealth + heal).clamp(0, 100);
    f.currentLegHealth  = (f.currentLegHealth + heal).clamp(0, 100);
  }

  void _advanceClock(Fighter fighterA, Fighter fighterB) {
    if (isFinished) return;

    _anotarMinuto();
    currentMinute++;
    if (currentMinute > minutosPorAsalto) {
      _scoreTheRound(fighterA, fighterB);
      _caidasAsaltoA = 0;
      _caidasAsaltoB = 0;

      currentMinute = 1;
      currentRound++;
      currentState = FightState.standing;
      isFightOnGround = false;
      _groundStaleMinutes = 0;
      // Lo que se dijo en la esquina valía para un asalto.
      _ajusteA = 1.0;
      _ajusteB = 1.0;
      _desgasteA = 0;
      _desgasteB = 0;
      consejoA = null;
      consejoB = null;

      // ── CHEQUEO MÉDICO AL FINAL DEL ROUND ──────────────────────────────
      // El médico revisaba SIEMPRE a A primero, y A es siempre el jugador.
      // Cuando los dos llegaban destrozados al final del asalto —que es justo
      // lo que pasa en las guerras— al jugador le paraban la pelea antes de
      // mirar siquiera al rival. Se veía en la matriz de planes: dos
      // peleadores idénticos saliendo los dos a por el KO daban 45%-55% en
      // vez de 50%-50%, porque ese plan produce muchos más cortes.
      //
      // Ahora se mira primero al que peor está, y si están igual decide el
      // azar, no el orden en el que están escritos en el código.
      final bool malA = cutsA.length >= 3 || fighterA.currentHeadHealth < 10;
      final bool malB = cutsB.length >= 3 || fighterB.currentHeadHealth < 10;

      if (malA || malB) {
        final double stopChance = assignedReferee?.style == RefereeStyle.justiciero ? 0.5
            : (assignedReferee?.style == RefereeStyle.permisivo ? 0.1 : 0.3);

        // ¿A quién revisa primero? Al que está peor: más cortes, y a igualdad
        // de cortes, el más castigado.
        bool primeroA;
        if (malA != malB) {
          primeroA = malA;
        } else if (cutsA.length != cutsB.length) {
          primeroA = cutsA.length > cutsB.length;
        } else if (fighterA.currentHeadHealth != fighterB.currentHeadHealth) {
          primeroA = fighterA.currentHeadHealth < fighterB.currentHeadHealth;
        } else {
          primeroA = rng.nextBool();
        }

        for (final revisaA in [primeroA, !primeroA]) {
          if (isFinished) break;
          if (revisaA && !malA) continue;
          if (!revisaA && !malB) continue;
          if (rng.nextDouble() >= stopChance) continue;

          fightWinner = revisaA ? fighterB : fighterA;
          matchResult = revisaA
              ? "PARADA MEDICA: El medico revisa los cortes de ${fighterA.name} "
                  "y determina que no puede continuar."
              : "PARADA MEDICA: El medico no permite que ${fighterB.name} continue.";
          isFinished = true;
          winMethod = "TKO (Cortes)";
          _generatePostFightStats(
              fighterA, fighterB, "Parada Médica al final del R${currentRound - 1}");
          return;
        }
      }

      if (isFinished) return;

      // ── EL TABURETE ────────────────────────────────────────────────────
      // Aquí estaba la mayor ventaja oculta del juego, y no aparecía en
      // ninguna estadística. El peleador A —que es SIEMPRE el jugador—
      // recuperaba +25 de aguante fijo entre asaltos, mientras que B
      // recuperaba una cantidad sacada de su ranking: +12 si no estaba
      // clasificado. Como el aguante multiplica el striking, la iniciativa,
      // el daño y la resistencia al derribo, esa diferencia se acumulaba
      // asalto a asalto.
      //
      // Medido en 500 peleas de un 70 contra otro 70: el jugador ganaba el
      // 70% y llegaba al final con 94 de aguante contra 80. Igualando solo
      // esto, el mismo duelo da 50/50 exacto. El motor era simétrico; el
      // sesgo estaba entero aquí.
      //
      // Ahora la regla es la misma para los dos y sale del cardio de cada
      // uno. La esquina sigue contando, pero como lo que es: un extra que
      // se paga —o que el rival tiene por ser quien es.
      final int healA = playerCorner?.healBonus ?? 0;
      final int stamA = playerCorner?.staminaBonus ?? 0;
      // La esquina del rival sale de su ranking: un campeón tiene detrás al
      // mejor cutman del mundo y un debutante a su entrenador del gimnasio.
      // Es el equivalente para la IA de lo que el jugador compra en la
      // tienda, en la misma escala (0 a 35).
      final int oppRank = fighterB.rank;
      // Un rival sin clasificar se queda en cero, igual que el jugador que
      // aún pelea con su hermano en la esquina: los dos parten del mismo
      // sitio y a partir de ahí cada uno mejora lo suyo.
      final int healB = oppRank == 0 ? 18 : oppRank <= 3 ? 14 : oppRank <= 8 ? 10 : oppRank <= 15 ? 5 : 0;
      final int stamB = oppRank == 0 ? 25 : oppRank <= 3 ? 20 : oppRank <= 8 ? 14 : oppRank <= 15 ? 7 : 0;

      _recuperarEnElTaburete(fighterA, healA, stamA);
      _recuperarEnElTaburete(fighterB, healB, stamB);

      // Una buena esquina cierra el corte; una mala lo deja abierto.
      if (isBleedingA && healA >= 15 && rng.nextBool()) {
        isBleedingA = false;
        visionImpairedA = false;
        breathingImpairedA = false;
        cutsA.clear();
      }
      if (isBleedingB && healB >= 15 && rng.nextBool()) {
        isBleedingB = false;
        visionImpairedB = false;
        breathingImpairedB = false;
        cutsB.clear();
      }

      if (currentRound > maxRounds && !isFinished) {
        isFinished = true;
        _calculateJudgesDecision(fighterA, fighterB);
      }
    }
  }

  /// Anota lo que hizo cada uno en el minuto que acaba de terminar.
  void _anotarMinuto() {
    _minutosA.add((roundDamageA - _minDanoA) * 1.30 +
        (sigStrikesA - _minSigA) * 1.25 +
        (takedownsA - _minTdA) * 9.0 +
        (roundControlA - _minCtrlA) * 0.45);
    _minutosB.add((roundDamageB - _minDanoB) * 1.30 +
        (sigStrikesB - _minSigB) * 1.25 +
        (takedownsB - _minTdB) * 9.0 +
        (roundControlB - _minCtrlB) * 0.45);
    _minDanoA = roundDamageA;
    _minDanoB = roundDamageB;
    _minSigA = sigStrikesA;
    _minSigB = sigStrikesB;
    _minTdA = takedownsA;
    _minTdB = takedownsB;
    _minCtrlA = roundControlA;
    _minCtrlB = roundControlB;
  }

  /// El asalto en el que acabó la pelea, si se cortó antes de la bocina: no
  /// se puntúa ni entra en [asaltos], pero el centro de pospelea lo enseña.
  ResumenAsalto? get asaltoSinTerminar {
    if (currentRound > maxRounds || (asaltos.isNotEmpty && asaltos.last.numero >= currentRound)) return null;
    final LadoAsalto a = _ladoDelAsalto(esA: true), b = _ladoDelAsalto(esA: false);
    // Parada entre asaltos: del siguiente no se llegó a pelear nada.
    if (a.golpes + b.golpes + a.derribos + b.derribos + a.caidas + b.caidas + a.sumisiones + b.sumisiones == 0) {
      return null;
    }
    return ResumenAsalto(numero: currentRound, a: a, b: b);
  }

  LadoAsalto _ladoDelAsalto({required bool esA}) {
    final List<double> propios = esA ? _minutosA : _minutosB;
    final List<double> ajenos = esA ? _minutosB : _minutosA;
    int minutos = 0;
    for (int i = 0; i < propios.length; i++) {
      if (propios[i] > ajenos[i] + 2) minutos++;
    }
    return LadoAsalto(
      dano: esA ? roundDamageA : roundDamageB,
      golpes: esA ? sigStrikesA - _prevSigA : sigStrikesB - _prevSigB,
      derribos: esA ? takedownsA - _prevTdA : takedownsB - _prevTdB,
      caidas: esA ? knockdownsA - _prevKdA : knockdownsB - _prevKdB,
      sumisiones: esA ? subAttemptsA - _prevSubA : subAttemptsB - _prevSubB,
      control: esA ? roundControlA : roundControlB,
      presion: esA ? roundPressureA : roundPressureB,
      ultimoMinuto: propios.isEmpty ? 0 : propios.last,
      minutos: minutos,
    );
  }

  void _scoreTheRound(Fighter fighterA, Fighter fighterB) {
    final resumen = ResumenAsalto(
      numero: currentRound,
      a: _ladoDelAsalto(esA: true),
      b: _ladoDelAsalto(esA: false),
      deduccionesA: _quitadosAsaltoA,
      deduccionesB: _quitadosAsaltoB,
    );
    asaltos.add(resumen);

    final List<int> thisRoundA = [];
    final List<int> thisRoundB = [];
    final int kdA = knockdownsA - _prevKdA, kdB = knockdownsB - _prevKdB;
    for (int j = 0; j < jueces.length; j++) {
      var (int notaA, int notaB) = jueces[j].puntuar(resumen, rng, sesgo: localia.toDouble());
      if (boxeo && (kdA > 0 || kdB > 0)) {
        // En boxeo cada caída quita un punto al que cae: 10-8 con una, 10-7
        // con dos. El asalto es del que más tumbó, o del que el juez veía.
        final bool deA = kdA != kdB ? kdA > kdB : notaA >= notaB;
        notaA = ((deA ? 10 : 9) - kdB).clamp(6, 10);
        notaB = ((deA ? 9 : 10) - kdA).clamp(6, 10);
      }
      final int pA = notaA - _quitadosAsaltoA;
      final int pB = notaB - _quitadosAsaltoB;
      thisRoundA.add(pA);
      thisRoundB.add(pB);
      judgeScoresA[j] += pA;
      judgeScoresB[j] += pB;
      totalScoreA += pA;
      totalScoreB += pB;
    }

    roundScoresA.add(thisRoundA);
    roundScoresB.add(thisRoundB);

    String card = "R$currentRound";
    for (int j = 0; j < jueces.length; j++) {
      card += " | ${jueces[j].apellido}: ${thisRoundA[j]}-${thisRoundB[j]}";
    }
    judgesScorecards.add(card);

    // 35% of each round's head damage becomes permanent wear reducing chin in subsequent rounds
    cumulativeHeadDmgA += roundDamageA * 0.35;
    cumulativeHeadDmgB += roundDamageB * 0.35;
    roundDamageA = 0; roundDamageB = 0;
    roundControlA = 0; roundControlB = 0;
    roundPressureA = 0; roundPressureB = 0;
    _prevSigA = sigStrikesA; _prevSigB = sigStrikesB;
    _prevKdA = knockdownsA;  _prevKdB = knockdownsB;
    _prevTdA = takedownsA;   _prevTdB = takedownsB;
    _prevSubA = subAttemptsA; _prevSubB = subAttemptsB;
    _minutosA.clear(); _minutosB.clear();
    _minDanoA = 0; _minDanoB = 0;
    _minCtrlA = 0; _minCtrlB = 0;
    _minSigA = sigStrikesA; _minSigB = sigStrikesB;
    _minTdA = takedownsA;   _minTdB = takedownsB;
    _quitadosAsaltoA = 0;   _quitadosAsaltoB = 0;
  }

  void _calculateJudgesDecision(Fighter fighterA, Fighter fighterB, {bool tecnica = false}) {
    int judgesForA = 0;
    int judgesForB = 0;
    int judgesDraw = 0;
    for (int j = 0; j < jueces.length; j++) {
      if (reglas.peleaCompleta) {
        // Pelea entera: cuenta lo que pasó en total, no quién se llevó más
        // asaltos. Cada juez lo ve con su criterio y su margen de error.
        double total = 0;
        for (final r in asaltos) {
          total += jueces[j].ventaja(r) - 1.6 * (r.deduccionesA - r.deduccionesB) * 10;
        }
        total += (rng.nextDouble() - 0.5) * jueces[j].error * 2 * sqrt(max(1, asaltos.length));
        if (total > 1) {
          judgesForA++;
        } else if (total < -1) {
          judgesForB++;
        } else {
          judgesDraw++;
        }
        continue;
      }
      if (judgeScoresA[j] > judgeScoresB[j]) {
        judgesForA++;
      } else if (judgeScoresB[j] > judgeScoresA[j]) {
        judgesForB++;
      } else {
        judgesDraw++;
      }
    }

    // A la manera de siempre no hay jueces: nadie cayó, nadie gana.
    var (bool? ganaA, String decisionType) = sinJueces
        ? (null, 'Empate: los dos de pie')
        : Veredicto(judgesForA, judgesForB, judgesDraw).leer(tecnica: tecnica);
    if (ganaA == null && sinEmpate) {
      ganaA = _desempate();
      decisionType = 'Decisión de desempate';
    }
    fightWinner = ganaA == null ? null : (ganaA ? fighterA : fighterB);
    _ganaAOficial = ganaA;
    _votoDeLaPrensa();
    winMethod = fightWinner == null ? "DRAW" : "DEC";
    detalleFinal = decisionType;
    _generatePostFightStats(fighterA, fighterB, decisionType);
  }

  /// Cuando no puede haber empate: manda la suma de las tarjetas; si también
  /// va igualada, lo que hizo cada uno; y si ni eso, a cara o cruz.
  bool _desempate() {
    double total = 0;
    for (int j = 0; j < judgeScoresA.length; j++) {
      total += judgeScoresA[j] - judgeScoresB[j];
    }
    if (total == 0) {
      for (final r in asaltos) {
        total += Juez.neutral.ventaja(r);
      }
    }
    return total == 0 ? rng.nextBool() : total > 0;
  }

  /// Cada periodista puntúa la pelea entera por su cuenta, como los medios que
  /// publican su tarjeta al acabar.
  void _votoDeLaPrensa() {
    for (int m = 0; m < medios; m++) {
      int totalA = 0, totalB = 0;
      for (final r in asaltos) {
        final (int a, int b) = Juez.neutral.puntuar(r, rng);
        totalA += a - r.deduccionesA;
        totalB += b - r.deduccionesB;
      }
      if (totalA > totalB) {
        prensaA++;
      } else if (totalB > totalA) {
        prensaB++;
      } else {
        prensaTablas++;
      }
    }
  }

  // ================================================================
  // FALTAS
  // ================================================================

  /// Cada minuto cada uno puede cometer una falta que el árbitro vea. Medido:
  /// punto quitado en un 1,6% de las peleas y descalificación en un 0,25%,
  /// como en las estadísticas de la UFC.
  String? _revisarFaltas(Fighter a, Tactic tacticaA, Fighter b, Tactic tacticaB) {
    final bool primeroA = rng.nextBool();
    for (final bool deA in [primeroA, !primeroA]) {
      final Fighter autor = deA ? a : b;
      final Tactic tactica = deA ? tacticaA : tacticaB;
      double p = _faltaBase * (1.75 - autor.discipline / 62).clamp(0.55, 1.6);
      if (tactica == Tactic.seekKnockout) p *= 1.25;
      if (autor.currentStamina < 35) p *= 1.4;
      if (assignedReferee?.style == RefereeStyle.estricto) p *= 1.3;
      if (deA) p *= 1 + vigilaA;
      if (rng.nextDouble() < p) return _sancionar(deA, a, b);
    }
    return null;
  }

  static const double _faltaBase = 0.012;

  /// Las faltas de cada deporte de ring, de la más a la menos corriente. Con
  /// guantes no hay dedo en el ojo, y en ninguno hay jaula. En lethwei el
  /// cabezazo vale; en muay thai, el codo y el agarre.
  static const Map<Deporte, List<TipoFalta>> kFaltasDeRing = {
    Deporte.boxeo: [TipoFalta.agarrar, TipoFalta.golpeBajo, TipoFalta.cabezazo, TipoFalta.nuca],
    Deporte.sinGuantes: [TipoFalta.golpeBajo, TipoFalta.cabezazo, TipoFalta.dedoEnOjo, TipoFalta.nuca],
    Deporte.kickboxing: [TipoFalta.agarrar, TipoFalta.golpeBajo, TipoFalta.codoIlegal, TipoFalta.nuca],
    Deporte.muayThai: [TipoFalta.golpeBajo, TipoFalta.agarrarCuerdas, TipoFalta.cabezazo],
    Deporte.lethwei: [TipoFalta.golpeBajo, TipoFalta.agarrarCuerdas, TipoFalta.nuca],
    Deporte.boxeoAmateur: [TipoFalta.agarrar, TipoFalta.golpeBajo, TipoFalta.cabezazo, TipoFalta.nuca],
    Deporte.muayAmateur: [TipoFalta.golpeBajo, TipoFalta.agarrarCuerdas, TipoFalta.cabezazo],
    Deporte.fullContact: [TipoFalta.golpeBajo, TipoFalta.agarrar, TipoFalta.nuca],
    Deporte.sanda: [TipoFalta.golpeBajo, TipoFalta.agarrar, TipoFalta.nuca],
  };

  TipoFalta _tipoDeFalta() {
    final int d = rng.nextInt(100);
    if (kFaltasDeRing[_suyo] case final List<TipoFalta> l) {
      return l[d < 42 ? 0 : d < 72 ? 1 : d < 90 ? min(2, l.length - 1) : l.length - 1];
    }
    return switch (currentState) {
      FightState.standing =>
        d < 55 ? TipoFalta.dedoEnOjo : (d < 90 ? TipoFalta.golpeBajo : TipoFalta.nuca),
      FightState.clinch =>
        d < 50 ? TipoFalta.agarrarJaula : (d < 75 ? TipoFalta.agarrarGuante : TipoFalta.golpeBajo),
      _ => d < 40 ? TipoFalta.nuca : (d < 70 ? TipoFalta.agarrarJaula : TipoFalta.rodillazoIlegal),
    };
  }

  String _sancionar(bool deA, Fighter a, Fighter b) {
    final TipoFalta tipo = _tipoDeFalta();
    final Fighter autor = deA ? a : b;
    final Fighter victima = deA ? b : a;
    final int previas = faltas.where((f) => f.deA == deA).length;
    final RefereeStyle? estilo = assignedReferee?.style;

    final bool noSigue = tipo.puedeDejarFuera &&
        rng.nextDouble() < (tipo == TipoFalta.rodillazoIlegal ? 0.07 : 0.02);
    if (noSigue && tipo.accidental) return pararPorFalta(tipo, autor, victima, a, b);

    final double flagrante = (tipo == TipoFalta.rodillazoIlegal ? 0.35 : 0.04) +
        (estilo == RefereeStyle.justiciero ? 0.08 : estilo == RefereeStyle.estricto ? 0.12 : 0);
    final double reincide = estilo == RefereeStyle.estricto
        ? 0.9
        : estilo == RefereeStyle.justiciero
        ? 0.75
        : (estilo == RefereeStyle.permisivo ? 0.3 : 0.55);

    final CastigoFalta castigo;
    if (noSigue || _quitados(deA) >= 2) {
      castigo = CastigoFalta.descalificacion;
    } else if (rng.nextDouble() < flagrante || (previas >= 1 && rng.nextDouble() < reincide)) {
      castigo = CastigoFalta.punto;
    } else {
      castigo = CastigoFalta.aviso;
    }
    faltas.add(Falta(asalto: currentRound, deA: deA, tipo: tipo, castigo: castigo));

    final String falta = "FALTA: ${tipo.nombre} de ${autor.name}.";
    if (castigo == CastigoFalta.descalificacion) {
      fightWinner = victima;
      isFinished = true;
      winMethod = 'DQ';
      detalleFinal = 'Descalificación';
      _generatePostFightStats(a, b, detalleFinal);
      return "$falta El árbitro no lo deja pasar: DESCALIFICACIÓN. ${victima.name} gana el combate.";
    }

    // El árbitro para el tiempo y el que ha recibido la falta se recupera.
    victima.currentStamina = (victima.currentStamina + 6).clamp(0, 100);
    if (tipo == TipoFalta.dedoEnOjo && rng.nextInt(100) < 30) {
      if (deA) {
        visionImpairedB = true;
      } else {
        visionImpairedA = true;
      }
    }

    if (castigo == CastigoFalta.punto) {
      if (deA) {
        _quitadosAsaltoA++;
      } else {
        _quitadosAsaltoB++;
      }
      return "$falta El árbitro para el combate y le quita un punto en las tres tarjetas.";
    }
    return "$falta El árbitro para el combate y le avisa: a la próxima, punto.";
  }

  /// Una falta sin querer deja a uno sin poder seguir. Si ya se han disputado
  /// bastantes asaltos deciden las tarjetas, contando el asalto a medias; si
  /// no, la pelea se queda sin resultado.
  String pararPorFalta(TipoFalta tipo, Fighter autor, Fighter victima, Fighter a, Fighter b) {
    faltas.add(Falta(asalto: currentRound, deA: identical(autor, a), tipo: tipo, castigo: CastigoFalta.aviso));
    final String falta = "FALTA: ${tipo.nombre} sin querer de ${autor.name}. ${victima.name} no puede seguir.";
    isFinished = true;
    if (currentRound - 1 >= (maxRounds >= 5 ? 3 : 2) || sinEmpate) {
      _anotarMinuto();
      _scoreTheRound(a, b);
      _calculateJudgesDecision(a, b, tecnica: true);
      return "$falta Se va a las tarjetas: decisión técnica.";
    }
    fightWinner = null;
    winMethod = 'NC';
    // Se guarda el porqué: antes la pantalla decía "combate detenido" y el
    // historial "NC", y el jugador no sabía qué había pasado.
    final int minimos = maxRounds >= 5 ? 3 : 2;
    detalleFinal = 'Sin resultado: ${tipo.nombre} sin querer de ${autor.name} en el asalto $currentRound';
    motivoSinResultado = '${victima.name} no pudo seguir tras un ${tipo.nombre} sin querer de '
        '${autor.name} en el asalto $currentRound. Como no se habían completado $minimos asaltos, '
        'el reglamento la deja sin resultado: no cuenta ni como victoria ni como derrota.';
    _generatePostFightStats(a, b, detalleFinal);
    return "$falta Aún no se han disputado los asaltos que exige el reglamento: combate sin resultado.";
  }

  void _generatePostFightStats(Fighter fA, Fighter fB, String decisionString) {
    String winnerName = fightWinner != null
        ? "VICTORIA DE ${fightWinner!.name.toUpperCase()}"
        : "EMPATE";

    String cutsSummary = "";
    if (cutsA.isNotEmpty) cutsSummary += "${fA.name}: ${cutsA.join(', ')}. ";
    if (cutsB.isNotEmpty) cutsSummary += "${fB.name}: ${cutsB.join(', ')}.";

    // Scorecard completa por juez — solo si fue a decisión
    final bool wentToDecision = (winMethod == 'DEC' || winMethod == 'DRAW');
    String scorecardBlock = "";
    if (wentToDecision) {
      for (int j = 0; j < jueces.length; j++) {
        String jWinner = judgeScoresA[j] > judgeScoresB[j]
            ? fA.name.split(' ').first
            : (judgeScoresB[j] > judgeScoresA[j] ? fB.name.split(' ').first : 'EMPATE');
        scorecardBlock += '${judgeNames[j]}: ${judgeScoresA[j]}-${judgeScoresB[j]} ($jWinner)\n';
      }
      // NO mostramos total acumulado — las tarjetas no son sumables entre sí
    }

    matchResult = """
$winnerName
Via: $decisionString

ESTADISTICAS OFICIALES:
[ ${fA.name} ] vs [ ${fB.name} ]
Golpes Totales:        $strikesA  --  $strikesB
Golpes Significativos: $sigStrikesA  --  $sigStrikesB
Derribos:              $takedownsA  --  $takedownsB
Intentos Sumisión:     $subAttemptsA  --  $subAttemptsB
Knockdowns:            $knockdownsA  --  $knockdownsB
Cortes Sufridos:       ${cutsA.length}  --  ${cutsB.length}
${cutsSummary.isNotEmpty ? '\nCORTES: $cutsSummary' : ''}
${wentToDecision ? 'TARJETAS OFICIALES DE LOS JUECES:\n' + scorecardBlock : '— Pelea finalizada antes de ir a las tarjetas —'}""";
  }

  // ================================================================
  // UTILIDAD PÚBLICA: generar informe del rival antes de la pelea
  // ================================================================
  static String generateScoutReport(Fighter opponent) {
    return ScoutReport(opponent).generateReport();
  }
}