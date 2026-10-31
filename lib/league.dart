class League {
  String name;
  String acronym;
  String region;
  int prestige;
  int basePurse; 
  int minReputation; 

  League({
    required this.name,
    required this.acronym,
    required this.region,
    required this.prestige,
    required this.basePurse,
    required this.minReputation,
  });
}

List<League> availableLeagues = [
  // --- FASE AMATEUR: Campeonato Mundial Amateur (solo para el torneo inicial) ---
  League(name: "IMAF World Amateur Championship", acronym: "IMAF", region: "Mundial", prestige: 0, basePurse: 0, minReputation: 0),

  // --- TIER 1: REGIONALES Y DESARROLLO ---
  League(name: "Hombres de Honor", acronym: "HDH", region: "España", prestige: 5, basePurse: 500, minReputation: 0),
  League(name: "Ansgar Fighting League", acronym: "AFL", region: "España", prestige: 8, basePurse: 800, minReputation: 0), 
  League(name: "Way of Warlords FC", acronym: "WOW", region: "España", prestige: 12, basePurse: 1200, minReputation: 5), 
  League(name: "Afrika Knockout League", acronym: "AKL", region: "África", prestige: 15, basePurse: 1500, minReputation: 8), 
  League(name: "Combate Continental", acronym: "CBC", region: "Latam/EE.UU.", prestige: 18, basePurse: 1800, minReputation: 12), 

  // --- TIER 2: CANTERAS DE TALENTO ---
  League(name: "Shoto Pro", acronym: "SHO", region: "Japón", prestige: 28, basePurse: 2800, minReputation: 25), 
  League(name: "DEPTH FC", acronym: "DPT", region: "Japón", prestige: 32, basePurse: 3200, minReputation: 30), 
  League(name: "Road Fight Club", acronym: "RFC", region: "Corea del Sur", prestige: 35, basePurse: 3800, minReputation: 35), 

  // --- TIER 3: EUROPA Y RUSIA ---
  League(name: "Oktagen MMA", acronym: "OKT", region: "Rep. Checa/Eslovaquia", prestige: 50, basePurse: 8000, minReputation: 50), 
  League(name: "M-2 Global", acronym: "M2", region: "Rusia", prestige: 53, basePurse: 9000, minReputation: 55), 
  League(name: "AMK Fight Nights", acronym: "AMK", region: "Rusia", prestige: 58, basePurse: 11000, minReputation: 60), 
  League(name: "Cage Warlords", acronym: "CWL", region: "Reino Unido", prestige: 62, basePurse: 14000, minReputation: 65), 
  League(name: "KSV Fight Night", acronym: "KSV", region: "Polonia", prestige: 68, basePurse: 18000, minReputation: 75), 

  // --- TIER 4: ÉLITE MUNDIAL ---
  League(name: "Absolute Championship League", acronym: "ACL", region: "Rusia", prestige: 75, basePurse: 28000, minReputation: 85), 
  League(name: "Rizen FF", acronym: "RIZ", region: "Japón", prestige: 82, basePurse: 40000, minReputation: 95), 
  League(name: "ONI Championship", acronym: "ONI", region: "Singapur/Asia", prestige: 85, basePurse: 55000, minReputation: 108), 
  League(name: "Pro Fighters Championship", acronym: "PFC", region: "EE.UU.", prestige: 88, basePurse: 75000, minReputation: 115), 

  // --- TIER 4: DWC ---
  // Puerta de entrada a la UFA. Una sola oportunidad en la carrera.
  // Ganar = contrato automático. Perder = libre, sin renovación.
  League(name: "Dan Whitmore Contender Series", acronym: "DWC",
         region: "EE.UU.", prestige: 85, basePurse: 20000, minReputation: 95), 

  // --- TIER 5: LA CIMA ---
  League(name: "Ultimate Fighting Association", acronym: "UFA", region: "EE.UU.", prestige: 100, basePurse: 150000, minReputation: 120), 
];