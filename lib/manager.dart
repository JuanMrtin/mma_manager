import 'fighter.dart';
import 'gym.dart';
import 'league.dart';
import 'agent.dart'; 
import 'shop.dart'; 
import 'dart:math';

// ========================================================================
// --- CLASES DE APOYO (EVENTOS, OFERTAS Y CALENDARIO) ---
// ========================================================================

class RandomEvent {
  String title;
  String description;
  String optionA;
  String optionB;
  Function(Manager) onOptionA;
  Function(Manager) onOptionB;

  RandomEvent(this.title, this.description, this.optionA, this.optionB, this.onOptionA, this.onOptionB);
}

class LeagueOffer {
  League league;
  int fights;
  int purse; 
  bool isRenewal; 
  LeagueOffer(this.league, this.fights, this.purse, {this.isRenewal = false});
}

class FightOffer {
  Fighter opponent;
  int targetWeek;
  int targetMonth;
  int targetYear;
  int purse;
  FightOffer(this.opponent, this.targetWeek, this.targetMonth, this.targetYear, this.purse);
}

class ScheduledFight {
  Fighter opponent;
  int targetWeek;
  int targetMonth;
  int targetYear;
  int basePurse;
  ScheduledFight(this.opponent, this.targetWeek, this.targetMonth, this.targetYear, this.basePurse);
  String get dateString => "Semana $targetWeek - Mes $targetMonth / $targetYear";
}

// ========================================================================
// --- CLASE MANAGER (EL NÚCLEO DE LA SIMULACIÓN) ---
// ========================================================================

class Manager {
  String name;
  int money;
  Fighter currentFighter;
  
  // Tiempo
  int week; 
  int month;
  int year;
  
  // Entorno
  Gym? currentGym; 
  League? currentLeague; 
  int fightsLeftOnContract; 
  int contractSize; 
  int currentContractPurse; 
  int rejectedFights; 
  
  // Equipo
  Agent currentAgent;
  Sponsor currentSponsor; 
  Cornerman currentCorner;
  GymStaff currentStaff; // NUEVO: Staff especializado del gimnasio 

  // Estado del Juego
  List<Fighter> _globalFighters = [];
  LeagueOffer? currentLeagueOffer;
  FightOffer? currentOffer;
  ScheduledFight? scheduledFight;
  RandomEvent? pendingEvent; 

  // Salud y Ritmo
  int injuredWeeks = 0; 
  int weeksSinceLastFight = 10; 
  double fatigue = 0.0; // NUEVO: Acumulación de cansancio (0 a 100)

  // Variables temporales de pelea
  int activePursePenalty = 0; 
  double fightStatMultiplier = 1.0; 

  // NUEVO: Árbitro asignado a la pelea
  Referee? assignedReferee;

  // NUEVO: Historial de noticias sociales (Trash Talk / Prensa)
  List<String> socialNewsFeed = [];

  Manager({
    required this.name,
    this.money = 10000, 
    required this.currentFighter,
    this.week = 1,
    this.year = 2026,
    this.month = 4, 
    this.currentLeague,
    this.fightsLeftOnContract = 0,
    this.contractSize = 0,
    this.currentContractPurse = 0,
    this.rejectedFights = 0,
  }) : currentAgent = availableAgents[0],
       currentSponsor = availableSponsors[0],
       currentCorner = availableCorners[0],
       currentStaff = availableStaff[0] {
         currentLeagueOffer = LeagueOffer(availableLeagues[0], 3, availableLeagues[0].basePurse); 
       }

  String get currentDate => "Semana $week, Mes $month / $year";

  void initGlobalFighters(List<Fighter> fighters) {
    _globalFighters = fighters;
  }

  // ========================================================================
  // --- MOTOR DE TIEMPO Y EVENTOS ---
  // ========================================================================
  void advanceWeek() {
    week++;
    weeksSinceLastFight++; 
    
    if (injuredWeeks > 0) injuredWeeks--;

    // Recuperación pasiva de fatiga por el paso del tiempo
    fatigue = (fatigue - 5.0).clamp(0.0, 100.0);

    if (week > 4) {
      week = 1;
      month++;
      
      // Cobros y Pagos Mensuales
      if (currentGym != null && money >= currentGym!.monthlyCost) {
        money -= currentGym!.monthlyCost;
      }
      
      // Coste mensual del staff especializado
      if (currentStaff.monthlyCost > 0 && money >= currentStaff.monthlyCost) {
        money -= currentStaff.monthlyCost;
      }
      
      // Gastos de estilo de vida (si tienes mucho dinero, gastas más)
      int lifestyleCost = 500;
      if (money > 100000) lifestyleCost = 5000;
      else if (money > 50000) lifestyleCost = 2000;
      money -= lifestyleCost;
      
      money += currentSponsor.monthlyIncome;

      // Edad y Declive
      if (month == 6 || month == 12) currentFighter.applyAgeDecline();
      if (month > 12) { month = 1; year++; currentFighter.age++; }
    }

    // EVENTOS ALEATORIOS (Rol y Decisiones) - 12% de probabilidad
    if (pendingEvent == null && injuredWeeks == 0 && Random().nextInt(100) < 12) {
      _generateRandomEvent();
    }

    // OFERTAS DE LIGA
    if (currentLeague == null && currentLeagueOffer == null) {
      if (Random().nextInt(100) < 40) _generateLeagueOffer();
    } 
    // OFERTAS DE PELEA (Ritmo realista)
    else if (currentLeague != null && fightsLeftOnContract > 0 && scheduledFight == null && currentOffer == null) {
      int restNeeded = currentFighter.history.isEmpty ? 4 : 8; // La primera pelea llega antes
      if (weeksSinceLastFight > restNeeded) {
        if (Random().nextInt(100) < 55) _generateFightOffer();
      }
    }
  }

  void _generateRandomEvent() {
    Random rng = Random();
    int r = rng.nextInt(15); // Ampliado a 15 eventos masivos

    switch (r) {
      case 0:
        pendingEvent = RandomEvent(
          "Polémica en Redes", "Un rival del top 10 insulta a tu equipo por Twitter. La prensa espera tu respuesta.", 
          "Atacar (Ganas Fama, Pierdes Moral)", "Ignorarlo (+Disciplina)",
          (m) { m.currentFighter.charisma += 5; m.currentFighter.morale -= 10; m.pendingEvent = null; },
          (m) { m.currentFighter.discipline += 3; m.pendingEvent = null; }
        ); break;
      case 1:
        pendingEvent = RandomEvent(
          "Grabación Comercial", "Tu sponsor quiere que grabes un anuncio. Te pagarán \$5,000, pero perderás esta semana de entrenamiento.", 
          "Aceptar (\$5K)", "Rechazar (Entrenar)",
          (m) { m.money += 5000; m.injuredWeeks = 1; m.pendingEvent = null; }, 
          (m) { m.currentFighter.morale += 5; m.pendingEvent = null; }
        ); break;
      case 2:
        pendingEvent = RandomEvent(
          "Intoxicación", "Cenaste marisco en mal estado. Llevas dos días en el baño.", 
          "Ir al hospital (-\$1000)", "Aguantar (-20 Moral)",
          (m) { m.money -= 1000; m.pendingEvent = null; },
          (m) { m.currentFighter.morale -= 20; m.pendingEvent = null; }
        ); break;
      case 3:
        pendingEvent = RandomEvent(
          "Control USADA", "Aparecen agentes antidopaje a las 5:00 AM para sacarte sangre. Estás limpio, pero no te dejan dormir.", 
          "Cooperar tranquilo", "Quejarte a la prensa (+Fama, -Disciplina)",
          (m) { m.currentFighter.discipline += 2; m.pendingEvent = null; },
          (m) { m.currentFighter.charisma += 5; m.currentFighter.discipline -= 5; m.pendingEvent = null; }
        ); break;
      case 4:
        pendingEvent = RandomEvent(
          "Pelea de Bar", "Un borracho intenta pegarte en un pub. Tienes que reaccionar rápido.", 
          "Someterlo suavemente (+Fama)", "Huir (Pierdes Fama, Cero riesgo)",
          (m) { 
             if(rng.nextBool()) { m.currentFighter.charisma += 8; } 
             else { m.injuredWeeks = 1; m.currentFighter.morale -= 10; }
             m.pendingEvent = null; 
          },
          (m) { m.currentFighter.charisma -= 5; m.pendingEvent = null; }
        ); break;
      case 5:
        pendingEvent = RandomEvent(
          "Oportunidad de Hollywood", "Te ofrecen ser el villano en una película de acción B. Paga \$15,000 pero estarás 3 semanas de rodaje.", 
          "Aceptar (-\$15K, Baja 3 sem.)", "Rechazar (Foco en MMA)",
          (m) { m.money += 15000; m.injuredWeeks = 3; m.currentFighter.charisma += 10; m.pendingEvent = null; },
          (m) { m.currentFighter.discipline += 5; m.pendingEvent = null; }
        ); break;
      case 6:
        pendingEvent = RandomEvent(
          "Seminario Legendario", "GSP (Georges St-Pierre) da un seminario secreto en tu ciudad. Cuesta \$3,000 entrar.", 
          "Pagar y asistir (+Lucha e IQ)", "Demasiado caro",
          (m) { 
            if(m.money >= 3000) { m.money -= 3000; m.currentFighter.grappling += 2; m.currentFighter.fightIq += 3; }
            m.pendingEvent = null; 
          },
          (m) { m.pendingEvent = null; }
        ); break;
      case 7:
        pendingEvent = RandomEvent(
          "Visita al Orfanato", "Te invitan a dar una charla motivacional a niños sin hogar.", 
          "Ir (+Carisma, +Moral)", "No ir (Sin efecto)",
          (m) { m.currentFighter.charisma += 3; m.currentFighter.morale += 15; m.pendingEvent = null; },
          (m) { m.pendingEvent = null; }
        ); break;
      case 8:
        pendingEvent = RandomEvent(
          "Fisioterapeuta Mágico", "Un fisio local afirma poder curar tus micro-lesiones musculares por \$2,000.", 
          "Contratarlo (-Fatiga)", "No creerle",
          (m) { if(m.money >= 2000) { m.money -= 2000; m.fatigue = 0; m.currentFighter.morale += 10; } m.pendingEvent = null; },
          (m) { m.pendingEvent = null; }
        ); break;
      case 9:
        pendingEvent = RandomEvent(
          "Entrenamiento Extremo", "Tu entrenador te propone una sesión infernal tipo Navy SEAL.", 
          "Aceptar (+Cardio, Riesgo Lesión)", "Rechazar",
          (m) { 
            if(rng.nextInt(100) < 60) { m.currentFighter.cardio += 2; m.fatigue += 30; } 
            else { m.injuredWeeks = 2; m.fatigue += 40; }
            m.pendingEvent = null; 
          },
          (m) { m.currentFighter.discipline -= 2; m.pendingEvent = null; }
        ); break;
      default:
        // Evento base para rellenar
        pendingEvent = RandomEvent(
          "Día de Descanso", "Te despiertas sintiéndote increíblemente bien hoy.", 
          "Aprovechar para meditar", "Jugar videojuegos",
          (m) { m.currentFighter.fightIq += 1; m.fatigue -= 10; m.pendingEvent = null; },
          (m) { m.currentFighter.morale += 10; m.fatigue -= 15; m.pendingEvent = null; }
        ); break;
    }
  }

  // ========================================================================
  // --- DESCANSO Y RECUPERACIÓN (FATIGA) ---
  // ========================================================================
  void restFighter() {
    fatigue = (fatigue - 40.0).clamp(0.0, 100.0);
    currentFighter.morale = (currentFighter.morale + 10).clamp(0, 100);
    advanceWeek();
  }

  // ========================================================================
  // --- CORTE DE PESO (Afectado por Edad y Disciplina) ---
  // ========================================================================
  String attemptWeightCut(int aggressionLevel) {
    Random rng = Random();
    
    // Si eres mayor de 32 años, el corte es brutalmente más difícil.
    int agePenalty = currentFighter.age > 32 ? (currentFighter.age - 32) * 5 : 0;
    int successChance = currentFighter.discipline - agePenalty - (fatigue * 0.2).toInt();

    if (aggressionLevel == 0) { // Normal
      fightStatMultiplier = 1.0;
      activePursePenalty = 0;
      if (rng.nextInt(100) > successChance + 30) {
         fightStatMultiplier = 0.90; 
         return "Corte de peso agónico. Has dado el peso en la báscula, pero te has vaciado haciéndolo (-10% Stats).";
      }
      return "¡Corte de peso perfecto y profesional! Llegas en condiciones óptimas.";
    } 
    else if (aggressionLevel == 1) { // Extremo
      fightStatMultiplier = 1.15; // Pegas más fuerte por el tamaño
      activePursePenalty = 0;
      
      int cardioDrain = 30 + agePenalty; // Destroza el cardio
      int chinDrain = 20 + (agePenalty ~/ 2); // Secar el cerebro quita barbilla
      
      currentFighter.cardio = (currentFighter.cardio - cardioDrain).clamp(1, 100); 
      currentFighter.chin = (currentFighter.chin - chinDrain).clamp(1, 100); 
      
      if (rng.nextInt(100) > successChance) {
        // Fallaste incluso intentando el extremo
        activePursePenalty = 20;
        currentFighter.charisma = (currentFighter.charisma - 5).clamp(1, 100); 
        currentFighter.morale = (currentFighter.morale - 20).clamp(0, 100);
        return "¡DESASTRE! Hiciste un corte extremo, te destrozaste el cardio y AÚN ASÍ fallaste el peso. Multa del 20% y stats hundidas.";
      }
      return "Corte extremo completado. Eres un monstruo gigante para esta división, pero tu cardio y barbilla están comprometidos gravemente.";
    } 
    else { // Fallar a propósito (Ligero)
      fightStatMultiplier = 1.05; 
      activePursePenalty = 30; // Multa mayor por no intentarlo
      currentFighter.charisma = (currentFighter.charisma - 10).clamp(1, 100); 
      currentFighter.morale = (currentFighter.morale - 15).clamp(0, 100);
      return "¡Decidiste no cortar peso! Te sientes genial y fuerte, pero la liga está furiosa. Te penalizan con un 30% de la bolsa y pierdes fama.";
    }
  }

  // ========================================================================
  // --- MATCHMAKING AVANZADO Y CONTRATOS ---
  // ========================================================================
  void _generateLeagueOffer() {
    int myRep = currentFighter.reputation + currentAgent.reputationBonus;
    var validLeagues = availableLeagues.where((l) => myRep >= l.minReputation).toList();
    if (validLeagues.isNotEmpty) {
      validLeagues.sort((a, b) => b.prestige.compareTo(a.prestige));
      int index = validLeagues.length > 1 ? Random().nextInt(2) : 0;
      int fights = 2 + Random().nextInt(3); 
      currentLeagueOffer = LeagueOffer(validLeagues[index], fights, validLeagues[index].basePurse);
    }
  }

  void _generateFightOffer() {
    Fighter player = currentFighter;
    int prestige = currentLeague!.prestige;
    int minRank = 0; int maxRank = 99;
    
    if (prestige == 100) { minRank = 0; maxRank = 19; } 
    else if (prestige >= 75) { minRank = 20; maxRank = 49; } 
    else if (prestige >= 50) { minRank = 50; maxRank = 69; } 
    else if (prestige >= 25) { minRank = 70; maxRank = 84; } 
    else { minRank = 85; maxRank = 99; } 

    List<Fighter> availableOpponents = _globalFighters.where((f) => 
      f.weightClass == player.weightClass && f.rank >= minRank && f.rank <= maxRank && f.name != player.name
    ).toList();
    
    availableOpponents.sort((a, b) => a.rank.compareTo(b.rank));
    
    Fighter opponent;
    Random rng = Random();
    
    // --- DEBUT GARANTIZADO: Si es 0-0, siempre un novato nivel 50 ---
    if (player.wins == 0 && player.losses == 0 && player.draws == 0) {
      opponent = Fighter(
        name: "Novato Local",
        nickname: "El Principiante",
        age: 22,
        weightClass: player.weightClass,
        striking: 48, grappling: 50, submissions: 45, takedownDefense: 52,
        power: 50, cardio: 55, chin: 60, discipline: 55, injuryProneness: 60,
        fightIq: 48, charisma: 30,
      );
      int weeksAhead = 4 + rng.nextInt(3);
      int tWeek = week; int tMonth = month; int tYear = year;
      for (int i = 0; i < weeksAhead; i++) { tWeek++; if (tWeek > 4) { tWeek = 1; tMonth++; if (tMonth > 12) { tMonth = 1; tYear++; } } }
      currentOffer = FightOffer(opponent, tWeek, tMonth, tYear, currentContractPurse);
      return;
    }

    if (availableOpponents.isEmpty) {
      opponent = Fighter(name: "Peleador Local", nickname: "Rookie", age: 22, weightClass: player.weightClass, striking: 65, grappling: 65, submissions: 60, takedownDefense: 65, power: 65, cardio: 70, chin: 75, discipline: 80, injuryProneness: 80, fightIq: 70, charisma: 50);
    } else {
      bool wonLast = player.history.isNotEmpty && player.history.first.result == "W";
      int winStreak = player.winStreak;

      // Lógica hiperrealista de posiciones
      if (player.rank == 0) {
        // El campeón DEFIENDE contra el Top 1 al 5
        var contenders = availableOpponents.where((o) => o.rank >= 1 && o.rank <= 5).toList();
        opponent = contenders.isNotEmpty ? contenders[rng.nextInt(contenders.length)] : availableOpponents.first;
      } else if (winStreak >= 3) {
        // Eliminatoria por el título (Title Eliminator)
        var topGuys = availableOpponents.where((o) => o.rank < player.rank && o.rank <= player.rank - 5).toList();
        opponent = topGuys.isNotEmpty ? topGuys.first : availableOpponents.first;
      } else if (wonLast) {
        // Subiendo en los rankings
        var higherRanked = availableOpponents.where((o) => o.rank < player.rank).toList();
        opponent = higherRanked.isNotEmpty ? higherRanked[rng.nextInt(higherRanked.length > 3 ? 3 : higherRanked.length)] : availableOpponents.first;
      } else {
        // Perdiste la última, te dan a alguien de más abajo para recuperarte
        var lowerRanked = availableOpponents.where((o) => o.rank >= player.rank).toList();
        opponent = lowerRanked.isNotEmpty ? lowerRanked[rng.nextInt(lowerRanked.length > 4 ? 4 : lowerRanked.length)] : availableOpponents.last;
      }
    }

    // Calcular fecha de la pelea
    int weeksAhead = 5 + rng.nextInt(6); // 5 a 10 semanas para hacer campamento
    int tWeek = week; int tMonth = month; int tYear = year;
    for (int i = 0; i < weeksAhead; i++) { tWeek++; if (tWeek > 4) { tWeek = 1; tMonth++; if (tMonth > 12) { tMonth = 1; tYear++; } } }
    
    // La bolsa sube si eres campeón
    int finalPurse = currentContractPurse;
    if (player.rank == 0) finalPurse = (finalPurse * 2.5).toInt(); 

    currentOffer = FightOffer(opponent, tWeek, tMonth, tYear, finalPurse);
  }

  void acceptLeagueOffer() {
    if (currentLeagueOffer != null) {
      currentLeague = currentLeagueOffer!.league;
      fightsLeftOnContract = currentLeagueOffer!.fights;
      contractSize = currentLeagueOffer!.fights;
      currentContractPurse = currentLeagueOffer!.purse;
      rejectedFights = 0; 
      currentLeagueOffer = null;
    }
  }

  void declineLeagueOffer() { currentLeagueOffer = null; }

  void acceptOffer() {
    if (currentOffer != null) {
      scheduledFight = ScheduledFight(currentOffer!.opponent, currentOffer!.targetWeek, currentOffer!.targetMonth, currentOffer!.targetYear, currentOffer!.purse);
      currentOffer = null;
      // Asignar árbitro aleatorio
      assignedReferee = availableReferees[Random().nextInt(availableReferees.length)];
      // Añadir noticia al feed
      _addSocialNews("¡${currentFighter.name} firma pelea contra ${scheduledFight!.opponent.name} en ${currentLeague?.name ?? 'liga local'}!");
    }
  }

  void declineOffer() {
    if (rejectedFights < 3) { rejectedFights++; currentOffer = null; }
  }

  // ========================================================================
  // --- SISTEMA DE REDES SOCIALES Y TRASH TALK ---
  // ========================================================================
  void _addSocialNews(String news) {
    socialNewsFeed.insert(0, news);
    if (socialNewsFeed.length > 10) socialNewsFeed.removeLast();
  }

  String doTrashTalk() {
    if (scheduledFight == null) return "No hay ningún rival con quien hacer trash talk.";
    currentFighter.trashTalkPending = true;
    currentFighter.wasRespectfulPending = false;
    String msg = "${currentFighter.name} destruye a ${scheduledFight!.opponent.name} en redes sociales. Los medios enloquecen.";
    _addSocialNews(msg);
    return msg;
  }

  String beRespectful() {
    if (scheduledFight == null) return "No hay ningún rival al que respetar públicamente.";
    currentFighter.wasRespectfulPending = true;
    currentFighter.trashTalkPending = false;
    String msg = "${currentFighter.name} muestra respeto hacia ${scheduledFight!.opponent.name} en una entrevista. Los fans aplauden la clase.";
    _addSocialNews(msg);
    return msg;
  }

  void resolveTrashTalkAfterFight(bool playerWon) {
    if (currentFighter.trashTalkPending) {
      if (playerWon) {
        currentFighter.charisma = (currentFighter.charisma + 8).clamp(1, 100);
        currentFighter.gainFollowers(50000);
        _addSocialNews("¡${currentFighter.name} cumplió su palabra! Las redes explotan con su victoria. +50K seguidores.");
      } else {
        currentFighter.morale = (currentFighter.morale - 25).clamp(0, 100);
        currentFighter.charisma = (currentFighter.charisma - 5).clamp(1, 100);
        currentFighter.gainFollowers(-10000);
        _addSocialNews("El trash talk de ${currentFighter.name} vuelve como un boomerang. Pierde credibilidad y seguidores.");
      }
    } else if (currentFighter.wasRespectfulPending) {
      if (playerWon) {
        currentFighter.charisma = (currentFighter.charisma + 3).clamp(1, 100);
        currentFighter.gainFollowers(15000);
        _addSocialNews("Victoria con clase de ${currentFighter.name}. Los patrocinadores se interesan. +15K seguidores.");
      } else {
        currentFighter.morale = (currentFighter.morale - 10).clamp(0, 100);
        currentFighter.gainFollowers(5000); // Incluso en derrota digna, ganas fans
        _addSocialNews("${currentFighter.name} pierde, pero lo hace con dignidad. Respeto ganado. +5K seguidores.");
      }
    }
    currentFighter.trashTalkPending = false;
    currentFighter.wasRespectfulPending = false;
  }

  // ========================================================================
  // --- CALLOUT: PEDIR PELEA TRAS VICTORIA ESPECTACULAR ---
  // ========================================================================
  String callOutFighter(Fighter target) {
    if (scheduledFight != null) return "Ya tienes una pelea firmada. No puedes hacer callout ahora.";
    if (currentLeague == null || fightsLeftOnContract <= 0) return "Necesitas contrato activo para hacer un callout.";
    
    // Solo si ganaste el último combate de forma espectacular (KO o Sub)
    if (currentFighter.history.isEmpty) return "Necesitas historial de peleas primero.";
    var lastFight = currentFighter.history.first;
    if (lastFight.result != "W") return "Solo puedes hacer callout después de una victoria.";
    if (lastFight.method != "KO" && lastFight.method != "SUB") return "El callout solo funciona tras victorias espectaculares (KO o Sumisión).";

    // El promotor acepta si el target tiene rango cercano al tuyo
    bool promotorAccepta = (target.rank - currentFighter.rank).abs() <= 5;
    if (promotorAccepta) {
      Random rng = Random();
      int weeksAhead = 6 + rng.nextInt(5);
      int tWeek = week; int tMonth = month; int tYear = year;
      for (int i = 0; i < weeksAhead; i++) { tWeek++; if (tWeek > 4) { tWeek = 1; tMonth++; if (tMonth > 12) { tMonth = 1; tYear++; } } }
      currentOffer = FightOffer(target, tWeek, tMonth, tYear, currentContractPurse);
      _addSocialNews("¡CALLOUT ACEPTADO! ${currentFighter.name} desafía a ${target.name}. ¡La promotora lo hace oficial!");
      return "¡La promotora acepta! Recibirás la oferta formal para pelear contra ${target.name}.";
    } else {
      _addSocialNews("${currentFighter.name} llama a ${target.name}, pero la promotora rechaza el matchmaking.");
      return "La promotora rechaza el callout. La diferencia de ranking es demasiado grande.";
    }
  }

  int weeksUntilFight() {
    if (scheduledFight == null) return 0;
    int currentAbs = week + (month * 4) + (year * 48);
    int fightAbs = scheduledFight!.targetWeek + (scheduledFight!.targetMonth * 4) + (scheduledFight!.targetYear * 48);
    return fightAbs - currentAbs;
  }

  String signWithLeague(League targetLeague) {
    if (fightsLeftOnContract > 0) return "Rechazado. Aún tienes contrato.";
    int myRep = currentFighter.reputation + currentAgent.reputationBonus;
    if (myRep < targetLeague.minReputation) return "Rechazado. Necesitas ${targetLeague.minReputation} Atractivo Comercial.";

    currentLeague = targetLeague;
    scheduledFight = null; currentOffer = null; currentLeagueOffer = null; rejectedFights = 0;
    
    int margin = myRep - targetLeague.minReputation;
    if (margin <= 5) fightsLeftOnContract = 1; 
    else if (margin <= 20) fightsLeftOnContract = 2; 
    else fightsLeftOnContract = 4; 
    
    contractSize = fightsLeftOnContract;
    currentContractPurse = targetLeague.basePurse;
    return "¡CONTRATO FIRMADO!";
  }

  void evaluateContractRenewal(int originalSize) {
    if (currentLeague == null) return;
    int wins = 0; int counted = 0;
    for (var record in currentFighter.history) {
        if (record.leagueName == currentLeague!.name) {
            if (record.result == "W") wins++;
            counted++;
        }
        if (counted >= originalSize) break;
    }
    
    if (wins >= (originalSize / 2.0).ceil()) {
        int newPurse = (currentContractPurse * 1.30).toInt();
        currentLeagueOffer = LeagueOffer(currentLeague!, originalSize + 1, newPurse, isRenewal: true);
    } else if (wins > 0) {
        int newPurse = (currentContractPurse * 0.85).toInt();
        currentLeagueOffer = LeagueOffer(currentLeague!, originalSize, newPurse, isRenewal: true);
    } else currentLeagueOffer = null; 
    
    currentLeague = null; 
  }

  // ========================================================================
  // --- ENTRENAMIENTOS Y CAMPAMENTOS CON FATIGA ---
  // ========================================================================
  String conductTargetedTraining(String focus) {
    if (injuredWeeks > 0) return "Estás lesionado. Debes descansar obligatoriamente.";
    if (currentGym == null) return "Únete a un gimnasio primero.";
    if (fatigue >= 100) return "Estás EXHAUSTO. No puedes entrenar más sin descansar.";

    Random rng = Random();
    
    // Penalización por fatiga en las lesiones (reducida por fisioterapeuta)
    double fatigueInjuryMultiplier = 1.0 + (fatigue / 50.0); 
    int injuryRisk = rng.nextInt(100);
    
    // El fisioterapeuta reduce el riesgo efectivo
    double effectiveInjuryProneness = currentFighter.injuryProneness - currentStaff.injuryReduction;
    
    if (injuryRisk > (effectiveInjuryProneness + 45) / fatigueInjuryMultiplier) { 
       injuredWeeks = 2 + rng.nextInt(4); 
       if (scheduledFight != null && weeksUntilFight() <= injuredWeeks) {
          String opponentName = scheduledFight!.opponent.name;
          scheduledFight = null; assignedReferee = null;
          advanceWeek();
          return "LESION GRAVE POR SOBREENTRENAMIENTO: Baja medica de $injuredWeeks semanas. Combate vs $opponentName CANCELADO POR LESION.";
       }
       advanceWeek(); return "LESION GRAVE: Baja medica obligatoria de $injuredWeeks semanas.";
    } else if (injuryRisk > (effectiveInjuryProneness + 30) / fatigueInjuryMultiplier) { 
       injuredWeeks = 1;
       if (scheduledFight != null && weeksUntilFight() <= injuredWeeks) {
          String opponentName = scheduledFight!.opponent.name;
          scheduledFight = null; assignedReferee = null;
          advanceWeek();
          return "LESION LEVE pero la pelea vs $opponentName queda muy cerca. Combate CANCELADO POR LESION.";
       }
       advanceWeek(); return "LESION LEVE: Un tiron te deja fuera 1 semana.";
    }

    // Ganancia afectada por disciplina y mermada por fatiga
    int baseChance = (currentGym?.qualityMultiplier ?? 1) * 8; 
    if (currentFighter.discipline > 85) baseChance += 5;
    baseChance = (baseChance * (1.0 - (fatigue / 150.0))).toInt(); 

    bool improved = false;
    if (rng.nextInt(100) < baseChance) {
      improved = true;
      switch(focus) {
        case 'striking': currentFighter.striking = (currentFighter.striking + 1).clamp(1, 100); break;
        case 'grappling': currentFighter.grappling = (currentFighter.grappling + 1).clamp(1, 100); break;
        case 'submissions': currentFighter.submissions = (currentFighter.submissions + 1).clamp(1, 100); break;
        case 'defense': currentFighter.takedownDefense = (currentFighter.takedownDefense + 1).clamp(1, 100); break;
        case 'power': currentFighter.power = (currentFighter.power + 1).clamp(1, currentFighter.maxPower); break;
        case 'cardio': currentFighter.cardio = (currentFighter.cardio + 1).clamp(1, currentFighter.maxCardio); break;
        case 'chin': currentFighter.chin = (currentFighter.chin + 1).clamp(1, currentFighter.maxChin); break;
      }
    }

    fatigue = (fatigue + 15.0).clamp(0.0, 100.0); // Entrenar suma mucha fatiga
    advanceWeek();
    
    if (improved) return "¡Gran semana! Tu $focus ha mejorado +1. (Fatiga: ${fatigue.toInt()}%)";
    return "Semana dura completada sin mejoras visibles. (Fatiga: ${fatigue.toInt()}%)";
  }

  String conductCamp(int weeks) {
    if (currentGym == null) return "Únete a un gimnasio primero.";
    int injuries = 0; bool statImproved = false; Random rng = Random();

    for (int i = 0; i < weeks; i++) {
      if (injuredWeeks > 0) { advanceWeek(); continue; }
      
      double fMod = 1.0 + (fatigue / 50.0);
      int injuryRisk = rng.nextInt(100);
      
      if (injuryRisk > (currentFighter.injuryProneness + 35) / fMod) {
        injuredWeeks = 1 + rng.nextInt(2); injuries += injuredWeeks;
      } else {
        int baseChance = (currentGym?.qualityMultiplier ?? 1) * 12;
        baseChance = (baseChance * (1.0 - (fatigue / 150.0))).toInt();
        
        if (rng.nextInt(100) < baseChance) {
          statImproved = true; int randStat = rng.nextInt(4);
          if (randStat == 0) currentFighter.striking = (currentFighter.striking + 1).clamp(1, 100);
          else if (randStat == 1) currentFighter.grappling = (currentFighter.grappling + 1).clamp(1, 100);
          else if (randStat == 2) currentFighter.cardio = (currentFighter.cardio + 1).clamp(1, currentFighter.maxCardio);
          else currentFighter.power = (currentFighter.power + 1).clamp(1, currentFighter.maxPower);
        }
      }
      fatigue = (fatigue + 10.0).clamp(0.0, 100.0);
      advanceWeek();
    }

    if (injuries > 0) {
      if (scheduledFight != null && weeksUntilFight() < 0) {
        scheduledFight = null; return "¡DESASTRE TOTAL! Te destrozaste entrenando y perdiste la pelea.";
      }
      return "Campamento infernal. Lesionado $injuries semana(s). (Fatiga: ${fatigue.toInt()}%)";
    }
    return statImproved ? "¡Campamento perfecto y con mejoras! (Fatiga: ${fatigue.toInt()}%)" : "Campamento completado. (Fatiga: ${fatigue.toInt()}%)";
  }
}