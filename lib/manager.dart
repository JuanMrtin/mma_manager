import 'azar.dart';
import 'fighter.dart';
import 'base.dart';
import 'cinturones.dart';
import 'clausulas.dart';
import 'equipo_tecnico.dart';
import 'escenario.dart';
import 'estudio.dart';
import 'firma.dart';
import 'grappling.dart';
import 'mercado.dart';
import 'novedades_base.dart';
import 'fighter_database.dart';
import 'despues.dart';
import 'metas_de_negocio.dart';
import 'fight_engine.dart';
import 'nemesis.dart';
import 'opciones_partida.dart';
import 'premios.dart';
import 'rueda_prensa.dart';
import 'gym.dart';
import 'league.dart';
import 'agent.dart'; 
import 'shop.dart'; 
import 'random_events.dart';
import 'world_sim.dart';
import 'name_overrides.dart';
import 'peso.dart';
import 'negociacion.dart';
import 'huevos.dart';
import 'medios.dart';
import 'prensa.dart';
import 'prospectos.dart';
import 'cuerpo.dart';
import 'campamento_de_elite.dart';
import 'comision.dart';
import 'mente.dart';
import 'variador.dart';
import 'pelea_rapida.dart';
import 'anuncios.dart';
import 'noche.dart';
import 'prensa_banco.dart';
import 'videos.dart';
import 'videos_banco.dart';
import 'sede.dart';
import 'equipo.dart';
import 'sparring_del_gimnasio.dart';
import 'lesion_pelea.dart';
import 'estadisticas.dart';
import 'grand_prix.dart';
import 'reality.dart';
import 'boxeo.dart';
import 'kickboxing.dart';
import 'nacionalidad.dart';
import 'reglas.dart';
import 'plan_de_pelea.dart';
import 'favoritos.dart';
import 'libra_por_libra.dart';
import 'entrenador.dart';
import 'nacional.dart';
import 'buzon.dart';
import 'objetivos.dart';
import 'deberes.dart';
import 'desarrollo.dart';
import 'llegada.dart';
import 'records.dart';
import 'mentores.dart';
import 'actuacion.dart';
import 'techo.dart';
import 'tu_gimnasio.dart';
import 'mensajes.dart';
import 'hitos.dart';
import 'cartelera.dart';
import 'vida.dart';
import 'patrimonio.dart';
import 'entrevista.dart';
import 'campamento.dart';
import 'pronostico.dart';
import 'entrenadores_rivales.dart';
import 'merito.dart';
import 'establo.dart';
import 'entrenador_pro.dart';
import 'imagen.dart';
import 'realismo.dart';
import 'salon_de_la_fama.dart';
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

  /// Al elegir la primera opción suena algo épico (el montaje de
  /// entrenamiento, ver huevos.dart).
  final bool epico;

  RandomEvent(this.title, this.description, this.optionA, this.optionB, this.onOptionA, this.onOptionB,
      {this.epico = false});
}

class LeagueOffer {
  League league;
  int fights;
  int purse;
  bool isRenewal;
  bool isFirstPro; // Primer contrato pro: solo se puede aceptar

  /// En la Contender el contrato es una sola pelea y llega con el rival: se
  /// acepta o no, y la pelea no se puede rechazar después.
  Fighter? rival;

  /// La mesa de negociación de esta oferta, si se ha abierto. Va con la
  /// oferta y se guarda: cerrar la app no devuelve el humor ni las rondas.
  Mesa? mesa;

  /// Un contrato nuevo a mitad del de ahora (la UFA, cuando vas ganando).
  /// Rechazarlo no tiene castigo: sigues con el tuyo.
  bool anticipada;

  /// Las otras promotoras que pujan a la vez por ti. Elegir una la pone aquí y
  /// deja esta entre las otras; rechazar esta deja la siguiente encima.
  List<LeagueOffer> otras;

  LeagueOffer(this.league, this.fights, this.purse,
      {this.isRenewal = false,
      this.isFirstPro = false,
      this.rival,
      this.mesa,
      this.anticipada = false,
      List<LeagueOffer>? otras})
      : otras = otras ?? [];
}

class FightOffer {
  Fighter opponent;
  int targetWeek;
  int targetMonth;
  int targetYear;
  int purse;

  /// La categoría de una pelea de una noche en otro peso; null, la tuya.
  String? peso;

  /// Dónde sería (lib/sede.dart). null: se decide al firmar.
  Sede? sede;

  /// Una pelea con días de aviso: a la promotora se le ha caído alguien.
  bool pocoAviso;

  /// Una pelea del torneo de la promotora (lib/grand_prix.dart).
  bool granPrix = false;

  /// Una superpelea: campeón contra el campeón de otra promotora. Sin
  /// cinturón ni ranking en juego. [rivalLiga] son las siglas de la suya.
  bool superpelea = false;
  String rivalLiga = '';

  /// Qué es esta opción cuando la promotora te deja elegir: "Su propuesta",
  /// "El salto", "La bolsa" o "La cómoda". null si no hay donde elegir.
  String? etiqueta;

  /// Las otras opciones que te ofrecen a la vez; elegir una cambia cuál es la
  /// oferta y deja la anterior entre las otras.
  List<FightOffer> otras;

  FightOffer(this.opponent, this.targetWeek, this.targetMonth, this.targetYear, this.purse,
      {this.peso, this.sede, this.pocoAviso = false, this.etiqueta, List<FightOffer>? otras})
      : otras = otras ?? [];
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

  /// Dónde se pelea (lib/sede.dart). null en el K.O.T.S., que es en tu ciudad.
  Sede? sede;

  /// La aceptaste con días de aviso: sin campamento entero.
  bool pocoAviso = false;

  /// El rival entró de sustituto a última hora: llega sin campamento.
  bool rivalSinCampamento = false;

  /// El viaje: true, llegas diez días antes; false, justo; null, sin decidir.
  bool? llegadaPronto;

  /// Superpelea contra el campeón de otra promotora ([rivalLiga], sus siglas).
  bool superpelea = false;
  String rivalLiga = '';

  /// Pelea del torneo de la promotora (lib/grand_prix.dart).
  bool granPrix = false;

  /// Pelea del reality de la UFA (lib/reality.dart).
  bool reality = false;

  /// Noche de boxeo (lib/boxeo.dart): no se pelea en la jaula.
  bool boxeo = false;

  /// Con [boxeo], de kickboxing (lib/kickboxing.dart).
  bool kick = false;

  /// Ya hubo cara a cara en la semana de pelea.
  bool caraACara = false;

  /// Pelea del campeonato nacional (lib/nacional.dart).
  bool nacional = false;

  /// El plan de pelea del campamento (índice de `PlanDePelea`), o -1.
  int plan = -1;

  /// Avances de campamento trabajando ese plan.
  int avancesConPlan = 0;

  /// Tu equipo ha estudiado sus peleas en vídeo (anuncio): el plan cuenta
  /// entero y rinde más.
  bool videoDelRival = false;

  /// La rueda de prensa caliente de la semana de pelea (anuncio).
  bool ruedaCaliente = false;

  /// El presupuesto del campamento (índice de `NivelDeCampamento`), ya pagado.
  int campamento = 0;

  /// Avances de campamento con ese presupuesto.
  int avancesConCampamento = 0;
  ScheduledFight(this.opponent, this.targetWeek, this.targetMonth, this.targetYear, this.basePurse,
      {this.isKotsFight = false, this.peso, this.sede, this.pocoAviso = false});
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

  /// La letra pequeña (lib/clausulas.dart).
  List<Clausula> clausulas;

  ActiveSponsorContract(this.sponsor, this.monthsTotal, this.monthsRemaining,
      this.monthSigned, this.yearSigned, {List<Clausula>? clausulas})
      : clausulas = clausulas ?? [];

  CategoriaDeMarca get categoria => categoriaDe(sponsor);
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

/// Un id para una carrera: la hora y algo al azar. Con su propio azar, para
/// no mover el de la partida.
String nuevoIdDeCarrera() =>
    '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}${nuevoAzar().nextInt(1 << 30).toRadixString(36)}';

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

  /// Lo firmado en el contrato (ver `lib/negociacion.dart`): cómo se reparte
  /// la bolsa, la subida por victoria, la taquilla, las cláusulas y los gastos
  /// que paga la promotora. Sigue ahí al acabar el contrato, para la
  /// negociación exclusiva.
  Contrato? contrato;

  /// Negociación exclusiva al acabar un contrato: hasta el avance
  /// [exclusivaHasta] solo puede llamarte la promotora de [exclusivaDe].
  String? exclusivaDe;
  int exclusivaHasta = 0;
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

  /// Tu usuario en las redes, sin la @ (se elige al crear el peleador). Vacío:
  /// sale de tu nombre.
  String usuarioDeRedes = '';

  /// Tu @ en las redes.
  String get tuArroba {
    final String u = usuarioDeRedes.isNotEmpty ? usuarioDeRedes : normalizarUsuario(currentFighter.name);
    return '@$u';
  }

  /// Un usuario de redes válido: sin @, en minúsculas, solo letras sin tilde,
  /// números, punto y guion bajo, y como mucho 20.
  static String normalizarUsuario(String texto) {
    // Las vocales con tilde, diéresis o circunflejo, la eñe y la cedilla.
    // (En números: el texto del código se traduce, y esto no es texto.)
    const List<int> con = [
      0xe1, 0xe9, 0xed, 0xf3, 0xfa, 0xe0, 0xe8, 0xec, 0xf2, 0xf9, 0xe4, 0xeb, 0xef, 0xf6, 0xfc, //
      0xe2, 0xea, 0xee, 0xf4, 0xfb, 0xf1, 0xe7,
    ];
    const String sin = 'aeiouaeiouaeiouaeiounc';
    final StringBuffer b = StringBuffer();
    for (final int u in texto.toLowerCase().runes) {
      final int i = con.indexOf(u);
      final String c = i >= 0 ? sin[i] : String.fromCharCode(u);
      if (RegExp(r'[a-z0-9_.]').hasMatch(c)) b.write(c);
    }
    final String u = b.toString();
    return u.length > 20 ? u.substring(0, 20) : u;
  }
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
  final Random _rng = nuevoAzar();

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

  /// Si has firmado alguna vez con la Contender. Ya no cierra la puerta: se
  /// vuelve con otra racha (ver [puedeIrALaContender]).
  bool _dwcsCompleted = false;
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

  /// Quién es esta carrera para la cuenta del móvil (lib/cuenta.dart): cada
  /// carrera nueva nace con el suyo; las partidas de antes lo reciben al
  /// guardarse.
  String idDeCarrera = nuevoIdDeCarrera();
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

  // ── PRENSA ── (prensa.dart): el archivo de noticias, de la más nueva a la
  // más vieja, y hasta cuál ha visto el jugador.
  List<Noticia> noticias = [];

  /// La app de vídeos del móvil (lib/videos.dart), con sus canales y vídeos.
  Tubo tubo = Tubo();
  int contadorNoticias = 0;
  int ultimaNoticiaVista = 0;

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

  /// Las noches de la Contender, del mundo y tuyas, la más reciente primero.
  final List<CombateDeContender> contenderDelMundo = [];

  // ── CUENTAS ──
  /// Lo que ha entrado y salido este año y el anterior, por concepto. Lo enseña
  /// el banco: el jugador tiene que poder ver de dónde sale su dinero, y las
  /// pruebas de economía miden con esto.
  Map<String, int> cuentasDelAno = {};
  Map<String, int> cuentasAnoPasado = {};

  /// Las cuentas de toda la carrera, para el salón de la fama
  /// (lib/salon_de_la_fama.dart), y desde qué año se llevan: 0, desde el
  /// principio; las partidas de antes de diciembre de 2026 empiezan al cargar.
  Map<String, int> cuentasDeLaCarrera = {};
  int cuentasDesde = 0;

  /// Mueve dinero y lo apunta en las cuentas: positivo entra, negativo sale.
  void apuntar(String concepto, int cantidad) {
    if (cantidad == 0) return;
    money += cantidad;
    cuentasDelAno[concepto] = (cuentasDelAno[concepto] ?? 0) + cantidad;
    cuentasDeLaCarrera[concepto] = (cuentasDeLaCarrera[concepto] ?? 0) + cantidad;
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

  /// El puesto que conservas en otras categorías de tu liga después de cambiar
  /// de peso (categoría → puesto; 0 es el cinturón) y hasta cuándo (año * 12 +
  /// mes). Aviso del jugador: "que pueda estar numerado en más de un ranking".
  /// Si en un año no vuelves a pelear allí, lo pierdes; el cinturón, vacante.
  final Map<String, int> rangosEnOtrosPesos = {};
  final Map<String, int> caducaRangoEnOtroPeso = {};

  /// Cuándo cambiaste de categoría por última vez (año * 12 + mes): no se puede
  /// cambiar otra vez antes de un año.
  int ultimoCambioDeCategoria = 0;

  /// Pesajes hechos desde que bajaste de categoría: los primeros cortes, con
  /// el cuerpo sin hacer al peso nuevo, son los más difíciles.
  int pesajesTrasBajar = 99;

  /// Eras campeón con defensas y subiste: la promotora te da al campeón de
  /// arriba, por el doble cinturón.
  bool vaPorElDobleCinturon = false;

  /// Quien le quitó el cinturón a un campeón dominante: la siguiente pelea es
  /// la revancha por el título contra él, mientras siga siendo campeón.
  String? revanchaPorElTitulo;

  /// Avances de más que necesitas antes de la siguiente pelea por el corte de
  /// la última: tras sacar más de un 9,5% de agua el cuerpo tarda semanas.
  int recuperacionDelCorte = 0;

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

  // ── HUEVOS DE PASCUA (ver huevos.dart) ──
  /// Pesos fallados en toda la carrera: `fallosDePeso` se olvida con los años.
  int pesosFalladosCarrera = 0;

  /// Avances que quedan del montaje de entrenamiento, en los que se mejora al
  /// doble.
  int avancesDeMontaje = 0;

  /// El cumpleaños del peleador: mes (1-12) y avance del mes (1-15).
  int cumpleMes = 0;
  int cumpleSemana = 0;

  /// El año del último turrón, para no ofrecerlo dos veces.
  int anoDelTurron = 0;

  /// Se retiró con el cinturón puesto, y de qué liga.
  bool seRetiroCampeon = false;
  String ligaDelAdios = '';

  /// Lo que se cuenta en el vestuario (la app secreta del móvil).
  int golpesDados = 0;
  int golpesRecibidos = 0;
  int segundosEnLaJaula = 0;
  double kilosCortados = 0;
  double kmCorridos = 0;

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

  // ── LA COMISIÓN (lib/comision.dart) ──
  /// Avances (de dos días) que le quedan a la suspensión médica de la última
  /// pelea. Mientras dure no se firma ninguna pelea.
  int suspensionMedica = 0;

  /// La suspensión es "hasta alta médica": las pruebas neurológicas la acortan.
  bool suspensionHastaAlta = false;

  /// Por qué te suspendieron: "KO", "corte", "daño acumulado"...
  String motivoSuspension = '';

  // ── PELEA EN CASA / FUERA (lib/sede.dart) ──
  /// El país del jugador: donde pelea en casa y desde donde viaja.
  String paisDelJugador = 'España';

  /// La pelea que viene (la firmada o la que te ofrecen) es en tu país.
  bool get isNextFightHome {
    final Sede? s = scheduledFight?.sede ?? currentOffer?.sede;
    if (s != null) return s.pais == paisDelJugador;
    final League? l = currentLeague;
    return l != null && _peleaEnCasa(l);
  }

  /// Avance de la última sesión con el psicólogo (lib/mente.dart).
  int ultimaSesionPsicologo = -99;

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
         // Las ligas son las mismas para todas las partidas: cada una empieza
         // con las de fábrica y su mercado se aplica al cargarla.
         aplicarLigas();

         // --- PASO 0: GIMNASIO DE ARRANQUE ---
         // Toda partida nueva empieza en el gym barato ($300/mes, sin requisito
         // de reputación). Se fija aquí y no en la UI para que no dependa de
         // que HomeScreen.initState llegue a ejecutarse.
         currentGym = starterGym;

         // Huevo de Pascua: el cumpleaños, que nadie dice cuándo es.
         cumpleMes = 1 + _rng.nextInt(12);
         cumpleSemana = 1 + _rng.nextInt(15);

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

  /// Carrera con un peleador que ya existe (crear carrera → elegir uno que ya
  /// existe): arranca donde está él. Un profesional sigue en su liga, con su
  /// récord, su puesto (y su cinturón, si lo tiene) y un contrato de tres
  /// peleas; uno de la Contender, como agente libre. Un amateur empieza como
  /// cualquier carrera nueva, con el Mundial Amateur.
  void empezarConPeleadorExistente() {
    tiron = tironInicial(currentFighter);
    final f = currentFighter;
    if (f.wins + f.losses + f.draws == 0) return;
    final String? acr = ligaDeEtiqueta(f.leagueTag);
    final League? liga = availableLeagues.where((l) => l.acronym == acr && acr != 'DWC').firstOrNull;
    // Lo del Mundial Amateur que puso el constructor ya no va con él.
    currentLeagueOffer = null;
    socialNewsFeed.clear();
    socialFeed.clear();
    noticias.clear();
    contadorNoticias = 0;
    ultimaNoticiaVista = 0;
    tubo = Tubo();
    isProfessional = true;
    // Ya debutó: al acabar su contrato le llegan ofertas como a cualquier
    // profesional, no el primer contrato de la AFL (el jugador, diciembre de
    // 2026: "solo te llega el contrato de AFL y te obliga").
    _firstLeagueOfferSent = true;
    if (liga != null) {
      currentLeague = liga;
      // Su casa es su país: el de su nombre o el de su liga, como cualquiera.
      paisDelJugador = paisInferido(f.name, region: liga.region, deGira: _ligaInternacional(liga.acronym));
      f.pais = paisDelJugador;
      fightsLeftOnContract = 3;
      contractSize = 3;
      currentContractPurse = liga.basePurse;
      promoterSatisfaction = 50;
      if (f.rank == 0 && ligaTieneTitulo(liga)) {
        _nuevoCampeon('${liga.acronym}_${f.weightClass}',
            LeagueChampion(liga.acronym, f.weightClass, f.name, monthWon: month, yearWon: year));
      }
    } else {
      f.rank = 99;
    }
    // La prensa ya le conoce: un aspirante de la UFA no es "emergente".
    final int prestigio = liga?.prestige ?? 30;
    final int porPuesto = f.rank == 0 ? 20 : f.rank <= 5 ? 12 : f.rank <= 15 ? 6 : 0;
    pressRating = (20 + prestigio ~/ 2 + porPuesto).clamp(15, 95);
    f.socialMediaFollowers = seguidoresObjetivo;
    _addSocialNews(liga == null
        ? '${f.name} empieza una nueva etapa como agente libre. Las promotoras ya preguntan por él.'
        : '${f.name} empieza una nueva etapa en ${liga.name}, ${f.rank == 0 ? 'con el cinturón en la mano' : f.rank <= 15 ? 'como número ${f.rank} del ranking' : 'con hambre de ranking'}.');
  }

  /// Con un peleador que ya existía, su puesto es el suyo. Al sacarlo de la
  /// base para que no esté dos veces, la liga cerraba el hueco y otro se
  /// quedaba con su número: la noticia decía "número 1" y el ranking lo ponía
  /// segundo. Se llama al crear el mundo; con un peleador nuevo (sin ranking)
  /// no hace nada.
  void respetarPuestoDelJugador() {
    final League? liga = _ligaDelJugador;
    final int r = currentFighter.rank;
    if (liga == null || r < 1 || r > 15) return;
    for (final f in _getFightersForLeague(liga)) {
      if (identical(f, currentFighter) || f.name == currentFighter.name) continue;
      if (f.weightClass != currentFighter.weightClass) continue;
      if (f.rank >= r && f.rank <= 15) f.rank = f.rank == 15 ? 99 : f.rank + 1;
    }
  }

  void initGlobalFighters(List<Fighter> fighters) {
    _globalFighters = fighters;
    _leagueRosters.clear();
    final bool mundoNuevo = objetivosMundo.isEmpty;
    if (mundoNuevo) {
      objetivosMundo = objetivosDeDivision(fighters);
    }
    if (nivelesMundo.isEmpty) {
      nivelesMundo = nivelesDeDivision(fighters);
    }
    // Nadie es "de la Contender": quien la base (o una partida de antes) tenía
    // en ella vuelve a una liga de su nivel, y desde ahí se la gana o no.
    final int fueraDeLaContender =
        sacarDeLaContender(fighters, objetivos: objetivosMundo, niveles: nivelesMundo, activa: ligaActiva);
    if (fueraDeLaContender > 0) {
      if (mundoNuevo) objetivosMundo = objetivosDeDivision(fighters);
      _mundoForzado = true;
    }
    // Los rosters se construyen lazily en _getFightersForLeague
    ponerNacionalidades();
  }

  /// Con qué reglas se dedujeron los países de esta partida.
  int versionPaises = 0;

  /// Las ligas que fichan de todo el mundo: sus peleadores no son "de" su sede.
  static bool _ligaInternacional(String acr) => ligaDeGira(acr) || acr == 'ONI' || acr == 'DWC';

  /// Da nacionalidad a quien aún no la tiene (lib/nacionalidad.dart). Una vez
  /// puesta no cambia, aunque cambie de liga.
  void ponerNacionalidades() {
    currentFighter.pais = paisDelJugador;
    if (versionPaises < kVersionPaises) {
      for (final f in _globalFighters) {
        if (!identical(f, currentFighter)) f.pais = '';
      }
      versionPaises = kVersionPaises;
    }
    for (final f in _globalFighters) {
      if (f.pais.isEmpty) paisDe(f);
    }
  }

  /// El país de [f]: el tuyo si eres tú; si no, el suyo (se le deduce la
  /// primera vez).
  String paisDe(Fighter f) {
    if (identical(f, currentFighter) || f.name == currentFighter.name) return paisDelJugador;
    final String? acr = ligaDeEtiqueta(f.leagueTag);
    final League? liga = acr == null ? null : availableLeagues.where((l) => l.acronym == acr).firstOrNull;
    return nacionalidadDe(f, region: liga?.region, deGira: liga == null || _ligaInternacional(liga.acronym));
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
    final int n = rellenarPlantillasDelMundo(_globalFighters, objetivosMundo, nuevoAzar(),
        nivelesBase: nivelesMundo.isEmpty ? null : nivelesMundo,
        intocables: {
          currentFighter.name,
          if (scheduledFight != null) scheduledFight!.opponent.name,
          if (currentOffer != null) currentOffer!.opponent.name,
        });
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
    _quizaTuHijoPelea();
    if (objetivosMundo.isEmpty) {
      objetivosMundo = objetivosDeDivision(_globalFighters);
    }
    if (nivelesMundo.isEmpty) {
      nivelesMundo = nivelesDeDivision(_globalFighters);
    }
    final balance = simularAno(
      mundo: _globalFighters,
      objetivos: objetivosActivos,
      intocables: {
        currentFighter.name,
        if (scheduledFight != null) scheduledFight!.opponent.name,
        if (currentOffer != null) currentOffer!.opponent.name,
      },
      yaRegistradosFuera: {currentFighter.name},
      // Lo tuyo no lo mueve el año: tu establo y tu promotora pelean cuando
      // tú lo programas, y quien tiene fecha o contrato contigo no se va.
      sinRelleno: {
        if (entrenando) ...companeros,
        ...?_promo?.contratos.keys,
      },
      atados: _comprometidos,
      rng: _rng,
      ligaJugador: _ligaDelJugador?.acronym,
      pesoJugador: currentFighter.weightClass,
      rangoJugador: currentFighter.rank,
      // El puesto que conservas en tu otra categoría no se lo queda nadie.
      rangosReservados: {
        if (_ligaDelJugador != null)
          for (final e in rangosEnOtrosPesos.entries)
            if (e.value >= 1) '${_ligaDelJugador!.acronym}|${e.key}': e.value,
      },
      nivelesBase: nivelesMundo,
      ano: anoCerrado ?? year - 1,
    );
    // Los rosters en memoria quedan viejos: se reconstruyen al pedirlos.
    _leagueRosters.clear();
    // Quien tenía contrato contigo y ahora es de una grande, se va.
    _revisarExclusivas();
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
          fortuna: _fortunaAlRetirarse(f),
        ));
      }
      if (notable && f.weightClass == peso && contados < 3) {
        _addSocialNews('${f.name} cuelga los guantes a los ${f.age} años con '
            'un récord de ${f.wins}-${f.losses}. Se acaba una era en la división.');
        contados++;
      }
    }
    if (leyendasRetiradas.length > 300) {
      // Las más ricas no se borran: siguen en la lista de los más ricos.
      final Set<LeyendaRetirada> ricas = (leyendasRetiradas.where((l) => l.fortuna > 0).toList()
            ..sort((x, y) => y.fortuna.compareTo(x.fortuna)))
          .take(20)
          .toSet();
      for (int i = leyendasRetiradas.length - 1; i >= 0 && leyendasRetiradas.length > 300; i--) {
        if (!ricas.contains(leyendasRetiradas[i])) leyendasRetiradas.removeAt(i);
      }
    }

    for (final f in balance.fichados) {
      final liga = balance.destinos[f];
      if (liga?.acronym == 'UFA' && f.weightClass == peso && contados < 5) {
        _addSocialNews('${f.name}, ${f.age} años, ficha por la UFA. '
            'Llega a tu división con ${f.wins}-${f.losses}.');
        contados++;
      }
    }

    // La Contender del año: a la lista, y en las noticias quien llega a tu peso.
    contenderDelMundo.insertAll(0, balance.contender.reversed);
    if (contenderDelMundo.length > kContenderGuardadas) {
      contenderDelMundo.removeRange(kContenderGuardadas, contenderDelMundo.length);
    }
    for (final c in balance.contender.where((c) => c.peso == peso && c.contrato).take(2)) {
      _addSocialNews('${c.ganador} (${c.record}) se gana la UFA en la Contender: gana a ${c.perdedor} '
          'por ${c.metodo} en el ${c.asalto}.');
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
        // AFL/IMMAF son excepción: sin ranking (progresión por stats pura).
        final String acr = league.acronym;
        if (acr != 'AFL' && acr != 'WAM') {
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

        // Si hay menos de 15 rankeados, primero sube la gente real sin
        // ranking de la división (la mejor); solo si no llega, relleno.
        final sinPuesto = roster.where((f) => f.rank == 99).toList()
          ..sort((a, b) => _rankQuality(b).compareTo(_rankQuality(a)));
        for (final f in sinPuesto) {
          if (toRank.length >= 15) break;
          toRank.add(f);
        }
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
        // Quien acaba de perder el cinturón no lo recupera sin pelear.
        if (ligaTieneTitulo(league) && !roster.any((f) => f.rank == 0) && toRank.isNotEmpty &&
            !tituloVacanteDeSalidaPendiente(league.acronym, wc)) {
          final Fighter heredero =
              toRank.where((f) => !perdioPorElTituloHacePoco(f, year, month)).firstOrNull ?? toRank.first;
          toRank.remove(heredero);
          heredero.rank = 0;
          for (int i = 0; i < toRank.length; i++) {
            toRank[i].rank = i + 1;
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

    // ── AFL / IMMAF: solo con el tag exacto ──────────────────────────────────
    if (league.acronym == "IMAF") return []; // IMMAF usa rivales procedurales
    if (league.acronym == "AFL") {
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
    // Cerrada por el mercado: vacía, sin inventados.
    if (!ligaActiva(league)) return [];

    // Fallback procedural si la liga no tiene datos en la DB
    final rngLocal = Random(league.acronym.hashCode ^ weightClass.hashCode);
    // Uno a uno, para que cada nombre se compare con los anteriores del lote.
    final List<Fighter> generados = [];
    for (int i = 0; i < 10; i++) {
      final f = _makeLeagueFighter(weightClass, league, rngLocal);
      _globalFighters.add(f);
      generados.add(f);
    }
    return generados;
  }

    /// Un peleador para completar una división que no tiene bastante gente
  /// real (Pancrase no tiene pesados; la M-2 casi no tiene de nada).
  ///
  /// Entra al nivel de esa división, o de su liga si la división está vacía, un
  /// poco por debajo de la media: es relleno, no una estrella. Antes salía con
  /// la escala antigua (la UFA a 87, la ONI y Rizen a 81, hasta 95 en cada
  /// atributo) y aparecían desconocidos con 4-1 y 90 de media. El jugador
  /// (noviembre de 2026): "no me vale que aparezca uno con 4-1 y 95 de media".
  Fighter _makeLeagueFighter(String weightClass, League league, Random rng) {
    final List<String> tags = kEtiquetasPorLiga[league.acronym] ?? [league.acronym];
    double? nivelDivision = nivelesMundo['${league.acronym}|$weightClass'] ?? nivelesMundo[league.acronym];
    if (nivelDivision == null) {
      final enLiga = _globalFighters.where((f) => tags.contains(f.leagueTag)).toList();
      nivelDivision = enLiga.isEmpty
          ? 58 + league.prestige * 0.22
          : enLiga.map(nivelDe).reduce((a, b) => a + b) / enLiga.length;
    }
    final double nivel = nivelDivision - 3 + (rng.nextDouble() * 6 - 3);
    final int sesgo = rng.nextInt(3); // 0 pegador, 1 luchador, 2 completo
    int stat(int mas) => (nivel + mas - 3 + rng.nextInt(7)).round().clamp(35, 92);

    final nicks = _nicksByRegion(league.region);
    // Un récord que cuadra con su sitio: más peleas en las ligas grandes.
    final int wins = league.prestige >= 48 ? 4 + rng.nextInt(9) : 1 + rng.nextInt(7);
    final int losses = rng.nextInt(wins ~/ 2 + 3);
    int kos = rng.nextInt((wins ~/ 2) + 1);
    int subs = rng.nextInt(((wins - kos) ~/ 2) + 1);
    if (kos + subs > wins) {
      kos = wins ~/ 2;
      subs = 0;
    }

    // Cada nombre es único: el juego identifica a los peleadores por nombre.
    final f = Fighter(
      name: generarNombre(league.region, rng,
          {..._globalFighters.map((f) => f.name), currentFighter.name}),
      nickname:         nicks[rng.nextInt(nicks.length)],
      age:              21 + rng.nextInt(13),
      weightClass:      weightClass,
      striking:         stat(sesgo == 0 ? 4 : (sesgo == 1 ? -3 : 0)),
      grappling:        stat(sesgo == 1 ? 4 : (sesgo == 0 ? -3 : 0)),
      submissions:      stat(sesgo == 1 ? 2 : -2),
      takedownDefense:  stat(sesgo == 1 ? 3 : 0),
      power:            stat(sesgo == 0 ? 4 : 0),
      cardio:           stat(1),
      chin:             stat(0),
      discipline:       (nivel - 5 + rng.nextInt(18)).round().clamp(35, 95),
      injuryProneness:  60 + rng.nextInt(25),
      fightIq:          stat(-1),
      charisma:         25 + rng.nextInt(50),
    )
      ..creado = true
      ..rank   = 99
      ..leagueTag = etiquetaPrincipal(league.acronym)
      ..wins   = wins
      ..losses = losses
      ..kos    = kos
      ..subs   = subs;
    asignarProyeccion(f, rng);
    return f;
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

    // El establo: lo que tocaba hoy y no se decidió lo lleva tu ayudante, y la
    // promotora busca rival a quien esté para pelear.
    if (entrenador != null) _avanceDelEstablo(_rng);

    week++;
    weeksSinceLastFight++;
    _avancesSinGuardarMundo++;
    socialFeed.removeWhere((p) => !p.isPlayer &&
        p.content.contains(currentFighter.name) &&
        (currentAbsWeek - p.createdAtAdvance) > 14);
    
    if (injuredWeeks > 0) injuredWeeks--;
    _tickComision();
    _mensajesDeLaSemana();
    _diaDeLaPromotora();
    final ScheduledFight? conPlan = scheduledFight;
    if (conPlan != null && conPlan.plan >= 0) conPlan.avancesConPlan++;
    if (conPlan != null && conPlan.campamento > 0) conPlan.avancesConCampamento++;

    // Sin contrato no se es campeón de nada: el título quedó en la liga.
    if (currentLeague == null &&
        currentFighter.rank == 0 &&
        currentLeagueOffer?.isRenewal != true) {
      _soltarCoronas();
      currentFighter.rank = 99;
    }

    _tickChronicCooldowns();

    final natRec = 1.0 + nuevoAzar().nextDouble() * 1.5 +
        (_conMetodo(MetodoEntrenador.preparacionFisica) ? 1.0 : 0.0);
    fatigue = (fatigue - natRec).clamp(0.0, 100.0);
    _descansoEnCasa();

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
      _mesDelServicioMedico();
      
      // Coste de vida (escalonado y más realista); sin alquiler si la casa es tuya.
      apuntar('Coste de vida', -costeDeVida);
      _mesDelPatrimonio();
      _mesDelTituloVacanteDeSalida();
      
      // Ingresos de todos los patrocinadores activos (escalan con reputación)
      apuntar('Patrocinios', (totalSponsorIncome * multiplicadorDeMarcas).round());
      impuestosDeLaBase((totalSponsorIncome * multiplicadorDeMarcas).round(), avisar: false);

      // ── ACADEMIA MMA — ingresos pasivos ──
      if (academyLevel > 0) {
        final int academyIncome = [0, 800, 2000, 4500][academyLevel];
        apuntar('Academia', academyIncome);
      }

      // ── INVERSIONES — cada mes ──
      _tickInvestments();

      // Las clases de idiomas y lo que escondes (lib/realismo.dart).
      mesDelPeleadorRealista();

      // ── DIETA — coste mensual adicional ──
      if (currentDiet.monthlyCost > 0) apuntar('Dieta', -currentDiet.monthlyCost);

      // ── ESTILO DE VIDA — efectos ──
      _applyLifestyleEffects();

      // ── TU SUELDO DE ENTRENADOR: el gimnasio paga a quien hace campeones ──
      final CarreraDeEntrenador? coach = entrenador;
      if (coach != null && entrenando) {
        apuntar('Entrenador',
            800 + coach.campeones.length * 1500 + (coach.oficio * 2000).round() + coach.sueldoExtra);
        if (especialistas.isNotEmpty) apuntar('Cuerpo técnico', -sueldosDelCuerpoTecnico);
      }

      // ── SEGUIDORES — hacia lo que le toca a tu carrera ──
      _seguidoresDelMes();

      // ── LOS VÍDEOS (lib/videos.dart): lo que se ha subido este mes ──
      _mesDeLosVideos();

      // ── TU AHIJADO aprende de ti ──
      _tickAhijado();

      // ── Conoces mejor a los que tienes cerca (su techo) ──
      _tickConocimiento();

      // ── La vida fuera de la jaula ──
      _tickVida();

      // ── EL TIRÓN se enfría si no peleas ──
      _tickTiron();

      // ── TICK DE TODOS LOS CONTRATOS DE PATROCINIO ──
      _tickAllSponsorContracts();

      // ── EL MERCADO DE PROMOTORAS (lib/mercado.dart) ──
      _mesDelMercado();

      // ── DÓNDE VIVES (lib/base.dart) ──
      _mesEnLaBase();

      // ── EL EQUIPO TÉCNICO (lib/equipo_tecnico.dart) ──
      _mesDelEquipo();

      // ── NÉMESIS (lib/nemesis.dart) ──
      _mesDeLasRivalidades();

      // ── LA VIDA FUERA DEL GIMNASIO (lib/despues.dart): la mesa, la
      //    promotora y la agencia siguen mientras entrenas ──
      _mesDeLaSegundaVida();

      // ── LÍMITE DE DEUDA: no se puede caer por debajo de -5.000€ ──
      // Si llegás a ese punto la promotora no te ofrece peleas hasta que pagues.
      if (money < -5000) money = -5000;

      // La foto del mes que empieza (lib/desarrollo.dart): antes del declive
      // de la edad, que es cosa del mes que se cierra.
      if (!isRetired) {
        apuntarFoto(fotosDelMes, currentFighter, ano: month > 12 ? year + 1 : year, mes: month > 12 ? 1 : month);
      }

      // Envejecimiento y declive
      if (month == 6 || month == 12) {
        _declinarConLosAnos();
        _musculoConLosAnos();
      }
      if (month > 12) {
        final int anoCerrado = year;
        month = 1;
        year++;
        cuentasAnoPasado = cuentasDelAno;
        cuentasDelAno = {};
        currentFighter.age++;
        if (!entrenando && isProfessional) {
          for (final e in felicitaciones(variador, edad: currentFighter.age, companeros: [for (final f in equipo) f.name])) {
            _enviar(e, desde: 0, hasta: 1);
          }
        }
        _olvidarCortes();
        _tickMundoAnual(anoCerrado: anoCerrado);
        ponerNacionalidades();
        _cerrarTemporada(anoCerrado);
        _cierreDeAnoDelEntrenador(anoCerrado);
        _prepararGala(anoCerrado);
      }
      _caducarRangosEnOtrosPesos();
      _mesDeLosCinturones();
    }

    // Fin de carrera. Se comprueba después de envejecer y solo fuera de una
    // pelea firmada: nadie se retira con el contrato ya en la mano.
    if (!isRetired && scheduledFight == null) {
      final motivo = forcedRetirementReason;
      if (motivo != null) retire(motivo);
    }
    if (isRetired) return;

    _huevosDelCalendario();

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
        nuevoAzar().nextInt(100) < (14 * opciones.factorEventos).round()) {
      _generateRandomEvent(); // el setter de pendingEvent pone el enfriamiento
    } else if (pendingEvent == null && nuevoAzar().nextInt(100) < 45) {
      final momento = buildMoment(this, _rng);
      if (momento != null) _addMoment(momento);
    }
    _alivioMental();
    _quizaSeCaeElRival();
    _ponerAlDiaElEquipo();
    _tickGrandPrix();
    _tickReality();
    _quizaBoxeo();
    _quizaKickboxing();
    _quizaCaraACara();
    _quizaEscandalo();
    _tickEntrenador();
    _quizaEventoDeEntrenador();
    _tickNacional();
    _tickTemporada();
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
      if (sponsorChance > 0 && nuevoAzar().nextInt(100) < sponsorChance) _tryGenerateSponsorOffer();
    }
    // Simular peleas de título NPC (~2/año por liga)
    _simulateNpcTitleFights();
    _simulateNpcRankedFights();
    if (week == 1) _sanearRankings();
    // Post NPC ocasional
    if (nuevoAzar().nextInt(100) < 20) _generateNpcPosts();
    // Los creadores reales tuitean lo suyo, no solo sus vídeos: dos a la
    // semana, primero quien menos lleva en el muro (todos por igual).
    _tuitDeCreador();
    if (_rng.nextInt(100) < 70) _tuitDeCreador();
    // Oferta KOTS — solo si no hay evento pendiente ni pelea firmada
    if (pendingEvent == null && _eventCooldown == 0 && scheduledFight == null && isProfessional) {
      tryGenerateKotsOffer();
    }

    // --- LÓGICA DE CARRERA (AMATEUR VS PROFESIONAL) ---

    // 1. FASE AMATEUR — TORNEO IMMAF
    if (!isProfessional) {
      // SI NO HAS ACEPTADO EL TORNEO IMMAF (currentLeague es null), EL TIEMPO SE DETIENE
      if (currentLeague == null) {
        // Quien rechazaba la invitación se quedaba parado para siempre: sin
        // torneo no hay carrera amateur, y la invitación no volvía. Vuelve
        // pasado el castigo de rechazarla.
        final int vuelve = _leagueCooldowns['IMAF'] ?? 0;
        if (currentLeagueOffer == null && pendingEvent == null && currentAbsWeek >= vuelve) {
          final immaf = availableLeagues.firstWhere((l) => l.acronym == 'IMAF');
          currentLeagueOffer = LeagueOffer(immaf, 3, 0);
          _addSocialNews('El IMAF World Amateur Championship vuelve a invitar a ${currentFighter.name}.');
        }
        return;
      }

      if (scheduledFight == null && currentOffer == null && pendingEvent == null) {
        // La primera pelea aparece rápido (1 sem de espera), las siguientes normal
        int restNeeded = amateurFightsCompleted == 0 ? 3 : 14; // avances de 2 días
        if (weeksSinceLastFight > restNeeded) {
          if (nuevoAzar().nextInt(100) < 70) _generateAmateurFightOffer();
        }
      }
      return; // Bloqueamos el resto de ofertas profesionales mientras sea amateur
    }

    // Quien ya tiene peleas de profesional ya debutó: las partidas de antes
    // con un peleador que ya existía no lo tenían apuntado y, al acabar su
    // contrato, les llegaba el primer contrato de la AFL, obligatorio.
    if (!_firstLeagueOfferSent && currentFighter.wins + currentFighter.losses + currentFighter.draws > 0) {
      _firstLeagueOfferSent = true;
    }

    // 2. DEBUT PROFESIONAL: El primer contrato es siempre AFL (Iberian Fight League)
    if (!_firstLeagueOfferSent && currentLeague == null && currentLeagueOffer == null) {
      League? afl = availableLeagues.firstWhere((l) => l.acronym == "AFL", orElse: () => availableLeagues.first);
      
      int wins = amateurHistory.where((r) => r.result == "W").length;
      
      // Contrato profesional aleatorio (1-3 peleas)
      int offerFights = 1 + nuevoAzar().nextInt(3); // 1, 2 o 3 peleas aleatorias
      int purse = afl.basePurse + (wins * 200);
      
      currentLeagueOffer = _primerContratoAfl(afl, offerFights, purse);
      _firstLeagueOfferSent = true;
      _addSocialNews("La ${afl.name} (${afl.siglas}) ofrece a ${currentFighter.name} su primer contrato profesional: $offerFights pelea(s).");
      return;
    }

    // 3. RUTINA PROFESIONAL: Ofertas normales de ligas o peleas bajo contrato
    if (currentLeague == null && currentLeagueOffer == null && _firstLeagueOfferSent) {
      _weeksWithoutOffer++;
      if (nuevoAzar().nextInt(100) < 35) {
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
      if (money >= -1000 && !suspendido && reality == null && nacional == null &&
          weeksSinceLastFight > 21 + recuperacionDelCorte) { // 21 × 2días ≈ 6 sem
        if (nuevoAzar().nextInt(100) < 70) {
          final FightOffer? torneo = enGrandPrix ? _ofertaDeGrandPrix(nuevoAzar()) : null;
          if (torneo != null) {
            currentOffer = torneo;
            _addSocialNews('${granPrix!.nombreRonda} del torneo: ${currentFighter.name} contra ${torneo.opponent.name}.');
          } else {
            _generateFightOffer();
          }
        }
      }
    }
  }

  // --- GENERACIÓN DE OFERTA AMATEUR (TORNEO IMMAF) ---
  void _generateAmateurFightOffer() {
    Random rng = nuevoAzar();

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
      {'name': 'Zelim Dakhaev',        'country': '🇷🇺 Rusia'},
      {'name': 'Khamzat Murtazaliev',  'country': '🇷🇺 Rusia'},
      {'name': 'Adam Anzorović',       'country': '🇧🇦 Bosnia'},
      {'name': 'Ruslan Bagautdinov',   'country': '🇷🇺 Rusia'},
      // Brasil
      {'name': 'Gabriel Quintela Jr.','country': '🇧🇷 Brasil'},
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
      {'name': 'Michal Wroblewski Jr.','country': '🇵🇱 Polonia'},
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
      int offerFights = 1 + nuevoAzar().nextInt(2);
      int purse = afl.basePurse;
      currentLeagueOffer = _primerContratoAfl(afl, offerFights, purse);
      _firstLeagueOfferSent = true;
      _addSocialNews("❌ Eliminado en $roundName del IMAF. Récord amateur: ${_getAmateurRecord()}. La ${afl.name} le da su primera oportunidad profesional: $offerFights pelea(s).");
      return;
    }

    if (amateurFightsCompleted >= amateurFightsTotal) {
      // 🏆 ¡CAMPEÓN MUNDIAL AMATEUR! — Pasa a pro con mejor contrato
      isProfessional = true;
      int offerFights = 2 + nuevoAzar().nextInt(2);
      int purse = afl.basePurse + 600;
      currentLeagueOffer = _primerContratoAfl(afl, offerFights, purse);
      _firstLeagueOfferSent = true;
      _addSocialNews("🏆 ¡¡CAMPEÓN MUNDIAL AMATEUR IMAF!! ¡Perfecto 3-0 en el torneo! ${currentFighter.name} es la gran promesa del país. La ${afl.name} le ofrece su primer contrato profesional: $offerFights pelea(s) a \$${currentLeagueOffer!.purse}.");
      // Evento bloqueante de celebración
      pendingEvent = RandomEvent(
        '🏆 ¡¡CAMPEÓN MUNDIAL AMATEUR IMAF!!',
        '¡¡ENHORABUENA, CAMPEÓN!! 🏅\n\nHas conquistado el IMAF World Amateur Championship con un perfecto 3-0. Eres el mejor amateur del mundo en tu división.\n\nLa prensa nacional se vuelca en ti. Las redes sociales explotan. La ${afl.name} quiere ficharte YA.\n\nTu carrera profesional comienza ahora. El mundo te espera.',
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
  void _eliminateFromImmafByInjury() => _fueraDelImaf(porPeso: false);

  /// Fuera del torneo sin pelear (una lesión o el peso): es un torneo, no hay
  /// otra fecha. Se pasa a profesional, como al caer en una ronda.
  void _fueraDelImaf({required bool porPeso}) {
    League? afl = availableLeagues.firstWhere(
      (l) => l.acronym == 'AFL', orElse: () => availableLeagues[1]);
    int offerFights = porPeso ? 1 + nuevoAzar().nextInt(2) : 2 + nuevoAzar().nextInt(2);
    currentLeagueOffer = _primerContratoAfl(afl, offerFights, afl.basePurse);
    _firstLeagueOfferSent = true;
    isProfessional = true;
    currentOffer = null;
    _addSocialNews(porPeso
        ? "⚖️ Eliminado del IMAF en la báscula: no da el peso. Récord amateur: ${_getAmateurRecord()}. La ${afl.name} le da su primera oportunidad profesional."
        : "🚑 Eliminado del IMAF por lesión — retirada médica. Récord amateur: ${_getAmateurRecord()}. La ${afl.name} le da su primera oportunidad profesional.");
  }

  /// El texto de quedarse fuera del IMAF sin pelear, para el pesaje.
  String _textoFueraDelImaf({required bool porPeso}) {
    final String liga = currentLeagueOffer?.league.name ?? 'AFL';
    return porPeso
        ? 'FUERA DEL TORNEO: en el Mundial Amateur no hay multa ni otra fecha. Quien no da el peso, no pelea. '
            'Empiezas como profesional: la $liga te ofrece tu primer contrato.'
        : 'FUERA DEL TORNEO: sin el visto bueno del médico no hay pelea, y en el Mundial Amateur no hay otra fecha. '
            'Empiezas como profesional: la $liga te ofrece tu primer contrato.';
  }

  // ========================================================================
  // --- INVERSIONES, DIETA, PESO, ACADEMIA, MARCA ---
  // ========================================================================

  /// Cada mes: o se hunde (y recuperas lo que queda), o paga su renta; al
  /// terminar vuelve el capital.
  void _tickInvestments() {
    final rng2 = nuevoAzar();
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


  // ========================================================================
  // --- PATRIMONIO (lib/patrimonio.dart) ---
  // Tu casa y lo que hay en ella, tu gente, tu fundación, tu documental y la
  // lista de los más ricos del MMA. Cada gasto hace algo en el juego.
  // ========================================================================

  Patrimonio patrimonio = Patrimonio();

  /// El coste de vida del mes: sube con lo que tienes, y con casa propia no
  /// hay alquiler.
  int get costeDeVida {
    final int base = money > 100000 ? 4000 : (money > 50000 ? 1500 : (money > 10000 ? 700 : 300));
    return patrimonio.casa > 0 ? (base * kCosteDeVidaConCasa).round() : base;
  }

  /// Lo que se paga al mes por la casa.
  int get mantenimientoDeLaCasa => patrimonio.laCasa.mantenimiento;

  /// Dinero, casa (a precio de venta) y el capital de las inversiones.
  int get patrimonioNeto =>
      money +
      patrimonio.valorDeLaCasa +
      activeInvestments.where((i) => !i.hasLost).fold(0, (s, i) => s + i.amountInvested);

  /// El mes del patrimonio: mantenimiento, calma en casa, la mansión, las
  /// regalías del documental y la lista de los más ricos.
  void _mesDelPatrimonio() {
    final p = patrimonio;
    if (mantenimientoDeLaCasa > 0) apuntar('Tu casa', -mantenimientoDeLaCasa);
    if (p.laCasa.calma > 0 && vida.conPareja) vida.tension = (vida.tension - p.laCasa.calma).clamp(0, 100);
    if (p.casa == kCasas.length - 1) currentFighter.gainFollowers(kSeguidoresDeLaMansion);
    if (p.mesesDeRegalias > 0) {
      apuntar('Documental', p.regaliaMensual);
      p.mesesDeRegalias--;
      if (p.mesesDeRegalias == 0) {
        p.documental = -1;
        p.regaliaMensual = 0;
      }
    }
    _revisarLaLista();
  }

  /// Lo que la casa (y la sauna) recuperan de fatiga en cada avance, y la
  /// cámara hiperbárica, de las lesiones: la mitad de los avances cuentan
  /// doble, y la baja dura un tercio menos.
  void _descansoEnCasa() {
    final double d = patrimonio.descanso;
    if (d > 0) fatigue = (fatigue - d).clamp(0.0, 100.0);
    if (injuredWeeks > 0 && patrimonio.extras.contains(ExtraDeCasa.camara) && _rng.nextBool()) injuredWeeks--;
  }

  // ── Tu casa ──

  /// Lo que cuesta pasar a la casa [nivel] (vendiendo la de ahora).
  int costeDeCasa(int nivel) => costeDelCambioDeCasa(patrimonio.casa, nivel);

  String comprarCasa(int nivel) {
    final p = patrimonio;
    if (nivel <= p.casa || nivel >= kCasas.length) return 'Ya tienes esa casa o una mejor.';
    final int coste = costeDeCasa(nivel);
    if (money < coste) return 'Te faltan ${fmtCifra(coste - money)} para ${kCasas[nivel].nombre.toLowerCase()}.';
    final bool primera = p.casa == 0;
    apuntar('Tu casa', -coste);
    p.casa = nivel;
    final Casa c = kCasas[nivel];
    if (nivel == kCasas.length - 1) {
      currentFighter.charisma = (currentFighter.charisma + 2).clamp(0, 100);
      currentFighter.gainFollowers(30000);
      _addSocialNews('${currentFighter.name} se compra una mansión. Las revistas ya piden entrar.');
    }
    _hito(TipoHito.vida, primera ? 'Tu primera casa en propiedad' : 'Te mudas: ${c.nombre.toLowerCase()}',
        detalle: c.nombre);
    return '${c.nombre}: ${c.efecto}';
  }

  String venderCasa() {
    final p = patrimonio;
    if (p.casa == 0) return 'Vives de alquiler: no hay nada que vender.';
    final int valor = p.valorDeLaCasa;
    final String nombre = p.laCasa.nombre;
    apuntar('Tu casa', valor);
    p
      ..casa = 0
      ..extras.clear();
    return 'Vendes ${nombre.toLowerCase()} por ${fmtCifra(valor)}. Vuelves al alquiler.';
  }

  bool puedesPonerExtra(ExtraDeCasa e) =>
      !patrimonio.extras.contains(e) && patrimonio.casa >= kExtras[e]!.casaMinima;

  String ponerExtra(ExtraDeCasa e) {
    final d = kExtras[e]!;
    if (patrimonio.extras.contains(e)) return 'Ya lo tienes.';
    if (patrimonio.casa < d.casaMinima) return 'Para eso hace falta ${kCasas[d.casaMinima].nombre.toLowerCase()}.';
    if (money < d.precio) return 'Te faltan ${fmtCifra(d.precio - money)}.';
    apuntar('Tu casa', -d.precio);
    patrimonio.extras.add(e);
    return '${d.nombre}: ${d.efecto}';
  }

  // ── Tu gente ──

  bool get puedesComprarLaCasaATusPadres => !entrenando && !patrimonio.casaDeTusPadres;

  String casaParaTusPadres() {
    if (patrimonio.casaDeTusPadres) return 'Tus padres ya tienen su casa.';
    if (money < kCasaDeTusPadres) return 'Te faltan ${fmtCifra(kCasaDeTusPadres - money)}.';
    apuntar('Tu gente', -kCasaDeTusPadres);
    patrimonio.casaDeTusPadres = true;
    final f = currentFighter;
    f.morale = (f.morale + 25).clamp(0, 100);
    if (vida.conPareja) vida.tension = (vida.tension - 20).clamp(0, 100);
    f.gainFollowers(5000);
    bonusReputation += 2;
    _hito(TipoHito.vida, 'Le compras la casa a tus padres');
    _addSocialNews('${f.name} le compra una casa a sus padres. El vídeo de la sorpresa da la vuelta a las redes.');
    return 'Tus padres ya tienen su casa. No hay pelea que se pague con eso: la moral, por las nubes.';
  }

  int get mesesParaElViaje => max(0, patrimonio.ultimoViaje + kMesesEntreViajesEnPareja - _mesAbs);

  bool get puedesViajarEnPareja =>
      !entrenando && vida.conPareja && scheduledFight == null && mesesParaElViaje == 0;

  String viajeEnPareja() {
    if (!vida.conPareja) return 'Para eso hace falta pareja.';
    if (scheduledFight != null) return 'Con una pelea firmada, el viaje tendrá que esperar.';
    if (mesesParaElViaje > 0) return 'Hace poco del último: dentro de $mesesParaElViaje meses.';
    if (money < kViajeEnPareja) return 'Te faltan ${fmtCifra(kViajeEnPareja - money)}.';
    apuntar('Tu gente', -kViajeEnPareja);
    patrimonio.ultimoViaje = _mesAbs;
    vida.tension = (vida.tension - 30).clamp(0, 100);
    currentFighter.morale = (currentFighter.morale + 10).clamp(0, 100);
    fatigue = (fatigue - 15).clamp(0.0, 100.0);
    return 'Unos días fuera con ${vida.pareja}. Vuelves descansado, y en casa se nota.';
  }

  int get hijosSinFondo => max(0, vida.hijos - patrimonio.hijosConFondo);

  String fondoParaTusHijos() {
    final int n = hijosSinFondo;
    if (n == 0) return 'Tus hijos ya tienen su fondo.';
    final int coste = n * kFondoPorHijo;
    if (money < coste) return 'Te faltan ${fmtCifra(coste - money)}.';
    apuntar('Tu gente', -coste);
    patrimonio.hijosConFondo += n;
    vida.tension = (vida.tension - 10).clamp(0, 100);
    currentFighter.morale = (currentFighter.morale + 5).clamp(0, 100);
    _hito(TipoHito.vida, n == 1 ? 'Un fondo para los estudios de tu hijo' : 'Un fondo para los estudios de tus hijos');
    return 'Sus estudios, pagados pase lo que pase en la jaula.';
  }

  // ── Tu fundación ──

  bool puedesDonar(int i) => patrimonio.ultimaDonacion[i] != year;

  String donar(int i) {
    final Donacion d = kDonaciones[i];
    if (!puedesDonar(i)) return 'Este año ya lo hiciste: el que viene.';
    if (money < d.cantidad) return 'Te faltan ${fmtCifra(d.cantidad - money)}.';
    final bool fundacion = patrimonio.donado < kDonadoParaFundacion;
    apuntar('Fundación', -d.cantidad);
    patrimonio
      ..ultimaDonacion[i] = year
      ..donado += d.cantidad;
    bonusReputation += d.reputacion;
    final int nuevos = currentFighter.gainFollowers(d.seguidores);
    pressRating = (pressRating + d.prensa).clamp(0, 100);
    if (fundacion && patrimonio.donado >= kDonadoParaFundacion) {
      _hito(TipoHito.vida, 'Nace tu fundación');
      _addSocialNews('${currentFighter.name} pone en marcha su fundación: "${d.nombre.toLowerCase()}" es lo primero.');
    }
    return '${d.nombre}. +${d.reputacion} de reputación y +${cifraCorta(nuevos)} seguidores.';
  }

  // ── Tu documental ──

  int get mesesParaOtroDocumental => max(0, patrimonio.ultimoDocumental + kMesesEntreDocumentales - _mesAbs);

  bool puedesHacerDocumental(int i) =>
      patrimonio.documental < 0 &&
      mesesParaOtroDocumental == 0 &&
      currentFighter.socialMediaFollowers >= kDocumentales[i].seguidoresMinimos;

  /// Lo que se espera que devuelva, en dinero, si lo haces hoy.
  int devolucionDelDocumental(int i) =>
      (kDocumentales[i].coste *
              rendimientoDelDocumental(currentFighter.socialMediaFollowers, kDocumentales[i].seguidoresMinimos))
          .round();

  String hacerDocumental(int i) {
    final Documental d = kDocumentales[i];
    if (!puedesHacerDocumental(i)) {
      return currentFighter.socialMediaFollowers < d.seguidoresMinimos
          ? 'Nadie lo produce con menos de ${cifraCorta(d.seguidoresMinimos)} seguidores.'
          : 'Ya tienes uno en marcha o hace poco del último.';
    }
    if (money < d.coste) return 'Te faltan ${fmtCifra(d.coste - money)}.';
    final int vuelve = devolucionDelDocumental(i);
    apuntar('Documental', -d.coste);
    final f = currentFighter;
    final int nuevos = f.gainFollowers(max(d.seguidoresComoPoco, (f.socialMediaFollowers * d.parteDeSeguidores).round()));
    f.charisma = (f.charisma + d.carisma).clamp(0, 100);
    patrimonio
      ..documental = i
      ..regaliaMensual = (vuelve / kMesesDeRegalias).round()
      ..mesesDeRegalias = kMesesDeRegalias
      ..ultimoDocumental = _mesAbs
      ..documentalesHechos += 1;
    _hito(TipoHito.vida, 'Se estrena tu ${d.nombre.toLowerCase()}');
    _addSocialNews('Se estrena "${f.name}", ${d.nombre.toLowerCase()} sobre su carrera.');
    return '${d.nombre}: +${cifraCorta(nuevos)} seguidores. Durante un año cobrarás ${fmtCifra(patrimonio.regaliaMensual)} al mes.';
  }

  // ── La lista de los más ricos del MMA ──

  /// Las [cuantos] mayores fortunas del MMA en activo, contigo dentro si te
  /// toca, y tu puesto (0 si no tienes dinero que contar).
  (List<Fortuna>, int) listaDeLosMasRicos({int cuantos = 10}) {
    final Map<String, League> ligas = {for (final l in availableLeagues) l.acronym: l};
    final List<Fortuna> todas = [];
    for (final f in _globalFighters) {
      if (f.name == currentFighter.name) continue;
      final League? l = ligas[ligaDeEtiqueta(f.leagueTag)];
      if (l == null || l.basePurse < kBolsaParaLaLista) continue;
      final int d = fortunaEstimada(f, l, techo: techoDeEstrella(l));
      if (d > 0) todas.add(Fortuna(f.name, d, l.siglas));
    }
    // Los retirados siguen en la lista, como McGregor o Khabib: con lo que
    // tenían al irse, que les rinde un 3% al año.
    final Set<String> vistos = {for (final x in todas) x.nombre};
    for (final r in leyendasRetiradas) {
      if (r.fortuna <= 0 || !vistos.add(r.nombre)) continue;
      final League? l = availableLeagues.where((x) => x.name == r.liga).firstOrNull;
      todas.add(Fortuna(r.nombre, (r.fortuna * pow(1.03, max(0, year - r.ano))).round(), l?.siglas ?? ''));
    }
    final int yo = patrimonioNeto;
    final String miLiga = currentLeague?.siglas ?? '';
    todas
      ..add(Fortuna(entrenando ? (entrenador?.nombre ?? currentFighter.name) : currentFighter.name, yo, miLiga, tuya: true))
      ..sort((a, b) => b.dinero.compareTo(a.dinero));
    final int puesto = yo <= 0 ? 0 : todas.indexWhere((x) => x.tuya) + 1;
    return (todas.take(cuantos).toList(), puesto);
  }

  // ========================================================================
  // --- EL TÍTULO VACANTE CON EL QUE EMPIEZA EL MUNDO ---
  // ========================================================================

  /// El wélter de Cage Warlords empieza sin campeón (diciembre de 2026): el
  /// campeón subió a medio y Manuel del Valle (#1) espera pelear por el
  /// cinturón vacante contra el #2. Aviso del jugador: "que cuando empiece el
  /// juego esté así, disputando el cinturón con otro". Se anuncia el primer mes
  /// y se pelea en [mes] del primer año; hasta entonces nadie lo hereda sin
  /// pelear.
  static const ({String liga, String peso, int anuncio, int mes}) kTituloVacanteDeSalida =
      (liga: 'CWL', peso: 'Welterweight (170 lbs)', anuncio: 5, mes: 6);

  /// Si el cinturón de [liga] en [peso] espera aún su pelea.
  bool tituloVacanteDeSalidaPendiente(String liga, String peso) {
    final t = kTituloVacanteDeSalida;
    return liga == t.liga && peso == t.peso && year == kAnoBaseMundo && month < t.mes;
  }

  /// Los dos primeros del ranking (sin el jugador) y la liga, si la pelea sigue en pie.
  (League, Fighter, Fighter)? _aspirantesAlTituloDeSalida() {
    final t = kTituloVacanteDeSalida;
    if (year != kAnoBaseMundo) return null;
    final League? liga = availableLeagues.where((l) => l.acronym == t.liga).firstOrNull;
    if (liga == null) return null;
    final List<String> tags = kEtiquetasPorLiga[liga.acronym] ?? [liga.acronym];
    final List<Fighter> suyos =
        _globalFighters.where((f) => f.weightClass == t.peso && tags.contains(f.leagueTag)).toList();
    if (suyos.any((f) => f.rank == 0)) return null;
    final List<Fighter> aspirantes = suyos
        .where((f) => f.name != currentFighter.name && f.rank >= 1 && f.rank <= 15)
        .toList()
      ..sort((a, b) => a.rank.compareTo(b.rank));
    if (aspirantes.length < 2) return null;
    return (liga, aspirantes[0], aspirantes[1]);
  }

  /// Cada mes del primer año: el anuncio y, llegado el mes, la pelea.
  void _mesDelTituloVacanteDeSalida() {
    final t = kTituloVacanteDeSalida;
    if (year != kAnoBaseMundo || (month != t.anuncio && month != t.mes)) return;
    final asp = _aspirantesAlTituloDeSalida();
    if (asp == null) return;
    final (League liga, Fighter a, Fighter b) = asp;
    if (month == t.anuncio) {
      _addSocialNews('${liga.name} anuncia la pelea por el cinturón vacante del peso wélter: '
          '${a.name} contra ${b.name}, en junio.');
      return;
    }
    final Random rng = nuevoAzar();
    final PeleaRapida pr = pelearRapido(a, b, rng, asaltos: 5, ano: year, mes: month);
    final Fighter g = pr.ganaA ? a : b;
    final Fighter p = pr.ganaA ? b : a;
    g.wins++;
    p.losses++;
    _anotarPeleaNpc(g, p, liga, rng, titulo: true, metodo: pr.metodo, asalto: pr.asalto);
    final List<String> tags = kEtiquetasPorLiga[liga.acronym] ?? [liga.acronym];
    final List<Fighter> resto = _globalFighters
        .where((f) => f.weightClass == t.peso && tags.contains(f.leagueTag) && f.rank >= 1 && f.rank <= 15 && f != g)
        .toList()
      ..sort((x, y) => x.rank.compareTo(y.rank));
    g.rank = 0;
    for (int i = 0; i < resto.length; i++) {
      resto[i].rank = i + 1;
    }
    _nuevoCampeon('${liga.acronym}_${t.peso}',
        LeagueChampion(liga.acronym, t.peso, g.name, monthWon: month, yearWon: year));
    _leagueRosters.clear();
    _mundoForzado = true;
    _addSocialNews('${g.name} gana a ${p.name} y es el nuevo campeón wélter de ${liga.name}.');
  }

  /// Lo que se lleva quien se retira, para la lista de los más ricos.
  int _fortunaAlRetirarse(Fighter f) {
    final League? l = availableLeagues.where((x) => x.acronym == ligaDeEtiqueta(f.leagueTag)).firstOrNull;
    if (l == null || l.basePurse < kBolsaParaLaLista) return 0;
    return fortunaEstimada(f, l, techo: techoDeEstrella(l));
  }

  /// Cada mes: si entras en la lista (top 10) o llegas al uno, se cuenta.
  void _revisarLaLista() {
    if (_globalFighters.isEmpty) return;
    final (_, puesto) = listaDeLosMasRicos(cuantos: 1);
    if (puesto <= 0 || puesto > 10) return;
    final int antes = patrimonio.mejorPuesto;
    if (antes != 0 && puesto >= antes) return;
    patrimonio.mejorPuesto = puesto;
    if (puesto == 1) {
      _hito(TipoHito.otro, 'El más rico del MMA');
      _addSocialNews('${currentFighter.name} encabeza la lista de los más ricos del MMA.');
    } else if (antes == 0) {
      _hito(TipoHito.otro, 'Entras en la lista de los más ricos del MMA', detalle: 'Puesto $puesto');
      _addSocialNews('${currentFighter.name} entra en la lista de los más ricos del MMA: puesto $puesto.');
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
        f.gainFollowers(500 + nuevoAzar().nextInt(1500));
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
    } else if (f.estaturaCm != null) {
      // Ha elegido lo que mide: el músculo va con la estatura.
      f.masaMagraKg = tipica * factorDeEstatura(f.estaturaCm!, f.weightClass) * (0.98 + nuevoAzar().nextDouble() * 0.04);
      f.currentWeightKg = pesoConGrasa(f.masaMagraKg, kGrasaDeCalle);
    } else {
      f.masaMagraKg = tipica * (0.96 + nuevoAzar().nextDouble() * 0.08);
      f.currentWeightKg = pesoConGrasa(f.masaMagraKg, kGrasaDeCalle);
    }
    if (f.techoMagraKg < f.masaMagraKg) f.techoMagraKg = f.masaMagraKg * 1.12;
  }

  /// Lo que se cumple la dieta del campamento: la disciplina y el nutricionista.
  double get adherenciaALaDieta =>
      (0.65 + currentFighter.discipline * 0.0035 + _ayudaConElPeso * 0.25).clamp(0.6, 1.0);

  /// Lo que ayudan con el peso el nutricionista y las instalaciones, de 0 a 0,75.
  double get _ayudaConElPeso => (currentStaff.weightCutBonus +
          (playerGym?.effectiveWeightCutBonus ?? 0.0) +
          (_conMetodo(MetodoEntrenador.gestionDelPeso) ? 0.2 : 0.0))
      .clamp(0.0, 0.75);

  /// La categoría en la que se pesa la próxima pelea: la tuya, o la de al lado
  /// si es una pelea de una noche en otro peso.
  String get pesoDeLaPelea => scheduledFight?.peso ?? currentFighter.weightClass;
  bool get peleaEnOtroPeso => pesoDeLaPelea != currentFighter.weightClass;

  /// El límite del pesaje de la próxima pelea: el de la categoría, o más si es
  /// a peso pactado.
  double get limiteDeLaPelea =>
      limiteKg(pesoDeLaPelea) * (pesajePorHidratacion ? 1 + kSubidaPorHidratacion : 1) +
      (scheduledFight?.kilosPactados ?? 0);

  /// Las reglas de la pelea firmada: las de tu promotora, salvo en el K.O.T.S.,
  /// el reality y el boxeo, que tienen las suyas.
  ReglasDePromotora get reglasDeLaPelea {
    final ScheduledFight? sf = scheduledFight;
    if (sf != null && (sf.isKotsFight || sf.reality || sf.boxeo || sf.superpelea)) return const ReglasDePromotora();
    return reglasDe(currentLeague?.acronym);
  }

  /// La pelea firmada se pesa por hidratación: no se puede cortar agua.
  bool get pesajePorHidratacion => scheduledFight != null && reglasDeLaPelea.hidratacion;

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
    // La promotora también olvida: uno al año.
    for (final k in [...fallosConLaPromotora.keys]) {
      final int n = fallosConLaPromotora[k]! - 1;
      if (n <= 0) {
        fallosConLaPromotora.remove(k);
      } else {
        fallosConLaPromotora[k] = n;
      }
    }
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
  /// abajo). El cuerpo no cambia de golpe: se hace con la dieta, las pesas y
  /// los campamentos, y hasta entonces se nota en el pesaje y en la jaula.
  ///
  /// Aviso del jugador: "si subo porque soy bueno en mi peso, un buen rank, o
  /// campeón con defensas, que me emparejen en la otra división con buenos;
  /// si defiendo varias veces y subo, que sea con el campeón para doble
  /// campeón; que pueda estar numerado en más de un ranking". Y: "bajar no es
  /// tan fácil como bajar cuando quieras; por edad a veces no se puede".
  ///
  /// - Una vez al año como mucho, salvo para volver a una categoría donde
  ///   conservas puesto, o si la promotora te sube por fallar el peso.
  /// - Desde los 35 no se baja, salvo con un corte normal (ya pesas cerca).
  /// - Se entra según lo que eras: campeón con dos defensas o más que sube va
  ///   a por el campeón de arriba y conserva su cinturón; campeón, en el #3;
  ///   top 5, en el #8; top 15, en el #13. El puesto de antes se conserva un
  ///   año (el cinturón, si vas a por el doble).
  /// Por qué no puedes cambiar ahora a la categoría de [paso], o null.
  String? motivoParaNoCambiar(int paso, {bool obligada = false}) {
    final f = currentFighter;
    final String? nueva = categoriaVecina(f.weightClass, paso);
    if (nueva == null) return 'No hay categoría ${paso > 0 ? 'por encima' : 'por debajo'} de la tuya.';
    if (scheduledFight != null) return 'Tienes una pelea firmada: primero hay que pelearla.';
    if (obligada || rangosEnOtrosPesos.containsKey(nueva)) return null;
    final int ahora = year * 12 + month;
    if (ultimoCambioDeCategoria > 0 && ahora - ultimoCambioDeCategoria < 12) {
      final int faltan = 12 - (ahora - ultimoCambioDeCategoria);
      return 'Cambiaste de categoría hace menos de un año. El cuerpo necesita tiempo y la promotora no '
          'te va a mover otra vez tan pronto: faltan $faltan ${faltan == 1 ? 'mes' : 'meses'}.';
    }
    if (paso < 0 && f.age >= 35 && cuerpoEn(nueva).grado.index > Corte.normal.index) {
      return 'A los ${f.age} años bajar de categoría es casi imposible: el cuerpo ya no aguanta esos '
          'cortes y recupera peor el agua. Solo si ya pesas cerca del límite y el corte es normal.';
    }
    return null;
  }

  /// En qué puesto entrarías en la categoría de [paso] y qué dejarías.
  ({int rango, String entrada, bool doble, bool conservas, bool vacante}) _entradaAlCambiar(int paso) {
    final f = currentFighter;
    final String antes = f.weightClass;
    final String nueva = categoriaVecina(antes, paso)!;
    final bool vuelve = rangosEnOtrosPesos.containsKey(nueva);
    final League? liga = _ligaDelJugador;
    final bool conTitulo = liga != null && ligaTieneTitulo(liga);
    final bool eraCampeon = conTitulo && f.rank == 0;
    final int defensas = eraCampeon ? (leagueChampions['${liga.acronym}_$antes']?.defenses ?? 0) : 0;
    final bool doble = eraCampeon && paso > 0 && !vuelve && defensas >= 2 && _campeonNpcEn(liga, nueva) != null;
    final bool conservas = conTitulo &&
        (doble || (eraCampeon && vuelve) || (!eraCampeon && f.rank >= 1 && f.rank <= 15));
    final bool vacante = eraCampeon && !conservas;
    if (vuelve) {
      final int r = rangosEnOtrosPesos[nueva]!;
      return (rango: r, entrada: r == 0 ? 'Vuelves a defender tu cinturón.' : 'Vuelves a tu puesto, el #$r.',
          doble: false, conservas: conservas, vacante: vacante);
    }
    if (doble) {
      return (rango: 1, doble: true, conservas: true, vacante: false,
          entrada: 'Campeón con $defensas defensas: vas a por el campeón de ${_nombreCategoria(nueva)} y el doble '
              'cinturón, y conservas el tuyo.');
    }
    if (eraCampeon) {
      return (rango: 3, entrada: 'Llegas como excampeón: entras en el #3.', doble: false, conservas: false, vacante: true);
    }
    if (f.rank >= 1 && f.rank <= 5) {
      return (rango: 8, entrada: 'Llegas con nombre: entras en el #8.', doble: false, conservas: conservas, vacante: false);
    }
    if (f.rank >= 6 && f.rank <= 15) {
      return (rango: 13, entrada: 'Entras en el #13.', doble: false, conservas: conservas, vacante: false);
    }
    return (rango: 99, entrada: 'Empiezas sin ranking.', doble: false, conservas: false, vacante: false);
  }

  /// Lo que pasaría al cambiar a la categoría de [paso], en frases.
  List<String> previsionDeCambio(int paso) {
    final e = _entradaAlCambiar(paso);
    final String antes = _nombreCategoria(currentFighter.weightClass);
    return [
      e.entrada,
      if (e.conservas)
        currentFighter.rank == 0
            ? 'Conservas el cinturón de $antes un año: si no lo defiendes, queda vacante.'
            : 'Conservas tu puesto en $antes (#${currentFighter.rank}) un año.',
      if (e.vacante) 'Dejas vacante tu cinturón: lo hereda el aspirante.',
      if (paso < 0 && !rangosEnOtrosPesos.containsKey(categoriaVecina(currentFighter.weightClass, paso)))
        'Los primeros cortes en la categoría nueva cuestan más: el cuerpo no está hecho a ellos'
            '${currentFighter.age > 30 ? ', y a tu edad aún menos' : ''}.',
      'No podrás cambiar otra vez en un año, salvo para volver a una categoría donde conserves puesto.',
    ];
  }

  String cambiarDeCategoria(int paso, {bool obligada = false}) {
    final String? no = motivoParaNoCambiar(paso, obligada: obligada);
    if (no != null) return no;
    final f = currentFighter;
    final String antes = f.weightClass;
    final String nueva = categoriaVecina(antes, paso)!;
    final int ahora = year * 12 + month;
    final bool vuelve = rangosEnOtrosPesos.containsKey(nueva);
    final League? liga = _ligaDelJugador;
    final e = _entradaAlCambiar(paso);
    final int rangoAntes = f.rank;
    if (vuelve) {
      rangosEnOtrosPesos.remove(nueva);
      caducaRangoEnOtroPeso.remove(nueva);
    }
    if (e.doble) vaPorElDobleCinturon = true;
    final int nuevoRango = e.rango;
    final String entrada = e.entrada;

    // Lo que dejas: el puesto se conserva un año; el cinturón, solo si vas a
    // por el doble o vuelves a defender otro.
    if (e.conservas) {
      rangosEnOtrosPesos[antes] = rangoAntes;
      caducaRangoEnOtroPeso[antes] = ahora + 12;
    } else if (e.vacante && liga != null) {
      _dejarVacanteEnPeso(liga, antes, '${f.name} deja vacante el cinturón de ${liga.name} para cambiar de categoría.');
    }

    f.weightClass = nueva;
    f.rank = nuevoRango;
    if (liga != null) {
      _leagueRosters.remove('${liga.acronym}_$antes');
      _leagueRosters.remove('${liga.acronym}_$nueva');
    }
    currentOffer = null;
    _mundoForzado = true;
    if (!vuelve) ultimoCambioDeCategoria = ahora;
    pesajesTrasBajar = paso < 0 && !vuelve ? 0 : 99;
    _addSocialNews('${f.name} ${paso > 0 ? 'sube' : 'baja'} a ${_nombreCategoria(nueva)}.');
    return 'Ahora peleas en ${_nombreCategoria(nueva)} (límite ${kg(limiteKg(nueva))}). $entrada '
        '${textoDeCategoria(nueva).first}';
  }

  /// El campeón (del mundo) de [peso] en [liga], si lo hay.
  Fighter? _campeonNpcEn(League liga, String peso) {
    final List<String> tags = kEtiquetasPorLiga[liga.acronym] ?? [liga.acronym];
    final String? registrado = leagueChampions['${liga.acronym}_$peso']?.fighterName;
    final suyos = _globalFighters.where((x) =>
        x.weightClass == peso && tags.contains(x.leagueTag) && x.name != currentFighter.name);
    return suyos.where((x) => x.name == registrado).firstOrNull ?? suyos.where((x) => x.rank == 0).firstOrNull;
  }

  /// El cinturón de [peso] en [liga] queda vacante: lo hereda el #1.
  void _dejarVacanteEnPeso(League liga, String peso, String motivo) {
    final List<String> tags = kEtiquetasPorLiga[liga.acronym] ?? [liga.acronym];
    final List<Fighter> ranked = _globalFighters
        .where((x) => x.weightClass == peso && tags.contains(x.leagueTag) && x.name != currentFighter.name &&
            x.rank >= 1 && x.rank <= 15)
        .toList()
      ..sort((a, b) => a.rank.compareTo(b.rank));
    _leagueRosters.remove('${liga.acronym}_$peso');
    if (ranked.isEmpty) {
      leagueChampions.remove('${liga.acronym}_$peso');
      _addSocialNews(motivo);
      return;
    }
    final Fighter heredero = ranked.first;
    heredero.rank = 0;
    for (int i = 1; i < ranked.length; i++) {
      ranked[i].rank = i;
    }
    _nuevoCampeon('${liga.acronym}_$peso', LeagueChampion(liga.acronym, peso, heredero.name,
        monthWon: month, yearWon: year));
    _addSocialNews('$motivo ${heredero.name}, el aspirante, es el nuevo campeón.');
  }

  /// Un año sin pelear en la categoría donde conservabas puesto: se pierde, y
  /// el cinturón queda vacante. Como en la UFC con los dobles campeones.
  void _caducarRangosEnOtrosPesos() {
    final int ahora = year * 12 + month;
    final League? liga = _ligaDelJugador;
    for (final peso in rangosEnOtrosPesos.keys.toList()) {
      if ((caducaRangoEnOtroPeso[peso] ?? 0) > ahora) continue;
      final int r = rangosEnOtrosPesos.remove(peso)!;
      caducaRangoEnOtroPeso.remove(peso);
      if (r == 0 && liga != null) {
        _dejarVacanteEnPeso(liga, peso, '${currentFighter.name} no ha defendido en un año el cinturón de '
            '${_nombreCategoria(peso)} de ${liga.name}: queda vacante.');
      }
    }
  }

  /// Los otros rankings en los que estás, para enseñarlos: "Campeón del peso
  /// pluma", "#4 del peso wélter".
  List<String> otrosRankings() => [
        for (final e in rangosEnOtrosPesos.entries)
          e.value == 0
              ? 'Campeón del ${_nombreCategoria(e.key)}'
              : '#${e.value} del ${_nombreCategoria(e.key)}',
      ];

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
    final rng2 = nuevoAzar();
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
        m.currentFighter.gainFollowers(5000 + nuevoAzar().nextInt(15000));
        m.currentFighter.trashTalkPending = true;
        m._addSocialNews('${m.currentFighter.name} va al ataque en la conferencia. La rivalidad sube de nivel.');
        m.calentar(opponent.name, kCalorPorRuedaDePrensa);
        return '+3 carisma · +5 moral · seguidores nuevos · el rival viene caliente';
      },
      (m) {
        m.currentFighter.discipline = (m.currentFighter.discipline + 2).clamp(0, 100);
        m.currentFighter.gainFollowers(2000 + nuevoAzar().nextInt(5000));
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
    final int nuevos = currentFighter.gainFollowers(25000);
    _addSocialNews('${currentFighter.name} lanza su marca personal. Ya es más que un peleador.');
    return '¡Marca personal registrada! +5 Carisma, +${cifraCorta(nuevos)} seguidores. Los contratos de patrocinio mejorarán.';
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
    Sponsor("MMA Madness Blog", "Blogger local que te paga por aparecer en su canal de vídeos.", 180, 0),
    Sponsor("Fisio SportsClub", "Centro de fisioterapia que quiere asociar su imagen al deporte.", 420, 4),
    Sponsor("FightFuel Drinks", "Bebida isotónica local. Caja mensual y logo en el pantalón corto.", 220, 0),
    Sponsor("Vendas y Guantes SL", "Proveedor de material de entrenamiento local. Sencillo pero fiable.", 280, 0),
    Sponsor("MMA Guerrero Shop", "Tienda online de ropa y accesorios de combate. Sin glamour.", 190, 0),
    Sponsor("Farmacia Deporte Vital", "Farmacia especializada en deportistas: vendas, cremas y fisioterapia.", 380, 3),

    // Nivel 1 - pequeña reputación
    Sponsor("Gimnasio Local Toro Loco", "Te pagan por llevar su logo y dar clases 2h/semana.", 600, 10),
    Sponsor("RumbleGear España", "Ropa técnica de calidad media. Muy seguidos en redes.", 800, 12),
    Sponsor("FrioMax Recovery", "Crioterapia para deportistas. Muy de moda en el deporte.", 700, 10),
    Sponsor("IronBody Nutrition", "Empresa de nutrición deportiva regional con buena imagen.", 1000, 15),
    Sponsor("KnockOut España", "La franquicia llega a España. Contrato de imagen de categoría media.", 1200, 18),
    Sponsor("FightZone TV", "Canal de MMA online. Pagas por aparecer en sus emisiones en directo.", 850, 12),
    Sponsor("Aceites Guerrero", "Almazara española que patrocina deportistas locales. Clásico.", 650, 8),
    Sponsor("Clínica Dental Flores", "Un dentista que quiere estar asociado a los deportes de contacto.", 550, 6),
    Sponsor("Proteinex Labs", "Laboratorio de suplementos emergente. Contrato modesto pero estable.", 950, 14),
    Sponsor("Combat Energy", "Bebida energética regional con imagen agresiva y base de fans joven.", 750, 11),
    Sponsor("MMA Express Podcast", "El podcast de MMA más escuchado en habla hispana. Publicidad integrada.", 620, 9),
    Sponsor("FuerzaTech Iberia", "Distribuidora ibérica de una marca americana conocida en el gym.", 1100, 17),
    Sponsor("Lucha Motors", "Concesionario que patrocina luchadores para darse a conocer.", 830, 13),

    // Nivel 2 - reputación media
    Sponsor("EliteStack Nutrition", "Distribución nacional. Descuentos y fijo mensual sólido.", 1500, 28),
    Sponsor("Kraken Energy (regional)", "Acuerdo regional. Tu cara en las latas locales.", 2000, 30),
    Sponsor("Rebel Combat", "División de combate de Rebel. Imagen de marca internacional.", 2200, 32),
    Sponsor("Maletas Nemov", "Maletas y mochilas para luchadores que viajan por Europa.", 1800, 25),
    Sponsor("Unisport Combat", "Gran cadena deportiva. Contrato de embajador regional.", 1700, 26),
    Sponsor("Lince Apparel", "Ropa técnica de alta visibilidad. Te hacen el kit completo.", 1900, 28),
    Sponsor("ProGuard Equipment", "Fabricante de equipos de protección. Contrato de 2 años.", 2100, 30),
    Sponsor("Academia Spartan Online", "Plataforma de formación de MMA online. Cara de la campaña.", 1600, 22),
    Sponsor("BossGear International", "Equipación de combate de nivel medio-alto. Buena presencia en redes.", 2300, 33),
    Sponsor("Omega Sports Lab", "Laboratorio de nutrición de alto nivel. Contrato de embajador científico.", 1950, 29),
    Sponsor("Refrescos Combate", "Refrescos artesanos ligados al mundo MMA. Muy orgullosos de ello.", 1650, 24),
    Sponsor("ElSport.es", "Portal deportivo con millones de lectores. Colaboración editorial exclusiva.", 1750, 27),
    Sponsor("KettlePro España", "Líder en equipamiento funcional y kettlebells. Te ponen en su web.", 1450, 22),
    Sponsor("Clinica RendimientoMax", "Centro de medicina deportiva. Te cubren revisiones + imagen de marca.", 2050, 31),

    // Nivel 3 - reputación alta
    Sponsor("Bebida Energética THUNDERX", "Tu propia lata edición limitada. Contrato de imagen nacional.", 3500, 55),
    Sponsor("Alianza Gym Oficial", "Asociación con la cadena oficial. Presencia global garantizada.", 4000, 60),
    Sponsor("Vizor Combat", "Gafas, accesorios y ropa técnica de alta gama.", 5000, 65),
    Sponsor("Katana Premium", "Los mejores guantes del mercado. Embajador de marca.", 4500, 58),
    Sponsor("Scientia Nutrition Elite", "Marca europea de suplementos de élite. Patrocinio top.", 3800, 55),
    Sponsor("ActionCam Athletes", "La marca de cámaras te quiere en su equipo de atletas.", 3200, 50),
    Sponsor("Montestella MMA", "Ropa y protecciones de primer nivel. Contrato plurianual.", 4200, 58),
    Sponsor("Iron Armor Combat", "El programa de atletas de élite de Iron Armor.", 5500, 68),
    Sponsor("Vipera Global", "La mayor marca de artes marciales del mundo. Quieren tu imagen.", 5200, 66),
    Sponsor("Apex Hydration", "La bebida de moda entre los atletas de élite. Muy seguidos en redes.", 3600, 52),
    Sponsor("Cola Dorada (internacional)", "El refresco oficial de muchos eventos de MMA. Contrato de imagen.", 4100, 57),
    Sponsor("EliteForm Gym Chain", "Cadena de gimnasios internacional que te quiere como imagen global.", 3900, 56),
    Sponsor("Dario Tech Sports", "Wearables y tecnología deportiva. Tu cara en su campaña global.", 4700, 62),

    // Nivel 4 - élite
    Sponsor("AlphaFit Global", "Contrato de estrella mundial. Vallas publicitarias en 3 países.", 8000, 90),
    Sponsor("Volkmotor Combat", "El grupo Volkmotor patrocina a luchadores de élite europeos.", 10000, 95),
    Sponsor("Vértigo Relojes", "Relojes de lujo que patrocinan al top 10 mundial.", 12000, 100),
    Sponsor("Kinetik Fighting", "El acuerdo más icónico del deporte de combate mundial.", 15000, 110),
    Sponsor("Bisonte Energy Athletes", "El programa de patrocinio más exclusivo del deporte mundial.", 18000, 115),
    Sponsor("Adler Combat Elite", "Contrato de élite con la marca alemana. Icónico.", 14000, 108),
    Sponsor("Motorwerk x Combat", "La alianza más exclusiva entre automoción y deporte de combate.", 11000, 97),
    Sponsor("Pera Fitness+ Elite", "El programa de atletas de la marca tecnológica más valiosa del mundo.", 16000, 112),
    Sponsor("Chronos Prestige Athletes", "Solo dos o tres atletas por deporte. El reloj de los campeones.", 20000, 118),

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
    Sponsor("Cafeteria Errante Coffee", "Cadena de cafeterias de especialidad con clientela joven.", 640, 9),
    Sponsor("Barberia Kings Cut", "La barberia de moda de la ciudad. Muy fuerte en redes.", 720, 11),
    Sponsor("Tattoo Studio Ronin", "Estudio de tatuajes que patrocina peleadores. Tinta incluida.", 580, 8),
    Sponsor("Zumos Naturales BioFruit", "Marca de zumos prensados en frio con imagen saludable.", 690, 10),
    Sponsor("Padel Indoor Center", "Club deportivo que quiere asociarse a un deporte mas duro.", 760, 12),
    Sponsor("Seguros Aguila", "Correduria de seguros local. Aburrido pero paga puntual.", 880, 14),
    Sponsor("Ortopedia Movimiento", "Plantillas y material de recuperacion a medida.", 610, 9),
    Sponsor("Academia Idiomas Fluent", "Te pagan por aparecer en su campana de matriculacion.", 560, 7),
    Sponsor("Inmobiliaria TuCasa", "Agencia local que patrocina deportistas del barrio.", 920, 15),
    Sponsor("Restaurante Brasa Negra", "Asador que te alimenta y te paga. Buen trato.", 780, 12),
    Sponsor("Optica Vision Plus", "Gafas de sol de marca y un fijo mensual decente.", 670, 10),
    Sponsor("Videojuegos RetroBox", "Tienda de videojuegos con comunidad enorme en directo.", 730, 11),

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
    Sponsor("Plataforma CombatePlus Iberia", "Servicio de streaming de MMA regional. Te quieren de imagen.", 2100, 32),
    Sponsor("Suplementos Titan Labs", "Laboratorio con distribucion en toda la peninsula.", 1700, 26),
    Sponsor("Motos ScooterOne", "Marca de motos electricas urbanas. Te dan una y la publicitas.", 1350, 21),

    // Nivel 3 - primera fila
    Sponsor("Eterna Combat", "La marca clasica del boxeo entra en el MMA y te quiere.", 3400, 53),
    Sponsor("Rhino Sports", "Equipamiento de combate con presencia mundial.", 3100, 49),
    Sponsor("Maximum Nutrition Pro", "La marca de proteina mas vendida del mundo.", 4300, 59),
    Sponsor("Navix Athletes", "Relojes y sensores. Te miden hasta el sueno.", 3700, 54),
    Sponsor("Hinchas Fight Merch", "Gigante del merchandising deportivo. Tu linea de camisetas.", 4400, 61),
    Sponsor("ZONA Fight Club", "Plataforma global de deportes de combate. Contrato de imagen.", 4900, 64),
    Sponsor("Boom Energy Athletes", "Bebida energetica con marketing brutal en redes.", 3300, 51),
    Sponsor("Kumo Sports", "Kimonos y equipamiento de grappling de referencia mundial.", 3050, 48),
    Sponsor("Nordic Whey Elite", "Proteina escandinava de gama alta. Imagen limpia y cara.", 4600, 62),
    Sponsor("Sansei Sports Tech", "Wearables y moviles. Campana internacional con tu cara.", 5100, 65),
    Sponsor("Titan Fight Wear", "Ropa de competicion de alto rendimiento. Kit completo a medida.", 3450, 52),
    Sponsor("Sanabria Global", "Marca de equipamiento con crecimiento explosivo.", 3250, 50),

    // Nivel 4 - los que solo llaman a los mejores
    Sponsor("Golfo Airways Athletes", "La aerolinea patrocina a los mejores del mundo. Vuelos incluidos.", 13000, 102),
    Sponsor("Estrella-GT Combat", "El programa de embajadores de la estrella. Coche incluido.", 12500, 100),
    Sponsor("Helvetia Fight Legends", "Relojeria suiza de altisima gama. Solo campeones.", 17000, 113),
    Sponsor("Orbe Athletes Program", "El programa de creadores de elite. Alcance planetario.", 13500, 104),
    Sponsor("Pantera Combat Elite", "La respuesta de Pantera a los contratos de combate de la competencia.", 12000, 99),
    Sponsor("Golfo Sports Investment", "Fondo deportivo que patrocina a las estrellas mundiales.", 19000, 116),
    Sponsor("Streamflix Sports Docs", "Serie documental sobre tu carrera. Contrato de imagen global.", 15500, 110),
    Sponsor("Tokai Global Athletes", "El mayor fabricante del mundo te quiere en su equipo olimpico.", 11500, 98),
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
  ///
  /// Aviso del jugador: "los patrocinios pagan demasiado, con un 5-1 2.000 al
  /// mes es demasiado; investiga cómo son en la vida real". En el circuito
  /// regional el patrocinio es casi todo material y algo de dinero: un acuerdo
  /// modesto ronda las 300 libras por campamento, no por mes. En la UFC no se
  /// pueden llevar logos propios: Venum paga por pelea de 4.000 a 21.000
  /// dólares según la veteranía (42.000 el campeón), y las marcas personales
  /// grandes solo llaman a las estrellas. Antes, de prestigio 40 para arriba
  /// el multiplicador era 1 o más y un 5-1 de la LFA cobraba 2.000 al mes de
  /// una sola marca; ahora, unos 250.
  double get multiplicadorComercial {
    final f = currentFighter;
    final int prestigio = currentLeague?.prestige ?? 0;
    final bool campeon = f.rank == 0;
    final bool top5 = f.rank >= 1 && f.rank <= 5;
    final bool clasificado = f.rank >= 1 && f.rank <= 15;

    // Y luego: "nada de patrocinios de 20.000 siendo NR en la UFC". Con tres
    // marcas grandes al 25% de su tarifa, un sin ranking de la UFA cobraba
    // unos 20.000 al mes. Un no clasificado de la UFC saca unos pocos miles al
    // año de marcas personales: ahora, un 17% de marcas de nivel medio (ver
    // `_techoDeMarcas`), unos 2.000-3.000 al mes con las tres. En la PFC, la
    // ONE o Rizen un poco más: allí se llevan marcas en el pantalón.
    double m;
    if (prestigio >= 95) {
      m = campeon ? 1.4 : (top5 ? 0.45 : (clasificado ? 0.3 : 0.17));
    } else if (prestigio >= 72) {
      m = campeon ? 0.8 : (top5 ? 0.45 : (clasificado ? 0.3 : 0.2));
    } else if (prestigio >= 40) {
      m = campeon ? 0.22 : (clasificado ? 0.16 : 0.12);
    } else if (prestigio >= 20) {
      m = campeon ? 0.18 : 0.12;
    } else if (prestigio >= 10) {
      m = campeon ? 0.14 : 0.1;
    } else {
      m = campeon ? 0.12 : 0.08;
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
    // más de tres millones al año. Ahora, como mucho, un campeón de la UFA con
    // millones de seguidores cobra unos 40.000 al mes de la marca más cara.
    return min(m, 2.0);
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
  /// Hasta qué marcas llegan a llamarte (su reputación mínima).
  int get techoDeMarcas => _techoDeMarcas;

  int get _techoDeMarcas {
    final int p = currentLeague?.prestige ?? 0;
    // En las grandes, las marcas de élite ("solo campeones") llaman al top 5
    // y al campeón; las del ranking, a quien está en él; a un sin ranking, las
    // de nivel medio.
    if (p >= 82) {
      final int r = currentFighter.rank;
      if (r >= 0 && r <= 5) return 999;
      if (r <= 15) return 100;
      return 68;
    }
    if (p >= 50) return 66;
    if (p >= 20) return 35;
    return 15;
  }

  /// Lo más que paga una promotora por pelea, antes del extra de campeón: diez
  /// veces su base en la élite, cinco en las de primera fila y tres en las
  /// regionales.
  static int techoDeBolsa(League l) =>
      l.basePurse * (l.prestige >= 82 ? 10 : (l.prestige >= 40 ? 5 : 3));

  /// Lo más que cobra por pelea (bolsa y bonus) la mayor estrella de una
  /// promotora, con todo: el extra de campeón, la revancha, la otra categoría.
  /// El PPV y los bonos de la noche van aparte; la superpelea, un poco más. Aviso del jugador
  /// (diciembre de 2026): "Topuria cobrará 3-4 millones por pelea, no mucho
  /// más". Medido antes: las subidas se multiplicaban sin techo y una estrella
  /// llegaba a cobrar miles de millones por pelea
  /// (tool/sim/estrella_dinero_test.dart). La UFC real: Topuria, unos 3,5
  /// millones con todo en la UFC 317; Makhachev, 200.000 fijos más el PPV.
  static int techoDeEstrella(League l) {
    if (l.acronym == 'UFA') return kTechoDeEstrellaUfa;
    // Las demás, sobre el techo de renovación de siempre (`techoDeBolsa`): el
    // extra de campeón (x2,5) y un 25% para la revancha o la otra categoría.
    // Así la economía de abajo no cambia; la PFC queda en un millón y ONI en
    // 875.000.
    return (techoDeBolsa(l) * 2.5 * 1.25).round();
  }

  static const int kTechoDeEstrellaUfa = 3200000;

  /// Lo que se lleva Hacienda (y el equipo de una estrella) de una noche de
  /// mucho dinero: nada hasta 150.000, un 30% hasta el millón y un 40% de ahí
  /// para arriba. Lo de abajo no lo toca: la economía del regional sigue
  /// igual de justa. Una estrella real paga un 40-50% entre impuestos,
  /// entrenadores y mánager; sin esto, una carrera de campeón acababa con
  /// cientos de millones (tool/sim/estrella_dinero_test.dart).
  static int impuestoDeEstrella(int ingreso) {
    if (ingreso <= 150000) return 0;
    final int medio = min(ingreso, 1000000) - 150000;
    final int alto = max(0, ingreso - 1000000);
    return (medio * 0.30 + alto * 0.40).round();
  }

  /// Lo más que se firma por pelea en un contrato: el techo de la estrella sin
  /// el extra de campeón (x2,5), que se suma al programar cada pelea. Con
  /// todo (subidas por victoria, contrato adelantado, cláusula y mesa).
  static int techoDeContrato(League l) => redondearDinero(techoDeEstrella(l) / 2.5);

  /// La bolsa de una pelea, sin pasar del techo de la liga.
  int _bolsaDePelea(int bolsa, {bool superpelea = false}) {
    final League? l = currentLeague;
    if (l == null || l.basePurse <= 0) return bolsa;
    return min(bolsa, (techoDeEstrella(l) * (superpelea ? 1.4 : 1.0)).round());
  }

  /// La bolsa de ahora y la del contrato, sin pasar del techo de la liga.
  void _bolsaAlTecho() {
    final League? l = currentLeague;
    if (l == null || l.basePurse <= 0) return;
    final int techo = techoDeContrato(l);
    if (currentContractPurse > techo) currentContractPurse = techo;
    final Contrato? c = contrato;
    if (c != null && c.total > techo) {
      final double k = techo / c.total;
      c
        ..bolsa = redondearDinero(c.bolsa * k)
        ..bonus = redondearDinero(c.bonus * k);
    }
  }

  /// La bolsa con la que se calculan los pagos de una pelea fuera de contrato:
  /// la del contrato, o la de la liga si no hay.
  int get bolsaDeReferencia =>
      currentContractPurse > 0 ? currentContractPurse : (currentLeague?.basePurse ?? 500);

  // ========================================================================
  // --- COMPRAS (lib/compras.dart, lib/tienda_screen.dart) ---
  // ========================================================================

  /// Las veces que te has rejuvenecido, en esta partida.
  int rejuvenecimientos = 0;

  /// La pelea que ya se repitió con una segunda oportunidad: no se repite más.
  String peleaRepetida = '';

  /// Lo que identifica la pelea firmada, o null si no hay (o es de boxeo).
  String? get peleaFirmada {
    final ScheduledFight? s = scheduledFight;
    if (s == null || s.boxeo) return null;
    return '${s.opponent.name}|${s.targetYear}-${s.targetMonth}-${s.targetWeek}';
  }

  /// Cuándo se usó cada recompensa sin anuncio (VIP): como mucho una cada
  /// [kAvancesEntreRecompensas] avances, para que el cansancio siga contando.
  Map<String, int> recompensasVip = {};
  static const int kAvancesEntreRecompensas = 5;

  /// Días que faltan para volver a cobrar una recompensa sin anuncio.
  int diasParaRecompensa(String cual) {
    final int? ultima = recompensasVip[cual];
    if (ultima == null) return 0;
    return max(0, kAvancesEntreRecompensas - (currentAbsWeek - ultima)) * 2;
  }

  void apuntarRecompensa(String cual) => recompensasVip[cual] = currentAbsWeek;

  /// Por qué no te puedes rejuvenecer ahora, o null si puedes.
  String? get porQueNoRejuvenecer {
    if (isRetired && !entrenando) return 'Solo con una carrera en marcha.';
    return puedeRejuvenecer() || puedeRejuvenecer(alEntrenador: true) ? null : 'Ya eres todo lo joven que se puede.';
  }

  bool puedeRejuvenecer({bool alEntrenador = false}) => alEntrenador
      ? entrenando && entrenador!.edad > kEdadDelEntrenadorJoven
      : currentFighter.age > kEdadDeRejuvenecer;

  /// Vuelve a los 18: las habilidades, el récord y los cinturones se quedan; el
  /// daño, las lesiones crónicas y la edad se van. Entrenando, a tu pupilo o a ti.
  String rejuvenecer({bool alEntrenador = false}) {
    rejuvenecimientos++;
    if (alEntrenador && entrenador != null) {
      entrenador!.edad = min(entrenador!.edad, kEdadDelEntrenadorJoven);
      _hito(TipoHito.vida, 'Rejuvenece', detalle: entrenador!.nombre);
      return 'Vuelves a los ${entrenador!.edad} años.';
    }
    final Fighter f = currentFighter;
    f
      ..age = min(f.age, kEdadDeRejuvenecer)
      ..maxChin = 100
      ..maxCardio = 100
      ..maxPower = 100
      ..dudas = 0
      ..cortesExtremos = 0;
    f.chronicInjuries.clear();
    esperasDeVuelta = 0;
    _hito(TipoHito.vida, 'Rejuvenece', detalle: '${f.name}, ${f.age} años');
    return '${f.name} vuelve a tener ${f.age} años.';
  }

  /// Por qué no hace falta una puesta a punto, o null si hace.
  String? get porQueNoPuestaAPunto =>
      fatigue < 1 && injuredWeeks <= 0 && suspensionMedica <= 0 ? 'No te hace falta: estás entero.' : null;

  /// Fatiga, lesión y suspensión médica, a cero.
  String puestaAPunto() {
    fatigue = 0;
    injuredWeeks = 0;
    suspensionMedica = 0;
    suspensionHastaAlta = false;
    motivoSuspension = '';
    return 'Como nuevo: sin fatiga, sin lesión y sin suspensión.';
  }

  /// Unas seis bolsas de las tuyas; sin pelear, según tu negocio.
  int get bolsaDelCampeon {
    final int caja = segundaVida?.promotora?.caja ?? 0;
    final int porNivel = isRetired && !entrenando ? max(50000, (caja * 0.2).round()) : bolsaDeReferencia * 6;
    return (max(15000, porNivel) / 500).round() * 500;
  }

  String cobrarBolsaDelCampeon() {
    final int n = bolsaDelCampeon;
    apuntar('Tienda', n);
    return 'Cobras \$${cifraCorta(n)}.';
  }

  // ── El editor ──

  /// Entrenando, el pupilo es alguien del mundo: su nombre no se toca.
  bool get puedeCambiarDeNombre => !entrenando;

  int valorDe(AtributoEditable a) {
    final Fighter f = currentFighter;
    return switch (a) {
      AtributoEditable.golpeo => f.striking,
      AtributoEditable.lucha => f.grappling,
      AtributoEditable.sumisiones => f.submissions,
      AtributoEditable.defensa => f.takedownDefense,
      AtributoEditable.potencia => f.power,
      AtributoEditable.cardio => f.cardio,
      AtributoEditable.barbilla => f.chin,
      AtributoEditable.vision => f.fightIq,
      AtributoEditable.carisma => f.charisma,
    };
  }

  int minimoDe(AtributoEditable a) => min(40, valorDe(a));

  /// Hasta su techo, y lo que aguante el cuerpo; nunca menos de lo que ya tiene.
  int maximoDe(AtributoEditable a) {
    final Fighter f = currentFighter;
    int techo = min(99, f.potentialCap);
    if (a == AtributoEditable.potencia) techo = min(techo, f.maxPower);
    if (a == AtributoEditable.cardio) techo = min(techo, f.maxCardio);
    if (a == AtributoEditable.barbilla) techo = min(techo, f.maxChin);
    if (a == AtributoEditable.carisma) techo = 99;
    return max(techo, valorDe(a));
  }

  /// Cambia lo que se ha editado. Devuelve por qué no se puede, o null.
  String? editarPeleador({
    required String nombre,
    required String apodo,
    required String pais,
    required FightingStyle estilo,
    required Map<AtributoEditable, int> valores,
  }) {
    final Fighter f = currentFighter;
    final String n = nombre.trim();
    if (puedeCambiarDeNombre && n != f.name) {
      if (n.length < 2) return 'Ponle un nombre.';
      if (_globalFighters.any((x) => x.name == n)) return 'Ya hay un peleador que se llama así.';
      final String antes = f.name;
      f.name = n;
      renombrarPeleadores({antes: n});
      for (int i = 0; i < _globalFighters.length; i++) {
        if (_globalFighters[i].name == antes) _globalFighters[i].name = n;
      }
    }
    f
      ..nickname = apodo.trim()
      ..fightingStyle = estilo;
    if (!entrenando && pais.isNotEmpty) {
      paisDelJugador = pais;
      f.pais = pais;
    }
    valores.forEach((a, v) {
      final int nuevo = v.clamp(minimoDe(a), maximoDe(a));
      final int dif = nuevo - valorDe(a);
      if (dif == 0) return;
      // Las habilidades de su disciplina se mueven con él.
      final String? cat = switch (a) {
        AtributoEditable.golpeo => 'striking',
        AtributoEditable.lucha => 'grappling',
        AtributoEditable.sumisiones => 'submissions',
        AtributoEditable.defensa => 'defense',
        _ => null,
      };
      for (final k in kSubSkillsByCategory[cat] ?? const <String>[]) {
        final int? s = f.subSkills[k];
        if (s != null) f.subSkills[k] = (s + dif).clamp(1, 100);
      }
      switch (a) {
        case AtributoEditable.golpeo:
          f.striking = nuevo;
        case AtributoEditable.lucha:
          f.grappling = nuevo;
        case AtributoEditable.sumisiones:
          f.submissions = nuevo;
        case AtributoEditable.defensa:
          f.takedownDefense = nuevo;
        case AtributoEditable.potencia:
          f.power = nuevo;
        case AtributoEditable.cardio:
          f.cardio = nuevo;
        case AtributoEditable.barbilla:
          f.chin = nuevo;
        case AtributoEditable.vision:
          f.fightIq = nuevo;
        case AtributoEditable.carisma:
          f.charisma = nuevo;
      }
    });
    _mundoForzado = true;
    return null;
  }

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

  // ── Recompensas de cada oficio, una al mes (lib/anuncios.dart) ──

  /// Las pausas de esta partida en las que cabría un anuncio: peleas vividas,
  /// eventos y meses de los negocios. En las primeras no sale ninguno.
  int pausasVividas = 0;

  /// Mes (absoluto) en que se cobró cada una por última vez.
  Map<String, int> recompensasDelMes = {};
  bool _sinCobrar(String cual) => recompensasDelMes[cual] != _mesAbs;
  void _cobrada(String cual) => recompensasDelMes[cual] = _mesAbs;

  /// La promotora te llama antes de tiempo: sin pelea ni oferta, sano y con
  /// contrato.
  bool get puedesLlamarAlAgente =>
      _sinCobrar('llamada') &&
      !isRetired &&
      currentLeague != null &&
      fightsLeftOnContract > 0 &&
      scheduledFight == null &&
      currentOffer == null &&
      pendingEvent == null &&
      !suspendido &&
      injuredWeeks <= 0 &&
      reality == null &&
      nacional == null &&
      !enGrandPrix &&
      !isInKots &&
      money >= -1000 &&
      currentAbsWeek >= _fightOfferCooldown &&
      weeksSinceLastFight > 5 + recuperacionDelCorte;

  /// true si ha llegado una oferta.
  bool llamarAlAgente() {
    if (!puedesLlamarAlAgente) return false;
    _generateFightOffer();
    if (currentOffer == null) return false;
    _cobrada('llamada');
    return true;
  }

  bool get puedesHacerCampana => _sinCobrar('campana') && !isRetired;

  /// Los seguidores que deja.
  int hacerCampana() {
    if (!puedesHacerCampana) return 0;
    final int n = seguidoresDeCampana(currentFighter.socialMediaFollowers);
    currentFighter.socialMediaFollowers += n;
    _cobrada('campana');
    return n;
  }

  bool get puedesAnunciarElEvento => eventoProgramado != null && !eventoProgramado!.campana && !esNocheDeEvento;
  void anunciarElEvento() {
    if (puedesAnunciarElEvento) eventoProgramado!.campana = true;
  }

  bool get puedesViajarYa => mesesParaViajar > 0 && _sinCobrar('ojeo');
  void viajarYa() {
    if (!puedesViajarYa) return;
    _agencia!.ultimoViaje = _mesAbs - kMesesEntreViajes;
    _cobrada('ojeo');
  }

  /// Las habilidades de tu pupilo que aún pueden subir: lo que entrena, o todas.
  List<String> get _paraSesionExtra {
    final Fighter f = currentFighter;
    bool sube(String k) => (f.subSkills[k] ?? 100) < f.potentialCap;
    final List<String> elegidas = {...selectedTrainSkills, ...campTrainSkills}.where(sube).toList();
    return elegidas.isNotEmpty ? elegidas : f.subSkills.keys.where(sube).toList();
  }

  bool get puedesDarSesionExtra =>
      entrenando && _sinCobrar('sesion') && injuredWeeks <= 0 && _paraSesionExtra.isNotEmpty;

  /// La habilidad que ha subido un punto, o null.
  String? darSesionExtra({Random? rng}) {
    if (!puedesDarSesionExtra) return null;
    _cobrada('sesion');
    return _unPuntoMas(rng);
  }

  /// Sube un punto una de las habilidades que se entrenan (o cualquiera que
  /// pueda subir) y devuelve cuál.
  String _unPuntoMas(Random? rng) {
    final List<String> l = _paraSesionExtra;
    final String k = l[(rng ?? nuevoAzar()).nextInt(l.length)];
    currentFighter.subSkills[k] = (currentFighter.subSkills[k]! + 1).clamp(1, 100);
    currentFighter.syncStatsFromSubSkills();
    return k;
  }

  // Más recompensas a cambio de un anuncio (diciembre de 2026). El jugador:
  // "metamos más anuncios recompensados, como aumentar la bolsa un 20%". Una
  // vez al mes y solo donde se decide esa cosa. La bolsa no va aquí: es la de
  // después de cada pelea (`bonusDeLaNoche`, lib/anuncios.dart), ganes o pierdas.

  /// Lo que pagan al mes todas tus marcas juntas.
  int get mensualidadDeMarcas => activeSponsors.fold(0, (a, c) => a + c.sponsor.monthlyIncome);
  bool get puedesHacerActoDeMarca => !isRetired && _sinCobrar('marca') && mensualidadDeMarcas > 0;

  /// Un acto con tus patrocinadores (fotos, firma de autógrafos, un vídeo):
  /// cobras una mensualidad más de tus marcas. Devuelve lo cobrado.
  int hacerActoDeMarca() {
    if (!puedesHacerActoDeMarca) return 0;
    final int n = mensualidadDeMarcas;
    apuntar('Patrocinios', n);
    _cobrada('marca');
    return n;
  }

  /// La sesión con el psicólogo, pagada por el anuncio. Solo si te cuesta
  /// dinero, toca ya y hay dudas que quitar.
  bool get puedesPsicologoGratis =>
      _sinCobrar('psicologo') &&
      !tienePsicologo &&
      avancesParaPsicologo == 0 &&
      costeSesionPsicologo > 0 &&
      currentFighter.dudas > 0;

  String sesionConPsicologoGratis() {
    if (!puedesPsicologoGratis) return '';
    _cobrada('psicologo');
    return sesionConPsicologo(gratis: true);
  }

  // Ocho más (diciembre de 2026). El jugador, de la lista propuesta: "hazlos
  // todos tranquilamente y bien implementados". Cada una sale solo donde se
  // decide esa cosa y con su tope: una vez por pelea, por contrato, por gala o
  // al mes. Las de la esquina, el resultado y la gala viven en sus pantallas.

  /// Un campeón de visita en tu gimnasio: el peleador (no el entrenador, que
  /// tiene la sesión extra con su pupilo) sube un punto. Una vez al mes.
  bool get puedesEntrenarConCampeon =>
      !entrenando && !isRetired && _sinCobrar('campeon') && injuredWeeks <= 0 && _paraSesionExtra.isNotEmpty;

  String? entrenarConCampeon({Random? rng}) {
    if (!puedesEntrenarConCampeon) return null;
    _cobrada('campeon');
    return _unPuntoMas(rng);
  }

  /// La rehidratación con el nutricionista tras el pesaje: recuperas la mitad
  /// de lo que el corte te quita esta noche. Una vez por pesaje.
  bool get puedesRehidratarte {
    final Pesaje? p = pesaje;
    return p != null &&
        scheduledFight != null &&
        !p.rehidratado &&
        p.pendiente == DecisionDePeso.ninguna &&
        p.quitaCardio + p.quitaBarbilla + p.quitaPotencia >= 2;
  }

  String rehidratarte() {
    if (!puedesRehidratarte) return '';
    final Pesaje p = pesaje!;
    int mitad(int n) => (n + 1) ~/ 2;
    final int c = mitad(p.quitaCardio), b = mitad(p.quitaBarbilla), po = mitad(p.quitaPotencia);
    _aplicarModCorte('cardio', c);
    _aplicarModCorte('chin', b);
    _aplicarModCorte('power', po);
    p
      ..rehidratado = true
      ..quitaCardio -= c
      ..quitaBarbilla -= b
      ..quitaPotencia -= po;
    final String t = 'Rehidratación con tu nutricionista: sueros, sales y comida medida. Esta noche recuperas '
        '+$c cardio, +$b barbilla${po > 0 ? ' y +$po potencia' : ''}.';
    p.texto = '${p.texto}\n$t';
    return t;
  }

  /// El vídeo del rival: tu equipo estudia sus últimas peleas. Hace falta un
  /// plan elegido; una vez por pelea.
  bool get puedesVerElVideo {
    final ScheduledFight? sf = scheduledFight;
    return sf != null &&
        !sf.videoDelRival &&
        planActual != null &&
        !sf.isKotsFight &&
        !sf.boxeo &&
        pesaje == null &&
        !isRetired;
  }

  void verElVideoDelRival() {
    if (puedesVerElVideo) scheduledFight!.videoDelRival = true;
  }

  /// La rueda de prensa caliente de la semana de pelea: vendes la pelea sin
  /// que se te vaya de las manos. Una vez por pelea.
  bool get puedesHacerRuedaCaliente {
    final ScheduledFight? sf = scheduledFight;
    if (sf == null || sf.ruedaCaliente || sf.isKotsFight || sf.reality || sf.nacional) return false;
    if (!isProfessional || isRetired || pesaje != null || sf.basePurse <= 0) return false;
    final int faltan = weeksUntilFight();
    return faltan >= 0 && faltan <= 4;
  }

  /// Lo que deja: los seguidores ganados y la bolsa nueva.
  ({int seguidores, int bolsa}) hacerRuedaCaliente() {
    if (!puedesHacerRuedaCaliente) return (seguidores: 0, bolsa: 0);
    final ScheduledFight sf = scheduledFight!;
    final Fighter f = currentFighter;
    sf.ruedaCaliente = true;
    sf.basePurse = (sf.basePurse * kBolsaPorRuedaCaliente / 50).round() * 50;
    final int fans = f.gainFollowers(8000);
    calentar(sf.opponent.name, kCalorPorRuedaDePrensa);
    promoterSatisfaction = (promoterSatisfaction + 3).clamp(0, 100);
    _addSocialNews('Rueda de prensa de alto voltaje entre ${f.name} y ${sf.opponent.name}: la pelea se vende sola.');
    return (seguidores: fans, bolsa: sf.basePurse);
  }

  /// El final que se hace viral: otra vez los seguidores que ha dado la pelea.
  /// Lo pide la pantalla del resultado, una vez por pelea.
  int hacerViralElFinal(int ganados) {
    final int n = seguidoresDelViral(ganados);
    currentFighter.socialMediaFollowers += n;
    _addSocialNews('El final de ${currentFighter.name} da la vuelta a las redes.');
    return n;
  }

  /// Una ronda más en la mesa de la oferta de ahora.
  bool get puedesOtraRondaEnLaMesa {
    final LeagueOffer? o = currentLeagueOffer;
    return o != null && o.mesa != null && sePuedeReabrir(o.mesa!);
  }

  void otraRondaEnLaMesa() {
    if (puedesOtraRondaEnLaMesa) reabrirLaMesa(currentLeagueOffer!.mesa!);
  }

  /// La gala doble: otra vez lo de los premios ganados.
  int cobrarLaGalaDoble(GalaAnual g) {
    final int n = g.ganados * g.dineroPorPremio;
    if (n > 0) apuntar('Anuncios', n);
    return n;
  }

  // Los otros oficios (diciembre de 2026). El jugador: "mete más bloques de
  // anuncios para los demás modos, que casi que nada más hay en el modo
  // peleador, del mismo estilo". Uno al mes cada uno y solo cuando sirve.

  /// Entrenando: una marca de material pone su logo en tu gimnasio este mes.
  /// Cobras lo mismo que un anuncio de dinero del peleador (media bolsa de la
  /// liga). El seminario es otra cosa: se da sin anuncio, en el móvil.
  bool get puedesConseguirMarcaDelGimnasio => entrenando && _sinCobrar('marcaGym');

  int conseguirMarcaDelGimnasio() {
    if (!puedesConseguirMarcaDelGimnasio) return 0;
    final int n = premioAnuncio;
    apuntar('Patrocinios', n);
    _cobrada('marcaGym');
    return n;
  }

  /// Entrenando: una comida con todo el vestuario. Sube la química.
  bool get puedesHacerComidaDeEquipo => entrenando && _sinCobrar('comida') && quimica < 100;

  int hacerComidaDeEquipo() {
    if (!puedesHacerComidaDeEquipo) return 0;
    final int antes = quimica;
    quimica = (quimica + kQuimicaPorComida).clamp(0, 100);
    _cobrada('comida');
    return quimica - antes;
  }

  /// Promotora: una marca patrocina tu próxima noche. A la caja, según tu
  /// prestigio.
  int get patrocinioDeLaNoche => patrocinioPorAnuncio(_promo?.prestigio ?? 0);
  bool get puedesBuscarPatrocinioDeLaNoche => _promo != null && _sinCobrar('patrocinioPromo');

  int buscarPatrocinioDeLaNoche() {
    if (!puedesBuscarPatrocinioDeLaNoche) return 0;
    final Promotora p = _promo!;
    final int n = patrocinioDeLaNoche;
    p.apuntar(year, month, 'Patrocinios', n);
    _cobrada('patrocinioPromo');
    return n;
  }

  /// Promotora: una gira de promoción por la ciudad. Más aficionados.
  bool get puedesHacerGiraDePromocion => _promo != null && _sinCobrar('giraPromo');

  int hacerGiraDePromocion() {
    if (!puedesHacerGiraDePromocion) return 0;
    final Promotora p = _promo!;
    final int n = aficionadosDeGira(p.fans);
    p.fans += n;
    _cobrada('giraPromo');
    return n;
  }

  /// Agencia: una cena con tus clientes. Todos un poco más contentos.
  bool get puedesHacerCenaConClientes =>
      _agencia != null &&
      _sinCobrar('cenaClientes') &&
      _agencia!.representados.values.any((r) => r.satisfaccion < 100);

  int hacerCenaConClientes() {
    if (!puedesHacerCenaConClientes) return 0;
    final Agencia a = _agencia!;
    for (final r in a.representados.values) {
      r.satisfaccion = (r.satisfaccion + kSatisfaccionPorCena).clamp(0, 100);
    }
    _cobrada('cenaClientes');
    return a.representados.length;
  }

  /// Agencia: te entrevistan en un podcast. Más nombre.
  bool get puedesIrAlPodcast => _agencia != null && _sinCobrar('podcast') && _agencia!.fama < 100;

  int irAlPodcast() {
    if (!puedesIrAlPodcast) return 0;
    final Agencia a = _agencia!;
    final int antes = a.fama;
    a.fama = (a.fama + kFamaPorPodcast).clamp(0, 100);
    _cobrada('podcast');
    return a.fama - antes;
  }

  /// La mesa: un clip de tu narración se hace viral. Más credibilidad.
  bool get puedesHacerViralTuNarracion {
    final MesaDeComentarista? mesa = segundaVida?.mesa;
    return mesa != null && mesa.activa && mesa.credibilidad < 100 && _sinCobrar('clipMesa');
  }

  int hacerViralTuNarracion() {
    if (!puedesHacerViralTuNarracion) return 0;
    final MesaDeComentarista mesa = segundaVida!.mesa!;
    final int antes = mesa.credibilidad;
    mesa.credibilidad = (mesa.credibilidad + kCredibilidadPorClip).clamp(0, 100);
    _cobrada('clipMesa');
    return mesa.credibilidad - antes;
  }

  // Cinco más (diciembre de 2026). El jugador: "incluye más anuncios
  // opcionales de este estilo". Mismo criterio: uno al mes y solo si sirve.

  /// Entrenando: los de tu establo que aún pueden subir algo (sin el principal,
  /// que tiene su sesión extra).
  List<Fighter> get _paraClaseMagistral => [
        for (final f in equipo)
          if (f.name != currentFighter.name && f.subSkills.values.any((v) => v < f.potentialCap)) f,
      ];

  bool get puedesDarClaseMagistral => entrenando && _sinCobrar('claseMagistral') && _paraClaseMagistral.isNotEmpty;

  /// Una clase magistral para el resto del establo: uno de ellos sube un punto.
  /// Devuelve quién y en qué, o null.
  ({String quien, String que})? darClaseMagistral({Random? rng}) {
    if (!puedesDarClaseMagistral) return null;
    final Random r = rng ?? nuevoAzar();
    final List<Fighter> l = _paraClaseMagistral;
    final Fighter f = l[r.nextInt(l.length)];
    final List<String> suben = [
      for (final e in f.subSkills.entries)
        if (e.value < f.potentialCap) e.key,
    ];
    final String k = suben[r.nextInt(suben.length)];
    f.subSkills[k] = (f.subSkills[k]! + 1).clamp(1, 100);
    f.syncStatsFromSubSkills();
    _cobrada('claseMagistral');
    return (quien: f.name, que: k);
  }

  /// Promotora: una gala benéfica con tus peleadores. Más prestigio.
  bool get puedesHacerGalaBenefica =>
      _promo != null && _sinCobrar('galaBenefica') && _promo!.prestigio < kPrestigioMaximo;

  int hacerGalaBenefica() {
    if (!puedesHacerGalaBenefica) return 0;
    final Promotora p = _promo!;
    final int antes = p.prestigio;
    p.prestigio = (p.prestigio + kPrestigioPorGala).clamp(0, kPrestigioMaximo);
    _cobrada('galaBenefica');
    _addSocialNews('${p.nombre} organiza una gala benéfica con sus peleadores.');
    return p.prestigio - antes;
  }

  /// Agencia: las promotoras en las que pelean tus clientes.
  Set<String> get _ligasDeTusClientes => {
        for (final n in _agencia?.representados.keys ?? const <String>[])
          if (delMundo(n) case final Fighter f)
            if (ligaDeEtiqueta(f.leagueTag) case final String acr) acr,
      };

  bool get puedesHacerRondaDeLlamadas =>
      _agencia != null &&
      _sinCobrar('rondaLlamadas') &&
      _ligasDeTusClientes.any((acr) => relacionCon(acr) < 100);

  /// Una ronda de llamadas a las promotoras de tus clientes: mejor relación con
  /// todas. Devuelve con cuántas.
  int hacerRondaDeLlamadas() {
    if (!puedesHacerRondaDeLlamadas) return 0;
    final Set<String> ligas = _ligasDeTusClientes;
    for (final acr in ligas) {
      _moverRelacion(acr, kRelacionPorLlamadas);
    }
    _cobrada('rondaLlamadas');
    return ligas.length;
  }

  /// La mesa: te invitan a otro programa. Cobras lo de un evento más.
  bool get puedesIrDeInvitado {
    final MesaDeComentarista? mesa = segundaVida?.mesa;
    return mesa != null && mesa.activa && mesa.sueldo > 0 && _sinCobrar('invitadoMesa');
  }

  int irDeInvitado() {
    if (!puedesIrDeInvitado) return 0;
    final int n = segundaVida!.mesa!.sueldo;
    _bolsillo('Comentarista', n);
    _cobrada('invitadoMesa');
    return n;
  }

  /// La mesa: una comida con la gente de la promotora. Mejor relación.
  bool get puedesComerConLaPromotora {
    final MesaDeComentarista? mesa = segundaVida?.mesa;
    return mesa != null && mesa.activa && mesa.relacion < 100 && _sinCobrar('comidaMesa');
  }

  int comerConLaPromotora() {
    if (!puedesComerConLaPromotora) return 0;
    final MesaDeComentarista mesa = segundaVida!.mesa!;
    final int antes = mesa.relacion;
    mesa.relacion = (mesa.relacion + kRelacionPorComidaDeMesa).clamp(0, 100);
    _cobrada('comidaMesa');
    return mesa.relacion - antes;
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
    Random rng = nuevoAzar();

    // Filtra los que puedes optar y que no te hayan ofrecido ya
    // Sponsors ya activos
    final Set<String> activeNames = activeSponsors.map((c) => c.sponsor.name).toSet();
    // Las categorías que tienes cerradas por exclusividad, y las que ya
    // llevas: dos marcas de lo mismo no se ponen en la misma camiseta.
    final Set<CategoriaDeMarca> ocupadas = {
      for (final c in activeSponsors)
        if (c.categoria != CategoriaDeMarca.otros && c.categoria != CategoriaDeMarca.local) c.categoria,
    };

    final int techo = _techoDeMarcas;
    final List<Sponsor> aTuAlcance = _allPossibleSponsors.where((s) =>
      myRep >= s.minReputation &&
      s.minReputation <= techo &&
      !activeNames.contains(s.name) && // No ofrecer uno ya activo
      !ocupadas.contains(categoriaDe(s))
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
    // La letra pequeña: las que pagan por resultados dan menos fijo.
    final (List<Clausula> clausulas, int fijo) =
        clausulasPara(Sponsor(marca.name, marca.description, oferta, marca.minReputation), rng, entrenando: entrenando);
    final Sponsor chosen = Sponsor(marca.name, marca.description, fijo, marca.minReputation);
    final String letraPequena = clausulas.isEmpty
        ? ''
        : '\n\nLetra pequeña:\n${[for (final c in clausulas) '${textoDeClausula(c, categoriaDe(chosen))}.'].join('\n')}';

    List<String> pitches = [
      "Su agente de marketing te llama directamente. '${chosen.name} quiere tu cara en su campaña. +\$${chosen.monthlyIncome}/mes.'",
      "'${chosen.name} te ha seguido durante tus últimas peleas. Queremos hablar. +\$${chosen.monthlyIncome}/mes.'",
      "Tu mánager te avisa: '${chosen.name} ha hecho una oferta formal. +\$${chosen.monthlyIncome}/mes.'",
      "Mensaje directo: '${chosen.name} te ha enviado una propuesta de patrocinio. +\$${chosen.monthlyIncome}/mes.'",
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
      '${capturedSponsor.name}\n\n$pitch\n\n${capturedSponsor.description}$letraPequena$avisoCambio',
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
        final rng2 = nuevoAzar();
        final List<int> durations = [12, 18, 24, 36];
        final months = durations[rng2.nextInt(durations.length)];
        m.activeSponsors.add(ActiveSponsorContract(capturedSponsor, months, months, m.month, m.year,
            clausulas: clausulas));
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
    // La superpelea, el torneo y el reality tienen su rival y no otro.
    if (sf.superpelea || sf.granPrix || sf.reality || sf.boxeo || sf.nacional) return null;
    if (sf.opponent.rank == 0) return null;
    final roster = _getFightersForLeague(liga)..removeWhere((f) => f.name == sf.opponent.name);
    if (roster.isEmpty) return null;
    return _selectContextualOpponent(currentFighter, roster, rng);
  }

  /// Un rival de tu liga elegido como en cualquier oferta, sin ofrecerlo. Para
  /// los tests de emparejamiento.
  Fighter rivalComoEnUnaOferta(Random rng) =>
      _selectContextualOpponent(currentFighter, _getFightersForLeague(currentLeague!), rng);

  /// El rival de la pelea firmada se cae y entra [nuevo]. La fecha no cambia.
  void cambiarRival(Fighter nuevo) {
    final sf = scheduledFight;
    if (sf == null) return;
    final bool tarde = weeksUntilFight() < 10;
    _addSocialNews('${sf.opponent.name} se lesiona y se cae de la pelea. '
        '${nuevo.name} ocupa su sitio contra ${currentFighter.name}'
        '${tarde ? ', con ${weeksUntilFight() * 2} días de aviso' : ''}.');
    sf.opponent = nuevo;
    sf.rivalSinCampamento = tarde;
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
    // Con la revancha por el título pendiente no se coge otra pelea.
    if (revanchaPorElTitulo != null) return null;
    if (injuredWeeks > 0 || suspendido || reality != null || enGrandPrix || weeksSinceLastFight < 12 ||
        money < -1000) {
      return null;
    }
    if (currentAbsWeek < _fightOfferCooldown || liga.acronym == 'DWC' || liga.acronym == 'IMAF') return null;
    final roster = _getFightersForLeague(liga);
    // Es la oportunidad de saltar: a veces el que se queda sin rival está por
    // encima de ti en el ranking.
    final int yo = currentFighter.rank;
    final List<Fighter> porEncima = [
      for (final x in roster)
        if (!identical(x, currentFighter) && x.name != currentFighter.name && x.rank >= 1 && x.rank < yo &&
            yo - x.rank <= 5 && x.weightClass == currentFighter.weightClass)
          x,
    ];
    final Fighter rival = porEncima.isNotEmpty && rng.nextBool()
        ? porEncima[rng.nextInt(porEncima.length)]
        : roster.isEmpty
            ? _generateLeagueLevelFighter(currentFighter, liga, rng)
            : _selectContextualOpponent(currentFighter, roster, rng);
    if (sinTituloPorPeso && rival.rank == 0) return null;
    final f = _fechaDentroDe(7 + rng.nextInt(5));
    int bolsa = currentContractPurse;
    if (currentFighter.rank == 0) bolsa = (bolsa * 2.5).toInt();
    bolsa = _bolsaDePelea((bolsa * 1.2 / 50).round() * 50);
    return FightOffer(rival, f.$1, f.$2, f.$3, bolsa, sede: _sedeNueva(liga, rng), pocoAviso: true);
  }

  /// Firma la pelea de última hora de [oferta].
  void firmarUltimaHora(FightOffer oferta) {
    if (scheduledFight != null) return;
    currentOffer = oferta;
    acceptOffer();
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
  // --- LA COMISIÓN: SUSPENSIONES MÉDICAS (lib/comision.dart) ---
  // ========================================================================

  /// La comisión no te deja pelear: suspensión médica.
  bool get suspendido => suspensionMedica > 0;

  /// Días que faltan para poder volver a pelear.
  int get diasDeSuspension => suspensionMedica * 2;

  /// Una línea para la interfaz: por qué y cuánto.
  String get textoSuspension {
    if (suspensionMedica > 0) {
      return suspensionHastaAlta
          ? 'Suspensión hasta alta médica, por $motivoSuspension: ${suspensionMedica * 2} días si no pasas '
              'las pruebas neurológicas.'
          : 'Suspensión médica por $motivoSuspension: te quedan ${suspensionMedica * 2} días sin pelear.';
    }
    return '';
  }

  /// Aplica la suspensión de la última pelea y lo cuenta. Devuelve el aviso.
  String _suspender(Suspension s) {
    if (s.avances <= suspensionMedica) return '';
    suspensionMedica = s.avances;
    suspensionHastaAlta = s.hastaAlta;
    motivoSuspension = s.motivo;
    final String quien = currentFighter.name;
    _addSocialNews(s.hastaAlta
        ? 'La comisión suspende a $quien hasta alta médica: ${s.dias} días si no pasa las pruebas '
            'neurológicas, $kDiasConAlta si salen limpias.'
        : 'La comisión suspende a $quien ${s.dias} días por ${s.motivo}.');
    return s.hastaAlta
        ? 'La comisión te suspende hasta alta médica: ${s.dias} días, o $kDiasConAlta si pasas las pruebas '
            'neurológicas.'
        : 'La comisión te suspende ${s.dias} días por ${s.motivo}.';
  }

  /// Lo que cuestan las pruebas neurológicas en tu liga.
  int get costePruebasNeurologicas => costeDeLasPruebas(currentLeague?.prestige ?? 0);

  /// Pasa las pruebas neurológicas que levantan una suspensión "hasta alta".
  /// Si salen limpias, la suspensión se queda en lo de un KO normal.
  String pasarPruebasNeurologicas({Random? rng}) {
    if (!suspensionHastaAlta || suspensionMedica <= 0) return 'No hace falta ningún alta.';
    final int coste = costePruebasNeurologicas;
    if (money < coste) return 'Las pruebas cuestan \$$coste y no te llega.';
    apuntar('Médico', -coste);
    suspensionHastaAlta = false;
    final Random r = rng ?? _rng;
    if (r.nextInt(100) < kPruebasConHallazgo) {
      _addSocialNews('Las pruebas neurológicas de ${currentFighter.name} encuentran algo. '
          'La comisión mantiene la suspensión entera.');
      return 'Las pruebas encuentran una pequeña lesión: la suspensión se queda en '
          '${suspensionMedica * 2} días. Te recomiendan no tener prisa.';
    }
    final int yaPasados = (kDiasSinAlta ~/ 2) - suspensionMedica;
    suspensionMedica = max(0, kDiasConAlta ~/ 2 - yaPasados);
    _addSocialNews('${currentFighter.name} pasa las pruebas neurológicas: la comisión le da el alta'
        '${suspensionMedica > 0 ? ' dentro de ${suspensionMedica * 2} días' : ''}.');
    return suspensionMedica > 0
        ? 'Pruebas limpias. Puedes volver a pelear en ${suspensionMedica * 2} días.'
        : 'Pruebas limpias. Tienes el alta: ya puedes pelear.';
  }

  /// Si una oferta caería dentro de la suspensión, la promotora la pone para
  /// cuando acaba. Pasa con los callouts y las revanchas pedidas al poco.
  void _fechaTrasLaSuspension(FightOffer o) {
    if (!suspendido) return;
    final int faltan = avancesHasta(o.targetWeek, o.targetMonth, o.targetYear);
    final int minimo = suspensionMedica + 4;
    if (faltan >= minimo) return;
    final f = _fechaDentroDe(minimo);
    o
      ..targetWeek = f.$1
      ..targetMonth = f.$2
      ..targetYear = f.$3;
  }

  /// Cada avance: corre el reloj de la suspensión.
  void _tickComision() {
    if (suspensionMedica <= 0) return;
    suspensionMedica--;
    if (suspensionMedica == 0) {
      suspensionHastaAlta = false;
      _addSocialNews('Se acaba la suspensión médica de ${currentFighter.name}: ya puede volver a pelear.');
    }
  }

  // ========================================================================
  // --- DÓNDE SE PELEA, EL VIAJE Y EL PÚBLICO (lib/sede.dart) ---
  // ========================================================================

  /// La ciudad de una pelea nueva en [l].
  Sede _sedeNueva(League l, Random rng) => sedePara(l.acronym, l.region, rng);

  /// La sede de la pelea firmada.
  Sede? get sedeDeLaPelea => scheduledFight?.sede;

  /// La pelea firmada pide pensar el viaje: jet lag o altitud. Se decide
  /// entre veinte y diez días antes. Aviso del jugador: "lo de viajar antes,
  /// que lo ponga cuando quedan diez días o más de campamento, no cuando
  /// quedan dos; ahí ya no da tiempo". Sin decidir, se llega justo.
  bool get viajePorDecidir {
    final ScheduledFight? sf = scheduledFight;
    final Sede? s = sf?.sede;
    if (sf == null || s == null || sf.isKotsFight || sf.llegadaPronto != null) return false;
    final int faltan = weeksUntilFight();
    // Desde donde vives: si te has mudado, el viaje sale de allí.
    return faltan >= kAvancesParaLlegarPronto && faltan <= 10 && viajeQueSeNota(s, paisDeBase);
  }

  /// Avances de dos días que tienen que quedar para llegar diez días antes o
  /// irse de campamento fuera: diez días.
  static const int kAvancesParaLlegarPronto = 5;

  /// Lo que cuesta llegar diez días antes a la pelea firmada.
  int get costeDeLlegarPronto => costeLlegarPronto(currentLeague?.prestige ?? 0);

  /// Cómo te dejaría el viaje si llegas justo, para explicarlo en la tarjeta.
  EfectoDelViaje? get viajeSiLlegasJusto {
    final Sede? s = sedeDeLaPelea;
    return s == null ? null : efectoDelViaje(s, paisDeBase, llegadaPronto: false);
  }

  /// Decide el viaje. Llegar pronto cuesta dinero y los últimos días se
  /// entrena en un gimnasio prestado; llegar justo sale gratis y se paga en la
  /// jaula. Devuelve lo que ha pasado.
  String decidirViaje({required bool pronto}) {
    final ScheduledFight? sf = scheduledFight;
    final Sede? s = sf?.sede;
    if (sf == null || s == null) return '';
    if (!pronto) {
      sf.llegadaPronto = false;
      return 'Llegarás a ${s.ciudad} dos días antes del pesaje. Te ahorras el hotel.';
    }
    final int coste = costeDeLlegarPronto;
    if (money < coste) return 'Llegar antes cuesta \$$coste y no te llega.';
    apuntar('Viajes', -coste);
    sf.llegadaPronto = true;
    final EfectoDelViaje e = efectoDelViaje(s, paisDeBase, llegadaPronto: true);
    return 'Llegarás a ${s.ciudad} diez días antes. Los últimos entrenamientos, en un gimnasio prestado'
        '${e.altitud ? '; a ${s.altitud} metros el cuerpo se adapta, pero no del todo' : ''}.';
  }

  /// El viaje, en la jaula: se aplica en el pesaje, como el corte, y se
  /// devuelve al terminar la pelea.
  String _efectosDelViaje() {
    final ScheduledFight? sf = scheduledFight;
    final Sede? s = sf?.sede;
    if (sf == null || s == null || sf.isKotsFight) return '';
    final EfectoDelViaje e = efectoDelViaje(s, paisDeBase, llegadaPronto: sf.llegadaPronto == true);
    if (e.nada) return '';
    _aplicarModCorte('cardio', -e.cardio);
    _aplicarModCorte('striking', -e.striking);
    final List<String> por = [
      if (e.jetLag && sf.llegadaPronto != true) '${horasDeDiferencia(s, paisDeBase)} horas de diferencia',
      if (e.altitud) '${s.altitud} metros de altitud',
    ];
    return 'El viaje a ${s.ciudad} (${por.join(' y ')}): −${e.cardio} de cardio'
        '${e.striking > 0 ? ' y −${e.striking} de striking' : ''} esta noche.';
  }

  /// Quién tiene al público esta noche: 1, tú; -1, tu rival; 0, nadie.
  int get localiaDeLaPelea {
    final ScheduledFight? sf = scheduledFight;
    final Sede? s = sf?.sede;
    final League? liga = currentLeague;
    if (sf == null || s == null || sf.isKotsFight) return 0;
    // El público es del que pelea en su país; si los dos son de allí, de nadie.
    final bool rivalDeLaCasa = paisDe(sf.opponent) == s.pais;
    if (s.pais == paisDelJugador && rivalDeLaCasa) return 0;
    if (liga == null) return 0;
    // Tras un año viviendo allí, su público también es tuyo.
    if (teHanAdoptado && s.pais == base.pais && !rivalDeLaCasa) return 1;
    return localiaDe(s, paisDelJugador, rivalDeLaCasa: rivalDeLaCasa);
  }

  /// La forma que pierdes por aceptar con días de aviso, menos lo que te da el
  /// plan de pelea del campamento (que puede restar si no acierta).
  double get castigoFormaJugador =>
      (scheduledFight?.pocoAviso == true ? 0.03 : 0.0) -
      (efectoDelPlanActual ?? 0) +
      castigoPorLlegada +
      (cabezaEnCasa ? 0.03 : 0.0) +
      castigoPorElEstudio -
      efectoDelCampamento -
      0.015 * intensidadDeLaPelea;

  /// Lo que ven de ti los rivales en el vídeo (lib/estudio.dart).
  LecturaDeLosRivales get lecturaDeLosRivales => lecturaDe(currentFighter);

  /// El estudio del rival esta noche: te espera preparado si eres previsible,
  /// salvo que llegues con un plan que no espera. Contra un sustituto de
  /// última hora no hay estudio que valga.
  double get castigoPorElEstudio {
    final ScheduledFight? sf = scheduledFight;
    if (sf == null || sf.isKotsFight || sf.rivalSinCampamento) return 0;
    return castigoPorEstudio(lecturaDeLosRivales, planActual);
  }

  /// El plan de la pelea firmada, si se ha elegido.
  PlanDePelea? get planActual {
    final int i = scheduledFight?.plan ?? -1;
    return i < 0 || i >= PlanDePelea.values.length ? null : PlanDePelea.values[i];
  }

  /// Lo que dará o quitará el plan esta noche.
  double? get efectoDelPlanActual {
    final ScheduledFight? sf = scheduledFight;
    final PlanDePelea? p = planActual;
    if (sf == null || p == null) return null;
    // Con el vídeo del rival estudiado, el plan cuenta como trabajado entero:
    // rinde más si acierta y, si ataca lo que mejor hace, al menos no castiga.
    final int avances = sf.videoDelRival ? kAvancesParaElPlan : sf.avancesConPlan;
    double efecto = efectoDelPlan(p, currentFighter, sf.opponent, avances);
    if (sf.videoDelRival) efecto = efecto > 0 ? efecto * kPlanConVideo : 0;
    return efecto > 0 && _conMetodo(MetodoEntrenador.lecturaDeRivales) ? efecto * 1.5 : efecto;
  }

  /// Lo que se espera de ti contra [rival]: la probabilidad de que ganes.
  double probabilidadContra(Fighter rival) =>
      probabilidadDeGanar(currentFighter, rival, localia: scheduledFight == null ? 0 : localiaDeLaPelea);

  /// Lo que deja haber ganado de tapado o perdido de gran favorito.
  void _trasElPronostico(double p, {required bool gano, required Fighter rival}) {
    final f = currentFighter;
    if (gano && esTapado(p)) {
      bonusReputation += 3;
      pressRating = (pressRating + 3).clamp(0, 100);
      f.gainFollowers(10000);
      _addSocialNews('Sorpresa: ${f.name} gana a ${rival.name} siendo el tapado.');
    } else if (!gano && esGranFavorito(p)) {
      bonusReputation -= 2;
      f.gainFollowers(-3000);
      _addSocialNews('Batacazo: ${f.name} pierde con ${rival.name} siendo gran favorito.');
    }
  }

  /// Elige (o cambia) el plan de pelea. Cambiarlo empieza el trabajo de cero.
  void elegirPlan(PlanDePelea p) {
    final ScheduledFight? sf = scheduledFight;
    if (sf == null || sf.plan == p.index) return;
    sf
      ..plan = p.index
      ..avancesConPlan = 0;
  }

  /// La forma que pierde un sustituto que entra sin campamento.
  double get castigoFormaRival =>
      (scheduledFight?.rivalSinCampamento == true ? 0.05 : 0.0) - (rivalMotivado ? kRivalMotivado : 0.0) -
      0.015 * intensidadDeLaPelea;

  /// Antes de la campana: las dudas del rival, leídas de su historial.
  void prepararRival() {
    final Fighter? r = scheduledFight?.opponent;
    if (r == null) return;
    r.dudas = dudasPorHistorial(r, year, month);
  }

  // ========================================================================
  // --- PELEAS CON POCO AVISO Y RIVALES QUE SE CAEN ---
  // ========================================================================

  /// Lo que deja haber aceptado con días de aviso: la promotora te lo debe.
  void _trasPocoAviso(bool gano, Fighter rival) {
    promoterSatisfaction = (promoterSatisfaction + 8).clamp(0, 100);
    if (gano) {
      bonusReputation += 3;
      currentFighter.gainFollowers(8000);
      _addSocialNews('${currentFighter.name} aceptó con días de aviso y gana a ${rival.name}. '
          'La promotora no lo olvidará.');
    } else {
      _addSocialNews('${currentFighter.name} cae ante ${rival.name}, pero salvó el cartel aceptando con días '
          'de aviso. La promotora se lo agradece.');
    }
  }

  /// En las últimas semanas, a veces el rival se cae. Si hay quien le
  /// sustituya, decides; si no, la pelea se cancela y la promotora paga lo de
  /// presentarse, como en las grandes.
  void _quizaSeCaeElRival() {
    final ScheduledFight? sf = scheduledFight;
    if (sf == null || sf.isKotsFight || !isProfessional || pendingEvent != null || pesaje != null) return;
    if (_eventCooldown > 0 || sf.boxeo || sf.reality || sf.superpelea || sf.granPrix || sf.nacional) return;
    final int faltan = weeksUntilFight();
    if (faltan < 1 || faltan > 6 || _rng.nextDouble() >= 0.01) return;
    final Fighter? nuevo = _rng.nextInt(100) < 75 ? sustitutoDelRival(_rng) : null;
    final String rival = sf.opponent.name;
    final int fija = (sf.basePurse * (contrato?.parteFija ?? 0.5) / 50).round() * 50;
    if (nuevo == null) {
      _cancelarConBolsa(sf, fija, '$rival se cae a ${faltan * 2} días y no hay sustituto');
      return;
    }
    pendingEvent = RandomEvent(
      'Tu rival se cae a ${faltan * 2} días',
      '$rival se lesiona en la última semana de campamento. La promotora tiene a ${nuevo.name} '
          '(${nuevo.wins}-${nuevo.losses}-${nuevo.draws}${nuevo.rank >= 1 && nuevo.rank <= 15 ? ', #${nuevo.rank}' : ''}), '
          'que llegaría sin campamento. Si no peleas, cobras lo de presentarte: \$$fija.',
      'Pelear contra ${nuevo.name}',
      'Cobrar y esperar',
      (m) {
        final ScheduledFight? p = m.scheduledFight;
        if (p == null) return 'La pelea ya no existe.';
        m.cambiarRival(nuevo);
        p.rivalSinCampamento = true;
        return 'Tu rival ahora es ${nuevo.name}. Llega sin campamento: ojo, que no tiene nada que perder.';
      },
      (m) {
        final ScheduledFight? p = m.scheduledFight;
        if (p == null) return 'La pelea ya no existe.';
        return m._cancelarConBolsa(p, fija, '$rival se cae y no aceptas al sustituto');
      },
    );
  }

  /// Se cae la pelea sin culpa tuya: cobras la parte fija y la promotora te
  /// busca otra pronto. Devuelve lo que ha pasado.
  String _cancelarConBolsa(ScheduledFight sf, int fija, String motivo) {
    scheduledFight = null;
    assignedReferee = null;
    clearWeightCutEffects();
    if (fija > 0) apuntar('Bolsas', fija);
    // El campamento está hecho: la siguiente oferta llega antes.
    weeksSinceLastFight = max(weeksSinceLastFight, 18);
    _addSocialNews('$motivo: se cancela la pelea de ${currentFighter.name}. '
        '${fija > 0 ? 'La promotora le paga los \$$fija de presentarse.' : ''}');
    return 'Se cancela la pelea${fija > 0 ? ' y cobras \$$fija de presentarte' : ''}. La promotora te buscará otra pronto.';
  }

  // ========================================================================
  // --- LA CABEZA: DUDAS Y PSICÓLOGO (lib/mente.dart) ---
  // ========================================================================

  /// Tienes psicólogo deportivo en tu gimnasio.
  bool get tienePsicologo =>
      playerGym?.coaches.any((c) => c.specialty == CoachSpecialty.sports_psych) ?? false;

  /// Lo que cuesta una sesión suelta con el psicólogo.
  int get costeSesionPsicologo => costeDeSesion(currentLeague?.prestige ?? 0);

  /// Avances que faltan para poder volver al psicólogo.
  int get avancesParaPsicologo =>
      max(0, ultimaSesionPsicologo + kAvancesEntreSesiones - currentAbsWeek);

  /// Una sesión con el psicólogo: baja las dudas y sube algo la moral.
  String sesionConPsicologo({bool gratis = false}) {
    final f = currentFighter;
    if (avancesParaPsicologo > 0) return 'La próxima sesión es dentro de ${avancesParaPsicologo * 2} días.';
    final int coste = tienePsicologo || gratis ? 0 : costeSesionPsicologo;
    if (money < coste) return 'La sesión cuesta \$$coste y no te llega.';
    if (coste > 0) apuntar('Médico', -coste);
    ultimaSesionPsicologo = currentAbsWeek;
    final int antes = f.dudas;
    f.dudas = max(0, f.dudas - kAlivioDeSesion);
    f.morale = (f.morale + 5).clamp(0, 100);
    if (antes == 0) return 'Hablas una hora con el psicólogo. No hay nada que arreglar: +5 de moral.';
    return 'Hablas de la última derrota con el psicólogo. Dudas ${antes - f.dudas} puntos menos (quedan '
        '${f.dudas}) y +5 de moral.';
  }

  /// Cada avance: el tiempo cura algo.
  void _alivioMental() {
    final f = currentFighter;
    final double alivio = alivioPorAvance(psicologo: tienePsicologo) * (_conMetodo(MetodoEntrenador.psicologia) ? 2 : 1);
    if (f.dudas > 0 && _rng.nextDouble() < alivio) f.dudas--;
  }

  // ========================================================================
  // --- EL EQUIPO: TUS COMPAÑEROS DE GIMNASIO (lib/equipo.dart) ---
  // ========================================================================

  /// Los nombres de tus compañeros, que son peleadores del mundo.
  List<String> companeros = [];

  /// El gimnasio con el que se formó el equipo: si cambias, cambia la gente.
  String gimnasioDeLosCompaneros = '';

  /// El gimnasio en el que entrenas ahora.
  String get _gimnasioActual => playerGym?.name ?? currentGym?.name ?? '';

  /// Tus compañeros que siguen en activo.
  List<Fighter> get equipo => [
        for (final n in companeros)
          if (delMundo(n) case final Fighter f) f,
      ];

  /// Cuántos caben aún en tu establo. Al colgar los guantes tus compañeros se
  /// vienen contigo aunque sean más que las plazas: entonces, ninguno.
  int get plazasLibresDelEstablo => max(0, (entrenador?.capacidadDelEstablo ?? 0) - companeros.length);

  /// Si [nombre] entrena contigo.
  bool esCompanero(String nombre) => companeros.contains(nombre);

  /// Forma el equipo del gimnasio en el que estás, si aún no está formado, y
  /// quita a quien se haya retirado.
  void _ponerAlDiaElEquipo() {
    final String gym = _gimnasioActual;
    if (gym.isEmpty || _globalFighters.isEmpty) return;
    if (gym != gimnasioDeLosCompaneros && entrenador != null && companeros.isNotEmpty) {
      // Tu establo te sigue: cambian las paredes, no la gente.
      gimnasioDeLosCompaneros = gym;
      return;
    }
    if (gym != gimnasioDeLosCompaneros) {
      final bool habia = gimnasioDeLosCompaneros.isNotEmpty && companeros.isNotEmpty;
      _formarEquipo(gym);
      if (habia && companeros.isNotEmpty) {
        _addMoment('Nuevo gimnasio, gente nueva: ${companeros.take(3).join(', ')}'
            '${companeros.length > 3 ? ' y alguno más' : ''}.');
      }
      return;
    }
    final List<String> fuera = [for (final n in companeros) if (delMundo(n) == null) n];
    for (final n in fuera) {
      companeros.remove(n);
      agendaDelEstablo.removeWhere((p) => p.peleador == n);
      _addMoment('$n, tu compañero de gimnasio, cuelga los guantes. El vestuario le despide.');
    }
    // Al empezar el mes, tu gimnasio propio se pone al día con lo que atrae.
    if (week == 1 && playerGym != null && entrenador == null) _renovarTuGimnasio(avisar: true);
    // En un gimnasio de fuera la gente también va y viene: alguno se muda y
    // llega otro de la zona.
    if (week == 1 && playerGym == null && entrenador == null && currentGym != null) _relevoEnElGimnasio(currentGym!);
    // Y los sparrings de pago: cada dos meses, unos se van y llegan otros.
    if (week == 1) _avisarDeLosSparringsNuevos();
  }

  /// Un compañero de un gimnasio de fuera se va (a veces) y llega otro de la
  /// misma zona y del nivel del gimnasio.
  void _relevoEnElGimnasio(Gym gym) {
    if (companeros.isEmpty || _rng.nextInt(100) >= 30) return;
    final Set<String> cantera = kCanteraDe[gym.region] ?? const {'España'};
    final (double minimo, double maximo) = nivelDelEquipo(gym.tier);
    final List<Fighter> candidatos = [
      for (final f in _globalFighters)
        if (!identical(f, currentFighter) &&
            f.name != currentFighter.name &&
            !companeros.contains(f.name) &&
            f.age <= 38 &&
            f.wins + f.losses > 0 &&
            _regionDeEtiqueta(f.leagueTag, cantera) &&
            nivelDe(f) >= minimo &&
            nivelDe(f) <= maximo)
          f,
    ];
    if (candidatos.isEmpty) return;
    final String seVa = companeros[_rng.nextInt(companeros.length)];
    final Fighter llega = candidatos[_rng.nextInt(candidatos.length)];
    companeros[companeros.indexOf(seVa)] = llega.name;
    _sparringsEquipo = null;
    _addMoment('$seVa se va de ${gym.name} y llega ${llega.name} a entrenar contigo.');
  }

  // --- LOS SPARRINGS DE PAGO DEL GIMNASIO (lib/sparring_del_gimnasio.dart) ---

  /// La región de tu gimnasio propio, por tu país.
  String get _regionDeTuGimnasio => switch (paisDelJugador) {
        'Brasil' || 'México' || 'Argentina' || 'Chile' || 'Colombia' || 'Perú' || 'Venezuela' || 'Cuba' => 'Latam',
        'EE.UU.' => 'EE.UU.',
        'Canadá' => 'Canadá',
        'Japón' || 'China' || 'Corea del Sur' || 'Tailandia' || 'Filipinas' || 'Kazajistán' || 'Mongolia' => 'Asia',
        _ => 'España',
      };

  /// Cada dos meses, una tanda nueva.
  int get _tandaDeSparrings => (year * 12 + month) ~/ 2;

  List<SparringPartner>? _sparringsDePago;
  String _claveDePago = '';

  /// Los sparrings de pago que pasan ahora por tu gimnasio: de su región y su
  /// nivel, y cambian cada dos meses.
  List<SparringPartner> get sparringsDePagoDelGimnasio {
    final Gym? fuera = playerGym == null ? currentGym : null;
    final String gym = playerGym?.name ?? fuera?.name ?? '';
    final String region = fuera?.region ?? _regionDeTuGimnasio;
    final GymTier tier = fuera?.tier ?? tierDeTuGimnasio(playerGym?.level ?? 1);
    final int tanda = _tandaDeSparrings;
    final String clave = '$gym#$region#${tier.name}#$tanda';
    if (_sparringsDePago != null && clave == _claveDePago) return _sparringsDePago!;
    _claveDePago = clave;
    return _sparringsDePago = sparringsDePago(gimnasio: gym, region: region, tier: tier, tanda: tanda);
  }

  /// Al empezar una tanda, quién llega al gimnasio.
  void _avisarDeLosSparringsNuevos() {
    if ((year * 12 + month) % 2 != 0) return; // la tanda acaba de cambiar
    final Gym? fuera = playerGym == null ? currentGym : null;
    final String gym = playerGym?.name ?? fuera?.name ?? '';
    if (gym.isEmpty) return;
    final String region = fuera?.region ?? _regionDeTuGimnasio;
    final GymTier tier = fuera?.tier ?? tierDeTuGimnasio(playerGym?.level ?? 1);
    final List<SparringPartner> antes = sparringsDePago(gimnasio: gym, region: region, tier: tier, tanda: _tandaDeSparrings - 1);
    final List<String> llegan = quienLlega(antes, sparringsDePagoDelGimnasio);
    if (llegan.isEmpty) return;
    _addMoment(llegan.length == 1
        ? 'Llega un sparring nuevo a $gym: ${llegan.single}.'
        : 'Sparrings nuevos en $gym: ${llegan.take(3).join(', ')}.');
  }

  // --- TU GIMNASIO ATRAE GENTE (lib/tu_gimnasio.dart) ---

  /// Lo que pesa el local: nivel, instalaciones y técnicos.
  ({int nivel, int instalaciones, int tecnicos})? get puntosDelLocalDeTuGimnasio =>
      playerGym == null ? null : puntosDelLocal(playerGym!);

  /// Lo que pesas tú: nivel, liga, ranking y récord.
  ({int nivel, int liga, int ranking, int record}) get puntosTuyosEnElGimnasio => puntosTuyos(
        media: currentFighter.mediaGeneral,
        prestigioDeLiga: isProfessional ? (currentLeague?.prestige ?? 0) : 0,
        rank: isProfessional ? currentFighter.rank : -1,
        victorias: currentFighter.wins,
        derrotas: currentFighter.losses,
      );

  /// De 0 a 100: cuánto quieren entrenar contigo.
  int get atractivoDeTuGimnasio {
    final l = puntosDelLocalDeTuGimnasio;
    if (l == null) return 0;
    final t = puntosTuyosEnElGimnasio;
    return (l.nivel + l.instalaciones + l.tecnicos + t.nivel + t.liga + t.ranking + t.record).clamp(0, 100);
  }

  TironDelGimnasio get tironDeTuGimnasio => TironDelGimnasio(atractivoDeTuGimnasio);

  /// Quién querría entrenar en tu gimnasio ahora, del mejor al peor.
  List<Fighter> _quienQuiereVenir(TironDelGimnasio tiron) {
    final String? miLiga = isProfessional ? currentLeague?.acronym : null;
    bool llega(Fighter f) => switch (tiron.alcance) {
          AlcanceDelGimnasio.pais => paisDe(f) == paisDelJugador,
          AlcanceDelGimnasio.liga => paisDe(f) == paisDelJugador || (miLiga != null && ligaDeEtiqueta(f.leagueTag) == miLiga),
          AlcanceDelGimnasio.mundo => true,
        };
    final Set<String> pesos = {
      currentFighter.weightClass,
      if (categoriaVecina(currentFighter.weightClass, 1) case final String a) a,
      if (categoriaVecina(currentFighter.weightClass, -1) case final String b) b,
    };
    final List<Fighter> l = [
      for (final f in _globalFighters)
        if (!identical(f, currentFighter) &&
            f.name != currentFighter.name &&
            f.age <= 38 &&
            f.wins + f.losses > 0 &&
            nivelDe(f) >= tiron.minimo &&
            nivelDe(f) <= tiron.maximo &&
            llega(f))
          f,
    ];
    // Primero los de tu peso y los vecinos (con ellos se hace sparring de
    // verdad), y dentro, los mejores.
    l.sort((a, b) {
      final int pa = pesos.contains(a.weightClass) ? 0 : 1;
      final int pb = pesos.contains(b.weightClass) ? 0 : 1;
      return pa != pb ? pa.compareTo(pb) : nivelDe(b).compareTo(nivelDe(a));
    });
    return l;
  }

  /// Pone al día quién entrena en tu gimnasio: se quedan los que siguen
  /// queriendo, se va quien se ha quedado muy por debajo y las plazas libres
  /// las llenan los mejores que quieren venir. Devuelve quién llega.
  List<String> _renovarTuGimnasio({bool avisar = false}) {
    if (playerGym == null || entrenador != null || _globalFighters.isEmpty) return const [];
    final TironDelGimnasio tiron = tironDeTuGimnasio;
    gimnasioDeLosCompaneros = playerGym!.name;
    // Quien se queda muy por debajo de lo que atraes busca otro sitio.
    // Tus hijos peleadores entrenan siempre en casa.
    final List<String> seVan = [
      for (final n in companeros)
        if (delMundo(n) case final Fighter f when nivelDe(f) < tiron.minimo - 8 && !esTuHijo(n)) n,
    ];
    final List<String> quedan = [
      for (final h in hijosPeleadores)
        if (delMundo(h) != null) h,
      for (final n in companeros)
        if (!seVan.contains(n) && delMundo(n) != null && !esTuHijo(n)) n,
    ];
    final List<String> llegan = [];
    for (final f in _quienQuiereVenir(tiron)) {
      if (quedan.length + llegan.length >= tiron.plazas) break;
      if (quedan.contains(f.name)) continue;
      llegan.add(f.name);
    }
    // Si sobran (has bajado), se van los de menos nivel.
    final List<String> todos = [...quedan, ...llegan];
    if (todos.length > tiron.plazas) {
      todos.sort((a, b) => esTuHijo(a) != esTuHijo(b)
          ? (esTuHijo(a) ? -1 : 1)
          : nivelDe(delMundo(b)!).compareTo(nivelDe(delMundo(a)!)));
      seVan.addAll(todos.sublist(tiron.plazas));
      todos.removeRange(tiron.plazas, todos.length);
    }
    companeros = todos;
    _sparringsEquipo = null;
    if (avisar) {
      final List<String> nuevos = [for (final n in llegan) if (todos.contains(n)) n];
      final String gym = playerGym!.name;
      if (nuevos.length == 1) {
        _addMoment('${nuevos.single} empieza a entrenar en $gym.');
      } else if (nuevos.length > 1) {
        _addMoment('${nuevos.length} peleadores nuevos empiezan a entrenar en $gym: ${nuevos.take(3).join(', ')}.');
      }
      if (seVan.length == 1) {
        _addMoment('${seVan.single} deja $gym: busca un nivel que aquí ya no tiene.');
      } else if (seVan.length > 1) {
        _addMoment('${seVan.length} compañeros dejan $gym: buscan un nivel que aquí ya no tienen.');
      }
    }
    return [for (final n in llegan) if (todos.contains(n)) n];
  }

  /// Tras mejorar el gimnasio: quién llega por ello, en una línea aparte
  /// (se traduce línea a línea) para decírselo al jugador.
  String _quienLlegaPorLaMejora() {
    final List<String> llegan = _renovarTuGimnasio();
    if (llegan.isEmpty) return '';
    return llegan.length == 1
        ? '\n${llegan.single} quiere entrenar contigo.'
        : '\n${llegan.length} peleadores nuevos quieren entrenar contigo: ${llegan.take(3).join(', ')}.';
  }

  void _formarEquipo(String gym) {
    gimnasioDeLosCompaneros = gym;
    _sparringsEquipo = null;
    if (playerGym != null && entrenador == null) {
      companeros = [];
      _renovarTuGimnasio();
      return;
    }
    final Gym? fuera = playerGym == null ? currentGym : null;
    final GymTier tier = fuera?.tier ?? tierDeTuGimnasio(playerGym?.level ?? 1);
    final String region = fuera?.region ?? 'España';
    // Tu gimnasio propio atrae a la gente de tu país.
    final Set<String> cantera = playerGym != null
        ? {for (final e in kPaisDeRegion.entries) if (e.value == paisDelJugador) e.key}
        : (kCanteraDe[region] ?? const {'España'});
    final (double minimo, double maximo) = nivelDelEquipo(tier);
    final Set<String> pesos = {
      currentFighter.weightClass,
      if (categoriaVecina(currentFighter.weightClass, 1) case final String a) a,
      if (categoriaVecina(currentFighter.weightClass, -1) case final String b) b,
    };
    final List<Fighter> candidatos = [
      for (final f in _globalFighters)
        if (!identical(f, currentFighter) &&
            f.name != currentFighter.name &&
            f.age <= 38 &&
            f.wins + f.losses > 0 &&
            (playerGym != null ? paisDe(f) == paisDelJugador : _regionDeEtiqueta(f.leagueTag, cantera)) &&
            nivelDe(f) >= minimo &&
            nivelDe(f) <= maximo)
          f,
    ];
    final int gente = playerGym != null ? (playerGym!.level + 1).clamp(2, 5) : tamanoDelEquipo(tier);
    // Entrenando, el equipo es tu establo: no entra más gente de la que cabe.
    final int n = min(gente, entrenador?.capacidadDelEstablo ?? gente);
    companeros = [for (final f in elegirCompaneros(candidatos, n, semillaDe(gym), pesos)) f.name];
  }

  /// Si la liga de [etiqueta] es de alguna de las [regiones].
  bool _regionDeEtiqueta(String etiqueta, Set<String> regiones) {
    final String? acr = ligaDeEtiqueta(etiqueta);
    if (acr == null) return false;
    final League? l = availableLeagues.where((x) => x.acronym == acr).firstOrNull;
    return l != null && regiones.contains(l.region);
  }

  List<SparringPartner>? _sparringsEquipo;
  String _claveSparrings = '';

  /// Tus compañeros como sparrings: gratis y de su nivel, sin pasar del techo
  /// de tu gimnasio. Se guardan los mismos objetos mientras el equipo no cambie
  /// para que la selección de la pantalla aguante entre repintados.
  List<SparringPartner> get sparringsDelEquipo {
    final Gym? fuera = playerGym == null ? currentGym : null;
    final int techo = playerGym != null && entrenador == null
        ? tironDeTuGimnasio.techoDeSparring
        : techoDeSparring(fuera?.tier ?? tierDeTuGimnasio(playerGym?.level ?? 1));
    final String clave = '${companeros.join('|')}#$techo';
    if (_sparringsEquipo != null && clave == _claveSparrings) return _sparringsEquipo!;
    _claveSparrings = clave;
    _sparringsEquipo = [
      for (final f in equipo)
        sparringDe(f, nivelDe(f), techo, _nombreDeLigaDe(f)),
    ];
    return _sparringsEquipo!;
  }

  String _nombreDeLigaDe(Fighter f) {
    final String? acr = ligaDeEtiqueta(f.leagueTag);
    return availableLeagues.where((l) => l.acronym == acr).firstOrNull?.siglas ?? '';
  }

  /// La liga de un compañero, para la lista del gimnasio.
  String ligaDeCompanero(Fighter f) => _nombreDeLigaDe(f);

  /// Las siglas de la liga de cualquiera: la tuya si eres tú.
  String siglasDe(Fighter f) => identical(f, currentFighter) || f.name == currentFighter.name
      ? (_ligaDelJugador?.siglas ?? '')
      : _nombreDeLigaDe(f);

  /// Lo que hacen tus compañeros en el mundo te llega. Un cinturón en el
  /// gimnasio se celebra.
  void _peleaDeUnCompanero(Fighter ganador, Fighter perdedor, League liga, {required bool titulo}) {
    _peleaDelAhijado(ganador, perdedor, liga, titulo: titulo);
    final bool gana = esCompanero(ganador.name);
    final bool pierde = esCompanero(perdedor.name);
    if (!gana && !pierde) return;
    final Fighter suyo = gana ? ganador : perdedor;
    final Fighter otro = gana ? perdedor : ganador;
    // Si es tu establo, cuenta en tu carrera de entrenador.
    final CarreraDeEntrenador? coach = entrenador;
    if (coach != null) {
      if (gana) {
        coach.victoriasDelEstablo++;
        final int prima = activeSponsors.fold(0, (a, c) => a + valorDeClausula(c.clausulas, TipoDeClausula.primaDelEstablo));
        if (prima > 0) apuntar('Patrocinios', prima);
      } else {
        coach.derrotasDelEstablo++;
      }
      _mensajeVariado(
          suyo.name,
          () => gana
              ? (titulo
                  ? '¡Coach, somos campeones! Esto es tan tuyo como mío.'
                  : ['Ganamos, coach. Lo que vimos en el vídeo salió tal cual.', 'Otra más. Gracias por estar en la esquina.'][_rng.nextInt(2)])
              : ['Lo siento, coach. Mañana vuelvo al gimnasio.', 'No era mi noche. Lo vemos el lunes con calma.'][_rng.nextInt(2)]);
    } else if (gana) {
      currentFighter.morale = (currentFighter.morale + 1).clamp(0, 100);
    }
    if (gana && titulo) {
      currentFighter.morale = (currentFighter.morale + 4).clamp(0, 100);
      if (entrenador != null) entrenador!.campeones.add(suyo.name);
      _addSocialNews('${suyo.name}, compañero de gimnasio de ${currentFighter.name}, es campeón de ${liga.name}. '
          'Fiesta en $gimnasioDeLosCompaneros.');
      return;
    }
    _addMoment(gana
        ? 'Tu compañero ${suyo.name} gana a ${otro.name} en ${liga.siglas}. En el gimnasio se nota.'
        : 'Tu compañero ${suyo.name} pierde con ${otro.name} en ${liga.siglas}. Mañana le toca a él escuchar.');
  }

  // ========================================================================
  // --- EL CALENDARIO DEL ESTABLO (lib/establo.dart) ---
  // ========================================================================

  /// Las peleas con fecha de tu establo, de la más cercana a la más lejana.
  List<PeleaDelEstablo> agendaDelEstablo = [];

  /// Si [nombre] tiene fecha en la agenda del establo, de un lado o del otro.
  /// Si [nombre] no puede pelear en otra parte: tiene pelea con fecha en
  /// algún sitio (el establo, la agencia, tu evento) o pelea solo para ti
  /// (contrato con tu promotora). Es el mismo mundo: nadie pelea en dos sitios.
  bool _enLaAgenda(String nombre) => tienePeleaPendiente(nombre) || peleaSoloParaTi(nombre);

  /// [nombre] tiene una pelea con fecha: en el establo, pactada por tu agencia,
  /// en el cartel de tu próximo evento o es el rival firmado de tu peleador.
  bool tienePeleaPendiente(String nombre) => _peleaPendienteFuera(nombre) || enTuProximoEvento.contains(nombre);

  /// Todos los que tienen pelea con fecha o contrato con tu promotora.
  Set<String> get _comprometidos => {
        for (final p in agendaDelEstablo) ...[p.peleador, p.rival],
        for (final o in _agencia?.pactadas ?? const <OfertaDePelea>[]) ...[o.cliente, o.rival],
        if (scheduledFight != null) scheduledFight!.opponent.name,
        ...enTuProximoEvento,
        for (final e in _promo?.contratos.entries ?? const <MapEntry<String, ContratoDePeleador>>[])
          if (e.value.peleas > 0) e.key,
      };

  /// Lo mismo, sin contar tu propio evento (para montar su cartel).
  bool _peleaPendienteFuera(String nombre) =>
      agendaDelEstablo.any((p) => p.peleador == nombre || p.rival == nombre) ||
      (_agencia?.pactadas.any((o) => o.cliente == nombre || o.rival == nombre) ?? false) ||
      scheduledFight?.opponent.name == nombre;

  /// Con contrato vivo en tu promotora pelea solo para ti: su liga de antes no
  /// le programa, ni el establo ni la agencia le buscan pelea fuera.
  bool peleaSoloParaTi(String nombre) => (_promo?.contratos[nombre]?.peleas ?? 0) > 0;

  /// La pelea con fecha de [nombre], si la tiene.
  PeleaDelEstablo? peleaDelEstabloDe(String nombre) =>
      agendaDelEstablo.where((p) => p.peleador == nombre).firstOrNull;

  /// Las peleas del establo que son hoy: decides quién va a la esquina.
  List<PeleaDelEstablo> get peleasDelEstabloHoy => [for (final p in agendaDelEstablo) if (p.avance <= currentAbsWeek) p];

  /// Si puedes ir tú a la esquina de [p]: no si tu pupilo principal pelea ese
  /// mismo día. Entonces va tu ayudante.
  bool puedesIrALaEsquina(PeleaDelEstablo p) {
    final ScheduledFight? s = scheduledFight;
    if (s == null || s.isKotsFight) return true;
    return s.targetWeek + s.targetMonth * 15 + s.targetYear * 180 != p.avance;
  }

  /// Días que faltan para [p].
  int diasHasta(PeleaDelEstablo p) => max(0, (p.avance - currentAbsWeek) * 2);

  /// Cada avance: lo que tocaba hasta hoy se disputa con tu ayudante y se
  /// busca fecha a quien esté para pelear.
  void _avanceDelEstablo(Random r) {
    for (final p in [...agendaDelEstablo]) {
      if (p.avance <= currentAbsWeek) resolverPeleaDelEstablo(p, rng: r);
    }
    if (!entrenando) return;
    _entrenarElEstablo(r);
    _agendarElEstablo(r);
    // El último avance del mes: el ánimo de quien lleva mucho sin pelear.
    if (week == 15) _animoDelMes();
  }

  // ── EL GIMNASIO, SEMANA A SEMANA (lib/establo.dart) ──────────────────

  /// Cómo está cada uno en el gimnasio: enfoque, fatiga, baja y ánimo. Del
  /// pupilo principal solo cuenta el enfoque: su fatiga, su baja y su
  /// confianza son las de siempre.
  Map<String, EstadoEnElGimnasio> gimnasio = {};

  /// Lo último que ha pasado en el gimnasio, lo más reciente primero.
  List<String> parteDelGimnasio = [];

  /// El estado de [nombre] en el gimnasio; si no lo tenía, empieza trabajando
  /// lo que más flojo tiene.
  EstadoEnElGimnasio estadoEnElGimnasio(String nombre) =>
      gimnasio.putIfAbsent(nombre, () => EstadoEnElGimnasio(enfoque: _enfoqueNatural(nombre)));

  Enfoque _enfoqueNatural(String nombre) {
    final Fighter? f = nombre == currentFighter.name ? currentFighter : delMundo(nombre);
    if (f == null) return Enfoque.golpeo;
    final List<(Enfoque, int)> l = [
      (Enfoque.golpeo, f.striking),
      (Enfoque.lucha, f.grappling),
      (Enfoque.sumisiones, f.submissions),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    return l.first.$1;
  }

  /// Lo que trabaja [nombre] esta semana. Al pupilo principal se le eligen
  /// las dos sub-habilidades más flojas de esa disciplina, también para el
  /// campamento.
  void ponerEnfoque(String nombre, Enfoque e) {
    estadoEnElGimnasio(nombre)
      ..enfoque = e
      ..detalle.clear();
    if (nombre != currentFighter.name) return;
    final String? cat = categoriaDelEnfoque(e);
    if (cat == null) return;
    currentFighter.initSubSkills();
    final List<String> claves = [...kSubSkillsByCategory[cat]!]
      ..sort((a, b) => (currentFighter.subSkills[a] ?? 60).compareTo(currentFighter.subSkills[b] ?? 60));
    final Set<String> elegidas = claves.take(2).toSet();
    selectedTrainSkills
      ..clear()
      ..addAll(elegidas);
    campTrainSkills
      ..clear()
      ..addAll(elegidas);
  }

  /// Eliges a mano lo que trabaja [nombre]: una o dos técnicas. El enfoque
  /// pasa a ser la disciplina de la primera. Vacío: vuelve al reparto
  /// automático de su enfoque.
  void ponerDetalle(String nombre, Set<String> claves) {
    final Set<String> elegidas = claves.take(2).toSet();
    if (elegidas.isEmpty) {
      ponerEnfoque(nombre, estadoEnElGimnasio(nombre).enfoque);
      return;
    }
    final String cat = kSubSkillsByCategory.entries.firstWhere((x) => x.value.contains(elegidas.first)).key;
    final Enfoque e = Enfoque.values.firstWhere((x) => categoriaDelEnfoque(x) == cat);
    final EstadoEnElGimnasio s = estadoEnElGimnasio(nombre)
      ..enfoque = e
      ..detalle = elegidas;
    if (nombre != currentFighter.name) return;
    s.detalle = elegidas;
    selectedTrainSkills
      ..clear()
      ..addAll(elegidas);
    campTrainSkills
      ..clear()
      ..addAll(elegidas);
  }

  /// Lo que trabaja [nombre] en cada sesión: las técnicas elegidas o, en el
  /// modo general, las dos más flojas de su disciplina. En descanso o de
  /// baja, nada.
  List<String> objetivosDeEntreno(String nombre) {
    if (nombre == currentFighter.name) {
      if (enfoqueDelPrincipal == Enfoque.descanso) return const [];
      return selectedTrainSkills.take(2).toList();
    }
    final Fighter? f = delMundo(nombre);
    final EstadoEnElGimnasio s = estadoEnElGimnasio(nombre);
    final String? cat = categoriaDelEnfoque(s.enfoque);
    if (f == null || cat == null || s.lesionado) return const [];
    if (s.detalle.isNotEmpty) return s.detalle.toList();
    f.initSubSkills();
    return masFlojasDe(cat, f.subSkills, kSubSkillsByCategory);
  }

  /// Si [nombre] tiene técnicas elegidas a mano (y no el reparto automático).
  bool tieneDetalle(String nombre) => nombre == currentFighter.name
      ? (gimnasio[nombre]?.detalle.isNotEmpty ?? false)
      : estadoEnElGimnasio(nombre).detalle.isNotEmpty;

  /// Entrenando, el principal siempre sabe qué trabaja: si no tiene nada
  /// elegido, su enfoque (lo más flojo que tiene) le elige las sesiones.
  void asegurarPlanDelPrincipal() {
    if (!entrenando || gimnasio.containsKey(currentFighter.name) && selectedTrainSkills.isNotEmpty) return;
    ponerEnfoque(currentFighter.name, enfoqueDelPrincipal);
  }

  /// El enfoque del pupilo principal: el que se le puso o, si no, el de lo que
  /// tiene elegido para entrenar.
  Enfoque get enfoqueDelPrincipal {
    final EstadoEnElGimnasio? s = gimnasio[currentFighter.name];
    if (s != null) return s.enfoque;
    for (final e in Enfoque.values) {
      final String? cat = categoriaDelEnfoque(e);
      if (cat != null && selectedTrainSkills.any(kSubSkillsByCategory[cat]!.contains)) return e;
    }
    return _enfoqueNatural(currentFighter.name);
  }

  void _apuntarParte(String texto) {
    parteDelGimnasio.insert(0, texto);
    if (parteDelGimnasio.length > 12) parteDelGimnasio.removeLast();
  }

  /// Cada avance, el establo entrena con su enfoque: se cansa, mejora según
  /// lo que sabes enseñar de eso y, sobrecargado, se puede lesionar. El
  /// campamento (las seis semanas antes de su pelea) rinde algo más.
  void _entrenarElEstablo(Random r) {
    final CarreraDeEntrenador? e = entrenador;
    if (e == null) return;
    for (final f in equipo) {
      final EstadoEnElGimnasio s = estadoEnElGimnasio(f.name);
      if (s.baja > 0) {
        s.baja--;
        s.fatiga = max(0, s.fatiga - 4);
        if (s.baja == 0) _apuntarParte('${f.name} recibe el alta y vuelve a entrenar.');
        continue;
      }
      if (s.enfoque == Enfoque.descanso) {
        s.fatiga = max(0, s.fatiga - 7);
        continue;
      }
      final PeleaDelEstablo? p = peleaDelEstabloDe(f.name);
      final bool campamento = p != null && p.avance - currentAbsWeek <= 21;
      final bool sparringDuro = haySparringDeEquipo;
      s.fatiga = min(
          100,
          s.fatiga +
              (0.6 + r.nextDouble() * 1.2 + (campamento ? 0.6 : 0) + (sparringDuro ? 1.0 : 0)) *
                  factorDeFatiga(especialistas) *
                  (cursos.contains(CursoDeEntrenador.preparacionFisica) ? 0.9 : 1.0));
      final double riesgo =
          (s.fatiga - kFatigaDePeligro) / 900 * factorDeLesion(especialistas) * (sparringDuro ? 1.3 : 1.0);
      if (s.fatiga > kFatigaDePeligro && r.nextDouble() < riesgo) {
        s.baja = bajaConFisio(8 + r.nextInt(12), especialistas);
        s.animo = max(0, s.animo - 6);
        _apuntarParte('${f.name} se lesiona entrenando: ${s.baja * 2} días de baja. Iba sobrecargado.');
        _addSocialNews('${f.name} se lesiona en el gimnasio de ${e.nombre}: ${s.baja * 2} días de baja.');
        if (p != null && p.avance - currentAbsWeek <= s.baja) {
          agendaDelEstablo.remove(p);
          _apuntarParte('${f.name} se cae del cartel contra ${p.rival}.');
          _addSocialNews('${f.name} se cae de su pelea contra ${p.rival} por una lesión en el gimnasio.');
        }
        continue;
      }
      f.initSubSkills();
      final List<String> objetivos = objetivosDeEntreno(f.name);
      final double gym = _multiplicadorDelGimnasio * difficultyGrowthMult;
      final DestinoDeCampamento? fuera = campamentoFueraDelEstablo[f.name];
      final double extra = factorDeLasNormas(normasDelGimnasio) *
          factorDeQuimica(quimica) *
          (clasesAbiertas ? kEntrenoConClases : 1.0) *
          (sparringInvitado.contains(f.name) && campamento ? 1.15 : 1.0) *
          (sinVisado(f.name) ? kEntrenoSinVisado : 1.0);
      double prob(String clave, int v) => probDeMejoraDelEstablo(v,
          multiplicador: e.bonusPara(clave) *
              gym *
              f.talentMult *
              extra *
              factorDeEspecialistas(especialistas, _categoriaDe(clave)) *
              (fuera != null && categoriaDelDestino(fuera) == _categoriaDe(clave) ? kMejoraFuera : 1.0),
          fatiga: s.fatiga,
          fightIq: f.fightIq,
          pasaDelTecho: v >= f.potentialCap,
          campamento: campamento);
      final List<String> subidas = [];
      for (final clave in objetivos) {
        if (r.nextDouble() * 100 < prob(clave, f.subSkills[clave] ?? 60)) {
          if (_subirTecnica(f, clave, r) case final String stat) subidas.add(stat);
        }
      }
      // Las hermanas de la disciplina, a la mitad.
      for (final cat in kSubSkillsByCategory.entries) {
        if (!cat.value.any(objetivos.contains)) continue;
        for (final hermana in cat.value) {
          if (objetivos.contains(hermana)) continue;
          if (r.nextDouble() * 100 < prob(hermana, f.subSkills[hermana] ?? 60) / 2) {
            if (_subirTecnica(f, hermana, r) case final String stat) subidas.add(stat);
          }
        }
      }
      for (final stat in subidas.toSet()) {
        _apuntarParte('${f.name} sube su $stat.');
      }
      // El sparring de equipo afina la lectura de pelea de todos.
      if (sparringDuro && f.fightIq < 99 && r.nextInt(100) < 5) f.fightIq++;
    }
  }

  String _categoriaDe(String clave) =>
      kSubSkillsByCategory.entries.firstWhere((x) => x.value.contains(clave), orElse: () => const MapEntry('', [])).key;

  /// Un punto más en la técnica [clave] de [f]; si con eso sube la media de
  /// su disciplina, sube el atributo. Devuelve el atributo que ha subido.
  String? _subirTecnica(Fighter f, String clave, Random r) {
    final MapEntry<String, List<String>> cat = kSubSkillsByCategory.entries.firstWhere((x) => x.value.contains(clave));
    int media() => (cat.value.map((k) => f.subSkills[k] ?? 60).reduce((a, b) => a + b) / cat.value.length).round();
    final int antes = media();
    f.subSkills[clave] = ((f.subSkills[clave] ?? 60) + 1).clamp(1, 100);
    if (media() <= antes) return null;
    switch (cat.key) {
      case 'striking':
        if (f.striking >= 99) return null;
        f.striking++;
        // La pegada acompaña, sin pasar del techo.
        if (r.nextInt(100) < 25 && f.power < min(99, f.potentialCap)) f.power++;
        return 'golpeo';
      case 'grappling':
        if (f.grappling >= 99) return null;
        f.grappling++;
        return 'lucha';
      case 'submissions':
        if (f.submissions >= 99) return null;
        f.submissions++;
        return 'juego de sumisión';
      default:
        if (f.takedownDefense >= 99) return null;
        f.takedownDefense++;
        return 'defensa de derribo';
    }
  }

  /// El último avance del mes: quien lleva cinco meses sin pelear se enfría, y
  /// quien está hundido se va.
  void _animoDelMes() {
    // Becas, marca del gimnasio y visados (lib/realismo.dart).
    _mesDelEntrenadorRealista(_rng);
    // Las cuotas de los socios, si das clases.
    if (clasesAbiertas) {
      apuntar('Clases del gimnasio', sociosAhora * kCuotaDeSocio);
    }
    // El vestuario se asienta con el tiempo, si nadie se ha ido.
    quimica = (quimica + 1).clamp(0, 100);
    for (final f in [...equipo]) {
      final EstadoEnElGimnasio s = estadoEnElGimnasio(f.name);
      s.animo = (s.animo + animoPorNormas(normasDelGimnasio, caracterDe(f))).clamp(0, 100);
      _graduarEnBjj(f);
      final FightRecord? ultima = f.history.isEmpty ? null : f.history.first;
      final int meses = ultima == null || ultima.ano == 0 ? 0 : (year * 12 + month) - (ultima.ano * 12 + ultima.mes);
      if (meses >= 5 && peleaDelEstabloDe(f.name) == null) s.animo = max(0, s.animo - 4);
      if (s.animo <= kAnimoParaIrse && !becados.contains(f.name)) {
        _mensaje(f.name, 'Coach, me voy a otro gimnasio. No es nada personal: necesito otra cosa.');
        dejarIrDelEstablo(f.name);
        _apuntarParte('${f.name} se va del establo: estaba hundido.');
      }
    }
  }


  /// La promotora de cada uno le busca rival cuando está para pelear: como
  /// cualquiera del mundo, entre dos y tres peleas al año (una las estrellas).
  void _agendarElEstablo(Random r) {
    for (final f in equipo) {
      if (_enLaAgenda(f.name) || !puedePelear(f, year, month)) continue;
      if (cruceDelEstablo?.a == f.name || cruceDelEstablo?.b == f.name) continue;
      if (r.nextInt(100) >= 8) continue;
      final String? acr = ligaDeEtiqueta(f.leagueTag);
      final League? liga = acr == null ? null : _ligaPorSiglas(acr);
      if (liga == null || !ligaActiva(liga) || liga.acronym == 'DWC' || liga.acronym == 'IMAF') continue;
      // A veces la promotora quiere cruzarlo con otro de los tuyos.
      if (_quizaCruce(f, liga, r)) continue;
      final (Fighter, bool)? rival = _rivalParaElEstablo(f, liga, r);
      if (rival == null) continue;
      final (int w, int mo, int y) = _fechaDentroDe(
          kAvisoMinimoDelEstablo + r.nextInt(kAvisoMaximoDelEstablo - kAvisoMinimoDelEstablo + 1));
      final PeleaDelEstablo p = PeleaDelEstablo(
        peleador: f.name,
        rival: rival.$1.name,
        liga: liga.acronym,
        ano: y,
        mes: mo,
        semana: w,
        titulo: rival.$2,
        bolsa: (bolsaDelEstablo(liga.basePurse, f.rank > 15 ? 99 : f.rank, titulo: rival.$2) * _primaAmateur(f))
            .round(),
      );
      agendaDelEstablo
        ..add(p)
        ..sort((a, b) => a.avance.compareTo(b.avance));
      _addSocialNews(rival.$2
          ? '${f.name}, del establo de ${entrenador?.nombre ?? ''}, pelea por el cinturón de ${liga.name} '
              'contra ${rival.$1.name}.'
          : '${f.name}, del establo de ${entrenador?.nombre ?? ''}, ya tiene pelea en ${liga.siglas}: '
              '${rival.$1.name}.');
      _mensaje(f.name, rival.$2
          ? 'Coach, ¡me dan el cinturón! ${rival.$1.name}, en ${liga.siglas}. Empezamos el campamento cuando digas.'
          : 'Coach, ya tengo fecha: ${rival.$1.name}, en ${liga.siglas}. ¿Lo vemos esta semana?');
    }
  }

  /// El rival que le busca la promotora a [f]: alguien de su peso y de su
  /// liga, de su altura en el ranking. El campeón defiende contra un aspirante
  /// que viene de ganar; un #1-#3 que viene de ganar puede ir al cinturón.
  /// Devuelve el rival y si es por el título.
  (Fighter, bool)? _rivalParaElEstablo(Fighter f, League liga, Random r) {
    final String? firmado = scheduledFight?.opponent.name;
    bool libre(Fighter x) =>
        !identical(x, f) &&
        x.name != currentFighter.name &&
        x.name != firmado &&
        !esCompanero(x.name) &&
        !_enLaAgenda(x.name) &&
        puedePelear(x, year, month);
    final List<Fighter> libres = _divisionDelMundo(liga.acronym, f.weightClass).where(libre).toList();
    if (libres.isEmpty) return null;
    bool vieneDeGanar(Fighter x) => x.history.isEmpty || x.history.first.result == 'W';
    final int yo = f.rank > 15 ? 99 : f.rank;
    if (yo == 0 && ligaTieneTitulo(liga)) {
      final Fighter? aspirante = libres
              .where((x) => x.rank >= 1 && x.rank <= 5 && vieneDeGanar(x) && !perdioPorElTituloHacePoco(x, year, month))
              .firstOrNull ??
          libres.where((x) => x.rank >= 1 && x.rank <= 10).firstOrNull;
      return aspirante == null ? null : (aspirante, true);
    }
    final Fighter? campeon = libres.where((x) => x.rank == 0).firstOrNull;
    if (campeon != null &&
        ligaTieneTitulo(liga) &&
        yo >= 1 &&
        yo <= 3 &&
        vieneDeGanar(f) &&
        !perdioPorElTituloHacePoco(f, year, month) &&
        r.nextInt(100) < 40) {
      return (campeon, true);
    }
    List<Fighter> pool;
    if (yo >= 1 && yo <= 15) {
      pool = libres.where((x) => x.rank >= 1 && x.rank <= 15 && (x.rank - yo).abs() <= 3).toList();
      if (pool.isEmpty) pool = libres.where((x) => x.rank >= 1 && x.rank <= 15).toList();
    } else {
      // Sin ranking: gente de su nivel, sin ranking o del fondo del top 15.
      pool = libres.where((x) => x.rank > 15 || x.rank == 99 || x.rank >= 12).toList()
        ..sort((a, b) => (nivelDe(a) - nivelDe(f)).abs().compareTo((nivelDe(b) - nivelDe(f)).abs()));
      pool = pool.take(6).toList();
    }
    if (pool.isEmpty) return null;
    return (pool[r.nextInt(pool.length)], false);
  }

  /// Se disputa [p]: con [jugada], la que se jugó en la pantalla de combate
  /// contigo en la esquina; sin ella, la lleva tu ayudante y se disputa sola.
  /// Récord, ranking, cinturón, tu parte de la bolsa y lo que cuenta para tu
  /// carrera. Devuelve lo que ha pasado.
  String resolverPeleaDelEstablo(PeleaDelEstablo p, {FightEngine? jugada, Random? rng}) {
    agendaDelEstablo.remove(p);
    final Random r = rng ?? _rng;
    final Fighter? a = delMundo(p.peleador), b = delMundo(p.rival);
    final League? liga = _ligaPorSiglas(p.liga);
    if (a == null || b == null || liga == null) {
      final String t = '${p.peleador} se queda sin pelea: ${p.rival} se cae del cartel.';
      _addSocialNews(t);
      return t;
    }
    final EstadoEnElGimnasio s = estadoEnElGimnasio(a.name);
    // El pesaje: cansado y sin nutricionista, se puede fallar. Se pelea igual,
    // pero se pierde el 20% de la bolsa.
    final bool sinPeso = r.nextDouble() <
        probDeNoDarElPeso(fatiga: s.fatiga, nutricionista: especialistas.contains(Especialista.nutricionista)) *
            (cursos.contains(CursoDeEntrenador.nutricion) ? 0.7 : 1.0);
    if (sinPeso) {
      s.animo = max(0, s.animo - 5);
      _apuntarParte('${a.name} no da el peso para su pelea con ${b.name}: pierde el 20% de la bolsa.');
      _addSocialNews('${a.name} falla el peso: pelea igual contra ${b.name}, pero con multa.');
    }
    // El plan estudiado en vídeo y el sparring invitado, en la jaula.
    final PlanDeEstablo? plan = planesDelEstablo[a.name];
    final int porPlan = (jugada == null && plan != null ? encajeDelPlan(plan, a, b) : 0) +
        (jugada == null && rivalesEstudiados.remove(a.name)
            ? bonusDelEstudio(curso: cursos.contains(CursoDeEntrenador.analisisDeVideo))
            : 0);
    final int porSparring = jugada == null && sparringInvitado.contains(a.name) ? 1 : 0;
    // Llegar sobrecargado se paga en el aire.
    final int sinAire = jugada == null && s.fatiga > 50 ? ((s.fatiga - 50) / 4).round() : 0;
    a.cardio -= sinAire;
    a.fightIq += porPlan + porSparring;
    final (Fighter g, Fighter perdedor, MetodoPronosticado metodo, int asalto, _) = jugada != null
        ? _asentarEnElMundo(jugada, a, b, liga, r, titulo: p.titulo)
        : _disputarEnElMundo(a, b, liga, r, titulo: p.titulo);
    a.cardio += sinAire;
    a.fightIq -= porPlan + porSparring;
    planesDelEstablo.remove(a.name);
    sparringInvitado.remove(a.name);
    campamentoFueraDelEstablo.remove(a.name);
    entrenamientosAbiertos.remove(a.name);
    final bool gana = identical(g, a);
    quimica = (quimica + (gana ? 2 : -1)).clamp(0, 100);
    s
      ..fatiga = 30
      ..animo = (s.animo + (gana ? (p.titulo ? 15 : 8) : -8) + (jugada != null ? 3 : 0)).clamp(0, 100);
    if (!gana && metodo == MetodoPronosticado.ko) s.baja = max(s.baja, 10);
    final List<Fighter> division = _divisionDelMundo(liga.acronym, a.weightClass);
    if (p.titulo) {
      final String key = '${liga.acronym}_${a.weightClass}';
      final LeagueChampion? antes = leagueChampions[key];
      if (antes != null && antes.fighterName == g.name) {
        antes.defenses++;
      } else {
        _nuevoCampeon(key, LeagueChampion(liga.acronym, a.weightClass, g.name, monthWon: month, yearWon: year));
      }
      g.rank = 0;
      if (perdedor.rank == 0 || perdedor.rank > 3) _ponerEnPuesto(division, perdedor, 2);
    } else {
      _moverTrasPeleaDelMundo(division, g, perdedor, liga);
    }
    _compactRoster(division, currentFighter);
    _peleaDeUnCompanero(g, perdedor, liga, titulo: p.titulo);
    final CarreraDeEntrenador? e = entrenador;
    if (jugada != null && e != null) {
      if (gana) {
        e.victorias++;
      } else {
        e.derrotas++;
      }
    }
    // Si el rival también es de los tuyos, cobras de los dos y él lo nota.
    final bool cruce = esCompanero(b.name);
    if (cruce) {
      final EstadoEnElGimnasio sb = estadoEnElGimnasio(b.name);
      sb
        ..fatiga = 30
        ..animo = (sb.animo + (gana ? -8 : 8)).clamp(0, 100);
    }
    _marcaTrasLaPelea(gana || cruce, p.titulo);
    final int parte = (p.parteTuya(gana: gana) * (sinPeso ? 1 - kMultaPorPeso : 1.0)).round() +
        (cruce ? p.parteTuya(gana: !gana) : 0);
    if (parte > 0) apuntar('Bolsas del establo', parte);
    final String como = '${nombreDelMetodoPronosticado(metodo)}, asalto $asalto';
    final String quien = jugada != null ? 'Contigo en la esquina' : 'Con tu ayudante en la esquina';
    final String texto = gana
        ? (p.titulo
            ? '$quien, ${a.name} gana a ${b.name} ($como) y es campeón de ${liga.siglas}.'
            : '$quien, ${a.name} gana a ${b.name} ($como).')
        : '$quien, ${a.name} pierde con ${b.name} ($como).';
    _addSocialNews(texto);
    return parte > 0 ? '$texto Tu parte de la bolsa: \$${cifraCorta(parte)}.' : texto;
  }

  /// Lo que se mueve el ranking tras una pelea del mundo que no era por el
  /// título: quien gana a alguien de arriba se pone en su puesto (en la UFA,
  /// según su recorrido); tres seguidas también suben; dos derrotas, bajan.
  void _moverTrasPeleaDelMundo(List<Fighter> roster, Fighter winner, Fighter loser, League league) {
    final int tope = league.acronym == 'UFA' ? mejorPuestoEnLaUfa(winner.wins) : 1;
    final bool ganadorSinPuesto = winner.rank > 15;
    if (loser.rank >= 1 && loser.rank <= 15 && (ganadorSinPuesto || winner.rank > loser.rank)) {
      _ponerEnPuesto(roster, winner, max(loser.rank, tope));
    } else if (ganadorSinPuesto && winner.winStreak >= 3) {
      _ponerEnPuesto(roster, winner, 15);
    } else if (!ganadorSinPuesto && winner.winStreak >= 3 && winner.rank > max(1, tope)) {
      _ponerEnPuesto(roster, winner, winner.rank - 1);
    }
    _hundirAlQuePierde(roster, loser, winner);
  }

  // ========================================================================
  // --- EL OFICIO DE ENTRENADOR (lib/entrenador_pro.dart) ---
  // ========================================================================

  /// Tu cuerpo técnico.
  Set<Especialista> especialistas = {};

  /// Las normas del gimnasio.
  NormasDelGimnasio normasDelGimnasio = NormasDelGimnasio.equilibrado;

  /// La química del vestuario, 0-100.
  int quimica = kQuimicaInicial;

  /// Hasta qué avance dura el sparring de equipo.
  int sparringDeEquipoHasta = -1;

  /// El plan estudiado para la próxima pelea de cada uno.
  Map<String, PlanDeEstablo> planesDelEstablo = {};

  /// Quien se ha ido de campamento fuera para su próxima pelea.
  Map<String, DestinoDeCampamento> campamentoFueraDelEstablo = {};

  /// Quien tiene sparring invitado para su próxima pelea.
  Set<String> sparringInvitado = {};

  /// El último cinturón de BJJ que les diste.
  Map<String, String> cinturonesDeBjj = {};

  bool get haySparringDeEquipo => sparringDeEquipoHasta >= currentAbsWeek;

  /// Lo que cuesta al mes tu cuerpo técnico.
  int get sueldosDelCuerpoTecnico => especialistas.fold(0, (a, e) => a + sueldoDelEspecialista(e));

  /// Contratas o despides a un especialista.
  String cambiarEspecialista(Especialista e, bool contratar) {
    if (contratar) {
      if (!especialistas.add(e)) return '';
      _addSocialNews('${entrenador?.nombre ?? currentFighter.name} ficha un ${nombreDelEspecialista(e).toLowerCase()} para su gimnasio.');
      return '${nombreDelEspecialista(e)} contratado: \$${cifraCorta(sueldoDelEspecialista(e))} al mes.';
    }
    if (!especialistas.remove(e)) return '';
    quimica = (quimica - 2).clamp(0, 100);
    return '${nombreDelEspecialista(e)}: le despides.';
  }

  void ponerNormas(NormasDelGimnasio n) => normasDelGimnasio = n;

  /// Dos semanas de sparring duro entre todos: se afina la lectura de pelea y
  /// se une el vestuario, pero cansa y hay más riesgo de lesión.
  String empezarSparringDeEquipo() {
    if (haySparringDeEquipo) return 'El sparring de equipo ya está en marcha.';
    if (companeros.isEmpty) return 'Para un sparring de equipo hace falta equipo.';
    sparringDeEquipoHasta = currentAbsWeek + kAvancesDeSparringDeEquipo;
    quimica = (quimica + 5).clamp(0, 100);
    _apuntarParte('Dos semanas de sparring duro entre todos.');
    return 'Dos semanas de sparring duro: más lectura de pelea y vestuario más unido, pero cansa.';
  }

  /// El plan con vídeo para la próxima pelea de [nombre].
  void ponerPlanDelEstablo(String nombre, PlanDeEstablo plan) => planesDelEstablo[nombre] = plan;

  /// Mandas a [nombre] de campamento fuera hasta su pelea: lo de allí rinde un
  /// 40% más.
  String mandarDeCampamentoFuera(String nombre, DestinoDeCampamento d) {
    final PeleaDelEstablo? p = peleaDelEstabloDe(nombre);
    if (p == null) return 'Sin pelea con fecha no hay campamento.';
    if (campamentoFueraDelEstablo.containsKey(nombre)) return 'Ya está de campamento fuera.';
    final int coste = costeDelDestino(d);
    if (money < coste) return 'No te llega: el campamento cuesta \$${cifraCorta(coste)}.';
    apuntar('Campamentos del establo', -coste);
    campamentoFueraDelEstablo[nombre] = d;
    estadoEnElGimnasio(nombre).fatiga += 5;
    _apuntarParte('$nombre se va de campamento a ${nombreDelDestino(d)}.');
    return '$nombre se va a ${nombreDelDestino(d)} hasta su pelea.';
  }

  /// Traes a un sparring de nivel para el campamento de [nombre].
  String traerSparringInvitado(String nombre) {
    if (peleaDelEstabloDe(nombre) == null) return 'Sin pelea con fecha no hay campamento.';
    if (sparringInvitado.contains(nombre)) return 'Ya tiene sparring invitado.';
    if (money < kCosteSparringInvitado) return 'No te llega: cuesta \$${cifraCorta(kCosteSparringInvitado)}.';
    apuntar('Campamentos del establo', -kCosteSparringInvitado);
    sparringInvitado.add(nombre);
    return 'Llega un sparring de nivel para el campamento de $nombre.';
  }

  /// Le aconsejas no aceptar la pelea: se cae si faltan más de dos semanas.
  String pedirQueCancelen(String nombre) {
    final PeleaDelEstablo? p = peleaDelEstabloDe(nombre);
    if (p == null) return '';
    if (p.avance - currentAbsWeek < 7) return 'A menos de dos semanas, la pelea ya no se cae.';
    agendaDelEstablo.remove(p);
    planesDelEstablo.remove(nombre);
    sparringInvitado.remove(nombre);
    campamentoFueraDelEstablo.remove(nombre);
    final EstadoEnElGimnasio s = estadoEnElGimnasio(nombre);
    s.animo = max(0, s.animo - 4);
    _apuntarParte('Aconsejas a $nombre no pelear contra ${p.rival}: se cae la pelea.');
    _addSocialNews('$nombre se retira de su pelea contra ${p.rival} por consejo de su entrenador.');
    return 'Se cae la pelea contra ${p.rival}. No le ha hecho gracia, pero te escucha.';
  }

  /// Le aconsejas colgar los guantes. Si te escucha, se retira y quizá acabe
  /// entrenando a otros.
  String aconsejarRetirada(String nombre) {
    final Fighter? f = delMundo(nombre);
    if (f == null || !esCompanero(nombre)) return '';
    if (f.age < kEdadParaAconsejarRetirada) return 'Con ${f.age} años aún tiene carrera.';
    final EstadoEnElGimnasio s = estadoEnElGimnasio(nombre);
    if (s.animo >= 70 && f.history.isNotEmpty && f.history.first.result == 'W') {
      s.animo = max(0, s.animo - 6);
      return '$nombre no quiere ni oír hablar de eso: viene de ganar.';
    }
    final String? acr = ligaDeEtiqueta(f.leagueTag);
    final String liga = availableLeagues.where((l) => l.acronym == acr).firstOrNull?.name ?? '';
    companeros.remove(nombre);
    agendaDelEstablo.removeWhere((p) => p.peleador == nombre);
    gimnasio.remove(nombre);
    _globalFighters.removeWhere((x) => identical(x, f));
    _leagueRosters.clear();
    leyendasRetiradas.insert(0, LeyendaRetirada(f.name, '${f.wins}-${f.losses}-${f.draws}', f.age, year, liga, f.titleWins > 0,
        fortuna: _fortunaAlRetirarse(f)));
    _quizaEntraEnTuEscuela(f);
    _apuntarParte('$nombre cuelga los guantes por consejo tuyo.');
    _addSocialNews('$nombre se retira a los ${f.age} años con ${f.wins}-${f.losses}. Lo anuncia junto a su entrenador.');
    return '$nombre cuelga los guantes. Se va con ${f.wins}-${f.losses} y la cabeza en su sitio.';
  }

  /// Las graduaciones de BJJ: el cinturón que le toca por su juego de
  /// sumisión, de tus manos.
  void _graduarEnBjj(Fighter f) {
    final String? toca = cinturonDeBjj(f.submissions, profesor: especialistas.contains(Especialista.bjj));
    if (toca == null) return;
    final String? tiene = cinturonesDeBjj[f.name];
    if (tiene != null && kCinturonesDeBjj.indexOf(tiene) >= kCinturonesDeBjj.indexOf(toca)) return;
    cinturonesDeBjj[f.name] = toca;
    final EstadoEnElGimnasio s = estadoEnElGimnasio(f.name);
    s.animo = (s.animo + 4).clamp(0, 100);
    _apuntarParte('${f.name} recibe el cinturón $toca de BJJ.');
    if (toca == 'negro') _addSocialNews('${f.name} recibe el cinturón negro de BJJ de manos de ${entrenador?.nombre ?? ''}.');
  }

  /// Aceptas pelear contra un compañero: se va del gimnasio y queda la cuenta.
  void _romperConCompanero(Fighter rival) {
    if (!esCompanero(rival.name)) return;
    companeros.remove(rival.name);
    _sparringsEquipo = null;
    if (!rivals.contains(rival.name)) rivals.add(rival.name);
    currentFighter.morale = (currentFighter.morale - 6).clamp(0, 100);
    _addSocialNews('${currentFighter.name} acepta pelear contra ${rival.name}, su compañero de gimnasio. '
        '${rival.name} se va del equipo. Ya no se hablan.');
  }

  // ========================================================================
  // --- LESIONES EN LA PELEA (lib/lesion_pelea.dart) ---
  // ========================================================================

  /// La lesión que te hiciste en la pelea, ya terminada: baja, médico, quizá
  /// una secuela, y la siguiente pelea fuera si no llegas. Devuelve el aviso.
  String lesionarseEnLaPelea(LesionDePelea l, {Random? rng}) {
    final Random r = rng ?? _rng;
    final f = currentFighter;
    final (int a, int b) = bajaDeLaLesion(l.zona);
    final int baja = a + r.nextInt(b - a + 1);
    if (injuredWeeks < baja) injuredWeeks = baja;
    final int dias = baja * 2;
    if (!(contrato?.seguro ?? false)) apuntar('Médico', -dias * costeDiaDeLesion);
    // Las lesiones de pelea dejan secuela más a menudo que las de entrenar.
    final int prob = l.zona == ZonaLesionPelea.rodilla ? 45 : (l.zona == ZonaLesionPelea.costillas ? 10 : 25);
    final bool seOpera = l.zona == ZonaLesionPelea.mano || l.zona == ZonaLesionPelea.rodilla ||
        l.zona == ZonaLesionPelea.hombro;
    if (seOpera && pendingEvent == null) {
      // Una lesión que se opera: el jugador decide.
      pendingEvent = _eventoCirugia(l, baja, prob);
    } else if (f.chronicInjuries.length < 3 && r.nextInt(100) < prob) {
      f.chronicInjuries.add(ChronicInjury(zonaCronica(l.zona), baja >= 40 ? InjurySeverity.grave : InjurySeverity.moderada));
    }
    _addSocialNews('${f.name} sale de la pelea con ${nombreDeLaLesion(l.zona)}: $dias días de baja.');
    String aviso = 'Te ${queSeHace(l.zona).replaceFirst('se ', '')} en la pelea: $dias días de baja.';
    final ScheduledFight? sf = scheduledFight;
    if (sf != null && weeksUntilFight() <= injuredWeeks) {
      scheduledFight = null;
      assignedReferee = null;
      if (sf.isKotsFight) {
        _kotsRound = -1;
        _addSocialNews('${f.name} no llega a la final del K.O.T.S.: la lesión le deja fuera.');
      } else if (sf.reality) {
        _salirDelReality('la lesión no le deja seguir');
      } else if (!isProfessional) {
        _eliminateFromImmafByInjury();
      }
      aviso += ' No llegas a la pelea contra ${sf.opponent.name}.';
    }
    return aviso;
  }

  // ========================================================================
  // --- GRAND PRIX: LOS TORNEOS DE LA PFC Y DE RIZEN (lib/grand_prix.dart) ---
  // ========================================================================

  /// El torneo del año en tu promotora, si lo hay.
  GrandPrix? granPrix;

  /// Sigues vivo en un Grand Prix que no ha terminado.
  bool get enGrandPrix {
    final GrandPrix? gp = granPrix;
    return gp != null && !gp.terminado && gp.vivos.contains(currentFighter.name);
  }

  /// El formato del torneo de tu promotora, si lo hace.
  FormatoGP? get formatoGP => kGrandPrix[granPrix?.liga ?? currentLeague?.acronym ?? ''];

  /// Cada avance: si te vas de la promotora, dejas el torneo; y en su mes, la
  /// invitación.
  void _tickGrandPrix() {
    final GrandPrix? gp = granPrix;
    if (enGrandPrix && currentLeague?.acronym != gp!.liga) {
      _retirarseDelGrandPrix('deja la promotora');
    }
    // La pelea del cuadro se ha caído sin pelearse (lesión, peso, cancelada):
    // no hay otra, quedas fuera.
    if (enGrandPrix && gp!.firmada && scheduledFight?.granPrix != true) {
      gp.firmada = false;
      _retirarseDelGrandPrix('se cae de su pelea');
    }
    final League? liga = currentLeague;
    final FormatoGP? f = liga == null ? null : kGrandPrix[liga.acronym];
    if (liga == null || f == null || month != f.mes || week > 10) return;
    if (gp != null && gp.ano == year) return;
    if (!isProfessional || pendingEvent != null || _eventCooldown > 0) return;
    final List<Fighter> candidatos = [
      for (final x in _getFightersForLeague(liga))
        if (!identical(x, currentFighter) && x.name != currentFighter.name &&
            x.weightClass == currentFighter.weightClass && x.rank != 0)
          x,
    ]..sort((a, b) {
        final int ra = a.rank == 99 ? 999 : a.rank, rb = b.rank == 99 ? 999 : b.rank;
        return ra != rb ? ra.compareTo(rb) : nivelDe(b).compareTo(nivelDe(a));
      });
    if (candidatos.length < 7) return;
    // El campeón, el lesionado o el suspendido no entra: el torneo se pelea
    // sin él y se cuenta en las noticias.
    final bool puedes = currentFighter.rank != 0 && !suspendido && injuredWeeks == 0 && scheduledFight == null;
    if (!puedes) {
      _grandPrixSinTi(liga, f, candidatos.take(8).toList());
      return;
    }
    final List<Fighter> ocho = [...candidatos.take(7), currentFighter]..sort((a, b) {
        final int ra = a.rank == 99 ? 999 : a.rank, rb = b.rank == 99 ? 999 : b.rank;
        return ra != rb ? ra.compareTo(rb) : nivelDe(b).compareTo(nivelDe(a));
      });
    final GrandPrix previo = GrandPrix(
        liga: liga.acronym, peso: currentFighter.weightClass, ano: year, cuadro: sembrar([for (final x in ocho) x.name]));
    final String rival = previo.rivalDe(currentFighter.name) ?? '';
    pendingEvent = RandomEvent(
      '${f.nombre[0].toUpperCase()}${f.nombre.substring(1)} $year',
      '${liga.name} monta ${f.nombre}: ocho peleadores de tu peso, cuartos, semifinal y final, y '
          '\$${cifraCorta(f.premio)} para el campeón. Te invitan. En cuartos te tocaría $rival. Las peleas cuentan '
          'en tu récord, pero no mueven el ranking: el torneo va aparte. Si pierdes o rechazas una pelea, quedas fuera.',
      'Entrar en el torneo',
      'No entrar',
      (m) {
        m.granPrix = GrandPrix(
            liga: liga.acronym,
            peso: m.currentFighter.weightClass,
            ano: m.year,
            cuadro: sembrar([for (final x in ocho) x.name]));
        m._addSocialNews('${m.currentFighter.name} entra en ${f.nombre}. Cuartos contra $rival.');
        return 'Estás en el cuadro. Tu pelea de cuartos llegará como oferta.';
      },
      (m) {
        m._grandPrixSinTi(liga, f, candidatos.take(8).toList());
        return 'No entras. El torneo se pelea sin ti.';
      },
    );
  }

  /// El torneo se pelea entero sin el jugador: solo se cuenta el campeón.
  void _grandPrixSinTi(League liga, FormatoGP f, List<Fighter> ocho) {
    if (ocho.length < 8) return;
    final gp = GrandPrix(
        liga: liga.acronym, peso: currentFighter.weightClass, ano: year, cuadro: sembrar([for (final x in ocho) x.name]));
    granPrix = gp;
    _simularRestoDelGrandPrix(gp, liga);
  }

  /// Las llaves que quedan, resueltas por nivel.
  void _simularRestoDelGrandPrix(GrandPrix gp, League liga) {
    final Random rng = _rng;
    while (!gp.terminado) {
      final List<String> fuera = [];
      for (final (a, b) in gp.cruces) {
        final Fighter? fa = delMundo(a), fb = delMundo(b);
        if (fa == null || fb == null) {
          fuera.add(fa == null ? a : b);
          continue;
        }
        final PeleaRapida pr = pelearRapido(fa, fb, rng, ano: year, mes: month);
        final bool ganaA = pr.ganaA;
        final Fighter g = ganaA ? fa : fb, p = ganaA ? fb : fa;
        g.wins++;
        p.losses++;
        _anotarPeleaNpc(g, p, liga, rng, metodo: pr.metodo, asalto: pr.asalto);
        fuera.add(p.name);
      }
      fuera.forEach(gp.elimina);
      gp.cerrarRonda();
    }
    final FormatoGP? f = kGrandPrix[gp.liga];
    if (gp.campeon.isNotEmpty && f != null) {
      _addSocialNews('${gp.campeon} gana ${f.nombre} ${gp.ano} y se lleva \$${cifraCorta(f.premio)}.');
    }
  }

  /// La pelea del torneo que te toca, como oferta.
  FightOffer? _ofertaDeGrandPrix(Random rng) {
    final GrandPrix? gp = granPrix;
    final League? liga = currentLeague;
    if (gp == null || liga == null || !enGrandPrix) return null;
    String? nombre = gp.rivalDe(currentFighter.name);
    if (nombre == null) return null;
    Fighter? rival = delMundo(nombre);
    if (rival == null) {
      // Se ha retirado o se ha ido: entra el siguiente de la lista.
      final Fighter? reserva = _getFightersForLeague(liga)
          .where((x) => x.weightClass == gp.peso && x.rank != 0 && !gp.cuadro.contains(x.name) &&
              x.name != currentFighter.name)
          .firstOrNull;
      if (reserva == null) return null;
      final int i = gp.cuadro.indexOf(nombre);
      gp.cuadro[i] = reserva.name;
      gp.vivos
        ..remove(nombre)
        ..add(reserva.name);
      _addSocialNews('$nombre no llega a su pelea de ${gp.nombreRonda.toLowerCase()} del torneo. Entra de reserva ${reserva.name}.');
      nombre = reserva.name;
      rival = reserva;
    }
    final w = _fechaDentroDe(_calculateCampWeeks(currentFighter, rng));
    final int bolsa = (currentContractPurse * (1.2 + gp.ronda * 0.15) / 50).round() * 50;
    return FightOffer(rival, w.$1, w.$2, w.$3, bolsa,
        sede: _sedeNueva(liga, rng), etiqueta: '${gp.nombreRonda} del torneo')
      ..granPrix = true;
  }

  /// Tu pelea del torneo ha terminado: se resuelve la ronda y, si es la última,
  /// el campeón cobra.
  void _resultadoGrandPrix({required bool gano, required Fighter rival}) {
    final GrandPrix? gp = granPrix;
    final League? liga = availableLeagues.where((l) => l.acronym == gp?.liga).firstOrNull;
    if (gp == null || liga == null || gp.terminado) return;
    gp.firmada = false;
    final String yo = currentFighter.name;
    final String ronda = gp.nombreRonda;
    final List<String> fuera = [gano ? rival.name : yo];
    final Random rng = _rng;
    for (final (a, b) in gp.cruces) {
      if (a == yo || b == yo) continue;
      final Fighter? fa = delMundo(a), fb = delMundo(b);
      if (fa == null || fb == null) {
        fuera.add(fa == null ? a : b);
        continue;
      }
      final PeleaRapida pr = pelearRapido(fa, fb, rng, ano: year, mes: month);
      final bool ganaA = pr.ganaA;
      final Fighter g = ganaA ? fa : fb, p = ganaA ? fb : fa;
      g.wins++;
      p.losses++;
      _anotarPeleaNpc(g, p, liga, rng, metodo: pr.metodo, asalto: pr.asalto);
      fuera.add(p.name);
    }
    fuera.forEach(gp.elimina);
    gp.cerrarRonda();
    final FormatoGP f = kGrandPrix[gp.liga]!;
    if (!gano) {
      _addSocialNews('$yo cae en ${ronda.toLowerCase()} de ${f.nombre}.');
      _simularRestoDelGrandPrix(gp, liga);
      return;
    }
    if (gp.terminado && gp.campeon == yo) {
      apuntar('Premios', f.premio);
      bonusReputation += 8;
      currentFighter.gainFollowers(40000);
      currentFighter.morale = (currentFighter.morale + 15).clamp(0, 100);
      palmares.add(PremioGanado(year, 'Campeón de ${f.nombre}'));
      _addSocialNews('¡$yo GANA ${f.nombre.toUpperCase()}! Se lleva \$${cifraCorta(f.premio)}.');
      return;
    }
    final String? siguiente = gp.rivalDe(yo);
    _addSocialNews('$yo pasa a ${gp.nombreRonda.toLowerCase()} de ${f.nombre}'
        '${siguiente == null ? '' : ': le espera $siguiente'}.');
  }

  /// Dejas el torneo: entra el primero que no estaba en el cuadro.
  void _retirarseDelGrandPrix(String motivo) {
    final GrandPrix? gp = granPrix;
    if (gp == null || !enGrandPrix) return;
    final League? liga = availableLeagues.where((l) => l.acronym == gp.liga).firstOrNull;
    final String yo = currentFighter.name;
    final Fighter? reserva = liga == null
        ? null
        : _getFightersForLeague(liga)
            .where((x) => x.weightClass == gp.peso && x.rank != 0 && !gp.cuadro.contains(x.name) && x.name != yo)
            .firstOrNull;
    final int i = gp.cuadro.indexOf(yo);
    gp.vivos.remove(yo);
    if (reserva != null && i >= 0) {
      gp.cuadro[i] = reserva.name;
      gp.vivos.add(reserva.name);
    }
    _addSocialNews('$yo $motivo y se retira del torneo${reserva == null ? '' : '. Entra ${reserva.name}'}.');
    if (liga != null) _simularRestoDelGrandPrix(gp, liga);
  }

  // ========================================================================
  // --- LA CASA DE LA UFA: EL REALITY (lib/reality.dart) ---
  // ========================================================================

  /// Tu paso por el reality, si estás en él.
  Reality? reality;

  /// Ya lo ganaste: no se vuelve.
  bool realityGanado = false;

  /// Año del último casting decidido, para que no salga dos veces.
  int anoDelCasting = 0;

  /// Cada avance: la tele te da seguidores mientras estás en la casa, y en
  /// enero, quizá, el casting.
  void _tickReality() {
    final Reality? r = reality;
    if (r != null) {
      // Si la pelea del programa se ha caído por otro lado (el pesaje, el
      // hospital), se sale de la casa: nunca se queda uno dentro sin pelea.
      if (scheduledFight?.reality != true) {
        _salirDelReality('se queda sin pelea en el programa');
        return;
      }
      if (r.enLaCasa) currentFighter.gainFollowers(kFamaPorFase[r.fase] ~/ 12);
      return;
    }
    if (month != kMesCasting || anoDelCasting == year || pendingEvent != null || _eventCooldown > 0 || !isProfessional) {
      return;
    }
    if (scheduledFight != null || currentOffer != null || suspendido || injuredWeeks > 0 || isInKots || enGrandPrix) {
      return;
    }
    final f = currentFighter;
    final League? liga = currentLeague;
    if (!puedeIrAlCasting(
      edad: f.age,
      peleasPro: f.wins + f.losses + f.draws,
      prestigioDeSuLiga: liga?.prestige ?? 0,
      enLaUfa: liga?.acronym == 'UFA',
      yaLoGano: realityGanado,
    )) {
      return;
    }
    anoDelCasting = year;
    // No todos los años te llaman.
    if (_rng.nextInt(100) >= 55) return;
    pendingEvent = RandomEvent(
      'Casting de $kNombreReality',
      'La UFA busca promesas para la nueva temporada de su reality. Primero una pelea para entrar; dentro, '
          'eliminatorias a dos asaltos que no cuentan en tu récord, y la final en directo en la UFA: quien la '
          'gana, firma por la UFA. Mientras estés en la casa no hay otras peleas.',
      'Presentarme',
      'No es mi momento',
      (m) => m.entrarAlCasting(),
      (m) => 'Lo dejas pasar. El año que viene habrá otro casting.',
    );
  }

  String entrarAlCasting() {
    final League? ufa = availableLeagues.where((l) => l.acronym == 'UFA').firstOrNull;
    final List<Fighter> estrellas = ufa == null
        ? []
        : [for (final x in _getFightersForLeague(ufa)) if (x.rank >= 0 && x.rank <= 3) x]
      ..shuffle(_rng);
    reality = Reality(
      entrenador: estrellas.isNotEmpty ? estrellas[0].name : 'un excampeón',
      entrenadorRival: estrellas.length > 1 ? estrellas[1].name : 'otro excampeón',
    );
    _programarPeleaDelReality();
    _addSocialNews('${currentFighter.name} se presenta al casting de $kNombreReality.');
    return 'Te presentas al casting. Primero, la pelea de entrada.';
  }

  /// La siguiente pelea del reality, contra otro aspirante de tu nivel.
  void _programarPeleaDelReality() {
    final Reality? r = reality;
    if (r == null) return;
    final Random rng = _rng;
    final f = currentFighter;
    final int base = (nivelDe(f) - 5 + r.fase * 2 + rng.nextInt(8)).round().clamp(42, 85);
    int stat(int mas) => (base + mas + rng.nextInt(7) - 3).clamp(38, 92);
    final Set<String> usados = {for (final x in _globalFighters) x.name, f.name};
    final rival = Fighter(
      name: generarNombre(kRegionesParaNombres[_rng.nextInt(kRegionesParaNombres.length)], rng, usados),
      nickname: '',
      age: 21 + rng.nextInt(9),
      weightClass: f.weightClass,
      striking: stat(0), grappling: stat(0), submissions: stat(-3), takedownDefense: stat(0),
      power: stat(1), cardio: stat(0), chin: stat(2), discipline: stat(0),
      injuryProneness: 55 + rng.nextInt(25), fightIq: stat(-2), charisma: 30 + rng.nextInt(50),
    )
      ..wins = 3 + rng.nextInt(7)
      ..losses = rng.nextInt(3);
    final int avances = r.fase == 0 ? 4 + rng.nextInt(3) : (r.esLaFinal ? 12 + rng.nextInt(5) : 5 + rng.nextInt(3));
    final fecha = _fechaDentroDe(avances);
    final League? ufa = availableLeagues.where((l) => l.acronym == 'UFA').firstOrNull;
    scheduledFight = ScheduledFight(rival, fecha.$1, fecha.$2, fecha.$3,
        r.esLaFinal ? ((ufa?.basePurse ?? 10000) * 0.4 / 50).round() * 50 : 0,
        sede: const Sede('Las Vegas', 'EE.UU.', -8))
      ..reality = true;
    assignedReferee = availableReferees[rng.nextInt(availableReferees.length)];
    _addSocialNews('$kNombreReality — ${r.nombreFase}: ${f.name} contra ${rival.name}'
        '${r.esLaFinal ? ', en directo en la UFA' : ''}.');
  }

  /// Asaltos de la pelea del reality: dos en la casa, tres en la final.
  int get asaltosDelReality => reality?.esLaFinal == true ? 3 : kAsaltosEnLaCasa;

  /// Una pelea del reality terminada. Las de la casa son exhibiciones: no van
  /// al récord, pero el cuerpo se las lleva. La final es oficial, en la UFA.
  String resolverPeleaDelReality({
    required bool gano,
    required String metodo,
    required int asalto,
    required Fighter rival,
    EstadisticasPelea? estadisticas,
    int segundos = 0,
  }) {
    final Reality? r = reality;
    clearWeightCutEffects();
    scheduledFight = null;
    assignedReferee = null;
    if (r == null) {
      advanceWeek();
      return '';
    }
    final f = currentFighter;
    if (!gano) {
      _aplicarSecuelas(metodo);
      f.dudas = (f.dudas + dudasPorDerrota(metodo, saludCabeza: f.currentHeadHealth, rachaDerrotas: 1)).clamp(0, 100);
    }
    f.gainFollowers(kFamaPorFase[r.fase]);
    String texto;
    if (r.esLaFinal) {
      // La final es una pelea oficial de la UFA.
      f.history.insert(
          0,
          FightRecord(
            opponentName: rival.name,
            result: gano ? 'W' : 'L',
            method: metodo,
            round: asalto,
            leagueName: 'UFA',
            detalle: 'Final de $kNombreReality',
            ano: year,
            mes: month,
            media: f.mediaGeneral,
            stats: estadisticas,
            segundos: segundos,
          ));
      if (gano) {
        f.wins++;
        f.winStreak++;
        if (isKoMethod(metodo)) f.kos++;
        if (metodo.toUpperCase().contains('SUB')) f.subs++;
      } else {
        f.losses++;
        f.winStreak = 0;
      }
      weeksSinceLastFight = 0;
    }
    if (gano && !r.esLaFinal) {
      r.fase++;
      texto = r.fase == 1
          ? 'Entras en la casa. Te elige el equipo de ${r.entrenador}.'
          : 'Ganas y pasas a ${r.nombreFase.toLowerCase()}.';
      _addSocialNews('$kNombreReality: ${f.name} gana a ${rival.name} y pasa a ${r.nombreFase.toLowerCase()}.');
      _programarPeleaDelReality();
    } else if (gano) {
      reality = null;
      realityGanado = true;
      bonusReputation += 6;
      palmares.add(PremioGanado(year, 'Ganador de $kNombreReality'));
      texto = '¡Ganas $kNombreReality! La UFA te ofrece contrato.';
      _addSocialNews('¡${f.name} GANA $kNombreReality! Contrato con la UFA.');
      _ofertaDeLaUfaPorElReality();
    } else {
      final int fase = r.fase;
      reality = null;
      texto = 'Caes en ${kFasesReality[fase].toLowerCase()} de $kNombreReality.';
      _addSocialNews('$kNombreReality: ${f.name} cae ante ${rival.name} en ${kFasesReality[fase].toLowerCase()}.');
      if (_rng.nextInt(100) < kFichaAunqueCaigas[fase]) {
        texto += ' Aun así, a la UFA le ha gustado lo que ha visto: te ofrece contrato.';
        _ofertaDeLaUfaPorElReality();
      }
    }
    advanceWeek();
    return texto;
  }

  void _ofertaDeLaUfaPorElReality() {
    final League? ufa = availableLeagues.where((l) => l.acronym == 'UFA').firstOrNull;
    if (ufa == null) return;
    currentLeagueOffer = LeagueOffer(ufa, 2 + _rng.nextInt(2), (ufa.basePurse * 0.6).toInt());
  }

  /// Dejas la casa sin pelear (una lesión, una sanción).
  void _salirDelReality(String motivo) {
    if (reality == null) return;
    reality = null;
    _addSocialNews('${currentFighter.name} deja $kNombreReality: $motivo.');
  }

  // ========================================================================
  // --- EL CRUCE AL BOXEO (lib/boxeo.dart) ---
  // ========================================================================

  /// Récord de boxeo, aparte del de MMA.
  int victoriasBoxeo = 0;
  int derrotasBoxeo = 0;
  int empatesBoxeo = 0;

  /// Avance de la última llamada del boxeo, aceptada o no.
  int ultimaLlamadaBoxeo = -9999;

  /// El boxeador de la pelea firmada (índice en `kBoxeadores`), si la hay.
  int boxeadorFirmado = -1;

  /// Avances entre dos llamadas del boxeo: tres años.
  static const int _esperaBoxeo = 540;

  String get recordBoxeo => '$victoriasBoxeo-$derrotasBoxeo${empatesBoxeo > 0 ? '-$empatesBoxeo' : ''}';

  /// Lo que se queda tu promotora de la bolsa de boxeo: la UFA no te deja ir
  /// gratis.
  double get _parteDeLaPromotora => currentLeague?.acronym == 'UFA' ? 0.3 : (currentLeague == null ? 0.0 : 0.15);

  /// La marca de boxeo de la propia UFA. Aviso del jugador: "he aceptado una
  /// pelea de boxeo estando en la UFA, no sé si eso se puede en la vida real;
  /// además sale que es en un evento de la UFA; que sea de su marca de
  /// boxeo". Como en la realidad: con contrato en la UFC no se boxea con
  /// cualquiera (McGregor tuvo que pasar por la UFC, y hoy la empresa de la
  /// UFC tiene su propia liga de boxeo). En la UFA la llamada viene de casa;
  /// en las demás grandes, de una promotora de boxeo con permiso de la tuya.
  static const String kBoxeoDeLaUfa = 'UFA Boxing';

  /// La llamada del boxeo viene de la propia UFA.
  bool get boxeoDeCasa => currentLeague?.acronym == 'UFA';

  /// El nombre de la noche de boxeo: "UFA Boxing 6" desde la UFA, "Noche de
  /// boxeo" desde las demás. Nunca una noche de MMA de tu promotora.
  String get nocheDeBoxeo {
    if (_esKick) return 'Noche de kickboxing';
    if (!boxeoDeCasa) return 'Noche de boxeo';
    final ScheduledFight? s = scheduledFight;
    final int a = s?.targetYear ?? year, me = s?.targetMonth ?? month;
    return '$kBoxeoDeLaUfa ${1 + (a - 2026) * 4 + (me - 1) ~/ 3}';
  }

  /// Cada avance, a una estrella de las grandes le puede llamar el boxeo.
  void _quizaBoxeo() {
    if (boxeadorFirmado >= 0 && scheduledFight?.boxeo != true) boxeadorFirmado = -1;
    final f = currentFighter;
    final League? liga = currentLeague;
    if (liga == null || !isProfessional || pendingEvent != null || scheduledFight != null || currentOffer != null) return;
    if (_eventCooldown > 0 || suspendido || injuredWeeks > 0 || reality != null || enGrandPrix || isInKots) return;
    if (currentAbsWeek - ultimaLlamadaBoxeo < _esperaBoxeo) return;
    if (!leLlamanDelBoxeo(puesto: f.rank, prestigio: liga.prestige, seguidores: f.socialMediaFollowers, edad: f.age)) {
      return;
    }
    if (_rng.nextDouble() >= 0.006) return;
    ultimaLlamadaBoxeo = currentAbsWeek;
    final int i = _rng.nextInt(kBoxeadores.length);
    final Boxeador b = kBoxeadores[i];
    final int bolsa = bolsaDeBoxeo(f.socialMediaFollowers);
    final int parte = (_parteDeLaPromotora * 100).round();
    pendingEvent = RandomEvent(
      'Llamada del boxeo',
      '${boxeoDeCasa ? '$kBoxeoDeLaUfa, la promotora de boxeo de la propia UFA,' : 'Una promotora de boxeo, con permiso de ${liga.name},'} '
          'quiere a ${f.name} contra ${b.nombre} "${b.apodo}" (${b.record}), a doce asaltos, '
          'dentro de tres meses. Bolsa: \$${cifraCorta(bolsa)}'
          '${parte > 0 ? ', de la que tu promotora se queda el $parte%' : ''}. Es otro deporte: sin patadas ni '
          'lucha, y doce asaltos son muchos. No cuenta en tu récord de MMA.',
      'Aceptar la pelea',
      'Seguir en la jaula',
      (m) => m._firmarBoxeo(i, bolsa),
      (m) => 'Le dices que no. Tu sitio está en la jaula.',
    );
  }

  String _firmarBoxeo(int i, int bolsa) {
    final Boxeador b = kBoxeadores[i];
    final f = _fechaDentroDe(45);
    final rival = _rivalDeBoxeo(b);
    boxeadorFirmado = i;
    scheduledFight = ScheduledFight(rival, f.$1, f.$2, f.$3, bolsa, sede: const Sede('Las Vegas', 'EE.UU.', -8))
      ..boxeo = true;
    _addSocialNews(boxeoDeCasa
        ? '¡${currentFighter.name} se cruza al boxeo con $kBoxeoDeLaUfa! Doce asaltos contra ${b.nombre} en Las Vegas.'
        : '¡${currentFighter.name} se cruza al boxeo! Doce asaltos contra ${b.nombre} en Las Vegas.');
    return 'Pelea firmada contra ${b.nombre}. Tres meses de campamento de boxeo.';
  }

  /// Lo que vale de boxeo el golpeo de MMA (lib/boxeo.dart): hasta la pelea,
  /// el striking baja a su nivel de boxeo. Se devuelve al acabar, con lo del
  /// pesaje (`clearWeightCutEffects`). Una sola vez por pelea.
  void prepararseParaElBoxeo() {
    if (scheduledFight?.boxeo != true || modsDeCorte.containsKey('striking')) return;
    final Fighter f = currentFighter;
    // Cinco puntos más por los hábitos de la jaula: la guardia para las
    // patadas, el paso de lucha, la distancia de los guantes pequeños.
    final int menos = _esKick
        // En el kickboxing la guardia de MMA estorba menos: dos puntos.
        ? (f.striking - nivelDeKickboxing(f) + 2).round()
        : (f.striking - nivelDeBoxeo(f) + 5).round();
    if (menos > 0) _aplicarModCorte('striking', -menos);
  }

  /// La noche de boxeo jugada por el motor de la jaula con reglas de boxeo,
  /// sin el jugador: lo que pasa si se resuelve sola (tests, o la app se
  /// cerró a mitad).
  ResultadoBoxeo pelearBoxeo({Random? rng}) {
    final Boxeador b = _boxeadorDeLaNoche;
    final Fighter yo = currentFighter;
    final Fighter rival = scheduledFight?.opponent ?? _rivalDeBoxeo(b);
    final bool kick = _esKick;
    prepararseParaElBoxeo();
    yo.resetFightStatus();
    rival.resetFightStatus();
    final FightEngine e = FightEngine(rng: rng ?? _rng)
      ..boxeo = true
      ..kick = kick
      ..maxRounds = kick ? 3 : 12;
    while (!e.isFinished) {
      e.playNextMinute(
        yo, e.decidirTactica(yo, rival, esLadoA: true),
        rival, e.decidirTactica(rival, yo, esLadoA: false),
        cornerA: esquinaDeLaPelea,
        referee: assignedReferee,
      );
    }
    return resultadoDelBoxeo(e);
  }

  /// El boxeador [b] como rival del motor.
  Fighter _rivalDeBoxeo(Boxeador b) => Fighter(
        name: b.nombre, nickname: b.apodo, age: 30, weightClass: currentFighter.weightClass,
        striking: b.nivel, grappling: 20, submissions: 10, takedownDefense: 30, power: b.pegada, cardio: 90,
        chin: b.mandibula, discipline: 85, injuryProneness: 75, fightIq: b.nivel, charisma: 70,
      )
        ..wins = b.victorias
        ..losses = b.derrotas
        ..kos = b.kos;

  /// Lo que dejó el motor de una noche de boxeo, contado como boxeo.
  ResultadoBoxeo resultadoDelBoxeo(FightEngine e) {
    final Fighter yo = currentFighter;
    final bool gano = e.fightWinner != null && e.fightWinner!.name == yo.name;
    final bool sinGanador = e.fightWinner == null;
    final String w = e.winMethod;
    final bool antes = w == 'KO' || w.startsWith('TKO');
    final String metodo = sinGanador
        ? 'Empate'
        : w == 'DQ'
            ? 'Descalificación'
            : antes
                ? (w == 'KO' && e.detalleFinal != 'TKO' ? 'KO' : 'TKO')
                : e.detalleFinal.contains('Unánime')
                    ? 'Decisión unánime'
                    : e.detalleFinal.contains('Mayoritaria')
                        ? 'Decisión mayoritaria'
                        : 'Decisión dividida';
    return ResultadoBoxeo(
      gano: gano,
      empate: sinGanador,
      metodo: metodo,
      asalto: e.asaltoFinal,
      asaltos: [
        for (int i = 0; i < e.roundScoresA.length; i++)
          'Asalto ${i + 1}: ${[for (int j = 0; j < e.roundScoresA[i].length; j++) '${e.roundScoresA[i][j]}-${e.roundScoresB[i][j]}'].join(', ')}',
      ],
      tarjetas: [for (int j = 0; j < e.judgeScoresA.length; j++) (e.judgeScoresA[j], e.judgeScoresB[j])],
      caidasTuyas: e.knockdownsB,
      caidasSuyas: e.knockdownsA,
      cabeza: yo.currentHeadHealth.clamp(0, 100).toDouble(),
    );
  }

  /// Lo que deja la noche de boxeo. Devuelve el aviso.
  String resolverBoxeo(ResultadoBoxeo r) {
    if (_esKick) return _resolverKickboxing(r);
    final f = currentFighter;
    final ScheduledFight? sf = scheduledFight;
    final Boxeador b = kBoxeadores[boxeadorFirmado.clamp(0, kBoxeadores.length - 1)];
    final int bolsa = sf?.basePurse ?? bolsaDeBoxeo(f.socialMediaFollowers);
    final int neto = (bolsa * (1 - _parteDeLaPromotora)).round();
    apuntar('Bolsas', neto);
    clearWeightCutEffects();
    scheduledFight = null;
    assignedReferee = null;
    boxeadorFirmado = -1;
    weeksSinceLastFight = 0;
    ultimaLlamadaBoxeo = currentAbsWeek;
    final String como = r.antesDelLimite ? '${r.metodo} en el asalto ${r.asalto}' : r.metodo.toLowerCase();
    String texto;
    if (r.empate) {
      empatesBoxeo++;
      bonusReputation += 3;
      f.gainFollowers(80000);
      texto = 'Empate con ${b.nombre}. Nadie lo esperaba.';
      _addSocialNews('Empate entre ${f.name} y ${b.nombre}. El boxeo no da crédito.');
    } else if (r.gano) {
      victoriasBoxeo++;
      bonusReputation += 15;
      f.gainFollowers(250000);
      f.morale = (f.morale + 20).clamp(0, 100);
      palmares.add(PremioGanado(year, 'Victoria en el boxeo ante ${b.nombre}'));
      texto = '¡Ganas a ${b.nombre} por $como! Historia del deporte.';
      _addSocialNews('¡HISTORIA! ${f.name} gana a ${b.nombre} por $como en su cruce al boxeo.');
    } else {
      derrotasBoxeo++;
      final bool digno = !r.antesDelLimite || r.asalto >= 8;
      bonusReputation += digno ? 2 : -3;
      f.gainFollowers(digno ? 60000 : 20000);
      if (r.antesDelLimite) {
        _aplicarSecuelas('KO');
        f.dudas = (f.dudas + dudasPorDerrota('KO', saludCabeza: r.cabeza, rachaDerrotas: 1)).clamp(0, 100);
      }
      texto = digno
          ? '${b.nombre} gana por $como, pero aguantas en pie mucho más de lo que decían.'
          : '${b.nombre} gana por $como. El boxeo es otro deporte.';
      _addSocialNews('${b.nombre} gana a ${f.name} por $como.');
    }
    texto += ' Cobras \$${cifraCorta(neto)}.';
    final Suspension? s = suspensionTrasPelea(
        perdio: !r.gano && !r.empate, metodo: r.antesDelLimite ? 'KO' : 'DEC', saludCabeza: r.cabeza);
    if (s != null) {
      final String aviso = _suspender(s);
      if (aviso.isNotEmpty) texto += ' $aviso';
    }
    advanceWeek();
    return texto;
  }

  // --- EL CRUCE AL KICKBOXING (lib/kickboxing.dart) ---
  //
  // La misma tubería que el boxeo: la pelea firmada lleva `boxeo` y `kick`, y
  // `boxeadorFirmado` apunta a `kKickboxers`.

  int victoriasKick = 0;
  int derrotasKick = 0;
  int empatesKick = 0;

  /// Avance de la última llamada del kickboxing.
  int ultimaLlamadaKick = -9999;

  /// Avances entre dos llamadas: dos años.
  static const int _esperaKick = 360;

  String get recordKick => '$victoriasKick-$derrotasKick${empatesKick > 0 ? '-$empatesKick' : ''}';

  bool get _esKick => scheduledFight?.kick ?? false;

  /// El boxeador o el kickboxer de la noche firmada.
  Boxeador get _boxeadorDeLaNoche {
    final List<Boxeador> l = _esKick ? kKickboxers : kBoxeadores;
    return l[boxeadorFirmado.clamp(0, l.length - 1)];
  }

  /// Cada avance, a un pegador con nombre le puede llamar el kickboxing.
  void _quizaKickboxing() {
    final f = currentFighter;
    final League? liga = currentLeague;
    if (liga == null || !isProfessional || pendingEvent != null || scheduledFight != null || currentOffer != null) return;
    if (_eventCooldown > 0 || suspendido || injuredWeeks > 0 || reality != null || enGrandPrix || isInKots) return;
    if (currentAbsWeek - ultimaLlamadaKick < _esperaKick) return;
    if (!leLlamanDelKickboxing(
        puesto: f.rank,
        prestigio: liga.prestige,
        seguidores: f.socialMediaFollowers,
        edad: f.age,
        striking: f.striking,
        grappling: f.grappling)) {
      return;
    }
    if (_rng.nextDouble() >= 0.006) return;
    ultimaLlamadaKick = currentAbsWeek;
    final int i = _rng.nextInt(kKickboxers.length);
    final Boxeador b = kKickboxers[i];
    final int bolsa = bolsaDeKickboxing(f.socialMediaFollowers);
    final int parte = (_parteDeLaPromotora * 100).round();
    pendingEvent = RandomEvent(
      'Llamada del kickboxing',
      'Una promotora de kickboxing, con permiso de ${liga.name}, quiere a ${f.name} contra ${b.nombre} '
          '"${b.apodo}" (${b.record}), a tres asaltos, dentro de dos meses. Bolsa: \$${cifraCorta(bolsa)}'
          '${parte > 0 ? ', de la que tu promotora se queda el $parte%' : ''}. Patadas y rodillas sí; '
          'derribos y suelo, no. No cuenta en tu récord de MMA.',
      'Aceptar la pelea',
      'Seguir en la jaula',
      (m) => m._firmarKickboxing(i, bolsa),
      (m) => 'Le dices que no. Tu sitio está en la jaula.',
    );
  }

  String _firmarKickboxing(int i, int bolsa) {
    final Boxeador b = kKickboxers[i];
    final f = _fechaDentroDe(30);
    final rival = _rivalDeBoxeo(b);
    boxeadorFirmado = i;
    scheduledFight = ScheduledFight(rival, f.$1, f.$2, f.$3, bolsa, sede: const Sede('Ámsterdam', 'Países Bajos', 1))
      ..boxeo = true
      ..kick = true;
    _addSocialNews('¡${currentFighter.name} se cruza al kickboxing! Tres asaltos contra ${b.nombre} en Ámsterdam.');
    return 'Pelea firmada contra ${b.nombre}. Dos meses de campamento de kickboxing.';
  }

  String _resolverKickboxing(ResultadoBoxeo r) {
    final f = currentFighter;
    final ScheduledFight? sf = scheduledFight;
    final Boxeador b = _boxeadorDeLaNoche;
    final int bolsa = sf?.basePurse ?? bolsaDeKickboxing(f.socialMediaFollowers);
    final int neto = (bolsa * (1 - _parteDeLaPromotora)).round();
    apuntar('Bolsas', neto);
    clearWeightCutEffects();
    scheduledFight = null;
    assignedReferee = null;
    boxeadorFirmado = -1;
    weeksSinceLastFight = 0;
    ultimaLlamadaKick = currentAbsWeek;
    final String como = r.antesDelLimite ? '${r.metodo} en el asalto ${r.asalto}' : r.metodo.toLowerCase();
    String texto;
    if (r.empate) {
      empatesKick++;
      bonusReputation += 1;
      f.gainFollowers(20000);
      texto = 'Empate con ${b.nombre}.';
    } else if (r.gano) {
      victoriasKick++;
      bonusReputation += 6;
      f.gainFollowers(90000);
      f.morale = (f.morale + 12).clamp(0, 100);
      palmares.add(PremioGanado(year, 'Victoria en el kickboxing ante ${b.nombre}'));
      texto = '¡Ganas a ${b.nombre} por $como en su terreno!';
      _addSocialNews('¡${f.name} gana a ${b.nombre} por $como en su cruce al kickboxing!');
    } else {
      derrotasKick++;
      final bool digno = !r.antesDelLimite || r.asalto >= 3;
      bonusReputation += digno ? 1 : -2;
      f.gainFollowers(digno ? 25000 : 8000);
      if (r.antesDelLimite) {
        _aplicarSecuelas('KO');
        f.dudas = (f.dudas + dudasPorDerrota('KO', saludCabeza: r.cabeza, rachaDerrotas: 1)).clamp(0, 100);
      }
      texto = digno
          ? '${b.nombre} gana por $como, pero le aguantas los tres asaltos de pie.'
          : '${b.nombre} gana por $como. Sus patadas eran de otro mundo.';
      _addSocialNews('${b.nombre} gana a ${f.name} por $como.');
    }
    texto += ' Cobras \$${cifraCorta(neto)}.';
    final Suspension? s = suspensionTrasPelea(
        perdio: !r.gano && !r.empate, metodo: r.antesDelLimite ? 'KO' : 'DEC', saludCabeza: r.cabeza);
    if (s != null) {
      final String aviso = _suspender(s);
      if (aviso.isNotEmpty) texto += ' $aviso';
    }
    advanceWeek();
    return texto;
  }

  // ========================================================================
  // --- VOLVER DE LA RETIRADA ---
  // ========================================================================

  /// Veces que has esperado una llamada estando retirado: a la tercera ya no
  /// llama nadie.
  int esperasDeVuelta = 0;

  /// Veces que has vuelto.
  int vueltas = 0;

  /// Por qué no puedes volver, o null si puedes esperar una llamada.
  String? get motivoParaNoVolver {
    if (!isRetired || !isProfessional) return 'Sin carrera profesional no hay vuelta.';
    final f = currentFighter;
    if (esperasDeVuelta >= 2) return 'El teléfono ya no va a sonar.';
    if (f.age >= 40) return 'A los ${f.age} años la comisión no te daría la licencia.';
    if (f.age >= 33 && f.maxChin <= 72) {
      return 'Los médicos no firmarían tu licencia: demasiado daño acumulado.';
    }
    return null;
  }

  /// Pasa uno o dos años retirado y mira si alguien llama. El mundo sigue: se
  /// envejece, se pierde forma, y otros ganan cinturones. Devuelve la oferta o
  /// null si nadie llama.
  LeagueOffer? esperarLaVuelta({Random? rng}) {
    final Random r = rng ?? _rng;
    if (motivoParaNoVolver != null) return null;
    esperasDeVuelta++;
    final f = currentFighter;
    final int anos = (1 + r.nextInt(2)).clamp(1, max(1, 40 - f.age));
    for (int i = 0; i < anos; i++) {
      final int cerrado = year;
      f.age++;
      f.applyAgeDecline();
      f.applyAgeDecline();
      _musculoConLosAnos();
      year++;
      _tickMundoAnual(anoCerrado: cerrado);
    }
    month = 1;
    week = 1;
    // Sin pelear se pierde el ritmo: el cardio es lo primero que se va.
    f.cardio = (f.cardio - 3 * anos).clamp(1, f.maxCardio);
    ponerNacionalidades();
    // Llaman más a quien dejó nombre.
    final double p = (0.35 + f.legacyScore / 400 + f.titleWins * 0.15).clamp(0.35, 0.95);
    if (r.nextDouble() >= p) {
      _addSocialNews('Pasan $anos año${anos == 1 ? '' : 's'} y nadie llama a ${f.name}.');
      return null;
    }
    final League liga = _ligaDeLaVuelta();
    final int bolsa = ((liga.basePurse * (1.3 + f.legacyScore / 300)).clamp(liga.basePurse, liga.basePurse * 4) / 50)
            .round() *
        50;
    return LeagueOffer(liga, 2, bolsa);
  }

  /// A dónde vuelve: a una grande si fue campeón o dejó leyenda; si no, a la
  /// liga en la que se retiró, o a una de nivel medio.
  League _ligaDeLaVuelta() {
    final f = currentFighter;
    League? por(String acr) => availableLeagues.where((l) => l.acronym == acr).firstOrNull;
    if (f.titleWins > 0 || f.legacyScore >= 200) {
      return (peleasEnLaUfa > 0 ? por('UFA') : null) ?? por('PFC') ?? availableLeagues.last;
    }
    final String ultima = f.history.isEmpty ? '' : f.history.first.leagueName;
    final League? suya = availableLeagues.where((l) => l.name == ultima || l.acronym == ultima).firstOrNull;
    if (suya != null && suya.acronym != 'DWC' && suya.acronym != 'IMAF') return suya;
    return availableLeagues.where((l) => l.prestige >= 40 && l.prestige <= 60).firstOrNull ?? availableLeagues[2];
  }

  /// Vuelves: la carrera sigue, sin contrato y con la oferta encima de la mesa.
  void volverDeLaRetirada(LeagueOffer oferta) {
    final f = currentFighter;
    isRetired = false;
    retirementReason = '';
    currentLeague = null;
    fightsLeftOnContract = 0;
    contrato = null;
    f.rank = 99;
    currentLeagueOffer = oferta;
    weeksSinceLastFight = 30;
    fatigue = 0;
    f.morale = 90;
    vueltas++;
    _addSocialNews('¡VUELVE ${f.name.toUpperCase()}! A los ${f.age} años, ${oferta.league.name} le ofrece '
        '${oferta.fights} peleas para volver a la jaula.');
  }

  // ========================================================================
  // --- EL CARA A CARA DE LA SEMANA DE PELEA ---
  // ========================================================================

  /// En la semana de pelea, el cara a cara ante la prensa. Una vez por pelea,
  /// en las ligas con cámaras; casi seguro si hay cuentas pendientes o un
  /// cinturón en juego.
  void _quizaCaraACara() {
    final ScheduledFight? sf = scheduledFight;
    final League? liga = currentLeague;
    if (sf == null || liga == null || sf.caraACara || sf.isKotsFight || sf.reality) return;
    if (!isProfessional || pendingEvent != null || _eventCooldown > 0 || pesaje != null || liga.prestige < 20) return;
    final int faltan = weeksUntilFight();
    if (faltan < 1 || faltan > 3) return;
    final Fighter rival = sf.opponent;
    final bool caliente = rivals.contains(rival.name) || esPeleaPorTitulo(rival) || sf.superpelea ||
        sf.boxeo || currentFighter.trashTalkPending || (entrenando && caracterDe(currentFighter) == 'Showman');
    if (_rng.nextInt(100) >= (caliente ? 55 : 30)) return;
    sf.caraACara = true;
    final int multaLeve = ((sf.basePurse * 0.10) / 50).round() * 50;
    pendingEvent = RandomEvent(
      'Cara a cara con ${rival.name}',
      caliente
          ? 'Rueda de prensa de la semana de pelea. ${rival.name} se acerca demasiado y te suelta algo al oído. '
              'Las cámaras están esperando.'
          : 'El cara a cara de la semana de pelea. ${rival.name} no aparta la mirada.',
      'Plantarle cara',
      'Mantener la calma',
      (m) => m._encararse(rival, caliente: caliente, multaLeve: multaLeve),
      (m) {
        final f = m.currentFighter;
        f.discipline = (f.discipline + 1).clamp(0, 99);
        f.morale = (f.morale + 2).clamp(0, 100);
        return 'Sonríes y te das la vuelta. Que hable él. +1 disciplina, +2 moral.';
      },
    );
  }

  /// Le plantas cara: vende la pelea, pero puede írsete de las manos. Cuanto
  /// menos disciplina, más fácil que acabe en empujones.
  String _encararse(Fighter rival, {required bool caliente, required int multaLeve}) {
    final f = currentFighter;
    calentar(rival.name, kCalorPorRuedaDePrensa);
    final ScheduledFight? sf = scheduledFight;
    final int d = _rng.nextInt(100);
    final int empujon = 25 + (caliente ? 10 : 0) + (70 - f.discipline).clamp(0, 25);
    final int tangana = 6 + (caliente ? 4 : 0) + (60 - f.discipline).clamp(0, 10);
    promoterSatisfaction = (promoterSatisfaction + 4).clamp(0, 100);
    if (d >= empujon + tangana) {
      final int fans = f.gainFollowers(6000);
      if (sf != null) sf.basePurse = (sf.basePurse * 1.05 / 50).round() * 50;
      _addSocialNews('Cara a cara eléctrico entre ${f.name} y ${rival.name}. La pelea se vende sola.');
      return 'Saltan chispas, pero nadie toca a nadie. +${cifraCorta(fans)} seguidores, y la promotora sube la '
          'bolsa un 5%.';
    }
    if (d >= tangana) {
      final int fans = f.gainFollowers(12000);
      promoterSatisfaction = (promoterSatisfaction + 2).clamp(0, 100);
      if (multaLeve > 0) apuntar('Multas', -multaLeve);
      _addSocialNews('¡Empujón en el cara a cara! ${f.name} y ${rival.name} tienen que ser separados. '
          'La comisión multa a ${f.name}.');
      return 'Le empujas y os tienen que separar. Las redes arden: +${cifraCorta(fans)} seguidores. '
          '${multaLeve > 0 ? 'La comisión te multa con \$$multaLeve.' : 'La comisión te avisa.'}';
    }
    // Se va de las manos.
    final int multa = ((sf?.basePurse ?? 0) * 0.2 / 50).round() * 50;
    if (multa > 0) apuntar('Multas', -multa);
    bonusReputation -= 2;
    f.gainFollowers(15000);
    if (sf != null && _rng.nextInt(100) < 25) {
      scheduledFight = null;
      assignedReferee = null;
      clearWeightCutEffects();
      _addSocialNews('Tangana en la rueda de prensa entre ${f.name} y ${rival.name}. La comisión suspende la pelea.');
      return 'Os liáis a golpes en el escenario. La comisión suspende la pelea y te multa con \$$multa.';
    }
    _addSocialNews('Tangana en la rueda de prensa entre ${f.name} y ${rival.name}. La pelea sigue, con multa.');
    return 'Os liáis a golpes en el escenario. La pelea sigue, pero la comisión te multa con \$$multa.';
  }

  // ========================================================================
  // --- EL RANKING LIBRA POR LIBRA (lib/libra_por_libra.dart) ---
  // ========================================================================

  /// Tu mejor puesto en el libra por libra (1-10), o 99 si nunca entraste.
  int mejorPuestoP4P = 99;

  /// El top 10 del mundo ahora: los ranqueados de las grandes y tú.
  List<(Fighter, double)> rankingLibraPorLibra() {
    final Map<String, int> prestigioDe = {for (final l in availableLeagues) l.acronym: l.prestige};
    final List<(Fighter, int)> candidatos = [];
    for (final f in _globalFighters) {
      if (f.rank < 0 || f.rank > 10 || f.name == currentFighter.name) continue;
      final String? acr = ligaDeEtiqueta(f.leagueTag);
      final int p = prestigioDe[acr] ?? 0;
      if (p >= kPrestigioParaP4P && acr != 'DWC') candidatos.add((f, p));
    }
    final League? mia = _ligaDelJugador;
    if (isProfessional && !isRetired && mia != null && mia.prestige >= kPrestigioParaP4P &&
        currentFighter.rank <= 10) {
      candidatos.add((currentFighter, mia.prestige));
    }
    return top10LibraPorLibra(candidatos);
  }

  /// Tu puesto en el libra por libra ahora (1-10), o null si no estás.
  int? get puestoP4P {
    final lista = rankingLibraPorLibra();
    final int i = lista.indexWhere((e) => identical(e.$1, currentFighter));
    return i < 0 ? null : i + 1;
  }

  /// Tras cada pelea: si entras, subes o llegas a lo más alto, se cuenta.
  void _actualizarP4P() {
    final int? p = puestoP4P;
    if (p == null || p >= mejorPuestoP4P) return;
    final bool primeraVez = mejorPuestoP4P == 99;
    mejorPuestoP4P = p;
    final f = currentFighter;
    if (p == 1) {
      bonusReputation += 5;
      palmares.add(PremioGanado(year, 'Número 1 libra por libra'));
      _addSocialNews('${f.name} es el NÚMERO 1 LIBRA POR LIBRA. Nadie en el mundo, pese lo que pese, está por encima.');
    } else if (primeraVez) {
      bonusReputation += 2;
      _addSocialNews('${f.name} entra en el ranking libra por libra: número $p del mundo.');
    } else {
      _addSocialNews('${f.name} sube al número $p del libra por libra.');
    }
  }

  // ========================================================================
  // --- OPERARSE O NO ---
  // ========================================================================

  /// Lo que cuesta una operación en tu liga (sin seguro médico).
  int get costeDeCirugia {
    final int p = (currentLeague ?? _ligaDelJugador)?.prestige ?? 0;
    return p < 25 ? 3000 : (p < kPrestigioNoRegional ? 6000 : (p < 80 ? 10000 : 15000));
  }

  /// La decisión tras una lesión que se opera: cirugía (más baja y más cara,
  /// pero se cura del todo) o rehabilitación (vuelves antes; la secuela es más
  /// probable).
  RandomEvent _eventoCirugia(LesionDePelea l, int baja, int probSecuela) {
    final int extra = (baja * 0.5).round();
    final bool seguro = contrato?.seguro ?? false;
    final int coste = seguro ? 0 : costeDeCirugia;
    final int secuelaRehab = (probSecuela * 1.6).round().clamp(0, 90);
    final String zona = nombreDeLaLesion(l.zona);
    return RandomEvent(
      'Tu ${zona.split(' ').first}: ¿quirófano?',
      'El médico ve la $zona y te da dos caminos. Operarte: ${(baja + extra) * 2} días fuera'
          '${coste > 0 ? ' y \$$coste de cirugía' : ' (lo cubre tu seguro)'}, pero se cura del todo. '
          'Rehabilitación: ${baja * 2} días, y un $secuelaRehab% de que se te quede para siempre.',
      'Operarme',
      'Rehabilitación',
      (m) {
        if (m.money < coste) {
          return 'La cirugía cuesta \$$coste y no te llega: toca rehabilitación. ${m._rehabilitacion(l, baja, secuelaRehab)}';
        }
        if (coste > 0) m.apuntar('Médico', -coste);
        m.injuredWeeks = max(m.injuredWeeks, baja + extra);
        m._addSocialNews('${m.currentFighter.name} pasa por quirófano: ${(baja + extra) * 2} días de baja.');
        final ScheduledFight? sf = m.scheduledFight;
        String extraTexto = '';
        if (sf != null && m.weeksUntilFight() <= m.injuredWeeks) {
          m.scheduledFight = null;
          m.assignedReferee = null;
          extraTexto = ' No llegas a la pelea contra ${sf.opponent.name}.';
        }
        return 'Te operas. ${(baja + extra) * 2} días de baja; cuando vuelvas, como nuevo.$extraTexto';
      },
      (m) => m._rehabilitacion(l, baja, secuelaRehab),
    );
  }

  String _rehabilitacion(LesionDePelea l, int baja, int prob) {
    final f = currentFighter;
    if (f.chronicInjuries.length < 3 && _rng.nextInt(100) < prob) {
      f.chronicInjuries
          .add(ChronicInjury(zonaCronica(l.zona), baja >= 40 ? InjurySeverity.grave : InjurySeverity.moderada));
      return 'Rehabilitación: ${baja * 2} días. La ${nombreDeLaLesion(l.zona)} no se cura del todo: se queda contigo.';
    }
    return 'Rehabilitación: ${baja * 2} días, y la ${nombreDeLaLesion(l.zona)} se cura bien.';
  }

  /// Lo que dura la baja de operar una lesión crónica, en avances.
  int bajaDeOperarCronica(ChronicInjury c) => c.severity == InjurySeverity.grave ? 35 : 22;

  /// Opera una lesión crónica: se va para siempre, a cambio de la baja y el
  /// dinero. No se puede con una pelea firmada a la que no llegarías.
  String operarCronica(int i) {
    final f = currentFighter;
    if (i < 0 || i >= f.chronicInjuries.length) return '';
    final ChronicInjury c = f.chronicInjuries[i];
    final int baja = bajaDeOperarCronica(c);
    if (scheduledFight != null && weeksUntilFight() <= baja + injuredWeeks) {
      return 'Con la pelea contra ${scheduledFight!.opponent.name} firmada no llegarías: opérate después.';
    }
    final int coste = (contrato?.seguro ?? false) ? 0 : costeDeCirugia;
    if (money < coste) return 'La operación cuesta \$$coste y no te llega.';
    if (coste > 0) apuntar('Médico', -coste);
    f.chronicInjuries.removeAt(i);
    injuredWeeks = max(injuredWeeks, baja);
    _addSocialNews('${f.name} se opera de una lesión que arrastraba: ${baja * 2} días de baja.');
    return 'Operado. ${baja * 2} días de baja y la lesión, fuera para siempre.';
  }

  // ========================================================================
  // --- CUIDAR EL CUERPO (lib/cuerpo.dart) ---
  // ========================================================================

  /// El servicio médico que pagas cada mes.
  ServicioMedico servicioMedico = ServicioMedico.ninguno;

  /// Meses seguidos con él: lo que rinde sale de aquí.
  int mesesConElServicio = 0;

  /// Las veces que se ha hecho cada tratamiento (`Tratamiento.name`).
  Map<String, int> tratamientosHechos = {};

  /// El declive de la edad que queda por llegar: el servicio lo frena en
  /// fracciones y cada vez que se junta uno entero, llega.
  double declivePendiente = 0;

  /// Lo que rinde el servicio ahora (0-1).
  double get rendimientoDelServicio =>
      servicioMedico == ServicioMedico.ninguno ? 0 : continuidad(mesesConElServicio);

  /// La parte del declive de la edad que te ahorras ahora.
  double get frenoDelDecliveActual => frenoDelDeclive(servicioMedico) * rendimientoDelServicio;

  /// Los puntos que te ahorras de cada nocaut ahora.
  int get alivioDelDanoActual => (alivioDelDano(servicioMedico) * rendimientoDelServicio).round();

  String get efectoDelServicioEnTexto {
    final int freno = (frenoDelDecliveActual * 100).round();
    final int alivio = alivioDelDanoActual;
    if (freno == 0 && alivio == 0) return 'Aún no te conocen: el primer mes no se nota.';
    return 'Frena el $freno% del declive de la edad'
        '${alivio > 0 ? ' y cada nocaut te quita $alivio ${alivio == 1 ? 'punto' : 'puntos'} menos de barbilla' : ''}.';
  }

  /// Contratas otro servicio (o lo dejas). Se paga cada mes, el primero al
  /// empezar el mes que viene.
  String contratarServicio(ServicioMedico s) {
    if (s == servicioMedico) return '';
    final int coste = costeDelServicio(s);
    if (money < coste) return 'No te llega para pagar un mes (\$${cifraCorta(coste)}).';
    final ServicioMedico antes = servicioMedico;
    servicioMedico = s;
    mesesConElServicio = s == ServicioMedico.ninguno ? 0 : mesesTrasCambiar(mesesConElServicio);
    if (s == ServicioMedico.ninguno) {
      return 'Dejas a tu ${nombreDelServicio(antes).toLowerCase()}. Lo que habías construido se pierde.';
    }
    return '${nombreDelServicio(s)}: \$${cifraCorta(coste)} al mes. '
        'En $kMesesParaConocerte meses te conocerán a fondo.';
  }

  /// El mes del servicio médico: se paga, o se pierde.
  void _mesDelServicioMedico() {
    if (servicioMedico == ServicioMedico.ninguno) return;
    if (isRetired) {
      servicioMedico = ServicioMedico.ninguno;
      mesesConElServicio = 0;
      return;
    }
    final int coste = costeDelServicio(servicioMedico);
    if (money < coste) {
      alBuzon('Servicio médico', 'No has podido pagar a tu ${nombreDelServicio(servicioMedico).toLowerCase()} '
          'y se ha ido. Lo que habían construido contigo se pierde.');
      servicioMedico = ServicioMedico.ninguno;
      mesesConElServicio = 0;
      return;
    }
    apuntar('Servicio médico', -coste);
    mesesConElServicio++;
  }

  /// El declive de la edad, frenado por el servicio.
  void _declinarConLosAnos() {
    declivePendiente += 1 - frenoDelDecliveActual;
    if (declivePendiente < 1) return;
    declivePendiente -= 1;
    currentFighter.applyAgeDecline(retraso: opciones.anosDeGracia);
  }

  int vecesDe(Tratamiento t) => tratamientosHechos[t.name] ?? 0;
  int precioDe(Tratamiento t) => precioDelTratamiento(t, vecesDe(t));
  bool tratamientoAgotado(Tratamiento t) {
    final int? tope = topeDelTratamiento(t);
    return tope != null && vecesDe(t) >= tope;
  }

  /// Por qué no se puede hacer ahora, o null.
  String? motivoParaNoTratamiento(Tratamiento t) {
    if (isRetired) return 'Ya no peleas.';
    if (tratamientoAgotado(t)) return 'Ya no da más de sí: el cuerpo no responde a otra vez.';
    final int baja = bajaDelTratamiento(t);
    final ScheduledFight? sf = scheduledFight;
    if (baja > 0 && sf != null && weeksUntilFight() <= baja + injuredWeeks) {
      return 'Con la pelea contra ${sf.opponent.name} firmada no llegarías: hazlo después.';
    }
    if (money < precioDe(t)) return 'Cuesta \$${cifraCorta(precioDe(t))} y no te llega.';
    return null;
  }

  bool puedeTratamiento(Tratamiento t) => motivoParaNoTratamiento(t) == null;

  /// Lo que se ve bajo cada tratamiento: las veces que quedan y la baja.
  String lineaDelTratamiento(Tratamiento t) {
    final int? tope = topeDelTratamiento(t);
    final int baja = bajaDelTratamiento(t);
    return [
      if (tope != null) 'Hecho ${vecesDe(t)} de $tope',
      if (baja > 0) '${baja * 2} días sin entrenar',
    ].join(' · ');
  }

  String hacerTratamiento(Tratamiento t) {
    final String? no = motivoParaNoTratamiento(t);
    if (no != null) return no;
    final int precio = precioDe(t);
    apuntar('Tratamientos', -precio);
    aplicarTratamiento(t, currentFighter);
    tratamientosHechos[t.name] = vecesDe(t) + 1;
    final int baja = bajaDelTratamiento(t);
    if (baja > 0) {
      injuredWeeks = max(injuredWeeks, baja);
      _addSocialNews('${currentFighter.name} se toma ${baja * 2} días para un tratamiento: '
          '${nombreDelTratamiento(t).toLowerCase()}.');
      return '${nombreDelTratamiento(t)}: ${baja * 2} días sin entrenar. Vuelves con el cuerpo más entero.';
    }
    return '${nombreDelTratamiento(t)}: hecho.';
  }

  // ========================================================================
  // --- EL PRESUPUESTO DEL CAMPAMENTO (lib/campamento_de_elite.dart) ---
  // ========================================================================

  NivelDeCampamento get nivelDelCampamento {
    final int i = scheduledFight?.campamento ?? 0;
    return i < 0 || i >= NivelDeCampamento.values.length ? NivelDeCampamento.casa : NivelDeCampamento.values[i];
  }

  /// Se puede pagar un campamento para la pelea firmada: la tuya, no la de un
  /// pupilo ni una del K.O.T.S.
  bool get puedePrepararElCampamento {
    final ScheduledFight? sf = scheduledFight;
    return sf != null && !sf.isKotsFight && !entrenando && isProfessional;
  }

  /// Lo que cuesta pasar al nivel [n] desde el que ya está pagado.
  int costeDeSubirCampamento(NivelDeCampamento n) {
    final ScheduledFight? sf = scheduledFight;
    if (sf == null) return 0;
    return max(0, costeDelNivel(n, sf.basePurse) - costeDelNivel(nivelDelCampamento, sf.basePurse));
  }

  String elegirCampamento(NivelDeCampamento n) {
    final ScheduledFight? sf = scheduledFight;
    if (sf == null || !puedePrepararElCampamento) return '';
    if (n.index <= nivelDelCampamento.index) return 'Lo pagado, pagado está: solo se puede subir.';
    final int coste = costeDeSubirCampamento(n);
    if (money < coste) return 'Cuesta \$${cifraCorta(coste)} y no te llega.';
    apuntar('Campamento', -coste);
    sf.campamento = n.index;
    _addSocialNews('${currentFighter.name} monta un ${nombreDelNivel(n).toLowerCase()} '
        'para su pelea contra ${sf.opponent.name}.');
    return '${nombreDelNivel(n)}: \$${cifraCorta(coste)}. Los sparrings llegan esta semana.';
  }

  /// Lo que el campamento quita del castigo de la noche (o suma a la forma).
  double get efectoDelCampamento {
    final ScheduledFight? sf = scheduledFight;
    if (sf == null || sf.campamento <= 0) return 0;
    final NivelDeCampamento n = nivelDelCampamento;
    final double trabajo = trabajoDelCampamento(sf.avancesConCampamento);
    final double estudio = castigoPorElEstudio;
    return trabajo *
        (formaDelNivel(n) +
            max(0.0, castigoPorLlegada) * frenoDeLaLlegada(n) +
            (estudio > 0 ? estudio * frenoDelEstudio(n) : 0));
  }

  /// Para los tests.
  void debugDeclinarConLosAnos() => _declinarConLosAnos();
  void debugSecuelas(String metodo) => _aplicarSecuelas(metodo);

  // ========================================================================
  // --- ESCÁNDALOS FUERA DE LA JAULA ---
  // ========================================================================

  /// Probabilidad (0-1) de un escándalo en un avance. Salen más con vida
  /// social, poca disciplina, mucha fama y la moral por los suelos.
  double get probEscandalo {
    final f = currentFighter;
    double p = 0.003;
    p *= switch (lifestyle) {
      LifestyleChoice.socialLife => 3.0,
      LifestyleChoice.isolated => 0.3,
      LifestyleChoice.activoRecovery => 0.8,
      _ => 1.0,
    };
    if (f.discipline < 35) {
      p *= 3;
    } else if (f.discipline < 50) {
      p *= 2;
    } else if (f.discipline >= 80) {
      p *= 0.5;
    }
    if (f.socialMediaFollowers > 200000) p *= 1.5;
    if (f.morale < 40) p *= 1.5;
    return p;
  }

  /// Que no sea la última marca: una de cada [prob] (0-100) se va.
  String _quizaSeVaUnaMarca(int prob) {
    // Las que tienen cláusula moral se van seguro, y cobran.
    final String moral = _clausulaMoral();
    if (moral.isNotEmpty) return moral;
    if (activeSponsors.isEmpty || _rng.nextInt(100) >= prob) return '';
    final s = activeSponsors.removeAt(_rng.nextInt(activeSponsors.length));
    _addSocialNews('${s.sponsor.name} rompe con ${currentFighter.name} tras la polémica.');
    return ' ${s.sponsor.name} rompe el contrato.';
  }

  void _quizaEscandalo() {
    if (!opciones.tentaciones) return;
    if (!isProfessional || pendingEvent != null || _eventCooldown > 0 || scheduledFight?.reality == true) return;
    if (_rng.nextDouble() >= probEscandalo) return;
    final f = currentFighter;
    final int multa = _importeEscandalo;
    switch (_rng.nextInt(3)) {
      case 0:
        pendingEvent = RandomEvent(
          'Las fotos de la fiesta',
          'Una web publica fotos de ${f.name} a las cinco de la mañana en una discoteca. La promotora pregunta.',
          'Pedir perdón',
          'Reírte de ello',
          (m) {
            m.promoterSatisfaction = (m.promoterSatisfaction + 2).clamp(0, 100);
            m.currentFighter.discipline = (m.currentFighter.discipline + 1).clamp(0, 99);
            return 'Pides perdón y te centras. La promotora lo agradece. +1 disciplina.';
          },
          (m) {
            final int fans = m.currentFighter.gainFollowers(8000);
            m.promoterSatisfaction = (m.promoterSatisfaction - 6).clamp(0, 100);
            return 'Subes un vídeo riéndote de ello: +${cifraCorta(fans)} seguidores. A la promotora no le hace '
                'gracia.${m._quizaSeVaUnaMarca(20)}';
          },
        );
      case 1:
        pendingEvent = RandomEvent(
          'Pelea en un bar',
          'Un tipo provoca a ${f.name} a la salida de un bar y acaba en empujones. Hay vídeo.',
          'Pedir perdón y pagar (\$$multa)',
          'Defenderte en redes',
          (m) {
            if (m.money >= multa) m.apuntar('Multas', -multa);
            m.promoterSatisfaction = (m.promoterSatisfaction - 4).clamp(0, 100);
            m._addSocialNews('${m.currentFighter.name} pide perdón por el incidente del bar y paga los daños.');
            return 'Pagas los daños y pides perdón. Se olvida pronto.';
          },
          (m) {
            final int fans = m.currentFighter.gainFollowers(12000);
            if (m._rng.nextInt(100) < 40) {
              final int dura = multa * 2;
              if (m.money >= dura) m.apuntar('Multas', -dura);
              m.promoterSatisfaction = (m.promoterSatisfaction - 15).clamp(0, 100);
              m.bonusReputation -= 3;
              m._addSocialNews('Denuncia contra ${m.currentFighter.name} por la pelea del bar. La promotora le multa.');
              return 'Hay denuncia: multa de \$$dura y la promotora muy molesta.${m._quizaSeVaUnaMarca(50)}';
            }
            return 'Cuentas tu versión y te creen: +${cifraCorta(fans)} seguidores.';
          },
        );
      default:
        pendingEvent = RandomEvent(
          'El mensaje polémico',
          'Un mensaje de ${f.name} sobre otro peleador se hace viral, y no por bueno.',
          'Borrarlo y disculparte',
          'Mantenerlo',
          (m) {
            final int menos = -m.currentFighter.gainFollowers(-2000);
            return 'Lo borras y te disculpas. ${menos > 0 ? '-${cifraCorta(menos)} seguidores, ' : ''}y la cosa se calma.';
          },
          (m) {
            final int fans = m.currentFighter.gainFollowers(20000);
            m.promoterSatisfaction = (m.promoterSatisfaction - 8).clamp(0, 100);
            m.pressRating = (m.pressRating + 2).clamp(0, 100);
            return 'No te bajas del burro: +${cifraCorta(fans)} seguidores y todo el mundo hablando de ti.'
                '${m._quizaSeVaUnaMarca(35)}';
          },
        );
    }
  }

  /// Lo que cuesta un escándalo, según tu nivel: no es lo mismo en la AFL que
  /// en la UFA.
  int get _importeEscandalo => ((bolsaDeReferencia * 0.15).clamp(300, 20000) / 50).round() * 50;

  // ========================================================================
  // --- LA CARRERA DE ENTRENADOR (lib/entrenador.dart) ---
  // ========================================================================

  /// Tu carrera de entrenador, si has colgado los guantes y llevas a alguien.
  CarreraDeEntrenador? entrenador;

  /// Entrenas a alguien ahora mismo.
  bool get entrenando => entrenador != null && !entrenador!.sinPupilo && !isRetired;

  /// Promesas que podrían venir contigo.
  List<Fighter> candidatosAPupiloAhora({Random? rng}) {
    final List<Fighter> lista = candidatosAPupilo(
      _globalFighters,
      paisDe: paisDe,
      miPais: paisDelJugador,
      rng: rng ?? _rng,
      nivel: entrenador?.nivel ?? 1,
      ojeador: entrenador?.tiene(MetodoEntrenador.ojeador) ?? false,
      fuera: {...companeros, ?ahijado, ...hijosPeleadores},
    );
    // Tus hijos que pelean y tu ahijado son los primeros que quieren que les
    // entrenes.
    final Fighter? a = ahijadoDelMundo;
    return [...tusHijosLibres, ?a, ...lista];
  }

  /// Dejas de entrenar a tu pupilo sin que se retire: sigue por su cuenta.
  void dejarDeEntrenarle() => _cerrarEtapaDelPupilo('le dejaste ir');

  /// La esquina de la pelea: tú, si entrenas y lo haces mejor que la que
  /// tenías contratada.
  Cornerman get esquinaDeLaPelea {
    final CarreraDeEntrenador? e = entrenador;
    if (e == null || !entrenando) return currentCorner;
    final Cornerman base = e.esquina;
    // Con la licencia de cutman, cierras cortes y curas más.
    final Cornerman tu = cursos.contains(CursoDeEntrenador.cutman)
        ? Cornerman(base.name, base.description, base.costPerFight, base.healBonus + 6, base.staminaBonus)
        : base;
    return tu.healBonus + tu.staminaBonus >= currentCorner.healBonus + currentCorner.staminaBonus ? tu : currentCorner;
  }

  /// Empiezas (o sigues) como entrenador con [pupilo], un peleador del mundo.
  /// Pasa a ser el peleador de la partida: lo suyo empieza de cero (contrato,
  /// marcas, rivales, sanciones); lo tuyo se queda (dinero, gimnasio, negocios,
  /// equipo).
  void empezarComoEntrenador(Fighter pupilo) {
    final bool primera = entrenador == null;
    entrenador ??= CarreraDeEntrenador.desde(currentFighter, year);
    final CarreraDeEntrenador e = entrenador!;
    final bool primerPupilo = e.historial.isEmpty && e.pupilo.isEmpty;
    _maybeUnlock('coach_mode', true);
    if (primera) _hito(TipoHito.entrenador, 'Te haces entrenador', detalle: 'Después de una carrera de ${currentFighter.wins}-${currentFighter.losses}.');
    _hito(TipoHito.pupilo, primerPupilo ? 'Tu primer pupilo: ${pupilo.name}' : 'Nuevo pupilo: ${pupilo.name}',
        detalle: '${pupilo.age} años, ${pupilo.wins}-${pupilo.losses}.');
    final String suPais = paisDe(pupilo);
    _globalFighters.removeWhere((x) => identical(x, pupilo) || x.name == pupilo.name);
    _leagueRosters.clear();
    companeros.remove(pupilo.name);
    _sparringsEquipo = null;
    currentFighter = pupilo;
    paisDelJugador = suPais;
    pupilo.pais = suPais;
    _reiniciarCarreraDelPeleador();
    pupilo.initSubSkills();
    e
      ..pupilo = pupilo.name
      ..pupiloDesde = year
      ..victoriasAlLlegar = pupilo.wins
      ..derrotasAlLlegar = pupilo.losses
      ..titulosAlLlegar = pupilo.titleWins
      ..confianza = pupilo.name == ahijado ? kConfianzaDelAhijado : confianzaInicialCon(e)
      ..sinPupilo = false;
    if (pupilo.name == ahijado) ahijado = null;
    empezarConPeleadorExistente();
    respetarPuestoDelJugador();
    gimnasio.remove(pupilo.name);
    asegurarPlanDelPrincipal();
    _addSocialNews(primera
        ? '${e.nombre} cuelga los guantes y se pone al otro lado: entrenará a ${pupilo.name}, '
            '${pupilo.age} años y ${pupilo.wins}-${pupilo.losses}.'
        : primerPupilo
            ? '${e.nombre} ya tiene su primer pupilo: ${pupilo.name}, ${pupilo.age} años y '
                '${pupilo.wins}-${pupilo.losses}.'
            : '${e.nombre} tiene nuevo pupilo: ${pupilo.name}, ${pupilo.age} años y ${pupilo.wins}-${pupilo.losses}.');
  }

  /// Lo que es de la carrera del peleador vuelve a empezar; lo tuyo se queda.
  void _reiniciarCarreraDelPeleador() {
    isRetired = false;
    rivalPedido = null;
    rivalMotivado = false;
    cabezaEnCasa = false;
    tiron = tironInicial(currentFighter);
    objetivos = [];
    objetivosAno = 0;
    deberes = null;
    retirementReason = '';
    retirementAge = 0;
    retirementYear = 0;
    seRetiroCampeon = false;
    ligaDelAdios = '';
    scheduledFight = null;
    assignedReferee = null;
    currentOffer = null;
    currentLeagueOffer = null;
    pendingEvent = null;
    pendingSponsorOffer = null;
    pendingRenewalOffers.clear();
    activeSponsors.clear();
    currentLeague = null;
    fightsLeftOnContract = 0;
    contractSize = 0;
    currentContractPurse = 0;
    contrato = null;
    exclusivaDe = null;
    exclusivaHasta = 0;
    rejectedFights = 0;
    promoterSatisfaction = 50;
    agentContract = null;
    pendingAgentOffer = null;
    pendingAgentRenewalOffer = null;
    agentRenewalRejected = false;
    bonusReputation = 0;
    pressRating = 30;
    rivals.clear();
    rivalryFights.clear();
    palmares.clear();
    amateurHistory.clear();
    isProfessional = true;
    injuredWeeks = 0;
    weeksSinceLastFight = 15;
    fatigue = 0;
    clearWeightCutEffects();
    fallosDePeso = 0;
    subidaObligada = false;
    recuperacionDelCorte = 0;
    vaPorElDobleCinturon = false;
    revanchaPorElTitulo = null;
    _kotsRound = -1;
    _kotsUFARisk = false;
    kotsTrophies = 0;
    suspensionMedica = 0;
    suspensionHastaAlta = false;
    motivoSuspension = '';
    reality = null;
    realityGanado = false;
    anoDelCasting = 0;
    granPrix = null;
    nacional = null;
    anoDelNacional = 0;
    victoriasBoxeo = 0;
    derrotasBoxeo = 0;
    empatesBoxeo = 0;
    ultimaLlamadaBoxeo = -9999;
    boxeadorFirmado = -1;
    victoriasKick = 0;
    derrotasKick = 0;
    empatesKick = 0;
    ultimaLlamadaKick = -9999;
    esperasDeVuelta = 0;
    vueltas = 0;
    mejorPuestoP4P = 99;
    ultimaSesionPsicologo = -99;
    victoriasEnElContrato = 0;
    alarguesPorCinturon = 0;
    _fightOfferCooldown = 0;
    _recentlyDeclinedOpponents.clear();
    cumpleMes = 1 + _rng.nextInt(12);
    cumpleSemana = 1 + _rng.nextInt(15);
  }

  /// Lo último que hay que contarle al entrenador tras una pelea (subir de
  /// nivel). La pantalla lo enseña y lo borra.
  String? avisoDelEntrenador;

  /// La pelea del pupilo, vista desde la esquina.
  void _trasPeleaDelPupilo({required bool gano, required bool empate, required String metodo,
      required bool titulo}) {
    final CarreraDeEntrenador? e = entrenador;
    if (e == null || !entrenando) return;
    final int confianzaAntes = e.confianza;
    e.trasPelea(gano: gano, empate: empate, ko: isKoMethod(metodo), titulo: titulo);
    // El carácter: un rebelde vive las rachas a lo grande; un disciplinado,
    // con calma.
    final String caracter = caracterDe(currentFighter);
    final int cambio = e.confianza - confianzaAntes;
    if (caracter == 'Rebelde') {
      e.confianza = (confianzaAntes + (cambio * 1.3).round()).clamp(0, 100);
    } else if (caracter == 'Disciplinado') {
      e.confianza = (confianzaAntes + (cambio * 0.8).round()).clamp(0, 100);
    } else if (caracter == 'Showman' && gano) {
      currentFighter.gainFollowers(5000);
    }
    if (gano && e.tiene(MetodoEntrenador.motivador)) {
      currentFighter.morale = (currentFighter.morale + 5).clamp(0, 100);
    }
    avisoDelEntrenador = _quizaSubeElEntrenador();
    if (gano && titulo && currentFighter.rank == 0 && e.campeones.add(currentFighter.name)) {
      _addSocialNews('${e.nombre} ya tiene otro campeón: ${currentFighter.name}. '
          '${e.campeones.length == 1 ? 'El primero de su carrera de entrenador.' : 'Van ${e.campeones.length}.'}');
    }
  }

  /// Cada avance: el sobreentrenamiento desgasta la confianza, y si se hunde,
  /// el pupilo se plantea irse.
  void _tickEntrenador() {
    final CarreraDeEntrenador? e = entrenador;
    if (e == null || !entrenando) return;
    if (fatigue > 80) e.confianza = (e.confianza - 1).clamp(0, 100);
    if (e.confianza >= 15 || pendingEvent != null || _eventCooldown > 0 || scheduledFight != null) return;
    final String p = currentFighter.name;
    pendingEvent = RandomEvent(
      '$p duda de ti',
      '$p no está contento: no ve los resultados y se lo ha dicho a medio gimnasio. Se habla de que busca otro '
          'entrenador.',
      'Hablar con él',
      'Dejarle ir',
      (m) {
        final CarreraDeEntrenador c = m.entrenador!;
        final int sube = (12 + (c.carisma - 55) ~/ 2).clamp(6, 30);
        c.confianza = (c.confianza + sube).clamp(0, 100);
        return 'Os sentáis una hora. Le convences de seguir: la confianza sube $sube puntos.';
      },
      (m) {
        m._cerrarEtapaDelPupilo('le dejaste ir');
        return 'Le dejas ir. Toca buscar a otro.';
      },
    );
  }

  /// Se acaba la etapa con el pupilo: queda en tu historial y toca elegir otro.
  void _cerrarEtapaDelPupilo(String fin) {
    final CarreraDeEntrenador? e = entrenador;
    if (e == null || e.sinPupilo) return;
    final f = currentFighter;
    e.historial.add(RegistroPupilo(
      nombre: f.name,
      desde: e.pupiloDesde,
      hasta: year,
      victorias: max(0, f.wins - e.victoriasAlLlegar),
      derrotas: max(0, f.losses - e.derrotasAlLlegar),
      titulos: max(0, f.titleWins - e.titulosAlLlegar),
      fin: fin,
    ));
    e.sinPupilo = true;
    if (!fin.contains('retir')) _devolverAlMundo(f);
    if (fin == 'se retiró') _quizaEntraEnTuEscuela(f);
    if (!isRetired) {
      isRetired = true;
      retirementReason = fin;
      retirementAge = f.age;
      retirementYear = year;
    }
    scheduledFight = null;
    currentOffer = null;
    currentLeagueOffer = null;
    _addSocialNews('Se acaba la etapa de ${e.nombre} con ${f.name} (${fin}).');
  }

  /// Fin de año para el entrenador: un año más, el establo mejora contigo y,
  /// si el año ha sido bueno, el premio.
  void _cierreDeAnoDelEntrenador(int ano) {
    final CarreraDeEntrenador? e = entrenador;
    if (e == null) return;
    e.edad++;
    if (e.edad >= 76 && !e.retirado) {
      e.retirado = true;
      _addSocialNews('${e.nombre} cuelga la pizarra a los ${e.edad} años.');
      _cerrarEtapaDelPupilo('tu retirada');
      return;
    }
    if (e.edad >= 72) {
      _addSocialNews('${e.nombre} cumple ${e.edad}. En el gimnasio ya se habla de quién le sucederá.');
    }
    for (final f in equipo) {
      int puntos = mejoraDelEstablo(e, f, _rng);
      while (puntos-- > 0) {
        switch (_rng.nextInt(4)) {
          case 0:
            f.striking = (f.striking + 1).clamp(1, 99);
          case 1:
            f.grappling = (f.grappling + 1).clamp(1, 99);
          case 2:
            f.cardio = (f.cardio + 1).clamp(1, 99);
          default:
            f.fightIq = (f.fightIq + 1).clamp(1, 99);
        }
      }
    }
    if (!entrenando) return;
    final List<FightRecord> delAno = currentFighter.history.where((r) => r.ano == ano).toList();
    final int v = delAno.where((r) => r.result == 'W').length;
    final int l = delAno.where((r) => r.result == 'L').length;
    final bool cinturon = delAno.any((r) => r.result == 'W' && r.porTitulo);
    if (cinturon || (v >= 3 && l == 0)) {
      e.premios.add(ano);
      palmares.add(PremioGanado(ano, 'Entrenador del año'));
      bonusReputation += 2;
      _addSocialNews('${e.nombre}, entrenador del año $ano: ${currentFighter.name} cierra el año $v-$l'
          '${cinturon ? ' y con cinturón' : ''}.');
    }
  }

  // ========================================================================
  // --- EL CAMPEONATO NACIONAL (lib/nacional.dart) ---
  // ========================================================================

  /// El campeonato de tu país en el que estás metido, si lo hay.
  CampeonatoNacional? nacional;

  /// Año del último campeonato decidido, para no invitar dos veces.
  int anoDelNacional = 0;

  /// Los campeonatos nacionales profesionales no existen (el jugador:
  /// "quítalos, en realidad eso no existe"): ya no se invita a ninguno. Solo
  /// se termina el que una partida guardada tuviera a medias.
  void _tickNacional() {
    if (nacional != null && scheduledFight?.nacional != true) {
      _addSocialNews('${currentFighter.name} se queda fuera del ${nacional!.nombre}.');
      nacional = null;
    }
  }

  void _programarPeleaNacional(Fighter rival) {
    final CampeonatoNacional? n = nacional;
    if (n == null) return;
    final fecha = _fechaDentroDe(n.fase == 0 ? 14 : 22);
    // En casa: una ciudad de tu país.
    final String? region =
        kPaisDeRegion.entries.where((e) => e.value == paisDelJugador).map((e) => e.key).firstOrNull;
    Sede sede = region == null ? Sede(paisDelJugador, paisDelJugador, husoDe(paisDelJugador)) : sedePara('', region, _rng);
    if (sede.pais != paisDelJugador) sede = Sede(paisDelJugador, paisDelJugador, husoDe(paisDelJugador));
    scheduledFight = ScheduledFight(rival, fecha.$1, fecha.$2, fecha.$3, n.fase == 0 ? 1500 : 3000, sede: sede)
      ..nacional = true;
    assignedReferee = availableReferees[_rng.nextInt(availableReferees.length)];
    _addSocialNews('${n.nombre} — ${n.nombreFase}: ${currentFighter.name} contra ${rival.name}.');
  }

  /// Una pelea del campeonato terminada: es oficial, cuenta en el récord de
  /// los dos y se cobra. Devuelve lo que ha pasado.
  String resolverPeleaNacional({
    required bool gano,
    required bool empate,
    required String metodo,
    required int asalto,
    required Fighter rival,
    EstadisticasPelea? estadisticas,
    int segundos = 0,
  }) {
    final CampeonatoNacional? n = nacional;
    final ScheduledFight? sf = scheduledFight;
    clearWeightCutEffects();
    scheduledFight = null;
    assignedReferee = null;
    weeksSinceLastFight = 0;
    final f = currentFighter;
    if (n == null) {
      advanceWeek();
      return '';
    }
    final String resultado = empate ? 'D' : (gano ? 'W' : 'L');
    f.history.insert(
        0,
        FightRecord(
          opponentName: rival.name,
          result: resultado,
          method: metodo,
          round: asalto,
          leagueName: n.nombre,
          detalle: n.nombreFase,
          ano: year,
          mes: month,
          media: f.mediaGeneral,
          porTitulo: n.fase == 1,
          stats: estadisticas,
          segundos: segundos,
        ));
    final Fighter delMundoRival = delMundo(rival.name) ?? rival;
    anotarPelea(
        delMundoRival,
        FightRecord(
          opponentName: f.name,
          result: empate ? 'D' : (gano ? 'L' : 'W'),
          method: metodo,
          round: asalto,
          leagueName: n.nombre,
          ano: year,
          mes: month,
        ));
    if (empate) {
      f.draws++;
      delMundoRival.draws++;
    } else if (gano) {
      f.wins++;
      f.winStreak++;
      if (isKoMethod(metodo)) f.kos++;
      if (metodo.toUpperCase().contains('SUB')) f.subs++;
      delMundoRival.losses++;
    } else {
      f.losses++;
      f.winStreak = 0;
      delMundoRival.wins++;
      _aplicarSecuelas(metodo);
    }
    apuntar('Bolsas', sf?.basePurse ?? 0);
    f.gainFollowers(gano ? 6000 : 1500);
    String texto;
    // Empatar en un torneo es quedarse fuera: pasa el que convence a los jueces.
    if (!gano) {
      texto = 'Caes en ${n.nombreFase.toLowerCase()} del ${n.nombre}.';
      _addSocialNews('${f.name} cae ante ${rival.name} en la ${n.nombreFase.toLowerCase()} del ${n.nombre}.');
      nacional = null;
    } else if (n.fase == 0) {
      // La otra semifinal.
      final Fighter? a = delMundo(n.otroA), b = delMundo(n.otroB);
      Fighter? finalista = a ?? b;
      if (a != null && b != null) {
        final PeleaRapida pr = pelearRapido(a, b, _rng, ano: year, mes: month);
        finalista = pr.ganaA ? a : b;
        final Fighter perdedor = pr.ganaA ? b : a;
        finalista.wins++;
        perdedor.losses++;
        if (pr.metodo == 'KO') finalista.kos++;
        if (pr.metodo == 'SUB') finalista.subs++;
        anotarPelea(finalista, FightRecord(opponentName: perdedor.name, result: 'W', method: pr.metodo, round: pr.asalto,
            leagueName: n.nombre, ano: year, mes: month));
        anotarPelea(perdedor, FightRecord(opponentName: finalista.name, result: 'L', method: pr.metodo, round: pr.asalto,
            leagueName: n.nombre, ano: year, mes: month));
      }
      if (finalista == null) {
        nacional = null;
        texto = 'Ganas la semifinal, pero el otro lado del cuadro se queda vacío: no hay final este año.';
      } else {
        n
          ..fase = 1
          ..finalista = finalista.name;
        texto = 'Pasas a la final del ${n.nombre}: te espera ${finalista.name}.';
        _programarPeleaNacional(finalista);
      }
    } else {
      final int premio = premioNacional(currentLeague?.basePurse ?? 800);
      apuntar('Premios', premio);
      bonusReputation += 4;
      pressRating = (pressRating + 4).clamp(0, 100);
      f.gainFollowers(15000);
      palmares.add(PremioGanado(year, 'Campeón de ${n.pais}'));
      texto = '¡Campeón de ${n.pais}! Cobras \$$premio de premio.';
      _addSocialNews('¡${f.name} es CAMPEÓN DE ${n.pais.toUpperCase()}! Gana a ${rival.name} en la final.');
      nacional = null;
    }
    advanceWeek();
    return texto;
  }

  // ========================================================================
  // --- EL ENTRENADOR, A FONDO: MÉTODOS, ESTABLO Y EVENTOS ---
  // ========================================================================

  /// El método [m] está aprendido y entrenas a alguien.
  bool _conMetodo(MetodoEntrenador m) => entrenando && entrenador!.tiene(m);

  /// Aprende un método con un punto libre. Devuelve lo que ha pasado.
  String aprenderMetodo(MetodoEntrenador m) {
    final CarreraDeEntrenador? e = entrenador;
    if (e == null) return '';
    if (e.tiene(m)) return 'Ya trabajas así.';
    if (e.puntosLibres <= 0) return 'Aún no tienes oficio para otro método: sube de nivel.';
    e.metodos.add(m);
    return '${nombreDelMetodo(m)}: ${descripcionDelMetodo(m).toLowerCase()}';
  }

  /// Lo que el pupilo hace caso en la pelea (1 si eres tú quien pelea).
  double get obedienciaDelPupilo => entrenando ? entrenador!.obediencia(currentFighter) : 1.0;

  /// Tras cada pelea, si has subido de nivel como entrenador, se cuenta.
  String? _quizaSubeElEntrenador() {
    final CarreraDeEntrenador? e = entrenador;
    if (e == null || e.nivel <= e.nivelAnunciado) return null;
    e.nivelAnunciado = e.nivel;
    _addSocialNews('${e.nombre} sube a nivel ${e.nivel} como entrenador: ya es ${e.rango.toLowerCase()}.');
    return 'Subes a nivel ${e.nivel} como entrenador: tienes un método nuevo que aprender en la app Equipo.';
  }

  /// Devuelve a [f] al mundo: sigue su carrera por su cuenta, en su liga.
  void _devolverAlMundo(Fighter f) {
    final League? liga = currentLeague;
    if (liga != null) f.leagueTag = etiquetaPrincipal(liga.acronym);
    if (f.rank == 0 && liga != null) {
      // El cinturón no se va con él a otro sitio: queda en su liga y la liga
      // sigue reconociéndole como campeón desde el mundo.
      leagueChampions['${liga.acronym}_${f.weightClass}']?.fighterName = f.name;
    }
    if (!_globalFighters.any((x) => identical(x, f) || x.name == f.name)) _globalFighters.add(f);
    _leagueRosters.clear();
  }

  /// Promesas que podrías fichar para tu establo.
  List<Fighter> candidatosAlEstablo({Random? rng}) {
    final CarreraDeEntrenador? e = entrenador;
    return candidatosAPupilo(
      _globalFighters,
      paisDe: paisDe,
      miPais: paisDelJugador,
      rng: rng ?? _rng,
      cuantos: 4,
      nivel: e?.nivel ?? 1,
      ojeador: e?.tiene(MetodoEntrenador.ojeador) ?? false,
      fuera: {...companeros, currentFighter.name},
    );
  }

  /// Fichas a una promesa para tu establo: entrena contigo, mejora contigo y
  /// sus cinturones son tuyos.
  String ficharParaElEstablo(Fighter f) {
    final CarreraDeEntrenador? e = entrenador;
    if (e == null) return '';
    if (esCompanero(f.name)) return '${f.name} ya entrena contigo.';
    if (companeros.length >= e.capacidadDelEstablo) {
      return 'Tu establo está lleno (${e.capacidadDelEstablo}). Deja ir a alguien o sube de nivel.';
    }
    companeros.add(f.name);
    _sparringsEquipo = null;
    _addSocialNews('${f.name} se une al establo de ${e.nombre}.');
    // Los de fuera necesitan visado deportivo (lib/realismo.dart).
    if (necesitaVisado(paisDe(f), paisDelJugador)) {
      visadoHasta[f.name] = _mesAbs + mesesDelVisado(gestor: false);
      return '${f.name} entra en tu establo. Viene de ${paisDe(f)}: hasta que llegue su visado deportivo '
          '(${mesesDelVisado(gestor: false)} meses) entrena a medias. Un gestor lo acelera.';
    }
    return '${f.name} entra en tu establo.';
  }

  /// Alguien de tu establo se va a otro gimnasio.
  String dejarIrDelEstablo(String nombre) {
    if (!companeros.remove(nombre)) return '';
    agendaDelEstablo.removeWhere((p) => p.peleador == nombre);
    gimnasio.remove(nombre);
    planesDelEstablo.remove(nombre);
    sparringInvitado.remove(nombre);
    campamentoFueraDelEstablo.remove(nombre);
    becados.remove(nombre);
    visadoHasta.remove(nombre);
    if (cruceDelEstablo?.a == nombre || cruceDelEstablo?.b == nombre) cruceDelEstablo = null;
    quimica = (quimica - 3).clamp(0, 100);
    _sparringsEquipo = null;
    _addSocialNews('$nombre deja el establo de ${entrenador?.nombre ?? currentFighter.name}.');
    return '$nombre se va. Le deseas suerte.';
  }

  /// Los eventos de la vida de un entrenador: gimnasios que te quieren, otros
  /// que quieren a tu pupilo, y veteranos que te buscan.
  void _quizaEventoDeEntrenador() {
    final CarreraDeEntrenador? e = entrenador;
    if (e == null || !entrenando || pendingEvent != null || _eventCooldown > 0) return;
    if (scheduledFight != null && weeksUntilFight() <= 6) return;
    if (_rng.nextDouble() >= 0.012) return;
    final f = currentFighter;
    final List<RandomEvent Function()> posibles = [
      // Lo que pide el pupilo, según su carácter.
      () => _peticionDelPupilo() ?? _eventoNulo(),
      // Un gimnasio de élite te quiere de entrenador jefe.
      if (playerGym == null && (currentGym?.tier.index ?? 0) < GymTier.elite.index &&
          (e.nivel >= 3 || e.campeones.isNotEmpty))
        () {
          final Gym gym = availableGyms.where((g) => g.tier.index >= GymTier.elite.index).toList()[
              _rng.nextInt(availableGyms.where((g) => g.tier.index >= GymTier.elite.index).length)];
          return RandomEvent(
            '${gym.name} te quiere',
            '${gym.name} busca entrenador jefe. Te ofrecen el puesto: mejores instalaciones, mejores sparrings '
                'y un sueldo mayor. Tu pupilo y tu establo vendrían contigo.',
            'Aceptar',
            'Quedarme donde estoy',
            (m) {
              m.currentGym = gym;
              m.entrenador!.sueldoExtra += 1500;
              m._addSocialNews('${m.entrenador!.nombre} ficha como entrenador jefe de ${gym.name}.');
              return 'Eres el entrenador jefe de ${gym.name}. +\$1500 al mes, y tu gente contigo.';
            },
            (m) => 'Te quedas. Lealtad, o comodidad.',
          );
        },
      // Un gimnasio grande tienta a tu pupilo.
      if (f.rank >= 0 && f.rank <= 15 && e.confianza < 75)
        () => RandomEvent(
              'Quieren llevarse a ${f.name}',
              'Un gimnasio famoso le ha ofrecido a ${f.name} entrenar con ellos. Te lo cuenta él: no sabe qué '
                  'hacer.',
              'Convencerle',
              'Dejarle ir',
              (m) {
                final CarreraDeEntrenador c = m.entrenador!;
                final int prob = (c.confianza + (c.carisma - 50) ~/ 2).clamp(10, 95);
                if (m._rng.nextInt(100) < prob) {
                  c.confianza = (c.confianza + 10).clamp(0, 100);
                  return 'Se queda contigo. La confianza sube.';
                }
                m._cerrarEtapaDelPupilo('se fue a otro gimnasio');
                return 'No le convences: se va. Toca buscar a otro.';
              },
              (m) {
                m._cerrarEtapaDelPupilo('le dejaste ir');
                return 'Le dejas ir con tu bendición.';
              },
            ),
      // Un veterano de nombre quiere que le entrenes (tu pupilo pasa al
      // establo, así que tiene que caber).
      if (e.nivel >= 3 && plazasLibresDelEstablo > 0)
        () {
          final List<Fighter> veteranos = [
            for (final x in _globalFighters)
              if (x.age >= 27 && x.age <= 33 && x.rank >= 1 && x.rank <= 12 && !esCompanero(x.name) &&
                  (availableLeagues.where((l) => l.acronym == ligaDeEtiqueta(x.leagueTag)).firstOrNull?.prestige ??
                          0) >=
                      48)
                x,
          ];
          final Fighter? v = veteranos.isEmpty ? null : veteranos[_rng.nextInt(veteranos.length)];
          if (v == null) return _eventoNulo();
          return RandomEvent(
            '${v.name} quiere que le entrenes',
            '${v.name} (${v.wins}-${v.losses}, #${v.rank} de ${_nombreDeLigaDe(v)}) busca un entrenador que le lleve '
                'al cinturón y te ha elegido a ti. Si aceptas, ${f.name} pasa a tu establo.',
            'Entrenarle',
            'Seguir con ${f.name.split(' ').first}',
            (m) {
              final Fighter antiguo = m.currentFighter;
              m._cerrarEtapaDelPupilo('pasó a tu establo');
              m.companeros.add(antiguo.name);
              m.empezarComoEntrenador(v);
              return 'Ahora entrenas a ${v.name}. ${antiguo.name} sigue en tu establo.';
            },
            (m) {
              m.entrenador!.confianza = (m.entrenador!.confianza + 5).clamp(0, 100);
              return 'Le dices que no. ${f.name} se entera y lo valora.';
            },
          );
        },
    ];
    if (posibles.isEmpty) return;
    final RandomEvent ev = posibles[_rng.nextInt(posibles.length)]();
    if (ev.title.isNotEmpty) pendingEvent = ev;
  }

  RandomEvent _eventoNulo() => RandomEvent('', '', '', '', (m) => '', (m) => '');

  // ========================================================================
  // --- LA CARRERA DE ENTRENADOR LIBRE, EL OJEO Y LA ESCUELA ---
  // ========================================================================

  /// Empieza una carrera de entrenador desde cero (modo libre): sin pupilo,
  /// para elegirlo a continuación. El peleador "actual" es el que fuiste, que
  /// no pelea: la carrera queda retirada hasta que llegue el pupilo.
  void empezarComoEntrenadorLibre(CarreraDeEntrenador e, {required String pais}) {
    entrenador = e..sinPupilo = true;
    paisDelJugador = pais;
    currentFighter.pais = pais;
    isRetired = true;
    retirementReason = 'Entrenador';
    retirementAge = e.edad;
    retirementYear = year;
    currentLeagueOffer = null;
    currentOffer = null;
    scheduledFight = null;
    pendingEvent = null;
    socialNewsFeed.clear();
    _maybeUnlock('coach_mode', true);
    _familiaDelEntrenador(e);
    _addSocialNews('${e.nombre} abre su etapa de entrenador. Busca su primer pupilo.');
    _hito(TipoHito.entrenador, 'Empiezas como entrenador', detalle: '${nombreDeEspecialidadDe(e)} es lo que mejor enseñas.');
  }

  /// Cuándo fue el último viaje de ojeo (año × 12 + mes) y lo que se vio.
  int ultimoOjeo = 0;
  List<String> ojeados = [];

  /// Lo que cuesta un viaje de ojeo.
  static const int kCosteDelOjeo = 3000;

  /// Meses entre un viaje y el siguiente.
  static const int kMesesEntreOjeos = 4;

  /// Cuántos meses faltan para poder ojear otra vez (0 si ya se puede).
  int get mesesParaOjear => max(0, ultimoOjeo + kMesesEntreOjeos - (year * 12 + month));

  /// Las promesas ojeadas que siguen libres y en el mundo.
  List<Fighter> get promesasOjeadas => [
        for (final n in ojeados)
          if (delMundo(n) case final Fighter f)
            if (!esCompanero(f.name) && f.name != currentFighter.name) f,
      ];

  // --- El techo de los demás se estima (lib/techo.dart) ---

  /// Lo que se ha aprendido del techo de cada uno (además del buen ojo).
  Map<String, int> conocimientoTecho = {};

  /// Lo que se sabe del techo de [f], de 0 a 100.
  int conocimientoDe(Fighter f) => (buenOjo + (conocimientoTecho[f.name] ?? 0)).clamp(0, 100);

  /// Lo que sabes de cualquiera de entrada: tu visión de pelea y el ojeador.
  int get buenOjo => conocimientoDeBase(
        vista: entrenador?.vision ?? currentFighter.fightIq,
        ojeador: entrenador?.tiene(MetodoEntrenador.ojeador) ?? false,
      );

  /// El techo de [f] tal como lo ves tú.
  TechoEstimado techoDe(Fighter f) => estimarTecho(f, conocimientoDe(f));

  void _conocer(String nombre, int cuanto) {
    conocimientoTecho[nombre] = ((conocimientoTecho[nombre] ?? 0) + cuanto).clamp(0, 100);
  }

  /// Cada mes se conoce mejor a los que tienes cerca.
  void _tickConocimiento() {
    for (final n in companeros) {
      _conocer(n, kConocerPorMesEnElEstablo);
    }
    if (entrenando) _conocer(currentFighter.name, kConocerPorMesDePupilo);
    final String? a = ahijado;
    if (a != null) _conocer(a, kConocerPorMesDeAhijado);
  }

  /// Un viaje de ojeo por los torneos amateur y las ligas pequeñas: las
  /// promesas que parecen de más techo, que la lista normal no enseña. Se
  /// elige por lo que se ve, no por lo que hay: a veces se trae un chasco.
  /// Devuelve el aviso.
  String viajeDeOjeo() {
    final CarreraDeEntrenador? e = entrenador;
    if (e == null) return '';
    if (mesesParaOjear > 0) return 'Acabas de volver de un viaje: el siguiente, en $mesesParaOjear meses.';
    if (money < kCosteDelOjeo) return 'No te llega para el viaje (\$$kCosteDelOjeo).';
    apuntar('Ojeo', -kCosteDelOjeo);
    ultimoOjeo = year * 12 + month;
    // Lo que parece cada uno: su techo, con el error de quien mira.
    final double error = 8 * (1 - buenOjo / 100);
    final Map<String, double> parece = {};
    final List<Fighter> jovenes = [
      for (final f in _globalFighters)
        if (f.age <= 22 && f.rank != 0 && !esCompanero(f.name) && f.name != currentFighter.name) f,
    ];
    for (final f in jovenes) {
      parece[f.name] = f.potentialCap + (_rng.nextDouble() * 2 - 1) * error;
    }
    jovenes.sort((a, b) => parece[b.name]!.compareTo(parece[a.name]!));
    // Cuatro de entre los doce que mejor pintan: no siempre los mismos.
    final List<Fighter> cima = jovenes.take(12).toList()..shuffle(_rng);
    ojeados = [for (final f in cima.take(4)) f.name];
    for (final n in ojeados) {
      _conocer(n, kConocerPorOjeo);
    }
    _addSocialNews('${e.nombre} viaja a ver torneos amateur. Vuelve con nombres apuntados.');
    return 'Vuelves con ${ojeados.length} nombres. Tienes el informe en la app Equipo.';
  }

  /// Un pupilo que se retira contigo puede acabar entrenando a otros: tu
  /// escuela. Cuanta más cabeza y disciplina, más probable.
  void _quizaEntraEnTuEscuela(Fighter f) {
    final CarreraDeEntrenador? e = entrenador;
    if (e == null || e.escuela.contains(f.name)) return;
    final double p = (0.25 + (f.fightIq - 60) / 100 + (f.discipline - 60) / 150).clamp(0.15, 0.8);
    if (_rng.nextDouble() >= p) return;
    e.escuela.add(f.name);
    _addSocialNews('${f.name}, que se formó con ${e.nombre}, abre su propio gimnasio como entrenador.');
    _maybeUnlock('coach_tree', e.escuela.length >= 2);
  }

  /// Lo que pediría ahora el pupilo, o null si no entrenas a nadie.
  RandomEvent? peticionDelPupiloAhora() => entrenando ? _peticionDelPupilo() : null;

  /// Lo que pide el pupilo según su carácter (lib/entrenador.dart).
  RandomEvent? _peticionDelPupilo() {
    final f = currentFighter;
    final CarreraDeEntrenador e = entrenador!;
    switch (caracterDe(f)) {
      case 'Showman':
        return RandomEvent(
          '${f.name} quiere cámaras',
          '${f.name} quiere grabar su campamento para las redes: entrenamientos, comidas, piques. Dice que '
              'así vende la pelea.',
          'Que lo graben',
          'Aquí se viene a entrenar',
          (m) {
            f.socialMediaFollowers = (f.socialMediaFollowers * 1.08).round();
            m.tiron = (m.tiron + 4).clamp(0, 100);
            m.fatigue = (m.fatigue + 6).clamp(0.0, 100.0);
            e.confianza = (e.confianza + 5).clamp(0, 100);
            return 'Las cámaras entran en el gimnasio. Más seguidores y más tirón; algo menos de descanso.';
          },
          (m) {
            e.confianza = (e.confianza - 4).clamp(0, 100);
            return 'No le gusta, pero entrena. Su confianza en ti baja un poco.';
          },
        );
      case 'Trabajador':
        if (scheduledFight != null || currentOffer != null || fightsLeftOnContract <= 0) return null;
        return RandomEvent(
          '${f.name} quiere pelear ya',
          '${f.name} lleva semanas sin pelear y se le hace largo. Te pide que llames a la promotora.',
          'Llamar a la promotora',
          'Paciencia: aún no está listo',
          (m) {
            m.weeksSinceLastFight = max(m.weeksSinceLastFight, 22 + m.recuperacionDelCorte);
            e.confianza = (e.confianza + 5).clamp(0, 100);
            f.morale = (f.morale + 4).clamp(0, 100);
            return 'La promotora toma nota: la oferta no tardará. ${f.name} lo agradece.';
          },
          (m) {
            e.confianza = (e.confianza - 3).clamp(0, 100);
            return 'Le explicas por qué. Lo entiende, a medias.';
          },
        );
      case 'Rebelde':
        return RandomEvent(
          '${f.name} quiere hacerlo a su manera',
          '${f.name} se salta tus ejercicios y entrena por su cuenta. Te dice que así se siente mejor.',
          'Dejarle',
          'Ponerse serio',
          (m) {
            e.confianza = (e.confianza + 8).clamp(0, 100);
            f.discipline = (f.discipline - 2).clamp(1, 100);
            return 'Le dejas. Se fía más de ti, pero cada vez hace menos caso a la rutina.';
          },
          (m) {
            e.confianza = (e.confianza - 6).clamp(0, 100);
            f.discipline = (f.discipline + 2).clamp(1, 100);
            return 'Bronca en el gimnasio. Entrena con más orden, pero te mira de otra manera.';
          },
        );
      default:
        return RandomEvent(
          '${f.name} quiere planificar',
          '${f.name} te pide una reunión para planificar el año: objetivos, peso y qué rivales le convienen.',
          'Sentarse con él',
          'No hace falta',
          (m) {
            e.confianza = (e.confianza + 5).clamp(0, 100);
            f.discipline = (f.discipline + 1).clamp(1, 100);
            return 'Dos horas con la pizarra. Sale sabiendo a qué juega este año.';
          },
          (m) {
            e.confianza = (e.confianza - 2).clamp(0, 100);
            return 'Le dices que vaya día a día. No le convence.';
          },
        );
    }
  }


  // ========================================================================
  // --- OBJETIVOS DE LA TEMPORADA (lib/objetivos.dart) ---
  // ========================================================================

  /// Los objetivos de este año y de qué año son.
  List<Objetivo> objetivos = [];
  int objetivosAno = 0;

  /// Cuántas peleas tenía el historial cuando se fijaron: las nuevas cuentan.
  int objetivosBaseHistorial = 0;

  /// Años con los tres objetivos cumplidos, y deberes hechos: para los logros.
  int temporadasRedondas = 0;
  int deberesHechos = 0;

  /// Lo que hay que contar tras una pelea o una sesión (objetivo cumplido,
  /// deberes hechos). La pantalla lo enseña y lo vacía.
  final List<String> avisosDeTemporada = [];

  /// El buzón (lib/buzon.dart): lo que se cuenta sin parar la partida.
  List<Correo> buzon = [];

  int get buzonSinLeer => buzon.where((c) => !c.leido).length;

  /// Un correo al buzón, el más nuevo arriba. No repite el último.
  void alBuzon(String de, String texto, {String tipo = 'aviso'}) {
    if (buzon.isNotEmpty && buzon.first.texto == texto) return;
    buzon.insert(0, Correo(de: de, texto: texto, tipo: tipo, ano: year, mes: month, dia: week * 2));
    if (buzon.length > kTopeDelBuzon) buzon.removeRange(kTopeDelBuzon, buzon.length);
  }

  void leerElBuzon() {
    for (final c in buzon) {
      c.leido = true;
    }
  }

  /// Lo que llevas de temporada.
  MarcadorDeTemporada get marcadorDeTemporada {
    final f = currentFighter;
    final int nuevas = (f.history.length - objetivosBaseHistorial).clamp(0, f.history.length);
    int v = 0, l = 0, p = 0, fin = 0, t = 0;
    for (final r in f.history.take(nuevas)) {
      if (r.ano != objetivosAno || r.result == 'NC') continue;
      p++;
      if (r.result == 'W') {
        v++;
        if (isKoMethod(r.method) || r.method.toUpperCase().contains('SUB')) fin++;
        if (r.porTitulo) t++;
      } else if (r.result == 'L') {
        l++;
      }
    }
    return MarcadorDeTemporada(
      victorias: v,
      derrotas: l,
      peleas: p,
      finalizaciones: fin,
      titulosGanados: t,
      rango: f.rank,
      seguidores: f.socialMediaFollowers,
      prestigio: currentLeague?.prestige ?? 0,
    );
  }

  /// Quien se marca los objetivos: tu equipo, o tu pupilo si le entrenas.
  String get quienSeMarcaLosObjetivos => entrenando ? currentFighter.name : 'Tu equipo';

  /// Fija los objetivos del año si aún no los hay (profesional y en activo).
  void _asegurarObjetivos() {
    if (!isProfessional || isRetired || currentLeague == null) return;
    if (objetivosAno == year && objetivos.isNotEmpty) return;
    objetivosAno = year;
    objetivosBaseHistorial = currentFighter.history.length;
    final int maxPrestigio = availableLeagues.map((l) => l.prestige).reduce(max);
    objetivos = objetivosPara(marcadorDeTemporada,
        mes: month, ligaMaxima: (currentLeague?.prestige ?? 0) >= maxPrestigio, rng: _rng);
  }

  /// Mira si se ha cumplido alguno; al cerrar el año ([finDeAno]), los que
  /// quedan abiertos se dan por fallados.
  void _revisarObjetivos({bool finDeAno = false}) {
    if (objetivos.isEmpty) return;
    final MarcadorDeTemporada m = marcadorDeTemporada;
    final CarreraDeEntrenador? coach = entrenando ? entrenador : null;
    for (final o in objetivos) {
      if (!o.abierto) continue;
      if (cumpleObjetivo(o, m, finDeAno: finDeAno)) {
        o.cumplido = true;
        final int premio = premioDelObjetivo(o.tipo, currentLeague?.basePurse ?? 2000);
        apuntar('Objetivos', premio);
        bonusReputation += reputacionDelObjetivo(o.tipo);
        currentFighter.morale = (currentFighter.morale + 5).clamp(0, 100);
        if (coach != null) {
          coach.objetivosCumplidos++;
          coach.confianza = (coach.confianza + 6).clamp(0, 100);
        }
        avisosDeTemporada.add(coach != null
            ? 'Objetivo de ${currentFighter.name} cumplido: ${textoDelObjetivo(o).toLowerCase()}. '
                '+\$$premio y su confianza en ti sube.'
            : 'Objetivo cumplido: ${textoDelObjetivo(o).toLowerCase()}. +\$$premio y reputación.');
      } else if (finDeAno || objetivoImposible(o, m)) {
        o.fallado = true;
        currentFighter.morale = (currentFighter.morale - 3).clamp(0, 100);
        if (coach != null) coach.confianza = (coach.confianza - 4).clamp(0, 100);
      }
    }
  }

  /// El cierre del año: lo que quedó y lo que no.
  void _cerrarTemporada(int ano) {
    if (objetivos.isEmpty || objetivosAno != ano) return;
    _revisarObjetivos(finDeAno: true);
    final int hechos = objetivos.where((o) => o.cumplido).length;
    if (hechos == objetivos.length) {
      temporadasRedondas++;
      _hito(TipoHito.temporada, 'Temporada redonda', detalle: 'Los ${objetivos.length} objetivos de $ano, cumplidos.');
    }
    _addSocialNews(hechos == objetivos.length
        ? '${currentFighter.name} cierra $ano con todos sus objetivos cumplidos.'
        : '${currentFighter.name} cierra $ano con $hechos de ${objetivos.length} objetivos cumplidos.');
    _maybeUnlock('season_perfect', temporadasRedondas > 0);
    objetivos = [];
  }

  /// Lo de cada semana: objetivos al día y deberes que caducan.
  void _tickTemporada() {
    if (scheduledFight == null) campamentoFuera = null;
    _quizaGalaBenefica();
    _asegurarObjetivos();
    _revisarObjetivos();
    _quizaLeyenda();
    final Deberes? d = deberes;
    if (d != null) {
      d.quedan--;
      if (d.quedan <= 0) {
        deberes = null;
        _addMoment('Los deberes de la última pelea (${d.foco}) se quedan sin hacer.');
      }
    }
  }

  // ========================================================================
  // --- LA PUESTA A PUNTO (lib/llegada.dart) ---
  // ========================================================================

  /// Cómo llegarías a la pelea si fuera hoy, por la fatiga.
  Llegada get llegadaALaPelea => llegadaPorFatiga(fatigue);

  /// Lo que pesa la llegada en la forma de la noche.
  double get castigoPorLlegada =>
      castigoDeLlegada(llegadaALaPelea, preparacionFisica: _conMetodo(MetodoEntrenador.preparacionFisica));

  // ========================================================================
  // --- RÉCORDS DE LA PROMOTORA (lib/records.dart) ---
  // ========================================================================

  /// Quién tiene cada récord de cada liga ("UFA|0" → nombre; '' si nadie).
  Map<String, String> poseedoresDeRecords = {};

  /// Récords que has batido en tu carrera.
  int recordsBatidos = 0;

  /// Los que pelean en [l], tú incluido si estás en ella.
  List<Fighter> plantelDe(League l) => [
        for (final f in _globalFighters)
          if (ligaDeEtiqueta(f.leagueTag) == l.acronym) f,
        if (currentLeague?.acronym == l.acronym && !_globalFighters.contains(currentFighter)) currentFighter,
      ];

  /// Los récords de [l] ahora mismo.
  List<RecordDeLiga> recordsDeLiga(League l) => recordsDe(plantelDe(l), actual: {
        for (final t in TipoRecord.values)
          if (poseedoresDeRecords['${l.acronym}|${t.index}'] != null)
            t: poseedoresDeRecords['${l.acronym}|${t.index}']!,
      });

  /// Mira si has batido algún récord de tu liga. La primera vez que se mira
  /// una liga solo se apunta quién los tiene: no es noticia.
  void _revisarRecords() {
    final League? l = currentLeague;
    if (l == null || !isProfessional) return;
    final bool primeraVez = !poseedoresDeRecords.keys.any((k) => k.startsWith('${l.acronym}|'));
    for (final r in recordsDeLiga(l)) {
      final String clave = '${l.acronym}|${r.tipo.index}';
      final String antes = poseedoresDeRecords[clave] ?? '';
      final String ahora = r.quien?.name ?? '';
      poseedoresDeRecords[clave] = ahora;
      if (primeraVez || ahora == antes || ahora != currentFighter.name) continue;
      recordsBatidos++;
      bonusReputation += 3;
      currentFighter.morale = (currentFighter.morale + 4).clamp(0, 100);
      if (entrenando) entrenador!.confianza = (entrenador!.confianza + 3).clamp(0, 100);
      final String que = nombreDelRecord(r.tipo).toLowerCase();
      _addSocialNews(antes.isEmpty
          ? '${currentFighter.name} marca el récord de ${l.siglas}: ${r.valor}, $que.'
          : '${currentFighter.name} supera a $antes y tiene el récord de ${l.siglas}: ${r.valor}, $que.');
      alBuzon('Récords de ${l.siglas}', 'Récord de ${l.siglas}: $que (${r.valor}). Más reputación.', tipo: 'record');
      _hito(TipoHito.record, 'Récord de ${l.siglas}', detalle: '${nombreDelRecord(r.tipo)}: ${r.valor}.');
    }
    _maybeUnlock('record_breaker', recordsBatidos > 0);
  }

  // ========================================================================
  // --- MAESTROS Y APRENDICES (lib/mentores.dart) ---
  // ========================================================================

  /// La promesa que has tomado bajo tu ala, o null.
  String? ahijado;

  /// Tu ahijado en el mundo, si sigue en activo.
  Fighter? get ahijadoDelMundo => ahijado == null ? null : delMundo(ahijado!);

  /// Chavales de tu gimnasio que podrías apadrinar ahora.
  List<Fighter> get candidatosAAhijadoAhora =>
      ahijado == null && isProfessional && puedeApadrinar(currentFighter) ? candidatosAAhijado(equipo) : [];

  /// Tomas a [f] bajo tu ala.
  String apadrinar(Fighter f) {
    if (ahijado != null) return 'Ya tienes un ahijado.';
    if (!puedeApadrinar(currentFighter)) return 'Aún no tienes galones para apadrinar a nadie.';
    ahijado = f.name;
    _addSocialNews('${currentFighter.name} apadrina a ${f.name}, ${f.age} años: "Me recuerda a mí cuando empezaba".');
    return '${f.name} es tu ahijado. Mejorará contigo cada mes y, el día que cuelgues los guantes, querrá que '
        'le entrenes.';
  }

  /// Dejas de apadrinarle.
  String dejarDeApadrinar() {
    final String? a = ahijado;
    if (a == null) return '';
    ahijado = null;
    return 'Dejas de apadrinar a $a.';
  }

  /// Cada mes: el ahijado aprende de ti. Si se ha retirado, se acabó.
  void _tickAhijado() {
    if (ahijado == null) return;
    final Fighter? a = ahijadoDelMundo;
    if (a == null) {
      _addMoment('Tu ahijado $ahijado ya no pelea. Lo que le enseñaste se queda.');
      ahijado = null;
      return;
    }
    final String? subio = mejorarAhijado(a, _rng);
    if (subio != null && _rng.nextInt(3) == 0) {
      _addMoment('${a.name} mejora su $subio entrenando contigo.');
    }
  }

  /// Las peleas de tu ahijado en el mundo.
  void _peleaDelAhijado(Fighter ganador, Fighter perdedor, League liga, {required bool titulo}) {
    final String? a = ahijado;
    if (a == null || (ganador.name != a && perdedor.name != a)) return;
    final bool gana = ganador.name == a;
    if (gana && titulo) {
      bonusReputation += 4;
      currentFighter.morale = (currentFighter.morale + 6).clamp(0, 100);
      _addSocialNews('$a, el ahijado de ${currentFighter.name}, es campeón de ${liga.name}. '
          '"Esto también es mío", dice su padrino.');
      return;
    }
    currentFighter.morale = (currentFighter.morale + (gana ? 2 : -1)).clamp(0, 100);
    _addMoment(gana
        ? 'Tu ahijado $a gana en ${liga.siglas}. Le escribes nada más acabar.'
        : 'Tu ahijado $a pierde en ${liga.siglas}. Mañana lo veis juntos en vídeo.');
  }

  /// Una leyenda retirada pasa por el gimnasio y ofrece una semana de trabajo.
  void _quizaLeyenda() {
    if (!isProfessional || isRetired || pendingEvent != null || _eventCooldown > 0) return;
    if (leyendasRetiradas.isEmpty || currentLeague == null) return;
    if (_rng.nextDouble() >= 0.006) return;
    final List<LeyendaRetirada> recientes = leyendasRetiradas.take(40).toList();
    leyendaDeVisita(recientes[_rng.nextInt(recientes.length)]);
  }

  /// [l] pasa por el gimnasio y ofrece su semana: deja la decisión puesta.
  void leyendaDeVisita(LeyendaRetirada l) {
    if (currentLeague == null) return;
    final String cat = especialidadDeLeyenda(l.nombre);
    final int precio = precioDeLaClinica(fueCampeon: l.fueCampeon, bolsaDeTuLiga: currentLeague!.basePurse);
    final String quien = entrenando ? 'a ${currentFighter.name}' : 'te';
    pendingEvent = RandomEvent(
      '${l.nombre} pasa por el gimnasio',
      '${l.nombre} (${l.record}${l.fueCampeon ? ', ex campeón' : ''}${l.liga.isEmpty ? '' : ' de ${l.liga}'}) '
          'está de visita y ofrece una semana de trabajo de ${nombreDeEspecialidad(cat)}. Por \$$precio $quien '
          'enseña lo que sabe.',
      'Pagar \$$precio',
      'No, gracias',
      (m) => m._clinicaConLeyenda(l, cat, precio),
      (m) => 'Le das las gracias. ${l.nombre} se va a otro gimnasio.',
    );
  }

  String _clinicaConLeyenda(LeyendaRetirada l, String cat, int precio) {
    if (money < precio) return 'No te llega para pagarle. Otra vez será.';
    apuntar('Clínica con ${l.nombre}', -precio);
    final f = currentFighter;
    f.initSubSkills();
    final List<String> claves = List.of(kSubSkillsByCategory[cat] ?? const [])..shuffle(_rng);
    final List<String> subidas = [];
    for (final k in claves.take(2)) {
      final int v = f.subSkills[k] ?? 60;
      final int mas = mejoraDeLaClinica(v, f.potentialCap);
      if (mas > 0) {
        f.subSkills[k] = (v + mas).clamp(1, 100);
        subidas.add('${kSubSkillNames[k] ?? k} +$mas');
      }
    }
    f.syncStatsFromSubSkills();
    f.morale = (f.morale + 5).clamp(0, 100);
    final CarreraDeEntrenador? e = entrenando ? entrenador : null;
    if (e != null) {
      e.vision = (e.vision + 1).clamp(1, 99);
      e.confianza = (e.confianza + 2).clamp(0, 100);
    }
    _addSocialNews('${l.nombre} pasa una semana entrenando a ${f.name}.');
    return subidas.isEmpty
        ? 'Una semana con ${l.nombre}. Ya estás en tu techo, pero la cabeza sale reforzada.'
        : 'Una semana con ${l.nombre}: ${subidas.join(', ')}.${e != null ? ' Y tú aprendes a mirar mejor.' : ''}';
  }

  // ========================================================================
  // --- NOTA DE LA ACTUACIÓN Y TIRÓN (lib/actuacion.dart) ---
  // ========================================================================

  /// Lo que el público quiere verte, de 0 a 100.
  int tiron = 20;

  /// La media de tus notas, o null si aún no hay ninguna.
  double? get notaMedia {
    final List<double> n = [for (final r in currentFighter.history) if (r.nota > 0) r.nota];
    return n.isEmpty ? null : n.reduce((a, b) => a + b) / n.length;
  }

  /// Tu mejor nota.
  double get mejorNota => currentFighter.history.fold(0.0, (a, r) => r.nota > a ? r.nota : a);

  /// Califica la pelea que acaba de terminar contra [rival]: la anota en el
  /// historial, mueve el tirón y cobra la taquilla. [bolsa]: la bolsa base;
  /// [cuentaParaTiron]: no en el amateur ni en las exhibiciones.
  ({NotaDeActuacion nota, int tironAntes, int taquilla}) calificarPelea({
    required String resultado,
    required String metodo,
    required int asalto,
    required int maxAsaltos,
    required String rival,
    EstadisticasPelea? stats,
    bool tituloGanado = false,
    bool cuentaParaTiron = true,
    int bolsa = 0,
    PosicionEnCartel posicion = PosicionEnCartel.principal,
    int? expertosConmigo,
    int expertosTotal = 7,
  }) {
    final NotaDeActuacion n =
        notaDeActuacion(resultado: resultado, metodo: metodo, asalto: asalto, maxAsaltos: maxAsaltos, stats: stats);
    final f = currentFighter;
    if (f.history.isNotEmpty && f.history.first.opponentName == rival && f.history.first.nota == 0) {
      f.history.first.nota = n.nota;
    }
    final int antes = tiron;
    int taquilla = 0;
    if (cuentaParaTiron && resultado != 'NC') {
      taquilla = taquillaPorTiron(bolsa: bolsa, tiron: tiron, prestigio: currentLeague?.prestige ?? 0);
      if (taquilla > 0) apuntar('Taquilla', taquilla);
      final bool finalizo = isKoMethod(metodo) || metodo.toUpperCase().contains('SUB');
      final int cambio =
          cambioDeTiron(nota: n.nota, resultado: resultado, finalizo: finalizo, tituloGanado: tituloGanado);
      // Más arriba en el cartel, más ojos: lo bueno y lo malo se nota más.
      final double peso = cambio > 0 ? tironPorPosicion(posicion) : (posicion == PosicionEnCartel.estelar ? 1.2 : 1.0);
      tiron = (tiron + (cambio * peso).round()).clamp(0, 100);
      if (n.nota >= 9) _addSocialNews('Actuación de época de ${f.name}: la prensa le pone un ${n.nota}.');
      if (entrenando && n.nota >= 8) entrenador!.confianza = (entrenador!.confianza + 2).clamp(0, 100);
    }
    rivalMotivado = false;
    cabezaEnCasa = false;
    campamentoFuera = null;
    // Lo que dijeron los expertos (lib/pronostico.dart).
    final int? conmigo = expertosConmigo;
    if (conmigo != null && (resultado == 'W' || resultado == 'L') && cuentaParaTiron) {
      final bool gano = resultado == 'W';
      _addSocialNews('${currentFighter.name} contra $rival: '
          '${titularDeLosExpertos(conmigo: conmigo, total: expertosTotal, gano: gano).toLowerCase()}');
      if (gano && conmigo <= expertosTotal ~/ 3) {
        tiron = (tiron + 2).clamp(0, 100);
        alBuzon('Los expertos', titularDeLosExpertos(conmigo: conmigo, total: expertosTotal, gano: true), tipo: 'expertos');
      }
    }
    if (resultado != 'NC' && !entrenando && vida.conPareja) {
      _mensajeVariado(vida.pareja,
          () => mensajeDePareja(_rng, gano: resultado == 'W', ko: resultado == 'L' && isKoMethod(metodo), hijos: vida.hijos));
    }
    if (entrenando && cuentaParaTiron && (resultado == 'W' || resultado == 'L')) {
      _dueloDeEntrenadores(rival, resultado);
    }
    if (cuentaParaTiron && resultado == 'W') {
      _quizaPeleadorDelMes(n.nota);
      _quizaSeRetiraElRival(rival, metodo);
    }
    if (cuentaParaTiron && (resultado == 'W' || resultado == 'L') && pendingEvent == null) {
      pendingEvent = _nocheDespues(resultado == 'W');
    }
    if (resultado != 'NC') {
      _trasLaPeleaMensajesEHitos(
          rival: rival,
          resultado: resultado,
          metodo: metodo,
          nota: n,
          tituloGanado: tituloGanado,
          cuentaParaTiron: cuentaParaTiron);
    }
    _maybeUnlock('perfect_ten', n.nota >= 9.5);
    _maybeUnlock('box_office', tiron >= 85);
    return (nota: n, tironAntes: antes, taquilla: taquilla);
  }

  /// Cada mes parado, el público se olvida un poco.
  void _tickTiron() {
    if (weeksSinceLastFight > 16 && tiron > 5) tiron -= 2;
  }

  // ========================================================================
  // --- MENSAJES, TU HISTORIA Y LA CARTELERA ---
  // ========================================================================

  /// Los mensajes del móvil (lib/mensajes.dart), el más reciente primero.
  List<Mensaje> mensajes = [];

  /// Tu historia (lib/hitos.dart), en orden.
  List<Hito> hitos = [];

  // --- EL DESARROLLO (lib/desarrollo.dart) ---

  /// Cómo estaba el peleador al empezar cada mes.
  List<FotoDelMes> fotosDelMes = [];

  /// Las fotos del peleador de ahora, de la más vieja a la más nueva.
  List<FotoDelMes> get fotosDelPeleador => fotosDe(fotosDelMes, currentFighter);

  /// Lo que ha cambiado cada valor en los últimos [meses] meses, o null si
  /// aún no hay foto de entonces.
  Map<String, int>? cambiosEnLosUltimos(int meses) {
    final FotoDelMes? f = fotoDeHace(fotosDelPeleador, ano: year, mes: month, meses: meses);
    return f == null ? null : cambiosDesde(f, currentFighter);
  }

  /// La etapa de la carrera del peleador de ahora.
  EtapaDeCarrera get etapaDeLaCarrera =>
      etapaDe(currentFighter.age, currentFighter.edadDelDeclive(retraso: opciones.anosDeGracia));

  int get mensajesSinLeer => mensajes.where((x) => !x.leido && !chatsBloqueados.contains(x.chat)).length;

  /// Lo que recuerda el variador: las últimas frases de cada banco, para no
  /// repetirlas (mensajes y prensa). Va en la partida.
  Map<String, List<int>> frasesRecientes = {};
  Variador get variador => Variador(frasesRecientes, _rng);

  /// Los chats bloqueados y silenciados.
  Set<String> chatsBloqueados = {};
  Set<String> chatsSilenciados = {};

  /// Tu amigo de siempre (sale una vez y se queda).
  String amigoDeSiempre = '';

  /// Las últimas charlas de entre semana, para no repetir la misma.
  List<String> charlasRecientes = [];

  /// La pelea de la que ya se escribió en su semana.
  String semanaDePeleaAvisada = '';

  static const int kMensajesGuardados = 240;

  void _guardarMensaje(Mensaje x) {
    if (chatsBloqueados.contains(x.chat)) return;
    // Lo que quedó sin contestar en ese chat se pasa: se contesta a lo último.
    for (final y in mensajes) {
      if (y.chat == x.chat && y.pendiente) y.elegida = -1;
    }
    mensajes.insert(0, x);
    if (mensajes.length > kMensajesGuardados) mensajes.removeRange(kMensajesGuardados, mensajes.length);
  }

  /// La hora a la que llega un mensaje: después del último de ese chat si es
  /// del mismo día; si no, a una hora que tenga sentido ([desde] y [hasta], en
  /// horas).
  int _horaDelMensaje(String chat, {int desde = 9, int hasta = 22}) {
    final Mensaje? ultimo = mensajes.where((x) => x.chat == chat).firstOrNull;
    if (ultimo != null && ultimo.ano == year && ultimo.mes == month && ultimo.dia == _diaDelMes) {
      return min(1439, ultimo.hora + 1 + _rng.nextInt(9));
    }
    final int ini = desde * 60, fin = max(desde * 60 + 1, hasta * 60);
    return ini + _rng.nextInt(fin - ini);
  }

  void _mensaje(String de, String texto) =>
      _guardarMensaje(Mensaje(de: de, texto: texto, ano: year, mes: month, dia: _diaDelMes, hora: _horaDelMensaje(de)));

  /// Como [_mensaje], pero sin repetir lo último que dijo esa persona.
  void _mensajeVariado(String de, String Function() frase) {
    final String? ultimo = mensajes.where((x) => x.de == de).firstOrNull?.texto;
    String texto = frase();
    for (int i = 0; i < 5 && texto == ultimo; i++) {
      texto = frase();
    }
    _mensaje(de, texto);
  }

  /// Escribe lo que dice un [Envio], con sus respuestas.
  void _enviar(Envio e, {int desde = 9, int hasta = 22}) {
    final Variador v = variador;
    _guardarMensaje(Mensaje(
      de: e.de,
      chat: e.chat,
      partes: [for (final p in e.partes) if (p.isNotEmpty) p],
      ano: year,
      mes: month,
      dia: _diaDelMes,
      hora: _horaDelMensaje(e.chat, desde: desde, hasta: hasta),
      tipo: e.tipo,
      opciones: e.opciones.isEmpty ? null : opcionesDe(v, e.opciones, objetivo: e.objetivo),
    ));
  }

  /// Marca como leída la conversación [chat].
  void leerConversacion(String chat) {
    for (final x in mensajes) {
      if (x.chat == chat) x.leido = true;
    }
  }

  /// Contestas a [x] con su opción [i]: tu mensaje, su efecto y lo que te
  /// responden. Devuelve la contestación (o null si no contestan).
  Mensaje? responderMensaje(Mensaje x, int i) {
    if (x.elegida != null || i < 0 || i >= x.opciones.length) return null;
    x.elegida = i;
    x.leido = true;
    final Respuesta r = x.opciones[i];
    if (r.efecto.contains('!bloquear')) {
      chatsBloqueados.add(x.chat);
      return null;
    }
    if (r.efecto.contains('!visto')) {
      if (x.tipo == TipoDeChat.grupo || x.tipo == TipoDeChat.familia && x.chat == kGrupoFamilia) {
        chatsSilenciados.add(x.chat);
      }
      return null;
    }
    final int hora = min(1439, x.hora + 1 + _rng.nextInt(12));
    mensajes.insert(0, Mensaje(
        de: kYo, chat: x.chat, partes: [r.texto], ano: x.ano, mes: x.mes, dia: x.dia, hora: hora, leido: true, mio: true, tipo: x.tipo));
    _efectoDeRespuesta(r);
    if (r.contestacion.isEmpty) return null;
    // En un grupo contesta alguien que ya había escrito en él.
    String quien = x.de;
    if (x.chat != x.de) {
      final List<String> miembros = {for (final y in mensajes) if (y.chat == x.chat && !y.mio) y.de}.toList();
      if (miembros.isNotEmpty) quien = miembros[_rng.nextInt(miembros.length)];
    }
    final Mensaje respuesta = Mensaje(
      de: quien,
      chat: x.chat,
      partes: [frase(variador, r.contestacion, [currentFighter.name.split(' ').first])],
      ano: x.ano,
      mes: x.mes,
      dia: x.dia,
      hora: min(1439, hora + 1 + _rng.nextInt(5)),
      leido: true,
      tipo: x.tipo,
    );
    mensajes.insert(0, respuesta);
    return respuesta;
  }

  /// Lo que cambia en la partida con una respuesta.
  void _efectoDeRespuesta(Respuesta r) {
    final Fighter yo = currentFighter;
    final EstadoEnElGimnasio? suyo =
        r.objetivo.isNotEmpty && r.objetivo != yo.name && esCompanero(r.objetivo) ? estadoEnElGimnasio(r.objetivo) : null;
    for (final parte in r.efecto.split(',')) {
      final List<String> kv = parte.split(':');
      if (kv.length != 2) continue;
      if (kv[0] == '!exclusiva') {
        _exclusiva(kv[1]);
        continue;
      }
      final double n = double.tryParse(kv[1]) ?? 0;
      switch (kv[0]) {
        case 'dudas':
          yo.dudas = (yo.dudas + n.round()).clamp(0, 100);
        case 'fatiga':
          if (suyo != null) {
            suyo.fatiga = (suyo.fatiga + n).clamp(0, 100).toDouble();
          } else {
            fatigue = (fatigue + n).clamp(0, 100).toDouble();
          }
        case 'animo':
          if (suyo != null) {
            suyo.animo = (suyo.animo + n.round()).clamp(0, 100);
          } else {
            yo.dudas = (yo.dudas - (n / 2).round()).clamp(0, 100);
          }
        case 'tiron':
          tiron = (tiron + n.round()).clamp(0, 100);
        case 'rep':
          bonusReputation += n.round();
        case 'prensa':
          pressRating = (pressRating + n.round()).clamp(0, 100);
        case 'dinero':
          apuntar(n < 0 ? 'Gastos personales' : 'Otros ingresos', n.round());
        case 'seguidores':
          yo.socialMediaFollowers = (yo.socialMediaFollowers * (1 + n / 100)).round();
        case 'tension':
          vida.tension = (vida.tension + n.round()).clamp(0, 100);
      }
    }
  }

  /// Lo que dijiste al periodista sale publicado.
  void _exclusiva(String tono) {
    final String yo = currentFighter.name;
    final Variador v = variador;
    final String clave = tono == 'titulo' ? 'exclusiva.titulo' : 'exclusiva.calma';
    if ((kBancoPrensa[clave] ?? const []).isEmpty) return;
    _publicar(Noticia(
      numero: ++contadorNoticias,
      medio: 'ultimahora',
      firma: kInsider.nombre,
      tipo: 'exclusiva',
      importancia: 2,
      antetitulo: 'EXCLUSIVA',
      quien: [yo],
      titular: fraseDeBanco(v, kBancoPrensa, kBancoPrensaHuecos, clave, [yo]),
      dia: _diaDelMes,
      mes: month,
      ano: year,
    ));
  }

  /// Los mensajes de cada semana: la semana de pelea y la vida, que sigue.
  void _mensajesDeLaSemana() {
    if (isRetired && !entrenando) return;
    final Variador v = variador;
    final List<String> companeros = [for (final f in equipo) f.name];
    // La semana de la pelea: tu entrenador y el vestuario.
    final ScheduledFight? s = scheduledFight;
    if (!entrenando && s != null && weeksUntilFight() <= 1) {
      final String clave = '${s.opponent.name}-${s.targetYear}-${s.targetMonth}';
      if (semanaDePeleaAvisada != clave) {
        semanaDePeleaAvisada = clave;
        _enviar(entrenadorSemanaDePelea(v));
        for (final e in vestuarioSemanaDePelea(v, companeros: companeros)) {
          _enviar(e);
        }
        return;
      }
    }
    if (_rng.nextDouble() > 0.2) return;
    if (entrenando) {
      final List<Fighter> suyos = [currentFighter, ...equipo];
      if (_rng.nextBool() && suyos.isNotEmpty) {
        final Fighter f = suyos[_rng.nextInt(suyos.length)];
        final Fighter? arriba = getLeagueRanking(currentLeague ?? availableLeagues.first)
            .where((x) => x.rank >= 1 && x.rank <= 10 && x.name != f.name)
            .firstOrNull;
        _enviar(pupiloEntreSemana(v, pupilo: f.name, rivalPosible: arriba?.name ?? 'el campeón'));
      } else {
        _enviar(establoEntreSemana(v, peleadores: [for (final f in suyos) f.name]));
      }
      return;
    }
    if (amigoDeSiempre.isEmpty) amigoDeSiempre = frase(v, 'amigo.nombres');
    final List<Charla> posibles = [
      Charla.amigo,
      Charla.fan,
      Charla.vestuario,
      Charla.mama,
      Charla.papa,
      Charla.sparring,
      if (s != null) Charla.primo,
      if (currentFighter.socialMediaFollowers > 20000) Charla.hater,
      if (pressRating >= 35) Charla.periodista,
      if (vida.conPareja) Charla.pareja,
    ]..removeWhere((c) => charlasRecientes.contains(c.name));
    if (posibles.isEmpty) return;
    final Charla c = posibles[_rng.nextInt(posibles.length)];
    charlasRecientes = [...charlasRecientes, c.name];
    if (charlasRecientes.length > 4) charlasRecientes = charlasRecientes.sublist(charlasRecientes.length - 4);
    for (final e in charla(v, c, yo: currentFighter.name, amigo: amigoDeSiempre, pareja: vida.pareja, companeros: companeros)) {
      _enviar(e);
    }
  }

  void _hito(TipoHito tipo, String titulo, {String detalle = ''}) {
    hitos.add(Hito(ano: year, mes: month, tipo: tipo, titulo: titulo, detalle: detalle));
  }

  // ── EL GOLPE DE FIRMA (lib/firma.dart) ──────────────────────────────

  /// Apunta con qué acabó tu pelea. Con el tercer final con la misma arma la
  /// prensa le pone nombre y pasa a ser tu golpe de firma; si ya lo es, se
  /// vuelve a hablar de él. Devuelve el aviso, si lo hay.
  String? apuntarFinal(ArmaDeFinal? arma) {
    if (arma == null) return null;
    final Fighter f = currentFighter;
    final ArmaDeFinal? delEntrenador = entrenando ? armaPorNombre(entrenador?.firma) : null;
    final ArmaDeFinal? nueva =
        apuntarFinalCon(f, arma, umbral: delEntrenador == arma ? finalesParaFirma - 1 : finalesParaFirma);
    if (nueva == null) {
      // Ya la tenía y vuelve a acabar con ella: se nota en el público.
      if (firmaDe(f) == arma) {
        tiron = (tiron + 1).clamp(0, 100);
        if (_rng.nextInt(100) < 60) _addSocialNews('${f.name} lo vuelve a hacer: ${arma.conArticulo}.');
      }
      return null;
    }
    tiron = (tiron + 2).clamp(0, 100);
    bonusReputation += 2;
    _addSocialNews('${f.name} ya tiene golpe de firma: ${nueva.conArticulo}. Tercera pelea que acaba así.');
    _hito(TipoHito.finalizacion, 'Golpe de firma: ${nueva.nombre}', detalle: 'La prensa ya le pone nombre.');
    if (entrenando) {
      _mensaje(f.name, 'Coach, ya me conocen por ${nueva.conArticulo}. Eso lo hemos trabajado juntos.');
    } else {
      _mensaje(kTuEntrenador,
          'Lo de ${nueva.conArticulo} ya tiene nombre en la prensa. No lo pierdas, pero que no sea lo único: ahora te lo van a estudiar.');
    }
    return 'Golpe de firma: ${nueva.nombre}. Acaba más peleas y rinde algo más, pero los rivales ya lo llevan en el informe.';
  }

  // ── NOVEDADES DE LA BASE (lib/novedades_base.dart) ────────────────────

  /// Las novedades de la base ya aplicadas a esta partida.
  Set<String> novedadesAplicadas = {};

  /// Una partida nueva ya nace con la base al día.
  void marcarNovedadesAlDia() => novedadesAplicadas.addAll(kNovedadesDeLaBase.map((n) => n.clave));

  /// Lleva al mundo de una partida guardada las altas y mudanzas de la base
  /// que aún no tiene. Devuelve cuántos cambios hizo.
  int aplicarNovedadesDeLaBase() {
    final List<NovedadDeLaBase> pendientes =
        kNovedadesDeLaBase.where((n) => !novedadesAplicadas.contains(n.clave)).toList();
    if (pendientes.isEmpty) return 0;
    String id(Fighter f) => f.nombreOriginal ?? f.name;
    final List<Fighter> base = generateDatabase();
    int cambios = 0;
    for (final n in pendientes) {
      final Set<String> enElMundo = {for (final f in _globalFighters) id(f), currentFighter.name};
      for (final alta in n.altas) {
        if (enElMundo.contains(alta)) continue;
        final Fighter? f = base.where((x) => id(x) == alta).firstOrNull;
        if (f == null || f.name == currentFighter.name) continue;
        _globalFighters.add(f);
        cambios++;
      }
      for (final e in n.mudanzas.entries) {
        final Fighter? f = _globalFighters.where((x) => id(x) == e.key).firstOrNull;
        if (f == null || f.name == currentFighter.name) continue;
        if (ligaDeEtiqueta(f.leagueTag) == e.value) continue;
        f
          ..leagueTag = etiquetaPrincipal(e.value)
          ..rank = 99;
        cambios++;
      }
      novedadesAplicadas.add(n.clave);
    }
    _leagueRosters.clear();
    return cambios;
  }

  // ── LA VIDA DESPUÉS DE LA JAULA (lib/despues.dart) ────────────────

  /// La mesa, la promotora y la agencia, tras retirarte o mientras entrenas.
  /// null mientras no empieces ninguna.
  SegundaVida? segundaVida;

  /// Tu nombre en esta vida: el del peleador o el del entrenador.
  String get tuNombreDeSiempre => entrenador?.nombre ?? currentFighter.name;

  /// La fama con la que sales.
  int get famaDeRetirado {
    final CarreraDeEntrenador? e = entrenador;
    if (e != null) {
      final int titulos = e.historial.fold(0, (a, h) => a + h.titulos) + e.titulosComoPeleador;
      final int victorias = e.historial.fold(0, (a, h) => a + h.victorias);
      return famaAlRetirarte(legado: victorias * 4 + e.campeones.length * 25, titulos: titulos, seguidores: 0);
    }
    final f = currentFighter;
    return famaAlRetirarte(legado: f.legacyScore, titulos: f.titleWins, seguidores: f.socialMediaFollowers);
  }

  /// La segunda vida, creada si aún no existe.
  SegundaVida get _vida => segundaVida ??= SegundaVida(desde: year, fama: famaDeRetirado);

  int get _mesAbs => mesAbsoluto(year, month);

  /// El mes y el año del calendario. En `advanceWeek`, lo de cada mes corre
  /// antes de cambiar de año, y enero es ahí el mes 13 del que se cierra.
  int get _mesReal => month > 12 ? month - 12 : month;
  int get _anoReal => month > 12 ? year + 1 : year;

  /// Si la segunda vida lleva su propio calendario (no entrenas a nadie): el
  /// mes se pasa a mano.
  bool get segundaVidaSinGimnasio => !entrenando;

  League? _ligaPorSiglas(String acr) => availableLeagues.where((l) => l.acronym == acr).firstOrNull;

  /// Dinero de tu bolsillo que sale o entra por la segunda vida.
  void _bolsillo(String concepto, int importe) {
    if (importe == 0) return;
    apuntar(concepto, importe);
    _vida.ganado += importe;
  }

  /// Pasa un mes sin gimnasio: lo de cada oficio y el calendario (al cerrar el
  /// año, el mundo sigue y cumples años).
  void pasarElMes({Random? rng}) {
    _mesDeLaSegundaVida(rng: rng);
    month++;
    week = 1;
    _diaDeLaPromotora(rng: rng);
    if (month <= 12) {
      _mesDeLosCinturones(rng: rng);
      return;
    }
    month = 1;
    final int cerrado = year;
    year++;
    final CarreraDeEntrenador? e = entrenador;
    if (e != null) {
      e.edad++;
    } else {
      currentFighter.age++;
    }
    _tickMundoAnual(anoCerrado: cerrado);
    ponerNacionalidades();
    _mesDeLosCinturones(rng: rng);
  }

  /// Lo de cada mes de cada oficio. Entrenando, lo llama el mes del gimnasio.
  void _mesDeLaSegundaVida({Random? rng}) {
    final SegundaVida? v = segundaVida;
    if (v == null) return;
    final Random r = rng ?? _rng;
    _mesDeLaMesa(v, r);
    _mesDeLaPromotora(v, r);
    _mesDeLaAgencia(v);
    revisarLasMetas();
  }

  // ── Metas de tus negocios y venderlos (lib/metas_de_negocio.dart) ──

  EstadoDeLosNegocios get estadoDeLosNegocios {
    final Agencia? a = _agencia;
    return EstadoDeLosNegocios(
      promotora: _promo,
      agencia: a,
      clientesEnLaUfa: a == null
          ? 0
          : a.representados.keys.map(delMundo).whereType<Fighter>().where((f) => ligaDeEtiqueta(f.leagueTag) == 'UFA').length,
    );
  }

  /// Las metas de [oficio] con lo que llevas, lo que hace falta y si ya la
  /// cumpliste. Vacío si no tienes ese negocio abierto.
  List<(MetaDeNegocio, int, int, bool)> metasDe(OficioDeMeta oficio) {
    final SegundaVida? v = segundaVida;
    if (v == null || (oficio == OficioDeMeta.promotora ? _promo : _agencia) == null) return const [];
    final EstadoDeLosNegocios e = estadoDeLosNegocios;
    return [
      for (final m in kMetasDeNegocio)
        if (m.oficio == oficio)
          if (m.progreso(e) case (final int llevas, final int hace)) (m, llevas, hace, v.logros.contains(m.id)),
    ];
  }

  /// Mira las metas y cobra las que acabas de cumplir. Devuelve sus títulos.
  List<String> revisarLasMetas() {
    final SegundaVida? v = segundaVida;
    if (v == null) return const [];
    final Promotora? p = _promo;
    final Agencia? a = _agencia;
    if (p == null && a == null) return const [];
    final EstadoDeLosNegocios e = estadoDeLosNegocios;
    final List<String> nuevas = [];
    for (final m in kMetasDeNegocio) {
      if (v.logros.contains(m.id) || !m.cumplida(e)) continue;
      if (m.oficio == OficioDeMeta.promotora) {
        if (p == null) continue;
        if (m.dinero > 0) p.apuntar(year, month, 'Metas', m.dinero);
        p.prestigio = (p.prestigio + m.nombre).clamp(0, kPrestigioMaximo);
      } else {
        if (a == null) continue;
        if (m.dinero > 0) _bolsillo('Agencia', m.dinero);
        a.fama = (a.fama + m.nombre).clamp(0, 100);
      }
      v.logros.add(m.id);
      nuevas.add(m.titulo);
      final String t = m.dinero > 0
          ? 'Meta cumplida: ${m.titulo}. \$${cifraCorta(m.dinero)} y más nombre.'
          : 'Meta cumplida: ${m.titulo}. Más nombre.';
      v.apunta(t);
      alBuzon(m.oficio == OficioDeMeta.promotora ? (p?.nombre ?? 'Tu promotora') : 'Tu agencia', t, tipo: 'logro');
    }
    return nuevas;
  }

  /// Lo que te pagan si vendes tu promotora.
  int get valorDeLaPromotora {
    final Promotora? p = _promo;
    if (p == null) return 0;
    final int plantilla = p.contratos.keys.map(delMundo).whereType<Fighter>().fold(0, (s, f) => s + bolsaDeMercado(f));
    return valorDePromotora(p, plantilla: plantilla);
  }

  /// Por qué no puedes vender ahora, o null.
  String? get motivoParaNoVender {
    if (eventoProgramado != null || nocheEnCurso != null) return 'Tienes un evento con fecha: véndela después.';
    return null;
  }

  /// Vendes tu promotora: el comprador se queda con la caja, las deudas y los
  /// contratos, y tú cobras su valor. Queda en tu legado.
  String venderPromotora() {
    final Promotora? p = _promo;
    if (p == null || motivoParaNoVender != null) return '';
    final int valor = valorDeLaPromotora;
    _bolsillo('Venta de la promotora', valor);
    p
      ..fin = 'Vendes ${p.nombre} por \$${cifraCorta(valor)}.'
      ..torneo = null
      ..cara = null;
    p.contratos.clear();
    p.cartel.clear();
    p.despedidas.clear();
    p.ofertasDeFuera.clear();
    _vida.legado.add('${p.nombre}: ${p.eventos} eventos, prestigio ${p.prestigio}, '
        '${p.masCampeones} campeones a la vez. Vendida en $year por \$${cifraCorta(valor)}.');
    _vida.apunta(p.fin!);
    _addSocialNews('$tuNombreDeSiempre vende ${p.nombre} por \$${cifraCorta(valor)}.');
    return p.fin!;
  }

  /// Lo que te pagan si vendes tu agencia.
  int get valorDeLaAgencia {
    final Agencia? a = _agencia;
    if (a == null) return 0;
    final int cartera = a.representados.keys.map(delMundo).whereType<Fighter>().fold(0, (s, f) => s + bolsaDeMercado(f));
    return valorDeAgencia(a, cartera: cartera);
  }

  /// Vendes tu agencia: otra se queda con tus clientes y tú cobras.
  String venderAgencia() {
    final Agencia? a = _agencia;
    if (a == null) return '';
    final int valor = valorDeLaAgencia;
    _bolsillo('Venta de la agencia', valor);
    _vida.legado.add('Tu agencia: ${a.representados.length} clientes, ${a.titulos} títulos, '
        '\$${cifraCorta(a.ganado)} en comisiones. Vendida en $year por \$${cifraCorta(valor)}.');
    cerrarLaAgencia(sinLegado: true);
    a.fin = 'Vendes tu agencia por \$${cifraCorta(valor)}.';
    _vida.apunta(a.fin!);
    return a.fin!;
  }

  // ── La mesa de comentaristas ──

  /// La cadena que te ficharía con tu fama: la liga activa de más prestigio a
  /// tu alcance (las amateurs no se emiten).
  League? cadenaPara(int fama) {
    // Ni el mundial amateur ni la Contender, que no tiene plantilla: no habría
    // peleas que narrar.
    bool narrable(League l) => l.acronym != 'IMAF' && l.acronym != 'DWC' && ligaActiva(l);
    final List<League> posibles = availableLeagues
        .where((l) => narrable(l) && l.prestige <= fama + 25)
        .toList()
      ..sort((a, b) => b.prestige.compareTo(a.prestige));
    return posibles.firstOrNull ??
        (availableLeagues.where(narrable).toList()
              ..sort((a, b) => a.prestige.compareTo(b.prestige)))
            .firstOrNull;
  }

  void empezarComoComentarista() {
    final SegundaVida v = _vida;
    if (v.mesa?.activa ?? false) return;
    final League liga = cadenaPara(v.fama)!;
    v.mesa = MesaDeComentarista(cadena: liga.acronym, sueldo: sueldoDeComentarista(prestigioLiga: liga.prestige, fama: v.fama));
    v.apunta('${liga.name} te ficha para su mesa de comentaristas.');
    _addSocialNews('$tuNombreDeSiempre se sienta en la mesa de comentaristas de ${liga.name}.');
    proximaPeleaComentada();
  }

  /// Los de una liga y un peso, por ranking (0 = campeón; sin ranking al final).
  List<Fighter> _divisionDelMundo(String liga, String peso) {
    final List<Fighter> d = mundo.where((f) => f.weightClass == peso && ligaDeEtiqueta(f.leagueTag) == liga).toList();
    int r(Fighter f) => f.rank > 15 ? 99 : f.rank;
    d.sort((a, b) => r(a).compareTo(r(b)) != 0 ? r(a).compareTo(r(b)) : nivelDe(b).compareTo(nivelDe(a)));
    return d;
  }

  /// La estelar del próximo evento de tu cadena: por el título a veces, si no
  /// dos de arriba del ranking.
  PeleaComentada? proximaPeleaComentada({Random? rng}) {
    final MesaDeComentarista? mesa = segundaVida?.mesa;
    if (mesa == null || !mesa.activa) return null;
    final Random r = rng ?? _rng;
    final League? liga = _ligaPorSiglas(mesa.cadena);
    if (liga == null) return null;
    final List<String> pesos = mundo
        .where((f) => ligaDeEtiqueta(f.leagueTag) == liga.acronym)
        .map((f) => f.weightClass)
        .toSet()
        .toList()
      ..shuffle(r);
    for (final peso in pesos) {
      final List<Fighter> d = _divisionDelMundo(liga.acronym, peso)
          .where((f) => f.name != currentFighter.name && puedePelear(f, year, month))
          .toList();
      if (d.length < 4) continue;
      final bool titulo = ligaTieneTitulo(liga) && d.first.rank == 0 && r.nextInt(100) < 35;
      final Fighter a, b;
      if (titulo) {
        a = d[0];
        b = d[1 + r.nextInt(2)];
      } else {
        final int i = r.nextInt(min(6, d.length - 1)) + (d.first.rank == 0 ? 1 : 0);
        if (i + 1 >= d.length) continue;
        a = d[i];
        b = d[i + 1];
      }
      return mesa.proxima = PeleaComentada(a.name, b.name, peso, liga.acronym, titulo: titulo, pA: probabilidadDeGanar(a, b));
    }
    return null;
  }

  /// Una pelea entre dos del mundo, con el motor de verdad, y al récord.
  (Fighter, Fighter, MetodoPronosticado, int, String?) _disputarEnElMundo(Fighter a, Fighter b, League liga, Random r,
      {bool titulo = false}) {
    a.resetFightStatus();
    b.resetFightStatus();
    // La envergadura y la guardia, solo esta noche (lib/realismo.dart).
    final int alcance = ventajaDeAlcance(a, b);
    final Fighter largo = alcance >= 0 ? a : b;
    final Fighter? zurdo = esZurdo(a) == esZurdo(b) ? null : (esZurdo(a) ? a : b);
    largo.striking += alcance.abs();
    if (zurdo != null) zurdo.striking += 1;
    final e = FightEngine(rng: r)..maxRounds = titulo ? 5 : 3;
    String ultima = '';
    int minutos = 0;
    while (!e.isFinished && minutos < 40) {
      final String t =
          e.playNextMinute(a, e.decidirTactica(a, b, esLadoA: true), b, e.decidirTactica(b, a, esLadoA: false));
      if (t.trim().isNotEmpty) ultima = t;
      minutos++;
    }
    largo.striking -= alcance.abs();
    if (zurdo != null) zurdo.striking -= 1;
    return _asentarEnElMundo(e, a, b, liga, r, titulo: titulo, ultima: ultima);
  }

  /// Apunta en el mundo una pelea ya disputada por el motor [e] (sola o en la
  /// pantalla de combate): récord, historial y, si era por el título, el
  /// cambio de puesto.
  (Fighter, Fighter, MetodoPronosticado, int, String?) _asentarEnElMundo(
      FightEngine e, Fighter a, Fighter b, League liga, Random r,
      {bool titulo = false, String ultima = ''}) {
    final bool ganaA = e.fightWinner == null ? r.nextBool() : e.wonBy(a);
    final Fighter g = ganaA ? a : b, p = ganaA ? b : a;
    final MetodoPronosticado metodo = metodoDe(e.winMethod);
    final int asalto = metodo == MetodoPronosticado.decision ? e.maxRounds : e.asaltoFinal;
    g.wins++;
    p.losses++;
    g.winStreak++;
    p.winStreak = 0;
    if (metodo == MetodoPronosticado.ko) g.kos++;
    if (metodo == MetodoPronosticado.sumision) g.subs++;
    for (final (yo, otro, res) in [(g, p, 'W'), (p, g, 'L')]) {
      anotarPelea(
          yo,
          FightRecord(
            opponentName: otro.name,
            result: res,
            method: codigoDeMetodo(metodo),
            round: asalto,
            leagueName: liga.name,
            ano: year,
            mes: month,
            porTitulo: titulo,
          ));
    }
    if (titulo && g.rank > p.rank) {
      final int rg = g.rank;
      g.rank = p.rank;
      p.rank = rg;
    }
    final String? momento = metodo == MetodoPronosticado.decision || ultima.isEmpty ? null : ultima;
    return (g, p, metodo, asalto, momento);
  }

  String traducirMetodo(MetodoPronosticado m) => nombreDelMetodoPronosticado(m);

  /// Narras la estelar con tu pronóstico. Se pelea de verdad. Una al mes.
  PeleaNarrada? narrarPelea({required bool ganaA, required MetodoPronosticado metodo, required bool teMojas, Random? rng}) =>
      _narrar(rng: rng ?? _rng, pronostico: (ganaA, metodo, teMojas));

  PeleaNarrada? _narrar({required Random rng, (bool, MetodoPronosticado, bool)? pronostico}) {
    final SegundaVida? v = segundaVida;
    final MesaDeComentarista? mesa = v?.mesa;
    final PeleaComentada? p = mesa?.proxima;
    if (v == null || mesa == null || p == null || !mesa.activa || mesa.narradaEsteMes) return null;
    final Fighter? a = delMundo(p.a), b = delMundo(p.b);
    final League? liga = _ligaPorSiglas(p.liga);
    if (a == null || b == null || liga == null) {
      mesa.proxima = null;
      proximaPeleaComentada(rng: rng);
      return null;
    }
    final (g, perdedor, metodoReal, asalto, momento) = _disputarEnElMundo(a, b, liga, rng, titulo: p.titulo);
    mesa.narradaEsteMes = true;
    _bolsillo('Comentarista', mesa.sueldo);
    String veredicto = 'La narras sin mojarte.';
    int d = 0;
    bool acierto = false, clavado = false;
    if (pronostico != null) {
      final (bool ganaA, MetodoPronosticado metodo, bool teMojas) = pronostico;
      acierto = (g.name == p.a) == ganaA;
      clavado = acierto && metodoReal == metodo;
      final double probElegido = ganaA ? p.pA : 1 - p.pA;
      d = credibilidadPorPronostico(acierto: acierto, metodo: clavado, probDelElegido: probElegido, teMojas: teMojas);
      mesa.credibilidad = (mesa.credibilidad + d).clamp(0, 100);
      if (acierto) {
        mesa.aciertos++;
      } else {
        mesa.fallos++;
      }
      if (acierto && probElegido < 0.4) {
        v.fama = (v.fama + (teMojas ? 3 : 2)).clamp(0, 100);
        _addSocialNews('$tuNombreDeSiempre lo vio venir: dijo ${g.name} cuando nadie daba un duro por él.');
      }
      if (!acierto && teMojas && probElegido > 0.7) {
        _addSocialNews('Las redes se ceban con $tuNombreDeSiempre: se mojó con ${perdedor.name} y salió ${g.name}.');
      }
      veredicto = acierto ? (clavado ? 'Lo clavaste.' : 'Acertaste el ganador.') : 'Fallaste.';
    }
    // La cadena, contenta si el evento da que hablar.
    if (metodoReal != MetodoPronosticado.decision) mesa.relacion = (mesa.relacion + 1).clamp(0, 100);
    final String cifra = '${d >= 0 ? '+' : ''}$d';
    v.apunta(p.titulo
        ? '${g.name} gana a ${perdedor.name} por el título (${traducirMetodo(metodoReal)}, asalto $asalto). '
            '$veredicto $cifra de credibilidad.'
        : '${g.name} gana a ${perdedor.name} (${traducirMetodo(metodoReal)}, asalto $asalto). '
            '$veredicto $cifra de credibilidad.');
    mesa.eventosQueQuedan--;
    String? renovacion;
    if (mesa.eventosQueQuedan <= 0) renovacion = _finDeContratoDeComentarista(v, mesa);
    return PeleaNarrada(
      ganador: g.name,
      perdedor: perdedor.name,
      metodo: metodoReal,
      asalto: asalto,
      acertaste: acierto,
      clavasteElMetodo: clavado,
      credibilidad: d,
      momento: momento,
      renovacion: renovacion,
    );
  }

  /// Al cerrar el mes: si no la narraste tú, la narras sin mojarte; y llega la
  /// estelar del mes que viene.
  void _mesDeLaMesa(SegundaVida v, Random r) {
    final MesaDeComentarista? mesa = v.mesa;
    if (mesa == null || !mesa.activa) return;
    if (!mesa.narradaEsteMes) _narrar(rng: r);
    mesa.narradaEsteMes = false;
    mesa.proxima = null;
    if (mesa.activa) proximaPeleaComentada(rng: r);
  }

  /// Polémica en directo: hablar claro de la pelea gusta al público y no a la
  /// promotora.
  String opinarEnDirecto({required bool sinPelos}) {
    final SegundaVida v = _vida;
    final MesaDeComentarista mesa = v.mesa!;
    if (sinPelos) {
      v.fama = (v.fama + 2).clamp(0, 100);
      mesa.relacion = (mesa.relacion - 8).clamp(0, 100);
      v.apunta('Dices en directo lo que piensas. Al público le encanta; a la promotora, no.');
      return 'Al público le encanta: +2 de fama. A la promotora, no tanto.';
    }
    mesa.relacion = (mesa.relacion + 4).clamp(0, 100);
    mesa.credibilidad = (mesa.credibilidad - 1).clamp(0, 100);
    v.apunta('Te muerdes la lengua en directo. La promotora lo agradece.');
    return 'La promotora lo agradece. Algunos dicen que eres un vendido.';
  }

  /// Al acabar el contrato: te suben de cadena, renuevas o te vas.
  String _finDeContratoDeComentarista(SegundaVida v, MesaDeComentarista mesa) {
    switch (renovacionDeComentarista(credibilidad: mesa.credibilidad, relacion: mesa.relacion)) {
      case Renovacion.teSuben:
        final League actual = _ligaPorSiglas(mesa.cadena)!;
        final League? mejor = (availableLeagues
                .where((l) => l.acronym != 'IMAF' && l.acronym != 'DWC' && ligaActiva(l) && l.prestige > actual.prestige && l.prestige <= v.fama + 35)
                .toList()
              ..sort((a, b) => a.prestige.compareTo(b.prestige)))
            .firstOrNull;
        final League nueva = mejor ?? actual;
        mesa.cadena = nueva.acronym;
        mesa.sueldo = max((mesa.sueldo * 1.2).round(), sueldoDeComentarista(prestigioLiga: nueva.prestige, fama: v.fama));
        mesa.eventosQueQuedan = kEventosPorContrato;
        final String t = mejor != null
            ? '${nueva.name} te ficha para su mesa: \$${cifraCorta(mesa.sueldo)} por evento.'
            : '${nueva.name} te renueva con subida: \$${cifraCorta(mesa.sueldo)} por evento.';
        v.apunta(t);
        return t;
      case Renovacion.renuevas:
        mesa.eventosQueQuedan = kEventosPorContrato;
        const String t = 'Te renuevan otro año, con el mismo sueldo.';
        v.apunta(t);
        return t;
      case Renovacion.fuera:
        final String t = mesa.credibilidad < 45
            ? 'No te renuevan: los pronósticos no han convencido.'
            : 'No te renuevan: la promotora no te quiere en su mesa.';
        mesa.fin = t;
        v.apunta(t);
        return t;
    }
  }

  /// Si te echan, una cadena menor quizá te quiera, con menos sueldo y la
  /// credibilidad tocada. null si ya no queda ninguna por debajo.
  String? buscarOtraCadena() {
    final MesaDeComentarista? mesa = segundaVida?.mesa;
    if (mesa == null) return null;
    final League? actual = _ligaPorSiglas(mesa.cadena);
    final League? menor = (availableLeagues
            .where((l) => l.acronym != 'IMAF' && l.acronym != 'DWC' && ligaActiva(l) && l.prestige < (actual?.prestige ?? 0))
            .toList()
          ..sort((a, b) => b.prestige.compareTo(a.prestige)))
        .firstOrNull;
    if (menor == null) return null;
    mesa
      ..cadena = menor.acronym
      ..sueldo = sueldoDeComentarista(prestigioLiga: menor.prestige, fama: _vida.fama)
      ..credibilidad = max(mesa.credibilidad, 45)
      ..relacion = 55
      ..eventosQueQuedan = kEventosPorContrato
      ..narradaEsteMes = false
      ..fin = null;
    final String t = '${menor.name} te da una oportunidad: \$${cifraCorta(mesa.sueldo)} por evento.';
    _vida.apunta(t);
    proximaPeleaComentada();
    return t;
  }

  void dejarLaMesa() {
    final MesaDeComentarista? mesa = segundaVida?.mesa;
    if (mesa == null || !mesa.activa) return;
    mesa.fin = 'Dejas la mesa por voluntad propia.';
    _vida.apunta(mesa.fin!);
  }

  // ── Tu promotora (lib/despues.dart y lib/promotora_pro.dart) ──

  /// Por qué no puedes montar una promotora, o null.
  String? get motivoParaNoPromotor => (segundaVida?.promotora?.activa ?? false)
      ? 'Ya tienes una promotora.'
      : money < kParaMontarPromotora
          ? 'Necesitas \$${cifraCorta(kParaMontarPromotora)}: \$${cifraCorta(kCosteDeArranque)} de licencia, jaula y seguro, '
              'y \$${cifraCorta(kCapitalInicial)} para la caja.'
          : null;

  /// El país de casa de tu promotora: el tuyo si hay sedes en él.
  String get _paisParaPromotora =>
      kCiudades.any((s) => s.pais == paisDelJugador) ? paisDelJugador : kPaisDeCasaPorDefecto;

  /// Montas tu promotora. Con [pesos], las categorías en las que vas a montar
  /// peleas; con [plantillaInicial], cuántos peleadores fichas ya en cada una
  /// (de tu zona y a tu alcance), para no empezar con la plantilla vacía.
  void empezarComoPromotor({List<String>? pesos, int plantillaInicial = 0}) {
    if (motivoParaNoPromotor != null) return;
    final SegundaVida v = _vida;
    final (String nombre, String siglas) = nombreDePromotora(tuNombreDeSiempre);
    _bolsillo('Promotora', -kParaMontarPromotora);
    final String casa = _paisParaPromotora;
    final Promotora p = Promotora(
      nombre: nombre,
      siglas: siglas,
      prestigio: (5 + v.fama ~/ 6).clamp(5, 20),
      paisDeCasa: casa,
      fans: 300 + v.fama * 40,
      fansPorPais: {casa: 300 + v.fama * 40},
      anoDeLosEventos: year,
    );
    p.apuntar(year, month, 'Capital', kCapitalInicial);
    if (pesos != null && pesos.isNotEmpty) {
      p.pesos = [for (final w in weightClasses) if (pesos.contains(w)) w];
    }
    v.promotora = p;
    v.apunta('Nace $nombre. Licencia, jaula y seguro: \$${cifraCorta(kCosteDeArranque)}; '
        'caja inicial: \$${cifraCorta(kCapitalInicial)}.');
    _addSocialNews('$tuNombreDeSiempre monta su propia promotora: $nombre.');
    if (plantillaInicial > 0 && p.pesos.isNotEmpty) montarPlantillaInicial(porPeso: plantillaInicial);
  }

  Promotora? get _promo => segundaVida?.promotora?.activa ?? false ? segundaVida!.promotora : null;

  /// Pones dinero tuyo en la caja.
  String meterEnLaCaja(int cantidad) {
    final Promotora? p = _promo;
    if (p == null || cantidad <= 0) return '';
    if (money < cantidad) return 'No tienes \$${cifraCorta(cantidad)} en tu cuenta.';
    _bolsillo('Promotora', -cantidad);
    p.apuntar(year, month, 'Capital', cantidad);
    return 'Pones \$${cifraCorta(cantidad)} en la caja de ${p.siglas}.';
  }

  /// Sacas dinero de la caja para ti.
  String sacarDeLaCaja(int cantidad) {
    final Promotora? p = _promo;
    if (p == null || cantidad <= 0) return '';
    if (p.caja < cantidad) return 'La caja no tiene \$${cifraCorta(cantidad)}.';
    p.apuntar(year, month, 'Retirada', -cantidad);
    _bolsillo('Promotora', cantidad);
    return 'Sacas \$${cifraCorta(cantidad)} de la caja de ${p.siglas}.';
  }

  void ponerSueldoPropio(int sueldo) => _promo?.sueldoPropio = max(0, sueldo);

  void contratarEquipo(EquipoDePromotora e) {
    final Promotora? p = _promo;
    if (p == null || p.equipo == e) return;
    p.equipo = e;
    if (e == EquipoDePromotora.ninguno) p.organizaElEquipo = false;
    _vida.apunta(e == EquipoDePromotora.ninguno
        ? 'Despides a tu equipo: lo llevas tú solo.'
        : 'Contratas: ${nombreDelEquipo(e).toLowerCase()} (\$${cifraCorta(costeDelEquipo(e))} al mes).');
  }

  void dejarQueOrganiceElEquipo(bool si) {
    final Promotora? p = _promo;
    if (p == null) return;
    p.organizaElEquipo = si && p.equipo != EquipoDePromotora.ninguno;
  }

  /// Contratas o despides a alguien del personal.
  void cambiarPersonal(PuestoDePersonal puesto, bool contratar) {
    final Promotora? p = _promo;
    if (p == null) return;
    if (contratar ? p.personal.add(puesto) : p.personal.remove(puesto)) {
      _vida.apunta(contratar
          ? 'Contratas: ${nombreDelPuesto(puesto).toLowerCase()} (\$${cifraCorta(sueldoDelPuesto(puesto))} al mes).'
          : 'Prescindes de: ${nombreDelPuesto(puesto).toLowerCase()}.');
    }
  }

  void ponerBonoDeLaNoche(int bono) => _promo?.bonoDeLaNoche = max(0, bono);

  /// El banco te presta.
  String pedirPrestamo(int cantidad) {
    final Promotora? p = _promo;
    if (p == null || cantidad <= 0) return '';
    if (p.deuda + cantidad > creditoMaximo(p.prestigio)) {
      return 'El banco no te presta más: con tu prestigio, hasta \$${cifraCorta(creditoMaximo(p.prestigio))}.';
    }
    p.deuda += cantidad;
    p.apuntar(year, month, 'Préstamo', cantidad);
    return 'El banco te presta \$${cifraCorta(cantidad)} al ${(kInteresMensual * 100).toStringAsFixed(1)}% al mes.';
  }

  /// Devuelves lo que puedas al banco.
  String devolverPrestamo(int cantidad) {
    final Promotora? p = _promo;
    if (p == null || p.deuda == 0) return '';
    final int pago = min(cantidad, min(p.deuda, max(0, p.caja)));
    if (pago <= 0) return 'La caja no tiene para devolver nada.';
    p.deuda -= pago;
    p.apuntar(year, month, 'Devolución', -pago);
    return 'Devuelves \$${cifraCorta(pago)} al banco. Debes \$${cifraCorta(p.deuda)}.';
  }

  /// Las sedes donde te dejan montar, la de casa primero.
  List<Ciudad> get sedesPosibles {
    final Promotora? p = _promo;
    if (p == null) return const [];
    final List<Ciudad> l = kCiudades.where((s) => s.prestigioMinimo <= p.prestigio).toList()
      ..sort((a, b) => (a.pais == p.paisDeCasa ? 0 : 1).compareTo(b.pais == p.paisDeCasa ? 0 : 1));
    return l;
  }

  Ciudad get sedeDeCasa {
    final Promotora? p = _promo;
    return kCiudades.firstWhere((s) => s.pais == (p?.paisDeCasa ?? kPaisDeCasaPorDefecto), orElse: () => kCiudades.first);
  }

  /// Gente tuya que puede pelear en tus carteles: tu establo, tus
  /// representados, las promesas que ojeaste y los ganadores de tus series.
  Set<String> get _tuGente => {
        ...companeros,
        ...?segundaVida?.agencia?.representados.keys,
        ...?segundaVida?.agencia?.ojeados,
        ...?segundaVida?.promotora?.ganadoresDeLasSeries,
      };

  /// Si [f] es de los tuyos (establo, representado, ojeado o de tus series).
  bool esDeTuGente(Fighter f) => _tuGente.contains(f.name);

  /// De dónde es uno de los tuyos, para la ficha: "Tu establo", "Tu cliente",
  /// "Ojeado" o "De tus series".
  String deDondeEs(Fighter f) {
    if (companeros.contains(f.name)) return 'Tu establo';
    if (segundaVida?.agencia?.representados.containsKey(f.name) ?? false) return 'Tu cliente';
    if (segundaVida?.promotora?.ganadoresDeLasSeries.contains(f.name) ?? false) return 'De tus series';
    return 'Ojeado';
  }

  /// Los tuyos que aún no pelean en tu promotora.
  List<Fighter> get tuyosSinFichar {
    final Promotora? p = _promo;
    if (p == null) return const [];
    return [
      for (final n in _tuGente)
        if (delMundo(n) case final Fighter f)
          if (!p.contratos.containsKey(f.name) && f.name != currentFighter.name && f.age <= 37) f,
    ];
  }

  /// Fichas a todos los tuyos que pueden: los que no, por qué.
  String ficharATodosLosTuyos() {
    final List<String> si = [], no = [];
    for (final f in tuyosSinFichar) {
      if (porQueNoFirma(f) == null) {
        fichar(f);
        si.add(f.name);
      } else {
        no.add(f.name);
      }
    }
    if (si.isEmpty) return no.isEmpty ? 'No te queda nadie de los tuyos por fichar.' : 'Ninguno puede: ${no.join(', ')}.';
    return no.isEmpty
        ? 'Fichas a ${si.length}: ${si.join(', ')}.'
        : 'Fichas a ${si.length}: ${si.join(', ')}. No pueden: ${no.join(', ')}.';
  }

  /// Lo interesado que está [f] en firmar contigo por [bolsa] (de mercado si
  /// no se dice), de 0 a 100.
  int interesDe(Fighter f, {int? bolsa}) {
    final Promotora? p = _promo;
    if (p == null) return 0;
    return interesEnFirmar(f,
        prestigio: p.prestigio,
        fama: _vida.fama,
        bolsaOfrecida: bolsa ?? bolsaDeMercado(f),
        deCasa: paisDe(f) == p.paisDeCasa,
        tuyo: esDeTuGente(f));
  }

  /// Los que puedes fichar: primero tu gente; luego los del mundo cuyas
  /// promotoras no son mucho mayores que la tuya.
  List<Fighter> fichables({int cuantos = 10}) {
    final Promotora? p = _promo;
    if (p == null) return const [];
    // Quien está en exclusiva con una grande no sale: no podría firmar.
    bool libre(Fighter f) =>
        !p.contratos.containsKey(f.name) && f.age <= 37 && f.name != currentFighter.name && _exclusivaDe(f, p) == null;
    final List<Fighter> tuyos = [
      for (final n in _tuGente)
        if (delMundo(n) case final Fighter f)
          if (libre(f)) f,
    ];
    final List<Fighter> l = mundo.where((f) {
      if (!libre(f) || _tuGente.contains(f.name)) return false;
      final League? liga = _ligaPorSiglas(ligaDeEtiqueta(f.leagueTag) ?? '');
      return liga == null || liga.acronym != 'UFA' || p.prestigio >= 85
          ? (liga == null || liga.prestige <= p.prestigio + 15)
          : false;
    }).toList()
      ..sort((a, b) => nivelDe(b).compareTo(nivelDe(a)));
    final List<Fighter> firman = l.where((f) => interesDe(f) >= kInteresParaFirmar).take(cuantos - 3).toList();
    final List<Fighter> aspiras = l.where((f) => interesDe(f) < kInteresParaFirmar).take(3).toList();
    return [...tuyos, ...aspiras, ...firman];
  }

  /// Por qué [f] no pelearía para ti por [bolsa], o null si firma.
  String? porQueNoFirma(Fighter f, {int? bolsa}) {
    final Promotora? p = _promo;
    if (p == null) return 'No tienes promotora.';
    if (p.contratos.length >= kPlantillaMaxima) return 'La plantilla está llena.';
    if (f.name == currentFighter.name) return '${f.name} ya tiene su carrera contigo.';
    // Las grandes tienen a los suyos en exclusiva: aunque sea de tu establo o
    // tu cliente, no pelea en otra promotora más pequeña (antes, los tuyos
    // podían, y peleaban a la vez en las dos).
    if (_exclusivaDe(f, p) case final League liga) {
      return '${f.name} tiene contrato en exclusiva con ${liga.name}: no puede pelear en tus carteles.';
    }
    if (_peleaPendienteFuera(f.name)) {
      return '${f.name} ya tiene una pelea firmada en otra parte: espera a que la pelee.';
    }
    if (esDeTuGente(f)) return null;
    final int interes = interesDe(f, bolsa: bolsa);
    if (interes < kInteresParaFirmar) {
      return '${f.name} no se ve en tu promotora (interés $interes): ofrécele más dinero o gana nombre.';
    }
    return null;
  }

  /// Fichas a alguien por [bolsa] y [peleas], o el motivo por el que no firma.
  String fichar(Fighter f, {int? bolsa, int peleas = 3}) {
    final Promotora? p = _promo;
    if (p == null) return 'No tienes promotora.';
    final int b = bolsa ?? bolsaDeMercado(f);
    final String? no = porQueNoFirma(f, bolsa: b);
    if (no != null) return no;
    final bool tuyo = esDeTuGente(f);
    // Quien firma en un peso que no llevas te lo abre: si no, no se le vería.
    if (p.pesos.isNotEmpty && !p.pesos.contains(f.weightClass)) abrirCategoria(f.weightClass);
    p.contratos[f.name] = ContratoDePeleador(peleas: peleas, bolsa: b, desde: _mesAbs);
    p.rachas[f.name] = 0;
    p.ganadoresDeLasSeries.remove(f.name);
    final String t = tuyo
        ? '${f.name} acepta pelear en tus carteles: \$${cifraCorta(b)} por pelea, otro tanto si gana ($peleas peleas).'
        : 'Fichas a ${f.name}: \$${cifraCorta(b)} por pelea, otro tanto si gana ($peleas peleas).';
    _vida.apunta(t);
    if (nivelDe(f) >= 70) _addSocialNews('${p.nombre} ficha a ${f.name}.');
    return t;
  }

  /// Prestigio desde el que una liga tiene a los suyos en exclusiva.
  static const int kPrestigioDeExclusiva = 60;

  /// La liga grande que tiene a [f] en exclusiva frente a tu promotora [p]
  /// (una de las grandes y más grande que la tuya), o null.
  League? _exclusivaDe(Fighter f, Promotora p) {
    final League? liga = _ligaPorSiglas(ligaDeEtiqueta(f.leagueTag) ?? '');
    if (liga == null) return null;
    return liga.prestige >= kPrestigioDeExclusiva && liga.prestige > p.prestigio ? liga : null;
  }

  /// Tras el año del mundo: quien tenía contrato contigo y ha fichado por una
  /// grande (en exclusiva) se va, y la grande paga lo que le quedaba.
  void _revisarExclusivas() {
    final Promotora? p = _promo;
    if (p == null) return;
    for (final n in p.contratos.keys.toList()) {
      final Fighter? f = delMundo(n);
      if (f == null) continue;
      final League? liga = _exclusivaDe(f, p);
      if (liga == null) continue;
      final ContratoDePeleador c = p.contratos[n]!;
      final int pago = c.bolsa * max(1, c.peleas);
      _sacarDeLaPromotora(n);
      p.apuntar(year, month, 'Traspasos', pago);
      alBuzon(p.siglas, '${liga.name} ficha a $n en exclusiva y paga lo que le quedaba de contrato contigo: '
          '\$${cifraCorta(pago)}.');
    }
  }

  /// Le das la carta de libertad a [nombre] (tu decisión, desde la plantilla).
  void soltar(String nombre) {
    if (_promo?.contratos.containsKey(nombre) != true) return;
    _sacarDeLaPromotora(nombre);
    _vida.apunta('Le das la carta de libertad a $nombre.');
  }

  /// Sale de tu promotora (se retira, se va, acaba contrato...): quien llama
  /// cuenta por qué. Antes todo decía "le das la carta de libertad".
  void _sacarDeLaPromotora(String nombre) {
    final Promotora? p = _promo;
    if (p == null) return;
    p.contratos.remove(nombre);
    p.rachas.remove(nombre);
    p.campeones.removeWhere((_, c) => c == nombre);
    p.cartel.removeWhere((x) => x.a == nombre || x.b == nombre);
    p.ofertasDeFuera.remove(nombre);
    p.despedidas.remove(nombre);
    if (p.cara == nombre) p.cara = null;
    _revisarElTorneo();
  }

  // ── Las categorías de tu promotora y la plantilla por peso ──
  //
  // Aviso del jugador (diciembre de 2026): "el modo promotor, que sea más
  // fácil tener una plantilla inicial de los pesos que quieras y ya vayas
  // fichando, para que no sea tan complicado al principio".

  /// Las categorías en las que montas peleas, en el orden de los pesos. En una
  /// partida de antes (sin elegirlas), las de tu plantilla.
  List<String> get pesosDeLaPromotora {
    final Promotora? p = _promo;
    if (p == null) return const [];
    final Set<String> s = p.pesos.isNotEmpty
        ? p.pesos.toSet()
        : {
            for (final n in p.contratos.keys)
              if (delMundo(n) case final Fighter f) f.weightClass,
          };
    return [for (final w in weightClasses) if (s.contains(w)) w];
  }

  /// Los de tu plantilla en [peso], como en un ranking de tu promotora: el
  /// campeón primero; luego la racha contigo, el récord y el nivel.
  List<Fighter> plantillaDelPeso(String peso) {
    final Promotora? p = _promo;
    if (p == null) return const [];
    final String? campeon = p.campeones[peso];
    final List<Fighter> l = [
      for (final n in p.contratos.keys)
        if (delMundo(n) case final Fighter f)
          if (f.weightClass == peso) f,
    ];
    double valor(Fighter f) =>
        (f.name == campeon ? 1000 : 0) +
        (p.rachas[f.name] ?? 0) * 20 +
        (f.wins - f.losses) * 3 +
        nivelDe(f);
    l.sort((a, b) => valor(b).compareTo(valor(a)));
    return l;
  }

  /// Los de [peso] que pueden ir a un cartel ya: con contrato, sin lesión.
  int disponiblesEnElPeso(String peso) {
    final Promotora? p = _promo;
    if (p == null) return 0;
    return plantillaDelPeso(peso).where((f) {
      final ContratoDePeleador? c = p.contratos[f.name];
      return c != null && c.peleas > 0 && !c.lesionado(_mesAbs);
    }).length;
  }

  /// Abres una categoría nueva.
  String abrirCategoria(String peso) {
    final Promotora? p = _promo;
    if (p == null || !weightClasses.contains(peso)) return '';
    if (p.pesos.isEmpty) p.pesos = [...pesosDeLaPromotora];
    if (p.pesos.contains(peso)) return '';
    p.pesos = [for (final w in weightClasses) if (w == peso || p.pesos.contains(w)) w];
    final String t = '${p.siglas} abre la categoría de ${nombrePeso(peso).toLowerCase()}.';
    _vida.apunta(t);
    return t;
  }

  /// Cierras una categoría: solo sin nadie con contrato en ella.
  String cerrarCategoria(String peso) {
    final Promotora? p = _promo;
    if (p == null) return '';
    final int quedan = plantillaDelPeso(peso).length;
    if (quedan > 0) {
      return 'En ${nombrePeso(peso).toLowerCase()} tienes $quedan con contrato: dales la carta de libertad antes de cerrarla.';
    }
    if (p.pesos.isEmpty) p.pesos = [...pesosDeLaPromotora];
    p.pesos.remove(peso);
    p.campeones.remove(peso);
    final String t = '${p.siglas} cierra la categoría de ${nombrePeso(peso).toLowerCase()}.';
    _vida.apunta(t);
    return t;
  }

  /// Si [f] puede pelear para ti: libre, con edad, y de una promotora que no
  /// es mucho mayor que la tuya (la UFA, solo para las más grandes).
  bool _alAlcance(Fighter f, Promotora p) {
    if (p.contratos.containsKey(f.name) || f.age > 37 || f.name == currentFighter.name) return false;
    if (_exclusivaDe(f, p) != null) return false;
    if (esDeTuGente(f)) return true;
    final League? liga = _ligaPorSiglas(ligaDeEtiqueta(f.leagueTag) ?? '');
    if (liga == null) return true;
    if (liga.acronym == 'UFA' && p.prestigio < 85) return false;
    return liga.prestige <= p.prestigio + 15;
  }

  /// La bolsa más baja por la que [f] firma, de su bolsa de mercado al doble;
  /// null si ni así. Tu gente firma por la de mercado.
  int? bolsaParaQueFirme(Fighter f) {
    final Promotora? p = _promo;
    if (p == null) return null;
    final int base = bolsaDeMercado(f);
    if (esDeTuGente(f)) return porQueNoFirma(f, bolsa: base) == null ? base : null;
    for (int i = 0; i <= 10; i++) {
      final int b = ((base * (1 + i / 10)) / 50).round() * 50;
      if (interesDe(f, bolsa: b) >= kInteresParaFirmar) return b;
    }
    return null;
  }

  /// A quién puedes fichar en [peso]: tu gente primero, luego los que firman
  /// (los de más nivel) y al final un par a los que aún no llegas.
  List<Fighter> fichablesDelPeso(String peso, {int cuantos = 8}) {
    final Promotora? p = _promo;
    if (p == null) return const [];
    final List<Fighter> l = mundo.where((f) => f.weightClass == peso && _alAlcance(f, p)).toList()
      ..sort((a, b) => nivelDe(b).compareTo(nivelDe(a)));
    final List<Fighter> tuyos = [for (final f in l) if (esDeTuGente(f)) f];
    final List<Fighter> firman = [], aspiras = [];
    for (final f in l) {
      if (esDeTuGente(f)) continue;
      if (bolsaParaQueFirme(f) != null) {
        if (firman.length < cuantos) firman.add(f);
      } else if (aspiras.length < 2) {
        aspiras.add(f);
      }
      if (firman.length >= cuantos && aspiras.length >= 2) break;
    }
    return [...tuyos, ...firman.take(max(0, cuantos - tuyos.length)), ...aspiras];
  }

  /// Fichas en [peso] hasta tener [hasta]: los que firman a un precio
  /// razonable, los de tu país primero; los mejores o, con [baratos], los que
  /// menos cobran (para una promotora que empieza). Lo que ha pasado, en una
  /// línea.
  String completarElPeso(String peso, {int hasta = 4, bool baratos = false}) {
    final Promotora? p = _promo;
    if (p == null) return '';
    final int tienes = plantillaDelPeso(peso).length;
    if (tienes >= hasta) return 'En ${nombrePeso(peso).toLowerCase()} ya tienes $tienes.';
    if (!pesosDeLaPromotora.contains(peso)) abrirCategoria(peso);
    final List<(Fighter, int)> candidatos = [
      for (final f in mundo)
        if (f.weightClass == peso && _alAlcance(f, p))
          if (bolsaParaQueFirme(f) case final int b)
            if (b <= bolsaDeMercado(f) * 1.3) (f, b),
    ]..sort((a, b) {
        final int casa = (paisDe(a.$1) == p.paisDeCasa ? 0 : 1).compareTo(paisDe(b.$1) == p.paisDeCasa ? 0 : 1);
        if (casa != 0) return casa;
        if (baratos && a.$2 != b.$2) return a.$2.compareTo(b.$2);
        return nivelDe(b.$1).compareTo(nivelDe(a.$1));
      });
    final List<String> fichados = [];
    // Para empezar: un nombre conocido de la zona que encabece el peso (sin
    // pasar de 1.500 dólares por pelea) y, detrás, los debutantes que menos cobran.
    if (baratos && tienes == 0) {
      final (Fighter, int)? cabeza = (candidatos.where((x) => x.$2 <= 1500 && paisDe(x.$1) == p.paisDeCasa).toList()
            ..sort((a, b) => nivelDe(b.$1).compareTo(nivelDe(a.$1))))
          .firstOrNull;
      if (cabeza != null) {
        candidatos
          ..remove(cabeza)
          ..insert(0, cabeza);
      }
    }
    for (final (f, b) in candidatos) {
      if (tienes + fichados.length >= hasta || p.contratos.length >= kPlantillaMaxima) break;
      fichar(f, bolsa: b);
      if (p.contratos.containsKey(f.name)) fichados.add(f.name);
    }
    if (fichados.isEmpty) {
      return p.contratos.length >= kPlantillaMaxima
          ? 'La plantilla está llena.'
          : 'Nadie más firma contigo en ${nombrePeso(peso).toLowerCase()} por ahora: gana prestigio u ofrece más.';
    }
    return 'Fichas en ${nombrePeso(peso).toLowerCase()} a ${fichados.length}: ${fichados.join(', ')}.';
  }

  /// La plantilla con la que nace la promotora: [porPeso] en cada categoría.
  String montarPlantillaInicial({int porPeso = 4}) {
    final Promotora? p = _promo;
    if (p == null) return '';
    for (final w in pesosDeLaPromotora) {
      completarElPeso(w, hasta: porPeso, baratos: true);
    }
    final int total = p.contratos.length;
    final String t = total == 0
        ? 'Nadie quiere firmar todavía: ficha tú, uno a uno.'
        : '${p.siglas} arranca con $total ${total == 1 ? 'peleador' : 'peleadores'} en '
            '${pesosDeLaPromotora.length} ${pesosDeLaPromotora.length == 1 ? 'categoría' : 'categorías'}.';
    _vida.apunta(t);
    return t;
  }

  /// Los que piden pelear por el título: tres victorias seguidas contigo (dos si
  /// el cinturón está vacante), con contrato y sano, y sin esa pelea ya en el
  /// cartel. Como en la vida real: el que gana y gana lo pide en la jaula, y
  /// si le das largas se le agria el ánimo.
  List<String> get pidenElTitulo {
    final Promotora? p = _promo;
    if (p == null) return const [];
    final Set<String> conTitulo = {
      for (final x in p.cartel)
        if (x.titulo) ...[x.a, x.b],
    };
    final List<String> l = [];
    for (final peso in pesosDeLaPromotora) {
      final String? campeon = p.campeones[peso];
      for (final f in plantillaDelPeso(peso)) {
        if (f.name == campeon || conTitulo.contains(f.name)) continue;
        final ContratoDePeleador? c = p.contratos[f.name];
        if (c == null || c.peleas <= 0 || c.lesionado(_mesAbs)) continue;
        if ((p.rachas[f.name] ?? 0) >= (campeon == null ? 2 : 3)) l.add(f.name);
      }
    }
    return l;
  }

  /// Los campeones que llevan seis meses o más sin pelear contigo (sin estar
  /// lesionados): la afición y los aspirantes piden que defiendan.
  List<String> get campeonesSinDefender {
    final Promotora? p = _promo;
    if (p == null) return const [];
    return [
      for (final e in p.campeones.entries)
        if (p.contratos[e.value] case final ContratoDePeleador c)
          if (!c.lesionado(_mesAbs) && _mesAbs - c.ultimaPelea >= 6) e.value,
    ];
  }

  /// Lo que necesita atención en tu promotora, lo urgente primero. Cada aviso:
  /// (urgente, texto). Aviso del jugador: "que sea sencillo y se entienda,
  /// intuitivo".
  List<(bool, String)> get avisosDeLaPromotora {
    final Promotora? p = _promo;
    if (p == null || !p.activa) return const [];
    final List<(bool, String)> l = [];
    if (p.caja < 0) {
      l.add((true, 'La caja está en rojo (\$${cifraCorta(p.caja)}): si cierras un mes con más de \$20K en rojo, quiebras.'));
    } else if (p.caja < 10000) {
      l.add((true, 'Queda poca caja (\$${cifraCorta(p.caja)}). Mira bien lo que cuesta el próximo evento.'));
    }
    final List<String> renovar = pendientesDeRenovar;
    if (renovar.isNotEmpty) {
      l.add((true, '${renovar.length == 1 ? 'Un contrato acaba' : '${renovar.length} contratos acaban'}: ${renovar.take(3).join(', ')}. Renueva o se irán.'));
    }
    final ContratoDeTele? tele = p.tele;
    if (tele != null) {
      final int hechos = p.anoDeLosEventos == year ? p.eventosDelAno : 0;
      final int faltan = tele.eventosAlAno - hechos;
      if (faltan > 0 && faltan > 13 - month) {
        l.add((true, 'La tele pide ${tele.eventosAlAno} eventos al año y llevas $hechos: no te da tiempo, la cadena puede romper.'));
      } else if (faltan > 0 && faltan >= 12 - month) {
        l.add((false, 'La tele pide ${tele.eventosAlAno} eventos al año y llevas $hechos: ve montando el siguiente.'));
      }
    }
    final List<String> frios = [
      for (final e in p.contratos.entries)
        if (e.value.animo < 35 && e.value.bajaHasta <= _mesAbs && e.value.peleas > 0) e.key,
    ];
    if (frios.isNotEmpty) {
      l.add((false, '${frios.length == 1 ? '${frios.first} se enfría' : '${frios.length} peleadores se enfrían'} sin pelear: ponlos en el próximo cartel.'));
    }
    final int lesionados = p.contratos.values.where((c) => c.bajaHasta > _mesAbs).length;
    if (lesionados > 0) {
      l.add((false, '${lesionados == 1 ? 'Un peleador tuyo está lesionado' : '$lesionados peleadores tuyos están lesionados'}: no pueden ir al cartel.'));
    }
    for (final peso in pesosParaInterino()) {
      l.add((false, 'El campeón de ${nombrePeso(peso).toLowerCase()} está lesionado: puedes montar un interino en Eventos.'));
    }
    if (revanchasPedidas.isNotEmpty) {
      l.add((false, '${revanchasPedidas.length == 1 ? 'Una revancha que pide' : '${revanchasPedidas.length} revanchas que pide'} el público: en Eventos.'));
    }
    for (final n in pidenElTitulo.take(2)) {
      final Fighter? f = delMundo(n);
      if (f == null) continue;
      l.add((false, '$n lleva ${p.rachas[n] ?? 0} victorias seguidas y pide pelear por el título de '
          '${nombrePeso(f.weightClass).toLowerCase()}: dáselo en Eventos o se impacientará.'));
    }
    for (final n in campeonesSinDefender) {
      l.add((false, '$n lleva medio año sin defender el cinturón: la afición pide que lo ponga en juego.'));
    }
    final List<String> cortas = [for (final w in pesosDeLaPromotora) if (disponiblesEnElPeso(w) < 2) w];
    if (cortas.isNotEmpty) {
      l.add((false, cortas.length == 1
          ? 'En ${nombrePeso(cortas.first).toLowerCase()} no tienes dos peleadores listos: no puedes montar pelea. Ficha en Plantilla.'
          : 'En ${cortas.length} categorías no tienes dos peleadores listos: ficha en Plantilla.'));
    }
    if (p.cartel.isEmpty) l.add((false, 'No hay cartel para el próximo evento: móntalo en Eventos.'));
    return l;
  }

  /// Lo que necesita atención en tu agencia, lo urgente primero.
  List<(bool, String)> get avisosDeLaAgencia {
    final Agencia? a = segundaVida?.agencia;
    if (a == null || !a.activa) return const [];
    final List<(bool, String)> l = [];
    if (a.representados.isEmpty) {
      l.add((false, 'Aún no representas a nadie: en Fichajes tienes a quién.'));
      return l;
    }
    // Las crisis tienen su propia tarjeta, justo debajo: aquí no se repiten.
    final Set<String> conPelea = {for (final o in [...a.pactadas, ...a.ofertas]) o.cliente};
    final List<String> descontentos = [
      for (final e in a.representados.entries) if (e.value.satisfaccion < 40) e.key,
    ];
    if (descontentos.isNotEmpty) {
      l.add((true, '${descontentos.take(2).join(' y ')} ${descontentos.length == 1 ? 'está descontento' : 'están descontentos'}: si no haces nada, otra agencia se los lleva.'));
    }
    final List<String> parados = [
      for (final e in a.representados.entries)
        if (e.value.mesesSinPelear >= 4 && !conPelea.contains(e.key)) e.key,
    ];
    if (parados.isNotEmpty) {
      l.add((parados.any((n) => (a.representados[n]?.mesesSinPelear ?? 0) >= 6),
          '${parados.length == 1 ? '${parados.first} lleva' : '${parados.length} clientes llevan'} cuatro meses o más sin pelear: búscales pelea en Clientes.'));
    }
    final List<String> acaban = [
      for (final e in a.representados.entries) if (e.value.hasta - _mesAbs <= 2) e.key,
    ];
    if (acaban.isNotEmpty) {
      l.add((false, 'El contrato de ${acaban.take(2).join(' y ')} acaba pronto: si están contentos, renuevan solos.'));
    }
    return l;
  }

  /// Los que han acabado contrato y esperan renovar.
  List<String> get pendientesDeRenovar =>
      [for (final e in (_promo?.contratos ?? const <String, ContratoDePeleador>{}).entries) if (e.value.peleas <= 0) e.key];

  /// Lo que pide [nombre] por renovar.
  int pideAlRenovar(String nombre) {
    final Promotora? p = _promo;
    final Fighter? f = delMundo(nombre);
    final ContratoDePeleador? c = p?.contratos[nombre];
    if (p == null || f == null || c == null) return 0;
    final int pide = bolsaQuePideAlRenovar(f,
        actual: c.bolsa, campeon: p.campeones.containsValue(nombre), rachaContigo: p.rachas[nombre] ?? 0);
    // La cara de la promotora sabe lo que vale.
    return p.cara == nombre ? (pide * 1.2 / 50).round() * 50 : pide;
  }

  /// Le ofreces renovar por [bolsa] y [peleas]. Si es menos de lo que pide,
  /// quizá acepte; si no, se enfría, y muy frío se va.
  String renovar(String nombre, {required int bolsa, int peleas = 3, Random? rng}) {
    final Promotora? p = _promo;
    final ContratoDePeleador? c = p?.contratos[nombre];
    if (p == null || c == null) return '';
    final int pide = pideAlRenovar(nombre);
    final double ratio = bolsa / max(1, pide);
    final bool acepta = ratio >= 1 ||
        (ratio >= 0.8 && (rng ?? _rng).nextDouble() < (ratio - 0.8) * 3 + c.animo / 250);
    if (acepta) {
      c
        ..peleas = peleas
        ..bolsa = bolsa
        ..animo = (c.animo + (ratio >= 1 ? 10 : 0)).clamp(0, 100);
      final String t = '$nombre renueva: $peleas peleas a \$${cifraCorta(bolsa)}.';
      _vida.apunta(t);
      return t;
    }
    c.animo = (c.animo - 15).clamp(0, 100);
    if (c.animo < 30) {
      _sacarDeLaPromotora(nombre);
      final String t = '$nombre no acepta y se va: pedía \$${cifraCorta(pide)}.';
      _vida.apunta(t);
      return t;
    }
    return '$nombre no acepta: pide \$${cifraCorta(pide)}. Se le nota molesto.';
  }

  /// Ligas grandes que quieren a uno de los tuyos: aceptas la rescisión.
  String aceptarOfertaDeFuera(String nombre) {
    final Promotora? p = _promo;
    final (String, int)? o = p?.ofertasDeFuera[nombre];
    if (p == null || o == null || delMundo(nombre) == null) return '';
    // Anunciado en tu próximo evento: se va después de la noche, no antes.
    if (enTuProximoEvento.contains(nombre)) return '$nombre pelea en tu próximo evento: el traspaso, después de la noche.';
    return _traspasar(nombre, o.$1, o.$2);
  }

  /// Se va a [siglas] y te pagan [rescision] por su contrato.
  String _traspasar(String nombre, String siglas, int rescision, {bool trasDespedirse = false}) {
    final Promotora? p = _promo;
    final Fighter? f = delMundo(nombre);
    if (p == null || f == null) return '';
    final League? liga = _ligaPorSiglas(siglas);
    p.apuntar(year, month, 'Rescisiones', rescision);
    _sacarDeLaPromotora(nombre);
    if (liga != null) {
      f
        ..leagueTag = etiquetaPrincipal(liga.acronym)
        ..rank = 99;
      _leagueRosters.clear();
    }
    if (siglas == 'UFA') p.vendidosALaUfa++;
    p.prestigio = (p.prestigio + 1).clamp(0, kPrestigioMaximo);
    final String t = trasDespedirse
        ? '$nombre se despide de tu afición y se va a ${liga?.name ?? siglas}: pagan \$${cifraCorta(rescision)} por su contrato.'
        : '${liga?.name ?? siglas} paga \$${cifraCorta(rescision)} por $nombre. Tu cantera sube de valor.';
    _vida.apunta(t);
    _addSocialNews('${liga?.name ?? siglas} compra el contrato de $nombre a ${p.nombre}.');
    return t;
  }

  /// Le retienes: le subes la bolsa para que no quiera irse. La grande se
  /// retira, y él se queda contento.
  String retenerAnteOfertaDeFuera(String nombre) {
    final Promotora? p = _promo;
    final ContratoDePeleador? c = p?.contratos[nombre];
    final Fighter? f = delMundo(nombre);
    if (p == null || c == null || f == null || p.ofertasDeFuera.remove(nombre) == null) return '';
    c
      ..bolsa = bolsaParaRetener(nombre)
      ..animo = (c.animo + 10).clamp(0, 100);
    final String t = 'Retienes a $nombre: ahora cobra \$${cifraCorta(c.bolsa)} por pelea. Se queda contigo, y contento.';
    _vida.apunta(t);
    return t;
  }

  /// La bolsa con la que retienes a [nombre]: un 40% más de lo que cobra, y
  /// nunca menos de un 20% sobre su bolsa de mercado.
  int bolsaParaRetener(String nombre) {
    final ContratoDePeleador? c = _promo?.contratos[nombre];
    final Fighter? f = delMundo(nombre);
    if (c == null || f == null) return 0;
    return (max(c.bolsa * 1.4, bolsaDeMercado(f) * 1.2) / 50).round() * 50;
  }

  /// Aceptas, pero antes pelea una última vez en casa: la despedida vende más.
  /// Tiene cuatro meses; si no pelea, se va igual.
  String despedidaAnteOfertaDeFuera(String nombre) {
    final Promotora? p = _promo;
    final (String, int)? o = p?.ofertasDeFuera.remove(nombre);
    if (p == null || o == null) return '';
    p.despedidas[nombre] = (o.$1, o.$2, _mesAbs + 4);
    final League? liga = _ligaPorSiglas(o.$1);
    final String t = '$nombre se va a ${liga?.name ?? o.$1}, pero antes se despide en tu jaula. Ponle en un cartel: la despedida vende.';
    _vida.apunta(t);
    return t;
  }

  // ── La cara de la promotora ──
  //
  // La estrella con la que vendes todo: si está en el cartel, se venden más
  // entradas (más cuanto más gana); si gana, llegan aficionados, y si pierde,
  // se van. Pide más al renovar.

  String elegirCara(String nombre) {
    final Promotora? p = _promo;
    if (p == null || !p.contratos.containsKey(nombre)) return '';
    p.cara = nombre;
    final String t = '$nombre es ahora la cara de ${p.nombre}: sale en todos los carteles.';
    _vida.apunta(t);
    return t;
  }

  void quitarCara() => _promo?.cara = null;

  // ── El torneo de tu promotora ──
  //
  // Un cuadro de cuatro u ocho en un peso, ronda a ronda en tus eventos. El
  // ganador se lleva el premio y pide el título.

  /// Los que pueden entrar en un torneo de [peso]: con contrato y sin irse.
  /// El campeón no entra: el ganador pelea contra él.
  List<Fighter> candidatosAlTorneo(String peso) {
    final Promotora? p = _promo;
    if (p == null) return const [];
    return [
      for (final f in plantillaDelPeso(peso))
        if (p.campeones[peso] != f.name && !p.despedidas.containsKey(f.name) && (p.contratos[f.name]?.peleas ?? 0) > 0) f,
    ];
  }

  /// Por qué no puedes montar el torneo, o null.
  String? motivoParaNoTorneo(String peso, int cuantos) {
    final Promotora? p = _promo;
    if (p == null) return 'No tienes promotora.';
    if (p.torneo != null) return 'Ya tienes un torneo en marcha.';
    if (candidatosAlTorneo(peso).length < cuantos) return 'Te faltan peleadores en ese peso para un torneo de $cuantos.';
    return null;
  }

  /// Montas el torneo con los [cuantos] mejores del peso: el primero contra el
  /// último, como en los cuadros de verdad.
  String montarTorneo(String peso, int cuantos) {
    final Promotora? p = _promo;
    if (p == null || (cuantos != 4 && cuantos != 8) || motivoParaNoTorneo(peso, cuantos) != null) return '';
    final List<String> s = [for (final f in candidatosAlTorneo(peso).take(cuantos)) f.name];
    final List<String> cuadro =
        cuantos == 8 ? [s[0], s[7], s[3], s[4], s[1], s[6], s[2], s[5]] : [s[0], s[3], s[1], s[2]];
    p.torneo = TorneoDePromotora(peso: peso, cuadro: cuadro, premio: premioDelTorneo(p.prestigio, cuantos), desde: _mesAbs);
    final String t = 'Montas el torneo de ${nombrePeso(peso)} de ${p.siglas}: $cuantos peleadores y \$${cifraCorta(p.torneo!.premio)} para el ganador.';
    _vida.apunta(t);
    if (p.prestigio >= 25) _addSocialNews('${p.nombre} anuncia un torneo de ${nombrePeso(peso)}: $cuantos peleadores, un ganador.');
    return t;
  }

  /// Mete en el cartel los cruces del torneo que se pueden pelear ya. Devuelve
  /// cuántos ha metido.
  int meterRondaDelTorneo() {
    final Promotora? p = _promo;
    final TorneoDePromotora? t = p?.torneo;
    if (p == null || t == null) return 0;
    int n = 0;
    for (final (a, b) in t.crucesPendientes) {
      if (p.cartel.any((x) => (x.a == a && x.b == b) || (x.a == b && x.b == a))) continue;
      if (ponerPelea(a, b) == null) n++;
    }
    return n;
  }

  /// Si [a] contra [b] es un cruce del torneo.
  bool esDelTorneo(String a, String b) => _promo?.torneo?.esCruce(a, b) ?? false;

  /// Lo que vende de más la noche por la cara, las despedidas y el torneo.
  double _tironPropio(Promotora p, List<(Fighter, Fighter, bool)> cartel) {
    final Set<String> nombres = {for (final c in cartel) ...[c.$1.name, c.$2.name]};
    double f = 1.0;
    if (p.cara != null && nombres.contains(p.cara)) f *= tironDeLaCara(p.rachas[p.cara] ?? 0);
    if (nombres.any(p.despedidas.containsKey)) f *= kDemandaPorDespedida;
    final TorneoDePromotora? t = p.torneo;
    if (t != null && cartel.any((c) => t.esCruce(c.$1.name, c.$2.name))) {
      f *= t.enLaFinal ? kDemandaPorFinalDelTorneo : kDemandaPorTorneo;
    }
    return f;
  }

  /// Tras una pelea del torneo, o si alguien se ha ido: los que pasan, la
  /// ronda siguiente y, al final, el campeón del torneo.
  void _revisarElTorneo([List<String>? notas]) {
    final Promotora? p = _promo;
    final TorneoDePromotora? t = p?.torneo;
    if (p == null || t == null) return;
    void nota(String s) {
      notas?.add(s);
      _vida.apunta(s);
    }

    // Quien ya no está en tu promotora no sigue: su rival pasa sin pelear.
    for (final (a, b) in t.crucesPendientes) {
      final bool sigueA = p.contratos.containsKey(a), sigueB = p.contratos.containsKey(b);
      if (sigueA && sigueB) continue;
      if (!sigueA && !sigueB) {
        p.torneo = null;
        nota('El torneo de ${nombrePeso(t.peso)} se suspende: no queda nadie en un cruce.');
        return;
      }
      final String pasa = sigueA ? a : b;
      t
        ..pasan.add(pasa)
        ..resultados.add('${t.nombreDeLaRonda}: $pasa pasa sin pelear');
      nota('$pasa pasa de ronda en el torneo sin pelear: ${sigueA ? b : a} ya no está.');
    }
    if (t.crucesPendientes.isNotEmpty) return;
    final List<String> siguen = [
      for (int i = 0; i + 1 < t.vivos.length; i += 2) t.pasan.contains(t.vivos[i]) ? t.vivos[i] : t.vivos[i + 1],
    ];
    t
      ..vivos = siguen
      ..pasan = [];
    final String? g = t.ganador;
    if (g == null) {
      t.ronda++;
      nota('Torneo de ${nombrePeso(t.peso)}: pasan a ${t.nombreDeLaRonda.toLowerCase()} ${siguen.join(', ')}.');
      return;
    }
    // El campeón del torneo: el premio, la afición y el derecho al título.
    p.apuntar(year, month, 'Premio del torneo', -t.premio);
    p
      ..torneo = null
      ..torneosCelebrados += 1
      ..fans += max(200, p.fans ~/ 20)
      ..prestigio = (p.prestigio + 2).clamp(0, kPrestigioMaximo);
    p.rachas[g] = max(3, p.rachas[g] ?? 0);
    final ContratoDePeleador? c = p.contratos[g];
    if (c != null) c.animo = (c.animo + 15).clamp(0, 100);
    nota('$g gana el torneo de ${nombrePeso(t.peso)} de ${p.siglas}: se lleva \$${cifraCorta(t.premio)} y pide el título.');
    _addSocialNews('$g gana el torneo de ${p.nombre}.');
  }

  String rechazarOfertaDeFuera(String nombre) {
    final Promotora? p = _promo;
    if (p == null || p.ofertasDeFuera.remove(nombre) == null) return '';
    final ContratoDePeleador? c = p.contratos[nombre];
    if (c != null) c.animo = (c.animo - 20).clamp(0, 100);
    final String t = 'No vendes a $nombre. Cumplirá su contrato, pero no le ha gustado.';
    _vida.apunta(t);
    return t;
  }

  String firmarTele() {
    final Promotora? p = _promo;
    final ContratoDeTele? o = p?.ofertaDeTele;
    if (p == null || o == null) return '';
    p
      ..tele = o
      ..ofertaDeTele = null;
    final String t = 'Firmas con ${o.cadena}: \$${cifraCorta(o.porEvento)} por evento, ${o.eventosAlAno} eventos al año'
        '${o.ppv ? ', con PPV' : ''}.';
    _vida.apunta(t);
    _addSocialNews('${p.nombre} firma con ${o.cadena}.');
    return t;
  }

  void rechazarTele() => _promo?.ofertaDeTele = null;

  String firmarPatrocinio() {
    final Promotora? p = _promo;
    final PatrocinioDePromotora? o = p?.ofertaDePatrocinio;
    if (p == null || o == null) return '';
    p
      ..patrocinios.add(o)
      ..ofertaDePatrocinio = null;
    final String t = '${o.marca} (${nombreDelSector(o.sector).toLowerCase()}) patrocina ${p.siglas}: '
        '\$${cifraCorta(o.porEvento)} por evento.';
    _vida.apunta(t);
    return t;
  }

  void rechazarPatrocinio() => _promo?.ofertaDePatrocinio = null;

  /// Si [f] puede pelear en tu cartel ahora: sin lesión y descansado.
  bool _disponible(Fighter f) {
    final ContratoDePeleador? c = _promo?.contratos[f.name];
    // Si ya tiene pelea en otra parte (el establo, la agencia, o es el rival
    // de tu pupilo), no puede estar también en tu cartel: es el mismo mundo.
    final bool ocupado = _peleaPendienteFuera(f.name);
    return !ocupado && puedePelear(f, year, month) && !(c?.lesionado(_mesAbs) ?? false) && (c?.peleas ?? 0) > 0;
  }

  /// La propuesta de cartel con tu plantilla: por peso, los de nivel parecido.
  /// Por el cinturón si en ese peso hay campeón y un aspirante con dos
  /// victorias seguidas, o si aún no hay y los dos las llevan.
  List<PeleaDelCartel> propuestaDeCartel() {
    final Promotora? p = _promo;
    if (p == null) return const [];
    final Map<String, List<Fighter>> porPeso = {};
    // Primero, los cruces del torneo que se pueden pelear.
    final List<(Fighter, Fighter, bool)> delTorneo = [
      for (final (a, b) in p.torneo?.crucesPendientes ?? const <(String, String)>[])
        if (delMundo(a) case final Fighter fa)
          if (delMundo(b) case final Fighter fb)
            if (_disponible(fa) && _disponible(fb)) (fa, fb, false),
    ];
    final Set<String> enElTorneo = {for (final c in delTorneo) ...[c.$1.name, c.$2.name]};
    for (final n in p.plantilla) {
      final Fighter? f = delMundo(n);
      if (f != null && _disponible(f) && !enElTorneo.contains(n)) porPeso.putIfAbsent(f.weightClass, () => []).add(f);
    }
    final List<(Fighter, Fighter, bool)> cartel = [];
    for (final e in porPeso.entries) {
      final List<Fighter> l = e.value..sort((a, b) => nivelDe(b).compareTo(nivelDe(a)));
      final String? campeon = p.campeones[e.key];
      if (campeon != null) {
        final Fighter? c = l.where((f) => f.name == campeon).firstOrNull;
        if (c != null) {
          l.remove(c);
          if (l.isNotEmpty) {
            // El aspirante, el primero del ranking que votan los periodistas.
            final Fighter aspirante = rankingOficial(e.key).where(l.contains).firstOrNull ?? l.first;
            l.remove(aspirante);
            cartel.add((c, aspirante, (p.rachas[aspirante.name] ?? 0) >= 2));
          }
        }
      }
      for (int i = 0; i + 1 < l.length; i += 2) {
        final bool porElTitulo =
            campeon == null && (p.rachas[l[i].name] ?? 0) >= 2 && (p.rachas[l[i + 1].name] ?? 0) >= 2;
        cartel.add((l[i], l[i + 1], porElTitulo));
      }
    }
    cartel.sort((a, b) => (nivelDe(b.$1) + nivelDe(b.$2)).compareTo(nivelDe(a.$1) + nivelDe(a.$2)));
    cartel.insertAll(0, delTorneo);
    return [for (final (a, b, t) in cartel.take(kPeleasPorCartel)) PeleaDelCartel(a.name, b.name, titulo: t)];
  }

  /// Los rivales posibles de [a] para tu cartel: de su peso, en tu plantilla,
  /// disponibles y que no estén ya en el cartel.
  List<Fighter> rivalesPosibles(String a) {
    final Promotora? p = _promo;
    final Fighter? fa = delMundo(a);
    if (p == null || fa == null) return const [];
    final Set<String> ocupados = {for (final x in p.cartel) ...[x.a, x.b]};
    return [
      for (final n in p.plantilla)
        if (n != a && !ocupados.contains(n))
          if (delMundo(n) case final Fighter f)
            if (f.weightClass == fa.weightClass && _disponible(f)) f,
    ]..sort((x, y) => (nivelDe(x) - nivelDe(fa)).abs().compareTo((nivelDe(y) - nivelDe(fa)).abs()));
  }

  /// Los de tu plantilla que aún pueden entrar en el cartel.
  List<Fighter> libresParaElCartel() {
    final Promotora? p = _promo;
    if (p == null) return const [];
    final Set<String> ocupados = {for (final x in p.cartel) ...[x.a, x.b]};
    return [
      for (final n in p.plantilla)
        if (!ocupados.contains(n))
          if (delMundo(n) case final Fighter f)
            if (_disponible(f)) f,
    ];
  }

  /// Pones una pelea en el cartel. null si entra; si no, el motivo.
  String? ponerPelea(String a, String b, {bool titulo = false}) {
    final Promotora? p = _promo;
    if (p == null) return 'No tienes promotora.';
    if (p.cartel.length >= kPeleasPorCartel) return 'El cartel está lleno.';
    // Los dos: libres y fuera del cartel (antes solo se miraba al rival, y uno
    // podía pelear dos veces la misma noche).
    if (p.cartel.any((x) => x.a == a || x.b == a)) return '$a ya está en el cartel.';
    final Fighter? fa = delMundo(a);
    if (fa == null || !_disponible(fa)) return '$a no puede pelear ahora.';
    if (!rivalesPosibles(a).any((f) => f.name == b)) return 'Esa pelea no se puede hacer.';
    final String? campeon = p.campeones[fa.weightClass];
    final bool hayTitulo = titulo &&
        (campeon == null || campeon == a || campeon == b) &&
        !p.cartel.any((x) => x.titulo && delMundo(x.a)?.weightClass == fa.weightClass);
    if (hayTitulo) _vigilarElRanking(a, b, fa.weightClass, p);
    p.cartel.add(PeleaDelCartel(a, b, titulo: hayTitulo));
    return null;
  }

  void quitarPelea(int i) {
    final Promotora? p = _promo;
    if (p == null || i < 0 || i >= p.cartel.length) return;
    p.cartel.removeAt(i);
  }

  void usarLaPropuesta() {
    final Promotora? p = _promo;
    if (p == null) return;
    p.cartel = propuestaDeCartel();
  }

  /// Si este mes ya hubo evento.
  bool get eventoEsteMes => (_promo?.ultimoEvento ?? -1) == _mesAbs;

  /// Si el próximo evento puede ir en PPV: con una tele que lo dé.
  bool get puedeHacerPpv => _promo?.tele?.ppv ?? false;

  /// Por qué no puedes celebrar el evento, o null.
  String? motivoParaNoEvento(TipoDeRecinto tipo, Ciudad sede) {
    final Promotora? p = _promo;
    if (p == null) return 'No tienes promotora.';
    if (eventoEsteMes) return 'Ya has hecho el evento de este mes.';
    if (p.cartel.length < 2) return 'Necesitas al menos dos peleas en el cartel.';
    if (tipo.prestigioMinimo > p.prestigio) {
      return '${tipo.nombre}: no te lo alquilan hasta ${tipo.prestigioMinimo} de prestigio.';
    }
    if (sede.prestigioMinimo > p.prestigio) {
      return '${sede.ciudad}: no te dejan montar allí hasta ${sede.prestigioMinimo} de prestigio.';
    }
    return null;
  }

  /// Lo que cuestan los viajes de un cartel en [sede]: quien no es de allí.
  int viajesDelCartel(Ciudad sede, Iterable<String> nombres) => nombres
      .map(delMundo)
      .whereType<Fighter>()
      .where((f) => paisDe(f) != sede.pais)
      .length *
      viajeDePeleador(sede);

  /// Las bajas de última hora: cada pelea puede caerse; con matchmaker se
  /// busca sustituto de tu plantilla, si no se cae.
  List<(Fighter, Fighter, bool)> _aplicarBajas(List<(Fighter, Fighter, bool)> cartel, Promotora p, Random r,
      List<String> avisos) {
    final double prob = p.tiene(PuestoDePersonal.medico) ? 0.02 : 0.045;
    final List<(Fighter, Fighter, bool)> quedan = [];
    final Set<String> usados = {for (final (a, b, _) in cartel) ...[a.name, b.name]};
    final Set<String> yaPelean = {};
    for (int i = 0; i < cartel.length; i++) {
      final (Fighter a, Fighter b, bool t) = cartel[i];
      // Desde que se montó el cartel, alguno puede haberse ido: otra pelea,
      // una lesión, una grande que lo ficha, o ya pelea en otra del cartel.
      final Fighter? fuera = [a, b].where((f) => yaPelean.contains(f.name) || !_disponible(f)).firstOrNull;
      if (fuera != null) {
        avisos.add('${fuera.name} ya no puede pelear esa noche: su pelea con '
            '${identical(fuera, a) ? b.name : a.name} se cae del cartel.');
        continue;
      }
      yaPelean.addAll([a.name, b.name]);
      // En huelga, alguno se niega a pelear (lib/realismo.dart).
      if (enHuelga && r.nextDouble() < kProbDeNegarseEnHuelga) {
        avisos.add('${r.nextBool() ? a.name : b.name} se niega a pelear: está en huelga. La pelea se cae.');
        continue;
      }
      // La estelar tiene más presión: se cae más.
      if (r.nextDouble() >= prob * (i == 0 ? kBajaDeLaEstelar : 1.0)) {
        quedan.add((a, b, t));
        continue;
      }
      if (i == 0) {
        estelarCaida = true;
        avisos.add('SE CAE LA ESTELAR en la semana del evento. La tele pagará menos y habrá devoluciones.');
      }
      final Fighter baja = r.nextBool() ? a : b;
      final Fighter sigue = identical(baja, a) ? b : a;
      p.contratos[baja.name]?.bajaHasta = _mesAbs + 1 + r.nextInt(2);
      Fighter? sustituto;
      if (p.equipo != EquipoDePromotora.ninguno) {
        sustituto = rivalesPosibles(sigue.name).where((f) => !usados.contains(f.name)).firstOrNull;
      }
      if (sustituto != null) {
        usados.add(sustituto.name);
        yaPelean.add(sustituto.name);
        quedan.add((sigue, sustituto, false));
        avisos.add('${baja.name} se cae del cartel; tu matchmaker trae a ${sustituto.name}.');
      } else {
        avisos.add('${baja.name} se cae del cartel y la pelea con ${sigue.name} se suspende.');
      }
    }
    return quedan;
  }

  /// Celebras el evento con el cartel montado, en [tipo] de recinto y en
  /// [sede]: se pelea de verdad y se cuadran las cuentas de la caja.
  // ── LA NOCHE DEL EVENTO (lib/noche.dart) ─────────────────────────────
  //
  // Aviso del jugador: "que hacer los eventos sea más fácil: poner una fecha e
  // ir avanzando días; una pantalla de la noche más elaborada; si pelean los
  // tuyos, ir a la esquina o mandar al ayudante; y que todos los modos vayan a
  // la vez, que es el mismo mundo". El evento se programa con fecha; el día
  // llega avanzando (desde los negocios o con el gimnasio, que es el mismo
  // calendario); la noche se prepara (público, pesaje), se pelea pelea a pelea
  // y se cierran las cuentas. `celebrarEvento` hace las tres cosas de golpe.

  /// El próximo evento con fecha.
  EventoProgramado? eventoProgramado;

  /// La noche que se está viviendo (pelea a pelea).
  NocheEnCurso? nocheEnCurso;

  /// La última noche, para verla otra vez.
  NocheDelEvento? ultimaNoche;

  /// El día de hoy en la carrera (meses de 30 días).
  int get diaDeHoy => (year * 12 + month) * 30 + _diaDelMes;

  /// Días que faltan para el evento programado (0 si es hoy).
  int? get diasParaElEvento {
    final EventoProgramado? e = eventoProgramado;
    return e == null ? null : max(0, e.momento - diaDeHoy);
  }

  /// Es la noche del evento y aún no se ha vivido.
  bool get esNocheDeEvento => nocheEnCurso != null || (eventoProgramado != null && eventoProgramado!.momento <= diaDeHoy);

  Ciudad _ciudadPorNombre(String c) => kCiudades.firstWhere((x) => x.ciudad == c, orElse: () => sedeDeCasa);

  /// El nombre del próximo evento: "SIGLAS 7".
  String get nombreDelProximoEvento {
    final Promotora? p = _promo;
    return p == null ? '' : '${p.siglas} ${p.eventos + 1}';
  }

  /// Por qué no se puede programar un evento dentro de [dias], o null.
  String? motivoParaNoProgramar(TipoDeRecinto tipo, Ciudad sede, int dias) {
    final Promotora? p = _promo;
    if (p == null) return 'No tienes promotora.';
    if (eventoProgramado != null || nocheEnCurso != null) return 'Ya tienes un evento con fecha.';
    if (tipo.prestigioMinimo > p.prestigio) {
      return '${tipo.nombre}: no te lo alquilan hasta ${tipo.prestigioMinimo} de prestigio.';
    }
    if (sede.prestigioMinimo > p.prestigio) {
      return '${sede.ciudad}: no te dejan montar allí hasta ${sede.prestigioMinimo} de prestigio.';
    }
    final int dia = diaDeHoy + dias;
    final int mesDelEvento = (dia - 1) ~/ 30;
    if (p.ultimoEvento == mesDelEvento) return 'Ese mes ya tuviste evento: elige una fecha del mes siguiente.';
    return null;
  }

  /// Programas el evento para dentro de [dias] (0: esta noche).
  String? programarEvento(TipoDeRecinto tipo, Ciudad sede, int promocion, {required int dias, bool ppv = false}) {
    final String? no = motivoParaNoProgramar(tipo, sede, dias);
    if (no != null) return no;
    final int d = diaDeHoy + dias;
    final int mesAbs = (d - 1) ~/ 30;
    int dia = d - mesAbs * 30;
    if (dia.isOdd) dia = min(30, dia + 1);
    final int ano = (mesAbs - 1) ~/ 12;
    eventoProgramado = EventoProgramado(
      ano: ano,
      mes: mesAbs - ano * 12,
      dia: dia,
      recinto: max(0, kTiposDeRecinto.indexOf(tipo)),
      ciudad: sede.ciudad,
      promocion: promocion,
      ppv: ppv && puedeHacerPpv,
      nombre: nombreDelProximoEvento,
      esquinaPropia: {
        if (entrenador != null)
          for (final x in _promo!.cartel) ...[x.a, x.b].where((n) => esCompanero(n) && puedesIrALaEsquinaDe(n)),
      },
    );
    _vida.apunta('${eventoProgramado!.nombre}: ${sede.ciudad}, día $dia del mes ${eventoProgramado!.mes}.');
    return null;
  }

  /// Cancelas el evento programado (sin coste).
  void cancelarEventoProgramado() {
    final EventoProgramado? e = eventoProgramado;
    if (e == null) return;
    eventoProgramado = null;
    _vida.apunta('Cancelas ${e.nombre}.');
  }

  /// Si puedes ir tú a la esquina de [nombre] esa noche: es de tu establo y
  /// tu pupilo principal no pelea ese mismo día.
  bool puedesIrALaEsquinaDe(String nombre) {
    if (!esCompanero(nombre)) return false;
    final ScheduledFight? s = scheduledFight;
    final EventoProgramado? e = eventoProgramado;
    if (s == null || e == null) return true;
    return !(s.targetYear == e.ano && s.targetMonth == e.mes && s.targetWeek * 2 == e.dia);
  }

  /// Cambias quién va a la esquina de uno de los tuyos.
  void irALaEsquinaEnTuEvento(String nombre, bool tu) {
    final EventoProgramado? e = eventoProgramado;
    if (e == null) return;
    if (tu && puedesIrALaEsquinaDe(nombre)) {
      e.esquinaPropia.add(nombre);
    } else {
      e.esquinaPropia.remove(nombre);
    }
  }

  /// Los que pelean en el evento programado (para que no los cojan en otra
  /// parte del mundo esos días).
  Set<String> get enTuProximoEvento => {
        if (eventoProgramado != null || nocheEnCurso != null)
          for (final x in _promo?.cartel ?? const <PeleaDelCartel>[]) ...[x.a, x.b],
        for (final x in nocheEnCurso?.peleas ?? const <PeleaDeLaNoche>[])
          if (!x.resuelta) ...[x.a, x.b],
      };

  /// Cada día que pasa (con el gimnasio o desde los negocios): si llega la
  /// fecha del evento, es noche de evento; si pasó sin vivirla, se celebra
  /// sola (tu ayudante va a todas las esquinas).
  void _diaDeLaPromotora({Random? rng}) {
    final EventoProgramado? e = eventoProgramado;
    final Promotora? p = _promo;
    if (p == null || !p.activa) {
      eventoProgramado = null;
      nocheEnCurso = null;
      return;
    }
    final Random r = rng ?? _rng;
    // Una noche empezada y olvidada: se termina.
    if (nocheEnCurso != null && (nocheEnCurso!.evento.momento < diaDeHoy)) {
      terminarLaNoche(rng: r);
      return;
    }
    if (e != null && e.momento < diaDeHoy) {
      e.esquinaPropia.clear();
      if (prepararLaNoche(rng: r) != null) terminarLaNoche(rng: r);
    }
  }

  /// Pasa el tiempo desde los negocios: dos días. Si tienes carrera (peleador
  /// o entrenador), es el mismo avance que el del gimnasio.
  void avanzarDosDias({Random? rng}) {
    if (!isRetired) {
      advanceWeek();
      return;
    }
    week++;
    if (week > 15) {
      pasarElMes(rng: rng);
    } else {
      _diaDeLaPromotora(rng: rng);
    }
  }

  /// Lo que hoy no se puede saltar: la noche de tu evento, una pelea de tu
  /// establo con la esquina por decidir o tu propia pelea. Mientras haya uno,
  /// los botones de avanzar llevan a él en vez de pasar el día (si no, el
  /// avance lo resolvería solo: tu ayudante a la esquina, la noche sin ti).
  AlgoDeHoy? get algoDeHoy {
    if (esNocheDeEvento && _promo != null) return AlgoDeHoy.nocheDelEvento;
    if (entrenando && peleasDelEstabloHoy.isNotEmpty) return AlgoDeHoy.peleaDelEstablo;
    if (!isRetired && scheduledFight != null && weeksUntilFight() <= 0) return AlgoDeHoy.peleaPropia;
    return null;
  }

  /// Avanza hasta el día del evento, o hasta antes si algo pide tu atención:
  /// una pelea de los tuyos, la tuya, un suceso o una oferta.
  void avanzarHastaElEvento({Random? rng}) {
    for (int i = 0; i < 40 && eventoProgramado != null && algoDeHoy == null; i++) {
      avanzarDosDias(rng: rng);
      if (!isRetired && (pendingEvent != null || currentOffer != null)) break;
    }
  }

  /// Celebra el evento esta misma noche, de golpe (el equipo, o tú sin vivir
  /// la noche pelea a pelea).
  CuentasDelEvento? celebrarEvento(TipoDeRecinto tipo, Ciudad sede, int promocion, {bool ppv = false, Random? rng}) {
    final Promotora? p = _promo;
    if (segundaVida == null || p == null || motivoParaNoEvento(tipo, sede) != null) return null;
    if (eventoProgramado != null || nocheEnCurso != null) return null;
    final Random r = rng ?? _rng;
    eventoProgramado = EventoProgramado(
      ano: year,
      mes: month,
      dia: _diaDelMes,
      recinto: max(0, kTiposDeRecinto.indexOf(tipo)),
      ciudad: sede.ciudad,
      promocion: promocion,
      ppv: ppv,
      nombre: nombreDelProximoEvento,
    );
    if (prepararLaNoche(rng: r) == null) return null;
    return terminarLaNoche(rng: r);
  }

  /// Llega la noche: se mira quién se cae, el pesaje y el público. Devuelve la
  /// noche, o null si no queda cartel (se suspende).
  NocheEnCurso? prepararLaNoche({Random? rng}) {
    final SegundaVida? v = segundaVida;
    final Promotora? p = _promo;
    final EventoProgramado? e = eventoProgramado;
    if (nocheEnCurso != null) return nocheEnCurso;
    if (v == null || p == null || e == null) return null;
    final Random r = rng ?? _rng;
    eventoProgramado = null;
    final TipoDeRecinto tipo = kTiposDeRecinto[e.recinto.clamp(0, kTiposDeRecinto.length - 1)];
    final Ciudad sede = _ciudadPorNombre(e.ciudad);
    if (p.cartel.length < 2) p.cartel = propuestaDeCartel();
    final List<String> avisos = [];
    List<(Fighter, Fighter, bool)> cartel = [
      for (final x in p.cartel)
        if (delMundo(x.a) case final Fighter a)
          if (delMundo(x.b) case final Fighter b) (a, b, x.titulo),
    ];
    estelarCaida = false;
    cartel = _aplicarBajas(cartel, p, r, avisos);
    if (cartel.isEmpty) {
      p.cartel = [];
      v.apunta('${e.nombre} se suspende: no queda cartel.');
      return null;
    }
    final bool hayTitulo = cartel.any((c) => c.$3);
    final List<(Fighter, Fighter, bool)> porTiron = [...cartel]
      ..sort((x, y) => (tironDe(y.$1) + tironDe(y.$2)).compareTo(tironDe(x.$1) + tironDe(x.$2)));
    final int tiron = porTiron.take(2).fold(0, (a, c) => a + tironDe(c.$1) + tironDe(c.$2));
    // Los de allí venden: un 8% más por cada uno (hasta un 40%).
    final int locales = cartel.expand((c) => [c.$1, c.$2]).where((f) => paisDe(f) == sede.pais).length;
    final double porLocales = 1 + min(0.4, locales * 0.08);
    final int fansAlli = p.fansPorPais[sede.pais] ?? 0;
    final int demanda = ((demandaDelEvento(
                    prestigio: p.prestigio, tironDelCartel: tiron, promocion: e.promocion, titulo: hayTitulo, rng: r) +
                fansAlli / 25) *
            demandaPorEquipo(p.equipo) *
            sede.aficion *
            porLocales *
            (e.campana ? kPublicoPorCampana : 1.0) *
            (p.tiene(PuestoDePersonal.marketing) ? 1.15 : 1.0) *
            (ruedaDePrensa ? kDemandaPorRueda : 1.0) *
            (caraACara ? kDemandaPorCaraACara : 1.0) *
            demandaPorPrecio(precioDeLasEntradas) *
            (coPromocionCon != null ? kDemandaPorCoPromocion : 1.0) *
            _factorPorGuerra(sede) *
            demandaPorCredibilidad(credibilidadDelRanking) *
            _tironPropio(p, cartel) *
            (cartel.any((c) => revanchasPedidas.contains('${c.$1.name}|${c.$2.name}') ||
                    revanchasPedidas.contains('${c.$2.name}|${c.$1.name}'))
                ? kDemandaPorRevancha
                : 1.0))
        .round();
    final int publico = min(demanda, tipo.aforo);
    // Si ya se llenaba, la campaña se nota en lo que se paga por entrar.
    final double porLleno = e.campana && demanda > tipo.aforo ? kPublicoPorCampana : 1.0;
    final int precio =
        (precioDeLaEntrada(p.prestigio) * sede.precio * factorDePrecio(precioDeLasEntradas) * porLleno).round();
    final int entradas = publico * precio;
    final List<PeleaDeLaNoche> peleas = [];
    for (final (a, b, titulo) in cartel) {
      final PeleaDeLaNoche x = PeleaDeLaNoche(
        a: a.name,
        b: b.name,
        titulo: titulo,
        recordA: '${a.wins}-${a.losses}',
        recordB: '${b.wins}-${b.losses}',
        esquina: e.esquinaPropia.contains(a.name) || e.esquinaPropia.contains(b.name),
      );
      // El pesaje: alguien puede no dar el peso.
      if (r.nextDouble() < probDeFallarElPeso(medico: p.tiene(PuestoDePersonal.medico))) {
        final Fighter falla = r.nextBool() ? a : b;
        if (politicaDePeso == PoliticaDePeso.cancelar && !titulo) {
          x
            ..cancelada = true
            ..aviso = '${falla.name} no da el peso: se cancela su pelea con ${identical(falla, a) ? b.name : a.name}.';
          avisos.add(x.aviso);
        } else {
          x.aviso = '${falla.name} no da el peso: pelea igual, con multa del 20% de su bolsa para el rival.';
          avisos.add(x.aviso);
        }
      }
      peleas.add(x);
    }
    p.cartel = [];
    return nocheEnCurso = NocheEnCurso(
      evento: e,
      peleas: peleas,
      publico: publico,
      aforo: tipo.aforo,
      entradas: entradas,
      comision: (entradas * sede.tasa / 100).round(),
      bar: (publico * kBarPorEspectador * sede.precio).round(),
      tiron: tiron,
      hayTitulo: hayTitulo,
      avisos: avisos,
    );
  }

  /// Se pelea una pelea de la noche. Con [jugada], la pelea que viviste en
  /// la esquina; si no, se disputa sola. Devuelve la pelea, ya resuelta.
  PeleaDeLaNoche? resolverPeleaDeLaNoche(int i, {FightEngine? jugada, Random? rng}) {
    final NocheEnCurso? n = nocheEnCurso;
    final Promotora? p = _promo;
    if (n == null || p == null || i < 0 || i >= n.peleas.length) return null;
    final PeleaDeLaNoche x = n.peleas[i];
    if (x.resuelta) return x;
    final Random r = rng ?? _rng;
    final Fighter? a = delMundo(x.a), b = delMundo(x.b);
    if (a == null || b == null) {
      x
        ..cancelada = true
        ..aviso = 'Se cae la pelea entre ${x.a} y ${x.b}.';
      return x;
    }
    final League liga = League(
        name: p.nombre, acronym: p.siglas, region: '', prestige: p.prestigio, basePurse: 0, minReputation: 0);
    final bool interina = peleasInterinas.remove('${a.name}|${b.name}') | peleasInterinas.remove('${b.name}|${a.name}');
    revanchasPedidas
      ..remove('${a.name}|${b.name}')
      ..remove('${b.name}|${a.name}');
    // Los tuyos del establo: el plan y llegar cansado cuentan, como en
    // cualquier pelea del establo.
    final List<(Fighter, int)> ajustes = [];
    for (final f in [a, b]) {
      if (!esCompanero(f.name) || jugada != null) continue;
      final EstadoEnElGimnasio s = estadoEnElGimnasio(f.name);
      final Fighter otro = identical(f, a) ? b : a;
      final PlanDeEstablo? plan = planesDelEstablo[f.name];
      final int extra = (plan != null ? encajeDelPlan(plan, f, otro) : 0) +
          (rivalesEstudiados.remove(f.name) ? bonusDelEstudio(curso: cursos.contains(CursoDeEntrenador.analisisDeVideo)) : 0) -
          (s.fatiga > 50 ? ((s.fatiga - 50) / 8).round() : 0);
      f.fightIq += extra;
      ajustes.add((f, extra));
    }
    final (g, perdedor, metodo, asalto, momento) = jugada != null
        ? _asentarEnElMundo(jugada, a, b, liga, r, titulo: x.titulo || interina)
        : _disputarEnElMundo(a, b, liga, r, titulo: x.titulo || interina);
    for (final (f, extra) in ajustes) {
      f.fightIq -= extra;
    }
    x
      ..ganador = g.name
      ..metodo = switch (metodo) { MetodoPronosticado.ko => 'KO', MetodoPronosticado.sumision => 'SUB', _ => 'DEC' }
      ..asalto = asalto
      ..momento = momento;
    if (interina) {
      interinos[g.weightClass] = g.name;
      x.notas.add('${g.name}, campeón interino de ${p.siglas}.');
    }
    if (metodo == MetodoPronosticado.decision && r.nextDouble() < kProbDePolemica) {
      revanchasPedidas.add('${perdedor.name}|${g.name}');
      p.fans = max(0, p.fans - p.fans ~/ 100);
      x.notas.add('Decisión polémica entre ${g.name} y ${perdedor.name}: el público protesta y ${perdedor.name} pide la revancha.');
    }
    final ContratoDePeleador? cg = p.contratos[g.name], cp = p.contratos[perdedor.name];
    n.bolsas += (((cg?.bolsa ?? bolsaDeMercado(g)) * 2 + (cp?.bolsa ?? bolsaDeMercado(perdedor))) *
            (100 + subidaPorLaAsociacion) /
            100)
        .round();
    if (metodo != MetodoPronosticado.decision) n.finales++;
    p.rachas[g.name] = (p.rachas[g.name] ?? 0) + 1;
    p.rachas[perdedor.name] = 0;
    for (final (ContratoDePeleador? c, bool gano) in [(cg, true), (cp, false)]) {
      if (c == null) continue;
      c
        ..peleas = max(0, c.peleas - 1)
        ..ultimaPelea = _mesAbs
        ..animo = (c.animo + (gano ? 6 : 1) + (p.bonoDeLaNoche > 0 ? 4 : 0)).clamp(0, 100);
    }
    // Lesiones: quien cae por KO, unos meses fuera; y a veces cualquiera.
    final double lesion = p.tiene(PuestoDePersonal.medico) ? 0.05 : 0.1;
    if (metodo == MetodoPronosticado.ko) cp?.bajaHasta = _mesAbs + 3 + r.nextInt(3);
    if (r.nextDouble() < lesion) cg?.bajaHasta = max(cg.bajaHasta, _mesAbs + 1 + r.nextInt(3));
    if (x.titulo) {
      final String? antes = p.campeones[g.weightClass];
      p.campeones[g.weightClass] = g.name;
      if (antes != g.name) x.notas.add('${g.name}, nuevo campeón de ${p.siglas}.');
      p.masCampeones = max(p.masCampeones, p.campeones.length);
    }
    // La cara de la promotora: si gana, llega gente; si pierde, se va.
    if (p.cara == g.name) {
      final int llegan = max(50, p.fans ~/ 50);
      p.fans += llegan;
      x.notas.add('${g.name}, la cara de ${p.siglas}, gana: ${cifraCorta(llegan)} aficionados nuevos.');
    } else if (p.cara == perdedor.name) {
      final int sevan = p.fans ~/ 25;
      p.fans = max(0, p.fans - sevan);
      x.notas.add('Cae ${perdedor.name}, la cara de ${p.siglas}: ${cifraCorta(sevan)} aficionados se van.');
    }
    // El torneo.
    if (p.torneo?.esCruce(g.name, perdedor.name) ?? false) {
      final TorneoDePromotora t = p.torneo!;
      t
        ..pasan.add(g.name)
        ..resultados.add('${t.nombreDeLaRonda}: ${g.name} gana a ${perdedor.name}');
      x.notas.add(t.enLaFinal
          ? '${g.name} gana la final del torneo a ${perdedor.name}.'
          : '${g.name} pasa de ronda en el torneo.');
      _revisarElTorneo(x.notas);
    }
    // Los tuyos del establo: ánimo, química, cansancio, tu parte de la bolsa.
    final List<String> deLaEsquina = [];
    for (final f in [g, perdedor]) {
      if (!esCompanero(f.name)) continue;
      final bool gano = identical(f, g);
      final EstadoEnElGimnasio s = estadoEnElGimnasio(f.name);
      s
        ..fatiga = 30
        ..animo = (s.animo + (gano ? (x.titulo ? 15 : 8) : -8) + (jugada != null ? 3 : 0)).clamp(0, 100);
      if (!gano && metodo == MetodoPronosticado.ko) s.baja = max(s.baja, 10);
      quimica = (quimica + (gano ? 2 : -1)).clamp(0, 100);
      planesDelEstablo.remove(f.name);
      sparringInvitado.remove(f.name);
      campamentoFueraDelEstablo.remove(f.name);
      entrenamientosAbiertos.remove(f.name);
      if (gano) {
        entrenador?.victoriasDelEstablo++;
      } else {
        entrenador?.derrotasDelEstablo++;
      }
      if (jugada != null) {
        if (gano) {
          entrenador?.victorias++;
        } else {
          entrenador?.derrotas++;
        }
      }
      // Tu 10% de su bolsa (la de victoria es doble), que pagas tú mismo.
      final int bolsaSuya = gano ? (cg?.bolsa ?? bolsaDeMercado(f)) * 2 : (cp?.bolsa ?? bolsaDeMercado(f));
      final int parte = (bolsaSuya * kParteDelEntrenador).round();
      if (parte > 0) apuntar('Bolsas del establo', parte);
      deLaEsquina.add(jugada != null
          ? (gano ? 'Contigo en la esquina, ${f.name} gana.' : 'Contigo en la esquina, ${f.name} pierde.')
          : (gano ? 'Con tu ayudante en la esquina, ${f.name} gana.' : 'Con tu ayudante en la esquina, ${f.name} pierde.'));
    }
    _peleaDeUnCompanero(g, perdedor, liga, titulo: x.titulo);
    // La despedida: tras su última pelea en casa, se va a la grande.
    for (final f in [g, perdedor]) {
      final (String, int, int)? d = p.despedidas[f.name];
      if (d != null) x.notas.add(_traspasar(f.name, d.$1, d.$2, trasDespedirse: true));
    }
    n.avisos.addAll(x.notas);
    x.notas.addAll(deLaEsquina);
    return x;
  }

  /// Termina la noche: lo que quede se pelea solo y se cierran las cuentas.
  CuentasDelEvento? terminarLaNoche({Random? rng}) {
    final NocheEnCurso? n = nocheEnCurso;
    if (n == null) return null;
    final Random r = rng ?? _rng;
    for (int? i = n.siguiente; i != null; i = n.siguiente) {
      resolverPeleaDeLaNoche(i, rng: r);
    }
    return _cerrarLaNoche(r);
  }

  CuentasDelEvento? _cerrarLaNoche(Random r) {
    final SegundaVida? v = segundaVida;
    final Promotora? p = _promo;
    final NocheEnCurso? n = nocheEnCurso;
    if (v == null || p == null || n == null) return null;
    nocheEnCurso = null;
    final EventoProgramado e = n.evento;
    final TipoDeRecinto tipo = kTiposDeRecinto[e.recinto.clamp(0, kTiposDeRecinto.length - 1)];
    final Ciudad sede = _ciudadPorNombre(e.ciudad);
    final List<PeleaDeLaNoche> peleadas = [for (final x in n.peleas) if (!x.cancelada && x.ganador != null) x];
    final int prestigioAntes = p.prestigio;
    // Sin la estelar, la tele paga menos y se devuelven entradas.
    final bool sinEstelar = estelarCaida;
    estelarCaida = false;
    final int tv = ((p.tele?.porEvento ?? 0) * (sinEstelar ? kTeleSinEstelar : 1.0)).round();
    final int devoluciones = sinEstelar ? (n.entradas * kDevolucionesSinEstelar).round() : 0;
    final int entradas = n.entradas - devoluciones;
    int compras = e.ppv && puedeHacerPpv
        ? comprasDePpv(tironDelCartel: n.tiron, prestigio: p.prestigio, fans: p.fans, rng: r)
        : 0;
    // La piratería se come compras: menos con el servicio que la persigue.
    final int pirateadas = (compras * perdidaPorPirateria(servicio: antipirateria)).round();
    compras -= pirateadas;
    final int ingresoPpv = compras * kPpvPorCompra;
    final int patrocinio = patrocinioDelEvento(p.prestigio) + p.patrocinios.fold(0, (a, x) => a + x.porEvento);
    final int seguro = n.peleas.length * 2 * kSeguroPorPeleador;
    final int alquiler = (tipo.alquiler * sede.coste).round();
    final int produccion = (tipo.produccion * sede.coste * produccionPorEquipo(p.equipo)).round();
    final int viajes = viajesDelCartel(sede, n.peleas.expand((c) => [c.a, c.b]));
    final int licencia = p.licencias.contains(sede.pais) ? 0 : licenciaDePais(sede);
    final int canon = canonDeLaSede(sede, p.prestigio);
    final int bonos = p.bonoDeLaNoche * 2;
    final List<String> textos = [
      for (final x in peleadas)
        if (x.ganador == x.a)
          (x.titulo
              ? '${x.a} gana a ${x.b} (título): ${_metodoEnTexto(x.metodo)}, asalto ${x.asalto}'
              : '${x.a} gana a ${x.b}: ${_metodoEnTexto(x.metodo)}, asalto ${x.asalto}')
        else
          (x.titulo
              ? '${x.b} gana a ${x.a} (título): ${_metodoEnTexto(x.metodo)}, asalto ${x.asalto}'
              : '${x.b} gana a ${x.a}: ${_metodoEnTexto(x.metodo)}, asalto ${x.asalto}'),
    ];
    final List<String> avisos = [
      ...n.avisos,
      if (devoluciones > 0) 'Sin la estelar, la tele paga un 30% menos y devuelves \$${cifraCorta(devoluciones)} en entradas.',
      if (pirateadas > 0)
        antipirateria
            ? 'La piratería se come ${cifraCorta(pirateadas)} compras del PPV, pese al servicio que la persigue.'
            : 'La piratería se come ${cifraCorta(pirateadas)} compras del PPV. Un servicio antipiratería lo frenaría.',
    ];
    final cuentas = CuentasDelEvento(
      publico: n.publico,
      entradas: entradas,
      tv: tv,
      patrocinio: patrocinio,
      bar: n.bar,
      bolsas: n.bolsas,
      recinto: alquiler,
      produccion: produccion,
      promocion: e.promocion,
      seguro: seguro,
      comision: n.comision,
      viajes: viajes,
      licencia: licencia,
      canon: canon,
      ppv: ingresoPpv,
      bonos: bonos,
      peleas: textos,
      avisos: avisos,
    );
    for (final (String c, int i) in [
      ('Entradas', entradas),
      ('Tele', tv),
      ('PPV', ingresoPpv),
      ('Patrocinio', patrocinio),
      ('Bar y merchandising', n.bar),
      ('Canon de la sede', canon),
      ('Bolsas', -n.bolsas),
      ('Bonos', -bonos),
      ('Recinto', -alquiler),
      ('Producción', -produccion),
      ('Promoción', -e.promocion),
      ('Seguro médico', -seguro),
      ('Comisión atlética', -n.comision),
      ('Viajes', -viajes),
      ('Licencias', -licencia),
    ]) {
      p.apuntar(year, month, c, i);
    }
    p.licencias.add(sede.pais);
    if (p.anoDeLosEventos != year) {
      p
        ..anoDeLosEventos = year
        ..eventosDelAno = 0;
    }
    p.eventosDelAno++;
    p.eventos++;
    p.ultimoEvento = _mesAbs;
    p.mejorEntrada = max(p.mejorEntrada, n.publico);
    // Los aficionados: los que fueron, y los que lo vieron por la tele.
    final int nuevos = (n.publico * 0.4 + (tv > 0 ? p.prestigio * 40 : 0) + compras * 0.3).round();
    p.fans += nuevos;
    p.fansPorPais[sede.pais] = (p.fansPorPais[sede.pais] ?? 0) + (n.publico * 0.5).round();
    // El prestigio: llenar siempre suma; las guerras, los cinturones, la
    // tele y el PPV suman si hay sitio para crecer.
    final double lleno = n.publico / tipo.aforo;
    final int sube = (n.finales >= peleadas.length ~/ 2 + 1 ? 1 : 0) +
        (n.hayTitulo ? 1 : 0) +
        (tv > 0 ? 1 : 0) +
        (compras > 0 ? 1 : 0) +
        (tipo.aforo >= 7000 && lleno >= 0.8 ? 1 : 0);
    final int dp = (lleno >= 0.9 ? 1 : 0) +
        (lleno < 0.5 ? -2 : 0) +
        [for (int i = 0; i < sube; i++) subeElPrestigio(p.prestigio, r)].where((x) => x).length;
    p.prestigio = (p.prestigio + dp).clamp(0, kPrestigioMaximo);
    // La semana de pelea, la co-promoción: se paga después.
    if (ruedaDePrensa) {
      p.apuntar(year, month, 'Semana de pelea', -costeDeLaRuedaDePrensa(p.prestigio));
    }
    if (caraACara && r.nextDouble() < kProbDeTangana) {
      p.apuntar(year, month, 'Multas de la comisión', -kMultaDeTangana);
      avisos.add('El cara a cara acaba en tangana: la comisión te multa con \$${cifraCorta(kMultaDeTangana)}. Se habla de la pelea.');
    }
    if (coPromocionCon != null && cuentas.resultado > 0) {
      final int socio = (cuentas.resultado * kParteDelSocio).round();
      p.apuntar(year, month, 'Parte del socio', -socio);
      avisos.add('Co-promoción con $coPromocionCon: se lleva \$${cifraCorta(socio)} del beneficio.');
    }
    if (patrocinadorPrincipal && p.prestigio >= kPrestigioParaPatrocinadorPrincipal) {
      p.apuntar(year, month, 'Patrocinador principal', pagoDelPatrocinadorPrincipal(p.prestigio));
      avisos.add('El patrocinador principal pone nombre a la noche: \$${cifraCorta(pagoDelPatrocinadorPrincipal(p.prestigio))}.');
    }
    if (derechosHasta >= _mesAbs) {
      p.apuntar(year, month, 'Derechos internacionales', derechosPorEvento(p.prestigio));
    }
    ruedaDePrensa = false;
    caraACara = false;
    coPromocionCon = null;
    patrocinadorPrincipal = false;
    _miraLaUfa(p);
    v.apunta('${e.nombre} en ${sede.ciudad}: ${cifraCorta(n.publico)} espectadores'
        '${compras > 0 ? ' y ${cifraCorta(compras)} compras de PPV' : ''}. '
        '${cuentas.resultado >= 0 ? 'Ganas' : 'Pierdes'} \$${cifraCorta(cuentas.resultado.abs())}.');
    for (final a in avisos) {
      v.apunta(a);
    }
    if (p.prestigio >= 40) {
      _addSocialNews('${p.nombre} llena ${sede.ciudad}: ${cifraCorta(n.publico)} personas'
          '${n.hayTitulo ? ' y cinturón en juego' : ''}.');
    }
    revisarLasMetas();
    ultimaNoche = NocheDelEvento(
      nombre: e.nombre,
      ciudad: sede.ciudad,
      recinto: tipo.nombre,
      ano: year,
      mes: month,
      dia: _diaDelMes,
      publico: n.publico,
      aforo: tipo.aforo,
      prestigioAntes: prestigioAntes,
      prestigioDespues: p.prestigio,
      fansNuevos: nuevos,
      peleas: n.peleas,
      cuentas: cuentas,
    );
    return cuentas;
  }

  String _metodoEnTexto(String m) => switch (m) {
        'KO' => nombreDelMetodoPronosticado(MetodoPronosticado.ko),
        'SUB' => nombreDelMetodoPronosticado(MetodoPronosticado.sumision),
        _ => nombreDelMetodoPronosticado(MetodoPronosticado.decision),
      };

  // ── EL OFICIO DE PROMOTOR (lib/promotora_pro.dart) ────────────────────

  PrecioDeEntradas precioDeLasEntradas = PrecioDeEntradas.normal;
  PoliticaDePeso politicaDePeso = PoliticaDePeso.multa;

  /// La semana de pelea del próximo evento.
  bool ruedaDePrensa = false;
  bool caraACara = false;

  bool programaDeSalud = false;
  bool plataformaPropia = false;
  int suscriptores = 0;
  bool contenidoActivo = false;
  int ultimoFanFest = -99;

  /// La promotora con la que co-promocionas el próximo evento.
  String? coPromocionCon;

  /// Las peleas del cartel que son por un cinturón interino ("a|b").
  Set<String> peleasInterinas = {};

  /// Los campeones interinos de cada peso.
  Map<String, String> interinos = {};

  /// Las revanchas que pide el público ("perdedor|ganador").
  Set<String> revanchasPedidas = {};

  void ponerPrecioDeLasEntradas(PrecioDeEntradas x) => precioDeLasEntradas = x;
  void ponerPoliticaDePeso(PoliticaDePeso x) => politicaDePeso = x;
  void ponerSemanaDePelea({bool? rueda, bool? caraACara}) {
    if (rueda != null) ruedaDePrensa = rueda;
    if (caraACara != null) this.caraACara = caraACara;
  }

  void cambiarProgramaDeSalud(bool si) => programaDeSalud = si;
  void cambiarContenido(bool si) => contenidoActivo = si;

  /// Lanzas tu propia plataforma de streaming.
  String lanzarPlataforma() {
    final Promotora? p = _promo;
    if (p == null) return '';
    if (plataformaPropia) return 'Ya tienes tu plataforma.';
    if (p.prestigio < kPrestigioParaPlataforma) {
      return 'Para tener plataforma propia hace falta $kPrestigioParaPlataforma de prestigio: tienes ${p.prestigio}.';
    }
    if (p.caja < kCosteDeLaPlataforma) return 'La caja no llega: cuesta \$${cifraCorta(kCosteDeLaPlataforma)}.';
    p.apuntar(year, month, 'Plataforma', -kCosteDeLaPlataforma);
    plataformaPropia = true;
    _addSocialNews('${p.nombre} lanza su propia plataforma de streaming.');
    return 'Sale tu plataforma: los suscriptores llegan con tus aficionados y tus eventos.';
  }

  /// Un fan fest en una ciudad: más aficionados allí.
  String hacerFanFest(Ciudad c) {
    final Promotora? p = _promo;
    if (p == null) return '';
    if (_mesAbs - ultimoFanFest < kMesesEntreFanFests) return 'Hiciste uno hace poco: deja pasar unos meses.';
    if (p.caja < kCosteDelFanFest) return 'La caja no llega: cuesta \$${cifraCorta(kCosteDelFanFest)}.';
    p.apuntar(year, month, 'Fan fest', -kCosteDelFanFest);
    ultimoFanFest = _mesAbs;
    final int nuevos = 400 + (p.fansPorPais[c.pais] ?? 0) ~/ 6;
    p.fansPorPais[c.pais] = (p.fansPorPais[c.pais] ?? 0) + nuevos;
    p.fans += nuevos;
    return 'Fan fest en ${c.ciudad}: ${cifraCorta(nuevos)} aficionados nuevos en ${c.pais}.';
  }

  /// Las promotoras con las que puedes co-promocionar: de un prestigio
  /// parecido al tuyo (25 arriba o abajo).
  List<String> sociosPosibles() {
    final Promotora? p = _promo;
    if (p == null) return const [];
    return [
      for (final x in availableLeagues)
        if (x.acronym != 'IMAF' && x.acronym != 'DWC' && x.acronym != 'UFA' && ligaActiva(x) &&
            (x.prestige - p.prestigio).abs() <= 25)
          x.siglas,
    ];
  }

  /// Co-promocionas el próximo evento con [siglas].
  String coPromocionar(String? siglas) {
    if (siglas != null && !sociosPosibles().contains(siglas)) return 'Esa promotora no quiere ir contigo.';
    coPromocionCon = siglas;
    return siglas == null
        ? 'El próximo evento es solo tuyo.'
        : 'El próximo evento, con $siglas: más público y nombres, y se lleva el ${(kParteDelSocio * 100).round()}% del beneficio.';
  }

  /// Los pesos donde el campeón está lesionado: se puede montar un interino.
  List<String> pesosParaInterino() {
    final Promotora? p = _promo;
    if (p == null) return const [];
    return [
      for (final e in p.campeones.entries)
        if ((p.contratos[e.value]?.lesionado(_mesAbs) ?? false) && !interinos.containsKey(e.key)) e.key,
    ];
  }

  /// Montas la pelea por el cinturón interino de [peso]: los dos mejores
  /// disponibles de tu plantilla en ese peso.
  String montarInterino(String peso) {
    final Promotora? p = _promo;
    if (p == null || !pesosParaInterino().contains(peso)) return '';
    if (p.cartel.length >= kPeleasPorCartel) return 'El cartel está lleno.';
    final List<Fighter> pool = [
      for (final n in p.contratos.keys)
        if (delMundo(n) case final Fighter f)
          if (f.weightClass == peso && f.name != p.campeones[peso] && _disponible(f) &&
              !p.cartel.any((x) => x.a == f.name || x.b == f.name))
            f,
    ]..sort((a, b) => nivelDe(b).compareTo(nivelDe(a)));
    if (pool.length < 2) return 'No tienes a dos disponibles en ese peso para el interino.';
    p.cartel.add(PeleaDelCartel(pool[0].name, pool[1].name));
    peleasInterinas.add('${pool[0].name}|${pool[1].name}');
    return 'Cinturón interino: ${pool[0].name} contra ${pool[1].name}, en el próximo cartel.';
  }

  /// Cada mes: el programa de salud, la plataforma y el contenido.
  void _mesDelPromotor(Promotora p, SegundaVida v, Random r) {
    _mesDelPromotorMas(p, v, r);
    if (programaDeSalud) {
      p.apuntar(year, month, 'Programa de salud', -costeDelProgramaDeSalud(p.prestigio));
      if (p.prestigio < 90 && r.nextDouble() < 0.15) p.prestigio++;
    }
    if (plataformaPropia) {
      final int objetivo = suscriptoresObjetivo(p.fans);
      suscriptores += ((objetivo - suscriptores) * 0.25).round();
      p.apuntar(year, month, 'Plataforma', suscriptores * kCuotaDeSuscripcion - kGastoDeLaPlataforma);
    }
    if (contenidoActivo) {
      p.apuntar(year, month, 'Contenido', -kCosteDelContenido);
      p.fans += max(50, p.fans ~/ 50);
    }
    // El campeón ya está sano: el interino espera la unificación.
    for (final peso in [...interinos.keys]) {
      final String? campeon = p.campeones[peso];
      final String interino = interinos[peso]!;
      // El interino ya no está: se acaba el interinato.
      if (!p.contratos.containsKey(interino)) {
        interinos.remove(peso);
        continue;
      }
      // El campeón se ha ido: el interino pasa a campeón (antes le decía que
      // ya podía unificar contra un campeón que no existía).
      if (campeon == null) {
        p.campeones[peso] = interino;
        interinos.remove(peso);
        v.apunta('$interino, campeón interino, pasa a campeón de ${p.siglas} en ${nombrePeso(peso)}: el cinturón estaba vacante.');
        continue;
      }
      if (!(p.contratos[campeon]?.lesionado(_mesAbs) ?? false)) {
        v.apunta('$interino, campeón interino, ya puede unificar contra $campeon.');
        interinos.remove(peso);
      }
    }
  }

  // ========================================================================
  // --- VEINTE MÁS DE REALISMO (lib/realismo.dart) ---
  // ========================================================================

  // ── El peleador: envergadura y guardia ──

  /// Lo que la envergadura y la guardia dan esta noche (en golpeo), con su
  /// texto para el pesaje.
  String _alcanceYGuardiaEnElPesaje(Fighter rival) {
    final Fighter yo = currentFighter;
    final int alcance = ventajaDeAlcance(yo, rival);
    final int guardia = ventajaDeGuardia(yo, rival);
    _aplicarModCorte('striking', alcance + guardia);
    final int dif = envergaduraDe(yo) - envergaduraDe(rival);
    return [
      if (alcance > 0) 'Le sacas $dif cm de envergadura: tu jab llega antes (+$alcance golpeo).',
      if (alcance < 0) 'Te saca ${-dif} cm de envergadura: tendrás que acortar distancia ($alcance golpeo).',
      if (guardia > 0) 'Eres zurdo y ${rival.name} no está acostumbrado (+$guardia golpeo).',
      if (guardia < 0) '${rival.name} es zurdo: te cuesta encontrarle el ángulo ($guardia golpeo).',
    ].join('\n');
  }

  // ── El peleador: pelear lesionado a escondidas ──

  /// La lesión que acaba de salir a pocos días de la pelea, por decidir
  /// (avances de baja). 0: nada que decidir.
  int lesionPorDecidir = 0;

  /// La lesión que escondes para pelear (avances de baja). 0: peleas sano.
  int peleaTocado = 0;

  /// Si la lesión que tira la pelea se puede esconder: profesional, con la
  /// pelea firmada y una baja corta.
  bool _sePuedeEsconder(int baja) =>
      isProfessional &&
      scheduledFight != null &&
      scheduledFight?.isKotsFight != true &&
      pendingEvent == null &&
      baja <= kBajaQueSeEsconde;

  RandomEvent eventoDeLesionOculta() => RandomEvent(
        'UNA LESIÓN A DÍAS DE LA PELEA',
        'Te has hecho daño entrenando: ${lesionPorDecidir * 2} días de baja. Solo lo sabéis tu equipo y tú. '
            'Puedes callártelo y pelear tocado, o decirlo y que se caiga la pelea.',
        'Callar y pelear',
        'Decirlo',
        (m) => m.esconderLesion(true),
        (m) => m.esconderLesion(false),
      );

  /// [callar]: peleas tocado. Si no, lo dices y se cae la pelea.
  String esconderLesion(bool callar) {
    final int baja = lesionPorDecidir;
    lesionPorDecidir = 0;
    if (baja <= 0) return '';
    final ScheduledFight? s = scheduledFight;
    if (callar && s != null) {
      peleaTocado = baja;
      return 'Te lo callas y entrenas con dolor. En la jaula pelearás tocado: −${castigoPorPelearTocado(baja)} '
          'golpeo, cardio y barbilla. Y el médico de la comisión puede verlo en la revisión del pesaje.';
    }
    injuredWeeks = max(injuredWeeks, baja);
    if (s == null) return 'Lo dices: ${baja * 2} días de baja.';
    final String rival = s.opponent.name;
    scheduledFight = null;
    assignedReferee = null;
    _addSocialNews('${currentFighter.name} se lesiona entrenando y se cae de su pelea con $rival.');
    return 'Lo dices. Se cae la pelea con $rival, pero te curas bien: ${baja * 2} días de baja.';
  }

  /// La revisión médica del pesaje: lo que escondes se puede ver.
  String _revisionMedica(Random rng) {
    final int baja = peleaTocado;
    final ScheduledFight? s = scheduledFight;
    if (baja <= 0 || s == null) return '';
    if (rng.nextDouble() < kProbDeQueLoVeanEnLaRevision) {
      final String rival = s.opponent.name;
      peleaTocado = 0;
      _cancelarPeleaPorPeso();
      injuredWeeks = max(injuredWeeks, baja + 2);
      bonusReputation -= 3;
      promoterSatisfaction = (promoterSatisfaction - 10).clamp(0, 100);
      _addSocialNews('El médico de la comisión retira a ${currentFighter.name} en la revisión: escondía una lesión. '
          'Se cae la pelea con $rival.');
      if (!isProfessional) {
        _fueraDelImaf(porPeso: false);
        return 'El médico de la revisión ve la lesión que escondías: no te deja pelear.\n'
            '${_textoFueraDelImaf(porPeso: false)}';
      }
      return 'EL MÉDICO LO VE. En la revisión te encuentra la lesión que escondías y no te deja pelear. Se cae '
          'la pelea con $rival, la promotora no está contenta y la prensa lo cuenta.';
    }
    final int c = castigoPorPelearTocado(baja);
    _aplicarModCorte('striking', -c);
    _aplicarModCorte('cardio', -c);
    _aplicarModCorte('chin', -c);
    return 'Pasas la revisión médica sin que vean la lesión. Esta noche peleas tocado: −$c golpeo, cardio y barbilla.';
  }

  /// Tras la pelea: lo que escondías puede haber empeorado.
  void _trasPelearTocado(Random r) {
    final int baja = peleaTocado;
    if (baja <= 0) return;
    peleaTocado = 0;
    if (r.nextDouble() < probDeQueEmpeore(baja)) {
      injuredWeeks = max(injuredWeeks, baja * 3);
      _addSocialNews('${currentFighter.name} sale de la jaula con una lesión que arrastraba de antes: '
          '${injuredWeeks * 2} días de baja.');
      alBuzon('Médico', 'La lesión que escondiste ha empeorado en la jaula: ${injuredWeeks * 2} días de baja.');
    } else {
      injuredWeeks = max(injuredWeeks, baja);
      alBuzon('Médico', 'La lesión que escondiste aguanta: ${baja * 2} días de baja para curarla bien.');
    }
  }

  // ── El peleador: el peso con memoria ──

  /// Pesos fallados con cada promotora (por siglas). Cada año se olvida uno.
  Map<String, int> fallosConLaPromotora = {};

  /// Pesajes buenos seguidos desde el último fallado.
  int pesosBuenosSeguidos = 0;

  /// Sin pelea por el título hasta dar el peso dos veces seguidas.
  bool sinTituloPorPeso = false;

  /// Quinto peso fallado con la pelea en pie: rescinden después de pelear.
  bool rescisionPendiente = false;

  /// Lo que apunta la promotora de un peso fallado: castigos que suben y,
  /// solo al quinto, la rescisión. Devuelve su aviso.
  String _memoriaDelPeso() {
    final League? l = currentLeague;
    if (l == null || !isProfessional || scheduledFight?.isKotsFight == true) return '';
    final int n = (fallosConLaPromotora[l.acronym] ?? 0) + 1;
    fallosConLaPromotora[l.acronym] = n;
    pesosBuenosSeguidos = 0;
    final int extra = multaExtraPorReincidir(n);
    if (extra > 0 && scheduledFight != null) activePursePenalty = min(60, activePursePenalty + extra);
    if (n >= 3) sinTituloPorPeso = true;
    final String aviso = avisoDeLaPromotora(n, l.siglas);
    if (aviso.isNotEmpty) alBuzon(l.siglas, aviso);
    if (n < kFallosParaRescindir) return aviso;
    if (scheduledFight == null) return '$aviso\n${_rescindirPorPeso()}';
    rescisionPendiente = true;
    return '$aviso\nEsta pelea es la última con ella.';
  }

  /// Un pesaje bueno: al segundo seguido, vuelves a optar al título.
  void _pesoBueno() {
    final League? l = currentLeague;
    if (l == null) return;
    pesosBuenosSeguidos++;
    if (sinTituloPorPeso && pesosBuenosSeguidos >= kPesosBuenosParaElTitulo) {
      sinTituloPorPeso = false;
      alBuzon(l.siglas, 'Has dado el peso dos veces seguidas: la ${l.siglas} vuelve a contar contigo para el título.');
    }
  }

  /// El caso extremo: la promotora rompe tu contrato.
  String _rescindirPorPeso() {
    rescisionPendiente = false;
    final League? l = currentLeague;
    if (l == null) return '';
    rachaParaVolver[l.acronym] = l.acronym == 'UFA' ? 3 : 2;
    promoterSatisfaction = (promoterSatisfaction - 35).clamp(0, 100);
    currentLeague = null;
    currentLeagueOffer = null;
    currentOffer = null;
    fightsLeftOnContract = 0;
    // Si vuelves algún día, se acuerdan: llegas con dos.
    fallosConLaPromotora[l.acronym] = 2;
    sinTituloPorPeso = false;
    pesosBuenosSeguidos = 0;
    _addSocialNews('${l.name} rescinde el contrato de ${currentFighter.name}: cinco pesos fallados. Agente libre.');
    return '${l.name} rescinde tu contrato: eres agente libre.';
  }

  /// Con el título vetado por el peso, la promotora no te da al campeón: te
  /// da al mejor aspirante que esté libre.
  Fighter _sinElCinturon(Fighter rival, List<Fighter> roster, Random rng) {
    if (!sinTituloPorPeso || rival.rank != 0) return rival;
    final Fighter yo = currentFighter;
    final List<Fighter> otros = [
      for (final x in roster)
        if (x.rank >= 1 && x.rank <= 10 && x.weightClass == yo.weightClass && x.name != yo.name &&
            puedePelear(x, year, month))
          x,
    ]..sort((a, b) => a.rank.compareTo(b.rank));
    return otros.firstOrNull ?? _generateLeagueLevelFighter(yo, currentLeague!, rng);
  }

  // ── El peleador: la ropa de las grandes ──

  /// Lo que paga la promotora por vestir su ropa en la pelea de hoy.
  void _pagoDeLaRopa() {
    final League? l = currentLeague;
    if (l == null || !kLigasConRopaOficial.contains(l.acronym)) return;
    final int peleas = currentFighter.history.where((r) => r.leagueName == l.name).length;
    final int pago = pagoPorVestimenta(peleas, campeon: currentFighter.rank == 0, liga: l.acronym);
    apuntar('Ropa de la promotora', pago);
    alBuzon(l.siglas, 'Por salir con la ropa oficial de la ${l.siglas}: \$${cifraCorta(pago)}. '
        'Tus marcas no salen en la jaula y pagan un 25% menos mientras estés aquí.');
  }

  // ── El peleador: el idioma ──

  /// Lo aprendido de cada idioma, de 0 a 100.
  Map<String, int> idiomas = {};

  /// El idioma que estudias ahora, si alguno.
  String? claseDeIdioma;

  /// Los idiomas que se pueden estudiar.
  static const List<String> idiomasQueSeEstudian = [kIngles, kPortugues, kEspanol];

  bool hablasIdioma(String idioma) =>
      idioma.isEmpty || idioma == idiomaDe(paisDelJugador) || (idiomas[idioma] ?? 0) >= 100;

  /// Te apuntas a clases de [idioma] (null: las dejas).
  String apuntarseAClases(String? idioma) {
    if (idioma == null) {
      claseDeIdioma = null;
      return 'Dejas las clases de idiomas.';
    }
    if (hablasIdioma(idioma)) return 'Ya te defiendes en $idioma.';
    claseDeIdioma = idioma;
    return 'Te apuntas a la academia: $idioma, \$$kCosteDeLasClases al mes.';
  }

  /// Lo que cambia la pelea fuera según hables o no el idioma de allí.
  void _idiomaTrasLaPelea(ScheduledFight? pelea, int seguidoresAntes) {
    final String pais = pelea?.sede?.pais ?? '';
    if (pais.isEmpty || pais == paisDelJugador) return;
    final String idioma = idiomaDe(pais);
    if (idioma.isEmpty || idioma == idiomaDe(paisDelJugador)) return;
    final bool hablas = hablasIdioma(idioma);
    final Fighter f = currentFighter;
    final int ganados = f.socialMediaFollowers - seguidoresAntes;
    if (ganados > 0) {
      f.socialMediaFollowers = max(0, f.socialMediaFollowers + (ganados * (seguidoresPorIdioma(hablas: hablas) - 1)).round());
    }
    if (hablas) {
      alBuzon('Prensa', 'Das las entrevistas en $idioma: el público de $pais te adopta (más seguidores de esta pelea).');
    } else {
      apuntar('Traductor', -kCosteDelTraductor);
      alBuzon('Prensa', 'Sin hablar $idioma, las entrevistas se pierden en la traducción: menos seguidores, '
          'y el traductor cuesta \$$kCosteDelTraductor. Una academia de idiomas lo arregla.');
    }
  }

  /// El mes del peleador: las clases de idiomas.
  void mesDelPeleadorRealista() {
    if (scheduledFight == null) peleaTocado = 0;
    final String? c = claseDeIdioma;
    if (c == null) return;
    apuntar('Clases de idiomas', -kCosteDeLasClases);
    final int n = min(100, (idiomas[c] ?? 0) + avanceDelIdioma(currentFighter.charisma));
    idiomas[c] = n;
    if (n >= 100) {
      claseDeIdioma = null;
      alBuzon('Academia de idiomas', 'Ya te defiendes en $c: las entrevistas fuera ya no se pierden en la traducción.');
    }
  }

  // ── El entrenador: dos del establo en el mismo peso ──

  CruceEnElEstablo? cruceDelEstablo;

  /// Una promotora quiere cruzar a dos de los tuyos: se busca entre los que
  /// pelean en su liga y su peso.
  bool _quizaCruce(Fighter f, League liga, Random r) {
    if (cruceDelEstablo != null || r.nextInt(100) >= 12) return false;
    final Fighter? otro = equipo
        .where((x) =>
            !identical(x, f) &&
            x.weightClass == f.weightClass &&
            ligaDeEtiqueta(x.leagueTag) == liga.acronym &&
            !_enLaAgenda(x.name) &&
            puedePelear(x, year, month))
        .firstOrNull;
    if (otro == null) return false;
    cruceDelEstablo = CruceEnElEstablo(f.name, otro.name, liga.acronym, _mesAbs);
    alBuzon(liga.siglas, 'La ${liga.siglas} quiere enfrentar a ${f.name} y ${otro.name}, los dos de tu establo. '
        'Decide en Tu negocio.');
    return true;
  }

  String responderAlCruce(RespuestaAlCruce resp) {
    final CruceEnElEstablo? c = cruceDelEstablo;
    if (c == null) return '';
    cruceDelEstablo = null;
    final Fighter? a = delMundo(c.a), b = delMundo(c.b);
    final League? liga = _ligaPorSiglas(c.liga);
    if (a == null || b == null || liga == null || !esCompanero(a.name) || !esCompanero(b.name) ||
        _enLaAgenda(a.name) || _enLaAgenda(b.name)) {
      return 'El cruce ya no se puede hacer.';
    }
    switch (resp) {
      case RespuestaAlCruce.aceptar:
        final (int w, int mo, int y) = _fechaDentroDe(kAvisoMinimoDelEstablo + 4);
        final bool titulo = a.rank == 0 || b.rank == 0;
        agendaDelEstablo
          ..add(PeleaDelEstablo(
            peleador: a.name,
            rival: b.name,
            liga: liga.acronym,
            ano: y,
            mes: mo,
            semana: w,
            titulo: titulo,
            bolsa: bolsaDelEstablo(liga.basePurse, a.rank > 15 ? 99 : a.rank, titulo: titulo),
          ))
          ..sort((x, z) => x.avance.compareTo(z.avance));
        quimica = (quimica - kQuimicaPorCruce).clamp(0, 100);
        _addSocialNews('Guerra en el gimnasio de ${entrenador?.nombre ?? ''}: ${a.name} y ${b.name}, compañeros, '
            'se pelean en ${liga.siglas}.');
        return 'Aceptas: ${a.name} contra ${b.name}. Cobras de los dos, pero el vestuario se resiente '
            '(−$kQuimicaPorCruce química).';
      case RespuestaAlCruce.cambiarDePeso:
        final String? arriba = categoriaVecina(b.weightClass, 1);
        if (arriba == null) return '${b.name} no tiene a qué peso subir.';
        if (_noPuedeCambiarDePeso(b.name) case final String no) return no;
        final String antes = b.weightClass;
        b
          ..weightClass = arriba
          ..rank = 99;
        _dejaSuPeso(b, antes);
        _leagueRosters.clear();
        final EstadoEnElGimnasio s = estadoEnElGimnasio(b.name);
        s.animo = max(0, s.animo - 4);
        return '${b.name} sube a ${_nombreCategoria(arriba)} para no cruzarse con ${a.name}. Empieza de cero allí.';
      case RespuestaAlCruce.negarte:
        for (final n in [a.name, b.name]) {
          final EstadoEnElGimnasio s = estadoEnElGimnasio(n);
          s.animo = max(0, s.animo - 3);
        }
        return 'Te niegas. La ${liga.siglas} les buscará otros rivales, pero no le ha gustado, y a ellos tampoco esperar.';
    }
  }

  // ── El entrenador: el circuito amateur ──

  Map<String, PalmaresAmateur> amateur = {};
  Map<String, int> ultimoTorneoAmateur = {};

  /// Los de tu establo que aún pueden ir al amateur.
  List<Fighter> paraElAmateur() => [for (final f in equipo) if (puedeIrAlAmateur(f)) f];

  String inscribirEnElAmateur(String nombre, {Random? rng}) {
    final Fighter? f = equipo.where((x) => x.name == nombre).firstOrNull;
    if (f == null || !puedeIrAlAmateur(f)) return 'Al amateur solo van los que no han peleado como profesionales.';
    if ((ultimoTorneoAmateur[nombre] ?? -99) >= _mesAbs - 1) return '$nombre fue a un torneo hace nada: que descanse.';
    if (estadoEnElGimnasio(nombre).baja > 0) return '$nombre está de baja.';
    if (money < kInscripcionAmateur) return 'No te llega: la inscripción cuesta \$$kInscripcionAmateur.';
    apuntar('Torneos amateur', -kInscripcionAmateur);
    ultimoTorneoAmateur[nombre] = _mesAbs;
    final PalmaresAmateur pa = amateur.putIfAbsent(nombre, PalmaresAmateur.new);
    final int ganadas = rondasGanadasEnElAmateur(nivelDe(f), rng ?? _rng);
    pa.victorias += ganadas;
    if (ganadas < 4) pa.derrotas++;
    final EstadoEnElGimnasio s = estadoEnElGimnasio(nombre);
    s
      ..fatiga = min(100, s.fatiga + 10)
      ..animo = (s.animo + ganadas * 2 - 2).clamp(0, 100);
    if (ganadas >= 2) f.fightIq = min(99, f.fightIq + 1);
    switch (ganadas) {
      case 4:
        pa.oros++;
        _addSocialNews('$nombre, del establo de ${entrenador?.nombre ?? ''}, oro en un torneo amateur.');
        return 'ORO: $nombre gana las cuatro peleas del torneo. Las promotoras toman nota. (${pa.texto})';
      case 3:
        pa.platas++;
        return 'PLATA: $nombre llega a la final y la pierde. (${pa.texto})';
      case 2:
        pa.bronces++;
        return 'BRONCE: $nombre cae en semifinales. (${pa.texto})';
      default:
        return '$nombre cae pronto en el torneo: ${ganadas == 1 ? 'gana una pelea' : 'no gana ninguna'}. '
            'Todo suma. (${pa.texto})';
    }
  }

  /// Lo que pesa el palmarés amateur en la primera bolsa como profesional.
  double _primaAmateur(Fighter f) {
    if (f.wins + f.losses + f.draws >= 3) return 1.0;
    return 1 + min(0.5, (amateur[f.name]?.credito ?? 0) * 0.05);
  }

  // ── El entrenador: las becas ──

  Set<String> becados = {};

  /// Los becados que ya han llegado arriba (nombre:top o nombre:campeon).
  Set<String> becadosQueTriunfan = {};

  /// Socios que te han traído los becados que triunfan.
  int sociosPorBecas = 0;

  String becar(String nombre, bool si) {
    if (!si) {
      if (!becados.remove(nombre)) return '';
      final EstadoEnElGimnasio s = estadoEnElGimnasio(nombre);
      s.animo = max(0, s.animo - 10);
      return 'Le quitas la beca a $nombre. No le ha sentado bien.';
    }
    if (!esCompanero(nombre) || becados.contains(nombre)) return '';
    if (becados.length >= kBecasMaximas) return 'Ya das $kBecasMaximas becas: no hay para más.';
    becados.add(nombre);
    final EstadoEnElGimnasio s = estadoEnElGimnasio(nombre);
    s.animo = min(100, s.animo + 10);
    _mensaje(nombre, 'Coach, no sé cómo agradecértelo. No te voy a fallar.');
    return '$nombre entrena becado: \$$kCosteDeUnaBeca al mes. Mientras la tenga, no se irá de tu gimnasio.';
  }

  // ── El entrenador: el patrocinador del gimnasio ──

  String? marcaDelGimnasio;
  String? ofertaDeMarcaDelGimnasio;
  int contentoDeLaMarca = 60;

  int get pagoDeLaMarcaDelGimnasio =>
      pagoDelPatrocinadorDelGimnasio(entrenador?.nivel ?? 1, entrenador?.campeones.length ?? 0);

  String responderAMarcaDelGimnasio(bool si) {
    final String? m = ofertaDeMarcaDelGimnasio;
    if (m == null) return '';
    ofertaDeMarcaDelGimnasio = null;
    if (!si) return 'Le dices que no a $m.';
    marcaDelGimnasio = m;
    contentoDeLaMarca = 60;
    _addSocialNews('$m patrocina el gimnasio de ${entrenador?.nombre ?? ''}.');
    return '$m patrocina tu gimnasio: \$${cifraCorta(pagoDeLaMarcaDelGimnasio)} al mes. Quiere ver ganar a los tuyos.';
  }

  String dejarLaMarcaDelGimnasio() {
    final String? m = marcaDelGimnasio;
    if (m == null) return '';
    marcaDelGimnasio = null;
    return 'Dejas a $m: tu gimnasio vuelve a ir sin marca.';
  }

  void _marcaTrasLaPelea(bool gana, bool titulo) {
    final String? m = marcaDelGimnasio;
    if (m == null) return;
    contentoDeLaMarca = (contentoDeLaMarca + contentoDelPatrocinador(gana: gana, titulo: titulo)).clamp(0, 100);
    if (contentoDeLaMarca >= kContentoParaIrse) return;
    marcaDelGimnasio = null;
    alBuzon(m, 'Lo sentimos: los resultados no acompañan. Dejamos de patrocinar tu gimnasio.');
  }

  // ── El entrenador: los visados ──

  /// Mes (absoluto) en que llega el visado de cada uno de fuera.
  Map<String, int> visadoHasta = {};

  bool sinVisado(String nombre) => (visadoHasta[nombre] ?? -1) > _mesAbs;

  String contratarGestor(String nombre) {
    if (!sinVisado(nombre)) return '$nombre ya tiene sus papeles.';
    if ((visadoHasta[nombre] ?? 0) <= _mesAbs + mesesDelVisado(gestor: true)) return 'Su visado ya está al llegar.';
    if (money < kCosteDelGestor) return 'No te llega: el gestor cuesta \$${cifraCorta(kCosteDelGestor)}.';
    apuntar('Gestor de extranjería', -kCosteDelGestor);
    visadoHasta[nombre] = _mesAbs + mesesDelVisado(gestor: true);
    return 'Un gestor lleva los papeles de $nombre: su visado llega el mes que viene.';
  }

  /// El mes del entrenador: becas, marca y visados.
  void _mesDelEntrenadorRealista(Random r) {
    final CarreraDeEntrenador? e = entrenador;
    if (e == null) return;
    becados.removeWhere((n) => !esCompanero(n));
    for (final n in becados) {
      apuntar('Becas', -kCosteDeUnaBeca);
      final EstadoEnElGimnasio s = estadoEnElGimnasio(n);
      s.animo = min(100, s.animo + 2);
      final Fighter? f = delMundo(n);
      if (f == null) continue;
      for (final (String clave, bool campeon) in [('$n:campeon', true), ('$n:top', false)]) {
        final bool llega = campeon ? f.rank == 0 : f.rank >= 1 && f.rank <= 15;
        if (!llega || becadosQueTriunfan.contains(clave)) continue;
        becadosQueTriunfan.add(clave);
        final int socios = sociosPorBecado(campeon: campeon);
        sociosPorBecas += socios;
        _addSocialNews(campeon
            ? '$n, becado del gimnasio de ${e.nombre}, es campeón. Llueven las inscripciones: +$socios socios.'
            : '$n, becado del gimnasio de ${e.nombre}, entra en el top 15. El barrio quiere entrenar allí: '
                '+$socios socios.');
      }
    }
    final String? m = marcaDelGimnasio;
    if (m != null) {
      apuntar('Patrocinador del gimnasio', pagoDeLaMarcaDelGimnasio);
    } else if (ofertaDeMarcaDelGimnasio == null && e.nivel >= kNivelParaPatrocinio && r.nextInt(100) < 12) {
      final String nueva = kMarcasDeGimnasio[r.nextInt(kMarcasDeGimnasio.length)];
      ofertaDeMarcaDelGimnasio = nueva;
      alBuzon(nueva, 'Queremos poner nuestra marca en tu gimnasio: \$${cifraCorta(pagoDeLaMarcaDelGimnasio)} al mes. '
          'Contesta en Tu negocio.');
    }
    for (final n in [...visadoHasta.keys]) {
      if (!esCompanero(n)) {
        visadoHasta.remove(n);
      } else if (!sinVisado(n)) {
        visadoHasta.remove(n);
        _mensaje(n, 'Coach, ¡ya tengo los papeles! Ahora sí, a tope.');
      }
    }
  }

  // ── El promotor: la asociación de peleadores ──

  bool asociacionFormada = false;
  bool peticionDeLaAsociacion = false;
  int subidaPorLaAsociacion = 0;
  int huelgaHasta = -1;
  int ultimaPeticion = -99;

  bool get enHuelga => huelgaHasta >= _mesAbs;

  String responderALaAsociacion(RespuestaALaAsociacion resp) {
    final Promotora? p = _promo;
    if (p == null || !peticionDeLaAsociacion) return '';
    peticionDeLaAsociacion = false;
    asociacionFormada = true;
    final int sube = subidaPorAsociacion(resp);
    subidaPorLaAsociacion += sube;
    switch (resp) {
      case RespuestaALaAsociacion.aceptar:
        for (final c in p.contratos.values) {
          c.animo = min(100, c.animo + 6);
        }
        return 'Aceptas: las bolsas suben un $sube%. Tus peleadores lo agradecen.';
      case RespuestaALaAsociacion.negociar:
        return 'Negocias: se quedan en un $sube%. Nadie sale contento, pero no hay huelga.';
      case RespuestaALaAsociacion.ignorar:
        huelgaHasta = _mesAbs + kMesesDeHuelga;
        for (final c in p.contratos.values) {
          c.animo = max(0, c.animo - 10);
        }
        _addSocialNews('Huelga en ${p.nombre}: sus peleadores dicen que nadie les escucha.');
        return 'Les ignoras. Se declaran en huelga $kMesesDeHuelga meses: algunos no pelearán en tus eventos.';
    }
  }

  // ── El promotor: la piratería ──

  bool antipirateria = false;

  String cambiarAntipirateria(bool si) {
    antipirateria = si;
    return si
        ? 'Contratas un servicio antipiratería: \$${cifraCorta(kCosteAntipirateria)} al mes.'
        : 'Dejas el servicio antipiratería.';
  }

  // ── El promotor: el ranking oficial ──

  int credibilidadDelRanking = kCredibilidadInicial;

  /// El ranking que votan los periodistas para [peso] en tu promotora (sin el
  /// campeón).
  List<Fighter> rankingOficial(String peso) {
    final Promotora? p = _promo;
    if (p == null) return const [];
    final String? campeon = p.campeones[peso];
    double puntos(Fighter f) => puntosParaElRanking(f, p.rachas[f.name] ?? 0);
    return [
      for (final n in p.plantilla)
        if (n != campeon)
          if (delMundo(n) case final Fighter f)
            if (f.weightClass == peso) f,
    ]..sort((a, b) => puntos(b).compareTo(puntos(a)));
  }

  /// Dar el título a quien no es de los dos primeros del ranking le cuesta
  /// credibilidad.
  void _vigilarElRanking(String a, String b, String peso, Promotora p) {
    final String? campeon = p.campeones[peso];
    final Set<String> arriba = {for (final f in rankingOficial(peso).take(2)) f.name};
    final List<String> aspirantes = [for (final n in [a, b]) if (n != campeon) n];
    final List<String> saltados = [for (final n in aspirantes) if (!arriba.contains(n)) n];
    if (saltados.isEmpty) return;
    credibilidadDelRanking = max(0, credibilidadDelRanking - kCredibilidadPorSaltarse);
    _vida.apunta('Los periodistas no lo entienden: ${saltados.join(' y ')} no ${saltados.length == 1 ? 'está' : 'están'} '
        'entre los dos primeros de tu ranking y pelea por el título. Tu ranking pierde credibilidad.');
  }

  // ── El promotor: la estelar que se cae ──

  /// La estelar del evento que se prepara se ha caído.
  bool estelarCaida = false;

  // ── El promotor: el acuerdo de ropa ──

  String? marcaDeRopa;
  String? ofertaDeRopa;

  int get pagoDeLaRopa => pagoDelAcuerdoDeRopa(_promo?.prestigio ?? 0, _promo?.plantilla.length ?? 0);

  String responderAlAcuerdoDeRopa(bool si) {
    final String? m = ofertaDeRopa;
    if (m == null) return '';
    ofertaDeRopa = null;
    if (!si) return 'Le dices que no a $m.';
    marcaDeRopa = m;
    _addSocialNews('${_promo?.nombre ?? 'Tu promotora'} firma con $m: toda su plantilla vestirá la marca.');
    return 'Firmas con $m: \$${cifraCorta(pagoDeLaRopa)} al mes. Tus estrellas pierden sus marcas y no les hace gracia.';
  }

  String dejarElAcuerdoDeRopa() {
    final String? m = marcaDeRopa;
    if (m == null) return '';
    marcaDeRopa = null;
    return 'Rompes con $m: cada peleador vuelve a sus marcas.';
  }

  /// El mes del promotor: asociación, piratería, ranking y ropa.
  void _mesDelPromotorRealista(Promotora p, SegundaVida v, Random r) {
    if (huelgaHasta == _mesAbs - 1) v.apunta('Se acaba la huelga de tus peleadores.');
    if (peticionDeLaAsociacion && _mesAbs - ultimaPeticion >= 2) {
      v.apunta('No has contestado a la asociación de peleadores. ${responderALaAsociacion(RespuestaALaAsociacion.ignorar)}');
    } else if (!peticionDeLaAsociacion &&
        !enHuelga &&
        p.plantilla.length >= kPlantillaParaAsociacion &&
        p.prestigio >= kPrestigioParaAsociacion &&
        _mesAbs - ultimaPeticion >= 12 &&
        r.nextInt(100) < 10) {
      peticionDeLaAsociacion = true;
      ultimaPeticion = _mesAbs;
      v.apunta(asociacionFormada
          ? 'La asociación de peleadores vuelve a la mesa: pide otra subida de las bolsas.'
          : 'Tus peleadores se organizan en una asociación: piden un porcentaje más de los ingresos en sus bolsas.');
    }
    if (antipirateria) p.apuntar(year, month, 'Servicio antipiratería', -kCosteAntipirateria);
    if (credibilidadDelRanking < 100) credibilidadDelRanking++;
    final String? m = marcaDeRopa;
    if (m != null) {
      p.apuntar(year, month, 'Acuerdo de ropa', pagoDeLaRopa);
      final List<String> estrellas = [
        for (final n in p.plantilla)
          if (delMundo(n) case final Fighter f) f.name,
      ]..sort((a, b) => nivelDe(delMundo(b)!).compareTo(nivelDe(delMundo(a)!)));
      for (final n in estrellas.take(3)) {
        final ContratoDePeleador? c = p.contratos[n];
        if (c != null) c.animo = max(0, c.animo - kAnimoPorRopa);
      }
    } else if (ofertaDeRopa == null && p.prestigio >= kPrestigioParaRopa && r.nextInt(100) < 10) {
      final String nueva = kMarcasDeGimnasio[r.nextInt(kMarcasDeGimnasio.length)];
      ofertaDeRopa = nueva;
      v.apunta('$nueva quiere vestir a toda tu plantilla: \$${cifraCorta(pagoDeLaRopa)} al mes. Contesta en el Despacho.');
    }
  }

  // ── El agente: las agencias rivales ──

  List<Tentacion> tentaciones = [];
  int ultimaTentacionTuya = -99;

  String responderATentacion(Tentacion t, RespuestaATentacion resp, {Random? rng}) {
    final Agencia? a = _agencia;
    final Representado? rep = a?.representados[t.cliente];
    if (a == null || rep == null) {
      tentaciones.remove(t);
      return '';
    }
    switch (resp) {
      case RespuestaATentacion.atencion:
        if (money < kCosteDelDetalle) return 'No te llega: un buen detalle cuesta \$${cifraCorta(kCosteDelDetalle)}.';
        tentaciones.remove(t);
        _bolsillo('Agencia', -kCosteDelDetalle);
        a.apuntar(year, month, 'Atenciones a clientes', -kCosteDelDetalle);
        rep.satisfaccion = min(100, rep.satisfaccion + 10);
        return 'Cena, regalo y tiempo: ${t.cliente} le dice que no a ${t.agencia}.';
      case RespuestaATentacion.rebajarComision:
        if (rep.comision <= 5) return 'Su comisión ya está en el mínimo.';
        tentaciones.remove(t);
        rep
          ..comision = max(5, rep.comision - 3)
          ..satisfaccion = min(100, rep.satisfaccion + 5);
        return 'Le bajas la comisión al ${rep.comision}%: ${t.cliente} se queda contigo.';
      case RespuestaATentacion.ignorar:
        tentaciones.remove(t);
        if ((rng ?? _rng).nextDouble() < probDeIrseSiIgnoras(rep.satisfaccion)) {
          a.representados.remove(t.cliente);
          a.ofertas.removeWhere((o) => o.cliente == t.cliente);
          a.pactadas.removeWhere((o) => o.cliente == t.cliente);
          _addSocialNews('${t.cliente} deja a su mánager y firma con ${t.agencia}.');
          return '${t.cliente} se va con ${t.agencia}.';
        }
        return '${t.cliente} le dice que no a ${t.agencia}: sigue contigo, de momento.';
    }
  }

  /// Los buenos de otras agencias que podrías intentar llevarte.
  List<Fighter> clientesDeOtros({int cuantos = 5}) {
    final Agencia? a = _agencia;
    if (a == null) return const [];
    return (mundo
            .where((f) =>
                !a.representados.containsKey(f.name) && f.name != currentFighter.name && f.age <= 34 &&
                valorDeMercado(f) > 60000)
            .toList()
          ..sort((x, y) => valorDeMercado(y).compareTo(valorDeMercado(x))))
        .take(cuantos)
        .toList();
  }

  String tentarA(Fighter f, {Random? rng}) {
    final Agencia? a = _agencia;
    if (a == null) return '';
    if (f.name == currentFighter.name || a.representados.containsKey(f.name)) return '';
    if (ultimaTentacionTuya == _mesAbs) return 'Ya has intentado llevarte a alguien este mes.';
    if (a.representados.length >= representadosMaximosAhora) return 'No puedes atender a más clientes.';
    if (money < kCosteDeTentar) return 'No te llega: tentar a alguien cuesta \$${cifraCorta(kCosteDeTentar)}.';
    ultimaTentacionTuya = _mesAbs;
    _bolsillo('Agencia', -kCosteDeTentar);
    a.apuntar(year, month, 'Captación', -kCosteDeTentar);
    final String suya = agenciaRivalDe(f);
    if ((rng ?? _rng).nextDouble() < probDeTentarBien(a.fama, famaQuePide(f))) {
      a.representados[f.name] = Representado(desde: _mesAbs, comision: a.comision);
      _addSocialNews('${f.name} deja $suya y firma con $tuNombreDeSiempre.');
      return '${f.name} deja $suya y firma contigo (${a.comision}%).';
    }
    return '${f.name} te escucha, pero se queda en $suya.';
  }

  // ── El agente: licencias y ley ──

  Set<String> licenciasDeAgente = {};

  String sacarLicencia(String pais) {
    final (int, int)? l = kLicenciasDeAgente[pais];
    if (l == null || licenciasDeAgente.contains(pais)) return '';
    if (money < l.$1) return 'No te llega: el examen y la licencia cuestan \$${cifraCorta(l.$1)}.';
    _bolsillo('Agencia', -l.$1);
    _agencia?.apuntar(year, month, 'Licencias', -l.$1);
    licenciasDeAgente.add(pais);
    return 'Apruebas el examen: ya puedes negociar en $pais sin intermediarios (\$${cifraCorta(l.$2)} al año de cuota).';
  }

  /// La comisión que te queda de una bolsa en [l]: el tope de la ley del
  /// país y la parte del intermediario si no tienes licencia allí.
  int _comisionNeta(String cliente, League? l, int bolsa, Representado rep, SegundaVida v) {
    final String pais = l == null ? '' : (kPaisDeRegion[l.region] ?? '');
    final int? tope = kTopeDeComision[pais];
    final int pct = tope != null ? min(rep.comision, tope) : rep.comision;
    int c = (bolsa * pct / 100).round();
    if (kLicenciasDeAgente.containsKey(pais) && !licenciasDeAgente.contains(pais) && c > 0) {
      final int quita = (c * kParteDelIntermediario).round();
      c -= quita;
      v.apunta('Sin licencia de agente en $pais, un intermediario de allí se lleva \$${cifraCorta(quita)} de tu comisión '
          'por $cliente.');
    }
    if (tope != null && rep.comision > tope) {
      v.apunta('La ley de $pais pone un tope del $tope% a la comisión: por $cliente cobras eso.');
    }
    return c;
  }

  // ── El agente: tu agenda ──

  /// Las peleas a las que vas (cliente|mes).
  Set<String> acompanadas = {};

  bool vasA(OfertaDePelea o) => acompanadas.contains('${o.cliente}|${o.mes}');

  String acompanar(OfertaDePelea o) {
    final String clave = '${o.cliente}|${o.mes}';
    if (acompanadas.remove(clave)) return 'No irás a la pelea de ${o.cliente}.';
    if (acompanadas.any((k) => k.endsWith('|${o.mes}'))) {
      return 'Ese mes ya vas a la pelea de otro cliente: no puedes estar en dos sitios.';
    }
    acompanadas.add(clave);
    return 'Irás a la semana de pelea de ${o.cliente}: viaje y hotel, \$${cifraCorta(kCosteDeAcompanar)}.';
  }

  // ── El agente: la retirada del cliente ──

  Set<String> planesDeRetirada = {};

  /// Lo último que valía cada cliente (para su retirada; no se guarda).
  final Map<String, int> _valorDeCliente = {};

  String planDeRetirada(String nombre, bool si) {
    if (!si) {
      planesDeRetirada.remove(nombre);
      return 'Dejas el plan de retirada de $nombre.';
    }
    planesDeRetirada.add(nombre);
    return 'Plan de retirada para $nombre: asesor, ahorro y cursos, \$$kCosteDelPlanDeRetirada al mes.';
  }

  void _retiradaDelCliente(String nombre, Agencia a, SegundaVida v) {
    tentaciones.removeWhere((t) => t.cliente == nombre);
    if (planesDeRetirada.remove(nombre)) {
      a.fama = (a.fama + famaPorLaRetirada(conPlan: true)).clamp(0, 100);
      v.apunta('$nombre se retira con sus ahorros y un negocio montado. Habla bien de ti a quien quiera oírle.');
    } else if (_rng.nextDouble() < probDeAcabarSinNada(_valorDeCliente[nombre] ?? 0)) {
      a.fama = (a.fama + famaPorLaRetirada(conPlan: false)).clamp(0, 100);
      v.apunta('$nombre se retira sin un duro y cuenta por ahí que nadie le ayudó a prepararse.');
    } else {
      v.apunta('$nombre se retira. Termina vuestra relación.');
    }
  }

  /// El mes del agente: tentaciones sin contestar, licencias y planes.
  void _mesDelAgenteRealista(Agencia a, SegundaVida v) {
    for (final t in [...tentaciones]) {
      if (t.mes < _mesAbs) v.apunta('No contestas a tiempo. ${responderATentacion(t, RespuestaATentacion.ignorar)}');
    }
    if (month == 1) {
      for (final pais in licenciasDeAgente) {
        final int cuota = kLicenciasDeAgente[pais]?.$2 ?? 0;
        _bolsillo('Agencia', -cuota);
        a.apuntar(year, month, 'Licencias', -cuota);
      }
    }
    planesDeRetirada.removeWhere((n) => !a.representados.containsKey(n));
    final int planes = planesDeRetirada.length * kCosteDelPlanDeRetirada;
    if (planes > 0) {
      _bolsillo('Agencia', -planes);
      a.apuntar(year, month, 'Planes de retirada', -planes);
    }
    acompanadas.removeWhere((k) => (int.tryParse(k.split('|').last) ?? 0) < _mesAbs);
  }

  // ========================================================================
  // --- CINCO MÁS POR OFICIO ---
  // ========================================================================

  // ── El peleador: su imagen (lib/imagen.dart) ──

  CancionDeEntrada cancionDeEntrada = CancionDeEntrada.rock;
  bool desconectadoDeRedes = false;
  int ultimoEncuentro = -99;
  int ultimaAparicion = -99;

  bool get _campamentoSagrado => scheduledFight != null && weeksUntilFight() <= kAvancesSagrados;

  void ponerCancion(CancionDeEntrada c) => cancionDeEntrada = c;

  /// Te desconectas de las redes hasta la pelea: menos nervios, sin crecer.
  String desconectarDeRedes(bool si) {
    if (si && scheduledFight == null) return 'Sin pelea firmada no hay campamento del que desconectar.';
    desconectadoDeRedes = si;
    return si
        ? 'Redes fuera hasta la pelea: llegarás con menos nervios, pero no ganarás seguidores.'
        : 'Vuelves a las redes.';
  }

  /// Una tarde con los aficionados: seguidores y tirón, algo de cansancio.
  String encuentroConFans() {
    if (_mesAbs == ultimoEncuentro) return 'Ya hiciste un encuentro este mes.';
    if (_campamentoSagrado) return 'A menos de dos semanas de la pelea, el campamento es sagrado.';
    ultimoEncuentro = _mesAbs;
    final int nuevos = seguidoresDelEncuentro(currentFighter.socialMediaFollowers);
    currentFighter.gainFollowers(nuevos);
    tiron = (tiron + 1).clamp(0, 100);
    fatigue = (fatigue + 3).clamp(0.0, 100.0);
    return 'Una tarde de fotos y firmas: +${cifraCorta(nuevos)} seguidores.';
  }

  /// Una aparición pagada: una firma en una tienda, un evento de una marca.
  String aparicionPagada() {
    if (_mesAbs == ultimaAparicion) return 'Ya hiciste una aparición este mes.';
    if (_campamentoSagrado) return 'A menos de dos semanas de la pelea, el campamento es sagrado.';
    ultimaAparicion = _mesAbs;
    final int pago = pagoPorAparicion(seguidores: currentFighter.socialMediaFollowers, tiron: tiron);
    apuntar('Apariciones', pago);
    fatigue = (fatigue + 4).clamp(0.0, 100.0);
    return 'Una aparición pagada: \$${cifraCorta(pago)}.';
  }

  /// Tras cada pelea: lo que suma la canción y se acaba la desconexión.
  void _imagenTrasLaPelea() {
    tiron = (tiron +
            tironPorCancion(cancionDeEntrada,
                carisma: currentFighter.charisma, enCasa: paisDelJugador == 'España'))
        .clamp(0, 100);
    desconectadoDeRedes = false;
    entrenamientosAbiertos.remove(currentFighter.name);
  }

  // ── El entrenador: vídeo y negocio del gimnasio (lib/entrenador_pro.dart) ──

  /// A quién se ha estudiado en vídeo para su próxima pelea.
  Set<String> rivalesEstudiados = {};

  /// Los que han venido a las pruebas de acceso, para fichar.
  List<String> candidatosDePrueba = [];
  int ultimasPruebas = -99;

  bool clasesAbiertas = false;
  Set<CursoDeEntrenador> cursos = {};

  /// A quién se ha hecho entrenamiento abierto antes de su pelea.
  Set<String> entrenamientosAbiertos = {};

  int get sociosAhora =>
      sociosDelGimnasio(
          nivel: entrenador?.nivel ?? 1, campeones: entrenador?.campeones.length ?? 0, peleadores: 1 + companeros.length) +
      sociosPorBecas;

  /// El analista de vídeo estudia al próximo rival de [nombre].
  String estudiarRival(String nombre) {
    final PeleaDelEstablo? p = peleaDelEstabloDe(nombre);
    if (p == null) return 'Sin pelea con fecha no hay rival que estudiar.';
    if (rivalesEstudiados.contains(nombre)) return 'Ya tenéis estudiado a ${p.rival}.';
    if (money < kCosteDelEstudio) return 'No te llega: el estudio cuesta \$${cifraCorta(kCosteDelEstudio)}.';
    apuntar('Sala de vídeo', -kCosteDelEstudio);
    rivalesEstudiados.add(nombre);
    return 'Horas de vídeo de ${p.rival}: $nombre sabrá lo que viene.';
  }

  /// Pruebas de acceso en tu gimnasio: vienen chavales de tu zona.
  String hacerPruebasDeAcceso({Random? rng}) {
    if (_mesAbs - ultimasPruebas < kMesesEntrePruebas) return 'Hiciste pruebas hace poco.';
    if (money < kCosteDeLasPruebas) return 'No te llega: las pruebas cuestan \$${cifraCorta(kCosteDeLasPruebas)}.';
    apuntar('Pruebas de acceso', -kCosteDeLasPruebas);
    ultimasPruebas = _mesAbs;
    final Random r = rng ?? _rng;
    final List<Fighter> jovenes = [
      for (final f in _globalFighters)
        if (f.age <= 23 && f.wins + f.losses <= 3 && paisDe(f) == paisDelJugador && !esCompanero(f.name) &&
            f.name != currentFighter.name)
          f,
    ]..shuffle(r);
    candidatosDePrueba = [for (final f in jovenes.take(3)) f.name];
    for (final n in candidatosDePrueba) {
      _conocer(n, kConocerPorOjeo);
    }
    return candidatosDePrueba.isEmpty
        ? 'Nadie con nivel en las pruebas esta vez.'
        : 'Vienen ${candidatosDePrueba.length} chavales a probar: ${candidatosDePrueba.join(', ')}.';
  }

  void cambiarClases(bool si) => clasesAbiertas = si;

  /// Haces un curso: lo que aprendes se queda.
  String hacerCurso(CursoDeEntrenador c) {
    if (cursos.contains(c)) return 'Ya hiciste ese curso.';
    final int coste = costeDelCurso(c);
    if (money < coste) return 'No te llega: el curso cuesta \$${cifraCorta(coste)}.';
    apuntar('Cursos', -coste);
    cursos.add(c);
    entrenador?.sueldoExtra += 100;
    return '${nombreDelCurso(c)}: aprobado. ${descripcionDelCurso(c)}';
  }

  /// Abres un entrenamiento al público antes de la pelea de [nombre].
  String entrenamientoAbierto(String nombre) {
    final bool esPrincipal = nombre == currentFighter.name;
    final Fighter? f = esPrincipal ? currentFighter : delMundo(nombre);
    final int? dias = esPrincipal
        ? (scheduledFight == null ? null : weeksUntilFight() * 2)
        : (peleaDelEstabloDe(nombre) == null ? null : diasHasta(peleaDelEstabloDe(nombre)!));
    if (f == null || dias == null || dias > 28) return 'El entrenamiento abierto se hace en las semanas antes de una pelea.';
    if (entrenamientosAbiertos.contains(nombre)) return 'Ya hizo su entrenamiento abierto.';
    entrenamientosAbiertos.add(nombre);
    final String c = caracterDe(f);
    f.gainFollowers(seguidoresDelAbierto(c));
    if (esPrincipal) {
      tiron = (tiron + 2).clamp(0, 100);
    } else {
      final EstadoEnElGimnasio s = estadoEnElGimnasio(nombre);
      s.animo = (s.animo + (c == 'Showman' ? 6 : 3)).clamp(0, 100);
      s.fatiga = min(100, s.fatiga + 2);
    }
    return 'Entrenamiento abierto de $nombre: cámaras, aficionados y ${c == 'Showman' ? 'un show' : 'buenas sensaciones'}.';
  }

  // ── El agente: contactos, agencia libre, redes, exhibiciones, fiscalidad ──

  Map<String, int> ultimaCenaCon = {};
  Map<String, List<PujaPorCliente>> pujas = {};
  Map<String, int> ultimaAgenciaLibre = {};
  Set<String> communityManagers = {};
  List<Exhibicion> exhibiciones = [];
  bool asesorFiscal = false;

  /// Cena con el matchmaker de una promotora.
  String cenaConElMatchmaker(String liga) {
    final Agencia? a = _agencia;
    if (a == null) return '';
    if (_mesAbs - (ultimaCenaCon[liga] ?? -99) < kMesesEntreCenas) return 'Cenasteis hace poco.';
    if (money < kCosteDeLaCena) return 'No te llega para la cena.';
    _bolsillo('Agencia', -kCosteDeLaCena);
    a.apuntar(year, month, 'Cenas y contactos', -kCosteDeLaCena);
    ultimaCenaCon[liga] = _mesAbs;
    _moverRelacion(liga, kRelacionPorCena);
    final String siglas = _ligaPorSiglas(liga)?.siglas ?? liga;
    return 'Cena con el matchmaker de la $siglas: la relación mejora.';
  }

  /// Por qué [nombre] no puede irse a otra liga ahora, o null.
  String? _atadoParaCambiarDeLiga(String nombre) {
    if (peleaSoloParaTi(nombre)) return '$nombre tiene contrato con tu promotora: hasta que acabe, no puede irse a otra.';
    if (tienePeleaPendiente(nombre)) return '$nombre tiene una pelea con fecha: primero, que la pelee.';
    return null;
  }

  /// Abres la agencia libre de un cliente: pujan promotoras mayores.
  String abrirAgenciaLibre(String nombre, {Random? rng}) {
    final Agencia? a = _agencia;
    final Representado? rep = a?.representados[nombre];
    final Fighter? f = delMundo(nombre);
    if (a == null || rep == null || f == null) return '';
    if (_atadoParaCambiarDeLiga(nombre) case final String no) return no;
    if (_mesAbs - (ultimaAgenciaLibre[nombre] ?? -99) < kMesesEntreAgenciasLibres) {
      return '$nombre ya probó la agencia libre este año.';
    }
    if (!(f.rank >= 0 && f.rank <= 10) && valorDeMercado(f) < 100000) {
      return 'Para que pujen por él hace falta estar en el top 10 o tener nombre.';
    }
    ultimaAgenciaLibre[nombre] = _mesAbs;
    final League? actual = _ligaPorSiglas(ligaDeEtiqueta(f.leagueTag) ?? '');
    final int prestigio = actual?.prestige ?? 0;
    final List<League> candidatas = availableLeagues
        .where((l) =>
            l.acronym != 'IMAF' &&
            l.acronym != 'DWC' &&
            ligaActiva(l) &&
            l.prestige > prestigio &&
            l.prestige <= prestigio + 30 &&
            objetivosMundo.containsKey('${l.acronym}|${f.weightClass}'))
        .toList()
      ..shuffle(rng ?? _rng);
    final List<PujaPorCliente> l = [
      for (final x in candidatas.take(3)) PujaPorCliente(x.acronym, primaDeFichaje(valorDeMercado(f), x.prestige)),
    ];
    if (l.isEmpty) return 'Nadie puja por $nombre esta vez.';
    pujas[nombre] = l;
    return '${l.length} ${l.length == 1 ? 'promotora puja' : 'promotoras pujan'} por $nombre.';
  }

  /// Aceptas una puja: cambia de promotora y cobras tu comisión de la prima.
  String aceptarPuja(String nombre, int i) {
    final Agencia? a = _agencia;
    final Representado? rep = a?.representados[nombre];
    final Fighter? f = delMundo(nombre);
    final List<PujaPorCliente>? l = pujas[nombre];
    if (a == null || rep == null || f == null || l == null || i < 0 || i >= l.length) return '';
    final PujaPorCliente p = l[i];
    final League? destino = _ligaPorSiglas(p.liga);
    if (destino == null) return '';
    // Desde la puja, puede haber firmado con tu promotora o tener fecha.
    if (_atadoParaCambiarDeLiga(nombre) case final String no) {
      pujas.remove(nombre);
      return no;
    }
    pujas.remove(nombre);
    f
      ..leagueTag = etiquetaPrincipal(destino.acronym)
      ..rank = 99;
    _leagueRosters.clear();
    a.pactadas.removeWhere((o) => o.cliente == nombre);
    a.ofertas.removeWhere((o) => o.cliente == nombre);
    final int comision = (p.prima * rep.comision / 100).round();
    a.ganado += comision;
    _bolsillo('Agencia', comision);
    a.apuntar(year, month, 'Comisiones', comision);
    rep.satisfaccion = (rep.satisfaccion + 12).clamp(0, 100);
    _moverRelacion(destino.acronym, 5);
    _addSocialNews('${destino.name} gana la puja por $nombre, representado por $tuNombreDeSiempre.');
    return '${destino.name} ficha a $nombre con \$${cifraCorta(p.prima)} de prima. Tu comisión: \$${cifraCorta(comision)}.';
  }

  void rechazarPujas(String nombre) => pujas.remove(nombre);

  /// Pones (o quitas) community manager a un cliente.
  String cambiarCommunity(String nombre, bool si) {
    if (_agencia?.representados[nombre] == null) return '';
    if (si) {
      communityManagers.add(nombre);
      return '$nombre tiene community manager: sus redes crecerán cada mes.';
    }
    communityManagers.remove(nombre);
    return '$nombre se queda sin community manager.';
  }

  String aceptarExhibicion(Exhibicion e) {
    final Agencia? a = _agencia;
    final Representado? rep = a?.representados[e.cliente];
    if (a == null || rep == null || !exhibiciones.remove(e)) return '';
    final int comision = (e.bolsa * rep.comision / 100).round();
    a.ganado += comision;
    _bolsillo('Agencia', comision);
    a.apuntar(year, month, 'Exhibiciones', comision);
    rep.satisfaccion = (rep.satisfaccion + 3).clamp(0, 100);
    delMundo(e.cliente)?.gainFollowers(3000);
    return 'Exhibición de grappling de ${e.cliente}: \$${cifraCorta(e.bolsa)}, sin tocar su récord. Tu comisión: \$${cifraCorta(comision)}.';
  }

  void rechazarExhibicion(Exhibicion e) => exhibiciones.remove(e);

  void cambiarAsesorFiscal(bool si) => asesorFiscal = si;

  void _mesDelAgenteMas(Agencia a, SegundaVida v, Random r) {
    communityManagers.removeWhere((n) => !a.representados.containsKey(n));
    for (final n in communityManagers) {
      final Fighter? f = delMundo(n);
      if (f == null) continue;
      f.gainFollowers(max(500, (f.socialMediaFollowers * kCrecimientoPorCommunity).round()));
      a.representados[n]!.satisfaccion = (a.representados[n]!.satisfaccion + 1).clamp(0, 100);
    }
    if (communityManagers.isNotEmpty) {
      final int coste = communityManagers.length * kSueldoDelCommunity;
      _bolsillo('Agencia', -coste);
      a.apuntar(year, month, 'Community managers', -coste);
    }
    if (asesorFiscal) {
      _bolsillo('Agencia', -kSueldoDelAsesorFiscal);
      a.apuntar(year, month, 'Asesor fiscal', -kSueldoDelAsesorFiscal);
      for (final rep in a.representados.values) {
        rep.satisfaccion = (rep.satisfaccion + 1).clamp(0, 100);
      }
    }
    exhibiciones.removeWhere((e) => _mesAbs - e.mes > 1 || !a.representados.containsKey(e.cliente));
    for (final n in a.representados.keys) {
      final Fighter? f = delMundo(n);
      if (f == null || f.socialMediaFollowers < kSeguidoresParaExhibicion) continue;
      if (exhibiciones.any((e) => e.cliente == n) || r.nextInt(100) >= 8) continue;
      exhibiciones.add(Exhibicion(n, bolsaDeExhibicion(f.socialMediaFollowers), _mesAbs));
      v.apunta('Ofrecen a $n una exhibición de grappling: dinero sin tocar su récord.');
    }
    pujas.removeWhere((n, _) => !a.representados.containsKey(n));
  }

  // ── El promotor: patrocinador, gala, derechos, guerra y centro ──

  bool patrocinadorPrincipal = false;
  int galaDelAno = 0;
  int derechosHasta = -1;
  bool centroDeAltoRendimiento = false;

  /// La otra promotora que monta evento en tu país: siglas, mes y país.
  String? rivalDelMes;
  int mesDelRival = -1;
  String paisDelRival = '';
  bool contraprogramado = false;

  void buscarPatrocinadorPrincipal(bool si) => patrocinadorPrincipal = si;

  double _factorPorGuerra(Ciudad sede) {
    if (rivalDelMes == null || mesDelRival != _mesAbs || paisDelRival != sede.pais) return 1.0;
    return contraprogramado ? kDemandaContraprogramando : kDemandaConRival;
  }

  /// Contraprogramas al rival: más promoción para ganarle la noche.
  String contraprogramar() {
    final Promotora? p = _promo;
    if (p == null || rivalDelMes == null) return '';
    if (contraprogramado) return 'Ya estás contraprogramando.';
    if (p.caja < kCosteDeContraprogramar) return 'La caja no llega.';
    p.apuntar(year, month, 'Contraprogramación', -kCosteDeContraprogramar);
    contraprogramado = true;
    return 'Pones toda la carne en el asador: la noche será tuya y no de la $rivalDelMes.';
  }

  /// La gala anual de premios, en diciembre.
  String celebrarGalaAnual() {
    final Promotora? p = _promo;
    if (p == null) return '';
    if (month != 12) return 'La gala de premios es en diciembre.';
    if (galaDelAno == year) return 'Ya celebraste la gala de este año.';
    if (p.caja < kCosteDeLaGala) return 'La caja no llega: la gala cuesta \$${cifraCorta(kCosteDeLaGala)}.';
    p.apuntar(year, month, 'Gala anual', -kCosteDeLaGala);
    galaDelAno = year;
    p.fans += p.fans ~/ 20;
    p.prestigio = (p.prestigio + 1).clamp(0, kPrestigioMaximo);
    for (final c in p.contratos.values) {
      c.animo = (c.animo + 10).clamp(0, 100);
    }
    _addSocialNews('Gala anual de ${p.nombre}: premios, alfombra roja y toda la plantilla en el escenario.');
    return 'Gala anual: la plantilla, contenta; los aficionados, encantados.';
  }

  /// Vendes los derechos internacionales por un año.
  String venderDerechosInternacionales() {
    final Promotora? p = _promo;
    if (p == null) return '';
    if (derechosHasta >= _mesAbs) return 'Ya tienes vendidos los derechos.';
    if (p.prestigio < kPrestigioParaDerechos) {
      return 'Fuera solo te compran con $kPrestigioParaDerechos de prestigio: tienes ${p.prestigio}.';
    }
    if (p.tele == null) return 'Sin tele en casa, nadie compra los derechos de fuera.';
    derechosHasta = _mesAbs + kMesesDeDerechos;
    return 'Derechos internacionales vendidos por un año: \$${cifraCorta(derechosPorEvento(p.prestigio))} más por evento.';
  }

  /// Construyes un centro de alto rendimiento para tu plantilla.
  String construirCentro() {
    final Promotora? p = _promo;
    if (p == null) return '';
    if (centroDeAltoRendimiento) return 'Ya tienes tu centro.';
    if (p.caja < kCosteDelCentro) return 'La caja no llega: cuesta \$${cifraCorta(kCosteDelCentro)}.';
    p.apuntar(year, month, 'Centro de alto rendimiento', -kCosteDelCentro);
    centroDeAltoRendimiento = true;
    _addSocialNews('${p.nombre} abre su centro de alto rendimiento.');
    return 'Abre tu centro: tu plantilla entrenará y se recuperará mejor.';
  }

  void _mesDelPromotorMas(Promotora p, SegundaVida v, Random r) {
    // Asociación, piratería, ranking y ropa (lib/realismo.dart).
    _mesDelPromotorRealista(p, v, r);
    if (centroDeAltoRendimiento) {
      p.apuntar(year, month, 'Centro de alto rendimiento', -kMantenimientoDelCentro);
      for (final e in p.contratos.entries) {
        final Fighter? f = delMundo(e.key);
        if (f == null || nivelDe(f) >= f.potentialCap) continue;
        if (r.nextDouble() < kMejoraEnElCentro) {
          if (f.striking <= f.grappling) {
            f.striking = min(99, f.striking + 1);
          } else {
            f.grappling = min(99, f.grappling + 1);
          }
        }
        if (e.value.bajaHasta > _mesAbs) e.value.bajaHasta--;
      }
    }
    // Otra promotora puede montar evento en tu país el mes que viene.
    if (mesDelRival < _mesAbs) {
      rivalDelMes = null;
      contraprogramado = false;
    }
    if (rivalDelMes == null && r.nextDouble() < kProbDeEventoRival) {
      final List<String> rivales = [
        for (final x in availableLeagues)
          if (x.acronym != 'IMAF' && x.acronym != 'DWC' && ligaActiva(x) && (x.prestige - p.prestigio).abs() <= 20) x.siglas,
      ];
      if (rivales.isNotEmpty) {
        rivalDelMes = rivales[r.nextInt(rivales.length)];
        mesDelRival = _mesAbs + 1;
        paisDelRival = p.paisDeCasa;
        v.apunta('La $rivalDelMes monta evento en ${p.paisDeCasa} el mes que viene: si haces el tuyo allí, te quitará público.');
      }
    }
  }

  /// Si ya eres más que la UFA.
  void _miraLaUfa(Promotora p) {
    final League? ufa = _ligaPorSiglas('UFA');
    if (p.superasteALaUfa || ufa == null || p.prestigio < ufa.prestige) return;
    p.superasteALaUfa = true;
    _vida.apunta('${p.nombre} supera a la UFA: ya eres la promotora más grande del mundo.');
    _addSocialNews('Histórico: ${p.nombre}, la promotora de $tuNombreDeSiempre, supera a la UFA.');
    _hito(TipoHito.otro, '${p.nombre} supera a la UFA', detalle: 'La promotora más grande del mundo.');
  }

  /// Las promotoras del mundo por prestigio, con la tuya dentro.
  List<(String, int, bool)> rankingDePromotoras() {
    final Promotora? p = segundaVida?.promotora;
    final List<(String, int, bool)> l = [
      for (final x in availableLeagues)
        if (x.acronym != 'IMAF' && x.acronym != 'DWC' && ligaActiva(x)) (x.name, x.prestige, false),
      if (p != null) (p.nombre, p.prestigio, true),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    return l;
  }

  /// Tu puesto entre las promotoras del mundo.
  int get puestoDeTuPromotora => rankingDePromotoras().indexWhere((x) => x.$3) + 1;

  /// Las series de aspirantes: promesas sin contrato en un pabellón, por una
  /// bolsa pequeña. Los que ganan quieren firmar contigo.
  String? motivoParaNoSeries(Ciudad sede) {
    final Promotora? p = _promo;
    if (p == null) return 'No tienes promotora.';
    if (eventoEsteMes) return 'Ya has hecho el evento de este mes.';
    if (sede.prestigioMinimo > p.prestigio) return '${sede.ciudad}: aún no te dejan montar allí.';
    return null;
  }

  /// Las promesas para tus series: jóvenes con poco recorrido; con ojeador,
  /// mejores y de la tierra.
  List<Fighter> _aspirantes(Ciudad sede, Random r) {
    final Promotora p = _promo!;
    final List<Fighter> l = mundo
        .where((f) =>
            f.age <= 26 &&
            f.wins + f.losses <= 4 &&
            !p.contratos.containsKey(f.name) &&
            f.name != currentFighter.name &&
            puedePelear(f, year, month))
        .toList()
      ..shuffle(r);
    if (p.tiene(PuestoDePersonal.ojeador)) {
      l.sort((a, b) => (b.potentialCap + (paisDe(b) == sede.pais ? 5 : 0))
          .compareTo(a.potentialCap + (paisDe(a) == sede.pais ? 5 : 0)));
    }
    final Map<String, List<Fighter>> porPeso = {};
    for (final f in l.take(80)) {
      porPeso.putIfAbsent(f.weightClass, () => []).add(f);
    }
    final List<Fighter> elegidos = [];
    for (final g in porPeso.values) {
      for (int i = 0; i + 1 < g.length && elegidos.length < kPeleasDeLasSeries * 2; i += 2) {
        elegidos..add(g[i])..add(g[i + 1]);
      }
    }
    return elegidos;
  }

  CuentasDelEvento? celebrarSeries(Ciudad sede, {Random? rng}) {
    final SegundaVida? v = segundaVida;
    final Promotora? p = _promo;
    if (v == null || p == null || motivoParaNoSeries(sede) != null) return null;
    final Random r = rng ?? _rng;
    final List<Fighter> l = _aspirantes(sede, r);
    if (l.length < 4) return null;
    final League liga = League(
        name: '${p.siglas} Series', acronym: '${p.siglas}S', region: '', prestige: p.prestigio, basePurse: 0, minReputation: 0);
    final List<String> peleas = [];
    for (int i = 0; i + 1 < l.length; i += 2) {
      final (g, perdedor, metodo, asalto, _) = _disputarEnElMundo(l[i], l[i + 1], liga, r);
      if (!p.ganadoresDeLasSeries.contains(g.name)) p.ganadoresDeLasSeries.add(g.name);
      _conocer(g.name, kConocerPorOjeo ~/ 2);
      peleas.add('${g.name} gana a ${perdedor.name}: ${nombreDelMetodoPronosticado(metodo)}, asalto $asalto');
    }
    if (p.ganadoresDeLasSeries.length > 12) {
      p.ganadoresDeLasSeries.removeRange(0, p.ganadoresDeLasSeries.length - 12);
    }
    final TipoDeRecinto tipo = kTiposDeRecinto.first;
    final int publico = min(tipo.aforo, (150 + p.prestigio * 12 + (p.fansPorPais[sede.pais] ?? 0) / 40).round());
    final int entradas = publico * (precioDeLaEntrada(p.prestigio) * sede.precio * 0.6).round();
    final int bar = (publico * kBarPorEspectador * sede.precio).round();
    final int bolsas = peleas.length * kBolsaDeAspirante * 3;
    final int alquiler = (tipo.alquiler * sede.coste * 0.8).round();
    final int produccion = (tipo.produccion * sede.coste * 0.6).round();
    final int seguro = peleas.length * 2 * kSeguroPorPeleador;
    final int licencia = p.licencias.contains(sede.pais) ? 0 : licenciaDePais(sede);
    final int tv = p.prestigio >= 50 ? (p.tele?.porEvento ?? 0) ~/ 4 : 0;
    final cuentas = CuentasDelEvento(
      publico: publico,
      entradas: entradas,
      tv: tv,
      patrocinio: 0,
      bar: bar,
      bolsas: bolsas,
      recinto: alquiler,
      produccion: produccion,
      promocion: 0,
      seguro: seguro,
      licencia: licencia,
      peleas: peleas,
      avisos: ['Los ganadores quieren firmar contigo: los tienes en Fichajes.'],
    );
    for (final (String c, int i) in [
      ('Entradas', entradas),
      ('Tele', tv),
      ('Bar y merchandising', bar),
      ('Bolsas', -bolsas),
      ('Recinto', -alquiler),
      ('Producción', -produccion),
      ('Seguro médico', -seguro),
      ('Licencias', -licencia),
    ]) {
      p.apuntar(year, month, c, i);
    }
    p.licencias.add(sede.pais);
    p.ultimoEvento = _mesAbs;
    p.fans += publico ~/ 3;
    v.apunta('${p.siglas} Series en ${sede.ciudad}: ${peleas.length} peleas de aspirantes. '
        '${cuentas.resultado >= 0 ? 'Ganas' : 'Pierdes'} \$${cifraCorta(cuentas.resultado.abs())}.');
    return cuentas;
  }

  /// La sede, el recinto y la promoción que elige tu equipo: en casa, el
  /// recinto más grande que se llenaría (el completo también mira fuera).
  (TipoDeRecinto, Ciudad, int) eleccionDelEquipo() {
    final Promotora p = _promo!;
    final List<TipoDeRecinto> posibles = kTiposDeRecinto.where((x) => x.prestigioMinimo <= p.prestigio).toList();
    final int demandaEsperada = 200 + p.prestigio * 35 + 300 + (p.fansPorPais[p.paisDeCasa] ?? 0) ~/ 25;
    final TipoDeRecinto rec = posibles.lastWhere((x) => x.aforo <= demandaEsperada * 1.15, orElse: () => posibles.first);
    Ciudad sede = sedeDeCasa;
    if (p.equipo == EquipoDePromotora.completo) {
      // Si hay una sede que paga por acogerte, allí.
      final List<Ciudad> conCanon = sedesPosibles.where((s) => canonDeLaSede(s, p.prestigio) > 0).toList();
      if (conCanon.isNotEmpty) sede = conCanon.first;
    }
    return (rec, sede, rec == kTiposDeRecinto.first ? kPromocion[1] : kPromocion[2]);
  }

  /// Al cerrar el mes: el evento si lo organiza tu equipo, los gastos fijos,
  /// los peleadores (ánimo, renovaciones, los que se van), la tele y los
  /// patrocinadores; y si la caja se hunde, cierras.
  void _mesDeLaPromotora(SegundaVida v, Random r) {
    final Promotora? p = _promo;
    if (p == null) return;
    if (p.organizaElEquipo && p.equipo != EquipoDePromotora.ninguno && !eventoEsteMes && eventoProgramado == null && nocheEnCurso == null) {
      if (p.cartel.length < 2) p.cartel = propuestaDeCartel();
      final (TipoDeRecinto rec, Ciudad sede, int promo) = eleccionDelEquipo();
      if (celebrarEvento(rec, sede, promo, ppv: puedeHacerPpv && p.prestigio >= 60, rng: r) != null) {
        v.apunta('Tu equipo organiza el evento del mes.');
      }
    }
    _mesDelPromotor(p, v, r);
    // Los gastos fijos.
    p.apuntar(year, month, 'Oficina', -kGastosDeOficina);
    p.apuntar(year, month, 'Equipo', -costeDelEquipo(p.equipo));
    p.apuntar(year, month, 'Personal', -p.personal.fold(0, (a, x) => a + sueldoDelPuesto(x)));
    if (p.deuda > 0) p.apuntar(year, month, 'Intereses', -(p.deuda * kInteresMensual).round());
    // La tienda: camisetas, gorras y los guantes firmados.
    p.apuntar(year, month, 'Tienda', p.fans ~/ 60);
    if (p.sueldoPropio > 0) {
      final int pago = min(p.sueldoPropio, max(0, p.caja));
      if (pago > 0) {
        p.apuntar(year, month, 'Tu sueldo', -pago);
        _bolsillo('Promotora', pago);
      }
      if (pago < p.sueldoPropio) v.apunta('La caja no da para tu sueldo entero este mes.');
    }
    _mesDeLosPeleadores(v, p, r);
    _mesDeLaTeleYLasMarcas(v, p, r);
    if (p.caja < 0) v.apunta('La caja de ${p.siglas} está en rojo: \$${cifraCorta(p.caja)}.');
    if (p.caja < kQuiebraDeLaPromotora) {
      p.fin = '${p.nombre} cierra: las deudas se la comen.';
      v.apunta(p.fin!);
      _addSocialNews('Cierra ${p.nombre}, la promotora de $tuNombreDeSiempre.');
    }
  }

  void _mesDeLosPeleadores(SegundaVida v, Promotora p, Random r) {
    // Quien se despedía y no ha peleado en cuatro meses se va igual.
    for (final e in p.despedidas.entries.toList()) {
      if (e.value.$3 < _mesAbs) _traspasar(e.key, e.value.$1, e.value.$2);
    }
    if (p.cara != null && !p.contratos.containsKey(p.cara)) p.cara = null;
    final ContratoDePeleador? deLaCara = p.contratos[p.cara];
    if (deLaCara != null) deLaCara.animo = (deLaCara.animo + 2).clamp(0, 100);
    _revisarElTorneo();
    final Set<String> pide = pidenElTitulo.toSet();
    for (final e in p.contratos.entries.toList()) {
      final String n = e.key;
      final ContratoDePeleador c = e.value;
      final Fighter? f = delMundo(n);
      if (f == null) {
        _sacarDeLaPromotora(n);
        v.apunta('$n se retira.');
        continue;
      }
      // Sin pelear se enfrían.
      if (_mesAbs - c.ultimaPelea > 4) c.animo = (c.animo - 6).clamp(0, 100);
      // El que pide el título y no lo tiene se impacienta.
      if (pide.contains(n)) c.animo = (c.animo - 4).clamp(0, 100);
      if (c.animo < 20 && c.peleas > 0) {
        _sacarDeLaPromotora(n);
        v.apunta('$n pide la carta de libertad: lleva demasiado sin pelear. Se la das.');
        continue;
      }
      // Contrato cumplido: tu abogado renueva a los que valen; sin abogado,
      // tras dos meses sin renovar se van.
      if (c.peleas <= 0) {
        if (p.tiene(PuestoDePersonal.abogado)) {
          final int pide = pideAlRenovar(n);
          final double media = p.contratos.keys
                  .map(delMundo)
                  .whereType<Fighter>()
                  .map(nivelDe)
                  .fold(0.0, (a, x) => a + x) /
              max(1, p.contratos.length);
          if (p.campeones.containsValue(n) || nivelDe(f) >= media - 2) {
            renovar(n, bolsa: min(pide, (c.bolsa * 1.3).round()), rng: r);
          } else {
            _sacarDeLaPromotora(n);
            v.apunta('Tu abogado deja ir a $n al acabar su contrato.');
          }
        } else if (_mesAbs - c.ultimaPelea > 2) {
          _sacarDeLaPromotora(n);
          v.apunta('$n acaba contrato y, sin oferta de renovación, se va.');
        }
        continue;
      }
      // Las ligas grandes vienen a por los mejores.
      final bool apetecible = nivelDe(f) >= 66 && ((p.rachas[n] ?? 0) >= 2 || p.campeones.containsValue(n));
      if (apetecible && !p.ofertasDeFuera.containsKey(n) && !p.despedidas.containsKey(n) && r.nextInt(100) < 6) {
        final List<League> mayores = availableLeagues
            .where((l) =>
                l.acronym != 'IMAF' &&
                l.acronym != 'DWC' &&
                ligaActiva(l) &&
                l.prestige > p.prestigio + 10 &&
                objetivosMundo.containsKey('${l.acronym}|${f.weightClass}'))
            .toList()
          ..sort((a, b) => a.prestige.compareTo(b.prestige));
        if (mayores.isNotEmpty) {
          final League l = mayores.first;
          p.ofertasDeFuera[n] = (l.acronym, rescisionDe(c));
          v.apunta('${l.name} quiere a $n y ofrece \$${cifraCorta(rescisionDe(c))} por su contrato.');
        }
      }
    }
    // El campeón que no defiende en nueve meses pierde el cinturón.
    for (final e in p.campeones.entries.toList()) {
      final ContratoDePeleador? c = p.contratos[e.value];
      if (c != null && _mesAbs - c.ultimaPelea >= 9) {
        p.campeones.remove(e.key);
        v.apunta('${e.value} lleva nueve meses sin defender: el cinturón queda vacante.');
      }
    }
  }

  void _mesDeLaTeleYLasMarcas(SegundaVida v, Promotora p, Random r) {
    if (p.tele != null && p.tele!.hasta <= _mesAbs) {
      v.apunta('Se acaba tu contrato con ${p.tele!.cadena}.');
      p.tele = null;
    }
    if (p.tele == null && p.ofertaDeTele == null && r.nextInt(100) < 25) {
      final Cadena? c = kCadenas.lastWhere((c) => c.prestigioMinimo <= p.prestigio,
          orElse: () => const Cadena('', 999, 0, 0));
      if (c != null && c.prestigioMinimo <= p.prestigio) {
        p.ofertaDeTele =
            ContratoDeTele(c.nombre, ofertaDeTele(c, p.prestigio), c.eventosAlAno, _mesAbs + 24, ppv: c.ppv);
        v.apunta('${c.nombre} quiere emitir tus eventos: \$${cifraCorta(p.ofertaDeTele!.porEvento)} por evento.');
      }
    }
    p.patrocinios.removeWhere((x) => x.hasta <= _mesAbs);
    if (p.ofertaDePatrocinio == null && p.patrocinios.length < 1 + p.prestigio ~/ 25 && r.nextInt(100) < 20) {
      p.ofertaDePatrocinio = ofertaDePatrocinio(p.prestigio, p.fans, _mesAbs, r,
          ocupados: {for (final x in p.patrocinios) x.sector});
      v.apunta('${p.ofertaDePatrocinio!.marca} quiere patrocinar ${p.siglas}.');
    }
    // Al cerrar el año: cumplir con la tele y las marcas, y el mejor del año.
    if (month == 12) {
      final int hechos = p.anoDeLosEventos == year ? p.eventosDelAno : 0;
      if (p.tele != null && hechos < p.tele!.eventosAlAno) {
        v.apunta('${p.tele!.cadena} rompe el contrato: prometiste ${p.tele!.eventosAlAno} eventos y diste $hechos.');
        p
          ..tele = null
          ..prestigio = (p.prestigio - 3).clamp(0, kPrestigioMaximo);
      }
      final int antes = p.patrocinios.length;
      p.patrocinios.removeWhere((x) => hechos < x.eventosAlAno);
      if (p.patrocinios.length < antes) v.apunta('Algún patrocinador se va: no diste los eventos que pedía.');
      final String? mejor = (p.rachas.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).firstOrNull?.key;
      if (mejor != null && (p.rachas[mejor] ?? 0) >= 2) {
        v.apunta('$mejor, peleador del año en ${p.siglas}.');
        p.contratos[mejor]?.animo = 100;
      }
    }
  }

  /// La cierras tú: lo que quede en la caja vuelve a tu bolsillo (o pagas lo
  /// que debe).
  void cerrarLaPromotora() {
    final Promotora? p = _promo;
    if (p == null) return;
    if (p.deuda > 0) {
      p.apuntar(year, month, 'Devolución', -p.deuda);
      p.deuda = 0;
    }
    if (p.caja != 0) {
      _bolsillo('Promotora', p.caja);
      p.apuntar(year, month, p.caja > 0 ? 'Retirada' : 'Capital', -p.caja);
    }
    p.fin = 'Cierras ${p.nombre} y das la carta de libertad a todos.';
    p.contratos.clear();
    p.cartel.clear();
    p.despedidas.clear();
    p
      ..torneo = null
      ..cara = null;
    _vida.legado.add('${p.nombre}: ${p.eventos} eventos, prestigio ${p.prestigio}, '
        '${p.masCampeones} campeones a la vez. Cerrada en $year.');
    _vida.apunta(p.fin!);
  }

  // ── Mánager de peleadores (lib/despues.dart y lib/agencia_pro.dart) ──

  /// Abres tu agencia. Con [clientesIniciales], empiezas ya representando a
  /// unas promesas con hambre que se fían de ti (sin prima), para no empezar
  /// con la cartera vacía.
  void empezarComoManager({int clientesIniciales = 0}) {
    final SegundaVida v = _vida;
    if (v.agencia?.activa ?? false) return;
    final Agencia a = Agencia(fama: (v.fama ~/ 2).clamp(5, 40));
    v.agencia = a;
    v.apunta('Abres tu agencia: representas a peleadores y les buscas peleas a cambio de una comisión.');
    _addSocialNews('$tuNombreDeSiempre abre su agencia de representación.');
    if (clientesIniciales <= 0) return;
    // Jóvenes con récord corto y ganador, de promotoras que tengan ranking,
    // que no piden más nombre del que tienes.
    final List<Fighter> l = mundo
        .where((f) =>
            f.name != currentFighter.name &&
            f.age >= 20 &&
            f.age <= 27 &&
            f.wins >= 2 &&
            f.wins > f.losses &&
            famaQuePide(f) <= a.fama &&
            ligaDeEtiqueta(f.leagueTag) != null)
        .toList()
      ..sort((x, y) => nivelDe(y).compareTo(nivelDe(x)));
    final Set<String> pesos = {};
    for (final f in l) {
      if (a.representados.length >= min(clientesIniciales, representadosMaximosAhora)) break;
      // De pesos distintos: así no se pisan las peleas.
      if (!pesos.add(f.weightClass)) continue;
      representar(f);
    }
  }

  Agencia? get _agencia => segundaVida?.agencia?.activa ?? false ? segundaVida!.agencia : null;

  void ponerComision(int c) => _agencia?.comision = c;

  /// Peleadores que puedes llevar a la vez: según el nombre de la agencia y
  /// tus asistentes.
  int get representadosMaximosAhora {
    final Agencia? a = _agencia;
    if (a == null) return 0;
    return representadosMaximos(a.fama) + a.cuantos(PuestoDeAgencia.asistente) * 3;
  }

  void cambiarPersonalDeAgencia(PuestoDeAgencia p, int delta) {
    final Agencia? a = _agencia;
    if (a == null) return;
    a.personal[p] = (a.cuantos(p) + delta).clamp(0, p == PuestoDeAgencia.asistente ? 5 : 1);
  }

  void cambiarOjeadorFijo(String destino, bool poner) {
    final Agencia? a = _agencia;
    if (a == null) return;
    if (poner) {
      a.ojeadoresFijos.add(destino);
    } else {
      a.ojeadoresFijos.remove(destino);
    }
  }

  /// Los que podrías representar: los de tu establo, los ojeados y gente del
  /// mundo con hambre de subir (jóvenes con racha).
  List<Fighter> representables({int cuantos = 8}) {
    final Agencia? a = _agencia;
    if (a == null) return const [];
    bool libre(Fighter f) => !a.representados.containsKey(f.name) && f.name != currentFighter.name && f.age <= 34;
    final List<Fighter> tuyos = [
      for (final n in {...a.ojeados, ...companeros})
        if (delMundo(n) case final Fighter f)
          if (libre(f)) f,
    ];
    final List<Fighter> otros = mundo
        .where((f) => libre(f) && !tuyos.contains(f) && f.winStreak >= 2 && f.wins + f.losses >= 4)
        .toList()
      ..sort((x, y) => nivelDe(y).compareTo(nivelDe(x)));
    return [...tuyos, ...otros.where((f) => famaQuePide(f) <= a.fama).take(cuantos - 2), ...otros.take(2)]
        .toSet()
        .toList();
  }

  /// Le ofreces representarle. El motivo si no firma.
  String representar(Fighter f, {int primaDeFichaje = 0}) {
    final Agencia? a = _agencia;
    if (a == null) return 'No tienes agencia.';
    if (f.name == currentFighter.name) return '${f.name} ya tiene su carrera contigo.';
    if (a.representados.containsKey(f.name)) return '${f.name} ya es cliente tuyo.';
    if (a.representados.length >= representadosMaximosAhora) {
      return 'Ya llevas a ${a.representados.length}: con tu fama no puedes atender a más.';
    }
    if (primaDeFichaje > money) return 'No tienes \$${cifraCorta(primaDeFichaje)} para la prima.';
    final bool tuyo = esCompanero(f.name) || a.ojeados.contains(f.name);
    // Una comisión alta pesa; una prima de fichaje convence.
    final int pide = famaQuePide(f) + (a.comision - 10) + (tuyo ? -15 : 0) - primaDeFichaje ~/ 2000;
    if (pide > a.fama) return '${f.name} no firma contigo: busca un mánager con más nombre.';
    if (primaDeFichaje > 0) {
      _bolsillo('Agencia', -primaDeFichaje);
      a.apuntar(year, month, 'Primas de fichaje', -primaDeFichaje);
    }
    a.representados[f.name] = Representado(desde: _mesAbs, comision: a.comision);
    a.ojeados.remove(f.name);
    final String t = '${f.name} firma contigo como mánager (${a.comision}% de comisión, dos años).';
    _vida.apunta(t);
    return t;
  }

  void dejarDeRepresentar(String nombre) {
    final Agencia? a = _agencia;
    if (a == null || a.representados.remove(nombre) == null) return;
    a.ofertas.removeWhere((o) => o.cliente == nombre);
    a.pactadas.removeWhere((o) => o.cliente == nombre);
    _vida.apunta('Dejas de representar a $nombre.');
  }

  /// La bolsa con la que se calcula tu comisión: la de su liga, doble si gana.
  int _bolsaDelMundo(Fighter f, {required bool gano}) {
    // Con contrato en tu promotora cobra lo pactado contigo, no lo de su liga
    // de antes (la comisión salía de una bolsa que nadie le había pagado).
    final int? tuya = _promo?.contratos[f.name]?.bolsa;
    final League? l = _ligaPorSiglas(ligaDeEtiqueta(f.leagueTag) ?? '');
    final int base = tuya ?? l?.basePurse ?? 800;
    return gano ? base * 2 : base;
  }

  /// Una oferta de pelea para [f]: un rival de su liga y su peso, cerca en el
  /// ranking, y la bolsa de su liga según su valor.
  OfertaDePelea? _ofertaPara(Fighter f, Random r, {bool titulo = false}) {
    final String? liga = ligaDeEtiqueta(f.leagueTag);
    final League? l = liga == null ? null : _ligaPorSiglas(liga);
    if (l == null) return null;
    // Quien ya tiene pelea, o pelea solo para tu promotora, no recibe ofertas
    // de su liga; y el rival tampoco puede estar comprometido en otra parte.
    if (_enLaAgenda(f.name)) return null;
    final List<Fighter> div = _divisionDelMundo(l.acronym, f.weightClass)
        .where((x) =>
            x.name != f.name && x.name != currentFighter.name && !_enLaAgenda(x.name) && puedePelear(x, year, month))
        .toList();
    if (div.isEmpty) return null;
    final Fighter rival;
    final PlanDeCarrera plan = planesDeCarrera[f.name] ?? PlanDeCarrera.dinero;
    if (titulo) {
      final Fighter? c = div.where((x) => x.rank == 0).firstOrNull;
      if (c == null) return null;
      rival = c;
    } else {
      // El plan de carrera decide a quién se busca: más arriba (título), a su
      // altura (dinero) o más abajo (rodaje).
      int r0(Fighter x) => x.rank > 15 ? 20 : x.rank;
      final int objetivo = (r0(f) + desplazamientoPorPlan(plan)).clamp(1, 20);
      div.sort((a, b) => (r0(a) - objetivo).abs().compareTo((r0(b) - objetivo).abs()));
      rival = div[r.nextInt(min(3, div.length))];
    }
    final double factor = 1 + (f.rank >= 0 && f.rank <= 5 ? 0.5 : 0) + (titulo ? 1.0 : 0) + valorDeMercado(f) / 400000;
    final int bolsa =
        ((l.basePurse * factor * bolsaPorPlan(plan) * bolsaPorRelacion(relacionCon(l.acronym))) / 50).round() * 50;
    return OfertaDePelea(f.name, rival.name, l.acronym, bolsa, _mesAbs + 1 + r.nextInt(2),
        titulo: titulo, conflicto: _agencia?.representados.containsKey(rival.name) ?? false);
  }

  /// Le buscas pelea a un representado: una vez al mes.
  String buscarPelea(String nombre, {Random? rng}) {
    final Agencia? a = _agencia;
    final Representado? rep = a?.representados[nombre];
    final Fighter? f = delMundo(nombre);
    if (a == null || rep == null || f == null) return '';
    if (rep.ultimaBusqueda == _mesAbs) return 'Ya le has buscado pelea este mes.';
    if (a.pactadas.any((o) => o.cliente == nombre)) return '$nombre ya tiene una pelea pactada.';
    if (peleaSoloParaTi(nombre)) return '$nombre tiene contrato con tu promotora: pelea en tus carteles.';
    if (tienePeleaPendiente(nombre)) return '$nombre ya tiene una pelea con fecha.';
    rep.ultimaBusqueda = _mesAbs;
    final OfertaDePelea? o = _ofertaPara(f, rng ?? _rng);
    if (o == null) return 'Nadie quiere pelear con $nombre ahora mismo.';
    a.ofertas.add(o);
    return 'Oferta para $nombre: ${o.rival}, \$${cifraCorta(o.bolsa)}.';
  }

  /// Pides más bolsa: con abogado sale mejor; si aprietas mucho, la retiran.
  String pedirMas(OfertaDePelea o, {Random? rng}) {
    final Agencia? a = _agencia;
    if (a == null || !a.ofertas.contains(o)) return '';
    final Random r = rng ?? _rng;
    final int abogado = a.cuantos(PuestoDeAgencia.abogado);
    final double exito = 0.5 + abogado * 0.15 - o.pedidas * 0.15;
    o.pedidas++;
    if (r.nextDouble() < exito) {
      o.bolsa = ((o.bolsa * 1.2) / 50).round() * 50;
      _moverRelacion(o.liga, -1);
      return 'Aceptan: la bolsa de ${o.cliente} sube a \$${cifraCorta(o.bolsa)}.';
    }
    if (r.nextDouble() < 0.45 - abogado * 0.1) {
      a.ofertas.remove(o);
      _moverRelacion(o.liga, -5);
      final Representado? rep = a.representados[o.cliente];
      if (rep != null) rep.satisfaccion = (rep.satisfaccion - 8).clamp(0, 100);
      return 'Retiran la oferta para ${o.cliente}. Has apretado demasiado.';
    }
    return 'No ceden: la oferta sigue en \$${cifraCorta(o.bolsa)}.';
  }

  String aceptarOferta(OfertaDePelea o, {ClausulaDeBolsa clausula = ClausulaDeBolsa.porVictoria}) {
    final Agencia? a = _agencia;
    if (a == null || !a.ofertas.contains(o)) return '';
    // Desde que llegó la oferta, uno de los dos puede haberse comprometido.
    for (final n in [o.cliente, o.rival]) {
      if (_enLaAgenda(n)) {
        a.ofertas.remove(o);
        return 'La oferta se cae: $n ya tiene otra pelea.';
      }
    }
    a.ofertas.remove(o);
    o.clausula = clausula;
    _moverRelacion(o.liga, 3);
    a.pactadas.add(o);
    a.ofertas.removeWhere((x) => x.cliente == o.cliente);
    final String t = 'Pactada: ${o.cliente} contra ${o.rival}${o.titulo ? ' por el título' : ''}, '
        '\$${cifraCorta(o.bolsa)}.';
    _vida.apunta(t);
    return t;
  }

  void rechazarOferta(OfertaDePelea o) {
    if (_agencia?.ofertas.remove(o) ?? false) _moverRelacion(o.liga, o.conflicto ? -6 : -3);
  }

  /// Campaña por el título para un #1-#3: cuesta y no siempre sale.
  String campanaPorElTitulo(String nombre, {Random? rng}) {
    final Agencia? a = _agencia;
    final Fighter? f = delMundo(nombre);
    if (a == null || f == null || !a.representados.containsKey(nombre)) return '';
    if (f.rank < 1 || f.rank > 3) return '$nombre tiene que estar entre los tres primeros.';
    if (a.ofertas.any((o) => o.cliente == nombre && o.titulo)) return 'Ya tiene la oferta por el título.';
    const int coste = 3000;
    if (money < coste) return 'La campaña cuesta \$${cifraCorta(coste)}.';
    _bolsillo('Agencia', -coste);
    a.apuntar(year, month, 'Campañas', -coste);
    final Random r = rng ?? _rng;
    final double p = 0.3 + a.fama / 200 + (f.rank == 1 ? 0.2 : 0) + (f.winStreak >= 3 ? 0.1 : 0);
    if (r.nextDouble() >= p) return 'La promotora no se convence: $nombre tendrá que ganar otra.';
    final OfertaDePelea? o = _ofertaPara(f, r, titulo: true);
    if (o == null) return 'El cinturón está parado: no hay campeón contra el que pelear.';
    a.ofertas.add(o);
    final String t = '¡Lo consigues! Oferta por el título para $nombre contra ${o.rival}.';
    _vida.apunta(t);
    return t;
  }

  /// Le buscas un patrocinador: una vez cada tres meses.
  String buscarPatrocinioParaCliente(String nombre, {Random? rng}) {
    final Agencia? a = _agencia;
    final Representado? rep = a?.representados[nombre];
    final Fighter? f = delMundo(nombre);
    if (a == null || rep == null || f == null) return '';
    if (_mesAbs - rep.ultimoPatrocinio < 3) return 'Ya lo intentaste hace poco.';
    rep.ultimoPatrocinio = _mesAbs;
    final Random r = rng ?? _rng;
    final double p = 0.25 + a.cuantos(PuestoDeAgencia.prensa) * 0.2 + valorDeMercado(f) / 500000 + a.fama / 300;
    if (r.nextDouble() >= p) return 'Ninguna marca se interesa por $nombre de momento.';
    final int mensual = ((valorDeMercado(f) / 300) / 50).round().clamp(6, 400) * 50;
    final String marca = kMarcasDePeleadores[r.nextInt(kMarcasDePeleadores.length)];
    a.patrocinios.add(PatrocinioDeCliente(nombre, marca, mensual, _mesAbs + 12));
    rep.satisfaccion = (rep.satisfaccion + 10).clamp(0, 100);
    final String t = '$marca patrocina a $nombre: \$${cifraCorta(mensual)} al mes; tu parte, $kComisionDePatrocinio%.';
    _vida.apunta(t);
    return t;
  }

  /// Le pagas un campamento de élite: mejora un poco. Una vez cada seis meses.
  String pagarCampamento(String nombre, {Random? rng}) {
    final Agencia? a = _agencia;
    final Representado? rep = a?.representados[nombre];
    final Fighter? f = delMundo(nombre);
    if (a == null || rep == null || f == null) return '';
    if (_mesAbs - rep.ultimoCampamento < 6) return 'Ya hizo un campamento hace poco.';
    if ([f.striking, f.grappling, f.cardio, f.takedownDefense, f.fightIq].every((x) => x >= f.potentialCap)) {
      return '$nombre ya está en su techo: un campamento no le haría mejor.';
    }
    final int coste = 4000 + (nivelDe(f) - 50).clamp(0, 40).round() * 150;
    if (money < coste) return 'El campamento cuesta \$${cifraCorta(coste)}.';
    _bolsillo('Agencia', -coste);
    a.apuntar(year, month, 'Campamentos', -coste);
    rep.ultimoCampamento = _mesAbs;
    final Random r = rng ?? _rng;
    // Dos atributos, un punto o dos, sin pasar de su techo.
    void sube(void Function(int) poner, int valor) => poner(max(valor, min(f.potentialCap, valor + 1 + r.nextInt(2))));
    final List<void Function()> mejoras = [
      if (f.striking < f.potentialCap) () => sube((x) => f.striking = x, f.striking),
      if (f.grappling < f.potentialCap) () => sube((x) => f.grappling = x, f.grappling),
      if (f.cardio < f.potentialCap) () => sube((x) => f.cardio = x, f.cardio),
      if (f.takedownDefense < f.potentialCap) () => sube((x) => f.takedownDefense = x, f.takedownDefense),
      if (f.fightIq < f.potentialCap) () => sube((x) => f.fightIq = x, f.fightIq),
    ]..shuffle(r);
    for (final mejora in mejoras.take(2)) {
      mejora();
    }
    rep.satisfaccion = (rep.satisfaccion + 10).clamp(0, 100);
    final String t = 'Pagas a $nombre un campamento de élite (\$${cifraCorta(coste)}): vuelve mejor.';
    _vida.apunta(t);
    return t;
  }

  /// Una ronda de medios: entrevistas, pódcast y redes. Una vez cada tres meses.
  String rondaDeMedios(String nombre) {
    final Agencia? a = _agencia;
    final Representado? rep = a?.representados[nombre];
    final Fighter? f = delMundo(nombre);
    if (a == null || rep == null || f == null) return '';
    if (_mesAbs - rep.ultimosMedios < 3) return 'Ya hizo medios hace poco.';
    const int coste = 800;
    if (money < coste) return 'Cuesta \$${cifraCorta(coste)}.';
    _bolsillo('Agencia', -coste);
    a.apuntar(year, month, 'Medios', -coste);
    rep.ultimosMedios = _mesAbs;
    final int antes = f.socialMediaFollowers;
    f.socialMediaFollowers = (antes * 1.1 + 2000 + a.cuantos(PuestoDeAgencia.prensa) * 3000).round();
    rep.satisfaccion = (rep.satisfaccion + 5).clamp(0, 100);
    final String t = 'Ronda de medios para $nombre: +${cifraCorta(f.socialMediaFollowers - antes)} seguidores.';
    _vida.apunta(t);
    return t;
  }

  /// Al cerrar el mes: gastos, las peleas pactadas de este mes, comisiones,
  /// patrocinios, ánimo, renovaciones, ofertas nuevas y los ojeadores.
  void _mesDeLaAgencia(SegundaVida v) {
    final Agencia? a = _agencia;
    if (a == null) return;
    final Random r = _rng;
    // Gastos.
    final int gastos = kOficinaDeAgencia +
        a.personal.entries.fold<int>(0, (s, e) => s + sueldoDelPuestoDeAgencia(e.key) * e.value) +
        a.ojeadoresFijos.length * kSueldoDeOjeador;
    _bolsillo('Agencia', -gastos);
    a.apuntar(year, month, 'Oficina y sueldos', -gastos);
    // Tentaciones, licencias, planes de retirada (lib/realismo.dart).
    _mesDelAgenteRealista(a, v);
    // Las pactadas de este mes.
    final Set<String> pelearonPactada = {};
    for (final o in a.pactadas.where((o) => o.mes <= _mesAbs).toList()) {
      a.pactadas.remove(o);
      final Fighter? f = delMundo(o.cliente), rival = delMundo(o.rival);
      final League? l = _ligaPorSiglas(o.liga);
      if (f == null || rival == null || l == null || !a.representados.containsKey(o.cliente)) continue;
      // Pelear fuera de su país pide visado: sin asistente, a veces no llega.
      if (l.region != '' && !_esDeLaRegion(f, l) && a.cuantos(PuestoDeAgencia.asistente) == 0 &&
          r.nextDouble() < kProbDeVisadoFallido) {
        final Representado rep = a.representados[o.cliente]!;
        rep.satisfaccion = (rep.satisfaccion - 6).clamp(0, 100);
        v.apunta('El visado de ${f.name} no llega a tiempo: se cae su pelea contra ${rival.name}. Un asistente lo habría evitado.');
        continue;
      }
      // Tu agenda: si vas, se nota en él; si faltas a su noche grande, también.
      final bool vas = acompanadas.remove('${o.cliente}|${o.mes}');
      if (vas) {
        _bolsillo('Agencia', -kCosteDeAcompanar);
        a.apuntar(year, month, 'Viajes a las peleas', -kCosteDeAcompanar);
        f.fightIq += 2;
      }
      final (g, perdedor, metodo, asalto, _) = _disputarEnElMundo(f, rival, l, r, titulo: o.titulo);
      if (vas) f.fightIq -= 2;
      final bool gano = identical(g, f);
      pelearonPactada.add(f.name);
      final Representado rep = a.representados[o.cliente]!;
      if (vas) {
        rep.satisfaccion = (rep.satisfaccion + kSatisfaccionPorAcompanar).clamp(0, 100);
      } else if (o.titulo) {
        rep.satisfaccion = (rep.satisfaccion - kSatisfaccionPorFaltar).clamp(0, 100);
        v.apunta('No fuiste a la noche grande de ${f.name}: no te lo perdona del todo.');
      }
      final int bolsa =
          bolsaSegunClausula(o.bolsa, o.clausula, gano: gano, finalizo: metodo != MetodoPronosticado.decision);
      // Si los dos son tuyos, cobras de los dos, y el que pierde lo nota.
      if (o.conflicto && a.representados.containsKey(rival.name)) {
        pelearonPactada.add(rival.name);
        final Representado repRival = a.representados[rival.name]!;
        final int otra = ((gano ? o.bolsa : o.bolsa * 2) * repRival.comision / 100).round();
        a.ganado += otra;
        _bolsillo('Agencia', otra);
        a.apuntar(year, month, 'Comisiones', otra);
        final Representado derrotado = gano ? repRival : rep;
        derrotado.satisfaccion = (derrotado.satisfaccion - 10).clamp(0, 100);
        v.apunta('${perdedor.name} pierde contra otro cliente tuyo y no te lo perdona del todo.');
      }
      // Lo que adelantaste se descuenta de la bolsa.
      final int debe = adelantos[f.name] ?? 0;
      if (debe > 0) {
        final int devuelve = min(debe, bolsa ~/ 2);
        adelantos[f.name] = debe - devuelve;
        if (adelantos[f.name] == 0) adelantos.remove(f.name);
        _bolsillo('Adelantos devueltos', devuelve);
        a.apuntar(year, month, 'Adelantos devueltos', devuelve);
      }
      final int comision = _comisionNeta(f.name, l, bolsa, rep, v);
      a.ganado += comision;
      _bolsillo('Agencia', comision);
      a.apuntar(year, month, 'Comisiones', comision);
      // Con la ley de protección, las bolsas son públicas.
      if (kTopeDeComision.containsKey(kPaisDeRegion[l.region] ?? '')) {
        rep.satisfaccion =
            (rep.satisfaccion + satisfaccionPorTransparencia(bolsa, _bolsaDelMundo(f, gano: gano))).clamp(0, 100);
      }
      rep
        ..mesesSinPelear = 0
        ..satisfaccion = (rep.satisfaccion + (gano ? 8 : -3)).clamp(0, 100);
      if (gano) a.fama = (a.fama + (o.titulo ? 6 : 1)).clamp(0, 100);
      if (o.titulo && gano) {
        a.titulos++;
        final String clave = '${l.acronym}_${f.weightClass}';
        if (f.weightClass == currentFighter.weightClass) {
          _nuevoCampeon(clave, LeagueChampion(l.acronym, f.weightClass, f.name, monthWon: month, yearWon: year));
        }
        _addSocialNews('${f.name}, representado por $tuNombreDeSiempre, nuevo campeón de ${l.name}.');
      }
      v.apunta('${f.name} ${gano ? 'gana a' : 'pierde con'} ${rival.name}'
          '${o.titulo ? ' por el título' : ''} (${nombreDelMetodoPronosticado(metodo)}, asalto $asalto). '
          'Tu comisión: \$${cifraCorta(comision)}.');
    }
    // Los demás: lo que peleen por su cuenta, y el ánimo.
    for (final e in a.representados.entries.toList()) {
      final Fighter? f = delMundo(e.key);
      final Representado rep = e.value;
      if (f == null) {
        a.representados.remove(e.key);
        _retiradaDelCliente(e.key, a, v);
        continue;
      }
      _valorDeCliente[f.name] = valorDeMercado(f);
      if (!pelearonPactada.contains(f.name)) {
        final FightRecord? ultima = f.history.firstOrNull;
        final bool peleo = ultima != null && ultima.ano == year && ultima.mes == month;
        if (peleo) {
          rep.mesesSinPelear = 0;
          final int comision = _comisionNeta(f.name, _ligaPorSiglas(ligaDeEtiqueta(f.leagueTag) ?? ''),
              _bolsaDelMundo(f, gano: ultima.result == 'W'), rep, v);
          a.ganado += comision;
          _bolsillo('Agencia', comision);
          a.apuntar(year, month, 'Comisiones', comision);
          v.apunta('${f.name} pelea (${ultima.result == 'W' ? 'gana' : 'pierde'}): tu comisión, \$${cifraCorta(comision)}.');
        } else {
          rep.mesesSinPelear++;
          if (rep.mesesSinPelear >= 3) rep.satisfaccion = (rep.satisfaccion - 4).clamp(0, 100);
          if (rep.mesesSinPelear >= kMesesSinPelearParaIrse) {
            a.representados.remove(e.key);
            v.apunta('${f.name} lleva $kMesesSinPelearParaIrse meses sin pelear y se busca otro mánager.');
            continue;
          }
        }
      }
      // El contrato contigo: renueva si está contento; una estrella pide
      // pagar menos comisión.
      if (rep.hasta <= _mesAbs) {
        if (rep.satisfaccion >= 55) {
          rep.hasta = _mesAbs + kMesesDeRepresentacion;
          if (valorDeMercado(f) > 200000 && rep.comision > 10) rep.comision -= 5;
          v.apunta('${f.name} renueva contigo dos años más (${rep.comision}%).');
        } else {
          a.representados.remove(e.key);
          v.apunta('${f.name} no renueva contigo: no está contento.');
          continue;
        }
      }
      // Otras agencias lo tientan: cuanto menos contento, más (lib/realismo.dart).
      if (!tentaciones.any((t) => t.cliente == f.name) &&
          valorDeMercado(f) > 30000 &&
          r.nextDouble() < probDeTentacion(rep.satisfaccion)) {
        final String otra = kAgenciasRivales[r.nextInt(kAgenciasRivales.length)];
        tentaciones.add(Tentacion(f.name, otra, _mesAbs));
        v.apunta('$otra está tentando a ${f.name}: le prometen más. Contesta en Contactos antes de fin de mes.');
      }
      // Ofertas que llegan solas: más con jefe de prensa.
      if (!a.pactadas.any((o) => o.cliente == f.name) &&
          !a.ofertas.any((o) => o.cliente == f.name) &&
          puedePelear(f, year, month) &&
          r.nextInt(100) < 20 + a.cuantos(PuestoDeAgencia.prensa) * 10) {
        final OfertaDePelea? o = _ofertaPara(f, r);
        if (o != null) a.ofertas.add(o);
      }
    }
    // Las ofertas caducan al mes.
    a.ofertas.removeWhere((o) => o.mes <= _mesAbs);
    // Patrocinios de los tuyos: tu parte, cada mes.
    a.patrocinios.removeWhere((x) => x.hasta <= _mesAbs || !a.representados.containsKey(x.cliente));
    final int dePatrocinios = a.patrocinios.fold(0, (s, x) => s + x.mensual * kComisionDePatrocinio ~/ 100);
    if (dePatrocinios > 0) {
      a.ganado += dePatrocinios;
      _bolsillo('Agencia', dePatrocinios);
      a.apuntar(year, month, 'Patrocinios', dePatrocinios);
    }
    // Los ojeadores fijos mandan una promesa al mes.
    for (final destino in a.ojeadoresFijos) {
      final DestinoDeOjeo? d = kDestinosDeOjeo.where((x) => x.nombre == destino).firstOrNull;
      if (d == null) continue;
      final List<Fighter> jovenes = mundo
          .where((f) =>
              f.age <= 24 &&
              f.wins + f.losses <= 5 &&
              d.paises.contains(paisDe(f)) &&
              !a.ojeados.contains(f.name) &&
              !a.representados.containsKey(f.name))
          .toList()
        ..sort((x, y) => y.potentialCap.compareTo(x.potentialCap));
      if (jovenes.isEmpty) continue;
      final Fighter f = jovenes[r.nextInt(min(4, jovenes.length))];
      a.ojeados.add(f.name);
      _conocer(f.name, kConocerPorOjeo);
      v.apunta('Tu ojeador en $destino te manda un nombre: ${f.name}, ${f.age} años.');
    }
    if (a.ojeados.length > 20) a.ojeados.removeRange(0, a.ojeados.length - 20);
    _mesDelAgente(a, v, r);
    // El agente del año.
    if (month == 12) {
      final int victorias = a.representados.keys
          .map(delMundo)
          .whereType<Fighter>()
          .fold(0, (s, f) => s + f.history.where((h) => h.ano == year && h.result == 'W').length);
      if (victorias >= 10 || a.titulos > 0 && victorias >= 5) {
        a.fama = (a.fama + 5).clamp(0, 100);
        v.apunta('Te eligen mánager del año: $victorias victorias de los tuyos.');
        _addSocialNews('$tuNombreDeSiempre, mánager del año.');
      }
    }
  }

  // ── EL OFICIO DE AGENTE (lib/agencia_pro.dart) ────────────────────────

  /// El plan de carrera de cada cliente.
  Map<String, PlanDeCarrera> planesDeCarrera = {};

  /// Tu relación con cada promotora (por siglas internas), 0-100.
  Map<String, int> relacionConPromotoras = {};

  /// Las líneas de ropa lanzadas: cliente → ventas al mes.
  Map<String, int> lineasDeRopa = {};

  /// Lo que te deben tus clientes por adelantos de bolsa.
  Map<String, int> adelantos = {};

  /// El último mes (absoluto) de la provocación y del cambio de peso de cada uno.
  Map<String, int> ultimaProvocacion = {};
  Map<String, int> ultimoCambioDePeso = {};

  /// Las crisis de imagen por resolver.
  List<CrisisDeCliente> crisisDeClientes = [];

  int relacionCon(String liga) => relacionConPromotoras[liga] ?? kRelacionInicial;

  void _moverRelacion(String liga, int cuanto) =>
      relacionConPromotoras[liga] = (relacionCon(liga) + cuanto).clamp(0, 100);

  bool _esDeLaRegion(Fighter f, League l) {
    final String pais = paisDe(f);
    return kPaisDeRegion[l.region] == pais || l.region.contains(pais);
  }

  /// El plan de carrera de [nombre].
  void ponerPlanDeCarrera(String nombre, PlanDeCarrera p) {
    planesDeCarrera[nombre] = p;
    final Representado? rep = _agencia?.representados[nombre];
    if (rep != null) rep.satisfaccion = (rep.satisfaccion + 2).clamp(0, 100);
  }

  /// Subes o bajas de categoría a un cliente: empieza sin ranking. Bajando
  /// llega más grande (más pegada y aguante) pero el corte le quita aire;
  /// subiendo es más rápido pero pega menos para el peso.
  String cambiarDeCategoriaAlCliente(String nombre, {required bool subir}) {
    final Representado? rep = _agencia?.representados[nombre];
    final Fighter? f = delMundo(nombre);
    if (rep == null || f == null) return '';
    if (_mesAbs - (ultimoCambioDePeso[nombre] ?? -99) < kMesesEntreCambiosDePeso) {
      return '$nombre cambió de categoría hace poco: espera.';
    }
    final String? nueva = categoriaVecina(f.weightClass, subir ? 1 : -1);
    if (nueva == null) return 'No hay categoría ${subir ? 'por encima' : 'por debajo'}.';
    if (_agencia!.pactadas.any((o) => o.cliente == nombre)) return '$nombre tiene una pelea pactada en su peso.';
    if (_noPuedeCambiarDePeso(nombre) case final String no) return no;
    final String antes = f.weightClass;
    f.weightClass = nueva;
    _dejaSuPeso(f, antes);
    if (subir) {
      f.striking = min(99, f.striking + 1);
      f.power = max(1, f.power - 2);
    } else {
      f.power = min(99, f.power + 2);
      f.chin = min(99, f.chin + 1);
      f.cardio = max(1, f.cardio - 2);
    }
    ultimoCambioDePeso[nombre] = _mesAbs;
    _agencia!.ofertas.removeWhere((o) => o.cliente == nombre);
    _vida.apunta('$nombre ${subir ? 'sube' : 'baja'} a ${nombrePeso(nueva)}: empieza sin ranking.');
    _addSocialNews('$nombre ${subir ? 'sube' : 'baja'} de categoría por consejo de su mánager: ahora, ${nombrePeso(nueva)}.');
    return '$nombre ${subir ? 'sube' : 'baja'} a ${nombrePeso(nueva)}. Empieza sin ranking.';
  }

  /// Por qué [nombre] no puede cambiar de peso ahora, o null.
  String? _noPuedeCambiarDePeso(String nombre) {
    if (tienePeleaPendiente(nombre)) return '$nombre tiene una pelea con fecha en su peso.';
    if (_promo?.torneo?.vivos.contains(nombre) ?? false) return '$nombre sigue vivo en el torneo de tu promotora.';
    return null;
  }

  /// [f] (de tu establo, tu cliente o tu promotora) ya no pelea en [antes]: su
  /// cinturón de liga queda vacante para el aspirante, el de tu promotora
  /// también, y sale del borrador de tu cartel. Antes se llevaba el cinturón
  /// puesto a otra categoría.
  void _dejaSuPeso(Fighter f, String antes) {
    final League? liga = _ligaPorSiglas(ligaDeEtiqueta(f.leagueTag) ?? '');
    final LeagueChampion? c = liga == null ? null : leagueChampions['${liga.acronym}_$antes'];
    f.rank = 99;
    if (liga != null && c?.fighterName == f.name) {
      _dejarVacanteEnPeso(liga, antes, '${f.name} deja vacante el cinturón de ${liga.name} para cambiar de categoría.');
    }
    final Promotora? p = _promo;
    if (p != null) {
      if (p.campeones[antes] == f.name) {
        p.campeones.remove(antes);
        _vida.apunta('${f.name} cambia de categoría: el cinturón de ${nombrePeso(antes)} de ${p.siglas} queda vacante.');
      }
      p.cartel.removeWhere((x) => x.a == f.name || x.b == f.name);
    }
    _leagueRosters.clear();
  }

  /// Provocas en redes a alguien de arriba: si cuela, la promotora monta la
  /// pelea con más bolsa (con el campeón, por el título); si no, el ridículo.
  String provocarEnRedes(String nombre, {Random? rng}) {
    final Agencia? a = _agencia;
    final Representado? rep = a?.representados[nombre];
    final Fighter? f = delMundo(nombre);
    if (a == null || rep == null || f == null) return '';
    if (f.rank < 1 || f.rank > 10) return 'Para provocar a los de arriba hay que estar en el top 10.';
    if (_mesAbs - (ultimaProvocacion[nombre] ?? -99) < 3) return 'Ya provocó hace poco: no quemes la jugada.';
    if (a.pactadas.any((o) => o.cliente == nombre)) return '$nombre ya tiene pelea pactada.';
    if (peleaSoloParaTi(nombre)) return '$nombre tiene contrato con tu promotora: pelea en tus carteles.';
    if (tienePeleaPendiente(nombre)) return '$nombre ya tiene una pelea con fecha.';
    ultimaProvocacion[nombre] = _mesAbs;
    final Random r = rng ?? _rng;
    final String? acr = ligaDeEtiqueta(f.leagueTag);
    final League? l = acr == null ? null : _ligaPorSiglas(acr);
    if (l == null) return '';
    final List<Fighter> arriba = _divisionDelMundo(l.acronym, f.weightClass)
        .where((x) =>
            x.name != f.name && x.name != currentFighter.name && !_enLaAgenda(x.name) &&
            x.rank >= 0 && x.rank < f.rank && x.rank <= 5)
        .toList();
    if (arriba.isEmpty) return 'No hay nadie por encima a quien provocar.';
    final Fighter objetivo = arriba.first;
    f.gainFollowers(15000);
    final double prob = (0.30 + a.fama / 300 + (f.winStreak >= 3 ? 0.15 : 0)).clamp(0.1, 0.75);
    if (r.nextDouble() < prob) {
      final bool titulo = objetivo.rank == 0;
      final int bolsa = ((l.basePurse * (titulo ? 2.6 : 1.9) * bolsaPorRelacion(relacionCon(l.acronym))) / 50).round() * 50;
      a.ofertas.removeWhere((o) => o.cliente == nombre);
      a.ofertas.add(OfertaDePelea(nombre, objetivo.name, l.acronym, bolsa, _mesAbs + 2, titulo: titulo));
      _addSocialNews('$nombre llama a ${objetivo.name} en redes y la ${l.siglas} recoge el guante.');
      return 'Cuela: la ${l.siglas} ofrece $nombre contra ${objetivo.name}${titulo ? ' por el título' : ''}.';
    }
    rep.satisfaccion = (rep.satisfaccion - 3).clamp(0, 100);
    _moverRelacion(l.acronym, -4);
    _addSocialNews('$nombre provoca a ${objetivo.name}, que ni contesta.');
    return '${objetivo.name} ni contesta y la ${l.siglas} no lo ve. $nombre queda algo en evidencia.';
  }

  /// Respondes a una crisis de imagen de un cliente.
  String resolverCrisis(CrisisDeCliente c, RespuestaACrisis respuesta, {Random? rng}) {
    final Agencia? a = _agencia;
    final Representado? rep = a?.representados[c.cliente];
    if (a == null || !crisisDeClientes.remove(c) || rep == null) return '';
    final Random r = rng ?? _rng;
    switch (respuesta) {
      case RespuestaACrisis.comunicado:
        _bolsillo('Crisis de clientes', -kCosteDelComunicado);
        a.apuntar(year, month, 'Crisis de clientes', -kCosteDelComunicado);
        rep.satisfaccion = (rep.satisfaccion - 2).clamp(0, 100);
        return 'Comunicado y disculpa de ${c.cliente}: se pasa la página.';
      case RespuestaACrisis.abogado:
        final int coste = a.cuantos(PuestoDeAgencia.abogado) > 0 ? 0 : kCosteDelAbogadoDeCrisis;
        if (coste > 0) {
          _bolsillo('Crisis de clientes', -coste);
          a.apuntar(year, month, 'Crisis de clientes', -coste);
        }
        rep.satisfaccion = (rep.satisfaccion + 4).clamp(0, 100);
        return 'Tu abogado lo arregla${coste == 0 ? '' : ' (\$${cifraCorta(coste)})'}. ${c.cliente} te lo agradece.';
      case RespuestaACrisis.silencio:
        if (r.nextBool()) return 'Silencio: la gente se olvida. Esta vez ha salido bien.';
        a.fama = max(0, a.fama - 5);
        rep.satisfaccion = (rep.satisfaccion - 6).clamp(0, 100);
        a.patrocinios.removeWhere((x) => x.cliente == c.cliente);
        _addSocialNews('La polémica de ${c.cliente} sigue creciendo: pierde a sus patrocinadores.');
        return 'El silencio no funciona: ${c.cliente} pierde sus patrocinios y tu agencia, nombre.';
    }
  }

  /// Lanzas una línea de ropa de un cliente con seguidores: cuesta de entrada
  /// y deja ventas cada mes; el 30%, para la agencia.
  String lanzarLineaDeRopa(String nombre) {
    final Representado? rep = _agencia?.representados[nombre];
    final Fighter? f = delMundo(nombre);
    if (rep == null || f == null) return '';
    if (lineasDeRopa.containsKey(nombre)) return '$nombre ya tiene su línea de ropa.';
    if (f.socialMediaFollowers < kSeguidoresParaRopa) {
      return 'Para vender ropa hacen falta ${cifraCorta(kSeguidoresParaRopa)} seguidores; tiene ${cifraCorta(f.socialMediaFollowers)}.';
    }
    if (money < kCosteDeLaLineaDeRopa) return 'No te llega: lanzarla cuesta \$${cifraCorta(kCosteDeLaLineaDeRopa)}.';
    _bolsillo('Línea de ropa', -kCosteDeLaLineaDeRopa);
    _agencia!.apuntar(year, month, 'Línea de ropa', -kCosteDeLaLineaDeRopa);
    lineasDeRopa[nombre] = ventasDeRopa(f.socialMediaFollowers);
    rep.satisfaccion = (rep.satisfaccion + 8).clamp(0, 100);
    _addSocialNews('$nombre lanza su línea de ropa.');
    return 'Sale la línea de ropa de $nombre: unas \$${cifraCorta(lineasDeRopa[nombre]!)} de ventas al mes.';
  }

  /// Le adelantas dinero a un cliente: lo devuelve de sus bolsas.
  String adelantarBolsa(String nombre) {
    final Representado? rep = _agencia?.representados[nombre];
    if (rep == null) return '';
    if ((adelantos[nombre] ?? 0) > 0) return '$nombre aún te debe el último adelanto.';
    if (money < kAdelantoDeBolsa) return 'No te llega para adelantarle nada.';
    _bolsillo('Adelantos', -kAdelantoDeBolsa);
    _agencia!.apuntar(year, month, 'Adelantos', -kAdelantoDeBolsa);
    adelantos[nombre] = kAdelantoDeBolsa;
    rep.satisfaccion = (rep.satisfaccion + 8).clamp(0, 100);
    return 'Le adelantas \$${cifraCorta(kAdelantoDeBolsa)} a $nombre: lo devolverá de sus bolsas.';
  }

  /// Cada mes: las ventas de ropa, las crisis que salen y las ofertas entre
  /// dos clientes tuyos; y en diciembre, cómo ha ido el plan de carrera.
  void _mesDelAgente(Agencia a, SegundaVida v, Random r) {
    _mesDelAgenteMas(a, v, r);
    lineasDeRopa.removeWhere((n, _) => !a.representados.containsKey(n));
    for (final e in lineasDeRopa.entries) {
      final int tuyo = e.value * kParteDeLaRopa ~/ 100;
      a.ganado += tuyo;
      _bolsillo('Agencia', tuyo);
      a.apuntar(year, month, 'Línea de ropa', tuyo);
    }
    crisisDeClientes.removeWhere((c) => !a.representados.containsKey(c.cliente) || _mesAbs - c.mes > 2);
    for (final n in a.representados.keys) {
      if (crisisDeClientes.any((c) => c.cliente == n) || r.nextDouble() >= kProbDeCrisis) continue;
      final TipoDeCrisis t = TipoDeCrisis.values[r.nextInt(TipoDeCrisis.values.length)];
      crisisDeClientes.add(CrisisDeCliente(n, t, _mesAbs));
      v.apunta('Crisis: ${nombreDeLaCrisis(t).toLowerCase()} de $n. Hay que responder.');
    }
    // Dos tuyos cerca en el ranking: la promotora quiere enfrentarlos.
    final List<Fighter> tuyos = [for (final n in a.representados.keys) if (delMundo(n) case final Fighter f) f];
    for (final x in tuyos) {
      if (r.nextInt(100) >= 6 || a.ofertas.any((o) => o.cliente == x.name) || _enLaAgenda(x.name)) continue;
      final Fighter? y = tuyos
          .where((z) =>
              z.name != x.name &&
              z.weightClass == x.weightClass &&
              z.leagueTag == x.leagueTag &&
              z.rank >= 1 &&
              z.rank <= 15 &&
              x.rank >= 1 &&
              (z.rank - x.rank).abs() <= 3 &&
              !_enLaAgenda(z.name))
          .firstOrNull;
      final League? l = _ligaPorSiglas(ligaDeEtiqueta(x.leagueTag) ?? '');
      if (y == null || l == null) continue;
      a.ofertas.add(OfertaDePelea(x.name, y.name, l.acronym, ((l.basePurse * 1.6) / 50).round() * 50, _mesAbs + 2,
          conflicto: true));
      v.apunta('La ${l.siglas} quiere enfrentar a dos de los tuyos: ${x.name} contra ${y.name}.');
    }
    if (month == 12) {
      for (final e in planesDeCarrera.entries.toList()) {
        final Representado? rep = a.representados[e.key];
        final Fighter? f = delMundo(e.key);
        if (rep == null || f == null) {
          planesDeCarrera.remove(e.key);
          continue;
        }
        final int victorias = f.history.where((h) => h.ano == year && h.result == 'W').length;
        final bool cumplido = switch (e.value) {
          PlanDeCarrera.titulo => f.rank >= 0 && f.rank <= 5,
          PlanDeCarrera.dinero => victorias >= 1 && f.history.where((h) => h.ano == year).length >= 2,
          PlanDeCarrera.rodaje => victorias >= 2,
        };
        rep.satisfaccion = (rep.satisfaccion + (cumplido ? 8 : -5)).clamp(0, 100);
        if (cumplido) a.fama = (a.fama + 1).clamp(0, 100);
        v.apunta('${e.key}: el plan "${nombreDelPlanDeCarrera(e.value).toLowerCase()}" ${cumplido ? 'se cumple' : 'no se cumple'} este año.');
      }
    }
  }

  /// Intentas que una promotora mayor fiche a tu representado. Una vez cada
  /// tres meses por peleador.
  String buscarleUnaPromotoraMejor(String nombre, {Random? rng}) {
    final Agencia? a = _agencia;
    final Representado? rep = a?.representados[nombre];
    final Fighter? f = delMundo(nombre);
    if (a == null || rep == null || f == null) return '';
    if (_mesAbs - rep.ultimoIntento < 3) return 'Ya lo intentaste hace poco: espera unos meses.';
    rep.ultimoIntento = _mesAbs;
    final League? actual = _ligaPorSiglas(ligaDeEtiqueta(f.leagueTag) ?? '');
    final int prestigio = actual?.prestige ?? 0;
    final List<League> arriba = availableLeagues
        .where((l) =>
            l.acronym != 'IMAF' &&
            l.acronym != 'DWC' &&
            ligaActiva(l) &&
            l.prestige > prestigio &&
            l.prestige <= prestigio + 25 &&
            objetivosMundo.containsKey('${l.acronym}|${f.weightClass}'))
        .toList()
      ..sort((x, y) => x.prestige.compareTo(y.prestige));
    if (arriba.isEmpty) return 'No hay promotora por encima que encaje con ${f.name} ahora mismo.';
    final League destino = arriba.first;
    final List<Fighter> div = _divisionDelMundo(destino.acronym, f.weightClass);
    final double media = div.isEmpty ? 70 : div.map(nivelDe).reduce((x, y) => x + y) / div.length;
    final double p = (0.25 +
            (nivelDe(f) - media) / 20 +
            a.fama / 200 +
            (f.winStreak >= 3 ? 0.15 : 0) +
            (f.rank >= 0 && f.rank <= 5 ? 0.1 : 0))
        .clamp(0.05, 0.85);
    if ((rng ?? _rng).nextDouble() >= p) {
      return '${destino.name} no está interesada en ${f.name} por ahora.';
    }
    f
      ..leagueTag = etiquetaPrincipal(destino.acronym)
      ..rank = 99;
    _leagueRosters.clear();
    rep.satisfaccion = (rep.satisfaccion + 15).clamp(0, 100);
    a.fama = (a.fama + 2).clamp(0, 100);
    final String t = '¡Lo consigues! ${destino.name} ficha a ${f.name}.';
    _vida.apunta(t);
    _addSocialNews('${destino.name} ficha a ${f.name}, representado por $tuNombreDeSiempre.');
    return t;
  }

  /// Meses que faltan para el próximo viaje de ojeo (0: puedes viajar).
  int get mesesParaViajar {
    final Agencia? a = _agencia;
    if (a == null) return 0;
    return max(0, kMesesEntreViajes - (_mesAbs - a.ultimoViaje));
  }

  /// Viajas a ojear: vuelves con las promesas que más te llamaron la atención,
  /// y de ellas sabes más que de nadie (su techo, estimado).
  List<Fighter> viajarAOjear(DestinoDeOjeo d, {Random? rng}) {
    final Agencia? a = _agencia;
    if (a == null || mesesParaViajar > 0 || money < d.coste) return const [];
    final Random r = rng ?? _rng;
    _bolsillo('Viajes', -d.coste);
    a.apuntar(year, month, 'Viajes', -d.coste);
    a.ultimoViaje = _mesAbs;
    final List<Fighter> jovenes = mundo
        .where((f) =>
            f.age <= 25 &&
            f.wins + f.losses <= 6 &&
            f.name != currentFighter.name &&
            !a.representados.containsKey(f.name) &&
            d.paises.contains(paisDe(f)))
        .toList();
    jovenes.sort((x, y) => y.potentialCap.compareTo(x.potentialCap));
    final List<Fighter> vistos = [...jovenes.take(3)];
    final List<Fighter> resto = jovenes.skip(3).toList()..shuffle(r);
    vistos.addAll(resto.take(2));
    for (final f in vistos) {
      _conocer(f.name, kConocerPorOjeo);
      if (!a.ojeados.contains(f.name)) a.ojeados.add(f.name);
    }
    if (a.ojeados.length > 20) a.ojeados.removeRange(0, a.ojeados.length - 20);
    _vida.apunta(vistos.isEmpty
        ? 'Viajas a ${d.nombre}, pero no encuentras a nadie que merezca la pena.'
        : 'Viajas a ${d.nombre} y vuelves con ${vistos.length} nombres apuntados.');
    return vistos;
  }

  void cerrarLaAgencia({bool sinLegado = false}) {
    final Agencia? a = _agencia;
    if (a == null) return;
    if (!sinLegado) {
      _vida.legado.add('Tu agencia: ${a.representados.length} clientes, ${a.titulos} títulos, '
          '\$${cifraCorta(a.ganado)} en comisiones. Cerrada en $year.');
    }
    a.fin = 'Cierras tu agencia.';
    a.representados.clear();
    a.ofertas.clear();
    a.pactadas.clear();
    crisisDeClientes.clear();
    lineasDeRopa.clear();
    _vida.apunta(a.fin!);
  }

  /// Lo dejas todo: la segunda vida termina.
  void dejarLaSegundaVida() {
    dejarLaMesa();
    if (_promo != null) cerrarLaPromotora();
    if (_agencia != null) cerrarLaAgencia();
  }

  // ── NÉMESIS: LAS RIVALIDADES CON MEMORIA (lib/nemesis.dart) ─────────

  /// El calor de cada rivalidad (0 a 100), por nombre: peleadores para el
  /// peleador; entrenadores rivales para el entrenador.
  Map<String, int> calorDeRivalidad = {};

  /// Lo que se avivó cada rivalidad este mes: las que no, se enfrían.
  final Set<String> _avivadasEsteMes = {};

  int calorCon(String nombre) => calorDeRivalidad[nombre] ?? 0;

  void calentar(String nombre, int cuanto) {
    if (cuanto == 0) return;
    calorDeRivalidad[nombre] = (calorCon(nombre) + cuanto).clamp(0, 100);
    _avivadasEsteMes.add(nombre);
  }

  /// Tu némesis: el de más calor, si llega.
  String? get nemesis {
    final candidatos = calorDeRivalidad.entries.where((e) => e.value >= kCalorDeNemesis).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return candidatos.firstOrNull?.key;
  }

  /// El calor de la pelea firmada: con el rival o, entrenando, con su
  /// entrenador, lo que sea más.
  int get calorDeLaPelea {
    final ScheduledFight? sf = scheduledFight;
    if (sf == null || sf.isKotsFight) return 0;
    final int conEl = calorCon(sf.opponent.name);
    final int conSuGimnasio = entrenando ? calorCon(entrenadorDelRival(sf.opponent).nombre) : 0;
    return max(conEl, conSuGimnasio);
  }

  /// La intensidad que da a la pelea (0 a 1).
  double get intensidadDeLaPelea => intensidadPorCalor(calorDeLaPelea);

  /// Tras la pelea: la rivalidad se calienta, más si acaba antes, hay
  /// polémica o es por el título. Entrenando, también la de los gimnasios.
  String? calentarTrasLaPelea({
    required Fighter rival,
    required bool finalizacion,
    required bool polemica,
    required bool titulo,
  }) {
    final bool yaHabia = calorCon(rival.name) > 0 || rivals.contains(rival.name);
    final int antes = calorCon(rival.name);
    if (yaHabia || finalizacion || polemica) {
      calentar(rival.name,
          kCalorPorPelea + (finalizacion ? kCalorPorFinal : 0) + (polemica ? kCalorPorPolemica : 0) + (titulo ? kCalorPorTitulo : 0));
    }
    if (entrenando) {
      final c = entrenadorDelRival(rival);
      calentar(c.nombre, 8 + (c.elite ? 4 : 0) + (polemica ? 6 : 0));
    }
    final int despues = calorCon(rival.name);
    if (antes < kCalorDeNemesis && despues >= kCalorDeNemesis) {
      _addSocialNews('${currentFighter.name} y ${rival.name}: ya no es una rivalidad, es algo personal.');
      _hito(TipoHito.otro, 'Némesis: ${rival.name}', detalle: 'Ya es algo personal.');
      return '${rival.name} ya es tu némesis: la próxima vez la pelea venderá sola y será una guerra.';
    }
    return null;
  }

  /// Cada mes: las que no se avivaron se enfrían; las calientes cruzan
  /// palabras en redes, y a veces os cruzáis en un evento.
  void _mesDeLasRivalidades() {
    for (final n in calorDeRivalidad.keys.toList()) {
      if (_avivadasEsteMes.contains(n)) continue;
      calorDeRivalidad[n] = (calorDeRivalidad[n]! - kEnfriamientoMensual).clamp(0, 100);
      if (calorDeRivalidad[n] == 0) calorDeRivalidad.remove(n);
    }
    _avivadasEsteMes.clear();
    final String? n = nemesis;
    if (n == null || entrenando) return;
    if (_rng.nextInt(100) < 30) {
      // Un cruce en redes la mantiene viva, pero no frena el enfriamiento del
      // mes siguiente como lo que haces tú: con `calentar`, en dos años sin
      // nada la rivalidad subía una de cada nueve veces.
      calorDeRivalidad[n] = (calorCon(n) + 3).clamp(0, 100);
      _addSocialNews(_rng.nextBool()
          ? '$n vuelve a cargar contra ${currentFighter.name} en redes. No se olvidan.'
          : '${currentFighter.name} contesta a $n en una entrevista. La guerra sigue.');
    }
    if (pendingEvent == null && _eventCooldown == 0 && _rng.nextInt(100) < 12) {
      pendingEvent = eventoDeEncontronazo(n);
    }
  }

  /// Os cruzáis en un evento: plantarle cara o pasar.
  RandomEvent eventoDeEncontronazo(String rival) => RandomEvent(
        'Encontronazo con $rival',
        'Coincides con $rival en la gala de un evento. Te ve, se acerca y suelta algo delante de las cámaras. '
            'Todo el mundo mira.',
        'Plantarle cara',
        'Pasar de largo',
        (m) {
          m.calentar(rival, kCalorPorEncontronazo);
          final int fans = m.currentFighter.gainFollowers(5000);
          m._addSocialNews('Encontronazo entre ${m.currentFighter.name} y $rival en plena gala.');
          return 'Le plantas cara delante de todos: +${cifraCorta(fans)} seguidores. La rivalidad arde.';
        },
        (m) {
          m.calentar(rival, -5);
          m.currentFighter.discipline = (m.currentFighter.discipline + 1).clamp(0, 99);
          return 'Sigues andando. Que hable él. +1 disciplina; la rivalidad se enfría un poco.';
        },
      );

  // ── EL EQUIPO TÉCNICO (lib/equipo_tecnico.dart) ──────────────────────

  /// Cómo está cada uno de tu equipo técnico, por nombre.
  Map<String, EstadoDelMiembro> equipoTecnico = {};

  /// Tu equipo técnico: el entrenador del gimnasio, los de tu academia y tu
  /// esquina (si no es tu hermano). Nombre y papel.
  List<(String, String)> get miEquipo => [
        if (currentStaff != availableStaff.first) (currentStaff.name, currentStaff.role),
        for (final c in playerGym?.coaches ?? const <Coach>[]) (c.name, c.role),
        if (currentCorner != availableCorners.first) (currentCorner.name, 'Esquina'),
      ];

  EstadoDelMiembro estadoDe(String nombre) =>
      equipoTecnico.putIfAbsent(nombre, () => EstadoDelMiembro(lealtad: lealtadInicial(caracterDelMiembro(nombre))));

  /// Lo que rinde el entrenamiento según cómo está el equipo.
  double get factorDeTuEquipo => factorDelEquipo([for (final (n, _) in miEquipo) estadoDe(n).lealtad]);

  /// Lo que cobran de más por las subidas, al mes.
  int get subidasDelEquipo => [for (final (n, _) in miEquipo) estadoDe(n).subida].fold(0, (a, b) => a + b);

  void _cambiarLealtad(String nombre, int cuanto) {
    final e = estadoDe(nombre);
    e.lealtad = (e.lealtad + cuanto).clamp(0, 100);
  }

  /// Tras una pelea: las victorias unen; las derrotas pesan más a los que
  /// tienen más ambición o peor carácter.
  void _equipoTrasLaPelea({required bool gano}) {
    for (final (n, _) in miEquipo) {
      final CaracterDelMiembro c = caracterDelMiembro(n);
      _cambiarLealtad(n, gano
          ? 2
          : (c == CaracterDelMiembro.ambicioso || c == CaracterDelMiembro.conflictivo ? -3 : -1));
    }
  }

  /// Para los tests.
  void debugMesDelEquipo() => _mesDelEquipo();
  void debugMesDeLasRivalidades() => _mesDeLasRivalidades();
  String debugSeVa(String nombre) => _seVaDelEquipo(nombre);

  /// Se va [nombre] del equipo. Entrenando, quizá se lleva a alguien.
  String _seVaDelEquipo(String nombre) {
    if (currentStaff.name == nombre) currentStaff = availableStaff.first;
    playerGym?.coaches.removeWhere((c) => c.name == nombre);
    if (currentCorner.name == nombre) currentCorner = availableCorners.first;
    equipoTecnico.remove(nombre);
    String texto = '$nombre se va del equipo.';
    if (entrenando && companeros.isNotEmpty && _rng.nextInt(100) < 40) {
      final String quien = companeros[_rng.nextInt(companeros.length)];
      companeros.remove(quien);
      texto = '$nombre se va del equipo y se lleva a $quien.';
    }
    _addSocialNews(texto);
    return texto;
  }

  /// Cada mes: las subidas se pagan, el dinero que no llega pesa y, a veces,
  /// pasa algo que hay que decidir.
  void _mesDelEquipo() {
    final equipo = miEquipo;
    if (equipo.isEmpty) return;
    for (final (n, _) in equipo) {
      estadoDe(n).meses++;
      if (money < 0) _cambiarLealtad(n, -4);
    }
    if (subidasDelEquipo > 0) apuntar('Equipo', -subidasDelEquipo);
    if (pendingEvent != null || _eventCooldown > 0 || injuredWeeks > 0) return;
    final RandomEvent? ev = eventoDelEquipo(_rng);
    if (ev != null) pendingEvent = ev;
  }

  /// Lo que puede pasar este mes en el equipo, o null.
  RandomEvent? eventoDelEquipo(Random r, {bool forzar = false}) {
    final equipo = miEquipo;
    if (equipo.isEmpty) return null;
    // Te lo quieren quitar: más a menudo si está a disgusto.
    for (final (n, rol) in equipo) {
      final e = estadoDe(n);
      final int prob = e.lealtad < 45 ? 6 : (caracterDelMiembro(n) == CaracterDelMiembro.ambicioso ? 3 : 1);
      if (forzar || r.nextInt(100) < prob) return _eventoDeRobo(n, rol);
    }
    // Pide una subida: los ambiciosos, cada ocho meses.
    for (final (n, rol) in equipo) {
      final e = estadoDe(n);
      if (caracterDelMiembro(n) == CaracterDelMiembro.ambicioso && e.meses >= 8 && e.meses % 8 == 0) {
        return _eventoDeSubida(n, rol);
      }
      if (forzar) return _eventoDeSubida(n, rol);
    }
    // Choque: hace falta un conflictivo y alguien más.
    if (equipo.length >= 2) {
      final List<(String, String)> conflictivos = [
        for (final x in equipo)
          if (caracterDelMiembro(x.$1) == CaracterDelMiembro.conflictivo) x,
      ];
      if (conflictivos.isNotEmpty && (forzar || r.nextInt(100) < 6)) {
        final (String a, _) = conflictivos.first;
        final (String b, _) = equipo.firstWhere((x) => x.$1 != a);
        return _eventoDeChoque(a, b);
      }
    }
    return null;
  }

  int _sueldoDe(String nombre) {
    if (currentStaff.name == nombre) return currentStaff.monthlyCost;
    for (final c in playerGym?.coaches ?? const <Coach>[]) {
      if (c.name == nombre) return c.monthlySalary;
    }
    if (currentCorner.name == nombre) return currentCorner.costPerFight ~/ 3;
    return 500;
  }

  RandomEvent _eventoDeSubida(String nombre, String rol) {
    final int subida = max(100, ((_sueldoDe(nombre) * 0.25) / 50).round() * 50);
    return RandomEvent(
      'Pide una subida',
      '$nombre ($rol) quiere ganar más: pide \$$subida más al mes. Dice que en otros gimnasios se lo pagarían.',
      'Subírselo (+\$$subida/mes)',
      'No hay dinero para eso',
      (m) {
        final e = m.estadoDe(nombre);
        e.subida += subida;
        m._cambiarLealtad(nombre, 15);
        return 'Se lo subes. $nombre lo valora: lealtad +15.';
      },
      (m) {
        m._cambiarLealtad(nombre, -20);
        if (m.estadoDe(nombre).lealtad < kLealtadParaIrse) return 'Le dices que no. ${m._seVaDelEquipo(nombre)}';
        return 'Le dices que no. $nombre se lo toma mal: lealtad -20.';
      },
    );
  }

  RandomEvent _eventoDeRobo(String nombre, String rol) {
    final int igualar = max(150, ((_sueldoDe(nombre) * 0.4) / 50).round() * 50);
    return RandomEvent(
      'Te quieren quitar a $nombre',
      'Un gimnasio rival le ofrece a $nombre ($rol) más dinero y un puesto mejor. Te lo cuenta él: si igualas, se queda.',
      'Igualar (+\$$igualar/mes)',
      'Dejarle ir',
      (m) {
        m.estadoDe(nombre).subida += igualar;
        m._cambiarLealtad(nombre, 12);
        return 'Igualas la oferta. $nombre se queda y lo agradece: lealtad +12.';
      },
      (m) => m._seVaDelEquipo(nombre),
    );
  }

  RandomEvent _eventoDeChoque(String a, String b) {
    return RandomEvent(
      'Choque en el equipo',
      '$a y $b chocan delante de todos: uno quiere más carga, el otro más descanso. Te toca decidir a quién das la razón.',
      'Razón a $a',
      'Razón a $b',
      (m) {
        m._cambiarLealtad(a, 10);
        m._cambiarLealtad(b, -15);
        return '$a se crece; $b se lo guarda. Lealtad: $a +10, $b -15.';
      },
      (m) {
        m._cambiarLealtad(b, 10);
        m._cambiarLealtad(a, -15);
        return '$b se crece; $a se lo guarda. Lealtad: $b +10, $a -15.';
      },
    );
  }

  // ── DÓNDE VIVES (lib/base.dart) ──────────────────────────────────────

  /// La ciudad en la que vives y entrenas (null: en casa).
  String? ciudadBase;

  /// Meses que llevas en ella.
  int mesesEnLaBase = 0;

  /// Tu base: la de fuera, o la de casa.
  BaseDeOperaciones get base => basePorId(ciudadBase) ?? baseDeCasa(paisDelJugador);

  bool get vivesFuera => base.pais != paisDelJugador;

  /// Desde dónde viajas: el jet lag sale de donde vives.
  String get paisDeBase => base.pais;

  /// Si ahora puedes mudarte: sin una pelea encima.
  bool get puedesMudarte => scheduledFight == null || weeksUntilFight() >= 21;

  /// Lo que te ahorras (negativo) o pagas de más en impuestos respecto a casa,
  /// en tanto por uno.
  double get diferenciaFiscal => base.impuestos - baseDeCasa(paisDelJugador).impuestos;

  /// Te mudas a [nueva] (o a casa, con null). Devuelve lo que ha pasado.
  String mudarseA(BaseDeOperaciones? nueva) {
    final BaseDeOperaciones destino = nueva ?? baseDeCasa(paisDelJugador);
    if (destino.id == base.id) return 'Ya vives en ${destino.ciudad}.';
    if (!puedesMudarte) return 'Con una pelea firmada no es momento de mudarse.';
    final int coste = costeDeMudanza(destino, entrenando: entrenando);
    if (money < coste) return 'La mudanza cuesta \$$coste y no te llega.';
    apuntar('Mudanza', -coste);
    ciudadBase = nueva?.id;
    mesesEnLaBase = 0;
    fatigue = (fatigue + 10).clamp(0.0, 100.0);
    final List<String> partes = ['-\$$coste de mudanza'];
    // La pareja: irse lejos pesa en casa; volver, alivia.
    if (vida.conPareja) {
      vida.tension = (vida.tension + (nueva == null ? -15 : 15)).clamp(0, 100);
      partes.add(nueva == null ? 'en casa respiran' : '${vida.pareja} no lo lleva bien');
    }
    // El gimnasio se muda: no todo el establo te sigue.
    if (entrenando && nueva != null && companeros.isNotEmpty) {
      final List<String> quedan = [...companeros]..shuffle(_rng);
      final int seVan = (companeros.length / 3).ceil();
      final List<String> fuera = quedan.take(seVan).toList();
      companeros.removeWhere(fuera.contains);
      partes.add('${fuera.join(', ')} ${fuera.length == 1 ? 'no se muda' : 'no se mudan'} contigo');
    }
    _addSocialNews(nueva == null
        ? '${currentFighter.name} vuelve a casa: deja ${base.ciudad} y entrena otra vez donde empezó.'
        : (entrenando
            ? '${entrenador!.nombre} abre su gimnasio en ${destino.ciudad} y se lleva a ${currentFighter.name}.'
            : '${currentFighter.name} se muda a ${destino.ciudad} para preparar sus peleas.'));
    _hito(TipoHito.vida, nueva == null ? 'Vuelves a casa' : 'Te mudas a ${destino.ciudad}', detalle: destino.descripcion);
    return 'Te mudas a ${destino.ciudad}: ${partes.join(' · ')}.';
  }

  /// Cada mes en la base: lo que cuesta vivir allí respecto a casa, la
  /// pareja y el público de casa, que te va olvidando.
  void _mesEnLaBase() {
    mesesEnLaBase++;
    final int extra = base.costeDeVida - baseDeCasa(paisDelJugador).costeDeVida;
    if (extra != 0) apuntar('Vivienda', -extra);
    if (!vivesFuera) return;
    if (vida.conPareja) vida.tension = (vida.tension + 1).clamp(0, 100);
    if (mesesEnLaBase % 2 == 0) tiron = (tiron - 1).clamp(0, 100);
    if (mesesEnLaBase == kMesesParaAdoptarte) {
      _addSocialNews('${base.ciudad} ya siente a ${currentFighter.name} como uno de los suyos.');
    }
  }

  /// Los impuestos de lo que ganas, según dónde vives respecto a casa.
  /// Devuelve el aviso, si hay diferencia.
  String? impuestosDeLaBase(int ingreso, {bool avisar = true}) {
    if (ingreso <= 0) return null;
    final int diferencia = (ingreso * diferenciaFiscal).round();
    if (diferencia == 0) return null;
    apuntar('Impuestos', -diferencia);
    if (!avisar) return null;
    return diferencia < 0
        ? 'Vivir en ${base.ciudad}: te ahorras \$${-diferencia} de impuestos en esta bolsa.'
        : 'Vivir en ${base.ciudad}: pagas \$$diferencia más de impuestos en esta bolsa.';
  }

  /// Para los tests: un mes en la base, y una tirada de mejora de [clave].
  void debugMesEnLaBase() => _mesEnLaBase();
  void debugProbarMejora(String clave, Random r) {
    final int v = currentFighter.subSkills[clave] ?? 60;
    if (r.nextInt(100) < _subSkillImproveChance(v, clave: clave)) currentFighter.subSkills[clave] = v + 1;
  }

  /// El público de tu ciudad de adopción, tras un año allí.
  bool get teHanAdoptado => vivesFuera && mesesEnLaBase >= kMesesParaAdoptarte;

  // ── EL MERCADO DE PROMOTORAS (lib/mercado.dart) ───────────────────────

  /// Las opciones avanzadas de la partida (lib/opciones_partida.dart).
  OpcionesDePartida opciones = OpcionesDePartida();

  /// Si el mercado se mueve en esta partida.
  bool get mercadoVivo => opciones.mercadoVivo;
  set mercadoVivo(bool v) => opciones.mercadoVivo = v;

  /// Pone las ligas como están en esta partida: su mercado y su economía.
  void aplicarLigas() => aplicarMercado(estadoDeLigas, factorBolsas: opciones.factorBolsas);

  /// Cómo está cada liga que ha cambiado: quebrada, comprada, absorbida.
  Map<String, EstadoDeLiga> estadoDeLigas = {};

  /// Lo que ha pasado, lo último primero.
  List<MovimientoDelMercado> movimientosDelMercado = [];

  bool ligaActiva(League l) => ligaActivaEn(estadoDeLigas, l.acronym);

  /// Las plantillas objetivo sin las ligas cerradas: el mundo no las rellena.
  Map<String, int> get objetivosActivos {
    final Map<String, int> activos = {
      for (final e in objetivosMundo.entries)
        if (ligaActivaEn(estadoDeLigas, e.key.split('|').first)) e.key: e.value,
    };
    // Las plazas de una promotora cerrada no desaparecen: la que la absorbió
    // crece con ellas, y si quebró, las ocupa la abierta más parecida de su
    // peso (donde fueron a parar sus peleadores). Si no, el mundo se iría
    // encogiendo con cada fusión.
    for (final e in objetivosMundo.entries) {
      final List<String> partes = e.key.split('|');
      final String acr = partes.first;
      if (ligaActivaEn(estadoDeLigas, acr)) continue;
      final String peso = partes.last;
      final String? absorbe = estadoDeLigas[acr]?.absorbidaPor;
      String? destino = absorbe != null && activos.containsKey('$absorbe|$peso') ? absorbe : null;
      if (destino == null) {
        final League? vieja = availableLeagues.where((l) => l.acronym == acr).firstOrNull;
        final List<League> parecidas = [
          for (final l in availableLeagues)
            if (l.acronym != acr && l.acronym != 'IMAF' && l.acronym != 'DWC' && activos.containsKey('${l.acronym}|$peso')) l,
        ]..sort((a, b) =>
            (a.prestige - (vieja?.prestige ?? 0)).abs().compareTo((b.prestige - (vieja?.prestige ?? 0)).abs()));
        destino = parecidas.firstOrNull?.acronym;
      }
      if (destino != null) activos['$destino|$peso'] = activos['$destino|$peso']! + e.value;
    }
    return activos;
  }

  void _registrarMovimiento(TipoDeMovimiento t, League l, String otra, String texto) {
    movimientosDelMercado.insert(0, MovimientoDelMercado(t, l.acronym, otra, _anoReal, _mesReal, texto));
    if (movimientosDelMercado.length > 20) movimientosDelMercado.removeRange(20, movimientosDelMercado.length);
    _addSocialNews(texto);
  }

  /// Los de la liga [acr], menos tú.
  List<Fighter> _plantillaDe(String acr) => [
        for (final f in _globalFighters)
          if (ligaDeEtiqueta(f.leagueTag) == acr && f.name != currentFighter.name) f,
      ];

  /// A dónde va [f] si su liga cierra: una abierta de su peso y nivel, mejor de
  /// su región.
  League? _nuevaCasa(Fighter f, League vieja) {
    final List<League> conSuPeso = [
      for (final l in availableLeagues)
        if (l.acronym != vieja.acronym && l.acronym != 'IMAF' && l.acronym != 'DWC' && ligaActiva(l) &&
            objetivosMundo.containsKey('${l.acronym}|${f.weightClass}'))
          l,
    ];
    if (conSuPeso.isEmpty) return null;
    conSuPeso.sort((a, b) {
      int d(League l) => (l.prestige - vieja.prestige).abs() - (l.region == vieja.region ? 10 : 0);
      return d(a).compareTo(d(b));
    });
    return conSuPeso[_rng.nextInt(min(3, conSuPeso.length))];
  }

  void _mudarA(Fighter f, League l) {
    f.leagueTag = etiquetaPrincipal(l.acronym);
    f.rank = 99;
  }

  /// Los cinturones de una liga que cierra se quedan sin dueño.
  void _quitarCinturones(String acr) => leagueChampions.removeWhere((k, _) => k.startsWith('${acr}_'));

  /// Cada mes: lo que toca por fecha (en enero) y, a veces, un movimiento.
  void _mesDelMercado() {
    if (!mercadoVivo || _globalFighters.isEmpty) return;
    if (_mesReal == 1) _loQueTocaPorFecha();
    if (_rng.nextDouble() >= kMovimientoPorMes) return;
    final mov = elegirMovimiento(estadoDeLigas, _rng);
    if (mov == null) return;
    final (TipoDeMovimiento tipo, League l, League? otra) = mov;
    switch (tipo) {
      case TipoDeMovimiento.quiebra:
        quebrarLiga(l);
      case TipoDeMovimiento.fondo:
        comprarLiga(l);
      case TipoDeMovimiento.fusion:
        fusionarLigas(l, otra!);
      case TipoDeMovimiento.guerraDeFichajes:
        asaltarPlantilla(l, otra!);
      default:
        break;
    }
  }

  /// En enero: vuelven las quebradas y se acaba el dinero de los fondos.
  void _loQueTocaPorFecha() {
    for (final l in availableLeagues) {
      final EstadoDeLiga? e = estadoDeLigas[l.acronym];
      if (e == null) continue;
      if (!e.activa && e.absorbidaPor == null && e.vuelve > 0 && _anoReal >= e.vuelve) {
        e
          ..activa = true
          ..vuelve = 0
          ..bonusPrestigio = -6
          ..hasta = _anoReal + 3;
        aplicarLigas();
        _registrarMovimiento(TipoDeMovimiento.relanzamiento, l, '',
            '${l.name} vuelve con dueños nuevos, más pequeña que antes: ficha para llenar sus carteles.');
      } else if (e.multBolsa > 1 && _anoReal >= e.hasta) {
        e
          ..multBolsa = 1.0
          ..bonusPrestigio = 0
          ..hasta = 0
          ..tocada = true;
        aplicarLigas();
        _registrarMovimiento(TipoDeMovimiento.finDelDinero, l, '',
            'Se acaba el dinero del fondo en ${l.name}: vuelve a pagar lo de antes y se habla de despidos.');
        if (currentLeague?.acronym == l.acronym) {
          alBuzon(l.name, '${l.name} se queda sin el dinero del fondo: las bolsas vuelven a ser las de antes.', tipo: 'mercado');
        }
      } else if (e.activa && e.bonusPrestigio < 0 && e.hasta > 0 && _anoReal >= e.hasta) {
        e
          ..bonusPrestigio = 0
          ..hasta = 0;
        aplicarLigas();
      }
    }
  }

  /// La liga [l] cierra: sus peleadores se van a otras y sus cinturones se
  /// quedan vacantes. Si es la tuya, eres agente libre. Vuelve en dos o tres
  /// años con dueños nuevos.
  void quebrarLiga(League l) {
    final EstadoDeLiga e = estadoDeLigas.putIfAbsent(l.acronym, EstadoDeLiga.new);
    e
      ..activa = false
      ..vuelve = year + 2 + _rng.nextInt(2)
      ..tocada = false;
    for (final f in _plantillaDe(l.acronym)) {
      final League? casa = _nuevaCasa(f, l);
      if (casa != null) _mudarA(f, casa);
    }
    _quitarCinturones(l.acronym);
    _registrarMovimiento(TipoDeMovimiento.quiebra, l, '',
        '${l.name} cierra: no puede pagar las bolsas. Sus peleadores buscan casa.');
    if (currentLeagueOffer?.league.acronym == l.acronym) currentLeagueOffer = null;
    if (currentLeague?.acronym != l.acronym) return;
    // Tu promotora ha cerrado.
    final bool habiaPelea = scheduledFight != null && !scheduledFight!.isKotsFight && !scheduledFight!.boxeo;
    if (habiaPelea) scheduledFight = null;
    currentLeague = null;
    fightsLeftOnContract = 0;
    contrato = null;
    currentFighter.rank = 99;
    _mensaje(agentContract != null ? currentAgent.name : kTuEntrenador,
        '${l.name} ha cerrado. Eres libre: ya estoy llamando a otras promotoras.');
    avisosDeTemporada.add('${l.name} ha cerrado${habiaPelea ? ' y tu pelea se cae' : ''}. '
        'Eres agente libre: las ofertas llegarán de otras promotoras.');
  }

  /// Un fondo compra [l]: más prestigio y bolsas dobles unos años, y ficha a
  /// lo grande en las ligas de su nivel.
  void comprarLiga(League l) {
    final EstadoDeLiga e = estadoDeLigas.putIfAbsent(l.acronym, EstadoDeLiga.new);
    final int base = prestigioDeFabrica(l);
    e
      ..multBolsa = 2.0
      ..bonusPrestigio = max(0, min(12, 95 - base))
      ..hasta = year + 3 + _rng.nextInt(3)
      ..tocada = false;
    aplicarLigas();
    // Ficha a los de arriba de las ligas de su nivel.
    final List<Fighter> estrellas = [
      for (final f in _globalFighters)
        if (f.name != currentFighter.name && f.rank >= 1 && f.rank <= 5 &&
            ligaDeEtiqueta(f.leagueTag) != l.acronym &&
            switch (availableLeagues.where((x) => x.acronym == ligaDeEtiqueta(f.leagueTag)).firstOrNull) {
              final League o? => o.acronym != 'UFA' && o.acronym != 'DWC' && (o.prestige - base).abs() <= 18,
              _ => false,
            } &&
            objetivosMundo.containsKey('${l.acronym}|${f.weightClass}'))
          f,
    ]..shuffle(_rng);
    final List<Fighter> fichados = estrellas.take(6).toList();
    for (final f in fichados) {
      _mudarA(f, l);
    }
    _registrarMovimiento(TipoDeMovimiento.fondo, l, '',
        'Un fondo de inversión compra ${l.name}: bolsas dobles y fichajes de nombre.');
    if (fichados.isNotEmpty) {
      _addSocialNews('${l.name} abre la cartera: ficha a ${fichados.take(3).map((f) => f.name).join(', ')}'
          '${fichados.length > 3 ? ' y ${fichados.length - 3} más' : ''}.');
    }
    final League? mia = currentLeague;
    if (mia != null && mia.acronym != l.acronym && mia.acronym != 'UFA' && currentFighter.rank >= 0 &&
        currentFighter.rank <= 8 && mia.prestige < l.prestige) {
      _mensaje(agentContract != null ? currentAgent.name : kTuEntrenador,
          '${l.name} tiene dinero nuevo y pregunta por ti. Pagan el doble: en cuanto acabe tu contrato, llamarán.');
    }
  }

  /// [grande] absorbe a [chica]: una sola promotora. Los contratos se
  /// respetan en la nueva.
  void fusionarLigas(League chica, League grande) {
    final EstadoDeLiga e = estadoDeLigas.putIfAbsent(chica.acronym, EstadoDeLiga.new);
    e
      ..activa = false
      ..absorbidaPor = grande.acronym
      ..vuelve = 0;
    final EstadoDeLiga g = estadoDeLigas.putIfAbsent(grande.acronym, EstadoDeLiga.new);
    g.bonusPrestigio = max(g.bonusPrestigio, min(g.bonusPrestigio + 4, 95 - prestigioDeFabrica(grande)));
    aplicarLigas();
    for (final f in _plantillaDe(chica.acronym)) {
      if (objetivosMundo.containsKey('${grande.acronym}|${f.weightClass}')) {
        _mudarA(f, grande);
      } else {
        final League? casa = _nuevaCasa(f, chica);
        if (casa != null) _mudarA(f, casa);
      }
    }
    _quitarCinturones(chica.acronym);
    _registrarMovimiento(TipoDeMovimiento.fusion, chica, grande.acronym,
        '${grande.name} absorbe a ${chica.name}: una sola promotora más fuerte.');
    if (currentLeagueOffer?.league.acronym == chica.acronym) currentLeagueOffer = null;
    if (currentLeague?.acronym == chica.acronym) {
      currentLeague = grande;
      currentFighter.rank = 99;
      avisosDeTemporada.add('${grande.name} absorbe a ${chica.name}: tu contrato sigue, ahora en ${grande.name}. '
          'Empiezas sin puesto en su ranking.');
    }
  }

  /// [rica] asalta la plantilla de [victima]: se lleva a varios de su top 10.
  void asaltarPlantilla(League rica, League victima) {
    final List<Fighter> top = [
      for (final f in _plantillaDe(victima.acronym))
        if (f.rank >= 1 && f.rank <= 10 && objetivosMundo.containsKey('${rica.acronym}|${f.weightClass}')) f,
    ]..shuffle(_rng);
    final List<Fighter> fichados = top.take(3 + _rng.nextInt(3)).toList();
    if (fichados.isEmpty) return;
    for (final f in fichados) {
      _mudarA(f, rica);
    }
    _registrarMovimiento(TipoDeMovimiento.guerraDeFichajes, rica, victima.acronym,
        '${rica.name} asalta a ${victima.name}: se lleva a ${fichados.take(3).map((f) => f.name).join(', ')}'
        '${fichados.length > 3 ? ' y ${fichados.length - 3} más' : ''}.');
    if (currentLeague?.acronym == victima.acronym && currentFighter.rank >= 1 && currentFighter.rank <= 5) {
      _mensaje(agentContract != null ? currentAgent.name : kTuEntrenador,
          '${rica.name} también ha preguntado por ti. Cuando acabe tu contrato, tendrás donde elegir.');
    }
  }

  // ── TORNEOS DE GRAPPLING (lib/grappling.dart) ────────────────────────

  /// Las medallas de grappling: "Oro|Copa Mundial de Grappling|2027".
  List<String> medallasDeGrappling = [];

  /// El último torneo, en meses absolutos (año * 12 + mes): uno cada tres.
  int ultimoTorneoDeGrappling = -99;

  /// Si ahora cabe un torneo: sin lesión, sin pelea encima y sin otro reciente.
  bool get cabeUnTorneoDeGrappling {
    if (injuredWeeks > 0 || suspendido) return false;
    if (year * 12 + month - ultimoTorneoDeGrappling < 3) return false;
    final ScheduledFight? sf = scheduledFight;
    return sf == null || (!sf.isKotsFight && weeksUntilFight() >= 10);
  }

  TorneoDeGrappling get torneoDeGrappling => torneoPara(currentFighter);

  /// Medallas por tipo, para la ficha.
  Map<Medalla, int> get medallasPorTipo {
    final Map<Medalla, int> m = {};
    for (final s in medallasDeGrappling) {
      final String tipo = s.split('|').first;
      for (final x in Medalla.values) {
        if (x.name == tipo) m[x] = (m[x] ?? 0) + 1;
      }
    }
    return m;
  }

  /// Disputa el torneo que le toca a tu peleador. Devuelve cómo fue, combate a
  /// combate, y lo que deja.
  String competirEnGrappling({Random? rng}) {
    final Random r = rng ?? _rng;
    final Fighter f = currentFighter;
    final TorneoDeGrappling t = torneoDeGrappling;
    ultimoTorneoDeGrappling = year * 12 + month;
    final Set<String> usados = {for (final x in _globalFighters) x.name, f.name};
    String nombre() => generarNombre(kRegionesParaNombres[r.nextInt(kRegionesParaNombres.length)], r, usados);
    final ResultadoDeGrappling res = disputarTorneo(t, f, r, fatiga: fatigue, nombres: nombre);
    final List<String> lineas = [for (final c in res.combates) lineaDeCombate(c)];

    if (t.inscripcion > 0) apuntar('Grappling', -t.inscripcion);
    if (res.premio > 0) apuntar('Grappling', res.premio);
    fatigue = (fatigue + 6 + 3.0 * res.combates.length).clamp(0.0, 100.0);

    // Lo que se aprende en el tapiz: las llaves con las sumisiones, el suelo
    // con los puntos. Dos puntos como mucho, y sin pasar del techo.
    f.initSubSkills();
    int mejoras = 0;
    final List<String> claves = [];
    for (final c in res.combates.where((c) => c.gano)) {
      if (mejoras >= 2) break;
      final String k = c.porSumision
          ? (r.nextBool() ? kEstrang : kLlaves)
          : (r.nextBool() ? kControlSuelo : kGuardWork);
      final int v = f.subSkills[k] ?? 60;
      if (v < f.potentialCap && r.nextInt(100) < 60) {
        f.subSkills[k] = (v + 1).clamp(1, 100);
        mejoras++;
        claves.add(kSubSkillNames[k] ?? k);
      }
    }
    f.syncStatsFromSubSkills();

    if (res.medalla != Medalla.ninguna) {
      medallasDeGrappling.add('${res.medalla.name}|${t.nombre}|$year');
      final int fans = switch (t.nivel) {
        NivelDeTorneo.open => 800,
        NivelDeTorneo.nacional => 3000,
        NivelDeTorneo.mundial => 15000,
      } * (res.medalla == Medalla.oro ? 2 : 1);
      f.gainFollowers(fans);
      f.morale = (f.morale + (res.medalla == Medalla.oro ? 8 : 4)).clamp(0, 100);
      if (t.nivel != NivelDeTorneo.open || res.medalla == Medalla.oro) {
        _hito(TipoHito.otro, '${nombreDeMedalla(res.medalla)} en el ${t.nombre}', detalle: 'Sin golpes, en el tapiz.');
      }
      if (t.nivel == NivelDeTorneo.mundial) {
        bonusReputation += res.medalla == Medalla.oro ? 4 : 2;
        tiron = (tiron + (res.medalla == Medalla.oro ? 3 : 1)).clamp(0, 100);
        _addSocialNews('${f.name}, ${nombreDeMedalla(res.medalla).toLowerCase()} en la ${t.nombre}. '
            'El mundo del grappling ya le conoce.');
      } else if (res.medalla == Medalla.oro) {
        _addSocialNews('${f.name} gana el ${t.nombre}: ${res.sumisiones} de ${res.victorias} combates por sumisión.');
      }
    } else {
      f.morale = (f.morale - 2).clamp(0, 100);
    }

    final List<String> deja = [
      if (res.medalla != Medalla.ninguna) 'Medalla de ${nombreDeMedalla(res.medalla).toLowerCase()}',
      if (res.premio > 0) '+\$${res.premio} de premio',
      if (t.inscripcion > 0) '-\$${t.inscripcion} de inscripción',
      if (claves.isNotEmpty) '${claves.join(' y ')} +1',
    ];
    lineas.add(deja.isEmpty ? 'Te vas sin medalla, pero con horas de tapiz.' : '${deja.join(' · ')}.');
    if (res.lesion) {
      lineas.add('Te llevas un tirón en la rodilla. ${bajaPorEvento(2 + r.nextInt(2))}');
    }

    // En modo entrenador también compite tu establo.
    if (entrenando) {
      int oros = 0, podios = 0;
      for (final c in equipo) {
        final ResultadoDeGrappling e = disputarTorneo(torneoPara(c), c, r, nombres: nombre);
        if (e.medalla != Medalla.ninguna) podios++;
        if (e.medalla == Medalla.oro) oros++;
        if (e.victorias >= 2) c.submissions = (c.submissions + 1).clamp(1, 99);
      }
      if (equipo.isNotEmpty) {
        lineas.add('Tu establo: $podios ${podios == 1 ? 'podio' : 'podios'}'
            '${oros > 0 ? ', $oros de oro' : ''}. Horas de tapiz sin arriesgar el récord.');
      }
    }
    return lineas.join('\n');
  }

  // ── LA LETRA PEQUEÑA DE LAS MARCAS (lib/clausulas.dart) ───────────────

  /// Después de una pelea: primas, rebajas y las marcas que se van tras una
  /// mala racha. Devuelve el aviso, si hay algo que contar.
  String? primasDeMarcas({required bool gano, required bool finalizo, required bool empate}) {
    if (!empate) _equipoTrasLaPelea(gano: gano);
    if (activeSponsors.isEmpty) return null;
    int primas = 0, rebajas = 0;
    for (final c in activeSponsors) {
      if (gano) {
        primas += valorDeClausula(c.clausulas, TipoDeClausula.primaPorVictoria);
        if (finalizo) primas += valorDeClausula(c.clausulas, TipoDeClausula.primaPorFinal);
      } else if (!empate) {
        rebajas += valorDeClausula(c.clausulas, TipoDeClausula.rebajaPorDerrota);
      }
    }
    final List<String> partes = [];
    if (primas > 0) {
      apuntar('Patrocinios', primas);
      partes.add('+\$$primas en primas de tus marcas');
    }
    if (rebajas > 0) {
      apuntar('Patrocinios', -rebajas);
      partes.add('-\$$rebajas de rebaja por la derrota');
    }
    // Rendimiento: tras N derrotas seguidas la marca puede irse.
    final int racha = currentFighter.history.takeWhile((r) => r.result == 'L').length;
    if (!gano && !empate) {
      for (final c in List<ActiveSponsorContract>.from(activeSponsors)) {
        final int limite = valorDeClausula(c.clausulas, TipoDeClausula.rendimiento);
        if (limite > 0 && racha >= limite && _rng.nextInt(100) < 65) {
          activeSponsors.remove(c);
          pendingRenewalOffers.removeWhere((o) => o.sponsor.name == c.sponsor.name);
          _addSocialNews('${c.sponsor.name} rompe con ${currentFighter.name} tras $racha derrotas seguidas.');
          partes.add('${c.sponsor.name} se va tras la mala racha');
        }
      }
    }
    return partes.isEmpty ? null : 'Marcas: ${partes.join(' · ')}.';
  }

  /// Lo que piden las marcas cada mes: publicar (seguidores) e ir a eventos
  /// (cansan, y algo de carisma).
  void _obligacionesDeMarcas() {
    int publicaciones = 0, eventos = 0;
    for (final c in activeSponsors) {
      publicaciones += valorDeClausula(c.clausulas, TipoDeClausula.publicaciones);
      eventos += valorDeClausula(c.clausulas, TipoDeClausula.eventos);
    }
    if (publicaciones > 0) currentFighter.gainFollowers(publicaciones * 150);
    if (eventos > 0) {
      fatigue = (fatigue + 3.0 * eventos).clamp(0.0, 100.0);
      if (_rng.nextInt(100) < 20 * eventos) {
        currentFighter.charisma = (currentFighter.charisma + 1).clamp(0, 99);
      }
    }
  }

  /// Las marcas con cláusula moral se van y reclaman lo pactado.
  String _clausulaMoral() {
    final List<ActiveSponsorContract> fuera = [
      for (final c in activeSponsors)
        if (tieneClausula(c.clausulas, TipoDeClausula.moral)) c,
    ];
    if (fuera.isEmpty) return '';
    int reclamado = 0;
    for (final c in fuera) {
      activeSponsors.remove(c);
      pendingRenewalOffers.removeWhere((o) => o.sponsor.name == c.sponsor.name);
      reclamado += valorDeClausula(c.clausulas, TipoDeClausula.moral);
      _addSocialNews('${c.sponsor.name} aplica la cláusula moral y rompe con ${currentFighter.name}.');
    }
    apuntar('Patrocinios', -reclamado);
    return ' ${fuera.map((c) => c.sponsor.name).join(', ')} '
        '${fuera.length == 1 ? 'aplica' : 'aplican'} la cláusula moral: rescinden y reclaman \$$reclamado.';
  }

  /// Para los tests: lo que pasa por dentro con las marcas.
  String debugQuizaSeVaUnaMarca(int prob) => _quizaSeVaUnaMarca(prob);
  void debugObligacionesDeMarcas() => _obligacionesDeMarcas();
  void debugGenerarOfertaDeMarca() => _tryGenerateSponsorOffer();

  // ── EL RODAJE EN GRANDES NOCHES (lib/escenario.dart) ─────────────────

  /// Noches grandes (o enormes) y enormes que ha peleado tu peleador.
  int nochesGrandes = 0;
  int nochesEnormes = 0;

  /// El tamaño de la noche de la pelea firmada.
  TamanoDeNoche get tamanoDeLaNoche {
    final ScheduledFight? sf = scheduledFight;
    final League? liga = currentLeague;
    if (sf == null || sf.isKotsFight || liga == null || !isProfessional) return TamanoDeNoche.normal;
    final PosicionEnCartel p = posicionDe(sf.opponent);
    return tamanoDeNoche(
      prestigio: liga.prestige,
      porTitulo: esPeleaPorTitulo(sf.opponent),
      estelar: p == PosicionEnCartel.estelar,
      coestelar: p == PosicionEnCartel.coestelar,
      principal: p == PosicionEnCartel.principal,
      superpelea: sf.superpelea,
    );
  }

  /// Tus nervios esta noche, de 0 a 1.
  double get nerviosDeTuNoche =>
      nerviosDeLaNoche(tamanoDeLaNoche,
          grandes: nochesGrandes,
          enormes: nochesEnormes,
          carisma: currentFighter.charisma,
          psicologia: _conMetodo(MetodoEntrenador.psicologia) || tienePsicologo) *
      nerviosPorCancion(cancionDeEntrada) *
      (desconectadoDeRedes ? kNerviosDesconectado : 1.0);

  /// Los del rival, por lo que ha vivido.
  double get nerviosDelRival {
    final ScheduledFight? sf = scheduledFight;
    if (sf == null) return 0;
    final r = rodajeEstimado(sf.opponent);
    return nerviosDeLaNoche(tamanoDeLaNoche, grandes: r.grandes, enormes: r.enormes, carisma: sf.opponent.charisma);
  }

  /// Después de la pelea: una noche más de rodaje. Si los nervios eran muchos
  /// y se perdió, el pupilo se bloquea (dudas y confianza); si se ganó, los
  /// ha superado. Devuelve el aviso, si lo hay.
  String? apuntarNoche({required TamanoDeNoche tamano, required double nervios, required bool gano}) {
    if (tamano == TamanoDeNoche.normal) return null;
    final bool primeraEnorme = tamano == TamanoDeNoche.enorme && nochesEnormes == 0;
    nochesGrandes++;
    if (tamano == TamanoDeNoche.enorme) nochesEnormes++;
    if (nervios < 0.5) return null;
    final Fighter f = currentFighter;
    if (gano) {
      f.morale = (f.morale + 4).clamp(0, 100);
      if (primeraEnorme) _hito(TipoHito.actuacion, 'Su primera noche enorme, y la gana', detalle: 'Con los nervios encima.');
      return entrenando
          ? '${f.name} ha superado los nervios de su primera gran noche. La siguiente le pesará menos.'
          : 'Has superado los nervios de tu primera gran noche. La siguiente pesará menos.';
    }
    f.dudas = (f.dudas + 8).clamp(0, 100);
    if (entrenando && entrenador != null) {
      entrenador!.confianza = (entrenador!.confianza - 4).clamp(0, 100);
      _mensaje(f.name, 'Coach, me quedé bloqueado. Las luces, la gente... no era yo.');
      return '${f.name} se ha bloqueado en su primera gran noche. Más dudas y algo menos de confianza en ti: '
          'quizá era pronto para tanto escenario.';
    }
    return 'Los nervios de la gran noche te pudieron. Te deja dudas; la próxima vez pesarán menos.';
  }

  // ── LOS RIVALES TE ESTUDIAN (lib/estudio.dart) ──────────────────────

  /// Al firmar una pelea, si eres previsible, el campamento rival lo dice.
  void _elRivalTeEstudia(Fighter rival) {
    final LecturaDeLosRivales l = lecturaDeLosRivales;
    final PatronDeVictoria? p = l.patron;
    if (!l.teTienenEstudiado || p == null || _rng.nextInt(100) >= 70) return;
    _addSocialNews('El equipo de ${rival.name} lo tiene claro: "Sabemos lo que va a hacer '
        '${currentFighter.name}. Va a buscar ${nombreDelPatron(p)} y le estaremos esperando."');
  }

  /// Dónde va la pelea contra [rival] en el cartel: en la noche de la pelea
  /// firmada, o en la de la fecha que se diga (una oferta).
  PosicionEnCartel posicionDe(Fighter rival, {int? ano, int? mes, int? semana}) {
    final ScheduledFight? s = scheduledFight;
    final int a = ano ?? s?.targetYear ?? year;
    final int me = mes ?? s?.targetMonth ?? month;
    final int se = semana ?? s?.targetWeek ?? week;
    return posicionEnCartel(
      cincoAsaltos: isProfessional && currentLeague != null && asaltosDe(rival) == 5,
      rango: currentFighter.rank,
      tiron: tiron,
      numeradaDeLasGrandes: (currentLeague?.prestige ?? 0) >= 90 && _nocheNumerada(rival, a, me, se),
    );
  }

  /// Si la pelea contra [rival] en esa fecha va en una noche con número. Los
  /// cinturones y las superpeleas, siempre.
  bool _nocheNumerada(Fighter rival, int ano, int mes, int semana) {
    final League? l = currentLeague;
    if (l == null) return false;
    if (isProfessional && (esPeleaPorTitulo(rival) || scheduledFight?.superpelea == true)) return true;
    return esNocheNumerada(prestigio: l.prestige, ano: ano, mes: mes, semana: semana);
  }

  /// El nombre de la noche de una fecha, en tu liga: "UFA 312", o "UFA Fight
  /// Night" en las noches sin número de las grandes. Con [rival], la de esa
  /// pelea: por el cinturón, siempre una numerada.
  String eventoEn(int ano, int mes, int semana, {Fighter? rival}) {
    final League? l = currentLeague;
    if (l == null) return 'Esta noche';
    final bool numerada = rival != null
        ? _nocheNumerada(rival, ano, mes, semana)
        : esNocheNumerada(prestigio: l.prestige, ano: ano, mes: mes, semana: semana);
    if (!numerada) return '${l.siglas} Fight Night';
    return '${l.siglas} ${numeroDeEvento(prestigio: l.prestige, ano: ano, mes: mes, semana: semana)}';
  }

  /// El nombre de la noche de la pelea firmada.
  String get eventoDeLaPelea {
    final ScheduledFight? s = scheduledFight;
    return s == null
        ? eventoEn(year, month, week)
        : eventoEn(s.targetYear, s.targetMonth, s.targetWeek, rival: s.opponent);
  }

  /// Lo que la pelea deja en el móvil y en tu historia.
  void _trasLaPeleaMensajesEHitos({
    required String rival,
    required String resultado,
    required String metodo,
    required NotaDeActuacion nota,
    required bool tituloGanado,
    required bool cuentaParaTiron,
  }) {
    final bool gano = resultado == 'W';
    final bool finalizo = isKoMethod(metodo) || metodo.toUpperCase().contains('SUB');
    final bool eraRival = rivals.contains(rival);
    final f = currentFighter;
    final String liga = currentLeague?.name ?? '';
    final Variador v = variador;
    if (entrenando) {
      _enviar(pupiloTrasLaPelea(v, pupilo: f.name, gano: gano), desde: 22, hasta: 24);
      if (tituloGanado) {
        _hito(TipoHito.pupilo, '${f.name}, campeón de $liga', detalle: 'Contra $rival, con tu esquina.');
      }
      if (nota.nota >= 9.5) _hito(TipoHito.actuacion, '${f.name} saca un ${nota.nota}', detalle: 'Contra $rival.');
      return;
    }
    final bool empate = resultado != 'W' && resultado != 'L';
    final List<String> companeros = [for (final x in equipo) x.name];
    // La noche de la pelea: el grupo de la familia, el vestuario, tu madre,
    // tu entrenador, el rival y, si la pelea importa, la prensa.
    for (final e in familiaTrasLaPelea(v, gano: gano)) {
      _enviar(e, desde: 22, hasta: 24);
    }
    for (final e in vestuarioTrasLaPelea(v, gano: gano, titulo: tituloGanado, companeros: companeros)) {
      _enviar(e, desde: 22, hasta: 24);
    }
    if (tituloGanado || (currentLeague?.prestige ?? 0) >= 75 || pressRating >= 45) {
      _enviar(periodistaTrasLaPelea(v, yo: f.name), desde: 22, hasta: 24);
    }
    _enviar(mamaTrasLaPelea(v,
        yo: f.name, gano: gano, ko: resultado == 'L' && isKoMethod(metodo), titulo: tituloGanado, empate: empate),
        desde: 22, hasta: 24);
    _enviar(entrenadorTrasLaPelea(v, nota: nota.nota, gano: gano, empate: empate), desde: 22, hasta: 24);
    if (!empate) {
      _enviar(rivalTrasLaPelea(v, rival: rival, ganoEl: !gano, eraRival: eraRival), desde: 22, hasta: 24);
    }
    if (!cuentaParaTiron) return;
    final List<FightRecord> pro = [for (final r in f.history) if (r.result != 'NC') r];
    if (pro.length == 1) {
      _hito(TipoHito.debut, 'Debut profesional',
          detalle: '${gano ? 'Victoria' : (resultado == 'L' ? 'Derrota' : 'Empate')} contra $rival en $liga.');
    }
    if (gano && f.wins == 1) _hito(TipoHito.victoria, 'Primera victoria como profesional', detalle: 'Contra $rival.');
    if (gano && finalizo && f.kos + f.subs == 1) {
      _hito(TipoHito.finalizacion, 'Primera pelea terminada antes del límite', detalle: 'Contra $rival, por $metodo.');
    }
    if (tituloGanado) {
      _hito(TipoHito.titulo, 'Campeón de $liga', detalle: 'Contra $rival.');
    } else if (gano && pro.isNotEmpty && pro.first.porTitulo) {
      _hito(TipoHito.defensa, 'Defiende el cinturón de $liga', detalle: 'Contra $rival.');
    }
    if (nota.nota >= 9.5) _hito(TipoHito.actuacion, 'Una actuación de ${nota.nota}', detalle: 'Contra $rival.');
  }

  // ========================================================================
  // --- LA VIDA FUERA DE LA JAULA (lib/vida.dart) ---
  // ========================================================================

  Vida vida = Vida();

  /// El hijo que nace la semana de la pelea y decides pelear igual: la cabeza
  /// está en otra parte. Se borra al pelear.
  bool cabezaEnCasa = false;

  /// Aplaza la pelea firmada [semanas] semanas (la promotora no se alegra).
  void _aplazarPelea(int semanas) {
    final ScheduledFight? sf = scheduledFight;
    if (sf == null) return;
    for (int i = 0; i < semanas; i++) {
      sf.targetWeek++;
      if (sf.targetWeek > 15) {
        sf.targetWeek = 1;
        sf.targetMonth++;
        if (sf.targetMonth > 12) {
          sf.targetMonth = 1;
          sf.targetYear++;
        }
      }
    }
    promoterSatisfaction = (promoterSatisfaction - 8).clamp(0, 100);
  }

  /// Cada mes: la casa, la tensión y, si toca, la siguiente etapa.
  void _tickVida() {
    if (entrenando || !isProfessional || isRetired) return;
    final Vida v = vida;
    v.meses++;
    final f = currentFighter;
    if (v.conPareja) {
      v.tension = (v.tension + tensionDelMes(enCampamento: scheduledFight != null, fatiga: fatigue)).clamp(0, 100);
      if (v.tension < 40) f.morale = (f.morale + 1).clamp(0, 100);
    }
    // El bebé.
    if (v.bebeEnCamino > 0) {
      v.bebeEnCamino--;
      if (v.bebeEnCamino == 0) {
        if (scheduledFight != null && weeksUntilFight() <= 4 && pendingEvent == null) {
          pendingEvent = RandomEvent(
            'Nace tu hijo la semana de la pelea',
            '${v.pareja} se ha puesto de parto antes de tiempo. La pelea es en ${weeksUntilFight() * 2} días.',
            'Pelear igualmente',
            'Pedir aplazarla',
            (m) {
              m._naceElBebe();
              m.cabezaEnCasa = true;
              return 'Pasas la noche en el hospital y vuelves al campamento. Peleas, pero la cabeza está en casa.';
            },
            (m) {
              m._naceElBebe();
              m._aplazarPelea(3);
              return 'La promotora aplaza la pelea tres semanas. No le hace gracia, pero estás donde tenías que estar.';
            },
          );
        } else {
          _naceElBebe();
        }
        return;
      }
    }
    if (pendingEvent != null || _eventCooldown > 0 || _rng.nextDouble() >= 0.06) return;
    pendingEvent = _siguienteEtapa();
  }

  void _naceElBebe() {
    final Vida v = vida;
    v.hijos++;
    v.nacimientos.add(year);
    currentFighter.morale = (currentFighter.morale + 10).clamp(0, 100);
    _mensaje(v.pareja, v.hijos == 1 ? 'Ya está aquí. Tiene tus manos.' : 'Ya somos uno más. Ven cuando puedas.');
    _addSocialNews('${currentFighter.name} es padre${v.hijos > 1 ? ' por ${v.hijos}ª vez' : ''}.');
    _hito(TipoHito.vida, v.hijos == 1 ? 'Nace tu primer hijo' : 'Nace tu hijo número ${v.hijos}');
  }

  // ── Tu hijo, peleador ──
  //
  // El jugador (diciembre de 2026): "lo que sí puede pasar es que tu hijo se
  // haga peleador y seas su entrenador". Al cumplir 18, cuatro de cada diez
  // quieren pelear: nace en la liga regional de tu país con 0-0 y techo de
  // familia. Si entrenas, entra en tu establo; si no, puedes hacerte su
  // entrenador desde tus oficios.

  /// Tus hijos que pelean, por nombre.
  List<String> hijosPeleadores = [];

  /// El hijo que quiere que le entrenes y aún no has contestado.
  String? hijoPorEntrenar;

  /// Probabilidad de que un hijo quiera pelear al cumplir 18.
  static const double kHijoQuierePelear = 0.4;

  void _quizaTuHijoPelea({Random? rng}) => tuHijoSiCumple18(rng: rng);

  /// Mira si algún hijo ha cumplido 18 (para probarlo sin esperar al año).
  void tuHijoSiCumple18({Random? rng}) {
    final Vida v = vida;
    final Random r = rng ?? _rng;
    while (v.nacimientos.length < v.hijos) {
      v.nacimientos.add(year - 1);
    }
    while (v.hijosMayores < v.nacimientos.length && year - v.nacimientos[v.hijosMayores] >= 18) {
      v.hijosMayores++;
      if (r.nextDouble() < kHijoQuierePelear) tuHijoSeHacePeleador(rng: r);
    }
  }

  /// Tu hijo debuta: en la liga regional de tu país, con 0-0. Devuelve el
  /// peleador (ya en el mundo).
  Fighter? tuHijoSeHacePeleador({Random? rng}) {
    final Random r = rng ?? _rng;
    final String padre = tuNombreDeSiempre;
    final String apellido = padre.trim().split(' ').last;
    final Set<String> usados = {for (final f in _globalFighters) f.name, currentFighter.name};
    String nombre = '${kNombresDeHijo[r.nextInt(kNombresDeHijo.length)]} $apellido';
    for (int i = 0; usados.contains(nombre) && i < 30; i++) {
      nombre = '${kNombresDeHijo[r.nextInt(kNombresDeHijo.length)]} $apellido';
    }
    if (usados.contains(nombre)) nombre = '$nombre Jr.';
    final String peso = entrenador == null ? currentFighter.weightClass : weightClasses[2 + r.nextInt(4)];
    // La liga regional de tu país: la de nivel más bajo donde más paisanos hay.
    final Map<String, int> paisanos = {};
    for (final f in _globalFighters) {
      final String? acr = ligaDeEtiqueta(f.leagueTag);
      if (acr == null || paisDe(f) != paisDelJugador) continue;
      paisanos[acr] = (paisanos[acr] ?? 0) + 1;
    }
    final List<League> pequenas = availableLeagues
        .where((l) =>
            l.acronym != 'IMAF' &&
            ligaActiva(l) &&
            l.prestige < kPrestigioLigaDeEntrada &&
            objetivosMundo.containsKey('${l.acronym}|$peso'))
        .toList()
      ..sort((a, b) {
        final int c = (paisanos[b.acronym] ?? 0).compareTo(paisanos[a.acronym] ?? 0);
        return c != 0 ? c : a.prestige.compareTo(b.prestige);
      });
    final League? liga = pequenas.firstOrNull ?? _ligaPorSiglas('AFL');
    if (liga == null) return null;
    final double nivelLiga = nivelesMundo['${liga.acronym}|$peso'] ?? nivelesMundo[liga.acronym] ?? 58;
    final Fighter hijo = nuevaPromesa(liga, peso, nivelLiga, r, usados)
      ..name = nombre
      ..nickname = ''
      ..age = 18
      ..wins = 0
      ..losses = 0
      ..draws = 0
      ..kos = 0
      ..subs = 0
      ..creado = true
      ..rank = 99
      ..pais = paisDelJugador;
    // La herencia: más techo cuanto mejor fuiste.
    final double tuNivel = entrenador == null ? nivelDe(currentFighter) : 72.0 + (entrenador!.nivel * 2);
    hijo.potentialCap = max(hijo.potentialCap, techoDelHijo(tuNivel, r));
    _globalFighters.add(hijo);
    _leagueRosters.clear();
    hijosPeleadores.add(nombre);
    _hito(TipoHito.vida, 'Tu hijo $nombre se hace peleador', detalle: 'Debuta en ${liga.name} con 0-0.');
    _mensaje(nombre, 'Papá, quiero pelear. Lo llevo viéndote toda la vida. ¿Me enseñas?');
    _addSocialNews('$nombre, hijo de $padre, se hace peleador: debuta en ${liga.name}.');
    final CarreraDeEntrenador? e = entrenador;
    if (e != null && entrenando) {
      // Entra en tu establo aunque esté lleno: es tu hijo.
      companeros.add(nombre);
      _sparringsEquipo = null;
      _vida.apunta('Tu hijo $nombre entra en tu establo.');
    } else {
      // Si aún peleas, te lo preguntará al retirarte (en tus oficios).
      hijoPorEntrenar = nombre;
    }
    return hijo;
  }

  /// Es uno de tus hijos.
  bool esTuHijo(String nombre) => hijosPeleadores.contains(nombre);

  /// Tus hijos que pelean y no entrenan contigo: los que puedes coger de
  /// pupilos.
  List<Fighter> get tusHijosLibres => [
        for (final n in hijosPeleadores)
          if (delMundo(n) case final Fighter f)
            if (!esCompanero(n) && n != currentFighter.name) f,
      ];

  /// El entrenador que empieza de cero también tiene casa: pasados los
  /// treinta, un hijo que aún no ha cumplido los 18 (y a veces otro). Cuando
  /// los cumpla, puede querer pelear, y entonces entra en tu establo.
  void _familiaDelEntrenador(CarreraDeEntrenador e, {Random? rng}) {
    final Vida v = vida;
    if (v.hijos > 0 || e.edad < 30) return;
    final Random r = rng ?? _rng;
    final int mayor = (e.edad - 27 - r.nextInt(7)).clamp(2, 16);
    v.hijos = 1;
    v.nacimientos = [year - mayor];
    if (e.edad >= 36 && r.nextBool()) {
      v.hijos = 2;
      v.nacimientos.add(year - max(0, mayor - 2 - r.nextInt(5)));
    }
    v.hijosMayores = 0;
  }

  /// Los años del hijo que más cerca está de cumplir 18 (y aún no los tiene),
  /// o null.
  int? get edadDelHijoQueCrece {
    final Vida v = vida;
    if (v.hijosMayores >= v.nacimientos.length) return null;
    return year - v.nacimientos[v.hijosMayores];
  }

  /// Te haces el entrenador de tu hijo: pasa a ser tu pupilo.
  String entrenarATuHijo() {
    final String? n = hijoPorEntrenar;
    final Fighter? f = n == null ? null : delMundo(n);
    hijoPorEntrenar = null;
    if (f == null) return '';
    empezarComoEntrenador(f);
    return 'Desde hoy entrenas a tu hijo, ${f.name}.';
  }

  /// Que le entrene otro: sigue su carrera en el mundo, y tú la ves.
  String noEntrenarATuHijo() {
    final String? n = hijoPorEntrenar;
    hijoPorEntrenar = null;
    if (n == null) return '';
    return '$n buscará otro entrenador. Le seguirás de cerca.';
  }

  /// La siguiente etapa de la vida, si toca ya (para probarla sin azar).
  RandomEvent? siguienteEtapaDeLaVida() => _siguienteEtapa();

  /// El evento de la siguiente etapa de la vida, si toca.
  RandomEvent? _siguienteEtapa() {
    final Vida v = vida;
    final f = currentFighter;
    // Si la carrera aprieta demasiado, lo primero es eso.
    if (v.conPareja && v.tension >= 70) {
      return RandomEvent(
        '${v.pareja} casi no te ve',
        'Entre campamentos, viajes y cansancio, en casa se nota tu ausencia. ${v.pareja} te lo dice claro.',
        'Una semana para vosotros',
        'Después de la pelea',
        (m) {
          m.vida.tension = (m.vida.tension - 45).clamp(0, 100);
          m.fatigue = (m.fatigue - 25).clamp(0.0, 100.0);
          f.morale = (f.morale + 6).clamp(0, 100);
          return 'Una semana sin gimnasio. Descansas, y en casa respiran.';
        },
        (m) {
          if (m._rng.nextInt(100) < 30) {
            final String quien = m.vida.pareja;
            m.vida
              ..estado = EstadoSentimental.soltero
              ..pareja = ''
              ..meses = 0
              ..tension = 0
              ..bebeEnCamino = 0;
            f.morale = (f.morale - 12).clamp(0, 100);
            m._hito(TipoHito.vida, 'Lo dejas con $quien');
            return '$quien no aguanta más. Se acaba. Te toca seguir solo.';
          }
          m.vida.tension = (m.vida.tension + 5).clamp(0, 100);
          f.morale = (f.morale - 3).clamp(0, 100);
          return 'Lo deja estar, por ahora. La tensión sigue ahí.';
        },
      );
    }
    if (v.meses < mesesParaSeguir(v.estado)) return null;
    switch (v.estado) {
      case EstadoSentimental.soltero:
        final String n = nombreDePareja(_rng);
        return RandomEvent(
          'Conoces a alguien',
          'Se llama $n. Os presentaron unos amigos y no habéis parado de hablar desde entonces.',
          'Darle una oportunidad',
          'Ahora solo la jaula',
          (m) {
            m.vida
              ..estado = EstadoSentimental.saliendo
              ..pareja = n
              ..meses = 0;
            f.morale = (f.morale + 4).clamp(0, 100);
            m._mensaje(n, 'Me lo pasé genial. ¿Repetimos cuando acabes de entrenar?');
            return 'Empezáis a veros. Te ríes más que antes.';
          },
          (m) {
            m.vida.meses = 0;
            f.discipline = (f.discipline + 1).clamp(1, 100);
            return 'Le dices que ahora no es el momento. Todo para la carrera.';
          },
        );
      case EstadoSentimental.saliendo:
        return RandomEvent(
          'Iros a vivir juntos',
          '${v.pareja} te propone buscar piso juntos. Tú pasas más tiempo en su casa que en la tuya.',
          'Buscar piso',
          'Mejor más adelante',
          (m) {
            m.vida
              ..estado = EstadoSentimental.pareja
              ..meses = 0;
            m.apuntar('Mudanza', -1500);
            f.morale = (f.morale + 3).clamp(0, 100);
            m._hito(TipoHito.vida, 'Os vais a vivir juntos', detalle: 'Con ${m.vida.pareja}.');
            return 'Nueva casa. Por fin un sitio donde descansar de verdad.';
          },
          (m) {
            m.vida.meses = 0;
            f.morale = (f.morale - 2).clamp(0, 100);
            return '${m.vida.pareja} lo entiende, pero no le hace gracia.';
          },
        );
      case EstadoSentimental.pareja:
        final int coste = costeDeLaBoda(money);
        return RandomEvent(
          'La boda',
          'Lleváis tiempo juntos y ${v.pareja} quiere casarse. Una boda como Dios manda cuesta unos '
              '\$${(coste / 1000).toStringAsFixed(coste % 1000 == 0 ? 0 : 1)}K.',
          'Casarse',
          'Más adelante',
          (m) {
            m.vida
              ..estado = EstadoSentimental.casado
              ..meses = 0
              ..tension = (m.vida.tension - 20).clamp(0, 100);
            m.apuntar('Boda', -coste);
            f.morale = (f.morale + 8).clamp(0, 100);
            m._addSocialNews('${f.name} se casa con ${m.vida.pareja}. Fiesta grande en el gimnasio.');
            m._hito(TipoHito.vida, 'Te casas con ${m.vida.pareja}');
            return 'Una boda que nadie olvidará. Ni la cuenta del banco.';
          },
          (m) {
            m.vida.meses = 0;
            f.morale = (f.morale - 3).clamp(0, 100);
            m.vida.tension = (m.vida.tension + 10).clamp(0, 100);
            return 'Lo dejáis para más adelante. ${m.vida.pareja} no dice nada, y eso dice mucho.';
          },
        );
      case EstadoSentimental.casado:
        if (v.bebeEnCamino > 0 || v.hijos >= 3) return null;
        return RandomEvent(
          'Vais a ser padres',
          '${v.pareja} te lo dice con una sonrisa que no le cabe en la cara: en ocho meses, uno más en casa.',
          'La mejor noticia',
          'Asustarse un poco',
          (m) {
            m.vida
              ..bebeEnCamino = 8
              ..meses = 0;
            f.morale = (f.morale + 8).clamp(0, 100);
            return 'Ahora peleas por alguien más.';
          },
          (m) {
            m.vida
              ..bebeEnCamino = 8
              ..meses = 0;
            f.morale = (f.morale + 3).clamp(0, 100);
            m.vida.tension = (m.vida.tension + 5).clamp(0, 100);
            return 'Da vértigo. Pero en ocho meses no te lo cambias por nada.';
          },
        );
    }
  }

  // ========================================================================
  // --- LA ENTREVISTA EN LA JAULA (lib/entrevista.dart) ---
  // ========================================================================

  /// El rival que pediste en la jaula y si el siguiente viene con ganas.
  String? rivalPedido;
  bool rivalMotivado = false;

  /// A quién podrías pedir: el que está justo por encima (o el campeón, si
  /// ya eres de los tres primeros).
  Fighter? rivalParaPedir() {
    final League? l = currentLeague;
    final f = currentFighter;
    if (l == null || f.rank < 0 || f.rank > 15) return null;
    final List<Fighter> ranking = getLeagueRanking(l);
    // El campeón no pide el cinturón: pide al primer aspirante.
    if (f.rank == 0) return ranking.where((x) => x.rank == 1 && x.name != f.name).firstOrNull;
    if (f.rank <= 3) {
      final Fighter? c = ranking.where((x) => x.rank == 0 && x.name != f.name).firstOrNull;
      if (c != null) return c;
    }
    final List<Fighter> encima = [
      for (final x in ranking)
        if (x.name != f.name && x.rank >= 1 && x.rank < f.rank && x.rank >= f.rank - 4) x,
    ]..sort((a, b) => b.rank.compareTo(a.rank));
    return encima.firstOrNull;
  }

  /// Lo que dices con el micrófono. Devuelve el titular.
  String responderEntrevista(OpcionEntrevista o) {
    final f = currentFighter;
    tiron = (tiron + tironDeEntrevista(o)).clamp(0, 100);
    switch (o) {
      case OpcionEntrevista.agradecer:
        f.morale = (f.morale + 2).clamp(0, 100);
        final String a = vida.hijos > 0
            ? 'a mis hijos'
            : (vida.conPareja ? 'a ${vida.pareja}' : 'a mi equipo');
        _addSocialNews('${f.name}, en la jaula: "Esta se la dedico $a."');
        return 'Se la dedicas $a. El público aplaude.';
      case OpcionEntrevista.pedirRival:
        final Fighter? r = rivalParaPedir();
        if (r == null) return 'Pides a quien quieran ponerte. Nadie se da por aludido.';
        rivalPedido = r.name;
        _addSocialNews('${f.name} pide a ${r.name} en plena jaula: "Te quiero a ti, el que sigue."');
        _mensajeVariado(r.name, () => mensajeDelRivalAlFirmar(_rng, eraRival: rivals.contains(r.name)));
        return 'Pides a ${r.name} delante de todos. La promotora toma nota.';
      case OpcionEntrevista.provocar:
        rivalMotivado = true;
        f.socialMediaFollowers = (f.socialMediaFollowers * 1.03).round();
        _addSocialNews('${f.name} incendia la jaula con el micrófono: "Que se apunten todos."');
        return 'El pabellón se viene abajo. El siguiente rival lo ha oído.';
    }
  }

  // ========================================================================
  // --- CAMPAMENTO FUERA, PRONÓSTICOS Y LA ESQUINA DEL ESTABLO ---
  // ========================================================================

  /// La guía del entrenador ya se enseñó en esta partida.
  bool guiaEntrenadorVista = false;

  /// La carrera se acaba de crear y aún no se ha visto su Inicio: es cuando
  /// puede salir el tutorial guiado (lib/tutorial.dart). No se guarda.
  bool carreraNueva = false;

  /// Dónde se hace el campamento de esta pelea, si no es en casa.
  DestinoDeCampamento? campamentoFuera;

  /// Se puede elegir con la pelea firmada, una vez y con tiempo.
  bool get puedeIrseDeCampamento =>
      scheduledFight != null &&
      !scheduledFight!.isKotsFight &&
      campamentoFuera == null &&
      weeksUntilFight() >= kAvancesParaLlegarPronto;

  /// Te vas de campamento a [d]. Devuelve lo que ha pasado.
  String irDeCampamento(DestinoDeCampamento d) {
    if (!puedeIrseDeCampamento) return 'Ya no hay tiempo de cambiar de campamento.';
    final int coste = costeDelDestino(d);
    if (money < coste) return 'No te llega: el campamento en ${nombreDelDestino(d)} cuesta \$$coste.';
    apuntar('Campamento fuera', -coste);
    campamentoFuera = d;
    fatigue = (fatigue + kFatigaDelViaje).clamp(0.0, 100.0);
    if (!entrenando && vida.conPareja) vida.tension = (vida.tension + kTensionPorIrseFuera).clamp(0, 100);
    _addSocialNews('${currentFighter.name} se va de campamento a ${nombreDelDestino(d)} para preparar la pelea '
        'contra ${scheduledFight!.opponent.name}.');
    if (!entrenando && vida.conPareja) {
      _mensajeVariado(vida.pareja, () => 'Te echaremos de menos. Llama cada noche, aunque llegues reventado.');
    }
    return 'Campamento en ${nombreDelDestino(d)}. ${descripcionDelDestino(d)}';
  }

  /// Si entrenar [clave] ahora rinde de más por el campamento fuera.
  bool entrenaFueraLoSuyo(String clave) => _entrenaFueraLoSuyo(clave);

  /// Lo que empuja tu esquina a [f] en las peleas del mundo (0 si no es de tu establo).
  int empujeDeEsquina(Fighter f) => _empujeDeEsquina(f);

  /// Entrena [clave] en el sitio donde mejor se enseña.
  bool _entrenaFueraLoSuyo(String? clave) {
    final DestinoDeCampamento? d = campamentoFuera;
    if (d == null || clave == null || !isInCamp) return false;
    final String? cat = categoriaDelDestino(d);
    return cat != null && (kSubSkillsByCategory[cat]?.contains(clave) ?? false);
  }

  /// Los pronósticos de los expertos para la pelea contra [rival], en la
  /// fecha de la pelea: los de la oferta son los mismos que tras firmarla.
  List<Pronostico> pronosticosContra(Fighter rival, {int? ano, int? mes, int? semana}) {
    final ScheduledFight? s = scheduledFight;
    final bool firmada = s != null && s.opponent.name == rival.name;
    return pronosticos(
      probYo: probabilidadDeGanar(currentFighter, rival),
      semilla: semillaDePelea(
        currentFighter.name,
        rival.name,
        ano ?? (firmada ? s.targetYear : year),
        mes ?? (firmada ? s.targetMonth : month),
        semana ?? (firmada ? s.targetWeek : week),
      ),
    );
  }

  /// En las peleas del mundo, la gente de tu establo nota tu esquina.
  int _empujeDeEsquina(Fighter f) =>
      entrenador != null && esCompanero(f.name) ? 6 + entrenador!.nivel * 2 : 0;

  // ========================================================================
  // --- ENTRENADORES RIVALES, LA NOCHE DESPUÉS Y LA PARED DEL GIMNASIO ---
  // ========================================================================

  /// El entrenador de [f] (lib/entrenadores_rivales.dart).
  EntrenadorRival entrenadorDelRival(Fighter f) {
    final String? acr = ligaDeEtiqueta(f.leagueTag);
    final int prestigio = availableLeagues.where((l) => l.acronym == acr).firstOrNull?.prestige ??
        currentLeague?.prestige ??
        0;
    return entrenadorDe(f.name, prestigio: prestigio);
  }

  /// Tus duelos contra cada entrenador (modo entrenador): nombre → [v, d].
  Map<String, List<int>> duelosDeEntrenador = {};

  void _dueloDeEntrenadores(String rival, String resultado) {
    final Fighter? r = delMundo(rival);
    final CarreraDeEntrenador? e = entrenador;
    if (r == null || e == null) return;
    final EntrenadorRival c = entrenadorDelRival(r);
    final List<int> d = duelosDeEntrenador[c.nombre] ??= [0, 0];
    final bool gano = resultado == 'W';
    if (gano) {
      d[0]++;
    } else {
      d[1]++;
    }
    if (c.elite) {
      _addSocialNews('Duelo de entrenadores: ${gano ? '${e.nombre} gana a ${c.nombre}' : '${c.nombre} gana a ${e.nombre}'} '
          '(${c.gimnasio}). Van ${textoDelDuelo(d)}.');
      final bool primeraDeElite = gano &&
          duelosDeEntrenador.entries
                  .where((x) => kEntrenadoresDeElite.any((k) => k.nombre == x.key))
                  .fold(0, (a, x) => a + x.value[0]) ==
              1;
      if (primeraDeElite) _hito(TipoHito.entrenador, 'Ganas a un entrenador de élite', detalle: '${c.nombre}, de ${c.gimnasio}.');
    }
  }

  /// La noche después de la pelea: qué hacer con lo que queda de ella.
  RandomEvent _nocheDespues(bool gano) {
    final f = currentFighter;
    final String quien = entrenando ? f.name.split(' ').first : 'Tú';
    if (gano) {
      return RandomEvent(
        'La noche después',
        entrenando
            ? '$quien quiere salir a celebrarlo con el equipo. Mañana hay que volver al gimnasio.'
            : 'El equipo quiere salir a celebrarlo. Mañana hay que volver al gimnasio.',
        'Celebrarlo',
        'A casa a descansar',
        (m) {
          f.morale = (f.morale + 6).clamp(0, 100);
          m.fatigue = (m.fatigue + 5).clamp(0.0, 100.0);
          f.socialMediaFollowers = (f.socialMediaFollowers * 1.02).round();
          // A un rebelde o a un showman la noche se le puede ir de las manos.
          final String c = caracterDe(f);
          if ((c == 'Rebelde' || c == 'Showman') && m._rng.nextInt(100) < 10) {
            m._addSocialNews('Fotos de ${f.name} de fiesta hasta el amanecer. La promotora no está contenta.');
            m.promoterSatisfaction = (m.promoterSatisfaction - 5).clamp(0, 100);
            return 'La noche se alarga demasiado: hay fotos, y la promotora las ha visto.';
          }
          return 'Una noche para recordar. Mañana, un poco más cansado; pero merecía la pena.';
        },
        (m) {
          m.fatigue = (m.fatigue - 15).clamp(0.0, 100.0);
          f.morale = (f.morale + 2).clamp(0, 100);
          return 'A casa. El cuerpo lo agradece.';
        },
      );
    }
    return RandomEvent(
      'La noche después',
      entrenando
          ? '$quien no quiere hablar con nadie. Te pregunta si mañana puede ir al gimnasio a ver la pelea.'
          : 'Duele. Puedes encerrarte en el gimnasio a ver qué falló o desconectar unos días.',
      'Al gimnasio, a ver el vídeo',
      'Desconectar unos días',
      (m) {
        f.discipline = (f.discipline + 1).clamp(1, 100);
        f.morale = (f.morale - 2).clamp(0, 100);
        final Deberes? d = m.deberes;
        if (d != null) d.sesiones++;
        return 'Ves la pelea tres veces. Duele, pero ya sabes qué trabajar.';
      },
      (m) {
        f.morale = (f.morale + 5).clamp(0, 100);
        m.fatigue = (m.fatigue - 20).clamp(0.0, 100.0);
        return 'Unos días sin pensar en la jaula. Vuelves con la cabeza más limpia.';
      },
    );
  }

  /// Los cinturones de la pared del gimnasio: los tuyos, los de tus pupilos y
  /// los de la gente con la que entrenas.
  List<(String, String)> get paredDelGimnasio {
    final List<(String, String)> p = [];
    final Map<String, int> porLiga = {};
    for (final r in currentFighter.history.reversed) {
      if (r.result == 'W' && r.porTitulo) porLiga[r.leagueName] = (porLiga[r.leagueName] ?? 0) + 1;
    }
    for (final e in porLiga.entries) {
      p.add(('${currentFighter.name}, campeón de ${e.key}',
          e.value == 1 ? 'Un combate por el título ganado.' : '${e.value} combates por el título ganados.'));
    }
    final CarreraDeEntrenador? coach = entrenador;
    if (coach != null) {
      for (final c in coach.campeones) {
        if (c != currentFighter.name) p.add((c, 'Campeón con tu esquina.'));
      }
    }
    for (final f in equipo) {
      if (f.rank == 0 && !(coach?.campeones.contains(f.name) ?? false)) {
        p.add((f.name, 'Campeón de ${ligaDeCompanero(f)}. Entrena aquí.'));
      }
    }
    return p;
  }

  // ========================================================================
  // --- RETIRAR A UNA LEYENDA, PELEADOR DEL MES, GALAS Y SEMINARIOS ---
  // ========================================================================

  /// El veterano que pierde contigo puede colgar los guantes esa misma noche.
  void _quizaSeRetiraElRival(String rival, String metodo) {
    final Fighter? r = delMundo(rival);
    if (r == null || r.rank == 0 || r.age < 35) return;
    if (r.age < 37 && r.losses < 8) return;
    final int prob = isKoMethod(metodo) ? 50 : 35;
    if (_rng.nextInt(100) >= prob) return;
    final String? acr = ligaDeEtiqueta(r.leagueTag);
    final String liga = availableLeagues.where((l) => l.acronym == acr).firstOrNull?.name ?? '';
    _globalFighters.removeWhere((x) => identical(x, r));
    _leagueRosters.clear();
    leyendasRetiradas.insert(
        0, LeyendaRetirada(r.name, '${r.wins}-${r.losses}-${r.draws}', r.age, year, liga, r.titleWins > 0,
            fortuna: _fortunaAlRetirarse(r)));
    _addSocialNews('${r.name} anuncia su retirada en la misma jaula, a los ${r.age} años, tras perder con '
        '${currentFighter.name}. Se va con ${r.wins}-${r.losses}.');
    if (r.wins >= 15 || r.titleWins > 0) {
      _hito(TipoHito.otro, 'Retiras a una leyenda', detalle: '${r.name} cuelga los guantes tras perder contigo.');
      _maybeUnlock('legend_retirer', true);
    }
  }

  /// El último mes con premio de peleador del mes (año × 12 + mes).
  int ultimoPeleadorDelMes = 0;

  /// Una noche de nota alta puede ser la del mes para algún medio.
  void _quizaPeleadorDelMes(double nota) {
    final int ahora = year * 12 + month;
    if (nota < 8.5 || ultimoPeleadorDelMes == ahora) return;
    ultimoPeleadorDelMes = ahora;
    // MMARC no da trofeos: es un canal, no un medio que elige.
    final List<Medio> medios = [for (final x in kMedios) if (x.id != 'mmarc') x];
    final Medio medio = medios[_rng.nextInt(medios.length)];
    final f = currentFighter;
    tiron = (tiron + 2).clamp(0, 100);
    bonusReputation += 1;
    if (entrenando) entrenador!.confianza = (entrenador!.confianza + 2).clamp(0, 100);
    _addSocialNews('${medio.nombre} elige a ${f.name} peleador del mes.');
    _mensaje(medio.nombre, 'Enhorabuena: ${entrenando ? '${f.name} es' : 'eres'} nuestro peleador del mes. '
        'Te mandamos el trofeo esta semana.');
    alBuzon(medio.nombre, 'Peleador del mes para ${medio.nombre}: más tirón y reputación.', tipo: 'medios');
  }

  /// A veces te invitan a una gala benéfica.
  void _quizaGalaBenefica() {
    if (!isProfessional || isRetired || pendingEvent != null || _eventCooldown > 0) return;
    if (scheduledFight != null && weeksUntilFight() <= 6) return;
    if (_rng.nextDouble() >= 0.004) return;
    pendingEvent = galaBenefica();
  }

  /// La invitación a una gala benéfica (para probarla sin azar).
  RandomEvent galaBenefica() {
    final f = currentFighter;
    final String quien = entrenando ? f.name : 'ti';
    return RandomEvent(
      'Una gala benéfica',
      'Una fundación de tu ciudad organiza una exhibición para el hospital infantil y cuenta con $quien: '
          'tres asaltos de guantes grandes, sin récord, con los chavales en primera fila.',
      'Participar',
      'Esta vez no',
      (m) {
        f.morale = (f.morale + 5).clamp(0, 100);
        f.socialMediaFollowers = (f.socialMediaFollowers * 1.04).round();
        m.tiron = (m.tiron + 3).clamp(0, 100);
        m.fatigue = (m.fatigue + 6).clamp(0.0, 100.0);
        m._addSocialNews('${f.name} pelea en una gala benéfica para el hospital infantil. Se agotan las entradas.');
        m._hito(TipoHito.otro, 'Gala benéfica', detalle: 'Para el hospital infantil de tu ciudad.');
        return 'Una noche distinta: risas, fotos con los chavales y un buen cheque para el hospital.';
      },
      (m) => 'Les deseas suerte. Habrá más ocasiones.',
    );
  }

  /// Último mes con seminario (año × 12 + mes).
  int ultimoSeminario = 0;

  /// Lo que se cobra por un seminario: más cuanto más nombre tienes.
  int get pagoDelSeminario {
    final CarreraDeEntrenador? e = entrenador;
    if (e == null) return 0;
    return 1500 + e.nivel * 500 + e.campeones.length * 1000;
  }

  bool get puedeDarSeminario => entrenador != null && ultimoSeminario != year * 12 + month;

  /// Un fin de semana dando un seminario: dinero y oficio; tu pupilo entrena solo.
  String darSeminario() {
    final CarreraDeEntrenador? e = entrenador;
    if (e == null) return '';
    if (!puedeDarSeminario) return 'Ya diste un seminario este mes.';
    ultimoSeminario = year * 12 + month;
    final int pago = pagoDelSeminario;
    apuntar('Seminarios', pago);
    e.seminarios++;
    if (entrenando) e.confianza = (e.confianza - 1).clamp(0, 100);
    _addSocialNews('${e.nombre} da un seminario de ${e.especialidad.toLowerCase()} con el gimnasio lleno.');
    return 'Seminario de ${e.especialidad.toLowerCase()}: +\$$pago y más oficio. '
        '${entrenando ? '${currentFighter.name.split(' ').first} entrena solo ese fin de semana.' : ''}';
  }

  // ========================================================================
  // --- DEBERES TRAS LA PELEA (lib/deberes.dart) ---
  // ========================================================================

  /// Lo que la esquina vio que falló en la última pelea, o null.
  Deberes? deberes;

  /// Pone los deberes de una pelea terminada. Devuelve el aviso, o null si no
  /// hay nada que corregir.
  String? ponerDeberes({required String resultado, required String metodo, EstadisticasPelea? stats}) {
    final Deberes? d = deberesTrasLaPelea(resultado: resultado, metodo: metodo, stats: stats);
    deberes = d;
    if (d == null) return null;
    final String quien = entrenando ? 'Para ${currentFighter.name.split(' ').first}' : 'Tu esquina te pone deberes';
    return '$quien: ${d.foco}. ${d.motivo} Entrenar '
        '${d.claves.map((k) => kSubSkillNames[k] ?? k).join(' y ')} rinde más las próximas semanas.';
  }

  /// Anota una sesión que toca lo que hay que trabajar. Hechas las que
  /// tocan, la lección se queda.
  void _anotarDeberes(Iterable<String> claves) {
    final Deberes? d = deberes;
    if (d == null || !claves.any(d.cuenta)) return;
    d.sesiones++;
    if (!d.hechos) return;
    deberes = null;
    deberesHechos++;
    final f = currentFighter;
    f.initSubSkills();
    for (final k in d.claves) {
      final int v = f.subSkills[k] ?? 60;
      if (v < f.potentialCap) f.subSkills[k] = (v + 1).clamp(1, 100);
    }
    f.syncStatsFromSubSkills();
    f.morale = (f.morale + 4).clamp(0, 100);
    if (entrenando) entrenador!.confianza = (entrenador!.confianza + 3).clamp(0, 100);
    _maybeUnlock('homework', deberesHechos >= 5);
    alBuzon(kTuEntrenador, 'Deberes hechos (${d.foco}): la lección se queda. '
        '${d.claves.map((k) => kSubSkillNames[k] ?? k).join(' y ')} +1.', tipo: 'deberes');
  }

  /// Revisa los objetivos ya, tras una pelea: no espera a la semana.
  void revisarObjetivos() {
    _asegurarObjetivos();
    _revisarObjetivos();
    _revisarRecords();
  }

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
  /// Lo que marcó la báscula la última vez, también si el pesaje acabó con la
  /// pelea caída (y sin [pesaje]). null: el corte acabó en el hospital.
  double? ultimaBascula;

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

  /// Lo que cuesta, en puntos de probabilidad de dar el peso, cortar en una
  /// categoría a la que acabas de bajar: el cuerpo no está hecho a ese corte.
  /// El primer pesaje, 10; el segundo, 5; y con más de 30 años, un punto más
  /// por año en esos dos.
  double get _castigoPorBajar {
    if (pesajesTrasBajar >= 2) return 0;
    return (pesajesTrasBajar == 0 ? 10 : 5) + max(0, currentFighter.age - 30).toDouble();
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
      int potencia = 0,
      required double bascula,
      required double jaula,
    }) =>
        PlanDePesaje(
          pct: pct, aSacar: aSacar, grado: grado, prob: prob, hospital: hospital,
          cardio: cardio, barbilla: barbilla, potencia: potencia, bascula: bascula, jaula: jaula,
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
        (sauna && pct > 6 ? 12 : 0) -
        _castigoPorBajar +
        (isProfessional ? 0 : kAyudaDelEquipoNacional);
    double hospital = riesgoDeHospitalBase(pct) * (sauna ? 1.6 : 1.0) * (1 - ayuda * 0.6) *
        (isProfessional ? 1.0 : 0.3);
    if (hospital > 0) hospital += f.cortesExtremos * 1.5 + (f.age > 32 ? (f.age - 32) * 0.5 : 0);
    final double r = (recuperacionDelAgua(pct, sauna: sauna, edad: f.age) + ayuda * 0.05).clamp(0.55, 1.0);
    final double deficit = aSacar * (1 - r) / w * 100;
    final des = desgasteDelCorte(pct, deficit);
    int cardio = (des.cardio * (1 - ayuda * 0.5)).round();
    final int barbilla = (des.barbilla * (1 - ayuda * 0.5)).round();
    // Y la fuerza: sin el agua de los músculos se pega con menos.
    final int potencia = (min(6, deficit * 1.5 + max(0.0, pct - 8) * 0.5) * (1 - ayuda * 0.5)).round();
    // Sin grasa ni glucógeno, el depósito llega a medias.
    if (grasa < 0.075) cardio += 3;
    return plan(
      aSacar: aSacar,
      prob: prob.round().clamp(3, 100),
      hospital: hospital.round().clamp(0, 60),
      cardio: cardio,
      barbilla: barbilla,
      potencia: potencia,
      bascula: objetivo,
      jaula: objetivo + aSacar * r,
    );
  }

  /// En el Mundial Amateur el equipo nacional lleva su nutricionista y el
  /// torneo pesa la víspera: lo normal es dar el peso (aviso del jugador: «en
  /// amateur cuesta mucho dar el peso y muchas veces te vas al hospital»). Se
  /// puede fallar si se hace mal, pero no es lo de siempre.
  static const double kAyudaDelEquipoNacional = 10;

  /// Sube a la báscula con [metodo] (ver [planDeCorte]). Devuelve lo que ha
  /// pasado; si queda algo por decidir, lo dice [pesaje].
  String attemptWeightCut(int metodo) {
    final Random rng = nuevoAzar();
    // Por si se encadenan dos pesajes sin combate de por medio.
    clearWeightCutEffects();
    // Con el pesaje por hidratación no hay corte que valga: o se da el peso
    // como se está, o no se da.
    final bool hidratacion = pesajePorHidratacion;
    if (hidratacion && pesoNatural > limiteDeLaPelea + toleranciaDeLaPelea + kMargenDeHidratacion) metodo = 2;

    final String peso = pesoDeLaPelea;
    final Fighter? rival = scheduledFight?.opponent;
    final String nombreRival = rival?.name ?? 'Tu rival';
    final double w = pesoNatural;
    final PlanDePesaje plan = planDeCorte(metodo);
    final double limite = plan.limite;
    final double tope = limite + plan.tolerancia;
    // Cada cosa, en su línea: se lee mejor y se traduce frase a frase.
    final String margen =
        plan.tolerancia > 0 ? 'Con el margen de las peleas sin título, vale hasta ${kg(tope)}.' : '';
    final Pesaje p = Pesaje(
      antes: w, bascula: plan.bascula, limite: limite, tolerancia: plan.tolerancia, pct: plan.pct,
      jaula: plan.jaula, rivalJaula: plan.rivalJaula, titulo: plan.titulo,
    );
    final List<String> partes = [];
    bool corto = false;

    if (w <= tope) {
      partes.add(hidratacion
          ? 'Das el peso y pasas el test de hidratación: ${kg(p.bascula)} en la báscula, límite ${kg(limite)}.'
          : 'Das el peso sin cortar: la báscula marca ${kg(p.bascula)} y el límite es ${kg(limite)}.');
    } else if (metodo == 2 && hidratacion) {
      p.sobra = w - limite;
      activePursePenalty = 30;
      partes.add('NO DAS EL PESO: aquí se pesa por hidratación y no se puede sacar agua. La báscula marca '
          '${kg(w)}, ${kg(p.sobra)} por encima. Multa del 30% de tu bolsa para $nombreRival.');
    } else if (metodo == 2) {
      p.sobra = w - limite;
      activePursePenalty = 30;
      partes.add(isProfessional
          ? 'NO DAS EL PESO, A PROPÓSITO: la báscula marca ${kg(w)}, ${kg(p.sobra)} por encima del '
              'límite. Multa del 30% de tu bolsa para $nombreRival.'
          : 'NO DAS EL PESO, A PROPÓSITO: la báscula marca ${kg(w)}, ${kg(p.sobra)} por encima del límite.');
    } else {
      // El hospital: los cortes peligrosos a veces acaban sin pelea.
      if (plan.hospital > 0 && rng.nextInt(100) < plan.hospital) return _alHospital(plan, rng);
      corto = true;
      if (pesajesTrasBajar < 99) pesajesTrasBajar++;
      // Tras un corte duro el cuerpo tarda en recuperarse: la siguiente pelea,
      // más tarde (seis semanas más pasado el 9,5%, tres pasado el 7%).
      recuperacionDelCorte = plan.pct >= 9.5 ? 21 : (plan.pct >= 7 ? 10 : 0);
      _aplicarModCorte('cardio', -plan.cardio);
      _aplicarModCorte('chin', -plan.barbilla);
      _aplicarModCorte('power', -plan.potencia);
      p
        ..quitaCardio = plan.cardio
        ..quitaBarbilla = plan.barbilla
        ..quitaPotencia = plan.potencia;
      if (rng.nextInt(100) < plan.prob) {
        p.bascula = plan.bascula - rng.nextDouble() * 0.15;
        // Huevo de Pascua: alguna vez la báscula marca el límite clavado.
        final bool alGramo = plan.grado != Corte.ninguno && rng.nextInt(100) < 3;
        if (alGramo) p.bascula = tope;
        kilosCortados += max(0.0, w - p.bascula);
        partes.add('Das el peso: ${kg(p.bascula)} en la báscula, límite ${kg(limite)}.');
        if (plan.grado != Corte.ninguno) {
          partes.add('Has sacado ${kg(w - p.bascula)} de agua, un ${pct1(plan.pct)}: ${nombreDelCorte(plan.grado)}.');
        }
        if (p.bascula > limite) partes.add(margen);
        if (alGramo) partes.add(_alGramo(tope));
      } else {
        p.bascula = tope + 0.1 + rng.nextDouble() * max(0.3, plan.aSacar * 0.18);
        p.sobra = p.bascula - limite;
        // Lo que no se ha sacado no hay que recuperarlo.
        p.jaula = max(p.jaula, p.bascula + 0.5);
        activePursePenalty = p.sobra <= 1.0 ? 20 : 30;
        partes.add('NO DAS EL PESO: la báscula marca ${kg(p.bascula)}, ${kg(p.sobra)} por encima del límite.');
        partes.add(margen);
        if (p.bascula - tope <= 1.0) {
          p.pendiente = DecisionDePeso.reintentar;
          partes.add(isProfessional
              ? 'Te queda una hora para volver a intentarlo: más sauna, o aceptar la multa del '
                  '$activePursePenalty% de tu bolsa.'
              : 'Te queda una hora para volver a intentarlo. Si no, te quedas fuera del torneo.');
        }
      }
      if (plan.pct >= 9.5) partes.add(_corteExtremo());
    }
    // Has fallado y no hay vuelta atrás: la multa, el cinturón y tu rival.
    if (p.sobra > 0 && p.pendiente == DecisionDePeso.ninguna) partes.add(_consecuenciasDeFallar(p));
    if (p.sobra <= 0) _pesoBueno();

    ultimaBascula = p.bascula;

    // Pesa tu rival.
    final ScheduledFight? pelea = scheduledFight;
    if (p.diste && rival != null && pelea != null && isProfessional &&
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

    // La revisión médica: si escondes una lesión, la pueden ver.
    partes.add(_revisionMedica(rng));

    // La rehidratación y el tamaño, si sigue habiendo pelea.
    if (scheduledFight != null) {
      final EfectoDeTamano tam = efectoDeTamano(p.jaula - p.rivalJaula, peso);
      _aplicarModCorte('power', tam.potencia);
      _aplicarModCorte('chin', tam.barbilla);
      _aplicarModCorte('cardio', tam.cardio);
      partes.add(_textoDeLaJaula(p, tam, corto ? plan : null));
      partes.add(_alcanceYGuardiaEnElPesaje(scheduledFight!.opponent));
      partes.add(_efectosDelViaje());
      p.texto = partes.where((t) => t.isNotEmpty).join('\n');
      pesaje = p;
    }
    if (p.bascula < w - 0.5) _apuntarPeso(p.bascula);
    return partes.where((t) => t.isNotEmpty).join('\n');
  }

  String _textoDeLaJaula(Pesaje p, EfectoDeTamano tam, PlanDePesaje? corte) {
    final String rival = scheduledFight?.opponent.name ?? 'tu rival';
    final StringBuffer s = StringBuffer('Mañana, en la jaula: tú ${kg(p.jaula)}; $rival, ${kg(p.rivalJaula)}.');
    // Lo que cambia por el tamaño lo enseña la pantalla, con sus cifras.
    if (tam.potencia != 0) {
      s.write(tam.potencia > 0 ? '\nSubes más grande que tu rival.' : '\nSubes más pequeño que tu rival.');
    }
    if (corte != null && corte.cardio + corte.barbilla + corte.potencia > 0) {
      s.write('\nNo recuperas toda el agua: −${corte.cardio} cardio, −${corte.barbilla} barbilla'
          '${corte.potencia > 0 ? ' y −${corte.potencia} potencia' : ''} esta noche.');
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
    ultimaBascula = null;
    final f = currentFighter;
    final String rival = scheduledFight?.opponent.name ?? 'tu rival';
    _cancelarPeleaPorPeso();
    injuredWeeks = max(injuredWeeks, 4 + rng.nextInt(4));
    f.morale = (f.morale - 20).clamp(0, 100);
    f.cortesExtremos++;
    fallosDePeso++;
    final String memoria = _memoriaDelPeso();
    _addSocialNews('${f.name}, ingresado por deshidratación en plena semana de pelea. Se cae la pelea con $rival.');
    _pesoFallado();
    if (!isProfessional) {
      _fueraDelImaf(porPeso: true);
      return 'AL HOSPITAL. Tenías que sacar ${kg(plan.aSacar)} de agua, un ${pct1(plan.pct)}, y el cuerpo ha '
          'dicho basta: deshidratación. ${injuredWeeks * 2} días de baja.\n${_textoFueraDelImaf(porPeso: true)}';
    }
    final String t = 'AL HOSPITAL. Tenías que sacar ${kg(plan.aSacar)} de agua, un ${pct1(plan.pct)}, y el '
        'cuerpo ha dicho basta: deshidratación y los riñones tocados. No hay pelea ni bolsa, y '
        '${injuredWeeks * 2} días de baja.';
    final String conMemoria = memoria.isEmpty ? t : '$t\n$memoria';
    // Si la promotora acaba de rescindir, ya no hay quien te suba de peso.
    final bool rescindido = memoria.isNotEmpty && currentLeague == null;
    if (isProfessional && fallosDePeso >= 2 && !rescindido) return '$conMemoria\n${_subirPorPeso()}';
    return conMemoria;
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
    // En el Mundial Amateur no hay multa: quien no da el peso, fuera del torneo.
    if (!isProfessional) {
      f.morale = (f.morale - 10).clamp(0, 100);
      activePursePenalty = 0;
      _pesoFallado();
      _cancelarPeleaPorPeso();
      _fueraDelImaf(porPeso: true);
      return _textoFueraDelImaf(porPeso: true);
    }
    final String rival = scheduledFight?.opponent.name ?? 'Tu rival';
    final bool pro = isProfessional && scheduledFight?.isKotsFight != true;
    final bool otroPeso = peleaEnOtroPeso;
    fallosDePeso++;
    final String memoria = _memoriaDelPeso();
    f.morale = (f.morale - 10).clamp(0, 100);
    _addSocialNews('${f.name} falla el peso por ${kg(p.sobra)}. Multa del $activePursePenalty% de su bolsa, para $rival.');
    _pesoFallado();
    final List<String> t = [];
    if (p.titulo) {
      p.sinTitulo = f.name;
      t.add(f.rank == 0
          ? 'Pierdes el cinturón en la báscula: aunque ganes, no vuelve a ser tuyo.'
          : 'Aunque ganes, no puedes llevarte el cinturón.');
    }
    final int niega = (15 + p.sobra * 12).round().clamp(10, 55);
    if (nuevoAzar().nextInt(100) < niega) {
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
    t.add(memoria);
    if (rescisionPendiente && scheduledFight == null) t.add(_rescindirPorPeso());
    return t.where((x) => x.isNotEmpty).join('\n');
  }

  /// Una hora más de sauna para quitarse lo que sobra. Si no sale, la multa.
  String reintentarPeso() {
    final p = pesaje;
    if (p == null || p.pendiente != DecisionDePeso.reintentar) return '';
    final Random rng = nuevoAzar();
    p.pendiente = DecisionDePeso.ninguna;
    final double falta = p.bascula - (p.limite + p.tolerancia);
    _aplicarModCorte('cardio', -3);
    _aplicarModCorte('chin', -2);
    p
      ..quitaCardio += 3
      ..quitaBarbilla += 2;
    if (p.pct >= 10 && rng.nextInt(100) < 4) return _alHospital(planDeCorte(1), rng);
    final int prob = (62 - falta * 30 + _ayudaConElPeso * 20).round().clamp(10, 85);
    if (rng.nextInt(100) < prob) {
      p.bascula = p.limite + p.tolerancia - 0.05;
      ultimaBascula = p.bascula;
      p.sobra = 0;
      activePursePenalty = 0;
      _pesoBueno();
      final String t = 'A LA SEGUNDA: una hora más en la sauna y la báscula marca ${kg(p.bascula)}. Das el '
          'peso, pero lo pagas: −3 cardio y −2 barbilla más esta noche.';
      p.texto = '${p.texto}\n$t';
      return t;
    }
    p.bascula -= rng.nextDouble() * falta * 0.6;
    ultimaBascula = p.bascula;
    p.sobra = p.bascula - p.limite;
    final String t = 'TAMPOCO: la báscula marca ${kg(p.bascula)}, ${kg(p.sobra)} por encima del límite.\n'
        '${_consecuenciasDeFallar(p)}';
    p.texto = '${p.texto}\n$t';
    return t;
  }

  /// Te quedas con la multa sin volver a la sauna.
  String aceptarMulta() {
    final p = pesaje;
    if (p == null || p.pendiente != DecisionDePeso.reintentar) return '';
    p.pendiente = DecisionDePeso.ninguna;
    final String t = _consecuenciasDeFallar(p);
    p.texto = '${p.texto}\n$t';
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
      final String t = [
        'Peleas igualmente.',
        if (multa > 0) 'Te llevas \$$multa de su multa.',
        if (p.titulo) 'Él ya no puede ganar el cinturón.',
        'Sube más grande: ${kg(p.rivalJaula)}.',
      ].join('\n');
      p.texto = '${p.texto}\n$t';
      return t;
    }
    final int presentarse = s.basePurse ~/ 2;
    if (presentarse > 0) apuntar('Bolsas', presentarse);
    _addSocialNews('${currentFighter.name} no pelea con $rival, que no dio el peso. Se cae la pelea.');
    _cancelarPeleaPorPeso();
    return [
      'No peleas.',
      if (presentarse > 0) 'La promotora te paga lo de presentarte: \$$presentarse.',
      'La pelea no cuenta para tu contrato.',
    ].join('\n');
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
    cambiarDeCategoria(1, obligada: true);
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
      {required Set<String> fuera, required Fighter despojado, String motivo = 'no dio el peso'}) {
    final String key = '${liga.acronym}_${currentFighter.weightClass}';
    final List<Fighter> aspirantes = roster
        .where((f) => !fuera.contains(f.name) && f.name != despojado.name && f.rank >= 1 && f.rank <= 15)
        .toList()
      ..sort((a, b) => a.rank.compareTo(b.rank));
    despojado.rank = 1;
    if (aspirantes.length < 2) return;
    final Random rng = nuevoAzar();
    final PeleaRapida pr = pelearRapido(aspirantes[0], aspirantes[1], rng, asaltos: 5, ano: year, mes: month);
    final bool ganaElPrimero = pr.ganaA;
    final Fighter g = ganaElPrimero ? aspirantes[0] : aspirantes[1];
    final Fighter p = ganaElPrimero ? aspirantes[1] : aspirantes[0];
    g.wins++;
    p.losses++;
    _anotarPeleaNpc(g, p, liga, rng, titulo: true, metodo: pr.metodo, asalto: pr.asalto);
    g.rank = 0;
    _nuevoCampeon(key, LeagueChampion(liga.acronym, currentFighter.weightClass, g.name,
        monthWon: month, yearWon: year));
    _weeksSinceLastTitleFight[key] = 0;
    _addSocialNews('${despojado.name} $motivo y el cinturón de ${liga.name} quedó vacante. '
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
    // Ahora las ligas de entrada (prestigio < 20: AFL, WOW, AKO) nunca se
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

  /// Si en este contrato ya se ofreció uno nuevo antes de tiempo: una vez por
  /// contrato. Se reinicia al firmar.
  bool anticipadoOfrecido = false;

  /// Victorias dentro del contrato de ahora. Se reinicia al firmar.
  int victoriasEnElContrato = 0;

  /// El cartel con el que llegaste a la promotora de ahora (lib/merito.dart):
  /// victorias que te da por hechas al elegir tus rivales mientras no tienes
  /// ranking. Se calcula al firmar con una promotora nueva.
  int creditoDeLlegada = 0;

  /// Veces que la cláusula de campeón ha alargado el contrato de ahora. Se
  /// reinicia al firmar; a las [kAlarguesPorCinturon], toca renegociar.
  int alarguesPorCinturon = 0;

  /// La promotora quiere ejercer la cláusula de campeón y esperas a decidir:
  /// seguir y defender, o dejar el cinturón vacante e irte. Aviso del
  /// jugador: "solo puedo salir de la liga si pierdo, eso no debe ser así".
  bool clausulaPendiente = false;

  /// El tamaño del contrato que acaba, para evaluarlo si te vas.
  int tamanoParaRenovar = 0;

  bool _saltarClausula = false;

  /// Si vas ganando en la UFA, te suben: con tres victorias en el contrato de
  /// ahora y ranking, antes de que se acabe, la UFA te ofrece uno nuevo y
  /// mejor, como hace la UFC con quien despega. Si no lo firmas, sigues con el
  /// tuyo.
  ///
  /// Contaba la racha y no el contrato: el jugador firmaba el nuevo, seguía
  /// en racha y en la victoria siguiente le ofrecían otro ("firmo 4 peleas y
  /// cada vez que gano me ofrecen un nuevo contrato").
  void _quizaContratoAnticipado() {
    final League? liga = currentLeague;
    if (liga == null || liga.acronym != 'UFA' || currentLeagueOffer != null) return;
    final f = currentFighter;
    if (victoriasEnElContrato < 3 || f.rank > 15 || fightsLeftOnContract < 1) return;
    if (anticipadoOfrecido) return;
    anticipadoOfrecido = true;
    final int peleas = 4;
    final int bolsa = min(techoDeContrato(liga),
        redondearDinero(currentContractPurse * (f.rank == 0 ? 1.5 : (f.rank <= 5 ? 1.4 : 1.25))));
    currentLeagueOffer = LeagueOffer(liga, peleas, bolsa, isRenewal: true, anticipada: true);
    _addSocialNews('La UFA quiere atar a ${currentFighter.name}: le ofrece un contrato nuevo antes de tiempo, '
        '$peleas peleas a \$$bolsa por pelea si gana. Si no lo firma, sigue con el suyo.');
  }

  /// El mejor puesto al que llega el jugador con su recorrido: en la UFA,
  /// según sus victorias en la carrera y allí (`mejorPuestoEnLaUfa`); en las
  /// demás, cualquiera.
  int get _topeDeRecorrido {
    final League? liga = currentLeague;
    if (liga == null || liga.acronym != 'UFA') return 1;
    final int enLaUfa = currentFighter.history.where((r) => (r.leagueName == liga.name || r.leagueName == 'UFA') && r.result == 'W').length;
    final int tope = mejorPuestoEnLaUfa(currentFighter.wins, victoriasEnLaUfa: enLaUfa);
    // Quien ya está por encima de su tope llegó por otro camino (subió de
    // categoría con su cinturón, por ejemplo): sigue subiendo como siempre.
    final int r = currentFighter.rank;
    if (r >= 1 && r < tope) return 1;
    return tope;
  }

  /// Si la Contender puede llamarte: lo mismo que a los demás
  /// (`meritoParaLaContender` en world_sim.dart). Dos victorias seguidas como
  /// poco, cinco en la carrera y no más de tres derrotas, y nunca habiendo
  /// estado en la UFA ni ganado ya la Contender. Perderla no cierra la puerta
  /// (el jugador: "puedes hacer más de un Contender si el primero lo pierdes y
  /// vuelves a tener una buena racha"): hace falta otra racha, de tres después
  /// de la primera derrota allí y de cuatro después de la segunda.
  bool get puedeIrALaContender {
    final f = currentFighter;
    if (ganasteLaContender || estuvisteEnLaUfa) return false;
    final int racha = switch (contendersPerdidas) { 0 => 2, 1 => 3, _ => 4 };
    final bool vieneGanando = f.winStreak >= racha && f.history.isNotEmpty && f.history.first.result == 'W';
    return vieneGanando && f.wins >= 5 && f.losses <= 3 + contendersPerdidas;
  }

  /// Las veces que has peleado en la Contender y las que has perdido.
  int get contendersPeleadas => currentFighter.history.where((r) => r.leagueName == nombreDeLaContender).length;
  int get contendersPerdidas =>
      currentFighter.history.where((r) => r.leagueName == nombreDeLaContender && r.result != 'W').length;
  bool get ganasteLaContender =>
      currentFighter.history.any((r) => r.leagueName == nombreDeLaContender && r.result == 'W');
  bool get estuvisteEnLaUfa {
    final String? ufa = availableLeagues.where((l) => l.acronym == 'UFA').firstOrNull?.name;
    return currentLeague?.acronym == 'UFA' || (ufa != null && currentFighter.history.any((r) => r.leagueName == ufa));
  }

  void _generateLeagueOffer() {
    // Al acabar el contrato, unos días solo puede hablar contigo tu promotora
    // (la UFC se reserva 60 o 90): nadie más llama.
    if (exclusivaHasta > currentAbsWeek) return;
    final rng = nuevoAzar();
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
      // Una promotora cerrada no ofrece nada.
      if (!ligaActiva(l)) return false;
      // El mundial amateur no ficha a profesionales. Aviso del jugador:
      // "cuando voy 2-0 me llegan ofertas del IMMAF; eso no puede ser porque
      // ya soy profesional". Con prestigio 0 y sin reputación mínima, entraba
      // en la lista de cualquiera.
      if (l.acronym == 'IMAF') return false;
      // La Contender invita a prospectos que vienen ganando: el jugador vio
      // que le llamaban recién salido de una derrota ("es imposible, es bien
      // raro"). Quien va a la Contender suele llegar con 8-1 o 10-2 y una
      // racha; nunca tras perder.
      if (l.acronym == 'DWC' && !puedeIrALaContender) return false;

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
      if (!puedeIrALaContender) return;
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

    // Aviso del jugador: "en la DWCS que no te deje rechazar, que en la oferta
    // de contrato ya te pongan el rival y aceptes o no".
    final Fighter? rival = chosen.acronym == 'DWC' ? rivalDeLaContender(chosen, rng) : null;
    currentLeagueOffer = LeagueOffer(chosen, fights, purse, rival: rival);
    _addSocialNews("${chosen.name} envía una oferta formal a ${currentFighter.name}: $fights pelea(s) a \$$purse por combate"
        "${rival == null ? '' : ' contra ${rival.name}'}.");

    // La puja: a quien vale, le llaman varias a la vez. La Contender no puja.
    final bool vale = netWins >= 5 || currentFighter.rank <= 10 || myRep >= chosen.minReputation + 25;
    if (vale && chosen.acronym != 'DWC') {
      final List<LeagueOffer> otras = [
        for (final l in candidates)
          if (l.acronym != chosen.acronym && l.acronym != 'DWC')
            LeagueOffer(
                l,
                l.acronym == 'UFA' ? rng.nextInt(4) + 2 : rng.nextInt(3) + 1,
                (l.basePurse *
                        (0.92 + rng.nextDouble() * 0.16) *
                        (1 + 0.5 * ((myRep - l.minReputation).clamp(0, 100)) / 100))
                    .toInt()),
      ]..shuffle(rng);
      currentLeagueOffer!.otras = otras.take(2).toList();
      if (currentLeagueOffer!.otras.isNotEmpty) {
        _addSocialNews('Puja por ${currentFighter.name}: también llaman '
            '${currentLeagueOffer!.otras.map((o) => o.league.name).join(' y ')}.');
      }
    }
  }

  /// El rival de la Contender, elegido ya en la oferta de contrato: otro
  /// prospecto de tu peso que también se la ha ganado (`meritoParaLaContender`),
  /// de los de nivel más parecido al tuyo. Sigue en su liga: si gana, se va a
  /// la UFA; si pierde, vuelve a ella.
  Fighter rivalDeLaContender(League dwc, Random rng) {
    final double yo = nivelDe(currentFighter);
    final List<Fighter> dignos = [
      for (final f in _globalFighters)
        if (f.weightClass == currentFighter.weightClass &&
            f.name != currentFighter.name &&
            !rivals.contains(f.name) &&
            meritoParaLaContender(f) &&
            puedePelear(f, year, month))
          f,
    ]..sort((a, b) => (nivelDe(a) - yo).abs().compareTo((nivelDe(b) - yo).abs()));
    if (dignos.isEmpty) return _generateLeagueLevelFighter(currentFighter, dwc, rng);
    return dignos[rng.nextInt(min(4, dignos.length))];
  }

  /// Tu noche en la Contender, para la lista de la pestaña del ranking; y si
  /// te ganó, tu rival firma con la UFA, como cualquier ganador.
  void _apuntarTuContender(String liga) {
    if (currentFighter.history.isEmpty) return;
    final FightRecord r = currentFighter.history.first;
    if (r.leagueName != liga) return;
    final bool ganaste = r.result == 'W';
    final Fighter? rival = delMundo(r.opponentName);
    final String ligaRival = rival == null ? '' : (ligaDeEtiqueta(rival.leagueTag) ?? '');
    final String tuLiga = ligaDeHistorial(1) ?? '';
    contenderDelMundo.insert(
        0,
        CombateDeContender(
          ano: year,
          peso: currentFighter.weightClass,
          ganador: ganaste ? currentFighter.name : r.opponentName,
          perdedor: ganaste ? r.opponentName : currentFighter.name,
          ligaGanador: ganaste ? tuLiga : ligaRival,
          ligaPerdedor: ganaste ? ligaRival : tuLiga,
          metodo: r.method,
          asalto: r.round,
          record: ganaste
              ? _recordDe(currentFighter)
              : (rival == null ? '' : '${rival.wins}-${rival.losses}${rival.draws > 0 ? '-${rival.draws}' : ''}'),
          jugador: true,
        ));
    if (contenderDelMundo.length > kContenderGuardadas) {
      contenderDelMundo.removeRange(kContenderGuardadas, contenderDelMundo.length);
    }
    if (!ganaste && rival != null && ligaRival != 'UFA') {
      rival.leagueTag = etiquetaPrincipal('UFA');
      rival.rank = 99;
      _leagueRosters.clear();
      _mundoForzado = true;
      _addSocialNews('${rival.name} se gana la UFA en la Contender tras ganar a ${currentFighter.name}.');
    }
  }

  /// Las siglas de la liga de la pelea [atras] de tu historial (0, la última),
  /// si es de las que hay.
  String? ligaDeHistorial(int atras) {
    final h = currentFighter.history;
    if (h.length <= atras) return null;
    return availableLeagues.where((l) => l.name == h[atras].leagueName).firstOrNull?.acronym;
  }

  void _generateFightOffer() {
    if (currentLeague == null) return;
    
    // REVISAR COOLDOWN: Si rechazaste la última pelea, estás en la nevera
    if (currentAbsWeek < _fightOfferCooldown) return;

    Fighter player = currentFighter;
    Random rng = nuevoAzar();

    List<Fighter> leagueRoster = _getFightersForLeague(currentLeague!);
    Fighter opponent;

    if (leagueRoster.isEmpty) {
      opponent = _generateLeagueLevelFighter(player, currentLeague!, rng);
    } else {
      opponent = _selectContextualOpponent(player, leagueRoster, rng);
    }
    // El rival que pediste en la jaula (lib/entrevista.dart): a veces escuchan.
    final String? pedido = rivalPedido;
    if (pedido != null) {
      rivalPedido = null;
      final Fighter? x = leagueRoster.where((f) => f.name == pedido && puedePelear(f, year, month)).firstOrNull;
      if (x != null && rng.nextInt(100) < kProbRivalPedido) {
        opponent = x;
        _addSocialNews('La promotora escucha a ${player.name}: tendrá a ${x.name}, el rival que pidió en la jaula.');
      }
    }
    // Campeón con defensas que ha subido: la promotora le da al campeón.
    if (vaPorElDobleCinturon) {
      final Fighter? campeon = _campeonNpcEn(currentLeague!, player.weightClass);
      if (campeon != null) {
        opponent = campeon;
      } else {
        vaPorElDobleCinturon = false;
      }
    }
    // La revancha inmediata del campeón dominante, si quien le ganó sigue con
    // el cinturón. Si lo perdió, ya no hay revancha que dar.
    final String? revancha = revanchaPorElTitulo;
    if (revancha != null) {
      final Fighter? campeon = _campeonNpcEn(currentLeague!, player.weightClass);
      if (campeon != null && campeon.name == revancha) {
        opponent = campeon;
      } else {
        revanchaPorElTitulo = null;
      }
    }
    // Sin título por el peso: la promotora no te da al campeón.
    opponent = _sinElCinturon(opponent, leagueRoster, rng);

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
    // Ni el campeón ni el #1, que esperan su pelea por el cinturón. Ni quien va
    // por el doble cinturón o tiene la revancha: le quitaba la pelea por el
    // título (lo cazó `test/cambio_categoria_test.dart`, una vez de cada diez).
    String? otroPeso;
    final bool vaPorUnCinturon = vaPorElDobleCinturon || revanchaPorElTitulo != null;
    if (!vaPorUnCinturon && player.rank >= 2 && player.rank <= 15 && rng.nextInt(100) < 8 &&
        currentLeague!.acronym != 'DWC' && currentLeague!.acronym != 'IMAF') {
      final int paso = rng.nextBool() ? 1 : -1;
      final String? vecina = categoriaVecina(player.weightClass, paso);
      if (vecina != null) {
        final candidatos = _buildLeagueRoster(currentLeague!, vecina)
            .where((x) => x.rank >= 1 && x.rank <= 15 && (x.rank - player.rank).abs() <= 4)
            // Ni con quien acabas de pelear: salía el mismo rival dos veces seguidas.
            .where((x) => !player.history.take(3).any((r) => r.opponentName == x.name))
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

    // El campeón que ya ha defendido puede recibir la superpelea.
    finalPurse = _bolsaDePelea(finalPurse);
    final FightOffer? superpelea = _quizaSuperpelea(tWeek, tMonth, tYear, finalPurse, rng);
    if (superpelea != null) {
      currentOffer = superpelea;
      _addSocialNews('¡SUPERPELEA! ${currentLeague!.name} y ${superpelea.rivalLiga} negocian ${player.name} contra '
          '${superpelea.opponent.name}, campeón contra campeón.');
      return;
    }
    final Sede sede = _sedeNueva(currentLeague!, rng);
    currentOffer = FightOffer(opponent, tWeek, tMonth, tYear, finalPurse, peso: otroPeso, sede: sede);
    // Con nombre (en el top 15 sin ser campeón) la promotora a veces deja
    // elegir. No cuando la pelea ya viene decidida: el doble cinturón, la
    // revancha o una noche en otro peso.
    if (otroPeso == null && !vaPorUnCinturon && bonusRival == 0 &&
        player.rank >= 1 && player.rank <= 15 && currentLeague!.acronym != 'DWC' &&
        rng.nextInt(100) < probabilidadDeElegirRival) {
      dejarElegirRival();
    }
    if (sede.pais == paisDelJugador) {
      _addSocialNews('¡Pelea en CASA para ${currentFighter.name}! Sería en ${sede.ciudad}, con el público de su lado.');
    } else {
      _addSocialNews('La pelea sería en ${sede.nombre}: fuera de casa.');
    }
    _addSocialNews("${currentLeague!.name} propone a ${currentFighter.name} un combate contra ${opponent.name} (${opponent.recordString}). La respuesta se espera en días.");
    _enviar(agenteConOferta(variador,
        agente: agentContract != null ? currentAgent.name : currentLeague!.siglas,
        rival: opponent.name,
        liga: currentLeague!.name));
  }

  // ========================================================================
  // --- SUPERPELEAS: CAMPEÓN CONTRA CAMPEÓN ---
  // ========================================================================

  /// Las promotoras con nombre para una superpelea.
  static bool _ligaDeSuperpeleas(League l) => l.prestige >= kPrestigioNoRegional && ligaTieneTitulo(l);

  /// El campeón de otra promotora grande en tu peso, si lo hay y está libre.
  (Fighter, League)? _otroCampeon() {
    final League? mia = currentLeague;
    if (mia == null) return null;
    final List<(Fighter, League)> candidatos = [];
    for (final l in availableLeagues) {
      if (l.acronym == mia.acronym || !_ligaDeSuperpeleas(l) || !ligaActiva(l)) continue;
      final LeagueChampion? c = getChampion(l.acronym, currentFighter.weightClass);
      final Fighter? f = c == null ? null : delMundo(c.fighterName);
      if (f != null && f.name != currentFighter.name) candidatos.add((f, l));
    }
    if (candidatos.isEmpty) return null;
    candidatos.sort((a, b) => b.$2.prestige.compareTo(a.$2.prestige));
    return candidatos.first;
  }

  /// Una superpelea, de vez en cuando, al campeón de una grande que ya ha
  /// defendido. La promotora se lo piensa: no siempre conviene arriesgar al
  /// campeón fuera de casa.
  FightOffer? _quizaSuperpelea(int w, int mo, int y, int bolsa, Random rng) {
    final League? liga = currentLeague;
    if (liga == null || currentFighter.rank != 0 || !_ligaDeSuperpeleas(liga)) return null;
    if (vaPorElDobleCinturon || revanchaPorElTitulo != null) return null;
    final int defensas = getChampion(liga.acronym, currentFighter.weightClass)?.defenses ?? 0;
    if (defensas < 1 || rng.nextInt(100) >= 18) return null;
    final (Fighter, League)? otro = _otroCampeon();
    if (otro == null) return null;
    return FightOffer(otro.$1, w, mo, y, _bolsaDePelea((bolsa * 1.6 / 50).round() * 50, superpelea: true), sede: _sedeNueva(liga, rng))
      ..superpelea = true
      ..rivalLiga = otro.$2.siglas;
  }

  /// Lo que deja una superpelea: no mueve rankings ni cinturones, pero el
  /// legado, la fama y la prensa, sí.
  void _trasSuperpelea(ScheduledFight sf, {required bool gano, required bool empate}) {
    final f = currentFighter;
    if (empate) {
      _addSocialNews('Empate en la superpelea entre ${f.name} y ${sf.opponent.name}. Ya se habla de la revancha.');
      return;
    }
    if (gano) {
      bonusReputation += 10;
      f.gainFollowers(50000);
      pressRating = (pressRating + 6).clamp(0, 100);
      _addSocialNews('${f.name} gana la superpelea al campeón de ${sf.rivalLiga}, ${sf.opponent.name}. '
          'No hay discusión sobre quién es el mejor del peso.');
    } else {
      bonusReputation -= 2;
      _addSocialNews('${sf.opponent.name}, campeón de ${sf.rivalLiga}, gana la superpelea a ${f.name}. '
          'El cinturón de ${f.name} sigue en su sitio, pero la discusión ha terminado.');
    }
  }

  /// Mira otra de las promotoras que pujan: pasa a ser la oferta en la mesa.
  void elegirOfertaDeLiga(int i) {
    final LeagueOffer? o = currentLeagueOffer;
    if (o == null || i < 0 || i >= o.otras.length) return;
    final LeagueOffer nueva = o.otras[i];
    final List<LeagueOffer> resto = [o, ...o.otras.where((x) => !identical(x, nueva))];
    o.otras = [];
    nueva.otras = resto;
    currentLeagueOffer = nueva;
  }

  /// Avance de la última vez que la promotora te dejó elegir rival.
  int ultimaEleccionDeRival = -9999;

  /// Avances entre dos veces que te dejan elegir: un año.
  static const int kEsperaParaElegirRival = 180;

  /// Lo que hay de que la promotora te deje elegir entre varios rivales en
  /// la próxima oferta, de 0 a 100. Aviso del jugador: "me gusta esa mecánica,
  /// pero no te la deben ofrecer siempre; en la vida real pasa muy de vez en
  /// cuando". El matchmaker propone uno; solo quien tiene peso (el top 5, una
  /// racha, tirón con el público) consigue a veces que le pongan varios
  /// nombres delante, y no dos veces en el mismo año.
  int get probabilidadDeElegirRival {
    final Fighter yo = currentFighter;
    if (yo.rank < 1 || yo.rank > 15) return 0;
    if (currentAbsWeek - ultimaEleccionDeRival < kEsperaParaElegirRival) return 0;
    int p = 4;
    if (yo.rank <= 5) p += 8;
    if (yo.winStreak >= 3) p += 4;
    if (tiron >= 60) p += 6;
    return p;
  }

  /// La promotora pone más nombres delante de la oferta que hay en la mesa.
  /// Devuelve si lo ha hecho (hace falta tener a quién poner).
  bool dejarElegirRival() {
    final FightOffer? o = currentOffer;
    final Sede? sede = o?.sede;
    if (o == null || sede == null || o.otras.isNotEmpty || currentLeague == null) return false;
    final List<FightOffer> otras = _otrasOpciones(o.opponent, o.targetWeek, o.targetMonth, o.targetYear, o.purse, sede);
    if (otras.isEmpty) return false;
    o
      ..otras = otras
      ..etiqueta = 'Su propuesta';
    ultimaEleccionDeRival = currentAbsWeek;
    _addSocialNews('La promotora deja elegir a ${currentFighter.name}: ${o.opponent.name}, '
        '${otras.map((x) => x.opponent.name).join(' o ')}.');
    return true;
  }

  /// Las otras opciones que te deja elegir la promotora cuando ya tienes
  /// nombre: el salto (alguien por encima de ti), la bolsa (el más mediático,
  /// que vende más) y la cómoda (alguien por debajo). Como mucho dos, sin
  /// repetir al que propone ella.
  List<FightOffer> _otrasOpciones(Fighter base, int w, int mo, int y, int bolsa, Sede sede) {
    final League liga = currentLeague!;
    final Fighter yo = currentFighter;
    final Set<String> fuera = {
      yo.name,
      base.name,
      ...yo.history.take(3).map((r) => r.opponentName),
      ..._recentlyDeclinedOpponents,
    };
    final List<Fighter> pool = [
      for (final f in _getFightersForLeague(liga))
        if (!identical(f, yo) && !fuera.contains(f.name) && f.weightClass == yo.weightClass && f.rank != 0) f,
    ];
    final salto = [for (final f in pool) if (f.rank >= 1 && f.rank < yo.rank && yo.rank - f.rank <= 5) f]
      ..sort((a, b) => a.rank.compareTo(b.rank));
    final fama = [for (final f in pool) if (f.rank == 99 || (f.rank - yo.rank).abs() <= 8) f]
      ..sort((a, b) => b.socialMediaFollowers.compareTo(a.socialMediaFollowers));
    final comoda = [for (final f in pool) if (f.rank == 99 || f.rank > yo.rank + 3) f]
      ..sort((a, b) => nivelDe(a).compareTo(nivelDe(b)));
    final List<FightOffer> otras = [];
    void pon(List<Fighter> lista, String etiqueta, double k) {
      final Fighter? f = lista.where((x) => !otras.any((o) => o.opponent.name == x.name)).firstOrNull;
      if (f == null || otras.length >= 2) return;
      otras.add(FightOffer(f, w, mo, y, (bolsa * k / 50).round() * 50, sede: sede, etiqueta: etiqueta));
    }
    pon(salto, 'El salto', 1.0);
    pon(fama, 'La bolsa', 1.3);
    pon(comoda, 'La cómoda', 0.9);
    return otras;
  }

  /// Te quedas con la opción [i] de las otras: pasa a ser la oferta, y la que
  /// había, una de las otras.
  void elegirOpcion(int i) {
    final FightOffer? o = currentOffer;
    if (o == null || i < 0 || i >= o.otras.length) return;
    final FightOffer nueva = o.otras[i];
    final List<FightOffer> resto = [o, ...o.otras.where((x) => !identical(x, nueva))];
    o.otras = [];
    nueva.otras = resto;
    currentOffer = nueva;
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
    // Tampoco quien ya tiene pelea en otra parte o pelea solo para tu
    // promotora: es el mismo mundo. En una copia: la lista es la del ranking.
    final List<Fighter> sinCompromiso = roster.where((f) => !_enLaAgenda(f.name)).toList();
    if (sinCompromiso.isNotEmpty) roster = sinCompromiso;
    if (roster.isEmpty) {
      return _generateLeagueLevelFighter(player, currentLeague!, rng);
    }

    final bool isUFA     = currentLeague?.acronym == 'UFA';
    final bool isDWCS    = currentLeague?.acronym == 'DWC';

    // La AFL es la liga de debut: su numeración existe sobre todo para
    // mostrarla ordenada en la pestaña de Ranking.
    //
    // REGRESIÓN CORREGIDA: al numerarlas para quitar los duplicados, sus
    // peleadores dejaron de tener rank=99 y `allUnrank` pasó a ser false. Eso
    // mandaba la AFL a la rama de "liga con ranking real", que empareja por
    // puesto, y el debutante se encontraba de golpe con rivales del top de la
    // liga en su primera pelea. De ahí que se perdiera casi siempre al empezar.
    final bool isEntryLeague = currentLeague?.acronym == 'AFL';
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

    // ── LIGA SIN RANKS (AFL/sin datos) ───────────────────────────────────────
    // Sin puesto en la AFL y ya con victorias, la promotora te pone a alguien
    // del final del top 15: si no, ganar sin parar no te sacaba de los que no
    // tienen ranking (el jugador: "por mucho que gane me pone con unrankeds").
    if (allUnrank && isEntryLeague && player.rank == 99) {
      final int ganadas = _leagueWins();
      final List<Fighter> abajoDelTop = roster.where((f) => f.rank >= 10 && f.rank <= 15).toList();
      if (abajoDelTop.isNotEmpty && (ganadas >= 3 || (ganadas >= 2 && rng.nextBool()))) {
        return abajoDelTop[rng.nextInt(abajoDelTop.length)];
      }
    }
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

    // Con el cartel de llegada (lib/merito.dart) se empieza más arriba en la
    // escalera: el campeón de otra grande no se come a los debutantes.
    final wins      = _victoriasParaElegirRival();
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

  /// Tras ganar a [vencido] (de más arriba): el jugador queda en [puesto] y
  /// [vencido], justo detrás; los de en medio corren un puesto. El campeón no
  /// se mueve. [antes]: el puesto que tenía el jugador.
  void _ponerDelanteDe(List<Fighter> roster, int puesto, Fighter vencido, int antes) {
    final Fighter yo = currentFighter;
    final List<Fighter> orden = [
      for (final f in roster)
        if (f.name != yo.name && f.name != vencido.name && f.rank >= 1 && f.rank <= 15) f,
    ]..sort((a, b) => a.rank.compareTo(b.rank));
    final int i = (puesto - 1).clamp(0, orden.length);
    orden.insert(i, yo);
    orden.insert(i + 1, vencido);
    for (final f in roster) {
      if (f.name != yo.name && f.rank >= 1 && f.rank <= 15) f.rank = 99;
    }
    for (int k = 0; k < orden.length; k++) {
      orden[k].rank = k < 15 ? k + 1 : 99;
    }
    if (antes > 15) {
      // Quien estaba sin ranking: los que caen del 15 se quedan fuera.
      for (final f in roster) {
        if (f.name != yo.name && f.rank > 15) f.rank = 99;
      }
    }
  }

  /// Lo que hunde a quien pierde: además del puesto que le quita quien le
  /// gana desde abajo, dos derrotas en las tres últimas le bajan tres
  /// puestos y tres seguidas le sacan del top 15. Perder contra alguien de
  /// arriba también cuesta un puesto. El jugador (diciembre de 2026): "muchas
  /// veces veo un peleador con dos o tres derrotas en el top 1 o 3".
  void _hundirAlQuePierde(List<Fighter> roster, Fighter loser, Fighter winner) {
    if (loser.rank < 1 || loser.rank > 15 || loser.name == currentFighter.name) return;
    final List<FightRecord> ultimas = loser.history.take(3).toList();
    final int perdidas = ultimas.where((x) => x.result == 'L').length;
    if (ultimas.length >= 3 && perdidas >= 3) {
      _ponerEnPuesto(roster, loser, 15);
      loser.rank = 99;
    } else if (perdidas >= 2) {
      _ponerEnPuesto(roster, loser, loser.rank + 3);
    } else if (winner.rank >= 0 && winner.rank < loser.rank) {
      _ponerEnPuesto(roster, loser, loser.rank + 1);
    }
  }

  /// Una vez al mes: nadie del top 5 con dos derrotas en sus tres últimas
  /// peleas (partidas de antes de la regla, o el mundo que se movió solo).
  void _sanearRankings() {
    for (final league in availableLeagues) {
      if (!ligaActiva(league) || league.acronym == 'DWC' || league.acronym == 'IMAF') continue;
      final List<Fighter> roster = getLeagueRanking(league);
      if (roster.length < 6) continue;
      for (final f in [for (final x in roster) if (x.rank >= 1 && x.rank <= 5) x]) {
        if (f.name == currentFighter.name) continue;
        final List<FightRecord> ultimas = f.history.take(3).toList();
        if (ultimas.isNotEmpty && ultimas.first.result == 'L' && ultimas.where((x) => x.result == 'L').length >= 2) {
          _ponerEnPuesto(roster, f, max(f.rank + 3, 6));
        }
      }
      _compactRoster(roster, currentFighter);
    }
  }

  /// Elimina duplicados de ranking en el roster: garantiza un fighter por puesto.
  /// Pone a [f] en el puesto [nuevo] (1-15) y corre un puesto a los de en
  /// medio, como una escalera: quien gana al #4 se pone #4 y el #4 baja al #5.
  /// Tu puesto no lo mueve una pelea de otros.
  void _ponerEnPuesto(List<Fighter> roster, Fighter f, int nuevo) {
    final int viejo = f.rank >= 1 && f.rank <= 15 ? f.rank : 16;
    final int destino = nuevo.clamp(1, 15);
    if (destino == viejo) return;
    for (final x in roster) {
      if (identical(x, f) || x.name == currentFighter.name || x.rank < 1 || x.rank > 15) continue;
      if (destino < viejo && x.rank >= destino && x.rank < viejo) {
        x.rank++;
      } else if (destino > viejo && x.rank > viejo && x.rank <= destino) {
        x.rank--;
      }
      if (x.rank > 15) x.rank = 99;
    }
    f.rank = destino;
  }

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
    // Con la carrera larga, el cuerpo va unos años por detrás.
    final int edad = f.age - opciones.anosDeGracia;
    if (edad >= 41) {
      return 'La comisión atlética no te renueva la licencia. A los ${f.age} '
          'años, los reconocimientos médicos ya no salen limpios.';
    }
    if (edad >= 34 && f.maxChin <= 72) {
      return 'Los médicos ven demasiado daño acumulado: tu resistencia al '
          'castigo ha caído a ${f.maxChin}. Te retiran la licencia por tu '
          'propia seguridad.';
    }
    if (edad >= 33 && currentLoseStreak >= 3) {
      return 'Cuatro derrotas seguidas a los ${f.age} años. Ninguna promotora '
          'quiere firmarte: el teléfono ha dejado de sonar.';
    }
    if (edad >= 35 && bodyWear >= 22) {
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
    // Con la carrera larga, el cuerpo va unos años por detrás.
    final int edad = f.age - opciones.anosDeGracia;
    if (edad >= 41) {
      return 'A los ${f.age} años cada reconocimiento médico es una lotería. '
          'Queda poco.';
    }
    if (edad >= 37 && f.maxChin <= 70) {
      return 'Tu barbilla ya no aguanta lo que aguantaba (${f.maxChin}). Los '
          'médicos empiezan a mirarte raro.';
    }
    if (edad >= 35 && currentLoseStreak >= 3) {
      return 'Tres derrotas seguidas pasados los 35. La prensa ya pregunta si '
          'te queda algo.';
    }
    if (edad >= 36) {
      return 'Pasas de los 36. Cada camp cuesta más que el anterior.';
    }
    return null;
  }

  /// Cierra la carrera. `voluntaria` distingue colgar los guantes por decisión
  /// propia de que te obliguen: cambia el texto del resumen, no los números.
  void retire(String reason, {bool voluntaria = false}) {
    if (isRetired) return;
    if (entrenador != null && !entrenador!.sinPupilo) {
      isRetired = true;
      retirementReason = reason;
      retirementAge = currentFighter.age;
      retirementYear = year;
      _addSocialNews('${currentFighter.name} cuelga los guantes. $reason');
      _cerrarEtapaDelPupilo('se retiró');
      return;
    }
    isRetired = true;
    retirementReason = reason;
    retirementAge = currentFighter.age;
    retirementYear = year;
    _hito(TipoHito.retirada, 'Cuelgas los guantes',
        detalle: 'A los ${currentFighter.age} años, con ${currentFighter.wins}-${currentFighter.losses}-${currentFighter.draws}.');
    // Huevo de Pascua: irse con el cinturón puesto pasados los 40.
    seRetiroCampeon = isProfessional && currentFighter.rank == 0 && currentLeague != null;
    ligaDelAdios = seRetiroCampeon ? currentLeague!.name : '';
    if (seRetiroCampeon && retirementAge >= 40) _maybeUnlock('despedida', true);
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
      seVaCampeon: seRetiroCampeon && (retirementAge == 0 ? f.age : retirementAge) >= 40,
      ligaDelAdios: ligaDelAdios,
      detalle: DetalleDeCarrera.de(this),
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

    // Alto para su peso: más kilos que bajar, más campamento.
    if (player.estaturaCm != null) base += campamentoExtraPorEstatura(player.estaturaCm!, player.weightClass);

    return base;
  }

  // ========================================================================
  // --- GESTIÓN DE CONTRATOS ---
  // ========================================================================
  void acceptLeagueOffer() {
    if (currentLeagueOffer != null) {
      final bool isRenewal = currentLeagueOffer!.isRenewal;
      // Lo que se firma: lo último que puso la promotora en la mesa, o su
      // oferta de apertura si no se negoció.
      final Contrato terminos = terminosDe(currentLeagueOffer!);
      currentLeagueOffer!
        ..fights = terminos.peleas
        ..purse = terminos.total;

      currentLeague = currentLeagueOffer!.league;
      rachaParaVolver.remove(currentLeague!.acronym); // te ha vuelto a fichar
      if (currentLeague!.acronym == 'DWC') _dwcsCompleted = true;
      fightsLeftOnContract = currentLeagueOffer!.fights;
      contractSize = currentLeagueOffer!.fights;
      currentContractPurse = currentLeagueOffer!.purse;
      _bolsaAlTecho();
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
          // Contrato NUEVO (aunque sea la misma liga): pierdes tu puesto. Si
          // vienes de una liga mejor, entras con ranking (ver
          // `rangoDeEntradaPorTrayectoria`).
          _soltarCoronas();
          final int entrada = rangoDeEntradaPorTrayectoria(currentLeague!);
          currentFighter.rank = entrada;
          promoterSatisfaction = 50;
          _addSocialNews(entrada == 99
              ? "¡CONTRATO PROFESIONAL firmado con ${currentLeague!.name}! Empiezas sin ranking. Gana peleas para subirte al top."
              : "¡CONTRATO PROFESIONAL firmado con ${currentLeague!.name}! Llegas con nombre de una liga mejor: entras en el #$entrada.");
          _ponerCreditoDeLlegada(currentLeague!);
          if (currentLeague!.acronym != 'DWC') {
            _publicar(fichaje(
              yo: currentFighter.name,
              liga: currentLeague!.name,
              prestigio: currentLeague!.prestige,
              peleas: currentLeagueOffer!.fights,
              record: _recordDe(currentFighter),
              r: nuevoAzar(),
              numero: ++contadorNoticias,
              dia: _diaDelMes,
              mes: month,
              ano: year, v: variador,
            ));
            if (currentLeague!.prestige >= 40) {
              _temaDeVideo(TemaDeVideo(
                  tipo: 'tuFichaje',
                  a: currentFighter.name,
                  b: '',
                  liga: currentLeague!.siglas,
                  interes: interesDeSeguidores(currentFighter.socialMediaFollowers, currentLeague!.prestige) +
                      (currentLeague!.prestige >= 95 ? 0.15 : 0),
                  dia: diaAbsoluto));
            }
          }
        }
      }

      contrato = terminos;
      anticipadoOfrecido = false;
      victoriasEnElContrato = 0;
    alarguesPorCinturon = 0;
      exclusivaDe = null;
      exclusivaHasta = 0;
      if (terminos.prima > 0) {
        final int neto = terminos.prima - terminos.prima * currentAgent.feePercentage ~/ 100;
        apuntar('Primas de firma', neto);
        _addSocialNews('Prima de firma con ${currentLeague!.name}: +\$$neto'
            '${currentAgent.feePercentage > 0 ? ' (tras el ${currentAgent.feePercentage}% de tu agente)' : ''}.');
      }

      // La Contender: la pelea ya venía en la oferta y queda firmada.
      final Fighter? rival = currentLeagueOffer!.rival;
      if (currentLeague!.acronym == 'DWC' && rival != null && scheduledFight == null) {
        final rng = nuevoAzar();
        int w = week, mes = month, ano = year;
        for (int i = _calculateCampWeeks(currentFighter, rng); i > 0; i--) {
          w++;
          if (w > 15) { w = 1; mes++; if (mes > 12) { mes = 1; ano++; } }
        }
        scheduledFight = ScheduledFight(rival, w, mes, ano, currentContractPurse,
            sede: _sedeNueva(currentLeague!, rng));
        currentOffer = null;
        assignedReferee = availableReferees[rng.nextInt(availableReferees.length)];
        _addSocialNews('¡${currentFighter.name} firma con la ${currentLeague!.name}: pelea contra ${rival.name}! '
            'Una noche para ganarse la UFA.');
      }

      currentLeagueOffer = null;
    }
  }

  /// En qué puesto entra quien llega de una liga mejor: según la diferencia
  /// con la mejor en la que ha peleado al menos dos veces. Aviso del jugador:
  /// "si me echan de la UFC, en otras compañías que no me emparejen con
  /// unrankeds; vengo de la UFC, merezco algo más". Como en la realidad: un
  /// excampeón o un veterano de la UFC llega a la PFL o a la ONE con peleas de
  /// ranking. Desde la UFA: PFC, #8; ACL, #5; Oktagen, #3.
  int rangoDeEntradaPorTrayectoria(League nueva) {
    if (!ligaTieneTitulo(nueva)) return 99;
    final Map<String, int> peleas = {};
    for (final r in currentFighter.history) {
      peleas[r.leagueName] = (peleas[r.leagueName] ?? 0) + 1;
    }
    League? mejor;
    for (final l in availableLeagues) {
      if (l.acronym == 'DWC' || l.acronym == 'IMAF') continue;
      final int n = (peleas[l.name] ?? 0) + (peleas[l.acronym] ?? 0);
      if (n >= 2 && (mejor == null || l.prestige > mejor.prestige)) mejor = l;
    }
    if (mejor == null || mejor.prestige <= nueva.prestige) return 99;
    final int diferencia = mejor.prestige - nueva.prestige;
    if (diferencia >= 40) return 3;
    if (diferencia >= 25) return 5;
    if (diferencia >= 10) return 8;
    return 12;
  }

  /// El cartel con el que llegarías hoy a [l] (lib/merito.dart): tus
  /// cinturones en otras promotoras, tu récord y tu nivel frente a su ranking.
  MeritoDeLlegada meritoParaLiga(League l) {
    if (l.acronym == 'DWC' || l.acronym == 'IMAF' || !ligaTieneTitulo(l)) return MeritoDeLlegada.ninguno;
    final f = currentFighter;
    final Map<String, int> cinturones = {};
    for (final r in f.history) {
      if (!r.porTitulo || r.result != 'W') continue;
      final League? de = availableLeagues
          .where((x) => x.name == r.leagueName || x.acronym == r.leagueName)
          .firstOrNull;
      if (de == null || de.acronym == l.acronym || de.acronym == 'IMAF' || de.acronym == 'DWC') continue;
      cinturones[de.name] = de.prestige;
    }
    final List<Fighter> ranking =
        getLeagueRanking(l).where((x) => x.name != f.name && x.weightClass == f.weightClass).toList();
    double media(Iterable<Fighter> xs) =>
        xs.isEmpty ? 0 : xs.map(nivelDe).reduce((a, b) => a + b) / xs.length;
    return meritoDeLlegada(
      prestigioDestino: l.prestige,
      esLaUfa: l.acronym == 'UFA',
      cinturones: cinturones,
      victorias: f.wins,
      derrotas: f.losses,
      nivel: nivelDe(f),
      nivelTop5: media(ranking.where((x) => x.rank >= 0 && x.rank <= 5)),
      nivelTop15: media(ranking.where((x) => x.rank >= 6 && x.rank <= 15)),
      edad: f.age,
      techo: f.potentialCap,
    );
  }

  /// Al firmar con [l]: guarda el cartel y lo cuenta en las noticias. Quien
  /// ya entra con puesto no lo necesita.
  void _ponerCreditoDeLlegada(League l) {
    creditoDeLlegada = 0;
    if (currentFighter.rank != 99) return;
    final MeritoDeLlegada merito = meritoParaLiga(l);
    creditoDeLlegada = merito.credito;
    if (merito.credito == 0) return;
    final bool contraUnClasificado = l.acronym == 'UFA' ? merito.credito >= 4 : merito.credito >= 1;
    _addSocialNews(contraUnClasificado
        ? '${currentFighter.name} llega a ${l.name} con cartel: su primera pelea será contra alguien del ranking.'
        : '${currentFighter.name} llega a ${l.name} con cartel: le ahorran los rivales más flojos.');
  }

  /// Victorias en la liga de ahora más las que te da por hechas tu cartel.
  /// Cada derrota allí le quita dos: quien llega con cartel y pierde vuelve
  /// a la cola.
  int _victoriasParaElegirRival() =>
      _leagueWins() + (creditoDeLlegada - 2 * _leagueLosses()).clamp(0, 9);

  void declineLeagueOffer() { 
    if (currentLeagueOffer != null) {
      final LeagueOffer o = currentLeagueOffer!;
      // Con otras promotoras pujando, decir que no a una deja la siguiente en la
      // mesa, y esa ya sabe que hay competencia.
      if (o.otras.isNotEmpty) {
        _leagueCooldowns[o.league.acronym] = currentAbsWeek + 42;
        final LeagueOffer siguiente = o.otras.first;
        siguiente.otras = o.otras.skip(1).toList();
        currentLeagueOffer = siguiente;
        _addSocialNews('${currentFighter.name} le dice que no a ${o.league.name}. Sigue sobre la mesa la oferta de '
            '${siguiente.league.name}.');
        return;
      }
      // Un contrato nuevo a mitad del tuyo: si no lo firmas, sigues con el que
      // tenías, sin castigo.
      if (o.anticipada) {
        _addSocialNews('${currentFighter.name} no firma el contrato nuevo: sigue con el suyo en ${o.league.name}.');
        currentLeagueOffer = null;
        return;
      }
      // Castigo: La promotora no te volverá a hacer ofertas en 12 semanas (3 meses)
      _leagueCooldowns[o.league.acronym] = currentAbsWeek + 42;
      _addSocialNews(o.mesa?.seLevantan == true
          ? "${o.league.name} se levanta de la mesa y retira la oferta a ${currentFighter.name}. No volverá a llamar en una buena temporada."
          : "${currentFighter.name} rechaza a ${o.league.name}. La promotora retira la oferta y no volverá a llamar en una buena temporada.");
      // Quien deja ir la renovación sigue atado a la negociación exclusiva
      // que firmó: unos días sin poder hablar con nadie más.
      final int dias = contrato?.exclusividad ?? 0;
      if (o.isRenewal && dias > 0) {
        exclusivaDe = o.league.acronym;
        exclusivaHasta = currentAbsWeek + (dias / 2).ceil();
        _addSocialNews('Negociación exclusiva: durante $dias días solo puede hablar contigo ${o.league.name}. '
            'Ninguna otra promotora te llamará hasta entonces.');
      }
      currentLeagueOffer = null; 
    }
  }

  // ========================================================================
  // --- LA MESA DE NEGOCIACIÓN (lib/negociacion.dart) ---
  // ========================================================================

  /// Si [o] se negocia: la Contender (una pelea con sus condiciones) y el
  /// torneo amateur, no.
  static bool sePuedeNegociar(LeagueOffer o) =>
      o.purse > 0 && o.league.acronym != 'DWC' && o.league.acronym != 'IMAF';

  /// La oferta de apertura de [o]: su bolsa repartida en bolsa y bonus, y lo
  /// demás que pone una liga de su tamaño.
  Contrato aperturaDe(LeagueOffer o) {
    if (!sePuedeNegociar(o)) {
      // La Contender paga mitad por pelear y mitad por ganar, sin más.
      final int bolsa = redondearDinero(o.purse / 2);
      return Contrato(peleas: o.fights, bolsa: bolsa, bonus: max(0, o.purse - bolsa), patrocinio: 2);
    }
    return aperturaDeContrato(
      liga: o.league.acronym,
      prestigio: o.league.prestige,
      peleas: o.fights,
      total: o.purse,
      tieneTitulo: ligaTieneTitulo(o.league),
      campeon: o.isRenewal && currentFighter.rank == 0,
    );
  }

  /// Lo que se firmaría ahora con [o].
  Contrato terminosDe(LeagueOffer o) => o.mesa?.oferta.copia() ?? aperturaDe(o);

  /// Lo que puede llegar a pagar por pelea una liga, tengas la palanca que
  /// tengas: un club pequeño no puede pagar lo que la UFA.
  // Lo que se puede sacar de más en la mesa sobre lo que te ofrecen. Era 2,0 en
  // la UFA: "me deja subirle 2 millones del tirón" (diciembre de 2026).
  static double _factorDeTecho(League l) =>
      l.prestige >= 95 ? 1.35 : (l.prestige >= 72 ? 1.3 : (l.prestige >= kPrestigioNoRegional ? 1.3 : 1.2));

  /// Tu poder en la mesa con [o], y de dónde sale.
  Palanca palancaPara(LeagueOffer o) {
    final f = currentFighter;
    final motivos = <(String, int)>[];
    void suma(String motivo, int v) {
      if (v != 0) motivos.add((motivo, v));
    }

    suma('Punto de partida', 20);
    final int neto = f.wins - f.losses;
    suma('Récord ${f.wins}-${f.losses}', (neto * 2).clamp(-20, 24));
    if (f.winStreak >= 2) suma('Racha de ${f.winStreak}', min(f.winStreak * 3, 15));
    if (f.history.isNotEmpty && f.history.first.result == 'L') suma('Vienes de perder', -6);
    // El puesto pesa menos si es de una liga mucho más pequeña.
    final League? ligaDelRango = _ligaDelJugador;
    final bool mismoNivel = ligaDelRango != null && ligaDelRango.prestige + 15 >= o.league.prestige;
    final int porPuesto = f.rank == 0 ? 22 : (f.rank <= 5 ? 14 : (f.rank <= 15 ? 7 : 0));
    if (porPuesto > 0) {
      suma(f.rank == 0 ? 'Campeón' : (f.rank <= 5 ? 'Top 5' : 'Top 15'), mismoNivel ? porPuesto : porPuesto ~/ 2);
    }
    suma('Tu nombre para esta liga', ((repComercial - o.league.minReputation) / 3).round().clamp(-12, 15));
    suma('Seguidores', (f.socialMediaFollowers ~/ 100000).clamp(0, 8));
    suma('Tu agente', switch (currentAgent.tier) {
      'local' => 3,
      'regional' => 6,
      'internacional' => 10,
      'elite' => 15,
      _ => 0,
    });
    if (o.isRenewal) {
      suma(promoterSatisfaction >= 50 ? 'La promotora está contenta' : 'La promotora está descontenta',
          ((promoterSatisfaction - 50) / 5).round());
    } else if (!o.isFirstPro) {
      suma('Te quieren fichar', 5);
    }
    // La puja: otra promotora que paga más es el mejor argumento de la mesa.
    if (o.otras.isNotEmpty) {
      final int mejorOtra = o.otras.map((x) => x.purse).reduce(max);
      suma(mejorOtra > o.purse ? 'Otra promotora te paga más' : 'Hay otras promotoras pujando',
          mejorOtra > o.purse ? 12 : 6);
    }
    if (money >= 20000) {
      suma('Tienes colchón: puedes esperar', 5);
    } else if (money < 1000) {
      suma('Necesitas el dinero', -6);
    }
    if (f.age <= 25 && neto >= 3) {
      suma('Joven con proyección', 5);
    } else if (f.age >= 35) {
      suma('La edad', -8);
    }
    int valor = motivos.fold(0, (a, e) => a + e.$2).clamp(5, 95);
    // La UFA no negocia con un novato: firma lo que le dan y le suben si va
    // ganando (la subida por victoria y el contrato nuevo antes de tiempo).
    // Salvo que llegue siendo campeón de una liga grande.
    final bool novatoEnLaUfa = o.league.acronym == 'UFA' && !o.anticipada && peleasEnLaUfa < 2;
    final bool llegaComoEstrella = f.rank == 0 && (ligaDelRango?.prestige ?? 0) >= 72;
    if (novatoEnLaUfa && !llegaComoEstrella && valor > 20) {
      motivos.add(('Novato en la UFA: firmas lo que te dan', 20 - valor));
      valor = 20;
    }
    if (o.isFirstPro && valor > 25) {
      motivos.add(('Primer contrato: no tienes con qué apretar', 25 - valor));
      valor = 25;
    }
    return Palanca(valor, motivos);
  }

  /// La mesa de [o]: se abre la primera vez y sigue donde estaba después.
  Mesa mesaDe(LeagueOffer o) => o.mesa ??= Mesa(
        apertura: aperturaDe(o),
        palanca: palancaPara(o).valor,
        techoTotal: min(max(o.purse, techoDeContrato(o.league)), redondearDinero(o.purse * _factorDeTecho(o.league))),
        humor: o.isFirstPro ? 60 : (o.isRenewal ? (40 + promoterSatisfaction ~/ 2).clamp(30, 85) : 70),
        maxRondas: o.isFirstPro ? 3 : 4,
        puedenLevantarse: !o.isFirstPro,
        fichaje: !o.isRenewal && !o.isFirstPro,
      );

  /// Propones [p] en la mesa de la oferta de ahora.
  void proponerEnLaMesa(Contrato p) {
    final o = currentLeagueOffer;
    if (o == null || !sePuedeNegociar(o)) return;
    proponer(mesaDe(o), p);
  }

  /// Tu agente negocia por ti con este [estilo].
  void negociaTuAgente(EstiloAgente estilo) {
    final o = currentLeagueOffer;
    if (o == null || !sePuedeNegociar(o) || currentAgent.tier == 'libre') return;
    negociaElAgente(mesaDe(o), estilo, currentAgent.tier, currentAgent.name);
  }

  /// Las marcas pagan menos si no pueden salir en la jaula.
  double get multiplicadorDeMarcas {
    if (currentLeague == null || fightsLeftOnContract <= 0) return 1.0;
    // En las grandes, la ropa es la de la promotora (lib/realismo.dart).
    final double ropa = kLigasConRopaOficial.contains(currentLeague!.acronym) ? kMarcasConRopaOficial : 1.0;
    return min(ropa, switch (contrato?.patrocinio) { 0 => 0.8, 1 => 0.9, _ => 1.0 });
  }

  /// Entradas que vende el jugador para una pelea: su gente, su nombre, y
  /// muchas más en casa.
  int get entradasQueVendes =>
      (currentFighter.socialMediaFollowers ~/ 800 + repComercial * 3 ~/ 2 + (isNextFightHome ? 30 : 5))
          .clamp(10, 3000);

  static int precioDeEntrada(League l) => l.prestige < 20 ? 20 : (l.prestige < kPrestigioNoRegional ? 30 : 50);

  /// Lo que te toca de la taquilla en una pelea con este [pct].
  int taquillaPorPelea(int pct) {
    final League? l = currentLeague;
    if (l == null || pct <= 0) return 0;
    return entradasQueVendes * precioDeEntrada(l) * pct ~/ 100;
  }

  /// Analíticas, electro, oftalmólogo y resonancia antes de cada pelea.
  static int costePruebasMedicas(League l) =>
      l.prestige < kPrestigioNoRegional ? 150 : (l.prestige < 80 ? 300 : 500);

  /// Vuelo y hotel de una persona de tu esquina cuando peleas fuera.
  static int costeDeViaje(League l) => l.prestige < kPrestigioNoRegional ? 150 : (l.prestige < 80 ? 400 : 800);

  /// Un día de fisio y médico por una lesión entrenando, sin seguro.
  int get costeDiaDeLesion {
    final int p = (currentLeague ?? _ligaDelJugador)?.prestige ?? 0;
    return p < kPrestigioNoRegional ? 20 : (p < 80 ? 35 : 50);
  }

  /// Peleas que lleva el jugador en la UFA, para la marca oficial.
  int get peleasEnLaUfa {
    final ufa = availableLeagues.firstWhere((l) => l.acronym == 'UFA', orElse: () => availableLeagues.last);
    return currentFighter.history.where((r) => r.leagueName == ufa.name || r.leagueName == 'UFA').length;
  }

  bool _peleaEnCasa(League l) => !ligaDeGira(l.acronym) && kPaisDeRegion[l.region] == paisDelJugador;

  /// Lo que deja cada pelea fuera de la bolsa con [c] en [l], de media: la
  /// taquilla y la marca oficial. Para el valor del contrato en la mesa.
  int extraPorPelea(Contrato c, League l) {
    int extra = 0;
    if (c.taquilla > 0) {
      final int entradas =
          (currentFighter.socialMediaFollowers ~/ 800 + repComercial * 3 ~/ 2 + (_peleaEnCasa(l) ? 30 : 5))
              .clamp(10, 3000);
      extra += entradas * precioDeEntrada(l) * c.taquilla ~/ 100;
    }
    if (l.acronym == 'UFA') extra += pagoMarcaOficial(peleasEnLaUfa + 1, campeon: currentFighter.rank == 0);
    return extra;
  }

  /// Lo que pagas tú en cada pelea con [c] en [l]: pruebas y viajes.
  int gastosPorPelea(Contrato c, League l) =>
      (c.pruebas ? 0 : costePruebasMedicas(l)) +
      (_peleaEnCasa(l) ? 0 : (2 - c.esquina).clamp(0, 2) * costeDeViaje(l));

  /// Lo del contrato que no es la bolsa, pelea a pelea: la taquilla, la marca
  /// oficial de la UFA, las pruebas médicas y los viajes de la esquina.
  void _cobrosDelContrato(Fighter rival) {
    final Contrato? c = contrato;
    final League? liga = currentLeague;
    if (c == null || liga == null) return;
    final List<String> partes = [];
    final int taquilla = c.taquilla > 0 ? taquillaPorPelea(c.taquilla) : 0;
    if (taquilla > 0) {
      apuntar('Taquilla', taquilla);
      partes.add('taquilla +\$$taquilla ($entradasQueVendes entradas)');
    }
    if (liga.acronym == 'UFA') {
      final int marca = pagoMarcaOficial(peleasEnLaUfa + 1,
          campeon: currentFighter.rank == 0, aspirante: currentFighter.rank != 0 && esPeleaPorTitulo(rival));
      apuntar('Patrocinios', marca);
      partes.add('marca oficial +\$$marca');
    }
    if (!c.pruebas) {
      final int coste = costePruebasMedicas(liga);
      apuntar('Médico', -coste);
      partes.add('pruebas médicas -\$$coste');
    }
    if (!isNextFightHome) {
      final int personas = (2 - c.esquina).clamp(0, 2);
      if (personas > 0) {
        final int coste = personas * costeDeViaje(liga);
        apuntar('Viajes', -coste);
        partes.add('viaje de tu esquina -\$$coste');
      }
    }
    if (partes.isNotEmpty) _addSocialNews('El contrato, en esta pelea: ${partes.join(', ')}.');
  }

  void acceptOffer() {
    if (currentOffer != null) {
      if (!entrenando) {
        final String rival = currentOffer!.opponent.name;
        _enviar(entrenadorAlFirmar(variador, rival: rival));
        _enviar(rivalAlFirmar(variador, rival: rival, eraRival: rivals.contains(rival)));
      }
      _fechaTrasLaSuspension(currentOffer!);
      if (currentOffer!.granPrix) granPrix?.firmada = true;
      _romperConCompanero(currentOffer!.opponent);
      if (currentOffer!.opponent.rank == 0) {
        vaPorElDobleCinturon = false;
        revanchaPorElTitulo = null;
      }
      scheduledFight = ScheduledFight(
        currentOffer!.opponent, currentOffer!.targetWeek,
        currentOffer!.targetMonth, currentOffer!.targetYear, currentOffer!.purse,
        peso: currentOffer!.peso,
        sede: currentOffer!.sede ?? (currentLeague == null ? null : _sedeNueva(currentLeague!, nuevoAzar())),
        pocoAviso: currentOffer!.pocoAviso,
      )
        ..superpelea = currentOffer!.superpelea
        ..rivalLiga = currentOffer!.rivalLiga
        ..granPrix = currentOffer!.granPrix;
      currentOffer = null;
      assignedReferee = availableReferees[nuevoAzar().nextInt(availableReferees.length)];
      final Fighter rival = scheduledFight!.opponent;
      final League? liga = currentLeague;
      final String suPais = paisDe(rival);
      if (liga != null && isProfessional && suPais != paisDelJugador && esPeleaPorTitulo(rival)) {
        _addSocialNews('$paisDelJugador contra $suPais por el cinturón de ${liga.name}: '
            '${currentFighter.name} y ${rival.name}.');
      }
      if (liga != null && isProfessional) {
        final s = scheduledFight!;
        _publicar(previaDePelea(
          yo: currentFighter.name,
          rival: rival.name,
          liga: liga.name,
          prestigio: liga.prestige,
          porTitulo: rival.rank == 0 && ligaTieneTitulo(liga) || currentFighter.rank == 0 && ligaTieneTitulo(liga),
          recordYo: _recordDe(currentFighter),
          recordRival: _recordDe(rival),
          puestoYo: currentFighter.rank,
          puestoRival: rival.rank,
          edadYo: currentFighter.age,
          edadRival: rival.age,
          fechaPelea: '${s.targetWeek * 2} de ${const ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'][(s.targetMonth - 1).clamp(0, 11)]}',
          r: nuevoAzar(),
          numero: ++contadorNoticias,
          dia: _diaDelMes,
          mes: month,
          ano: year, v: variador,
        ));
        _temaDeVideo(TemaDeVideo(
            tipo: 'tuPrevia',
            a: currentFighter.name,
            b: rival.name,
            liga: liga.siglas,
            interes: interesDeSeguidores(currentFighter.socialMediaFollowers, liga.prestige),
            dia: diaAbsoluto));
      } else {
        _addSocialNews("¡${currentFighter.name} firma pelea contra ${rival.name}${liga == null ? '' : ' en ${liga.name}'}!");
      }
      if (isProfessional) _elRivalTeEstudia(rival);
    }
  }

  String _recordDe(Fighter f) => '${f.wins}-${f.losses}${f.draws > 0 ? '-${f.draws}' : ''}';

  // Oponentes rechazados recientemente (no se les vuelve a ofrecer en mucho tiempo)
  final Set<String> _recentlyDeclinedOpponents = {};

  void declineOffer() {
    // En la Contender la pelea no se rechaza: venía en el contrato.
    if (currentLeague?.acronym == 'DWC') return;
    final FightOffer? o = currentOffer;
    if (o != null && o.granPrix) {
      currentOffer = null;
      _retirarseDelGrandPrix('rechaza su pelea');
      return;
    }
    if (o != null && o.superpelea) {
      // Es una pelea de más, no la que te toca: decir que no no se castiga.
      _addSocialNews('${currentFighter.name} dice que no a la superpelea con ${o.opponent.name}: '
          'prefiere defender su cinturón.');
      currentOffer = null;
      return;
    }
    if (o != null && esCompanero(o.opponent.name)) {
      // Nadie castiga a quien no quiere pelear con su compañero de gimnasio.
      _recentlyDeclinedOpponents.add(o.opponent.name);
      _addSocialNews('${currentFighter.name} no pelea contra ${o.opponent.name}: entrenan juntos. '
          'La promotora lo entiende y buscará otro rival.');
      currentOffer = null;
      return;
    }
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

  /// Los seguidores que le corresponden a tu carrera ahora mismo: dónde
  /// peleas, tu puesto, tu récord, tus títulos, tu carisma y lo que habla de ti
  /// la prensa. Anclado a la realidad (noviembre de 2026): un amateur tiene unos
  /// cientos; un profesional de la AFL, un par de miles; uno de Oktagen, unos
  /// 10.000-30.000; uno de la UFA sin ranking, unos 100.000; un top 5, cerca del
  /// millón, y un campeón con carisma, varios millones. No es un tope: hacia
  /// esta cifra tiran los seguidores con el tiempo y con cada pelea.
  int get seguidoresObjetivo {
    final f = currentFighter;
    final League? liga = currentLeague;
    double base;
    if (!isProfessional || liga == null) {
      base = 400.0 + 70.0 * min(f.wins, 20);
    } else {
      final int p = liga.prestige;
      base = 1200 * exp(p * 0.044);
      final bool conTitulo = ligaTieneTitulo(liga);
      final double puesto = f.rank == 0 && conTitulo
          ? 4 + 11 * p / 100
          : f.rank <= 5
              ? 1.5 + 3.5 * p / 100
              : f.rank <= 15
                  ? 1.2 + 1.3 * p / 100
                  : 1.0;
      base *= puesto;
    }
    base *= 1 + 0.03 * min(f.wins, 30);
    base *= 0.5 + f.charisma / 80;
    base *= 1 + 0.15 * min(f.titleWins, 6);
    base *= 0.8 + pressRating / 250;
    return base.round();
  }

  /// Cada mes los seguidores se acercan a lo que te toca: deprisa si estás
  /// por debajo (te van descubriendo) y despacio si estás muy por encima (la
  /// fama se enfría sin resultados).
  void _seguidoresDelMes() {
    // Desconectado de las redes en el campamento, no se crece ni se cae.
    if (desconectadoDeRedes) return;
    final f = currentFighter;
    final int objetivo = seguidoresObjetivo;
    final int s = f.socialMediaFollowers;
    if (s < objetivo) {
      f.socialMediaFollowers = s + max(1, ((objetivo - s) * 0.05).round());
    } else if (s > objetivo * 1.4) {
      f.socialMediaFollowers = s - ((s - objetivo * 1.4) * 0.03).round();
    }
  }

  /// Lo que deja una pelea en las redes: ganar acerca a lo que te toca (más
  /// con un final o un cinturón, que ya suben lo que te toca); perder resta un
  /// poco, porque se va quien solo venía por las victorias.
  void _seguidoresTrasPelea({required bool gana, required bool finalizacion, required bool titulo}) {
    final f = currentFighter;
    final int s = f.socialMediaFollowers;
    if (gana) {
      final double k = 0.10 + (finalizacion ? 0.06 : 0) + (titulo ? 0.25 : 0);
      final int hueco = ((seguidoresObjetivo - s) * k).round();
      final int minimo = (s * (finalizacion ? 0.02 : 0.01)).round() + 15;
      f.socialMediaFollowers = s + max(hueco, minimo);
    } else {
      f.socialMediaFollowers = (s * 0.985).round();
    }
  }

  void addSocialNews(String news) => _addSocialNews(news);
  void _addSocialNews(String news) {
    // Las promotoras como se ven (paquetes de la comunidad o editor): "la UFA"
    // sale con las siglas que haya puestas.
    news = NameOverrides.textoVisible(news);
    socialNewsFeed.insert(0, news);
    if (socialNewsFeed.length > 20) socialNewsFeed.removeLast();
    _breveDePrensa(news);
    // También en las redes, desde la cuenta de última hora.
    final Medio agencia = medioDe('ultimahora');
    _addPost(author: agencia.nombre, handle: agencia.handle, content: news, seguidoresAutor: agencia.seguidores);
  }

  /// Publica una noticia: al archivo y, si importa, a las redes desde la
  /// cuenta del medio que la firma.
  void _publicar(Noticia n) {
    // Lo que va de un español lo firma a menudo SPANISH MMA.
    if (n.medio != kCreadorMmarc && n.quien.any(_esEspanol) && _rng.nextInt(100) < 55) {
      final Medio sm = medioDe(kCreadorSpanishMma);
      n
        ..medio = sm.id
        ..firma = sm.firmas.first;
    }
    noticias.insert(0, n);
    recortarArchivo(noticias);
    if (n.importancia >= 2) {
      final Medio medio = medioDe(n.medio);
      _addPost(
          author: medio.nombre,
          handle: medio.handle,
          content: '${n.antetitulo.isEmpty ? '' : '${n.antetitulo} | '}${n.titular}',
          seguidoresAutor: medio.seguidores,
          isHighlight: n.importancia >= 5);
    }
  }

  int get _diaDelMes => week * 2;

  // ========================================================================
  // --- LOS VÍDEOS (lib/videos.dart, app Tubo) ---
  // ========================================================================

  /// El día de la partida contado desde el principio (meses de 30 días).
  int get diaAbsoluto => (year * 12 + month - 1) * 30 + _diaDelMes;

  /// Lo que necesitan los canales para hacer vídeos: tú, si peleas, y los
  /// cinturones de las promotoras con nombre en tu peso.
  MundoDeVideos get mundoDeVideos {
    final f = currentFighter;
    final League? liga = currentLeague;
    final bool peleas = !entrenando && !isRetired && isProfessional && liga != null;
    // Los españoles con puesto, para el canal de SPANISH MMA: nombre y liga.
    final List<(String, String)> espanoles = [];
    for (final x in _globalFighters) {
      if (x.rank > 15) continue;
      final String? acr = ligaDeEtiqueta(x.leagueTag);
      if (acr == null || !_esEspanolF(x)) continue;
      final League? l = availableLeagues.where((y) => y.acronym == acr).firstOrNull;
      if (l != null) espanoles.add((x.name, l.siglas));
    }
    final List<(String, String, String, int, int)> cinturones = [];
    for (final l in availableLeagues) {
      if (l.prestige < 75 || !ligaTieneTitulo(l) || !ligaActiva(l)) continue;
      final LeagueChampion? c = getChampion(l.acronym, f.weightClass);
      if (c == null) continue;
      final String aspirante = getLeagueRanking(l)
              .where((x) => x.rank >= 1 && x.rank <= 3 && x.name != c.fighterName)
              .fold<Fighter?>(null, (a, x) => a == null || x.rank < a.rank ? x : a)
              ?.name ??
          '';
      cinturones.add((c.fighterName, aspirante, l.siglas, c.defenses, l.prestige));
    }
    final League? grande = availableLeagues.where((l) => l.acronym == 'UFA').firstOrNull;
    return MundoDeVideos(
      hoy: diaAbsoluto,
      ligaGrande: grande?.siglas ?? 'UFA',
      peso: nombrePeso(f.weightClass).toLowerCase(),
      yo: peleas ? f.name : null,
      yoLiga: liga?.siglas ?? '',
      yoPrestigio: liga?.prestige ?? 0,
      yoPuesto: liga != null && f.rank == 0 && !ligaTieneTitulo(liga) ? 1 : f.rank,
      yoDefensas: f.titleDefenses,
      yoTitulos: f.titleWins,
      yoRacha: f.winStreak,
      yoDerrotasSeguidas: currentLoseStreak,
      yoSeguidores: f.socialMediaFollowers,
      yoVictorias: f.wins,
      cinturones: cinturones,
      espanoles: espanoles,
    );
  }

  /// La primera vez que se abre (también en partidas de antes de la app):
  /// dos meses de vídeos para que no esté vacía.
  void asegurarVideos() {
    if (!tubo.sembrado) tubo.sembrar(mundoDeVideos, variador, _rng);
  }

  /// Algo que da para vídeos: lo de cada día sale al momento; lo demás, a
  /// final de mes. Si MMARC sube algo, lo cuenta en las redes.
  void _temaDeVideo(TemaDeVideo t) {
    if (!t.espanol && (_esEspanol(t.a) || (t.b.isNotEmpty && _esEspanol(t.b)))) t = t.conEspanol();
    final Video? deMmarc = tubo.alPasar(t, variador, _rng);
    if (deMmarc != null) {
      _postDeMmarc(fraseDeBanco(variador, kBancoVideos, kBancoVideosHuecos, 'x.mmarc.video', [deMmarc.titulo]));
    } else if (t.tipo == 'tuPelea' && t.gana && t.interes >= 0.3 && _rng.nextInt(100) < 35) {
      _postDeMmarc(fraseDeBanco(variador, kBancoVideos, kBancoVideosHuecos, 'x.mmarc.tuyo', [t.a]));
    } else if (t.titulo && t.interes >= 0.4 && _rng.nextInt(100) < 40) {
      _postDeMmarc(fraseDeBanco(variador, kBancoVideos, kBancoVideosHuecos, 'x.mmarc.pelea', [t.a, t.b]));
    }
    // Tu pelea, si eres español: SPANISH MMA la cuenta casi siempre.
    if (t.tipo == 'tuPelea' && t.b.isNotEmpty && paisDelJugador == 'España' && _rng.nextInt(100) < 70) {
      final Fighter yo = currentFighter;
      final String peso = yo.weightClass.split(' (').first.toLowerCase();
      _tuitDe(
          creadorDe(kCreadorSpanishMma)!,
          fraseDeBanco(variador, kBancoVideos, kBancoVideosHuecos, t.gana ? 'x.spanishmma.gana' : 'x.spanishmma.pierde',
              [yo.name, '${yo.wins}-${yo.losses}', t.b, t.liga, peso]));
    }
    // Y otro creador reacciona a la pelea (quien gana primero).
    final bool pelea = t.tipo == 'tuPelea' || !t.tipo.startsWith('tu');
    if (pelea && t.b.isNotEmpty && t.interes >= 0.12 && _rng.nextInt(100) < 35) {
      final List<Creador> otros = [for (final c in kCreadores) if (c.id != kCreadorMmarc) c];
      final Creador c = otros[_rng.nextInt(otros.length)];
      final (String g, String p) = t.tipo == 'tuPelea' && !t.gana ? (t.b, t.a) : (t.a, t.b);
      _tuitDe(c, fraseDeBanco(variador, kBancoVideos, kBancoVideosHuecos, 'x.${c.id}.reaccion', [g, p, t.liga]));
    }
  }

  /// Cuántas publicaciones tiene [c] en el muro.
  int _enElMuro(Creador c) => socialFeed.where((p) => !p.isPlayer && creadorDeCuenta(p.author, p.handle)?.id == c.id).length;

  /// Un tuit de un creador real (lib/creadores.dart), Zurawski incluido: lo
  /// que opina de un campeón y su aspirante, lo de su día o una broma. Le toca
  /// a quien menos lleva en el muro (el jugador, diciembre de 2026: "todos por
  /// igual"; antes, al azar, alguno no salía nunca).
  void _tuitDeCreador([Creador? quien]) {
    Creador c;
    if (quien != null) {
      c = quien;
    } else {
      final List<Creador> todos = [...kCreadores]..shuffle(_rng);
      todos.sort((a, b) => _enElMuro(a).compareTo(_enElMuro(b)));
      c = todos.first;
    }
    // SPANISH MMA habla sobre todo de los españoles: cómo van en su ranking.
    if (c.id == kCreadorSpanishMma && _rng.nextInt(100) < 65 && _fichaDeUnEspanol()) return;
    final List<(String, String, String, int, int)> cint = mundoDeVideos.cinturones;
    final List<(String, String, String, int, int)> conAspirante = [for (final x in cint) if (x.$2.isNotEmpty) x];
    final int tirada = _rng.nextInt(100);
    final String texto;
    if (tirada < 40 && conAspirante.isNotEmpty) {
      final (String, String, String, int, int) x = conAspirante[_rng.nextInt(conAspirante.length)];
      texto = fraseDeBanco(variador, kBancoVideos, kBancoVideosHuecos, 'x.${c.id}.normal', [x.$1, x.$2, x.$3]);
    } else if (tirada < 70) {
      // SPANISH MMA, de las veladas de casa.
      final String liga = c.id == kCreadorSpanishMma
          ? (availableLeagues.where((l) => l.acronym == (_rng.nextBool() ? 'WOW' : 'AFL')).firstOrNull?.siglas ?? 'WOW')
          : (cint.isNotEmpty ? cint.first.$3 : 'UFA');
      texto = fraseDeBanco(variador, kBancoVideos, kBancoVideosHuecos, 'x.${c.id}.dia', [liga]);
    } else {
      texto = fraseDeBanco(variador, kBancoVideos, kBancoVideosHuecos, 'x.${c.id}.broma', const []);
    }
    _tuitDe(c, texto);
  }

  // ── SPANISH MMA: LOS ESPAÑOLES ──────────────────────────────────────────

  /// Si [nombre] es un peleador español (tú incluido).
  bool _esEspanol(String nombre) {
    if (nombre == currentFighter.name) return paisDelJugador == 'España';
    final Fighter? f = _globalFighters.where((x) => x.name == nombre).firstOrNull;
    return f != null && _esEspanolF(f);
  }

  /// Español para SPANISH MMA: los conocidos (lib/prospectos.dart) y, en las
  /// ligas de España, quien lo es. Fuera, el país del nombre no basta.
  bool _esEspanolF(Fighter f) {
    if (identical(f, currentFighter)) return paisDelJugador == 'España';
    if (kEspanolesConocidos.contains(f.nombreOriginal ?? f.name)) return true;
    final String? acr = ligaDeEtiqueta(f.leagueTag);
    return (acr == 'AFL' || acr == 'WOW') && paisDe(f) == 'España';
  }

  /// Cuántos resultados de españoles ha contado este mes (no llena el muro).
  int _mesDeSpanishMma = -1;
  int _resultadosDeSpanishMma = 0;

  /// Una pelea del mundo con un español dentro: SPANISH MMA da el resultado.
  void _resultadoDeUnEspanol(Fighter ganador, Fighter perdedor, League liga) {
    final bool gEs = _esEspanolF(ganador), pEs = _esEspanolF(perdedor);
    if (!gEs && !pEs) return;
    final int ahora = year * 12 + month;
    if (ahora != _mesDeSpanishMma) {
      _mesDeSpanishMma = ahora;
      _resultadosDeSpanishMma = 0;
    }
    if (_resultadosDeSpanishMma >= 3 || _rng.nextInt(100) >= 30) return;
    _resultadosDeSpanishMma++;
    final Fighter es = gEs ? ganador : perdedor;
    final Fighter otro = gEs ? perdedor : ganador;
    final String peso = es.weightClass.split(' (').first.toLowerCase();
    _tuitDe(
        creadorDe(kCreadorSpanishMma)!,
        fraseDeBanco(variador, kBancoVideos, kBancoVideosHuecos, gEs ? 'x.spanishmma.gana' : 'x.spanishmma.pierde',
            [es.name, '${es.wins}-${es.losses}', otro.name, liga.siglas, peso]));
  }

  /// Cómo va un español con ranking. false si no hay ninguno.
  bool _fichaDeUnEspanol() {
    final List<Fighter> conPuesto = [
      for (final f in _globalFighters)
        if (f.rank >= 1 && f.rank <= 15 && ligaDeEtiqueta(f.leagueTag) != null && _esEspanolF(f)) f
    ];
    if (conPuesto.isEmpty) return false;
    final Fighter f = conPuesto[_rng.nextInt(conPuesto.length)];
    final String acr = ligaDeEtiqueta(f.leagueTag)!;
    final League? liga = availableLeagues.where((l) => l.acronym == acr).firstOrNull;
    if (liga == null) return false;
    _tuitDe(
        creadorDe(kCreadorSpanishMma)!,
        fraseDeBanco(variador, kBancoVideos, kBancoVideosHuecos, 'x.spanishmma.ficha',
            [f.name, '${f.wins}-${f.losses}', '${f.rank}', liga.siglas, f.weightClass.split(' (').first.toLowerCase()]));
    return true;
  }

  /// Que cada creador tenga algo en el muro (también en una partida de antes):
  /// se llama al abrir las Redes y no hace nada si ya están todos.
  void asegurarCreadoresEnRedes() {
    for (final Creador c in kCreadores) {
      if (_enElMuro(c) == 0) _tuitDeCreador(c);
    }
  }

  void _tuitDe(Creador c, String texto) {
    if (texto.isEmpty) return;
    // Los me gusta, parecidos para todos: los que tienen pocos seguidores
    // en X no se quedan con dos me gusta en cada tuit.
    _addPost(author: c.nombreX, handle: c.handleX, content: texto, seguidoresAutor: max(c.seguidoresX, 9000));
  }

  void _postDeMmarc(String texto) {
    if (texto.isEmpty) return;
    _addPost(author: 'MMARC', handle: kMmarcX, content: texto, seguidoresAutor: kMmarcSeguidoresX);
  }

  /// El mes de los vídeos: lo que se sube, lo que crecen los canales, lo que
  /// MMARC cuenta en las redes y, a veces, su columna en la prensa.
  void _mesDeLosVideos() {
    final MundoDeVideos m = mundoDeVideos;
    if (!tubo.sembrado) {
      tubo.sembrar(m, variador, _rng);
      return;
    }
    final MesDeTubo mes = tubo.mes(m, variador, _rng);
    // Lo último que ha subido, en las redes: uno, y a veces dos (sin llenar
    // el muro de lo mismo).
    final List<Video> suyos = [...mes.deMmarc]..sort((a, b) => b.dia.compareTo(a.dia));
    for (final x in suyos.take(_rng.nextInt(100) < 35 ? 2 : 1).toList().reversed) {
      _postDeMmarc(fraseDeBanco(variador, kBancoVideos, kBancoVideosHuecos, 'x.mmarc.video', [x.titulo]));
    }
    // Los otros creadores reales (lib/creadores.dart) también avisan en X de
    // su último vídeo del mes, a su manera; uno, para no llenar el muro.
    final Video? deOtro = tubo.videos
        .where((x) => x.canal != kIdMmarc && x.dia >= m.hoy - 30 && creadorDelCanal(x.canal) != null)
        .firstOrNull;
    final Creador? quien = deOtro == null ? null : creadorDelCanal(deOtro.canal);
    if (deOtro != null && quien != null && _rng.nextInt(100) < 60) {
      final String texto =
          fraseDeBanco(variador, kBancoVideos, kBancoVideosHuecos, 'x.${quien.id}.video', [deOtro.titulo]);
      if (texto.isNotEmpty) {
        _addPost(author: quien.nombreX, handle: quien.handleX, content: texto, seguidoresAutor: quien.seguidoresX);
      }
    }
    // Su columna: casi seguro si ha pasado algo gordo; si no, de vez en cuando.
    final TemaDeVideo? t = mes.temaFuerte;
    if (t != null && _rng.nextInt(100) < (t.interes >= 0.3 ? 70 : 20)) _publicar(_columnaDeMmarc(t));
  }

  /// La columna de opinión de MMARC en la prensa.
  Noticia _columnaDeMmarc(TemaDeVideo t) {
    final Variador v = variador;
    String b(String clave, List<String> args) => fraseDeBanco(v, kBancoVideos, kBancoVideosHuecos, clave, args);
    final bool tuyo = t.tipo.startsWith('tu');
    // El protagonista, el que gana.
    final (String g, String p) = t.tipo == 'tuPelea' && !t.gana ? (t.b, t.a) : (t.a, t.b);
    final List<String> a = [tuyo ? t.a : g, tuyo ? t.b : p, t.liga];
    return Noticia(
      numero: ++contadorNoticias,
      medio: kIdMmarc,
      firma: 'MMARC',
      tipo: 'columna',
      importancia: t.interes >= 0.5 ? 3 : 2,
      quien: [g],
      antetitulo: 'OPINIÓN',
      titular: b(tuyo ? 'col.titular.tuyo' : 'col.titular.mundo', a),
      entradilla: b('col.abre', a),
      cuerpo: [b('col.medio', a), b('col.medio', a), b('col.cierre', a)].toSet().join('\n\n'),
      dia: _diaDelMes,
      mes: month,
      ano: year,
    );
  }

  void _breveDePrensa(String texto) {
    final String yo = currentFighter.name;
    _publicar(breve(texto, nuevoAzar(),
        numero: ++contadorNoticias,
        dia: _diaDelMes,
        mes: month,
        ano: year,
        prensa: pressRating,
        v: variador,
        quien: texto.contains(yo) ? [yo] : const []));
  }

  /// Noticias que el jugador aún no ha visto (el globo de la app Prensa).
  int get noticiasNuevas => noticias.where((n) => n.numero > ultimaNoticiaVista).length;

  void marcarPrensaVista() {
    if (noticias.isNotEmpty) ultimaNoticiaVista = noticias.first.numero;
  }

  /// Seguidores de la cuenta oficial de una liga: de unos miles en la AFL a
  /// millones en la UFA.
  int seguidoresDeLiga(League l) => (3000 * exp(l.prestige * 0.07)).round();

  void _addPost({required String author, required String handle,
      required String content, bool isPlayer = false, bool isHighlight = false,
      int? seguidoresAutor}) {
    author = NameOverrides.textoVisible(author);
    content = NameOverrides.textoVisible(content);
    // Una plantilla repetida seguida parece un fallo, no una noticia.
    if (socialFeed.take(6).any((p) => p.content == content)) return;
    final rng = nuevoAzar();
    // Los me gusta salen de quién publica: la cuenta oficial de la UFA no
    // tiene los de un aficionado, y tú tienes los que te dan tus seguidores.
    final int seguidores = isPlayer ? currentFighter.socialMediaFollowers : (seguidoresAutor ?? 150000);
    final int likes = meGustaDe(seguidores, rng.nextInt(1 << 20), viral: isHighlight);
    socialFeed.insert(0, SocialPost(
      author: author,
      handle: handle,
      content: content,
      timeLabel: 'ahora',
      likes: likes,
      retweets: (likes * (0.04 + rng.nextDouble() * 0.12)).round(),
      isPlayer: isPlayer,
      isHighlight: isHighlight,
      createdAtAdvance: currentAbsWeek,
    ));
    if (socialFeed.length > 40) socialFeed.removeLast();
  }

  // Post manual del jugador (desde la UI)
  void playerPost(String content) {
    _addPost(author: currentFighter.name, handle: tuArroba,
        content: content, isPlayer: true);
    currentFighter.gainFollowers(nuevoAzar().nextInt(500) + 50);
  }

  /// Lo que se dice de ti en las redes cuando no ha pasado nada en concreto:
  /// el periodista de las exclusivas, el pódcast, el analista, la cuenta de
  /// datos, el crítico y los aficionados. Cada uno con lo que sabe de verdad
  /// de tu momento: récord, puesto, liga, racha y próxima pelea. Todas las
  /// cuentas son inventadas (antes salían ESPN, Ariel Helwani o Joe Rogan).
  void _generateNpcPosts() {
    final rng = nuevoAzar();
    final f = currentFighter;
    final String yo = f.name;
    final League? liga = currentLeague;
    final String record = '${f.wins}-${f.losses}${f.draws > 0 ? '-${f.draws}' : ''}';
    final String? rival = scheduledFight?.opponent.name;
    final bool campeon = f.rank == 0 && liga != null && ligaTieneTitulo(liga);
    final bool rankeado = liga != null && f.rank >= 1 && f.rank <= 15;
    final String dondeEsta = liga == null
        ? 'sin contrato'
        : campeon
            ? 'campeón de ${liga.name}'
            : rankeado
                ? 'número ${f.rank} de ${liga.name}'
                : 'en ${liga.name}';
    final Medio datos = medioDe('datos');
    final Medio critico = medioDe('golpebajo');
    final String fan = kAficionados[rng.nextInt(kAficionados.length)];
    final String fanHandle = '@${fan.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '')}${rng.nextInt(90) + 10}';
    final List<(String, String, int, String)> opciones = [
      if (rival != null) ...[
        (kInsider.nombre, kInsider.handle, kInsider.seguidores,
            'Me confirman en el entorno de $yo que el campamento para $rival va según lo previsto. Nada de sustos esta vez.'),
        (kAnalista.nombre, kAnalista.handle, kAnalista.seguidores,
            'Hilo: por qué $yo contra $rival es más igualada de lo que dicen los expertos. 1/7'),
        (kPodcast.nombre, kPodcast.handle, kPodcast.seguidores,
            'Claves de la pelea de $yo contra $rival. Hoy previa en el canal, y hay mucho que contar.'),
        (fan, fanHandle, 200 + rng.nextInt(1800),
            'Ya tengo la entrada para ver a $yo contra $rival. Que nadie me diga que no va a ser una guerra.'),
      ],
      (datos.nombre, datos.handle, datos.seguidores,
          '$yo: $record como profesional, ${f.kos} por KO y ${f.subs} por sumisión. Ahora mismo, $dondeEsta.'),
      if (f.winStreak >= 3)
        (datos.nombre, datos.handle, datos.seguidores,
            '${f.winStreak} victorias seguidas para $yo. Pocos llevan una racha así ahora mismo en su peso.'),
      if (campeon) ...[
        (kInsider.nombre, kInsider.handle, kInsider.seguidores,
            'En ${liga.name} ya piensan en el siguiente aspirante para $yo. Hay dos nombres sobre la mesa.'),
        (critico.nombre, critico.handle, critico.seguidores,
            'Opinión: $yo es campeón, sí, pero un cinturón se demuestra defendiéndolo.'),
      ] else if (rankeado) ...[
        (kAnalista.nombre, kAnalista.handle, kAnalista.seguidores,
            '¿Está $yo a dos victorias de pelear por el título de ${liga.name}? Mis números dicen que sí.'),
        (critico.nombre, critico.handle, critico.seguidores,
            'A $yo le sobra corazón y le falta un plan B. Contra el top 5 eso se paga.'),
      ] else if (liga != null) ...[
        (kInsider.nombre, kInsider.handle, kInsider.seguidores,
            'Ojo a $yo: en ${liga.name} le tienen apuntado para un cartel más grande si sigue ganando.'),
        (fan, fanHandle, 150 + rng.nextInt(1200),
            'Llevo tiempo siguiendo a $yo y cada pelea está mejor. Acordaos de este nombre.'),
      ] else
        (fan, fanHandle, 100 + rng.nextInt(900),
            '¿Alguien sabe cuándo vuelve a pelear $yo? Le echo de menos en los carteles.'),
      if (f.socialMediaFollowers >= 100000 && liga?.acronym == 'UFA')
        (kPresidenteUfa.nombre, kPresidenteUfa.handle, kPresidenteUfa.seguidores,
            '$yo es de los que venden entradas. Así se construye una estrella.'),
    ];
    final pick = opciones[rng.nextInt(opciones.length)];
    _addPost(author: pick.$1, handle: pick.$2, content: pick.$4, seguidoresAutor: pick.$3);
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
        final int nuevos = currentFighter.gainFollowers(50000);
        _addSocialNews("¡${currentFighter.name} cumplió su palabra! Las redes explotan con su victoria. +${cifraCorta(nuevos)} seguidores.");
      } else {
        currentFighter.morale   = (currentFighter.morale - 25).clamp(0, 100);
        currentFighter.charisma = (currentFighter.charisma - 5).clamp(1, 100);
        currentFighter.socialMediaFollowers = (currentFighter.socialMediaFollowers * 0.95).round();
        _addSocialNews("El trash talk de ${currentFighter.name} vuelve como un boomerang. Pierde credibilidad y seguidores.");
      }
    } else if (currentFighter.wasRespectfulPending) {
      if (playerWon) {
        currentFighter.charisma = (currentFighter.charisma + 3).clamp(1, 100);
        final int nuevos = currentFighter.gainFollowers(15000);
        _addSocialNews("Victoria con clase de ${currentFighter.name}. Los patrocinadores se interesan. +${cifraCorta(nuevos)} seguidores.");
      } else {
        currentFighter.morale = (currentFighter.morale - 10).clamp(0, 100);
        final int nuevos = currentFighter.gainFollowers(5000);
        _addSocialNews("${currentFighter.name} pierde, pero lo hace con dignidad. Respeto ganado. +${cifraCorta(nuevos)} seguidores.");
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
      // Tu puesto es tuyo. Al cargar, la plantilla se monta sin ti y los de
      // detrás cierran tu hueco: empatabais, ganaba la calidad y cada vez que
      // abrías la partida podías perder un puesto (22-12-2026).
      if (ka <= 15 && identical(a, currentFighter)) return -1;
      if (ka <= 15 && identical(b, currentFighter)) return 1;
      return _rankQuality(b).compareTo(_rankQuality(a));
    });

    champ?.rank = 0;
    for (int i = 0; i < resto.length; i++) {
      resto[i].rank = i < 15 ? i + 1 : 99;
    }
  }

  List<Fighter> getLeagueRanking(League league) {
    if (league.acronym == 'DWC' || league.acronym == 'IMAF') return [];
    // Una promotora cerrada (lib/mercado.dart) no tiene ranking: si se pidiera,
    // se rellenaría con inventados.
    if (!ligaActiva(league)) return [];

    // En la AFL, la liga de debut, el ranking se gana igual que en las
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
    // El cinturón vacante con el que empieza el mundo se gana peleando.
    if (tituloVacanteDeSalidaPendiente(league.acronym, currentFighter.weightClass) &&
        !roster.any((f) => f.rank == 0)) {
      return null;
    }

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
      // Quien acaba de perder el cinturón no lo recupera sin pelear: lo hereda
      // el mejor situado que no lo perdió en el último año.
      if (clasificados.isNotEmpty) {
        nuevo = clasificados.where((f) => !perdioPorElTituloHacePoco(f, year, month)).firstOrNull ?? clasificados.first;
      }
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

  /// La Contender Series y el torneo amateur no reparten cinturón. La AFL sí:
  /// la real corona campeones en cada peso.
  static bool ligaTieneTitulo(League l) =>
      !const {'DWC', 'IMAF'}.contains(l.acronym);

  /// ¿Se juega un cinturón en esta pelea?
  bool esPeleaPorTitulo(Fighter rival) {
    final liga = _ligaDelJugador;
    if (liga == null || !ligaTieneTitulo(liga)) return false;
    // Una pelea de una noche en otro peso, o a peso pactado, no es por ningún
    // cinturón.
    if (peleaEnOtroPeso || (scheduledFight?.kilosPactados ?? 0) > 0) return false;
    if (scheduledFight?.superpelea == true || scheduledFight?.reality == true || scheduledFight?.boxeo == true ||
        scheduledFight?.nacional == true) {
      return false;
    }
    return rival.rank == 0 || currentFighter.rank == 0;
  }

  /// Los títulos y los combates estelares son a cinco asaltos. `maxRounds` no se
  /// asignaba nunca: hasta el cinturón se decidía a tres y no podía existir un
  /// 50-45.
  int asaltosDe(Fighter rival) {
    final League? liga = _ligaDelJugador;
    if (scheduledFight?.reality == true) return asaltosDelReality;
    if (!isProfessional || liga == null || scheduledFight?.isKotsFight == true) return 3;
    if (esPeleaPorTitulo(rival)) return 5;
    if (scheduledFight?.superpelea == true) return 5;
    // Combate estelar a cinco solo en las ligas que ya tienen cartelera de
    // verdad: en la de entrada, a cinco va únicamente el cinturón.
    final bool estelar = ligaTieneTitulo(liga) && liga.prestige >= 10 &&
        currentFighter.rank <= 5 && rival.rank <= 5;
    return estelar ? 5 : 3;
  }

  /// Deja vacante cualquier título que tuviera el jugador. Al firmar por otra
  /// promotora, o sin renovar, el cinturón se queda en la liga.
  void _soltarCoronas() {
    // Con otra liga, los puestos que conservabas en otras categorías se van.
    rangosEnOtrosPesos.clear();
    caducaRangoEnOtroPeso.clear();
    vaPorElDobleCinturon = false;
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
    if (acronym == 'DWC' || acronym == 'IMAF') {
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

    // En los demás, el registro obedece a quien lleva la corona. Antes se miraba
    // la plantilla de tu peso y se apuntaba a su campeón en el otro.
    if (!leagueChampions.containsKey(key)) {
      final Fighter? champ = _campeonNpcEn(league, weightClass);
      if (champ == null || champ.rank != 0) return null;
      _nuevoCampeon(key, LeagueChampion(
        acronym, weightClass, champ.name,
        monthWon: month, yearWon: year,
      ));
    }
    return leagueChampions[key];
  }

    /// Simula peleas de título NPC ~2 veces al año por liga
  // ── LOS CINTURONES DE LOS OTROS PESOS (lib/cinturones.dart) ──

  /// Cada mes, las peleas por el título de las categorías que no son la tuya
  /// (la tuya va semana a semana, en [_simulateNpcTitleFights]). En los
  /// negocios, sin peleador en activo, van todas.
  ///
  /// Antes solo se movía tu peso: los campeones de los demás se retiraban o se
  /// iban y nadie heredaba. A los veinte años quedaba uno entre siete
  /// categorías.
  void _mesDeLosCinturones({Random? rng}) {
    if (_globalFighters.isEmpty) return;
    final Random r = rng ?? _rng;
    final String? miPeso = isRetired ? null : currentFighter.weightClass;
    final Map<String, List<Fighter>> divisiones = clasificadosPorDivision(_globalFighters);
    // Los que solo pelean cuando tú (o su contrato) lo decides.
    final Set<String> apartados = {
      currentFighter.name,
      ..._comprometidos,
      if (currentOffer != null) currentOffer!.opponent.name,
      if (entrenando) ...companeros,
      ...?_agencia?.representados.keys,
      // Quien está en una oferta sin contestar llega a ella como se anunció.
      for (final o in _agencia?.ofertas ?? const <OfertaDePelea>[]) o.rival,
    };
    bool libre(Fighter f) => !apartados.contains(f.name);
    for (final League liga in availableLeagues) {
      if (!ligaTieneTitulo(liga) || !ligaActiva(liga)) continue;
      for (final String peso in weightClassesEs.keys) {
        if (peso == miPeso) continue;
        final String clave = '${liga.acronym}_$peso';
        // Un cinturón tuyo de otra categoría espera a que lo defiendas tú, y
        // el vacante de salida tiene su fecha.
        if (leagueChampions[clave]?.fighterName == currentFighter.name) continue;
        if (tituloVacanteDeSalidaPendiente(liga.acronym, peso)) continue;
        final List<Fighter> gente = divisiones['${liga.acronym}|$peso'] ?? const [];
        _ponerDeAcuerdoElCinturon(liga, peso, gente);
        final PeleaPorElTitulo? p = tituloDelMes(gente,
            ano: year, mes: month, rng: r, libre: libre, mesesVacante: _mesesVacante(clave));
        if (p != null) _resolverTituloDelMundo(liga, peso, gente, p, r);
      }
    }
  }

  /// Cuánto hace que se quedó sin campeón (0 si lo tiene o si no se sabe).
  int _mesesVacante(String clave) {
    final Reinado? ultimo = historiaTitulos[clave]?.lastOrNull;
    if (leagueChampions.containsKey(clave) || ultimo == null || ultimo.vigente) return 0;
    return max(0, mesAbsoluto(year, month) - mesAbsoluto(ultimo.hastaAno, ultimo.hastaMes));
  }

  /// El registro y quien lleva la corona, de acuerdo: si el campeón se retiró o
  /// se fue, su reinado se cierra y el cinturón queda vacante.
  void _ponerDeAcuerdoElCinturon(League liga, String peso, List<Fighter> gente) {
    final String clave = '${liga.acronym}_$peso';
    final LeagueChampion? registrado = leagueChampions[clave];
    final List<Fighter> coronas = [for (final f in gente) if (f.rank == 0) f];
    if (coronas.isEmpty) {
      if (registrado == null) return;
      final List<Reinado>? lista = historiaTitulos[clave];
      if (lista != null && lista.isNotEmpty && lista.last.vigente) _cerrarReinado(lista.last, registrado.defenses);
      leagueChampions.remove(clave);
      return;
    }
    final Fighter campeon = coronas.where((f) => f.name == registrado?.fighterName).firstOrNull ?? coronas.first;
    // Dos coronas en una división: la segunda pasa a primer contendiente.
    for (final f in coronas) {
      if (!identical(f, campeon)) f.rank = 1;
    }
    if (registrado?.fighterName != campeon.name) {
      _nuevoCampeon(clave, LeagueChampion(liga.acronym, peso, campeon.name, monthWon: month, yearWon: year));
    }
  }

  void _resolverTituloDelMundo(League liga, String peso, List<Fighter> gente, PeleaPorElTitulo p, Random r) {
    final String clave = '${liga.acronym}_$peso';
    final PeleaRapida pr = pelearRapido(p.a, p.b, r,
        asaltos: 5, ano: year, mes: month, extraA: p.defensa ? 0.8 : 0);
    final Fighter gana = pr.ganaA ? p.a : p.b;
    final Fighter pierde = pr.ganaA ? p.b : p.a;
    gana.wins++;
    pierde.losses++;
    // En los vídeos, solo los cinturones de las grandes: son siete categorías.
    _anotarPeleaNpc(gana, pierde, liga, r,
        titulo: true, metodo: pr.metodo, asalto: pr.asalto, enVideo: liga.prestige >= kPrestigioDeLosCinturones);
    final bool sigue = p.defensa && pr.ganaA;
    puestosTrasElTitulo(gente, gana, pierde, defensa: p.defensa);
    // La plantilla de ese peso, si estaba montada, ya no vale.
    _leagueRosters.remove(clave);
    if (sigue) {
      leagueChampions[clave]?.defenses++;
      return;
    }
    _nuevoCampeon(clave, LeagueChampion(liga.acronym, peso, gana.name, monthWon: month, yearWon: year));
    if (liga.acronym != 'UFA') return;
    _addSocialNews(p.defensa
        ? '${gana.name} gana a ${pierde.name} y es el nuevo campeón del ${_nombreCategoria(peso)} de ${liga.name}.'
        : '${gana.name} gana a ${pierde.name} y se queda con el cinturón vacante del ${_nombreCategoria(peso)} de '
            '${liga.name}.');
  }

  void _simulateNpcTitleFights() {
    final rng = nuevoAzar();
    for (final league in availableLeagues) {
      if (!ligaTieneTitulo(league) || !ligaActiva(league)) continue;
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
      // Ni el campeón que tiene fecha en la agenda de tu establo.
      if (_enLaAgenda(champion.fighterName)) continue;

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
      // El campeón defiende cuando está listo: una estrella, una vez al año
      // (`puedePelear`). Si no, el cinturón espera y se vuelve a mirar.
      if (champObj != null && !puedePelear(champObj, year, month)) {
        _weeksSinceLastTitleFight[key] = weeksSince + 1;
        continue;
      }
      // El aspirante, el mejor del top 5 que esté para pelear. Antes era
      // siempre el #1, y Topuria peleaba cuatro veces al año.
      // Aviso del jugador: Mor Dieng perdió tres veces seguidas por el título.
      // El que pierde ya no repite hasta pasado un año, y el aspirante viene de
      // ganar.
      bool valeDeAspirante(Fighter f, int hasta) =>
          f.name != champion.fighterName &&
          !_enLaAgenda(f.name) &&
          f.rank > 0 &&
          f.rank <= hasta &&
          !teAcabanDePerder.contains(f.name) &&
          puedePelear(f, year, month) &&
          !perdioPorElTituloHacePoco(f, year, month) &&
          (f.history.isEmpty || f.history.first.result == 'W');
      final List<Fighter> porPuesto = [...npcs]..sort((a, b) => a.rank.compareTo(b.rank));
      challObj = porPuesto.where((f) => valeDeAspirante(f, 5)).firstOrNull ??
          porPuesto.where((f) => valeDeAspirante(f, 10)).firstOrNull;
      if (challObj == null) {
        _weeksSinceLastTitleFight[key] = weeksSince + 1;
        continue;
      }

      // Gana quien es mejor, con algo de ventaja para el campeón (la experiencia
      // de los cinco asaltos). Antes era un 60% fijo para el campeón.
      final bool champWins = champObj != null
          ? rng.nextDouble() < probabilidadRapida(champObj, challObj, asaltos: 5, ano: year, mes: month, extraA: 0.8)
          : rng.nextInt(100) < 60;
      if (champObj != null) {
        _anotarPeleaNpc(champWins ? champObj : challObj, champWins ? challObj : champObj,
            league, rng, titulo: true);
      }
      if (champWins) {
        leagueChampions[key]!.defenses++;
        if (champObj != null) champObj.wins++;
        challObj.losses++;
        // El aspirante derrotado baja: como mucho, #3.
        if (challObj.rank >= 1 && challObj.rank < 3) _ponerEnPuesto(roster, challObj, 3);
        _addPost(
          author: '${league.name} Oficial',
          handle: '@${league.acronym.toLowerCase()}official',
          seguidoresAutor: seguidoresDeLiga(league),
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
          seguidoresAutor: seguidoresDeLiga(league),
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
        // Con el cinturón de su otra categoría: doble campeón.
        if (rangosEnOtrosPesos.containsValue(0)) {
          final String otro = rangosEnOtrosPesos.entries.firstWhere((e) => e.value == 0).key;
          _addSocialNews('¡DOBLE CAMPEÓN! ${currentFighter.name} lleva los cinturones de '
              '${_nombreCategoria(otro)} y de ${_nombreCategoria(currentFighter.weightClass)} de ${currentLeague!.name}.');
        }
      } 
      // SI GANAS A ALGUIEN MEJOR RANKEADO (Robo de puesto)
      else if (opponent.rank < currentFighter.rank && opponent.rank > 0 &&
          max(opponent.rank, _topeDeRecorrido) < currentFighter.rank) {
        // En la UFA, como mucho hasta donde te deja tu recorrido: con 4-1 no se
        // es el #3 por ganar al #3.
        final int tope = _topeDeRecorrido;
        int newRank = max(opponent.rank, tope);
        int oldRank = currentFighter.rank;
        final bool frenado = newRank > opponent.rank;

        // Tú, en tu puesto nuevo, y el que pierde, justo detrás de ti: nunca
        // por delante de quien le acaba de ganar. Con el freno del recorrido
        // de la UFA se quedaba arriba (el jugador: "he ganado al 2 del
        // ranking, me han puesto el 3 y él sigue el 2").
        _ponerDelanteDe(roster, newRank, opponent, oldRank);
        _addSocialNews(frenado
            ? "${currentFighter.name} vence a ${opponent.name} y sube al #$newRank. Para estar más arriba en la ${currentLeague!.name} le falta recorrido."
            : "¡Increíble! Tras vencer a ${opponent.name}, ${currentFighter.name} sube al puesto #$newRank.");
      }
      // SI ERES UNRANKED (99) y ganas
      else if (currentFighter.rank == 99) {
        int winsInLeague = currentFighter.history
            .where((r) => r.leagueName == currentLeague!.name && r.result == 'W')
            .length;
        // Solo entrar en ranking si el rival ya está rankeado
        if (opponent.rank >= 1 && opponent.rank <= 15) {
          int entryRank = max(opponent.rank.clamp(10, 15), _topeDeRecorrido);
          String news = "¡${currentFighter.name} vence a un rankeado y debuta en el top 15 (#$entryRank)!";
          if (winsInLeague >= 1 || creditoDeLlegada > 0) {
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
        } else if (currentLeague!.acronym == 'AFL' && winsInLeague >= 3) {
          // En la AFL, tres victorias bastan para entrar al final del top 15.
          for (final f in roster) {
            if (f.name != currentFighter.name && f.rank == 15) f.rank = 99;
          }
          currentFighter.rank = 15;
          _addSocialNews("${currentFighter.name} suma $winsInLeague victorias en ${currentLeague!.name} y entra en el top 15 (#15).");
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
        final int fights = 1 + nuevoAzar().nextInt(3); // 1-3 peleas iniciales en UFC
        final int purse = (ufa.basePurse * 0.6).toInt(); // Contrato de novato
        currentLeagueOffer = LeagueOffer(ufa, fights, purse);
        _addSocialNews('🏆 ¡CONTRATO CON LA UFA! El presidente de la promotora, en persona: "Quiero a ${currentFighter.name} en la UFA." '
            'Oferta: $fights pelea(s) en la UFA.');
        _addPost(
          author: 'Oficina de la UFA', handle: '@ufa_oficial',
          seguidoresAutor: seguidoresDeLiga(ufa),
          content: '${currentFighter.name} acaba de ganarse un contrato con la UFA. '
              'Eso es lo que hace la DWC. ¡Bienvenido! #DWC #UFA',
          isHighlight: true,
        );
      }
    } else {
      opponent.wins++; // Actualizar record real del rival
      // Lógica de derrota
      if (currentFighter.rank == 0) {
        // PIERDES EL TÍTULO si eres campeón. Un campeón dominante (tres
        // defensas o más) o un doble campeón tiene la revancha inmediata, como
        // en la UFC con los reinados largos. Aviso del jugador: "si soy doble
        // campeón o campeón con muchas defensas, si me quitan el cinturón es
        // normal que me den la revancha automática".
        final int defensas = leagueChampions[key]?.fighterName == currentFighter.name
            ? (leagueChampions[key]?.defenses ?? 0)
            : 0;
        final bool dobleCampeon = rangosEnOtrosPesos.containsValue(0);
        final bool merecesRevancha = defensas >= 3 || dobleCampeon;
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
        if (merecesRevancha) {
          revanchaPorElTitulo = opponent.name;
          _addSocialNews('${currentLeague!.name} concede la revancha inmediata: ${currentFighter.name} '
              '${dobleCampeon ? 'era doble campeón' : 'defendió el cinturón $defensas veces'} y '
              'volverá a pelear por el título contra ${opponent.name}.');
        } else {
          _addSocialNews("Derrota para ${currentFighter.name}. Los fans esperan su reacción.");
        }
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
    final rng = nuevoAzar();
    final List<int> durations = [12, 18, 24, 36];
    final months = durations[rng.nextInt(durations.length)];
    
    // Añadir al pool de contratos activos, con su letra pequeña.
    activeSponsors.add(ActiveSponsorContract(s, months, months, month, year,
        clausulas: clausulasPara(s, rng, entrenando: entrenando).$1));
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
    final rng = nuevoAzar();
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
    _obligacionesDeMarcas();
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
      Random rng = nuevoAzar();
      int weeksAhead = 6 + rng.nextInt(5);
      int tWeek = week; int tMonth = month; int tYear = year;
      for (int i = 0; i < weeksAhead; i++) {
        tWeek++;
        if (tWeek > 15) { tWeek = 1; tMonth++; if (tMonth > 12) { tMonth = 1; tYear++; } }
      }
      currentOffer = FightOffer(target, tWeek, tMonth, tYear, currentContractPurse,
          sede: _sedeNueva(currentLeague!, rng));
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

    final bool ligaNueva = currentLeague?.acronym != targetLeague.acronym;
    if (ligaNueva) {
      _soltarCoronas();
      currentFighter.rank = 99;
    }
    currentLeague = targetLeague;
    if (ligaNueva) _ponerCreditoDeLlegada(targetLeague);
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
      currentFighter.rank = 1 + nuevoAzar().nextInt(2) + 1; // #2 o #3 // #2 o #3
      _addSocialNews('${currentFighter.name} entra en ${targetLeague.name} como contendiente top. El título no está lejos.');
    } else if (repOvershoot >= 10 && leaguePrestige < 90) {
      // Entra en el top 5
      currentFighter.rank = 2 + nuevoAzar().nextInt(3) + 1; // #3-#5 // #3-#5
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
    victoriasEnElContrato = 0;
    alarguesPorCinturon = 0;
    anticipadoOfrecido = false;
    contrato = aperturaDeContrato(
      liga: targetLeague.acronym,
      prestigio: targetLeague.prestige,
      peleas: fightsLeftOnContract,
      total: currentContractPurse,
      tieneTitulo: ligaTieneTitulo(targetLeague),
    );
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
    int segundoFinal = 0,
    bool sobreLaBocina = false,
    int golpesDados = 0,
    int golpesRecibidos = 0,
    int segundosDePelea = 0,
    double? saludCabeza,
    EstadisticasPelea? estadisticas,
  }) {
    final player = currentFighter;
    // Para la comisión: lo que le quedaba de cabeza y si ya le habían dormido
    // en el último año (antes de que esta pelea entre en el historial).
    final double cabeza = saludCabeza ?? player.currentHeadHealth;
    final ScheduledFight? peleaDeHoy = scheduledFight;
    final double pronostico = probabilidadContra(opponent);
    final bool koReciente = player.history.take(4).any((r) =>
        r.result == 'L' && isKoMethod(r.method) && (year * 12 + month) - (r.ano * 12 + r.mes) <= 12);
    // Para la crónica: dónde estabas antes y cuántos te seguían.
    final int puestoAntes = player.rank;
    final int seguidoresAntes = player.socialMediaFollowers;
    final bool sorpresa = opponent.mediaGeneral >= player.mediaGeneral + 5 ||
        (opponent.rank <= 5 && (player.rank > 15));
    // Para los huevos de Pascua, antes de que la pelea entre en el historial.
    final bool leHabiaGanado =
        player.history.any((r) => r.opponentName == opponent.name && r.result == 'L');
    final bool enSuCumple = month == cumpleMes && (week - cumpleSemana).abs() <= 2;
    // Quien no dio el peso en una pelea por el título no puede ganarlo.
    final String? sinTitulo = pesaje?.sinTitulo;
    // La mitad es por pelear y la otra mitad por ganar, como en casi todas las
    // promotoras. Antes se cobraba entera pasara lo que pasara.
    final bool cobraEntera = playerWon && !isDraw && winMethod != 'NC';
    // Ahora cada contrato dice cuánto es por pelear (ver `Contrato.parteFija`).
    final double fija = contrato?.parteFija ?? 0.5;
    apuntar('Bolsas', cobraEntera ? finalPurse : (finalPurse * fija).round());
    // La subida pactada tras cada victoria (el 12/12 que pasa a 14/14).
    final Contrato? pactado = contrato;
    if (cobraEntera && pactado != null && pactado.escalada > 0) {
      final double k = 1 + pactado.escalada / 100;
      currentContractPurse = (currentContractPurse * k).round();
      pactado
        ..bolsa = redondearDinero(pactado.bolsa * k)
        ..bonus = redondearDinero(pactado.bonus * k);
      _bolsaAlTecho();
    }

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
        // Los puntos de PPV del contrato: sin ellos no hay parte (un
        // contrato de antes de la mesa cobra como antes, con uno).
        final int puntos = (contrato?.ppv ?? 1).clamp(0, 3);
        if (puntos > 0) {
          ppvBonus = ((50000 + nuevoAzar().nextInt(150000)) * const [0.0, 1.0, 1.6, 2.4][puntos]).round();
        }
      }
      if (ppvBonus > 0) {
        apuntar('Bonos', ppvBonus);
        addSocialNews('💰 PPV Share: +\$$ppvBonus. '
            '${player.name} es parte del evento más visto del mes.');
      }
    }

    // Lo de una noche grande no llega entero.
    final int impuesto = impuestoDeEstrella(
        (cobraEntera ? finalPurse : (finalPurse * fija).round()) + ppvBonus + dineroBono);
    if (impuesto > 0) apuntar('Impuestos', -impuesto);

    _cobrosDelContrato(opponent);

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
      victoriasEnElContrato++;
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
          stats: estadisticas,
          segundos: segundosDePelea,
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
    if (peleaEnOtroPeso || peleaDeHoy?.superpelea == true || peleaDeHoy?.granPrix == true) {
      // Una pelea de una noche en otro peso no mueve el ranking de ninguna de
      // las dos categorías. El récord del rival, sí. Tampoco las del torneo:
      // van aparte (el jugador: "los torneos no deben subirte en el ranking").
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
    if (peleaDeHoy != null && peleaDeHoy.pocoAviso && !sinResultado) _trasPocoAviso(playerWon && !isDraw, opponent);
    if (!sinResultado && !isDraw) _trasElPronostico(pronostico, gano: playerWon, rival: opponent);
    if (!sinResultado) {
      _trasPeleaDelPupilo(gano: playerWon && !isDraw, empate: isDraw, metodo: winMethod, titulo: isTitleFight);
    }
    if (peleaDeHoy != null && peleaDeHoy.granPrix && !sinResultado) {
      _resultadoGrandPrix(gano: playerWon && !isDraw, rival: opponent);
    }
    if (peleaDeHoy != null && peleaDeHoy.superpelea && !sinResultado) {
      _trasSuperpelea(peleaDeHoy, gano: playerWon && !isDraw, empate: isDraw);
    }
    if (!sinResultado && !isDraw) {
      // La cabeza: una derrota dura deja dudas; ganar las quita.
      player.dudas = playerWon
          ? dudasTrasGanar(player.dudas)
          : (player.dudas +
                  dudasPorDerrota(winMethod, saludCabeza: cabeza, rachaDerrotas: currentLoseStreak))
              .clamp(0, 100);
    }

    if (!isDraw) {
      final bool isRivalFight = rivals.contains(opponent.name);
      updatePressRating(playerWon, winMethod,
          isTitleFight: isTitleFight, isRival: isRivalFight);
      if (isRivalFight) recordRivalryFight(opponent);
    }
    if (!isDraw && !sinResultado) {
      _seguidoresTrasPelea(
          gana: playerWon, finalizacion: isFinishMethod(winMethod), titulo: isTitleFight && playerWon);
    }

    _huevosDeLaPelea(
      rival: opponent,
      gana: playerWon && !isDraw && !sinResultado,
      metodo: winMethod,
      asalto: round,
      segundoFinal: segundoFinal,
      sobreLaBocina: sobreLaBocina,
      leHabiaGanado: leHabiaGanado,
      enSuCumple: enSuCumple && !isDraw && !sinResultado,
    );
    this.golpesDados += golpesDados;
    this.golpesRecibidos += golpesRecibidos;
    segundosEnLaJaula += segundosDePelea;

    checkAchievements();

    // La crónica de la pelea, con lo que ha cambiado de verdad.
    if (!sinResultado) {
      final Fighter rivalHoy = delMundo(opponent.name) ?? opponent;
      _publicar(cronicaDePelea(
        DatosPelea(
          yo: player.name,
          rival: opponent.name,
          gana: playerWon && !isDraw,
          empate: isDraw,
          metodo: winMethod,
          asalto: round,
          segundo: segundoFinal,
          liga: currentLeague?.name ?? 'el circuito',
          prestigio: currentLeague?.prestige ?? 0,
          porTitulo: isTitleFight,
          puestoAntes: puestoAntes,
          puestoDespues: player.rank,
          recordYo: _recordDe(player),
          recordRival: _recordDe(rivalHoy),
          racha: player.winStreak,
          sorpresa: sorpresa,
          bono: bono,
          seguidoresGanados: player.socialMediaFollowers - seguidoresAntes,
          polemica: decisionPolemica,
        ),
        nuevoAzar(),
        numero: ++contadorNoticias,
        dia: _diaDelMes,
        mes: month,
        ano: year, v: variador,
      ));
      if (!isDraw && currentLeague != null && isProfessional) {
        final League l = currentLeague!;
        _temaDeVideo(TemaDeVideo(
          tipo: 'tuPelea',
          a: player.name,
          b: opponent.name,
          liga: l.siglas,
          metodo: winMethod,
          gana: playerWon,
          titulo: isTitleFight,
          defensa: isTitleFight && playerWon && puestoAntes == 0,
          sorpresa: sorpresa,
          polemica: decisionPolemica,
          interes: interesDeSeguidores(player.socialMediaFollowers, l.prestige) * (isTitleFight ? 1.5 : 1) +
              (sorpresa ? 0.08 : 0),
          dia: diaAbsoluto,
        ));
      }
    }

    // La comisión: la suspensión médica.
    String? suspension;
    if (!sinResultado) {
      final Suspension? s = suspensionTrasPelea(
        perdio: !playerWon && !isDraw,
        metodo: winMethod,
        saludCabeza: cabeza,
        koReciente: koReciente,
      );
      if (s != null) suspension = _suspender(s);
    }
    // La ropa de las grandes: la promotora paga por vestirte.
    if (!sinResultado) _pagoDeLaRopa();

    scheduledFight = null;
    weeksSinceLastFight = 0;
    advanceWeek();
    // Lo que escondías y el idioma de allí (lib/realismo.dart).
    _trasPelearTocado(nuevoAzar());
    if (!sinResultado) _idiomaTrasLaPelea(peleaDeHoy, seguidoresAntes);
    _publicarCaida();
    if (!sinResultado) _actualizarP4P();

    if (fightsLeftOnContract == 0) {
      evaluateContractRenewal(originalContractSize);
    } else {
      _quizaContratoAnticipado();
    }

    // Deshacer el corte de peso: sus efectos eran SOLO para este combate.
    clearWeightCutEffects();
    // Segundo peso fallado: la promotora te sube de categoría.
    if (subidaObligada) _subirPorPeso();
    // Quinto peso fallado con la promotora: después de pelear, rescinde.
    if (rescisionPendiente) _rescindirPorPeso();

    // Huevos de Pascua de la derrota. Rocky no se hunde: la moral no baja de
    // 50. Y a la quinta seguida suena una trompeta.
    if (!playerWon && !isDraw && !sinResultado) {
      if (apodo == Apodo.rocky && player.morale < 50) player.morale = 50;
      if (currentLoseStreak == 5 && pendingEvent == null && !isRetired) pendingEvent = _eventoMontaje();
    }

    _imagenTrasLaPelea();

    return FightSettlement(
      ppvBonus: ppvBonus,
      perkUnlocked: perkUnlocked,
      breakthroughNotice: breakthroughNotice,
      dineroBono: dineroBono,
      suspension: suspension,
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
    final int semanas = 6 + nuevoAzar().nextInt(5);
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
    currentOffer = FightOffer(rival, tWeek, tMonth, tYear, currentContractPurse, sede: _sedeNueva(liga, nuevoAzar()));
    _addSocialNews('${currentFighter.name} pide la revancha a $nombre. La promotora se pone a ello.');
    return 'La promotora acepta. Recibirás la oferta formal contra $nombre.';
  }

  /// Monta la gala del año que termina. Solo la hay si estás nominado: si no, el
  /// año se cierra con una noticia.
  void _prepararGala(int ano) {
    final f = currentFighter;
    if (!isProfessional || f.history.isEmpty) return;
    final List<FightRecord> delAno = f.history.where((r) => r.ano == ano).toList();
    final rng = nuevoAzar();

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
        author: medioDe('ultimahora').nombre,
        handle: medioDe('ultimahora').handle,
        seguidoresAutor: medioDe('ultimahora').seguidores,
        content: 'Tarjetas polémicas: casi toda la prensa vio ganar a ${rival.name}, '
            'pero los jueces se la dan a ${f.name}. Ya se pide la revancha.',
      );
    } else {
      pressRating = (pressRating + 3).clamp(0, 100);
      f.gainFollowers(12000);
      _addPost(
        author: medioDe('ultimahora').nombre,
        handle: medioDe('ultimahora').handle,
        seguidoresAutor: medioDe('ultimahora').seguidores,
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
    if (m.contains('CORTES') || m.contains('TOALLA') || m.contains('LESIÓN')) return;
    if (isKoMethod(metodo)) {
      currentFighter.takePermanentDamage(1, alivio: alivioDelDanoActual);
    } else if (m.contains('SUB')) {
      currentFighter.takePermanentDamage(2, alivio: alivioDelDanoActual);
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

  /// Sigues: la cláusula alarga el contrato una pelea, con la bolsa un 10% más.
  String aceptarClausulaDeCampeon() {
    final League? liga = currentLeague;
    if (!clausulaPendiente || liga == null) return '';
    clausulaPendiente = false;
    final String leagueName = liga.name;
    alarguesPorCinturon++;
    fightsLeftOnContract = 1;
    contractSize += 1;
    contrato?.peleas += 1;
    // Alargar al campeón con las condiciones de antes no se sostiene: la
    // promotora le sube la bolsa para que no proteste.
    currentContractPurse = ((currentContractPurse * 1.1) / 50).round() * 50;
    _bolsaAlTecho();
    final String quedan = alarguesPorCinturon >= kAlarguesPorCinturon
        ? 'Es la última vez: al acabar esta pelea toca sentarse a negociar.'
        : 'Puede volver a pasar una vez más; luego toca negociar.';
    _addSocialNews('Cláusula de campeón: ${currentFighter.name} sigue en $leagueName una pelea más.');
    avisosDeTemporada.add('Cláusula de campeón: $leagueName alarga tu contrato una pelea y te sube la bolsa '
        'a ${cifraCorta(currentContractPurse)}. $quedan');
    return 'Sigues en $leagueName una pelea más, con la bolsa a \$${cifraCorta(currentContractPurse)}. $quedan';
  }

  /// Te vas: renuncias al cinturón (queda vacante y lo hereda el aspirante) y
  /// el contrato acaba como cualquier otro: te ofrecerán renovar, y puedes
  /// decir que no y buscar otra promotora.
  String dejarElCinturonEIrte() {
    final League? liga = currentLeague;
    if (!clausulaPendiente || liga == null) return '';
    clausulaPendiente = false;
    final f = currentFighter;
    _soltarCoronas();
    f.rank = 1;
    _dejarVacanteEnPeso(liga, f.weightClass, '${f.name} renuncia al cinturón de ${liga.name} para no quedarse atado.');
    getLeagueRanking(liga);
    promoterSatisfaction = (promoterSatisfaction - 15).clamp(0, 100);
    _hito(TipoHito.otro, 'Dejas el cinturón de ${liga.name}', detalle: 'Para no quedarte atado por la cláusula.');
    _saltarClausula = true;
    try {
      evaluateContractRenewal(tamanoParaRenovar);
    } finally {
      _saltarClausula = false;
    }
    return 'Dejas el cinturón vacante. Tu contrato con ${liga.name} acaba: puedes renovar o buscar otra promotora.';
  }

  void evaluateContractRenewal(int originalSize) {
    if (currentLeague == null) return;

    final String acronym    = currentLeague!.acronym;
    final String leagueName = currentLeague!.name;

    // ── DWCS: NUNCA hay renovación automática ────────────────────────────────
    // Si ganaste → UFC te fichará (se maneja en checkAndUpdateChampion / home_screen)
    // Si perdiste → quedas libre; podrás intentarlo en otra liga y volver
    if (acronym == 'DWC') {
      _dwcsCompleted = true;
      _apuntarTuContender(leagueName);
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
          "Vuelve a tu liga y encadena otra racha: la Contender puede volver a llamarte."
        );
      }
      return;
    }

    // ── Cláusula de campeón: con el cinturón no se acaba el contrato ────────
    // Como en la UFC: si lo terminas siendo campeón, la promotora puede
    // alargarlo (una pelea más cada vez, como mucho dos). No se alarga sola:
    // decides tú si sigues o dejas el cinturón vacante para irte.
    if ((contrato?.campeon ?? -1) == 1 &&
        currentFighter.rank == 0 &&
        ligaTieneTitulo(currentLeague!) &&
        alarguesPorCinturon < kAlarguesPorCinturon &&
        !_saltarClausula) {
      clausulaPendiente = true;
      tamanoParaRenovar = originalSize;
      _mensaje(agentContract != null ? currentAgent.name : kTuEntrenador,
          '$leagueName quiere ejercer la cláusula de campeón: una pelea más, con subida. Si no quieres seguir atado, '
          'la salida es dejar el cinturón vacante.');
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

    final rng = nuevoAzar();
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
    final rng = nuevoAzar();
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
    if (rng.nextDouble() * 100 < _sessionInjuryRisk(base) * opciones.factorLesiones) {
      baja = _sortearBaja(rng);
      _quizaCronificar(baja, rng);
    } else {
      baja = _tirarRecaida(rng);
      titulo = 'RECAÍDA';
    }
    if (baja == 0) return null;

    // A nada de la pelea, una lesión corta se puede esconder: tú decides.
    if (scheduledFight != null && weeksUntilFight() <= max(injuredWeeks, baja) && _sePuedeEsconder(baja)) {
      if (!(contrato?.seguro ?? false)) apuntar('Médico', -baja * 2 * costeDiaDeLesion);
      lesionPorDecidir = baja;
      pendingEvent = eventoDeLesionOculta();
      advanceWeek();
      return '$titulo: ${baja * 2} días de baja, a nada de tu pelea. Nadie más lo sabe todavía.';
    }

    if (injuredWeeks < baja) injuredWeeks = baja;
    final int dias = baja * 2;
    // Sin seguro, el fisio y el médico los pagas tú.
    if (!(contrato?.seguro ?? false)) apuntar('Médico', -dias * costeDiaDeLesion);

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
    final double prep = _conMetodo(MetodoEntrenador.preparacionFisica) ? 0.8 : 1.0;
    return (base * resMod * fatMod * cronMod * prep).clamp(0.0, 15.0);
  }

  /// Riesgo base de cada actividad, calibrado para 1-2 lesiones al año con
  /// una rutina sensata (eran 9-12). El sparring escala con la calidad del
  /// compañero: un campeón mundial te machaca de verdad.
  static const double kInjuryRiskTraining = 0.7;
  static const double kInjuryRiskCamp     = 0.85;
  double _sparringInjuryBase(int qualityLevel) => 0.8 + qualityLevel * 0.4;

  /// Lo que multiplica tu gimnasio cada sesión: 1★ = 1,16 · 5★ = 1,80.
  double get _multiplicadorDelGimnasio => multiplicadorDelGimnasio;

  /// Para enseñarlo: lo que rinde el gimnasio para todo el establo.
  double get multiplicadorDelGimnasio =>
      1.0 + (playerGym != null ? playerGym!.effectiveQualityMultiplier : (currentGym?.qualityMultiplier ?? 1)) * 0.16;

  int _subSkillImproveChance(int currentValue, {String? clave}) {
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
    // La curva es la misma para el establo (lib/establo.dart).
    final double curve = curvaDeMejora(currentValue);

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

    // La jaula de casa: se entrena también fuera del gimnasio (lib/patrimonio.dart).
    if (patrimonio.extras.contains(ExtraDeCasa.jaula)) rawChance *= kBonoDeLaJaula;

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
    // Huevo de Pascua: en pleno montaje de entrenamiento, todo rinde el doble.
    if (avancesDeMontaje > 0) rawChance *= 2;
    // Lo que mejor sabes enseñar, si entrenas a alguien (lib/entrenador.dart).
    if (entrenando) {
      rawChance *= entrenador!.bonusPara(clave) *
          (clasesAbiertas ? kEntrenoConClases : 1.0) *
          factorDeLasNormas(normasDelGimnasio) *
          factorDeQuimica(quimica) *
          (clave == null ? 1.0 : factorDeEspecialistas(especialistas, _categoriaDe(clave)));
    }
    // Un equipo técnico unido saca más de cada sesión (lib/equipo_tecnico.dart).
    rawChance *= factorDeTuEquipo;
    // Lo que mejor se entrena donde vives (lib/base.dart).
    final BaseDeOperaciones aqui = base;
    if (aqui.mejora > 0 &&
        (aqui.especialidad == 'todo' ||
            (clave != null && (kSubSkillsByCategory[aqui.especialidad]?.contains(clave) ?? false)))) {
      rawChance *= 1 + aqui.mejora;
    }
    // Los deberes de la última pelea: lo que toca trabajar, rinde más.
    if (clave != null && (deberes?.cuenta(clave) ?? false)) rawChance *= kMejoraConDeberes;
    // El campamento fuera (lib/campamento.dart): lo de allí se aprende mejor.
    if (_entrenaFueraLoSuyo(clave)) rawChance *= kMejoraFuera;
    return rawChance.clamp(1.0, 55.0).toInt();
  }

  /// La calidad de la sesión en curso: 1 simulada, de 0,7 a 1,3 jugada.
  double _calidadSesion = 1.0;

  String _conCalidad(double calidad, String Function() sesion) {
    // Los últimos días antes de una pelea a la que llegas pronto se entrena en
    // un gimnasio prestado.
    if (scheduledFight?.llegadaPronto == true && weeksUntilFight() <= 5) calidad *= 0.85;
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
    if (entrenando) base *= entrenador!.bonusPara(null);
    int baseChance = base.toInt().clamp(1, 60);
    bool strikingFocus  = keys.any((k) => [kJab,kCruzado,kGancho,kPatadas,kMovimiento].contains(k));
    bool grapplingFocus = keys.any((k) => [kDerribo,kClinch,kControlSuelo,kGuardWork].contains(k));
    // Cardio: cualquier entrenamiento lo desarrolla
    // El cardio respeta el techo de la carrera igual que el resto. Sin esto
    // se disparaba a 99 mientras el golpeo se quedaba en 65: un peleador con
    // motor de maratón y sin manos.
    final int techoCardio =
        f.maxCardio < f.potentialCap ? f.maxCardio : f.potentialCap;
    final int chanceCardio = campamentoFuera == DestinoDeCampamento.altura && isInCamp
        ? (baseChance * kCardioEnAltura).round()
        : baseChance;
    if (rng.nextInt(100) < chanceCardio && f.cardio < techoCardio) {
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
    Random rng = nuevoAzar();

    final String? lesion =
        _lesionDeSesion(kInjuryRiskTraining, 'LESIÓN', rng);
    if (lesion != null) return lesion;
    _anotarDeberes(subSkillKeys.take(2));

    List<String> improved = [];
    final Set<String> elegidas = subSkillKeys.take(2).toSet();
    for (String key in elegidas) {
      int current = currentFighter.subSkills[key] ?? 60;
      if (rng.nextInt(100) < _subSkillImproveChance(current, clave: key)) {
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
        final int prob = (_subSkillImproveChance(actual, clave: hermana) / 2).round();
        if (prob > 0 && rng.nextInt(100) < prob) {
          currentFighter.subSkills[hermana] = (actual + 1).clamp(1, 100);
        }
      }
    }
    currentFighter.syncStatsFromSubSkills();
    _tryMainStatGrowth(subSkillKeys, rng);
    trainingSessions++;
    kmCorridos += 4 + nuevoAzar().nextDouble() * 5;

    fatigue = (fatigue + 3.5 + nuevoAzar().nextDouble() * 2.0).clamp(0.0, 100.0);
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
    Random rng = nuevoAzar();
    int current = currentFighter.subSkills[subSkillKey] ?? 60;

    // Camp tiene un +20% extra de efectividad
    // Camp da +15% sobre base (antes +20%), techo bajado a 35% (antes 48%)
    int chance = (_subSkillImproveChance(current, clave: subSkillKey) * 1.15).toInt().clamp(1, 35);
    bool improved = rng.nextInt(100) < chance;

    if (improved) {
      currentFighter.subSkills[subSkillKey] = (current + 1).clamp(1, 100);
      currentFighter.syncStatsFromSubSkills();
    }

    fatigue = (fatigue + 2.8 + nuevoAzar().nextDouble() * 2.0).clamp(0.0, 100.0);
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
    Random rng = nuevoAzar();

    // El camp aprieta más que el entrenamiento normal: riesgo algo mayor
    final String? lesionCamp =
        _lesionDeSesion(kInjuryRiskCamp, 'LESIÓN EN EL CAMP', rng);
    if (lesionCamp != null) return lesionCamp;
    _anotarDeberes(subSkillKeys);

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
        final int prob = (_subSkillImproveChance(actual, clave: hermana) * 0.6).round();
        if (prob > 0 && rng.nextInt(100) < prob) {
          currentFighter.subSkills[hermana] = (actual + 1).clamp(1, 100);
        }
      }
    }

    currentFighter.syncStatsFromSubSkills();
    _tryMainStatGrowth(subSkillKeys, rng, campBonus: true);
    trainingSessions++;
    kmCorridos += 4 + nuevoAzar().nextDouble() * 5;

    // La fatiga sube un poco más por trabajar más habilidades
    fatigue = (fatigue + 2.5 + (subSkillKeys.length - 1) * 0.8 + nuevoAzar().nextDouble() * 1.8).clamp(0.0, 100.0);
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
    Random rng = nuevoAzar();
    final String? lesionSparring = _lesionDeSesion(
        _sparringInjuryBase(partner.qualityLevel) * (esCobraKai(playerGym?.name) ? 1.5 : 1.0),
        'LESIÓN EN SPARRING', rng);
    if (lesionSparring != null) return lesionSparring;

    apuntar('Entrenamiento', -partner.cost);
    currentFighter.initSubSkills();

    // ── PROGRESIÓN DEL SPARRING ──────────────────────────────────────────
    // Parte de la MISMA curva que el entrenamiento y la calidad del compañero
    // MULTIPLICA la probabilidad. La fórmula anterior sumaba un fijo
    // (+8 por nivel de calidad) y topaba en 40%, así que daba una tasa plana
    // de ~3,6 puntos por sesión a CUALQUIER nivel: a habilidad 91 rendía 180
    // veces más que entrenar y la curva de dificultad no existía.
    double qMult = 1.10 + partner.qualityLevel * 0.43; // q1 1,53 … q5 3,25
    // Huevo de Pascua: en un gimnasio llamado Cobra Kai el sparring es a muerte.
    if (esCobraKai(playerGym?.name)) qMult *= 1.3;

    // Solo mejoran hasta 3 habilidades por sesión, sorteadas entre las que
    // cubre el compañero. Su abanico da FLEXIBILIDAD (qué puedes mejorar),
    // no más puntos por sesión: antes un compañero de 6 habilidades rendía
    // literalmente el doble que uno de 3 por el mismo tiempo invertido.
    final List<String> pool = List<String>.from(partner.boostedSubSkills)
      ..shuffle(rng);

    List<String> improved = [];
    for (String key in pool.take(3)) {
      int current = currentFighter.subSkills[key] ?? 60;
      int chance = (_subSkillImproveChance(current, clave: key) * qMult).round().clamp(1, 45);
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
    kmCorridos += 4 + nuevoAzar().nextDouble() * 5;

    // Boost de moral proporcional a la calidad del invitado
    int moraleBoost = partner.qualityLevel * 6;
    currentFighter.morale = (currentFighter.morale + moraleBoost).clamp(0, 100);

    fatigue = (fatigue + 6.0 + nuevoAzar().nextDouble() * 4.0).clamp(0.0, 100.0); // sparring: 6-10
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
    final rng = nuevoAzar();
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
    _addSocialNews(esCobraKai(gymName)
        ? '¡${currentFighter.name} inaugura ${playerGym!.name}! En la pared, el lema: «$kLemaCobraKai»'
        : '¡${currentFighter.name} inaugura ${playerGym!.name}!');
    if (entrenador == null) companeros = [];
    final String llegan = _quienLlegaPorLaMejora();
    return '¡${playerGym!.name} abierto! Mejóralo, contrata entrenadores e instala equipamiento.$llegan';
  }

  /// Sube tu gimnasio un nivel. [precio]: lo que se paga si no es el de
  /// siempre (el descuento del anuncio); el mantenimiento sube igual.
  String upgradePlayerGym({int? precio}) {
    if (playerGym == null) return 'No tienes gimnasio propio.';
    if (playerGym!.isMaxLevel) return 'Tu gym ya está al máximo nivel.';
    final cost = precio ?? playerGym!.upgradeCost!;
    if (money < cost) return 'Necesitas \$$cost. Tienes \$$money.';
    apuntar('Negocios', -cost);
    playerGym!.level++;
    playerGym!.baseMonthlyMaintenanceCost += 2000 * (playerGym!.level - 1);
    _addSocialNews('${playerGym!.name} sube a Nivel ${playerGym!.level}: ${playerGym!.levelLabel}.');
    return '¡Mejora completada! Tu gym: ${playerGym!.levelLabel}.${_quienLlegaPorLaMejora()}';
  }

  String hireCoach(Coach coach) {
    if (playerGym == null) return 'Primero construye tu gimnasio.';
    if (playerGym!.coaches.any((c) => c.name == coach.name)) return '${coach.name} ya está en el staff.';
    if (currentFighter.reputation < coach.minReputation) {
      return 'Necesitas ${coach.minReputation} de reputación para contratar a ${coach.name}.';
    }
    playerGym!.coaches.add(coach);
    _addSocialNews('${coach.name} se une a ${playerGym!.name} como ${coach.role}.');
    return '${coach.name} contratado.${_quienLlegaPorLaMejora()}';
  }

  String fireCoach(String coachName) {
    if (playerGym == null) return 'No tienes gimnasio propio.';
    final idx = playerGym!.coaches.indexWhere((c) => c.name == coachName);
    if (idx == -1) return '$coachName no está en tu staff.';
    playerGym!.coaches.removeAt(idx);
    _renovarTuGimnasio(avisar: true);
    return '$coachName despedido.';
  }

  String installFacility(GymFacility facility) {
    if (playerGym == null) return 'Primero construye tu gimnasio.';
    if (playerGym!.facilities.any((f) => f.name == facility.name)) return '${facility.name} ya instalado.';
    if (money < facility.cost) return 'Necesitas \$${facility.cost}. Tienes \$$money.';
    apuntar('Negocios', -facility.cost);
    playerGym!.facilities.add(facility);
    return '${facility.name} instalado. Mant: \$${facility.monthlyMaintenance}/mes.${_quienLlegaPorLaMejora()}';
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
      {bool titulo = false, String? metodo, int? asalto, bool enVideo = true}) {
    // Cómo ganó: si no viene dado, por su estilo contra el del otro
    // (pelea_rapida.dart). Antes, al azar: 32% KO, 20% sumisión.
    if (metodo == null || asalto == null) {
      (metodo, asalto) = metodoYAsalto(ganador, perdedor, rng, asaltos: titulo ? 5 : 3);
    }
    if (metodo == 'KO') ganador.kos++;
    if (metodo == 'SUB') ganador.subs++;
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
    _peleaDeUnCompanero(ganador, perdedor, liga, titulo: titulo);
    _resultadoDeUnEspanol(ganador, perdedor, liga);
    // Para los vídeos: lo que interesa (los rangos aún son los de antes).
    if (enVideo && (liga.prestige >= 40 || titulo)) {
      final int pg = ganador.rank, pp = perdedor.rank;
      final bool sorpresa = !titulo && pp >= 0 && pp <= 15 && (pg == 99 ? pp <= 10 : pg - pp >= 5);
      _temaDeVideo(TemaDeVideo(
        tipo: titulo ? 'titulo' : 'pelea',
        a: ganador.name,
        b: perdedor.name,
        liga: liga.siglas,
        metodo: metodo,
        titulo: titulo,
        defensa: titulo && pg == 0,
        sorpresa: sorpresa,
        polemica: metodo.toUpperCase() == 'SD' && liga.prestige >= 75,
        interes: interesDePelea(liga.prestige, titulo: titulo, sorpresa: sorpresa),
        dia: diaAbsoluto,
      ));
    }
  }

  /// Entrenando, los de tu establo pelean por tu agenda (con tu esquina y tu
  /// parte de la bolsa), no por su cuenta en las peleas sueltas del mundo.
  bool _peleaPorTuAgenda(String nombre) => entrenando && esCompanero(nombre);

  void _simulateNpcRankedFights() {
    final rng = nuevoAzar();
    for (final league in availableLeagues) {
      if (league.prestige < kPrestigioPeleasSemanales) continue;
      final roster = getLeagueRanking(league);
      if (roster.length < 4) continue;
      // Era un 15% por avance: más de cinco peleas al año por cada top 10.
      if (rng.nextInt(100) >= 7) continue;
      // Tu rival firmado está en su campamento: no pelea con nadie hasta la fecha.
      // Y nadie pelea antes de recuperarse de la última, ni más de lo que toca
      // al año (`puedePelear`): las estrellas, una.
      final String? firmado = scheduledFight?.opponent.name;
      bool libre(Fighter f) =>
          f.name != currentFighter.name && f.name != firmado && !_enLaAgenda(f.name) &&
          !_peleaPorTuAgenda(f.name) && puedePelear(f, year, month);
      final eligible = roster.where((f) => libre(f) && f.rank >= 1 && f.rank <= 10).toList();
      if (eligible.isEmpty) continue;
      eligible.shuffle(rng);
      final fA = eligible[0];
      // Emparejamientos justos: con alguien a tres puestos o menos, o con uno de
      // los que llaman a la puerta (del 11 al 15, y si no, los mejores sin
      // ranking). Antes el rival era cualquiera del top 10 o cualquiera de
      // abajo, y el #1 podía medirse con el #10 o con un debutante.
      final cerca = eligible.where((f) => !identical(f, fA) && (f.rank - fA.rank).abs() <= 3).toList();
      final List<Fighter> abajo = roster.where((f) => libre(f) && f.rank > 10 && f.rank <= 15).toList();
      if (abajo.isEmpty) {
        abajo.addAll((roster.where((f) => libre(f) && f.rank == 99)
            .toList()
          ..sort((a, b) => nivelDe(b).compareTo(nivelDe(a))))
            .take(4));
      }
      if (cerca.isEmpty && abajo.isEmpty) continue;
      final bool contraAbajo = abajo.isNotEmpty && (cerca.isEmpty || (fA.rank >= 6 && rng.nextInt(100) < 45));
      final Fighter fB = contraAbajo ? abajo[rng.nextInt(abajo.length)] : cerca[rng.nextInt(cerca.length)];
      // Antes: golpeo + lucha + cardio más un azar de 0 a 40. Ahora, el modelo
      // de pelea_rapida.dart (estilo, stats, racha, edad, mandíbula, óxido) y
      // el empuje de tu esquina si es de tu establo.
      final PeleaRapida pr = pelearRapido(fA, fB, rng,
          ano: year, mes: month, extraA: (_empujeDeEsquina(fA) - _empujeDeEsquina(fB)) / 6);
      final winner = pr.ganaA ? fA : fB;
      final loser = pr.ganaA ? fB : fA;
      winner.wins++; loser.losses++;
      _anotarPeleaNpc(winner, loser, league, rng, metodo: pr.metodo, asalto: pr.asalto);
      // Esta rama iba detrás del intercambio de puestos y nunca se ejecutaba: un
      // sin ranking que ganaba a un #2 se quedaba su puesto y el #2 caía de golpe
      // a sin ranking. De ahí salían los rivales "unranked" de la élite.
      // En la UFA no se llega arriba sin recorrido: un 4-1 que gana al #2 no
      // se pone el #3 (`mejorPuestoEnLaUfa`).
      final int tope = league.acronym == 'UFA' ? mejorPuestoEnLaUfa(winner.wins) : 1;
      final int puestoDelPerdedor = loser.rank;
      if (winner.rank == 99 || (winner.rank > loser.rank && loser.rank > 0)) {
        // Gana a alguien de arriba: se pone en su puesto (o en el que le deja
        // su recorrido en la UFA) y los de en medio bajan uno.
        _ponerEnPuesto(roster, winner, max(puestoDelPerdedor >= 1 && puestoDelPerdedor <= 15 ? puestoDelPerdedor : 15, tope));
      } else if (winner.winStreak >= 3 && winner.rank > max(1, tope) && winner.rank <= 15) {
        // Tres seguidas, aunque sean contra los de abajo, también suben.
        _ponerEnPuesto(roster, winner, winner.rank - 1);
      }
      // Y quien pierde cae (lo que le quita quien gana, y más si viene
      // perdiendo).
      _hundirAlQuePierde(roster, loser, winner);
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
    {'id': 'coach_first',    'name': 'Desde la Esquina',       'desc': 'Primera victoria como entrenador.',                 'icon': '📋'},
    {'id': 'coach_champ',    'name': 'Forjador de Campeones',  'desc': 'Un pupilo tuyo gana un cinturón.',                  'icon': '🏆'},
    {'id': 'coach_master',   'name': 'Maestro',                'desc': 'Tres campeones salidos de tu gimnasio.',            'icon': '🎓'},
    {'id': 'coach_award',    'name': 'Entrenador del Año',     'desc': 'Gana el premio al entrenador del año.',             'icon': '⭐'},
    {'id': 'season_perfect', 'name': 'Temporada Redonda',      'desc': 'Cumple los tres objetivos de un año.',              'icon': '🎯'},
    {'id': 'homework',       'name': 'Buen Alumno',            'desc': 'Haz los deberes de cinco peleas.',                  'icon': '📓'},
    {'id': 'record_breaker', 'name': 'Para la Historia',       'desc': 'Bate un récord de tu promotora.',                   'icon': '📜'},
    {'id': 'coach_mode',     'name': 'Nuevo Modo: Entrenador', 'desc': 'Hazte entrenador. Desbloquea la carrera de entrenador libre.', 'icon': '📋'},
    {'id': 'coach_tree',     'name': 'Escuela Propia',         'desc': 'Dos pupilos tuyos acaban entrenando a otros.',      'icon': '🌳'},
    {'id': 'legend_retirer', 'name': 'Fin de una Era',        'desc': 'Un veterano con nombre se retira tras perder contigo.', 'icon': '🧓'},
    {'id': 'perfect_ten',    'name': 'Perfección',             'desc': 'Saca 9,5 o más en una actuación.',                  'icon': '🔟'},
    {'id': 'box_office',     'name': 'Vende Entradas',         'desc': 'Llega a 85 de tirón con el público.',               'icon': '🎟️'},
    {'id': 'kots_winner',    'name': 'Rey de la Calle',        'desc': 'Gana el torneo K.O.T.S. underground.',              'icon': '🏅'},
    {'id': 'legend',         'name': 'LEYENDA',                'desc': 'Alcanza un Legacy Score superior a 500.',            'icon': '🔱'},
    // Los secretos (huevos.dart): salen como "???" hasta conseguirlos.
    ...kLogrosSecretos,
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
    _maybeUnlock('dwcs_winner',   ganasteLaContender);
    _maybeUnlock('followers_100k',f.socialMediaFollowers >= 100000);
    _maybeUnlock('followers_1m',  f.socialMediaFollowers >= 1000000);
    _maybeUnlock('first_sponsor', activeSponsors.isNotEmpty);
    _maybeUnlock('ten_fights',    f.wins + f.losses + f.draws >= 10);
    _maybeUnlock('twenty_wins',   f.wins >= 20);
    _maybeUnlock('kots_winner',   kotsTrophies >= 1);
    _maybeUnlock('rey_calle',     kotsTrophies >= 2);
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

    // Los de entrenador.
    final CarreraDeEntrenador? coach = entrenador;
    if (coach != null) {
      _maybeUnlock('coach_first', coach.victorias >= 1);
      _maybeUnlock('coach_champ', coach.campeones.isNotEmpty);
      _maybeUnlock('coach_master', coach.campeones.length >= 3);
      _maybeUnlock('coach_award', coach.premios.isNotEmpty);
    }
  }

  void _maybeUnlock(String id, bool condition) {
    if (!condition || unlockedAchievements.contains(id)) return;
    unlockedAchievements.add(id);
    final def = achievementDefs.firstWhere((a) => a['id'] == id, orElse: () => {});
    if (def.isNotEmpty) {
      _addSocialNews('🏅 LOGRO${def['secreto'] == true ? ' SECRETO' : ''}: ${def['icon']} ${def['name']} — ${def['desc']}');
    }
  }

  // ========================================================================
  // --- HUEVOS DE PASCUA (ver huevos.dart) ---
  // ========================================================================

  /// El apodo con premio del jugador, o null.
  Apodo? get apodo => apodoEspecial(currentFighter.nickname);

  /// Las ligas (siglas) en las que has llevado el cinturón.
  Set<String> get ligasConCinturon {
    final Map<String, String> siglas = {for (final l in availableLeagues) l.name: l.acronym};
    return {
      for (final r in currentFighter.history)
        if (r.porTitulo && r.result == 'W' && siglas.containsKey(r.leagueName)) siglas[r.leagueName]!,
      if (isProfessional && currentFighter.rank == 0 && currentLeague != null) currentLeague!.acronym,
    };
  }

  /// El cumpleaños, escrito: "14 de marzo".
  String get cumpleanos => cumpleMes < 1 || cumpleMes > 12 ? '' : '${cumpleSemana * 2} de ${kMeses[cumpleMes - 1]}';

  /// Con dos K.O.T.S. ganados, en la calle ya no se dice tu nombre a secas.
  String get _enLaCalle =>
      kotsTrophies >= 2 ? 'El Rey de la Calle, ${currentFighter.name},' : currentFighter.name;

  /// Lo que pasa por la fecha: el cumpleaños, las inocentadas y el turrón.
  void _huevosDelCalendario() {
    final f = currentFighter;
    if (avancesDeMontaje > 0) avancesDeMontaje--;

    if (month == cumpleMes && week == cumpleSemana) {
      final bool pelea = scheduledFight != null && !scheduledFight!.isKotsFight && weeksUntilFight() <= 2;
      f.morale = (f.morale + (pelea ? 10 : 4)).clamp(0, 100);
      _addSocialNews(pelea
          ? '🎂 ${f.name} cumple años y pelea estos días. En el gimnasio ya han encargado la tarta, por si acaso.'
          : '🎂 Feliz cumpleaños, ${f.name}. En el gimnasio te cantan el cumpleaños feliz entre asalto y asalto.');
    }

    // El 1 de abril y el 28 de diciembre, el de los Inocentes en España.
    if ((month == 4 && week == 1) || (month == 12 && week == 14)) {
      final String cierre = month == 4 ? '(Feliz 1 de abril)' : '(Inocente, inocente)';
      for (final t in inocentadasDeHoy(f.name, _rng)) {
        _addSocialNews('🃏 $t $cierre');
      }
    }

    // Nochebuena: el turrón.
    if (month == 12 &&
        week >= 12 &&
        anoDelTurron != year &&
        pendingEvent == null &&
        injuredWeeks == 0 &&
        !(scheduledFight != null && weeksUntilFight() <= 2)) {
      anoDelTurron = year;
      pendingEvent = _eventoTurron();
    }
  }

  RandomEvent _eventoTurron() {
    final bool aDieta =
        currentDiet == DietPlan.cutting || currentDiet == DietPlan.keto || scheduledFight != null;
    return RandomEvent(
      'TURRÓN EN LA MESA',
      'Nochebuena en casa. Hay turrón duro, blando y del de chocolate con arroz inflado, y toda la '
          'familia mirando a ver qué haces.${aDieta ? ' Tú estás a dieta.' : ''}',
      aDieta ? 'Un trocito, que es Navidad' : 'Una tableta, que es Navidad',
      'Ni lo pruebo',
      (m) => m._comerTurron(aDieta ? 0.3 : 1.2),
      (m) {
        m.currentFighter.morale = (m.currentFighter.morale - 3).clamp(0, 100);
        m.currentFighter.discipline = (m.currentFighter.discipline + 1).clamp(1, 100);
        return 'Agua con gas y mirada al frente · -3 moral · +1 disciplina';
      },
    );
  }

  String _comerTurron(double kilos) {
    final f = currentFighter;
    pesoNatural; // que el cuerpo esté hecho
    final double antes = f.currentWeightKg;
    f.currentWeightKg = min(f.currentWeightKg + kilos, pesoConGrasa(f.masaMagraKg, 0.30));
    _apuntarPeso(f.currentWeightKg);
    f.morale = (f.morale + 8).clamp(0, 100);
    return 'Feliz Navidad · +8 moral · +${kg(f.currentWeightKg - antes)} en la báscula';
  }

  RandomEvent _eventoMontaje() => RandomEvent(
        'MONTAJE DE ENTRENAMIENTO',
        'Cinco derrotas seguidas. Esta mañana te despiertas a las cinco sin despertador, te pones la '
            'sudadera gris y sales a correr. En algún sitio empieza a sonar una trompeta.',
        'Que suene la música',
        'Hoy no',
        (m) {
          m.avancesDeMontaje = 4;
          m.currentFighter.morale = (m.currentFighter.morale + 15).clamp(0, 100);
          m._maybeUnlock('montaje', true);
          return 'Ocho días entrenando como en las películas: lo que entrenes rinde el doble · +15 moral';
        },
        (m) => 'Te vuelves a la cama. La trompeta se calla.',
        epico: true,
      );

  /// Un peso fallado más en la carrera. Al tercero, la prensa te pone mote.
  void _pesoFallado() {
    pesosFalladosCarrera++;
    if (pesosFalladosCarrera != 3) return;
    final f = currentFighter;
    _addSocialNews('📰 La prensa ya llama a ${f.name} «El Panadero»: tres pesos fallados, y siempre le '
        'sobra algo de masa.');
    _addSocialNews('📦 Tu promotora te manda una báscula de regalo. La nota dice: «Para casa. Úsala».');
    _maybeUnlock('panadero', true);
  }

  /// La báscula marca el límite clavado.
  String _alGramo(double tope) {
    _maybeUnlock('al_gramo', true);
    _addSocialNews('⚖️ ${currentFighter.name} da el peso al gramo: ${tope.toStringAsFixed(3).replaceAll('.', ',')} kg, '
        'ni uno más.');
    final String quien = currentStaff.weightCutBonus > 0 ? 'Tu nutricionista' : 'Tu entrenador';
    return 'AL GRAMO: la báscula marca ${tope.toStringAsFixed(3).replaceAll('.', ',')} kg, justo lo máximo que se permite. '
        '$quien te escribe: «Ni yo lo habría clavado así».';
  }

  /// El primer contrato profesional, siempre en la AFL. Quien se llama Ansgar
  /// es de la familia y cobra la mitad más.
  LeagueOffer _primerContratoAfl(League afl, int peleas, int bolsa) {
    if (esDeLaFamilia(currentFighter.name) && afl.acronym == 'AFL') {
      bolsa = redondearDinero(bolsa * 1.5);
      _addSocialNews('La AFL mejora un 50% la primera bolsa de ${currentFighter.name}: «Con ese nombre, es '
          'de la familia».');
    }
    return LeagueOffer(afl, peleas, bolsa, isFirstPro: true);
  }

  /// Los huevos de Pascua de la jaula. Se llama con la pelea ya en el
  /// historial y el cinturón ya movido.
  void _huevosDeLaPelea({
    required Fighter rival,
    required bool gana,
    required String metodo,
    required int asalto,
    required int segundoFinal,
    required bool sobreLaBocina,
    required bool leHabiaGanado,
    required bool enSuCumple,
  }) {
    final f = currentFighter;
    final bool ko = isKoMethod(metodo);

    if (gana && metodo == 'KO' && asalto == 1 && segundoFinal > 0 && segundoFinal <= kSegundosRelampago) {
      f.gainFollowers(50000);
      bonusReputation += 3;
      _addSocialNews('📰 PORTADA: ${f.name} noquea a ${rival.name} en $segundoFinal segundos. Las redes no '
          'hablan de otra cosa.');
      _maybeUnlock('trece_segundos', true);
    }
    if (gana && isFinishMethod(metodo) && sobreLaBocina) {
      _addSocialNews('🔔 SOBRE LA BOCINA: ${f.name} acaba con ${rival.name} cuando el reloj ya se moría. '
          'Nadie se había sentado todavía.');
      _maybeUnlock('bocina', true);
    }
    if (gana && ko && leHabiaGanado) {
      f.morale = (f.morale + 10).clamp(0, 100);
      _addSocialNews('🧊 Venganza servida fría: ${f.name} noquea a ${rival.name}, que le había ganado.');
      _maybeUnlock('venganza', true);
    }
    if (gana && f.losses == 0 && f.draws == 0 && (f.wins == 10 || f.wins == 20)) {
      f.gainFollowers(f.wins == 10 ? 40000 : 150000);
      _addSocialNews(f.wins == 10
          ? '🛡️ 10-0. Nadie ha podido todavía con ${f.name}, y empiezan a preguntarse si alguien podrá.'
          : '💎 20-0. Veinte peleas, veinte victorias: ${f.name} entra en un club en el que casi no hay nadie.');
      _maybeUnlock(f.wins == 10 ? 'invicto_10' : 'invicto_20', true);
    }
    if (gana && f.wins == 1 && apodo == Apodo.matador) {
      f.gainFollowers(8000);
      _addSocialNews('España ya tiene otro Matador: ${f.name} gana su primera pelea profesional y la prensa '
          'ya hace comparaciones.');
    }
    if (enSuCumple) {
      if (gana) {
        f.gainFollowers(5000);
        _addPost(
            author: f.name,
            handle: tuArroba,
            content: 'Mejor regalo de cumpleaños imposible. Gracias a todos los que estabais ahí 🎂',
            isPlayer: true);
        _maybeUnlock('cumple', true);
      } else {
        _addSocialNews('Mal cumpleaños para ${f.name}: la tarta se queda en la nevera.');
      }
    }
    if (gana && !unlockedAchievements.contains('triple_corona') &&
        ligasConCinturon.containsAll(const {'AFL', 'WOW', 'UFA'})) {
      bonusReputation += 10;
      _addSocialNews('👑 TRIPLE CORONA: ${f.name}, campeón de la AFL, de WOW y de la UFA. Nadie del país lo '
          'había hecho.');
      _maybeUnlock('triple_corona', true);
    }
  }

  /// Entrar en el vestuario: siete toques en la isla de la cámara del móvil.
  void encontrarVestuario() => _maybeUnlock('vestuario', true);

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
    final rng = nuevoAzar();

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
      '${kotsTrophies >= 2 ? 'El promotor underground vuelve a llamar: sin el Rey de la Calle el cuadro no vende. ' : 'Un promotor underground te contacta para el torneo K.O.T.S. (King of the Streets). '}'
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
    final rng = nuevoAzar();
    final avg = _playerStatAvg;
    final base = (avg - 5 + rng.nextInt(12)).clamp(42, 82);

    const List<String> kotsNames = [
      'Dario "La Bestia" Moreno', 'Viktor Kravets', 'Hamza El-Fassi',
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
    _addSocialNews('🥊 K.O.T.S. — $roundLabel: $_enLaCalle se cruza con $name. Combate underground, sin récord oficial.');
  }

  void resolveKotsFight(bool playerWon, String method) {
    clearWeightCutEffects();
    if (!playerWon) _aplicarSecuelas(method);
    final rng = nuevoAzar();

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
        currentFighter.gainFollowers(30000 + rng.nextInt(30) * 1000);
        bonusReputation += 5;
        _addSocialNews(kotsTrophies >= 2
            ? '🏅 ${kotsTrophies == 2 ? 'Segundo' : 'Otro'} K.O.T.S. para ${currentFighter.name}. En la calle ya no dicen su nombre: '
                'es el Rey de la Calle.'
            : '🏅 ¡${currentFighter.name} es CAMPEÓN del K.O.T.S.! Un título que no aparece en el récord pero vive en los que lo vieron.');
        checkAchievements(); // Para desbloquear kots_winner
      } else {
        _addSocialNews('$_enLaCalle cae en la final del K.O.T.S. Llegó lejos. Cada golpe fue una lección.');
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
              if (nuevoAzar().nextInt(100) < 50) {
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
    // El calor de la rivalidad (lib/nemesis.dart) vende la pelea.
    final int porCalor = bonusDeBolsaPorCalor(calorCon(opponent.name));
    if (!rivals.contains(opponent.name)) return porCalor;
    final fights = rivalryFights[opponent.name] ?? 0;
    if (fights >= 2) return max(25, porCalor); // Trilogía: +25%
    if (fights >= 1) return max(15, porCalor); // Rematch:   +15%
    return porCalor;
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

  /// Huevo de Pascua: se retira campeón pasados los 40, y de qué liga.
  final bool seVaCampeon;
  final String ligaDelAdios;

  /// Todo lo demás, para el salón de la fama. null en las de entrenador.
  final DetalleDeCarrera? detalle;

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
    this.seVaCampeon = false,
    this.ligaDelAdios = '',
    this.detalle,
  });

  String get record => draws > 0 ? '$wins-$losses-$draws' : '$wins-$losses';

  /// La carrera de entrenador, para el salón de la fama: el récord son las
  /// peleas dirigidas y los títulos, los campeones que hizo.
  factory CareerSummary.deEntrenador(CarreraDeEntrenador e) {
    final int legado = e.campeones.length * 60 + e.victorias * 3 + e.premios.length * 40;
    return CareerSummary(
      nombre: '${e.nombre} (entrenador)',
      apodo: e.apodo,
      edadRetiro: e.edad,
      anosCarrera: 0,
      wins: e.victorias,
      losses: e.derrotas,
      draws: 0,
      kos: 0,
      subs: 0,
      amateur: '',
      titulos: e.campeones.length,
      defensas: 0,
      ligas: const [],
      ligaFinal: 'Entrenador',
      legacyScore: legado,
      legacyRank: e.campeones.length >= 3
          ? 'MAESTRO'
          : (e.campeones.isNotEmpty ? 'FORJADOR DE CAMPEONES' : (e.victorias >= 20 ? 'ENTRENADOR' : 'AYUDANTE')),
      tasaFinalizacion: 0,
      peleasTotales: e.peleasDirigidas,
      mejorVictoria: null,
      logros: e.premios.length,
      motivo: 'Cuelga la pizarra',
      dineroFinal: 0,
    );
  }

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

  /// Lo que ha dictado la comisión, para avisar al cerrar el resultado.
  final String? suspension;

  const FightSettlement({
    required this.ppvBonus,
    required this.perkUnlocked,
    this.breakthroughNotice,
    this.dineroBono = 0,
    this.suspension,
  });
}

/// La edad a la que se vuelve al rejuvenecer, y la del entrenador.
const int kEdadDeRejuvenecer = 18;
const int kEdadDelEntrenadorJoven = 35;

/// Lo que se puede tocar en el editor de tu peleador.
enum AtributoEditable { golpeo, lucha, sumisiones, defensa, potencia, cardio, barbilla, vision, carisma }

String nombreDelAtributo(AtributoEditable a) => switch (a) {
      AtributoEditable.golpeo => 'Golpeo',
      AtributoEditable.lucha => 'Lucha',
      AtributoEditable.sumisiones => 'Sumisiones',
      AtributoEditable.defensa => 'Defensa derribo',
      AtributoEditable.potencia => 'Poder de KO',
      AtributoEditable.cardio => 'Cardio',
      AtributoEditable.barbilla => 'Barbilla',
      AtributoEditable.vision => 'Fight IQ',
      AtributoEditable.carisma => 'Carisma',
    };
