class Fighter {
  String name;           
  String nickname;       
  int age;
  String weightClass;    
  
  // --- NUEVO: Récord Detallado ---
  int wins;
  int losses;
  int draws;
  int kos;
  int subs;
  int winStreak;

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

  // --- EL ALGORITMO DE REPUTACIÓN (El valor de mercado del peleador) ---
  int get reputation {
    int score = 0;
    score += (wins * 4) - (losses * 4); // Las derrotas penalizan fuerte
    score += (kos * 2) + (subs * 2);    // Bonus por ser un finalizador
    score += (winStreak * 5);           // Racha invicta atrae a las ligas
    score += (charisma ~/ 4);           // El carisma da puntos pasivos

    if (wins > 1 && age <= 24) score += 15; // Bonus de "Prospecto con Hype"
    if (age >= 36) score -= 10;             // Penalización por declive de edad

    return score < 0 ? 0 : score;
  }

  String get recordString => "$wins-$losses-$draws ($kos KO, $subs SUB) [Racha: $winStreak]";

  void resetFightStatus() {
    currentHeadHealth = 100.0;
    currentBodyHealth = 100.0;
    currentLegHealth = 100.0;
    currentStamina = cardio.toDouble(); 
  }
}