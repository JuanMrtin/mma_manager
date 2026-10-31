import 'dart:math';
import 'fighter.dart';
import 'app_lang.dart';
import 'narrativa.dart';
import 'shop.dart';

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

    if (f.striking >= 80)       strengths.add("Striking de élite");
    else if (f.striking <= 55)  weaknesses.add("Striking deficiente");

    if (f.grappling >= 80)      strengths.add("Control y lucha dominante");
    else if (f.grappling <= 55) weaknesses.add("Lucha débil");

    if (f.submissions >= 80)    strengths.add("Especialista en sumisiones");
    else if (f.submissions <= 50) weaknesses.add("Sin amenaza real en sumisiones");

    if (f.takedownDefense >= 85) strengths.add("Defensa de derribo élite");
    else if (f.takedownDefense <= 55) weaknesses.add("Vulnerable a los derribos");

    if (f.power >= 85)          strengths.add("Poder de KO descomunal");
    else if (f.power <= 55)     weaknesses.add("Sin poder de KO real");

    if (f.cardio >= 85)         strengths.add("Motor de resistencia infinito");
    else if (f.cardio <= 55)    weaknesses.add("Se cansa rápido");

    if (f.chin >= 85)           strengths.add("Barbilla de granito");
    else if (f.chin <= 60)      weaknesses.add("Barbilla frágil — objetivo prioritario");

    if (f.fightIq >= 85)        strengths.add("IQ de pelea muy alto");
    else if (f.fightIq <= 55)   weaknesses.add("Predecible tácticamente");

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
  final Random rng = Random();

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

  // ----------------------------------------------------------------
  // ESTADÍSTICAS DETALLADAS
  // ----------------------------------------------------------------
  int strikesA = 0;      int strikesB = 0;
  int sigStrikesA = 0;   int sigStrikesB = 0;
  int takedownsA = 0;    int takedownsB = 0;
  int knockdownsA = 0;   int knockdownsB = 0;
  int controlTimeA = 0;  int controlTimeB = 0;
  int subAttemptsA = 0;  int subAttemptsB = 0;

  // ----------------------------------------------------------------
  // SISTEMA DE CORTES ESPECÍFICOS
  // ----------------------------------------------------------------
  List<String> cutsA = [];
  List<String> cutsB = [];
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

  // Jueces con nombre real — 3 jueces independientes
  static const List<String> judgeNames = ['Adelaide Bird', 'Dave Moretto', 'Glenn Trowley'];
  List<String> judgesScorecards = [];
  // Puntuación acumulada por juez [juez0, juez1, juez2]
  List<int> judgeScoresA = [0, 0, 0];
  List<int> judgeScoresB = [0, 0, 0];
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
  Fighter? _refA;

  /// La forma de esta noche del peleador que se le pase. Se guarda por
  /// identidad para que cualquier parte del motor —lucha, sumisiones, clinch—
  /// pueda consultarla sin arrastrar el dato por media docena de firmas.
  double _formaDe(Fighter f) => identical(f, _refA) ? _formaA : _formaB;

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
  double get _roundFatigueMult =>
      currentRound >= 5 ? 1.80 : currentRound >= 4 ? 1.55 : currentRound >= 3 ? 1.30 : currentRound >= 2 ? 1.12 : 1.0;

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

    // Se tira una sola vez, al primer minuto, y dura toda la pelea.
    if (!_formaTirada) {
      _refA = fighterA;
      _formaA = _tirarForma(fighterA);
      _formaB = _tirarForma(fighterB);
      _formaTirada = true;
    }

    isFightOnGround = (
      currentState == FightState.groundGuard ||
      currentState == FightState.groundSideControl ||
      currentState == FightState.groundMount ||
      currentState == FightState.groundBack
    );

    // Modificadores de moral
    double moraleModA = (fighterA.morale / 100).clamp(0.7, 1.0);
    double moraleModB = (fighterB.morale / 100).clamp(0.7, 1.0);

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

    if (isBleedingA) fighterA.currentStamina -= 0.5;
    if (isBleedingB) fighterB.currentStamina -= 0.5;
    if (breathingImpairedA) fighterA.currentStamina -= 0.8;
    if (breathingImpairedB) fighterB.currentStamina -= 0.8;

    // La forma de la noche entra aquí: multiplica lo que el peleador es capaz
    // de hacer de pie, igual que el ojo hinchado.
    double strikingModA = (visionImpairedA ? 0.75 : 1.0) * _formaA;
    double strikingModB = (visionImpairedB ? 0.75 : 1.0) * _formaB;

    // ── INICIATIVA: más peso en stats, menos ruido aleatorio ──
    // El ruido de 50 es demasiado para stats ~70. Reducimos a 30 y añadimos
    // más peso a las stats reales para que la superioridad se note.
    // Iniciativa: incluye grappling para que grapplers dominen el ritmo también
    double _bestOffenseA = (fighterA.striking * strikingModA > fighterA.grappling)
        ? fighterA.striking * strikingModA : fighterA.grappling.toDouble();
    double _bestOffenseB = (fighterB.striking * strikingModB > fighterB.grappling)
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
    double initA = (fighterA.fightIq * 0.35 + _bestOffenseA * 0.40 + fighterA.cardio * 0.25)
        * fatigueA * moraleModA * momBonusA + rng.nextInt(40);
    double initB = (fighterB.fightIq * 0.35 + _bestOffenseB * 0.40 + fighterB.cardio * 0.25)
        * fatigueB * moraleModB * momBonusB + rng.nextInt(40);
    aHasInitiative = initA > initB || (initA == initB && rng.nextBool());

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
        String timeInfo = "[R$currentRound | 0$currentMinute:00] ";
        _advanceClock(fighterA, fighterB);
        return "${timeInfo}El árbitro interrumpe: no hay acción en el suelo. Los pone de pie en el centro.";
      }
    }

    String narrative = "";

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
      return "$narrative\n\n*** FIN DEL COMBATE ***";
    }

    if (rng.nextInt(100) < 10) {
      if (roundDamageA + roundDamageB > 30) {
        narrative += "\n${crowdCheers[rng.nextInt(crowdCheers.length)]}";
      } else if (currentState == FightState.clinch || isFightOnGround) {
        narrative += "\n${crowdBoos[rng.nextInt(crowdBoos.length)]}";
      }
    }

    String timeInfo = "[R$currentRound | 0$currentMinute:00] ";
    _advanceClock(fighterA, fighterB);

    return timeInfo + narrative;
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
        if (fightWinner != fighterA) fighterA.takePermanentDamage(1);
        String method = narrative.contains("TKO") ? "TKO (R$currentRound, 0$currentMinute:00)"
            : "KO (R$currentRound, 0$currentMinute:00)";
        _generatePostFightStats(fighterA, fighterB, method);
        return true;
      }
    }

    if (narrative.contains("TAPEA") || narrative.contains("TAPEAAAAA")) {
      if (fightWinner != null) {
        isFinished = true;
        winMethod = "SUB";
        if (fightWinner != fighterA) fighterA.takePermanentDamage(2);
        _generatePostFightStats(fighterA, fighterB, "Sumisión por Tap (R$currentRound, 0$currentMinute:00)");
        return true;
      }
    }

    if (narrative.contains("INCONSCIENTE") || narrative.contains("QUEDA SIN SENTIDO")) {
      if (fightWinner != null) {
        isFinished = true;
        winMethod = "SUB";
        if (fightWinner != fighterA) fighterA.takePermanentDamage(1);
        _generatePostFightStats(fighterA, fighterB, "Sumisión Técnica (R$currentRound, 0$currentMinute:00)");
        return true;
      }
    }

    if (narrative.contains("PARADA MEDICA") || narrative.contains("MEDICO DETIENE")) {
      if (fightWinner != null) {
        isFinished = true;
        winMethod = "TKO (Cortes)";
        _generatePostFightStats(fighterA, fighterB, "Parada Médica (R$currentRound, 0$currentMinute:00)");
        return true;
      }
    }

    if (fighterA.currentHeadHealth <= 0 && fightWinner == null) {
      fightWinner = fighterB;
      isFinished = true;
      winMethod = "KO";
      fighterA.takePermanentDamage(1);
      _generatePostFightStats(fighterA, fighterB, "KO (R$currentRound, 0$currentMinute:00)");
      return true;
    }
    if (fighterB.currentHeadHealth <= 0 && fightWinner == null) {
      fightWinner = fighterA;
      isFinished = true;
      winMethod = "KO";
      fighterB.takePermanentDamage(1);
      _generatePostFightStats(fighterA, fighterB, "KO (R$currentRound, 0$currentMinute:00)");
      return true;
    }

    return false;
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
    if (attTactic == Tactic.takedownHeavy) takedownUrgency += 30;
    if (attacker.currentHeadHealth < 40) takedownUrgency += 20;

    if (actionRoll < takedownUrgency) {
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
    double defMod = defTactic == Tactic.keepDistance ? 1.20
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
    final double hitChance =
        (55.0 + (strikeDiff + iqEdge) * 1.1).clamp(20.0, 88.0);
    if (rng.nextInt(100) < hitChance.toInt()) {
      _updateMomentum(aHasInitiative);
      // UFC real: ~100-200 golpes por pelea, ~15-25 por minuto activo
      // Volumen por combo conectado. Calibrado contra las estadisticas
      // oficiales de UFC: ~75-90 golpes totales y ~45-55 significativos
      // por peleador en una pelea de tres asaltos.
      int numStrikes = 10 + rng.nextInt(attTactic == Tactic.seekKnockout ? 12 : 10);
      // Jabs de exploración (no daño, sí conteo)
      int extraJabs = 3 + rng.nextInt(6);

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
          sigStrikesB += rng.nextBool() ? 1 : 0;
          roundDamageB += cosmDmg;
        } else {
          strikesA += 1 + rng.nextInt(2);
          sigStrikesA += rng.nextBool() ? 1 : 0;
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

      int target = rng.nextInt(100);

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

      if (aHasInitiative) roundDamageA += damage; else roundDamageB += damage;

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
        final int probCorte =
            (25 + (80 - defender.injuryProneness) * 0.45).round().clamp(8, 45);
        if (damage > 12 && rng.nextInt(100) < probCorte) {
          return _inflictSpecificCut(attacker, defender, damage, numStrikes);
        }

        // Weight class: heavier fighters KO easier, lighter fighters absorb more punishment
        final double wcMod = _weightClassKOMod(defender.weightClass);

        if (defender.currentHeadHealth <= 0) {
          defender.currentHeadHealth = 0;
          if (aHasInitiative) knockdownsA++; else knockdownsB++;
          fightWinner = attacker;
          return _getKOSentence(attacker.name, defender.name, numStrikes);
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
                * defTacticMod * gasMod * instinctMod * roundMod * refMod / wcMod)
            .clamp(0.0, 88.0);

        if (rng.nextDouble() * 100 < kdChance) {
          if (aHasInitiative) knockdownsA++; else knockdownsB++;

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
          final bool indefenso = defender.currentHeadHealth <= 15
              || rng.nextInt(100) < (18 + hurt * 45 + sesgoArbitro - aguante);
          if (indefenso) {
            fightWinner = attacker;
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
        defender.currentBodyHealth -= damage;
        defender.currentStamina -= (damage * 0.9);

        if (defender.currentBodyHealth <= 0) {
          fightWinner = attacker;
          return "TKO! ${attacker.name} entierra su espinilla en el higado de "
              "${defender.name}. Se retuerce de dolor. TKO por golpe al cuerpo!";
        }
        return _getBodyStrikeSentence(attacker.name, defender.name, numStrikes);

      } else {
        defender.currentLegHealth -= damage;
        defender.takedownDefense = (defender.takedownDefense - 2).clamp(1, 100);

        if (defender.currentLegHealth <= 0) {
          fightWinner = attacker;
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
        sigStrikesB += 1 + rng.nextInt(3); // 1-3 sig strikes del defensor al moverse
        strikesA += attackerJabs;
        sigStrikesA += rng.nextInt(2); // 0-1 para el atacante que falla
      } else {
        strikesA += incidentalHits;
        sigStrikesA += 1 + rng.nextInt(3);
        strikesB += attackerJabs;
        sigStrikesB += rng.nextInt(2);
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
            strikesA++; sigStrikesA++; roundDamageA += counterDmg;
          } else {
            strikesB++; sigStrikesB++; roundDamageB += counterDmg;
          }

          if (attacker.currentHeadHealth <= 0) {
            attacker.currentHeadHealth = 0;
            fightWinner = defender;
            return "KO! ${attacker.name} lanza un ataque y se come un contragolpe fulminante de "
                "${defender.name}. CAE FULMINADO! KO!";
          }

          return "${attacker.name} lanza un ataque predicible. ${defender.name} esquiva "
              "y conecta un contragolpe directo al rostro.";
        }
      }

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
    List<String> possibleCuts = narrativa('cutSpot');
    String cutLocation = possibleCuts[rng.nextInt(possibleCuts.length)];

    bool isAttackerA = aHasInitiative;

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
      consequence = "La sangre le entra en los ojos. Su vision se compromete.";
    } else if (cutLocation.contains('nariz')) {
      consequence = "La nariz rota dificulta su respiracion. Su cardio se resiente.";
    } else if (cutLocation.contains('pomulo')) {
      consequence = "El pomulo hinchado reduce su campo visual.";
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

    return "${attacker.name} abre un corte en la $cutLocation de ${defender.name}. "
        "$consequence ${rng.nextBool() ? 'El codazo fue perfecto.' : 'El golpe rasgo la piel.'}";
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
      currentState = FightState.clinch;
      return "${attacker.name} dispara el derribo. ${defender.name} defiende "
          "y terminan en el clinch contra la reja.";
    } else {
      // El que ha salido a buscar el KO está esperando justo esto: ve el
      // cambio de nivel y suelta el rodillazo o el uppercut. Es el lado del
      // triángulo que faltaba —buscar el KO castiga al que busca el derribo—
      // y es de las imágenes más repetidas del deporte.
      final int castigo = defTactic == Tactic.seekKnockout ? 45
          : defTactic == Tactic.keepDistance ? 10
          : 15;
      if (rng.nextInt(100) < castigo) {
        attacker.currentHeadHealth -= (defender.power / 2);
        if (!aHasInitiative) { sigStrikesA++; } else { sigStrikesB++; }

        if (attacker.currentHeadHealth <= 0) {
          attacker.currentHeadHealth = 0;
          fightWinner = defender;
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

    if (action < 25) {
      currentState = FightState.standing;
      return "${dominated.name} se separa con fuerza y vuelve al centro.";
    } else if (action < 35) {
      currentState = FightState.standing;
      return refWarnings[rng.nextInt(refWarnings.length)] + " Los separan.";
    } else if (action < 70) {
      double clinchDmg = (dominator.power.toDouble() / defChin.toDouble())
          * (3.0 + rng.nextDouble() * 5.0);
      dominated.currentHeadHealth -= clinchDmg;
      dominated.currentBodyHealth -= (clinchDmg / 2);

      if (aDominates) { 
        strikesA += 11 + rng.nextInt(8); sigStrikesA += 8; roundDamageA += clinchDmg;
        strikesB += 4 + rng.nextInt(5); // Dominado conecta golpes cortos defensivos
      } else { 
        strikesB += 11 + rng.nextInt(8); sigStrikesB += 8; roundDamageB += clinchDmg;
        strikesA += 4 + rng.nextInt(5); // Dominado conecta golpes cortos defensivos
      }

      if (dominated.currentHeadHealth <= 0) {
        dominated.currentHeadHealth = 0;
        fightWinner = dominator;
        return "TKO! ${dominator.name} castiga en el clinch con rodillazos devastadores. "
            "${dominated.name} no puede mas. TKO!";
      }

      final List<String> clinchEvents = narrativa('clinch')
          .map((f) => tf2(f, dominator.name, dominated.name))
          .toList();
      return clinchEvents[rng.nextInt(clinchEvents.length)];
    } else {
      currentState = FightState.groundSideControl;
      _groundStaleMinutes = 0;
      if (aDominates) takedownsA++; else takedownsB++;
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

    if (defBottom > ctrlTop + 15) {
      currentState = FightState.standing;
      _groundStaleMinutes = 0;
      return "${bottom.name} explota con las caderas y logra ponerse de pie.";
    } else if (defBottom > ctrlTop + 5) {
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

    if (action < 25 && currentState != FightState.groundBack) {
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
    } else if (action < 25 + subUrgency) {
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
    if (aHasInitiative) subAttemptsA++; else subAttemptsB++;

    // Ruido reducido: las sumisiones dependen más del sub stat real
    // Varianza alta en sumisiones: el underdog puede escapar de situaciones difíciles
    // El instinto también manda en el suelo: hay peleadores que cazan el
    // cuello en cuanto lo huelen y otros que solo controlan hasta la campana.
    double subAtk = top.submissions * (top.currentStamina / 100) * top.subInstinct
        * _formaDe(top) + rng.nextInt(38);
    double subDef = bottom.submissions * (bottom.currentStamina / 100)
        * bottom.finishResistance * _formaDe(bottom) + rng.nextInt(38);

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
    // mucho más a menudo, pero por bueno que sea nunca pasa del 40% en un
    // intento suelto: defenderse de una llave es de las cosas que mejor se
    // le dan hasta a un peleador superado.
    final double ventajaSub = subAtk - subDef;
    // Base subida de 16 a 19 por el mismo motivo que la de los derribos: al
    // reducir el ruido por minuto, las sumisiones bajaron del 11% al 7%.
    final double probSub = (19.0 + ventajaSub * 0.45).clamp(2.0, 42.0);
    final bool entra = rng.nextDouble() * 100 < probSub;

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
      if (aHasInitiative) roundDamageA += 2; else roundDamageB += 2;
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
      strikesA += gnpStrikes; sigStrikesA += gnpSig;
      if (enGuardia) { strikesB += abajoStrikes; sigStrikesB += abajoSig; }
    } else {
      strikesB += gnpStrikes; sigStrikesB += gnpSig;
      if (enGuardia) { strikesA += abajoStrikes; sigStrikesA += abajoSig; }
    }

    // Daño con varianza también en G&P
    double damage = ((top.power * gnpPwr) / botChin.toDouble())
        * (3.0 + rng.nextDouble() * 8.0);
    bottom.currentHeadHealth -= damage;
    top.currentStamina -= 4.0;
    _groundStaleMinutes = 0;

    if (aHasInitiative) roundDamageA += damage; else roundDamageB += damage;

    // PERK: Codo de Acero
    // Misma regla que de pie: la piel del de abajo decide. Los codos desde
    // arriba son la forma más habitual de abrir a alguien.
    int cutChance = (top.hasPerk(Perk.codoDeCero) ? 45 : 30) +
        ((80 - bottom.injuryProneness) * 0.45).round();
    cutChance = cutChance.clamp(10, 60);
    if (rng.nextInt(100) < cutChance) {
      List<String> gnpCuts = ['frente', 'ceja izquierda', 'ceja derecha'];
      String cutLoc = gnpCuts[rng.nextInt(gnpCuts.length)];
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
      return "DESTRUCCION TOTAL! ${top.name} desata codos y punos desde arriba. "
          "${bottom.name} solo se cubre sin responder. El árbitro para. TKO!";
    }

    if (assignedReferee?.style == RefereeStyle.justiciero && damage > 15 && rng.nextInt(100) < 30) {
      fightWinner = top;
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

  String _getHeadStrikeSentence(String at, String def, int strikes) {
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
    final List<String> body = narrativa('bodyStrike')
        .map((f) => tf2(f, at, def))
        .toList();
    return body[rng.nextInt(body.length)];
  }

  String _getLegStrikeSentence(String at, String def) {
    final List<String> legs = narrativa('legKick')
        .map((f) => tf2(f, at, def))
        .toList();
    return legs[rng.nextInt(legs.length)];
  }

  String _getKOSentence(String at, String def, int strikes) {
    final List<String> kos = narrativa('ko')
        .map((f) => tf2(f, at, def))
        .toList();
    return kos[rng.nextInt(kos.length)];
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

    currentMinute++;
    if (currentMinute > 5) {
      _scoreTheRound(fighterA, fighterB);

      currentMinute = 1;
      currentRound++;
      currentState = FightState.standing;
      isFightOnGround = false;
      _groundStaleMinutes = 0;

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

  void _scoreTheRound(Fighter fighterA, Fighter fighterB) {
    // `_advanceClock` puntúa la ronda ANTES de hacer `currentRound++`, así que
    // aquí `currentRound` ya es la ronda que se acaba de juzgar. El `- 1` que
    // había etiquetaba la primera ronda como "R0" en las tarjetas oficiales.
    final int roundNum = currentRound;
    // Scoring real: golpes significantes 50%, daño 30%, control 20%
    // Los sig strikes son el criterio primario en MMA moderno (Unified Rules)
    final int roundKdA = knockdownsA - _prevKdA;
    final int roundKdB = knockdownsB - _prevKdB;
    final int roundSigA = sigStrikesA - _prevSigA;
    final int roundSigB = sigStrikesB - _prevSigB;
    final int roundTdA = takedownsA - _prevTdA;
    final int roundTdB = takedownsB - _prevTdB;

    // Criterios de las Reglas Unificadas, en su orden real de prioridad:
    //
    //   1. Golpeo y lucha efectivos → DAÑO primero, volumen después
    //   2. Agresividad efectiva     → quién presiona y dicta el ritmo
    //   3. Control de la zona       → posición dominante y derribos
    //
    // Antes la fórmula era `sig*2.0 + daño*0.35 + control*0.25`: puro volumen,
    // con el daño pesando seis veces menos que los golpes contados. Un
    // peleador que repartía cien toques flojos ganaba a uno que hacía daño de
    // verdad. Y ni los derribos ni la presión aparecían por ningún lado, que
    // es justo lo que un juez mira cuando el golpeo va parejo.
    // El daño pasó de 0,55 a 1,30 y el volumen de 1,55 a 1,25. El comentario
    // de arriba ya decía que el criterio era "daño primero, volumen después",
    // pero los números decían lo contrario: el volumen pesaba casi tres veces
    // más que el daño.
    //
    // La consecuencia iba mucho más allá de las tarjetas. Como las decisiones
    // son el 70% de las peleas y se decidían por recuento de golpes, TODO lo
    // que no fuera golpear o luchar dejaba de importar. Medido subiendo +12
    // puntos sobre un clon: golpeo 74%, lucha 66%... pero pegada 46%,
    // mandíbula 51% y defensa de derribo 47%. Es decir, ruido: pegar fuerte o
    // tener mandíbula solo servía en el 30% de peleas que acaban antes.
    //
    // Con el daño por delante, la pegada y la mandíbula puntúan en todas las
    // peleas, no solo en las que hay KO.
    // El derribo subió de 7,0 a 9,0 y el control de 0,30 a 0,45 al mismo
    // tiempo que el daño. Si no, poner el daño por delante habría hundido de
    // rebote al luchador: el que controla cinco minutos arriba hace poco daño
    // pero gana la ronda en cualquier tarjeta real, y sin este ajuste salir a
    // buscar el derribo pasaba a ser el peor plan del juego.
    double totalEffortA = roundDamageA * 1.30 +
        roundSigA * 1.25 +
        roundTdA * 9.0 +
        roundControlA * 0.45 +
        roundPressureA * 0.9;
    double totalEffortB = roundDamageB * 1.30 +
        roundSigB * 1.25 +
        roundTdB * 9.0 +
        roundControlB * 0.45 +
        roundPressureB * 0.9;
    double diff = totalEffortA - totalEffortB;

    // Cada juez vota independientemente con ligera variación (realismo)
    List<int> thisRoundA = [];
    List<int> thisRoundB = [];

    for (int j = 0; j < 3; j++) {
      int pA = 10; int pB = 10;

      // ── LO QUE VE CADA JUEZ ──────────────────────────────────────────
      // El margen de error era proporcional a la diferencia: `|diff|*0.25 + 3`.
      // Con la escala de esfuerzo actual, dos golpes significativos de más ya
      // valen 3,1 puntos, así que una ronda ganada por dos golpes se la
      // llevaban LOS TRES JUECES por unanimidad. Encadenado a cinco asaltos,
      // eso convierte una ventaja mínima por minuto en una decisión segura:
      // medido, un peleador cinco puntos mejor ganaba el 72% de las peleas y
      // uno diez puntos mejor el 86%, casi todas por decisión.
      //
      // Los jueces de verdad no coinciden tanto. Una ronda de 48 golpes
      // contra 44 es a cara o cruz, y de ahí salen las decisiones divididas
      // y las polémicas. Ahora el error tiene un suelo fijo y grande: las
      // rondas claras las siguen viendo los tres igual, pero las apretadas
      // se reparten. Es lo único que se ha tocado del criterio; el reparto
      // de KO y sumisiones no depende de esto.
      // El suelo se calibró midiendo: con cinco puntos de diferencia de nivel,
      // el mejor conecta 13,9 golpes significativos por asalto contra 10,1, y
      // la ventaja de esfuerzo queda entre 12 y 20 puntos. Un margen de error
      // de ±13 no separaba nada ahí; con ±28 una ronda así se la lleva el
      // mejor unas dos de cada tres veces, que es lo que se ve en las
      // tarjetas reales.
      double judgePerception =
          diff + (rng.nextDouble() - 0.5) * (diff.abs() * 0.10 + 56);

      // Criterios realistas de puntuación:
      // 10-9: ronda normal — en MMA real casi nunca se puntúa 10-10; basta ventaja mínima
      // 10-8: ronda MUY dominada — knockdown O daño/control aplastante (diff>45)
      // 10-7: prácticamente imposible — solo si hay 2+ knockdowns Y dominio total
      // El 10-10 en MMA real es rarísimo: basta la ventaja más mínima para
      // llevarse la ronda. El umbral estaba en 1.5, que dejaba muchas rondas
      // en tablas y, encadenadas, producían demasiados empates en la tarjeta.
      // Ahora solo empata la ronda si es literalmente indistinguible.
      if (judgePerception > 0.05)       { pB = 9; }     // A ganó la ronda
      else if (judgePerception < -0.05) { pA = 9; }     // B ganó la ronda
      else {
        // Zona muerta: el juez tiene que mojarse igual, como en la realidad.
        // Se resuelve por golpes significativos de la ronda.
        if (roundSigA > roundSigB)      { pB = 9; }
        else if (roundSigB > roundSigA) { pA = 9; }
        // Si ni eso los separa, queda 10-10: el empate real, rarísimo.
      }
      // 10-8 solo si la percepción es brutalmente desequilibrada
      // El 10-8 exige dominio APLASTANTE. El umbral estaba en 45, que con la
      // escala de esfuerzo (sig*2 + dano*0.35 + control*0.25) se alcanzaba en
      // cuanto una ronda era algo desigual: salia un 13,6% de rondas 10-8
      // frente al 4-5% del MMA real, y cada 10-8 compensado por dos 10-9
      // deja la tarjeta en 28-28, que es de donde salian los empates.
      // Reajustado dos veces al subir el volumen de golpes: la escala de
      // esfuerzo (sig*2 + dano*0.35 + control*0.25) crecio con cada subida de
      // volumen y de knockdowns, y con 80 y luego con 95 volvian a salir
      // demasiadas rondas 10-8. Medido con 110: por debajo del 7%.
      // Reajustado una vez más, de 110 a 150, al ensanchar el margen de error
      // de los jueces: con más dispersión, más rondas cruzaban el umbral y el
      // 10-8 se disparó al 10% (el MMA real anda por el 4-5%). Y el 10-8 no
      // solo infla las tarjetas: un 10-8 compensado por dos 10-9 deja la
      // tarjeta en 28-28, así que también era de donde salían los empates.
      if (judgePerception > 150)      { pB = 8; }      // Ronda totalmente dominada por A
      else if (judgePerception < -150) { pA = 8; }      // Ronda totalmente dominada por B

      // Knockdown añade presión pero no garantiza 10-8 por sí solo
      // BUG CORREGIDO: aquí se usaba knockdownsA/B, que son ACUMULADOS de
      // toda la pelea. Bastaba un derribo en el primer asalto para que todos
      // los asaltos siguientes se puntuaran 10-8. Eso disparaba las rondas
      // 10-8, y un 10-8 compensado por dos 10-9 da exactamente 28-28: de ahí
      // salían casi todos los empates y las decisiones que no se sostenían.
      // Un derribo NO da automaticamente el 10-8: en MMA real hace falta
      // ademas dominio claro en la ronda, y aun asi los jueces se dividen.
      // Sin este filtro salian demasiadas rondas 10-8, y un 10-8
      // compensado por dos 10-9 produce el 28-28 que llenaba de empates.
      if (judgePerception > 45 && roundKdA > 0 && rng.nextInt(100) < 22) {
        pB = (pB - 1).clamp(8, 10);
      }
      if (judgePerception < -45 && roundKdB > 0 && rng.nextInt(100) < 22) {
        pA = (pA - 1).clamp(8, 10);
      }
      // Dos derribos EN LA MISMA RONDA sí pueden justificar un 10-7
      if (roundKdA >= 2 && judgePerception > 30) pB = (pB - 1).clamp(7, 10);
      if (roundKdB >= 2 && judgePerception < -30) pA = (pA - 1).clamp(7, 10);

      thisRoundA.add(pA);
      thisRoundB.add(pB);
      judgeScoresA[j] += pA;
      judgeScoresB[j] += pB;
      totalScoreA += pA;
      totalScoreB += pB;
    }

    roundScoresA.add(thisRoundA);
    roundScoresB.add(thisRoundB);

    // Scorecard legible: "R1 | Byrd: 10-9 | Moretti: 10-9 | Trowbridge: 10-8"
    String card = "R$roundNum";
    for (int j = 0; j < 3; j++) {
      String jName = judgeNames[j].split(" ").last; // Solo apellido
      card += " | $jName: ${thisRoundA[j]}-${thisRoundB[j]}";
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
  }

  void _calculateJudgesDecision(Fighter fighterA, Fighter fighterB) {
    // Contar cuántos jueces puntúan a favor de cada luchador
    int judgesForA = 0; int judgesForB = 0; int judgesDraw = 0;
    for (int j = 0; j < 3; j++) {
      if (judgeScoresA[j] > judgeScoresB[j]) judgesForA++;
      else if (judgeScoresB[j] > judgeScoresA[j]) judgesForB++;
      else judgesDraw++;
    }

    // Reglas UFC oficiales de decisión
    String decisionType;
    if (judgesForA == 3) {
      fightWinner = fighterA; decisionType = 'Decisión Unánime';
    } else if (judgesForB == 3) {
      fightWinner = fighterB; decisionType = 'Decisión Unánime';
    } else if (judgesForA == 2 && judgesForB == 1) {
      fightWinner = fighterA; decisionType = 'Decisión Dividida';
    } else if (judgesForB == 2 && judgesForA == 1) {
      fightWinner = fighterB; decisionType = 'Decisión Dividida';
    } else if (judgesForA == 2 && judgesDraw == 1) {
      fightWinner = fighterA; decisionType = 'Decisión Mayoritaria';
    } else if (judgesForB == 2 && judgesDraw == 1) {
      fightWinner = fighterB; decisionType = 'Decisión Mayoritaria';
    } else if (judgesDraw == 3) {
      // 0-0-3: los tres jueces empatan
      fightWinner = null; decisionType = 'Empate Unánime';
    } else if (judgesDraw == 2) {
      // 2 empates + 1 a favor de alguien = EMPATE MAYORITARIO.
      //
      // BUG CORREGIDO: antes se deshacía el empate con la puntuación total y
      // se daba la victoria al que sumara más puntos. Eso contradice el
      // veredicto de los jueces y producía decisiones que no se sostenían:
      // dos tarjetas decían empate y el combate se lo llevaba alguien.
      // En las reglas unificadas, si los jueces dicen empate, es empate.
      fightWinner = null; decisionType = 'Empate Mayoritario';
    } else if (judgesForA == 1 && judgesForB == 1 && judgesDraw == 1) {
      // 1-1-1 = EMPATE DIVIDIDO. Tampoco se desempata por puntos totales.
      fightWinner = null; decisionType = 'Empate Dividido';
    } else {
      // No debería llegar aquí: con 3 jueces los ocho repartos posibles ya
      // están cubiertos. Se deja como red de seguridad.
      if (totalScoreA > totalScoreB) {
        fightWinner = fighterA; decisionType = 'Decisión';
      } else if (totalScoreB > totalScoreA) {
        fightWinner = fighterB; decisionType = 'Decisión';
      } else {
        fightWinner = null; decisionType = 'Empate';
      }
    }

    winMethod = fightWinner == null ? "DRAW" : "DEC";
    _generatePostFightStats(fighterA, fighterB, decisionType);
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
      for (int j = 0; j < 3; j++) {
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