class League {
  String name;
  String acronym;
  String region; // ¡NUEVO! País o región de origen
  int prestige; // 1 a 100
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
  // --- TIER 1: REGIONALES Y DESARROLLO ---
  League(name: "Honor & Glory MMA", acronym: "HDH", region: "España", prestige: 5, basePurse: 500, minReputation: 0), 
  League(name: "Iberian Fight League", acronym: "AFL", region: "España", prestige: 8, basePurse: 800, minReputation: 0), 
  League(name: "Way of Warriors", acronym: "WOW", region: "España", prestige: 12, basePurse: 1200, minReputation: 5), 
  League(name: "African KO", acronym: "AKO", region: "África", prestige: 15, basePurse: 1500, minReputation: 8), 
  League(name: "Global Combat", acronym: "GC", region: "Latam/EE.UU.", prestige: 18, basePurse: 1800, minReputation: 12), 

  // --- TIER 2: CANTERAS DE TALENTO ---
  League(name: "Victoria FC", acronym: "VFC", region: "EE.UU.", prestige: 25, basePurse: 2500, minReputation: 20), 
  League(name: "Shooto Combat", acronym: "SHO", region: "Japón", prestige: 28, basePurse: 2800, minReputation: 25), 
  League(name: "Abyss MMA", acronym: "ABYSS", region: "Japón", prestige: 32, basePurse: 3200, minReputation: 30), 
  League(name: "Street FC", acronym: "SFC", region: "Corea del Sur", prestige: 35, basePurse: 3800, minReputation: 35), 
  League(name: "Colossus FC", acronym: "CFC", region: "EE.UU.", prestige: 38, basePurse: 4500, minReputation: 40), 
  League(name: "Heritage Fighting Alliance", acronym: "HFA", region: "EE.UU.", prestige: 42, basePurse: 5500, minReputation: 45), 

  // --- TIER 3: EUROPA Y RUSIA ---
  League(name: "Hexagon MMA", acronym: "HEX", region: "Rep. Checa/Eslovaquia", prestige: 50, basePurse: 8000, minReputation: 50), 
  League(name: "N-1 Worldwide", acronym: "N1", region: "Rusia", prestige: 53, basePurse: 9000, minReputation: 55), 
  League(name: "Global Fight Nights", acronym: "GFN", region: "Rusia", prestige: 58, basePurse: 11000, minReputation: 60), 
  League(name: "Octagon Warriors", acronym: "CW", region: "Reino Unido", prestige: 62, basePurse: 14000, minReputation: 65), 
  League(name: "Kings of Combat", acronym: "KOC", region: "Polonia", prestige: 68, basePurse: 18000, minReputation: 75), 

  // --- TIER 4: ÉLITE MUNDIAL ---
  League(name: "Absolute Akhmet", acronym: "ACA", region: "Rusia", prestige: 75, basePurse: 28000, minReputation: 85), 
  League(name: "RISING Japan", acronym: "RISING", region: "Japón", prestige: 82, basePurse: 40000, minReputation: 95), 
  League(name: "First Asia Combat", acronym: "FIRST", region: "Singapur/Asia", prestige: 88, basePurse: 55000, minReputation: 110), 
  League(name: "Premier Fighters League", acronym: "PFL", region: "EE.UU.", prestige: 92, basePurse: 75000, minReputation: 125), 

  // --- TIER 5: LA CIMA ---
  League(name: "Ultimate Fighting Association", acronym: "UFA", region: "EE.UU.", prestige: 100, basePurse: 150000, minReputation: 150), 
];