import 'dart:math';
import 'aspecto.dart';
import 'azar.dart';
import 'cicatrices.dart';
import 'estadisticas.dart';

import 'huevos.dart';
import 'titulos.dart';

export 'arbitros.dart' show Referee, RefereeStyle, availableReferees;

// ========================================================================
// --- ESTILO DE PELEA ---
// ========================================================================
enum FightingStyle { allAround, striker, kickboxer, wrestler, grappler, bjj }

extension FightingStyleExt on FightingStyle {
  String get displayName {
    switch (this) {
      case FightingStyle.allAround:  return 'Peleador Completo';
      case FightingStyle.striker:    return 'Striker / KO Artist';
      case FightingStyle.kickboxer:  return 'Kickboxer / Golpeo de Elite';
      case FightingStyle.wrestler:   return 'Wrestler / Control Total';
      case FightingStyle.grappler:   return 'Grappler / Presión Constante';
      case FightingStyle.bjj:        return 'Especialista en BJJ';
    }
  }
  String get icon {
    switch (this) {
      case FightingStyle.allAround:  return '⚔️';
      case FightingStyle.striker:    return '🥊';
      case FightingStyle.kickboxer:  return '🦵';
      case FightingStyle.wrestler:   return '🤼';
      case FightingStyle.grappler:   return '💪';
      case FightingStyle.bjj:        return '🟦';
    }
  }
  // Modificadores que se aplican DURANTE la pelea (efecto temporal, no stats permanentes)
  Map<String, int> get fightModifiers {
    switch (this) {
      case FightingStyle.allAround:  return {'fightIq': 3};
      case FightingStyle.striker:    return {'striking': 5, 'power': 3, 'grappling': -3};
      case FightingStyle.kickboxer:  return {'striking': 7, 'power': 2, 'grappling': -4};
      case FightingStyle.wrestler:   return {'grappling': 5, 'takedownDefense': 5, 'striking': -3};
      case FightingStyle.grappler:   return {'grappling': 7, 'submissions': 3, 'power': -2};
      case FightingStyle.bjj:        return {'submissions': 8, 'grappling': 3, 'chin': -2};
    }
  }
}

class FightRecord {
  String opponentName;
  String result; 
  String method; 
  int round;
  String leagueName;

  /// Decisión y tarjetas de los jueces. Vacío si acabó antes.
  String detalle;

  /// Cuándo fue y a qué nivel llegaba: 0 en las peleas de partidas antiguas.
  int ano;
  int mes;
  int media;

  bool porTitulo;

  /// "Actuación de la noche" o "Pelea de la noche", si la hubo.
  String bono;

  /// Las estadísticas oficiales (lib/estadisticas.dart). Solo en las peleas
  /// del jugador disputadas en la jaula; null en las demás.
  EstadisticasPelea? stats;

  /// Lo que duró, en segundos: 0 si no se sabe.
  int segundos;

  /// La nota de la actuación (lib/actuacion.dart), de 1 a 10. 0 si no la hay.
  double nota;

  /// El nombre de la velada y dónde fue. Vacíos en las de antes de diciembre de
  /// 2026 y en las de los demás.
  String evento, lugar;

  FightRecord({
    required this.opponentName,
    required this.result,
    required this.method,
    required this.round,
    required this.leagueName,
    this.detalle = '',
    this.ano = 0,
    this.mes = 0,
    this.media = 0,
    this.porTitulo = false,
    this.bono = '',
    this.stats,
    this.segundos = 0,
    this.nota = 0,
    this.evento = '',
    this.lugar = '',
  });
}

// ========================================================================
// --- ÁRBITROS CON PERSONALIDAD ---
// ========================================================================
// En lib/arbitros.dart.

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
  /// Con esto se guarda y se recuerda: no cambia aunque cambie el nombre.
  final String clave;
  String name;
  String role;
  String description;
  int monthlyCost;
  // Lo que hace cada uno. Se puede tener a todos los que se paguen.
  /// Lo que se aprende de más de golpeo y de suelo en cada sesión, en %.
  int strikingBonus;
  int grapplingBonus;
  double weightCutBonus;    // Nutricionista: reduce impacto del corte de peso
  double injuryReduction;   // Fisioterapeuta: reduce injuryProneness efectivo
  /// Fatiga de más que se recupera cada día.
  double descanso;
  /// Ayuda a que las dudas se vayan antes.
  bool quitaDudas;
  /// Puntos de más en el estudio del rival.
  int estudio;
  /// Seguidores de más cada mes, en % de los que tienes.
  double seguidores;

  GymStaff({
    this.clave = '',
    required this.name,
    required this.role,
    required this.description,
    required this.monthlyCost,
    this.strikingBonus = 0,
    this.grapplingBonus = 0,
    this.weightCutBonus = 0.0,
    this.injuryReduction = 0.0,
    this.descanso = 0.0,
    this.quitaDudas = false,
    this.estudio = 0,
    this.seguidores = 0.0,
  });
}

final List<GymStaff> availableStaff = [
  GymStaff(
    clave: 'personal.ninguno',
    name: "Sin Staff Adicional",
    role: "Ninguno",
    description: "Entrenas solo con el gimnasio afiliado.",
    monthlyCost: 0,
  ),
  GymStaff(
    clave: 'personal.mendoza',
    name: "Coach Mendoza",
    role: "Entrenador de Boxeo",
    description: "Ex campeón regional. Lo que entrenas de golpeo cunde un 8% más.",
    monthlyCost: 800,
    strikingBonus: 8,
  ),
  GymStaff(
    clave: 'personal.kimura',
    name: "Dra. Kimura",
    role: "Nutricionista de Élite",
    description: "Especialista en cortes de peso. Reduce drásticamente el impacto negativo en barbilla y cardio.",
    monthlyCost: 1200,
    weightCutBonus: 0.5,
  ),
  GymStaff(
    clave: 'personal.antonov',
    name: "Fisio Antonov",
    role: "Fisioterapeuta",
    description: "Reduce la probabilidad de lesiones durante el campamento tratando micro-lesiones antes de que se agraven.",
    monthlyCost: 1000,
    injuryReduction: 20.0,
  ),
  GymStaff(
    clave: 'personal.azevedo',
    name: "Profesor Azevedo",
    role: "Entrenador de Jiu-Jitsu",
    description: "Cinturón negro. Lo que entrenas de derribos, suelo y sumisiones cunde un 8% más.",
    monthlyCost: 900,
    grapplingBonus: 8,
  ),
  GymStaff(
    clave: 'personal.ibanez',
    name: "Preparador Ibáñez",
    role: "Preparador físico",
    description: "Lleva tus cargas y tu recuperación: cada día te quitas más fatiga.",
    monthlyCost: 900,
    descanso: 0.6,
  ),
  GymStaff(
    clave: 'personal.rivas',
    name: "Psicóloga Rivas",
    role: "Psicóloga deportiva",
    description: "Trabaja la cabeza: las dudas que deja un nocaut se van antes.",
    monthlyCost: 700,
    quitaDudas: true,
  ),
  GymStaff(
    clave: 'personal.ortega',
    name: "Analista Ortega",
    role: "Analista de vídeo",
    description: "Desmenuza a tu rival: llegas sabiendo más de lo que hace.",
    monthlyCost: 600,
    estudio: 12,
  ),
  GymStaff(
    clave: 'personal.salas',
    name: "Nora Salas",
    role: "Jefa de redes",
    description: "Lleva tus redes: cada mes te siguen más.",
    monthlyCost: 500,
    seguidores: 1.5,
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
/// El apellido de [nombre], sin el «Jr.» ni parecidos: para marcadores y para
/// lo que se llama como alguien («Gimnasio Rosales», nunca «Gimnasio Jr.»).
String apellidoDe(String nombre) {
  final List<String> l = nombre.trim().split(RegExp(r'\s+'));
  while (l.length > 1 && const {'jr', 'jr.', 'sr', 'sr.', 'ii', 'iii', 'iv'}.contains(l.last.toLowerCase())) {
    l.removeLast();
  }
  return l.last;
}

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
  if (v >= 96) return 'ÉLITE';
  if (v >= 86) return 'CLASE MUNDIAL';
  if (v >= 76) return 'NACIONAL';
  if (v >= 66) return 'REGIONAL';
  if (v >= 51) return 'AMATEUR';
  return 'NOVATO';
}

// Precio de mejora con dinero (solo hasta 80)
/// Cómo acabó una pelea, en palabras: el historial, el salón de la fama y
/// «Vuestra historia» lo dicen igual.
String metodoEnPalabras(String metodo) {
  final String m = metodo.toUpperCase();
  if (m == 'DQ') return 'Descalificación';
  if (m.contains('CORTES')) return 'TKO por cortes';
  if (m.contains('TOALLA')) return 'TKO por toalla';
  if (m.contains('LESIÓN')) return 'TKO por lesión';
  if (m == 'DEC') return 'Decisión';
  if (m.contains('SUB')) return 'Sumisión';
  return metodo;
}

/// true si el método de victoria cuenta como KO/TKO.
///
/// El motor genera "KO", "TKO (Cortes)" y variantes, pero todo el juego
/// comparaba con `== 'KO'` exacto, así que una parada médica o cualquier TKO
/// no sumaba al récord, no contaba como finalización para entrar en ligas ni
/// para romper techo. En MMA un TKO es un KO a efectos de récord.
bool isKoMethod(String method) {
  final m = method.toUpperCase();
  return m.contains('KO') && !m.contains('SUB');
}

/// true si el combate acabó antes del límite (KO, TKO o sumisión).
bool isFinishMethod(String method) =>
    isKoMethod(method) || method.toUpperCase().contains('SUB');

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
    // Bajado a 4: antes era 5 igual que el Campeon Mundial de $25.000, así que
    // los dos rendían exactamente lo mismo y el caro era dinero tirado.
    qualityLevel: 4,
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

// ========================================================================
// --- LESIONES ESPECÍFICAS ---
// ========================================================================
enum InjuryLocation { rodilla, hombro, costillas, espalda, mano, tobillo, cabeza }
enum InjurySeverity { leve, moderada, grave }

class ChronicInjury {
  InjuryLocation location;
  InjurySeverity severity;
  int flaredWeeks;
  ChronicInjury(this.location, this.severity, {this.flaredWeeks = 0});

  /// Cuánto pesa esta lesión: 1 leve, 2 moderada, 3 grave.
  int get peso => severity == InjurySeverity.leve
      ? 1
      : severity == InjurySeverity.moderada
          ? 2
          : 3;
  String get displayName {
    String loc = location.toString().split('.').last;
    String sev = severity == InjurySeverity.leve ? 'Leve'
                : severity == InjurySeverity.moderada ? 'Moderada' : 'Grave';
    return '$sev: $loc';
  }
}

// ========================================================================
// --- DIETA Y ESTILO DE VIDA ---
// ========================================================================
enum DietPlan { normal, bulk, cutting, keto }
enum LifestyleChoice { balanced, activoRecovery, socialLife, isolated }

extension DietPlanExtension on DietPlan {
  String get displayName {
    switch (this) {
      case DietPlan.normal: return 'Normal';
      case DietPlan.bulk: return 'Volumen';
      case DietPlan.cutting: return 'Definición';
      case DietPlan.keto: return 'Keto';
    }
  }
  String get description {
    switch (this) {
      case DietPlan.normal: return 'Comes bien y sin pasarte: fuera del campamento te quedas en un 13% de grasa. Entrenando ganas algo de músculo.';
      case DietPlan.bulk: return 'Comes de más: con pesas ganas músculo (unos 0,4 kg al mes si eres joven), y también grasa, hasta un 16%. Para subir de categoría.';
      case DietPlan.cutting: return 'Déficit fuera del campamento: bajas al 9% de grasa y llegas al campamento con menos que quitar. No ganas músculo.';
      case DietPlan.keto: return 'Sin hidratos: bajas al 10% de grasa. Ganas menos músculo que con la normal.';
    }
  }
  int get monthlyCost {
    switch (this) {
      case DietPlan.normal: return 0;
      case DietPlan.bulk: return 300;
      case DietPlan.cutting: return 150;
      case DietPlan.keto: return 400;
    }
  }
}

extension LifestyleExtension on LifestyleChoice {
  String get displayName {
    switch (this) {
      case LifestyleChoice.balanced: return 'Equilibrado';
      case LifestyleChoice.activoRecovery: return 'Recuperación Activa';
      case LifestyleChoice.socialLife: return 'Vida Social';
      case LifestyleChoice.isolated: return 'Modo Monje';
    }
  }
  String get description {
    switch (this) {
      case LifestyleChoice.balanced: return 'Vida normal. Sin efectos especiales.';
      case LifestyleChoice.activoRecovery: return 'Prioridad a descanso: yoga, saunas, crioterapia. Recuperación de fatiga +30% más rápida. Riesgo de lesión -5%.';
      case LifestyleChoice.socialLife: return 'Sales, conoces gente, medios. +Carisma/mes, +Seguidores. Moral alta pero fatiga acumula más rápido.';
      case LifestyleChoice.isolated: return 'Sin distracciones. Solo gym y cama. Disciplina +, Crecimiento de stats +10%. Moral baja lentamente.';
    }
  }
}

// ========================================================================
// --- INVERSIONES ---
// ========================================================================
enum InvestmentRisk { bajo, medio, alto }

/// Una inversión: paga cada mes y devuelve el capital al terminar, salvo que
/// se hunda antes.
class Investment {
  String name;
  int amountInvested;
  int monthlyReturn;
  int monthsLeft;
  InvestmentRisk risk;
  bool hasLost;
  Investment(this.name, this.amountInvested, this.monthlyReturn, this.monthsLeft, this.risk, {this.hasLost = false});
  String get riskLabel => risk == InvestmentRisk.bajo ? 'Bajo' : risk == InvestmentRisk.medio ? 'Medio' : 'Alto';
  String get returnLabel => monthlyReturn >= 0 ? '+\$$monthlyReturn/mes' : '\$$monthlyReturn/mes';

  /// Probabilidad de hundirse cada mes, en %, y lo que se pierde del capital.
  int get riesgoMensual => risk == InvestmentRisk.alto ? 8 : (risk == InvestmentRisk.medio ? 3 : 1);
  double get perdidaSiSeHunde => risk == InvestmentRisk.alto ? 0.7 : (risk == InvestmentRisk.medio ? 0.4 : 0.2);
}

/// Rentabilidades de verdad, al año: el fondo un 7%, la inmobiliaria un 5%, las
/// tecnológicas un 15%, la franquicia un 10%; la startup un 30% y el
/// capital riesgo un 36%, con mucho riesgo. Antes el texto decía "por semana",
/// se cobraban una vez al mes y el capital no volvía: el fondo "seguro" hacía
/// perder 840 y la inmobiliaria 4.400.
/// Cuántas inversiones se pueden tener a la vez.
const int kInversionesALaVez = 5;

const List<Map<String, dynamic>> availableInvestments = [
  {'name': 'Fondo Indexado Global', 'cost': 5000, 'monthlyReturn': 30, 'months': 12, 'risk': InvestmentRisk.bajo, 'desc': 'Inversión estable en bolsa global. Retorno modesto pero seguro.'},
  {'name': 'Acciones Tech (NASDAQ)', 'cost': 8000, 'monthlyReturn': 100, 'months': 12, 'risk': InvestmentRisk.medio, 'desc': 'Acciones de tecnología. Puede ir muy bien o muy mal.'},
  {'name': 'Capital Riesgo', 'cost': 3000, 'monthlyReturn': 90, 'months': 6, 'risk': InvestmentRisk.alto, 'desc': 'Empresas que empiezan. Puede multiplicarse o perderlo todo.'},
  {'name': 'Inmobiliaria Local', 'cost': 20000, 'monthlyReturn': 90, 'months': 24, 'risk': InvestmentRisk.bajo, 'desc': 'Piso en alquiler en tu ciudad. Estable a largo plazo.'},
  {'name': 'Startup Deportiva', 'cost': 10000, 'monthlyReturn': 250, 'months': 12, 'risk': InvestmentRisk.alto, 'desc': 'Una app de fitness que promete. Puede ser el pelotazo.'},
  {'name': 'Franquicia de Comida Sana', 'cost': 15000, 'monthlyReturn': 130, 'months': 24, 'risk': InvestmentRisk.medio, 'desc': 'Restaurante healthy. Los deportistas comen aquí.'},
  {'name': 'Bonos del Estado', 'cost': 10000, 'monthlyReturn': 25, 'months': 12, 'risk': InvestmentRisk.bajo, 'desc': 'Deuda pública: poco y seguro.'},
  {'name': 'Plaza de Garaje', 'cost': 18000, 'monthlyReturn': 80, 'months': 36, 'risk': InvestmentRisk.bajo, 'desc': 'Se alquila sola.'},
  {'name': 'Marca de Ropa de Combate', 'cost': 25000, 'monthlyReturn': 300, 'months': 18, 'risk': InvestmentRisk.medio, 'desc': 'Camisetas y pantalones de pelea.'},
  {'name': 'Estudio de Videojuegos', 'cost': 35000, 'monthlyReturn': 700, 'months': 12, 'risk': InvestmentRisk.alto, 'desc': 'Un juego de peleas en desarrollo.'},
  {'name': 'Clínica de Fisioterapia', 'cost': 40000, 'monthlyReturn': 350, 'months': 24, 'risk': InvestmentRisk.medio, 'desc': 'Fisios para deportistas y para el barrio.'},
  {'name': 'Local Comercial', 'cost': 90000, 'monthlyReturn': 500, 'months': 36, 'risk': InvestmentRisk.bajo, 'desc': 'Un bajo alquilado a un negocio.'},
  {'name': 'Cadena de Gimnasios', 'cost': 150000, 'monthlyReturn': 1400, 'months': 36, 'risk': InvestmentRisk.medio, 'desc': 'Varios gimnasios de barrio con cuota mensual.'},
  {'name': 'Hotel Rural', 'cost': 250000, 'monthlyReturn': 1900, 'months': 48, 'risk': InvestmentRisk.medio, 'desc': 'Para concentraciones y turistas.'},
  {'name': 'Edificio de Pisos', 'cost': 600000, 'monthlyReturn': 2900, 'months': 60, 'risk': InvestmentRisk.bajo, 'desc': 'Un edificio entero en alquiler.'},
];

class Fighter {
  /// Quién es, aunque cambie de nombre (lib/persona.dart). 0 hasta que entra
  /// en una partida.
  int id = 0;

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
  /// Identifica a qué liga pertenece este peleador.
  String get leagueTag => _leagueTag;
  String _leagueTag = '';
  set leagueTag(String v) {
    _leagueTag = v;
    if (v == 'UFA' || v == 'UFC') pasoPorLaUfa = true;
  }

  /// Ha estado en la UFA: ni la Contender ni el reality son para él. Se guarda
  /// aparte porque del historial del mundo solo quedan las últimas peleas.
  bool pasoPorLaUfa = false;

  /// Nombre de la base si el jugador lo ha renombrado (ver NameOverrides). El
  /// mundo se guarda con los nombres ya aplicados, y hace falta el original
  /// para poder volver a aplicarlos si cambia de idea.
  String? nombreOriginal;

  /// Apodo de la base si un paquete de la comunidad se lo ha cambiado (ver
  /// NameOverrides): para devolvérselo si el paquete se quita.
  String? apodoOriginal;

  /// Creado por el juego (una promesa que debuta, el relleno de una
  /// división): no viene de la base de peleadores reales. El jugador (diciembre
  /// de 2026): "que todos los que lleguen a la UFC y a las ligas grandes vengan
  /// de otras y no sean inventados, al menos hasta que tenga que crearlos la
  /// máquina porque todos los de verdad ya se han retirado".
  bool creado = false;

  /// Las siglas de la promotora absorbida cuyo cinturón trae: es campeón contra
  /// campeón hasta que se unifiquen. Vacío, nada pendiente.
  String cinturonPorUnificar = '';

  /// El aspecto que eligió el jugador para su peleador (lib/aspecto.dart);
  /// los demás no tienen: el suyo sale del nombre.
  AspectoElegido? _aspecto;
  AspectoElegido? get aspecto => _aspecto;
  set aspecto(AspectoElegido? a) {
    _aspecto = a;
    if (a != null) AspectoElegido.registro[name] = a;
  }

  List<FightRecord> history = [];

  /// Lo que le han dejado las peleas en el cuerpo (lib/cicatrices.dart). Solo
  /// se apunta a quien llevas tú; null en los demás.
  List<Cicatriz>? cicatrices;

  // --- NUEVO: MORAL Y LÍMITES DE DAÑO ACUMULADO ---
  int morale = 100; // De 0 a 100. Si está baja, rinde peor en peleas.

  /// Su país (lib/nacionalidad.dart). Vacío hasta que se le deduce.
  String pais = '';

  /// Lo que le queda en la cabeza de las derrotas duras, de 0 a 100: con
  /// dudas tira menos y espera más (lib/mente.dart). Solo se guarda la del
  /// jugador; la de un rival se lee de su historial antes de pelear.
  int dudas = 0;

  /// El golpe de firma (lib/firma.dart): el arma con la que se le conoce. Null
  /// si no la tiene o, en los del mundo, si se deduce de su récord.
  String? golpeDeFirma;

  /// Finales con cada arma, para el jugador y su pupilo: con tres de la misma
  /// la prensa le pone nombre.
  Map<String, int> finalesPorArma = {};

  /// Sus finales se siguen arma a arma (no se deduce la firma del récord).
  bool firmaSeguida = false;
  
  int maxChin = 100;
  int maxCardio = 100;
  int maxPower = 100;

  // ── TALENTO: lo que hace que cada carrera sea distinta ────────────────
  // Se sortea una vez al crear el peleador y no cambia nunca. Dos carreras
  // con los mismos stats iniciales pueden ir a velocidades muy distintas,
  // igual que en la realidad.
  //
  // talent (1-99): cuánto rinde cada sesión de trabajo. 50 = normal.
  // potentialCap: nivel a partir del cual TU techo natural se resiste; más
  //   allá cada punto cuesta cinco veces más. Un peleador puede estancarse
  //   en 78 y otro llegar a 95.
  int talent = 50;
  int potentialCap = 84;

  /// Multiplicador de aprendizaje. talent 20 → x0,69 | 50 → x1,05 | 95 → x1,59
  // Se abrio el abanico: antes iba de 0,45 a 1,65 y un generacional aprendia
  // solo el triple que uno de oficio, lo que en la practica hacia que todas
  // las carreras acabaran pareciendose. Ahora va de 0,40 a 2,10: la gran
  // promesa que ademas se trabaja bien llega arriba joven, y el limitado no
  // llega por mucho que entrene. Es lo que hace que cada carrera sea un mundo.
  // Curva NO lineal a propósito. Con la recta anterior (0,40 → 2,10) un
  // generacional aprendía el triple que uno de oficio y llegaba a la UFC a
  // los 24 como muy pronto. El exponente 1,6 deja casi igual al peleador
  // medio y dispara la cola alta: es lo que permite que un prospecto
  // irrepetible —el 4% de las carreras— pueda entrar a los 22 si además se
  // trabaja perfecto, y que el limitado siga sin llegar nunca.
  //
  //   talento 20 → 0,57   ·   50 → 1,19   ·   70 → 1,77   ·   95 → 2,61
  double get talentMult =>
      0.40 + pow(talent / 100.0, 1.6).toDouble() * 2.40;

  // ── INSTINTO FINALIZADOR ─────────────────────────────────────────────
  // Dos peleadores con los mismos stats no rematan igual. Unos huelen sangre
  // y se tiran a por el remate; otros administran y se van a las tarjetas.
  // Sin esto la probabilidad de finalizar salía de constantes iguales para
  // todos, y en la vida real hay peleadores que finalizan casi siempre.
  //
  // Para el peleador del jugador lo reparte rollCareerPotential(). Para los de
  // la base de datos se deduce de SU PROPIO HISTORIAL: si alguien lleva 24 KO
  // en 37 victorias, es un finalizador, y el motor lo va a tratar como tal.
  int finisherGene = -1; // -1 = sin asignar: se deduce del récord

  double get _koRateReal => wins > 0 ? (kos / wins).clamp(0.0, 1.0) : 0.30;
  double get _subRateReal => wins > 0 ? (subs / wins).clamp(0.0, 1.0) : 0.18;

  double get _styleKoBias {
    switch (fightingStyle) {
      case FightingStyle.striker:   return 0.14;
      case FightingStyle.kickboxer: return 0.12;
      case FightingStyle.wrestler:  return -0.05;
      case FightingStyle.grappler:  return -0.09;
      case FightingStyle.bjj:       return -0.13;
      case FightingStyle.allAround: return 0.0;
    }
  }

  /// Tendencia de ESTE peleador a rematar de pie. 1,0 = corriente.
  /// Va de ~0,45 (administrador) a ~1,90 (asesino) según historial, perfil
  /// físico y estilo.
  double get koInstinct {
    final double gene = finisherGene >= 0
        ? finisherGene / 100.0
        : (_koRateReal * 1.15).clamp(0.0, 0.95);
    // Pegada muy por encima de la técnica = perfil de buscador de KO
    final double powerBias = ((power - striking) / 45.0).clamp(-0.22, 0.30);
    return (0.55 + gene * 0.85 + powerBias + _styleKoBias).clamp(0.45, 1.90);
  }

  /// Tendencia a rematar en el suelo. Mismo criterio, con el récord de
  /// sumisiones y el estilo al revés.
  double get subInstinct {
    final double gene = finisherGene >= 0
        ? finisherGene / 100.0
        : (_subRateReal * 1.6).clamp(0.0, 0.95);
    final double skillBias = ((submissions - grappling) / 55.0).clamp(-0.18, 0.25);
    return (0.72 + gene * 0.45 + skillBias - _styleKoBias * 0.7).clamp(0.60, 1.55);
  }

  /// Cuánto le cuesta a un rival rematarle: cabeza fría y oficio para aguantar
  /// el mal momento. No incluye la barbilla a propósito, que ya pesa aparte en
  /// el cálculo del motor.
  double get finishResistance {
    final double iqPart = (fightIq - 70) / 200.0;
    final double discPart = (discipline - 65) / 280.0;
    return (1.0 + iqPart + discPart).clamp(0.62, 1.48);
  }

  /// Peleas disputadas. El oficio no se entrena, se acumula.
  int get proFights => wins + losses + draws;

  /// Nivel global: lo que pinta la gráfica de evolución.
  int get mediaGeneral =>
      ((striking + grappling + submissions + takedownDefense + power + cardio + chin + fightIq) / 8)
          .round();

  /// Cuánto se parece este peleador a sí mismo una noche cualquiera.
  ///
  /// Va de 0 (una lotería) a 1 (siempre el mismo). Un peleador disciplinado y
  /// con muchas peleas encima rinde a su nivel casi siempre: sabe pesar, sabe
  /// dormir, sabe salir al primer asalto. Uno indisciplinado o novato puede
  /// hacer la pelea de su vida o no aparecer, y eso no se sabe hasta que
  /// suena la campana.
  ///
  /// Esto es lo que sustituye a tirar un dado por minuto. La varianza sigue
  /// existiendo —tiene que existir, si no el mejor gana siempre— pero ya no
  /// es azar puro repartido por igual: es una propiedad del peleador, se
  /// puede entrenar subiendo disciplina y se puede leer en el rival antes de
  /// firmar. Un veterano metódico es una apuesta segura; un chaval salvaje es
  /// justo lo contrario, para bien y para mal.
  double get consistency {
    final double disc = ((discipline - 45) / 55.0).clamp(0.0, 1.0);
    final double oficio = (proFights / 22.0).clamp(0.0, 1.0);
    // La juventud es errática incluso con oficio: falta cabeza fría.
    final double juventud = age < 24 ? 0.12 : age < 27 ? 0.05 : 0.0;
    return (0.34 + disc * 0.46 + oficio * 0.20 - juventud).clamp(0.15, 1.0);
  }

  /// Etiqueta de ojeador. El jugador no ve el número, ve esto.
  String get talentGrade {
    if (talent >= 88) return 'GENERACIONAL';
    if (talent >= 72) return 'GRAN PROSPECTO';
    if (talent >= 58) return 'PROMETEDOR';
    if (talent >= 42) return 'CORRECTO';
    if (talent >= 28) return 'LIMITADO';
    return 'DE OFICIO';
  }

  /// Sortea talento y techo para una carrera nueva. La mayoría son del montón;
  /// un prospecto generacional es raro, como debe ser.
  void rollCareerPotential([Random? rng]) {
    final r = rng ?? nuevoAzar();
    // Huevo de Pascua: con el apodo "The Great" (el de Volkanovski) la carrera
    // sale siempre generacional. Sin pistas en la creación.
    final roll = apodoEspecial(nickname) == Apodo.theGreat ? 0 : r.nextInt(100);
    // El jugador (noviembre de 2026): "que salir como gran prospecto sea un
    // poco más probable; me gusta que sea difícil, pero que salgan un poco
    // más". Era un 4% y un 13%; ahora un 6% y un 17%, a costa del montón.
    // Y en diciembre de 2026: "que salga más, que la gente se pique y quiera
    // hacer más carreras, que no se aburra", y luego "más generoso". Más de
    // una de cada tres carreras sale crack (10% + 27%) y dos de cada tres, de
    // prometedor para arriba; el generacional sigue siendo una de cada diez
    // para que valga algo. Lo malo no desaparece: un 15% sale limitado o de
    // oficio, el reto.
    if (roll < 10) {          // 10% — generacional
      talent = 88 + r.nextInt(10);
      potentialCap = 92 + r.nextInt(6);
    } else if (roll < 37) {   // 27% — gran prospecto
      talent = 72 + r.nextInt(16);
      potentialCap = 87 + r.nextInt(5);
    } else if (roll < 65) {   // 28% — prometedor
      talent = 58 + r.nextInt(14);
      potentialCap = 83 + r.nextInt(4);
    } else if (roll < 85) {   // 20% — correcto
      talent = 42 + r.nextInt(16);
      potentialCap = 79 + r.nextInt(4);
    } else if (roll < 96) {   // 11% — limitado
      talent = 28 + r.nextInt(14);
      potentialCap = 75 + r.nextInt(4);
    } else {                  // 4% — de oficio
      talent = 15 + r.nextInt(13);
      potentialCap = 71 + r.nextInt(4);
    }
    // ── LA BASE CON LA QUE LLEGAS ────────────────────────────────────────
    // Un prospecto irrepetible no empieza siendo del montón: a los 21 ya lleva
    // media vida entrenando y se le nota. Sin esto, llegar a la UFC a los 22
    // exigía subir 18 puntos de media en un solo año, que no hay curva de
    // aprendizaje sana que lo permita sin acelerar también a todo el mundo.
    //
    // El regalo es proporcional al talento y solo se nota de verdad en la cola
    // alta: talento 95 arranca +9, talento 50 solo +1, y un limitado nada.
    final int ventaja = talent >= 88
        ? 9
        : talent >= 72
            ? 6
            : talent >= 58
                ? 3
                : talent >= 42
                    ? 1
                    : 0;
    if (ventaja > 0) {
      striking = (striking + ventaja).clamp(1, 99);
      grappling = (grappling + ventaja).clamp(1, 99);
      submissions = (submissions + ventaja).clamp(1, 99);
      takedownDefense = (takedownDefense + ventaja).clamp(1, 99);
      power = (power + ventaja).clamp(1, 99);
      cardio = (cardio + ventaja).clamp(1, 99);
      chin = (chin + ventaja).clamp(1, 99);
      fightIq = (fightIq + ventaja).clamp(1, 99);
      for (final k in subSkills.keys.toList()) {
        subSkills[k] = ((subSkills[k] ?? 60) + ventaja).clamp(1, 99);
      }
    }

    // El cuerpo también sale distinto en cada carrera: unos aguantan y otros
    // son de cristal. Antes era siempre 60 clavado.
    injuryProneness = 45 + r.nextInt(41); // 45-85 (funciona como resistencia)

    // Instinto finalizador: hay carreras de asesino y carreras de puntos.
    // Sesgado hacia el medio, con colas en los dos extremos.
    final int g = (r.nextInt(60) + r.nextInt(60)); // 0-118, campana
    finisherGene = (g * 100 / 118).round().clamp(0, 100);
  }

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
    // fightIq se deriva de las habilidades tácticas: movimiento (footwork/IQ de pie)
    // y guardWork + defSub (IQ en el suelo). Refleja el cociente táctico real del peleador.
    fightIq = ((subSkills[kMovimiento]! * 0.35 +
                subSkills[kGuardWork]!  * 0.25 +
                subSkills[kDefSub]!     * 0.20 +
                subSkills[kDefClinch]!  * 0.20)).round().clamp(1, 100);
  }

  /// Sube o baja UNA de las habilidades [claves], y se queda. Devuelve cuál y
  /// cuánto, o null si no ha cambiado nada (por encima de tu techo no se regala).
  ///
  /// Los sucesos tocaban el atributo entero, que sale de estas: el siguiente
  /// entrenamiento lo recalculaba y el punto se perdía. Y sumárselo a todas las
  /// de la categoría eran diez puntos de más en diez años.
  (String, int)? moverUnaHabilidad(List<String> claves, int n, Random rng) {
    initSubSkills();
    final List<String> posibles = [
      for (final k in claves)
        if (n < 0 ? subSkills[k]! > 1 : subSkills[k]! < min(potentialCap, 100)) k,
    ];
    if (n == 0 || posibles.isEmpty) return null;
    final String k = posibles[rng.nextInt(posibles.length)];
    final int antes = subSkills[k]!;
    subSkills[k] = (antes + n).clamp(1, 100);
    syncStatsFromSubSkills();
    return (k, subSkills[k]! - antes);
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

  // --- EL CUERPO ---
  /// El peso de hoy, en kilos (ver peso.dart). 0: aún sin cuerpo; el Manager le
  /// da el típico de su categoría.
  double currentWeightKg = 0;

  /// El músculo (masa magra: músculo, hueso, órganos), en kilos.
  double masaMagraKg = 0;

  /// Lo más que puede llegar a tener de músculo: su genética.
  double techoMagraKg = 0;

  /// Lo que mide, si se eligió al crearlo (ver realismo.dart). null: sale del
  /// nombre, como la de todos los demás.
  int? estaturaCm;

  /// Cortes de agua extremos recientes (más de un 9,5%): se olvida uno al año.
  /// Cada uno hace más difícil el siguiente y, a partir del tercero, deja
  /// marca en la barbilla.
  int cortesExtremos = 0;

  // --- LESIONES CRÓNICAS ---
  List<ChronicInjury> chronicInjuries = [];
  int medicalSuspensionWeeks = 0;

  /// Carga crónica acumulada: 0 (sano) a 9 (tres lesiones graves).
  ///
  /// Hasta ahora las lesiones crónicas solo se pintaban en el perfil y no
  /// hacían absolutamente nada: el juego te decía "Grave: rodilla" y daba
  /// igual. Un cuerpo roto tiene que notarse, y la forma realista de notarse
  /// no es pelear peor un día suelto, sino **no poder preparar bien nunca
  /// más**: se entrena peor, se acumula fatiga antes y se recae.
  int get chronicBurden =>
      chronicInjuries.fold(0, (suma, ci) => suma + ci.peso);

  // --- ESTILO DE PELEA ---
  FightingStyle fightingStyle = FightingStyle.allAround;

  // --- LEGACY SCORE ---
  int titleWins = 0;
  int titleDefenses = 0;
  // El legado medía sobre todo el volumen de peleas, no lo que de verdad
  // define una carrera en MMA. Medido con la fórmula anterior, un doble
  // campeón con 5 defensas y récord de 27-3 se quedaba en 255 puntos:
  // 'CONTENDIENTE', el mismo escalón que un veterano sin cinturones. Los
  // títulos pesan ahora casi el doble y los escalones se han bajado a valores
  // alcanzables: 'LEYENDA' con 500 era prácticamente imposible.
  int get legacyScore {
    int score = wins * 3 + kos * 2 + subs * 2 - losses;
    score += titleWins * 40 + titleDefenses * 25;
    score += (winStreak * 5);
    score += (charisma ~/ 8) + (socialMediaFollowers ~/ 50000);
    return score.clamp(0, 9999);
  }
  String get legacyRank {
    int s = legacyScore;
    if (s >= 320) return 'LEYENDA';
    if (s >= 200) return 'ESTRELLA';
    if (s >= 100) return 'CONTENDIENTE';
    if (s >= 40) return 'PROMESA';
    return 'NOVATO';
  }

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
    score += (wins * 3) - (losses * 2); // sube más con victorias que baja con derrotas
    score += (kos * 2) + (subs * 2);
    score += (winStreak * 4);
    score += (charisma ~/ 5);

    if (rank == 0) {
      score += 20;
    } else if (rank <= 3) score += 14;
    else if (rank <= 8) score += 9;
    else if (rank <= 15) score += 5;

    if (wins > 1 && age <= 24) score += 8;
    if (age >= 36) score -= 5;

    return score.clamp(0, 100); // máx 100
  }

  String get recordString => "$wins-$losses-$draws ($kos KO, $subs SUB)";
  String get rankString => rank == 0
      ? "CAMPEÓN"
      : cinturonPorUnificar == kInterino
          ? "CAMPEÓN INTERINO"
          : cinturonPorUnificar.isNotEmpty
          ? "CAMPEÓN DE $cinturonPorUnificar"
          : (rank <= 15 ? "#$rank" : "Sin ranking");

  /// Declive por edad, dos veces al año.
  ///
  /// Antes empezaba a los 35 y restaba lo mismo a todo el mundo, lo que
  /// convertía el final de la carrera en un reloj: medido, las 20 carreras
  /// simuladas se retiraban por desgaste a los 41-42 sin excepción.
  ///
  /// Ahora depende del cuerpo que te haya tocado. `injuryProneness` es
  /// RESISTENCIA (45-85, se sortea al empezar): un cuerpo de cristal empieza a
  /// romperse a los 31 y se desgasta el doble de rápido; uno de hierro aguanta
  /// hasta los 36 y se deteriora despacio. Dos carreras ya no acaban igual.
  /// La edad a la que la edad empieza a cobrarse el físico: más tarde cuanto
  /// más resistente el cuerpo. [retraso]: los años de gracia de la partida.
  int edadDelDeclive({int retraso = 0}) =>
      retraso + (injuryProneness >= 75
          ? 36
          : injuryProneness >= 60
              ? 34
              : injuryProneness >= 50
                  ? 32
                  : 31);

  void applyAgeDecline({int retraso = 0}) {
    final int inicio = edadDelDeclive(retraso: retraso);
    if (age < inicio) return;

    // Cuanto más frágil el cuerpo, más se acelera con los años.
    final int anosPasados = age - inicio;
    final int golpe = injuryProneness >= 70
        ? 1
        : (anosPasados >= 4 ? 2 : 1);

    maxCardio = (maxCardio - golpe).clamp(1, 100);
    maxChin = (maxChin - golpe).clamp(1, 100);
    maxPower = (maxPower - golpe).clamp(1, 100);
    cardio = (cardio - golpe).clamp(1, maxCardio);
    chin = (chin - golpe).clamp(1, maxChin);
    power = (power - golpe).clamp(1, maxPower);
    striking = (striking - golpe).clamp(1, 100);
  }

  // --- NUEVO: DAÑO PERMANENTE ---
  /// Daño que no se cura: cada nocaut deja algo por el camino.
  ///
  /// Costaba 2 puntos de barbilla por KO brutal. Como la retirada por daño
  /// acumulado exige bajar de 72 partiendo de 100, hacían falta CATORCE
  /// nocauts para activarla: en la práctica esa forma de acabar una carrera
  /// era inalcanzable y todo el mundo terminaba por desgaste de edad.
  ///
  /// Ahora cuesta 5, y más si el cuerpo es frágil. Seis o siete nocauts
  /// serios acaban con una carrera, que es lo que pasa en la realidad.
  /// [alivio] son los puntos que se ahorra con el servicio médico
  /// (lib/cuerpo.dart): nunca menos de uno.
  void takePermanentDamage(int severity, {int alivio = 0}) {
    // injuryProneness es RESISTENCIA (45-85): un cuerpo de cristal se lleva
    // la peor parte de cada golpe que no olvida.
    final int extra = injuryProneness >= 70 ? 0 : (injuryProneness >= 55 ? 1 : 2);
    if (severity == 1) { // KO brutal
      final int coste = max(1, 5 + extra - alivio);
      maxChin = (maxChin - coste).clamp(1, 100);
      chin = (chin - coste).clamp(1, maxChin);
      morale = (morale - 15).clamp(0, 100);
    } else if (severity == 2) { // Sumisión con lesión
      final int coste = max(1, 4 + extra - alivio);
      maxPower = (maxPower - coste).clamp(1, 100);
      power = (power - coste).clamp(1, maxPower);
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
  /// Seguidores por algo que ha pasado. [nominal] es lo que ganaría un peleador
  /// de la UFA de media tabla (unos 150.000 seguidores); cada uno lo nota en
  /// proporción a su tamaño: el vídeo viral de un desconocido trae unos miles,
  /// no decenas de miles, y el de una estrella, cientos de miles. Antes se
  /// sumaba tal cual y un amateur pasaba de 1.000 a 51.000 seguidores por un
  /// trash talk. El jugador (noviembre de 2026): "número de seguidores más
  /// realistas". Devuelve lo que ha cambiado de verdad, para contarlo.
  int gainFollowers(int nominal) {
    final double escala = sqrt(max(socialMediaFollowers, 300) / 150000).clamp(0.06, 3.0);
    final int antes = socialMediaFollowers;
    socialMediaFollowers = max(0, socialMediaFollowers + (nominal * escala).round());
    return socialMediaFollowers - antes;
  }

  String get followerString => cifraCorta(socialMediaFollowers);
}

/// 950 → "950"; 12.400 → "12,4K"; 1.250.000 → "1,3M". Para seguidores, me
/// gusta y visualizaciones.
String cifraCorta(int n) {
  String uno(double v) {
    final String s = v.toStringAsFixed(v >= 100 ? 0 : 1).replaceAll('.', ',');
    return s.endsWith(',0') ? s.substring(0, s.length - 2) : s;
  }

  if (n.abs() >= 1000000) return '${uno(n / 1000000)}M';
  if (n.abs() >= 1000) return '${uno(n / 1000)}K';
  return '$n';
}