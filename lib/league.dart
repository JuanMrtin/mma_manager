class League {
  String name;
  String acronym;
  String region;
  int prestige;
  int basePurse; 
  int minReputation; 

  /// Siglas que pone un paquete de la comunidad (ver NameOverrides). Las
  /// de `acronym` son la clave interna y no cambian nunca.
  String? siglasVisibles;

  /// Las siglas que se enseñan.
  String get siglas => siglasVisibles ?? acronym;

  League({
    required this.name,
    required this.acronym,
    required this.region,
    required this.prestige,
    required this.basePurse,
    required this.minReputation,
  });
}

// Las bolsas de debajo de la élite, rehechas en diciembre de 2026 (aviso del
// jugador: "algunas promotoras pequeñas pagan demasiado"). Iban en escalera
// con el prestigio (2.200 en Mangu, 7.000 en la LFA) y no se parecían a nada:
// en la realidad un debutante regional cobra de 500 a 2.000 por presentarse y
// otro tanto por ganar, y un veterano de las mejores regionales, de 3.000 a
// 10.000. La bolsa es la pelea entera ganando. Brasil y Japón pagan poco aunque
// tengan nivel (Jungle Fight, Shooto, DEEP); la LFA y la Brave, unos miles; la
// Cage Warriors y la Oktagon, de cinco a siete mil de entrada; la KSW, bastante
// más. Las estrellas cobran más por la puja y las renovaciones, con el techo de
// `Manager.techoDeBolsa`.
List<League> availableLeagues = [
  // --- FASE AMATEUR: Campeonato Mundial Amateur (solo para el torneo inicial) ---
  League(name: "IMAF World Amateur Championship", acronym: "IMAF", region: "Mundial", prestige: 0, basePurse: 0, minReputation: 0),

  // --- TIER 1: REGIONALES Y DESARROLLO ---
  League(name: "Ansgard Fighting League", acronym: "AFL", region: "España", prestige: 8, basePurse: 800, minReputation: 0), 
  League(name: "Way of Warlords FC", acronym: "WOW", region: "España", prestige: 12, basePurse: 1000, minReputation: 5), 
  League(name: "Afrika Knockout League", acronym: "AKL", region: "África", prestige: 15, basePurse: 1200, minReputation: 8), 
  League(name: "Combate Continental", acronym: "CBC", region: "Latam/EE.UU.", prestige: 18, basePurse: 1800, minReputation: 12), 

  // --- TIER 2: CANTERAS DE TALENTO ---
  // Once de estas son de noviembre de
  // 2026: las promotoras donde pelea más gente de Fight Matrix del ligero y
  // el pluma que no estaban en el juego (el jugador eligió crearlas). Mangu,
  // Alash Pride, Naiza y Octagon (Asia Central), Shooto Brasil, Open FC y RCC
  // (Rusia), Cage Fury FC (EE. UU.), Pancrase (Japón), Ares (Francia) y Brave
  // (Baréin). El prestigio sale del nivel de su gente en Fight Matrix.
  League(name: "Mangol Pro League", acronym: "MPL", region: "Asia Central", prestige: 22, basePurse: 1200, minReputation: 18),
  League(name: "Alasha Pride", acronym: "ALP", region: "Asia Central", prestige: 23, basePurse: 1300, minReputation: 19),
  League(name: "Selva Fight", acronym: "SLV", region: "Brasil", prestige: 24, basePurse: 900, minReputation: 20),
  League(name: "Naizar FC", acronym: "NZF", region: "Asia Central", prestige: 25, basePurse: 1400, minReputation: 21),
  League(name: "Jue Sheng Kings", acronym: "JSK", region: "China", prestige: 26, basePurse: 1300, minReputation: 22),
  League(name: "Shoto Brasil", acronym: "SHB", region: "Brasil", prestige: 27, basePurse: 1000, minReputation: 23),
  League(name: "Shoto Pro", acronym: "SHO", region: "Japón", prestige: 28, basePurse: 1400, minReputation: 25), 
  League(name: "Octagram League", acronym: "OCG", region: "Asia Central", prestige: 29, basePurse: 1500, minReputation: 26),
  League(name: "Blackout Combat", acronym: "BKC", region: "Corea del Sur", prestige: 30, basePurse: 1300, minReputation: 27),
  League(name: "Opus Fight Club", acronym: "OPF", region: "Rusia", prestige: 31, basePurse: 2000, minReputation: 29),
  League(name: "DEPTH FC", acronym: "DPT", region: "Japón", prestige: 32, basePurse: 1600, minReputation: 30), 
  League(name: "Cage Furor FC", acronym: "CFF", region: "EE.UU.", prestige: 34, basePurse: 2400, minReputation: 33),
  League(name: "Road Fight Club", acronym: "RFC", region: "Corea del Sur", prestige: 35, basePurse: 2200, minReputation: 35), 
  League(name: "Pankration Pro", acronym: "PNK", region: "Japón", prestige: 36, basePurse: 1800, minReputation: 36),
  League(name: "Furia Fighting Championship", acronym: "FUR", region: "EE.UU.", prestige: 38, basePurse: 2200, minReputation: 38),
  League(name: "Aris Fighting Championship", acronym: "ARS", region: "Francia", prestige: 39, basePurse: 3000, minReputation: 39),
  League(name: "Rus Cage Championship", acronym: "RCH", region: "Rusia", prestige: 40, basePurse: 3000, minReputation: 40),
  League(name: "Hexa MMA", acronym: "HXM", region: "Francia", prestige: 42, basePurse: 2500, minReputation: 42),
  League(name: "Fight Nations Tour", acronym: "FNT", region: "Balcanes", prestige: 45, basePurse: 3000, minReputation: 46),
  League(name: "Bravura Combat Federation", acronym: "BCF", region: "Golfo Pérsico", prestige: 46, basePurse: 4500, minReputation: 47),
  League(name: "Legado Fight Alliance", acronym: "LGA", region: "EE.UU.", prestige: 47, basePurse: 4500, minReputation: 48),

  // --- TIER 3: EUROPA Y RUSIA ---
  League(name: "Oktagen MMA", acronym: "OKT", region: "Rep. Checa/Eslovaquia", prestige: 50, basePurse: 6000, minReputation: 50), 
  League(name: "M-2 Global", acronym: "M2", region: "Rusia", prestige: 53, basePurse: 5000, minReputation: 55), 
  League(name: "Gulf Warriors", acronym: "GWR", region: "Golfo Pérsico", prestige: 56, basePurse: 6000, minReputation: 58),
  League(name: "AMK Fight Nights", acronym: "AMK", region: "Rusia", prestige: 58, basePurse: 7000, minReputation: 60), 
  League(name: "Cage Warlords", acronym: "CWL", region: "Reino Unido", prestige: 62, basePurse: 6500, minReputation: 65), 
  League(name: "KSV Fight Night", acronym: "KSV", region: "Polonia", prestige: 68, basePurse: 12000, minReputation: 75), 

  // --- TIER 4: ÉLITE MUNDIAL ---
  // Bolsas rebajadas en noviembre de 2026: un novato de la UFA cobraba 90.000
  // por pelea. Ahora entra por unos 30.000 (12.000 + 12.000 y extras en la
  // realidad) y sube con los contratos; el campeón cobra 2,5 veces más.
  League(name: "Absolute Championship League", acronym: "ACL", region: "Rusia", prestige: 75, basePurse: 20000, minReputation: 85), 
  League(name: "Rizen FF", acronym: "RIZ", region: "Japón", prestige: 82, basePurse: 25000, minReputation: 95), 
  League(name: "ONI Championship", acronym: "ONI", region: "Singapur/Asia", prestige: 85, basePurse: 35000, minReputation: 108), 
  League(name: "Pro Fighters Championship", acronym: "PFC", region: "EE.UU.", prestige: 88, basePurse: 40000, minReputation: 115), 

  // --- TIER 4: DWC ---
  // Puerta de entrada a la UFA. Una sola oportunidad en la carrera.
  // Ganar = contrato automático. Perder = libre, sin renovación.
  League(name: "Dan Whitmore Contender Series", acronym: "DWC",
         region: "EE.UU.", prestige: 85, basePurse: 10000, minReputation: 95), 

  // --- TIER 5: LA CIMA ---
  League(name: "Ultimate Fighting Association", acronym: "UFA", region: "EE.UU.", prestige: 100, basePurse: 50000, minReputation: 120), 
];