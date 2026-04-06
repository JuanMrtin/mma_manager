import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'fighter.dart';
import 'manager.dart';
import 'league.dart';
import 'agent.dart';
import 'shop.dart';
import 'gym.dart';

/// Datos de resumen para mostrar en el menú de carga sin cargar todo.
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

  // ── API pública ────────────────────────────────────────────────────────────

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

  // ── Serialización ──────────────────────────────────────────────────────────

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
    'leagueAcronym': m.currentLeague?.acronym,
    'agentIdx': availableAgents.indexOf(m.currentAgent).clamp(0, availableAgents.length - 1),
    'cornerIdx': availableCorners.indexOf(m.currentCorner).clamp(0, availableCorners.length - 1),
    'gymIdx': m.currentGym != null ? availableGyms.indexOf(m.currentGym!).clamp(0, availableGyms.length - 1) : 3,
    'staffIdx': availableStaff.indexOf(m.currentStaff).clamp(0, availableStaff.length - 1),
    'fighter': _fighterToJson(m.currentFighter),
    'amateurHistory': m.amateurHistory.map(_recordToJson).toList(),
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
    'morale': f.morale,
    'perkPoints': f.perkPoints,
    'followers': f.socialMediaFollowers,
    'perks': f.unlockedPerks.map((p) => p.index).toList(),
    'subSkills': f.subSkills,
    'history': f.history.map(_recordToJson).toList(),
  };

  static Map<String, dynamic> _recordToJson(FightRecord r) => {
    'opponent': r.opponentName,
    'result': r.result,
    'method': r.method,
    'round': r.round,
    'league': r.leagueName,
  };

  // ── Deserialización ────────────────────────────────────────────────────────

  static Manager _fromJson(Map<String, dynamic> d) {
    final fighter = _fighterFromJson(d['fighter'] as Map<String, dynamic>);

    final m = Manager(
      name: 'Player',
      money: d['money'] as int,
      currentFighter: fighter,
    );

    // Sobreescribir valores que el constructor inicializó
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

    // Liga actual
    final acronym = d['leagueAcronym'] as String?;
    if (acronym != null) {
      try {
        m.currentLeague = availableLeagues.firstWhere((l) => l.acronym == acronym);
      } catch (_) {}
    }

    // Limpiar la oferta inicial que crea el constructor si ya estamos en juego
    if (m.currentLeague != null || m.isProfessional || m.firstLeagueOfferSent) {
      m.currentLeagueOffer = null;
    }

    // Equipo
    final agentIdx = (d['agentIdx'] as int).clamp(0, availableAgents.length - 1);
    m.currentAgent = availableAgents[agentIdx];

    final cornerIdx = (d['cornerIdx'] as int).clamp(0, availableCorners.length - 1);
    m.currentCorner = availableCorners[cornerIdx];

    final gymIdx = (d['gymIdx'] as int).clamp(0, availableGyms.length - 1);
    m.currentGym = availableGyms[gymIdx];

    final staffIdx = (d['staffIdx'] as int).clamp(0, availableStaff.length - 1);
    m.currentStaff = availableStaff[staffIdx];

    // Historial amateur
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
    f.morale = d['morale'] as int? ?? 100;
    f.perkPoints = d['perkPoints'] as int? ?? 0;
    f.socialMediaFollowers = d['followers'] as int? ?? 1000;

    f.unlockedPerks = Set.from(
      ((d['perks'] as List?) ?? []).map((i) => Perk.values[(i as int).clamp(0, Perk.values.length - 1)]),
    );

    f.subSkills = Map<String, int>.from((d['subSkills'] as Map?) ?? {});

    f.history = ((d['history'] as List?) ?? [])
        .map((r) => _recordFromJson(r as Map<String, dynamic>))
        .toList();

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
