import 'dart:math';
import 'fighter.dart';

enum Tactic { balanced, seekKnockout, takedownHeavy, keepDistance }
enum ActionType { strike, takedown, clinch, groundAndPound, submission, standUp }

class FightEngine {
  final Random rng = Random();
  
  bool isFightOnGround = false;
  int currentRound = 1;
  int currentMinute = 1;
  int maxRounds = 3; 
  bool isFinished = false;
  String matchResult = "";

  Fighter? fightWinner;
  String winMethod = ""; // "KO", "SUB", "DEC", "DRAW"

  int scoreFighterA = 0;
  int scoreFighterB = 0;

  String playNextMinute(Fighter fighterA, Tactic tacticA, Fighter fighterB, Tactic tacticB) {
    if (isFinished) return "El combate ya ha terminado.";

    bool aIsAttacking = rng.nextBool();
    Fighter attacker = aIsAttacking ? fighterA : fighterB;
    Fighter defender = aIsAttacking ? fighterB : fighterA;
    Tactic attackerTactic = aIsAttacking ? tacticA : tacticB;

    ActionType action = _determineIntendedAction(attacker, attackerTactic);
    String narrative = _executeAction(action, attacker, defender, attackerTactic);

    if (aIsAttacking) scoreFighterA += 1;
    else scoreFighterB += 1;

    if (narrative.contains("KO") || narrative.contains("TKO")) {
      isFinished = true;
      fightWinner = attacker;
      winMethod = "KO";
      matchResult = "Victoria de ${attacker.name} por KO/TKO (R$currentRound).";
      return "$narrative\n\n*** FIN DEL COMBATE ***\n$matchResult";
    } else if (narrative.contains("TAPEAAAA")) {
      isFinished = true;
      fightWinner = attacker;
      winMethod = "SUB";
      matchResult = "Victoria de ${attacker.name} por Sumisión (R$currentRound).";
      return "$narrative\n\n*** FIN DEL COMBATE ***\n$matchResult";
    }

    String timeInfo = "[Round $currentRound | Minuto $currentMinute] ";
    _advanceClock(fighterA, fighterB);

    return timeInfo + narrative;
  }

  void _advanceClock(Fighter fighterA, Fighter fighterB) {
    currentMinute++;
    if (currentMinute > 5) {
      currentMinute = 1;
      currentRound++;
      isFightOnGround = false; 
      
      if (currentRound > maxRounds) {
        isFinished = true;
        _calculateJudgesDecision(fighterA, fighterB);
      }
    }
  }

  void _calculateJudgesDecision(Fighter fighterA, Fighter fighterB) {
    if (scoreFighterA > scoreFighterB) {
      fightWinner = fighterA;
      winMethod = "DEC";
      matchResult = "Victoria por Decisión para ${fighterA.name}.";
    } else if (scoreFighterB > scoreFighterA) {
      fightWinner = fighterB;
      winMethod = "DEC";
      matchResult = "Victoria por Decisión para ${fighterB.name}.";
    } else {
      winMethod = "DRAW";
      matchResult = "Combate declarado Empate.";
    }
  }

  ActionType _determineIntendedAction(Fighter attacker, Tactic tactic) {
    if (!isFightOnGround) {
      int strikeBonus = tactic == Tactic.seekKnockout ? 30 : 0;
      int grappleBonus = tactic == Tactic.takedownHeavy ? 30 : 0;
      int totalWeight = (attacker.striking + strikeBonus) + (attacker.grappling + grappleBonus) + 20; 
      int roll = rng.nextInt(totalWeight);
      if (roll < attacker.striking + strikeBonus) return ActionType.strike; 
      else if (roll < (attacker.striking + strikeBonus) + (attacker.grappling + grappleBonus)) return ActionType.takedown; 
      else return ActionType.clinch; 
    } else {
      int totalWeight = attacker.submissions + attacker.striking + attacker.takedownDefense;
      int roll = rng.nextInt(totalWeight);
      if (roll < attacker.submissions) return ActionType.submission; 
      else if (roll < attacker.submissions + attacker.striking) return ActionType.groundAndPound; 
      else return ActionType.standUp; 
    }
  }

  String _executeAction(ActionType action, Fighter attacker, Fighter defender, Tactic tactic) {
    switch (action) {
      case ActionType.strike: return _simulateStrike(attacker, defender, tactic);
      case ActionType.takedown: return _simulateTakedown(attacker, defender);
      case ActionType.clinch:
        attacker.currentStamina += 2.0; defender.currentStamina += 2.0;
        return "${attacker.name} presiona a ${defender.name} contra la reja.";
      case ActionType.groundAndPound: return _simulateGroundAndPound(attacker, defender);
      case ActionType.submission: return _simulateSubmission(attacker, defender);
      case ActionType.standUp: return _simulateStandUp(attacker, defender);
    }
  }

  String _simulateStrike(Fighter attacker, Fighter defender, Tactic tactic) {
    double powerModifier = tactic == Tactic.seekKnockout ? 1.5 : 1.0;
    double staminaCost = tactic == Tactic.seekKnockout ? 4.0 : 2.0;
    if (tactic == Tactic.keepDistance) staminaCost = 1.0; 
    int attackRoll = attacker.striking + rng.nextInt(20);
    int defenseRoll = defender.striking + rng.nextInt(20);

    if (attackRoll > defenseRoll) {
      double damage = ((attacker.power * powerModifier) / defender.chin) * (5 + rng.nextInt(10));
      defender.currentHeadHealth -= damage;
      attacker.currentStamina -= staminaCost; 
      if (defender.currentHeadHealth <= 0) {
        defender.currentHeadHealth = 0; 
        return "¡BOOOOM! ${attacker.name} conecta un gancho brutal. ¡${defender.name} CAE KO!";
      }
      if (damage > 15) return "¡Qué golpe! ${attacker.name} hace temblar a ${defender.name}.";
      else return "${attacker.name} conecta una buena combinación.";
    } else {
      attacker.currentStamina -= (staminaCost + 1.0); 
      return "${defender.name} esquiva los golpes.";
    }
  }

  String _simulateTakedown(Fighter attacker, Fighter defender) {
    int attackRoll = attacker.grappling + rng.nextInt(20);
    int defenseRoll = defender.takedownDefense + rng.nextInt(20); 
    attacker.currentStamina -= 4.0; defender.currentStamina -= 2.0;
    if (attackRoll > defenseRoll) {
      isFightOnGround = true; 
      return "¡Derribo! ${attacker.name} lleva el combate a la lona.";
    } else return "${defender.name} defiende el derribo.";
  }

  String _simulateGroundAndPound(Fighter attacker, Fighter defender) {
    int attackRoll = attacker.striking + attacker.grappling + rng.nextInt(20);
    int defenseRoll = defender.grappling + rng.nextInt(20);
    if (attackRoll > defenseRoll + 10) {
      double damage = (attacker.power / defender.chin) * (3 + rng.nextInt(8));
      defender.currentHeadHealth -= damage;
      attacker.currentStamina -= 3.0;
      if (defender.currentHeadHealth <= 0) {
        defender.currentHeadHealth = 0;
        return "¡${attacker.name} desata una tormenta de puñetazos! ¡TKO!";
      }
      return "${attacker.name} conecta codos desde la guardia.";
    } else return "${defender.name} amarra bien a ${attacker.name} en el suelo.";
  }

  String _simulateSubmission(Fighter attacker, Fighter defender) {
    int attackRoll = attacker.submissions + rng.nextInt(20);
    int defenseRoll = defender.grappling + rng.nextInt(20); 
    attacker.currentStamina -= 5.0; 
    if (attackRoll > defenseRoll + 20) return "¡${attacker.name} encaja la llave! ¡${defender.name} TAPEAAAA!";
    else if (attackRoll > defenseRoll) return "¡Peligro! ${attacker.name} intenta una sumisión.";
    else return "${defender.name} defiende la estrangulación.";
  }

  String _simulateStandUp(Fighter attacker, Fighter defender) {
    int attackRoll = attacker.takedownDefense + rng.nextInt(20);
    int defenseRoll = defender.grappling + rng.nextInt(20);
    if (attackRoll > defenseRoll) {
      isFightOnGround = false; 
      return "¡Gran trabajo! ${attacker.name} se pone de pie.";
    } else {
      attacker.currentStamina -= 3.0;
      return "${attacker.name} intenta levantarse, pero ${defender.name} mantiene la presión.";
    }
  }
}