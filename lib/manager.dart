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
// --- OFERTA DE PATROCINIO (llega como evento, no como menú) ---
// ========================================================================
class SponsorOffer {
  Sponsor sponsor;
  String pitch; // Texto narrativo de la oferta
  SponsorOffer(this.sponsor, this.pitch);
}

// ========================================================================
// --- MAPA DE PELEADORES POR LIGA (para matchmaking realista) ---
// ========================================================================
// Cada liga tiene su propio roster. El matchmaking SOLO usa peleadores
// que pertenecen a la liga actual del jugador.
// El índice usa el acronym de la Liga como clave.
Map<String, List<String>> leagueFighterNames = {
  // HDH - Honor & Glory MMA (España, Tier 1 debut)
  "HDH": [],  // Se rellena dinámicamente desde generateDatabase()

  // IFL - Iberian Fight League (España, la primera oferta siempre)
  "AFL": [],

  // WOW, AKO, GC — ligas de desarrollo
  "WOW": [],
  "AKO": [],
  "GC":  [],

  // VFC, SHO, ABYSS, SFC, CFC, HFA
  "VFC":   [],
  "SHO":   [],
  "ABYSS": [],
  "SFC":   [],
  "CFC":   [],
  "HFA":   [],

  // Tier 3
  "HEX":  [],
  "N1":   [],
  "GFN":  [],
  "CW":   [],
  "KOC":  [],

  // Tier 4
  "ACA":   [],
  "RISING":[],
  "FIRST": [],
  "PFL":   [],

  // UFA
  "UFA": [],
};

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
  GymStaff currentStaff;

  // Estado del Juego
  List<Fighter> _globalFighters = [];
  LeagueOffer? currentLeagueOffer;
  FightOffer? currentOffer;
  ScheduledFight? scheduledFight;
  RandomEvent? pendingEvent; 

  // NUEVO: Oferta de patrocinio pendiente (llega como evento)
  SponsorOffer? pendingSponsorOffer;

  // Sistema amateur
  // Las 3 primeras peleas son amateurs: no cuentan en el récord profesional
  // pero sí en el historial narrativo. Después de completarlas, se pasa a profesional.
  bool isProfessional = false;      // false = aún amateur
  int amateurFightsCompleted = 0;   // 0-3
  int amateurFightsTotal = 3;       // Siempre 3 peleas de debut amateur
  List<FightRecord> amateurHistory = []; // Historial separado amateur

  // Salud y Ritmo
  int injuredWeeks = 0; 
  int weeksSinceLastFight = 10; 
  double fatigue = 0.0;

  // Variables temporales de pelea
  int activePursePenalty = 0; 
  double fightStatMultiplier = 1.0; 

  // Árbitro asignado a la pelea
  Referee? assignedReferee;

  // Historial de noticias sociales
  List<String> socialNewsFeed = [];

  // Rastreo interno para que las ofertas de patrocinio no se repitan
  Set<String> _offeredSponsorNames = {};

  // Primera oferta de liga garantizada (IFL)
  bool _firstLeagueOfferSent = false;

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
         // Al inicio: la primera "liga" amateur es HDH (se gestiona aparte)
         // No se muestra oferta de liga al principio; el sistema amateur arranca solo.
       }

  String get currentDate => "Semana $week, Mes $month / $year";

  void initGlobalFighters(List<Fighter> fighters) {
    _globalFighters = fighters;
  }

  // ========================================================================
  // --- ROSTERS POR LIGA (para matchmaking realista) ---
  // Devuelve los peleadores de la base de datos que pertenecen a esa liga
  // basándose en su rank y la lógica de prestige de la liga.
  // ========================================================================
  List<Fighter> _getFightersForLeague(League league) {
    // Filtramos por clase de peso y rango de rank que corresponde al prestige de la liga
    int minRank, maxRank;

    if (league.prestige >= 95) {
      minRank = 0; maxRank = 19;        // UFA: top 20 mundiales
    } else if (league.prestige >= 80) {
      minRank = 20; maxRank = 49;       // Tier 4 élite
    } else if (league.prestige >= 60) {
      minRank = 50; maxRank = 69;       // Tier 3 europeo
    } else if (league.prestige >= 40) {
      minRank = 70; maxRank = 79;       // Tier 2 cantera
    } else if (league.prestige >= 15) {
      minRank = 80; maxRank = 89;       // Tier 1 regional alto
    } else {
      minRank = 90; maxRank = 99;       // HDH/IFL: debut, los más flojos
    }

    return _globalFighters.where((f) =>
      f.weightClass == currentFighter.weightClass &&
      f.rank >= minRank &&
      f.rank <= maxRank &&
      f.name != currentFighter.name
    ).toList();
  }

  // ========================================================================
  // --- MOTOR DE TIEMPO Y EVENTOS ---
  // ========================================================================
  void advanceWeek() {
    week++;
    weeksSinceLastFight++; 
    
    if (injuredWeeks > 0) injuredWeeks--;

    fatigue = (fatigue - 5.0).clamp(0.0, 100.0);

    if (week > 4) {
      week = 1;
      month++;
      
      if (currentGym != null && money >= currentGym!.monthlyCost) {
        money -= currentGym!.monthlyCost;
      }
      
      if (currentStaff.monthlyCost > 0 && money >= currentStaff.monthlyCost) {
        money -= currentStaff.monthlyCost;
      }
      
      int lifestyleCost = 500;
      if (money > 100000) lifestyleCost = 5000;
      else if (money > 50000) lifestyleCost = 2000;
      money -= lifestyleCost;
      
      money += currentSponsor.monthlyIncome;

      if (month == 6 || month == 12) currentFighter.applyAgeDecline();
      if (month > 12) { month = 1; year++; currentFighter.age++; }
    }

    // EVENTOS ALEATORIOS
    if (pendingEvent == null && injuredWeeks == 0 && Random().nextInt(100) < 12) {
      _generateRandomEvent();
    }

    // OFERTA DE PATROCINIO (evento independiente, no bloquea otros)
    if (pendingSponsorOffer == null && Random().nextInt(100) < 8) {
      _tryGenerateSponsorOffer();
    }

    // ── FASE AMATEUR ──────────────────────────────────────────────────────
    if (!isProfessional) {
      // Mientras sea amateur, se generan peleas de la HDH automáticamente
      if (scheduledFight == null && currentOffer == null) {
        int restNeeded = amateurFightsCompleted == 0 ? 3 : 6;
        if (weeksSinceLastFight > restNeeded) {
          if (Random().nextInt(100) < 60) _generateAmateurFightOffer();
        }
      }
      return; // No hacemos nada más en fase amateur
    }

    // ── FASE PROFESIONAL ──────────────────────────────────────────────────

    // Primera oferta de liga: siempre IFL (Iberian Fight League)
    if (!_firstLeagueOfferSent && currentLeague == null && currentLeagueOffer == null) {
      League ifl = availableLeagues.firstWhere((l) => l.acronym == "AFL");
      currentLeagueOffer = LeagueOffer(ifl, 3, ifl.basePurse);
      _firstLeagueOfferSent = true;
      _addSocialNews("¡La Iberian Fight League contacta con tu equipo! Han seguido tu trayectoria amateur.");
      return;
    }

    // Ofertas de liga posteriores
    if (currentLeague == null && currentLeagueOffer == null && _firstLeagueOfferSent) {
      if (Random().nextInt(100) < 35) _generateLeagueOffer();
    } 
    // Ofertas de pelea (solo dentro de la promotora actual)
    else if (currentLeague != null && fightsLeftOnContract > 0 && scheduledFight == null && currentOffer == null) {
      int restNeeded = currentFighter.history.isEmpty ? 4 : 8;
      if (weeksSinceLastFight > restNeeded) {
        if (Random().nextInt(100) < 55) _generateFightOffer();
      }
    }
  }

  // ========================================================================
  // --- PELEAS AMATEUR ---
  // ========================================================================

  void _generateAmateurFightOffer() {
    Random rng = Random();
    Fighter player = currentFighter;

    // Los rivales amateur son peleadores de la HDH (los más flojos del juego, rank 90-99)
    List<Fighter> amateurPool = _globalFighters.where((f) =>
      f.weightClass == player.weightClass &&
      f.rank >= 90 &&
      f.rank <= 99 &&
      f.name != player.name
    ).toList();

    Fighter opponent;

    if (amateurPool.isEmpty || amateurFightsCompleted == 0) {
      // Primer debut: rival más flojo del pool con nombre real (no "Novato Local")
      // Si hay pool, cogemos el de peor rank. Si no, lo generamos.
      if (amateurPool.isNotEmpty) {
        amateurPool.sort((a, b) => b.rank.compareTo(a.rank)); // el de mayor rank = el más flojo
        opponent = amateurPool.first;
      } else {
        // Fallback con nombres realistas (del estilo HDH)
        List<String> debutNames = [
          "Paco Mena", "Santi Vera", "Kike Torres", "Rubén Alonso",
          "Adri Calvo", "Nacho Serrano", "Fran Campos", "Javi Moreno"
        ];
        List<String> debutNicks = [
          "El Duro", "La Roca", "El Rayo", "El Muro", "El Toro", "El Fiero"
        ];
        opponent = Fighter(
          name: debutNames[rng.nextInt(debutNames.length)],
          nickname: debutNicks[rng.nextInt(debutNicks.length)],
          age: 20 + rng.nextInt(6),
          weightClass: player.weightClass,
          striking: 42 + rng.nextInt(10),
          grappling: 40 + rng.nextInt(10),
          submissions: 38 + rng.nextInt(10),
          takedownDefense: 42 + rng.nextInt(10),
          power: 44 + rng.nextInt(10),
          cardio: 48 + rng.nextInt(10),
          chin: 52 + rng.nextInt(10),
          discipline: 50 + rng.nextInt(15),
          injuryProneness: 60 + rng.nextInt(15),
          fightIq: 42 + rng.nextInt(10),
          charisma: 25 + rng.nextInt(15),
        );
      }
    } else if (amateurFightsCompleted == 1) {
      // Segunda pelea: rival ligeramente más fuerte
      amateurPool.sort((a, b) => a.rank.compareTo(b.rank));
      int idx = amateurPool.length > 3 ? rng.nextInt(3) : 0;
      opponent = amateurPool.isEmpty ? _generateGenericAmateurFighter(player, rng, 55) : amateurPool[idx];
    } else {
      // Tercera pelea: el más peligroso de los amateurs (puede haber sorpresa)
      if (amateurPool.isNotEmpty) {
        amateurPool.sort((a, b) => a.rank.compareTo(b.rank));
        opponent = amateurPool.first;
      } else {
        opponent = _generateGenericAmateurFighter(player, rng, 65);
      }
    }

    int weeksAhead = 3 + rng.nextInt(3);
    int tWeek = week; int tMonth = month; int tYear = year;
    for (int i = 0; i < weeksAhead; i++) {
      tWeek++;
      if (tWeek > 4) { tWeek = 1; tMonth++; if (tMonth > 12) { tMonth = 1; tYear++; } }
    }

    // Las peleas amateur no tienen bolsa (o es simbólica)
    currentOffer = FightOffer(opponent, tWeek, tMonth, tYear, 0);
    _addSocialNews("Honor & Glory MMA te ofrece tu pelea amateur #${amateurFightsCompleted + 1} vs ${opponent.name}.");
  }

  Fighter _generateGenericAmateurFighter(Fighter player, Random rng, int baseStat) {
    List<String> names = [
      "Paco Mena", "Santi Vera", "Kike Torres", "Rubén Alonso",
      "Adri Calvo", "Nacho Serrano", "Fran Campos", "Javi Moreno",
      "Toni Reyes", "Sergio Blas", "Dani Leal", "Marcos Peña"
    ];
    List<String> nicks = ["El Duro", "La Roca", "El Rayo", "El Muro", "El Toro", "El Fiero", "El Lobo"];
    return Fighter(
      name: names[rng.nextInt(names.length)],
      nickname: nicks[rng.nextInt(nicks.length)],
      age: 20 + rng.nextInt(8),
      weightClass: player.weightClass,
      striking: baseStat + rng.nextInt(10),
      grappling: baseStat - 2 + rng.nextInt(10),
      submissions: baseStat - 5 + rng.nextInt(8),
      takedownDefense: baseStat + rng.nextInt(8),
      power: baseStat + rng.nextInt(8),
      cardio: baseStat + rng.nextInt(10),
      chin: baseStat + 5 + rng.nextInt(8),
      discipline: 50 + rng.nextInt(20),
      injuryProneness: 55 + rng.nextInt(20),
      fightIq: baseStat - 5 + rng.nextInt(10),
      charisma: 20 + rng.nextInt(20),
    );
  }

  /// Llámalo desde la pantalla de pelea DESPUÉS de resolver el combate amateur.
  void resolveAmateurFight(bool playerWon, FightRecord record) {
    amateurFightsCompleted++;
    amateurHistory.insert(0, record);
    weeksSinceLastFight = 0;

    if (amateurFightsCompleted >= amateurFightsTotal) {
      isProfessional = true;
      _addSocialNews("¡${currentFighter.name} completa su etapa amateur con ${_getAmateurRecord()}! "
          "La Iberian Fight League ya está mirando.");
    } else {
      String situacion = playerWon
          ? "Victoria en la pelea amateur ${amateurFightsCompleted}. "
              "El equipo técnico está contento."
          : "Derrota en amateur. Toca trabajar más en el campamento.";
      _addSocialNews(situacion);
    }
  }

  String _getAmateurRecord() {
    int w = amateurHistory.where((r) => r.result == "W").length;
    int l = amateurHistory.where((r) => r.result == "L").length;
    int d = amateurHistory.where((r) => r.result == "D").length;
    return "$w-$l-$d (Amateur)";
  }

  // ========================================================================
  // --- PATROCINIOS COMO OFERTAS (llegan solas, no como menú) ---
  // ========================================================================

  // Lista extendida de patrocinadores con umbrales de reputación
  static final List<Sponsor> _allPossibleSponsors = [
    // Nivel 0 - sin reputación
    Sponsor("Protectores Íñigo", "Un herrero local que fabrica protecciones. Te da equipo gratis.", 150, 0),
    Sponsor("Bar El Rincón del Luchador", "El bar de tu barrio quiere que lleves su logo en el shorts.", 200, 0),
    Sponsor("GymWear Outlet", "Marca de ropa de gym sin nombre. Pagan poco pero pagan.", 250, 0),
    Sponsor("Suplementos Nakamura", "Proteínas baratas pero funcionales. Incluye caja mensual.", 400, 5),
    Sponsor("Zapatillas ProFight", "Fabricante local de calzado de artes marciales.", 350, 3),

    // Nivel 1 - pequeña reputación
    Sponsor("Gimnasio Local Toro Loco", "Te pagan por llevar su logo y dar clases 2h/semana.", 600, 10),
    Sponsor("RumbleGear España", "Ropa técnica de calidad media. Muy seguidos en Instagram.", 800, 12),
    Sponsor("CBD Recovery", "Sponsor de recuperación muscular. Muy de moda.", 700, 10),
    Sponsor("Casino Online Fortuna", "Dinero fácil, aunque genera polémica. 10% de bonificación.", 900, 15),
    Sponsor("IronBody Nutrition", "Empresa de nutrición deportiva regional con buena imagen.", 1000, 15),
    Sponsor("Tap Out España", "La franquicia llega a España. Contrato de imagen de categoría media.", 1200, 18),

    // Nivel 2 - reputación media
    Sponsor("Marca de Suplementos EliteStack", "Descuentos y un fijo mensual. Distribución nacional.", 1500, 28),
    Sponsor("Monster Energy (regional)", "Acuerdo regional de distribución. Tu cara en las latas locales.", 2000, 30),
    Sponsor("Reebok Combat", "División de combate de Reebok. Mejora tu imagen de marca.", 2200, 32),
    Sponsor("Vodka Nemov (patrocinio ruso)", "Marca de vodka que patrocina a luchadores europeos. Polémico.", 1800, 25),
    Sponsor("Apuestas BetMMA", "Plataforma de apuestas deportivas. Muy agresivos con la publicidad.", 2500, 35),

    // Nivel 3 - reputación alta
    Sponsor("Bebida Energética THUNDERX", "Contrato regional. Tu propia lata edición limitada.", 3500, 55),
    Sponsor("UFC Gym Official", "Asociación con la cadena de gyms oficial. Presencia global.", 4000, 60),
    Sponsor("Oakley Combat", "Gafas, accesorios y ropa técnica de alta gama.", 5000, 65),
    Sponsor("Hayabusa Premium", "Fabricante de equipos de gama alta. Los mejores guantes del mercado.", 4500, 58),

    // Nivel 4 - élite
    Sponsor("Ropa Deportiva Global AlphaFit", "Contrato de estrella mundial. Apareces en vallas en 3 países.", 8000, 90),
    Sponsor("Volkswagen Combat (sponsor coches)", "El grupo Volkswagen patrocina a luchadores de élite europeos.", 10000, 95),
    Sponsor("Crypto.Fight", "Plataforma de criptomonedas que patrocina al top 10 mundial.", 12000, 100),
    Sponsor("Nike Fighting", "El acuerdo más grande del deporte de combate. Icónico.", 15000, 110),
  ];

  void _tryGenerateSponsorOffer() {
    int myRep = currentFighter.reputation + currentAgent.reputationBonus;
    Random rng = Random();

    // Filtra los que puedes optar y que no te hayan ofrecido ya
    List<Sponsor> eligible = _allPossibleSponsors.where((s) =>
      s.monthlyIncome > currentSponsor.monthlyIncome && // Solo si mejora al actual
      myRep >= s.minReputation &&
      !_offeredSponsorNames.contains(s.name)
    ).toList();

    if (eligible.isEmpty) return;

    // Escoge uno aleatorio de los elegibles (con ligero sesgo a los más cercanos a tu rep)
    eligible.sort((a, b) => a.minReputation.compareTo(b.minReputation));
    int pickIndex = rng.nextInt(eligible.length > 3 ? 3 : eligible.length);
    Sponsor chosen = eligible[pickIndex];

    List<String> pitches = [
      "Su agente de marketing te llama directamente. '${chosen.name} quiere tu cara en su campaña.'",
      "Correo urgente: '${chosen.name} te ha seguido durante tus últimas peleas. Queremos hablar.'",
      "Tu mánager te avisa: '${chosen.name} ha hecho una oferta. Tienes 48 horas para decidir.'",
      "Mensaje en Instagram: '${chosen.name} te ha enviado una propuesta de patrocinio. Revisa tu email.'",
      "Rueda de prensa: un representante de ${chosen.name} te espera en el hotel del evento.",
    ];

    pendingSponsorOffer = SponsorOffer(chosen, pitches[rng.nextInt(pitches.length)]);
    _offeredSponsorNames.add(chosen.name);
  }

  /// Aceptar la oferta de patrocinio pendiente
  String acceptSponsorOffer() {
    if (pendingSponsorOffer == null) return "No hay oferta de patrocinio pendiente.";
    Sponsor s = pendingSponsorOffer!.sponsor;
    currentSponsor = s;
    pendingSponsorOffer = null;
    _addSocialNews("¡${currentFighter.name} firma con ${s.name}! Ingresos mensuales: \$${s.monthlyIncome}.");
    return "¡Contrato firmado con ${s.name}! Ganarás \$${s.monthlyIncome}/mes.";
  }

  /// Rechazar la oferta de patrocinio pendiente
  String declineSponsorOffer() {
    if (pendingSponsorOffer == null) return "No hay oferta pendiente.";
    String name = pendingSponsorOffer!.sponsor.name;
    pendingSponsorOffer = null;
    return "Has rechazado la oferta de $name. Puede que vuelvan a contactarte más adelante.";
  }

  // ========================================================================
  // --- EVENTOS ALEATORIOS ---
  // ========================================================================
  void _generateRandomEvent() {
    Random rng = Random();
    int r = rng.nextInt(15);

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
          "Aceptar (+\$15K, Baja 3 sem.)", "Rechazar (Foco en MMA)",
          (m) { m.money += 15000; m.injuredWeeks = 3; m.currentFighter.charisma += 10; m.pendingEvent = null; },
          (m) { m.currentFighter.discipline += 5; m.pendingEvent = null; }
        ); break;
      case 6:
        pendingEvent = RandomEvent(
          "Seminario Legendario", "GSP da un seminario secreto en tu ciudad. Cuesta \$3,000 entrar.", 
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
      case 10:
        pendingEvent = RandomEvent(
          "Documental de Netflix", "Un equipo de producción quiere grabarte durante un mes entero.", 
          "Aceptar (+Seguidores, +Carisma)", "Rechazar (Privacidad)",
          (m) { m.currentFighter.charisma += 8; m.currentFighter.gainFollowers(200000); m.injuredWeeks = 1; m.pendingEvent = null; },
          (m) { m.currentFighter.discipline += 3; m.pendingEvent = null; }
        ); break;
      case 11:
        pendingEvent = RandomEvent(
          "Rival Lesionado", "Tu próximo rival anuncia que está lesionado. La promotora busca sustituto.", 
          "Aceptar cualquier rival (más peligroso)", "Esperar al original",
          (m) { 
            // El sustituto será más fuerte de lo normal
            m.currentFighter.morale += 5; 
            m.pendingEvent = null; 
          },
          (m) { m.weeksSinceLastFight = 0; m.pendingEvent = null; } // Retrasa la pelea
        ); break;
      case 12:
        pendingEvent = RandomEvent(
          "Fan Acosador", "Un fan obsesionado con tu pareja te persigue a los entrenamientos.", 
          "Contratar seguridad (-\$3000)", "Ignorarlo (-Moral)",
          (m) { if(m.money >= 3000) { m.money -= 3000; } m.pendingEvent = null; },
          (m) { m.currentFighter.morale -= 20; m.pendingEvent = null; }
        ); break;
      case 13:
        pendingEvent = RandomEvent(
          "Oferta de Retiro Preventivo", "Un médico te recomienda tomarte 2 meses completos de descanso total.", 
          "Seguir su consejo (Descansas todo)", "Ignorarlo (Sigues entrenando)",
          (m) { m.injuredWeeks = 8; m.fatigue = 0; m.currentFighter.morale += 20; m.pendingEvent = null; },
          (m) { m.fatigue += 20; m.pendingEvent = null; }
        ); break;
      default:
        pendingEvent = RandomEvent(
          "Día de Descanso", "Te despiertas sintiéndote increíblemente bien hoy.", 
          "Aprovechar para meditar", "Jugar videojuegos",
          (m) { m.currentFighter.fightIq += 1; m.fatigue -= 10; m.pendingEvent = null; },
          (m) { m.currentFighter.morale += 10; m.fatigue -= 15; m.pendingEvent = null; }
        ); break;
    }
  }

  // ========================================================================
  // --- DESCANSO Y RECUPERACIÓN ---
  // ========================================================================
  void restFighter() {
    fatigue = (fatigue - 40.0).clamp(0.0, 100.0);
    currentFighter.morale = (currentFighter.morale + 10).clamp(0, 100);
    advanceWeek();
  }

  // ========================================================================
  // --- CORTE DE PESO ---
  // ========================================================================
  String attemptWeightCut(int aggressionLevel) {
    Random rng = Random();
    
    int agePenalty = currentFighter.age > 32 ? (currentFighter.age - 32) * 5 : 0;
    int successChance = currentFighter.discipline - agePenalty - (fatigue * 0.2).toInt();

    // El nutricionista reduce el impacto
    double weightCutMod = 1.0 - currentStaff.weightCutBonus;

    if (aggressionLevel == 0) {
      fightStatMultiplier = 1.0;
      activePursePenalty = 0;
      if (rng.nextInt(100) > successChance + 30) {
         fightStatMultiplier = 0.90; 
         return "Corte de peso agónico. Has dado el peso en la báscula, pero te has vaciado haciéndolo (-10% Stats).";
      }
      return "¡Corte de peso perfecto y profesional! Llegas en condiciones óptimas.";
    } 
    else if (aggressionLevel == 1) {
      fightStatMultiplier = 1.15;
      activePursePenalty = 0;
      
      int cardioDrain = ((30 + agePenalty) * weightCutMod).toInt();
      int chinDrain   = (((20 + (agePenalty ~/ 2))) * weightCutMod).toInt();
      
      currentFighter.cardio = (currentFighter.cardio - cardioDrain).clamp(1, 100); 
      currentFighter.chin   = (currentFighter.chin - chinDrain).clamp(1, 100); 
      
      if (rng.nextInt(100) > successChance) {
        activePursePenalty = 20;
        currentFighter.charisma = (currentFighter.charisma - 5).clamp(1, 100); 
        currentFighter.morale   = (currentFighter.morale - 20).clamp(0, 100);
        return "¡DESASTRE! Hiciste un corte extremo, te destrozaste el cardio y AÚN ASÍ fallaste el peso. Multa del 20% y stats hundidas.";
      }
      return "Corte extremo completado. Eres un monstruo gigante para esta división, pero tu cardio y barbilla están comprometidos gravemente.";
    } 
    else {
      fightStatMultiplier = 1.05; 
      activePursePenalty = 30;
      currentFighter.charisma = (currentFighter.charisma - 10).clamp(1, 100); 
      currentFighter.morale   = (currentFighter.morale - 15).clamp(0, 100);
      return "¡Decidiste no cortar peso! Te sientes genial y fuerte, pero la liga está furiosa. Te penalizan con un 30% de la bolsa y pierdes fama.";
    }
  }

  // ========================================================================
  // --- MATCHMAKING PROFESIONAL (solo peleadores de la promotora actual) ---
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
    if (currentLeague == null) return;

    Fighter player = currentFighter;
    Random rng = Random();

    // SOLO peleadores del roster de la liga actual
    List<Fighter> leagueRoster = _getFightersForLeague(currentLeague!);

    Fighter opponent;

    if (leagueRoster.isEmpty) {
      // Fallback: generamos rival genérico del nivel de la liga
      opponent = _generateLeagueLevelFighter(player, currentLeague!, rng);
    } else {
      opponent = _selectContextualOpponent(player, leagueRoster, rng);
    }

    // Fecha de la pelea
    int weeksAhead = _calculateCampWeeks(player, rng);
    int tWeek = week; int tMonth = month; int tYear = year;
    for (int i = 0; i < weeksAhead; i++) {
      tWeek++;
      if (tWeek > 4) { tWeek = 1; tMonth++; if (tMonth > 12) { tMonth = 1; tYear++; } }
    }
    
    int finalPurse = currentContractPurse;
    if (player.rank == 0) finalPurse = (finalPurse * 2.5).toInt(); 

    currentOffer = FightOffer(opponent, tWeek, tMonth, tYear, finalPurse);
    _addSocialNews("${currentLeague!.name} te ofrece pelear contra ${opponent.name} (${opponent.recordString}).");
  }

  /// Selecciona el rival más adecuado según el contexto del jugador
  Fighter _selectContextualOpponent(Fighter player, List<Fighter> roster, Random rng) {
    bool wonLast    = player.history.isNotEmpty && player.history.first.result == "W";
    bool lostLast   = player.history.isNotEmpty && player.history.first.result == "L";
    int  winStreak  = player.winStreak;
    bool comingOffKo = player.history.isNotEmpty &&
        (player.history.first.method == "KO" || player.history.first.method == "TKO (Cortes)");
    bool isUnbeaten = player.losses == 0 && player.wins >= 3;

    // Ordenamos por rank (ascendente = mejor rank = rival más duro)
    roster.sort((a, b) => a.rank.compareTo(b.rank));

    // ── CAMPEÓN: defiende contra los mejores de la liga ──
    if (player.rank == 0) {
      var contenders = roster.where((o) => o.rank >= 1 && o.rank <= 5).toList();
      if (contenders.isNotEmpty) return contenders[rng.nextInt(contenders.length)];
      return roster.first;
    }

    // ── INVICTO CON MÁS DE 3 VICTORIAS: rival duro para "bautizarte" ──
    if (isUnbeaten) {
      var hardOpps = roster.where((o) => o.rank <= player.rank + 5).toList();
      if (hardOpps.isNotEmpty) return hardOpps[rng.nextInt(hardOpps.length > 3 ? 3 : hardOpps.length)];
    }

    // ── RACHA DE 3+: Eliminatoria de título ──
    if (winStreak >= 3) {
      var topGuys = roster.where((o) => o.rank < player.rank).toList();
      if (topGuys.isNotEmpty) return topGuys.first;
    }

    // ── RACHA DE 2: Rival de nivel similar o ligeramente superior ──
    if (winStreak == 2) {
      var higherRanked = roster.where((o) => o.rank <= player.rank && o.rank >= player.rank - 8).toList();
      if (higherRanked.isNotEmpty) {
        return higherRanked[rng.nextInt(higherRanked.length > 3 ? 3 : higherRanked.length)];
      }
    }

    // ── VIENE DE GANAR (racha 1): Rival de rango cercano/superior ──
    if (wonLast && winStreak == 1) {
      var options = roster.where((o) => o.rank <= player.rank + 5).toList();
      if (options.isNotEmpty) {
        return options[rng.nextInt(options.length > 4 ? 4 : options.length)];
      }
    }

    // ── VIENE DE PERDER POR KO: Rival más flojo para recuperar confianza ──
    if (lostLast && comingOffKo) {
      var softerOpps = roster.where((o) => o.rank >= player.rank).toList();
      if (softerOpps.isNotEmpty) {
        softerOpps.sort((a, b) => b.rank.compareTo(b.rank)); // más flojos primero
        return softerOpps[rng.nextInt(softerOpps.length > 3 ? 3 : softerOpps.length)];
      }
    }

    // ── VIENE DE PERDER (no KO): Rival de nivel similar ──
    if (lostLast) {
      var lowerRanked = roster.where((o) => o.rank >= player.rank - 5).toList();
      if (lowerRanked.isNotEmpty) {
        return lowerRanked[rng.nextInt(lowerRanked.length > 4 ? 4 : lowerRanked.length)];
      }
    }

    // ── DEBUT EN LA LIGA: El rival más flojo del roster ──
    if (player.wins + player.losses + player.draws <= 2) {
      return roster.last;
    }

    // ── DEFAULT: Rival de rango parecido ──
    var midRanked = roster.where((o) =>
      o.rank >= player.rank - 10 && o.rank <= player.rank + 10
    ).toList();
    if (midRanked.isNotEmpty) {
      return midRanked[rng.nextInt(midRanked.length)];
    }

    return roster[rng.nextInt(roster.length)];
  }

  /// Genera un rival genérico del nivel apropiado a la liga (fallback)
  Fighter _generateLeagueLevelFighter(Fighter player, League league, Random rng) {
    int base = 50 + (league.prestige * 0.4).toInt(); // ~50 a 90 según prestige
    base = base.clamp(48, 92);

    List<String> genericNames = [
      "Paco Mena", "Santi Vera", "Kike Torres", "Rubén Alonso",
      "Adri Calvo", "Nacho Serrano", "Fran Campos", "Javi Moreno",
      "Leo Cardenas", "Omar Rivas", "Fer Castro", "Dani Robles",
    ];
    List<String> genericNicks = [
      "El Duro", "La Roca", "El Rayo", "El Muro", "El Toro", "El Lobo",
      "El Tigre", "El Puma", "El Jaguar", "El Cóndor", "El Asesino",
    ];

    return Fighter(
      name: genericNames[rng.nextInt(genericNames.length)],
      nickname: genericNicks[rng.nextInt(genericNicks.length)],
      age: 22 + rng.nextInt(14),
      weightClass: player.weightClass,
      striking: base + rng.nextInt(10),
      grappling: base - 5 + rng.nextInt(12),
      submissions: base - 8 + rng.nextInt(12),
      takedownDefense: base + rng.nextInt(10),
      power: base + rng.nextInt(10),
      cardio: base + rng.nextInt(10),
      chin: base + 5 + rng.nextInt(8),
      discipline: base + rng.nextInt(10),
      injuryProneness: 55 + rng.nextInt(25),
      fightIq: base - 5 + rng.nextInt(12),
      charisma: 30 + rng.nextInt(40),
    );
  }

  /// Cuántas semanas de campamento antes de la pelea (depende de situación)
  int _calculateCampWeeks(Fighter player, Random rng) {
    int base = 5 + rng.nextInt(4); // 5 a 8 semanas base

    // Si viene de lesión reciente, dan más tiempo
    if (injuredWeeks > 0) base += 3;

    // Si viene de KO, dan más tiempo para recuperarse
    if (player.history.isNotEmpty && player.history.first.method == "KO") base += 2;

    // Si estás en racha, los eventos son más inminentes
    if (player.winStreak >= 2) base = (base - 1).clamp(4, 12);

    return base;
  }

  // ========================================================================
  // --- GESTIÓN DE CONTRATOS ---
  // ========================================================================
  void acceptLeagueOffer() {
    if (currentLeagueOffer != null) {
      currentLeague = currentLeagueOffer!.league;
      fightsLeftOnContract = currentLeagueOffer!.fights;
      contractSize = currentLeagueOffer!.fights;
      currentContractPurse = currentLeagueOffer!.purse;
      rejectedFights = 0; 
      currentLeagueOffer = null;
      _addSocialNews("¡${currentFighter.name} firma contrato con ${currentLeague!.name} (${fightsLeftOnContract} peleas)!");
    }
  }

  void declineLeagueOffer() { 
    currentLeagueOffer = null; 
  }

  void acceptOffer() {
    if (currentOffer != null) {
      scheduledFight = ScheduledFight(
        currentOffer!.opponent, currentOffer!.targetWeek,
        currentOffer!.targetMonth, currentOffer!.targetYear, currentOffer!.purse
      );
      currentOffer = null;
      assignedReferee = availableReferees[Random().nextInt(availableReferees.length)];
      _addSocialNews("¡${currentFighter.name} firma pelea contra ${scheduledFight!.opponent.name} en ${currentLeague?.name ?? 'Honor & Glory MMA'}!");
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
        currentFighter.morale   = (currentFighter.morale - 25).clamp(0, 100);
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
        currentFighter.gainFollowers(5000);
        _addSocialNews("${currentFighter.name} pierde, pero lo hace con dignidad. Respeto ganado. +5K seguidores.");
      }
    }
    currentFighter.trashTalkPending  = false;
    currentFighter.wasRespectfulPending = false;
  }

  // ========================================================================
  // --- CALLOUT ---
  // ========================================================================
  String callOutFighter(Fighter target) {
    if (scheduledFight != null) return "Ya tienes una pelea firmada. No puedes hacer callout ahora.";
    if (currentLeague == null || fightsLeftOnContract <= 0) return "Necesitas contrato activo para hacer un callout.";
    if (currentFighter.history.isEmpty) return "Necesitas historial de peleas primero.";
    var lastFight = currentFighter.history.first;
    if (lastFight.result != "W") return "Solo puedes hacer callout después de una victoria.";
    if (lastFight.method != "KO" && lastFight.method != "SUB") {
      return "El callout solo funciona tras victorias espectaculares (KO o Sumisión).";
    }

    // El target debe pertenecer al roster de la liga actual
    List<Fighter> leagueRoster = _getFightersForLeague(currentLeague!);
    bool targetInLeague = leagueRoster.any((f) => f.name == target.name);
    if (!targetInLeague) {
      return "Ese peleador no está en ${currentLeague!.name}. La promotora no puede hacer el matchmaking.";
    }

    bool promotorAccepta = (target.rank - currentFighter.rank).abs() <= 5;
    if (promotorAccepta) {
      Random rng = Random();
      int weeksAhead = 6 + rng.nextInt(5);
      int tWeek = week; int tMonth = month; int tYear = year;
      for (int i = 0; i < weeksAhead; i++) {
        tWeek++;
        if (tWeek > 4) { tWeek = 1; tMonth++; if (tMonth > 12) { tMonth = 1; tYear++; } }
      }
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
    if (myRep < targetLeague.minReputation) {
      return "Rechazado. Necesitas ${targetLeague.minReputation} Reputación.";
    }

    currentLeague = targetLeague;
    scheduledFight = null; currentOffer = null; currentLeagueOffer = null; rejectedFights = 0;
    
    int margin = myRep - targetLeague.minReputation;
    if (margin <= 5) fightsLeftOnContract = 1; 
    else if (margin <= 20) fightsLeftOnContract = 2; 
    else fightsLeftOnContract = 4; 
    
    contractSize = fightsLeftOnContract;
    currentContractPurse = targetLeague.basePurse;
    _addSocialNews("¡CONTRATO FIRMADO con ${targetLeague.name} (${targetLeague.acronym})!");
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
    } else {
        currentLeagueOffer = null; 
    }
    
    currentLeague = null; 
  }

  // ========================================================================
  // --- ENTRENAMIENTO Y CAMPAMENTOS ---
  // ========================================================================
  String conductTargetedTraining(String focus) {
    if (injuredWeeks > 0) return "Estás lesionado. Debes descansar obligatoriamente.";
    if (currentGym == null) return "Únete a un gimnasio primero.";
    if (fatigue >= 100) return "Estás EXHAUSTO. No puedes entrenar más sin descansar.";

    Random rng = Random();
    
    double fatigueInjuryMultiplier = 1.0 + (fatigue / 50.0); 
    int injuryRisk = rng.nextInt(100);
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
       advanceWeek(); return "LESION LEVE: Un tirón te deja fuera 1 semana.";
    }

    // Bonus del entrenador de striking
    int strikingStaffBonus = (focus == 'striking') ? currentStaff.strikingBonus : 0;
    int baseChance = (currentGym?.qualityMultiplier ?? 1) * 8 + strikingStaffBonus; 
    if (currentFighter.discipline > 85) baseChance += 5;
    baseChance = (baseChance * (1.0 - (fatigue / 150.0))).toInt(); 

    bool improved = false;
    if (rng.nextInt(100) < baseChance) {
      improved = true;
      switch(focus) {
        case 'striking':    currentFighter.striking        = (currentFighter.striking + 1).clamp(1, 100); break;
        case 'grappling':   currentFighter.grappling       = (currentFighter.grappling + 1).clamp(1, 100); break;
        case 'submissions': currentFighter.submissions     = (currentFighter.submissions + 1).clamp(1, 100); break;
        case 'defense':     currentFighter.takedownDefense = (currentFighter.takedownDefense + 1).clamp(1, 100); break;
        case 'power':       currentFighter.power           = (currentFighter.power + 1).clamp(1, currentFighter.maxPower); break;
        case 'cardio':      currentFighter.cardio          = (currentFighter.cardio + 1).clamp(1, currentFighter.maxCardio); break;
        case 'chin':        currentFighter.chin            = (currentFighter.chin + 1).clamp(1, currentFighter.maxChin); break;
      }
    }

    fatigue = (fatigue + 15.0).clamp(0.0, 100.0);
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
    return statImproved
        ? "¡Campamento perfecto y con mejoras! (Fatiga: ${fatigue.toInt()}%)"
        : "Campamento completado. (Fatiga: ${fatigue.toInt()}%)";
  }
}