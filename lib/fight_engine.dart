import 'dart:math';
import 'fighter.dart';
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
  List<String> judgesScorecards = [];
  int totalScoreA = 0;       int totalScoreB = 0;

  // ----------------------------------------------------------------
  // ESTADO INTERNO
  // ----------------------------------------------------------------
  FightState currentState = FightState.standing;
  Cornerman? playerCorner;
  Referee? assignedReferee;
  bool aHasInitiative = true;
  int _groundStaleMinutes = 0;

  // ----------------------------------------------------------------
  // NARRATIVAS
  // ----------------------------------------------------------------
  final List<String> crowdCheers = [
    "El publico enloquece con el intercambio.",
    "La arena ruge de emocion.",
    "Canticos en las gradas.",
    "Los fans se levantan de sus asientos.",
  ];
  final List<String> crowdBoos = [
    "El publico abuchea por la falta de accion.",
    "Silbidos pidiendo mas agresividad.",
    "El respetable exige accion.",
  ];
  final List<String> refWarnings = [
    "El arbitro grita: Trabajen, trabajen!",
    "El referi advierte: Cuidado!",
    "El arbitro pide accion.",
  ];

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
      fighterA.currentStamina = 40;
      fatigueA = 0.4;
    }

    // PERK: Corazon de Guerrero
    int effectiveChinA = fighterA.chin;
    if (fighterA.hasPerk(Perk.corazonDeGuerrero) && fighterA.currentHeadHealth < 15) {
      effectiveChinA = (effectiveChinA * 1.2).toInt().clamp(1, 100);
    }
    int effectiveChinB = fighterB.chin;
    if (fighterB.hasPerk(Perk.corazonDeGuerrero) && fighterB.currentHeadHealth < 15) {
      effectiveChinB = (effectiveChinB * 1.2).toInt().clamp(1, 100);
    }

    if (isBleedingA) fighterA.currentStamina -= 0.5;
    if (isBleedingB) fighterB.currentStamina -= 0.5;
    if (breathingImpairedA) fighterA.currentStamina -= 0.8;
    if (breathingImpairedB) fighterB.currentStamina -= 0.8;

    double strikingModA = visionImpairedA ? 0.75 : 1.0;
    double strikingModB = visionImpairedB ? 0.75 : 1.0;

    // ── INICIATIVA: más peso en stats, menos ruido aleatorio ──
    // El ruido de 50 es demasiado para stats ~70. Reducimos a 30 y añadimos
    // más peso a las stats reales para que la superioridad se note.
    double initA = (fighterA.fightIq * 0.45 + fighterA.striking * strikingModA * 0.35 + fighterA.cardio * 0.2)
        * fatigueA * moraleModA + rng.nextInt(30);
    double initB = (fighterB.fightIq * 0.45 + fighterB.striking * strikingModB * 0.35 + fighterB.cardio * 0.2)
        * fatigueB * moraleModB + rng.nextInt(30);
    aHasInitiative = initA >= initB;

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
        return "${timeInfo}El arbitro Marc Goddard interrumpe: No hay accion en el suelo. Los pone de pie en el centro.";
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
        if (aHasInitiative) { controlTimeA++; roundControlA += 2; }
        else                 { controlTimeB++; roundControlB += 2; }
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
        _generatePostFightStats(fighterA, fighterB, "Sumision por Tap (R$currentRound, 0$currentMinute:00)");
        return true;
      }
    }

    if (narrative.contains("INCONSCIENTE") || narrative.contains("QUEDA SIN SENTIDO")) {
      if (fightWinner != null) {
        isFinished = true;
        winMethod = "SUB";
        if (fightWinner != fighterA) fighterA.takePermanentDamage(1);
        _generatePostFightStats(fighterA, fighterB, "Sumision Tecnica (R$currentRound, 0$currentMinute:00)");
        return true;
      }
    }

    if (narrative.contains("PARADA MEDICA") || narrative.contains("MEDICO DETIENE")) {
      if (fightWinner != null) {
        isFinished = true;
        winMethod = "TKO (Cortes)";
        _generatePostFightStats(fighterA, fighterB, "Parada Medica (R$currentRound, 0$currentMinute:00)");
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
    int takedownUrgency = (attacker.grappling > attacker.striking + 15) ? 35 : 10;
    if (attTactic == Tactic.takedownHeavy) takedownUrgency += 35;
    if (attacker.currentHeadHealth < 40) takedownUrgency += 20;

    if (actionRoll < takedownUrgency) {
      return _executeTakedown(attacker, defender, attTactic, defTactic);
    } else {
      return _executeStriking(attacker, defender, attTactic, defTactic, attStrkMod, defChin);
    }
  }

  String _executeStriking(
    Fighter attacker, Fighter defender,
    Tactic attTactic, Tactic defTactic,
    double attackerStrikeModifier, int defenderChin,
  ) {
    double pwrMod = attTactic == Tactic.seekKnockout ? 1.4
        : (attTactic == Tactic.keepDistance ? 0.7 : 1.0);
    double defMod = defTactic == Tactic.keepDistance ? 1.3 : 1.0;

    // ── REALISMO EN EL COMBATE ──────────────────────────────────────────
    // La formula usa MENOS ruido aleatorio y MÁS peso en las stats.
    // Ruido: ±20 en lugar de ±40. Esto significa que si un luchador tiene
    // 30 puntos más de striking, CASI SIEMPRE gana el intercambio, pero
    // no siempre — habrá ocasiones en que el peor conecta.
    // Si tienen stats similares, cualquiera puede ganar (~50/50).
    double strAtk = attacker.striking * attackerStrikeModifier
        * (attacker.currentStamina / 100) + rng.nextInt(22);
    double strDef = defender.striking * (defender.currentStamina / 100) * defMod
        + rng.nextInt(22);

    attacker.currentStamina -= (attTactic == Tactic.seekKnockout ? 5.0 : 2.5);

    if (strAtk > strDef) {
      // ── GOLPE CONECTADO ──
      // Número de golpes: con tácticas agresivas puede ser más,
      // pero no siempre la misma cantidad. Varía entre 1 y 4.
      int numStrikes = 1 + rng.nextInt(attTactic == Tactic.seekKnockout ? 4 : 3);
      if (aHasInitiative) {
        strikesA += numStrikes;
        sigStrikesA += (numStrikes > 1 ? 2 : 1);
      } else {
        strikesB += numStrikes;
        sigStrikesB += (numStrikes > 1 ? 2 : 1);
      }

      int target = rng.nextInt(100);

      // ── DAÑO: escalado con varianza alta pero no fijo ──
      // La fórmula base es (power/chin) * multiplicador.
      // Con multiplicador de 3-9 (aleatorio), el daño varía bastante,
      // evitando siempre el mismo resultado.
      double baseDmgMultiplier = 3.0 + rng.nextDouble() * 7.0; // 3.0 a 10.0
      double damage = ((attacker.power * pwrMod) / defenderChin.toDouble())
          * baseDmgMultiplier * numStrikes.toDouble();

      // Limitar daño máximo por golpe para evitar KOs en 1 golpe con stats medias
      double maxSingleStrikeDamage = (attacker.power * pwrMod / 60.0) * 25.0;
      damage = damage.clamp(0, maxSingleStrikeDamage);

      // PERK: Manos de Piedra
      if (attacker.hasPerk(Perk.manosDePiedra) && damage > 20) {
        damage += 5;
      }

      if (aHasInitiative) roundDamageA += damage; else roundDamageB += damage;

      if (target < 55) {
        // CABEZA
        defender.currentHeadHealth -= damage;

        if (damage > 12 && rng.nextInt(100) < 25) {
          return _inflictSpecificCut(attacker, defender, damage, numStrikes);
        }

        double stopThreshold = assignedReferee?.style == RefereeStyle.justiciero ? 10.0
            : (assignedReferee?.style == RefereeStyle.permisivo ? 0.0 : 5.0);

        if (defender.currentHeadHealth <= 0) {
          defender.currentHeadHealth = 0;
          if (aHasInitiative) knockdownsA++; else knockdownsB++;
          fightWinner = attacker;
          return _getKOSentence(attacker.name, defender.name, numStrikes);
        } else if (damage > (18 - stopThreshold)) {
          if (aHasInitiative) knockdownsA++; else knockdownsB++;

          if (assignedReferee?.style == RefereeStyle.permisivo && rng.nextInt(100) < 50) {
            return "GOLPAZO! ${attacker.name} manda a ${defender.name} al suelo. "
                "El arbitro ${assignedReferee!.name} no lo detiene, permite que se recupere.";
          }

          if (assignedReferee?.style == RefereeStyle.justiciero) {
            fightWinner = attacker;
            return "TKO! ${attacker.name} conecta un golpe demoledor. "
                "El arbitro ${assignedReferee!.name} detiene la pelea de inmediato. TKO!";
          }

          // ── REALISMO: El KD no siempre termina la pelea ──
          // Después de un KD, hay posibilidad de que el peleador se recupere
          // y la pelea continúe — no siempre es TKO.
          if (defender.currentHeadHealth > 20 && rng.nextInt(100) < 55) {
            // Se recupera y sigue
            return "GOLPAZO! ${attacker.name} conecta un ${rng.nextBool() ? 'gancho' : 'cruzado'} "
                "que manda a ${defender.name} al suelo. Se levanta a la cuenta de 8, la pelea continua.";
          }

          // TKO
          fightWinner = attacker;
          return "TKO! ${attacker.name} no para de lanzar combinaciones. "
              "${defender.name} cae sin defensa. El arbitro para. TKO!";
        }

        // ── Golpe limpio que no tumba: narrativa variada ──
        return _getHeadStrikeSentence(attacker.name, defender.name, numStrikes);

      } else if (target < 80) {
        // CUERPO
        defender.currentBodyHealth -= damage;
        defender.currentStamina -= (damage * 0.9);

        if (defender.currentBodyHealth <= 0) {
          fightWinner = attacker;
          return "TKO! ${attacker.name} entierra su espinilla en el higado de "
              "${defender.name}. Se retuerce de dolor. TKO por golpe al cuerpo!";
        }
        return _getBodyStrikeSentence(attacker.name, defender.name, numStrikes);

      } else {
        // PIERNAS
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
      // ── FALLA EL ATAQUE ──
      defender.currentStamina -= 1.0;

      // Contragolpe: solo si la defensa fue claramente superior (+20)
      double ventaja = strDef - strAtk;
      if (ventaja > 20) {
        // El mejor defensor tiene más probabilidad de contragolpear bien
        double counterChance = (ventaja / 40.0).clamp(0.3, 0.75);
        if (rng.nextDouble() < counterChance) {
          // Daño del contragolpe también con varianza
          double counterDmg = (defender.power.toDouble() / attacker.chin.toDouble())
              * (2.0 + rng.nextDouble() * 5.0);

          // PERK: Reflejos de Vibora
          if (defender.hasPerk(Perk.reflexosDeVibora)) {
            counterDmg *= 1.25;
          }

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

      // Sin contragolpe efectivo — el defensor esquiva o bloquea
      List<String> missEvents = [
        "${attacker.name} lanza una combinacion, pero ${defender.name} mantiene la guardia alta y bloquea el daño.",
        "${attacker.name} falla con el jab. ${defender.name} sale de angulo y resetea.",
        "${attacker.name} busca el gancho pero el timing es malo. ${defender.name} se escapa del radio.",
        "Ambos peleadores se mueven midiendo distancias. Amago sin contacto real.",
        "${defender.name} hace un buen trabajo con el footwork, frustando los intentos de ${attacker.name}.",
      ];
      if (attTactic == Tactic.keepDistance) {
        return "Ambos peleadores rebotan midiendo la distancia. Amago pero poco contacto.";
      }
      return missEvents[rng.nextInt(missEvents.length)];
    }
  }

  // ================================================================
  // SISTEMA DE CORTES ESPECÍFICOS
  // ================================================================
  String _inflictSpecificCut(Fighter attacker, Fighter defender, double damage, int numStrikes) {
    List<String> possibleCuts = ['ceja izquierda', 'ceja derecha', 'nariz', 'pomulo', 'frente'];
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
            "$consequence El arbitro llama al medico que detiene el combate. PARADA MEDICA!";
      }
    } else if (!isAttackerA && cutsA.length >= 2) {
      double stopChance = assignedReferee?.style == RefereeStyle.justiciero ? 0.6
          : (assignedReferee?.style == RefereeStyle.permisivo ? 0.1 : 0.3);
      if (rng.nextDouble() < stopChance) {
        fightWinner = attacker;
        return "MEDICO DETIENE la pelea. ${defender.name} sangra de la $cutLocation. "
            "$consequence Parada medica ordenada. PARADA MEDICA!";
      }
    }

    if (aHasInitiative) { roundDamageA += damage; } else { roundDamageB += damage; }

    return "${attacker.name} abre un corte en la $cutLocation de ${defender.name}. "
        "$consequence ${rng.nextBool() ? 'El codazo fue perfecto.' : 'El golpe rasgo la piel.'}";
  }

  // ================================================================
  // DERRIBOS
  // ================================================================
  String _executeTakedown(Fighter attacker, Fighter defender, Tactic attTactic, Tactic defTactic) {
    // Ruido reducido también en derribos para mayor realismo
    double tkdAtk = attacker.grappling * (attacker.currentStamina / 100) + rng.nextInt(25);
    double tkdDef = defender.takedownDefense * (defender.currentStamina / 100)
        * (defender.currentLegHealth / 100) + rng.nextInt(25);

    if (defTactic == Tactic.keepDistance) tkdDef += 10;

    attacker.currentStamina -= 5.0;
    defender.currentStamina -= 3.0;

    if (tkdAtk > tkdDef + 15) {
      currentState = FightState.groundSideControl;
      _groundStaleMinutes = 0;
      if (aHasInitiative) { takedownsA++; roundControlA += 5; }
      else                { takedownsB++; roundControlB += 5; }
      return "${attacker.name} ejecuta un Double Leg explosivo, levanta a "
          "${defender.name} y lo azota. Control lateral.";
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
      if (rng.nextInt(100) < 15) {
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
      return "${attacker.name} intenta llevar la pelea al suelo, pero "
          "${defender.name} hace un sprawl y volvemos al centro.";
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
    double grapA = fA.grappling * fatA + rng.nextInt(20);
    double grapB = fB.grappling * fatB + rng.nextInt(20);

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

      if (aDominates) { strikesA += 3; sigStrikesA++; roundDamageA += clinchDmg; }
      else            { strikesB += 3; sigStrikesB++; roundDamageB += clinchDmg; }

      if (dominated.currentHeadHealth <= 0) {
        dominated.currentHeadHealth = 0;
        fightWinner = dominator;
        return "TKO! ${dominator.name} castiga en el clinch con rodillazos devastadores. "
            "${dominated.name} no puede mas. TKO!";
      }

      return rng.nextBool()
          ? "${dominator.name} agarra la nuca de ${dominated.name} y conecta "
              "rodillazos al estomago en clinch."
          : "${dominator.name} suelta Dirty Boxing con uppercuts cortos al cuerpo.";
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
    double ctrlTop   = top.grappling    * fatA + rng.nextInt(25);
    double defBottom = bottom.grappling * fatB + rng.nextInt(22);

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
      return "REVERSION! ${bottom.name} hace un puente con las caderas "
          "y barre a ${top.name}, invirtiendo posiciones.";
    }

    int action = rng.nextInt(100);
    int subUrgency = top.submissions > 85 ? 45 : 20;

    if (action < 25 && currentState != FightState.groundBack) {
      _groundStaleMinutes = 0;
      if (currentState == FightState.groundGuard) {
        currentState = FightState.groundSideControl;
        return "${top.name} pasa la guardia de ${bottom.name} y consolida el Control Lateral.";
      } else if (currentState == FightState.groundSideControl) {
        currentState = FightState.groundMount;
        return "${top.name} logra la Montada Completa (Full Mount). Posicion dominante.";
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
    double subAtk = top.submissions * (top.currentStamina / 100) + rng.nextInt(35);
    double subDef = bottom.submissions * (bottom.currentStamina / 100) + rng.nextInt(30);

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

    if (subAtk > subDef + 30) {
      fightWinner = top;
      if (isChoke) {
        if (rng.nextBool()) {
          return "${top.name} entierra el $subType. ${bottom.name} resiste unos segundos "
              "pero QUEDA SIN SENTIDO. El arbitro detiene. Sumision tecnica!";
        } else {
          return "${top.name} encaja el $subType a la perfeccion. "
              "${bottom.name} TAPEA desesperadamente antes de dormirse. Sumision por tap!";
        }
      } else {
        return "${top.name} encaja el $subType con palanca perfecta. "
            "${bottom.name} TAPEAAAAA antes de que el brazo ceda. Sumision!";
      }
    } else if (subAtk > subDef + 15) {
      fightWinner = top;
      if (isChoke) {
        return "${top.name} cierra el $subType con toda su fuerza. "
            "${bottom.name} se niega a tapear... QUEDA INCONSCIENTE! El arbitro para. Sumision tecnica!";
      } else {
        return "${top.name} aplica el $subType al limite. El ruido es seco. "
            "${bottom.name} TAPEA por el dolor insoportable. Sumision!";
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

    if (aHasInitiative) { strikesA += 5; sigStrikesA += 3; }
    else                { strikesB += 5; sigStrikesB += 3; }

    // Daño con varianza también en G&P
    double damage = ((top.power * gnpPwr) / botChin.toDouble())
        * (3.0 + rng.nextDouble() * 8.0);
    bottom.currentHeadHealth -= damage;
    top.currentStamina -= 4.0;
    _groundStaleMinutes = 0;

    if (aHasInitiative) roundDamageA += damage; else roundDamageB += damage;

    // PERK: Codo de Acero
    int cutChance = top.hasPerk(Perk.codoDeCero) ? 45 : 30;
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
          "${bottom.name} solo se cubre sin responder. El arbitro para. TKO!";
    }

    if (assignedReferee?.style == RefereeStyle.justiciero && damage > 15 && rng.nextInt(100) < 30) {
      fightWinner = top;
      return "TKO! El arbitro ${assignedReferee!.name} detiene ante el castigo "
          "excesivo de ${top.name} desde arriba. TKO!";
    }

    if (currentState == FightState.groundMount) {
      return "Desde la montada, ${top.name} posturiza y deja caer codos que "
          "estrellan la cabeza de ${bottom.name} contra la lona.";
    } else if (currentState == FightState.groundBack) {
      return "Con la espalda tomada, ${top.name} aplasta a ${bottom.name} boca abajo "
          "con punos al lateral del rostro.";
    } else {
      return "${top.name} castiga desde la guardia con golpes de martillo y codos cortos.";
    }
  }

  // ================================================================
  // HELPERS NARRATIVOS
  // ================================================================
  String _getHeadStrikeSentence(String at, String def, int strikes) {
    List<String> singles = [
      "$at conecta un jab punzante sobre $def.",
      "$at lanza un uppercut que levanta la cabeza de $def.",
      "$at sorprende con un volado rozando la sien de $def.",
      "$at mete un directo limpio que hace retroceder a $def.",
      "$at conecta con el jab y $def siente el golpe.",
    ];
    List<String> combos = [
      "$at conecta un 1-2 directo al rostro de $def.",
      "$at enlaza jab y cruzado que sacuden a $def.",
      "$at lanza combinacion de tres golpes terminando en gancho en la mandibula de $def.",
      "$at abre con jab y cierra con hook que hace tambalear a $def.",
      "$at conecta una combinacion limpia al cuerpo y sube a la cabeza de $def.",
    ];
    return strikes == 1
        ? singles[rng.nextInt(singles.length)]
        : combos[rng.nextInt(combos.length)];
  }

  String _getBodyStrikeSentence(String at, String def, int strikes) {
    List<String> body = [
      "$at conecta una patada al estomago de $def. Le quita el aire.",
      "$at clava un gancho al higado de $def. Se nota el daño.",
      "$at mete un rodillazo al plexo solar de $def.",
      "$at deja caer un uppercut al cuerpo de $def que dobla la cintura.",
      "$at trabaja el cuerpo de $def con dos golpes consecutivos.",
    ];
    return body[rng.nextInt(body.length)];
  }

  String _getLegStrikeSentence(String at, String def) {
    List<String> legs = [
      "$at lanza una calf kick al gemelo de $def. El daño acumulado se nota.",
      "$at conecta un leg kick al muslo de $def.",
      "$at remata con una patada hacha a la rodilla de $def.",
      "$at sigue trabajando la pierna de $def con kicks repetitivos.",
    ];
    return legs[rng.nextInt(legs.length)];
  }

  String _getKOSentence(String at, String def, int strikes) {
    List<String> kos = [
      "KO! $at conecta un High Kick espectacular. $def CAE FULMINADO! KO DEL AÑO!",
      "KO! $at finta el derribo y lanza un uppercut infernal. $def cae a plomo. KO FULMINANTE!",
      "KO! Apaguen las luces! $at suelta una mano de piedra en el contragolpe. "
          "$def cae con la mirada perdida. ESPECTACULAR KO!",
      "KO! $at conecta un overhand perfecto. $def no lo vio venir. NOCAUT!",
      "KO! La combinacion de $at fue demoledora. $def cae rigido. EL ARBITRO PARA!",
    ];
    return kos[rng.nextInt(kos.length)];
  }

  // ================================================================
  // RELOJ, ESQUINA Y PUNTUACIÓN
  // ================================================================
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

      // Chequeo médico al final del round
      if ((cutsA.length >= 3 || fighterA.currentHeadHealth < 10) && !isFinished) {
        double stopChance = assignedReferee?.style == RefereeStyle.justiciero ? 0.5
            : (assignedReferee?.style == RefereeStyle.permisivo ? 0.1 : 0.3);
        if (rng.nextDouble() < stopChance) {
          fightWinner = fighterB;
          matchResult = "PARADA MEDICA: El medico revisa los cortes de ${fighterA.name} "
              "y determina que no puede continuar.";
          isFinished = true;
          winMethod = "TKO (Cortes)";
          _generatePostFightStats(fighterA, fighterB, "Parada Medica al final del R${currentRound - 1}");
          return;
        }
      }
      if ((cutsB.length >= 3 || fighterB.currentHeadHealth < 10) && !isFinished) {
        double stopChance = assignedReferee?.style == RefereeStyle.justiciero ? 0.5
            : (assignedReferee?.style == RefereeStyle.permisivo ? 0.1 : 0.3);
        if (rng.nextDouble() < stopChance) {
          fightWinner = fighterA;
          matchResult = "PARADA MEDICA: El medico no permite que ${fighterB.name} continue.";
          isFinished = true;
          winMethod = "TKO (Cortes)";
          _generatePostFightStats(fighterA, fighterB, "Parada Medica al final del R${currentRound - 1}");
          return;
        }
      }

      if (isFinished) return;

      // Trabajo de esquina
      int healBonus = playerCorner?.healBonus ?? 5;
      int stamBonus = playerCorner?.staminaBonus ?? 10;

      fighterA.currentStamina     = (fighterA.currentStamina + 15 + stamBonus).clamp(0, 100);
      fighterA.currentHeadHealth  = (fighterA.currentHeadHealth + healBonus).clamp(0, 100);
      fighterA.currentBodyHealth  = (fighterA.currentBodyHealth + healBonus).clamp(0, 100);
      fighterA.currentLegHealth   = (fighterA.currentLegHealth + healBonus).clamp(0, 100);

      if (isBleedingA && healBonus >= 15 && rng.nextBool()) {
        isBleedingA = false;
        visionImpairedA = false;
        breathingImpairedA = false;
        cutsA.clear();
      }

      fighterB.currentStamina    = (fighterB.currentStamina + 20).clamp(0, 100);
      fighterB.currentHeadHealth = (fighterB.currentHeadHealth + 10).clamp(0, 100);
      fighterB.currentBodyHealth = (fighterB.currentBodyHealth + 10).clamp(0, 100);
      if (isBleedingB && rng.nextInt(100) < 20) {
        isBleedingB = false;
        visionImpairedB = false;
        breathingImpairedB = false;
      }

      if (currentRound > maxRounds && !isFinished) {
        isFinished = true;
        _calculateJudgesDecision(fighterA, fighterB);
      }
    }
  }

  void _scoreTheRound(Fighter fighterA, Fighter fighterB) {
    int pointsA = 10; int pointsB = 10;

    double totalEffortA = roundDamageA * 0.7 + roundControlA * 0.3;
    double totalEffortB = roundDamageB * 0.7 + roundControlB * 0.3;
    double diff = totalEffortA - totalEffortB;

    if (diff > 20)       { pointsB = 8; }
    else if (diff > 5)   { pointsB = 9; }
    else if (diff < -20) { pointsA = 8; }
    else if (diff < -5)  { pointsA = 9; }

    if (diff > 15 && (aHasInitiative ? knockdownsA : knockdownsB) > 0) {
      pointsB = (pointsB - 1).clamp(7, 10);
    }

    totalScoreA += pointsA; totalScoreB += pointsB;
    judgesScorecards.add("R${currentRound - 1} | ${fighterA.name} $pointsA - $pointsB ${fighterB.name}");

    roundDamageA = 0; roundDamageB = 0;
    roundControlA = 0; roundControlB = 0;
  }

  void _calculateJudgesDecision(Fighter fighterA, Fighter fighterB) {
    if (totalScoreA > totalScoreB) {
      fightWinner = fighterA; winMethod = "DEC";
      _generatePostFightStats(fighterA, fighterB, "Decision Unanime");
    } else if (totalScoreB > totalScoreA) {
      fightWinner = fighterB; winMethod = "DEC";
      _generatePostFightStats(fighterA, fighterB, "Decision Unanime");
    } else {
      winMethod = "DRAW";
      _generatePostFightStats(fighterA, fighterB, "Empate Mayoritario");
    }
  }

  void _generatePostFightStats(Fighter fA, Fighter fB, String decisionString) {
    String winnerName = fightWinner != null
        ? "VICTORIA DE ${fightWinner!.name.toUpperCase()}"
        : "EMPATE";

    String cutsSummary = "";
    if (cutsA.isNotEmpty) cutsSummary += "${fA.name} cortes: ${cutsA.join(', ')}. ";
    if (cutsB.isNotEmpty) cutsSummary += "${fB.name} cortes: ${cutsB.join(', ')}.";

    matchResult = """
$winnerName
Via: $decisionString

ESTADISTICAS OFICIALES:
[ ${fA.name} ] vs [ ${fB.name} ]
Golpes Totales:        $strikesA  --  $strikesB
Golpes Significativos: $sigStrikesA  --  $sigStrikesB
Derribos:              $takedownsA  --  $takedownsB
Intentos Sumision:     $subAttemptsA  --  $subAttemptsB
Knockdowns:            $knockdownsA  --  $knockdownsB
Cortes Sufridos:       ${cutsA.length}  --  ${cutsB.length}
${cutsSummary.isNotEmpty ? '\nDETALLE CORTES:\n$cutsSummary' : ''}
TARJETAS DE LOS JUECES:
${judgesScorecards.join('\n')}
Puntuacion Final: $totalScoreA - $totalScoreB
""";
  }

  // ================================================================
  // UTILIDAD PÚBLICA: generar informe del rival antes de la pelea
  // ================================================================
  static String generateScoutReport(Fighter opponent) {
    return ScoutReport(opponent).generateReport();
  }
}