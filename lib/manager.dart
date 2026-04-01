import 'fighter.dart';
import 'gym.dart';
import 'league.dart';
import 'agent.dart'; // Importamos el nuevo archivo
import 'dart:math';

class Manager {
  String name;
  int money;
  Fighter currentFighter;
  int year;
  int month;
  Gym? currentGym; 
  League? currentLeague; 
  int fightsLeftOnContract; 
  
  // --- NUEVO: SISTEMA DE REPRESENTANTES ---
  Agent currentAgent;

  Manager({
    required this.name,
    this.money = 10000, 
    required this.currentFighter,
    this.year = 2026,
    this.month = 4, 
    this.currentLeague,
    this.fightsLeftOnContract = 0, 
  }) : currentAgent = availableAgents[0]; // Por defecto empiezas sin agente

  String get currentDate => "$month/$year";

  void advanceMonth() {
    month++;
    if (month > 12) {
      month = 1;
      year++;
      currentFighter.age++; 
    }
  }

  // --- REVISIÓN: Contratos basados en Reputación + Bonus del Agente ---
  String signWithLeague(League targetLeague) {
    if (fightsLeftOnContract > 0) {
      return "Rechazado. Aún tienes $fightsLeftOnContract peleas con ${currentLeague!.acronym}.";
    }
    
    // Calculamos la reputación total: El valor del peleador + El enchufe del agente
    int myRep = currentFighter.reputation + currentAgent.reputationBonus;
    
    if (myRep < targetLeague.minReputation) {
      return "Rechazado. La ${targetLeague.acronym} exige un Atractivo Comercial de ${targetLeague.minReputation} (Tienes $myRep). ¡Busca finalizaciones o un mejor agente!";
    }

    currentLeague = targetLeague;
    
    int margin = myRep - targetLeague.minReputation;
    if (margin <= 5) {
      fightsLeftOnContract = 1; 
    } else if (margin <= 20) {
      fightsLeftOnContract = 2; 
    } else {
      fightsLeftOnContract = 4; 
    }

    return "¡CONTRATO FIRMADO! La ${targetLeague.acronym} te ficha por $fightsLeftOnContract peleas.";
  }

  String conductTrainingCamp() {
    if (currentGym == null) return "Primero debes unirte a un gimnasio.";
    if (money < currentGym!.monthlyCost) return "Fondos insuficientes para pagar el gimnasio.";

    money -= currentGym!.monthlyCost;
    advanceMonth(); 

    Random rng = Random();
    int injuryRisk = rng.nextInt(100);
    if (injuryRisk > currentFighter.injuryProneness + 30) {
      return "¡DESASTRE! Lesión en el entrenamiento. Pierdes el mes.";
    }

    int baseImprovement = currentGym!.qualityMultiplier;
    if (currentFighter.discipline > 85) baseImprovement += 1; 
    
    if (currentGym!.specialty == GymSpecialty.striking) {
      currentFighter.striking = (currentFighter.striking + baseImprovement + 1).clamp(1, 100);
      currentFighter.power = (currentFighter.power + baseImprovement).clamp(1, 100);
      currentFighter.takedownDefense = (currentFighter.takedownDefense + 1).clamp(1, 100);
    } else if (currentGym!.specialty == GymSpecialty.grappling) {
      currentFighter.grappling = (currentFighter.grappling + baseImprovement + 1).clamp(1, 100);
      currentFighter.submissions = (currentFighter.submissions + baseImprovement).clamp(1, 100);
      currentFighter.cardio = (currentFighter.cardio + 1).clamp(1, 100);
    } else {
      currentFighter.striking = (currentFighter.striking + baseImprovement).clamp(1, 100);
      currentFighter.grappling = (currentFighter.grappling + baseImprovement).clamp(1, 100);
      currentFighter.cardio = (currentFighter.cardio + baseImprovement).clamp(1, 100);
      currentFighter.takedownDefense = (currentFighter.takedownDefense + 1).clamp(1, 100);
    }

    return "Campamento completado. Stats mejoradas.";
  }
}