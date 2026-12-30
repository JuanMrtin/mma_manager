// gym.dart — Gimnasios externos + sistema de gimnasio propio

enum GymSpecialty { striking, grappling, wrestling, bjj, balanced, mma }
enum GymTier { basico, medio, elite, legendary }

/// Los gimnasios que han cambiado de nombre en esta partida (clave y nombre
/// nuevo): todo lo que enseña un gimnasio lee el nombre de aquí.
final Map<String, String> nombresCambiados = {};

class Gym {
  /// Con esto se guarda y se recuerda: no cambia aunque cambie el nombre.
  final String clave;
  final String _name;
  String get name => nombresCambiados[clave] ?? _name;
  final String description;
  final GymSpecialty specialty;
  final int monthlyCost;
  final int qualityMultiplier;
  final GymTier tier;
  final int minReputation;
  final String region;
  const Gym({required this.clave, required String name, required this.description, required this.specialty, required this.monthlyCost, required this.qualityMultiplier, required this.tier, required this.minReputation, required this.region})
      : _name = name;
}

enum CoachSpecialty { striking, grappling, wrestling, bjj, conditioning, nutrition, sports_psych }

class Coach {
  final String clave;
  final String name;
  final String role;
  final String description;
  final int monthlySalary;
  final CoachSpecialty specialty;
  final int quality;
  final int minReputation;
  final double trainingBonus;
  final double injuryReduction;
  final double weightCutBonus;
  final double recoveryBonus;
  const Coach({required this.clave, required this.name, required this.role, required this.description, required this.monthlySalary, required this.specialty, required this.quality, required this.minReputation, this.trainingBonus=0.0, this.injuryReduction=0.0, this.weightCutBonus=0.0, this.recoveryBonus=0.0});
  String get qualityStars => '★'*quality + '☆'*(5-quality);
}

class GymFacility {
  final String name;
  final String description;
  final String icon;
  final int cost;
  final int monthlyMaintenance;
  final double trainingBonus;
  final double recoveryBonus;
  final double injuryReduction;
  final String category;
  const GymFacility({required this.name, required this.description, required this.icon, required this.cost, required this.monthlyMaintenance, this.trainingBonus=0.0, this.recoveryBonus=0.0, this.injuryReduction=0.0, required this.category});
}

class PlayerGym {
  String name;
  int level;
  List<Coach> coaches;
  List<GymFacility> facilities;
  int baseMonthlyMaintenanceCost;
  PlayerGym({required this.name, this.level=1, List<Coach>? coaches, List<GymFacility>? facilities})
      : coaches = coaches ?? [], facilities = facilities ?? [], baseMonthlyMaintenanceCost = 2000;

  int get totalMonthlyCost {
    int c = coaches.fold<int>(0,(s,c)=>s+c.monthlySalary);
    int f = facilities.fold<int>(0,(s,f)=>s+f.monthlyMaintenance);
    return baseMonthlyMaintenanceCost + c + f;
  }

  int get effectiveQualityMultiplier {
    double b = 1.0;
    b += facilities.fold(0.0,(s,f)=>s+f.trainingBonus);
    b += coaches.fold(0.0,(s,c)=>s+c.trainingBonus);
    return b.clamp(1.0, 5.0).round();
  }
  double get effectiveRecoveryBonus =>
      facilities.fold(0.0,(s,f)=>s+f.recoveryBonus) + coaches.fold(0.0,(s,c)=>s+c.recoveryBonus);
  double get effectiveInjuryReduction =>
      facilities.fold(0.0,(s,f)=>s+f.injuryReduction) + coaches.fold(0.0,(s,c)=>s+c.injuryReduction);
  double get effectiveWeightCutBonus =>
      coaches.fold(0.0,(s,c)=>s+c.weightCutBonus);

  String get levelLabel { switch(level){case 1:return 'Garage / Local básico';case 2:return 'Gym de barrio equipado';case 3:return 'Centro de entrenamiento';case 4:return 'Academia de alto rendimiento';case 5:return 'Instalación de clase mundial';default:return '';} }
  int? get upgradeCost { switch(level){case 1:return 80000;case 2:return 200000;case 3:return 450000;case 4:return 800000;default:return null;} }
  bool get isMaxLevel => level >= 5;
  int get qualityMultiplier => effectiveQualityMultiplier;
  int get monthlyCost => totalMonthlyCost;
}

const List<Gym> availableGyms = [
  Gym(clave:'gimnasio.barrio',name:'Gimnasio Local (Tu Barrio)',description:'Lo básico para empezar. Sacos viejos, hierros oxidados y muchas ganas.',specialty:GymSpecialty.balanced,monthlyCost:300,qualityMultiplier:1,tier:GymTier.basico,minReputation:0,region:'España'),
  Gym(clave:'gimnasio.rincon',name:'Club de Boxeo Rincón',description:'Viejo club de boxeo reconvertido. Buen striking básico.',specialty:GymSpecialty.striking,monthlyCost:450,qualityMultiplier:1,tier:GymTier.basico,minReputation:0,region:'España'),
  Gym(clave:'gimnasio.zen',name:'Dojo Zen (Madrid)',description:'Especialistas en sumisiones y ground game.',specialty:GymSpecialty.bjj,monthlyCost:500,qualityMultiplier:1,tier:GymTier.basico,minReputation:0,region:'España'),
  Gym(clave:'gimnasio.iberia',name:'Centro MMA Iberia',description:'El mejor gym polivalente de España. Entrenadores decentes en todas las áreas.',specialty:GymSpecialty.mma,monthlyCost:1200,qualityMultiplier:2,tier:GymTier.medio,minReputation:15,region:'España'),
  Gym(clave:'gimnasio.tiger',name:'Tiger Camp Phuket (Tailandia)',description:'Striking brutal y poder de KO. Uno de los mejores en golpeo del mundo.',specialty:GymSpecialty.striking,monthlyCost:1600,qualityMultiplier:2,tier:GymTier.medio,minReputation:20,region:'Asia'),
  Gym(clave:'gimnasio.guardia',name:'Nova Guardia (Brasil)',description:'Cantera histórica del BJJ de competición. Guardias avanzadas y finalizaciones letales.',specialty:GymSpecialty.bjj,monthlyCost:1400,qualityMultiplier:2,tier:GymTier.medio,minReputation:20,region:'Latam'),
  Gym(clave:'gimnasio.sanda',name:'Sanda Academy (Shanghai)',description:'Especialistas en wrestling con base en sanda chino. Control y derribo explosivo.',specialty:GymSpecialty.wrestling,monthlyCost:1300,qualityMultiplier:2,tier:GymTier.medio,minReputation:15,region:'Asia'),
  Gym(clave:'gimnasio.coloso',name:'Coloso Fight Gym (México)',description:'Muy completo para el mercado latinoamericano. Buena base de grappling y acondicionamiento.',specialty:GymSpecialty.mma,monthlyCost:1000,qualityMultiplier:2,tier:GymTier.medio,minReputation:12,region:'Latam'),
  Gym(clave:'gimnasio.atlantic',name:'Atlantic Elite Team (Florida)',description:'Uno de los gyms más laureados del mundo. Campeones del circuito mundial entrenando a tu lado.',specialty:GymSpecialty.mma,monthlyCost:3500,qualityMultiplier:3,tier:GymTier.elite,minReputation:50,region:'EE.UU.'),
  Gym(clave:'gimnasio.masters',name:'Brazilian Masters (Río)',description:'La élite del Jiu-Jitsu y el ground-and-pound. Formaron a generaciones de campeones.',specialty:GymSpecialty.grappling,monthlyCost:3200,qualityMultiplier:3,tier:GymTier.elite,minReputation:45,region:'Latam'),
  Gym(clave:'gimnasio.northstar',name:'Northstar Gym (Montreal)',description:'Un laboratorio de entrenamiento inteligente: cargas medidas y muy pocas lesiones.',specialty:GymSpecialty.mma,monthlyCost:3800,qualityMultiplier:3,tier:GymTier.elite,minReputation:60,region:'Canadá'),
  Gym(clave:'gimnasio.akc',name:'AKC (American Kombat Center)',description:'La fábrica de campeones del peso pesado. Wrestling y MMA de primer nivel.',specialty:GymSpecialty.wrestling,monthlyCost:4000,qualityMultiplier:3,tier:GymTier.elite,minReputation:65,region:'EE.UU.'),
  Gym(clave:'gimnasio.desert',name:'Desert Mind MMA (Albuquerque)',description:'El mejor gym estratégico del mundo. Sus fighters son los más inteligentes tácticamente.',specialty:GymSpecialty.mma,monthlyCost:6000,qualityMultiplier:4,tier:GymTier.legendary,minReputation:85,region:'EE.UU.'),
  Gym(clave:'gimnasio.apex',name:'APEX FIGHT LAB (Las Vegas)',description:'El hogar de los campeones del circuito mayor. Instalaciones de última generación.',specialty:GymSpecialty.mma,monthlyCost:7000,qualityMultiplier:4,tier:GymTier.legendary,minReputation:90,region:'EE.UU.'),
];

/// Donde se entrena medio año en las montañas (lib/fuera_de_casa.dart). No se
/// elige en la lista: hay que irse.
const Gym kEscuelaDeLasMontanas = Gym(
  clave: 'gimnasio.montanas',
  name: 'Escuela de las Montañas',
  description: 'Una nave de piedra, un tatami y gente que lucha desde que anda.',
  specialty: GymSpecialty.wrestling,
  monthlyCost: 400,
  qualityMultiplier: 3,
  tier: GymTier.elite,
  minReputation: 0,
  region: 'Montañas',
);

const List<Coach> availableCoaches = [
  Coach(clave:'tecnico.herrera',name:'Kiko Herrera',role:'Entrenador de Boxeo',description:'Ex boxeador profesional español. Sólido en fundamentos, sin grandes alardes.',monthlySalary:1500,specialty:CoachSpecialty.striking,quality:2,minReputation:0,trainingBonus:0.08),
  Coach(clave:'tecnico.tonetti',name:'Marco "La Fiera" Tonetti',role:'Coach de Striking / Kickboxing',description:'Campeón europeo de K-1. Mejora el striking de pies y manos de forma significativa.',monthlySalary:3500,specialty:CoachSpecialty.striking,quality:4,minReputation:30,trainingBonus:0.18),
  Coach(clave:'tecnico.buakhem',name:'Buakhem Jr.',role:'Especialista en Muay Thai',description:'Hijo de leyenda, tiene la misma ferocidad. Rodillas, codos y teeps que destrozan.',monthlySalary:6000,specialty:CoachSpecialty.striking,quality:5,minReputation:65,trainingBonus:0.28),
  Coach(clave:'tecnico.castillo',name:'Andrés Castillo',role:'Profesor de BJJ',description:'Cinturón negro con experiencia en competición. Mejora las sumisiones y el guard.',monthlySalary:1800,specialty:CoachSpecialty.bjj,quality:3,minReputation:0,trainingBonus:0.10),
  Coach(clave:'tecnico.nogueira',name:'Sergei Nogueira',role:'Coach de Grappling y Control',description:'Ex campeón de sambo. Derribo y control en tierra de nivel world-class.',monthlySalary:4500,specialty:CoachSpecialty.grappling,quality:4,minReputation:40,trainingBonus:0.20),
  Coach(clave:'tecnico.vilela',name:'Rodolfo Vilela',role:'Maestro de BJJ',description:'Múltiple campeón mundial. Su presencia en el gym atrae a los mejores sparring partners.',monthlySalary:8000,specialty:CoachSpecialty.bjj,quality:5,minReputation:75,trainingBonus:0.30),
  Coach(clave:'tecnico.karchev',name:'Pavel Karchev',role:'Entrenador de Wrestling',description:'Ex olímpico ruso. Derribo explosivo y control de cadera que pocos pueden igualar.',monthlySalary:3000,specialty:CoachSpecialty.wrestling,quality:3,minReputation:20,trainingBonus:0.14),
  Coach(clave:'tecnico.diaz',name:'Tomás "El Motor" Díaz',role:'Preparador Físico',description:'Especialista en cardio y potencia. Sus atletas nunca se cansan en el tercer asalto.',monthlySalary:2000,specialty:CoachSpecialty.conditioning,quality:3,minReputation:0,trainingBonus:0.05,recoveryBonus:0.3),
  Coach(clave:'tecnico.holmberg',name:'Dr. Erik Holmberg',role:'Científico del Deporte',description:'PhD en fisiología del ejercicio. Optimiza cada sesión con datos y periodización.',monthlySalary:5000,specialty:CoachSpecialty.conditioning,quality:5,minReputation:50,trainingBonus:0.10,recoveryBonus:0.5),
  Coach(clave:'tecnico.nguyen',name:'Dra. Kim Nguyen',role:'Nutricionista Deportiva',description:'Especialista en corte de peso sin pérdida de rendimiento. Salva peleas.',monthlySalary:2500,specialty:CoachSpecialty.nutrition,quality:4,minReputation:0,weightCutBonus:0.40,injuryReduction:5.0),
  Coach(clave:'tecnico.whelan',name:'Prof. James Whelan',role:'Psicólogo Deportivo',description:'Trabaja la mentalidad de campeón. Reduce el impacto de las derrotas en la moral.',monthlySalary:3200,specialty:CoachSpecialty.sports_psych,quality:4,minReputation:20,trainingBonus:0.08,recoveryBonus:0.2),
];

const List<GymFacility> availableFacilities = [
  GymFacility(name:'Saco de Boxeo Pro',description:'+4% velocidad de mejora en Striking. Potencia el timing y la pegada.',icon:'sports_mma',cost:3000,monthlyMaintenance:80,trainingBonus:0.04,category:'striking'),
  GymFacility(name:'Ring de Boxeo Oficial',description:'+6% velocidad de mejora en Striking. Trabajo técnico de pies a nivel profesional.',icon:'crop_square',cost:12000,monthlyMaintenance:200,trainingBonus:0.06,category:'striking'),
  GymFacility(name:'Área de Muay Thai con Pads',description:'+7% velocidad de mejora en Striking. Rodillas, codos y teeps a nivel élite.',icon:'fitness_center',cost:8000,monthlyMaintenance:150,trainingBonus:0.07,category:'striking'),
  GymFacility(name:'Tatami de Judo / BJJ',description:'+8% velocidad de mejora en Grappling. -3 riesgo de lesión en suelo.',icon:'self_improvement',cost:15000,monthlyMaintenance:250,trainingBonus:0.08,injuryReduction:3.0,category:'grappling'),
  GymFacility(name:'Jaula Octagonal MMA',description:'+10% velocidad de mejora en Grappling. Domina el cage-work y los derribos contra valla.',icon:'hexagon',cost:35000,monthlyMaintenance:400,trainingBonus:0.10,category:'grappling'),
  GymFacility(name:'Dummy de Grappling Pro',description:'+5% velocidad de mejora en Sumisiones. Práctica de finalizaciones sin sparring.',icon:'accessibility_new',cost:5000,monthlyMaintenance:60,trainingBonus:0.05,category:'grappling'),
  GymFacility(name:'Zona de Pesas Libre',description:'+6% velocidad de mejora en Poder y Fuerza. Explosividad y base muscular.',icon:'fitness_center',cost:20000,monthlyMaintenance:300,trainingBonus:0.06,category:'fitness'),
  GymFacility(name:'Cinta de Cardio y Remos',description:'+5% mejora en Cardio. +15% recuperación de fatiga entre sesiones.',icon:'directions_run',cost:15000,monthlyMaintenance:200,trainingBonus:0.05,recoveryBonus:0.15,category:'fitness'),
  GymFacility(name:'Sistema de Kettlebells y TRX',description:'+6% velocidad de mejora general. Fuerza funcional específica para MMA.',icon:'sports_gymnastics',cost:8000,monthlyMaintenance:100,trainingBonus:0.06,category:'fitness'),
  GymFacility(name:'Pista de Atletismo Indoor',description:'+4% mejora en Cardio. +20% recuperación de fatiga. Sprints interválicos olímpicos.',icon:'stadium',cost:80000,monthlyMaintenance:800,trainingBonus:0.04,recoveryBonus:0.2,category:'fitness'),
  GymFacility(name:'Bañera de Hielo',description:'+25% recuperación de fatiga. -5 riesgo de lesión. Crioterapia básica post-entreno.',icon:'ac_unit',cost:4000,monthlyMaintenance:100,recoveryBonus:0.25,injuryReduction:5.0,category:'recovery'),
  GymFacility(name:'Sala de Fisioterapia',description:'+30% recuperación de fatiga. -12 riesgo de lesión. Lesiones menores resueltas sin baja.',icon:'local_hospital',cost:25000,monthlyMaintenance:400,recoveryBonus:0.3,injuryReduction:12.0,category:'recovery'),
  GymFacility(name:'Cámara de Crioterapia',description:'+50% recuperación de fatiga. -18 riesgo de lesión. -110°C que regeneran músculo y articulaciones.',icon:'severe_cold',cost:60000,monthlyMaintenance:900,recoveryBonus:0.5,injuryReduction:18.0,category:'recovery'),
  GymFacility(name:'Jacuzzi y Sauna',description:'+20% recuperación de fatiga entre sesiones. Circulación y relajación muscular.',icon:'hot_tub',cost:18000,monthlyMaintenance:300,recoveryBonus:0.2,category:'recovery'),
  GymFacility(name:'Sistema de Análisis de Video',description:'+7% velocidad de mejora en Fight IQ. Análisis táctico con cámaras HD.',icon:'videocam',cost:12000,monthlyMaintenance:200,trainingBonus:0.07,category:'tech'),
  GymFacility(name:'Laboratorio de Rendimiento',description:'+9% mejora general. +15% recuperación de fatiga. VO2max, lactato y datos científicos.',icon:'science',cost:45000,monthlyMaintenance:600,trainingBonus:0.09,recoveryBonus:0.15,category:'tech'),
  GymFacility(name:'Altroom / Tienda Hiperbárica',description:'+6% mejora en Cardio. +30% recuperación de fatiga. Simulación de altitud olímpica.',icon:'landscape',cost:90000,monthlyMaintenance:1200,trainingBonus:0.06,recoveryBonus:0.3,category:'tech'),
];

/// Gimnasio con el que arranca toda partida nueva: el más barato de los que no
/// piden reputación. Se calcula, no se indexa, para que reordenar
/// [availableGyms] no vuelva a asignar por error un gym de élite al novato.
Gym get starterGym => availableGyms
    .where((g) => g.minReputation == 0)
    .reduce((a, b) => a.monthlyCost <= b.monthlyCost ? a : b);
