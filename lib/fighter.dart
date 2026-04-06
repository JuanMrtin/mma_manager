class FightRecord {
  String opponentName;
  String result; 
  String method; 
  int round;
  String leagueName;

  FightRecord({
    required this.opponentName,
    required this.result,
    required this.method,
    required this.round,
    required this.leagueName,
  });
}

// ========================================================================
// --- ÁRBITROS CON PERSONALIDAD ---
// ========================================================================
enum RefereeStyle { justiciero, permisivo, impaciente }

class Referee {
  String name;
  RefereeStyle style;
  String description;

  Referee({required this.name, required this.style, required this.description});
}

final List<Referee> availableReferees = [
  Referee(name: "Tony Brown", style: RefereeStyle.justiciero, description: "Para la pelea al primer signo de daño real."),
  Referee(name: "Herb Martinez", style: RefereeStyle.permisivo, description: "Deja que los peleadores 'se recuperen' bajo el fuego."),
  Referee(name: "Marc Goddard", style: RefereeStyle.impaciente, description: "Si el suelo no avanza en 30 segundos, los levanta."),
];

// ========================================================================
// --- ÁRBOL DE HABILIDADES PASIVAS (PERKS) ---
// ========================================================================
enum Perk {
  codoDeCero,         // Mayor prob. de cortes en G&P
  corazonDeGuerrero,  // Barbilla sube 20% cuando salud < 15%
  cintaNegraEnBjj,    // Transiciones en suelo consumen 30% menos estamina
  manosDePiedra,      // Knockdowns activan extra -5 salud al oponente
  motorDiesel,        // Cardio no cae por debajo de 40% durante pelea
  reflexosDeVibora,   // Contragolpes hacen 25% más daño
}

extension PerkExtension on Perk {
  String get displayName {
    switch (this) {
      case Perk.codoDeCero: return "Codo de Acero";
      case Perk.corazonDeGuerrero: return "Corazón de Guerrero";
      case Perk.cintaNegraEnBjj: return "Cinta Negra en BJJ";
      case Perk.manosDePiedra: return "Manos de Piedra";
      case Perk.motorDiesel: return "Motor Diesel";
      case Perk.reflexosDeVibora: return "Reflejos de Víbora";
    }
  }
  String get description {
    switch (this) {
      case Perk.codoDeCero: return "Probabilidad de cortes en G&P aumentada un 50%.";
      case Perk.corazonDeGuerrero: return "Cuando tu salud cae por debajo del 15%, tu Barbilla sube temporalmente un 20%.";
      case Perk.cintaNegraEnBjj: return "Las transiciones en el suelo consumen un 30% menos de estamina.";
      case Perk.manosDePiedra: return "Los knockdowns infligen 5 puntos extra de daño de cabeza.";
      case Perk.motorDiesel: return "Tu estamina en pelea nunca cae por debajo del 40%.";
      case Perk.reflexosDeVibora: return "Los contragolpes exitosos hacen un 25% más de daño.";
    }
  }
  int get cost {
    switch (this) {
      case Perk.codoDeCero: return 1;
      case Perk.corazonDeGuerrero: return 2;
      case Perk.cintaNegraEnBjj: return 2;
      case Perk.manosDePiedra: return 1;
      case Perk.motorDiesel: return 2;
      case Perk.reflexosDeVibora: return 2;
    }
  }
}

// ========================================================================
// --- STAFF ESPECIALIZADO DEL GIMNASIO ---
// ========================================================================
class GymStaff {
  String name;
  String role;
  String description;
  int monthlyCost;
  // Efectos: aumentan stat base por entrenamiento
  int strikingBonus;        // Entrenador de Boxeo: mejora precisión
  double weightCutBonus;    // Nutricionista: reduce impacto del corte de peso
  double injuryReduction;   // Fisioterapeuta: reduce injuryProneness efectivo

  GymStaff({
    required this.name,
    required this.role,
    required this.description,
    required this.monthlyCost,
    this.strikingBonus = 0,
    this.weightCutBonus = 0.0,
    this.injuryReduction = 0.0,
  });
}

final List<GymStaff> availableStaff = [
  GymStaff(
    name: "Sin Staff Adicional",
    role: "Ninguno",
    description: "Entrenas solo con el gimnasio afiliado.",
    monthlyCost: 0,
  ),
  GymStaff(
    name: "Coach Mendoza",
    role: "Entrenador de Boxeo",
    description: "Ex campeón regional. Mejora tu precisión de striking en cada sesión.",
    monthlyCost: 800,
    strikingBonus: 2,
  ),
  GymStaff(
    name: "Dra. Kimura",
    role: "Nutricionista de Élite",
    description: "Especialista en cortes de peso. Reduce drásticamente el impacto negativo en barbilla y cardio.",
    monthlyCost: 1200,
    weightCutBonus: 0.5,
  ),
  GymStaff(
    name: "Fisio Antonov",
    role: "Fisioterapeuta",
    description: "Reduce la probabilidad de lesiones durante el campamento tratando micro-lesiones antes de que se agraven.",
    monthlyCost: 1000,
    injuryReduction: 20.0,
  ),
];

// ========================================================================
// --- SISTEMA DE SUB-HABILIDADES (ESTILO UFC 5) ---
// ========================================================================

// Claves de sub-habilidades
const String kJab             = 'jab';
const String kCruzado         = 'cruzado';
const String kGancho          = 'gancho';
const String kPatadas         = 'patadas';
const String kMovimiento      = 'movimiento';
const String kDerribo         = 'derribo';
const String kClinch          = 'clinch';
const String kControlSuelo    = 'controlSuelo';
const String kGuardWork       = 'guardWork';
const String kEstrang         = 'estrangulaciones';
const String kLlaves          = 'llaves';
const String kDefSub          = 'defSub';
const String kSprawl          = 'sprawl';
const String kDefClinch       = 'defClinch';

// Agrupación por categoría principal
const Map<String, List<String>> kSubSkillsByCategory = {
  'striking':    [kJab, kCruzado, kGancho, kPatadas, kMovimiento],
  'grappling':   [kDerribo, kClinch, kControlSuelo, kGuardWork],
  'submissions': [kEstrang, kLlaves, kDefSub],
  'defense':     [kSprawl, kDefClinch],
};

// Nombres legibles en pantalla
const Map<String, String> kSubSkillNames = {
  kJab:          'Jab',
  kCruzado:      'Cruzado',
  kGancho:       'Ganchos',
  kPatadas:      'Patadas',
  kMovimiento:   'Movimiento',
  kDerribo:      'Derribos',
  kClinch:       'Clinch',
  kControlSuelo: 'Control Suelo',
  kGuardWork:    'Juego de Guardia',
  kEstrang:      'Estrangulaciones',
  kLlaves:       'Llaves',
  kDefSub:       'Def. Sumision',
  kSprawl:       'Sprawl',
  kDefClinch:    'Def. Clinch',
};

// Icono de categoría
const Map<String, String> kSubSkillCategoryLabel = {
  'striking':    'STRIKING — Golpeo',
  'grappling':   'GRAPPLING — Lucha',
  'submissions': 'SUMISIONES — BJJ',
  'defense':     'DEFENSA — Derribo',
};

// Nivel visual según valor (para mostrar tier como UFC 5)
String subSkillTierLabel(int v) {
  if (v >= 96) return 'ELITE';
  if (v >= 86) return 'WORLD CLASS';
  if (v >= 76) return 'NATIONAL';
  if (v >= 66) return 'REGIONAL';
  if (v >= 51) return 'AMATEUR';
  return 'NOVATO';
}

// Precio de mejora con dinero (solo hasta 80)
int subSkillBuyCost(int currentValue) {
  if (currentValue >= 80) return -1; // -1 = no disponible
  return 800 + (currentValue - 50).clamp(0, 30) * 250;
}

// ========================================================================
// --- SPARRING PARTNERS (para el Training Camp) ---
// ========================================================================
class SparringPartner {
  final String name;
  final String specialty;
  final String description;
  final int cost;
  final int qualityLevel; // 1-5
  final List<String> boostedSubSkills;

  const SparringPartner({
    required this.name,
    required this.specialty,
    required this.description,
    required this.cost,
    required this.qualityLevel,
    required this.boostedSubSkills,
  });
}

final List<SparringPartner> availableSparringPartners = [
  SparringPartner(
    name: 'Compañero del Gym',
    specialty: 'Generalista',
    description: 'Un compañero habitual. Ayuda con lo basico, nivel limitado.',
    cost: 0,
    qualityLevel: 1,
    boostedSubSkills: [kJab, kDerribo, kMovimiento],
  ),
  SparringPartner(
    name: 'Boxeador Regional',
    specialty: 'Striking',
    description: 'Ex campeon regional de kickboxing. Mejora notablemente el golpeo de pie.',
    cost: 1500,
    qualityLevel: 2,
    boostedSubSkills: [kJab, kCruzado, kGancho, kMovimiento],
  ),
  SparringPartner(
    name: 'Luchador Nacional',
    specialty: 'Grappling',
    description: 'Medallista nacional de lucha libre. Los derribos y el clinch mejorarannotablemente.',
    cost: 2200,
    qualityLevel: 2,
    boostedSubSkills: [kDerribo, kClinch, kControlSuelo, kSprawl],
  ),
  SparringPartner(
    name: 'Faja Negra Coral de BJJ',
    specialty: 'Sumisiones',
    description: 'Leyenda viva del Jiu-Jitsu. Un seminario privado con el vale meses de entrenamiento.',
    cost: 3500,
    qualityLevel: 3,
    boostedSubSkills: [kEstrang, kLlaves, kGuardWork, kDefSub],
  ),
  SparringPartner(
    name: 'Kickboxer Profesional',
    specialty: 'Striking Elite',
    description: 'Campeon europeo de kickboxing activo. Su nivel de golpeo esta muy por encima del tuyo.',
    cost: 5000,
    qualityLevel: 3,
    boostedSubSkills: [kPatadas, kJab, kCruzado, kGancho, kMovimiento],
  ),
  SparringPartner(
    name: 'Veterano de MMA',
    specialty: 'MMA Completo',
    description: 'Peleador con 15 años de carrera en MMA profesional. Mejora todo un poco.',
    cost: 6500,
    qualityLevel: 3,
    boostedSubSkills: [kJab, kDerribo, kClinch, kControlSuelo, kSprawl],
  ),
  SparringPartner(
    name: 'Ex Campeon Nacional',
    specialty: 'Grappling Elite',
    description: 'Ex campeon nacional retirado. Su conocimiento del suelo es enciclopedico.',
    cost: 9000,
    qualityLevel: 4,
    boostedSubSkills: [kDerribo, kControlSuelo, kEstrang, kLlaves, kGuardWork],
  ),
  SparringPartner(
    name: 'Leyenda UFA Retirada',
    specialty: 'Striking Legendario',
    description: 'Ex campeon de la UFA retirado. Entrenar con el es una experiencia que cambia carreras.',
    cost: 15000,
    qualityLevel: 5,
    boostedSubSkills: [kJab, kCruzado, kGancho, kPatadas, kMovimiento, kDefSub],
  ),
  SparringPartner(
    name: 'Campeon Mundial Activo',
    specialty: 'Elite Absoluta',
    description: 'Top 5 mundial. Viene una semana a tu gym. La mejor inversion posible para tu carrera.',
    cost: 25000,
    qualityLevel: 5,
    boostedSubSkills: [kJab, kCruzado, kDerribo, kControlSuelo, kEstrang, kSprawl],
  ),
];

class Fighter {
  String name;           
  String nickname;       
  int age;
  String weightClass;    
  
  int wins;
  int losses;
  int draws;
  int kos;
  int subs;
  int winStreak;

  int rank;
  String leagueTag = ''; // Identifica a qué liga pertenece este peleador
  List<FightRecord> history = [];

  // --- NUEVO: MORAL Y LÍMITES DE DAÑO ACUMULADO ---
  int morale = 100; // De 0 a 100. Si está baja, rinde peor en peleas.
  
  int maxChin = 100; 
  int maxCardio = 100;
  int maxPower = 100;

  int striking;          
  int grappling;         
  int submissions;       
  int takedownDefense;   
  int power;             
  int cardio;            
  int chin;              
  int discipline;        
  int injuryProneness;   
  int fightIq;           
  int charisma;          

  double currentHeadHealth = 100.0;
  double currentBodyHealth = 100.0;
  double currentLegHealth = 100.0;
  double currentStamina = 100.0;

  // --- SUB-HABILIDADES (sistema UFC 5) ---
  Map<String, int> subSkills = {};

  // Inicializa sub-habilidades a partir de los stats principales.
  // Factores elegidos para que la media resulte exactamente igual al stat principal.
  void initSubSkills() {
    if (subSkills.isNotEmpty) return;
    int s = striking;
    subSkills[kJab]          = (s * 1.05).round().clamp(1, 100);
    subSkills[kCruzado]      = (s * 1.02).round().clamp(1, 100);
    subSkills[kGancho]       = (s * 1.00).round().clamp(1, 100);
    subSkills[kPatadas]      = (s * 0.97).round().clamp(1, 100);
    subSkills[kMovimiento]   = (s * 0.96).round().clamp(1, 100);

    int g = grappling;
    subSkills[kDerribo]      = (g * 1.03).round().clamp(1, 100);
    subSkills[kClinch]       = (g * 1.02).round().clamp(1, 100);
    subSkills[kControlSuelo] = (g * 0.99).round().clamp(1, 100);
    subSkills[kGuardWork]    = (g * 0.96).round().clamp(1, 100);

    int su = submissions;
    subSkills[kEstrang]      = (su * 1.03).round().clamp(1, 100);
    subSkills[kLlaves]       = (su * 1.01).round().clamp(1, 100);
    subSkills[kDefSub]       = (su * 0.96).round().clamp(1, 100);

    int td = takedownDefense;
    subSkills[kSprawl]       = (td * 1.02).round().clamp(1, 100);
    subSkills[kDefClinch]    = (td * 0.98).round().clamp(1, 100);
  }

  // Recalcula los stats principales a partir de las sub-habilidades.
  void syncStatsFromSubSkills() {
    if (subSkills.isEmpty) return;
    striking = ((subSkills[kJab]! + subSkills[kCruzado]! + subSkills[kGancho]! +
                 subSkills[kPatadas]! + subSkills[kMovimiento]!) / 5).round().clamp(1, 100);
    grappling = ((subSkills[kDerribo]! + subSkills[kClinch]! +
                  subSkills[kControlSuelo]! + subSkills[kGuardWork]!) / 4).round().clamp(1, 100);
    submissions = ((subSkills[kEstrang]! + subSkills[kLlaves]! +
                    subSkills[kDefSub]!) / 3).round().clamp(1, 100);
    takedownDefense = ((subSkills[kSprawl]! + subSkills[kDefClinch]!) / 2).round().clamp(1, 100);
  }

  // Devuelve el nivel promedio de una categoría de sub-habilidades
  int subSkillCategoryAvg(String category) {
    List<String>? keys = kSubSkillsByCategory[category];
    if (keys == null || subSkills.isEmpty) return 0;
    int sum = 0;
    for (String k in keys) { sum += subSkills[k] ?? 0; }
    return (sum / keys.length).round();
  }

  // --- ÁRBOL DE HABILIDADES PASIVAS (PERKS) ---
  Set<Perk> unlockedPerks = {};
  int perkPoints = 0; // Se gana 1 punto por cada 5 victorias

  // --- SISTEMA DE REDES SOCIALES (TRASH TALK) ---
  int socialMediaFollowers = 1000; // Seguidores base
  bool trashTalkPending = false;   // Si insultó al rival antes de la pelea
  bool wasRespectfulPending = false;

  // --- PESO NATURAL (PARA EL SISTEMA DE CORTES) ---
  // El peso al caminar se asigna en la creación o por la clase de peso
  int walkAroundWeightKg = 77; // Peso natural por defecto (Welterweight = 77kg)

  Fighter({
    required this.name,
    this.nickname = "",
    required this.age,
    required this.weightClass,
    this.wins = 0,
    this.losses = 0,
    this.draws = 0,
    this.kos = 0,
    this.subs = 0,
    this.winStreak = 0,
    this.rank = 99, 
    required this.striking,
    required this.grappling,
    required this.submissions,
    required this.takedownDefense,
    required this.power,
    required this.cardio,
    required this.chin,
    required this.discipline,
    required this.injuryProneness,
    required this.fightIq,
    required this.charisma,
  });

  int get reputation {
    int score = 0;
    score += (wins * 4) - (losses * 4); 
    score += (kos * 2) + (subs * 2);    
    score += (winStreak * 5);           
    score += (charisma ~/ 4);           
    
    if (rank == 0) score += 50;
    else if (rank <= 5) score += 30;
    else if (rank <= 15) score += 15;

    if (wins > 1 && age <= 24) score += 15; 
    if (age >= 36) score -= 10;             

    return score < 0 ? 0 : score;
  }

  String get recordString => "$wins-$losses-$draws ($kos KO, $subs SUB)";
  String get rankString => rank == 0 ? "CAMPEÓN" : (rank <= 15 ? "#$rank" : "Unranked");

  void applyAgeDecline() {
    if (age >= 35) {
      maxCardio = (maxCardio - 1).clamp(1, 100);
      maxChin = (maxChin - 1).clamp(1, 100);
      cardio = (cardio - 1).clamp(1, maxCardio);
      chin = (chin - 1).clamp(1, maxChin);
      power = (power - 1).clamp(1, maxPower);
      striking = (striking - 1).clamp(1, 100);
    }
  }

  // --- NUEVO: DAÑO PERMANENTE ---
  void takePermanentDamage(int severity) {
    if (severity == 1) { // KO Brutal
      maxChin = (maxChin - 2).clamp(1, 100);
      chin = (chin - 2).clamp(1, maxChin);
      morale = (morale - 15).clamp(0, 100);
    } else if (severity == 2) { // Sumisión con lesión
      maxPower = (maxPower - 2).clamp(1, 100);
      power = (power - 2).clamp(1, maxPower);
      morale = (morale - 15).clamp(0, 100);
    }
  }

  void resetFightStatus() {
    currentHeadHealth = 100.0;
    currentBodyHealth = 100.0;
    currentLegHealth = 100.0;
    currentStamina = cardio.toDouble(); 
  }

  // --- SISTEMA DE PERKS ---
  bool hasPerk(Perk p) => unlockedPerks.contains(p);

  String unlockPerk(Perk p) {
    if (unlockedPerks.contains(p)) return "Ya tienes esta habilidad desbloqueada.";
    if (perkPoints < p.cost) return "Necesitas ${p.cost} puntos de habilidad. Tienes $perkPoints.";
    unlockedPerks.add(p);
    perkPoints -= p.cost;
    return "¡Habilidad '${p.displayName}' desbloqueada!";
  }

  // Se llama cada 5 victorias
  void checkAndGrantPerkPoint() {
    if (wins > 0 && wins % 5 == 0) {
      perkPoints++;
    }
  }

  // --- REDES SOCIALES ---
  void gainFollowers(int amount) {
    socialMediaFollowers += amount;
    if (socialMediaFollowers < 0) socialMediaFollowers = 0;
  }

  String get followerString {
    if (socialMediaFollowers >= 1000000) return "${(socialMediaFollowers / 1000000).toStringAsFixed(1)}M";
    if (socialMediaFollowers >= 1000) return "${(socialMediaFollowers / 1000).toStringAsFixed(1)}K";
    return "$socialMediaFollowers";
  }
}