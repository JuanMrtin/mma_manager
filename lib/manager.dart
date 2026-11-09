import 'fighter.dart';
import 'premios.dart';
import 'rueda_prensa.dart';
import 'gym.dart';
import 'league.dart';
import 'agent.dart'; 
import 'shop.dart'; 
import 'random_events.dart';
import 'world_sim.dart';
import 'nombres_reales.dart';
import 'peso.dart';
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

  /// La categoría de una pelea de una noche en otro peso; null, la tuya.
  String? peso;
  FightOffer(this.opponent, this.targetWeek, this.targetMonth, this.targetYear, this.purse, {this.peso});
}

class ScheduledFight {
  Fighter opponent;
  int targetWeek;
  int targetMonth;
  int targetYear;
  int basePurse;
  bool isKotsFight; // true = pelea underground KOTS, sin impacto en récord oficial

  /// La categoría de una pelea de una noche en otro peso; null, la tuya.
  String? peso;

  /// Pelea a peso pactado: kilos por encima del límite. Nunca es por el título.
  double kilosPactados = 0;
  ScheduledFight(this.opponent, this.targetWeek, this.targetMonth, this.targetYear, this.basePurse,
      {this.isKotsFight = false, this.peso});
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

  /// Ligas que te cortaron, y cuántas victorias seguidas en otra parte hacen
  /// falta para que te vuelvan a llamar. Se guarda en la partida.
  Map<String, int> rachaParaVolver = {};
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

  /// Todos los reinados de cada división, del primero al último.
  final Map<String, List<Reinado>> historiaTitulos = {};

  /// Los premios anuales que ha ganado el jugador.
  List<PremioGanado> palmares = [];

  /// La gala que toca enseñar. No se guarda: los premios ya están anotados.
  GalaAnual? galaPendiente;
  // Semanas desde el último title fight simulado por liga
  final Map<String, int> _weeksSinceLastTitleFight = {};
  Map<String, int> get relojTitulos => _weeksSinceLastTitleFight;

  // ── EL MUNDO ──
  /// Año en el que está escrita la base de datos.
  static const int kAnoBaseMundo = 2026;

  /// Tamaño que el mercado intenta mantener en cada división.
  Map<String, int> objetivosMundo = {};

  /// Nivel de cada división al nacer el mundo: las promesas se miden contra él
  /// para que las ligas no pierdan nivel año tras año.
  Map<String, double> nivelesMundo = {};

  /// Los que se han ido, para que el mundo tenga memoria.
  final List<LeyendaRetirada> leyendasRetiradas = [];

  // ── CUENTAS ──
  /// Lo que ha entrado y salido este año y el anterior, por concepto. Lo enseña
  /// el banco: el jugador tiene que poder ver de dónde sale su dinero, y las
  /// pruebas de economía miden con esto.
  Map<String, int> cuentasDelAno = {};
  Map<String, int> cuentasAnoPasado = {};

  /// Mueve dinero y lo apunta en las cuentas: positivo entra, negativo sale.
  void apuntar(String concepto, int cantidad) {
    if (cantidad == 0) return;
    money += cantidad;
    cuentasDelAno[concepto] = (cuentasDelAno[concepto] ?? 0) + cantidad;
  }

  bool get tieneMundo => _globalFighters.isNotEmpty;
  List<Fighter> get mundo => _globalFighters;

  /// El peleador del mundo con ese nombre: el rival firmado es una copia y su
  /// historial se queda en el día que se firmó.
  Fighter? delMundo(String nombre) {
    for (final f in _globalFighters) {
      if (f.name == nombre) return f;
    }
    return null;
  }

  /// Guardar el mundo entero cuesta unos 550 KB con el historial de cada
  /// peleador: se hace al cambiar algo gordo
  /// y, si no, una vez al mes de juego. Los campeones van en la partida.
  bool _mundoForzado = true;
  int _avancesSinGuardarMundo = 0;
  bool get tocaGuardarMundo =>
      tieneMundo && (_mundoForzado || _avancesSinGuardarMundo >= 15);
  void marcarMundoGuardado() {
    _mundoForzado = false;
    _avancesSinGuardarMundo = 0;
  }

  /// Para el próximo guardado escribe también el mundo, toque o no.
  void pedirGuardadoDelMundo() => _mundoForzado = true;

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
  /// El plan de dieta del campamento (ver peso.dart).
  RitmoDeCorte ritmoDeCorte = RitmoDeCorte.normal;

  /// El pesaje de la pelea que viene, una vez hecho.
  Pesaje? pesaje;

  /// Lo que has pesado cada dos días, lo último al final.
  List<double> pesoReciente = [];

  /// Pesos fallados y hospitales recientes: se olvida uno al año. Con dos, la
  /// promotora te sube de categoría.
  int fallosDePeso = 0;

  /// La promotora te sube de categoría al acabar la pelea que viene.
  bool subidaObligada = false;

  /// El ritmo de la dieta del último día, en % por semana.
  double _ritmoDeDieta = 0;

  /// El último día se entrenó: el músculo crece.
  bool _sesionDeFuerza = false;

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
    _leagueRosters.clear();
    if (objetivosMundo.isEmpty) {
      objetivosMundo = objetivosDeDivision(fighters);
    }
    if (nivelesMundo.isEmpty) {
      nivelesMundo = nivelesDeDivision(fighters);
    }
    // Los rosters se construyen lazily en _getFightersForLeague
  }

  /// Lleva cada división a su plantilla mínima ([kPlantillaMinima]): al crear
  /// una carrera, y al cargar una partida de cuando el mínimo era 18.
  void rellenarPlantillas() {
    bool cambia = false;
    objetivosMundo = objetivosMundo.map((k, v) {
      final int minimo = minimoDePlantilla(k);
      if (v < minimo) cambia = true;
      return MapEntry(k, max(v, minimo));
    });
    final int n = rellenarPlantillasDelMundo(_globalFighters, objetivosMundo, Random(),
        nivelesBase: nivelesMundo.isEmpty ? null : nivelesMundo);
    if (n > 0 || cambia) {
      _leagueRosters.clear();
      _mundoForzado = true;
    }
  }

  /// Un año del mundo: quién se retira, quién sube y quién llega nuevo.
  /// El año del mundo que se acaba de cerrar. Se llama ya en enero del
  /// siguiente: sus peleas llevan la fecha de [anoCerrado], no la de ahora
  /// (salían peleas de "septiembre de 2028" en febrero de 2028).
  void _tickMundoAnual({int? anoCerrado}) {
    if (_globalFighters.isEmpty) return;
    if (objetivosMundo.isEmpty) {
      objetivosMundo = objetivosDeDivision(_globalFighters);
    }
    if (nivelesMundo.isEmpty) {
      nivelesMundo = nivelesDeDivision(_globalFighters);
    }
    final balance = simularAno(
      mundo: _globalFighters,
      objetivos: objetivosMundo,
      intocables: {
        currentFighter.name,
        if (scheduledFight != null) scheduledFight!.opponent.name,
        if (currentOffer != null) currentOffer!.opponent.name,
      },
      yaRegistradosFuera: {currentFighter.name},
      rng: _rng,
      ligaJugador: _ligaDelJugador?.acronym,
      pesoJugador: currentFighter.weightClass,
      rangoJugador: currentFighter.rank,
      nivelesBase: nivelesMundo,
      ano: anoCerrado ?? year - 1,
    );
    // Los rosters en memoria quedan viejos: se reconstruyen al pedirlos.
    _leagueRosters.clear();
    _mundoForzado = true;
    _contarElAno(balance);
  }

  /// Convierte el año del mundo en noticias. Solo lo que le importa al jugador:
  /// su división y los grandes nombres. Lo demás pasa de fondo.
  void _contarElAno(BalanceAnual balance) {
    final peso = currentFighter.weightClass;
    int contados = 0;

    final retirados = List<Fighter>.from(balance.retirados)
      ..sort((a, b) => a.rank.compareTo(b.rank));
    for (final f in retirados) {
      final bool notable = f.rank <= 15 && f.wins >= 8;
      if (notable) {
        final String? a = ligaDeEtiqueta(f.leagueTag);
        final liga = availableLeagues.where((l) => l.acronym == a);
        leyendasRetiradas.insert(0, LeyendaRetirada(
          f.name, '${f.wins}-${f.losses}-${f.draws}', f.age, year,
          liga.isNotEmpty ? liga.first.name : '', f.rank == 0,
        ));
      }
      if (notable && f.weightClass == peso && contados < 3) {
        _addSocialNews('${f.name} cuelga los guantes a los ${f.age} años con '
            'un récord de ${f.wins}-${f.losses}. Se acaba una era en la división.');
        contados++;
      }
    }
    if (leyendasRetiradas.length > 300) {
      leyendasRetiradas.removeRange(300, leyendasRetiradas.length);
    }

    for (final f in balance.fichados) {
      final liga = balance.destinos[f];
      if (liga?.acronym == 'UFA' && f.weightClass == peso && contados < 5) {
        _addSocialNews('${f.name}, ${f.age} años, ficha por la UFA. '
            'Llega a tu división con ${f.wins}-${f.losses}.');
        contados++;
      }
    }

    final joyas = balance.debutantes
        .where((f) => f.talent >= 85 && f.weightClass == peso)
        .toList();
    if (joyas.isNotEmpty) {
      final f = joyas.first;
      _addSocialNews('Todos hablan de ${f.name}: ${f.age} años, '
          '${f.wins}-${f.losses} y un techo que asusta. Apunta el nombre.');
    }
  }

  /// Una partida anterior a este sistema no tiene mundo guardado: al cargarla
  /// se genera de cero, así que se le pasan los años que lleva jugados.
  void ponerMundoAlDia() {
    for (int a = kAnoBaseMundo; a < year; a++) {
      _tickMundoAnual(anoCerrado: a);
    }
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
        // Sin cinturón no hay campeón, aunque la base traiga un rango 0.
        if (f.rank == 0 && !ligaTieneTitulo(league)) f.rank = 1;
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
              final filler = _makeLeagueFighter(wc, league, rngFill);
              _globalFighters.add(filler);
              roster.add(filler);
            }
          }
          if (roster.length >= 2) {
            roster.sort((a, b) {
              final sA = a.striking + a.grappling + a.cardio + a.power + a.chin + a.fightIq;
              final sB = b.striking + b.grappling + b.cardio + b.power + b.chin + b.fightIq;
              return sB.compareTo(sA); // mejor primero
            });
            for (int i = 0; i < roster.length; i++) {
              if (i == 0) {
                roster[i].rank = 0;  // campeón
              } else if (i <= 15) roster[i].rank = i;  // top 15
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
            _globalFighters.add(filler);
            roster.add(filler);
            toRank.add(filler);
          }
        }

        for (int i = 0; i < toRank.length; i++) {
          toRank[i].rank = i + 1; // 1-15
        }

        // Si no hay campeón explícito (rank=0), promover al #1. Solo donde
        // hay cinturón: en una liga sin título el #1 sigue siendo el #1.
        if (ligaTieneTitulo(league) && !roster.any((f) => f.rank == 0) && toRank.isNotEmpty) {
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
    final List<String> tags =
        kEtiquetasPorLiga[league.acronym] ?? [league.acronym];

    final List<Fighter> tagged = _globalFighters
        .where((f) =>
            f.weightClass == weightClass && tags.contains(f.leagueTag))
        .toList();

    if (tagged.isNotEmpty) return tagged;

    // Fallback procedural si la liga no tiene datos en la DB
    final rngLocal = Random(league.acronym.hashCode ^ weightClass.hashCode);
    final generados =
        List.generate(10, (_) => _makeLeagueFighter(weightClass, league, rngLocal));
    _globalFighters.addAll(generados);
    return generados;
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

    final nicks = _nicksByRegion(league.region);

    int wins   = rng.nextInt((base ~/ 10) + 4);
    int losses = rng.nextInt(wins + 2);
    int kos    = rng.nextInt((wins ~/ 2) + 1);
    int subs   = rng.nextInt((wins ~/ 2) + 1);
    if (kos + subs > wins) { kos = wins ~/ 2; subs = 0; }

    final int lo = (base - 4).clamp(33, 95);
    final int hi = (base + 8).clamp(38, 99);

    // Cada nombre es único: el juego identifica a los peleadores por nombre, y
    // las doce opciones fijas que había por región acababan repitiéndose.
    return Fighter(
      name: generarNombre(league.region, rng,
          {..._globalFighters.map((f) => f.name), currentFighter.name}),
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
      ..leagueTag = etiquetaPrincipal(league.acronym)
      ..wins   = wins
      ..losses = losses
      ..kos    = kos
      ..subs   = subs;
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
    _avancesSinGuardarMundo++;
    socialFeed.removeWhere((p) => !p.isPlayer &&
        p.content.contains(currentFighter.name) &&
        (currentAbsWeek - p.createdAtAdvance) > 14);
    
    if (injuredWeeks > 0) injuredWeeks--;

    // Sin contrato no se es campeón de nada: el título quedó en la liga.
    if (currentLeague == null &&
        currentFighter.rank == 0 &&
        currentLeagueOffer?.isRenewal != true) {
      _soltarCoronas();
      currentFighter.rank = 99;
    }

    _tickChronicCooldowns();

    final natRec = 1.0 + Random().nextDouble() * 1.5;
    fatigue = (fatigue - natRec).clamp(0.0, 100.0);

    _pesoDelDia();

    // 15 avances × 2 días = 30 días = 1 mes
    if (week > 15) {
      week = 1;
      month++;
      anunciosEsteMes = 0;
      
      // Pagos mensuales: siempre se aplican independientemente del saldo
      if (currentGym != null) apuntar('Gimnasio', -currentGym!.monthlyCost);
      if (playerGym != null) apuntar('Gimnasio', -playerGym!.totalMonthlyCost);
      if (currentStaff.monthlyCost > 0) apuntar('Equipo', -currentStaff.monthlyCost);
      
      // Coste de vida (escalonado y más realista)
      int lifestyleCost = 300;
      if (money > 100000) {
        lifestyleCost = 4000;
      } else if (money > 50000)  lifestyleCost = 1500;
      else if (money > 10000)  lifestyleCost = 700;
      apuntar('Coste de vida', -lifestyleCost);
      
      // Ingresos de todos los patrocinadores activos (escalan con reputación)
      apuntar('Patrocinios', totalSponsorIncome);

      // ── ACADEMIA MMA — ingresos pasivos ──
      if (academyLevel > 0) {
        final int academyIncome = [0, 800, 2000, 4500][academyLevel];
        apuntar('Academia', academyIncome);
      }

      // ── INVERSIONES — cada mes ──
      _tickInvestments();

      // ── DIETA — coste mensual adicional ──
      if (currentDiet.monthlyCost > 0) apuntar('Dieta', -currentDiet.monthlyCost);

      // ── ESTILO DE VIDA — efectos ──
      _applyLifestyleEffects();

      // ── CLEARANCE MÉDICO — countdown ──
      if (medicalClearanceWeeksLeft > 0) medicalClearanceWeeksLeft--;

      // ── TICK DE TODOS LOS CONTRATOS DE PATROCINIO ──
      _tickAllSponsorContracts();

      // ── LÍMITE DE DEUDA: no se puede caer por debajo de -5.000€ ──
      // Si llegás a ese punto la promotora no te ofrece peleas hasta que pagues.
      if (money < -5000) money = -5000;

      // Envejecimiento y declive
      if (month == 6 || month == 12) {
        currentFighter.applyAgeDecline();
        _musculoConLosAnos();
      }
      if (month > 12) {
        final int anoCerrado = year;
        month = 1;
        year++;
        cuentasAnoPasado = cuentasDelAno;
        cuentasDelAno = {};
        currentFighter.age++;
        _olvidarCortes();
        _tickMundoAnual(anoCerrado: anoCerrado);
        _prepararGala(anoCerrado);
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

    // Los últimos días antes de la pelea son del pesaje: salió una charla en un
    // colegio el mismo día del combate.
    final bool semanaDePelea = scheduledFight != null && weeksUntilFight() <= 2;
    if (pendingEvent == null &&
        injuredWeeks == 0 &&
        _eventCooldown == 0 &&
        !semanaDePelea &&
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
    if (pendingEvent == null && _eventCooldown == 0 && pendingSponsorOffer == null) {
      final int myRep = repComercial;
      int sponsorChance = (myRep / 15).clamp(2, 12).toInt();
      if (activeSponsors.isNotEmpty && myRep < 40) sponsorChance = 0;
      if (activeSponsors.length >= 2 && myRep < 80) sponsorChance = 0;
      // Con los tres huecos llenos no se buscaba nada, y una estrella se
      // quedaba atada 36 meses a los contratos de cuando no era nadie.
      if (activeSponsors.length >= maxSponsorSlots) {
        sponsorChance = myRep >= 60 ? 6 : 0;
      }
      if (sponsorChance > 0 && Random().nextInt(100) < sponsorChance) _tryGenerateSponsorOffer();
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

      if (scheduledFight == null && currentOffer == null && pendingEvent == null) {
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
    else if (currentLeague != null && fightsLeftOnContract > 0 && scheduledFight == null &&
        currentOffer == null && pendingEvent == null) {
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
      _aplicarSecuelas(record.method);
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

  /// Cada mes: o se hunde (y recuperas lo que queda), o paga su renta; al
  /// terminar vuelve el capital.
  void _tickInvestments() {
    final rng2 = Random();
    for (int i = activeInvestments.length - 1; i >= 0; i--) {
      final inv = activeInvestments[i];
      if (inv.hasLost) {
        activeInvestments.removeAt(i);
        continue;
      }
      if (rng2.nextInt(100) < inv.riesgoMensual) {
        final int recuperado = (inv.amountInvested * (1 - inv.perdidaSiSeHunde)).round();
        apuntar('Inversiones', recuperado);
        _addSocialNews('La inversión de ${currentFighter.name} en "${inv.name}" se ha hundido: '
            'recupera \$$recuperado de los \$${inv.amountInvested} que puso.');
        activeInvestments.removeAt(i);
        continue;
      }
      apuntar('Inversiones', inv.monthlyReturn);
      inv.monthsLeft--;
      if (inv.monthsLeft <= 0) {
        apuntar('Inversiones', inv.amountInvested);
        _addSocialNews('Inversión "${inv.name}" completada: vuelven los \$${inv.amountInvested} invertidos.');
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

  // ── PESO ──
  // El cuerpo del jugador (ver peso.dart). Cada dos días el músculo crece o se
  // pierde y la grasa va hacia su punto, o baja con la dieta del campamento
  // hacia el peso con el que se quiere llegar a la semana de pelea. Antes era
  // un número que la dieta movía dos kilos al mes.

  /// El peso de hoy, en kilos. Una carrera nueva, o una partida de antes,
  /// recibe aquí su cuerpo.
  double get pesoNatural {
    final f = currentFighter;
    if (f.currentWeightKg <= 0 || f.masaMagraKg <= 0) _hacerCuerpo();
    return f.currentWeightKg;
  }

  /// El músculo (masa magra), en kilos.
  double get masaMagra {
    pesoNatural;
    return currentFighter.masaMagraKg;
  }

  /// La grasa, de 0 a 1.
  double get grasa => grasaDe(pesoNatural, masaMagra);

  void _hacerCuerpo() {
    final f = currentFighter;
    final double tipica = masaMagraTipica(f.weightClass);
    if (f.currentWeightKg > 0) {
      // Una partida de antes: el músculo sale de lo que pesaba.
      f.masaMagraKg = (f.currentWeightKg * (1 - kGrasaDeCalle)).clamp(tipica * 0.92, tipica * 1.06);
      f.currentWeightKg = f.currentWeightKg
          .clamp(pesoConGrasa(f.masaMagraKg, kGrasaMinima), pesoConGrasa(f.masaMagraKg, 0.24));
    } else {
      f.masaMagraKg = tipica * (0.96 + Random().nextDouble() * 0.08);
      f.currentWeightKg = pesoConGrasa(f.masaMagraKg, kGrasaDeCalle);
    }
    if (f.techoMagraKg < f.masaMagraKg) f.techoMagraKg = f.masaMagraKg * 1.12;
  }

  /// Lo que se cumple la dieta del campamento: la disciplina y el nutricionista.
  double get adherenciaALaDieta =>
      (0.65 + currentFighter.discipline * 0.0035 + _ayudaConElPeso * 0.25).clamp(0.6, 1.0);

  /// Lo que ayudan con el peso el nutricionista y las instalaciones, de 0 a 0,75.
  double get _ayudaConElPeso =>
      (currentStaff.weightCutBonus + (playerGym?.effectiveWeightCutBonus ?? 0.0)).clamp(0.0, 0.75);

  /// La categoría en la que se pesa la próxima pelea: la tuya, o la de al lado
  /// si es una pelea de una noche en otro peso.
  String get pesoDeLaPelea => scheduledFight?.peso ?? currentFighter.weightClass;
  bool get peleaEnOtroPeso => pesoDeLaPelea != currentFighter.weightClass;

  /// El límite del pesaje de la próxima pelea: el de la categoría, o más si es
  /// a peso pactado.
  double get limiteDeLaPelea => limiteKg(pesoDeLaPelea) + (scheduledFight?.kilosPactados ?? 0);

  /// Con cuánto quiere el plan llegar a la semana de pelea en [peso] (o en la
  /// próxima pelea): unos kilos por encima del límite, que se sacan en agua los
  /// últimos días.
  double objetivoDeSemana([String? peso]) {
    final String p = peso ?? pesoDeLaPelea;
    final double lim = peso == null ? limiteDeLaPelea : limiteKg(p);
    return esPesoPesado(p) ? lim : lim * factorDeLlegada(ritmoDeCorte);
  }

  /// Kilos por encima del plan con los que llegarías a la semana de pelea.
  double get kilosDeMas => scheduledFight == null ? 0 : llegadaPrevista() - objetivoDeSemana();

  /// Una semana de dieta de choque: dos kilos menos, y medio de ellos es
  /// músculo. Devuelve lo que pesas ahora.
  String dietaDeChoque() {
    pesoNatural;
    final f = currentFighter;
    f.masaMagraKg -= 0.5;
    f.currentWeightKg = max(f.currentWeightKg - 2.0, pesoConGrasa(f.masaMagraKg, kGrasaMinima));
    _apuntarPeso(f.currentWeightKg);
    return kg(f.currentWeightKg);
  }

  /// La pelea firmada pasa a peso pactado: [kilos] por encima del límite.
  void pactarPeso(double kilos) => scheduledFight?.kilosPactados = kilos;

  /// La pelea firmada es por el título: en el pesaje no hay margen.
  bool get pesajeDeTitulo {
    final Fighter? r = scheduledFight?.opponent;
    return r != null && isProfessional && scheduledFight?.isKotsFight != true && esPeleaPorTitulo(r);
  }

  /// El margen del pesaje de la próxima pelea: medio kilo, o nada si es por el
  /// título.
  double get toleranciaDeLaPelea => pesajeDeTitulo ? 0 : kToleranciaKg;

  /// El agua que tendrías que sacar llegando con [llegada] kilos al pesaje de
  /// la próxima pelea (o de una en [peso], sin título), en % del peso.
  double aguaParaLlegada(double llegada, [String? peso]) => porcentajeDeCorte(
      llegada, (peso == null ? limiteDeLaPelea + toleranciaDeLaPelea : limiteKg(peso) + kToleranciaKg) - 0.1);

  /// El agua que te toca sacar hoy para la próxima pelea, en % de tu peso.
  double get corteNecesario => aguaParaLlegada(pesoNatural);

  /// El agua que tendrías que sacar en la pelea de [oferta] llegando con
  /// [llegada] kilos. Si es por el título, sin margen.
  double aguaParaOferta(FightOffer oferta, double llegada) {
    final League? liga = _ligaDelJugador;
    final bool titulo = oferta.peso == null &&
        isProfessional &&
        liga != null &&
        ligaTieneTitulo(liga) &&
        (currentFighter.rank == 0 || oferta.opponent.rank == 0);
    return porcentajeDeCorte(
        llegada, limiteKg(oferta.peso ?? currentFighter.weightClass) + (titulo ? 0 : kToleranciaKg) - 0.1);
  }

  /// Avances (de dos días) hasta una fecha del calendario.
  int avancesHasta(int semana, int mes, int ano) =>
      (semana + mes * 15 + ano * 180) - (week + month * 15 + year * 180);

  /// Con cuánto llegarías a la semana de pelea si faltan [avances] y te pesas
  /// en [peso], siguiendo el plan de dieta. Sin azar: es lo que se enseña antes.
  double llegadaPrevista({int? avances, String? peso}) {
    final int n = avances ?? (scheduledFight == null ? 0 : weeksUntilFight());
    final double objetivo = objetivoDeSemana(peso);
    double w = pesoNatural, m = masaMagra;
    for (int i = n - 1; i >= 1; i--) {
      final d = diaDeDieta(
          peso: w, magra: m, objetivo: objetivo, avancesQuedan: i,
          ritmo: ritmoDeCorte, adherencia: adherenciaALaDieta);
      w = d.peso;
      m = d.magra;
    }
    return w;
  }

  /// Dos días del cuerpo. Corre en cada avance.
  void _pesoDelDia() {
    final f = currentFighter;
    final double antesMagra = masaMagra;
    double w = pesoNatural;
    double m = antesMagra;
    final int quedan = scheduledFight == null ? 0 : weeksUntilFight();
    final double objetivo = objetivoDeSemana();
    final bool aDieta = quedan > 0 && w > objetivo + 0.05;
    final bool entreno = _sesionDeFuerza;
    _sesionDeFuerza = false;
    _ritmoDeDieta = 0;

    // El músculo: crece entrenando y comiendo, se pierde parado.
    if (injuredWeeks > 0) {
      m -= 0.008;
    } else if (entreno) {
      m = min(f.techoMagraKg, m + musculoPorSesion(currentDiet, f.age, aDieta: aDieta));
    }

    if (aDieta) {
      final d = diaDeDieta(
          peso: w + (m - antesMagra), magra: m, objetivo: objetivo, avancesQuedan: quedan,
          ritmo: ritmoDeCorte, adherencia: adherenciaALaDieta);
      w = d.peso;
      m = d.magra;
      _ritmoDeDieta = d.ritmo;
      // A dieta deprisa se acaba el día más cansado.
      if (d.ritmo > 0.8) fatigue = (fatigue + (d.ritmo - 0.8) * 2.0).clamp(0.0, 100.0);
    } else {
      w += m - antesMagra;
      // Sin dieta, la grasa va hacia su punto: deprisa hacia arriba (después de
      // una pelea se come de todo), despacio hacia abajo.
      double fondo = pesoConGrasa(m, grasaDeFondo(
          dieta: currentDiet, vida: lifestyle, disciplina: f.discipline,
          edad: f.age, lesionado: injuredWeeks > 0));
      // En el campamento no se engorda por encima de donde hay que llegar.
      if (quedan > 0) fondo = min(fondo, max(w, objetivo));
      w += ((fondo - w) * 0.08).clamp(-w * 0.0025, 0.20);
    }
    f.masaMagraKg = m;
    f.currentWeightKg = w.clamp(pesoConGrasa(m, kGrasaMinima), pesoConGrasa(m, 0.30));
    _apuntarPeso(f.currentWeightKg);
  }

  void _apuntarPeso(double kilos) {
    pesoReciente.add(double.parse(kilos.toStringAsFixed(1)));
    if (pesoReciente.length > 60) pesoReciente.removeRange(0, pesoReciente.length - 60);
  }

  /// Pasados los 33 se pierde algo de músculo cada medio año.
  void _musculoConLosAnos() {
    final f = currentFighter;
    if (f.age < 33) return;
    pesoNatural;
    f.masaMagraKg -= 0.15;
    f.currentWeightKg -= 0.15;
  }

  /// Cada año se olvidan un peso fallado y un corte extremo.
  void _olvidarCortes() {
    if (fallosDePeso > 0) fallosDePeso--;
    if (currentFighter.cortesExtremos > 0) currentFighter.cortesExtremos--;
  }

  /// Entrenar a dieta cuesta: deprisa, o con poca grasa ya en pleno
  /// campamento, la sesión rinde menos.
  double get _factorDeDieta {
    double x = 1.0;
    if (_ritmoDeDieta > 0.7) x -= (_ritmoDeDieta - 0.7) * 0.25;
    if (scheduledFight != null && grasa < 0.09) x -= (0.09 - grasa) * 5;
    return x.clamp(0.7, 1.0);
  }

  /// Cómo le va tu cuerpo a la categoría [peso]: con cuánto llegarías a la
  /// semana de pelea con un plan normal, el agua que tendrías que sacar, con
  /// cuánto subirías a la jaula y si para llegar tendrías que perder músculo.
  ({double llegada, double pct, Corte grado, double jaula, bool pierdeMusculo}) cuerpoEn(String peso) {
    final double lim = limiteKg(peso);
    final double minimo = pesoMinimoDeSemana(masaMagra);
    final double plan = esPesoPesado(peso) ? lim : lim * factorDeLlegada(RitmoDeCorte.normal);
    final double llegada = min(pesoNatural, max(plan, minimo));
    final double pct = porcentajeDeCorte(llegada, lim + kToleranciaKg - 0.1);
    final double jaula = pct < 2
        ? llegada
        : lim + (llegada - lim) * recuperacionDelAgua(pct, sauna: false, edad: currentFighter.age);
    return (
      llegada: llegada,
      pct: pct,
      grado: gravedadDelCorte(pct),
      jaula: jaula,
      pierdeMusculo: pesoNatural > plan && minimo > plan + 0.3,
    );
  }

  /// Lo que hay que saber de tu cuerpo en la categoría [peso], en frases.
  List<String> textoDeCategoria(String peso) {
    final c = cuerpoEn(peso);
    final double lim = limiteKg(peso);
    final bool pesado = esPesoPesado(peso);
    final double rMin = pesado ? 103 : lim * 1.055;
    final double rMax = pesado ? 117 : lim * 1.127;
    final List<String> out = [];
    if (c.grado == Corte.ninguno) {
      out.add(pesado ? 'En el pesado no se corta: das el peso con lo que pesas.' : 'Das el peso sin cortar.');
    } else if (c.pierdeMusculo) {
      out.add('Con ${kg(masaMagra)} de músculo no bajas de ${kg(c.llegada)} sin comértelo: tendrías que '
          'sacar un ${pct1(c.pct)} de agua en cada pesaje (${nombreDelCorte(c.grado)}). Para hacerlo bien, '
          'campamentos duros y perder fuerza por el camino.');
    } else {
      out.add('Llegando bien a la semana de pelea (con ${kg(c.llegada)}) sacarías un ${pct1(c.pct)} de agua: '
          '${nombreDelCorte(c.grado)}.');
    }
    out.add('En la jaula subirías con unos ${kg(c.jaula)}; los de esta categoría suben con '
        '${rMin.toStringAsFixed(0)} a ${rMax.toStringAsFixed(0)} kg.');
    if (c.jaula < rMin - 1) {
      out.add('Serías de los pequeños: pegarías menos y encajarías peor. Con volumen y pesas se gana '
          'músculo, unos 0,4 kg al mes.');
    } else if (c.jaula > rMax + 1) {
      out.add('Serías de los más grandes de la jaula.');
    }
    return out;
  }

  /// Cambia de categoría para siempre, a la de al lado ([paso] 1 arriba, -1
  /// abajo). Si eras campeón, el cinturón queda vacante y lo hereda el #1. En
  /// la nueva entras sin ranking, o en el #10 si estabas en el top 5. El cuerpo
  /// no cambia de golpe: se hace con la dieta, las pesas y los campamentos, y
  /// hasta entonces se nota en el pesaje y en la jaula.
  String cambiarDeCategoria(int paso) {
    final f = currentFighter;
    final String antes = f.weightClass;
    final String? nueva = categoriaVecina(antes, paso);
    if (nueva == null) return 'No hay categoría ${paso > 0 ? 'por encima' : 'por debajo'} de la tuya.';
    if (scheduledFight != null) return 'Tienes una pelea firmada: primero hay que pelearla.';

    final League? liga = _ligaDelJugador;
    if (liga != null && f.rank == 0 && ligaTieneTitulo(liga)) {
      final List<Fighter> roster = _getFightersForLeague(liga)
        ..removeWhere((x) => x.name == f.name);
      final List<Fighter> ranked = roster.where((x) => x.rank >= 1 && x.rank <= 15).toList()
        ..sort((a, b) => a.rank.compareTo(b.rank));
      if (ranked.isNotEmpty) {
        final Fighter heredero = ranked.first;
        heredero.rank = 0;
        for (int i = 1; i < ranked.length; i++) {
          ranked[i].rank = i;
        }
        _nuevoCampeon('${liga.acronym}_$antes', LeagueChampion(
          liga.acronym, antes, heredero.name, monthWon: month, yearWon: year,
        ));
        _addSocialNews('${f.name} deja vacante el cinturón de ${liga.name} para cambiar de categoría. '
            '${heredero.name}, el aspirante, es el nuevo campeón.');
      }
    }
    final bool entraArriba = f.rank <= 5;
    f.weightClass = nueva;
    f.rank = entraArriba ? 10 : 99;
    currentOffer = null;
    _mundoForzado = true;
    _addSocialNews('${f.name} ${paso > 0 ? 'sube' : 'baja'} de categoría. '
        '${entraArriba ? 'Llega con nombre: entra en el #10.' : 'Empieza sin ranking.'}');
    return 'Ahora peleas en ${_nombreCategoria(nueva)} (límite ${kg(limiteKg(nueva))}). '
        '${textoDeCategoria(nueva).first}';
  }

  static String _nombreCategoria(String w) => switch (weightClassesEs[w]) {
        final String es => es,
        _ => w,
      };

  /// Nombres en español de las categorías, para los textos del Manager.
  static const Map<String, String> weightClassesEs = {
    'Flyweight (125 lbs)': 'peso mosca',
    'Bantamweight (135 lbs)': 'peso gallo',
    'Featherweight (145 lbs)': 'peso pluma',
    'Lightweight (155 lbs)': 'peso ligero',
    'Welterweight (170 lbs)': 'peso wélter',
    'Middleweight (185 lbs)': 'peso medio',
    'Light Heavyweight (205 lbs)': 'peso semipesado',
    'Heavyweight (265 lbs)': 'peso pesado',
  };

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
    apuntar('Negocios', -cost);
    academyLevel++;
    final int income = [800, 2000, 4500][academyLevel - 1];
    _addSocialNews('Academia MMA abierta (Nivel $academyLevel). Ingresos pasivos: +\$$income/mes.');
    return 'Academia Nivel $academyLevel inaugurada. Genera \$$income/mes pasivos.';
  }

  String buildPersonalBrand() {
    if (hasPersonalBrand) return 'Ya tienes tu marca personal registrada.';
    if (money < 15000) return 'Necesitas \$15,000 para crear tu marca personal.';
    apuntar('Negocios', -15000);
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
    apuntar('Inversiones', -cost);
    activeInvestments.add(Investment(
      data['name'] as String,
      cost,
      data['monthlyReturn'] as int,
      data['months'] as int,
      data['risk'] as InvestmentRisk,
    ));
    _addSocialNews('Inversión iniciada: ${data['name']}. +\$${data['monthlyReturn']} al mes durante '
        '${data['months']} meses, y el capital vuelve al final.');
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

  /// La reputación que ven las marcas.
  int get repComercial =>
      currentFighter.reputation + currentAgent.reputationBonus + bonusReputation;

  /// Cuánto multiplica una marca su tarifa por ser TÚ.
  ///
  /// El catálogo dice lo que paga cada marca a un peleador corriente de ese
  /// nivel. Lo que cobra un campeón de la UFA con millones de seguidores no es
  /// lo mismo: paga la audiencia, no el logotipo. Se calcula al firmar y queda
  /// fijado en el contrato, igual que en la realidad.
  double get multiplicadorComercial {
    final f = currentFighter;
    final int prestigio = currentLeague?.prestige ?? 0;
    final bool campeon = f.rank == 0;
    final bool top5 = f.rank >= 1 && f.rank <= 5;
    final bool clasificado = f.rank >= 1 && f.rank <= 15;

    double m = exposicion;
    if (prestigio >= 95) {
      m = campeon ? 3.0 : (top5 ? 2.2 : (clasificado ? 1.6 : 1.2));
    } else if (prestigio >= 72) {
      m = campeon ? 2.0 : (top5 ? 1.5 : (clasificado ? 1.25 : 1.0));
    } else if (prestigio >= 40) {
      m = campeon ? 1.4 : (clasificado ? 1.1 : 1.0);
    }

    final int seguidores = f.socialMediaFollowers;
    if (seguidores >= 5000000) {
      m *= 1.6;
    } else if (seguidores >= 1000000) {
      m *= 1.35;
    } else if (seguidores >= 250000) {
      m *= 1.15;
    }
    // Campeón y famoso se multiplicaban hasta 4,8: tres marcas de élite eran
    // más de tres millones al año.
    return min(m, 2.5);
  }

  /// Lo que vale tu nombre fuera de la jaula según dónde peleas. En una liga
  /// regional te conoce el barrio: una marca paga una parte de su tarifa y los
  /// eventos de fama no llaman. 1 desde las ligas de primera fila.
  ///
  /// Aviso del jugador: "patrocinios de 5.000 al mes son mucho". Medido: en
  /// el segundo año en la AFL los patrocinios daban entre 33.000 y 106.000
  /// dólares y las bolsas 3.200.
  double get exposicion {
    final int p = currentLeague?.prestige ?? 0;
    if (p >= 40) return 1.0;
    if (p >= 20) return 0.5;
    if (p >= 10) return 0.3;
    return 0.2;
  }

  /// Hasta qué marcas llegan a llamarte según dónde peleas: las de primera
  /// fila no patrocinan a nadie de una liga regional, tenga la reputación que
  /// tenga.
  int get _techoDeMarcas {
    final int p = currentLeague?.prestige ?? 0;
    if (p >= 82) return 999;
    if (p >= 50) return 66;
    if (p >= 20) return 35;
    return 15;
  }

  /// Lo más que paga una promotora por pelea, antes del extra de campeón: diez
  /// veces su base en la élite, cinco en las de primera fila y tres en las
  /// regionales.
  static int techoDeBolsa(League l) =>
      l.basePurse * (l.prestige >= 82 ? 10 : (l.prestige >= 40 ? 5 : 3));

  /// La bolsa con la que se calculan los pagos de una pelea fuera de contrato:
  /// la del contrato, o la de la liga si no hay.
  int get bolsaDeReferencia =>
      currentContractPurse > 0 ? currentContractPurse : (currentLeague?.basePurse ?? 500);

  // ── ANUNCIOS CON PREMIO ──
  /// El anuncio que da dinero sale de vez en cuando con el saldo bajo, como
  /// mucho una vez al mes, y paga media bolsa de tu liga. Antes había un botón
  /// fijo con 5.000-20.000 sin límite, más que varias bolsas de la AFL juntas.
  /// El jugador: "nos conviene que vean anuncios, aunque no muy pesados", "dos
  /// anuncios al mes es demasiado" y "como salen está bien, de vez en cuando".
  static const int kAnunciosPorMes = 1;
  int anunciosEsteMes = 0;
  int get premioAnuncio =>
      (((currentLeague?.basePurse ?? 800) * 0.5) / 50).round().clamp(4, 300) * 50;
  bool get quedanAnuncios => anunciosEsteMes < kAnunciosPorMes;
  void cobrarAnuncio() {
    apuntar('Anuncios', premioAnuncio);
    anunciosEsteMes++;
  }

  /// El rescate por deuda deja la cuenta en positivo, con lo justo para
  /// seguir. Antes daba 10.000-50.000 según la reputación: endeudarse salía a
  /// cuenta.
  int get rescateDeDeuda => -money + max(premioAnuncio, 1000);

  /// Recalcula los contratos activos con lo que paga hoy cada marca a este
  /// peleador. Solo hacia abajo: es para las partidas que firmaron con la
  /// economía de antes, no para recortar lo que se ganó con la de ahora.
  void reajustarPatrocinios() {
    // Una marca que hoy no llamaría a alguien de tu liga paga como mucho lo que
    // la mejor de las que sí lo harían.
    final int techo = _techoDeMarcas;
    final List<int> alcanzables = [
      for (final s in _allPossibleSponsors)
        if (s.minReputation <= techo) valorDeMarca(s),
    ];
    final int tope = alcanzables.isEmpty ? 0 : alcanzables.reduce(max);
    for (final c in activeSponsors) {
      final Sponsor? marca = _allPossibleSponsors.where((s) => s.name == c.sponsor.name).firstOrNull;
      if (marca == null) continue;
      int hoy = valorDeMarca(marca);
      if (marca.minReputation > techo) hoy = min(hoy, tope);
      if (hoy < c.sponsor.monthlyIncome) c.sponsor.monthlyIncome = hoy;
    }
  }

  /// Lo que paga [s] al mes a este peleador, redondeado a decenas.
  int valorDeMarca(Sponsor s) =>
      (s.monthlyIncome * multiplicadorComercial / 10).round() * 10;

  /// Desde qué nivel de marca te llaman. Las de barrio dejan de hacerlo cuando
  /// ya eres alguien: es lo que evita que a una estrella le ofrezcan la
  /// panadería de la esquina.
  int get _sueloDeMarcas {
    final int rep = repComercial;
    if (rep >= 90) return 48;
    if (rep >= 60) return 19;
    if (rep >= 30) return 7;
    return 0;
  }

  void _tryGenerateSponsorOffer() {
    final int myRep = repComercial;
    Random rng = Random();

    // Filtra los que puedes optar y que no te hayan ofrecido ya
    // Sponsors ya activos
    final Set<String> activeNames = activeSponsors.map((c) => c.sponsor.name).toSet();

    final int techo = _techoDeMarcas;
    final List<Sponsor> aTuAlcance = _allPossibleSponsors.where((s) =>
      myRep >= s.minReputation &&
      s.minReputation <= techo &&
      !activeNames.contains(s.name) // No ofrecer uno ya activo
    ).toList();
    if (aTuAlcance.isEmpty) return;

    final int suelo = _sueloDeMarcas;
    List<Sponsor> eligible = aTuAlcance
        .where((s) => s.minReputation >= suelo && !_offeredSponsorNames.contains(s.name))
        .toList();
    if (eligible.isEmpty) {
      // Ya te han llamado todas las de tu nivel: pueden volver a hacerlo.
      _offeredSponsorNames.clear();
      eligible = aTuAlcance.where((s) => s.minReputation >= suelo).toList();
    }
    if (eligible.isEmpty) eligible = aTuAlcance;

    // Las mejores primero. Esto ordenaba de MENOR a MAYOR y elegía entre las
    // tres primeras, así que por muy estrella que fueras siempre te llamaban
    // las más baratas a las que llegabas: de ahí los patrocinios de 200 al mes.
    eligible.sort((a, b) => b.monthlyIncome.compareTo(a.monthlyIncome));
    int pickIndex = rng.nextInt(eligible.length > 5 ? 5 : eligible.length);
    final Sponsor marca = eligible[pickIndex];
    final int oferta = valorDeMarca(marca);

    // Sin hueco libre solo merece la pena si mejora claramente al peor contrato
    ActiveSponsorContract? aSustituir;
    if (activeSponsors.length >= maxSponsorSlots) {
      final ordenados = List<ActiveSponsorContract>.from(activeSponsors)
        ..sort((a, b) => a.sponsor.monthlyIncome.compareTo(b.sponsor.monthlyIncome));
      if (oferta < ordenados.first.sponsor.monthlyIncome * 1.5) return;
      aSustituir = ordenados.first;
    }

    // Copia con el precio pactado: el catálogo no se toca y el contrato ya
    // guarda lo que de verdad te pagan.
    final Sponsor chosen = Sponsor(marca.name, marca.description, oferta, marca.minReputation);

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
    final ActiveSponsorContract? capturedSustituto = aSustituir;
    final String avisoCambio = capturedSustituto == null
        ? ''
        : '\n\nNo te quedan huecos: firmar rescinde tu contrato con '
          '${capturedSustituto.sponsor.name} '
          '(\$${capturedSustituto.sponsor.monthlyIncome}/mes).';
    pendingEvent = RandomEvent(
      'OFERTA DE PATROCINIO',
      '${capturedSponsor.name}\n\n$pitch\n\n${capturedSponsor.description}$avisoCambio',
      'FIRMAR (+\$${capturedSponsor.monthlyIncome}/mes)',
      'DECLINAR',
      (m) {
        if (capturedSustituto != null) {
          m.activeSponsors.remove(capturedSustituto);
          m.pendingRenewalOffers.removeWhere(
              (o) => o.sponsor.name == capturedSustituto.sponsor.name);
        }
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
        return 'Contrato firmado: +\$${capturedSponsor.monthlyIncome}/mes durante $months meses';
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

  /// Los últimos eventos que han salido, para no repetirlos seguidos.
  final List<String> eventosRecientes = [];

  /// El año de la última carta de Hacienda: una revisión al año, no dos.
  int anoDeHacienda = 0;

  void recordarEvento(String id) {
    eventosRecientes.add(id);
    if (eventosRecientes.length > 10) eventosRecientes.removeAt(0);
  }

  // ── LO QUE HACEN LOS EVENTOS ──
  // Un evento que dice "te cambian el rival" tiene que cambiarlo. Los de antes
  // prometían un sustituto, cancelar la pelea, pelear fuera o un título
  // interino, y solo tocaban la moral y la fatiga.

  /// La fecha que cae dentro de [avances] (de dos días).
  (int, int, int) _fechaDentroDe(int avances) {
    int w = week, mo = month, y = year;
    for (int i = 0; i < avances; i++) {
      w++;
      if (w > 15) {
        w = 1;
        mo++;
        if (mo > 12) {
          mo = 1;
          y++;
        }
      }
    }
    return (w, mo, y);
  }

  /// Alguien de tu liga y categoría para sustituir al rival de la pelea
  /// firmada, elegido como se elige un rival cualquiera. null si la pelea no
  /// admite sustituto: amateur, del K.O.T.S., en otro peso o contra el campeón.
  Fighter? sustitutoDelRival(Random rng) {
    final sf = scheduledFight;
    final League? liga = currentLeague;
    if (sf == null || liga == null || !isProfessional || sf.isKotsFight || peleaEnOtroPeso) return null;
    if (sf.opponent.rank == 0) return null;
    final roster = _getFightersForLeague(liga)..removeWhere((f) => f.name == sf.opponent.name);
    if (roster.isEmpty) return null;
    return _selectContextualOpponent(currentFighter, roster, rng);
  }

  /// El rival de la pelea firmada se cae y entra [nuevo]. La fecha no cambia.
  void cambiarRival(Fighter nuevo) {
    final sf = scheduledFight;
    if (sf == null) return;
    _addSocialNews('${sf.opponent.name} se lesiona y se cae de la pelea. '
        '${nuevo.name} ocupa su sitio contra ${currentFighter.name}.');
    sf.opponent = nuevo;
  }

  /// La pelea firmada se retrasa [avances] (de dos días).
  void aplazarPelea(int avances) {
    final sf = scheduledFight;
    if (sf == null) return;
    final f = _fechaDentroDe(weeksUntilFight() + avances);
    sf
      ..targetWeek = f.$1
      ..targetMonth = f.$2
      ..targetYear = f.$3;
    _addSocialNews('Se retrasa la pelea de ${currentFighter.name} contra '
        '${sf.opponent.name}: ${avances * 2} días más.');
  }

  /// Una pelea de última hora: a tu promotora se le cae alguien de un cartel
  /// cercano y te ofrece el sitio con un 20% más de bolsa. null si ahora no
  /// puedes pelear: sin contrato, con otra pelea, lesionado o recién peleado.
  FightOffer? ofertaDeUltimaHora(Random rng) {
    final League? liga = currentLeague;
    if (liga == null || !isProfessional || fightsLeftOnContract <= 0) return null;
    if (scheduledFight != null || currentOffer != null || currentLeagueOffer != null) return null;
    if (injuredWeeks > 0 || weeksSinceLastFight < 12 || money < -1000) return null;
    if (currentAbsWeek < _fightOfferCooldown || liga.acronym == 'DWC' || liga.acronym == 'IMAF') return null;
    final roster = _getFightersForLeague(liga);
    final Fighter rival = roster.isEmpty
        ? _generateLeagueLevelFighter(currentFighter, liga, rng)
        : _selectContextualOpponent(currentFighter, roster, rng);
    final f = _fechaDentroDe(7 + rng.nextInt(5));
    int bolsa = currentContractPurse;
    if (currentFighter.rank == 0) bolsa = (bolsa * 2.5).toInt();
    bolsa = (bolsa * 1.2 / 50).round() * 50;
    return FightOffer(rival, f.$1, f.$2, f.$3, bolsa);
  }

  /// Firma la pelea de última hora de [oferta].
  void firmarUltimaHora(FightOffer oferta) {
    if (scheduledFight != null) return;
    currentOffer = oferta;
    acceptOffer();
    isNextFightHome = currentLeague?.region == 'España' || currentLeague?.region == 'Latam/EE.UU.';
  }

  /// Una baja que trae un evento. Si no te deja llegar a la pelea firmada, la
  /// pelea se cae, como con una lesión entrenando. Devuelve lo que ha pasado.
  String bajaPorEvento(int avances) {
    if (injuredWeeks < avances) injuredWeeks = avances;
    final String dias = '${avances * 2} días de baja';
    final sf = scheduledFight;
    if (sf != null && weeksUntilFight() <= injuredWeeks) {
      scheduledFight = null;
      assignedReferee = null;
      _addSocialNews('${currentFighter.name} se lesiona y se cae de la pelea contra ${sf.opponent.name}.');
      return '$dias · no llegas a la pelea contra ${sf.opponent.name}: se cancela';
    }
    return dias;
  }

  /// Kilos de más (o de menos) de golpe: una boda, unas vacaciones. El cuerpo
  /// vuelve solo a su punto con los días. Devuelve lo que pesas ahora.
  String cambiarPeso(double kilos) {
    pesoNatural;
    final f = currentFighter;
    f.currentWeightKg = (f.currentWeightKg + kilos)
        .clamp(pesoConGrasa(f.masaMagraKg, kGrasaMinima), pesoConGrasa(f.masaMagraKg, 0.30));
    _apuntarPeso(f.currentWeightKg);
    return kg(f.currentWeightKg);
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
    _avanzarDescansando();
  }

  /// true solo mientras se resuelve un avance de descanso. Lo lee el generador
  /// de eventos para no sacar nada que pueda lesionar: si descansas, descansas.
  bool descansando = false;

  /// Un día de baja. Cuenta como descanso aunque no recupere fatiga extra.
  void descansarLesionado() => _avanzarDescansando();

  void _avanzarDescansando() {
    descansando = true;
    try {
      advanceWeek();
    } finally {
      descansando = false;
    }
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

  /// Lo que el pesaje ha cambiado de cada stat, para no guardarlo.
  Map<String, int> get modsDeCorte => Map.unmodifiable(_weightCutMods);

  /// Devuelve al peleador como estaba antes del pesaje. Se llama al terminar
  /// cualquier combate.
  void clearWeightCutEffects() {
    pesaje = null;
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

  /// El pesaje de la pelea que viene, con lo que costaría cada método ([metodo]
  /// 0 carga de agua, 1 sauna y baños, 2 no cortar).
  ///
  /// Lo que se mide es el agua que queda por sacar al empezar la semana de
  /// pelea, en % del peso: hasta un 7% es lo normal, pasado el 9,5% hay quien
  /// acaba en el hospital y por encima del 12% casi nadie lo da. La disciplina,
  /// la edad, el cansancio, el nutricionista y los cortes extremos recientes
  /// mueven la probabilidad. El agua que no se recupera hasta la pelea se paga
  /// en cardio y barbilla; lo que pesáis cada uno en la jaula, en potencia.
  /// Todo solo para este combate.
  PlanDePesaje planDeCorte(int metodo) {
    final f = currentFighter;
    final String peso = pesoDeLaPelea;
    final Fighter? rival = scheduledFight?.opponent;
    final double w = pesoNatural;
    final double limite = limiteDeLaPelea;
    final bool titulo = pesajeDeTitulo;
    final double tolerancia = toleranciaDeLaPelea;
    // Se apunta a una décima por debajo de lo que vale.
    final double objetivo = limite + tolerancia - 0.1;
    final double pct = porcentajeDeCorte(w, objetivo);
    final Corte grado = gravedadDelCorte(pct);
    final double rivalJaula = rival == null ? limite * 1.09 : pesoEnLaJaulaDe(rival.name, rival.power, peso);
    PlanDePesaje plan({
      double aSacar = 0,
      int prob = 100,
      int hospital = 0,
      int cardio = 0,
      int barbilla = 0,
      required double bascula,
      required double jaula,
    }) =>
        PlanDePesaje(
          pct: pct, aSacar: aSacar, grado: grado, prob: prob, hospital: hospital,
          cardio: cardio, barbilla: barbilla, bascula: bascula, jaula: jaula,
          rivalJaula: rivalJaula, tam: efectoDeTamano(jaula - rivalJaula, peso),
          limite: limite, tolerancia: tolerancia, titulo: titulo,
        );

    // Ya estás en el peso: subes a la báscula y a comer.
    if (w <= limite + tolerancia) return plan(bascula: w - 0.2, jaula: w + 0.3);
    // No cortar: pesas lo que pesas.
    if (metodo == 2) return plan(prob: 0, bascula: w, jaula: w + 0.6);
    if (grado == Corte.ninguno) return plan(aSacar: w - objetivo, bascula: objetivo, jaula: w);

    final bool sauna = metodo == 1;
    final double ayuda = _ayudaConElPeso;
    final double aSacar = w - objetivo;
    final double prob = probabilidadBaseDePeso(pct) +
        (f.discipline - 60) / 3 -
        (f.age > 32 ? (f.age - 32) * 2 : 0) -
        fatigue * 0.15 +
        ayuda * 20 -
        f.cortesExtremos * 4 +
        (sauna && pct > 6 ? 12 : 0);
    double hospital = riesgoDeHospitalBase(pct) * (sauna ? 1.6 : 1.0) * (1 - ayuda * 0.6);
    if (hospital > 0) hospital += f.cortesExtremos * 1.5 + (f.age > 32 ? (f.age - 32) * 0.5 : 0);
    final double r = (recuperacionDelAgua(pct, sauna: sauna, edad: f.age) + ayuda * 0.05).clamp(0.55, 1.0);
    final double deficit = aSacar * (1 - r) / w * 100;
    final des = desgasteDelCorte(pct, deficit);
    int cardio = (des.cardio * (1 - ayuda * 0.5)).round();
    final int barbilla = (des.barbilla * (1 - ayuda * 0.5)).round();
    // Sin grasa ni glucógeno, el depósito llega a medias.
    if (grasa < 0.075) cardio += 3;
    return plan(
      aSacar: aSacar,
      prob: prob.round().clamp(3, 100),
      hospital: hospital.round().clamp(0, 60),
      cardio: cardio,
      barbilla: barbilla,
      bascula: objetivo,
      jaula: objetivo + aSacar * r,
    );
  }

  /// Sube a la báscula con [metodo] (ver [planDeCorte]). Devuelve lo que ha
  /// pasado; si queda algo por decidir, lo dice [pesaje].
  String attemptWeightCut(int metodo) {
    final Random rng = Random();
    // Por si se encadenan dos pesajes sin combate de por medio.
    clearWeightCutEffects();

    final String peso = pesoDeLaPelea;
    final Fighter? rival = scheduledFight?.opponent;
    final String nombreRival = rival?.name ?? 'Tu rival';
    final double w = pesoNatural;
    final PlanDePesaje plan = planDeCorte(metodo);
    final double limite = plan.limite;
    final double tope = limite + plan.tolerancia;
    final String margen = plan.tolerancia > 0 ? ' (${kg(tope)} con el margen de las peleas sin título)' : '';
    final Pesaje p = Pesaje(
      antes: w, bascula: plan.bascula, limite: limite, tolerancia: plan.tolerancia, pct: plan.pct,
      jaula: plan.jaula, rivalJaula: plan.rivalJaula, titulo: plan.titulo,
    );
    final List<String> partes = [];
    bool corto = false;

    if (w <= tope) {
      partes.add('Das el peso sin cortar: la báscula marca ${kg(p.bascula)} y el límite es ${kg(limite)}.');
    } else if (metodo == 2) {
      p.sobra = w - limite;
      activePursePenalty = 30;
      partes.add('NO DAS EL PESO, A PROPÓSITO: la báscula marca ${kg(w)}, ${kg(p.sobra)} por encima del '
          'límite. Multa del 30% de tu bolsa para $nombreRival.');
    } else {
      // El hospital: los cortes peligrosos a veces acaban sin pelea.
      if (plan.hospital > 0 && rng.nextInt(100) < plan.hospital) return _alHospital(plan, rng);
      corto = true;
      _aplicarModCorte('cardio', -plan.cardio);
      _aplicarModCorte('chin', -plan.barbilla);
      if (rng.nextInt(100) < plan.prob) {
        p.bascula = plan.bascula - rng.nextDouble() * 0.15;
        partes.add(plan.grado == Corte.ninguno
            ? 'Das el peso: ${kg(p.bascula)} en la báscula, límite ${kg(limite)}$margen.'
            : 'Das el peso: ${kg(p.bascula)} en la báscula, límite ${kg(limite)}$margen. Has sacado '
                '${kg(w - p.bascula)} de agua, un ${pct1(plan.pct)}: ${nombreDelCorte(plan.grado)}.');
      } else {
        p.bascula = tope + 0.1 + rng.nextDouble() * max(0.3, plan.aSacar * 0.18);
        p.sobra = p.bascula - limite;
        // Lo que no se ha sacado no hay que recuperarlo.
        p.jaula = max(p.jaula, p.bascula + 0.5);
        activePursePenalty = p.sobra <= 1.0 ? 20 : 30;
        partes.add('NO DAS EL PESO: la báscula marca ${kg(p.bascula)}, ${kg(p.sobra)} por encima del '
            'límite$margen.');
        if (p.bascula - tope <= 1.0) {
          p.pendiente = DecisionDePeso.reintentar;
          partes.add('Te queda una hora para volver a intentarlo: más sauna, o aceptar la multa del '
              '$activePursePenalty% de tu bolsa.');
        }
      }
      if (plan.pct >= 9.5) partes.add(_corteExtremo());
    }
    // Has fallado y no hay vuelta atrás: la multa, el cinturón y tu rival.
    if (p.sobra > 0 && p.pendiente == DecisionDePeso.ninguna) partes.add(_consecuenciasDeFallar(p));

    // Pesa tu rival.
    final ScheduledFight? pelea = scheduledFight;
    if (p.diste && rival != null && pelea != null &&
        rng.nextInt(100) < probabilidadDeFallarDe(rival.name, peso)) {
      p.rivalSobra = 0.3 + rng.nextDouble() * 1.5;
      p.rivalJaula += p.rivalSobra;
      p.pendiente = DecisionDePeso.rivalFuera;
      final int multa = _multaDelRival();
      partes.add('$nombreRival NO DA EL PESO: ${kg(p.rivalSobra)} por encima. '
          '${multa > 0 ? 'Su multa es para ti: \$$multa. ' : ''}'
          'Puedes pelear igualmente${p.titulo ? ' (él ya no puede ganar el cinturón)' : ''} o no pelear'
          '${pelea.basePurse > 0 ? ' y cobrar lo de presentarte, \$${pelea.basePurse ~/ 2}' : ''}.');
    }

    // La rehidratación y el tamaño, si sigue habiendo pelea.
    if (scheduledFight != null) {
      final EfectoDeTamano tam = efectoDeTamano(p.jaula - p.rivalJaula, peso);
      _aplicarModCorte('power', tam.potencia);
      _aplicarModCorte('chin', tam.barbilla);
      _aplicarModCorte('cardio', tam.cardio);
      partes.add(_textoDeLaJaula(p, tam, corto ? plan : null));
      p.texto = partes.where((t) => t.isNotEmpty).join(' ');
      pesaje = p;
    }
    if (p.bascula < w - 0.5) _apuntarPeso(p.bascula);
    return partes.where((t) => t.isNotEmpty).join(' ');
  }

  String _textoDeLaJaula(Pesaje p, EfectoDeTamano tam, PlanDePesaje? corte) {
    final String rival = scheduledFight?.opponent.name ?? 'tu rival';
    final StringBuffer s = StringBuffer('Mañana, en la jaula: tú ${kg(p.jaula)}; $rival, ${kg(p.rivalJaula)}.');
    String n(int v) => v > 0 ? '+$v' : '−${-v}';
    if (tam.potencia > 0) {
      s.write(' Subes más grande: ${n(tam.potencia)} potencia'
          '${tam.barbilla > 0 ? ', ${n(tam.barbilla)} barbilla' : ''}'
          '${tam.cardio < 0 ? ', ${n(tam.cardio)} cardio' : ''}.');
    } else if (tam.potencia < 0) {
      s.write(' Subes más pequeño: ${n(tam.potencia)} potencia'
          '${tam.barbilla < 0 ? ', ${n(tam.barbilla)} barbilla' : ''}'
          '${tam.cardio > 0 ? ', ${n(tam.cardio)} cardio' : ''}.');
    }
    if (corte != null && corte.cardio + corte.barbilla > 0) {
      s.write(' No recuperas toda el agua: −${corte.cardio} cardio y −${corte.barbilla} barbilla esta noche.');
    }
    return s.toString();
  }

  /// Un corte de más de un 9,5%: se apunta, y a partir del tercero reciente
  /// deja marca en la barbilla.
  String _corteExtremo() {
    final f = currentFighter;
    f.cortesExtremos++;
    if (f.cortesExtremos < 3) return '';
    f.maxChin = (f.maxChin - 1).clamp(1, 100);
    f.chin = min(f.chin, f.maxChin);
    return 'Tu cuerpo acusa tantos cortes extremos: tu barbilla pierde un punto para siempre.';
  }

  String _alHospital(PlanDePesaje plan, Random rng) {
    final f = currentFighter;
    final String rival = scheduledFight?.opponent.name ?? 'tu rival';
    _cancelarPeleaPorPeso();
    injuredWeeks = max(injuredWeeks, 4 + rng.nextInt(4));
    f.morale = (f.morale - 20).clamp(0, 100);
    f.cortesExtremos++;
    fallosDePeso++;
    _addSocialNews('${f.name}, ingresado por deshidratación en plena semana de pelea. Se cae la pelea con $rival.');
    final String t = 'AL HOSPITAL. Tenías que sacar ${kg(plan.aSacar)} de agua, un ${pct1(plan.pct)}, y el '
        'cuerpo ha dicho basta: deshidratación y los riñones tocados. No hay pelea ni bolsa, y '
        '${injuredWeeks * 2} días de baja.';
    if (isProfessional && fallosDePeso >= 2) return '$t ${_subirPorPeso()}';
    return t;
  }

  /// Lo que te llevas de la multa de un rival que no da el peso: un 25% de la
  /// bolsa, redondeado.
  int _multaDelRival() => ((scheduledFight?.basePurse ?? 0) * 0.25 / 50).round() * 50;

  void _cancelarPeleaPorPeso() {
    clearWeightCutEffects();
    scheduledFight = null;
    assignedReferee = null;
  }

  /// No has dado el peso y no vas a intentarlo más: la multa, el cinturón y tu
  /// rival, que puede negarse a pelear.
  String _consecuenciasDeFallar(Pesaje p) {
    final f = currentFighter;
    final String rival = scheduledFight?.opponent.name ?? 'Tu rival';
    final bool pro = isProfessional && scheduledFight?.isKotsFight != true;
    final bool otroPeso = peleaEnOtroPeso;
    fallosDePeso++;
    f.morale = (f.morale - 10).clamp(0, 100);
    _addSocialNews('${f.name} falla el peso por ${kg(p.sobra)}. Multa del $activePursePenalty% de su bolsa, para $rival.');
    final List<String> t = [];
    if (p.titulo) {
      p.sinTitulo = f.name;
      t.add(f.rank == 0
          ? 'Pierdes el cinturón en la báscula: aunque ganes, no vuelve a ser tuyo.'
          : 'Aunque ganes, no puedes llevarte el cinturón.');
    }
    final int niega = (15 + p.sobra * 12).round().clamp(10, 55);
    if (Random().nextInt(100) < niega) {
      t.add('$rival no acepta pelear contigo así: se cae la pelea y no cobras nada.');
      final bool eraCampeon = p.titulo && f.rank == 0;
      _cancelarPeleaPorPeso();
      if (eraCampeon) _despojarPorPeso();
    } else {
      t.add('$rival acepta pelear igualmente.');
    }
    final String? arriba = categoriaVecina(f.weightClass, 1);
    if (pro && fallosDePeso >= 2 && arriba != null && !otroPeso) {
      if (scheduledFight == null) {
        t.add(_subirPorPeso());
      } else {
        subidaObligada = true;
        t.add('Es tu segundo peso fallado: después de esta pelea, la promotora te sube a '
            '${_nombreCategoria(arriba)}.');
      }
    }
    return t.join(' ');
  }

  /// Una hora más de sauna para quitarse lo que sobra. Si no sale, la multa.
  String reintentarPeso() {
    final p = pesaje;
    if (p == null || p.pendiente != DecisionDePeso.reintentar) return '';
    final Random rng = Random();
    p.pendiente = DecisionDePeso.ninguna;
    final double falta = p.bascula - (p.limite + p.tolerancia);
    _aplicarModCorte('cardio', -3);
    _aplicarModCorte('chin', -2);
    if (p.pct >= 10 && rng.nextInt(100) < 4) return _alHospital(planDeCorte(1), rng);
    final int prob = (62 - falta * 30 + _ayudaConElPeso * 20).round().clamp(10, 85);
    if (rng.nextInt(100) < prob) {
      p.bascula = p.limite + p.tolerancia - 0.05;
      p.sobra = 0;
      activePursePenalty = 0;
      final String t = 'A LA SEGUNDA: una hora más en la sauna y la báscula marca ${kg(p.bascula)}. Das el '
          'peso, pero lo pagas: −3 cardio y −2 barbilla más esta noche.';
      p.texto = '${p.texto} $t';
      return t;
    }
    p.bascula -= rng.nextDouble() * falta * 0.6;
    p.sobra = p.bascula - p.limite;
    final String t = 'TAMPOCO: la báscula marca ${kg(p.bascula)}, ${kg(p.sobra)} por encima del límite. '
        '${_consecuenciasDeFallar(p)}';
    p.texto = '${p.texto} $t';
    return t;
  }

  /// Te quedas con la multa sin volver a la sauna.
  String aceptarMulta() {
    final p = pesaje;
    if (p == null || p.pendiente != DecisionDePeso.reintentar) return '';
    p.pendiente = DecisionDePeso.ninguna;
    final String t = _consecuenciasDeFallar(p);
    p.texto = '${p.texto} $t';
    return t;
  }

  /// Tu rival no ha dado el peso: [pelear] igualmente, con su multa en tu
  /// bolsillo, o no pelear y cobrar lo de presentarte.
  String decidirRivalFuera(bool pelear) {
    final p = pesaje;
    final ScheduledFight? s = scheduledFight;
    if (p == null || s == null || p.pendiente != DecisionDePeso.rivalFuera) return '';
    p.pendiente = DecisionDePeso.ninguna;
    final String rival = s.opponent.name;
    final int multa = _multaDelRival();
    if (pelear) {
      if (multa > 0) apuntar('Bolsas', multa);
      if (p.titulo) p.sinTitulo = rival;
      _addSocialNews('$rival falla el peso por ${kg(p.rivalSobra)}. La pelea con ${currentFighter.name} sigue.');
      final String t = 'Peleas igualmente${multa > 0 ? ' y te llevas \$$multa de su multa' : ''}. '
          '${p.titulo ? 'Él ya no puede ganar el cinturón. ' : ''}Sube más grande: ${kg(p.rivalJaula)}.';
      p.texto = '${p.texto} $t';
      return t;
    }
    final int presentarse = s.basePurse ~/ 2;
    if (presentarse > 0) apuntar('Bolsas', presentarse);
    _addSocialNews('${currentFighter.name} no pelea con $rival, que no dio el peso. Se cae la pelea.');
    _cancelarPeleaPorPeso();
    return 'No peleas.${presentarse > 0 ? ' La promotora te paga lo de presentarte: \$$presentarse.' : ''} '
        'La pelea no cuenta para tu contrato.';
  }

  /// Vuelve a dejar el pesaje como estaba al guardar: sus efectos y su multa.
  void restaurarPesaje(Pesaje p, Map<String, int> mods, int multa) {
    if (scheduledFight == null) return;
    clearWeightCutEffects();
    mods.forEach(_aplicarModCorte);
    activePursePenalty = multa;
    pesaje = p;
  }

  /// Dos pesos fallados: la promotora te sube de categoría.
  String _subirPorPeso() {
    subidaObligada = false;
    final String antes = currentFighter.weightClass;
    final String? arriba = categoriaVecina(antes, 1);
    if (arriba == null || scheduledFight != null) return '';
    cambiarDeCategoria(1);
    fallosDePeso = 0;
    _addSocialNews('La promotora sube a ${currentFighter.name} a ${_nombreCategoria(arriba)} tras fallar el peso otra vez.');
    return 'La promotora no te deja volver a pelear en ${_nombreCategoria(antes)}: ahora peleas en '
        '${_nombreCategoria(arriba)}.';
  }

  /// Eras campeón, no has dado el peso y no hay pelea: el cinturón queda
  /// vacante.
  void _despojarPorPeso() {
    final League? liga = _ligaDelJugador;
    if (liga == null) return;
    getLeagueRanking(liga);
    final List<Fighter> roster = _getFightersForLeague(liga);
    _cinturonVacantePorPeso(liga, roster, fuera: {currentFighter.name}, despojado: currentFighter);
    _ponerDeUno(currentFighter, roster);
    _compactRoster(roster, currentFighter);
    _mundoForzado = true;
  }

  /// Una pelea por el título en la que uno de los dos no dio el peso: ese no
  /// puede ganar el cinturón. Si pierde, todo va como siempre. Si gana, el
  /// campeón que dio el peso lo conserva, o, si el que falló era el campeón, el
  /// cinturón queda vacante.
  void _tituloConPesoFallado(bool playerWon, Fighter rival, String quien) {
    final bool falloYo = quien == currentFighter.name;
    if (falloYo != playerWon) {
      checkAndUpdateChampion(playerWon, rival);
      return;
    }
    final League liga = currentLeague!;
    getLeagueRanking(liga);
    final List<Fighter> roster = _getFightersForLeague(liga);
    final Fighter opp = roster.firstWhere((f) => f.name == rival.name, orElse: () => rival);
    _mundoForzado = true;
    final Fighter ganador = playerWon ? currentFighter : opp;
    final Fighter perdedor = playerWon ? opp : currentFighter;
    if (playerWon) {
      opp.losses++;
    } else {
      opp.wins++;
    }
    if (ganador.rank == 0) {
      _cinturonVacantePorPeso(liga, roster, fuera: {currentFighter.name, opp.name}, despojado: ganador);
    } else {
      _addSocialNews('${ganador.name} gana a ${perdedor.name}, pero no dio el peso: el cinturón de '
          '${liga.name} sigue siendo de ${perdedor.name}.');
    }
    _ponerDeUno(ganador, roster);
    _compactRoster(roster, currentFighter);
  }

  /// El campeón [despojado] no dio el peso: el cinturón se lo juegan los dos
  /// primeros del ranking que no estén [fuera].
  void _cinturonVacantePorPeso(League liga, List<Fighter> roster,
      {required Set<String> fuera, required Fighter despojado}) {
    final String key = '${liga.acronym}_${currentFighter.weightClass}';
    final List<Fighter> aspirantes = roster
        .where((f) => !fuera.contains(f.name) && f.name != despojado.name && f.rank >= 1 && f.rank <= 15)
        .toList()
      ..sort((a, b) => a.rank.compareTo(b.rank));
    despojado.rank = 1;
    if (aspirantes.length < 2) return;
    final Random rng = Random();
    final bool ganaElPrimero = rng.nextInt(100) < 55;
    final Fighter g = ganaElPrimero ? aspirantes[0] : aspirantes[1];
    final Fighter p = ganaElPrimero ? aspirantes[1] : aspirantes[0];
    g.wins++;
    p.losses++;
    _anotarPeleaNpc(g, p, liga, rng, titulo: true);
    g.rank = 0;
    _nuevoCampeon(key, LeagueChampion(liga.acronym, currentFighter.weightClass, g.name,
        monthWon: month, yearWon: year));
    _weeksSinceLastTitleFight[key] = 0;
    _addSocialNews('${despojado.name} no dio el peso y el cinturón de ${liga.name} quedó vacante. '
        '${g.name} se lo lleva ante ${p.name}.');
  }

  /// Pone a [x] de aspirante #1 y corre a los demás un puesto.
  void _ponerDeUno(Fighter x, List<Fighter> roster) {
    final List<Fighter> lista = roster
        .where((f) => f.name != x.name && f.rank >= 1 && f.rank <= 15)
        .toList()
      ..sort((a, b) => a.rank.compareTo(b.rank));
    lista.insert(0, x);
    for (int i = 0; i < lista.length; i++) {
      lista[i].rank = i < 15 ? i + 1 : 99;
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
      // La Contender Series es una prueba de una noche, no una liga en la que
      // se haga carrera: perderla no puede dejarte en el escalón de PFC u ONI,
      // donde nadie te conoce, sin ofertas de las ligas de tu nivel.
      if (liga.first.acronym == 'DWC') continue;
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
    if (netWins >= 14) {
      recordBonus = 100;
    } else if (netWins >= 9) recordBonus = 65;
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

      // Una liga que te cortó no vuelve a llamarte hasta que ganes seguido en
      // otra parte. Antes, o te ofrecía contrato al día siguiente o no te
      // llamaba nunca.
      final int racha = rachaParaVolver[l.acronym] ?? 0;
      if (racha > 0 && currentFighter.winStreak < racha) return false;

      // No retroceder de liga con récord positivo... salvo dos escalones. Se
      // aplicaba sin margen: tras pasar por la UFA no quedaba ninguna otra
      // liga posible, y si la UFA no te quería (te cortó o te fuiste), ni una
      // oferta. Un veterano de la élite que se queda libre es justo a quien se
      // rifan PFC, ONI, Rizen o ACL.
      if (lt < myTier && netWins > 0 && (currentLeague != null || lt < myTier - 2)) return false;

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
      if (netWins >= 12) {
        maxJump = 4;
      } else if (netWins >= 7) maxJump = 3;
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

    // Bolsa con pequeña variación realista (±10 %). Una estrella libre cobra
    // más: cuanto más sobra tu reputación para esa liga, más se pelean por ti.
    final double estrella = ((myRep - chosen.minReputation).clamp(0, 100)) / 100;
    final int purse =
        (chosen.basePurse * (0.92 + rng.nextDouble() * 0.16) * (1 + 0.5 * estrella)).toInt();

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

    // De vez en cuando la promotora pide una pelea en la categoría de al lado,
    // una sola noche, contra alguien de un puesto parecido. Subir paga más;
    // bajar es un corte más duro. No mueve el ranking de ninguna.
    // Ni el campeón ni el #1, que esperan su pelea por el cinturón.
    String? otroPeso;
    if (player.rank >= 2 && player.rank <= 15 && rng.nextInt(100) < 8 &&
        currentLeague!.acronym != 'DWC' && currentLeague!.acronym != 'IMAF') {
      final int paso = rng.nextBool() ? 1 : -1;
      final String? vecina = categoriaVecina(player.weightClass, paso);
      if (vecina != null) {
        final candidatos = _buildLeagueRoster(currentLeague!, vecina)
            .where((x) => x.rank >= 1 && x.rank <= 15 && (x.rank - player.rank).abs() <= 4)
            .toList();
        if (candidatos.isNotEmpty) {
          opponent = candidatos[rng.nextInt(candidatos.length)];
          otroPeso = vecina;
          finalPurse = (finalPurse * (paso > 0 ? 1.25 : 1.15)).round();
          _addSocialNews('La promotora quiere a ${player.name} una noche en ${_nombreCategoria(vecina)}: '
              '${opponent.name} (#${opponent.rank} de esa categoría).');
        }
      }
    }

    currentOffer = FightOffer(opponent, tWeek, tMonth, tYear, finalPurse, peso: otroPeso);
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
    // Se mira antes de filtrar: el último rival sale de la lista justo abajo.
    final int lastOpRnk = _lastOpponentRank(roster, player);

    // ¿Se puede repetir rival?
    //
    // Antes NUNCA: todo el que hubieras pisado desaparecía de la lista para
    // siempre. En una división de unos treinta peleadores, quien se asienta
    // arriba agota el top 15 en pocos años y solo le quedan los que no tienen
    // ranking. Por eso, aunque siguieras ganando, te emparejaban con unrankeds:
    // el campeón con 25 peleas no tenía a nadie digno disponible.
    //
    // En la élite lo normal es volver a cruzarse. Ahora solo se evita a los
    // últimos tres rivales. Abajo se sigue sin repetir, porque hay gente de
    // sobra y una revancha contra un desconocido no aporta nada.
    final bool enElite = player.rank <= 15;
    final Set<String> recientes = {
      player.name,
      ...player.history.take(3).map((r) => r.opponentName),
    };
    final Set<String> vetados = enElite
        ? recientes
        : {
            ...recientes,
            ...player.history.map((r) => r.opponentName),
            ...amateurHistory.map((r) => r.opponentName),
          };
    final List<Fighter> disponibles =
        roster.where((f) => !vetados.contains(f.name)).toList();
    roster
      ..clear()
      ..addAll(disponibles);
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
    // Ya clasificado, la AFL empareja por puesto como las demás: es lo que
    // te lleva hacia el cinturón.
    final bool allUnrank = (isEntryLeague && player.rank == 99) ||
        roster.every((f) => f.rank == 99);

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

    // Fighters sin campeón para oponentes no rankeados
    final nonChamp = roster.where((f) => f.rank != 0).toList();

    List<Fighter> pool = [];

    // ── Jugador es CAMPEÓN ────────────────────────────────────────────────────
    if (player.rank == 0) {
      pool = roster.where((f) => f.rank >= 1 && f.rank <= 5).toList();
      // `.take(5)` sin ordenar podía devolver cualquiera: roster.sort ya está
      // hecho arriba, así que aquí son los cinco mejor clasificados que quedan.
      if (pool.isEmpty) pool = roster.where((f) => f.rank >= 1 && f.rank <= 15).take(5).toList();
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
        // Perdiste contra top 9-15 → rival de rango similar o algo peor, pero
        // clasificado: un top 10 que tropieza no vuelve a pelear contra gente
        // sin ranking, salvo que él mismo esté al fondo de la lista.
        final int tope = player.rank >= 12 ? 99 : (player.rank + 6).clamp(1, 15);
        pool = nonChamp.where((f) => f.rank >= player.rank && f.rank <= tope).toList();
        if (pool.isEmpty) pool = nonChamp.where((f) => f.rank >= 10 && f.rank <= 15).toList();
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

      // Red de seguridad: un clasificado nunca cae en la lógica de los que no
      // tienen ranking. Era la otra mitad del fallo: al no encontrar rival en
      // su banda, un #3 terminaba emparejado como un recién llegado.
      if (pool.isEmpty) {
        final cercanos = nonChamp.where((f) => f.rank >= 1 && f.rank <= 15).toList()
          ..sort((a, b) => (a.rank - player.rank).abs()
              .compareTo((b.rank - player.rank).abs()));
        pool = cercanos.take(5).toList();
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

    // Evitar repetir rivales ya peleados en esta liga. En la élite ya se ha
    // hecho arriba con los recientes: vetar aquí a todos lo desharía.
    final alreadyFought = {
      if (!enElite)
        ...currentFighter.history
            .where((r) => currentLeague != null && r.leagueName == currentLeague!.name)
            .map((r) => r.opponentName),
      ..._recentlyDeclinedOpponents,
    };
    final filtered = pool.where((f) => !alreadyFought.contains(f.name)).toList();
    // Fallback si todos los disponibles en la liga ya fueron peleados
    final fallback2 = pool.where((f) => !player.history.take(2).map((r) => r.opponentName).toSet().contains(f.name)).toList();
    final finalPool = filtered.isNotEmpty ? filtered : (fallback2.isNotEmpty ? fallback2 : pool);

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
    // El historial se guarda con la pelea más reciente PRIMERO. Aquí se recorría
    // `.reversed`, es decir desde tu primera pelea profesional: quien perdió el
    // debut arrastraba "racha de derrotas" toda la carrera aunque fuera ganando,
    // con avisos de retirada y eventos de crisis que no venían a cuento.
    for (final r in currentFighter.history) {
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
      rachaParaVolver.remove(currentLeague!.acronym); // te ha vuelto a fichar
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
          _soltarCoronas();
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
        currentOffer!.targetMonth, currentOffer!.targetYear, currentOffer!.purse,
        peso: currentOffer!.peso,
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
    // Una plantilla repetida seguida parece un fallo, no una noticia.
    if (socialFeed.take(6).any((p) => p.content == content)) return;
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
  void _normalizeRoster(List<Fighter> roster,
      {required bool hasTitle, Fighter? campeon}) {
    if (roster.isEmpty) return;

    Fighter? champ = campeon;
    if (hasTitle && champ == null) {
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

    // AFL y HDH no reparten título, pero su ranking se gana igual que en las
    // demás: peleando. Antes se reordenaba por victorias y estadísticas cada
    // vez que se miraba, con el jugador dentro, así que ganar al #1 te dejaba
    // #2 si él llevaba más victorias en su carrera, y las peleas de fondo de
    // los demás te bajaban aunque tú siguieras ganando.
    final List<Fighter> roster = _getFightersForLeague(league);

    roster.removeWhere((f) => f.name == currentFighter.name);
    if (_ligaDelJugador?.acronym == league.acronym) roster.add(currentFighter);
    if (roster.isEmpty) return [];

    if (!ligaTieneTitulo(league)) {
      _normalizeRoster(roster, hasTitle: false);
      final ranked = roster.where((f) => f.rank >= 1 && f.rank <= 15).toList()
        ..sort((a, b) => a.rank.compareTo(b.rank));
      return [...ranked, ...roster.where((f) => f.rank == 99)];
    }

    final Fighter? campeon = _resolverCorona(league, roster);
    _normalizeRoster(roster, hasTitle: true, campeon: campeon);

    final champs   = roster.where((f) => f.rank == 0).toList();
    final ranked   = roster.where((f) => f.rank >= 1 && f.rank <= 15).toList()
      ..sort((a, b) => a.rank.compareTo(b.rank));
    final unranked = roster.where((f) => f.rank == 99).toList();
    return [...champs, ...ranked, ...unranked];
  }

  /// Las defensas del cinturón que lleva el jugador, contadas en su historial.
  ///
  /// Las partidas anteriores al arreglo solo sumaban la defensa en la ficha: el
  /// registro del cinturón (lo que enseña el ranking) se quedaba en 0. Se
  /// cuentan las peleas por el título ganadas desde que empezó el reinado,
  /// menos la que lo ganó.
  void sincronizarDefensas() {
    for (final c in leagueChampions.values) {
      if (c.fighterName != currentFighter.name) continue;
      final liga = availableLeagues.where((l) => l.acronym == c.leagueAcronym);
      if (liga.isEmpty) continue;
      final int desde = c.yearWon * 12 + c.monthWon;
      final int ganadas = currentFighter.history
          .where((r) => r.porTitulo && r.result == 'W' &&
              r.leagueName == liga.first.name && r.ano * 12 + r.mes >= desde)
          .length;
      if (ganadas - 1 > c.defenses) c.defenses = ganadas - 1;
    }
  }

  /// Pone los nombres reales a un mundo guardado con los cambiados por derechos.
  ///
  /// El jugador pidió volver a los nombres reales. Las partidas empezadas antes
  /// guardan su propio mundo con los de antes: sin esto seguirían con "Ilia
  /// Topurava" aunque la base ya diga Ilia Topuria. Si el jugador había
  /// renombrado a alguien con el editor, se respeta su nombre y solo cambia el
  /// original al que apunta.
  void ponerNombresReales() {
    final Set<String> enUso = _globalFighters.map((f) => f.name).toSet();
    final Map<String, String> cambios = {};
    for (final f in _globalFighters) {
      final String? original = f.nombreOriginal;
      if (original != null) {
        f.nombreOriginal = kNombresReales[original] ?? original;
        continue;
      }
      final String? real = kNombresReales[f.name];
      // Si el mundo ya tiene a alguien con ese nombre (una promesa que lo
      // sacó por azar), se queda como estaba: el juego distingue por nombre.
      if (real == null || enUso.contains(real)) continue;
      cambios[f.name] = real;
      enUso
        ..remove(f.name)
        ..add(real);
      f.name = real;
    }
    renombrarPeleadores(cambios);
  }

  /// Un renombrado del editor llega a todo lo que la partida guarda por nombre.
  ///
  /// Aviso del jugador: "he ganado a Topuria y la siguiente pelea me lo ofrecen
  /// como campeón; creo que hay un Ilia Topuria y un Ilia Topurava". Al cargar,
  /// el editor renombraba a los peleadores del mundo, pero el historial, el
  /// registro de campeones y la historia del cinturón seguían con el nombre de
  /// antes: el rival al que acababas de ganar ya no contaba como reciente y el
  /// mismo peleador tenía dos identidades.
  void renombrarPeleadores(Map<String, String> cambios) {
    if (cambios.isEmpty) return;
    String n(String s) => cambios[s] ?? s;
    for (final r in currentFighter.history) {
      r.opponentName = n(r.opponentName);
    }
    for (final r in amateurHistory) {
      r.opponentName = n(r.opponentName);
    }
    for (final f in _globalFighters) {
      for (final r in f.history) {
        r.opponentName = n(r.opponentName);
      }
    }
    for (final c in leagueChampions.values) {
      c.fighterName = n(c.fighterName);
    }
    historiaTitulos.updateAll((_, lista) => [
          for (final r in lista)
            cambios.containsKey(r.nombre)
                ? (Reinado(
                    nombre: n(r.nombre),
                    desdeMes: r.desdeMes,
                    desdeAno: r.desdeAno,
                    hastaMes: r.hastaMes,
                    hastaAno: r.hastaAno,
                    defensas: r.defensas))
                : r,
        ]);
    for (int i = 0; i < rivals.length; i++) {
      rivals[i] = n(rivals[i]);
    }
    final Map<String, int> peleas = {
      for (final e in rivalryFights.entries) n(e.key): e.value,
    };
    rivalryFights
      ..clear()
      ..addAll(peleas);
    final Set<String> declinados = _recentlyDeclinedOpponents.map(n).toSet();
    _recentlyDeclinedOpponents
      ..clear()
      ..addAll(declinados);
    final sf = scheduledFight;
    if (sf != null) sf.opponent.name = n(sf.opponent.name);
    final of = currentOffer;
    if (of != null) of.opponent.name = n(of.opponent.name);
    _leagueRosters.clear();
  }

  /// Hay una caída en el ranking por contar.
  bool _caidaPorPublicar = false;

  /// La noticia de la caída tras una derrota, con el puesto que enseña el
  /// ranking. Se escribía al rehacer la lista, pero el mismo día pelean otros
  /// de la división: decía #8 con el ranking enseñando #7. Es el aviso del
  /// jugador "la noticia dice que caigo al 4 y en el ranking salgo el 3", en el
  /// caso que quedaba (1 de cada 20 derrotas en el top 15, medido).
  void _publicarCaida() {
    if (!_caidaPorPublicar) return;
    _caidaPorPublicar = false;
    final League? liga = _ligaDelJugador;
    int puesto = currentFighter.rank;
    if (liga != null) {
      for (final f in getLeagueRanking(liga)) {
        if (identical(f, currentFighter)) puesto = f.rank;
      }
    }
    _addSocialNews('Tras la derrota, ${currentFighter.name} cae al puesto #${puesto == 99 ? 'NR' : puesto}.');
  }

  /// Anota el cambio de campeón en la historia del cinturón.
  void _nuevoCampeon(String key, LeagueChampion c) {
    final LeagueChampion? anterior = leagueChampions[key];
    if (anterior?.fighterName != c.fighterName) {
      final List<Reinado> lista = historiaTitulos.putIfAbsent(key, () => []);
      if (anterior != null) {
        if (lista.isEmpty || lista.last.nombre != anterior.fighterName) {
          lista.add(Reinado(
              nombre: anterior.fighterName, desdeMes: anterior.monthWon, desdeAno: anterior.yearWon));
        }
        _cerrarReinado(lista.last, anterior.defenses);
      }
      lista.add(Reinado(nombre: c.fighterName, desdeMes: c.monthWon, desdeAno: c.yearWon));
      if (lista.length > 40) lista.removeAt(0);
    }
    leagueChampions[key] = c;
  }

  void _cerrarReinado(Reinado r, int defensas) {
    r
      ..hastaMes = month
      ..hastaAno = year
      ..defensas = defensas;
  }

  /// Los campeones de una división, del más reciente al más antiguo.
  List<Reinado> historiaDelCinturon(String acronimo, String peso) {
    final String key = '${acronimo}_$peso';
    final List<Reinado> lista = historiaTitulos.putIfAbsent(key, () => []);
    final LeagueChampion? actual = leagueChampions[key];
    if (actual != null) {
      // Una partida anterior a esta historia ya tiene campeón sin reinado.
      if (lista.isEmpty || lista.last.nombre != actual.fighterName) {
        lista.add(Reinado(nombre: actual.fighterName, desdeMes: actual.monthWon, desdeAno: actual.yearWon));
      }
      lista.last.defensas = actual.defenses;
    }
    return lista.reversed.toList();
  }

  /// Quién lleva el cinturón de una división. `leagueChampions` es la ÚNICA
  /// fuente de verdad: los rangos obedecen a este registro, nunca al revés.
  ///
  /// Había dos verdades —el registro y `rank == 0`— y se desincronizaban. Al
  /// ganar el título, el rango cambiaba pero el registro seguía nombrando al
  /// campeón anterior; de ahí salía verte de contendiente #1 con otro de
  /// campeón, y que una pelea simulada entre NPCs te quitara el cinturón al
  /// mes sin haber peleado.
  ///
  /// Si el registrado ya no está en la división (se retiró, cambió de liga, o
  /// eras tú y te fuiste) el título queda vacante y pasa al mejor situado.
  Fighter? _resolverCorona(League league, List<Fighter> roster) {
    if (roster.isEmpty) return null;
    final String key = '${league.acronym}_${currentFighter.weightClass}';

    final String? registrado = leagueChampions[key]?.fighterName;
    if (registrado != null) {
      for (final f in roster) {
        if (f.name == registrado) return f;
      }
    }

    // Sin registro válido manda quien tenga la corona. El jugador va primero:
    // una partida antigua no guardaba el registro, y su cinturón es de verdad.
    final conCorona = roster.where((f) => f.rank == 0).toList();
    Fighter? nuevo;
    if (conCorona.any((f) => identical(f, currentFighter))) {
      nuevo = currentFighter;
    } else if (conCorona.isNotEmpty) {
      conCorona.sort((a, b) => _rankQuality(b).compareTo(_rankQuality(a)));
      nuevo = conCorona.first;
    } else {
      final clasificados = roster.where((f) => f.rank <= 15).toList()
        ..sort((a, b) => a.rank.compareTo(b.rank));
      if (clasificados.isNotEmpty) nuevo = clasificados.first;
    }
    if (nuevo == null) return null;

    _nuevoCampeon(key, LeagueChampion(
      league.acronym, currentFighter.weightClass, nuevo.name,
      monthWon: month, yearWon: year,
    ));
    if (registrado != null) {
      _addSocialNews('El cinturón de ${league.name} queda vacante. '
          '${nuevo.name} es el nuevo campeón.');
    }
    return nuevo;
  }

  /// La liga a la que pertenece el jugador. Cuando se acaba un contrato,
  /// `currentLeague` queda a null hasta que aceptas la renovación, pero durante
  /// esos días sigues siendo de esa promotora: si no, el campeón desaparecía del
  /// ranking y su título se declaraba vacante sin haber perdido nada.
  League? get _ligaDelJugador => currentLeague ??
      (currentLeagueOffer?.isRenewal == true ? currentLeagueOffer!.league : null);

  /// La promotora del jugador, incluso mientras firma la renovación.
  League? get ligaDelJugador => _ligaDelJugador;

  /// Hombres de Honor, la Contender Series y el torneo amateur no reparten
  /// cinturón. La AFL sí: la real corona campeones en cada peso.
  static bool ligaTieneTitulo(League l) =>
      !const {'HDH', 'DWC', 'IMAF'}.contains(l.acronym);

  /// ¿Se juega un cinturón en esta pelea?
  bool esPeleaPorTitulo(Fighter rival) {
    final liga = _ligaDelJugador;
    if (liga == null || !ligaTieneTitulo(liga)) return false;
    // Una pelea de una noche en otro peso, o a peso pactado, no es por ningún
    // cinturón.
    if (peleaEnOtroPeso || (scheduledFight?.kilosPactados ?? 0) > 0) return false;
    return rival.rank == 0 || currentFighter.rank == 0;
  }

  /// Los títulos y los combates estelares son a cinco asaltos. `maxRounds` no se
  /// asignaba nunca: hasta el cinturón se decidía a tres y no podía existir un
  /// 50-45.
  int asaltosDe(Fighter rival) {
    final League? liga = _ligaDelJugador;
    if (!isProfessional || liga == null || scheduledFight?.isKotsFight == true) return 3;
    if (esPeleaPorTitulo(rival)) return 5;
    // Combate estelar a cinco solo en las ligas que ya tienen cartelera de
    // verdad: en la de entrada, a cinco va únicamente el cinturón.
    final bool estelar = ligaTieneTitulo(liga) && liga.prestige >= 10 &&
        currentFighter.rank <= 5 && rival.rank <= 5;
    return estelar ? 5 : 3;
  }

  /// Deja vacante cualquier título que tuviera el jugador. Al firmar por otra
  /// promotora, o sin renovar, el cinturón se queda en la liga.
  void _soltarCoronas() {
    leagueChampions.removeWhere((key, c) {
      if (c.fighterName != currentFighter.name) return false;
      final List<Reinado>? lista = historiaTitulos[key];
      if (lista != null && lista.isNotEmpty && lista.last.vigente) {
        _cerrarReinado(lista.last, c.defenses);
      }
      return true;
    });
  }

    /// Devuelve el campeón actual de una liga+clase de peso
  LeagueChampion? getChampion(String acronym, String weightClass) {
    if (acronym == 'DWC' ||
        acronym == 'HDH' ||
        acronym == 'IMAF') {
      return null;
    }

    final key = '${acronym}_$weightClass';
    final league = availableLeagues.firstWhere(
      (l) => l.acronym == acronym,
      orElse: () => availableLeagues.first,
    );

    // En la división del jugador se pasa siempre por el ranking: es lo que deja
    // registro y rangos de acuerdo.
    if (weightClass == currentFighter.weightClass) {
      getLeagueRanking(league);
      return leagueChampions[key];
    }

    if (!leagueChampions.containsKey(key)) {
      final roster = _getFightersForLeague(league);

      Fighter? champ;
      try {
        champ = roster.firstWhere((f) => f.rank == 0);
      } catch (_) {
        champ = null;
      }

      if (champ == null) return null;

      _nuevoCampeon(key, LeagueChampion(
        acronym, weightClass, champ.name,
        monthWon: month, yearWon: year,
      ));
    }
    return leagueChampions[key];
  }

    /// Simula peleas de título NPC ~2 veces al año por liga
  void _simulateNpcTitleFights() {
    final rng = Random();
    for (final league in availableLeagues) {
      if (!ligaTieneTitulo(league)) continue;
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

      // Si el campeón es el jugador, no simulamos en background
      if (champion.fighterName == currentFighter.name) continue;

      // Con la pelea por el título ya firmada, el cinturón no se juega antes.
      // Tampoco con la oferta encima de la mesa: te ofrecían al campeón y esa
      // misma semana perdía el cinturón en una pelea simulada.
      final String? firmado = scheduledFight?.opponent.name;
      final String? ofrecido = currentOffer?.opponent.name;
      if (champion.fighterName == firmado || champion.fighterName == ofrecido) continue;

      // Si el aspirante número uno eres tú, el cinturón te espera: no se lo
      // juega otro por detrás.
      if (_ligaDelJugador?.acronym == league.acronym && currentFighter.rank == 1) continue;

      // Solo NPCs. El aspirante se elegía entre TODO el ranking, incluido el
      // jugador: si estabas en el top 5 te podían meter en esta pelea simulada,
      // sumarte una derrota sin haber pisado el octógono, o darte el cinturón.
      // Tampoco opta quien acaba de perder contigo: le ganabas al #1, bajaba a
      // #2, y en semanas era el aspirante y te lo ofrecían como campeón.
      final Set<String> teAcabanDePerder =
          currentFighter.history.take(3).map((r) => r.opponentName).toSet();
      final npcs = roster
          .where((f) => f.name != currentFighter.name && f.name != firmado && f.name != ofrecido)
          .toList();
      if (npcs.length < 2) continue;

      // Encontrar los objetos reales para cambiarles el rango
      Fighter? champObj;
      Fighter? challObj;
      try { champObj = npcs.firstWhere((f) => f.name == champion.fighterName); } catch (e) {}
      try {
        challObj = npcs.firstWhere((f) =>
            f.name != champion.fighterName && f.rank > 0 && f.rank <= 5 &&
            !teAcabanDePerder.contains(f.name));
      } catch (e) {}
      challObj ??= npcs.firstWhere(
          (f) => f.name != champion.fighterName && !teAcabanDePerder.contains(f.name),
          orElse: () => npcs.last);

      // Resultado aleatorio: 60% gana el campeón
      final bool champWins = rng.nextInt(100) < 60;
      if (champObj != null) {
        _anotarPeleaNpc(champWins ? champObj : challObj, champWins ? challObj : champObj,
            league, rng, titulo: true);
      }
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
          // Si el aspirante venía de fuera del top 15, el excampeón no se va
          // con él: sigue siendo el primer contendiente.
          int oldRank = challObj.rank;
          challObj.rank = 0;
          champObj.rank = oldRank >= 1 && oldRank <= 15 ? oldRank : 1;
        }

        // Nuevo campeón
        _nuevoCampeon(key, LeagueChampion(
          league.acronym, currentFighter.weightClass, challObj.name,
          monthWon: month, yearWon: year,
        ));
        _addPost(
          author: '${league.name} Oficial',
          handle: '@${league.acronym.toLowerCase()}official',
          content: '[C] ¡NUEVO CAMPEÓN! ${challObj.name} destrona a ${champion.fighterName} y se convierte en el nuevo campeón de ${league.name}. #NuevoRey',
        );
      }
    }
  }

  /// Actualiza el campeón si el jugador gana, defiende o pierde el título
  void checkAndUpdateChampion(bool playerWon, Fighter rival) {
    if (currentLeague == null) return;
    final String key = '${currentLeague!.acronym}_${currentFighter.weightClass}';

    // Deja registro y rangos de acuerdo antes de mover nada.
    getLeagueRanking(currentLeague!);

    // Obtenemos el roster completo de NPCs de esta liga
    final List<Fighter> roster = _getFightersForLeague(currentLeague!);

    // La pelea firmada se guarda aparte del roster: tras recargar la partida,
    // `rival` es una COPIA y bajarle el rango a ella dejaba al antiguo campeón
    // intacto en la liga, con dos coronas a la vez. Se trabaja siempre con el
    // peleador real.
    final Fighter opponent = roster.firstWhere(
      (f) => f.name == rival.name,
      orElse: () => rival,
    );
    final bool eraCampeon = currentFighter.rank == 0;
    _mundoForzado = true;

    if (playerWon) {
      opponent.losses++; // Actualizar record real del rival
      // SI GANAS AL CAMPEÓN (Rank 0) Y TÚ AÚN NO ERES CAMPEÓN
      if (opponent.rank == 0 && !eraCampeon) {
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
        _nuevoCampeon(key, LeagueChampion(currentLeague!.acronym, currentFighter.weightClass, currentFighter.name, monthWon: month, yearWon: year));
        _weeksSinceLastTitleFight[key] = 0;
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
      // Ganar el cinturón no es defenderlo: solo cuenta si ya lo tenías.
      // Se anota en la ficha (lo que sale al retirarte) y en el registro del
      // cinturón (lo que enseña el ranking). Antes solo en la ficha: dos
      // defensas y el ranking seguía diciendo 0.
      if (eraCampeon) {
        currentFighter.titleDefenses++;
        final LeagueChampion? reg = leagueChampions[key];
        if (reg != null && reg.fighterName == currentFighter.name) reg.defenses++;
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
            if (f.rank >= 1 && f.rank < 15) {
              f.rank++;
            } else if (f.rank == 15) f.rank = 99;
          }
        }
        currentFighter.rank = 1;
        opponent.rank = 0; // El rival se convierte en campeón
        _nuevoCampeon(key, LeagueChampion(
          currentLeague!.acronym, currentFighter.weightClass, opponent.name,
          monthWon: month, yearWon: year,
        ));
        // El reloj de la división vuelve a cero: sin esto, el nuevo campeón
        // podía perder el cinturón en una pelea simulada ese mismo día.
        _weeksSinceLastTitleFight[key] = 0;
        _addSocialNews("¡${opponent.name} destrona a ${currentFighter.name}! Nuevo campeón de ${currentLeague!.name}.");
        _addSocialNews("Derrota para ${currentFighter.name}. Los fans esperan su reacción.");
      } else if (currentFighter.rank <= 15) {
        // Se rehace la lista de una vez. Antes se empujaba hacia abajo a los
        // de detrás sin cerrar el hueco que dejabas: la noticia decía #4 y, al
        // compactar el ranking, salías #3. Y quien te ganaba desde más abajo
        // no ganaba nada.
        final int antes = currentFighter.rank;
        final List<Fighter> lista = roster
            .where((f) => f.name != currentFighter.name && f.name != opponent.name &&
                f.rank >= 1 && f.rank <= 15)
            .toList()
          ..sort((a, b) => a.rank.compareTo(b.rank));
        if (opponent.rank == 99 || opponent.rank > antes) {
          // Te gana uno que iba por detrás: se queda tu puesto.
          lista.insert((antes - 1).clamp(0, lista.length), opponent);
        } else if (opponent.rank >= 1) {
          lista.insert((opponent.rank - 1).clamp(0, lista.length), opponent);
        }
        // Dos puestos más abajo; si eso te saca del top 15, te quedas sin ranking.
        if (antes + 2 <= 15) {
          lista.insert((antes + 1).clamp(0, lista.length), currentFighter);
        } else {
          currentFighter.rank = 99;
        }
        for (int i = 0; i < lista.length; i++) {
          lista[i].rank = i < 15 ? i + 1 : 99;
        }
        // La noticia se escribe al acabar el día, con el ranking ya al día.
        _caidaPorPublicar = true;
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

    // Se renueva al valor de mercado de HOY: quien firmó siendo un don nadie y
    // ahora es campeón no cobra lo mismo. Nunca baja de lo que ya cobraba.
    final catalogo = _allPossibleSponsors
        .where((s) => s.name == contract.sponsor.name)
        .toList();
    if (catalogo.isNotEmpty) {
      final int nuevo = valorDeMarca(catalogo.first);
      if (nuevo > contract.sponsor.monthlyIncome) {
        contract.sponsor = Sponsor(contract.sponsor.name,
            contract.sponsor.description, nuevo, contract.sponsor.minReputation);
      }
    }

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

    if (currentLeague?.acronym != targetLeague.acronym) {
      _soltarCoronas();
      currentFighter.rank = 99;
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
    String detalle = '',
    bool decisionPolemica = false,
    String bono = '',
  }) {
    final player = currentFighter;
    // Quien no dio el peso en una pelea por el título no puede ganarlo.
    final String? sinTitulo = pesaje?.sinTitulo;
    // La mitad es por pelear y la otra mitad por ganar, como en casi todas las
    // promotoras. Antes se cobraba entera pasara lo que pasara.
    final bool cobraEntera = playerWon && !isDraw && winMethod != 'NC';
    apuntar('Bolsas', cobraEntera ? finalPurse : finalPurse ~/ 2);

    // ── BONO DE LA NOCHE ──
    int dineroBono = 0;
    if (bono.isNotEmpty) {
      final String liga = currentLeague?.acronym ?? '';
      // Fuera de las grandes, media bolsa de la promotora: 5.000 fijos eran
      // seis bolsas de la AFL.
      final int base = currentLeague?.basePurse ?? 800;
      dineroBono = liga == 'UFA'
          ? 50000
          : (liga == 'PFC' || liga == 'ONI' ? 20000 : ((base * 0.5) / 50).round().clamp(5, 300) * 50);
      apuntar('Bonos', dineroBono);
      player.gainFollowers(6000);
      addSocialNews('$bono para ${player.name}: +\$$dineroBono.');
    }
    fightsLeftOnContract -= 1;

    // ── PPV SHARE ──
    // Solo cobra parte del PPV quien encabeza: el campeón de la UFA o una pelea
    // por su título. Antes la cobraba cualquier victoria en la UFA, la PFC,
    // ONI y hasta la Contender, que no tienen PPV.
    int ppvBonus = 0;
    if (playerWon && !isDraw) {
      final league = currentLeague;
      if (league?.acronym == 'UFA' && (player.rank == 0 || esPeleaPorTitulo(opponent))) {
        ppvBonus = 50000 + Random().nextInt(150000);
      }
      if (ppvBonus > 0) {
        apuntar('Bonos', ppvBonus);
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
    final bool sinResultado = winMethod == 'NC';
    if (sinResultado) {
      // No cuenta en el récord: ni corta la racha ni suma empate.
    } else if (isDraw) {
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
      _aplicarSecuelas(winMethod);
    }

    // ── LO QUE TE DEJA LA PELEA ──
    // Va después de wins/kos/subs para que el ratio de finalizaciones ya
    // cuente la de hoy.
    String? breakthroughNotice;
    if (!isDraw) {
      applyFightExperience(playerWon, winMethod);
      breakthroughNotice = tryCareerBreakthrough(playerWon, winMethod, opponent);
    }

    // Hay que mirarlo ANTES: checkAndUpdateChampion mueve los rangos.
    final bool isTitleFight = esPeleaPorTitulo(opponent);

    player.history.insert(
        0,
        FightRecord(
          opponentName: opponent.name,
          result: sinResultado ? 'NC' : (isDraw ? 'D' : (playerWon ? 'W' : 'L')),
          method: winMethod,
          round: round,
          leagueName: currentLeague?.name ?? '',
          detalle: detalle,
          ano: year,
          mes: month,
          media: player.mediaGeneral,
          porTitulo: isTitleFight,
          bono: bono,
        ));

    // El rival también la recuerda: es lo que se ve en su ficha.
    final Fighter rivalDelMundo = _globalFighters.firstWhere(
        (f) => f.name == opponent.name, orElse: () => opponent);
    anotarPelea(
        rivalDelMundo,
        FightRecord(
          opponentName: player.name,
          result: sinResultado ? 'NC' : (isDraw ? 'D' : (playerWon ? 'L' : 'W')),
          method: winMethod,
          round: round,
          leagueName: currentLeague?.name ?? '',
          ano: year,
          mes: month,
          porTitulo: isTitleFight,
        ));

    if (decisionPolemica) _reaccionarAPolemica(opponent, playerWon);

    // Un empate no mueve el ranking ni el cinturón: el campeón retiene.
    if (peleaEnOtroPeso) {
      // Una pelea de una noche en otro peso no mueve el ranking de ninguna de
      // las dos categorías. El récord del rival, sí.
      final Fighter rival = delMundo(opponent.name) ?? opponent;
      if (!isDraw && !sinResultado) {
        if (playerWon) {
          rival.losses++;
        } else {
          rival.wins++;
        }
      }
      if (playerWon && !isDraw && pesoDeLaPelea != player.weightClass &&
          limiteKg(pesoDeLaPelea) > limiteKg(player.weightClass)) {
        bonusReputation += 3;
        _addSocialNews('${player.name} sube de peso y gana. Ya se habla de él en dos categorías.');
      }
    } else if (!isDraw) {
      if (isTitleFight && sinTitulo != null) {
        _tituloConPesoFallado(playerWon, opponent, sinTitulo);
      } else {
        checkAndUpdateChampion(playerWon, opponent);
      }
    }
    updatePromoterSatisfaction(playerWon, isDraw);
    resolveTrashTalkAfterFight(playerWon);

    if (!isDraw) {
      final bool isRivalFight = rivals.contains(opponent.name);
      updatePressRating(playerWon, winMethod,
          isTitleFight: isTitleFight, isRival: isRivalFight);
      if (isRivalFight) recordRivalryFight(opponent);
    }

    checkAchievements();

    scheduledFight = null;
    weeksSinceLastFight = 0;
    advanceWeek();
    _publicarCaida();

    if (fightsLeftOnContract == 0) evaluateContractRenewal(originalContractSize);

    // Deshacer el corte de peso: sus efectos eran SOLO para este combate.
    clearWeightCutEffects();
    // Segundo peso fallado: la promotora te sube de categoría.
    if (subidaObligada) _subirPorPeso();

    return FightSettlement(
      ppvBonus: ppvBonus,
      perkUnlocked: perkUnlocked,
      breakthroughNotice: breakthroughNotice,
      dineroBono: dineroBono,
    );
  }

  /// Lo que has dicho en la rueda de prensa ya es noticia.
  String responderPrensa(RespuestaPrensa r, Fighter rival) {
    final f = currentFighter;
    pressRating = (pressRating + r.prensa).clamp(0, 100);
    f.morale = (f.morale + r.moral).clamp(0, 100);
    if (r.seguidores > 0) f.gainFollowers(r.seguidores);
    if (r.calienta && !rivals.contains(rival.name)) rivals.add(rival.name);
    final String titular =
        r.titular.replaceAll('{yo}', f.name).replaceAll('{rival}', rival.name);
    _addSocialNews(titular);
    return titular;
  }

  /// Todas las peleas contra cada nombre con historia, de la última a la primera.
  List<CaraACara> get carasACara {
    final Map<String, List<FightRecord>> porRival = {};
    for (final r in currentFighter.history) {
      porRival.putIfAbsent(r.opponentName, () => []).add(r);
    }
    return [
      for (final e in porRival.entries)
        if (e.value.length >= 2 || rivals.contains(e.key))
          CaraACara(e.key, e.value, esRival: rivals.contains(e.key)),
    ];
  }

  /// La revancha la pide quien ha perdido o quien tiene una cuenta pendiente: a
  /// diferencia del callout, no exige venir de un KO.
  String pedirRevancha(String nombre) {
    if (scheduledFight != null) return 'Ya tienes una pelea firmada.';
    if (currentOffer != null) return 'Ya tienes una oferta encima de la mesa.';
    final League? liga = currentLeague;
    if (liga == null || fightsLeftOnContract <= 0) {
      return 'Necesitas contrato activo para pedir la revancha.';
    }
    final Fighter? rival = _getFightersForLeague(liga)
        .where((f) => f.name == nombre && !identical(f, currentFighter))
        .firstOrNull;
    if (rival == null) return '$nombre ya no pelea en ${liga.name}.';

    final List<FightRecord> peleas =
        currentFighter.history.where((r) => r.opponentName == nombre).toList();
    if (peleas.isEmpty || peleas.first.result == 'W' && !peleas.first.detalle.contains('Dividida')) {
      return 'Tu última pelea con $nombre la ganaste con claridad: no hay revancha que vender.';
    }

    int tWeek = week, tMonth = month, tYear = year;
    final int semanas = 6 + Random().nextInt(5);
    for (int i = 0; i < semanas; i++) {
      tWeek++;
      if (tWeek > 15) {
        tWeek = 1;
        tMonth++;
        if (tMonth > 12) {
          tMonth = 1;
          tYear++;
        }
      }
    }
    currentOffer = FightOffer(rival, tWeek, tMonth, tYear, currentContractPurse);
    _addSocialNews('${currentFighter.name} pide la revancha a $nombre. La promotora se pone a ello.');
    return 'La promotora acepta. Recibirás la oferta formal contra $nombre.';
  }

  /// Monta la gala del año que termina. Solo la hay si estás nominado: si no, el
  /// año se cierra con una noticia.
  void _prepararGala(int ano) {
    final f = currentFighter;
    if (!isProfessional || f.history.isEmpty) return;
    final List<FightRecord> delAno = f.history.where((r) => r.ano == ano).toList();
    final rng = Random();

    final League? liga = _ligaDelJugador;
    final double nivel = liga?.acronym == 'UFA'
        ? 1.0
        : (liga?.acronym == 'PFC' || liga?.acronym == 'ONI' ? 0.7 : 0.4);

    final List<Fighter> elite = _globalFighters
        .where((x) => x.rank <= 3 && !identical(x, f))
        .where((x) => const {'UFA', 'PFC', 'ONI'}.contains(x.leagueTag))
        .toList()
      ..shuffle(rng);
    if (elite.length < 3) return;
    int siguiente = 0;
    NominadoPremio otro(double nota) {
      final x = elite[siguiente++ % elite.length];
      return NominadoPremio(
        nombre: x.name,
        detalle: '${x.leagueTag}, ${x.wins}-${x.losses}',
        nota: nota,
      );
    }

    PremioGala? premio(String titulo, String lema, double nota, String detalle) {
      if (nota < 45) return null;
      return PremioGala(
        titulo: titulo,
        lema: lema,
        nominados: [
          NominadoPremio(nombre: f.name, detalle: detalle, nota: nota, eresTu: true),
          for (int i = 0; i < 3; i++) otro(50.0 + rng.nextInt(45)),
        ]..sort((a, b) => b.nota.compareTo(a.nota)),
      );
    }

    final List<FightRecord> ganadas = delAno.where((r) => r.result == 'W').toList();
    final int perdidas = delAno.where((r) => r.result == 'L').length;
    final int acabadas = ganadas.where((r) => isFinishMethod(r.method)).length;
    final int titulos = ganadas.where((r) => r.porTitulo).length;

    double mejorFinal(bool Function(FightRecord) tipo) {
      double mejor = 0;
      for (final r in ganadas.where(tipo)) {
        mejor = max(mejor, (34 + (4 - r.round.clamp(1, 4)) * 12 + (r.porTitulo ? 16 : 0)) * nivel);
      }
      return mejor;
    }

    final FightRecord? guerra = delAno.where((r) => r.bono == bonoPelea).firstOrNull;
    final bool joven = f.age <= 27 && f.proFights <= 12;

    final List<PremioGala> premios = [
      premio('Peleador del año', 'Quien mejor ha estado de enero a diciembre',
          (ganadas.length * 16 + acabadas * 9 + titulos * 40 - perdidas * 16) * nivel,
          '${ganadas.length}-$perdidas este año, $acabadas antes del límite'),
      premio('KO del año', 'El nocaut que más veces se ha repetido',
          mejorFinal((r) => isKoMethod(r.method)), 'Tu mejor nocaut del año'),
      premio('Sumisión del año', 'La llave más limpia de la temporada',
          mejorFinal((r) => r.method == 'SUB'), 'Tu mejor sumisión del año'),
      if (joven)
        premio('Revelación del año', 'El nombre que nadie conocía en enero',
            (ganadas.length * 22 + (perdidas == 0 ? 12 : 0)) * max(nivel, 0.7),
            '${f.age} años, ${f.wins}-${f.losses} de récord'),
      if (guerra != null)
        premio('Pelea del año', 'La noche que nadie se pudo sentar',
            (66 + (guerra.porTitulo ? 16 : 0)) * max(nivel, 0.7), 'Contra ${guerra.opponentName}'),
    ].whereType<PremioGala>().toList();

    if (premios.isEmpty) {
      _addSocialNews('${elite.first.name} es el Peleador del Año $ano.');
      return;
    }

    // Proporcional a la promotora: 16.000 por un premio en la AFL eran diez
    // bolsas.
    final int dinero = liga?.acronym == 'UFA'
        ? 40000
        : (liga?.acronym == 'PFC' || liga?.acronym == 'ONI'
            ? 25000
            : (liga?.basePurse ?? 800).clamp(800, 15000));
    for (final p in premios) {
      if (!p.ganaste) continue;
      palmares.insert(0, PremioGanado(ano, p.titulo));
      apuntar('Premios', dinero);
      bonusReputation += 2;
      f.gainFollowers(25000);
      _addSocialNews('${f.name} gana el premio a ${p.titulo} de $ano.');
    }
    galaPendiente = GalaAnual(ano: ano, premios: premios, dineroPorPremio: dinero);
  }

  /// La prensa vio otra pelea distinta a la de los jueces. Si te han robado te
  /// llevas la simpatía del público; si el regalo te lo han hecho a ti, los
  /// abucheos. En los dos casos el rival queda pendiente.
  void _reaccionarAPolemica(Fighter rival, bool ganaste) {
    final f = currentFighter;
    if (!rivals.contains(rival.name)) rivals.add(rival.name);
    if (ganaste) {
      pressRating = (pressRating - 3).clamp(0, 100);
      _addPost(
        author: 'MMA Update',
        handle: '@mmamgr',
        content: 'Tarjetas polémicas: casi toda la prensa vio ganar a ${rival.name}, '
            'pero los jueces se la dan a ${f.name}. Ya se pide la revancha.',
      );
    } else {
      pressRating = (pressRating + 3).clamp(0, 100);
      f.gainFollowers(12000);
      _addPost(
        author: 'MMA Update',
        handle: '@mmamgr',
        content: 'Robo en las tarjetas: casi toda la prensa dio ganador a ${f.name}. '
            'Los aficionados piden la revancha contra ${rival.name}.',
      );
    }
  }

  /// Lo que deja una derrota por finalización. Es el ÚNICO sitio que lo aplica.
  ///
  /// Lo cobraban a la vez el motor y este Manager, así que un KO quitaba 10 de
  /// barbilla en vez de 5 (medido: 42 de 42) y la retirada por daño llegaba con
  /// tres nocauts. Una parada por cortes no deja daño cerebral: no resta nada.
  void _aplicarSecuelas(String metodo) {
    final String m = metodo.toUpperCase();
    if (m.contains('CORTES') || m.contains('TOALLA')) return;
    if (isKoMethod(metodo)) {
      currentFighter.takePermanentDamage(1);
    } else if (m.contains('SUB')) {
      currentFighter.takePermanentDamage(2);
    }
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
        rachaParaVolver[acronym] = isUFA ? 3 : 2;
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
        rachaParaVolver[acronym] = isUFA ? 3 : 2;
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
    // Cada renovación multiplicaba la anterior y no había techo: un veterano
    // de la UFA cobraba siete millones al año.
    newPurse = min(newPurse, techoDeBolsa(currentLeague!));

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

  /// Cuenta atrás de las recaídas. Corre con el calendario, pero ya no puede
  /// lesionar a nadie: antes este mismo tick tiraba el dado de recaída en
  /// CADA avance, también al descansar, y por eso uno podía "lesionarse
  /// descansando". Una rodilla tocada se resiente al exigirle, no en el sofá.
  void _tickChronicCooldowns() {
    for (final ci in currentFighter.chronicInjuries) {
      if (ci.flaredWeeks > 0) ci.flaredWeeks--;
    }
  }

  /// Recaída de una crónica. Solo se tira en sesiones de trabajo. Devuelve la
  /// baja en avances, o 0 si esta vez la zona aguanta.
  ///
  /// Una grave recae ~3 veces más que una leve y la fatiga lo dispara: es la
  /// forma de que no salga gratis apretar siempre con un cuerpo tocado.
  int _tirarRecaida(Random rng) {
    if (!isProfessional) return 0;
    for (final ci in currentFighter.chronicInjuries) {
      if (ci.flaredWeeks > 0) continue;
      final double prob = ci.peso * 0.12 + fatigue * 0.005;
      if (rng.nextDouble() * 100 >= prob) continue;

      ci.flaredWeeks = 20 + rng.nextInt(ci.peso * 10);
      final int baja = ci.peso >= 3 ? 2 : 1;
      _addSocialNews('${currentFighter.name} arrastra molestias: '
          'le ha vuelto a dar la ${_nombreZona(ci.location)}. '
          '${baja * 2} días de parón.');
      return baja;
    }
    return 0;
  }

  /// Baja de una lesión, en avances. Medido antes de este reparto: 9-12
  /// lesiones al año con rutina normal y todas de 4 a 8 días. Lo que se ve en
  /// un gimnasio de verdad son sobre todo molestias de un par de días, y muy
  /// de vez en cuando algo que te para de verdad.
  int _sortearBaja(Random rng) {
    final int d = rng.nextInt(100);
    if (d < 70) return 1 + rng.nextInt(2); // molestia: 2-4 días
    if (d < 95) return 3 + rng.nextInt(3); // lesión: 6-10 días
    return 8 + rng.nextInt(5); //             seria: 16-24 días
  }

  /// Las secuelas salen de lesiones que importan, no de cualquier tirón. Se
  /// creaban en el 30% de las lesiones de entrenamiento: 1,7 al año.
  void _quizaCronificar(int baja, Random rng) {
    if (currentFighter.chronicInjuries.length >= 3) return;
    final int prob = baja >= 8 ? 40 : (baja >= 3 ? 6 : 0);
    if (rng.nextInt(100) >= prob) return;
    final locs = InjuryLocation.values;
    currentFighter.chronicInjuries.add(ChronicInjury(
      locs[rng.nextInt(locs.length)],
      baja >= 8 ? InjurySeverity.grave : InjurySeverity.moderada,
    ));
  }

  /// Dado de lesión de una sesión de trabajo. Si pasa algo aplica la baja,
  /// cancela la pelea si no llegas, avanza el día y devuelve el texto. Si no
  /// pasa nada devuelve null y la sesión sigue.
  String? _lesionDeSesion(double base, String etiqueta, Random rng) {
    int baja = 0;
    String titulo = etiqueta;
    if (rng.nextDouble() * 100 < _sessionInjuryRisk(base)) {
      baja = _sortearBaja(rng);
      _quizaCronificar(baja, rng);
    } else {
      baja = _tirarRecaida(rng);
      titulo = 'RECAÍDA';
    }
    if (baja == 0) return null;

    if (injuredWeeks < baja) injuredWeeks = baja;
    final int dias = baja * 2;

    if (scheduledFight != null && weeksUntilFight() <= injuredWeeks) {
      final String opp = scheduledFight!.opponent.name;
      final bool wasImmaf = !isProfessional;
      scheduledFight = null;
      assignedReferee = null;
      if (wasImmaf) _eliminateFromImmafByInjury();
      advanceWeek();
      final String extra = wasImmaf ? ' Has sido eliminado del IMAF.' : '';
      return '$titulo: $dias días de baja. Combate vs $opp CANCELADO.$extra';
    }
    advanceWeek();
    return '$titulo: Baja médica de $dias días.';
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

  /// Riesgo de lesión de una sesión, en % (0-15). [base] es el riesgo de esa
  /// actividad para un peleador de referencia (resistencia 70) y sin fatiga.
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
    // La fatiga es el gran multiplicador, y crece con el cuadrado: entrenar
    // fresco casi no tiene riesgo (x1,25 al 20%) y apretar reventado sí que
    // lo tiene (x5 al 80%). La lesión tiene que sentirse como consecuencia de
    // lo que has hecho, no como un impuesto por entrenar.
    final double f = fatigue / 40.0;
    final double fatMod = 1.0 + f * f;
    // Lo que ya está roto se vuelve a romper: tres lesiones graves arrastradas
    // (carga 9) casi duplican el riesgo de la siguiente.
    final double cronMod = 1.0 + currentFighter.chronicBurden * 0.10;
    return (base * resMod * fatMod * cronMod).clamp(0.0, 15.0);
  }

  /// Riesgo base de cada actividad, calibrado para 1-2 lesiones al año con
  /// una rutina sensata (eran 9-12). El sparring escala con la calidad del
  /// compañero: un campeón mundial te machaca de verdad.
  static const double kInjuryRiskTraining = 0.7;
  static const double kInjuryRiskCamp     = 0.85;
  double _sparringInjuryBase(int qualityLevel) => 0.8 + qualityLevel * 0.4;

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
    if (currentValue < 58) {
      curve = 0.85;  // Early: sube, pero no trivial
    } else if (currentValue < 62) curve = 0.65;  // Ya cuesta a 60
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
    // Una sesión jugada (minijuegos) vale de ×0,7 a ×1,3; simulada, ×1.
    // A dieta fuerte se entrena peor.
    rawChance *= _calidadSesion * _factorDeDieta;
    return rawChance.clamp(1.0, 55.0).toInt();
  }

  /// La calidad de la sesión en curso: 1 simulada, de 0,7 a 1,3 jugada.
  double _calidadSesion = 1.0;

  String _conCalidad(double calidad, String Function() sesion) {
    _calidadSesion = calidad.clamp(0.5, 1.5);
    try {
      return sesion();
    } finally {
      _calidadSesion = 1.0;
    }
  }

  /// Entrena hasta dos sub-habilidades. [calidad]: la de la sesión si se juega
  /// el minijuego (de 0,7 a 1,3); simulada, 1.
  String trainSubSkills(List<String> subSkillKeys, {double calidad = 1.0}) =>
      _conCalidad(calidad, () => _entrenar(subSkillKeys));

  /// Un día de campamento entrenando. [calidad], como en [trainSubSkills].
  String conductCampWeekTrainingMulti(List<String> subSkillKeys, {double calidad = 1.0}) =>
      _conCalidad(calidad, () => _entrenarCamp(subSkillKeys));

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
    if ((strikingFocus || sparringBonus) && rng.nextInt(100) < (baseChance ~/ 2) && f.chin < f.maxChin) {
      f.chin = (f.chin + 1).clamp(1, f.maxChin);
    }
    // Poder: striking y grappling explosivo
    if ((strikingFocus || grapplingFocus) && rng.nextInt(100) < (baseChance ~/ 2) && f.power < f.maxPower) {
      f.power = (f.power + 1).clamp(1, f.maxPower);
    }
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
    if (rng.nextInt(100) < (baseChance ~/ 4)) {
      f.discipline = (f.discipline + 1).clamp(1, 100);
    }
  }

  /// Por qué no se puede entrenar ahora mismo, o null si se puede.
  ///
  /// Aviso del jugador: "he creado mi academia y no me deja avanzar días
  /// entrenando fuera del campamento; descansando sí". Construir la academia
  /// deja `currentGym` en null a propósito (para no cobrar dos cuotas) y esta
  /// comprobación solo miraba el gimnasio de alquiler. Además fallaba en
  /// silencio: el botón no decía nada.
  String? motivoParaNoEntrenar(List<String> subSkillKeys) {
    if (injuredWeeks > 0) return 'Estás lesionado. Debes descansar.';
    if (currentGym == null && playerGym == null) return 'Únete a un gimnasio primero.';
    if (fatigue >= 100) return 'Estás exhausto. Descansa antes de entrenar.';
    if (subSkillKeys.isEmpty) return 'Selecciona al menos 1 habilidad para entrenar.';
    return null;
  }

  String _entrenar(List<String> subSkillKeys) {
    final String? motivo = motivoParaNoEntrenar(subSkillKeys);
    if (motivo != null) return motivo;

    currentFighter.initSubSkills();
    Random rng = Random();

    final String? lesion =
        _lesionDeSesion(kInjuryRiskTraining, 'LESIÓN', rng);
    if (lesion != null) return lesion;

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
    _sesionDeFuerza = true;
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

    apuntar('Entrenamiento', -cost);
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
    _sesionDeFuerza = true;
    advanceWeek();

    String skillName = kSubSkillNames[subSkillKey] ?? subSkillKey;
    return improved
        ? 'Sesion de camp excelente. $skillName sube a ${currentFighter.subSkills[subSkillKey]!}. (Fatiga: ${fatigue.toInt()}%)'
        : 'Sesión de camp intensa. Sin mejoras visibles en $skillName. (Fatiga: ${fatigue.toInt()}%)';
  }

  /// Camp semana: entrena hasta 3 sub-habilidades (versión multi).
  String _entrenarCamp(List<String> subSkillKeys) {
    if (scheduledFight == null) return 'No hay pelea agendada para el campamento.';
    if (injuredWeeks > 0) return 'Estas lesionado. Solo puedes descansar.';
    if (subSkillKeys.isEmpty) return 'Selecciona al menos 1 habilidad para el camp.';

    currentFighter.initSubSkills();
    Random rng = Random();

    // El camp aprieta más que el entrenamiento normal: riesgo algo mayor
    final String? lesionCamp =
        _lesionDeSesion(kInjuryRiskCamp, 'LESIÓN EN EL CAMP', rng);
    if (lesionCamp != null) return lesionCamp;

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
    _sesionDeFuerza = true;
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
    final String? lesionSparring = _lesionDeSesion(
        _sparringInjuryBase(partner.qualityLevel), 'LESIÓN EN SPARRING', rng);
    if (lesionSparring != null) return lesionSparring;

    apuntar('Entrenamiento', -partner.cost);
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
    _sesionDeFuerza = true;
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
    _avanzarDescansando();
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
    apuntar('Negocios', -playerGymBuildCost);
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
    apuntar('Negocios', -cost);
    playerGym!.level++;
    playerGym!.baseMonthlyMaintenanceCost += 2000 * (playerGym!.level - 1);
    _addSocialNews('${playerGym!.name} sube a Nivel ${playerGym!.level}: ${playerGym!.levelLabel}.');
    return '¡Mejora completada! Tu gym: ${playerGym!.levelLabel}.';
  }

  String hireCoach(Coach coach) {
    if (playerGym == null) return 'Primero construye tu gimnasio.';
    if (playerGym!.coaches.any((c) => c.name == coach.name)) return '${coach.name} ya está en el staff.';
    if (currentFighter.reputation < coach.minReputation) {
      return 'Necesitas ${coach.minReputation} de reputación para contratar a ${coach.name}.';
    }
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
    apuntar('Negocios', -facility.cost);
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

  /// Deja la pelea entre dos peleadores del mundo en el historial de ambos.
  void _anotarPeleaNpc(Fighter ganador, Fighter perdedor, League liga, Random rng,
      {bool titulo = false}) {
    final double d = rng.nextDouble();
    final String metodo = d < 0.32 ? 'KO' : (d < 0.52 ? 'SUB' : 'DEC');
    final int asalto = metodo == 'DEC' ? (titulo ? 5 : 3) : 1 + rng.nextInt(titulo ? 5 : 3);
    for (final (yo, otro, res) in [(ganador, perdedor, 'W'), (perdedor, ganador, 'L')]) {
      anotarPelea(
          yo,
          FightRecord(
            opponentName: otro.name,
            result: res,
            method: metodo,
            round: asalto,
            leagueName: liga.name,
            ano: year,
            mes: month,
            porTitulo: titulo,
          ));
    }
  }

  void _simulateNpcRankedFights() {
    final rng = Random();
    for (final league in availableLeagues) {
      if (league.prestige < kPrestigioPeleasSemanales) continue;
      final roster = getLeagueRanking(league);
      if (roster.length < 4) continue;
      // Era un 15% por avance: más de cinco peleas al año por cada top 10.
      if (rng.nextInt(100) >= 7) continue;
      // Tu rival firmado está en su campamento: no pelea con nadie hasta la fecha.
      final String? firmado = scheduledFight?.opponent.name;
      final eligible = roster.where((f) =>
          f.name != currentFighter.name && f.name != firmado &&
          f.rank >= 1 && f.rank <= 10).toList();
      if (eligible.length < 2) continue;
      eligible.shuffle(rng);
      final fA = eligible[0];
      // Si el top 10 solo pelea entre sí es suma cero: a la larga todos rondan
      // el 50% y sale un #3 con 18-19. La mitad de las veces se mide con alguien
      // de abajo, que es de donde sale el récord de los que están arriba.
      final abajo = roster.where((f) =>
          f.name != currentFighter.name && f.name != firmado && f.rank > 10).toList();
      final bool contraAbajo = abajo.isNotEmpty && rng.nextBool();
      final Fighter fB =
          contraAbajo ? abajo[rng.nextInt(abajo.length)] : eligible[1];
      final scoreA = (fA.striking + fA.grappling + fA.cardio) + rng.nextInt(40);
      final scoreB = (fB.striking + fB.grappling + fB.cardio) + rng.nextInt(40);
      final winner = scoreA >= scoreB ? fA : fB;
      final loser  = scoreA >= scoreB ? fB : fA;
      winner.wins++; loser.losses++;
      _anotarPeleaNpc(winner, loser, league, rng);
      // Esta rama iba detrás del intercambio de puestos y nunca se ejecutaba: un
      // sin ranking que ganaba a un #2 se quedaba su puesto y el #2 caía de golpe
      // a sin ranking. De ahí salían los rivales "unranked" de la élite.
      if (winner.rank == 99) {
        winner.rank = (loser.rank + 1).clamp(1, 15);
        loser.rank = (loser.rank + 2).clamp(1, 15);
      } else if (winner.rank > loser.rank && loser.rank > 0) {
        final tmp = winner.rank; winner.rank = loser.rank; loser.rank = tmp;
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

  /// Avance absoluto a partir del cual puede volver a llamar el K.O.T.S.
  /// 0 = todavía no se ha armado el primer enfriamiento.
  int kotsNextOffer = 0;

  /// Dos años de calendario entre una oferta y la siguiente.
  static const int kKotsCooldown = 360;

  void tryGenerateKotsOffer() {
    if (_kotsRound >= 0) return;           // Ya en torneo
    if (pendingEvent != null) return;      // Evento pendiente
    if (scheduledFight != null) return;    // Pelea ya firmada

    // Nadie te llama para un torneo clandestino en tu primer año de profesional.
    if (kotsNextOffer == 0) {
      kotsNextOffer = currentAbsWeek + 180;
      return;
    }
    if (currentAbsWeek < kotsNextOffer) return;

    final isUFA = currentLeague?.acronym == 'UFA';
    final hasContract = currentLeague != null;
    final rng = Random();

    // Tiene que ser una rareza. Esto iba por avance, a 15 avances el mes:
    // sin contrato era un 20% (te caía casi seguro en cuanto quedabas libre) y
    // en una liga un 3% (más de cuatro veces al año). Ahora, con contrato, sale
    // en torno a una vez cada cuatro años, y en la UFA casi nunca.
    double chance;
    if (!hasContract) {
      chance = 0.002;
    } else if (!isUFA)   chance = 0.0015;
    else               chance = 0.0005;

    if (rng.nextDouble() > chance) return;

    kotsNextOffer = currentAbsWeek + kKotsCooldown;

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
    if (!playerWon) _aplicarSecuelas(method);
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
      if (isFinishMethod(method)) {
        delta = 5;
      } else {
        delta = -1; // Decisiones aburren a la prensa
      }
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
      _addSocialNews('📰 ${currentFighter.name} alcanza nivel ESTRELLA en los medios ($pressRating). La prensa grande ya habla de él.');
    } else if (pressRating >= 90 && prevRating < 90) {
      _addSocialNews('📺 Nivel ÉLITE de prensa ($pressRating): ${currentFighter.name} es portada en todos los medios del deporte de combate.');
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
/// Tu historia contra un rival.
class CaraACara {
  final String nombre;

  /// De la última pelea a la primera.
  final List<FightRecord> peleas;
  final bool esRival;

  CaraACara(this.nombre, this.peleas, {this.esRival = false});

  int get ganadas => peleas.where((r) => r.result == 'W').length;
  int get perdidas => peleas.where((r) => r.result == 'L').length;
  int get empates => peleas.where((r) => r.result == 'D').length;
}

class FightSettlement {
  final int ppvBonus;
  final bool perkUnlocked;
  final String? breakthroughNotice;
  final int dineroBono;

  const FightSettlement({
    required this.ppvBonus,
    required this.perkUnlocked,
    this.breakthroughNotice,
    this.dineroBono = 0,
  });
}
