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
  bool isFirstPro; // Primer contrato pro: solo se puede aceptar
  LeagueOffer(this.league, this.fights, this.purse, {this.isRenewal = false, this.isFirstPro = false});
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
// --- SISTEMA DE RANKINGS POR LIGA ---
// ========================================================================
class LeagueChampion {
  String leagueAcronym;
  String weightClass;
  String fighterName;
  int defenses;      // Veces que ha defendido el título
  int monthWon;      // Mes en que ganó el título
  int yearWon;
  LeagueChampion(this.leagueAcronym, this.weightClass, this.fighterName,
      {this.defenses = 0, this.monthWon = 1, this.yearWon = 2026});
}

// ========================================================================
// --- SISTEMA DE PATROCINIOS CON DURACIÓN ---
// ========================================================================
class ActiveSponsorContract {
  Sponsor sponsor;
  int monthsTotal;     // Duración total del contrato
  int monthsRemaining; // Meses que quedan
  int monthSigned;
  int yearSigned;
  ActiveSponsorContract(this.sponsor, this.monthsTotal, this.monthsRemaining,
      this.monthSigned, this.yearSigned);
  bool get isExpiring => monthsRemaining <= 2;
  String get durationLabel => monthsTotal >= 12
      ? '${monthsTotal ~/ 12} año(s)'
      : '$monthsTotal meses';
}

// ========================================================================
// --- TWEET / PUBLICACIÓN DE REDES SOCIALES ---
// ========================================================================
class SocialPost {
  String author;     // Nombre del autor
  String handle;     // @handle
  String content;    // Texto del tweet
  String timeLabel;  // '2h', 'Ayer', etc.
  int likes;
  int retweets;
  bool isPlayer;     // true = es el jugador
  bool isHighlight;  // Pinned / destacado
  SocialPost({required this.author, required this.handle,
      required this.content, this.timeLabel = 'ahora',
      this.likes = 0, this.retweets = 0,
      this.isPlayer = false, this.isHighlight = false});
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
  // Roster en memoria por liga (clave: "ACRONYM_WeightClass") — se construye una vez
  final Map<String, List<Fighter>> _leagueRosters = {};
  LeagueOffer? currentLeagueOffer;
  FightOffer? currentOffer;
  ScheduledFight? scheduledFight;
  RandomEvent? pendingEvent; 

  // NUEVO: Oferta de patrocinio pendiente (llega como evento)
  SponsorOffer? pendingSponsorOffer;

// --- SISTEMA AMATEUR Y DEBUT ---
  // Las 3 primeras peleas son amateurs: no cuentan en el récord profesional
  // pero sí en el historial narrativo. Después de completarlas, se pasa a profesional.
  bool isProfessional = false;      // false = aún amateur
  int amateurFightsCompleted = 0;   // Contador de 0 a 3
  int amateurFightsTotal = 3;       // Siempre 3 peleas de debut amateur
  List<FightRecord> amateurHistory = []; // Historial separado amateur
  bool _firstLeagueOfferSent = false; // Control para el primer contrato pro (AFL)
   /// Getter/setter para el sistema de guardado.
  bool get firstLeagueOfferSent => _firstLeagueOfferSent;
  set firstLeagueOfferSent(bool v) => _firstLeagueOfferSent = v;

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

  // ── SISTEMA DE REDES SOCIALES ──
  List<SocialPost> socialFeed = [];

  // ── SISTEMA DE RANKINGS Y CAMPEONES ──
  // Campeón por liga+clase de peso. Clave: 'ACRONYM_WeightClass'
  final Map<String, LeagueChampion> leagueChampions = {};
  // Semanas desde el último title fight simulado por liga
  final Map<String, int> _weeksSinceLastTitleFight = {};

  // ── SISTEMA DE PATROCINIOS CON DURACIÓN ──
  ActiveSponsorContract? activeSponsorContract; // Contrato activo actual
  SponsorOffer? pendingRenewalOffer;             // Oferta de renovación

  // ── SATISFACCIÓN DE LA PROMOTORA ──
  int promoterSatisfaction = 50; // 0-100. Sube con victorias, baja con derrotas/rechazos

  // Rastreo interno para que las ofertas de patrocinio no se repitan
  final Set<String> _offeredSponsorNames = {};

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
         
         // --- PASO 1: OFERTA INICIAL OBLIGATORIA AFL AMATEUR ---
         // Buscamos AFL en la lista de ligas disponibles (sustituyendo a HDH)
         League? afl = availableLeagues.firstWhere(
           (l) => l.acronym == "AFL", 
           orElse: () => availableLeagues.first
         );
         
         // Generamos la oferta de bienvenida: 3 peleas, 0 euros (indicador de Amateur)
         // El jugador verá esto en la pantalla de inicio nada más empezar.
         currentLeagueOffer = LeagueOffer(afl, 3, 0); 
         
         _addSocialNews("¡Bienvenido al circuito! AFL España (Iberian Fight League) te ofrece un programa de 3 peleas AMATEUR para debutar.");
       }

  String get currentDate => "Semana $week, Mes $month / $year";

  void initGlobalFighters(List<Fighter> fighters) {
    _globalFighters = fighters;
    // Los rosters se construyen lazily en _getFightersForLeague
  }

  // ========================================================================
  // --- ROSTER EXCLUSIVO POR PROMOTORA ---
  // Cada organización tiene sus propios peleadores. La clave es
  // "ACRONYM_WeightClass" para que el roster sea consistente pero separado
  // por división de peso. Los rosters se construyen una sola vez y se cachean.
  // ========================================================================
  List<Fighter> _getFightersForLeague(League league) {
    final String key = "${league.acronym}_${currentFighter.weightClass}";
    if (!_leagueRosters.containsKey(key)) {
      _leagueRosters[key] = _buildLeagueRoster(league, currentFighter.weightClass);
    }
    return _leagueRosters[key]!
        .where((f) => f.name != currentFighter.name)
        .toList();
  }

  /// Construye el roster de una liga para una clase de peso concreta.
  /// - UFA: usa los fighters reales del top-20 de la base de datos.
  /// - HDH / AFL: divide los fighters de rank 99 (debut) entre las dos.
  /// - Resto: genera 10 fighters al nivel apropiado con nombres de la región.
  List<Fighter> _buildLeagueRoster(League league, String weightClass) {
    // ── UFA: élite mundial (rank 0-19) ──────────────────────────────────────
    if (league.acronym == "UFA") {
      return _globalFighters
          .where((f) => f.weightClass == weightClass && f.rank <= 19)
          .toList();
    }

    // ── HDH / AFL: debut amateur (rank 99) ──────────────────────────────────
    if (league.acronym == "HDH" || league.acronym == "AFL") {
      final allDebut = _globalFighters
          .where((f) => f.weightClass == weightClass && f.rank == 99)
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      final result = <Fighter>[];
      for (int i = 0; i < allDebut.length; i++) {
        final bool forHDH = i % 2 == 0;
        if ((league.acronym == "HDH" && forHDH) || (league.acronym == "AFL" && !forHDH)) {
          result.add(allDebut[i]);
        }
      }
      return result.isEmpty ? allDebut : result;
    }

    // ── Resto de ligas: usar peleadores reales de la base de datos ───────────
    // El rango de rank determina el tier de la liga según su prestige:
    //   prestige >= 70  → rank 20-49  (Tier 1: PFL, ONE, Bellator, ACA)
    //   prestige >= 48  → rank 50-69  (Tier 2: KSW, Rizin, Oktagon)
    //   prestige >= 20  → rank 70-74  (Tier 3: Cage Warriors, LFA)
    //   prestige < 20   → rank 75-98  (Tier 4: regionales, WOW, AKO, Shooto...)
    int rankMin, rankMax;
    if (league.prestige >= 70) {
      rankMin = 20; rankMax = 49;
    } else if (league.prestige >= 48) {
      rankMin = 50; rankMax = 69;
    } else if (league.prestige >= 20) {
      rankMin = 70; rankMax = 79;
    } else {
      rankMin = 80; rankMax = 98;
    }

    final List<Fighter> pool = _globalFighters
        .where((f) => f.weightClass == weightClass && f.rank >= rankMin && f.rank <= rankMax)
        .toList()
      ..sort((a, b) => a.rank.compareTo(b.rank));

    // Si hay peleadores reales disponibles, usarlos
    if (pool.isNotEmpty) return pool;

    // Fallback: si no hay suficientes reales para esta clase de peso,
    // ampliar el rango al tier completo (75-98)
    final List<Fighter> fallback = _globalFighters
        .where((f) => f.weightClass == weightClass && f.rank >= 75 && f.rank <= 98)
        .toList()
      ..sort((a, b) => a.rank.compareTo(b.rank));

    if (fallback.isNotEmpty) return fallback;

    // Último fallback: generar peleadores si la BD no tiene esa clase de peso
    final rng = Random(league.acronym.hashCode ^ weightClass.hashCode);
    return List.generate(10, (_) => _makeLeagueFighter(weightClass, league, rng));
  }

  /// Genera un fighter al nivel correcto para una liga concreta.
  Fighter _makeLeagueFighter(String weightClass, League league, Random rng) {
    // Rango de stats según prestige de la liga
    int base;
    int rankMin, rankMax;
    if (league.prestige >= 70) {
      base = 73; rankMin = 20; rankMax = 49;
    } else if (league.prestige >= 48) {
      base = 65; rankMin = 50; rankMax = 69;
    } else if (league.prestige >= 20) {
      base = 58; rankMin = 70; rankMax = 79;
    } else {
      base = 52; rankMin = 80; rankMax = 89;
    }
    final int spread = 8;

    final names = _namesByRegion(league.region);
    final nicks = _nicksByRegion(league.region);

    int wins   = rng.nextInt((base ~/ 10) + 4);
    int losses = rng.nextInt(wins + 2);
    int kos    = rng.nextInt((wins ~/ 2) + 1);
    int subs   = rng.nextInt((wins ~/ 2) + 1);
    if (kos + subs > wins) { kos = wins ~/ 2; subs = 0; }

    return Fighter(
      name:             names[rng.nextInt(names.length)],
      nickname:         nicks[rng.nextInt(nicks.length)],
      age:              21 + rng.nextInt(13),
      weightClass:      weightClass,
      striking:         (base - 2 + rng.nextInt(spread + 4)).clamp(45, 97),
      grappling:        (base - 4 + rng.nextInt(spread + 4)).clamp(44, 97),
      submissions:      (base - 6 + rng.nextInt(spread + 6)).clamp(40, 97),
      takedownDefense:  (base     + rng.nextInt(spread)).clamp(45, 97),
      power:            (base     + rng.nextInt(spread + 4)).clamp(45, 97),
      cardio:           (base - 3 + rng.nextInt(spread + 2)).clamp(44, 97),
      chin:             (base + 3  + rng.nextInt(spread)).clamp(48, 97),
      discipline:       (base - 5  + rng.nextInt(20)).clamp(50, 97),
      injuryProneness:  55 + rng.nextInt(25),
      fightIq:          (base - 4  + rng.nextInt(spread + 4)).clamp(44, 97),
      charisma:         25 + rng.nextInt(50),
    )
      ..rank   = rankMin + rng.nextInt(rankMax - rankMin + 1)
      ..wins   = wins
      ..losses = losses
      ..kos    = kos
      ..subs   = subs;
  }

  // Nombres por región para dar autenticidad a cada promotora
  List<String> _namesByRegion(String region) {
    switch (region) {
      case "Japón":
        return ["Kenta Suzuki", "Hiroshi Tanaka", "Yuki Watanabe", "Ryo Nakamura",
                "Takeshi Ito", "Kenji Sato", "Daiki Kobayashi", "Shota Yamamoto",
                "Ryota Inoue", "Kazuki Kimura", "Masato Hayashi", "Yosuke Fujiwara"];
      case "Rusia":
        return ["Alexei Volkov", "Dmitri Petrov", "Ivan Kozlov", "Sergei Nikitin",
                "Andrei Morozov", "Maxim Sokolov", "Pavel Egorov", "Viktor Popov",
                "Nikolai Orlov", "Artem Fedorov", "Ruslan Gusev", "Boris Lebedev"];
      case "EE.UU.":
        return ["Marcus Johnson", "Tyler Brooks", "Brandon Hayes", "Kyle Mitchell",
                "Jordan Davis", "Derek Thompson", "Austin Parker", "Cody Anderson",
                "Trevor Wilson", "Blake Carter", "Damon Harris", "Shane Mitchell"];
      case "Corea del Sur":
        return ["Kim Jae-won", "Lee Min-jun", "Park Sung-ho", "Choi Dong-hyun",
                "Jung Tae-yang", "Kang Hyun-soo", "Yoon Seok-jin", "Lim Chang-woo",
                "Han Ji-hoon", "Bae Sung-min", "Seo Kyung-jin", "Oh Hyun-tae"];
      case "Reino Unido":
        return ["Jack Collins", "Ryan Murphy", "Connor Walsh", "Danny Byrne",
                "Liam Fletcher", "Paul Gibson", "Sean Martin", "Craig Howard",
                "Luke Stevens", "Tom Bradley", "Gareth Price", "Neil Fitzgerald"];
      case "Polonia":
        return ["Michal Wisniewski", "Krzysztof Kowalski", "Arkadiusz Nowak",
                "Piotr Wojcik", "Lukasz Kaminski", "Rafal Lewandowski",
                "Bartosz Dabrowski", "Tomasz Zajac", "Maciej Szymanski", "Adam Wozniak"];
      case "Rep. Checa/Eslovaquia":
        return ["Jakub Novak", "Marek Svoboda", "Tomas Prochazka", "Ondrej Dvorak",
                "Martin Vlcek", "Lukas Horak", "Jan Benes", "Pavel Kolar",
                "Petr Stanek", "Michal Blazek", "Radek Cerny", "Filip Kriz"];
      case "Singapur/Asia":
        return ["Wei Xiao", "Li Jun", "Zhang Wei", "Chen Ming", "Liu Yang",
                "Rahul Singh", "Arjun Mehta", "Vikram Bose", "Dev Malhotra",
                "Kevin Tan", "Marcus Lim", "Ethan Ng"];
      case "África":
        return ["Moussa Diallo", "Abou Kone", "Yusuf Ibrahim", "Kwame Asante",
                "Amara Toure", "Ismail Hassan", "Chidi Okonkwo", "Seun Adeyemi",
                "Tunde Bakare", "Emeka Okafor", "Aliou Bah", "Samba Ndoye"];
      case "Latam/EE.UU.":
        return ["Carlos Mendoza", "Diego Herrera", "Rodrigo Lima", "Pablo Soto",
                "Miguel Acosta", "Alejandro Cruz", "Juan Vargas", "Sebastian Torres",
                "Mateo Flores", "Eduardo Rios", "Nico Vergara", "Bruno Figueroa"];
      default: // España
        return ["Paco Mena", "Santi Vera", "Kike Torres", "Ruben Alonso",
                "Adri Calvo", "Nacho Serrano", "Fran Campos", "Javi Moreno",
                "Toni Reyes", "Sergio Blas", "Pedro Ruiz", "Alberto Vidal"];
    }
  }

  List<String> _nicksByRegion(String region) {
    switch (region) {
      case "Japón":     return ["Shogun", "Samurai", "Dragon", "Thunder", "The Machine", "Iron Fist", "Ninja"];
      case "Rusia":     return ["El Oso", "Permafrost", "Iron Curtain", "Destroyer", "The Hammer", "Siberia"];
      case "EE.UU.":   return ["The Beast", "Iron Will", "Nightmare", "Viper", "The Predator", "Havoc"];
      case "Corea del Sur": return ["The Tiger", "Iron Man", "Dragon", "The Warrior", "Phoenix", "Storm"];
      case "Reino Unido":   return ["Bulldog", "The Lion", "Warrior", "Hammer", "The Destroyer", "Fury"];
      case "Polonia":  return ["Eagle", "Iron Fist", "Destroyer", "The Warrior", "Viking", "Warlord"];
      default:          return ["El Duro", "La Roca", "El Rayo", "El Muro", "El Toro", "El Lobo", "El Tigre"];
    }
  }

  // ========================================================================
  // --- MOTOR DE TIEMPO Y EVENTOS ---
  // ========================================================================
  void advanceWeek() {
    week++;
    weeksSinceLastFight++; 
    
    if (injuredWeeks > 0) injuredWeeks--;

    fatigue = (fatigue - 5.0).clamp(0.0, 100.0);

    // Lógica de cambio de mes
    if (week > 4) {
      week = 1;
      month++;
      
      // Pagos mensuales: siempre se aplican independientemente del saldo
      if (currentGym != null) money -= currentGym!.monthlyCost;
      if (currentStaff.monthlyCost > 0) money -= currentStaff.monthlyCost;
      
      // Coste de vida (escalonado y más realista)
      int lifestyleCost = 300;
      if (money > 100000)      lifestyleCost = 4000;
      else if (money > 50000)  lifestyleCost = 1500;
      else if (money > 10000)  lifestyleCost = 700;
      money -= lifestyleCost;
      
      // Ingresos de patrocinador
      money += currentSponsor.monthlyIncome;

      // ── TICK DEL CONTRATO DE PATROCINIO ──
      _tickSponsorContract();

      // ── LÍMITE DE DEUDA: no se puede caer por debajo de -5.000€ ──
      // Si llegás a ese punto la promotora no te ofrece peleas hasta que pagues.
      if (money < -5000) money = -5000;

      // Envejecimiento y declive
      if (month == 6 || month == 12) currentFighter.applyAgeDecline();
      if (month > 12) { 
        month = 1; 
        year++; 
        currentFighter.age++; 
      }
    }

    // Eventos aleatorios y patrocinios
    if (pendingEvent == null && injuredWeeks == 0 && Random().nextInt(100) < 12) {
      _generateRandomEvent();
    }
    if (pendingSponsorOffer == null && activeSponsorContract == null &&
        Random().nextInt(100) < 8) {
      _tryGenerateSponsorOffer();
    }
    // Simular peleas de título NPC (~2/año por liga)
    _simulateNpcTitleFights();
    // Post NPC ocasional
    if (Random().nextInt(100) < 20) _generateNpcPosts();

    // --- LÓGICA DE CARRERA (AMATEUR VS PROFESIONAL) ---
    
    
    // --- LÓGICA DE CARRERA (AMATEUR VS PROFESIONAL) ---
    
    // 1. FASE AMATEUR
    if (!isProfessional) {
      // SI NO HAS FIRMADO CON AFL (currentLeague es null), EL TIEMPO SE DETIENE
      // Esto obliga al jugador a aceptar la oferta inicial de 3 peleas.
      if (currentLeague == null) return; 

      if (scheduledFight == null && currentOffer == null) {
        // La primera pelea aparece rápido (1 sem de espera), las siguientes normal
        int restNeeded = amateurFightsCompleted == 0 ? 1 : 4; 
        if (weeksSinceLastFight > restNeeded) {
          if (Random().nextInt(100) < 70) _generateAmateurFightOffer();
        }
      }
      return; // Bloqueamos el resto de ofertas profesionales mientras sea amateur
    }

    // 2. DEBUT PROFESIONAL: El primer contrato es siempre AFL (Iberian Fight League)
    if (!_firstLeagueOfferSent && currentLeague == null && currentLeagueOffer == null) {
      League? afl = availableLeagues.firstWhere((l) => l.acronym == "AFL", orElse: () => availableLeagues.first);
      
      int wins = amateurHistory.where((r) => r.result == "W").length;
      
      // Contrato profesional aleatorio (1-3 peleas)
      int offerFights = 1 + Random().nextInt(3); // 1, 2 o 3 peleas aleatorias
      int purse = afl.basePurse + (wins * 200);
      
      currentLeagueOffer = LeagueOffer(afl, offerFights, purse, isFirstPro: true);
      _firstLeagueOfferSent = true;
      _addSocialNews("¡AFL España (Iberian Fight League) contacta contigo! Te ofrecen tu primer contrato profesional de $offerFights pelea(s).");
      return;
    }

    // 3. RUTINA PROFESIONAL: Ofertas normales de ligas o peleas bajo contrato
    if (currentLeague == null && currentLeagueOffer == null && _firstLeagueOfferSent) {
      if (Random().nextInt(100) < 35) _generateLeagueOffer();
    } 
    else if (currentLeague != null && fightsLeftOnContract > 0 && scheduledFight == null && currentOffer == null) {
      // Las promotoras no programan peleas si estás en números rojos
      if (money >= -1000 && weeksSinceLastFight > 8) {
        if (Random().nextInt(100) < 55) _generateFightOffer();
      }
    }
  }

  // --- GENERACIÓN DE OFERTA AMATEUR ---
void _generateAmateurFightOffer() {
    Random rng = Random();
    
    // FILTRO ESTRICTO: Solo luchadores de mi peso que estén en el Rango 99 
    // (Tus prospectos regionales de AFL: Dany Reka, Marcos Solis, etc.)
    List<Fighter> aflOpponents = _globalFighters.where((f) =>
      f.weightClass == currentFighter.weightClass &&
      f.rank == 99 && 
      f.name != currentFighter.name
    ).toList();

    Fighter opponent;

    if (aflOpponents.isNotEmpty) {
      // Seleccionamos uno de la lista de AFL
      opponent = aflOpponents[rng.nextInt(aflOpponents.length)];
    } else {
      // Si por algún error no hubiera, genera uno genérico de nivel bajo
      opponent = _generateGenericAmateurFighter(currentFighter, rng, 52);
    }

    int weeksAhead = 3 + rng.nextInt(3);
    int tWeek = week; int tMonth = month; int tYear = year;
    for (int i = 0; i < weeksAhead; i++) {
      tWeek++;
      if (tWeek > 4) { tWeek = 1; tMonth++; if (tMonth > 12) { tMonth = 1; tYear++; } }
    }

    // Oferta con bolsa 0 (Amateur)
    currentOffer = FightOffer(opponent, tWeek, tMonth, tYear, 0);
    _addSocialNews("NUEVA PELEA AFL: Te ofrecen enfrentarte a ${opponent.name} (${opponent.recordString}).");
  }

  // --- GENERADOR DE RIVALES GENÉRICOS (Spars) ---
  Fighter _generateGenericAmateurFighter(Fighter player, Random rng, int baseStat) {
    List<String> names = ["Paco Mena", "Santi Vera", "Kike Torres", "Rubén Alonso", "Adri Calvo", "Nacho Serrano", "Fran Campos", "Javi Moreno", "Toni Reyes", "Sergio Blas"];
    List<String> nicks = ["El Duro", "La Roca", "El Rayo", "El Muro", "El Toro", "El Fiero", "Novato"];
    
    return Fighter(
      name: names[rng.nextInt(names.length)],
      nickname: nicks[rng.nextInt(nicks.length)],
      age: 19 + rng.nextInt(6),
      weightClass: player.weightClass,
      striking: baseStat + rng.nextInt(8),
      grappling: baseStat + rng.nextInt(8),
      submissions: baseStat - 5 + rng.nextInt(10),
      takedownDefense: baseStat + rng.nextInt(5),
      power: baseStat + rng.nextInt(10),
      cardio: baseStat + 5 + rng.nextInt(10),
      chin: baseStat + 10 + rng.nextInt(10), 
      discipline: 60,
      injuryProneness: 70,
      fightIq: baseStat - 5,
      charisma: 10,
    )..rank = 99; // Fuera de rankings
  }

  // --- RESOLUCIÓN DE PELEA AMATEUR ---
void resolveAmateurFight(bool playerWon, FightRecord record) {
    amateurFightsCompleted++;
    amateurHistory.insert(0, record);
    weeksSinceLastFight = 0;

    if (amateurFightsCompleted >= amateurFightsTotal) {
      isProfessional = true;
      
      // DISPARADOR DE OFERTA AFL (IBERIAN FIGHT LEAGUE)
      League? afl = availableLeagues.firstWhere((l) => l.acronym == "AFL", orElse: () => availableLeagues.first);
      int wins = amateurHistory.where((r) => r.result == "W").length;
      
      // Contrato profesional aleatorio (1-3 peleas) tras el circuito amateur
      int offerFights = 1 + Random().nextInt(3); // 1, 2 o 3 peleas aleatorias
      int purse = afl.basePurse + (wins * 250);
      
      currentLeagueOffer = LeagueOffer(afl, offerFights, purse, isFirstPro: true);
      _firstLeagueOfferSent = true;
      
      _addSocialNews("¡ETAPA AMATEUR FINALIZADA! Tu récord es ${_getAmateurRecord()}. AFL España te ofrece tu primer contrato profesional: $offerFights pelea(s).");
    } else {
      String msg = playerWon ? "Victoria en el circuito amateur." : "Derrota en amateur. Toca seguir aprendiendo.";
      _addSocialNews(msg);
    }
  }

  String _getAmateurRecord() {
    int w = amateurHistory.where((r) => r.result == "W").length;
    int l = amateurHistory.where((r) => r.result == "L").length;
    return "$w victorias, $l derrotas";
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
  // --- SISTEMA DE PROGRESIÓN ENTRE PROMOTORAS ---
  // Una organización solo contacta al peleador si:
  //   1. Su reputación supera el umbral de la liga
  //   2. Sus stats promedio son acordes al nivel de los peleadores de esa liga
  //   3. Su récord profesional justifica el salto
  //   4. El salto no es mayor de 2 tiers (progresión gradual)
  // ========================================================================

  /// Tier de una liga (0 = debut regional … 5 = élite mundial)
  int _leagueTier(League l) {
    if (l.prestige >= 95) return 5;
    if (l.prestige >= 70) return 4;
    if (l.prestige >= 48) return 3;
    if (l.prestige >= 20) return 2;
    if (l.prestige >= 10) return 1;
    return 0;
  }

  int get _currentTier => currentLeague != null ? _leagueTier(currentLeague!) : 0;

  /// Nivel de stats del peleador (media de los 6 atributos principales)
  int get _playerStatAvg =>
      ((currentFighter.striking + currentFighter.grappling + currentFighter.cardio +
        currentFighter.chin + currentFighter.power + currentFighter.fightIq) / 6)
          .round();

  /// ¿El jugador cumple los requisitos mínimos de stats y récord para esta liga?
  bool _playerFitsLeague(League league) {
    final int avg  = _playerStatAvg;
    final int wins = currentFighter.wins;
    final int losses = currentFighter.losses;

    int minStat, minWins;
    if (league.prestige >= 95)     { minStat = 82; minWins = 15; }
    else if (league.prestige >= 70){ minStat = 73; minWins = 8;  }
    else if (league.prestige >= 48){ minStat = 65; minWins = 5;  }
    else if (league.prestige >= 20){ minStat = 58; minWins = 2;  }
    else if (league.prestige >= 10){ minStat = 53; minWins = 1;  }
    else                           { minStat = 48; minWins = 0;  }

    // Con más derrotas que victorias no subes de categoría
    if (losses > wins && league.prestige > (currentLeague?.prestige ?? 0)) return false;
    return avg >= minStat && wins >= minWins;
  }

  void _generateLeagueOffer() {
    final rng = Random();
    final int myRep    = currentFighter.reputation + currentAgent.reputationBonus;
    final int myTier   = _currentTier;

    // Candidatas: organizaciones que cumplen todos los criterios
    final candidates = availableLeagues.where((l) {
      if (myRep < l.minReputation)    return false; // reputación insuficiente
      if (!_playerFitsLeague(l))      return false; // stats/récord no alcanzan
      final int lt = _leagueTier(l);
      if (lt <= myTier)               return false; // no retroceder ni repetir tier
      if (lt > myTier + 2)            return false; // no saltar más de 2 tiers
      return true;
    }).toList();

    if (candidates.isEmpty) return;

    // Preferencia fuerte por el tier inmediatamente superior (75 % del tiempo)
    final nextTier = candidates.where((l) => _leagueTier(l) == myTier + 1).toList();
    final pool = (nextTier.isNotEmpty && rng.nextInt(100) < 75) ? nextTier : candidates;
    pool.shuffle(rng);
    final League chosen = pool.first;

    // Duración del contrato proporcional al margen de reputación
    final int margin = myRep - chosen.minReputation;
    int fights = margin <= 5 ? 2 : (margin <= 20 ? 3 : 4);
    if (currentFighter.winStreak >= 3 && fights < 4) fights++;

    // Bolsa con pequeña variación realista (±10 %)
    final int purse = (chosen.basePurse * (0.92 + rng.nextDouble() * 0.16)).toInt();

    currentLeagueOffer = LeagueOffer(chosen, fights, purse);
    _addSocialNews(
      "${chosen.name} ha contactado con tu representante. Te ofrecen $fights pelea(s) a \$$purse por combate."
    );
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

      // Solo marcamos como amateur si la bolsa es 0 Y todavía no somos profesionales.
      // Si ya somos profesionales, siempre se mantiene isProfessional = true.
      if (currentContractPurse == 0 && !isProfessional) {
        isProfessional = false; 
        _addSocialNews("¡CONTRATO AMATEUR FIRMADO! AFL España te guiará en tus primeras 3 peleas.");
      } else {
        isProfessional = true;
        _addSocialNews("¡CONTRATO PROFESIONAL firmado con ${currentLeague!.name}!");
      }
      
      currentLeagueOffer = null;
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
    if (socialNewsFeed.length > 20) socialNewsFeed.removeLast();
    // Convertir también en SocialPost para el feed de redes
    _addPost(
      author: currentFighter.name,
      handle: '@${currentFighter.name.replaceAll(' ', '').toLowerCase()}',
      content: news,
      isPlayer: false, // noticias del sistema, no del jugador
    );
  }

  void _addPost({required String author, required String handle,
      required String content, bool isPlayer = false, bool isHighlight = false}) {
    final rng = Random();
    socialFeed.insert(0, SocialPost(
      author: author,
      handle: handle,
      content: content,
      timeLabel: 'ahora',
      likes: rng.nextInt(5000) + 100,
      retweets: rng.nextInt(1000),
      isPlayer: isPlayer,
      isHighlight: isHighlight,
    ));
    if (socialFeed.length > 40) socialFeed.removeLast();
  }

  // Post manual del jugador (desde la UI)
  void playerPost(String content) {
    String handle = '@${currentFighter.name.replaceAll(' ', '').toLowerCase()}';
    _addPost(author: currentFighter.name, handle: handle,
        content: content, isPlayer: true);
    currentFighter.gainFollowers(Random().nextInt(500) + 50);
  }

  // Posts automáticos de NPCs sobre el jugador o la actualidad
  void _generateNpcPosts() {
    final rng = Random();
    final List<List<String>> npcTemplates = [
      ['Dana Blanco', '@danablanco_ufa',
       '${currentFighter.name} sigue siendo un peleador de gran nivel. Veremos qué hace en su próxima pelea. #MMA'],
      ['ESPN MMA', '@espnmma',
       '¿Puede ${currentFighter.name} llegar al top 5 esta temporada? Los expertos opinan...'],
      ['MMA Junkie ES', '@mmajunkiees',
       'BREAKING: ${currentFighter.name} entrena con nuevo sparring en su camp. ¿Señal de cambio de estilo?'],
      ['Tapology', '@tapology',
       'Actualizamos el récord de ${currentFighter.name}: ${currentFighter.wins}V-${currentFighter.losses}D. #Rankings'],
      ['Ariel Helwani', '@arielhelwani',
       'Fuente cercana me dice que ${currentFighter.name} es el objetivo número 1 de la promotora para el siguiente evento.'],
      ['Joe Rogan Podcast', '@joerogan',
       'Hablando de ${currentFighter.name} en el podcast hoy. Ese tío es una bestia. #JRE'],
      ['Sherdog', '@sherdog',
       '${currentFighter.name} figura en nuestros últimos power rankings regionales. ¿Merece más?'],
    ];
    final pick = npcTemplates[rng.nextInt(npcTemplates.length)];
    _addPost(author: pick[0], handle: pick[1], content: pick[2]);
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
  // --- SISTEMA DE RANKINGS Y CAMPEONES POR LIGA ---
  // ========================================================================

  /// Devuelve el roster de una liga para la clase de peso del jugador, ordenado por rank
  List<Fighter> getLeagueRanking(League league) {
    return _getFightersForLeague(league)
        .where((f) => f.rank < 99)
        .toList()
      ..sort((a, b) => a.rank.compareTo(b.rank));
  }

  /// Devuelve el campeón actual de una liga+clase de peso
  LeagueChampion? getChampion(String acronym, String weightClass) {
    final key = '${acronym}_$weightClass';
    if (!leagueChampions.containsKey(key)) {
      // Inicializar con el mejor del roster
      final league = availableLeagues.firstWhere((l) => l.acronym == acronym,
          orElse: () => availableLeagues.first);
      final roster = getLeagueRanking(league);
      if (roster.isNotEmpty) {
        leagueChampions[key] = LeagueChampion(acronym, weightClass,
            roster.first.name, monthWon: month, yearWon: year);
      }
    }
    return leagueChampions[key];
  }

  /// Simula peleas de título NPC ~2 veces al año por liga
  void _simulateNpcTitleFights() {
    final rng = Random();
    for (final league in availableLeagues) {
      if (league.acronym == 'AFL' || league.acronym == 'HDH') continue;
      final key = '${league.acronym}_${currentFighter.weightClass}';
      final weeksSince = _weeksSinceLastTitleFight[key] ?? 999;
      // ~26 semanas = 2 veces al año, con algo de variación
      if (weeksSince < 20) {
        _weeksSinceLastTitleFight[key] = weeksSince + 1;
        continue;
      }
      // 15% de probabilidad por semana una vez superadas las 20
      if (rng.nextInt(100) >= 15) {
        _weeksSinceLastTitleFight[key] = weeksSince + 1;
        continue;
      }
      // Hay title fight NPC
      _weeksSinceLastTitleFight[key] = 0;
      final roster = getLeagueRanking(league);
      if (roster.length < 2) continue;
      final champion = getChampion(league.acronym, currentFighter.weightClass);
      if (champion == null) continue;
      // Challenger = primer rankeado que no sea el campeón
      final challenger = roster.firstWhere(
          (f) => f.name != champion.fighterName,
          orElse: () => roster.last);
      // Resultado aleatorio: 60% gana el campeón
      final bool champWins = rng.nextInt(100) < 60;
      if (champWins) {
        leagueChampions[key]!.defenses++;
        _addPost(
          author: '${league.name} Oficial',
          handle: '@${league.acronym.toLowerCase()}official',
          content: '🏆 DEFENSA EXITOSA: ${champion.fighterName} retiene el título de ${league.name} venciendo a ${challenger.name}. ${leagueChampions[key]!.defenses}ª defensa.',
        );
      } else {
        // Nuevo campeón
        leagueChampions[key] = LeagueChampion(
          league.acronym, currentFighter.weightClass, challenger.name,
          monthWon: month, yearWon: year,
        );
        _addPost(
          author: '${league.name} Oficial',
          handle: '@${league.acronym.toLowerCase()}official',
          content: '🏆 ¡NUEVO CAMPEÓN! ${challenger.name} destrona a ${champion.fighterName} y se convierte en el nuevo campeón de ${league.name}. #NuevoRey',
        );
      }
    }
  }

  /// Actualiza el campeón si el jugador gana el título
  void checkAndUpdateChampion(bool playerWon, Fighter opponent) {
    if (currentLeague == null) return;
    final key = '${currentLeague!.acronym}_${currentFighter.weightClass}';
    final champ = leagueChampions[key];
    if (playerWon && opponent.rank == 0 && currentFighter.rank <= 5) {
      // Jugador gana el título
      currentFighter.rank = 0;
      leagueChampions[key] = LeagueChampion(
        currentLeague!.acronym, currentFighter.weightClass, currentFighter.name,
        monthWon: month, yearWon: year,
      );
      _addPost(
        author: currentFighter.name,
        handle: '@${currentFighter.name.replaceAll(' ', '').toLowerCase()}',
        content: '🏆 ¡¡¡SOY EL CAMPEÓN DE ${currentLeague!.name.toUpperCase()}!!! Lo prometí y lo cumplí. GRACIAS a todos los que creyeron.',
        isPlayer: true, isHighlight: true,
      );
    } else if (!playerWon && champ?.fighterName == currentFighter.name) {
      // Jugador pierde el título
      leagueChampions[key] = LeagueChampion(
        currentLeague!.acronym, currentFighter.weightClass, opponent.name,
        monthWon: month, yearWon: year,
      );
      _addPost(
        author: currentFighter.name,
        handle: '@${currentFighter.name.replaceAll(' ', '').toLowerCase()}',
        content: 'Esta noche no fue nuestra noche. Felicidades a ${opponent.name}. Volveré más fuerte. #Rematch',
        isPlayer: true,
      );
    }
  }

  // ========================================================================
  // --- SISTEMA DE PATROCINIOS CON DURACIÓN ---
  // ========================================================================

  /// Acepta la oferta de patrocinio pendiente con duración aleatoria
  String acceptSponsorOffer() {
    if (pendingSponsorOffer == null) return 'No hay oferta de patrocinio pendiente.';
    final s = pendingSponsorOffer!.sponsor;
    final rng = Random();
    // Contratos de 6, 12, 18 o 24 meses
    final List<int> durations = [6, 12, 18, 24];
    final months = durations[rng.nextInt(durations.length)];
    activeSponsorContract = ActiveSponsorContract(
        s, months, months, month, year);
    currentSponsor = s;
    pendingSponsorOffer = null;
    _addPost(
      author: currentFighter.name,
      handle: '@${currentFighter.name.replaceAll(' ', '').toLowerCase()}',
      content: '🤝 Contrato firmado con @${s.name.replaceAll(' ', '')}. ${months >= 12 ? '${months ~/ 12} año(s)' : '$months meses'} juntos. ¡Vamos!',
      isPlayer: true,
    );
    return '¡Contrato firmado con ${s.name}! Duración: ${months >= 12 ? '${months ~/ 12} año(s)' : '$months meses'}. Ganas \$${s.monthlyIncome}/mes.';
  }

  /// Rechaza la oferta de patrocinio
  String declineSponsorOffer() {
    if (pendingSponsorOffer == null) return 'No hay oferta pendiente.';
    final name = pendingSponsorOffer!.sponsor.name;
    pendingSponsorOffer = null;
    return 'Has rechazado la oferta de $name.';
  }

  /// Renovar contrato de patrocinio actual
  void renewSponsorContract() {
    if (activeSponsorContract == null) return;
    final rng = Random();
    final List<int> durations = [6, 12, 18, 24];
    final months = durations[rng.nextInt(durations.length)];
    activeSponsorContract!.monthsTotal = months;
    activeSponsorContract!.monthsRemaining = months;
    activeSponsorContract!.monthSigned = month;
    activeSponsorContract!.yearSigned = year;
    pendingRenewalOffer = null;
    _addSocialNews('Renovación firmada con ${activeSponsorContract!.sponsor.name} por $months meses más.');
  }

  /// Abandonar contrato de patrocinio actual
  void dropSponsorContract() {
    if (activeSponsorContract == null) return;
    final name = activeSponsorContract!.sponsor.name;
    activeSponsorContract = null;
    currentSponsor = availableSponsors[0];
    pendingRenewalOffer = null;
    _addSocialNews('Has rescindido el contrato con $name. Buscando nuevo patrocinador.');
  }

  /// Llama cada mes para descontar tiempo de patrocinio y generar renovación
  void _tickSponsorContract() {
    if (activeSponsorContract == null) return;
    activeSponsorContract!.monthsRemaining--;
    if (activeSponsorContract!.monthsRemaining <= 0) {
      // Contrato expirado
      final name = activeSponsorContract!.sponsor.name;
      activeSponsorContract = null;
      currentSponsor = availableSponsors[0];
      _addSocialNews('Tu contrato con $name ha expirado. Eres libre de buscar nuevo patrocinador.');
    } else if (activeSponsorContract!.isExpiring && pendingRenewalOffer == null) {
      // Ofrecer renovación cuando quedan 2 meses
      pendingRenewalOffer = SponsorOffer(
        activeSponsorContract!.sponsor,
        '${activeSponsorContract!.sponsor.name} quiere renovar tu contrato. Quedan ${activeSponsorContract!.monthsRemaining} mes(es). ¿Renuevas o buscas algo mejor?',
      );
    }
  }

  // ── Satisfacción de la promotora ──────────────────────────────────────
  void updatePromoterSatisfaction(bool playerWon, bool wasDraw) {
    if (wasDraw) {
      promoterSatisfaction = (promoterSatisfaction - 5).clamp(0, 100);
    } else if (playerWon) {
      promoterSatisfaction = (promoterSatisfaction + 15).clamp(0, 100);
    } else {
      promoterSatisfaction = (promoterSatisfaction - 20).clamp(0, 100);
    }
  }

  String get promoterSatisfactionLabel {
    if (promoterSatisfaction >= 80) return '⭐ Muy contenta';
    if (promoterSatisfaction >= 60) return '✅ Satisfecha';
    if (promoterSatisfaction >= 40) return '😐 Neutral';
    if (promoterSatisfaction >= 20) return '⚠️ Tensa';
    return '🚨 Muy tensa — riesgo de no renovar';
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

  // --- FIRMAR CON UNA LIGA (1 a 4 peleas según reputación y nivel) ---
  String signWithLeague(League targetLeague) {
    if (fightsLeftOnContract > 0) return "Rechazado. Aún tienes contrato activo.";
    
    int myRep = currentFighter.reputation + currentAgent.reputationBonus;
    if (myRep < targetLeague.minReputation) {
      return "Rechazado. Necesitas ${targetLeague.minReputation} de Reputación.";
    }

    currentLeague = targetLeague;
    scheduledFight = null; 
    currentOffer = null; 
    currentLeagueOffer = null; 
    rejectedFights = 0;
    
    // Calculamos el margen de reputación para determinar la duración del contrato
    int margin = myRep - targetLeague.minReputation;
    
    if (margin <= 5) {
      fightsLeftOnContract = 1; // Entras muy justo, contrato de prueba
    } else if (margin <= 15) {
      fightsLeftOnContract = 2;
    } else if (margin <= 30) {
      fightsLeftOnContract = 3;
    } else {
      fightsLeftOnContract = 4; // Eres una estrella para esta liga
    }

    // Bonus por racha: si vienes ganando mucho, confían más en ti
    if (currentFighter.winStreak >= 3 && fightsLeftOnContract < 4) {
      fightsLeftOnContract++;
    }
    
    // Penalización: si tienes un récord inestable, contrato corto obligatorio
    if (currentFighter.losses > currentFighter.wins) {
      fightsLeftOnContract = 1;
    }
    
    contractSize = fightsLeftOnContract;
    currentContractPurse = targetLeague.basePurse;
    _addSocialNews("¡CONTRATO FIRMADO! ${targetLeague.name} te ofrece $contractSize pelea(s).");
    return "¡CONTRATO FIRMADO ($contractSize peleas)!";
  }

  // --- EVALUAR RENOVACIÓN (Basado en resultados reales del contrato anterior) ---
  void evaluateContractRenewal(int originalSize) {
    if (currentLeague == null) return;
    
    int wins = 0; 
    int counted = 0;
    for (var record in currentFighter.history) {
        if (record.leagueName == currentLeague!.name) {
            if (record.result == "W") wins++;
            counted++;
        }
        if (counted >= originalSize) break;
    }
    
    if (wins >= (originalSize / 2.0).ceil()) {
        int newPurse = (currentContractPurse * 1.30).toInt();
        int newLength = (wins == originalSize) ? 4 : (wins >= 2 ? 3 : 2);
        currentLeagueOffer = LeagueOffer(currentLeague!, newLength, newPurse, isRenewal: true);
        _addSocialNews("${currentLeague!.name} quiere renovar tu contrato tras tus buenos resultados.");
    } else {
        // Si lo haces mal, no hay oferta automática de renovación y te quedas libre
        currentLeagueOffer = null; 
        _addSocialNews("Contrato finalizado. Eres agente libre.");
    }
    
    currentLeague = null; // Pase lo que pase, el contrato actual expira aquí
  }

  // ========================================================================
  // --- ENTRENAMIENTO Y CAMPAMENTOS ---
  // ========================================================================

  // ========================================================================
  // --- SISTEMA DE SUB-HABILIDADES: MÉTODOS DE ENTRENAMIENTO ---
  // ========================================================================

  // Probabilidad de mejora con retornos decrecientes
  int _subSkillImproveChance(int currentValue) {
    int gymBonus = (currentGym?.qualityMultiplier ?? 1) * 5;
    int chance = (85 - currentValue).clamp(3, 40) + gymBonus;
    // Penalización por fatiga
    chance = (chance * (1.0 - fatigue / 200.0)).toInt().clamp(3, 60);
    return chance;
  }

  /// Entrenamiento semanal normal: hasta 2 sub-habilidades.
  /// Reemplaza a conductTargetedTraining para el flujo de Inicio.
  String trainSubSkills(List<String> subSkillKeys) {
    if (injuredWeeks > 0) return 'Estas lesionado. Debes descansar.';
    if (currentGym == null) return 'Unete a un gimnasio primero.';
    if (fatigue >= 100) return 'Estas exhausto. Descansa antes de entrenar.';
    if (subSkillKeys.isEmpty) return 'Selecciona al menos 1 habilidad para entrenar.';

    currentFighter.initSubSkills();
    Random rng = Random();

    // Check lesion
    double fMod = 1.0 + (fatigue / 50.0);
    double effInjury = currentFighter.injuryProneness - currentStaff.injuryReduction;
    if (rng.nextInt(100) > (effInjury + 45) / fMod) {
      injuredWeeks = 2 + rng.nextInt(3);
      if (scheduledFight != null && weeksUntilFight() <= injuredWeeks) {
        String opp = scheduledFight!.opponent.name;
        scheduledFight = null; assignedReferee = null;
        advanceWeek();
        return 'LESION GRAVE: $injuredWeeks semanas de baja. Combate vs $opp CANCELADO.';
      }
      advanceWeek();
      return 'LESION: Baja medica de $injuredWeeks semanas.';
    }

    List<String> improved = [];
    for (String key in subSkillKeys.take(2)) {
      int current = currentFighter.subSkills[key] ?? 60;
      if (rng.nextInt(100) < _subSkillImproveChance(current)) {
        currentFighter.subSkills[key] = (current + 1).clamp(1, 100);
        improved.add(kSubSkillNames[key] ?? key);
      }
    }
    currentFighter.syncStatsFromSubSkills();

    fatigue = (fatigue + 14.0).clamp(0.0, 100.0);
    advanceWeek();

    if (improved.isNotEmpty) {
      return 'Buena sesion. Mejoras en: ${improved.join(' y ')}. (Fatiga: ${fatigue.toInt()}%)';
    }
    return 'Semana de trabajo duro sin mejoras medibles. (Fatiga: ${fatigue.toInt()}%)';
  }

  /// Compra una mejora de sub-habilidad con dinero (hasta nivel 80).
  String buySubSkillUpgrade(String subSkillKey) {
    currentFighter.initSubSkills();
    int current = currentFighter.subSkills[subSkillKey] ?? 60;
    int cost = subSkillBuyCost(current);
    if (cost < 0) return 'Esta habilidad ya esta en un nivel que solo el entrenamiento duro puede mejorar (+80).';
    if (money < cost) return 'Fondos insuficientes. Necesitas \$$cost.';

    money -= cost;
    currentFighter.subSkills[subSkillKey] = (current + 1).clamp(1, 100);
    currentFighter.syncStatsFromSubSkills();
    return 'Inversion completada. ${kSubSkillNames[subSkillKey]} sube a ${currentFighter.subSkills[subSkillKey]!}.';
  }

  // ========================================================================
  // --- TRAINING CAMP: SEMANA A SEMANA ---
  // ========================================================================

  /// Camp semana: entrena una sub-habilidad específica (mejor tasa que entrenamiento normal).
  String conductCampWeekTraining(String subSkillKey) {
    if (scheduledFight == null) return 'No hay pelea agendada para el campamento.';
    if (injuredWeeks > 0) return 'Estas lesionado. Solo puedes descansar.';

    currentFighter.initSubSkills();
    Random rng = Random();
    int current = currentFighter.subSkills[subSkillKey] ?? 60;

    // Camp tiene un +20% extra de efectividad
    int chance = (_subSkillImproveChance(current) * 1.25).toInt().clamp(5, 70);
    bool improved = rng.nextInt(100) < chance;

    if (improved) {
      currentFighter.subSkills[subSkillKey] = (current + 1).clamp(1, 100);
      currentFighter.syncStatsFromSubSkills();
    }

    fatigue = (fatigue + 11.0).clamp(0.0, 100.0);
    advanceWeek();

    String skillName = kSubSkillNames[subSkillKey] ?? subSkillKey;
    return improved
        ? 'Sesion de camp excelente. $skillName sube a ${currentFighter.subSkills[subSkillKey]!}. (Fatiga: ${fatigue.toInt()}%)'
        : 'Semana de camp intensa. Sin mejoras visibles en $skillName. (Fatiga: ${fatigue.toInt()}%)';
  }

  /// Camp semana: entrena hasta 3 sub-habilidades (versión multi).
  String conductCampWeekTrainingMulti(List<String> subSkillKeys) {
    if (scheduledFight == null) return 'No hay pelea agendada para el campamento.';
    if (injuredWeeks > 0) return 'Estas lesionado. Solo puedes descansar.';
    if (subSkillKeys.isEmpty) return 'Selecciona al menos 1 habilidad para el camp.';

    currentFighter.initSubSkills();
    Random rng = Random();

    List<String> improved = [];
    for (String key in subSkillKeys.take(3)) {
      int current = currentFighter.subSkills[key] ?? 60;
      // Camp tiene +25% extra de efectividad vs entrenamiento normal
      int chance = (_subSkillImproveChance(current) * 1.25).toInt().clamp(5, 70);
      if (rng.nextInt(100) < chance) {
        currentFighter.subSkills[key] = (current + 1).clamp(1, 100);
        improved.add(kSubSkillNames[key] ?? key);
      }
    }
    currentFighter.syncStatsFromSubSkills();

    // La fatiga sube un poco más por trabajar más habilidades
    fatigue = (fatigue + 11.0 + (subSkillKeys.length - 1) * 2.0).clamp(0.0, 100.0);
    advanceWeek();

    if (improved.isNotEmpty) {
      return 'Semana de camp excelente. Mejoras en: ${improved.join(' + ')}. (Fatiga: ${fatigue.toInt()}%)';
    }
    return 'Semana de camp intensa sin mejoras visibles. El cuerpo asimila el trabajo. (Fatiga: ${fatigue.toInt()}%)';
  }

  /// Camp semana: invitar sparring partner especializado.
  String conductCampWeekSparring(SparringPartner partner) {
    if (scheduledFight == null) return 'No hay pelea agendada.';
    if (money < partner.cost) return 'Fondos insuficientes. El sparring cuesta \$${partner.cost}.';

    money -= partner.cost;
    currentFighter.initSubSkills();
    Random rng = Random();

    List<String> improved = [];
    for (String key in partner.boostedSubSkills) {
      int current = currentFighter.subSkills[key] ?? 60;
      // Los sparring partners de calidad tienen mayor probabilidad y a veces suben 2
      int baseChance = (85 - current).clamp(5, 50) + partner.qualityLevel * 10;
      baseChance = baseChance.clamp(10, 85);
      int gain = partner.qualityLevel >= 4 ? (rng.nextBool() ? 2 : 1) : 1;

      if (rng.nextInt(100) < baseChance) {
        currentFighter.subSkills[key] = (current + gain).clamp(1, 100);
        improved.add(kSubSkillNames[key] ?? key);
      }
    }
    currentFighter.syncStatsFromSubSkills();

    // Boost de moral proporcional a la calidad del invitado
    int moraleBoost = partner.qualityLevel * 6;
    currentFighter.morale = (currentFighter.morale + moraleBoost).clamp(0, 100);

    fatigue = (fatigue + 9.0).clamp(0.0, 100.0);
    advanceWeek();

    if (improved.isNotEmpty) {
      return '${partner.name} — sesion brutal. Mejoras en ${improved.join(', ')}. Moral +$moraleBoost. (Fatiga: ${fatigue.toInt()}%)';
    }
    return '${partner.name} estuvo aqui pero el nivel fue altisimo. Experiencia valiosa. Moral +$moraleBoost.';
  }

  /// Camp semana: descanso activo.
  String conductCampWeekRest() {
    fatigue = (fatigue - 30.0).clamp(0.0, 100.0);
    currentFighter.morale = (currentFighter.morale + 8).clamp(0, 100);
    advanceWeek();
    return 'Semana de recuperacion. Fatiga baja a ${fatigue.toInt()}%. Moral recuperada.';
  }

  // Legacy kept for compatibility
  String conductTargetedTraining(String focus) => trainSubSkills(
    kSubSkillsByCategory[focus] != null
        ? kSubSkillsByCategory[focus]!.take(2).toList()
        : [kJab, kDerribo],
  );
}