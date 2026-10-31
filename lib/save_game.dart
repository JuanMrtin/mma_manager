import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'fighter.dart';
import 'manager.dart';
import 'league.dart';
import 'agent.dart';
import 'shop.dart';
import 'gym.dart';

class SaveSummary {
  final String fighterName;
  final String nickname;
  final String weightClass;
  final String record;
  final String leagueName;
  final String date;
  final int money;

  SaveSummary({
    required this.fighterName,
    required this.nickname,
    required this.weightClass,
    required this.record,
    required this.leagueName,
    required this.date,
    required this.money,
  });
}

class SaveGame {
  static const String _key = 'mma_manager_save_v1';

  static Future<bool> exists() async {
    final p = await SharedPreferences.getInstance();
    return p.containsKey(_key);
  }

  static Future<SaveSummary?> getSummary() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_key);
    if (raw == null) return null;
    try {
      final d = jsonDecode(raw) as Map<String, dynamic>;
      final f = d['fighter'] as Map<String, dynamic>;
      return SaveSummary(
        fighterName: f['name'] ?? '',
        nickname: f['nickname'] ?? '',
        weightClass: f['weightClass'] ?? '',
        record: '${f['wins']}V-${f['losses']}D (${f['kos']} KO, ${f['subs']} SUB)',
        leagueName: d['leagueAcronym'] ?? 'Sin liga',
        date: 'Semana ${d['week']}, Mes ${d['month']} / ${d['year']}',
        money: d['money'] ?? 0,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> save(Manager m) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, jsonEncode(_toJson(m)));
  }

  static Future<Manager?> load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_key);
    if (raw == null) return null;
    try {
      return _fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
      return null;
    }
  }

  static Future<void> delete() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_key);
  }

  // ── Serialización ────────────────────────────────────────────────────────

  static Map<String, dynamic> _toJson(Manager m) => {
    'money': m.money,
    'week': m.week,
    'month': m.month,
    'year': m.year,
    'fightsLeft': m.fightsLeftOnContract,
    'contractSize': m.contractSize,
    'purse': m.currentContractPurse,
    'rejected': m.rejectedFights,
    'fatigue': m.fatigue,
    'injured': m.injuredWeeks,
    'weeksSince': m.weeksSinceLastFight,
    'isPro': m.isProfessional,
    'amateurDone': m.amateurFightsCompleted,
    'firstOfferSent': m.firstLeagueOfferSent,
    'promoterSat': m.promoterSatisfaction,
    'dwcsDone': m.dwcsCompleted,           // ← NUEVO
    // Fin de carrera: sin esto, cargar una partida retirada devolvía al
    // jugador al dashboard como si nada hubiera pasado.
    'isRetired': m.isRetired,
    'retirementReason': m.retirementReason,
    'retirementAge': m.retirementAge,
    'retirementYear': m.retirementYear,
    'leagueAcronym': m.currentLeague?.acronym,
    'agentContractAgent': m.agentContract?.agent.name,
    'agentContractMonthsLeft': m.agentContract?.monthsRemaining,
    'agentContractMonthsTotal': m.agentContract?.monthsTotal,
    'cornerIdx': availableCorners.indexOf(m.currentCorner).clamp(0, availableCorners.length - 1),
    'gymIdx': m.currentGym != null ? availableGyms.indexOf(m.currentGym!).clamp(0, availableGyms.length - 1) : -1,
    'playerGymName': m.playerGym?.name,
    'playerGymLevel': m.playerGym?.level,
    'playerGymMaintCost': m.playerGym?.baseMonthlyMaintenanceCost,
    'playerGymCoaches': m.playerGym?.coaches.map((c) => c.name).toList(),
    'playerGymFacilities': m.playerGym?.facilities.map((f) => f.name).toList(),
    'staffIdx': availableStaff.indexOf(m.currentStaff).clamp(0, availableStaff.length - 1),
    'activeSponsors': m.activeSponsors.map((c) => {
      'name': c.sponsor.name,
      'description': c.sponsor.description,
      'monthlyIncome': c.sponsor.monthlyIncome,
      'minReputation': c.sponsor.minReputation,
      'monthsTotal': c.monthsTotal,
      'monthsRemaining': c.monthsRemaining,
      'monthSigned': c.monthSigned,
      'yearSigned': c.yearSigned,
    }).toList(),
    // La pelea firmada NO se guardaba. Reproducido en emulador: firmas el
    // combate, entrenas medio camp, cierras la app y al volver el panel dice
    // "Esperando la llamada de los promotores" — el rival, la fecha y la
    // bolsa habían desaparecido, y con ellos todo el camp invertido.
    'scheduledFight': m.scheduledFight == null
        ? null
        : {
            'opponent': _fighterToJson(m.scheduledFight!.opponent),
            'week': m.scheduledFight!.targetWeek,
            'month': m.scheduledFight!.targetMonth,
            'year': m.scheduledFight!.targetYear,
            'purse': m.scheduledFight!.basePurse,
            'isKots': m.scheduledFight!.isKotsFight,
          },
    // Ofertas pendientes. Menos grave que perder la pelea firmada —se acaban
    // regenerando al avanzar—, pero ver desaparecer el contrato que ibas a
    // firmar por cerrar la app no tiene ninguna explicación para el jugador.
    'currentOffer': m.currentOffer == null
        ? null
        : {
            'opponent': _fighterToJson(m.currentOffer!.opponent),
            'week': m.currentOffer!.targetWeek,
            'month': m.currentOffer!.targetMonth,
            'year': m.currentOffer!.targetYear,
            'purse': m.currentOffer!.purse,
          },
    'leagueOffer': m.currentLeagueOffer == null
        ? null
        : {
            'acronym': m.currentLeagueOffer!.league.acronym,
            'fights': m.currentLeagueOffer!.fights,
            'purse': m.currentLeagueOffer!.purse,
            'isRenewal': m.currentLeagueOffer!.isRenewal,
            'isFirstPro': m.currentLeagueOffer!.isFirstPro,
          },
    'fightingStyle': m.currentFighter.fightingStyle.index,
    'fighter': _fighterToJson(m.currentFighter),
    'amateurHistory': m.amateurHistory.map(_recordToJson).toList(),
    'diffGrowthMult': m.difficultyGrowthMult,
    'selectedTrainSkills': m.selectedTrainSkills.toList(),
    'campTrainSkills': m.campTrainSkills.toList(),
    'agentRenewalRejected': m.agentRenewalRejected,
    'bonusReputation': m.bonusReputation,
    'terribleAflRuns': m.terribleAflRuns,
    'currentDiet': m.currentDiet.index,
    'lifestyle': m.lifestyle.index,
    'rivals': m.rivals,
    'academyLevel': m.academyLevel,
    'hasPersonalBrand': m.hasPersonalBrand,
    'medicalClearance': m.medicalClearanceWeeksLeft,
    'kotsTrophies': m.kotsTrophies,
    'kotsRound': m.kotsRound,
    'trainingSessions': m.trainingSessions,
    'kotsUFARisk': m.kotsUFARisk,
    'pressRating': m.pressRating,
    'unlockedAchievements': m.unlockedAchievements.toList(),
    'rivalryFights': m.rivalryFights,
    'investments': m.activeInvestments.map((inv) => {
      'name': inv.name,
      'amount': inv.amountInvested,
      'weeklyReturn': inv.weeklyReturn,
      'weeksLeft': inv.weeksLeft,
      'risk': inv.risk.index,
      'hasLost': inv.hasLost,
    }).toList(),
  };

  static Map<String, dynamic> _fighterToJson(Fighter f) => {
    'name': f.name,
    'nickname': f.nickname,
    'age': f.age,
    'weightClass': f.weightClass,
    'wins': f.wins,
    'losses': f.losses,
    'draws': f.draws,
    'kos': f.kos,
    'subs': f.subs,
    'winStreak': f.winStreak,
    'rank': f.rank,
    'striking': f.striking,
    'grappling': f.grappling,
    'submissions': f.submissions,
    'takedownDefense': f.takedownDefense,
    'power': f.power,
    'cardio': f.cardio,
    'chin': f.chin,
    'discipline': f.discipline,
    'injuryProneness': f.injuryProneness,
    'fightIq': f.fightIq,
    'charisma': f.charisma,
    'maxChin': f.maxChin,
    'maxCardio': f.maxCardio,
    'maxPower': f.maxPower,
    'talent': f.talent,
    'potentialCap': f.potentialCap,
    'finisherGene': f.finisherGene,
    'morale': f.morale,
    'perkPoints': f.perkPoints,
    'followers': f.socialMediaFollowers,
    'perks': f.unlockedPerks.map((p) => p.index).toList(),
    'subSkills': f.subSkills,
    'trashTalkPending': f.trashTalkPending,
    'wasRespectfulPending': f.wasRespectfulPending,
    'history': f.history.map(_recordToJson).toList(),
    'titleWins': f.titleWins,
    'titleDefenses': f.titleDefenses,
    'bodyWeight': f.currentWeightKg,
    'chronicInjuries': f.chronicInjuries.map((ci) => {
      'location': ci.location.index,
      'severity': ci.severity.index,
    }).toList(),
  };

  static Map<String, dynamic> _recordToJson(FightRecord r) => {
    'opponent': r.opponentName,
    'result': r.result,
    'method': r.method,
    'round': r.round,
    'league': r.leagueName,
  };

  // ── Deserialización ──────────────────────────────────────────────────────

  static Manager _fromJson(Map<String, dynamic> d) {
    final fighter = _fighterFromJson(d['fighter'] as Map<String, dynamic>);

    final m = Manager(
      name: 'Player',
      money: d['money'] as int,
      currentFighter: fighter,
    );

    m.week = d['week'] as int;
    m.month = d['month'] as int;
    m.year = d['year'] as int;
    m.fightsLeftOnContract = d['fightsLeft'] as int;
    m.contractSize = d['contractSize'] as int;
    m.currentContractPurse = d['purse'] as int;
    m.rejectedFights = d['rejected'] as int;
    m.fatigue = (d['fatigue'] as num).toDouble();
    m.injuredWeeks = d['injured'] as int;
    m.weeksSinceLastFight = d['weeksSince'] as int;
    m.isProfessional = d['isPro'] as bool;
    m.amateurFightsCompleted = d['amateurDone'] as int;
    m.firstLeagueOfferSent = d['firstOfferSent'] as bool? ?? false;
    m.promoterSatisfaction = d['promoterSat'] as int? ?? 50;
    m.dwcsCompleted = d['dwcsDone'] as bool? ?? false;    // ← NUEVO
    m.isRetired = d['isRetired'] as bool? ?? false;
    m.retirementReason = d['retirementReason'] as String? ?? '';
    m.retirementAge = d['retirementAge'] as int? ?? 0;
    m.retirementYear = d['retirementYear'] as int? ?? 0;

    final acronym = d['leagueAcronym'] as String?;
    if (acronym != null) {
      try {
        m.currentLeague = availableLeagues.firstWhere((l) => l.acronym == acronym);
      } catch (_) {}
    }

    if (m.currentLeague != null || m.isProfessional || m.firstLeagueOfferSent) {
      m.currentLeagueOffer = null;
    }

    final agentName = d['agentContractAgent'] as String?;
    final agentMonthsLeft = d['agentContractMonthsLeft'] as int?;
    final agentMonthsTotal = d['agentContractMonthsTotal'] as int?;
    if (agentName != null && agentMonthsLeft != null && agentMonthsTotal != null) {
      try {
        final agent = availableAgents.firstWhere((a) => a.name == agentName);
        m.agentContract = AgentContract(agent: agent, monthsRemaining: agentMonthsLeft, monthsTotal: agentMonthsTotal);
      } catch (_) {}
    }

    final cornerIdx = (d['cornerIdx'] as int).clamp(0, availableCorners.length - 1);
    m.currentCorner = availableCorners[cornerIdx];

    final gymIdx = d['gymIdx'] as int? ?? -1;
    if (gymIdx >= 0 && gymIdx < availableGyms.length) m.currentGym = availableGyms[gymIdx];
    final pgName = d['playerGymName'] as String?;
    if (pgName != null) {
      final pg = PlayerGym(name: pgName);
      pg.level = d['playerGymLevel'] as int? ?? 1;
      pg.baseMonthlyMaintenanceCost = d['playerGymMaintCost'] as int? ?? 2000;
      final coachNames = List<String>.from(d['playerGymCoaches'] as List? ?? []);
      pg.coaches.addAll(availableCoaches.where((c) => coachNames.contains(c.name)));
      final facilNames = List<String>.from(d['playerGymFacilities'] as List? ?? []);
      pg.facilities.addAll(availableFacilities.where((f) => facilNames.contains(f.name)));
      m.playerGym = pg;
      m.currentGym = null;
    }

    final staffIdx = (d['staffIdx'] as int).clamp(0, availableStaff.length - 1);
    m.currentStaff = availableStaff[staffIdx];

    m.difficultyGrowthMult = (d['diffGrowthMult'] as num?)?.toDouble() ?? 0.85;
    m.selectedTrainSkills = Set<String>.from((d['selectedTrainSkills'] as List?) ?? []);
    m.campTrainSkills = Set<String>.from((d['campTrainSkills'] as List?) ?? []);
    m.agentRenewalRejected = d['agentRenewalRejected'] as bool? ?? false;
    m.bonusReputation = d['bonusReputation'] as int? ?? 0;
    m.terribleAflRuns = d['terribleAflRuns'] as int? ?? 0;

    final dietIdx = d['currentDiet'] as int? ?? 0;
    m.currentDiet = DietPlan.values[dietIdx.clamp(0, DietPlan.values.length - 1)];
    final lifestyleIdx = d['lifestyle'] as int? ?? 0;
    m.lifestyle = LifestyleChoice.values[lifestyleIdx.clamp(0, LifestyleChoice.values.length - 1)];
    m.rivals = List<String>.from((d['rivals'] as List?) ?? []);
    m.kotsTrophies = d['kotsTrophies'] as int? ?? 0;
    m.kotsRound = d['kotsRound'] as int? ?? -1;
    m.trainingSessions = d['trainingSessions'] as int? ?? 0;
    m.kotsUFARisk = d['kotsUFARisk'] as bool? ?? false;
    m.pressRating = d['pressRating'] as int? ?? 30;
    m.unlockedAchievements = Set<String>.from((d['unlockedAchievements'] as List?) ?? []);
    m.rivalryFights = Map<String, int>.from((d['rivalryFights'] as Map?) ?? {});

    // Restaurar estilo de pelea
    final styleIdx = d['fightingStyle'] as int? ?? 0;
    m.currentFighter.fightingStyle = FightingStyle.values[styleIdx.clamp(0, FightingStyle.values.length - 1)];
    m.academyLevel = d['academyLevel'] as int? ?? 0;
    m.hasPersonalBrand = d['hasPersonalBrand'] as bool? ?? false;
    m.medicalClearanceWeeksLeft = d['medicalClearance'] as int? ?? 0;

    final co = d['currentOffer'];
    if (co is Map<String, dynamic>) {
      m.currentOffer = FightOffer(
        _fighterFromJson(co['opponent'] as Map<String, dynamic>),
        co['week'] as int? ?? m.week,
        co['month'] as int? ?? m.month,
        co['year'] as int? ?? m.year,
        co['purse'] as int? ?? 0,
      );
    }

    final lo = d['leagueOffer'];
    if (lo is Map<String, dynamic>) {
      final acr = lo['acronym'] as String?;
      // Si la liga ya no existiera en una versión futura, se descarta la
      // oferta en vez de reventar la carga entera.
      final liga = availableLeagues.where((l) => l.acronym == acr).firstOrNull;
      if (liga != null) {
        m.currentLeagueOffer = LeagueOffer(
          liga,
          lo['fights'] as int? ?? 1,
          lo['purse'] as int? ?? liga.basePurse,
          isRenewal: lo['isRenewal'] == true,
          isFirstPro: lo['isFirstPro'] == true,
        );
      }
    }

    // Recuperar la pelea firmada. En partidas guardadas antes de esto la
    // clave no existe y simplemente se queda sin pelea, como hasta ahora.
    final sf = d['scheduledFight'];
    if (sf is Map<String, dynamic>) {
      m.scheduledFight = ScheduledFight(
        _fighterFromJson(sf['opponent'] as Map<String, dynamic>),
        sf['week'] as int? ?? m.week,
        sf['month'] as int? ?? m.month,
        sf['year'] as int? ?? m.year,
        sf['purse'] as int? ?? 0,
        isKotsFight: sf['isKots'] == true,
      );
    }

    final investList = (d['investments'] as List?) ?? [];
    for (final raw in investList) {
      final s = raw as Map<String, dynamic>;
      final riskIdx = (s['risk'] as int? ?? 0).clamp(0, InvestmentRisk.values.length - 1);
      m.activeInvestments.add(Investment(
        s['name'] as String,
        s['amount'] as int,
        s['weeklyReturn'] as int,
        s['weeksLeft'] as int,
        InvestmentRisk.values[riskIdx],
        hasLost: s['hasLost'] as bool? ?? false,
      ));
    }

    // Restaurar contratos de patrocinio activos
    final sponsorList = (d['activeSponsors'] as List?) ?? [];
    for (final raw in sponsorList) {
      final s = raw as Map<String, dynamic>;
      final sponsor = Sponsor(
        s['name'] as String,
        s['description'] as String? ?? '',
        s['monthlyIncome'] as int,
        s['minReputation'] as int? ?? 0,
      );
      m.activeSponsors.add(ActiveSponsorContract(
        sponsor,
        s['monthsTotal'] as int,
        s['monthsRemaining'] as int,
        s['monthSigned'] as int? ?? 1,
        s['yearSigned'] as int? ?? 2026,
      ));
    }
    if (m.activeSponsors.isNotEmpty) {
      m.currentSponsor = m.activeSponsors.first.sponsor;
    }

    m.amateurHistory = ((d['amateurHistory'] as List?) ?? [])
        .map((r) => _recordFromJson(r as Map<String, dynamic>))
        .toList();

    return m;
  }

  static Fighter _fighterFromJson(Map<String, dynamic> d) {
    final f = Fighter(
      name: d['name'] as String,
      nickname: d['nickname'] as String? ?? '',
      age: d['age'] as int,
      weightClass: d['weightClass'] as String,
      striking: d['striking'] as int,
      grappling: d['grappling'] as int,
      submissions: d['submissions'] as int,
      takedownDefense: d['takedownDefense'] as int,
      power: d['power'] as int,
      cardio: d['cardio'] as int,
      chin: d['chin'] as int,
      discipline: d['discipline'] as int,
      injuryProneness: d['injuryProneness'] as int,
      fightIq: d['fightIq'] as int,
      charisma: d['charisma'] as int,
    );

    f.wins = d['wins'] as int;
    f.losses = d['losses'] as int;
    f.draws = d['draws'] as int? ?? 0;
    f.kos = d['kos'] as int;
    f.subs = d['subs'] as int;
    f.winStreak = d['winStreak'] as int? ?? 0;
    f.rank = d['rank'] as int;
    f.maxChin = d['maxChin'] as int? ?? 100;
    f.maxCardio = d['maxCardio'] as int? ?? 100;
    f.maxPower = d['maxPower'] as int? ?? 100;
    // Partidas anteriores al sistema de talento: valores neutros para que no
    // cambie de golpe el ritmo de una carrera ya empezada.
    f.talent = d['talent'] as int? ?? 50;
    f.potentialCap = d['potentialCap'] as int? ?? 84;
    // -1 en partidas viejas: el motor lo deduce del historial
    f.finisherGene = d['finisherGene'] as int? ?? -1;
    f.morale = d['morale'] as int? ?? 100;
    f.perkPoints = d['perkPoints'] as int? ?? 0;
    f.socialMediaFollowers = d['followers'] as int? ?? 1000;

    f.unlockedPerks = Set.from(
      ((d['perks'] as List?) ?? []).map(
        (i) => Perk.values[(i as int).clamp(0, Perk.values.length - 1)],
      ),
    );

    f.subSkills = Map<String, int>.from((d['subSkills'] as Map?) ?? {});
    f.trashTalkPending = d['trashTalkPending'] as bool? ?? false;
    f.wasRespectfulPending = d['wasRespectfulPending'] as bool? ?? false;

    f.history = ((d['history'] as List?) ?? [])
        .map((r) => _recordFromJson(r as Map<String, dynamic>))
        .toList();

    f.titleWins = d['titleWins'] as int? ?? 0;
    f.titleDefenses = d['titleDefenses'] as int? ?? 0;
    f.currentWeightKg = (d['bodyWeight'] as num?)?.toDouble() ?? 0.0;

    final chronicList = (d['chronicInjuries'] as List?) ?? [];
    for (final raw in chronicList) {
      final s = raw as Map<String, dynamic>;
      final locIdx = (s['location'] as int? ?? 0).clamp(0, InjuryLocation.values.length - 1);
      final sevIdx = (s['severity'] as int? ?? 0).clamp(0, InjurySeverity.values.length - 1);
      f.chronicInjuries.add(ChronicInjury(
        InjuryLocation.values[locIdx],
        InjurySeverity.values[sevIdx],
      ));
    }

    return f;
  }

  static FightRecord _recordFromJson(Map<String, dynamic> d) => FightRecord(
    opponentName: d['opponent'] as String,
    result: d['result'] as String,
    method: d['method'] as String,
    round: d['round'] as int,
    leagueName: d['league'] as String,
  );
}