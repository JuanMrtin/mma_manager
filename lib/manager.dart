import 'fighter.dart';
import 'gym.dart';
import 'league.dart';
import 'agent.dart'; 
import 'shop.dart'; 
import 'random_events.dart';
import 'dart:math';

// ========================================================================
// --- CLASES DE APOYO (EVENTOS, OFERTAS Y CALENDARIO) ---
// ========================================================================

/// Los handlers devuelven el texto de lo que ha pasado.
///
/// Antes eran `Function(Manager)` y no devolvian nada: la UI llamaba y
/// refrescaba, asi que el jugador no veia el efecto y parecia que el boton no
/// hacia nada. Peor: varias opciones que costaban dinero fallaban en silencio
/// si no llegabas al importe. Con `String` de retorno el compilador obliga a
/// que TODA rama diga que ha hecho, incluida la de fondos insuficientes.
class RandomEvent {
  String title;
  String description;
  String optionA;
  String optionB;
  String Function(Manager) onOptionA;
  String Function(Manager) onOptionB;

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
  bool isKotsFight; // true = pelea underground KOTS, sin impacto en récord oficial
  ScheduledFight(this.opponent, this.targetWeek, this.targetMonth, this.targetYear, this.basePurse, {this.isKotsFight = false});
  String get dateString => "Día ${targetWeek * 2}, Mes $targetMonth / $targetYear";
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
  int createdAtAdvance;
  SocialPost({required this.author, required this.handle,
      required this.content, this.timeLabel = 'ahora',
      this.likes = 0, this.retweets = 0,
      this.isPlayer = false, this.isHighlight = false,
      this.createdAtAdvance = 0});
}

// ========================================================================
// --- CLASE MANAGER (EL NÚCLEO DE LA SIMULACIÓN) ---
// ========================================================================

/// Año en el que arranca toda partida.
const int kAnoInicial = 2026;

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
  PlayerGym? playerGym;
  League? currentLeague; 
  int fightsLeftOnContract; 
  int contractSize; 
  int currentContractPurse; 
  int rejectedFights; 
  int get currentAbsWeek => week + (month * 15) + (year * 180); // 14 avances/mes
  final Map<String, int> _leagueCooldowns = {}; // Ligas que nos han baneado temporalmente
  int _fightOfferCooldown = 0; // Semana hasta la que estamos "en la nevera" por rechazar rival
  int _terribleAflRuns = 0;   // Contratos AFL con 0 victorias — al 2.º la promotora corta
  int _weeksWithoutOffer = 0; // Semanas como agente libre sin recibir ninguna oferta

  // Equipo
  AgentContract? agentContract;
  AgentOffer? pendingAgentOffer;
  AgentOffer? pendingAgentRenewalOffer;
  bool agentRenewalRejected = false; // Si rechaza, no volver a ofrecer
  double difficultyGrowthMult = 0.85; // 1.0=fácil, 0.85=normal, 0.60=difícil
  int bonusReputation = 0; // Bonus acumulado por anuncios, eventos, etc.
  Set<String> selectedTrainSkills = {}; // Selección de entrenamiento guardada
  Set<String> campTrainSkills = {}; // Selección de camp guardada
  Agent get currentAgent => agentContract?.agent ?? availableAgents[0];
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
  // El enfriamiento vive en el setter, no en cada sitio que crea un evento.
  // Antes solo lo aplicaba el generador aleatorio, asi que una oferta de
  // patrocinio o del torneo KOTS podia caer justo detras de un evento y
  // salian dos popups seguidos — que es exactamente lo que hace pesado
  // avanzar los dias. Ahora CUALQUIER fuente reinicia el contador.
  RandomEvent? _pendingEvent;
  RandomEvent? get pendingEvent => _pendingEvent;
  set pendingEvent(RandomEvent? v) {
    _pendingEvent = v;
    if (v != null) _eventCooldown = 4;
  }
  final Random _rng = Random();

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

  bool _dwcsCompleted = false;    // Solo se puede hacer DWCS una vez
  bool get dwcsCompleted => _dwcsCompleted;
  set dwcsCompleted(bool v) => _dwcsCompleted = v;

  // --- MOMENTOS: LO QUE PASA SIN QUE HAYA QUE DECIDIR NADA ---
  // Se guardan los últimos para enseñarlos en el Dashboard. No se persisten:
  // son la crónica de los últimos días, no un registro histórico.
  final List<String> recentMoments = [];
  int _eventCooldown = 0;

  void _addMoment(String texto) {
    recentMoments.insert(0, texto);
    if (recentMoments.length > 4) recentMoments.removeLast();
  }

  // --- FIN DE CARRERA ---
  // Hasta ahora la carrera no terminaba nunca: el peleador seguía envejeciendo
  // y perdiendo stats indefinidamente (applyAgeDecline resta cada seis meses a
  // partir de los 35) sin que nada cerrara la partida. Ahora hay retirada,
  // voluntaria o forzada, y un resumen de legado.
  bool isRetired = false;
  String retirementReason = '';
  int retirementAge = 0;
  int retirementYear = 0;

  int get terribleAflRuns => _terribleAflRuns;
  set terribleAflRuns(int v) => _terribleAflRuns = v;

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

  // ── SISTEMA MULTI-PATROCINIO (hasta 3 contratos simultáneos) ──
  // Al no renovar, el contrato expira naturalmente al final, sin cortarse de golpe.
  static const int maxSponsorSlots = 3;

  int get availableSponsorSlots {
    final int rep = currentFighter.reputation + currentAgent.reputationBonus;
    if (rep >= 50) return 3;
    if (rep >= 20) return 2;
    return 1;
  }
  List<ActiveSponsorContract> activeSponsors = [];
  List<SponsorOffer> pendingRenewalOffers = [];

  // Getters de compatibilidad legacy
  ActiveSponsorContract? get activeSponsorContract =>
      activeSponsors.isNotEmpty ? activeSponsors.first : null;
  set activeSponsorContract(ActiveSponsorContract? v) {
    if (v == null) { activeSponsors.clear(); }
    else if (activeSponsors.isEmpty) { activeSponsors.add(v); }
    else { activeSponsors[0] = v; }
  }
  SponsorOffer? get pendingRenewalOffer =>
      pendingRenewalOffers.isNotEmpty ? pendingRenewalOffers.first : null;
  set pendingRenewalOffer(SponsorOffer? v) {
    if (v == null) { pendingRenewalOffers.clear(); }
    else if (!pendingRenewalOffers.any((o) => o.sponsor.name == v.sponsor.name)) {
      pendingRenewalOffers.add(v);
    }
  }

  // Ingresos exactos del contrato — siempre es lo que dice el contrato, sin multiplicadores
  int contractActualIncome(ActiveSponsorContract c) => c.sponsor.monthlyIncome;

  /// Ingresos mensuales totales de todos los patrocinadores activos.
  int get totalSponsorIncome =>
      activeSponsors.fold(0, (sum, c) => sum + c.sponsor.monthlyIncome);


  // ── SATISFACCIÓN DE LA PROMOTORA ──
  int promoterSatisfaction = 50; // 0-100. Sube con victorias, baja con derrotas/rechazos

  // ── DIETA Y ESTILO DE VIDA ──
  DietPlan currentDiet = DietPlan.normal;
  LifestyleChoice lifestyle = LifestyleChoice.balanced;

  // ── PESO CORPORAL Y CORTE ──
  bool weighInPassed = true;
  bool weighInFailed = false;

  // ── RIVALIDADES ──
  List<String> rivals = [];

  // ── ACADEMIA Y MARCA PERSONAL ──
  int academyLevel = 0;
  bool hasPersonalBrand = false;

  // ── TORNEO KOTS (underground, no impacta récord MMA) ──
  int _kotsRound = -1;          // -1 = inactivo, 0 = SF, 1 = Final
  bool _kotsUFARisk = false;    // true si el jugador tenía contrato UFA al entrar
  int kotsTrophies = 0;         // Copas KOTS ganadas en toda la carrera

  /// Sesiones de trabajo completadas. Sirve para que el informe de ojeadores
  /// vaya afinando: al principio nadie sabe lo bueno que eres.
  int trainingSessions = 0;

  int  get kotsRound   => _kotsRound;
  set  kotsRound(int v)  => _kotsRound = v;
  bool get kotsUFARisk => _kotsUFARisk;
  set  kotsUFARisk(bool v) => _kotsUFARisk = v;
  bool get isInKots    => _kotsRound >= 0;

  // ── SISTEMA DE LOGROS ──
  Set<String> unlockedAchievements = {};

  // ── RATING DE PRENSA (0–100) ──
  // Sube con finalizaciones espectaculares; baja con decisiones y derrotas.
  int pressRating = 30;

  // ── RIVALIDADES — intensidad por nombre ──
  // Cuántas veces ha peleado el jugador contra cada rival.
  Map<String, int> rivalryFights = {};

  // ── INVERSIONES ──
  List<Investment> activeInvestments = [];

  // ── CLEARANCE MÉDICO ──
  int medicalClearanceWeeksLeft = 0;

  // ── PELEA EN CASA / FUERA ──
  bool isNextFightHome = false;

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
  }) :
       currentSponsor = availableSponsors[0],
       currentCorner = availableCorners[0],
       currentStaff = availableStaff[0] {

         // --- PASO 0: GIMNASIO DE ARRANQUE ---
         // Toda partida nueva empieza en el gym barato ($300/mes, sin requisito
         // de reputación). Se fija aquí y no en la UI para que no dependa de
         // que HomeScreen.initState llegue a ejecutarse.
         currentGym = starterGym;

         // --- PASO 1: OFERTA INICIAL — TORNEO MUNDIAL AMATEUR (IMMAF) ---
         League? immaf = availableLeagues.firstWhere(
           (l) => l.acronym == "IMAF",
           orElse: () => availableLeagues.first
         );

         // Oferta de torneo amateur: 3 peleas, 0 euros.
         // REGLA: si pierdes en cualquier ronda quedas eliminado y pasas a pro.
         currentLeagueOffer = LeagueOffer(immaf, 3, 0);

         _addSocialNews("🌍 ${currentFighter.name} ha sido seleccionado para representar a su país en el CAMPEONATO MUNDIAL AMATEUR (IMAF). Formato torneo: tres peleas. Quien las gana todas se corona Campeón; quien cae, queda eliminado y pasa al circuito profesional.");
       }

  String get currentDate => "Día ${week * 2}, Mes $month / $year";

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
// ════════════════════════════════════════════════════════════════════════════
// MÉTODO 1: _getFightersForLeague
// ════════════════════════════════════════════════════════════════════════════
  List<Fighter> _getFightersForLeague(League league) {
    final String key = "${league.acronym}_${currentFighter.weightClass}";

    if (!_leagueRosters.containsKey(key)) {
      final List<Fighter> roster =
          _buildLeagueRoster(league, currentFighter.weightClass);

      // PASO 1: Normalizar. Cualquier rank > 15 que no sea 99 es un valor
      // "sucio" de la DB (ej: 90-98 en WOW/AKO/GC/SHO, 46-48 en DWCS).
      // Los convertimos todos a 99 (sin ranking) para que el resto del
      // código trabaje solo con el rango válido: 0=campeón, 1-15, 99=NR.
      for (final f in roster) {
        if (f.rank > 15 && f.rank != 99) f.rank = 99;
      }

      // PASO 2: ¿Tiene alguien rank real (0-15)?
      final bool hasRealRanks = roster.any((f) => f.rank <= 15);

      // Usar currentFighter.weightClass (weightClass no es parámetro aquí)
      final String wc = currentFighter.weightClass;

      if (!hasRealRanks) {
        // Nadie tiene ranking real → construir ranking completo por stats.
        // AFL/HDH/IMMAF son excepción: sin ranking (progresión por stats pura).
        final String acr = league.acronym;
        if (acr != 'AFL' && acr != 'HDH' && acr != 'WAM') {
          // Si hay pocos fighters, rellenar con procedurales hasta top 16
          final int needed = 16 - roster.length;
          if (needed > 0 && roster.isNotEmpty) {
            final rngFill = Random(
                league.acronym.hashCode ^ wc.hashCode ^ roster.length);
            for (int n = 0; n < needed; n++) {
              roster.add(_makeLeagueFighter(wc, league, rngFill));
            }
          }
          if (roster.length >= 2) {
            roster.sort((a, b) {
              final sA = a.striking + a.grappling + a.cardio + a.power + a.chin + a.fightIq;
              final sB = b.striking + b.grappling + b.cardio + b.power + b.chin + b.fightIq;
              return sB.compareTo(sA); // mejor primero
            });
            for (int i = 0; i < roster.length; i++) {
              if (i == 0)       roster[i].rank = 0;  // campeón
              else if (i <= 15) roster[i].rank = i;  // top 15
              else              roster[i].rank = 99; // sin ranking
            }
          }
        }
      } else {
        // Tiene ranks reales 0-15. Compactar gaps (ej: 1,2,5,9 → 1,2,3,4).
        // rank=0 y rank=99 no se tocan.
        final toRank = roster
            .where((f) => f.rank > 0 && f.rank <= 15)
            .toList()
              ..sort((a, b) => a.rank.compareTo(b.rank));

        // Si hay menos de 15 rankeados, rellenar con procedurales
        final int needMore = 15 - toRank.length;
        if (needMore > 0) {
          final rngFill = Random(
              league.acronym.hashCode ^ wc.hashCode ^ toRank.length);
          for (int n = 0; n < needMore; n++) {
            final filler = _makeLeagueFighter(wc, league, rngFill)..rank = 99;
            roster.add(filler);
            toRank.add(filler);
          }
        }

        for (int i = 0; i < toRank.length; i++) {
          toRank[i].rank = i + 1; // 1-15
        }

        // Si no hay campeón explícito (rank=0), promover al #1
        if (!roster.any((f) => f.rank == 0) && toRank.isNotEmpty) {
          toRank.first.rank = 0;
          for (int i = 0; i < toRank.length - 1; i++) {
            toRank[i + 1].rank = i + 1;
          }
        }
      }

      roster.sort((a, b) => a.rank.compareTo(b.rank));
      _leagueRosters[key] = roster;
    }

    return List<Fighter>.from(_leagueRosters[key]!);
  }

  List<Fighter> _buildLeagueRoster(League league, String weightClass) {
    // ── UFA (UFC) ────────────────────────────────────────────────────────────
    if (league.acronym == "UFA") {
      final list = _globalFighters
          .where((f) => f.weightClass == weightClass && f.leagueTag == 'UFA')
          .toList();
      if (list.isNotEmpty) return list;
      return _globalFighters
          .where((f) => f.weightClass == weightClass && f.rank <= 15)
          .toList();
    }

    // ── AFL / HDH / IMMAF: solo con el tag exacto ────────────────────────────
    if (league.acronym == "IMAF") return []; // IMMAF usa rivales procedurales
    if (league.acronym == "AFL" || league.acronym == "HDH") {
      final list = _globalFighters
          .where((f) =>
              f.weightClass == weightClass && f.leagueTag == league.acronym)
          .toList();
      if (list.isNotEmpty) return list;
      return _globalFighters
          .where((f) =>
              f.weightClass == weightClass &&
              f.rank == 99 &&
              (f.striking + f.grappling + f.cardio) / 3 <= 58)
          .toList();
    }

    // ── MAPA TAGS: acrónimo league.dart → tags usados en fighter_database.dart ─
    const Map<String, List<String>> tagAliases = {
      'ONI':    ['VFC', 'ONE', 'FIRST'],
      'PFC':    ['PFL', 'CFC'],
      'RIZ':    ['RIZIN', 'RISING'],
      'OKT':    ['OKT', 'HEX', 'OKTAGON'],
      'M2':     ['M1', 'M2'],
      'AMK':    ['AMC', 'AMK'],
      'ACL':    ['ACA'],
      'KSV':    ['KSW', 'KOC'],
      'CWL':    ['CW'],
      'SHO':    ['SHO'],
      'DPT':    ['ABYSS', 'DEEP'],
      'RFC':    ['SFC', 'ROAD'],
      'CBC':    ['GC'],
      'AKL':    ['AKO'],
      'WOW':    ['WOW'],
      'DWC':    ['DWCS'],
      'UFA':    ['UFA'],
    };

    final List<String> tags = tagAliases[league.acronym] ?? [league.acronym];

    final List<Fighter> tagged = _globalFighters
        .where((f) =>
            f.weightClass == weightClass && tags.contains(f.leagueTag))
        .toList();

    if (tagged.isNotEmpty) return tagged;

    // Fallback procedural si la liga no tiene datos en la DB
    final rngLocal = Random(league.acronym.hashCode ^ weightClass.hashCode);
    return List.generate(10, (_) => _makeLeagueFighter(weightClass, league, rngLocal));
  }

    /// Genera un fighter al nivel correcto para una liga concreta.
  Fighter _makeLeagueFighter(String weightClass, League league, Random rng) {
    // Base stats calibradas al nuevo sistema (avg 6 stats):
    // UFA=87, PFL/ONE=82, ACA/KSW=73-76, CW=71, OKT/M1=65-67,
    // SHO/DEEP=58-61, WOW/AKO/GC=48-52, AFL/HDH=43-44
    int base;
    if (league.prestige >= 95) {
      base = 87; // UFA
    } else if (league.prestige >= 80) {
      base = 81; // Rizin/ONE/PFL
    } else if (league.prestige >= 70) {
      base = 74; // ACA/KSW
    } else if (league.prestige >= 58) {
      base = 70; // CW/AMC/GFN
    } else if (league.prestige >= 48) {
      base = 65; // OKT/M1
    } else if (league.prestige >= 25) {
      base = 58; // SHO/DEEP/SFC
    } else if (league.prestige >= 10) {
      base = 49; // WOW/AKO/GC
    } else {
      base = 39; // AFL/HDH — nivel más accesible para el debut profesional
    }
    // Spread menor en ligas bajas para que el jugador con buenas stats gane claramente
    final int spread = (league.prestige < 15) ? 4 : 7;

    final names = _namesByRegion(league.region);
    final nicks = _nicksByRegion(league.region);

    int wins   = rng.nextInt((base ~/ 10) + 4);
    int losses = rng.nextInt(wins + 2);
    int kos    = rng.nextInt((wins ~/ 2) + 1);
    int subs   = rng.nextInt((wins ~/ 2) + 1);
    if (kos + subs > wins) { kos = wins ~/ 2; subs = 0; }

    final int lo = (base - 4).clamp(33, 95);
    final int hi = (base + 8).clamp(38, 99);

    return Fighter(
      name:             names[rng.nextInt(names.length)],
      nickname:         nicks[rng.nextInt(nicks.length)],
      age:              21 + rng.nextInt(13),
      weightClass:      weightClass,
      striking:         (base - 2 + rng.nextInt(spread + 4)).clamp(lo, hi),
      grappling:        (base - 4 + rng.nextInt(spread + 4)).clamp(lo, hi),
      submissions:      (base - 6 + rng.nextInt(spread + 6)).clamp(lo, hi),
      takedownDefense:  (base     + rng.nextInt(spread)).clamp(lo, hi),
      power:            (base     + rng.nextInt(spread + 4)).clamp(lo, hi),
      cardio:           (base - 3 + rng.nextInt(spread + 2)).clamp(lo, hi),
      chin:             (base + 2  + rng.nextInt(spread)).clamp(lo, hi),
      discipline:       (base - 5  + rng.nextInt(18)).clamp(lo, hi),
      injuryProneness:  40 + rng.nextInt(20),
      fightIq:          (base - 4  + rng.nextInt(spread + 4)).clamp(lo, hi),
      charisma:         25 + rng.nextInt(50),
    )
      ..rank   = 99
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
    // Una carrera retirada no avanza. Sin esta guarda el calendario seguía
    // corriendo detrás de la pantalla de legado: se cobraba el gimnasio, el
    // coste de vida y los patrocinios de un peleador que ya no compite.
    if (isRetired) return;

    week++;
    weeksSinceLastFight++;
    socialFeed.removeWhere((p) => !p.isPlayer &&
        p.content.contains(currentFighter.name) &&
        (currentAbsWeek - p.createdAtAdvance) > 14);
    
    if (injuredWeeks > 0) injuredWeeks--;

    _tickChronicInjuries();

    final _natRec = 1.0 + Random().nextDouble() * 1.5;
    fatigue = (fatigue - _natRec).clamp(0.0, 100.0);

    // 15 avances × 2 días = 30 días = 1 mes
    if (week > 15) {
      week = 1;
      month++;
      
      // Pagos mensuales: siempre se aplican independientemente del saldo
      if (currentGym != null) money -= currentGym!.monthlyCost;
      if (playerGym != null) money -= playerGym!.totalMonthlyCost;
      if (currentStaff.monthlyCost > 0) money -= currentStaff.monthlyCost;
      
      // Coste de vida (escalonado y más realista)
      int lifestyleCost = 300;
      if (money > 100000)      lifestyleCost = 4000;
      else if (money > 50000)  lifestyleCost = 1500;
      else if (money > 10000)  lifestyleCost = 700;
      money -= lifestyleCost;
      
      // Ingresos de todos los patrocinadores activos (escalan con reputación)
      money += totalSponsorIncome;

      // ── ACADEMIA MMA — ingresos pasivos ──
      if (academyLevel > 0) {
        final int academyIncome = [0, 800, 2000, 4500][academyLevel];
        money += academyIncome;
      }

      // ── INVERSIONES — tick semanal ──
      _tickInvestments();

      // ── DIETA — coste mensual adicional ──
      if (currentDiet.monthlyCost > 0) money -= currentDiet.monthlyCost;

      // ── ESTILO DE VIDA — efectos ──
      _applyLifestyleEffects();

      // ── CLEARANCE MÉDICO — countdown ──
      if (medicalClearanceWeeksLeft > 0) medicalClearanceWeeksLeft--;

      // ── PESO CORPORAL — ajuste según dieta ──
      _adjustBodyWeight();

      // ── TICK DE TODOS LOS CONTRATOS DE PATROCINIO ──
      _tickAllSponsorContracts();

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

    // Fin de carrera. Se comprueba después de envejecer y solo fuera de una
    // pelea firmada: nadie se retira con el contrato ya en la mano.
    if (!isRetired && scheduledFight == null) {
      final motivo = forcedRetirementReason;
      if (motivo != null) retire(motivo);
    }
    if (isRetired) return;

    // ── QUÉ PASA ENTRE DÍA Y DÍA ────────────────────────────────────────
    //
    // Dos niveles distintos a propósito. La vía fácil para "que pasen más
    // cosas" sería subir la frecuencia de los eventos con popup, pero eso
    // convierte avanzar días en cerrar ventanas. Así que:
    //
    //  · EVENTOS (popup, con decisión): ~14% por avance, pero con un
    //    enfriamiento de 4 avances detrás. Nunca se encadenan dos seguidos.
    //  · MOMENTOS (una línea, sin decisión): ~45%, se aplican solos y se leen
    //    de un vistazo en el Dashboard. Cero toques.
    //
    // El resultado es que casi cada avance trae algo, pero solo se interrumpe
    // al jugador cuando de verdad hay que decidir.
    if (_eventCooldown > 0) _eventCooldown--;

    if (pendingEvent == null &&
        injuredWeeks == 0 &&
        _eventCooldown == 0 &&
        Random().nextInt(100) < 14) {
      _generateRandomEvent(); // el setter de pendingEvent pone el enfriamiento
    } else if (pendingEvent == null && Random().nextInt(100) < 45) {
      final momento = buildMoment(this, _rng);
      if (momento != null) _addMoment(momento);
    }
    if (week == 1) _tickAgentContract();
    if (pendingAgentOffer == null && agentContract == null) _checkAgentOffers();
    checkAgentRenewal();

    // Sponsor offers solo si hay slots libres
    // Sponsor: probabilidad escala con reputación, req. mín por slot
    if (pendingEvent == null && _eventCooldown == 0 && pendingSponsorOffer == null &&
        activeSponsors.length < maxSponsorSlots) {
      int _myRep = currentFighter.reputation + currentAgent.reputationBonus;
      int _sponsorChance = (_myRep / 15).clamp(2, 12).toInt();
      if (activeSponsors.length >= 1 && _myRep < 40) _sponsorChance = 0;
      if (activeSponsors.length >= 2 && _myRep < 80) _sponsorChance = 0;
      if (_sponsorChance > 0 && Random().nextInt(100) < _sponsorChance) _tryGenerateSponsorOffer();
    }
    // Simular peleas de título NPC (~2/año por liga)
    _simulateNpcTitleFights();
    _simulateNpcRankedFights();
    // Post NPC ocasional
    if (Random().nextInt(100) < 20) _generateNpcPosts();
    // Oferta KOTS — solo si no hay evento pendiente ni pelea firmada
    if (pendingEvent == null && _eventCooldown == 0 && scheduledFight == null && isProfessional) {
      tryGenerateKotsOffer();
    }

    // --- LÓGICA DE CARRERA (AMATEUR VS PROFESIONAL) ---

    // 1. FASE AMATEUR — TORNEO IMMAF
    if (!isProfessional) {
      // SI NO HAS ACEPTADO EL TORNEO IMMAF (currentLeague es null), EL TIEMPO SE DETIENE
      if (currentLeague == null) return;

      if (scheduledFight == null && currentOffer == null) {
        // La primera pelea aparece rápido (1 sem de espera), las siguientes normal
        int restNeeded = amateurFightsCompleted == 0 ? 3 : 14; // avances de 2 días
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
      _addSocialNews("La Ansgar Fighting League (AFL) ofrece a ${currentFighter.name} su primer contrato profesional: $offerFights pelea(s).");
      return;
    }

    // 3. RUTINA PROFESIONAL: Ofertas normales de ligas o peleas bajo contrato
    if (currentLeague == null && currentLeagueOffer == null && _firstLeagueOfferSent) {
      _weeksWithoutOffer++;
      if (Random().nextInt(100) < 35) {
        _generateLeagueOffer();
        if (currentLeagueOffer != null) _weeksWithoutOffer = 0;
      }
      // Pista al jugador si lleva muchas semanas sin ofertas
      if (_weeksWithoutOffer == 28) { // ~8 semanas de juego sin ofertas
        final avg = _playerStatAvg;
        final netW = currentFighter.wins - currentFighter.losses;
        if (avg < 55) {
          _addSocialNews('⚠️ Ninguna promotora se mueve por ${currentFighter.name}. Con una media de $avg, el circuito no le ve todavía nivel.');
        } else if (netW <= 0) {
          _addSocialNews('⚠️ El récord negativo de ${currentFighter.name} asusta a las promotoras. Necesita más victorias que derrotas para que lleguen ofertas.');
        } else {
          _addSocialNews('⚠️ Las promotoras están evaluando el expediente de ${currentFighter.name}. Se espera movimiento pronto.');
        }
      }
    }
    else if (currentLeague != null && fightsLeftOnContract > 0 && scheduledFight == null && currentOffer == null) {
      // Las promotoras no programan peleas si estás en números rojos
      // Umbral reducido a 6 semanas (era 8) y probabilidad a 70% (era 55%) → ~4-5 peleas/año
      if (money >= -1000 && weeksSinceLastFight > 21) { // 21 × 2días ≈ 6 sem
        if (Random().nextInt(100) < 70) _generateFightOffer();
      }
    }
  }

  // --- GENERACIÓN DE OFERTA AMATEUR (TORNEO IMMAF) ---
  void _generateAmateurFightOffer() {
    Random rng = Random();

    // La ronda del torneo determina la dificultad
    int round = amateurFightsCompleted + 1; // 1=Grupos, 2=Semifinal, 3=Final
    int baseStat;
    String roundLabel;
    switch (round) {
      case 1:  baseStat = 45; roundLabel = "RONDA 1 — Fase de Grupos"; break;
      case 2:  baseStat = 53; roundLabel = "SEMIFINAL"; break;
      default: baseStat = 61; roundLabel = "GRAN FINAL"; break;
    }

    Fighter opponent = _generateImmafOpponent(currentFighter, rng, baseStat, round);

    // Torneo comprimido: ~1 semana entre peleas para que todo termine en ~1 mes
    int weeksAhead = 5 + rng.nextInt(4);
    int tWeek = week; int tMonth = month; int tYear = year;
    for (int i = 0; i < weeksAhead; i++) {
      tWeek++;
      if (tWeek > 15) { tWeek = 1; tMonth++; if (tMonth > 12) { tMonth = 1; tYear++; } }
    }

    currentOffer = FightOffer(opponent, tWeek, tMonth, tYear, 0);
    _addSocialNews("🌍 IMAF — $roundLabel: ${opponent.name} (${opponent.nickname}, ${opponent.recordString}) será su rival. El país entero pendiente.");
  }

  // --- GENERADOR DE RIVALES INTERNACIONALES IMMAF ---
  Fighter _generateImmafOpponent(Fighter player, Random rng, int baseStat, int round) {
    // Pool internacional por países (nunca España, ya que el jugador la representa)
    final List<Map<String, String>> intlPool = [
      // Rusia / Cáucaso
      {'name': 'Magomed Khasbulaev',   'country': '🇷🇺 Rusia'},
      {'name': 'Alibek Dzhaksybekov',  'country': '🇰🇿 Kazajistán'},
      {'name': 'Zelim Imadaev',        'country': '🇷🇺 Rusia'},
      {'name': 'Khamzat Murtazaliev',  'country': '🇷🇺 Rusia'},
      {'name': 'Adam Anzorović',       'country': '🇧🇦 Bosnia'},
      {'name': 'Ruslan Magomedov',     'country': '🇷🇺 Rusia'},
      // Brasil
      {'name': 'Gabriel Rodrigues Jr.','country': '🇧🇷 Brasil'},
      {'name': 'Felipe Moraes Silva',  'country': '🇧🇷 Brasil'},
      {'name': 'Mateus Dias',          'country': '🇧🇷 Brasil'},
      {'name': 'Vitor Oliveira',       'country': '🇧🇷 Brasil'},
      // Kazajistán
      {'name': 'Daniyar Sultanbekov',  'country': '🇰🇿 Kazajistán'},
      {'name': 'Shavkat Nurlanovich',  'country': '🇰🇿 Kazajistán'},
      // Francia
      {'name': 'Cyril Abdelkader Jr.', 'country': '🇫🇷 Francia'},
      {'name': 'Sofiane Mamoum',       'country': '🇫🇷 Francia'},
      {'name': 'Mohamed El Tahir',     'country': '🇫🇷 Francia'},
      // Georgia
      {'name': 'Lasha Buadze',         'country': '🇬🇪 Georgia'},
      {'name': 'Giorgi Tughushi',      'country': '🇬🇪 Georgia'},
      {'name': 'Zaza Revazishvili',    'country': '🇬🇪 Georgia'},
      // Reino Unido
      {'name': 'Jack Greenaway',       'country': '🏴󠁧󠁢󠁷󠁬󠁳󠁿 Gales'},
      {'name': 'Tom Reid',             'country': '🇬🇧 Reino Unido'},
      {'name': 'Danny Edwards',        'country': '🇬🇧 Reino Unido'},
      {'name': 'Paddy Connolly',       'country': '🇮🇪 Irlanda'},
      // EE.UU.
      {'name': 'Marcus Carter',        'country': '🇺🇸 EE.UU.'},
      {'name': 'Tyler Brooks',         'country': '🇺🇸 EE.UU.'},
      {'name': 'Kevin Walsh',          'country': '🇺🇸 EE.UU.'},
      // Japón
      {'name': 'Tatsuro Shimizu',      'country': '🇯🇵 Japón'},
      {'name': 'Kenta Yamamoto',       'country': '🇯🇵 Japón'},
      // Suecia
      {'name': 'Alexander Lindström',  'country': '🇸🇪 Suecia'},
      {'name': 'Nils Pettersson',      'country': '🇸🇪 Suecia'},
      // Turquía
      {'name': 'Murat Altun',          'country': '🇹🇷 Turquía'},
      {'name': 'Omer Keles',           'country': '🇹🇷 Turquía'},
      // Marruecos
      {'name': 'Khalid Taji',          'country': '🇲🇦 Marruecos'},
      {'name': 'Amine Zidane',         'country': '🇲🇦 Marruecos'},
      // Polonia
      {'name': 'Michal Oleksiejczuk Jr.','country': '🇵🇱 Polonia'},
      {'name': 'Pawel Krawczyk',       'country': '🇵🇱 Polonia'},
      // Rep. Checa / Eslovaquia
      {'name': 'Lukas Binder',         'country': '🇨🇿 Rep. Checa'},
      {'name': 'Marek Sindelar',       'country': '🇸🇰 Eslovaquia'},
      // Italia
      {'name': 'Lorenzo Moretti',      'country': '🇮🇹 Italia'},
      {'name': 'Giacomo Ferrara',      'country': '🇮🇹 Italia'},
      // Alemania
      {'name': 'Jonas Weber',          'country': '🇩🇪 Alemania'},
      {'name': 'Tobias Brandt',        'country': '🇩🇪 Alemania'},
    ];

    // No repetir rivales ya peleados
    final foughtNames = {
      ...currentFighter.history.map((r) => r.opponentName),
      ...amateurHistory.map((r) => r.opponentName),
    };
    List<Map<String, String>> available =
        intlPool.where((m) => !foughtNames.contains(m['name'])).toList();
    if (available.isEmpty) available = intlPool;

    // En la Final elegir de los "peligrosos" (segundo tercio del pool = más variados)
    Map<String, String> chosen;
    if (round == 3 && available.length > 6) {
      List<Map<String, String>> finalPool = available.sublist(available.length ~/ 2);
      chosen = finalPool[rng.nextInt(finalPool.length)];
    } else {
      chosen = available[rng.nextInt(available.length)];
    }

    // Récord previo coherente con la ronda (semifinalistas y finalistas sin derrotas en el torneo)
    int prevWins   = round == 1 ? rng.nextInt(4) : (1 + rng.nextInt(3));
    int prevLosses = round == 1 ? rng.nextInt(2) : 0;

    return Fighter(
      name:      chosen['name']!,
      nickname:  chosen['country']!,
      age:       19 + rng.nextInt(7),
      weightClass: player.weightClass,
      striking:        baseStat + rng.nextInt(6),
      grappling:       baseStat + rng.nextInt(6),
      submissions:     baseStat - 4 + rng.nextInt(6),
      takedownDefense: baseStat + rng.nextInt(5),
      power:           baseStat + rng.nextInt(8),
      cardio:          baseStat + 2 + rng.nextInt(6),
      chin:            baseStat + 6 + rng.nextInt(8),
      discipline:      55 + round * 3,
      injuryProneness: 55,
      fightIq:         baseStat - 5 + round * 2,
      charisma:        15,
    )
      ..rank   = 99
      ..wins   = prevWins
      ..losses = prevLosses;
  }

  // --- RESOLUCIÓN DE PELEA AMATEUR (TORNEO IMMAF) ---
  void resolveAmateurFight(bool playerWon, FightRecord record) {
    // El combate ya está simulado cuando se llama aquí: toca devolver al
    // peleador lo que le quitó el corte de peso.
    clearWeightCutEffects();
    amateurFightsCompleted++;
    amateurHistory.insert(0, record);
    weeksSinceLastFight = 0;

    final String roundName = amateurFightsCompleted == 1
        ? "Ronda 1 (Fase de Grupos)"
        : amateurFightsCompleted == 2
            ? "Semifinal"
            : "Gran Final";

    League? afl = availableLeagues.firstWhere(
        (l) => l.acronym == "AFL", orElse: () => availableLeagues.first);

    if (!playerWon) {
      // ❌ ELIMINADO del torneo — pasa al circuito profesional igualmente, pero con contrato más corto
      isProfessional = true;
      int offerFights = 1 + Random().nextInt(2);
      int purse = afl.basePurse;
      currentLeagueOffer = LeagueOffer(afl, offerFights, purse, isFirstPro: true);
      _firstLeagueOfferSent = true;
      _addSocialNews("❌ Eliminado en $roundName del IMAF. Récord amateur: ${_getAmateurRecord()}. La Ansgar Fighting League le da su primera oportunidad profesional: $offerFights pelea(s).");
      return;
    }

    if (amateurFightsCompleted >= amateurFightsTotal) {
      // 🏆 ¡CAMPEÓN MUNDIAL AMATEUR! — Pasa a pro con mejor contrato
      isProfessional = true;
      int offerFights = 2 + Random().nextInt(2);
      int purse = afl.basePurse + 600;
      currentLeagueOffer = LeagueOffer(afl, offerFights, purse, isFirstPro: true);
      _firstLeagueOfferSent = true;
      _addSocialNews("🏆 ¡¡CAMPEÓN MUNDIAL AMATEUR IMAF!! ¡Perfecto 3-0 en el torneo! ${currentFighter.name} es la gran promesa del país. La Ansgar Fighting League le ofrece su primer contrato profesional: $offerFights pelea(s) a \$$purse.");
      // Evento bloqueante de celebración
      pendingEvent = RandomEvent(
        '🏆 ¡¡CAMPEÓN MUNDIAL AMATEUR IMAF!!',
        '¡¡ENHORABUENA, CAMPEÓN!! 🏅\n\nHas conquistado el IMAF World Amateur Championship con un perfecto 3-0. Eres el mejor amateur del mundo en tu división.\n\nLa prensa nacional se vuelca en ti. Las redes sociales explotan. Ansgar Fighting League quiere ficharte YA.\n\nTu carrera profesional comienza ahora. El mundo te espera.',
        '¡A POR EL SUEÑO PROFESIONAL!',
        '¡A POR EL SUEÑO PROFESIONAL!',
        (m) {
          m.currentFighter.morale = 100;
          m.currentFighter.charisma = (m.currentFighter.charisma + 15).clamp(0, 100);
          m.bonusReputation += 5;
          return 'Moral al máximo · +15 carisma · +5 reputación';
        },
        (m) {
          m.currentFighter.morale = 100;
          m.currentFighter.charisma = (m.currentFighter.charisma + 15).clamp(0, 100);
          m.bonusReputation += 5;
          return 'Moral al máximo · +15 carisma · +5 reputación';
        },
      );
    } else {
      String nextRound = amateurFightsCompleted == 1 ? "Semifinal" : "Gran Final";
      _addSocialNews("✅ ¡Victoria de ${currentFighter.name} en $roundName! Avanza a la $nextRound del IMAF.");
    }
  }

  String _getAmateurRecord() {
    int w = amateurHistory.where((r) => r.result == "W").length;
    int l = amateurHistory.where((r) => r.result == "L").length;
    return "$w-$l";
  }


  int _fightWeightLimitForClass(String wc) {
    final match = RegExp(r'(\d+)\s*kg').firstMatch(wc);
    if (match != null) return int.parse(match.group(1)!);
    return 120;
  }

  // Elimina al jugador del IMMAF por lesión/retirada — sin sumar pelea completada
  void _eliminateFromImmafByInjury() {
    League? afl = availableLeagues.firstWhere(
      (l) => l.acronym == 'AFL', orElse: () => availableLeagues[1]);
    int offerFights = 2 + Random().nextInt(2);
    currentLeagueOffer = LeagueOffer(afl, offerFights, afl.basePurse, isFirstPro: true);
    _firstLeagueOfferSent = true;
    isProfessional = true;
    _addSocialNews("🚑 Eliminado del IMAF por lesión — retirada médica. Récord amateur: ${_getAmateurRecord()}. La Ansgar Fighting League le da su primera oportunidad profesional.");
  }

  // ========================================================================
  // --- INVERSIONES, DIETA, PESO, ACADEMIA, MARCA ---
  // ========================================================================

  void _tickInvestments() {
    final rng2 = Random();
    for (int i = activeInvestments.length - 1; i >= 0; i--) {
      final inv = activeInvestments[i];
      if (inv.hasLost) continue;
      int lossChance = inv.risk == InvestmentRisk.alto ? 8
          : inv.risk == InvestmentRisk.medio ? 3 : 1;
      if (rng2.nextInt(100) < lossChance) {
        inv.hasLost = true;
        final lost = (inv.amountInvested * 0.7).toInt();
        money -= lost;
        _addSocialNews('La inversión de ${currentFighter.name} en "${inv.name}" se ha hundido: \$$lost perdidos.');
        continue;
      }
      money += inv.weeklyReturn;
      inv.weeksLeft--;
      if (inv.weeksLeft <= 0) {
        _addSocialNews('Inversión "${inv.name}" completada. Capital + beneficios recuperados.');
        activeInvestments.removeAt(i);
      }
    }
  }

  void _applyLifestyleEffects() {
    final f = currentFighter;
    switch (lifestyle) {
      case LifestyleChoice.activoRecovery:
        fatigue = (fatigue - 2.0).clamp(0.0, 100.0);
        break;
      case LifestyleChoice.socialLife:
        f.charisma = (f.charisma + 1).clamp(0, 100);
        f.gainFollowers(500 + Random().nextInt(1500));
        fatigue = (fatigue + 1.5).clamp(0.0, 100.0);
        break;
      case LifestyleChoice.isolated:
        f.discipline = (f.discipline + 1).clamp(0, 100);
        f.morale = (f.morale - 1).clamp(0, 100);
        break;
      case LifestyleChoice.balanced:
        break;
    }
  }

  void _adjustBodyWeight() {
    final f = currentFighter;
    if (f.currentWeightKg == 0) {
      f.currentWeightKg = f.walkAroundWeightKg.toDouble();
    }
    switch (currentDiet) {
      case DietPlan.bulk:
        f.currentWeightKg += 0.25;
        break;
      case DietPlan.cutting:
        f.currentWeightKg = (f.currentWeightKg - 0.25).clamp(
            _fightWeightLimitForClass(f.weightClass).toDouble(), 999.0);
        break;
      case DietPlan.keto:
        f.currentWeightKg = (f.currentWeightKg - 0.15).clamp(
            _fightWeightLimitForClass(f.weightClass).toDouble(), 999.0);
        break;
      case DietPlan.normal:
        break;
    }
  }

  String conductWeighIn() {
    final f = currentFighter;
    final int limit = _fightWeightLimitForClass(f.weightClass);
    final double weight = f.currentWeightKg > 0 ? f.currentWeightKg : f.walkAroundWeightKg.toDouble();
    final double overBy = weight - limit;
    if (overBy <= 0) {
      weighInPassed = true;
      weighInFailed = false;
      if (weight < limit - 3) {
        // Decía "temporalmente reducidos" y los restaba PARA SIEMPRE. Ahora
        // va por el mismo carril temporal que el resto del corte.
        _aplicarModCorte('chin', -2);
        _aplicarModCorte('cardio', -2);
        return 'Pesaje: ${weight.toStringAsFixed(1)} kg ✓ (límite: $limit kg). Te has pasado de corte — barbilla y cardio mermados para este combate.';
      }
      return 'Pesaje: ${weight.toStringAsFixed(1)} kg ✓ (límite: $limit kg). Perfecto.';
    } else {
      weighInFailed = true;
      weighInPassed = false;
      final penalty = (currentContractPurse * 0.20).toInt();
      money -= penalty;
      _addSocialNews('FALLO EN EL PESAJE: ${overBy.toStringAsFixed(1)} kg por encima. Multa de \$$penalty (20% del bolso).');
      return 'FALLASTE EL PESAJE: ${weight.toStringAsFixed(1)} kg (límite: $limit kg). Multa de \$$penalty. La pelea puede cancelarse.';
    }
  }

  void generatePressConference(Fighter opponent) {
    final rng2 = Random();
    List<String> headlines = [
      "La prensa se llena para la conferencia de ${currentFighter.name} vs ${opponent.name}.",
      "Tensión máxima en la sala de prensa. Los dos se miran fijamente.",
      "El público abarrota el auditorio. Todos quieren ver la cara a cara.",
      "Los periodistas no paran de disparar preguntas. La rivalidad es palpable.",
      "El fotógrafo pide que se acerquen para la foto. Nadie se mueve.",
      "La sala está en silencio. El primero en hablar marca el tono de la pelea.",
      "Los medios internacionales cubren el evento. La presión es real.",
      "Se nota la electricidad en el aire. Esto es más que un combate.",
    ];
    pendingEvent = RandomEvent(
      'CONFERENCIA DE PRENSA',
      '${headlines[rng2.nextInt(headlines.length)]}\n\n${opponent.name} dice:\n"${_getTrashTalkLine(opponent, rng2)}"\n\n¿Cómo respondes?',
      'ATACAR ("${_getAggressiveResponse(currentFighter, rng2)}")',
      'RESPETAR ("${_getRespectfulResponse(currentFighter, rng2)}")',
      (m) {
        m.currentFighter.charisma = (m.currentFighter.charisma + 3).clamp(0, 100);
        m.currentFighter.morale = (m.currentFighter.morale + 5).clamp(0, 100);
        m.currentFighter.gainFollowers(5000 + Random().nextInt(15000));
        m.currentFighter.trashTalkPending = true;
        m._addSocialNews('${m.currentFighter.name} va al ataque en la conferencia. La rivalidad sube de nivel.');
        return '+3 carisma · +5 moral · seguidores nuevos · el rival viene caliente';
      },
      (m) {
        m.currentFighter.discipline = (m.currentFighter.discipline + 2).clamp(0, 100);
        m.currentFighter.gainFollowers(2000 + Random().nextInt(5000));
        m.currentFighter.wasRespectfulPending = true;
        m._addSocialNews('${m.currentFighter.name} muestra respeto en la conferencia. La clase habla.');
        return '+2 disciplina · seguidores nuevos · llegas a la pelea con la cabeza fría';
      },
    );
  }

  String _getTrashTalkLine(Fighter opp, Random r) {
    final lines = [
      "Este fin de semana te voy a destruir. No hay discusión.",
      "¿Ves estas manos? Son lo último que vas a ver consciente.",
      "He visto tu cinta. Eres predecible. Esto va a ser corto.",
      "No eres mi rival. Eres mi víctima programada.",
      "Llevas semanas hablando. El sábado se cierra la boca.",
      "Entrenas con B-team. Yo entreno con los mejores del mundo. No hay historia.",
      "¿Cuántas semanas llevas en el gym? Porque yo llevo toda mi vida.",
      "No me importa tu récord. Lo que importa es el sábado, y el sábado eres mío.",
      "He noqueado a gente mejor que tú. Esto no me quita el sueño.",
      "Cuando te despiertes en la lona vas a entender que nunca debiste aceptar esta pelea.",
      "Tu equipo te mintió. Te dijeron que podías ganarme. Lamento lo que viene.",
      "Cuida la mandíbula. Yo no paro hasta que caigas.",
      "Llevo soñando con esto. Tú eres el obstáculo que quiero eliminar.",
      "Bonito récord. Pena que acabe aquí.",
      "Tu mejor pelea no supera mi peor día de entrenamiento.",
    ];
    return lines[r.nextInt(lines.length)];
  }

  String _getAggressiveResponse(Fighter f, Random r) {
    final lines = [
      "Hablas mucho para alguien que va a probar el suelo.",
      "Guarda energía para la pelea. La vas a necesitar.",
      "Te veo el sábado. Trae todo lo que tienes.",
      "Eso es lo que dijo el último. Pregúntale cómo le fue.",
      "No te conozco y tampoco me importa. Sábado te doy clases.",
      "Discurso bonito. Mal momento para hacerlo frente a mí.",
      "Sigo tus redes. Hablas más fuera que dentro de la jaula. Eso cambia el sábado.",
      "Cuantas más palabras sueltas ahora, peor vas a quedar después.",
      "Me motivas. Gracias por el discurso. Nos vemos.",
      "Hay dos tipos de luchadores: los que cumplen y los que hablan. Pronto sabrás cuál eres.",
      "Eso lo dicen todos antes. Tú no eres la excepción.",
      "Mi preparación no cambia por lo que digas aquí. Sábado hablamos en la jaula.",
    ];
    return lines[r.nextInt(lines.length)];
  }

  String _getRespectfulResponse(Fighter f, Random r) {
    final lines = [
      "Es un gran luchador. El sábado veremos quién es mejor ese día.",
      "El respeto se gana en la jaula. Ahí nos vemos.",
      "Nada personal. Esto es MMA. Que gane el mejor.",
      "He estudiado su pelea. Sé lo que puede hacer. Eso me motiva a trabajar más duro.",
      "Cada uno con sus palabras. Yo prefiero dejar que la pelea hable.",
      "Es profesional. Dice lo que tiene que decir. Yo también tengo trabajo que hacer el sábado.",
      "Todo el respeto del mundo. Y el sábado, también todo lo que tengo en la jaula.",
      "Conozco su nivel. Por eso entreno como entreno. Será una gran pelea.",
      "El hate no me da energía. Me la da el trabajo diario. Sábado lo demuestro.",
      "Mis acciones hablan mejor que mis palabras. El sábado, acción.",
    ];
    return lines[r.nextInt(lines.length)];
  }

  void checkAndAddRival(Fighter opponent, bool playerWon) {
    bool alreadyFought = currentFighter.history.any((r) => r.opponentName == opponent.name);
    if (alreadyFought || !playerWon) {
      if (!rivals.contains(opponent.name)) {
        rivals.add(opponent.name);
        _addSocialNews('Nueva RIVALIDAD: ${currentFighter.name} vs ${opponent.name}. La historia entre estos dos no ha terminado.');
      }
    }
  }

  String buildAcademy() {
    if (academyLevel >= 3) return 'Tu academia ya está al máximo nivel.';
    final int cost = [0, 25000, 60000, 120000][academyLevel + 1];
    if (money < cost) return 'No tienes suficiente dinero. Necesitas \$$cost.';
    money -= cost;
    academyLevel++;
    final int income = [800, 2000, 4500][academyLevel - 1];
    _addSocialNews('Academia MMA abierta (Nivel $academyLevel). Ingresos pasivos: +\$$income/mes.');
    return 'Academia Nivel $academyLevel inaugurada. Genera \$$income/mes pasivos.';
  }

  String buildPersonalBrand() {
    if (hasPersonalBrand) return 'Ya tienes tu marca personal registrada.';
    if (money < 15000) return 'Necesitas \$15,000 para crear tu marca personal.';
    money -= 15000;
    hasPersonalBrand = true;
    currentFighter.charisma = (currentFighter.charisma + 5).clamp(0, 100);
    currentFighter.gainFollowers(25000);
    _addSocialNews('${currentFighter.name} lanza su marca personal. Ya es más que un peleador.');
    return '¡Marca personal registrada! +5 Carisma, +25K seguidores. Los contratos de patrocinio mejorarán.';
  }

  String investMoney(int investmentIndex) {
    if (investmentIndex < 0 || investmentIndex >= availableInvestments.length) return 'Inversión no disponible.';
    final data = availableInvestments[investmentIndex];
    final int cost = data['cost'] as int;
    if (money < cost) return 'Necesitas \$$cost para esta inversión.';
    if (activeInvestments.length >= 3) return 'Ya tienes 3 inversiones activas. Espera a que terminen.';
    money -= cost;
    activeInvestments.add(Investment(
      data['name'] as String,
      cost,
      data['weeklyReturn'] as int,
      data['weeks'] as int,
      data['risk'] as InvestmentRisk,
    ));
    _addSocialNews('Inversión iniciada: ${data['name']}. Retorno esperado: +\$${data['weeklyReturn']}/sem por ${data['weeks']} semanas.');
    return 'Inversión realizada: ${data['name']}. \$$cost invertidos.';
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
    Sponsor("Tienda Marcial Iberia", "La tienda de artes marciales de tu ciudad. Guantes gratis incluidos.", 300, 0),
    Sponsor("MMA Madness Blog", "Blogger local que te paga por aparecer en su canal de YouTube.", 180, 0),
    Sponsor("Fisio SportsClub", "Centro de fisioterapia que quiere asociar su imagen al deporte.", 420, 4),
    Sponsor("FightFuel Drinks", "Bebida isotónica local. Caja mensual y logo en el pantalón corto.", 220, 0),
    Sponsor("Vendas y Guantes SL", "Proveedor de material de entrenamiento local. Sencillo pero fiable.", 280, 0),
    Sponsor("MMA Guerrero Shop", "Tienda online de ropa y accesorios de combate. Sin glamour.", 190, 0),
    Sponsor("Farmacia Deporte Vital", "Farmacia especializada en suplementos legales para deportistas.", 380, 3),

    // Nivel 1 - pequeña reputación
    Sponsor("Gimnasio Local Toro Loco", "Te pagan por llevar su logo y dar clases 2h/semana.", 600, 10),
    Sponsor("RumbleGear España", "Ropa técnica de calidad media. Muy seguidos en Instagram.", 800, 12),
    Sponsor("CBD Recovery", "Sponsor de recuperación muscular. Muy de moda en el deporte.", 700, 10),
    Sponsor("Casino Online Fortuna", "Dinero fácil, aunque genera algo de polémica.", 900, 15),
    Sponsor("IronBody Nutrition", "Empresa de nutrición deportiva regional con buena imagen.", 1000, 15),
    Sponsor("Tap Out España", "La franquicia llega a España. Contrato de imagen de categoría media.", 1200, 18),
    Sponsor("FightZone TV", "Canal de MMA online. Pagas por aparecer en sus emisiones en directo.", 850, 12),
    Sponsor("Bodega Guerrero", "Bodega española que patrocina deportistas locales. Clásico.", 650, 8),
    Sponsor("Clínica Dental Flores", "Un dentista que quiere estar asociado a los deportes de contacto.", 550, 6),
    Sponsor("Proteinex Labs", "Laboratorio de suplementos emergente. Contrato modesto pero estable.", 950, 14),
    Sponsor("Combat Energy", "Bebida energética regional con imagen agresiva y base de fans joven.", 750, 11),
    Sponsor("MMA Express Podcast", "El podcast de MMA más escuchado en habla hispana. Publicidad integrada.", 620, 9),
    Sponsor("MuscleTech Iberia", "Distribuidora ibérica de una marca americana conocida en el gym.", 1100, 17),
    Sponsor("Apuestas JuegaSafe", "Plataforma de apuestas con buena reputación y buen alcance.", 980, 16),
    Sponsor("LuchaCoin Crypto", "Proyecto de criptomoneda que patrocina luchadores para darse a conocer.", 830, 13),

    // Nivel 2 - reputación media
    Sponsor("EliteStack Nutrition", "Distribución nacional. Descuentos y fijo mensual sólido.", 1500, 28),
    Sponsor("Monster Energy (regional)", "Acuerdo regional. Tu cara en las latas locales.", 2000, 30),
    Sponsor("Reebok Combat", "División de combate de Reebok. Imagen de marca internacional.", 2200, 32),
    Sponsor("Vodka Nemov (patrocinio ruso)", "Marca de vodka que patrocina luchadores europeos. Polémico.", 1800, 25),
    Sponsor("Apuestas BetMMA", "Plataforma de apuestas deportivas. Agresivos con la publicidad.", 2500, 35),
    Sponsor("Intersport Combat", "Gran cadena deportiva. Contrato de embajador regional.", 1700, 26),
    Sponsor("Red Fox Apparel", "Ropa técnica de alta visibilidad. Te hacen el kit completo.", 1900, 28),
    Sponsor("ProGuard Equipment", "Fabricante de equipos de protección. Contrato de 2 años.", 2100, 30),
    Sponsor("Academia Spartan Online", "Plataforma de formación de MMA online. Cara de la campaña.", 1600, 22),
    Sponsor("BossGear International", "Equipación de combate de nivel medio-alto. Buena presencia en redes.", 2300, 33),
    Sponsor("Omega Sports Lab", "Laboratorio de nutrición de alto nivel. Contrato de embajador científico.", 1950, 29),
    Sponsor("Cerveza Combate", "Marca de cerveza artesanal ligada al mundo MMA. Muy orgullosa de ello.", 1650, 24),
    Sponsor("ElSport.es", "Portal deportivo con millones de lectores. Colaboración editorial exclusiva.", 1750, 27),
    Sponsor("KettlePro España", "Líder en equipamiento funcional y kettlebells. Te ponen en su web.", 1450, 22),
    Sponsor("Clinica RendimientoMax", "Centro de medicina deportiva. Te cubren revisiones + imagen de marca.", 2050, 31),

    // Nivel 3 - reputación alta
    Sponsor("Bebida Energética THUNDERX", "Tu propia lata edición limitada. Contrato de imagen nacional.", 3500, 55),
    Sponsor("Alliance Gym Oficial", "Asociación con la cadena oficial. Presencia global garantizada.", 4000, 60),
    Sponsor("Oakley Combat", "Gafas, accesorios y ropa técnica de alta gama.", 5000, 65),
    Sponsor("Hayabusa Premium", "Los mejores guantes del mercado. Embajador de marca.", 4500, 58),
    Sponsor("Scitec Nutrition Elite", "Marca europea de suplementos de élite. Patrocinio top.", 3800, 55),
    Sponsor("GoPro Athletes", "La marca de cámaras te quiere en su equipo de atletas.", 3200, 50),
    Sponsor("Alpinestars MMA", "Ropa y protecciones de primer nivel. Contrato plurianual.", 4200, 58),
    Sponsor("Under Armour Combat", "El programa de atletas de élite de Under Armour.", 5500, 68),
    Sponsor("Venum Global", "La mayor marca de artes marciales del mundo. Quieren tu imagen.", 5200, 66),
    Sponsor("Prime Hydration", "La bebida de moda entre los atletas de élite. Muy seguidos en TikTok.", 3600, 52),
    Sponsor("Modelo Beer (internacional)", "La cerveza oficial de muchos eventos de MMA. Contrato de imagen.", 4100, 57),
    Sponsor("EliteForm Gym Chain", "Cadena de gimnasios internacional que te quiere como imagen global.", 3900, 56),
    Sponsor("Daddario Tech Sports", "Wearables y tecnología deportiva. Tu cara en su campaña global.", 4700, 62),

    // Nivel 4 - élite
    Sponsor("AlphaFit Global", "Contrato de estrella mundial. Vallas publicitarias en 3 países.", 8000, 90),
    Sponsor("Volkswagen Combat", "El grupo VW patrocina a luchadores de élite europeos.", 10000, 95),
    Sponsor("Crypto.Fight", "Plataforma cripto que patrocina al top 10 mundial.", 12000, 100),
    Sponsor("Nike Fighting", "El acuerdo más icónico del deporte de combate mundial.", 15000, 110),
    Sponsor("Red Bull Athletes", "El programa de patrocinio más exclusivo del deporte mundial.", 18000, 115),
    Sponsor("Adidas Combat Elite", "Contrato de élite con la marca alemana. Icónico.", 14000, 108),
    Sponsor("BMW Motorsport x Combat", "La alianza más exclusiva entre automoción y deporte de combate.", 11000, 97),
    Sponsor("Apple Fitness+ Elite", "El programa de atletas de la marca tecnológica más valiosa del mundo.", 16000, 112),
    Sponsor("Rolex Prestige Athletes", "Solo dos o tres atletas por deporte. El reloj de los campeones.", 20000, 118),

    // ------------------------------------------------------------------
    // AMPLIACION: mas marcas en TODOS los escalones.
    //
    // Con la lista corta, en cuanto pasabas de reputacion media te quedabas
    // sin ofertas nuevas y los tres huecos de patrocinio se llenaban siempre
    // con las mismas cuatro marcas. Ahora hay competencia real en cada tramo
    // y dos carreras distintas no llevan el mismo pantalon.
    // ------------------------------------------------------------------

    // Nivel 0 - barrio
    Sponsor("Carniceria Hermanos Ruiz", "El carnicero del mercado te patrocina a cambio del logo y una foto.", 160, 0),
    Sponsor("Taller Mecanico El Piston", "Te arreglan el coche gratis y llevas su pegatina.", 240, 0),
    Sponsor("Peluqueria Estilo Combate", "Cortes gratis de por vida y tu cara en el escaparate.", 140, 0),
    Sponsor("Pizzeria Da Vinci", "Cena gratis los domingos y su logo en la camiseta de calentamiento.", 175, 0),
    Sponsor("Autoescuela Rapida", "Patrocinio modesto de un negocio familiar del barrio.", 210, 0),
    Sponsor("Ferreteria Central", "El de toda la vida. Poco dinero, cero exigencias.", 165, 0),
    Sponsor("Copisteria Rapid", "Te imprimen carteles gratis y ponen su logo pequenito.", 130, 0),
    Sponsor("Herbolario Vida Sana", "Infusiones y vitaminas. Cree de verdad en lo que vende.", 260, 2),
    Sponsor("Panaderia La Espiga", "Pan y bolleria integral. Patrocinio simpatico de barrio.", 195, 0),
    Sponsor("Lavanderia Express", "Te lavan el equipo del gym gratis. Suena poco, se agradece mucho.", 145, 0),

    // Nivel 1 - te empiezan a conocer
    Sponsor("Cafeteria Nomad Coffee", "Cadena de cafeterias de especialidad con clientela joven.", 640, 9),
    Sponsor("Barberia Kings Cut", "La barberia de moda de la ciudad. Muy fuerte en Instagram.", 720, 11),
    Sponsor("Tattoo Studio Ronin", "Estudio de tatuajes que patrocina peleadores. Tinta incluida.", 580, 8),
    Sponsor("Zumos Naturales BioFruit", "Marca de zumos prensados en frio con imagen saludable.", 690, 10),
    Sponsor("Padel Indoor Center", "Club deportivo que quiere asociarse a un deporte mas duro.", 760, 12),
    Sponsor("Seguros Aguila", "Correduria de seguros local. Aburrido pero paga puntual.", 880, 14),
    Sponsor("Ortopedia Movimiento", "Plantillas y material de recuperacion a medida.", 610, 9),
    Sponsor("Academia Idiomas Fluent", "Te pagan por aparecer en su campana de matriculacion.", 560, 7),
    Sponsor("Inmobiliaria TuCasa", "Agencia local que patrocina deportistas del barrio.", 920, 15),
    Sponsor("Restaurante Brasa Negra", "Asador que te alimenta y te paga. Buen trato.", 780, 12),
    Sponsor("Optica Vision Plus", "Gafas de sol de marca y un fijo mensual decente.", 670, 10),
    Sponsor("Videojuegos RetroBox", "Tienda de videojuegos con comunidad enorme en Twitch.", 730, 11),

    // Nivel 2 - ya suenas
    Sponsor("Telefonia MoviGo", "Operadora movil que patrocina deporte regional.", 1550, 24),
    Sponsor("Cadena Hotelera Nordic", "Alojamiento gratis en desplazamientos + fijo mensual.", 1850, 27),
    Sponsor("Rent a Car Velox", "Coche de empresa a tu disposicion y su logo en el pecho.", 1400, 21),
    Sponsor("Banco Digital Neo", "Banco online que quiere imagen joven y agresiva.", 2200, 34),
    Sponsor("Ropa Urbana STREETFIGHT", "Marca de streetwear con estetica de combate.", 1750, 26),
    Sponsor("App Entrenamiento FitLoop", "Aplicacion de entrenamiento que te quiere como entrenador virtual.", 1600, 25),
    Sponsor("Bebida Isotonica AQUAFIGHT", "Isotonica nacional que patrocina varios gimnasios.", 1500, 23),
    Sponsor("Colchones DescansoPro", "Suena a broma, pero el descanso es media carrera. Pagan bien.", 1300, 20),
    Sponsor("Clinica Capilar Renova", "Injerto capilar gratis incluido en el contrato. Sin comentarios.", 1900, 29),
    Sponsor("Snacks ProteinBite", "Barritas de proteina con distribucion en supermercados.", 1450, 22),
    Sponsor("Gafas Deportivas Kobra", "Marca tecnica emergente, muy agresiva en marketing.", 1250, 19),
    Sponsor("Plataforma FightPass Iberia", "Servicio de streaming de MMA regional. Te quieren de imagen.", 2100, 32),
    Sponsor("Suplementos Titan Labs", "Laboratorio con distribucion en toda la peninsula.", 1700, 26),
    Sponsor("Motos ScooterOne", "Marca de motos electricas urbanas. Te dan una y la publicitas.", 1350, 21),

    // Nivel 3 - primera fila
    Sponsor("Everlast Combat", "La marca clasica del boxeo entra en el MMA y te quiere.", 3400, 53),
    Sponsor("RDX Sports", "Equipamiento de combate con presencia mundial.", 3100, 49),
    Sponsor("Optimum Nutrition Pro", "La marca de proteina mas vendida del mundo.", 4300, 59),
    Sponsor("Garmin Athletes", "Relojes y sensores. Te miden hasta el sueno.", 3700, 54),
    Sponsor("Fanatics Fight Merch", "Gigante del merchandising deportivo. Tu linea de camisetas.", 4400, 61),
    Sponsor("DAZN Fight Club", "Plataforma global de deportes de combate. Contrato de imagen.", 4900, 64),
    Sponsor("Bang Energy Athletes", "Bebida energetica con marketing brutal en redes.", 3300, 51),
    Sponsor("Fuji Sports", "Kimonos y equipamiento de grappling de referencia mundial.", 3050, 48),
    Sponsor("Nordic Whey Elite", "Proteina escandinava de gama alta. Imagen limpia y cara.", 4600, 62),
    Sponsor("Samsung Sports Tech", "Wearables y moviles. Campana internacional con tu cara.", 5100, 65),
    Sponsor("Titan Fight Wear", "Ropa de competicion de alto rendimiento. Kit completo a medida.", 3450, 52),
    Sponsor("Sanabul Global", "Marca de equipamiento con crecimiento explosivo.", 3250, 50),

    // Nivel 4 - los que solo llaman a los mejores
    Sponsor("Emirates Athletes", "La aerolinea patrocina a los mejores del mundo. Vuelos incluidos.", 13000, 102),
    Sponsor("Mercedes-AMG Combat", "El programa de embajadores de la estrella. Coche incluido.", 12500, 100),
    Sponsor("Hublot Fight Legends", "Relojeria suiza de altisima gama. Solo campeones.", 17000, 113),
    Sponsor("Meta Athletes Program", "El programa de creadores de elite. Alcance planetario.", 13500, 104),
    Sponsor("Puma Combat Elite", "La respuesta de Puma a los contratos de combate de la competencia.", 12000, 99),
    Sponsor("Qatar Sports Investment", "Fondo deportivo que patrocina a las estrellas mundiales.", 19000, 116),
    Sponsor("Netflix Sports Docs", "Serie documental sobre tu carrera. Contrato de imagen global.", 15500, 110),
    Sponsor("Toyota Global Athletes", "El mayor fabricante del mundo te quiere en su equipo olimpico.", 11500, 98),
  ];

  void _tryGenerateSponsorOffer() {
    int myRep = currentFighter.reputation + currentAgent.reputationBonus;
    Random rng = Random();

    // Filtra los que puedes optar y que no te hayan ofrecido ya
    // Sponsors ya activos
    final Set<String> activeNames = activeSponsors.map((c) => c.sponsor.name).toSet();
    
    List<Sponsor> eligible = _allPossibleSponsors.where((s) =>
      myRep >= s.minReputation &&
      !_offeredSponsorNames.contains(s.name) &&
      !activeNames.contains(s.name) // No ofrecer uno ya activo
    ).toList();

    if (eligible.isEmpty) return;

    eligible.sort((a, b) => a.minReputation.compareTo(b.minReputation));
    int pickIndex = rng.nextInt(eligible.length > 3 ? 3 : eligible.length);
    Sponsor chosen = eligible[pickIndex];

    List<String> pitches = [
      "Su agente de marketing te llama directamente. '${chosen.name} quiere tu cara en su campaña. +\$${chosen.monthlyIncome}/mes.'",
      "'${chosen.name} te ha seguido durante tus últimas peleas. Queremos hablar. +\$${chosen.monthlyIncome}/mes.'",
      "Tu mánager te avisa: '${chosen.name} ha hecho una oferta formal. +\$${chosen.monthlyIncome}/mes.'",
      "Mensaje en Instagram: '${chosen.name} te ha enviado una propuesta de patrocinio. +\$${chosen.monthlyIncome}/mes.'",
      "Un representante de ${chosen.name} te espera en el hotel del evento. +\$${chosen.monthlyIncome}/mes.",
    ];
    final String pitch = pitches[rng.nextInt(pitches.length)];

    // Llega como evento igual que los demás — aparece en el tab de Inicio
    final Sponsor capturedSponsor = chosen;
    pendingEvent = RandomEvent(
      'OFERTA DE PATROCINIO',
      '${capturedSponsor.name}\n\n$pitch\n\n${capturedSponsor.description}',
      'FIRMAR (+\$${capturedSponsor.monthlyIncome}/mes)',
      'DECLINAR',
      (m) {
        if (m.activeSponsors.length >= maxSponsorSlots) {
          // Antes esto cerraba el evento sin decir nada y el jugador se
          // quedaba sin saber por que no habia pasado nada.
          return 'No te quedan huecos de patrocinio libres. El acuerdo se cae.';
        }
        final rng2 = Random();
        final List<int> durations = [12, 18, 24, 36];
        final months = durations[rng2.nextInt(durations.length)];
        m.activeSponsors.add(ActiveSponsorContract(capturedSponsor, months, months, m.month, m.year));
        m.currentSponsor = capturedSponsor;
        m.pendingSponsorOffer = null;
        m._addSocialNews('${m.currentFighter.name} cierra acuerdo con ${capturedSponsor.name}.');
        return 'Contrato firmado: +\$${capturedSponsor.monthlyIncome}/mes durante \$months meses';
      },
      (m) {
        m.pendingSponsorOffer = null;
        return 'Rechazas a ${capturedSponsor.name}. Volverán a llamar otras marcas.';
      },
    );
    _offeredSponsorNames.add(chosen.name);
  }

  // ========================================================================
  // --- EVENTOS ALEATORIOS ---
  // ========================================================================
  void _generateRandomEvent() {
    pendingEvent = buildRandomEvent(this, _rng);
  }

  /// Resuelve la opcion elegida y deja el resultado en `lastEventOutcome`
  /// para que la UI pueda ensenarlo.
  ///
  /// `pendingEvent` se limpia ANTES de ejecutar el handler a proposito: hay
  /// eventos que hacen avanzar el calendario, y avanzar puede generar un
  /// evento nuevo. Si se limpiara despues, ese evento nuevo se borraria nada
  /// mas nacer.
  String resolveEvent({required bool optionA}) {
    final ev = pendingEvent;
    if (ev == null) return '';
    pendingEvent = null;
    final String texto = optionA ? ev.onOptionA(this) : ev.onOptionB(this);
    lastEventOutcome = texto;
    lastEventTitle = ev.title;
    return texto;
  }

  /// Resultado de la ultima decision, para mostrarlo al jugador.
  String lastEventOutcome = '';
  String lastEventTitle = '';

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
  // ========================================================================
  // --- CORTE DE PESO ---
  //
  // Ahora el corte modifica al peleador SOLO PARA ESTE COMBATE y se revierte
  // al terminarlo. Antes el desgaste era permanente y el premio no existía.
  // ========================================================================

  /// Lo que el corte le ha quitado o dado al peleador para este combate.
  /// Se guarda lo REALMENTE aplicado (ya recortado por los topes) para poder
  /// devolverlo exacto al acabar.
  final Map<String, int> _weightCutMods = {};

  bool get hasActiveWeightCut => _weightCutMods.isNotEmpty;

  void _aplicarModCorte(String stat, int delta) {
    if (delta == 0) return;
    final f = currentFighter;
    int aplicado = 0;
    switch (stat) {
      case 'cardio':
        final nuevo = (f.cardio + delta).clamp(1, f.maxCardio);
        aplicado = nuevo - f.cardio;
        f.cardio = nuevo;
        break;
      case 'chin':
        final nuevo = (f.chin + delta).clamp(1, f.maxChin);
        aplicado = nuevo - f.chin;
        f.chin = nuevo;
        break;
      case 'power':
        final nuevo = (f.power + delta).clamp(1, f.maxPower);
        aplicado = nuevo - f.power;
        f.power = nuevo;
        break;
      case 'striking':
        final nuevo = (f.striking + delta).clamp(1, 99);
        aplicado = nuevo - f.striking;
        f.striking = nuevo;
        break;
    }
    if (aplicado != 0) {
      _weightCutMods[stat] = (_weightCutMods[stat] ?? 0) + aplicado;
    }
  }

  /// Devuelve al peleador como estaba antes del pesaje. Se llama al terminar
  /// cualquier combate.
  void clearWeightCutEffects() {
    if (_weightCutMods.isEmpty) {
      fightStatMultiplier = 1.0;
      activePursePenalty = 0;
      return;
    }
    final pendientes = Map<String, int>.from(_weightCutMods);
    _weightCutMods.clear();
    for (final e in pendientes.entries) {
      _aplicarModCorte(e.key, -e.value);
    }
    _weightCutMods.clear();
    fightStatMultiplier = 1.0;
    activePursePenalty = 0;
  }

  String attemptWeightCut(int aggressionLevel) {
    Random rng = Random();

    // Por si se encadenan dos pesajes sin combate de por medio.
    clearWeightCutEffects();

    int agePenalty = currentFighter.age > 32 ? (currentFighter.age - 32) * 5 : 0;
    int successChance =
        currentFighter.discipline - agePenalty - (fatigue * 0.2).toInt();

    // El nutricionista reduce el desgaste, no el premio.
    double weightCutMod = (1.0 -
            currentStaff.weightCutBonus -
            (playerGym?.effectiveWeightCutBonus ?? 0.0))
        .clamp(0.25, 1.0);

    if (aggressionLevel == 0) {
      activePursePenalty = 0;
      if (rng.nextInt(100) > successChance + 30) {
        _aplicarModCorte('cardio', -(8 * weightCutMod).round());
        _aplicarModCorte('chin', -(5 * weightCutMod).round());
        return 'Corte de peso agónico. Has dado el peso, pero te has vaciado '
            'haciéndolo: llegas mermado a este combate.';
      }
      return '¡Corte de peso perfecto y profesional! Llegas en condiciones óptimas.';
    } else if (aggressionLevel == 1) {
      activePursePenalty = 0;

      // El premio, ahora de verdad: subes a la jaula siendo el más grande.
      _aplicarModCorte('power', 6);
      _aplicarModCorte('striking', 5);

      // El precio, ahora solo por hoy.
      final int cardioDrain = ((18 + agePenalty) * weightCutMod).round();
      final int chinDrain = ((10 + (agePenalty ~/ 2)) * weightCutMod).round();
      _aplicarModCorte('cardio', -cardioDrain);
      _aplicarModCorte('chin', -chinDrain);

      if (rng.nextInt(100) > successChance) {
        activePursePenalty = 20;
        currentFighter.morale = (currentFighter.morale - 20).clamp(0, 100);
        return '¡DESASTRE! Corte extremo, te has vaciado igual y AÚN ASÍ has '
            'fallado el peso. Multa del 20% de la bolsa.';
      }
      return 'Corte extremo completado. Para este combate pegas más fuerte '
          '(+6 potencia, +5 golpeo), pero llegas con el depósito vacío '
          '(−$cardioDrain cardio, −$chinDrain barbilla).';
    } else {
      activePursePenalty = 30;
      // No cortar: eres el más grande de la jaula, y lo pagas en dinero.
      _aplicarModCorte('power', 8);
      _aplicarModCorte('striking', 6);
      currentFighter.morale = (currentFighter.morale - 15).clamp(0, 100);
      return 'No has cortado peso. Subes entero y siendo el más grande '
          '(+8 potencia, +6 golpeo), pero la liga está furiosa: te quitan el '
          '30% de la bolsa.';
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

  /// El nivel más alto en el que este peleador ya ha competido de verdad.
  ///
  /// Se saca del historial, no del contrato en vigor. El motivo es un fallo
  /// que dejaba carreras muertas: `_currentTier` valía 0 al ser agente libre,
  /// y como la UFA es tier 5 y el salto máximo entre ligas es de 4, **un
  /// agente libre no podía recibir jamás una oferta de la UFA**. Ni de debut
  /// —había que entrar sí o sí por la Contender Series— ni de vuelta después
  /// de que te cortaran: quedabas fuera para siempre por haber estado sin
  /// contrato en el momento del sorteo.
  ///
  /// Haber peleado en un sitio no se olvida. Si ya estuviste arriba, la puerta
  /// sigue existiendo; que te la abran o no lo deciden el récord y las stats,
  /// que es donde debe decidirse.
  int get _mejorTierCompetido {
    int mejor = 0;
    for (final rec in currentFighter.history) {
      final liga = availableLeagues.where((l) => l.name == rec.leagueName);
      if (liga.isEmpty) continue;
      final t = _leagueTier(liga.first);
      if (t > mejor) mejor = t;
    }
    return mejor;
  }

  int get _currentTier {
    final int actual = currentLeague != null ? _leagueTier(currentLeague!) : 0;
    final int historico = _mejorTierCompetido;
    return actual > historico ? actual : historico;
  }

  /// Nivel de stats del peleador (media de los 6 atributos principales)
  int get _playerStatAvg =>
      ((currentFighter.striking + currentFighter.grappling + currentFighter.cardio +
        currentFighter.chin + currentFighter.power + currentFighter.fightIq) / 6)
          .round();

  /// ¿El jugador cumple los requisitos mínimos de stats y récord para esta liga?
  /// Requisitos REDUCIDOS para ligas de tier medio (WOW, Shooto, CW...) para
  /// facilitar la progresión natural de carrera.
  bool _playerFitsLeague(League league) {
    final int avg  = _playerStatAvg;
    final int netWins = currentFighter.wins - currentFighter.losses;
    
    // --- FACTOR HYPE TRAIN ---
    int finishes = currentFighter.history.where((r) => isFinishMethod(r.method)).length;
    double finishRate = currentFighter.wins > 0 ? (finishes / currentFighter.wins) : 0.0;
    // HypeTrain: invicto o casi con alto % finalizaciones → ligas grandes te llaman antes
    // Hype train: racha de finalizaciones espectacular (más exigente que antes)
    bool isHypeTrain = (netWins >= 5 && finishRate >= 0.70);

    int minStat, minWins;
    // Umbrales calibrados contra el NIVEL REAL de cada liga.
    //
    // Antes estaban muy por debajo: medido, un jugador que cumplía justo el
    // requisito se encontraba rivales 8-19 puntos por encima y ganaba entre el
    // 1% y el 20% de las peleas. La UFA exigía 73 y te ponía delante a alguien
    // de 85. Por eso se perdía casi siempre: no era el motor, era que las ligas
    // te fichaban muchísimo antes de que estuvieras listo.
    //
    // Ahora cada umbral queda ~5 puntos por debajo del rival que esa liga
    // asigna a un recién llegado: entras como claro aspirante, no como víctima,
    // y la distancia se cierra entrenando.
    if (league.prestige >= 95)     { minStat = 80; minWins = isHypeTrain ? 5  : 8;  } // UFA
    else if (league.prestige >= 80){ minStat = 76; minWins = isHypeTrain ? 3  : 6;  } // DWCS/PFL/ONE/RISING
    else if (league.prestige >= 72){ minStat = 75; minWins = isHypeTrain ? 3  : 5;  } // ACA (roster muy denso)
    else if (league.prestige >= 65){ minStat = 71; minWins = isHypeTrain ? 2  : 5;  } // KSW
    else if (league.prestige >= 48){ minStat = 63; minWins = isHypeTrain ? 2  : 3;  } // HEX/CW/M-1
    else if (league.prestige >= 25){ minStat = 58; minWins = 1;  }                    // Shooto/DEEP/Road FC
    else if (league.prestige >= 10){ minStat = 56; minWins = 0;  }                    // WOW/AKO/GC
    else                           { minStat = 40; minWins = 0;  }                    // AFL: liga de entrada

    // Con más derrotas que victorias no SUBES de categoría.
    //
    // BUG CORREGIDO: si eres agente libre, `currentLeague` es null y antes se
    // usaba prestigio 0 como referencia. Como TODA liga tiene prestigio > 0,
    // cualquiera contaba como "subir" y un peleador con récord negativo se
    // quedaba sin una sola oferta PARA SIEMPRE. Bastaba perder el debut en la
    // AFL (0-1) para que la carrera quedara muerta sin aviso.
    //
    // Ahora las ligas de entrada (prestigio < 20: AFL, HDH, WOW, AKO) nunca se
    // bloquean por récord: siempre hay una puerta para volver a empezar.
    const int kPrestigioLigaDeEntrada = 20;
    if (currentFighter.losses > currentFighter.wins
        && league.prestige >= kPrestigioLigaDeEntrada
        && league.prestige > (currentLeague?.prestige ?? 0)) {
      return false;
    }

    // Tolerancia: récord fuerte compensa algo la falta de stats, pero no todo
    int statTolerance = (netWins >= 12) ? 4 : (netWins >= 7 ? 2 : (netWins >= 3 ? 1 : 0));
    if (isHypeTrain) statTolerance += 2;

    return avg >= (minStat - statTolerance) && currentFighter.wins >= minWins;
  }

  void _generateLeagueOffer() {
    final rng = Random();
    final int netWins = currentFighter.wins - currentFighter.losses;
    
    int recordBonus = 0;
    if (netWins >= 14)     recordBonus = 100;
    else if (netWins >= 9) recordBonus = 65;
    else if (netWins >= 5) recordBonus = 30;
    else if (netWins >= 2) recordBonus = 10;

    final int myRep = currentFighter.reputation + currentAgent.reputationBonus + (currentFighter.winStreak * 4) + recordBonus;
    final int myTier = _currentTier;
    final int avgStats = _playerStatAvg;

    final candidates = availableLeagues.where((l) {
      // DWCS: solo si no se ha hecho antes
      if (l.acronym == 'DWC' && _dwcsCompleted) return false;

      // 1. REVISAR COOLDOWN: Si los rechazaste hace poco, no te llamarán
      if (_leagueCooldowns.containsKey(l.acronym) && currentAbsWeek < _leagueCooldowns[l.acronym]!) return false;

      // Las vías alternativas topaban todas en prestigio 95 y la UFA tiene
      // 100, así que la única puerta a la UFA era reputación 120: en la
      // práctica, o entrabas por la Contender Series o no entrabas. Ahora un
      // peleador que arrasa en el circuito —récord contundente y stats de
      // verdad— puede recibir la llamada directa, que es lo que pasa en el
      // deporte real con los invictos regionales.
      bool meetsRep = myRep >= l.minReputation
          || (netWins >= 14 && avgStats >= 78)    // arrasando: llaman de donde sea
          || (netWins >= 12 && l.prestige <= 95)
          || (netWins >= 8  && l.prestige <= 82)  // ya no incluye DWCS (85) ni PFL (88)
          || (netWins >= 5  && avgStats >= 60 && l.prestige <= 75);
      if (!meetsRep) return false;

      // DWCS/PFL/RISING: incluso con bypass, se exige un mínimo de stats reales
      if (l.prestige >= 82 && l.prestige < 95 && avgStats < 62) return false;
      
      if (!_playerFitsLeague(l)) return false;

      final int lt = _leagueTier(l);
      
      // No retroceder de liga si tenemos récord positivo
      if (lt < myTier && netWins > 0) return false;

      // Obligar a subir: con 9+ victorias netas ya no interesan ligas del
      // mismo nivel... salvo que ya estés en lo más alto, donde no hay nada
      // por encima a lo que subir.
      //
      // Sin esa excepción, la regla dejaba fuera a la UFA de forma PERMANENTE
      // para cualquier peleador al que le fuera bien: si te cortaban y te
      // reconstruías, tu mejor tier seguía siendo el 5, la UFA también es
      // tier 5, y con récord positivo la comparación te excluía siempre.
      // Medido: 0 de 25 carreras recibían la llamada de vuelta.
      const int kTierMasAlto = 5;
      if (lt == myTier && netWins >= 9 && lt < kTierMasAlto) return false;

      // SALTO DE TIERS: más conservador
      int maxJump = 1;
      if (netWins >= 12)     maxJump = 4;
      else if (netWins >= 7) maxJump = 3;
      else if (netWins >= 4) maxJump = 2;
      // Un invicto del circuito regional con stats de élite puede saltárselo
      // todo. Es raro, pero pasa: hay quien llega a lo más alto sin haber
      // pisado una liga intermedia.
      if (netWins >= 14 && avgStats >= 78) maxJump = 5;

      if (lt > myTier + maxJump) return false;

      return true;
    }).toList();

    if (candidates.isEmpty) return;

    candidates.sort((a, b) => b.prestige.compareTo(a.prestige));
    final League chosen;
    if (candidates.length == 1 || rng.nextInt(100) < 70) {
      chosen = candidates.first;
    } else {
      final pool = candidates.take(3).toList();
      pool.shuffle(rng);
      chosen = pool.first;
    }

    int fights;
    if (chosen.acronym == 'DWC') {
      // DWCS: solo disponible una vez; si ya se hizo no aparece en candidatos
      if (_dwcsCompleted) return;
      fights = 1;
    } else if (chosen.acronym == 'UFA') {
      fights = rng.nextInt(5) + 1;
    } else {
      fights = rng.nextInt(3) + 1;
    }

    // Bolsa con pequeña variación realista (±10 %)
    final int purse = (chosen.basePurse * (0.92 + rng.nextDouble() * 0.16)).toInt();

    currentLeagueOffer = LeagueOffer(chosen, fights, purse);
    _addSocialNews("${chosen.name} envía una oferta formal a ${currentFighter.name}: $fights pelea(s) a \$$purse por combate.");
  }

  void _generateFightOffer() {
    if (currentLeague == null) return;
    
    // REVISAR COOLDOWN: Si rechazaste la última pelea, estás en la nevera
    if (currentAbsWeek < _fightOfferCooldown) return;

    Fighter player = currentFighter;
    Random rng = Random();

    List<Fighter> leagueRoster = _getFightersForLeague(currentLeague!);
    Fighter opponent;

    if (leagueRoster.isEmpty) {
      opponent = _generateLeagueLevelFighter(player, currentLeague!, rng);
    } else {
      opponent = _selectContextualOpponent(player, leagueRoster, rng);
    }

    int weeksAhead = _calculateCampWeeks(player, rng);
    int tWeek = week; int tMonth = month; int tYear = year;
    for (int i = 0; i < weeksAhead; i++) {
      tWeek++;
      if (tWeek > 15) { tWeek = 1; tMonth++; if (tMonth > 12) { tMonth = 1; tYear++; } }
    }
    
    int finalPurse = currentContractPurse;
    if (player.rank == 0) finalPurse = (finalPurse * 2.5).toInt();

    // `rivalMatchPurseBonus` existía y no lo llamaba NADIE: el rematch contra
    // un rival debía pagar un +15% y la trilogía un +25%, y no pagaban nada.
    // Una revancha se vende sola, y la promotora lo sabe.
    final int bonusRival = rivalMatchPurseBonus(opponent);
    if (bonusRival > 0) {
      finalPurse = (finalPurse * (100 + bonusRival) / 100).round();
      _addSocialNews('La promotora sube la bolsa de ${currentFighter.name} un '
          '$bonusRival% : la revancha contra ${opponent.name} vende sola.');
    }

    currentOffer = FightOffer(opponent, tWeek, tMonth, tYear, finalPurse);
    // Home fight detection
    isNextFightHome = currentLeague?.region == 'España' || currentLeague?.region == 'Latam/EE.UU.';
    if (isNextFightHome) {
      _addSocialNews('¡Pelea en CASA para ${currentFighter.name}! El público local estará de su lado.');
    } else {
      _addSocialNews('Pelea FUERA. Tendrás que ganar en territorio rival.');
    }
    _addSocialNews("${currentLeague!.name} propone a ${currentFighter.name} un combate contra ${opponent.name} (${opponent.recordString}). La respuesta se espera en días.");
  }

  Fighter _selectContextualOpponent(
      Fighter player, List<Fighter> roster, Random rng) {
    // Nunca repetir: ni el propio jugador, ni rivales ya peleados (pro ni amateur)
    final foughtNames = {
      player.name,
      ...player.history.map((r) => r.opponentName),
      ...amateurHistory.map((r) => r.opponentName),
    };
    roster.removeWhere((f) => foughtNames.contains(f.name));
    if (roster.isEmpty) {
      return _generateLeagueLevelFighter(player, currentLeague!, rng);
    }

    final bool isUFA     = currentLeague?.acronym == 'UFA';
    final bool isDWCS    = currentLeague?.acronym == 'DWC';

    // AFL y HDH no reparten título ni tienen ranking oficial: su numeración
    // existe solo para mostrarlas ordenadas en la pestaña de Ranking.
    //
    // REGRESIÓN CORREGIDA: al numerarlas para quitar los duplicados, sus
    // peleadores dejaron de tener rank=99 y `allUnrank` pasó a ser false. Eso
    // mandaba la AFL a la rama de "liga con ranking real", que empareja por
    // puesto, y el debutante se encontraba de golpe con rivales del top de la
    // liga en su primera pelea. De ahí que se perdiera casi siempre al empezar.
    final bool isEntryLeague =
        currentLeague?.acronym == 'AFL' || currentLeague?.acronym == 'HDH';
    final bool allUnrank = isEntryLeague || roster.every((f) => f.rank == 99);

    // ── DWCS ─────────────────────────────────────────────────────────────────
    if (isDWCS) {
      final pool = roster.where((f) => f.rank > 0).toList();
      if (pool.isNotEmpty) return pool[rng.nextInt(pool.length)];
      return roster[rng.nextInt(roster.length)];
    }

    // ── LIGA SIN RANKS (AFL/HDH/sin datos) ───────────────────────────────────
    if (allUnrank) {
      roster.sort((a, b) {
        final sA = a.striking + a.grappling + a.cardio + a.power + a.chin;
        final sB = b.striking + b.grappling + b.cardio + b.power + b.chin;
        return sA.compareTo(sB);
      });
      final wins = _leagueWins();
      List<Fighter> pool;
      if (wins == 0) {
        pool = roster.take(3).toList();
      } else if (wins == 1) {
        final mid = (roster.length * 0.3).floor();
        pool = roster.skip(mid).take(4).toList();
      } else {
        final mid = (roster.length * 0.5).floor();
        pool = roster.skip(mid).toList();
      }
      if (pool.isEmpty) pool = roster;
      return pool[rng.nextInt(pool.length)];
    }

    // ── LIGA CON RANKS REALES ─────────────────────────────────────────────────
    roster.sort((a, b) => a.rank.compareTo(b.rank));

    final wins      = _leagueWins();
    final losses    = _leagueLosses();
    final lastRes   = player.history.isNotEmpty ? player.history.first.result : '';
    final lastOpRnk = _lastOpponentRank(roster, player);

    // Fighters sin campeón para oponentes no rankeados
    final nonChamp = roster.where((f) => f.rank != 0).toList();

    List<Fighter> pool = [];

    // ── Jugador es CAMPEÓN ────────────────────────────────────────────────────
    if (player.rank == 0) {
      pool = roster.where((f) => f.rank >= 1 && f.rank <= 5).toList();
      if (pool.isEmpty) pool = roster.where((f) => f.rank > 0).take(5).toList();
      if (pool.isEmpty) pool = roster;
      return pool[rng.nextInt(pool.length)];
    }

    // ── Jugador RANKEADO (1-15) ───────────────────────────────────────────────
    if (player.rank >= 1 && player.rank <= 15) {
      if (lastRes == 'L' && lastOpRnk <= 8) {
        // Perdiste contra top 8 → siguiente rival al menos top 12, no unranked
        pool = nonChamp.where((f) => f.rank >= (player.rank - 2).clamp(1, 15) && f.rank <= 15).toList();
        if (pool.isEmpty) pool = nonChamp.where((f) => f.rank <= 15 && f.rank > 0).toList();
      } else if (lastRes == 'L' && lastOpRnk <= 15) {
        // Perdiste contra top 9-15 → rival de rango similar o peor, puede ser NR
        pool = nonChamp.where((f) => f.rank >= player.rank || f.rank == 99).toList();
        if (pool.isEmpty) pool = nonChamp.where((f) => f.rank >= 10).toList();
      } else if (lastRes == 'L') {
        pool = nonChamp
            .where((f) => f.rank >= player.rank && f.rank <= 15)
            .toList();
      } else if (lastRes == 'W') {
        // Tras ganar: rival de 4-5 puestos por encima (ascenso rápido pero realista)
        // No puede llegar al campeón hasta estar en top 3
        final int jump = player.rank > 5 ? 5 : 3;
        final minT = (player.rank - jump).clamp(1, 15);
        final maxT = (player.rank - 1).clamp(1, 15);
        pool = roster.where((f) => f.rank >= minT && f.rank <= maxT).toList();
        // Si ya está en top 3, puede enfrentarse al campeón
        if (player.rank <= 3) {
          pool = roster.where((f) => f.rank >= 0 && f.rank < player.rank).toList();
          if (pool.isEmpty) pool = roster.where((f) => f.rank >= 1 && f.rank <= 3).toList();
        }
        if (pool.isEmpty) {
          pool = roster.where((f) => f.rank >= 1 && f.rank <= player.rank).toList();
        }
      } else {
        // Sin historial en esta liga: rival del mismo rango ±3
        final minT = (player.rank - 2).clamp(1, 15);
        final maxT = (player.rank + 2).clamp(1, 15);
        pool = roster.where((f) => f.rank >= minT && f.rank <= maxT).toList();
      }
    }

    // ── Jugador SIN RANKING (rank=99) — NUNCA contra campeón ─────────────────
    if (pool.isEmpty || player.rank == 99) {
      if (isUFA) {
        if (losses > wins && wins > 0) {
          pool = nonChamp.where((f) => f.rank == 99).toList();
        } else if (wins == 0) {
          pool = nonChamp.where((f) => f.rank == 99).toList();
          if (pool.isEmpty) {
            final sorted = List<Fighter>.from(nonChamp)
              ..sort((a, b) {
                final sA = a.striking + a.grappling + a.cardio + a.power;
                final sB = b.striking + b.grappling + b.cardio + b.power;
                return sA.compareTo(sB);
              });
            pool = sorted.take(4).toList();
          }
        } else if (wins == 1) {
          // Debut 2ª pelea en UFA: todavía vs unrankeds
          pool = nonChamp.where((f) => f.rank == 99).toList();
          if (pool.isEmpty) pool = nonChamp.where((f) => f.rank > 13).toList();
        } else if (wins == 2) {
          // 3ª pelea: unrankeds más duros
          pool = nonChamp.where((f) => f.rank == 99).toList();
          if (pool.isEmpty) pool = nonChamp.where((f) => f.rank > 12).toList();
        } else if (wins == 3) {
          // 4ª pelea: unranked o el #15 (fin del debut phase)
          pool = nonChamp.where((f) => f.rank == 99 || f.rank == 15).toList();
          if (pool.isEmpty) pool = nonChamp.where((f) => f.rank >= 13).toList();
        } else if (wins == 4) {
          // 5ª pelea: ya puede enfrentarse a rankeados bajos
          pool = nonChamp.where((f) => f.rank >= 13 && f.rank <= 15).toList();
          if (pool.isEmpty) pool = nonChamp.where((f) => f.rank >= 10).toList();
        } else if (wins == 5) {
          pool = nonChamp.where((f) => f.rank >= 10 && f.rank <= 15).toList();
          if (pool.isEmpty) pool = nonChamp.where((f) => f.rank >= 8).toList();
        } else {
          pool = nonChamp.where((f) => f.rank >= 7 && f.rank <= 15).toList();
        }
      } else {
        // Otras ligas (no UFA): progresión clara y rápida desde unranked
        // wins=0 → vs NR (debut), wins=1 → vs bottom top15 (12-15),
        // wins=2 → vs mid top15 (7-12), wins=3+ → vs top (3-8)
        // NUNCA contra el campeón hasta estar en top 3
        if (wins == 0) {
          pool = nonChamp.where((f) => f.rank == 99).toList();
          if (pool.isEmpty) {
            final sorted = List<Fighter>.from(nonChamp)
              ..sort((a, b) {
                final sA = a.striking + a.grappling + a.cardio + a.power + a.chin;
                final sB = b.striking + b.grappling + b.cardio + b.power + b.chin;
                return sA.compareTo(sB);
              });
            pool = sorted.take(4).toList();
          }
        } else if (wins == 1) {
          // 1ª victoria → ya puede tocar a alguien del bajo ranking
          pool = nonChamp.where((f) => f.rank >= 11 && f.rank <= 15).toList();
          if (pool.isEmpty) pool = nonChamp.where((f) => f.rank == 99 || f.rank >= 11).toList();
        } else if (wins == 2) {
          pool = nonChamp.where((f) => f.rank >= 7 && f.rank <= 12).toList();
          if (pool.isEmpty) pool = nonChamp.where((f) => f.rank >= 7).toList();
        } else if (wins == 3) {
          pool = nonChamp.where((f) => f.rank >= 4 && f.rank <= 9).toList();
          if (pool.isEmpty) pool = nonChamp.where((f) => f.rank >= 4).toList();
        } else {
          // 4+ victorias → ya puede aspirar al top 3, pero nunca al campeón si no está en top 3
          final minRank = player.rank <= 5 ? 1 : 3;
          pool = roster.where((f) => f.rank >= minRank && f.rank <= 6).toList();
          if (pool.isEmpty) pool = nonChamp.where((f) => f.rank <= 8).toList();
        }
      }
    }

    // ── Fallback final ────────────────────────────────────────────────────────
    if (pool.isEmpty) {
      pool = player.rank == 99
          ? nonChamp
          : roster.where((f) => f.name != player.name).toList();
    }
    if (pool.isEmpty) pool = roster;

    // Evitar repetir rivales ya peleados en esta liga
    final alreadyFought = {
      ...currentFighter.history
          .where((r) => currentLeague != null && r.leagueName == currentLeague!.name)
          .map((r) => r.opponentName),
      ..._recentlyDeclinedOpponents,
    };
    final filtered = pool.where((f) => !alreadyFought.contains(f.name)).toList();
    // Fallback si todos los disponibles en la liga ya fueron peleados
    final _fallback2 = pool.where((f) => !player.history.take(2).map((r) => r.opponentName).toSet().contains(f.name)).toList();
    final finalPool = filtered.isNotEmpty ? filtered : (_fallback2.isNotEmpty ? _fallback2 : pool);

    return finalPool[rng.nextInt(finalPool.length)];
  }

  /// Elimina duplicados de ranking en el roster: garantiza un fighter por puesto.
  void _compactRoster(List<Fighter> roster, Fighter player) {
    // rank=0: solo uno puede ser campeón
    final champs = roster.where((f) => f.rank == 0).toList();
    if (champs.length > 1) {
      final keep = champs.contains(player) ? player : champs.first;
      for (var c in champs) { if (c != keep) c.rank = 1; }
    }
    // ranks 1-15: eliminar duplicados empujando hacia abajo
    for (int r = 1; r <= 15; r++) {
      final dups = roster.where((f) => f.rank == r).toList();
      if (dups.length > 1) {
        final keep = dups.contains(player) ? player : dups.first;
        for (var d in dups) {
          if (d != keep) {
            d.rank = (d.rank + 1);
            if (d.rank > 15) d.rank = 99;
          }
        }
      }
    }
  }

  // ══════════════════════════════════════════════════════════════════════
  // FIN DE CARRERA: RETIRADA Y LEGADO
  // ══════════════════════════════════════════════════════════════════════

  /// Derrotas seguidas contando desde la última pelea hacia atrás.
  int get currentLoseStreak {
    int n = 0;
    for (final r in currentFighter.history.reversed) {
      if (r.result == 'L') {
        n++;
      } else if (r.result == 'W') {
        break;
      }
    }
    return n;
  }

  /// Cuánto ha erosionado la edad y el daño acumulado al peleador. Los techos
  /// (`maxChin`, `maxCardio`, `maxPower`) empiezan en 100 y solo bajan: con
  /// `applyAgeDecline` a partir de los 35 y con `takePermanentDamage` tras un
  /// KO brutal. Sirven de medida objetiva del desgaste.
  int get bodyWear =>
      300 -
      (currentFighter.maxChin +
          currentFighter.maxCardio +
          currentFighter.maxPower);

  /// Motivo por el que el juego forzaría la retirada, o null si puede seguir.
  ///
  /// No es un corte por edad a secas: un peleador sano de 40 sigue compitiendo
  /// (Glover Teixeira fue campeón a los 42), pero uno con la barbilla rota o
  /// encadenando derrotas se queda sin licencia y sin promotoras.
  String? get forcedRetirementReason {
    if (!isProfessional || isRetired) return null;
    final f = currentFighter;
    if (f.age >= 41) {
      return 'La comisión atlética no te renueva la licencia. A los ${f.age} '
          'años, los reconocimientos médicos ya no salen limpios.';
    }
    if (f.age >= 34 && f.maxChin <= 72) {
      return 'Los médicos ven demasiado daño acumulado: tu resistencia al '
          'castigo ha caído a ${f.maxChin}. Te retiran la licencia por tu '
          'propia seguridad.';
    }
    if (f.age >= 33 && currentLoseStreak >= 3) {
      return 'Cuatro derrotas seguidas a los ${f.age} años. Ninguna promotora '
          'quiere firmarte: el teléfono ha dejado de sonar.';
    }
    if (f.age >= 35 && bodyWear >= 22) {
      return 'El cuerpo ya no responde. A los ${f.age} años y con este '
          'desgaste, seguir peleando sería competir contra ti mismo.';
    }
    return null;
  }

  /// Aviso de que se acerca el final, para que el jugador decida él. Null si
  /// aún no hay motivo para plantearse nada.
  String? get retirementWarning {
    if (!isProfessional || isRetired) return null;
    final f = currentFighter;
    if (f.age >= 41) {
      return 'A los ${f.age} años cada reconocimiento médico es una lotería. '
          'Queda poco.';
    }
    if (f.age >= 37 && f.maxChin <= 70) {
      return 'Tu barbilla ya no aguanta lo que aguantaba (${f.maxChin}). Los '
          'médicos empiezan a mirarte raro.';
    }
    if (f.age >= 35 && currentLoseStreak >= 3) {
      return 'Tres derrotas seguidas pasados los 35. La prensa ya pregunta si '
          'te queda algo.';
    }
    if (f.age >= 36) {
      return 'Pasas de los 36. Cada camp cuesta más que el anterior.';
    }
    return null;
  }

  /// Cierra la carrera. `voluntaria` distingue colgar los guantes por decisión
  /// propia de que te obliguen: cambia el texto del resumen, no los números.
  void retire(String reason, {bool voluntaria = false}) {
    if (isRetired) return;
    isRetired = true;
    retirementReason = reason;
    retirementAge = currentFighter.age;
    retirementYear = year;
    scheduledFight = null;
    currentOffer = null;
    currentLeagueOffer = null;
    pendingEvent = null;
    _addSocialNews(voluntaria
        ? '🥊 ${currentFighter.name} anuncia su retirada a los $retirementAge '
            'años. Cuelga los guantes con ${currentFighter.wins}-'
            '${currentFighter.losses}.'
        : '📰 Se acaba la carrera de ${currentFighter.name} a los '
            '$retirementAge años. $reason');
  }

  /// Resumen de carrera para la pantalla de retirada.
  CareerSummary buildCareerSummary() {
    final f = currentFighter;
    final ligas = <String>{};
    FightRecord? mejorVictoria;
    for (final r in f.history) {
      if (r.leagueName.isNotEmpty) ligas.add(r.leagueName);
      if (r.result == 'W' && isFinishMethod(r.method)) {
        mejorVictoria ??= r;
      }
    }
    final int finishes = f.kos + f.subs;
    final int totales = f.wins + f.losses + f.draws;
    return CareerSummary(
      nombre: f.name,
      apodo: f.nickname,
      edadRetiro: retirementAge == 0 ? f.age : retirementAge,
      // Años transcurridos desde el inicio de la partida (2026), no el año
      // menos uno: la pantalla de legado llegó a mostrar "2026 años de
      // carrera" en un peleador de 24.
      anosCarrera:
          ((retirementYear == 0 ? year : retirementYear) - kAnoInicial)
              .clamp(0, 60),
      wins: f.wins,
      losses: f.losses,
      draws: f.draws,
      kos: f.kos,
      subs: f.subs,
      amateur: _getAmateurRecord(),
      titulos: f.titleWins,
      defensas: f.titleDefenses,
      ligas: ligas.toList(),
      ligaFinal: currentLeague?.name ?? '—',
      legacyScore: f.legacyScore,
      legacyRank: f.legacyRank,
      tasaFinalizacion: f.wins == 0 ? 0 : (finishes * 100 / f.wins).round(),
      peleasTotales: totales,
      mejorVictoria: mejorVictoria,
      logros: unlockedAchievements.length,
      motivo: retirementReason,
      dineroFinal: money,
    );
  }

  // ── Helpers privados de matchmaking ─────────────────────────────────────
  int _leagueWins() => currentFighter.history
      .where((r) =>
          currentLeague != null &&
          r.leagueName == currentLeague!.name &&
          r.result == 'W')
      .length;

  int _leagueLosses() => currentFighter.history
      .where((r) =>
          currentLeague != null &&
          r.leagueName == currentLeague!.name &&
          r.result == 'L')
      .length;

  int _lastOpponentRank(List<Fighter> roster, Fighter player) {
    if (player.history.isEmpty) return 99;
    final oppName = player.history.first.opponentName;
    try {
      return roster.firstWhere((f) => f.name == oppName).rank;
    } catch (_) {
      return 99;
    }
  }

    /// Genera un rival genérico del nivel apropiado a la liga (fallback)
  Fighter _generateLeagueLevelFighter(Fighter player, League league, Random rng) {
    // Calibrado: prestige 8→42, prestige 100→85 (reducido de 90 → peleas duras pero ganables)
    int base = 38 + (league.prestige * 0.47).toInt();
    base = base.clamp(42, 85);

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
    int base = 22 + rng.nextInt(14); // 22-35 avances ≈ 6-10 semanas reales (1.5-2.5 meses)

    // Si viene de lesión reciente, dan más tiempo
    if (injuredWeeks > 0) base += 10;

    // Si viene de KO, dan más tiempo para recuperarse
    if (player.history.isNotEmpty && isKoMethod(player.history.first.method)) base += 7;

    // Si estás en racha, los eventos son más inminentes (pero nunca menos de 6 semanas)
    if (player.winStreak >= 2) base = (base - 4).clamp(22, 42);

    return base;
  }

  // ========================================================================
  // --- GESTIÓN DE CONTRATOS ---
  // ========================================================================
  void acceptLeagueOffer() {
    if (currentLeagueOffer != null) {
      final bool isRenewal = currentLeagueOffer!.isRenewal;

      currentLeague = currentLeagueOffer!.league;
      if (currentLeague!.acronym == 'DWC') _dwcsCompleted = true;
      fightsLeftOnContract = currentLeagueOffer!.fights;
      contractSize = currentLeagueOffer!.fights;
      currentContractPurse = currentLeagueOffer!.purse;
      rejectedFights = 0;

      if (currentContractPurse == 0 && !isProfessional) {
        // Inscripción en el torneo IMMAF
        isProfessional = false;
        _addSocialNews("🏟️ INSCRIPCIÓN CONFIRMADA: ${currentFighter.name} representará a su país en el IMAF World Amateur Championship. Ronda 1 → Semifinal → Gran Final. ¡Sin segunda oportunidad!");
      } else {
        isProfessional = true;
        if (isRenewal) {
          // Renovación: conservas ranking y satisfacción sube
          promoterSatisfaction = (promoterSatisfaction + 10).clamp(0, 100);
          _addSocialNews("¡Renovación con ${currentLeague!.name}! Continúas en el puesto #${currentFighter.rank == 99 ? 'NR' : currentFighter.rank}.");
        } else {
          // Contrato NUEVO (aunque sea la misma liga): siempre empiezas sin ranking.
          // Si saliste sin renovar, perdiste tu posición para siempre.
          currentFighter.rank = 99;
          promoterSatisfaction = 50;
          _addSocialNews("¡CONTRATO PROFESIONAL firmado con ${currentLeague!.name}! Empiezas sin ranking. Gana peleas para subirte al top.");
        }
      }

      currentLeagueOffer = null;
    }
  }

  void declineLeagueOffer() { 
    if (currentLeagueOffer != null) {
      // Castigo: La promotora no te volverá a hacer ofertas en 12 semanas (3 meses)
      _leagueCooldowns[currentLeagueOffer!.league.acronym] = currentAbsWeek + 42;
      _addSocialNews("${currentFighter.name} rechaza a ${currentLeagueOffer!.league.name}. La promotora retira la oferta y no volverá a llamar en una buena temporada.");
      currentLeagueOffer = null; 
    }
  }

  void acceptOffer() {
    if (currentOffer != null) {
      scheduledFight = ScheduledFight(
        currentOffer!.opponent, currentOffer!.targetWeek,
        currentOffer!.targetMonth, currentOffer!.targetYear, currentOffer!.purse
      );
      currentOffer = null;
      assignedReferee = availableReferees[Random().nextInt(availableReferees.length)];
      _addSocialNews("¡${currentFighter.name} firma pelea contra ${scheduledFight!.opponent.name} en ${currentLeague?.name ?? 'Hombres de Honor'}!");
    }
  }

  // Oponentes rechazados recientemente (no se les vuelve a ofrecer en mucho tiempo)
  final Set<String> _recentlyDeclinedOpponents = {};

  void declineOffer() {
    if (currentOffer != null) {
      if (rejectedFights < 3) rejectedFights++;
      // Guardar oponente rechazado para no repetirlo
      _recentlyDeclinedOpponents.add(currentOffer!.opponent.name);
      // Nevera: 6 semanas sin ofertas
      _fightOfferCooldown = currentAbsWeek + 21;
      _addSocialNews('${currentFighter.name} rechaza pelear contra ${currentOffer!.opponent.name}. La promotora lo manda a la nevera unos días.');
      currentOffer = null;
    }
  }

  // ========================================================================
  // --- SISTEMA DE REDES SOCIALES Y TRASH TALK ---
  // ========================================================================

  void addSocialNews(String news) => _addSocialNews(news);
  void _addSocialNews(String news) {
    socialNewsFeed.insert(0, news);
    if (socialNewsFeed.length > 20) socialNewsFeed.removeLast();
    // También publicar en el feed social como post de sistema para que el jugador lo vea
    _addPost(author: 'MMA Update', handle: '@mmamgr', content: news);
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
      createdAtAdvance: currentAbsWeek,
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

  /// Nota de calidad para desempatar posiciones iguales. Determinista: nunca
  /// usa azar, para que normalizar dos veces dé exactamente lo mismo.
  double _rankQuality(Fighter f) =>
      f.wins * 3.0 -
      f.losses * 2.0 +
      (f.striking + f.grappling + f.cardio + f.fightIq) / 4.0;

  /// Deja un roster con jerarquía legible: como mucho UN campeón, del #1 al #15
  /// sin huecos ni repetidos, y el resto sin ranking (99).
  ///
  /// Antes no existía nada así y cada liga arrastraba lo que viniera de la base
  /// de datos y de las peleas simuladas de fondo. Medido en una partida nueva:
  /// la AFL tenía el #11 CINCO veces, el #12 y el #13 cuatro veces cada uno,
  /// ningún campeón y ningún #1. Además, el viejo "arreglo" de campeones
  /// duplicados les asignaba #1 y #2 encima de los que ya ocupaban esos
  /// puestos, con lo que creaba más duplicados de los que quitaba, y cualquier
  /// peleador con rango 16-98 desaparecía de la lista sin más.
  ///
  /// Es estable: si el roster ya está bien, volver a llamarla no mueve a nadie.
  void _normalizeRoster(List<Fighter> roster, {required bool hasTitle}) {
    if (roster.isEmpty) return;

    Fighter? champ;
    if (hasTitle) {
      final conCorona = roster.where((f) => f.rank == 0).toList();
      if (conCorona.length == 1) {
        champ = conCorona.first;
      } else if (conCorona.length > 1) {
        // Varios con corona: se queda el que la defendería mejor, el resto
        // baja al ranking por delante de todos.
        conCorona.sort((a, b) => _rankQuality(b).compareTo(_rankQuality(a)));
        champ = conCorona.first;
      }
    }

    final resto = roster.where((f) => !identical(f, champ)).toList();
    // Orden estable: se respeta la posición actual y solo se desempata por
    // calidad, así ganar una pelea te sube a ti sin reordenar la liga entera.
    int clave(Fighter f) => f.rank == 99 ? 999 : f.rank;
    resto.sort((a, b) {
      final ka = clave(a), kb = clave(b);
      if (ka != kb) return ka.compareTo(kb);
      return _rankQuality(b).compareTo(_rankQuality(a));
    });

    champ?.rank = 0;
    for (int i = 0; i < resto.length; i++) {
      resto[i].rank = i < 15 ? i + 1 : 99;
    }
  }

  List<Fighter> getLeagueRanking(League league) {
    if (league.acronym == 'DWC' || league.acronym == 'IMAF') return [];

    // AFL y HDH no reparten título: se ordenan por nivel, pero numeradas
    // igual. Antes esta rama devolvía los rangos crudos de la base de datos,
    // que es de donde salían los duplicados que se veían en pantalla.
    final bool sinTitulo = league.acronym == 'AFL' || league.acronym == 'HDH';

    final List<Fighter> roster = sinTitulo
        ? _globalFighters
            .where((f) =>
                f.weightClass == currentFighter.weightClass &&
                f.leagueTag == league.acronym)
            .toList()
        : _getFightersForLeague(league);

    roster.removeWhere((f) => f.name == currentFighter.name);
    if (currentLeague?.acronym == league.acronym) roster.add(currentFighter);
    if (roster.isEmpty) return [];

    if (sinTitulo) {
      // Sin corona: se ordena por nivel real y se numera de arriba abajo
      roster.sort((a, b) {
        final sA = a.wins * 10 + a.striking + a.grappling;
        final sB = b.wins * 10 + b.striking + b.grappling;
        return sB.compareTo(sA);
      });
      for (int i = 0; i < roster.length; i++) {
        roster[i].rank = i < 15 ? i + 1 : 99;
      }
      return roster;
    }

    _normalizeRoster(roster, hasTitle: true);

    final champs   = roster.where((f) => f.rank == 0).toList();
    final ranked   = roster.where((f) => f.rank >= 1 && f.rank <= 15).toList()
      ..sort((a, b) => a.rank.compareTo(b.rank));
    final unranked = roster.where((f) => f.rank == 99).toList();
    return [...champs, ...ranked, ...unranked];
  }

    /// Devuelve el campeón actual de una liga+clase de peso
  LeagueChampion? getChampion(String acronym, String weightClass) {
    if (acronym == 'DWC' ||
        acronym == 'AFL' ||
        acronym == 'HDH' ||
        acronym == 'IMAF') return null;

    final key = '${acronym}_$weightClass';
    if (!leagueChampions.containsKey(key)) {
      final league = availableLeagues.firstWhere(
        (l) => l.acronym == acronym,
        orElse: () => availableLeagues.first,
      );
      final roster = _getFightersForLeague(league);

      Fighter? champ;
      try {
        champ = roster.firstWhere((f) => f.rank == 0);
      } catch (_) {
        champ = null;
      }

      if (champ == null) return null;

      leagueChampions[key] = LeagueChampion(
        acronym, weightClass, champ.name,
        monthWon: month, yearWon: year,
      );
    }
    return leagueChampions[key];
  }

    /// Simula peleas de título NPC ~2 veces al año por liga
  void _simulateNpcTitleFights() {
    final rng = Random();
    for (final league in availableLeagues) {
      if (league.acronym == 'AFL' || league.acronym == 'HDH' || league.acronym == 'IMAF') continue;
      final key = '${league.acronym}_${currentFighter.weightClass}';
      final weeksSince = _weeksSinceLastTitleFight[key] ?? 999;
      // ~26 semanas = 2 veces al año, con algo de variación
      if (weeksSince < 70) {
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
      
      // Encontrar los objetos reales para cambiarles el rango
      Fighter? champObj;
      Fighter? challObj;
      try { champObj = roster.firstWhere((f) => f.name == champion.fighterName); } catch (e) {}
      try { challObj = roster.firstWhere((f) => f.name != champion.fighterName && f.rank > 0 && f.rank <= 5); } catch(e) {}
      challObj ??= roster.firstWhere((f) => f.name != champion.fighterName, orElse: () => roster.last);

      // Si el campeón es el jugador, no simulamos en background
      if (champObj?.name == currentFighter.name) continue;

      // Resultado aleatorio: 60% gana el campeón
      final bool champWins = rng.nextInt(100) < 60;
      if (champWins) {
        leagueChampions[key]!.defenses++;
        if (champObj != null) champObj.wins++;
        challObj.losses++;
        _addPost(
          author: '${league.name} Oficial',
          handle: '@${league.acronym.toLowerCase()}official',
          content: '[C] DEFENSA EXITOSA: ${champion.fighterName} retiene el título de ${league.name} venciendo a ${challObj.name}. ${leagueChampions[key]!.defenses}ª defensa.',
        );
      } else {
        // Intercambio de rangos y records
        if (champObj != null) champObj.losses++;
        challObj.wins++;
        if (champObj != null) {
          int oldRank = challObj.rank;
          challObj.rank = 0;
          champObj.rank = oldRank == 0 ? 1 : oldRank;
        }

        // Nuevo campeón
        leagueChampions[key] = LeagueChampion(
          league.acronym, currentFighter.weightClass, challObj.name,
          monthWon: month, yearWon: year,
        );
        _addPost(
          author: '${league.name} Oficial',
          handle: '@${league.acronym.toLowerCase()}official',
          content: '[C] ¡NUEVO CAMPEÓN! ${challObj.name} destrona a ${champion.fighterName} y se convierte en el nuevo campeón de ${league.name}. #NuevoRey',
        );
      }
    }
  }

  /// Actualiza el campeón si el jugador gana, defiende o pierde el título
/// Actualiza el campeón si el jugador gana, defiende o pierde el título
  void checkAndUpdateChampion(bool playerWon, Fighter opponent) {
    if (currentLeague == null) return;
    final String key = '${currentLeague!.acronym}_${currentFighter.weightClass}';
    
    // Obtenemos el roster completo de NPCs de esta liga
    List<Fighter> roster = _leagueRosters[key] ?? [];

    if (playerWon) {
      opponent.losses++; // Actualizar record real del rival
      // SI GANAS AL CAMPEÓN (Rank 0) Y TÚ AÚN NO ERES CAMPEÓN
      if (opponent.rank == 0 && currentFighter.rank != 0) {
        currentFighter.rank = 0;
        opponent.rank = 1; // El ex-campeón baja al #1
        
        // Empujamos a todos los demás hacia abajo
        for (var f in roster) {
          if (f.name != currentFighter.name && f.name != opponent.name) {
            if (f.rank >= 1 && f.rank < 15) {
              f.rank++;
            } else if (f.rank == 15) {
              f.rank = 99;
            }
          }
        }
        leagueChampions[key] = LeagueChampion(currentLeague!.acronym, currentFighter.weightClass, currentFighter.name, monthWon: month, yearWon: year);
        currentFighter.titleWins++;
        _addSocialNews(' ¡${currentFighter.name} es el NUEVO CAMPEÓN de ${currentLeague!.name}!');
      } 
      // SI GANAS A ALGUIEN MEJOR RANKEADO (Robo de puesto)
      else if (opponent.rank < currentFighter.rank && opponent.rank > 0) {
        int newRank = opponent.rank;
        int oldRank = currentFighter.rank;

        // Si la diferencia es grande (ganaste a alguien muy superior),
        // subir al puesto del rival. Si es pequeña, subir al puesto justo.
        currentFighter.rank = newRank;

        // Empujar a todos los que están entre el puesto nuevo y el viejo
        for (var f in roster) {
          if (f.name != currentFighter.name) {
            if (f.rank >= newRank && f.rank < oldRank) {
              f.rank++;
              if (f.rank > 15) {
                f.rank = 99;
              }
            }
          }
        }
        opponent.rank = (newRank + 1).clamp(1, 99);
        if (opponent.rank > 15) {
          opponent.rank = 99;
        }
        _addSocialNews("¡Increíble! Tras vencer a ${opponent.name}, ${currentFighter.name} sube al puesto #$newRank.");
      }
      // SI ERES UNRANKED (99) y ganas
      else if (currentFighter.rank == 99) {
        int winsInLeague = currentFighter.history
            .where((r) => r.leagueName == currentLeague!.name && r.result == 'W')
            .length;
        // Solo entrar en ranking si el rival ya está rankeado
        if (opponent.rank >= 1 && opponent.rank <= 15) {
          int entryRank = opponent.rank.clamp(10, 15);
          String news = "¡${currentFighter.name} vence a un rankeado y debuta en el top 15 (#$entryRank)!";
          if (winsInLeague >= 1) {
            // Empujar a los que ya tienen ese puesto para evitar duplicados
            for (var f in roster) {
              if (f.name != currentFighter.name && f.rank >= entryRank && f.rank <= 15) {
                f.rank++;
                if (f.rank > 15) {
                  f.rank = 99;
                }
              }
            }
            currentFighter.rank = entryRank;
            _addSocialNews(news);
          } else {
            _addSocialNews("${currentFighter.name} gana a un rankeado pero aún necesita más victorias para entrar al top.");
          }
        } else {
          _addSocialNews("${currentFighter.name} suma victoria en ${currentLeague!.name} pero el rival no está rankeado — sin movimiento en el ranking.");
        }
      }

      // ── DEFENSA DE TÍTULO ──
      if (currentFighter.rank == 0 && opponent.rank != 0) {
        currentFighter.titleDefenses++;
      }

      // ── ESPECIAL: DWCS — Si ganas en la Contender Series, UFC te llama ──
      if (currentLeague?.acronym == 'DWC' && currentLeagueOffer == null) {
        final ufa = availableLeagues.firstWhere(
            (l) => l.acronym == 'UFA', orElse: () => availableLeagues.last);
        final int fights = 1 + Random().nextInt(3); // 1-3 peleas iniciales en UFC
        final int purse = (ufa.basePurse * 0.6).toInt(); // Contrato de novato
        currentLeagueOffer = LeagueOffer(ufa, fights, purse);
        _addSocialNews('🏆 ¡CONTRATO CON LA UFA! El presidente de la promotora, en persona: "Quiero a ${currentFighter.name} en la UFA." '
            'Oferta: $fights pelea(s) en la UFA.');
        _addPost(
          author: 'Oficina de la UFA', handle: '@ufa_oficial',
          content: '${currentFighter.name} acaba de ganarse un contrato con la UFA. '
              'Eso es lo que hace la DWC. ¡Bienvenido! #DWC #UFA',
          isHighlight: true,
        );
      }
    } else {
      opponent.wins++; // Actualizar record real del rival
      // Lógica de derrota
      if (currentFighter.rank == 0) {
        // PIERDES EL TÍTULO si eres campeón
        // Empujar a todos los rankeados para hacer hueco al #1 sin duplicados
        for (var f in roster) {
          if (f.name != currentFighter.name && f.name != opponent.name) {
            if (f.rank >= 1 && f.rank < 15) f.rank++;
            else if (f.rank == 15) f.rank = 99;
          }
        }
        currentFighter.rank = 1;
        opponent.rank = 0; // El rival se convierte en campeón
        leagueChampions[key] = LeagueChampion(
          currentLeague!.acronym, currentFighter.weightClass, opponent.name,
          monthWon: month, yearWon: year,
        );
        _addSocialNews("¡${opponent.name} destrona a ${currentFighter.name}! Nuevo campeón de ${currentLeague!.name}.");
        _addSocialNews("Derrota para ${currentFighter.name}. Los fans esperan su reacción.");
      } else if (currentFighter.rank <= 15) {
        int dropTo = (currentFighter.rank + 2).clamp(1, 99);
        if (dropTo > 15) dropTo = 99;
        // Empujar a los que ocupan el puesto destino para evitar duplicados
        if (dropTo <= 15) {
          for (var f in roster) {
            if (f.name != currentFighter.name && f.rank >= dropTo && f.rank <= 15) {
              f.rank++;
              if (f.rank > 15) f.rank = 99;
            }
          }
        }
        currentFighter.rank = dropTo;
        _addSocialNews("Tras la derrota, ${currentFighter.name} cae al puesto #${currentFighter.rank == 99 ? 'NR' : currentFighter.rank}.");
      }
    }
    // Compactar: garantizar cero duplicados de puesto tras cualquier cambio
    _compactRoster(roster, currentFighter);
  }

  // ========================================================================
  // --- SISTEMA DE PATROCINIOS CON DURACIÓN ---
  // ========================================================================

  /// Acepta la oferta de patrocinio pendiente. Añade al pool de hasta 3 contratos.
  String acceptSponsorOffer() {
    if (pendingSponsorOffer == null) return 'No hay oferta de patrocinio pendiente.';
    if (activeSponsors.length >= maxSponsorSlots) {
      return 'Ya tienes $maxSponsorSlots patrocinadores activos. Rescinde uno antes de firmar otro.';
    }
    final s = pendingSponsorOffer!.sponsor;
    final rng = Random();
    final List<int> durations = [12, 18, 24, 36];
    final months = durations[rng.nextInt(durations.length)];
    
    // Añadir al pool de contratos activos
    activeSponsors.add(ActiveSponsorContract(s, months, months, month, year));
    currentSponsor = s; // Legacy compat
    pendingSponsorOffer = null;
    
    final slotInfo = '${activeSponsors.length}/$maxSponsorSlots slots de patrocinio ocupados.';
    _addSocialNews('${currentFighter.name} firma con ${s.name}. ${months >= 12 ? '${months ~/ 12} año(s)' : '$months meses'} de contrato.');
    return '¡Firmado con ${s.name}! ${months >= 12 ? '${months ~/ 12} año(s)' : '$months meses'} — +\$${s.monthlyIncome}/mes base. $slotInfo';
  }

  /// Rechaza la oferta de patrocinio
  String declineSponsorOffer() {
    if (pendingSponsorOffer == null) return 'No hay oferta pendiente.';
    final name = pendingSponsorOffer!.sponsor.name;
    pendingSponsorOffer = null;
    return 'Has rechazado la oferta de $name.';
  }

  /// Renovar el primer contrato activo (compatibilidad legacy)
  void renewSponsorContract() => renewSponsorContractAt(0);

  /// Rescindir un contrato por índice (0, 1, 2)
  void dropSponsorContract([int index = 0]) {
    if (index < 0 || index >= activeSponsors.length) return;
    final name = activeSponsors[index].sponsor.name;
    pendingRenewalOffers.removeWhere((o) => o.sponsor.name == name);
    activeSponsors.removeAt(index);
    if (activeSponsors.isEmpty) currentSponsor = availableSponsors[0];
    _addSocialNews('${currentFighter.name} rescinde su contrato con $name.');
  }

  /// Renovar un contrato específico por índice
  void renewSponsorContractAt(int index) {
    if (index < 0 || index >= activeSponsors.length) return;
    final contract = activeSponsors[index];
    final rng = Random();
    final List<int> durations = [12, 18, 24, 36];
    final months = durations[rng.nextInt(durations.length)];
    contract.monthsTotal = months;
    contract.monthsRemaining = months;
    contract.monthSigned = month;
    contract.yearSigned = year;
    pendingRenewalOffers.removeWhere((o) => o.sponsor.name == contract.sponsor.name);
    _addSocialNews('Renovación firmada con ${contract.sponsor.name} por $months meses más.');
  }

  /// Tick mensual de TODOS los contratos de patrocinio activos.
  /// Al expirar sin renovación, el contrato termina de forma natural.
  void _tickAllSponsorContracts() {
    for (int i = activeSponsors.length - 1; i >= 0; i--) {
      final contract = activeSponsors[i];
      contract.monthsRemaining--;
      if (contract.monthsRemaining <= 0) {
        // Expirado naturalmente — no se corta a mitad, espera al final
        final name = contract.sponsor.name;
        activeSponsors.removeAt(i);
        // Limpiar oferta de renovación si la había
        pendingRenewalOffers.removeWhere((o) => o.sponsor.name == name);
        _addSocialNews('El contrato de ${currentFighter.name} con $name ha expirado.');
      } else if (contract.isExpiring &&
                 !pendingRenewalOffers.any((o) => o.sponsor.name == contract.sponsor.name)) {
        // Avisar que expira pronto (solo si no hay ya oferta de renovación)
        pendingRenewalOffers.add(SponsorOffer(
          contract.sponsor,
          '${contract.sponsor.name} quiere renovarte. Quedan ${contract.monthsRemaining} mes(es). ¿Renuevas o lo dejas expirar?',
        ));
      }
    }
  }


  // ── Satisfacción de la promotora ──────────────────────────────────────
  void updatePromoterSatisfaction(bool playerWon, bool wasDraw) {
    if (wasDraw) {
      promoterSatisfaction = (promoterSatisfaction - 5).clamp(0, 100);
    } else if (playerWon) {
      promoterSatisfaction = (promoterSatisfaction + 15).clamp(0, 100);
    } else {
      // La derrota bajó de -20 a -16. Con -20 contra +15, un peleador que
      // fuera ganando la mitad de sus peleas veía cómo la promotora se iba
      // hartando de él sin parar hasta llegar a cero: el trinquete corría
      // solo en una dirección y no dependía de lo que hiciera. Ganar sigue
      // valiendo algo menos que perder, que es como funciona esto, pero ya no
      // es una cuenta atrás.
      promoterSatisfaction = (promoterSatisfaction - 16).clamp(0, 100);
    }
  }

  String get promoterSatisfactionLabel {
    if (promoterSatisfaction >= 80) return 'Muy contenta';
    if (promoterSatisfaction >= 60) return 'Satisfecha';
    if (promoterSatisfaction >= 40) return 'Neutral';
    if (promoterSatisfaction >= 20) return 'Tensa';
    return 'Muy tensa — riesgo de no renovar';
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
    if (!isFinishMethod(lastFight.method)) {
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
        if (tWeek > 15) { tWeek = 1; tMonth++; if (tMonth > 12) { tMonth = 1; tYear++; } }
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
    int currentAbs = week + (month * 15) + (year * 180);
    int fightAbs = scheduledFight!.targetWeek + (scheduledFight!.targetMonth * 15) + (scheduledFight!.targetYear * 180);
    return fightAbs - currentAbs;
  }

  int daysUntilFight() => weeksUntilFight() * 2;

  String timeUntilFightDisplay() {
    final days = daysUntilFight();
    if (days <= 0) return 'Hoy';
    final months = days ~/ 30;
    final remDays = days % 30;
    if (months > 0 && remDays > 0) {
      return '$months mes${months > 1 ? "es" : ""} y $remDays día${remDays != 1 ? "s" : ""}';
    }
    if (months > 0) return '$months mes${months > 1 ? "es" : ""}';
    return '$days día${days != 1 ? "s" : ""}';
  }

  String campDaysRemainingDisplay() {
    final d = daysUntilFight();
    return '$d día${d != 1 ? "s" : ""}';
  }

  String injuredDaysDisplay() {
    final d = injuredWeeks * 2;
    return '$d día${d != 1 ? "s" : ""}';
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
      fightsLeftOnContract = 1;
    } else if (margin <= 15) {
      fightsLeftOnContract = 2;
    } else if (margin <= 30) {
      fightsLeftOnContract = 3;
    } else {
      fightsLeftOnContract = 4;
    }

    // ── TITLE SHOT: ex-UFC o estrella llega a liga menor ─────────────
    // Si el jugador tiene mucha más rep que el mínimo de la liga,
    // puede llegar directamente al título o pelea de contendiente.
    final int repOvershoot = myRep - targetLeague.minReputation;
    final int leaguePrestige = targetLeague.prestige;
    // Ex-UFC (rep muy alta) en liga de prestige < 80 → opciones especiales
    if (repOvershoot >= 50 && leaguePrestige < 80) {
      // Directamente pelea por el título
      final champion = leagueChampions['${targetLeague.acronym}_${currentFighter.weightClass}'];
      if (champion != null) {
        // Rank 0 = campeón. El jugador entra como retador #1
        currentFighter.rank = 1;
        _addSocialNews('¡${currentFighter.name} llega a ${targetLeague.name} y se anuncia pelea por el título de inmediato!');
      } else {
        currentFighter.rank = 1;
        _addSocialNews('¡${currentFighter.name} debuta en ${targetLeague.name} como el máximo favorito al cinturón!');
      }
    } else if (repOvershoot >= 25 && leaguePrestige < 85) {
      // Entra rankeado directo al top 3 como contendiente
      currentFighter.rank = 1 + Random().nextInt(2) + 1; // #2 o #3 // #2 o #3
      _addSocialNews('${currentFighter.name} entra en ${targetLeague.name} como contendiente top. El título no está lejos.');
    } else if (repOvershoot >= 10 && leaguePrestige < 90) {
      // Entra en el top 5
      currentFighter.rank = 2 + Random().nextInt(3) + 1; // #3-#5 // #3-#5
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
    _addSocialNews("¡CONTRATO FIRMADO! ${targetLeague.name} ficha a ${currentFighter.name}: $contractSize pelea(s).");
    return "¡CONTRATO FIRMADO ($contractSize peleas)!";
  }

  /// Resuelve una pelea profesional entera: dinero, récord, ranking, moral,
  /// historial, prensa y contrato.
  ///
  /// Vivía dentro de `home_screen.dart`, lo que dejaba la parte más
  /// importante del juego sin tests y hacía imposible simular una carrera sin
  /// pintar pantalla (el contrato no se descontaba nunca). Devuelve lo único
  /// que sigue siendo cosa de la UI: el PPV para poder anunciarlo, si se ha
  /// desbloqueado punto de habilidad y el aviso de salto de techo.
  FightSettlement resolveProfessionalFight({
    required Fighter opponent,
    required bool playerWon,
    required bool isDraw,
    required String winMethod,
    required int round,
    required int finalPurse,
    required int originalContractSize,
  }) {
    final player = currentFighter;
    money += finalPurse;
    fightsLeftOnContract -= 1;

    // ── PPV SHARE ──
    int ppvBonus = 0;
    if (playerWon && !isDraw) {
      final league = currentLeague;
      if (league?.acronym == 'UFA') {
        ppvBonus = 50000 + Random().nextInt(150000);
      } else if (league?.acronym == 'PFC' || league?.acronym == 'ONI') {
        ppvBonus = 15000 + Random().nextInt(50000);
      } else if (league?.acronym == 'DWC') {
        ppvBonus = 5000 + Random().nextInt(15000);
      }
      if (ppvBonus > 0) {
        money += ppvBonus;
        addSocialNews('💰 PPV Share: +\$$ppvBonus. '
            '${player.name} es parte del evento más visto del mes.');
      }
    }

    // ── PELEAR EN CASA O FUERA ──
    if (playerWon && !isDraw) {
      if (isNextFightHome) {
        player.morale = (player.morale + 8).clamp(0, 100);
        bonusReputation += 1;
      } else {
        bonusReputation += 2;
        player.morale = (player.morale + 5).clamp(0, 100);
      }
    }

    if (!isDraw) checkAndAddRival(opponent, playerWon);

    bool perkUnlocked = false;
    if (isDraw) {
      player.draws++;
      player.winStreak = 0;
    } else if (playerWon) {
      player.wins++;
      player.winStreak++;
      if (isKoMethod(winMethod)) player.kos++;
      if (winMethod == 'SUB') player.subs++;

      final int prevPerkPoints = player.perkPoints;
      player.checkAndGrantPerkPoint();
      perkUnlocked = player.perkPoints > prevPerkPoints;

      // Robar ranking si ganas a alguien superior
      if (opponent.rank < player.rank) {
        final int oldRank = player.rank;
        player.rank = opponent.rank;
        opponent.rank = oldRank == 99 ? 99 : oldRank;
      }

      player.morale = (player.morale + 10).clamp(0, 100);

      final streak = player.winStreak;
      if (streak == 3) {
        player.gainFollowers(15000);
        bonusReputation += 2;
        addSocialNews('🔥 ¡Racha de 3! Los fans empiezan a hablar de '
            '${player.name}.');
      } else if (streak == 5) {
        player.gainFollowers(40000);
        bonusReputation += 5;
        addSocialNews('💥 ¡5 victorias seguidas! Las promotoras llaman a '
            '${player.name}.');
      } else if (streak == 7) {
        player.gainFollowers(100000);
        bonusReputation += 8;
        addSocialNews('🏆 ¡Racha de 7! ${player.name} es el nombre más '
            'caliente del circuito.');
      } else if (streak >= 10) {
        player.gainFollowers(200000);
        bonusReputation += 12;
        addSocialNews('👑 ¡$streak victorias seguidas! Leyenda en '
            'construcción: ${player.name}.');
      }
    } else {
      player.losses++;
      player.winStreak = 0;

      // KO recibido: daño permanente (los TKO también pasan factura)
      if (isKoMethod(winMethod)) {
        player.takePermanentDamage(1);
      } else if (winMethod.toUpperCase().contains('SUB')) {
        player.takePermanentDamage(2);
      }

      if (player.rank == 0) player.rank = 1;
    }

    // ── LO QUE TE DEJA LA PELEA ──
    // Va después de wins/kos/subs para que el ratio de finalizaciones ya
    // cuente la de hoy.
    String? breakthroughNotice;
    if (!isDraw) {
      applyFightExperience(playerWon, winMethod);
      breakthroughNotice = tryCareerBreakthrough(playerWon, winMethod, opponent);
    }

    player.history.insert(
        0,
        FightRecord(
          opponentName: opponent.name,
          result: isDraw ? 'D' : (playerWon ? 'W' : 'L'),
          method: winMethod,
          round: round,
          leagueName: currentLeague?.name ?? '',
        ));

    checkAndUpdateChampion(playerWon, opponent);
    updatePromoterSatisfaction(playerWon, isDraw);
    resolveTrashTalkAfterFight(playerWon);

    if (!isDraw) {
      final bool isTitleFight = opponent.rank == 0 || player.rank == 0;
      final bool isRivalFight = rivals.contains(opponent.name);
      updatePressRating(playerWon, winMethod,
          isTitleFight: isTitleFight, isRival: isRivalFight);
      if (isRivalFight) recordRivalryFight(opponent);
    }

    checkAchievements();

    scheduledFight = null;
    weeksSinceLastFight = 0;
    advanceWeek();

    if (fightsLeftOnContract == 0) evaluateContractRenewal(originalContractSize);

    // Deshacer el corte de peso: sus efectos eran SOLO para este combate.
    clearWeightCutEffects();

    return FightSettlement(
      ppvBonus: ppvBonus,
      perkUnlocked: perkUnlocked,
      breakthroughNotice: breakthroughNotice,
    );
  }

  /// Cuánta cuerda te da la promotora antes de cortarte.
  ///
  /// Hasta ahora la decisión miraba SOLO el tramo que acababa de terminar: un
  /// peleador que llega con 14-1, gana el debut y luego encadena dos derrotas
  /// se comía un 79% de probabilidad de corte, exactamente igual que un
  /// veterano con 5-10 a la espalda. Eso no es como funciona esto: a un
  /// prospecto por el que acabas de apostar le das otra oportunidad, porque
  /// cortarlo es admitir que te equivocaste al ficharlo.
  ///
  /// Devuelve puntos que se RESTAN de la probabilidad de corte.
  int _margenDeConfianza({required bool esContratoDeDebut}) {
    int margen = 0;
    final f = currentFighter;
    final int total = f.wins + f.losses;

    // El récord de toda la carrera, no el del contrato.
    if (total >= 6) {
      final double ratio = f.wins / total;
      if (ratio >= 0.80) {
        margen += 20;
      } else if (ratio >= 0.65) {
        margen += 12;
      } else if (ratio >= 0.50) {
        margen += 5;
      }
    }
    // Un clasificado vende entradas aunque venga de perder.
    if (f.rank <= 15) margen += 12;
    // Con veintipocos años hay tiempo de sobra para corregir.
    if (f.age <= 25) {
      margen += 10;
    } else if (f.age <= 28) {
      margen += 5;
    }
    if (f.reputation >= 60) margen += 8;
    // Cortar a alguien en su primer contrato es reconocer un error de
    // fichaje. Se aguanta más antes de hacerlo.
    if (esContratoDeDebut) margen += 12;

    return margen;
  }

  void evaluateContractRenewal(int originalSize) {
    if (currentLeague == null) return;

    final String acronym    = currentLeague!.acronym;
    final String leagueName = currentLeague!.name;

    // ── DWCS: NUNCA hay renovación automática ────────────────────────────────
    // Si ganaste → UFC te fichará (se maneja en checkAndUpdateChampion / home_screen)
    // Si perdiste → quedas libre; podrás intentarlo en otra liga y volver
    if (acronym == 'DWC') {
      _dwcsCompleted = true; // bloquea futuras ofertas de DWCS
      currentLeague = null;
      currentLeagueOffer = null;
      final didWin = currentFighter.history.isNotEmpty &&
          currentFighter.history.first.leagueName == leagueName &&
          currentFighter.history.first.result == 'W';
      if (didWin) {
        _addSocialNews(
          "¡GANASTE EN $leagueName! La VFA te ofrece contrato al día siguiente. "
          "La pelea de tu vida acaba de comenzar."
        );
        // Generar oferta de UFC automáticamente
        final ufa = availableLeagues.firstWhere(
            (l) => l.acronym == 'UFA', orElse: () => availableLeagues.last);
        final fights = _rng.nextInt(3) + 2; // 2-4 peleas de debut en UFC
        final purse  = (ufa.basePurse * 0.85).toInt(); // sueldo de rookie
        currentLeagueOffer = LeagueOffer(ufa, fights, purse, isFirstPro: false);
      } else {
        _addSocialNews(
          "Perdiste en $leagueName. No habrá contrato con la UFA por ahora. "
          "Vuelve a las ligas regionales, reconstruye tu récord y "
          "quizás Dana te llame en el futuro."
        );
      }
      return;
    }

    // ── Contar resultados del contrato que acaba de terminar ─────────────────
    int wins = 0, losses = 0, counted = 0;
    for (final rec in currentFighter.history) {
      if (rec.leagueName == leagueName) {
        if (rec.result == 'W') wins++;
        if (rec.result == 'L') losses++;
        counted++;
      }
      if (counted >= originalSize) break;
    }

    // ¿Es su primer contrato con esta promotora? Si todas las peleas que ha
    // hecho aquí caben en el contrato que acaba de terminar, sí.
    final int peleasEnLaLiga = currentFighter.history
        .where((r) => r.leagueName == leagueName)
        .length;
    final bool esContratoDeDebut = peleasEnLaLiga <= originalSize;
    final int margen =
        _margenDeConfianza(esContratoDeDebut: esContratoDeDebut);

    final bool isAFL       = acronym == 'AFL';
    final bool isUFA       = acronym == 'UFA';
    final bool dominantRun = wins == originalSize && wins >= 2;
    final bool goodRun     = wins > losses && !dominantRun;
    final bool evenRun     = wins == losses;
    final bool badRun      = losses > wins && losses < originalSize;
    final bool terribleRun = wins == 0 && originalSize >= 2;
    final int  basePurse   = currentContractPurse;

    // ── TERRIBLE: no hay renovación ──────────────────────────────────────────
    if (terribleRun) {
      if (isAFL) _terribleAflRuns++;
      // Cero victorias es casi siempre el final, pero a un prospecto por el
      // que se acaba de apostar fuerte todavía le puede caer una última
      // pelea. Antes esto cortaba al 100% mirase quien mirase.
      final bool ultimaBala = !isAFL &&
          margen >= 30 &&
          _rng.nextInt(100) < (margen - 15).clamp(0, 40);
      if (ultimaBala) {
        currentLeagueOffer =
            LeagueOffer(currentLeague!, 1, (basePurse * 0.85).toInt(), isRenewal: true);
        currentLeague = null;
        promoterSatisfaction = (promoterSatisfaction - 30).clamp(0, 100);
        _addSocialNews(
          "⚠️ $leagueName iba a cortarte tras $wins-$losses, pero tu carrera "
          "pesa lo suficiente: UNA pelea más para salvarte. No hay otra."
        );
        return;
      }
      if (!isAFL || _terribleAflRuns >= 2) {
        // Segunda oportunidad desperdiciada en AFL, o cualquier otra liga → cortan
        promoterSatisfaction = (promoterSatisfaction - 35).clamp(0, 100);
        currentLeague = null;
        currentLeagueOffer = null;
        if (isUFA) {
          _addSocialNews(
            "❌ La UFA te ha CORTADO. 0 victorias en $originalSize peleas es inadmisible. "
            "Necesitas reconstruirte en otras ligas antes de que te vuelvan a llamar."
          );
        } else if (isAFL) {
          _addSocialNews(
            "❌ $leagueName ha agotado su paciencia. Cero victorias dos veces seguidas. "
            "Eres agente libre — necesitas reinventarte."
          );
        } else {
          _addSocialNews(
            "❌ $leagueName rompe el contrato. 0 victorias en $originalSize peleas "
            "es inaceptable. Eres agente libre."
          );
        }
        return;
      }
      // AFL primera vez: una última oportunidad con advertencia seria
      currentLeagueOffer = LeagueOffer(currentLeague!, 1, (basePurse * 0.9).toInt(), isRenewal: true);
      currentLeague = null;
      promoterSatisfaction = (promoterSatisfaction - 20).clamp(0, 100);
      _addSocialNews(
        "⚠️ $leagueName está decepcionada: 0 victorias en $originalSize peleas. "
        "Te dan UNA última oportunidad. Si vuelves a no ganar, te cortarán definitivamente."
      );
      return;
    }

    // ── MAL: posible corte ────────────────────────────────────────────────────
    if (badRun && !isAFL) {
      // El escalón de la UFA con la promotora quemada bajó de 75 a 62: con el
      // margen de confianza descontando aparte, 75 dejaba a un prospecto de
      // 14-1 con un 46% de irse a la calle por hacer 1-2 en su debut.
      final int base = isUFA
          ? (promoterSatisfaction < 40 ? 62 : 55)   // UFC corta más fácil
          : (promoterSatisfaction < 30 ? 65 : 40);
      // El margen de confianza descuenta de aquí: quien llega con una carrera
      // detrás, está clasificado o es joven se gana otra oportunidad.
      final int releaseChance = (base - margen).clamp(5, 90);

      if (_rng.nextInt(100) < releaseChance) {
        promoterSatisfaction = (promoterSatisfaction - 25).clamp(0, 100);
        currentLeague = null;
        currentLeagueOffer = null;
        if (isUFA) {
          _addSocialNews(
            "❌ La UFA te ha CORTADO tras un récord de $wins-$losses en el contrato. "
            "La promotora no tiene paciencia para las rachas perdedoras. "
            "Demuestra tu valía en otras organizaciones y puede que vuelvas."
          );
        } else {
          _addSocialNews(
            "$leagueName decide no renovar. Tu récord de $wins-$losses "
            "en el contrato no convenció. Agente libre."
          );
        }
        return;
      }
      // Última oportunidad
      currentLeagueOffer = LeagueOffer(currentLeague!, 1, basePurse, isRenewal: true);
      currentLeague = null;
      promoterSatisfaction = (promoterSatisfaction - 10).clamp(0, 100);
      _addSocialNews(
        "$leagueName te da una ÚLTIMA OPORTUNIDAD: 1 pelea para remontar. "
        "Sin resultado, no habrá más."
      );
      return;
    }

    // ── RENOVACIÓN POSITIVA ───────────────────────────────────────────────────
    int newFights = isUFA ? (_rng.nextInt(5) + 1) : (_rng.nextInt(3) + 1);
    int newPurse;
    String newsMsg;

    if (isAFL || evenRun) {
      newPurse = (basePurse * 1.12).toInt();
      newsMsg  = isAFL
          ? "$leagueName renueva. Sigue aprendiendo y creciendo."
          : "$leagueName renueva. Récord equilibrado $wins-$losses.";
    } else if (goodRun) {
      newPurse = (basePurse * 1.28).toInt();
      newsMsg  = "$leagueName renueva tras tu buen rendimiento $wins-$losses. +28% sueldo.";
      promoterSatisfaction = (promoterSatisfaction + 10).clamp(0, 100);
    } else {
      // dominantRun
      newPurse = (basePurse * 1.50).toInt();
      newsMsg  = "¡RENOVACIÓN PREMIUM! $leagueName ofrece $newFights peleas "
                 "con +50% sueldo tras tu racha perfecta ($wins/$originalSize).";
      promoterSatisfaction = (promoterSatisfaction + 20).clamp(0, 100);
    }

    if (currentFighter.winStreak >= 3) newPurse = (newPurse * 1.10).toInt();

    currentLeagueOffer = LeagueOffer(currentLeague!, newFights, newPurse, isRenewal: true);
    currentLeague = null;
    _addSocialNews(newsMsg);
  }

  // ========================================================================
  // --- ENTRENAMIENTO Y CAMPAMENTOS ---
  // ========================================================================

  // ========================================================================
  // --- SISTEMA DE SUB-HABILIDADES: MÉTODOS DE ENTRENAMIENTO ---
  // ========================================================================

  // Probabilidad de mejora con retornos decrecientes
  // ========================================================================
  // --- RUPTURA DE TECHO: LAS PELEAS TAMBIÉN TE HACEN ---
  // El talento se sortea al empezar, pero no puede ser una condena: si eres
  // joven, finalizas una y otra vez, lo haces contra rivales por encima de ti
  // y encima tienes suerte, tu techo natural sube. Es la única vía para
  // plantarse en +90 siendo joven en vez de llegar a la élite con 80 de media
  // y que te pasen por encima.
  //
  // Las cuatro condiciones son acumulativas a propósito: ganar por decisión no
  // vale, hacerlo pasados los 30 no vale, y finalizar a un tomate cuenta mucho
  // menos que finalizar a alguien mejor que tú.
  // ========================================================================

  /// Techo máximo que puede alcanzar cualquier peleador del juego.
  static const int kHardPotentialCap = 97;

  /// Llamar tras una victoria profesional. Devuelve un aviso si el peleador ha
  /// roto su techo, o null si esta vez no ha pasado nada.
  String? tryCareerBreakthrough(bool playerWon, String method, Fighter opponent) {
    if (!playerWon) return null;
    final f = currentFighter;
    if (!isFinishMethod(method)) return null;             // solo finalizaciones
    if (f.age > 30) return null;                          // solo siendo joven
    if (f.potentialCap >= kHardPotentialCap) return null;

    // Juventud: a los 21 cuenta entero, a los 30 ya casi nada
    final double youth = ((31 - f.age) / 10.0).clamp(0.0, 1.0);

    // Nivel del rival respecto al tuyo: finalizar a alguien mejor vale mucho más
    final double oppAvg = (opponent.striking + opponent.grappling
        + opponent.cardio + opponent.fightIq) / 4.0;
    final double myAvg = (f.striking + f.grappling
        + f.cardio + f.fightIq) / 4.0;
    final double quality = ((oppAvg - myAvg + 8.0) / 16.0).clamp(0.0, 1.5);

    // Ratio de finalizaciones de toda la carrera: premia al que finaliza
    // SIEMPRE, no al que un día tuvo suerte
    final double finishRate = f.wins > 0 ? ((f.kos + f.subs) / f.wins) : 0.0;

    // El peso del rival es deliberadamente duro: finalizar a alguien de tu
    // nivel apenas cuenta (x0,70), finalizar a alguien claramente mejor casi
    // se triplica (x1,70). Es lo que separa al que rompe su techo del que
    // solo acumula victorias cómodas.
    final double chance =
        (27.0 * youth * (0.20 + quality) * (0.25 + finishRate * 0.95))
            .clamp(0.0, 34.0);

    final rng = Random();
    if (rng.nextDouble() * 100 >= chance) return null;

    // Y aquí entra la suerte: casi siempre 1 punto, a veces un salto de verdad
    final int roll = rng.nextInt(100);
    final int gain = roll < 12 ? 3 : (roll < 45 ? 2 : 1);
    f.potentialCap = (f.potentialCap + gain).clamp(1, kHardPotentialCap);

    _addSocialNews('🚀 ${f.name} está rompiendo su propio techo. '
        'En el gimnasio no recuerdan a nadie que asimilara así a su edad.');
    return 'RUPTURA DE TECHO: esa finalización te ha cambiado algo. '
        'Tu potencial sube a ${f.potentialCap}.';
  }

  /// Las peleas enseñan: una victoria deja algo, una finalización deja más.
  /// Es un extra modesto — el grueso sigue viniendo del gimnasio.
  void applyFightExperience(bool playerWon, String method) {
    final f = currentFighter;
    f.initSubSkills();
    final rng = Random();
    final bool finish = isFinishMethod(method);
    // Ganar por decisión enseña poco; perder también enseña algo.
    //
    // Bajado de 3/2/1 a 2/1/1: medido con carreras completas, la experiencia
    // de combate era tan generosa que APLANABA la diferencia entre jugar bien
    // y jugar mal. Con peleas de por medio, llegar a ACA costaba lo mismo
    // entrenando perfecto (27,3 años) que a medias (27,2), porque las peleas
    // llegan igual y reparten mejora sin importar cómo entrenes. Una pelea
    // enseña, pero no puede sustituir al trabajo.
    final int rolls = playerWon ? (finish ? 2 : 1) : 1;

    final keys = f.subSkills.keys.toList();
    if (keys.isEmpty) return;
    for (int i = 0; i < rolls; i++) {
      final key = keys[rng.nextInt(keys.length)];
      final int current = f.subSkills[key] ?? 60;
      // Mismo criterio que entrenar: respeta curva, talento y techo
      if (rng.nextInt(100) < _subSkillImproveChance(current)) {
        f.subSkills[key] = (current + 1).clamp(1, 100);
      }
    }
    f.syncStatsFromSubSkills();
  }

  // ========================================================================
  // --- RIESGO DE LESIÓN POR SESIÓN ---
  // `injuryProneness` se comporta como RESISTENCIA, no como propensión: la
  // base de datos usa 70-90 y el jugador arranca en 60, y la fórmula antigua
  // daba menos lesiones cuanto más alto era el valor. Se respeta esa polaridad
  // (renombrar el campo obligaría a tocar toda la base de datos), pero se
  // corrigen dos fallos graves:
  //   1. El fisio y las instalaciones RESTABAN resistencia, así que contratar
  //      un fisioterapeuta te lesionaba más. Ahora suman.
  //   2. El umbral era (resistencia + 62) contra un dado de 0-99: con el
  //      jugador en 60 daba 122, es decir lesión IMPOSIBLE en fresco, y con
  //      fatiga alta se disparaba a más del 50%. Todo el riesgo era un
  //      acantilado de fatiga. Ahora es un riesgo continuo y legible.
  // ========================================================================

  /// Riesgo de lesión de una sesión, en % (0-45). [base] es el riesgo de esa
  /// actividad para un peleador de referencia (resistencia 70) y sin fatiga.
  /// Las lesiones crónicas recaen.
  ///
  /// `flaredWeeks` existía en el modelo desde el principio y no lo leía nadie:
  /// las crónicas eran una lista decorativa en el perfil. Una rodilla tocada
  /// no duele todos los días, pero un mal apoyo te quita una semana — y eso,
  /// repetido, es lo que va cerrando una carrera.
  void _tickChronicInjuries() {
    if (currentFighter.chronicInjuries.isEmpty) return;
    final rng = Random();

    for (final ci in currentFighter.chronicInjuries) {
      if (ci.flaredWeeks > 0) {
        ci.flaredWeeks--;
        continue;
      }
      // Una grave recae ~3 veces más que una leve. Entrenar cargado de fatiga
      // lo dispara: es la forma de que no salga gratis apretar siempre.
      final double prob = ci.peso * 0.6 + fatigue * 0.02;
      if (rng.nextDouble() * 100 >= prob) continue;

      ci.flaredWeeks = 2 + rng.nextInt(ci.peso);
      final int baja = ci.peso >= 3 ? 2 : 1;
      injuredWeeks = injuredWeeks < baja ? baja : injuredWeeks;
      _addSocialNews('${currentFighter.name} arrastra molestias: '
          'le ha vuelto a dar la ${_nombreZona(ci.location)}. '
          '${baja * 2} días de parón.');
    }
  }

  String _nombreZona(InjuryLocation l) {
    switch (l) {
      case InjuryLocation.rodilla:   return 'rodilla';
      case InjuryLocation.hombro:    return 'hombro';
      case InjuryLocation.costillas: return 'costilla';
      case InjuryLocation.espalda:   return 'espalda';
      case InjuryLocation.mano:      return 'mano';
      case InjuryLocation.tobillo:   return 'tobillo';
      case InjuryLocation.cabeza:    return 'cabeza';
    }
  }

  double _sessionInjuryRisk(double base) {
    // Durante el torneo IMMAF no hay lesiones: es un torneo corto de tres
    // combates y una lesión ahí te elimina y te manda a profesional con el
    // peor contrato, sin que puedas hacer nada por evitarlo. Demasiado
    // castigo para el arranque de la carrera.
    if (!isProfessional) return 0.0;

    final double resistance = (currentFighter.injuryProneness
            + currentStaff.injuryReduction
            + (playerGym?.effectiveInjuryReduction ?? 0.0))
        .clamp(30.0, 120.0);
    // Cada punto de resistencia sobre 70 recorta un 1,2% del riesgo
    final double resMod = (1.0 - (resistance - 70.0) * 0.012).clamp(0.25, 1.8);
    // La fatiga es el gran multiplicador: al 60% triplica el riesgo
    final double fatMod = 1.0 + fatigue / 30.0;
    // Lo que ya está roto se vuelve a romper: tres lesiones graves arrastradas
    // (carga 9) casi duplican el riesgo de la siguiente.
    final double cronMod = 1.0 + currentFighter.chronicBurden * 0.10;
    return (base * resMod * fatMod * cronMod).clamp(0.0, 45.0);
  }

  /// Riesgo base de cada actividad. El sparring escala con la calidad del
  /// compañero: un campeón mundial te machaca de verdad.
  static const double kInjuryRiskTraining = 2.5;
  static const double kInjuryRiskCamp     = 3.0;
  double _sparringInjuryBase(int qualityLevel) => 2.5 + qualityLevel * 1.3;

  int _subSkillImproveChance(int currentValue) {
    final gq = playerGym != null
        ? playerGym!.effectiveQualityMultiplier
        : (currentGym?.qualityMultiplier ?? 1);

    // El gimnasio MULTIPLICA en vez de sumar. Sumaba +8 planos, que sobre una
    // base de 2,4 en la zona élite significaba que el gimnasio decidía el 80%
    // de la mejora y daba igual el talento, la visión de pelea o la fatiga.
    final double gymMult = 1.0 + gq * 0.16; // 1★ = 1,16 · 5★ = 1,80

    // ── CURVA MÁS PRONUNCIADA — versión 2 ────────────────────────────────
    // Premisa: macear debe ser imposible. Cada zona cuesta visiblemente más.
    // 55→65: zona de aprendizaje, fluye razonablemente
    // 65→75: zona de trabajo, cada punto cuesta esfuerzo
    // 75→82: zona élite, requiere camp+gym+consistencia
    // 82+:   zona leyenda, solo con gym 5★ y years de dedicación
    double curve;
    if (currentValue < 58)      curve = 0.85;  // Early: sube, pero no trivial
    else if (currentValue < 62) curve = 0.65;  // Ya cuesta a 60
    else if (currentValue < 66) curve = 0.48;  // Zona media-baja
    else if (currentValue < 70) curve = 0.34;  // Cada punto = varias sesiones
    else if (currentValue < 73) curve = 0.23;  // Zona difícil
    else if (currentValue < 76) curve = 0.21;  // Élite baja
    else if (currentValue < 79) curve = 0.19;  // Élite media
    else if (currentValue < 82) curve = 0.14;  // Élite alta: meses por punto
    else if (currentValue < 85) curve = 0.065; // Top tier
    else if (currentValue < 88) curve = 0.040; // Raro de ver
    else if (currentValue < 91) curve = 0.016; // Casi imposible
    else                        curve = 0.008; // 91+: legado generacional

    // rawBase: (100 - stat) da menos margen cuanto más alta; * curve aplica dificultad
    // Limitamos el base a 32 para que el early tampoco sea trivial
    double rawChance = (100 - currentValue).clamp(1.0, 32.0) * curve;
    rawChance *= gymMult;

    // ── TALENTO DE ESTA CARRERA ──────────────────────────────────────────
    // Un prospecto generacional asimila el trabajo casi al doble de rápido que
    // un peleador de oficio. Es lo que hace que no todas las carreras sean
    // la misma partida.
    rawChance *= currentFighter.talentMult;

    // ── VISIÓN DE PELEA: SABER ENTRENAR ──────────────────────────────────
    // El fightIq no era solo un stat de combate, ahora también decide cuánto
    // aprovechas cada sesión. Quien invierte pronto en entender el juego
    // mejora todo lo demás más rápido durante el resto de la carrera: es la
    // palanca que hace que una carrera bien llevada despegue de verdad.
    rawChance *= 0.60 + currentFighter.fightIq / 100.0 * 0.90;

    // ── LO QUE ARRASTRAS ─────────────────────────────────────────────────
    // Cada lesión crónica te quita calidad de entrenamiento para siempre. Con
    // tres graves encima (carga 9) rindes poco más de la mitad: es la forma
    // realista en que un cuerpo roto termina una carrera, entrenando cada vez
    // peor en vez de perdiendo un combate concreto.
    rawChance *= (1.0 - currentFighter.chronicBurden * 0.05).clamp(0.55, 1.0);

    // Pasado tu techo natural cada punto es una odisea: aquí es donde un
    // peleador se estanca en 78 y otro sigue subiendo hasta 95.
    if (currentValue >= currentFighter.potentialCap) {
      rawChance *= 0.20;
    }

    // Fatiga: al 50% pierdes casi el 40% de lo que sacarías fresco. Antes era
    // un 25% y entrenar reventado apenas se notaba.
    rawChance *= (1.0 - fatigue / 130.0).clamp(0.12, 1.0);

    // Techo global reducido: sin gym máx ~22%, con gym 5★ máx ~28%
    // (antes era 38% — demasiado fácil)
    // Aplicar multiplicador de dificultad global
    rawChance *= difficultyGrowthMult;

    // Techo: fácil~28%, normal~24%, difícil~17%
    // Techo por sesión. Estaba en 36 y ESE era el freno del talento extremo:
    // un generacional con buen gimnasio generaba más de 120 en bruto y se le
    // recortaba a 36, igualándolo con un peleador correcto. Subido a 55, la
    // cola alta puede por fin despegar de verdad — es lo que permite que un
    // prospecto irrepetible entre en la UFC a los 22.
    return rawChance.clamp(1.0, 55.0).toInt();
  }

  /// Entrenamiento semanal normal: hasta 2 sub-habilidades.
  /// Reemplaza a conductTargetedTraining para el flujo de Inicio.
  /// Mejora lenta de stats principales (cardio, chin, power, fightIq, discipline).
  /// Se llama tras cada sesión de entrenamiento con probabilidades bajas pero acumulativas.
  void _tryMainStatGrowth(List<String> keys, Random rng,
      {bool campBonus = false, bool sparringBonus = false}) {
    final f = currentFighter;
    // Base por tipo de sesión, y encima los MISMOS factores que mueven las
    // sub-habilidades: gimnasio, talento, visión de pelea y fatiga. Antes era
    // una probabilidad plana que no premiaba nada de lo que hiciera bien el
    // jugador, y como estas stats son la mitad de la media que exigen las
    // ligas, la carrera se estancaba por muy bien que se jugara.
    final double gq = playerGym != null
        ? playerGym!.effectiveQualityMultiplier.toDouble()
        : (currentGym?.qualityMultiplier ?? 1).toDouble();
    double base = (sparringBonus ? 13 : (campBonus ? 9 : 6)).toDouble();
    base *= 1.0 + gq * 0.16;
    base *= f.talentMult;
    base *= 0.60 + f.fightIq / 100.0 * 0.90;
    base *= (1.0 - fatigue / 130.0).clamp(0.12, 1.0);
    base *= difficultyGrowthMult;
    int baseChance = base.toInt().clamp(1, 60);
    bool strikingFocus  = keys.any((k) => [kJab,kCruzado,kGancho,kPatadas,kMovimiento].contains(k));
    bool grapplingFocus = keys.any((k) => [kDerribo,kClinch,kControlSuelo,kGuardWork].contains(k));
    bool defFocus  = keys.any((k) => [kSprawl,kDefClinch].contains(k));
    // Cardio: cualquier entrenamiento lo desarrolla
    // El cardio respeta el techo de la carrera igual que el resto. Sin esto
    // se disparaba a 99 mientras el golpeo se quedaba en 65: un peleador con
    // motor de maratón y sin manos.
    final int techoCardio =
        f.maxCardio < f.potentialCap ? f.maxCardio : f.potentialCap;
    if (rng.nextInt(100) < baseChance && f.cardio < techoCardio) {
      f.cardio = (f.cardio + 1).clamp(1, techoCardio);
    }
    // Barbilla: golpeo y sparring (aguantar impactos)
    if ((strikingFocus || sparringBonus) && rng.nextInt(100) < (baseChance ~/ 2) && f.chin < f.maxChin)
      f.chin = (f.chin + 1).clamp(1, f.maxChin);
    // Poder: striking y grappling explosivo
    if ((strikingFocus || grapplingFocus) && rng.nextInt(100) < (baseChance ~/ 2) && f.power < f.maxPower)
      f.power = (f.power + 1).clamp(1, f.maxPower);
    // La visión de pelea NO se toca aquí. Se deriva de movimiento, trabajo de
    // guardia, defensa de sumisión y defensa de clinch en
    // syncStatsFromSubSkills(), que corre en cada sesión: cualquier punto que
    // se sumara aquí se borraba al instante. Ese era el motivo de que la
    // visión se quedara clavada en 60 toda la carrera por mucho que se
    // entrenara, y con ella el requisito de entrada a las ligas.
    //
    // Que sea derivada es además la mecánica que el jugador busca: quien
    // entrena las habilidades tácticas sube la visión, y la visión acelera
    // TODO el aprendizaje posterior. Saber qué entrenar se paga solo.
    // Disciplina: crece muy lentamente con cualquier entrenamiento
    if (rng.nextInt(100) < (baseChance ~/ 4))
      f.discipline = (f.discipline + 1).clamp(1, 100);
  }

  String trainSubSkills(List<String> subSkillKeys) {
    if (injuredWeeks > 0) return 'Estas lesionado. Debes descansar.';
    if (currentGym == null) return 'Unete a un gimnasio primero.';
    if (fatigue >= 100) return 'Estas exhausto. Descansa antes de entrenar.';
    if (subSkillKeys.isEmpty) return 'Selecciona al menos 1 habilidad para entrenar.';

    currentFighter.initSubSkills();
    Random rng = Random();

    // Check lesion
    if (rng.nextDouble() * 100 < _sessionInjuryRisk(kInjuryRiskTraining)) {
      injuredWeeks = 2 + rng.nextInt(3);
      // 30% chance of chronic injury
      if (Random().nextInt(100) < 30 && currentFighter.chronicInjuries.length < 3) {
        final locs = InjuryLocation.values;
        final loc = locs[Random().nextInt(locs.length)];
        final sev = injuredWeeks >= 4 ? InjurySeverity.grave
                    : injuredWeeks >= 2 ? InjurySeverity.moderada : InjurySeverity.leve;
        currentFighter.chronicInjuries.add(ChronicInjury(loc, sev));
      }
      if (scheduledFight != null && weeksUntilFight() <= injuredWeeks) {
        String opp = scheduledFight!.opponent.name;
        bool wasImmaf = !isProfessional;
        scheduledFight = null; assignedReferee = null;
        if (wasImmaf) _eliminateFromImmafByInjury();
        advanceWeek();
        String extra = wasImmaf ? ' Has sido eliminado del IMAF.' : '';
        return 'LESION GRAVE: ${injuredWeeks * 2} días de baja. Combate vs $opp CANCELADO.$extra';
      }
      advanceWeek();
      return 'LESION: Baja médica de ${injuredWeeks * 2} días.';
    }

    List<String> improved = [];
    final Set<String> elegidas = subSkillKeys.take(2).toSet();
    for (String key in elegidas) {
      int current = currentFighter.subSkills[key] ?? 60;
      if (rng.nextInt(100) < _subSkillImproveChance(current)) {
        currentFighter.subSkills[key] = (current + 1).clamp(1, 100);
        improved.add(kSubSkillNames[key] ?? key);
      }
    }

    // ── LA SESIÓN DESARROLLA TODA LA DISCIPLINA ─────────────────────────
    //
    // Una tarde de boxeo no mejora solo el jab: se trabaja la guardia, el
    // desplazamiento y el timing a la vez. Sin esto, `striking` —que es la
    // media de CINCO sub-habilidades— subía un punto por cada cinco puntos
    // de sub-habilidad, y medido eran 62 → 65 en cuatro años entrenando sin
    // parar: la UFC quedaba fuera de alcance jugando perfecto.
    //
    // Las hermanas de categoría suben a la mitad del ritmo. Especializarse
    // sigue mereciendo la pena (la elegida va muy por delante), pero el stat
    // que miran las ligas ya avanza de verdad.
    for (final entry in kSubSkillsByCategory.entries) {
      if (!entry.value.any(elegidas.contains)) continue;
      for (final hermana in entry.value) {
        if (elegidas.contains(hermana)) continue;
        final int actual = currentFighter.subSkills[hermana] ?? 60;
        final int prob = (_subSkillImproveChance(actual) / 2).round();
        if (prob > 0 && rng.nextInt(100) < prob) {
          currentFighter.subSkills[hermana] = (actual + 1).clamp(1, 100);
        }
      }
    }
    currentFighter.syncStatsFromSubSkills();
    _tryMainStatGrowth(subSkillKeys, rng);
    trainingSessions++;

    fatigue = (fatigue + 3.5 + Random().nextDouble() * 2.0).clamp(0.0, 100.0);
    advanceWeek();

    if (improved.isNotEmpty) {
      return 'Buena sesion. Mejoras en: ${improved.join(' y ')}. (Fatiga: ${fatigue.toInt()}%)';
    }
    return 'Sesión de 2 días sin mejoras medibles. (Fatiga: ${fatigue.toInt()}%)';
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
    // Camp da +15% sobre base (antes +20%), techo bajado a 35% (antes 48%)
    int chance = (_subSkillImproveChance(current) * 1.15).toInt().clamp(1, 35);
    bool improved = rng.nextInt(100) < chance;

    if (improved) {
      currentFighter.subSkills[subSkillKey] = (current + 1).clamp(1, 100);
      currentFighter.syncStatsFromSubSkills();
    }

    fatigue = (fatigue + 2.8 + Random().nextDouble() * 2.0).clamp(0.0, 100.0);
    advanceWeek();

    String skillName = kSubSkillNames[subSkillKey] ?? subSkillKey;
    return improved
        ? 'Sesion de camp excelente. $skillName sube a ${currentFighter.subSkills[subSkillKey]!}. (Fatiga: ${fatigue.toInt()}%)'
        : 'Sesión de camp intensa. Sin mejoras visibles en $skillName. (Fatiga: ${fatigue.toInt()}%)';
  }

  /// Camp semana: entrena hasta 3 sub-habilidades (versión multi).
  String conductCampWeekTrainingMulti(List<String> subSkillKeys) {
    if (scheduledFight == null) return 'No hay pelea agendada para el campamento.';
    if (injuredWeeks > 0) return 'Estas lesionado. Solo puedes descansar.';
    if (subSkillKeys.isEmpty) return 'Selecciona al menos 1 habilidad para el camp.';

    currentFighter.initSubSkills();
    Random rng = Random();

    // El camp aprieta más que el entrenamiento normal: riesgo algo mayor
    if (rng.nextDouble() * 100 < _sessionInjuryRisk(kInjuryRiskCamp)) {
      injuredWeeks = 2 + rng.nextInt(3);
      if (scheduledFight != null && weeksUntilFight() <= injuredWeeks) {
        String opp = scheduledFight!.opponent.name;
        bool wasImmaf2 = !isProfessional;
        scheduledFight = null; assignedReferee = null;
        if (wasImmaf2) _eliminateFromImmafByInjury();
        advanceWeek();
        String extra2 = wasImmaf2 ? ' Has sido eliminado del IMAF.' : '';
        return 'LESION EN EL CAMP: $injuredWeeks semanas de baja. Combate vs $opp CANCELADO.$extra2';
      }
      advanceWeek();
      return 'LESION EN EL CAMP: Baja médica de $injuredWeeks semanas.';
    }

    // Fatiga muy alta cancela la pelea por riesgo físico (>= 85%)
    if (fatigue >= 85) {
      String opp = scheduledFight!.opponent.name;
      scheduledFight = null; assignedReferee = null;
      advanceWeek();
      return 'CAMP ABORTADO: Fatiga extrema (${fatigue.toInt()}%). Los médicos han retirado tu licencia para la pelea vs $opp.';
    }

    List<String> improved = [];
    for (String key in subSkillKeys.take(3)) {
      int current = currentFighter.subSkills[key] ?? 60;
      // Camp tiene +25% extra de efectividad vs entrenamiento normal
      // Camp da +15% sobre base (antes +20%), techo bajado a 35% (antes 48%)
    int chance = (_subSkillImproveChance(current) * 1.15).toInt().clamp(1, 35);
      if (rng.nextInt(100) < chance) {
        currentFighter.subSkills[key] = (current + 1).clamp(1, 100);
        improved.add(kSubSkillNames[key] ?? key);
      }
    }
    // Mismo derrame por disciplina que en el entrenamiento normal, pero a
    // mejor ritmo (0,6 en vez de 0,5): un camp es trabajo intensivo de la
    // disciplina entera. Sin esto una semana de camp desarrollaba el golpeo
    // MÁS DESPACIO que una sesión suelta, que es justo al revés.
    final Set<String> elegidasCamp = subSkillKeys.take(3).toSet();
    for (final entry in kSubSkillsByCategory.entries) {
      if (!entry.value.any(elegidasCamp.contains)) continue;
      for (final hermana in entry.value) {
        if (elegidasCamp.contains(hermana)) continue;
        final int actual = currentFighter.subSkills[hermana] ?? 60;
        final int prob = (_subSkillImproveChance(actual) * 0.6).round();
        if (prob > 0 && rng.nextInt(100) < prob) {
          currentFighter.subSkills[hermana] = (actual + 1).clamp(1, 100);
        }
      }
    }

    currentFighter.syncStatsFromSubSkills();
    _tryMainStatGrowth(subSkillKeys, rng, campBonus: true);
    trainingSessions++;

    // La fatiga sube un poco más por trabajar más habilidades
    fatigue = (fatigue + 2.5 + (subSkillKeys.length - 1) * 0.8 + Random().nextDouble() * 1.8).clamp(0.0, 100.0);
    advanceWeek();

    if (improved.isNotEmpty) {
      return 'Sesión de camp excelente. Mejoras en: ${improved.join(' + ')}. (Fatiga: ${fatigue.toInt()}%)';
    }
    return 'Sesión de camp intensa sin mejoras visibles. El cuerpo asimila el trabajo. (Fatiga: ${fatigue.toInt()}%)';
  }

  /// Camp semana: invitar sparring partner especializado.
  String conductCampWeekSparring(SparringPartner partner) {
    if (scheduledFight == null) return 'No hay pelea agendada.';
    if (injuredWeeks > 0) return 'Estas lesionado. Solo puedes descansar.';
    if (money < partner.cost) return 'Fondos insuficientes. El sparring cuesta \$${partner.cost}.';

    // Fatiga muy alta cancela la pelea por riesgo físico (>= 85%)
    if (fatigue >= 85) {
      String opp = scheduledFight!.opponent.name;
      scheduledFight = null; assignedReferee = null;
      advanceWeek();
      return 'CAMP ABORTADO: Fatiga extrema (${fatigue.toInt()}%). Los médicos han retirado tu licencia para la pelea vs $opp.';
    }

    // El sparring es lo más peligroso, y cuanto mejor el compañero, peor lo pasas
    Random rng = Random();
    if (rng.nextDouble() * 100 <
        _sessionInjuryRisk(_sparringInjuryBase(partner.qualityLevel))) {
      injuredWeeks = 1 + rng.nextInt(3);
      if (scheduledFight != null && weeksUntilFight() <= injuredWeeks) {
        String opp = scheduledFight!.opponent.name;
        bool wasImmaf3 = !isProfessional;
        scheduledFight = null; assignedReferee = null;
        if (wasImmaf3) _eliminateFromImmafByInjury();
        advanceWeek();
        String extra3 = wasImmaf3 ? ' Has sido eliminado del IMAF.' : '';
        return 'LESION EN SPARRING: $injuredWeeks semanas de baja. Combate vs $opp CANCELADO.$extra3';
      }
      advanceWeek();
      return 'LESION EN SPARRING: Baja médica de $injuredWeeks semanas.';
    }

    money -= partner.cost;
    currentFighter.initSubSkills();

    // ── PROGRESIÓN DEL SPARRING ──────────────────────────────────────────
    // Parte de la MISMA curva que el entrenamiento y la calidad del compañero
    // MULTIPLICA la probabilidad. La fórmula anterior sumaba un fijo
    // (+8 por nivel de calidad) y topaba en 40%, así que daba una tasa plana
    // de ~3,6 puntos por sesión a CUALQUIER nivel: a habilidad 91 rendía 180
    // veces más que entrenar y la curva de dificultad no existía.
    final double qMult = 1.10 + partner.qualityLevel * 0.43; // q1 1,53 … q5 3,25

    // Solo mejoran hasta 3 habilidades por sesión, sorteadas entre las que
    // cubre el compañero. Su abanico da FLEXIBILIDAD (qué puedes mejorar),
    // no más puntos por sesión: antes un compañero de 6 habilidades rendía
    // literalmente el doble que uno de 3 por el mismo tiempo invertido.
    final List<String> pool = List<String>.from(partner.boostedSubSkills)
      ..shuffle(rng);

    List<String> improved = [];
    for (String key in pool.take(3)) {
      int current = currentFighter.subSkills[key] ?? 60;
      int chance = (_subSkillImproveChance(current) * qMult).round().clamp(1, 45);
      // Doble punto: solo el compañero de élite absoluta y solo con un peleador
      // aún por pulir. A nivel alto nadie sube 2 puntos en una sola sesión.
      int gain = (partner.qualityLevel >= 5 && current < 70 && rng.nextInt(100) < 20)
          ? 2 : 1;

      if (rng.nextInt(100) < chance) {
        currentFighter.subSkills[key] = (current + gain).clamp(1, 100);
        improved.add(kSubSkillNames[key] ?? key);
      }
    }
    currentFighter.syncStatsFromSubSkills();
    _tryMainStatGrowth(partner.boostedSubSkills, rng, campBonus: true, sparringBonus: true);
    trainingSessions++;

    // Boost de moral proporcional a la calidad del invitado
    int moraleBoost = partner.qualityLevel * 6;
    currentFighter.morale = (currentFighter.morale + moraleBoost).clamp(0, 100);

    fatigue = (fatigue + 6.0 + Random().nextDouble() * 4.0).clamp(0.0, 100.0); // sparring: 6-10
    advanceWeek();

    if (improved.isNotEmpty) {
      return '${partner.name} — sesion brutal. Mejoras en ${improved.join(', ')}. Moral +$moraleBoost. (Fatiga: ${fatigue.toInt()}%)';
    }
    return '${partner.name} estuvo aqui pero el nivel fue altisimo. Experiencia valiosa. Moral +$moraleBoost.';
  }

  /// Camp semana: descanso activo.
  String conductCampWeekRest() {
    fatigue = (fatigue - 8.6).clamp(0.0, 100.0); // 30÷3.5
    currentFighter.morale = (currentFighter.morale + 8).clamp(0, 100);
    advanceWeek();
    return 'Descanso 2 días. Fatiga baja a ${fatigue.toInt()}%. Moral recuperada.';
  }

  // Legacy kept for compatibility
  String conductTargetedTraining(String focus) => trainSubSkills(
    kSubSkillsByCategory[focus] != null
        ? kSubSkillsByCategory[focus]!.take(2).toList()
        : [kJab, kDerribo],
  );

  // ========================================================================
  // --- ACCIONES DESDE PANTALLA DE INICIO ---
  // Permite que el botón principal de inicio distinga entre modo normal
  // y modo camp (cuando hay pelea agendada), y ejecute la acción correcta
  // sin pasar por pantallas intermedias ni banners de navegación.
  // ========================================================================

  /// true si el jugador está en training camp (hay pelea agendada)
  bool get isInCamp => scheduledFight != null;

  /// Entrena habilidades desde la pantalla de inicio.
  /// Si hay pelea agendada → usa la tasa mejorada del camp (+25%).
  /// Si no hay pelea → entrenamiento normal en gym.
  /// Llama a este método desde el botón "SELECCIONA HABILIDADES EN GYM".
  String trainFromHome(List<String> subSkillKeys) {
    if (isInCamp) {
      return conductCampWeekTrainingMulti(subSkillKeys);
    } else {
      return trainSubSkills(subSkillKeys);
    }
  }

  /// Descansa desde la pantalla de inicio.
  /// Si hay pelea agendada → descanso de camp (recupera 30% fatiga).
  /// Si no → descanso normal (recupera 40% fatiga).
  String restFromHome() {
    if (isInCamp) {
      return conductCampWeekRest();
    } else {
      restFighter();
      return 'Semana de descanso. Fatiga baja a ${fatigue.toInt()}%. Moral recuperada.';
    }
  }

  /// Etiqueta del botón de entrenamiento según el estado actual.
  String get trainButtonLabel =>
      isInCamp ? 'ENTRENAR EN CAMP' : 'SELECCIONA HABILIDADES EN GYM';

  /// Etiqueta del botón de descanso según el estado actual.
  String get restButtonLabel =>
      isInCamp ? 'DESCANSAR (CAMP)' : 'DESCANSAR';
  // ═══════════════════════════════════════════════════════════
  // SISTEMA DE CONTRATOS DE AGENTE
  // ═══════════════════════════════════════════════════════════

  String acceptAgentOffer() {
    if (pendingAgentOffer == null) return 'No hay oferta de agente pendiente.';
    if (agentContract != null) return 'Ya tienes agente. Espera a que expire o rescinde primero.';
    agentContract = AgentContract(
      agent: pendingAgentOffer!.agent,
      monthsRemaining: pendingAgentOffer!.proposedMonths,
      monthsTotal: pendingAgentOffer!.proposedMonths,
    );
    _addSocialNews('${currentFighter.name} ficha por la agencia ${pendingAgentOffer!.agent.name}.');
    pendingAgentOffer = null;
    return '¡Contrato firmado! ${agentContract!.monthsTotal} meses con ${agentContract!.agent.name}.';
  }

  String declineAgentOffer() {
    if (pendingAgentOffer == null) return 'No hay oferta pendiente.';
    final name = pendingAgentOffer!.agent.name;
    pendingAgentOffer = null;
    return 'Oferta de $name rechazada.';
  }

  String fireAgent() {
    if (agentContract == null) return 'No tienes agente actualmente.';
    final name = agentContract!.agent.name;
    agentContract = null;
    _addSocialNews('${currentFighter.name} y $name se separan. Agente libre.');
    return 'Contrato rescindido con $name.';
  }

  void _tickAgentContract() {
    if (agentContract == null) return;
    agentContract!.monthsRemaining--;
    if (agentContract!.monthsRemaining <= 0) {
      _addSocialNews('El contrato de ${currentFighter.name} con ${agentContract!.agent.name} ha expirado.');
      agentContract = null;
      agentRenewalRejected = false; // Reset para próximo agente
    }
  }

  void _checkAgentOffers() {
    final int rep = currentFighter.reputation;
    final rng = Random();
    if (rng.nextInt(100) > 8) return;
    final eligible = availableAgents.where((a) =>
        a.minReputation > 0 && rep >= a.minReputation &&
        (agentContract == null || agentContract!.agent.name != a.name)
    ).toList();
    if (eligible.isEmpty) return;
    eligible.sort((a, b) => b.reputationBonus.compareTo(a.reputationBonus));
    final agent = eligible.first;
    final pitches = [
      '"Tu carrera tiene todo el potencial. Nosotros ponemos el mapa."',
      '"He visto a pocos con tu talento. Juntos llegaremos a la cima."',
      '"Los promotores ya hablan de ti. Yo hago que te llamen."',
      '"Con mi agenda y tu talento, la UFA es solo cuestión de tiempo."',
    ];
    pendingAgentOffer = AgentOffer(
      agent: agent,
      proposedMonths: agent.contractMonths,
      pitch: pitches[rng.nextInt(pitches.length)],
    );
    _addSocialNews('La agencia ${agent.name} contacta a ${currentFighter.name}.');
  }

  // ═══════════════════════════════════════════════════════════
  // SISTEMA DE GIMNASIO PROPIO
  // ═══════════════════════════════════════════════════════════

  static const int playerGymBuildCost = 1000000;

  String buildPlayerGym(String gymName) {
    if (playerGym != null) return 'Ya tienes tu gimnasio: ${playerGym!.name}.';
    if (money < playerGymBuildCost) return 'Necesitas \$$playerGymBuildCost. Tienes \$$money.';
    money -= playerGymBuildCost;
    playerGym = PlayerGym(name: gymName);
    currentGym = null;
    _addSocialNews('¡${currentFighter.name} inaugura ${playerGym!.name}!');
    return '¡${playerGym!.name} abierto! Mejóralo, contrata entrenadores e instala equipamiento.';
  }

  String upgradePlayerGym() {
    if (playerGym == null) return 'No tienes gimnasio propio.';
    if (playerGym!.isMaxLevel) return 'Tu gym ya está al máximo nivel.';
    final cost = playerGym!.upgradeCost!;
    if (money < cost) return 'Necesitas \$$cost. Tienes \$$money.';
    money -= cost;
    playerGym!.level++;
    playerGym!.baseMonthlyMaintenanceCost += 2000 * (playerGym!.level - 1);
    _addSocialNews('${playerGym!.name} sube a Nivel ${playerGym!.level}: ${playerGym!.levelLabel}.');
    return '¡Mejora completada! Tu gym: ${playerGym!.levelLabel}.';
  }

  String hireCoach(Coach coach) {
    if (playerGym == null) return 'Primero construye tu gimnasio.';
    if (playerGym!.coaches.any((c) => c.name == coach.name)) return '${coach.name} ya está en el staff.';
    if (currentFighter.reputation < coach.minReputation)
      return 'Necesitas ${coach.minReputation} de reputación para contratar a ${coach.name}.';
    playerGym!.coaches.add(coach);
    _addSocialNews('${coach.name} se une a ${playerGym!.name} como ${coach.role}.');
    return '${coach.name} contratado.';
  }

  String fireCoach(String coachName) {
    if (playerGym == null) return 'No tienes gimnasio propio.';
    final idx = playerGym!.coaches.indexWhere((c) => c.name == coachName);
    if (idx == -1) return '$coachName no está en tu staff.';
    playerGym!.coaches.removeAt(idx);
    return '$coachName despedido.';
  }

  String installFacility(GymFacility facility) {
    if (playerGym == null) return 'Primero construye tu gimnasio.';
    if (playerGym!.facilities.any((f) => f.name == facility.name)) return '${facility.name} ya instalado.';
    if (money < facility.cost) return 'Necesitas \$${facility.cost}. Tienes \$$money.';
    money -= facility.cost;
    playerGym!.facilities.add(facility);
    return '${facility.icon} ${facility.name} instalado. Mant: \$${facility.monthlyMaintenance}/mes.';
  }

  double get gymRecoveryBonus => playerGym?.effectiveRecoveryBonus ?? 0.0;


  void checkAgentRenewal() {
    if (agentContract == null || pendingAgentRenewalOffer != null) return;
    if (agentContract!.monthsRemaining > 2) return;
    if (agentRenewalRejected) return; // Ya rechazó, no volver a ofrecer
    final agent = agentContract!.agent;
    final wins = currentFighter.wins;
    final winsDesc = wins >= 20 ? 'carrera brillante' : wins >= 10 ? 'trayectoria solida' : 'trabajo constante';
    pendingAgentRenewalOffer = AgentOffer(
      agent: agent,
      proposedMonths: agent.contractMonths,
      pitch: '${agent.name} quiere renovar contigo. Tu $winsDesc habla por si sola. Ofrecen ${agent.contractMonths} meses al ${agent.feePercentage}%.',
    );
  }

  void _simulateNpcRankedFights() {
    final rng = Random();
    for (final league in availableLeagues) {
      if (league.prestige < 20) continue;
      final roster = getLeagueRanking(league);
      if (roster.length < 4) continue;
      if (rng.nextInt(100) >= 15) continue;
      final eligible = roster.where((f) =>
          f.name != currentFighter.name && f.rank >= 1 && f.rank <= 10).toList();
      if (eligible.length < 2) continue;
      eligible.shuffle(rng);
      final fA = eligible[0]; final fB = eligible[1];
      final scoreA = (fA.striking + fA.grappling + fA.cardio) + rng.nextInt(40);
      final scoreB = (fB.striking + fB.grappling + fB.cardio) + rng.nextInt(40);
      final winner = scoreA >= scoreB ? fA : fB;
      final loser  = scoreA >= scoreB ? fB : fA;
      winner.wins++; loser.losses++;
      if (winner.rank > loser.rank && loser.rank > 0) {
        final tmp = winner.rank; winner.rank = loser.rank; loser.rank = tmp;
      } else if (loser.rank <= 5 && winner.rank == 99) {
        winner.rank = (loser.rank + 1).clamp(1, 15);
        loser.rank = (loser.rank + 2).clamp(1, 15);
      }
      if (roster.isNotEmpty) _compactRoster(roster, currentFighter);
    }
  }

  // ========================================================================
  // --- SISTEMA DE LOGROS ---
  // ========================================================================

  static const List<Map<String, dynamic>> achievementDefs = [
    {'id': 'first_blood',    'name': 'Bautismo de Fuego',      'desc': 'Primera victoria profesional.',                      'icon': '🥊'},
    {'id': 'first_ko',       'name': 'KO Artist',              'desc': 'Primer KO o TKO en tu carrera.',                     'icon': '💥'},
    {'id': 'first_sub',      'name': 'Cazador de Sumisiones',  'desc': 'Primera sumisión conseguida.',                       'icon': '🔵'},
    {'id': 'streak_3',       'name': 'En Racha',               'desc': '3 victorias consecutivas.',                          'icon': '🔥'},
    {'id': 'streak_5',       'name': 'Imparable',              'desc': '5 victorias consecutivas.',                          'icon': '⚡'},
    {'id': 'streak_10',      'name': 'Leyenda en Construcción','desc': '10 victorias consecutivas.',                         'icon': '👑'},
    {'id': 'first_belt',     'name': 'Primer Cinturón',        'desc': 'Conquista tu primer título de liga.',                'icon': '🏆'},
    {'id': 'title_defense',  'name': 'Campeón Que Defiende',   'desc': 'Primera defensa exitosa de un título.',              'icon': '🛡️'},
    {'id': 'reach_ufa',      'name': 'Objetivo Cumplido',      'desc': 'Firma un contrato con la UFA.',                      'icon': '🌍'},
    {'id': 'dwcs_winner',    'name': 'Contender',              'desc': 'Gana en la Contender Series.',                       'icon': '⭐'},
    {'id': 'followers_100k', 'name': '100K Seguidores',        'desc': 'Alcanza los 100,000 seguidores en redes.',           'icon': '📱'},
    {'id': 'followers_1m',   'name': 'Millón de Fans',         'desc': 'Alcanza el millón de seguidores.',                   'icon': '🌟'},
    {'id': 'first_sponsor',  'name': 'Primer Patrocinio',      'desc': 'Firma tu primer contrato de patrocinio.',             'icon': '💼'},
    {'id': 'ten_fights',     'name': 'Veterano',               'desc': '10 peleas profesionales disputadas.',                'icon': '🥋'},
    {'id': 'twenty_wins',    'name': 'Señor del Octágono',     'desc': '20 victorias profesionales.',                        'icon': '🎯'},
    {'id': 'comeback',       'name': 'Nunca Te Rindas',        'desc': 'Victoria después de dos derrotas consecutivas.',     'icon': '💪'},
    {'id': 'finish_master',  'name': 'Maestro del Finish',     'desc': '80% o más de victorias por KO o sumisión (mín. 5).','icon': '🎪'},
    {'id': 'amateur_champ',  'name': 'Campeón Amateur',        'desc': 'Gana el Mundial IMAF sin perder.',                  'icon': '🌏'},
    {'id': 'kots_winner',    'name': 'Rey de la Calle',        'desc': 'Gana el torneo K.O.T.S. underground.',              'icon': '🏅'},
    {'id': 'legend',         'name': 'LEYENDA',                'desc': 'Alcanza un Legacy Score superior a 500.',            'icon': '🔱'},
  ];

  void checkAchievements() {
    final f = currentFighter;

    _maybeUnlock('first_blood',   f.wins >= 1);
    _maybeUnlock('first_ko',      f.kos  >= 1);
    _maybeUnlock('first_sub',     f.subs >= 1);
    _maybeUnlock('streak_3',      f.winStreak >= 3);
    _maybeUnlock('streak_5',      f.winStreak >= 5);
    _maybeUnlock('streak_10',     f.winStreak >= 10);
    _maybeUnlock('first_belt',    f.titleWins >= 1);
    _maybeUnlock('title_defense', f.titleDefenses >= 1);
    _maybeUnlock('reach_ufa',
        currentLeague?.acronym == 'UFA' ||
        f.history.any((r) => r.leagueName.contains('UFA')));
    _maybeUnlock('dwcs_winner',   _dwcsCompleted);
    _maybeUnlock('followers_100k',f.socialMediaFollowers >= 100000);
    _maybeUnlock('followers_1m',  f.socialMediaFollowers >= 1000000);
    _maybeUnlock('first_sponsor', activeSponsors.isNotEmpty);
    _maybeUnlock('ten_fights',    f.wins + f.losses + f.draws >= 10);
    _maybeUnlock('twenty_wins',   f.wins >= 20);
    _maybeUnlock('kots_winner',   kotsTrophies >= 1);
    _maybeUnlock('legend',        f.legacyScore >= 500);

    // Finish master: ≥80% finalizaciones con mínimo 5 victorias
    if (f.wins >= 5) {
      final finishRate = (f.kos + f.subs) / f.wins;
      _maybeUnlock('finish_master', finishRate >= 0.8);
    }

    // Comeback: victoria después de 2 derrotas seguidas (lee las 3 últimas peleas)
    if (!unlockedAchievements.contains('comeback') && f.history.length >= 3) {
      final r = f.history;
      if (r[0].result == 'W' && r[1].result == 'L' && r[2].result == 'L') {
        _maybeUnlock('comeback', true);
      }
    }

    // Campeón amateur: ganó las 3 peleas IMMAF
    if (!unlockedAchievements.contains('amateur_champ') && isProfessional) {
      final amateurWins = amateurHistory.where((r) => r.result == 'W').length;
      _maybeUnlock('amateur_champ', amateurWins == 3);
    }
  }

  void _maybeUnlock(String id, bool condition) {
    if (!condition || unlockedAchievements.contains(id)) return;
    unlockedAchievements.add(id);
    final def = achievementDefs.firstWhere((a) => a['id'] == id, orElse: () => {});
    if (def.isNotEmpty) {
      _addSocialNews('🏅 LOGRO: ${def['icon']} ${def['name']} — ${def['desc']}');
    }
  }

  // ========================================================================
  // --- SISTEMA KOTS (TORNEO UNDERGROUND) ---
  // ========================================================================

  void tryGenerateKotsOffer() {
    if (_kotsRound >= 0) return;           // Ya en torneo
    if (pendingEvent != null) return;      // Evento pendiente
    if (scheduledFight != null) return;    // Pelea ya firmada

    final isUFA = currentLeague?.acronym == 'UFA';
    final hasContract = currentLeague != null;
    final rng = Random();

    double chance;
    if (!hasContract)  chance = 0.20;  // 20%/semana libre
    else if (!isUFA)   chance = 0.03;  // 3% en ligas menores
    else               chance = 0.015; // 1.5% en UFC — raro pero ocurre

    if (rng.nextDouble() > chance) return;

    final String riskWarning = isUFA
        ? '\n\n⚠️ ATENCIÓN: La UFA prohíbe explícitamente este tipo de eventos. Si te descubren, podrían cortarte.'
        : hasContract
            ? '\n\nTu promotora actual no lo prohíbe formalmente, pero podría mirarlo con malos ojos.'
            : '';

    pendingEvent = RandomEvent(
      'OFERTA: TORNEO K.O.T.S.',
      'Un promotor underground te contacta para el torneo K.O.T.S. (King of the Streets). '
      'Formato de 4 luchadores: semifinal + final. Las peleas NO contarán en tu récord oficial de MMA, '
      'pero cada combate te hará más duro físicamente.$riskWarning',
      'ENTRAR — El combate me fortalece',
      'DECLINAR',
      (m) {
        m._kotsRound = 0;
        m._kotsUFARisk = isUFA;
        m._kotsPrepareNextFight();
        return 'Entras en el cuadro del K.O.T.S. Semifinal programada.'
            '${isUFA ? " La UFA no puede enterarse." : ""}';
      },
      (m) => 'Declinas el torneo. Nada cambia, pero el promotor no volverá pronto.',
    );
  }

  void _kotsPrepareNextFight() {
    final rng = Random();
    final avg = _playerStatAvg;
    final base = (avg - 5 + rng.nextInt(12)).clamp(42, 82);

    const List<String> kotsNames = [
      'Dario "La Bestia" Moreno', 'Viktor Koval', 'Hamza El-Fassi',
      'Cody "Machete" Walsh', 'Ramón "El Toro" Fierro', 'Luka Dragović',
      'Ezequiel "El Hacha" Vega', 'Dmitri Sorokin', 'Kyle "Chaos" Barrett',
      'Artem Volkov', 'Kwame Asante', 'Björn "Tank" Svensson',
      'Ahmed Al-Rashid', 'Tomás "Bala" Guerrero', 'Oleg Petrenko',
    ];
    final name = kotsNames[rng.nextInt(kotsNames.length)];
    final rival = Fighter(
      name: name, nickname: '', age: 22 + rng.nextInt(12),
      weightClass: currentFighter.weightClass,
      striking:        (base + rng.nextInt(8) - 3).clamp(42, 88),
      grappling:       (base + rng.nextInt(8) - 3).clamp(42, 88),
      submissions:     (base - 5 + rng.nextInt(8)).clamp(38, 82),
      takedownDefense: (base + rng.nextInt(6) - 2).clamp(42, 86),
      power:           (base + 5 + rng.nextInt(8)).clamp(48, 94),
      cardio:          (base - 3 + rng.nextInt(8)).clamp(40, 84),
      chin:            (base + rng.nextInt(8)).clamp(45, 90),
      discipline: 65, injuryProneness: 40,
      fightIq:         (base - 2 + rng.nextInt(6)).clamp(40, 83),
      charisma: 50,
    );

    final roundLabel = _kotsRound == 0 ? 'SEMIFINAL' : 'GRAN FINAL';
    int tWeek = week; int tMonth = month; int tYear = year;
    for (int i = 0; i < (2 + rng.nextInt(2)); i++) {
      tWeek++;
      if (tWeek > 15) { tWeek = 1; tMonth++; if (tMonth > 12) { tMonth = 1; tYear++; } }
    }

    scheduledFight = ScheduledFight(rival, tWeek, tMonth, tYear, 0, isKotsFight: true);
    _addSocialNews('🥊 K.O.T.S. — $roundLabel: ${currentFighter.name} se cruza con $name. Combate underground, sin récord oficial.');
  }

  void resolveKotsFight(bool playerWon, String method) {
    clearWeightCutEffects();
    final rng = Random();

    // Mejoras físicas siempre, aunque pierdas — el combate endurece
    int gainPower = playerWon ? 2 : 1;
    int gainChin  = playerWon ? 1 : 1;
    int gainCardio = 1;
    if (isKoMethod(method) && playerWon)  gainPower++;
    if (method == 'SUB' && playerWon) {
      currentFighter.submissions = (currentFighter.submissions + 2).clamp(1, 99);
    }

    currentFighter.power  = (currentFighter.power  + gainPower).clamp(1, 99);
    currentFighter.chin   = (currentFighter.chin   + gainChin ).clamp(1, 99);
    currentFighter.cardio = (currentFighter.cardio + gainCardio).clamp(1, 99);

    final String resultLine = playerWon
        ? '✅ K.O.T.S.: VICTORIA ($method). +$gainPower Poder, +$gainChin Barbilla, +$gainCardio Cardio.'
        : '💪 K.O.T.S.: Caíste, pero el underground te endureció. +$gainPower Poder, +$gainChin Barbilla, +$gainCardio Cardio.';
    _addSocialNews(resultLine);

    if (_kotsRound == 0) {
      // Semifinal
      if (playerWon) {
        _kotsRound = 1;
        _kotsPrepareNextFight(); // Prepara la Final
      } else {
        // Eliminado en SF — fin del torneo
        _kotsRound = -1;
        scheduledFight = null;
        _addSocialNews('Eliminado en la semifinal del K.O.T.S. Regresa más fuerte la próxima vez.');
      }
    } else {
      // Final
      if (playerWon) {
        kotsTrophies++;
        currentFighter.morale = (currentFighter.morale + 20).clamp(0, 100);
        currentFighter.socialMediaFollowers += 30000 + rng.nextInt(30) * 1000;
        bonusReputation += 5;
        _addSocialNews('🏅 ¡${currentFighter.name} es CAMPEÓN del K.O.T.S.! Un título que no aparece en el récord pero vive en los que lo vieron.');
        checkAchievements(); // Para desbloquear kots_winner
      } else {
        _addSocialNews('${currentFighter.name} cae en la final del K.O.T.S. Llegó lejos. Cada golpe fue una lección.');
      }
      _kotsRound = -1;
      scheduledFight = null;

      // Riesgo si estaba en UFA
      if (_kotsUFARisk) {
        _kotsUFARisk = false;
        if (rng.nextInt(100) < 35) {
          pendingEvent = RandomEvent(
            'LA UFA SE ENTERA DEL KOTS',
            'Un periodista ha filtrado fotos de ${currentFighter.name} en el torneo K.O.T.S. '
            'La UFA reacciona: "Tenemos una cláusula explícita al respecto." '
            'La decisión final depende de cómo lo manejes.',
            'Pedir disculpas públicamente',
            'Defender tu derecho a competir',
            (m) {
              m.promoterSatisfaction = (m.promoterSatisfaction - 25).clamp(0, 100);
              m._addSocialNews('⚠️ ${m.currentFighter.name} pide disculpas a la UFA. Aceptan la explicación... esta vez. Promoter Satisfaction -25.');
              return 'Conservas el contrato · -25 de satisfacción de la promotora';
            },
            (m) {
              if (Random().nextInt(100) < 50) {
                m.currentLeague = null;
                m.fightsLeftOnContract = 0;
                m._addSocialNews('❌ La UFA corta a ${m.currentFighter.name}. "Las reglas son las reglas y no hacemos excepciones."');
              } else {
                m.promoterSatisfaction = (m.promoterSatisfaction - 15).clamp(0, 100);
                m._addSocialNews('La UFA decide no actuar... por ahora. Promoter Satisfaction -15. Cuidado.');
                return 'Te la juegas y sale bien: sigues en la UFA · '
                    '-15 de satisfacción de la promotora';
              }
              return 'La UFA te corta. Te quedas sin contrato.';
            },
          );
        }
      }
    }
  }

  // ========================================================================
  // --- RATING DE PRENSA ---
  // ========================================================================

  void updatePressRating(bool won, String method, {bool isTitleFight = false, bool isRival = false}) {
    int delta = 0;
    if (won) {
      if (isFinishMethod(method)) delta = 5;
      else delta = -1; // Decisiones aburren a la prensa
    } else {
      delta = -5;
    }
    if (isTitleFight) delta += 3;
    if (isRival)      delta += 2;
    if (currentFighter.winStreak >= 5) delta += 2;

    final prevRating = pressRating;
    pressRating = (pressRating + delta).clamp(0, 100);

    // Hitos de prensa
    if (pressRating >= 70 && prevRating < 70) {
      _addSocialNews('📰 ${currentFighter.name} alcanza nivel ESTRELLA en los medios (${pressRating}). La prensa grande ya habla de él.');
    } else if (pressRating >= 90 && prevRating < 90) {
      _addSocialNews('📺 Nivel ÉLITE de prensa (${pressRating}): ${currentFighter.name} es portada en todos los medios del deporte de combate.');
    }
  }

  // ========================================================================
  // --- RIVALIDADES: INTENSIDAD Y REMATCH ---
  // ========================================================================

  /// Registra una pelea contra un rival y devuelve el bonus de bolsa (0–25%)
  int rivalMatchPurseBonus(Fighter opponent) {
    if (!rivals.contains(opponent.name)) return 0;
    final fights = rivalryFights[opponent.name] ?? 0;
    if (fights >= 2) return 25; // Trilogía: +25%
    if (fights >= 1) return 15; // Rematch:   +15%
    return 0;
  }

  void recordRivalryFight(Fighter opponent) {
    rivalryFights[opponent.name] = (rivalryFights[opponent.name] ?? 0) + 1;
    final count = rivalryFights[opponent.name]!;
    if (count == 2) {
      _addSocialNews('🔁 REMATCH confirmado: ${currentFighter.name} vs ${opponent.name}. La prensa enloquece.');
    } else if (count >= 3) {
      _addSocialNews('⚔️ TRILOGÍA: ${currentFighter.name} vs ${opponent.name} por tercera vez. Historia del deporte.');
    }
  }
}
// ========================================================================
// --- RESUMEN DE CARRERA (PANTALLA DE RETIRADA) ---
// Se construye una sola vez al retirarse. Es una foto inmutable: la pantalla
// de legado no debe depender de un Manager que ya no avanza.
// ========================================================================
class CareerSummary {
  final String nombre;
  final String apodo;
  final int edadRetiro;
  final int anosCarrera;
  final int wins;
  final int losses;
  final int draws;
  final int kos;
  final int subs;
  final String amateur;
  final int titulos;
  final int defensas;
  final List<String> ligas;
  final String ligaFinal;
  final int legacyScore;
  final String legacyRank;
  final int tasaFinalizacion;
  final int peleasTotales;
  final FightRecord? mejorVictoria;
  final int logros;
  final String motivo;
  final int dineroFinal;

  const CareerSummary({
    required this.nombre,
    required this.apodo,
    required this.edadRetiro,
    required this.anosCarrera,
    required this.wins,
    required this.losses,
    required this.draws,
    required this.kos,
    required this.subs,
    required this.amateur,
    required this.titulos,
    required this.defensas,
    required this.ligas,
    required this.ligaFinal,
    required this.legacyScore,
    required this.legacyRank,
    required this.tasaFinalizacion,
    required this.peleasTotales,
    required this.mejorVictoria,
    required this.logros,
    required this.motivo,
    required this.dineroFinal,
  });

  String get record => draws > 0 ? '$wins-$losses-$draws' : '$wins-$losses';

  /// Veredicto de una línea sobre la carrera. Combina lo que de verdad pesa en
  /// MMA: cinturones por encima de todo, luego el legado acumulado.
  String get veredicto {
    if (titulos >= 2 && defensas >= 3) {
      return 'Uno de los grandes de todos los tiempos.';
    }
    if (titulos >= 1 && defensas >= 3) return 'Un campeón que reinó de verdad.';
    if (titulos >= 1) return 'Campeón del mundo. Nadie te lo quita.';
    if (legacyScore >= 200) return 'Estrella del deporte, sin la corona.';
    if (legacyScore >= 100) return 'Contendiente respetado. Te quedaste cerca.';
    if (wins >= losses && peleasTotales >= 10) {
      return 'Una carrera digna, de las que sostienen el deporte.';
    }
    if (peleasTotales < 5) return 'Una carrera que apenas llegó a empezar.';
    return 'El MMA es duro. No todo el mundo llega.';
  }
}

/// Lo que la UI necesita saber de una pelea ya resuelta para poder avisar al
/// jugador. El resto de consecuencias ya están aplicadas en el `Manager`.
class FightSettlement {
  final int ppvBonus;
  final bool perkUnlocked;
  final String? breakthroughNotice;

  const FightSettlement({
    required this.ppvBonus,
    required this.perkUnlocked,
    this.breakthroughNotice,
  });
}
