import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'crash_log.dart';
import 'fighter.dart';
import 'manager.dart';
import 'peso.dart';
import 'premios.dart';
import 'league.dart';
import 'agent.dart';
import 'shop.dart';
import 'gym.dart';
import 'world_sim.dart';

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
  /// Versión del formato. La partida la lleva escrita para poder migrar.
  /// 3: economía de noviembre de 2026 (los patrocinios se recalculan al cargar).
  /// 4: peso real (el peso corporal de antes no tenía sentido y se reinicia).
  static const int version = 5;

  static const String _key = 'mma_manager_save_v1';

  /// El guardado anterior, por si el último queda ilegible.
  static const String _backupKey = 'mma_manager_save_backup_v1';

  /// Marca de "hay una pelea en marcha", para que cerrar la app a mitad de un
  /// combate que se va perdiendo no sirva para repetirlo.
  static const String _peleaKey = 'mma_manager_fight_running_v1';

  /// Cómo acabó esa pelea, si llegó a terminar antes de cerrarse la app.
  static const String _desenlaceKey = 'mma_manager_fight_result_v1';

  /// La última carga tuvo que tirar de la copia de seguridad.
  static bool cargoLaCopia = false;

  /// El mundo va en su propia clave: pesa mucho más que la partida, se escribe
  /// menos a menudo, y si se corrompe la carrera del jugador sigue intacta.
  static const String _worldKey = 'mma_manager_world_v1';

  static Future<bool> exists() async {
    final p = await SharedPreferences.getInstance();
    return p.containsKey(_key);
  }

  static Future<SaveSummary?> getSummary() async {
    final p = await SharedPreferences.getInstance();
    return _resumen(p.getString(_key)) ?? _resumen(p.getString(_backupKey));
  }

  static SaveSummary? _resumen(String? raw) {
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

  static bool _legible(String raw) {
    try {
      return (jsonDecode(raw) as Map<String, dynamic>).containsKey('fighter');
    } catch (_) {
      return false;
    }
  }

  static Future<void> save(Manager m) async {
    final p = await SharedPreferences.getInstance();
    final anterior = p.getString(_key);
    final nuevo = jsonEncode(_toJson(m));
    if (anterior != null && _legible(anterior)) {
      await p.setString(_backupKey, anterior);
    }
    await p.setString(_key, nuevo);
    if (m.tocaGuardarMundo) {
      await p.setString(_worldKey, jsonEncode(_worldToJson(m)));
      m.marcarMundoGuardado();
    }
  }

  static Manager? _leer(String? raw) {
    if (raw == null) return null;
    try {
      return _fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e, st) {
      // El error se queda en el registro de Ajustes: una partida que no carga
      // es justo lo que hay que poder diagnosticar.
      CrashLog.record(e, st, source: 'save');
      return null;
    }
  }

  static Future<Manager?> load() async {
    final p = await SharedPreferences.getInstance();
    cargoLaCopia = false;
    Manager? m = _leer(p.getString(_key));
    if (m == null) {
      m = _leer(p.getString(_backupKey));
      cargoLaCopia = m != null;
    }
    if (m == null) return null;

    final rawMundo = p.getString(_worldKey);
    if (rawMundo != null) {
      try {
        _restaurarMundo(m, jsonDecode(rawMundo) as Map<String, dynamic>);
      } catch (e, st) {
        // Sin mundo se regenera al entrar. Se pierde la historia de los NPCs,
        // nunca la carrera del jugador.
        CrashLog.record(e, st, source: 'save');
      }
    }
    m.sincronizarDefensas();
    return m;
  }

  static Future<void> marcarPelea(bool enMarcha) async {
    try {
      final p = await SharedPreferences.getInstance();
      if (enMarcha) {
        await p.setBool(_peleaKey, true);
      } else {
        await p.remove(_peleaKey);
        await p.remove(_desenlaceKey);
      }
    } catch (_) {
      // Sin la marca, lo peor que pasa es poder repetir una pelea.
    }
  }

  static Future<void> guardarDesenlace(Map<String, dynamic> desenlace) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_desenlaceKey, jsonEncode(desenlace));
    } catch (_) {
      // Sin él, la pelea se resuelve de nuevo al volver.
    }
  }

  static Future<Map<String, dynamic>?> desenlaceGuardado() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(_desenlaceKey);
      return raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> hayPeleaInterrumpida() async {
    try {
      final p = await SharedPreferences.getInstance();
      return p.getBool(_peleaKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> delete() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_key);
    await p.remove(_backupKey);
    await p.remove(_worldKey);
    await p.remove(_peleaKey);
    await p.remove(_desenlaceKey);
  }

  // ── El mundo ─────────────────────────────────────────────────────────────

  static Map<String, dynamic> _worldToJson(Manager m) {
    final pesos = <String>[];
    final tags = <String>[];
    // El historial de cada peleador va en un número por pelea, con rivales,
    // ligas y métodos en tablas aparte: son unas 15.000 peleas y en listas el
    // mundo guardado pasaba de 320 KB a 720.
    final rivales = <String>[];
    final ligas = <String>[];
    final metodos = <String>[];
    int indice(List<String> lista, String v) {
      final i = lista.indexOf(v);
      if (i >= 0) return i;
      lista.add(v);
      return lista.length - 1;
    }

    return {
      'v': 1,
      'filas': m.mundo
          .map((f) => [
                f.name, f.nickname, f.age,
                indice(pesos, f.weightClass), indice(tags, f.leagueTag),
                f.rank, f.wins, f.losses, f.draws, f.kos, f.subs, f.winStreak,
                f.striking, f.grappling, f.submissions, f.takedownDefense,
                f.power, f.cardio, f.chin, f.discipline, f.injuryProneness,
                f.fightIq, f.charisma, f.talent, f.potentialCap, f.finisherGene,
                f.fightingStyle.index, f.nombreOriginal ?? 0,
                [
                  for (final r in f.history)
                    _empaquetar(r, indice(rivales, r.opponentName),
                        indice(metodos, r.method), indice(ligas, r.leagueName)),
                ],
              ])
          .toList(),
      'pesos': pesos,
      'tags': tags,
      'rivales': rivales,
      'ligas': ligas,
      'metodos': metodos,
      'objetivos': m.objetivosMundo,
      'niveles': m.nivelesMundo,
      'leyendas': m.leyendasRetiradas.map((l) => l.toRow()).toList(),
    };
  }

  static void _restaurarMundo(Manager m, Map<String, dynamic> d) {
    final pesos = (d['pesos'] as List).cast<String>();
    final tags = (d['tags'] as List).cast<String>();
    final rivales = ((d['rivales'] as List?) ?? const []).cast<String>();
    final ligas = ((d['ligas'] as List?) ?? const []).cast<String>();
    final metodos = ((d['metodos'] as List?) ?? const []).cast<String>();
    final filas = d['filas'] as List;

    final mundo = <Fighter>[];
    for (final raw in filas) {
      final r = raw as List;
      final f = Fighter(
        name: r[0] as String, nickname: r[1] as String, age: r[2] as int,
        weightClass: pesos[r[3] as int],
        striking: r[12] as int, grappling: r[13] as int,
        submissions: r[14] as int, takedownDefense: r[15] as int,
        power: r[16] as int, cardio: r[17] as int, chin: r[18] as int,
        discipline: r[19] as int, injuryProneness: r[20] as int,
        fightIq: r[21] as int, charisma: r[22] as int,
      )
        ..leagueTag = tags[r[4] as int]
        ..rank = r[5] as int
        ..wins = r[6] as int
        ..losses = r[7] as int
        ..draws = r[8] as int
        ..kos = r[9] as int
        ..subs = r[10] as int
        ..winStreak = r[11] as int
        ..talent = r[23] as int
        ..potentialCap = r[24] as int
        ..finisherGene = r[25] as int
        ..fightingStyle = FightingStyle.values[r[26] as int]
        ..nombreOriginal = r[27] is String ? r[27] as String : null;
      // Las partidas de antes no guardaban el historial del mundo.
      if (r.length > 28) {
        for (final v in r[28] as List) {
          f.history.add(_desempaquetar(v as int, rivales, metodos, ligas));
        }
      }
      mundo.add(f);
    }

    m.objetivosMundo =
        (d['objetivos'] as Map).map((k, v) => MapEntry(k as String, v as int));
    // Las partidas anteriores no lo guardaban: se toma el nivel de su mundo actual.
    m.nivelesMundo = ((d['niveles'] as Map?) ?? const {})
        .map((k, v) => MapEntry(k as String, (v as num).toDouble()));
    m.leyendasRetiradas
      ..clear()
      ..addAll(((d['leyendas'] as List?) ?? const [])
          .map((r) => LeyendaRetirada.fromRow(r as List)));
    m.initGlobalFighters(mundo);
    m.marcarMundoGuardado();
  }

  static const List<String> _resultados = ['W', 'L', 'D', 'NC'];

  /// Una pelea en un número: de arriba abajo, rival, resultado (2 bits), método
  /// (6), asalto (3), liga (7), año desde 2000 (7), mes (4) y título (1).
  static int _empaquetar(FightRecord r, int rival, int metodo, int liga) {
    int v = rival;
    v = v * 4 + _resultados.indexOf(r.result).clamp(0, 3);
    v = v * 64 + metodo.clamp(0, 63);
    v = v * 8 + r.round.clamp(0, 7);
    v = v * 128 + liga.clamp(0, 127);
    v = v * 128 + (r.ano - 2000).clamp(0, 127);
    v = v * 16 + r.mes.clamp(0, 15);
    return v * 2 + (r.porTitulo ? 1 : 0);
  }

  static FightRecord _desempaquetar(
      int v, List<String> rivales, List<String> metodos, List<String> ligas) {
    int sacar(int base) {
      final int x = v % base;
      v ~/= base;
      return x;
    }

    final bool titulo = sacar(2) == 1;
    final int mes = sacar(16);
    final int ano = sacar(128);
    final int liga = sacar(128);
    final int asalto = sacar(8);
    final int metodo = sacar(64);
    final int resultado = sacar(4);
    return FightRecord(
      opponentName: rivales[v],
      result: _resultados[resultado],
      method: metodos[metodo],
      round: asalto,
      leagueName: ligas[liga],
      ano: ano == 0 ? 0 : 2000 + ano,
      mes: mes,
      porTitulo: titulo,
    );
  }

  // ── Serialización ────────────────────────────────────────────────────────

  static Map<String, dynamic> _toJson(Manager m) => {
    'v': version,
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
    'cuentas': m.cuentasDelAno,
    'anunciosMes': m.anunciosEsteMes,
    'cuentasPasado': m.cuentasAnoPasado,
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
            'peso': m.scheduledFight!.peso,
            'pactados': m.scheduledFight!.kilosPactados,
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
            'peso': m.currentOffer!.peso,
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
    'fighter': _jugadorToJson(m),
    'amateurHistory': m.amateurHistory.map(_recordToJson).toList(),
    'diffGrowthMult': m.difficultyGrowthMult,
    'selectedTrainSkills': m.selectedTrainSkills.toList(),
    'campTrainSkills': m.campTrainSkills.toList(),
    'agentRenewalRejected': m.agentRenewalRejected,
    'bonusReputation': m.bonusReputation,
    'terribleAflRuns': m.terribleAflRuns,
    'currentDiet': m.currentDiet.index,
    'ritmoCorte': m.ritmoDeCorte.index,
    'pesoReciente': m.pesoReciente,
    'fallosDePeso': m.fallosDePeso,
    'anoHacienda': m.anoDeHacienda,
    'subidaObligada': m.subidaObligada,
    'pesaje': m.pesaje == null
        ? null
        : {
            ...m.pesaje!.toJson(),
            'mods': m.modsDeCorte,
            'multa': m.activePursePenalty,
          },
    'lifestyle': m.lifestyle.index,
    'rivals': m.rivals,
    'academyLevel': m.academyLevel,
    'hasPersonalBrand': m.hasPersonalBrand,
    'medicalClearance': m.medicalClearanceWeeksLeft,
    'kotsTrophies': m.kotsTrophies,
    'kotsRound': m.kotsRound,
    'kotsNextOffer': m.kotsNextOffer,
    'trainingSessions': m.trainingSessions,
    'kotsUFARisk': m.kotsUFARisk,
    'pressRating': m.pressRating,
    'unlockedAchievements': m.unlockedAchievements.toList(),
    'rivalryFights': m.rivalryFights,
    'rachaParaVolver': m.rachaParaVolver,
    'palmares': [for (final p in m.palmares) {'ano': p.ano, 'titulo': p.titulo}],
    'reinados': {
      for (final e in m.historiaTitulos.entries)
        e.key: [
          for (final r in e.value)
            {
              'nombre': r.nombre,
              'desdeMes': r.desdeMes,
              'desdeAno': r.desdeAno,
              'hastaMes': r.hastaMes,
              'hastaAno': r.hastaAno,
              'defensas': r.defensas,
            },
        ],
    },
    // Quién lleva cada cinturón. Sin esto, recargar devolvía todos los títulos
    // a los campeones de la base y te quitaba el tuyo.
    'champions': m.leagueChampions.entries
        .map((e) => {
              'key': e.key,
              'acronym': e.value.leagueAcronym,
              'weightClass': e.value.weightClass,
              'name': e.value.fighterName,
              'month': e.value.monthWon,
              'year': e.value.yearWon,
              'defenses': e.value.defenses,
            })
        .toList(),
    'titleClock': m.relojTitulos,
    'investments': m.activeInvestments.map((inv) => {
      'name': inv.name,
      'amount': inv.amountInvested,
      // Las claves son las de antes: las partidas guardadas las siguen leyendo.
      'weeklyReturn': inv.monthlyReturn,
      'weeksLeft': inv.monthsLeft,
      'risk': inv.risk.index,
      'hasLost': inv.hasLost,
    }).toList(),
  };

  /// El jugador tal como es, sin los efectos del pesaje: esos duran un combate,
  /// y guardarlos los volvería permanentes.
  static Map<String, dynamic> _jugadorToJson(Manager m) {
    final j = _fighterToJson(m.currentFighter);
    m.modsDeCorte.forEach((stat, delta) => j[stat] = (j[stat] as int) - delta);
    return j;
  }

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
    'magra': f.masaMagraKg,
    'techoMagra': f.techoMagraKg,
    'cortesExtremos': f.cortesExtremos,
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
    'detalle': r.detalle,
    'ano': r.ano,
    'mes': r.mes,
    'media': r.media,
    'porTitulo': r.porTitulo,
    'bono': r.bono,
  };

  // ── Deserialización ──────────────────────────────────────────────────────

  /// Un número del guardado. Si falta o viene mal, el valor por defecto: una
  /// partida no se pierde entera por un campo.
  static int _i(dynamic v, [int porDefecto = 0]) => v is num ? v.toInt() : porDefecto;

  static Manager _fromJson(Map<String, dynamic> d) {
    final fighter = _fighterFromJson(d['fighter'] as Map<String, dynamic>);

    final m = Manager(
      name: 'Player',
      money: _i(d['money']),
      currentFighter: fighter,
    );

    m.week = _i(d['week']);
    m.month = _i(d['month']);
    m.year = _i(d['year']);
    m.fightsLeftOnContract = _i(d['fightsLeft']);
    m.contractSize = _i(d['contractSize']);
    m.currentContractPurse = _i(d['purse']);
    m.rejectedFights = _i(d['rejected']);
    m.fatigue = (d['fatigue'] as num).toDouble();
    m.injuredWeeks = _i(d['injured']);
    m.weeksSinceLastFight = _i(d['weeksSince']);
    m.isProfessional = (d['isPro'] == true);
    m.amateurFightsCompleted = _i(d['amateurDone']);
    m.firstLeagueOfferSent = d['firstOfferSent'] as bool? ?? false;
    m.promoterSatisfaction = _i(d['promoterSat'], 50);
    m.dwcsCompleted = d['dwcsDone'] as bool? ?? false;    // ← NUEVO
    m.isRetired = d['isRetired'] as bool? ?? false;
    Map<String, int> cuentas(dynamic x) => x is Map
        ? x.map((k, v) => MapEntry(k.toString(), _i(v)))
        : <String, int>{};
    m.cuentasDelAno = cuentas(d['cuentas']);
    m.cuentasAnoPasado = cuentas(d['cuentasPasado']);
    m.anunciosEsteMes = _i(d['anunciosMes']);
    m.retirementReason = d['retirementReason'] as String? ?? '';
    m.retirementAge = _i(d['retirementAge'], 0);
    m.retirementYear = _i(d['retirementYear'], 0);

    for (final raw in (d['champions'] as List?) ?? const []) {
      final c = raw as Map<String, dynamic>;
      m.leagueChampions[c['key'] as String] = LeagueChampion(
        c['acronym'] as String, c['weightClass'] as String, c['name'] as String,
        monthWon: _i(c['month'], 1), yearWon: _i(c['year'], m.year),
      )..defenses = _i(c['defenses'], 0);
    }
    final Map? relojTitulos = d['titleClock'] as Map?;
    relojTitulos?.forEach((k, v) => m.relojTitulos[k as String] = v as int);

    // Hombres de Honor se quitó en noviembre de 2026: quien estaba allí sigue
    // en la AFL, la otra liga española de entrada.
    String? deAntes(String? acr) => acr == 'HDH' ? 'AFL' : acr;
    final acronym = deAntes(d['leagueAcronym'] as String?);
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

    final cornerIdx = (_i(d['cornerIdx'])).clamp(0, availableCorners.length - 1);
    m.currentCorner = availableCorners[cornerIdx];

    final gymIdx = _i(d['gymIdx'], -1);
    if (gymIdx >= 0 && gymIdx < availableGyms.length) m.currentGym = availableGyms[gymIdx];
    final pgName = d['playerGymName'] as String?;
    if (pgName != null) {
      final pg = PlayerGym(name: pgName);
      pg.level = _i(d['playerGymLevel'], 1);
      pg.baseMonthlyMaintenanceCost = _i(d['playerGymMaintCost'], 2000);
      final coachNames = List<String>.from(d['playerGymCoaches'] as List? ?? []);
      pg.coaches.addAll(availableCoaches.where((c) => coachNames.contains(c.name)));
      final facilNames = List<String>.from(d['playerGymFacilities'] as List? ?? []);
      pg.facilities.addAll(availableFacilities.where((f) => facilNames.contains(f.name)));
      m.playerGym = pg;
      m.currentGym = null;
    }

    final staffIdx = (_i(d['staffIdx'])).clamp(0, availableStaff.length - 1);
    m.currentStaff = availableStaff[staffIdx];

    m.difficultyGrowthMult = (d['diffGrowthMult'] as num?)?.toDouble() ?? 0.85;
    m.selectedTrainSkills = Set<String>.from((d['selectedTrainSkills'] as List?) ?? []);
    m.campTrainSkills = Set<String>.from((d['campTrainSkills'] as List?) ?? []);
    m.agentRenewalRejected = d['agentRenewalRejected'] as bool? ?? false;
    m.bonusReputation = _i(d['bonusReputation'], 0);
    m.terribleAflRuns = _i(d['terribleAflRuns'], 0);

    final dietIdx = _i(d['currentDiet'], 0);
    m.currentDiet = DietPlan.values[dietIdx.clamp(0, DietPlan.values.length - 1)];
    final lifestyleIdx = _i(d['lifestyle'], 0);
    m.lifestyle = LifestyleChoice.values[lifestyleIdx.clamp(0, LifestyleChoice.values.length - 1)];
    m.rivals = List<String>.from((d['rivals'] as List?) ?? []);
    m.kotsTrophies = _i(d['kotsTrophies'], 0);
    m.kotsRound = _i(d['kotsRound'], -1);
    m.kotsNextOffer = _i(d['kotsNextOffer'], 0);
    m.trainingSessions = _i(d['trainingSessions'], 0);
    m.kotsUFARisk = d['kotsUFARisk'] as bool? ?? false;
    m.pressRating = _i(d['pressRating'], 30);
    m.unlockedAchievements = Set<String>.from((d['unlockedAchievements'] as List?) ?? []);
    m.rivalryFights = Map<String, int>.from((d['rivalryFights'] as Map?) ?? {});
    m.rachaParaVolver = Map<String, int>.from((d['rachaParaVolver'] as Map?) ?? {});
    m.palmares = [
      for (final raw in (d['palmares'] as List?) ?? const [])
        PremioGanado(_i((raw as Map)['ano'], 0), raw['titulo'] as String? ?? ''),
    ];
    (d['reinados'] as Map?)?.forEach((clave, lista) {
      m.historiaTitulos[clave as String] = [
        for (final raw in lista as List)
          Reinado(
            nombre: (raw as Map)['nombre'] as String? ?? '',
            desdeMes: _i(raw['desdeMes'], 1),
            desdeAno: _i(raw['desdeAno'], m.year),
            hastaMes: _i(raw['hastaMes'], 0),
            hastaAno: _i(raw['hastaAno'], 0),
            defensas: _i(raw['defensas'], 0),
          ),
      ];
    });

    // Restaurar estilo de pelea
    final styleIdx = _i(d['fightingStyle'], 0);
    m.currentFighter.fightingStyle = FightingStyle.values[styleIdx.clamp(0, FightingStyle.values.length - 1)];
    m.academyLevel = _i(d['academyLevel'], 0);
    m.hasPersonalBrand = d['hasPersonalBrand'] as bool? ?? false;
    m.medicalClearanceWeeksLeft = _i(d['medicalClearance'], 0);

    final co = d['currentOffer'];
    if (co is Map<String, dynamic>) {
      m.currentOffer = FightOffer(
        _fighterFromJson(co['opponent'] as Map<String, dynamic>),
        _i(co['week'], m.week),
        _i(co['month'], m.month),
        _i(co['year'], m.year),
        _i(co['purse'], 0),
        peso: co['peso'] as String?,
      );
    }

    final lo = d['leagueOffer'];
    if (lo is Map<String, dynamic>) {
      final acr = deAntes(lo['acronym'] as String?);
      // Si la liga ya no existiera en una versión futura, se descarta la
      // oferta en vez de reventar la carga entera.
      final liga = availableLeagues.where((l) => l.acronym == acr).firstOrNull;
      if (liga != null) {
        m.currentLeagueOffer = LeagueOffer(
          liga,
          _i(lo['fights'], 1),
          _i(lo['purse'], liga.basePurse),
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
        _i(sf['week'], m.week),
        _i(sf['month'], m.month),
        _i(sf['year'], m.year),
        _i(sf['purse'], 0),
        isKotsFight: sf['isKots'] == true,
        peso: sf['peso'] as String?,
      )..kilosPactados = (sf['pactados'] as num?)?.toDouble() ?? 0;
    }

    final investList = (d['investments'] as List?) ?? [];
    for (final raw in investList) {
      final s = raw as Map<String, dynamic>;
      final riskIdx = (_i(s['risk'], 0)).clamp(0, InvestmentRisk.values.length - 1);
      m.activeInvestments.add(Investment(
        s['name'] as String,
        _i(s['amount']),
        _i(s['weeklyReturn']),
        _i(s['weeksLeft']),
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
        _i(s['monthlyIncome']),
        _i(s['minReputation'], 0),
      );
      m.activeSponsors.add(ActiveSponsorContract(
        sponsor,
        _i(s['monthsTotal']),
        _i(s['monthsRemaining']),
        _i(s['monthSigned'], 1),
        _i(s['yearSigned'], 2026),
      ));
    }
    // Los contratos firmados con la economía de antes pagaban la tarifa entera
    // en cualquier liga: en la AFL, 48.000 al mes.
    if (_i(d['v'], 1) < 3) m.reajustarPatrocinios();
    // El peso corporal de antes no medía nada (77 para todos, o 120 con la
    // dieta de definición): se empieza por el típico de la categoría.
    if (_i(d['v'], 1) < 4) m.currentFighter.currentWeightKg = 0;
    m.ritmoDeCorte = RitmoDeCorte.values[_i(d['ritmoCorte'], 1).clamp(0, RitmoDeCorte.values.length - 1)];
    m.pesoReciente = [for (final x in (d['pesoReciente'] as List?) ?? const []) (x as num).toDouble()];
    m.fallosDePeso = _i(d['fallosDePeso'], 0);
    m.anoDeHacienda = _i(d['anoHacienda'], 0);
    m.subidaObligada = d['subidaObligada'] as bool? ?? false;
    // Un pesaje hecho no se repite al volver: sus efectos y su multa siguen.
    final pesajeGuardado = d['pesaje'];
    if (pesajeGuardado is Map<String, dynamic>) {
      m.restaurarPesaje(
        Pesaje.fromJson(pesajeGuardado),
        {for (final e in ((pesajeGuardado['mods'] as Map?) ?? const {}).entries) e.key as String: (e.value as num).toInt()},
        _i(pesajeGuardado['multa'], 0),
      );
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
      age: _i(d['age']),
      weightClass: d['weightClass'] as String,
      striking: _i(d['striking']),
      grappling: _i(d['grappling']),
      submissions: _i(d['submissions']),
      takedownDefense: _i(d['takedownDefense']),
      power: _i(d['power']),
      cardio: _i(d['cardio']),
      chin: _i(d['chin']),
      discipline: _i(d['discipline']),
      injuryProneness: _i(d['injuryProneness']),
      fightIq: _i(d['fightIq']),
      charisma: _i(d['charisma']),
    );

    f.wins = _i(d['wins']);
    f.losses = _i(d['losses']);
    f.draws = _i(d['draws'], 0);
    f.kos = _i(d['kos']);
    f.subs = _i(d['subs']);
    f.winStreak = _i(d['winStreak'], 0);
    f.rank = _i(d['rank']);
    f.maxChin = _i(d['maxChin'], 100);
    f.maxCardio = _i(d['maxCardio'], 100);
    f.maxPower = _i(d['maxPower'], 100);
    // Partidas anteriores al sistema de talento: valores neutros para que no
    // cambie de golpe el ritmo de una carrera ya empezada.
    f.talent = _i(d['talent'], 50);
    f.potentialCap = _i(d['potentialCap'], 84);
    // -1 en partidas viejas: el motor lo deduce del historial
    f.finisherGene = _i(d['finisherGene'], -1);
    f.morale = _i(d['morale'], 100);
    f.perkPoints = _i(d['perkPoints'], 0);
    f.socialMediaFollowers = _i(d['followers'], 1000);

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

    f.titleWins = _i(d['titleWins'], 0);
    f.titleDefenses = _i(d['titleDefenses'], 0);
    f.currentWeightKg = (d['bodyWeight'] as num?)?.toDouble() ?? 0.0;
    // Antes de la versión 5 no había músculo: se calcula de lo que pesaba.
    f.masaMagraKg = (d['magra'] as num?)?.toDouble() ?? 0.0;
    f.techoMagraKg = (d['techoMagra'] as num?)?.toDouble() ?? 0.0;
    f.cortesExtremos = _i(d['cortesExtremos'], 0);

    final chronicList = (d['chronicInjuries'] as List?) ?? [];
    for (final raw in chronicList) {
      final s = raw as Map<String, dynamic>;
      final locIdx = (_i(s['location'], 0)).clamp(0, InjuryLocation.values.length - 1);
      final sevIdx = (_i(s['severity'], 0)).clamp(0, InjurySeverity.values.length - 1);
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
    round: _i(d['round']),
    leagueName: d['league'] as String,
    detalle: d['detalle'] as String? ?? '',
    ano: _i(d['ano'], 0),
    mes: _i(d['mes'], 0),
    media: _i(d['media'], 0),
    porTitulo: d['porTitulo'] as bool? ?? false,
    bono: d['bono'] as String? ?? '',
  );
}