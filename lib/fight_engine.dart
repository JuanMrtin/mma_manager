import 'dart:math';
import 'fighter.dart';
import 'shop.dart';

enum Tactic { balanced, seekKnockout, takedownHeavy, keepDistance }
enum FightState { standing, clinch, groundGuard, groundSideControl, groundMount, groundBack }

class FightEngine {
  final Random rng = Random();
  
  // --- VARIABLES PÚBLICAS Y DE ESTADO ---
  bool isFightOnGround = false;
  int currentRound = 1;
  int currentMinute = 1;
  int maxRounds = 3; 
  bool isFinished = false;
  String matchResult = "";
  Fighter? fightWinner;
  String winMethod = ""; 

  // --- ESTADÍSTICAS DETALLADAS ---
  int strikesA = 0; int strikesB = 0;
  int sigStrikesA = 0; int sigStrikesB = 0;
  int takedownsA = 0; int takedownsB = 0;
  int knockdownsA = 0; int knockdownsB = 0;
  int controlTimeA = 0; int controlTimeB = 0;
  int subAttemptsA = 0; int subAttemptsB = 0;

  // --- SISTEMA DE DAÑO FÍSICO (CORTES Y SANGRADO) ---
  List<String> cutsA = [];
  List<String> cutsB = [];
  bool isBleedingA = false;
  bool isBleedingB = false;

  // --- PUNTUACIÓN DE JUECES ---
  double roundDamageA = 0.0; double roundDamageB = 0.0;
  int roundControlA = 0; int roundControlB = 0;
  List<String> judgesScorecards = [];
  int totalScoreA = 0; int totalScoreB = 0;

  FightState currentState = FightState.standing;
  Cornerman? playerCorner;
  bool aHasInitiative = true;

  // Listas de narrativas para darle muchísima variedad al texto
  final List<String> crowdCheers = ["¡El público enloquece con el intercambio!", "¡La arena ruge de emoción!", "¡Se escuchan cánticos en las gradas!", "¡Los fans se levantan de sus asientos!"];
  final List<String> crowdBoos = ["El público empieza a abuchear por la falta de acción.", "Se escuchan silbidos pidiendo más agresividad.", "El respetable exige sangre y abuchea el amarre."];
  final List<String> refWarnings = ["El árbitro grita: '¡Trabajen, trabajen!'", "El referí advierte: '¡Cuidado con los dedos en los ojos!'", "El árbitro pide acción: '¡Si no mejoran la posición, los levanto!'"];

  String playNextMinute(Fighter fighterA, Tactic tacticA, Fighter fighterB, Tactic tacticB, {Cornerman? cornerA}) {
    if (isFinished) return "El combate ya ha terminado.";
    
    playerCorner = cornerA;
    isFightOnGround = (currentState == FightState.groundGuard || currentState == FightState.groundSideControl || currentState == FightState.groundMount || currentState == FightState.groundBack);

    // Moral Modifiers
    double moraleModA = (fighterA.morale / 100).clamp(0.7, 1.0);
    double moraleModB = (fighterB.morale / 100).clamp(0.7, 1.0);

    // Fatigue Penalties
    double fatigueA = (fighterA.currentStamina / 100).clamp(0.3, 1.0);
    double fatigueB = (fighterB.currentStamina / 100).clamp(0.3, 1.0);

    String narrative = "";

    // Sangrado activo cansa más
    if (isBleedingA) fighterA.currentStamina -= 0.5;
    if (isBleedingB) fighterB.currentStamina -= 0.5;

    // Cálculo de Iniciativa del Minuto
    double initA = (fighterA.fightIq * 0.4 + fighterA.striking * 0.4 + fighterA.cardio * 0.2) * fatigueA * moraleModA + rng.nextInt(50);
    double initB = (fighterB.fightIq * 0.4 + fighterB.striking * 0.4 + fighterB.cardio * 0.2) * fatigueB * moraleModB + rng.nextInt(50);
    aHasInitiative = initA >= initB;

    switch (currentState) {
      case FightState.standing: 
        narrative = _handleStanding(fighterA, tacticA, fatigueA, fighterB, tacticB, fatigueB); 
        break;
      case FightState.clinch: 
        narrative = _handleClinch(fighterA, tacticA, fatigueA, fighterB, tacticB, fatigueB); 
        break;
      default: // Todos los estados de suelo
        if (aHasInitiative) { controlTimeA++; roundControlA += 2; } else { controlTimeB++; roundControlB += 2; }
        narrative = _handleGround(fighterA, tacticA, fatigueA, fighterB, tacticB, fatigueB); 
        break;
    }

    // Chequeos de finalización (KO / Sumisión / Parada Médica)
    if (narrative.contains("¡KO!") || narrative.contains("¡TKO!")) {
      isFinished = true; winMethod = "KO";
      if (fightWinner != fighterA) fighterA.takePermanentDamage(1); 
      _generatePostFightStats(fighterA, fighterB, "KO/TKO (R$currentRound, 0$currentMinute:00)");
      return "$narrative\n\n*** FIN DEL COMBATE ***";
    } else if (narrative.contains("¡TAPEAAAAA!") || narrative.contains("QUEDA INCONSCIENTE")) {
      isFinished = true; winMethod = "SUB";
      if (fightWinner != fighterA) fighterA.takePermanentDamage(2);
      _generatePostFightStats(fighterA, fighterB, "Sumisión (R$currentRound, 0$currentMinute:00)");
      return "$narrative\n\n*** FIN DEL COMBATE ***";
    } else if (narrative.contains("PARADA MÉDICA")) {
      isFinished = true; winMethod = "TKO (Cortes)";
      _generatePostFightStats(fighterA, fighterB, "Parada Médica (R$currentRound, 0$currentMinute:00)");
      return "$narrative\n\n*** FIN DEL COMBATE POR ORDEN DEL MÉDICO ***";
    }

    // Eventos aleatorios del minuto (Reacciones del público)
    if (rng.nextInt(100) < 10) {
      if (roundDamageA + roundDamageB > 30) narrative += "\n🔊 ${crowdCheers[rng.nextInt(crowdCheers.length)]}";
      else if (currentState == FightState.clinch || isFightOnGround) narrative += "\n🔇 ${crowdBoos[rng.nextInt(crowdBoos.length)]}";
    }

    String timeInfo = "[R$currentRound | 0$currentMinute:00] ";
    _advanceClock(fighterA, fighterB);

    return timeInfo + narrative;
  }

  // =====================================================================
  // --- 1. LÓGICA DE STRIKING (DE PIE) ---
  // =====================================================================
  String _handleStanding(Fighter fA, Tactic tA, double fatA, Fighter fB, Tactic tB, double fatB) {
    Fighter attacker = aHasInitiative ? fA : fB;
    Fighter defender = aHasInitiative ? fB : fA;
    Tactic attTactic = aHasInitiative ? tA : tB;
    Tactic defTactic = aHasInitiative ? tB : tA;

    int actionRoll = rng.nextInt(100);
    int takedownUrgency = (attacker.grappling > attacker.striking + 15) ? 35 : 10;
    if (attTactic == Tactic.takedownHeavy) takedownUrgency += 35;
    if (attacker.currentHeadHealth < 40) takedownUrgency += 20; // Busca el suelo por instinto de supervivencia

    // 1.1 INTENTO DE DERRIBO
    if (actionRoll < takedownUrgency) {
      return _executeTakedown(attacker, defender, attTactic, defTactic);
    } 
    // 1.2 INTERCAMBIO DE GOLPES
    else {
      return _executeStriking(attacker, defender, attTactic, defTactic);
    }
  }

  String _executeStriking(Fighter attacker, Fighter defender, Tactic attTactic, Tactic defTactic) {
    double pwrMod = attTactic == Tactic.seekKnockout ? 1.4 : (attTactic == Tactic.keepDistance ? 0.7 : 1.0);
    double defMod = defTactic == Tactic.keepDistance ? 1.3 : 1.0;

    double strAtk = attacker.striking * (attacker.currentStamina / 100) + rng.nextInt(40);
    double strDef = defender.striking * (defender.currentStamina / 100) * defMod + rng.nextInt(40);

    // Cansancio
    attacker.currentStamina -= (attTactic == Tactic.seekKnockout ? 5.0 : 2.5);
    
    if (strAtk > strDef) {
      // Impacto Exitoso
      int numStrikes = 1 + rng.nextInt(3); // Combinaciones de 1 a 3 golpes
      if (aHasInitiative) { strikesA += numStrikes; sigStrikesA += (numStrikes > 1 ? 2 : 1); } 
      else { strikesB += numStrikes; sigStrikesB += (numStrikes > 1 ? 2 : 1); }

      int target = rng.nextInt(100); // 0-55 Cabeza, 56-80 Cuerpo, 81-100 Piernas
      double damage = ((attacker.power * pwrMod) / defender.chin) * (4 + rng.nextInt(8)) * numStrikes;
      
      if (aHasInitiative) roundDamageA += damage; else roundDamageB += damage;

      if (target < 55) {
        // GOLPE A LA CABEZA
        defender.currentHeadHealth -= damage;
        
        // Posibilidad de Corte
        if (damage > 15 && rng.nextInt(100) < 20) {
          String newCut = "Corte en la ${rng.nextBool() ? 'ceja' : 'mejilla'}";
          if (aHasInitiative) { cutsB.add(newCut); isBleedingB = true; } else { cutsA.add(newCut); isBleedingA = true; }
          damage += 5; // Extra damage for the cut
        }

        if (defender.currentHeadHealth <= 0) {
          defender.currentHeadHealth = 0;
          if (aHasInitiative) knockdownsA++; else knockdownsB++;
          fightWinner = attacker;
          return _getKOSentence(attacker.name, defender.name, numStrikes);
        } else if (damage > 20) {
          if (aHasInitiative) knockdownsA++; else knockdownsB++;
          return "⚡ ¡QUÉ GOLPAZO! ${attacker.name} conecta un ${rng.nextBool() ? 'gancho ciego' : 'volado de derecha'} que manda a ${defender.name} al suelo, pero este logra sobrevivir a duras penas.";
        }
        return _getHeadStrikeSentence(attacker.name, defender.name, numStrikes);
      } else if (target < 80) {
        // GOLPE AL CUERPO
        defender.currentBodyHealth -= damage;
        defender.currentStamina -= (damage * 0.9); // Quita aire
        
        if (defender.currentBodyHealth <= 0) {
          fightWinner = attacker;
          return "🫁 ¡BOOOM! ${attacker.name} entierra su espinilla en el hígado de ${defender.name}. ¡Se retuerce de dolor en el suelo! ¡TKO por golpe al cuerpo!";
        }
        return _getBodyStrikeSentence(attacker.name, defender.name, numStrikes);
      } else {
        // GOLPE A LAS PIERNAS
        defender.currentLegHealth -= damage;
        defender.takedownDefense = (defender.takedownDefense - 2).clamp(1, 100); // Limita movilidad
        
        if (defender.currentLegHealth <= 0) {
          fightWinner = attacker;
          return "🦵 ¡CRACK! ${attacker.name} conecta otra patada baja demoledora. La pierna de ${defender.name} cede por completo y el árbitro detiene la masacre. ¡TKO por leg kicks!";
        }
        return _getLegStrikeSentence(attacker.name, defender.name);
      }
    } else {
      // Falla el ataque
      defender.currentStamina -= 1.0; // Defender también cansa un poco
      
      if (strDef > strAtk + 25) {
        // Gran esquiva y posible contragolpe
        double counterDmg = (defender.power / attacker.chin) * 5;
        attacker.currentHeadHealth -= counterDmg;
        if (!aHasInitiative) { strikesA++; sigStrikesA++; roundDamageA += counterDmg; } 
        else { strikesB++; sigStrikesB++; roundDamageB += counterDmg; }
        
        return "💨 ${attacker.name} lanza un ataque predecible. ¡${defender.name} hace un 'slip' perfecto y conecta un contragolpe directo al rostro!";
      } else if (attTactic == Tactic.keepDistance) {
        return "🚶 Ambos peleadores rebotan midiendo la distancia. Mucho amago pero poco contacto real.";
      }
      return "🛡️ ${attacker.name} lanza una combinación peligrosa, pero ${defender.name} mantiene la guardia alta y bloquea todo el daño.";
    }
  }

  String _executeTakedown(Fighter attacker, Fighter defender, Tactic attTactic, Tactic defTactic) {
    double tkdAtk = attacker.grappling * (attacker.currentStamina / 100) + rng.nextInt(40);
    double tkdDef = defender.takedownDefense * (defender.currentStamina / 100) * (defender.currentLegHealth / 100) + rng.nextInt(40);
    
    if (defTactic == Tactic.keepDistance) tkdDef += 10; // Más fácil defender si estás lejos

    attacker.currentStamina -= 5.0; 
    defender.currentStamina -= 3.0;

    if (tkdAtk > tkdDef + 20) {
      // Derribo Limpio y Dominante (Directo a Media Guardia o Control Lateral)
      currentState = FightState.groundSideControl;
      if (aHasInitiative) { takedownsA++; roundControlA += 5; } else { takedownsB++; roundControlB += 5; }
      return "🤼‍♂️ ¡Impresionante! ${attacker.name} hace un 'Double Leg' explosivo, levanta a ${defender.name} en el aire y lo azota, pasando directamente a control lateral.";
    } else if (tkdAtk > tkdDef) {
      // Derribo normal a la guardia
      currentState = FightState.groundGuard;
      if (aHasInitiative) { takedownsA++; roundControlA += 3; } else { takedownsB++; roundControlB += 3; }
      return "🤼‍♂️ ${attacker.name} penetra la guardia, agarra la pierna de ${defender.name} y tras un forcejeo logra llevarlo a la lona.";
    } else if (tkdAtk > tkdDef - 10) {
      // Terminan en el clinch
      currentState = FightState.clinch;
      return "🔄 ${attacker.name} dispara el derribo, ${defender.name} defiende los ganchos y terminan enfrascados en el clinch contra la reja.";
    } else {
      // Sprawl perfecto y rodillazo defensivo ocasional
      if (rng.nextInt(100) < 15) {
         attacker.currentHeadHealth -= (defender.power / 2);
         if (!aHasInitiative) { sigStrikesA++; } else { sigStrikesB++; }
         return "💥 ¡PELIGRO! ${attacker.name} intenta un derribo telegrafiado y se come un rodillazo de ${defender.name} en el proceso. Ambos siguen de pie.";
      }
      return "🛡️ ${attacker.name} intenta llevar la pelea al suelo, pero ${defender.name} hace un 'sprawl' pesado, defiende las caderas y volvemos al centro.";
    }
  }

  // =====================================================================
  // --- 2. LÓGICA DE CLINCH (CONTRA LA MALLA) ---
  // =====================================================================
  String _handleClinch(Fighter fA, Tactic tA, double fatA, Fighter fB, Tactic tB, double fatB) {
    double grapA = fA.grappling * fatA + rng.nextInt(30);
    double grapB = fB.grappling * fatB + rng.nextInt(30);
    
    bool aDominates = grapA >= grapB;
    Fighter dominator = aDominates ? fA : fB;
    Fighter dominated = aDominates ? fB : fA;

    dominator.currentStamina -= 3.0;
    dominated.currentStamina -= 5.0; // El presionado sufre más fatiga

    if (aDominates) { controlTimeA++; roundControlA += 2; } 
    else { controlTimeB++; roundControlB += 2; }

    int action = rng.nextInt(100);
    
    if (action < 25) {
      currentState = FightState.standing;
      return "↔️ ${dominated.name} logra esgrimar los brazos, se separa con fuerza de la reja y vuelve al centro de la jaula.";
    } else if (action < 35) {
      currentState = FightState.standing;
      return refWarnings[rng.nextInt(refWarnings.length)] + " Tras varios segundos de inactividad, los separa.";
    } else if (action < 70) {
      // Dirty Boxing / Muay Thai Plum
      double damage = (dominator.power / dominated.chin) * 6;
      dominated.currentHeadHealth -= damage;
      dominated.currentBodyHealth -= (damage / 2);
      
      if (aDominates) { strikesA += 3; sigStrikesA += 1; roundDamageA += damage; } 
      else { strikesB += 3; sigStrikesB += 1; roundDamageB += damage; }

      if (rng.nextBool()) {
        return "🥊 ${dominator.name} agarra la nuca de ${dominated.name} en un 'Plum' de Muay Thai y conecta dos rodillazos brutales al estómago.";
      } else {
        return "🤜 En el espacio corto, ${dominator.name} suelta 'Dirty Boxing' con uppercuts cortos y pisotones a los pies.";
      }
    } else {
      // Derribo desde el clinch (Judo throws / Trips)
      currentState = FightState.groundSideControl; // Los derribos de clinch suelen acabar en mejor posición
      if (aDominates) takedownsA++; else takedownsB++;
      return "🌪️ ¡Volando! ${dominator.name} usa un 'O-Goshi' de Judo espectacular desde el clinch y lanza a ${dominated.name} de espaldas al suelo.";
    }
  }

  // =====================================================================
  // --- 3. LÓGICA DE SUELO (TRANSICIONES, G&P, SUMISIONES) ---
  // =====================================================================
  String _handleGround(Fighter fA, Tactic tA, double fatA, Fighter fB, Tactic tB, double fatB) {
    Fighter top = aHasInitiative ? fA : fB;
    Fighter bottom = aHasInitiative ? fB : fA;

    double ctrlTop = top.grappling * fatA + rng.nextInt(40);
    double defBottom = bottom.grappling * fatB + rng.nextInt(35);
    
    top.currentStamina -= 3.0;
    bottom.currentStamina -= 4.5; 

    // 3.1 INTENTOS DE ESCAPE DEL DE ABAJO
    if (defBottom > ctrlTop + 15) {
      currentState = FightState.standing;
      return "⬆️ ¡Gran explosión de caderas! ${bottom.name} empuja el pecho de ${top.name}, crea espacio con la guardia de mariposa y logra ponerse de pie.";
    } else if (defBottom > ctrlTop + 5) {
      // Raspado (Sweep)
      currentState = aHasInitiative ? FightState.groundMount : FightState.groundMount; // Invierte a montada
      aHasInitiative = !aHasInitiative; // Cambia el control
      return "🔄 ¡REVERSIÓN MAGISTRAL! ${bottom.name} atrapa el brazo, hace un puente con las caderas y barre a ${top.name}, invirtiendo posiciones.";
    }

    // 3.2 ACCIONES DEL DE ARRIBA (Transiciones, Sumisiones, G&P)
    int action = rng.nextInt(100);
    int subUrgency = top.submissions > 85 ? 45 : 20;

    // Transiciones de Posición
    if (action < 25 && currentState != FightState.groundBack) {
      if (currentState == FightState.groundGuard) {
        currentState = FightState.groundSideControl;
        return "🥋 ${top.name} pasa la guardia cerrada de ${bottom.name} y consolida el Control Lateral, pesando mucho sobre el pecho.";
      } else if (currentState == FightState.groundSideControl) {
        currentState = FightState.groundMount;
        return "🏔️ ¡Posición dominante! ${top.name} desliza la rodilla sobre el abdomen y logra la Montada Completa (Full Mount).";
      } else if (currentState == FightState.groundMount) {
        currentState = FightState.groundBack;
        return "🎒 ${bottom.name} intenta girarse por desesperación y... ¡${top.name} le toma la espalda metiendo los ganchos!";
      }
    } 
    // Intento de Sumisión
    else if (action < 25 + subUrgency) {
      return _executeSubmission(top, bottom);
    } 
    // Ground and Pound
    else {
      return _executeGroundAndPound(top, bottom);
    }
    return "🔒 ${top.name} mantiene un control asfixiante desde arriba, minando la energía de ${bottom.name}.";
  }

  String _executeSubmission(Fighter top, Fighter bottom) {
    if (aHasInitiative) subAttemptsA++; else subAttemptsB++;

    double subAtk = top.submissions * (top.currentStamina / 100) + rng.nextInt(50);
    double subDef = bottom.submissions * (bottom.currentStamina / 100) + rng.nextInt(40);
    
    top.currentStamina -= 6.0; 

    String subType = "";
    if (currentState == FightState.groundBack) subType = "Mata-León (Rear-Naked Choke)";
    else if (currentState == FightState.groundMount) subType = rng.nextBool() ? "Triángulo de Brazo" : "Armbar";
    else subType = rng.nextBool() ? "Guillotina" : "Kimura";

    if (subAtk > subDef + 30) {
      fightWinner = top;
      return "🥨 ¡ESTÁ PROFUNDA! ${top.name} encaja un $subType a la perfección. ¡No hay escapatoria! ¡${bottom.name} TAPEAAAAA desesperadamente!";
    } else if (subAtk > subDef + 15) {
      fightWinner = top;
      return "💤 ¡CUIDADO! ${top.name} cierra el $subType con una fuerza tremenda. ${bottom.name} se niega a tapear... ¡Y QUEDA INCONSCIENTE! ¡El árbitro detiene el combate!";
    } else if (subAtk > subDef) {
      if (aHasInitiative) roundDamageA += 2; else roundDamageB += 2; // Puntos por casi someter
      return "⚠️ ¡Susto inmenso! ${top.name} intenta un $subType y casi lo logra, pero ${bottom.name} defiende el agarre en el último segundo.";
    } else {
      return "🛡️ ${top.name} busca la sumisión de forma precipitada, permitiendo que ${bottom.name} defienda cómodamente.";
    }
  }

  String _executeGroundAndPound(Fighter top, Fighter bottom) {
    double gnpPwr = currentState == FightState.groundMount || currentState == FightState.groundBack ? 1.5 : 1.0;
    
    if (aHasInitiative) { strikesA += 5; sigStrikesA += 3; } else { strikesB += 5; sigStrikesB += 3; }
    
    double damage = ((top.power * gnpPwr) / bottom.chin) * (5 + rng.nextInt(10));
    bottom.currentHeadHealth -= damage;
    top.currentStamina -= 4.0;

    if (aHasInitiative) roundDamageA += damage; else roundDamageB += damage;

    // Posibilidad altísima de cortes con codos
    if (rng.nextInt(100) < 30) {
      String newCut = "Corte profundo en la frente";
      if (aHasInitiative) { cutsB.add(newCut); isBleedingB = true; } else { cutsA.add(newCut); isBleedingA = true; }
    }

    if (bottom.currentHeadHealth <= 0) {
      bottom.currentHeadHealth = 0;
      fightWinner = top;
      return "🩸 ¡LLUVIA DE DESTRUCCIÓN! ${top.name} desata una tormenta de puños y codos. ${bottom.name} solo se cubre y no responde. ¡El árbitro se apiada y detiene la pelea! ¡TKO!";
    }
    
    if (currentState == FightState.groundMount) {
      return "🩸 Desde la montada completa, ${top.name} posturiza y deja caer codos brutales que estrellan la cabeza de ${bottom.name} contra la lona.";
    } else if (currentState == FightState.groundBack) {
      return "👊 Con la espalda tomada, ${top.name} aplasta a ${bottom.name} boca abajo y le conecta puñetazos secos al lateral del rostro.";
    } else {
      return "🔨 ${top.name} castiga desde la guardia con golpes de martillo y codos cortos, sumando daño y puntos valiosos.";
    }
  }

  // =====================================================================
  // --- HELPERS NARRATIVOS (VARIEDAD DE TEXTO) ---
  // =====================================================================
  String _getHeadStrikeSentence(String at, String def, int strikes) {
    List<String> singles = ["conecta un jab punzante", "lanza un uppercut que levanta la cabeza de", "sorprende con un volado rozando la sien de"];
    List<String> combos = ["conecta un hermoso 1-2 directo al rostro de", "enlaza un jab y un cruzado de derecha que sacuden a", "lanza una combinación de tres golpes terminando con un gancho en la mandíbula de"];
    return "🥊 $at ${strikes == 1 ? singles[rng.nextInt(singles.length)] : combos[rng.nextInt(combos.length)]} $def.";
  }

  String _getBodyStrikeSentence(String at, String def, int strikes) {
    List<String> body = ["una patada frontal directa a la boca del estómago de", "un gancho de izquierda al hígado de", "una dura rodillazo al plexo solar de"];
    return "🫁 $at conecta ${body[rng.nextInt(body.length)]} $def. Se nota que le ha quitado aire.";
  }

  String _getLegStrikeSentence(String at, String def) {
    List<String> legs = ["una fuerte patada baja (calf kick) al gemelo de", "un 'leg kick' sonoro al muslo interno de", "una patada tipo hacha a la base de la rodilla de"];
    return "🦵 $at lanza ${legs[rng.nextInt(legs.length)]} $def. El daño acumulado empieza a notarse.";
  }

  String _getKOSentence(String at, String def, int strikes) {
    List<String> kos = [
      "💥 ¡BOOOOM! $at conecta un High Kick (patada a la cabeza) espectacular. ¡$def CAE FULMINADO! ¡KO DEL AÑO!",
      "💥 $at finta el derribo y lanza un uppercut infernal. ¡La cabeza de $def rebota y cae a plomo! ¡KO FULMINANTE!",
      "💥 ¡Apaguen las luces! $at suelta una mano de piedra en el contragolpe. $def cae con la mirada perdida. ¡ESPECTACULAR KO!"
    ];
    return kos[rng.nextInt(kos.length)];
  }

  // =====================================================================
  // --- CONTROL DEL RELOJ, ESQUINA Y PUNTUACIÓN DE JUECES ---
  // =====================================================================
  void _advanceClock(Fighter fighterA, Fighter fighterB) {
    currentMinute++;
    if (currentMinute > 5) {
      _scoreTheRound(fighterA, fighterB);
      
      currentMinute = 1;
      currentRound++;
      currentState = FightState.standing; 
      isFightOnGround = false;
      
      // CHEQUEO MÉDICO DE CORTES AL FINAL DEL ROUND
      if (cutsA.length >= 3 || fighterA.currentHeadHealth < 10) {
        if (rng.nextInt(100) < 30) {
          fightWinner = fighterB;
          matchResult = "PARADA MÉDICA: El médico revisa los profundos cortes de ${fighterA.name} y determina que no puede continuar.";
          isFinished = true;
          return;
        }
      }
      if (cutsB.length >= 3 || fighterB.currentHeadHealth < 10) {
        if (rng.nextInt(100) < 30) {
          fightWinner = fighterA;
          matchResult = "PARADA MÉDICA: El médico no permite que ${fighterB.name} salga a pelear debido a la gravedad de su rostro.";
          isFinished = true;
          return;
        }
      }

      // TRABAJO DE LA ESQUINA ENTRE ROUNDS
      int healBonus = playerCorner?.healBonus ?? 5; // Mínimo de curación
      int stamBonus = playerCorner?.staminaBonus ?? 10;

      // El jugador (Fighter A) recibe los beneficios de su esquina comprada
      fighterA.currentStamina = (fighterA.currentStamina + 15 + stamBonus).clamp(0, 100);
      fighterA.currentHeadHealth = (fighterA.currentHeadHealth + healBonus).clamp(0, 100);
      fighterA.currentBodyHealth = (fighterA.currentBodyHealth + healBonus).clamp(0, 100);
      fighterA.currentLegHealth = (fighterA.currentLegHealth + healBonus).clamp(0, 100);

      // Si el Cutman es bueno, puede cerrar cortes
      if (isBleedingA && healBonus >= 15 && rng.nextBool()) {
        isBleedingA = false;
        cutsA.clear();
      }

      // El rival de la CPU recibe una curación estándar (Tier 2 aprox)
      fighterB.currentStamina = (fighterB.currentStamina + 20).clamp(0, 100);
      fighterB.currentHeadHealth = (fighterB.currentHeadHealth + 10).clamp(0, 100);
      fighterB.currentBodyHealth = (fighterB.currentBodyHealth + 10).clamp(0, 100);
      if (isBleedingB && rng.nextInt(100) < 20) isBleedingB = false;
      
      if (currentRound > maxRounds) {
        isFinished = true;
        _calculateJudgesDecision(fighterA, fighterB);
      }
    }
  }

  void _scoreTheRound(Fighter fighterA, Fighter fighterB) {
    int pointsA = 10; int pointsB = 10;
    
    // El daño cuenta un 70% para los jueces, el control un 30%
    double totalEffortA = roundDamageA * 0.7 + roundControlA * 0.3;
    double totalEffortB = roundDamageB * 0.7 + roundControlB * 0.3;

    double diff = totalEffortA - totalEffortB;
    
    if (diff > 25) { pointsB = 8; } // Dominio abrumador 10-8
    else if (diff > 5) { pointsB = 9; } // Ganó A 10-9
    else if (diff < -25) { pointsA = 8; } // Paliza de B 10-8
    else if (diff < -5) { pointsA = 9; } // Ganó B 10-9

    totalScoreA += pointsA; totalScoreB += pointsB;
    judgesScorecards.add("R$currentRound | ${fighterA.name} $pointsA - $pointsB ${fighterB.name}");
    
    roundDamageA = 0; roundDamageB = 0;
    roundControlA = 0; roundControlB = 0;
  }

  void _calculateJudgesDecision(Fighter fighterA, Fighter fighterB) {
    if (totalScoreA > totalScoreB) { fightWinner = fighterA; winMethod = "DEC"; _generatePostFightStats(fighterA, fighterB, "Decisión Unánime"); } 
    else if (totalScoreB > totalScoreA) { fightWinner = fighterB; winMethod = "DEC"; _generatePostFightStats(fighterA, fighterB, "Decisión Unánime"); } 
    else { winMethod = "DRAW"; _generatePostFightStats(fighterA, fighterB, "Empate Mayoritario"); }
  }

  void _generatePostFightStats(Fighter fA, Fighter fB, String decisionString) {
    String winnerName = fightWinner != null ? "🏆 VICTORIA DE ${fightWinner!.name.toUpperCase()} 🏆" : "🤝 EMPATE 🤝";
    matchResult = """
$winnerName
Vía: $decisionString

📊 ESTADÍSTICAS OFICIALES:
[ ${fA.name} ] vs [ ${fB.name} ]
Golpes Totales: $strikesA  --  $strikesB
Golpes Significativos: $sigStrikesA  --  $sigStrikesB
Derribos Completados: $takedownsA  --  $takedownsB
Intentos de Sumisión: $subAttemptsA  --  $subAttemptsB
Knockdowns (Caídas): $knockdownsA  --  $knockdownsB
Cortes Sufridos: ${cutsA.length}  --  ${cutsB.length}

📜 TARJETAS DE LOS JUECES:
${judgesScorecards.join('\n')}
Puntuación Final: $totalScoreA - $totalScoreB
    """;
  }
}