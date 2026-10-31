import 'dart:math';
import 'package:flutter/material.dart';
import 'manager.dart';
import 'fighter.dart';
import 'gym.dart';
import 'league.dart';
import 'agent.dart';
import 'shop.dart';
import 'main.dart';
import 'fight_engine.dart';
import 'fighter_database.dart';
import 'save_game.dart';
import 'widgets/mma_fighter_card.dart';
import 'retirement_screen.dart';
import 'name_overrides.dart';
import 'app_lang.dart';
IconData facilityIconData(String iconName) {
  switch (iconName) {
    case 'sports_mma':        return Icons.sports_mma;
    case 'crop_square':       return Icons.crop_square;
    case 'fitness_center':    return Icons.fitness_center;
    case 'self_improvement':  return Icons.self_improvement;
    case 'hexagon':           return Icons.hexagon;
    case 'accessibility_new': return Icons.accessibility_new;
    case 'directions_run':    return Icons.directions_run;
    case 'sports_gymnastics': return Icons.sports_gymnastics;
    case 'stadium':           return Icons.stadium;
    case 'ac_unit':           return Icons.ac_unit;
    case 'local_hospital':    return Icons.local_hospital;
    case 'severe_cold':       return Icons.severe_cold;
    case 'hot_tub':           return Icons.hot_tub;
    case 'videocam':          return Icons.videocam;
    case 'science':           return Icons.science;
    case 'landscape':         return Icons.landscape;
    default:                  return Icons.build;
  }
}

class HomeScreen extends StatefulWidget {
  final Manager manager;
  final bool showInterstitialOnStart;

  const HomeScreen({
    super.key,
    required this.manager,
    this.showInterstitialOnStart = false,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late List<Fighter> globalFighters;

  int _selectedIndex = 0;

  // --- NUEVO SISTEMA DE ENTRENAMIENTO ---
  // Hasta 2 sub-habilidades seleccionadas para entrenar en la semana normal
  Set<String> get _selectedSubSkills => widget.manager.selectedTrainSkills;
  set _selectedSubSkills(Set<String> v) => widget.manager.selectedTrainSkills = v;

  // Estado del training camp semana a semana
  String _campAction = 'train'; // 'train' | 'sparring' | 'rest'
  Set<String> get _campTrainSubSkills => widget.manager.campTrainSkills;
  set _campTrainSubSkills(Set<String> v) => widget.manager.campTrainSkills = v;
  SparringPartner? _campSparringPartner;

  // Modificadores de estilo aplicados temporalmente durante el combate
  final Map<String, int> _savedStyleStats = {};

  void _applyStyleBoosts(Fighter f) {
    _savedStyleStats.clear();
    f.fightingStyle.fightModifiers.forEach((key, delta) {
      switch (key) {
        case 'striking':        _savedStyleStats['striking'] = f.striking;               f.striking        = (f.striking + delta).clamp(1, 99); break;
        case 'grappling':       _savedStyleStats['grappling'] = f.grappling;             f.grappling       = (f.grappling + delta).clamp(1, 99); break;
        case 'submissions':     _savedStyleStats['submissions'] = f.submissions;         f.submissions     = (f.submissions + delta).clamp(1, 99); break;
        case 'takedownDefense': _savedStyleStats['takedownDefense'] = f.takedownDefense; f.takedownDefense = (f.takedownDefense + delta).clamp(1, 99); break;
        case 'power':           _savedStyleStats['power'] = f.power;                     f.power           = (f.power + delta).clamp(1, 99); break;
        case 'cardio':          _savedStyleStats['cardio'] = f.cardio;                   f.cardio          = (f.cardio + delta).clamp(1, 99); break;
        case 'chin':            _savedStyleStats['chin'] = f.chin;                       f.chin            = (f.chin + delta).clamp(1, 99); break;
        case 'fightIq':         _savedStyleStats['fightIq'] = f.fightIq;                 f.fightIq         = (f.fightIq + delta).clamp(1, 99); break;
      }
    });
  }

  void _revertStyleBoosts(Fighter f) {
    _savedStyleStats.forEach((key, val) {
      switch (key) {
        case 'striking':        f.striking        = val; break;
        case 'grappling':       f.grappling       = val; break;
        case 'submissions':     f.submissions     = val; break;
        case 'takedownDefense': f.takedownDefense = val; break;
        case 'power':           f.power           = val; break;
        case 'cardio':          f.cardio          = val; break;
        case 'chin':            f.chin            = val; break;
        case 'fightIq':         f.fightIq         = val; break;
      }
    });
    _savedStyleStats.clear();
  }

  // Flag para evitar que el diálogo de corte de peso se repita tras la pelea
  bool _weighInDone = false;
  bool _showMoneyAdCard = false;
  String _moneyAdMsg = '';

  // Ranking tab: liga seleccionada
  League? _selectedRankLeague;

  // Social tab: menciones descartadas en esta sesión (no borran el feed, solo ocultan el panel)
  final Set<SocialPost> _dismissedMentions = {}; // índice de mención activa en el panel

  @override
  void initState() {
    super.initState();

    // Red de seguridad para partidas guardadas sin gimnasio: las nuevas ya lo
    // reciben en el constructor de Manager. Antes esto asignaba
    // availableGyms.last = XTREME COUTURE ($7.000/mes, minReputation 90), que
    // arruinaba al jugador en dos meses sin que hubiera hecho nada.
    // Si tienes gimnasio propio, currentGym es null a propósito (save_game lo
    // anula al cargar). No asignar aquí uno de alquiler: advanceWeek() cobra
    // currentGym Y playerGym, así que pagarías las dos cuotas.
    if (widget.manager.currentGym == null && widget.manager.playerGym == null) {
      widget.manager.currentGym = starterGym;
    }

    // Garantizar que campTrainSkills tiene al menos una selección por defecto
    if (widget.manager.campTrainSkills.isEmpty) {
      widget.manager.campTrainSkills.add(kJab);
    }

    globalFighters = generateDatabase();
    // Renombrados del jugador: se aplican a la base recién generada, antes de
    // que el Manager la reparta por ligas. A partir de aquí el resto del
    // juego lee los nombres como siempre y no sabe que esto existe.
    NameOverrides.aplicarAPeleadores(globalFighters);
    widget.manager.initGlobalFighters(globalFighters);

    // Inicializar sub-habilidades del peleador del jugador
    widget.manager.currentFighter.initSubSkills();

    // Guardar nada mas arrancar la carrera. Sin esto, un jugador que crea el
    // peleador y cierra la app antes de su primera accion pierde la partida
    // entera: el autoguardado solo corria al entrenar, pelear o retirarse.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _autoSave();
    });

    if (widget.showInterstitialOnStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) AdService.showInterstitialIfNeeded(context);
      });
    }

    // Si la partida se carga con un evento u oferta pendiente, sacarlo como
    // popup nada más entrar en vez de dejarlo escondido en el scroll.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showNotifPopups();
    });
  }

  /// Guarda automáticamente el estado del juego.
  Future<void> _autoSave() async {
    await SaveGame.save(widget.manager);
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      // Entrar en SOCIAL cuenta como haber leído lo que dicen de ti. Sin
      // esto el aviso del tab no se apagaría nunca, porque ya no hay botón
      // de responder ni de ignorar que lo marcara.
      if (index == 4) _marcarMencionesVistas();
    });
  }

  void _marcarMencionesVistas() {
    final f = widget.manager.currentFighter;
    _dismissedMentions.addAll(widget.manager.socialFeed
        .where((p) => !p.isPlayer && p.content.contains(f.name)));
  }

  // ==========================================================================
  // --- LESIÓN CANCELA PELEA AUTOMÁTICAMENTE ---
  // ==========================================================================
  void _checkInjuryCancelsFight() {
    final m = widget.manager;
    if (m.scheduledFight != null && m.injuredWeeks > 0) {
      int weeksLeft = m.weeksUntilFight();
      if (m.injuredWeeks >= weeksLeft && weeksLeft > 0) {
        m.scheduledFight = null;
        if (mounted) {        }
      }
    }
  }

  // ==========================================================================
  // --- SISTEMA DE PESAJE ANTES DEL COMBATE ---
  // ==========================================================================
  void _showWeighInDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: MmaColors.bgCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
            side: const BorderSide(color: MmaColors.electricYellow, width: 2.0),
          ),
          title: Text(
 t('officialScale'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: MmaColors.electricYellow,
              fontWeight: FontWeight.w900,
              fontSize: 20.0,
              letterSpacing: 1.5,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
 'El pesaje es mañana. Elige cómo afrontarás las últimas 24 horas de deshidratación. Tu decisión marcará el combate.',
                style: TextStyle(color: MmaColors.textSecondary, fontSize: 14.0, height: 1.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24.0),

              // Opción 1: Corte Normal
              _buildWeighInButton(
                label: 'CORTE NORMAL',
                sublabel: t('cutNormalDesc'),
                color: MmaColors.bgSurface,
                icon: Icons.balance,
                onPressed: () {
                  Navigator.of(context).pop();
                  _executeWeighIn(0);
                },
              ),
              const SizedBox(height: 10.0),

              // Opción 2: Corte Extremo
              _buildWeighInButton(
                label: 'CORTE AGRESIVO',
                sublabel: t('cutHardDesc'),
                color: MmaColors.bloodRedDark,
                icon: Icons.whatshot,
                onPressed: () {
                  Navigator.of(context).pop();
                  _executeWeighIn(1);
                },
              ),
              const SizedBox(height: 10.0),

              // Opción 3: Fallar Peso
              _buildWeighInButton(
                label: t('noCutFail'),
                sublabel: t('noCutDesc'),
                color: MmaColors.bgSurface,
                icon: Icons.money_off,
                onPressed: () {
                  Navigator.of(context).pop();
                  _executeWeighIn(2);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWeighInButton({
    required String label,
    required String sublabel,
    required Color color,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(16.0),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16.0),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 16.0),
          child: Row(
            children: [
              Icon(icon, color: MmaColors.textSecondary, size: 20.0),
              const SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: const TextStyle(
                            color: MmaColors.textPrimary,
                            fontWeight: FontWeight.w900,
                            fontSize: 13.0,
                            letterSpacing: 0.8)),
                    const SizedBox(height: 2.0),
                    Text(sublabel,
                        style: const TextStyle(
                            color: MmaColors.textSecondary, fontSize: 11.0)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _executeWeighIn(int aggressionLevel) {
    setState(() {
      _weighInDone = true; // Bloquear re-apertura del diálogo
      widget.manager.attemptWeightCut(aggressionLevel);
    });
    // La pelea se lanza manualmente con el botón "¡A PELEAR!" que
    // aparece tras el pesaje — sin Future.delayed que puede fallar
  }

  // ==========================================================================
  // --- LANZAMIENTO DEL COMBATE Y RESULTADOS ---
  // ==========================================================================
  void _launchFight() {
    if (widget.manager.scheduledFight == null) return;

    Fighter player = widget.manager.currentFighter;
    Fighter opponent = widget.manager.scheduledFight!.opponent;

    _applyStyleBoosts(player); // Activa bonus de estilo durante el combate

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FightScreen(
          playerFighter: player,
          opponentFighter: opponent,
          cornerman: widget.manager.currentCorner,
          referee: widget.manager.assignedReferee,
        ),
      ),
    ).then((resultEngine) {
        _revertStyleBoosts(player); // Revierte los bonus de estilo después del combate
      if (resultEngine != null &&
          resultEngine is FightEngine &&
          resultEngine.isFinished) {
        // MOSTRAR RESULTADOS AL FINALIZAR COMBATE
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            final bool playerWon =
                resultEngine.fightWinner?.name == player.name;
            final bool isDraw = resultEngine.winMethod == 'DRAW';

            return AlertDialog(
              backgroundColor: MmaColors.bgCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0),
                side: BorderSide(
                  color: isDraw
                      ? MmaColors.textMuted
                      : (playerWon
                          ? MmaColors.electricYellow
                          : MmaColors.bloodRed),
                  width: 2.0,
                ),
              ),
              title: Column(
                children: [
                  Icon(
                    isDraw
                        ? Icons.handshake
                        : (playerWon
                            ? Icons.emoji_events
                            : Icons.sentiment_very_dissatisfied),
                    color: isDraw
                        ? MmaColors.textMuted
                        : (playerWon
                            ? MmaColors.electricYellow
                            : MmaColors.bloodRed),
                    size: 40.0,
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    isDraw ? '— EMPATE —' : (playerWon ? '¡VICTORIA!' : 'DERROTA'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isDraw ? MmaColors.textMuted : (playerWon ? MmaColors.electricYellow : MmaColors.bloodRed),
                      fontWeight: FontWeight.w900,
                      fontSize: 22.0,
                      letterSpacing: 2.5,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    t('officialResult'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: MmaColors.textSecondary,
                      fontWeight: FontWeight.w700,
                      fontSize: 11.0,
                      letterSpacing: 2.0,
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Stats oficiales
                    _buildPostFightStats(resultEngine, player, opponent),
                  ],
                ),
              ),
              actions: [
                Center(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MmaColors.electricYellow,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40.0, vertical: 15.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.0),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(
 'CONTINUAR',
                      style: TextStyle(
                        color: MmaColors.bgVoid,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );

        setState(() {
          final bool isKots = widget.manager.scheduledFight?.isKotsFight == true;
          final bool isAmateur = !widget.manager.isProfessional;
          int originalContractSize = widget.manager.contractSize;
          int basePurse = widget.manager.scheduledFight!.basePurse;

          int agentFee = (basePurse *
                  widget.manager.currentAgent.feePercentage) ~/
              100;
          int weightPenalty =
              (basePurse * widget.manager.activePursePenalty) ~/ 100;
          int finalPurse = basePurse - agentFee - weightPenalty;

          final bool playerWonResult =
              resultEngine.fightWinner?.name == player.name;
          final bool isDrawResult = resultEngine.winMethod == 'DRAW';
          String recordResult =
              isDrawResult ? 'D' : (playerWonResult ? 'W' : 'L');

          if (isKots) {
            // ── PELEA KOTS: sin impacto en récord oficial — solo mejoras físicas ──
            // OJO: resolveKotsFight() programa la GRAN FINAL si ganas la
            // semifinal. Antes se hacía `scheduledFight = null` justo después,
            // lo que borraba esa final recién creada y el torneo se quedaba
            // colgado para siempre en la semifinal. Solo se limpia si el
            // torneo ha terminado de verdad.
            widget.manager.resolveKotsFight(playerWonResult, resultEngine.winMethod);
            if (!widget.manager.isInKots) {
              widget.manager.scheduledFight = null;
            }
            _weighInDone = false;
            widget.manager.checkAchievements();
            widget.manager.advanceWeek();
          } else if (isAmateur) {
            // ── PELEA AMATEUR: NO toca wins/losses del récord profesional ──
            widget.manager.resolveAmateurFight(
              playerWonResult,
              FightRecord(
                opponentName: opponent.name,
                result: recordResult,
                method: resultEngine.winMethod,
                round: resultEngine.currentRound,
                leagueName: widget.manager.currentLeague?.name ?? 'Amateur',
              ),
            );
            widget.manager.scheduledFight = null;
            _weighInDone = false;
            widget.manager.advanceWeek();
          } else {
            // ── PELEA PROFESIONAL ──
            // Toda la lógica (dinero, récord, ranking, moral, historial,
            // prensa, contrato) vive en `Manager.resolveProfessionalFight`.
            // Estaba aquí dentro, y eso dejaba lo más importante del juego sin
            // un solo test y hacía imposible simular una carrera sin pintar
            // pantalla. Aquí ya solo quedan los avisos, que sí son de UI.
            final ajuste = widget.manager.resolveProfessionalFight(
              opponent: opponent,
              playerWon: playerWonResult,
              isDraw: isDrawResult,
              winMethod: resultEngine.winMethod,
              round: resultEngine.currentRound,
              finalPurse: finalPurse,
              originalContractSize: originalContractSize,
            );
            _weighInDone = false;

            if (ajuste.perkUnlocked) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(t('perkUnlocked')),
                  backgroundColor: Color(0xFFFFB300),
                  duration: Duration(seconds: 4),
                ));
              });
            }

            final aviso = ajuste.breakthroughNotice;
            if (aviso != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(aviso),
                  backgroundColor: MmaColors.electricYellow,
                  duration: const Duration(seconds: 5),
                ));
              });
            }

            // AD: intersticial tras victoria (probabilidad la decide AdService)
            if (playerWonResult && !isDrawResult) {
              WidgetsBinding.instance.addPostFrameCallback((_) async {
                if (!mounted) return;
                await AdService.showInterstitialIfNeeded(context);
              });
            }
          }
        });
        _autoSave();
      }
    });
  }

  // ==========================================================================
  // --- ACCIONES SEMANALES ---
  // ==========================================================================

  void _doSubSkillTraining() {
    if (_selectedSubSkills.isEmpty) { return; }
    setState(() {
      widget.manager.trainSubSkills(_selectedSubSkills.toList());
      _checkInjuryCancelsFight();
    });
    _postActionChecks();
  }

  void _executeCampWeek() {
    bool didAct = false;
    setState(() {
      if (_campAction == 'train') {
        widget.manager.conductCampWeekTrainingMulti(_campTrainSubSkills.toList());
        didAct = true;
      } else if (_campAction == 'sparring' && _campSparringPartner != null) {
        widget.manager.conductCampWeekSparring(_campSparringPartner!);
        didAct = true;
      } else if (_campAction == 'rest') {
        widget.manager.conductCampWeekRest();
        didAct = true;
      }
      if (didAct) _checkInjuryCancelsFight();
    });
    if (!didAct) return;
    _postActionChecks();
  }

  /// Encadena semanas de camp hasta que haya algo que decidir de verdad.
  ///
  /// Un camp dura 22-35 avances (`_calculateCampWeeks`), y eso son 22-35
  /// pulsaciones idénticas del mismo botón por pelea: el tiempo de juego es
  /// realista, pero repetir el gesto no aporta nada. Esto lo salta sin
  /// regalar nada —cada vuelta ejecuta la MISMA acción de camp elegida, con
  /// sus mismas ganancias y su misma fatiga— y **se para en cuanto aparece
  /// una decisión**: un evento, una oferta, una lesión, o la fatiga alta,
  /// que es justo cuando el jugador querría cambiar a descansar.
  void _skipCampWeeks() {
    final m = widget.manager;
    if (_campAction == 'train' && _campTrainSubSkills.isEmpty) return;

    setState(() {
      // El tope de 40 es una red de seguridad: el camp más largo son 35.
      for (int i = 0; i < 40; i++) {
        if (m.isRetired) break;
        if (m.weeksUntilFight() <= 0) break;
        if (m.pendingEvent != null) break;
        if (m.currentOffer != null || m.currentLeagueOffer != null) break;
        if (m.pendingSponsorOffer != null) break;
        if (m.pendingAgentOffer != null || m.pendingAgentRenewalOffer != null) break;
        if (m.injuredWeeks > 0) break;
        if (m.fatigue >= 50) break; // toca decidir si se descansa

        if (_campAction == 'sparring' && _campSparringPartner != null) {
          m.conductCampWeekSparring(_campSparringPartner!);
        } else if (_campAction == 'rest') {
          m.conductCampWeekRest();
        } else {
          m.conductCampWeekTrainingMulti(_campTrainSubSkills.toList());
        }
        _checkInjuryCancelsFight();
        if (m.scheduledFight == null) break; // la pelea se canceló
      }
    });
    _postActionChecks();
  }

  // El resultado de entrenar no se muestra: el jugador no lo quiere ni
  // como notificación ni como línea fija.

  void _restFatigue() {
    setState(() {
      widget.manager.restFighter();
      _checkInjuryCancelsFight();
    });
    _postActionChecks();
  }

  void _restInjury() {
    setState(() {
      widget.manager.advanceWeek();
    });
    _postActionChecks();
  }

  void _buyItem(ShopItem item) {
    if (widget.manager.money >= item.price) {
      setState(() {
        widget.manager.money -= item.price;
        item.applyEffect(widget.manager.currentFighter);      });
    } else {    }
  }

  // ==========================================================================
  // --- HELPERS DE UI ---
  // ==========================================================================

  Widget _wldBadge(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: color.withValues(alpha: 0.35)),
    ),
    child: Text(text, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w900)),
  );

  /// Tira compacta del peleador para el Dashboard.
  ///
  /// Antes aquí iba la ficha entera con el radar: ocupaba media pantalla y
  /// empujaba la acción diaria y las ofertas hacia abajo, así que cada día
  /// había que scrollear para pulsar el botón de avanzar. La ficha completa
  /// ya está en PERFIL, que es donde se consulta; aquí basta con saber quién
  /// eres y cómo va el récord.
  Widget _buildFighterStrip(Fighter f) {
    final bool esCampeon = f.rank == 0;
    final Color acento =
        esCampeon ? MmaColors.electricYellow : MmaColors.bloodRed;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: MmaColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: acento.withValues(alpha: 0.45), width: 1.5),
      ),
      padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
      // El badge del rango va a la izquierda del nombre y centrado en
      // vertical; el bloque de texto, centrado en el hueco que queda.
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        // Badge del rango con el corte en diagonal de la ficha grande.
        ClipPath(
          clipper: SlantedBadgeClipper(slant: 8.0),
          child: Container(
            alignment: Alignment.center,
            constraints: const BoxConstraints(minWidth: 62),
            padding:
                const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            color: acento,
            child: Text(
              esCampeon ? 'CHAMP' : '#${f.rank == 99 ? "99" : f.rank}',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: esCampeon ? Colors.black : MmaColors.textPrimary,
                fontWeight: FontWeight.w900,
                fontSize: 14.0,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (f.nickname.isNotEmpty)
                Text('"${f.nickname.toUpperCase()}"',
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: MmaColors.electricYellow,
                        fontSize: 10.0,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2.0)),
              Text(f.name.toUpperCase(),
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: MmaColors.textPrimary,
                      fontSize: 19.0,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                      height: 1.15)),
              const SizedBox(height: 2),
              // FittedBox: categoría + récord con letterSpacing no caben en
              // un móvil estrecho al lado del badge.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(f.weightClass.toUpperCase(),
                      maxLines: 1,
                      style: const TextStyle(
                          color: MmaColors.textSecondary,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8)),
                  const SizedBox(width: 7),
                  const Text('•',
                      style: TextStyle(color: MmaColors.bloodRed)),
                  const SizedBox(width: 7),
                  Text(
                      '${f.wins}-${f.losses}-${f.draws}'
                      '  (${f.kos} KO, ${f.subs} SUB)',
                      maxLines: 1,
                      style: const TextStyle(
                          color: MmaColors.cyberCyan,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5)),
                ]),
              ),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _buildStatusBar(Color fatigueColor, Color moraleColor) {
    final fat = widget.manager.fatigue.toInt();
    final mor = widget.manager.currentFighter.morale;
    final String morLabel = mor < 40 ? 'BAJA' : (mor < 70 ? 'REGULAR' : 'ALTA');
    final String morWarning = mor < 40 ? '  ·  Bajo rendimiento en combate' : '';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: MmaColors.bgCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: MmaColors.borderDark),
      ),
      child: Row(children: [
        Icon(Icons.local_fire_department, color: fatigueColor, size: 13),
        const SizedBox(width: 5),
        Text('FATIGA', style: const TextStyle(color: MmaColors.textMuted, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)),
        const SizedBox(width: 5),
        Text('$fat%', style: TextStyle(color: fatigueColor, fontSize: 12, fontWeight: FontWeight.w900)),
        Container(width: 1, height: 18, color: MmaColors.borderDark, margin: const EdgeInsets.symmetric(horizontal: 10)),
        Icon(Icons.sentiment_satisfied_alt, color: moraleColor, size: 13),
        const SizedBox(width: 5),
        Text('MORAL', style: const TextStyle(color: MmaColors.textMuted, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)),
        const SizedBox(width: 5),
        Text('$morLabel', style: TextStyle(color: moraleColor, fontSize: 12, fontWeight: FontWeight.w900)),
        if (morWarning.isNotEmpty)
          Text(morWarning, style: TextStyle(color: MmaColors.bloodRed, fontSize: 9)),
      ]),
    );
  }

  Widget _buildWinStreakBanner(int streak) {
    final Color streakColor = streak >= 7
        ? const Color(0xFFFFB300)
        : streak >= 5
            ? MmaColors.cyberCyan
            : MmaColors.cyberCyan.withValues(alpha: 0.80);
    final String label = streak >= 10
        ? '🏆 RACHA LEGENDARIA — $streak VICTORIAS'
        : streak >= 7
            ? '🔥 EN LLAMAS — $streak VICTORIAS SEGUIDAS'
            : streak >= 5
                ? '💥 EN RACHA — $streak VICTORIAS SEGUIDAS'
                : '⚡ RACHA — $streak VICTORIAS SEGUIDAS';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: streakColor.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: streakColor.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.local_fire_department, color: streakColor, size: 16),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(color: streakColor, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
        ],
      ),
    );
  }

  Widget _buildContractStat(String label, String value) {
    return Column(children: [
      Text(value,
          style: const TextStyle(
              color: MmaColors.textPrimary, fontWeight: FontWeight.w900, fontSize: 16.0)),
      const SizedBox(height: 2.0),
      Text(label,
          style: const TextStyle(color: MmaColors.textMuted, fontSize: 10.0)),
    ]);
  }

  Widget _campTabButton(String label, String action, IconData icon) {
    bool selected = _campAction == action;
    final Color bgColor = action == 'sparring'
        ? MmaColors.bgCard
        : action == 'rest'
            ? MmaColors.bgCard
            : MmaColors.bgCard;
    final Color borderColor = action == 'sparring'
        ? MmaColors.bloodRed
        : action == 'rest'
            ? MmaColors.cyberCyan
            : MmaColors.bloodRed;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() { _campAction = action; }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          decoration: BoxDecoration(
            color: selected ? bgColor.withValues(alpha: 0.9) : MmaColors.bgCard,
            borderRadius: BorderRadius.circular(12.0),
            border: Border.all(
              color: selected ? borderColor : MmaColors.borderDark,
              width: selected ? 2.0 : 1.0,
            ),
            boxShadow: selected
                ? [BoxShadow(color: borderColor.withValues(alpha: 0.35),
                    blurRadius: 8, spreadRadius: 0)]
                : [],
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: selected ? MmaColors.textPrimary : MmaColors.textMuted, size: 18.0),
            const SizedBox(height: 4.0),
            Text(label, style: TextStyle(
              color: selected ? MmaColors.textPrimary : MmaColors.textMuted,
              fontSize: 10.0,
              fontWeight: selected ? FontWeight.w900 : FontWeight.normal,
              letterSpacing: 0.5)),
          ]),
        ),
      ),
    );
  }


  Widget _buildDetailedStat(
      String label, int value, int maxValue, Color color) {
    final double pct = (maxValue > 0 ? value.toDouble() / maxValue : 0.0).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            child: Text(
              label.toUpperCase(),
              style: const TextStyle(
                color: MmaColors.textSecondary,
                fontWeight: FontWeight.w700,
                fontSize: 10.5,
                letterSpacing: 1.0,
              ),
            ),
          ),
          Expanded(
            child: Stack(children: [
              Container(
                height: 12,
                decoration: BoxDecoration(
                  color: MmaColors.bgSurface,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: MmaColors.borderDark),
                ),
              ),
              FractionallySizedBox(
                widthFactor: pct,
                child: Container(
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [BoxShadow(color: color.withValues(alpha: 0.45), blurRadius: 6)],
                  ),
                ),
              ),
            ]),
          ),
          const SizedBox(width: 10),
          Container(
            width: 42, height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: color.withValues(alpha: 0.4)),
            ),
            child: Text('$value', style: TextStyle(
              color: color, fontSize: 11.5, fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }


  // ==========================================================================
  // ══════════════════════════════════════════════════════════════════════
  // TUTORIAL / GUÍA DEL JUEGO
  // ══════════════════════════════════════════════════════════════════════
  // ── Rival stat row for ad-unlocked info dialog ──────────────────────
  Widget _rivalStatRow(String label, int value) {
    final pct = value / 100.0;
    Color barColor = value >= 75
        ? MmaColors.bloodRed : value >= 55
        ? const Color(0xFFFFB300) : MmaColors.cyberCyan;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        SizedBox(width: 80, child: Text(label, style: const TextStyle(
            color: MmaColors.textSecondary, fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.5))),
        Expanded(child: Stack(
          children: [
            Container(
              height: 10,
              decoration: BoxDecoration(
                color: MmaColors.bgSurface,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: MmaColors.borderDark),
              ),
            ),
            FractionallySizedBox(
              widthFactor: pct,
              child: Container(
                height: 10,
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(5),
                  boxShadow: [BoxShadow(color: barColor.withValues(alpha: 0.5), blurRadius: 4)],
                ),
              ),
            ),
          ],
        )),
        const SizedBox(width: 10),
        Container(
          width: 34, height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: barColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: barColor.withValues(alpha: 0.4)),
          ),
          child: Text('$value', style: TextStyle(
              color: barColor, fontSize: 11, fontWeight: FontWeight.w900)),
        ),
      ]),
    );
  }

  // ── Notificaciones ocasionales de anuncio ───────────────────────────────
  // Aparece raramente (~5% de los avances) cuando el dinero es bajo
  void _maybeShowAdNotification() {
    final rng = Random();
    // Salia demasiado. Baja del 5% al 1% por avance y solo con el saldo
    // realmente bajo, no con 50.000 en la cuenta.
    if (rng.nextInt(100) >= 1) return;
    if (widget.manager.money > 8000) return;
    if (_showMoneyAdCard) return; // Ya hay una activa
    final msgs = [
      'Tu saldo está bajo. Un vídeo de 5 segundos te da monedas extra.',
      '¿Necesitas más efectivo? Hay una forma rápida de conseguirlo.',
      'Consigue monedas extra viendo un breve anuncio.',
      'Dinero escaso. Un anuncio puede cambiar tu situación.',
    ];
    setState(() {
      _showMoneyAdCard = true;
      _moneyAdMsg = msgs[rng.nextInt(msgs.length)];
    });
  }

  // ── Límite de deuda: si < -5000 fuerza ver un anuncio ─────────────────
  // ── Chequeos post-acción: deuda y notificaciones ─────────────────────
  void _postActionChecks() {
    _autoSave();
    // Usar addPostFrameCallback para mostrar diálogos DESPUÉS del rebuild
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // El fin de carrera manda sobre cualquier otra notificación: si el
      // peleador se ha retirado esta semana no tiene sentido ofrecerle
      // patrocinios ni rescates de deuda.
      if (widget.manager.isRetired) {
        _goToRetirement();
        return;
      }
      if (widget.manager.money <= -5000) {
        _showDebtRescueDialog();
      } else {
        _maybeShowAdNotification();
        _showNotifPopups();
      }
    });
  }

  // ==========================================================================
  // --- RESOLUCIÓN DE EVENTOS ---
  //
  // Antes la UI llamaba directamente a `ev.onOptionA(manager)` y hacía un
  // setState. Como los handlers no devolvían nada, el jugador elegía y no veía
  // absolutamente nada: si el efecto era +2 de disciplina, parecía que el
  // botón estaba roto. Ahora el manager devuelve el texto de lo que ha pasado
  // y se enseña en un diálogo antes de seguir.
  // ==========================================================================

  /// Resultado pendiente de leer. Se enseña como tarjeta dentro del
  /// Dashboard, igual que el evento: aquí no hay diálogos.
  String _resultadoTexto = '';
  String _resultadoTitulo = '';

  void _resolveEvent({required bool optionA}) {
    final m = widget.manager;
    final String titulo = m.pendingEvent?.title ?? '';
    final String resultado = m.resolveEvent(optionA: optionA);
    if (!mounted) return;
    setState(() {
      _resultadoTitulo = titulo;
      _resultadoTexto = resultado;
    });
    _postActionChecks();
  }

  /// Tarjeta con lo que ha pasado tras decidir. Mismo chasis que el evento.
  Widget _buildOutcomeCard() {
    if (_resultadoTexto.isEmpty) return const SizedBox.shrink();
    return _decisionCard(
      etiqueta: 'RESULTADO',
      icono: Icons.check_circle_outline,
      titulo: _resultadoTitulo.isEmpty ? 'Lo que ha pasado' : _resultadoTitulo,
      descripcion: _resultadoTexto,
      opcionA: 'ENTENDIDO',
      onA: () => setState(() {
        _resultadoTexto = '';
        _resultadoTitulo = '';
      }),
    );
  }

  // ==========================================================================
  // --- FIN DE CARRERA ---
  // ==========================================================================

  bool _retirementShown = false;

  /// Lleva a la pantalla de legado. El flag evita que un segundo
  /// `_postActionChecks` (autoguardado, rebuild) apile dos veces la pantalla.
  void _goToRetirement() {
    if (_retirementShown || !mounted) return;
    _retirementShown = true;
    final resumen = widget.manager.buildCareerSummary();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => RetirementScreen(resumen: resumen)),
      (route) => false,
    );
  }

  /// Bloque de fin de carrera al pie del PERFIL: el aviso de que el cuerpo
  /// empieza a pasar factura y el botón de colgar los guantes. Solo aparece
  /// cuando ya eres profesional; un amateur no tiene nada que retirar.
  Widget _buildEndOfCareerBlock() {
    final m = widget.manager;
    if (!m.isProfessional || m.isRetired) return const SizedBox.shrink();
    final aviso = m.retirementWarning;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (aviso != null)
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: MmaColors.bloodRed.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: MmaColors.bloodRed.withValues(alpha: 0.35), width: 1),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.hourglass_bottom,
                color: MmaColors.bloodRed, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t('clockRunning'),
                        style: TextStyle(
                            color: MmaColors.bloodRed,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5)),
                    const SizedBox(height: 4),
                    Text(aviso,
                        style: const TextStyle(
                            color: MmaColors.textSecondary,
                            fontSize: 12,
                            height: 1.35)),
                  ]),
            ),
          ]),
        ),
      SizedBox(
        height: 42,
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: MmaColors.textMuted,
            side: const BorderSide(color: MmaColors.borderDark),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: const BorderSide(color: MmaColors.borderDark)),
          ),
          onPressed: _confirmRetire,
          icon: const Icon(Icons.flag_outlined, size: 15),
          label: Text(t('hangGloves'),
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8)),
        ),
      ),
    ]);
  }

  /// Retirada voluntaria: colgar los guantes cuando el jugador quiera.
  Future<void> _confirmRetire() async {
    final m = widget.manager;
    // Misma forma que cualquier otra decisión del juego, con el acento en rojo
    // porque no tiene vuelta atrás.
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: MmaColors.bgVoid.withValues(alpha: 0.94),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        // Arriba, no en el centro: es donde el jugador ya está mirando.
        alignment: Alignment.topCenter,
        insetPadding: const EdgeInsets.fromLTRB(14, 18, 14, 40),
        child: SingleChildScrollView(
          child: _decisionCard(
            etiqueta: 'RETIRADA',
            icono: Icons.flag_outlined,
            acento: MmaColors.bloodRed,
            titulo: '¿Colgar los guantes?',
            descripcion:
                'Te retirarías a los ${m.currentFighter.age} años con un '
                'récord de ${m.currentFighter.wins}-${m.currentFighter.losses}.'
                '\n\nEsto termina la carrera. No hay vuelta atrás.',
            opcionA: 'RETIRARME',
            opcionB: 'SEGUIR PELEANDO',
            onA: () => Navigator.pop(ctx, true),
            onB: () => Navigator.pop(ctx, false),
          ),
        ),
      ),
    );
    if (ok != true || !mounted) return;
    m.retire('Te retiras en tus propios términos, sin que nadie te empuje.',
        voluntaria: true);
    await _autoSave();
    if (!mounted) return;
    _goToRetirement();
  }

  // ==========================================================================
  // --- NOTIFICACIONES COMO POPUP CENTRADO ---
  // Antes eran tarjetas dentro del scroll del Dashboard: si estabas abajo
  // tenías que deslizar hacia arriba para verlas. Ahora salen centradas sobre
  // la pantalla, igual que el diálogo de deuda. La tarjeta inline se mantiene
  // detrás como respaldo: ambas dependen de la misma condición, así que
  // desaparecen a la vez y ninguna notificación queda inaccesible.
  // ==========================================================================


  /// Ya no queda nada que enseñar en popup.
  ///
  /// Los eventos se resuelven en su tarjeta dentro del Dashboard, y las
  /// ofertas de pelea, de liga, de representante y la tarjeta opcional de
  /// dinero siempre fueron inline. El único diálogo que sobrevive es el
  /// rescate de deuda, que es bloqueante por definición y va aparte.
  Future<void> _showNotifPopups() async {
    if (mounted) setState(() {});
  }

  // ==========================================================================
  // --- INFORME DE OJEADORES ---
  // El talento de la carrera está sorteado y oculto. No se enseña el número:
  // se va revelando a medida que el peleador acumula sesiones de trabajo, que
  // es cuando en la vida real un gimnasio empieza a saber lo que tiene entre
  // manos. Antes de eso el informe es honestamente vago.
  // ==========================================================================
  Widget _buildScoutingCard() {
    final m = widget.manager;
    final f = m.currentFighter;
    final int sesiones = m.trainingSessions;
    const int kVago = 20;   // por debajo: nadie se moja
    const int kClaro = 55;  // por encima: veredicto firme

    final bool revelado = sesiones >= kVago;
    final bool firme = sesiones >= kClaro;

    final Color accent = !revelado
        ? MmaColors.textMuted
        : f.talent >= 72
            ? MmaColors.electricYellow
            : f.talent >= 42
                ? MmaColors.cyberCyan
                : const Color(0xFFFF8C00);

    final String veredicto = !revelado
        ? 'EVALUANDO'
        : firme
            ? f.talentGrade
            : '${f.talentGrade} (provisional)';

    final String texto = !revelado
        ? 'Llevas $sesiones ${sesiones == 1 ? "sesión" : "sesiones"} de trabajo. '
            'Aún es pronto para que nadie se moje sobre tu techo. '
            'Entrena ${kVago - sesiones} más y los entrenadores empezarán a opinar.'
        : firme
            ? 'Tras $sesiones sesiones, en el gimnasio lo tienen claro: tu '
                'capacidad de asimilar trabajo es ${f.talentGrade.toLowerCase()}. '
                'Cada carrera reparte una mano distinta, y esta es la tuya.'
            : 'Con $sesiones sesiones ya se intuye algo, pero es pronto para '
                'firmarlo. Sigue trabajando y el informe se cerrará.';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: MmaColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.45), width: 1.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: MmaColors.bgSurface,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(13), topRight: Radius.circular(13)),
            border: Border(bottom: BorderSide(color: MmaColors.borderDark)),
          ),
          child: Row(children: [
            Icon(Icons.auto_awesome, color: accent, size: 15),
            const SizedBox(width: 8),
            const Text('POTENCIAL', style: TextStyle(
                color: MmaColors.textSecondary, fontSize: 10,
                fontWeight: FontWeight.w900, letterSpacing: 2)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: accent.withValues(alpha: 0.5)),
              ),
              child: Text(veredicto, style: TextStyle(
                  color: accent, fontSize: 10, fontWeight: FontWeight.w900,
                  letterSpacing: 1)),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(texto, style: const TextStyle(
                color: MmaColors.textSecondary, fontSize: 12, height: 1.45)),
            if (firme) ...[
              const SizedBox(height: 10),
              Row(children: [
                Icon(Icons.trending_up, color: accent, size: 13),
                const SizedBox(width: 7),
                Expanded(child: Text(
                  'Techo natural en torno a ${f.potentialCap}. Pasado ese punto '
                  'cada mejora cuesta cinco veces más trabajo.',
                  style: const TextStyle(
                      color: MmaColors.textMuted, fontSize: 11, height: 1.35),
                )),
              ]),
            ],
          ]),
        ),
      ]),
    );
  }

  // La crónica "ESTOS DÍAS" se ha quitado del Dashboard a petición del
  // jugador: ocupaba alto y empujaba el botón de descansar fuera de pantalla.
  // Los momentos siguen ocurriendo y siguen moviendo fatiga, moral y stats
  // (Manager.recentMoments los guarda); simplemente ya no se listan aquí.

  /// Chasis comun de las tarjetas del Dashboard: banda de cabecera con color
  /// de acento, etiqueta en mayusculas y cuerpo debajo.
  ///
  /// Las tarjetas habian ido creciendo cada una por su lado: la de oferta de
  /// pelea usaba radio 16, borde de 1,5 y un `Divider` bajo el titulo; las de
  /// representante radio 12 y una banda fina; la de evento otra cosa. Ahora
  /// todas cuelgan de aqui y del `_decisionCard`, que comparte el mismo
  /// chasis. Cambiar el aspecto del juego es cambiar estos dos sitios.
  Widget _panelCard({
    required String etiqueta,
    required IconData icono,
    required Color acento,
    required List<Widget> children,
    String? extra,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: MmaColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: acento.withValues(alpha: 0.45), width: 1.5),
        boxShadow: [
          BoxShadow(
              color: acento.withValues(alpha: 0.10),
              blurRadius: 12,
              spreadRadius: 1)
        ],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: MmaColors.bgSurface,
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(13), topRight: Radius.circular(13)),
            border: Border(bottom: BorderSide(color: MmaColors.borderDark)),
          ),
          child: Row(children: [
            Icon(icono, color: acento, size: 16),
            const SizedBox(width: 8),
            Text(etiqueta,
                style: TextStyle(
                    color: acento,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2)),
            if (extra != null) ...[
              const SizedBox(width: 8),
              Container(width: 1, height: 12, color: MmaColors.borderDark),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(extra.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: MmaColors.textPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1))),
            ],
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children),
        ),
      ]),
    );
  }

  /// LA forma de una decision en el juego. Una sola.
  ///
  /// El jugador pidio que todas las decisiones se presenten igual, salvo las
  /// excepciones ya acordadas: las ofertas de pelea, las del representante y
  /// la tarjeta opcional de dinero se quedan inline en el Dashboard, y el
  /// rescate de deuda sigue siendo un dialogo bloqueante aparte. Antes cada
  /// sitio se dibujaba su propia interfaz —la retirada usaba un AlertDialog
  /// gris que no se parecia en nada al resto— y ahora todo lo que sea
  /// "elige A o B" pasa por aqui.
  Widget _decisionCard({
    required String etiqueta,
    required IconData icono,
    required String titulo,
    required String descripcion,
    required String opcionA,
    required VoidCallback onA,
    // Sin segunda opción la tarjeta sirve igual para lo que no se puede
    // rechazar, como el rescate de deuda: misma forma, un solo botón.
    String? opcionB,
    VoidCallback? onB,
    Color acento = const Color(0xFFFFB300),
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: MmaColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: acento.withValues(alpha: 0.45), width: 1.5),
        boxShadow: [
          BoxShadow(
              color: acento.withValues(alpha: 0.12),
              blurRadius: 14,
              spreadRadius: 1)
        ],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: MmaColors.bgSurface,
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(13), topRight: Radius.circular(13)),
            border: Border(bottom: BorderSide(color: MmaColors.borderDark)),
          ),
          child: Row(children: [
            Icon(icono, color: acento, size: 16),
            const SizedBox(width: 8),
            Text(etiqueta,
                style: TextStyle(
                    color: acento,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2)),
            const SizedBox(width: 8),
            Container(width: 1, height: 12, color: MmaColors.borderDark),
            const SizedBox(width: 8),
            Expanded(
                child: Text(titulo.toUpperCase(),
                    style: const TextStyle(
                        color: MmaColors.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1))),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(descripcion,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: MmaColors.textSecondary, fontSize: 13, height: 1.5)),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: onA,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  color: acento.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: acento.withValues(alpha: 0.45)),
                ),
                alignment: Alignment.center,
                child: Text(opcionA,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: acento,
                        fontWeight: FontWeight.w800,
                        fontSize: 13)),
              ),
            ),
            if (opcionB != null) ...[
              const SizedBox(height: 8),
              GestureDetector(
                onTap: onB,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  decoration: BoxDecoration(
                    color: MmaColors.bgSurface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: MmaColors.borderDark),
                  ),
                  alignment: Alignment.center,
                  child: Text(opcionB,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: MmaColors.textMuted,
                          fontWeight: FontWeight.w600,
                          fontSize: 12)),
                ),
              ),
            ],
          ]),
        ),
      ]),
    );
  }

  /// Tarjeta del evento aleatorio pendiente. Se usa inline en el Dashboard y
  /// dentro del popup centrado.
  Widget _buildPendingEventCard() {
    final ev = widget.manager.pendingEvent;
    if (ev == null) return const SizedBox.shrink();
    // Hay eventos que no son una elección: el de campeón mundial amateur, por
    // ejemplo, trae las dos opciones con el MISMO texto y salían dos botones
    // idénticos uno encima de otro. Cuando ambas coinciden se pinta uno solo.
    final bool esUnica = ev.optionA == ev.optionB;
    return _decisionCard(
      etiqueta: 'EVENTO',
      icono: Icons.campaign,
      titulo: ev.title,
      descripcion: ev.description,
      opcionA: ev.optionA,
      opcionB: esUnica ? null : ev.optionB,
      onA: () => _resolveEvent(optionA: true),
      onB: esUnica ? null : () => _resolveEvent(optionA: false),
    );
  }

  // ── Diálogo de rescate bloqueante — no se puede cerrar sin ver el ad ──
  void _showDebtRescueDialog() {
    if (!mounted) return;
    final rep = widget.manager.currentFighter.reputation
        + widget.manager.currentAgent.reputationBonus;
    final int reward = rep >= 80 ? 50000
        : rep >= 60 ? 40000
        : rep >= 40 ? 30000
        : rep >= 20 ? 20000
        : 10000;
    final String rewardLabel = '+\$${(reward / 1000).toStringAsFixed(0)}K';
    // Misma forma que el resto de decisiones, pero sin segunda opcion y sin
    // salida: aqui no hay eleccion que tomar, la carrera esta bloqueada hasta
    // que entre dinero.
    showDialog(
      context: context,
      barrierDismissible: false, // NO se puede cerrar tocando fuera
      barrierColor: MmaColors.bgVoid.withValues(alpha: 0.94),
      builder: (ctx) => PopScope(
        canPop: false, // Bloquear boton atras
        child: Dialog(
          backgroundColor: Colors.transparent,
          alignment: Alignment.topCenter,
          insetPadding: const EdgeInsets.fromLTRB(14, 18, 14, 40),
          child: SingleChildScrollView(
            child: _decisionCard(
              etiqueta: t('criticalDebt'),
              icono: Icons.warning_amber_rounded,
              acento: MmaColors.bloodRed,
              titulo: 'Sin fondos',
              descripcion:
                  'Has alcanzado el límite de deuda. Necesitas fondos de '
                  'emergencia para continuar tu carrera.\n\n'
                  'Tu reputación ($rep) te da $rewardLabel.',
              opcionA: 'VER ANUNCIO — RECIBIR $rewardLabel',
              onA: () async {
                await AdService.showRewarded(
                  context,
                  title: t('financialRescue'),
                  description:
                      'Tu carrera está en riesgo. Este anuncio te saca de la deuda.',
                  rewardLabel: rewardLabel,
                  onRewarded: () => setState(() {
                    widget.manager.money += reward;
                  }),
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
            ),
          ),
        ),
      ),
    );
  }


  // ── Inline ad card — misma estética que ofertas de agente ─────────────
  Widget _buildMoneyAdCard(Color cardColor) {
    final rep = widget.manager.currentFighter.reputation
        + widget.manager.currentAgent.reputationBonus;
    final reward = AdService.coinsReward(rep);
    final String rewardLabel = reward >= 1000
        ? '+\$${(reward / 1000).toStringAsFixed(0)}K'
        : '+\$$reward';
    return Container(
      margin: const EdgeInsets.only(bottom: 8.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: MmaColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFB300).withValues(alpha:0.45)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.monetization_on, color: Color(0xFFFFB300), size: 15),
          const SizedBox(width: 8),
          Text(t('extraIncome'), style: TextStyle(
              color: Color(0xFFFFB300), fontSize: 10,
              fontWeight: FontWeight.w900, letterSpacing: 1.5)),
          const Spacer(),
          GestureDetector(
            onTap: () => setState(() => _showMoneyAdCard = false),
            child: const Icon(Icons.close, color: MmaColors.textMuted, size: 16),
          ),
        ]),
        const SizedBox(height: 6),
        Text(_moneyAdMsg, style: const TextStyle(
            color: MmaColors.textPrimary, fontSize: 13, height: 1.4)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: OutlinedButton(
            onPressed: () => setState(() => _showMoneyAdCard = false),
            style: OutlinedButton.styleFrom(
              foregroundColor: MmaColors.textMuted,
              side: const BorderSide(color: MmaColors.borderDark),
              visualDensity: VisualDensity.compact,
            ),
            child: Text(t('notNow')),
          )),
          const SizedBox(width: 8),
          Expanded(child: ElevatedButton.icon(
            icon: const Icon(Icons.play_circle_outline, size: 16),
            label: Text(rewardLabel, style: const TextStyle(
                fontWeight: FontWeight.w900, letterSpacing: 0.5)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFB300),
              foregroundColor: MmaColors.bgVoid,
              visualDensity: VisualDensity.compact,
            ),
            onPressed: () async {
              await AdService.showRewarded(
                context,
                title: t('extraCoins'),
                description: _moneyAdMsg,
                rewardLabel: rewardLabel,
                onRewarded: () => setState(() {
                  widget.manager.money += reward;
                  _showMoneyAdCard = false;
                }),
              );
            },
          )),
        ]),
      ]),
    );
  }

  // ── Universal section header with icon + cyan marker ──────────────────
  Widget _secHeader(String label, IconData icon, {Color? iconColor}) {
    final ic = iconColor ?? MmaColors.bloodRed;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 9.0),
        decoration: BoxDecoration(
          color: MmaColors.bgCard,
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(color: ic.withValues(alpha: 0.25)),
          boxShadow: [BoxShadow(color: ic.withValues(alpha: 0.08), blurRadius: 10, spreadRadius: 1)],
        ),
        child: Row(children: [
          Container(
            width: 5, height: 22,
            decoration: BoxDecoration(
              color: ic,
              borderRadius: BorderRadius.circular(3),
              boxShadow: [BoxShadow(color: ic.withValues(alpha:0.6), blurRadius: 8, spreadRadius: 1)],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: ic.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: ic, size: 13),
          ),
          const SizedBox(width: 10),
          // Expanded + ellipsis: nombres largos de liga ("PROFESSIONAL FIGHTERS
          // LEAGUE (PFL)") desbordaban la Row con letterSpacing 3.0
          Expanded(
            child: Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: MmaColors.textPrimary,
                fontSize: 11.0,
                fontWeight: FontWeight.w900,
                letterSpacing: 3.0,
              )),
          ),
          const SizedBox(width: 8),
          Container(width: 30, height: 1, color: ic.withValues(alpha: 0.3)),
        ]),
      ),
    );
  }

  void _showTutorial() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _TutorialSheet(),
    );
  }

  // --- BUILD PRINCIPAL ---
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    Fighter f = widget.manager.currentFighter;
    const Color bgColor    = MmaColors.bgVoid;
    const Color cardColor  = MmaColors.bgCard;

    int weeksToFight = widget.manager.weeksUntilFight();
    bool isFightWeek =
        widget.manager.scheduledFight != null && weeksToFight <= 0;
    bool isInjured = widget.manager.injuredWeeks > 0;

    Color fatigueColor = widget.manager.fatigue > 75.0
        ? MmaColors.bloodRed
        : (widget.manager.fatigue > 40.0
            ? const Color(0xFFFF8C00)
            : MmaColors.cyberCyan);
    Color moraleColor = f.morale < 40
        ? MmaColors.bloodRed
        : (f.morale < 70 ? const Color(0xFFFFB300) : MmaColors.cyberCyan);

    // -------------------------------------------------------------------------
    // PANEL DINERO / FECHA
    // -------------------------------------------------------------------------
    // Panel superior compacto: saldo + fecha + seguidores en una sola línea
    Widget panelDinero = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: MmaColors.bgCard,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: const Color(0xFFFFB300).withValues(alpha: 0.3), width: 1.0),
        boxShadow: [
          BoxShadow(color: const Color(0xFFFFB300).withValues(alpha: 0.07), blurRadius: 12, spreadRadius: 1),
          BoxShadow(color: MmaColors.bgVoid.withValues(alpha: 0.4), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.account_balance_wallet,
              color: Color(0xFFFFB300), size: 15.0),
          const SizedBox(width: 6.0),
          // Dinero formateado para que quepa siempre
          Builder(builder: (_) {
            final m = widget.manager.money;
            final String txt = m >= 1000000
                ? '\$${(m / 1000000).toStringAsFixed(1)}M'
                : m >= 10000
                    ? '\$${(m / 1000).toStringAsFixed(1)}K'
                    : '\$$m';
            return Text(txt, style: const TextStyle(
              fontSize: 16.0, color: Color(0xFFFFB300),
              fontWeight: FontWeight.w900, letterSpacing: 0.5));
          }),
          const SizedBox(width: 8),
          // AD: badge compacto con ícono + texto
          Builder(builder: (ctx) {
            final int rep = widget.manager.currentFighter.reputation + widget.manager.currentAgent.reputationBonus;
            final int reward = AdService.coinsReward(rep);
            final String rewardTxt = reward >= 1000
                ? '+\$${(reward/1000).toStringAsFixed(0)}K'
                : '+\$$reward';
            return GestureDetector(
              onTap: () async {
                await AdService.showRewarded(
                  ctx,
                  title: '$rewardTxt gratis',
                  description: 'Ve un breve anuncio y gana \$$reward en efectivo.',
                  rewardLabel: rewardTxt,
                  onRewarded: () => setState(() { widget.manager.money += reward; }),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB300).withValues(alpha:0.13),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFFB300).withValues(alpha:0.4)),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.play_circle_outline, color: Color(0xFFFFB300), size: 12),
                  const SizedBox(width: 3),
                  Text(rewardTxt, style: const TextStyle(
                    color: Color(0xFFFFB300), fontSize: 10, fontWeight: FontWeight.w900)),
                ]),
              ),
            );
          }),
          const Spacer(),
          // Fecha y seguidores en un bloque flexible: con la fecha larga y el
          // saldo en millones, la fila se pasaba del ancho en pantallas
          // estrechas y aparecía la banda de desbordamiento sobre el panel.
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.calendar_today,
                    color: MmaColors.textMuted, size: 13.0),
                const SizedBox(width: 5.0),
                Text(
                  widget.manager.currentDate,
                  style: const TextStyle(
                      fontSize: 11.0,
                      color: MmaColors.textSecondary,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 10.0),
                const Icon(Icons.people_alt_outlined,
                    color: MmaColors.textMuted, size: 12.0),
                const SizedBox(width: 3.0),
                Text(
                  f.followerString,
                  style: const TextStyle(
                      fontSize: 10.0,
                      color: MmaColors.textMuted,
                      fontWeight: FontWeight.w600),
                ),
              ]),
            ),
          ),
        ],
      ),
    );

    // -------------------------------------------------------------------------
    // PANEL PELEADOR
    // -------------------------------------------------------------------------
    Widget panelPeleador = MmaFighterCardWidget.fromFighter(
      fighter: f,
    );

    return Scaffold(
      backgroundColor: MmaColors.bgVoid,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          decoration: BoxDecoration(
            color: MmaColors.bgVoid,
            border: const Border(bottom: BorderSide(color: MmaColors.bloodRed, width: 1.5)),
            boxShadow: [BoxShadow(color: MmaColors.bloodRed.withValues(alpha: 0.15), blurRadius: 12, offset: const Offset(0, 2))],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6.0),
              child: Row(
                children: [
                  // Left: settings
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      border: Border.all(color: MmaColors.borderDark, width: 1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      tooltip: t('settings2'),
                      onPressed: () async {
                        final changed = await Navigator.push<bool>(context,
                            MaterialPageRoute(builder: (_) => const SettingsScreen()));
                        if (changed == true && mounted) setState(() {});
                      },
                      icon: const Icon(Icons.tune, color: MmaColors.bloodRed, size: 18),
                    ),
                  ),
                  // Center: title with decorative lines
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // FittedBox: entre las dos rayas decorativas de 20px,
                        // los dos iconos y el título con letterSpacing 4, la
                        // cabecera se pasaba del ancho en pantallas estrechas
                        // y salía la banda de desbordamiento. Ahora se encoge
                        // en bloque en vez de romper.
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(width: 20, height: 1, color: MmaColors.bloodRed),
                              const SizedBox(width: 8),
                              const Icon(Icons.sports_mma, color: MmaColors.bloodRed, size: 12),
                              const SizedBox(width: 6),
                              const Text('MMA MANAGER',
                                style: TextStyle(
                                  color: MmaColors.textPrimary,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13.0,
                                  letterSpacing: 4.0,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.sports_mma, color: MmaColors.bloodRed, size: 12),
                              const SizedBox(width: 8),
                              Container(width: 20, height: 1, color: MmaColors.bloodRed),
                            ],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(t('commandCenter'),
                          style: TextStyle(
                            color: MmaColors.textMuted,
                            fontSize: 8.0,
                            letterSpacing: 3.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Right: help
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      border: Border.all(color: MmaColors.borderDark, width: 1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      tooltip: t('gameGuide'),
                      onPressed: _showTutorial,
                      icon: const Icon(Icons.menu_book_outlined, color: MmaColors.bloodRed, size: 18),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12.0, 4.0, 12.0, 6.0),
            child: panelDinero,
          ),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: [

                // ==============================================================
                // TAB 0: DASHBOARD — INICIO Y ACCIÓN SEMANAL
                // Layout optimizado: todo visible sin scrollear en pantallas estándar
                // ==============================================================
                SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12.0, vertical: 4.0),
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [

                    // EVENTO ALEATORIO PENDIENTE — INLINE.
                    //
                    // Estuvo un tiempo saliendo como popup (primero centrado,
                    // luego anclado arriba) y no gustó: se prefiere la tarjeta
                    // dentro del flujo de la página, con el resto atenuado
                    // detrás. El bloqueo de la interfaz lo hace el Opacity +
                    // IgnorePointer de abajo, así que sigue sin poder tocarse
                    // nada más hasta decidir.
                    if (widget.manager.pendingEvent != null)
                      _buildPendingEventCard(),
                    _buildOutcomeCard(),

                    // BLOQUEAR UI SI HAY EVENTO PENDIENTE
                    Opacity(
                      opacity: (widget.manager.pendingEvent != null ||
                              _resultadoTexto.isNotEmpty) ? 0.3 : 1.0,
                      child: IgnorePointer(
                        ignoring: widget.manager.pendingEvent != null ||
                            _resultadoTexto.isNotEmpty,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [

                            _buildFighterStrip(f),
                            if (f.winStreak >= 3) ...[
                              const SizedBox(height: 4),
                              _buildWinStreakBanner(f.winStreak),
                            ],
                            const SizedBox(height: 6.0),
                            _buildStatusBar(fatigueColor, moraleColor),
                            const SizedBox(height: 6.0),

                            // OFERTA DE LIGA
                            if (widget.manager.currentLeagueOffer != null)
                              _buildLeagueOfferCard(cardColor, bgColor),

                            // OFERTA DE PELEA
                            // NOTIFICACIÓN DE MONEDAS (anuncio opcional)
                            if (_showMoneyAdCard)
                              _buildMoneyAdCard(cardColor),

                            if (widget.manager.currentOffer != null)
                              _buildFightOfferCard(cardColor),

                            // OFERTA DE AGENTE
                            if (widget.manager.pendingAgentOffer != null)
                              _buildAgentOfferNotifCard(cardColor),

                            // RENOVACIÓN DE AGENTE
                            if (widget.manager.pendingAgentRenewalOffer != null)
                              _buildAgentRenewalNotifCard(cardColor),

                            // TORNEO K.O.T.S. ACTIVO (underground)
                            if (widget.manager.isInKots)
                              _buildKotsBanner(cardColor),

                            // CALENDARIO DE PELEA ACTIVA
                            if (widget.manager.scheduledFight != null)
                              _buildFightCalendarCard(
                                  cardColor, isFightWeek, weeksToFight)
                            else if (widget.manager.fightsLeftOnContract > 0 &&
                                widget.manager.currentOffer == null)
                              _buildWaitingCard(cardColor)
                            else if (widget.manager.fightsLeftOnContract <= 0 &&
                                widget.manager.currentLeagueOffer == null)
                              _buildFreeAgentCard(cardColor),

                            const SizedBox(height: 6.0),

                            // =================================================
                            // PANEL DE ACCIÓN SEMANAL (EL CORAZÓN DEL JUEGO)
                            // =================================================
                            Builder(builder: (_) {
                              final Color panelAccent = isFightWeek
                                  ? MmaColors.bloodRed
                                  : (isInjured ? const Color(0xFFFF8C00) : MmaColors.bloodRed);
                              final IconData panelIcon = isFightWeek
                                  ? Icons.sports_mma
                                  : (isInjured ? Icons.local_hospital : Icons.fitness_center);
                              final String panelTitle = isFightWeek
                                  ? 'DÍA DE PELEA'
                                  : (isInjured ? 'BAJA MÉDICA' : 'ACCIÓN DIARIA');
                              return Container(
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius: BorderRadius.circular(16.0),
                                border: Border.all(
                                  color: panelAccent.withValues(alpha: isFightWeek ? 0.7 : 0.3),
                                  width: isFightWeek ? 1.5 : 1.0,
                                ),
                                boxShadow: [
                                  BoxShadow(color: panelAccent.withValues(alpha: isFightWeek ? 0.12 : 0.05), blurRadius: 14, spreadRadius: 1),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                                    decoration: BoxDecoration(
                                      color: MmaColors.bgSurface,
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(15), topRight: Radius.circular(15)),
                                      border: Border(bottom: BorderSide(color: panelAccent.withValues(alpha: 0.25))),
                                    ),
                                    child: Row(children: [
                                      Container(
                                        padding: const EdgeInsets.all(7),
                                        decoration: BoxDecoration(
                                          color: panelAccent.withValues(alpha: 0.15),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: panelAccent.withValues(alpha: 0.5)),
                                          boxShadow: [BoxShadow(color: panelAccent.withValues(alpha: 0.25), blurRadius: 8)],
                                        ),
                                        child: Icon(panelIcon, color: panelAccent, size: 16.0),
                                      ),
                                      const SizedBox(width: 12.0),
                                      Text(panelTitle, style: TextStyle(
                                        color: panelAccent,
                                        fontSize: 12.0,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 2.5,
                                        shadows: [Shadow(color: panelAccent.withValues(alpha: 0.4), blurRadius: 6)],
                                      )),
                                      const Spacer(),
                                      Container(width: 20, height: 1, color: panelAccent.withValues(alpha: 0.4)),
                                    ]),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [

                                  // CASO 1: SEMANA DE PELEA
                                  if (isFightWeek) ...[
                                    Text(
                                      _weighInDone
                                          ? 'Pesaje completado. El combate es inminente. ¡Descansa y espera!'
                                          : 'El combate es hoy. Solo puedes ir al pesaje.',
                                      style: TextStyle(
                                          color: MmaColors.textSecondary,
                                          fontSize: 13.0,
                                          height: 1.4),
                                    ),
                                    const SizedBox(height: 12.0),
                                    if (!_weighInDone)
                                      _buildPrimaryActionButton(
                                        label: 'IR AL PESAJE OFICIAL',
                                        icon: Icons.monitor_weight,
                                        color: MmaColors.bloodRedDark,
                                        borderColor: MmaColors.bloodRed,
                                        onPressed: _showWeighInDialog,
                                      )
                                    else
                                      Column(children: [
                                        Container(
                                          padding: const EdgeInsets.all(12.0),
                                          margin: const EdgeInsets.only(bottom: 12.0),
                                          decoration: BoxDecoration(
                                            color: MmaColors.cyberCyan.withValues(alpha:0.08),
                                            borderRadius: BorderRadius.circular(14.0),
                                            border: Border.all(color: MmaColors.cyberCyan.withValues(alpha:0.3)),
                                          ),
                                          child: Row(children: [
                                            Icon(Icons.check_circle, color: MmaColors.cyberCyan, size: 18.0),
                                            SizedBox(width: 10.0),
                                            Expanded(child: Text(
 t('weighInOk'),
                                              style: TextStyle(color: MmaColors.cyberCyan, fontSize: 13.0),
                                            )),
                                          ]),
                                        ),
                                        _buildPrimaryActionButton(
                                          label: '¡A PELEAR!',
                                          icon: Icons.sports_mma,
                                          color: MmaColors.bloodRedDark,
                                          borderColor: MmaColors.bloodRed,
                                          onPressed: _launchFight,
                                        ),
                                      ]),
                                  ]

                                  // CASO 2: LESIONADO
                                  else if (isInjured) ...[
                                    Text(
 'Los médicos te han prohibido entrenar. Te quedan ${widget.manager.injuredWeeks * 2} días de recuperación.',
                                      style: TextStyle(
                                          color: MmaColors.textSecondary,
                                          fontSize: 13.0,
                                          height: 1.4),
                                    ),
                                    const SizedBox(height: 12.0),
                                    _buildPrimaryActionButton(
                                      label: t('rest2Days'),
                                      icon: Icons.healing,
                                      color: const Color(0xFFFF8C00),
                                      borderColor: const Color(0xFFFF8C00),
                                      onPressed: _restInjury,
                                    ),
                                    const SizedBox(height: 8.0),
                                    // AD: Reducir lesión a la mitad
                                    Builder(builder: (ctx) {
                                      final weeks = widget.manager.injuredWeeks;
                                      final halfWeeks = (weeks / 2).ceil();
                                      return GestureDetector(
                                        onTap: weeks <= 1 ? null : () async {
                                          await AdService.showRewarded(
                                            ctx,
                                            title: t('fastRecovery'),
                                            description:
                                                'Ve un anuncio y reduce tu baja de '
                                                '${weeks * 2} días a ${halfWeeks * 2} días.',
                                            rewardLabel: '-${(weeks - halfWeeks) * 2} días de baja',
                                            onRewarded: () => setState(() {
                                              widget.manager.injuredWeeks = halfWeeks;
                                            }),
                                          );
                                        },
                                        child: Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.symmetric(vertical: 10),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF1A0C00),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(
                                              color: weeks <= 1
                                                  ? const Color(0xFF2A2010)
                                                  : const Color(0xFFFF8C00).withValues(alpha: 0.4),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(Icons.play_circle_outline,
                                                  color: weeks <= 1 ? MmaColors.borderDark : const Color(0xFFFF8C00),
                                                  size: 14),
                                              const SizedBox(width: 6),
                                              Text(
                                                weeks <= 1
                                                    ? 'Ya casi recuperado'
                                                    : 'Ver anuncio — reducir a ${halfWeeks * 2} días',
                                                style: TextStyle(
                                                  color: weeks <= 1 ? MmaColors.borderDark : const Color(0xFFFF8C00),
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }),
                                  ]

                                  // CASO 3: TRAINING CAMP activo
                                  else if (widget.manager.scheduledFight != null && weeksToFight > 0) ...[
                                    Text(
 t('campActive'),
                                      style: TextStyle(
                                        color: MmaColors.bloodRed,
                                        fontSize: 11.0,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.5,
                                      ),
                                    ),
                                    const SizedBox(height: 4.0),
                                    Text(
 '${(weeksToFight * 2)} días restantes · Fatiga: ${widget.manager.fatigue.toInt()}%',
                                      style: const TextStyle(color: MmaColors.textSecondary, fontSize: 12.0),
                                    ),
                                    const SizedBox(height: 6.0),

                                    // La barra de fatiga se pinta SIEMPRE,
                                    // aunque marque 0%: cuando aparecia y
                                    // desaparecia, el boton de avanzar el dia
                                    // se movia de sitio entre un dia y otro.
                                    if (true)
                                      Padding(
                                        padding: const EdgeInsets.only(bottom: 8.0),
                                        child: Builder(builder: (ctx) {
                                          final fat = widget.manager.fatigue.toInt();
                                          return Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 7.0),
                                            decoration: BoxDecoration(
                                              color: fatigueColor.withValues(alpha:0.08),
                                              borderRadius: BorderRadius.circular(8.0),
                                              border: Border.all(color: fatigueColor.withValues(alpha:0.3)),
                                            ),
                                            child: Row(children: [
                                              Icon(
                                                widget.manager.fatigue > 75
                                                    ? Icons.warning_amber_rounded
                                                    : Icons.battery_charging_full,
                                                color: fatigueColor, size: 13.0,
                                              ),
                                              const SizedBox(width: 7.0),
                                              Expanded(child: Text(
                                                'Fatiga $fat%${widget.manager.fatigue > 75 ? ' — lesión probable' : ''}',
                                                style: TextStyle(color: fatigueColor, fontSize: 11.0),
                                              )),
                                              GestureDetector(
                                                onTap: () async {
                                                  await AdService.showRewarded(
                                                    ctx,
                                                    title: t('expressRecovery'),
                                                    description: 'Ve un breve anuncio para eliminar toda tu fatiga al instante.',
                                                    rewardLabel: 'Fatiga → 0%',
                                                    onRewarded: () => setState(() {
                                                      widget.manager.fatigue = 0.0;
                                                    }),
                                                  );
                                                },
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                  decoration: BoxDecoration(
                                                    color: MmaColors.bloodRed.withValues(alpha:0.10),
                                                    borderRadius: BorderRadius.circular(6),
                                                    border: Border.all(color: MmaColors.bloodRed.withValues(alpha:0.4)),
                                                  ),
                                                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                                                    Icon(Icons.play_circle_outline, color: MmaColors.bloodRed, size: 11),
                                                    SizedBox(width: 3),
                                                    Text('0%', style: TextStyle(
                                                        color: MmaColors.bloodRed, fontSize: 10,
                                                        fontWeight: FontWeight.w900)),
                                                  ]),
                                                ),
                                              ),
                                            ]),
                                          );
                                        }),
                                      ),

                                    // Resumen de habilidades de camp actualmente marcadas
                                    GestureDetector(
                                      onTap: () => setState(() => _selectedIndex = 2),
                                      child: Container(
                                        padding: const EdgeInsets.all(12.0),
                                        decoration: BoxDecoration(
                                          color: _campTrainSubSkills.isEmpty
                                              ? MmaColors.bloodRed.withValues(alpha:0.08)
                                              : MmaColors.bloodRed.withValues(alpha:0.18),
                                          borderRadius: BorderRadius.circular(14.0),
                                          border: Border.all(
                                            color: MmaColors.bloodRed.withValues(alpha:
                                                _campTrainSubSkills.isEmpty ? 0.3 : 0.6),
                                            width: 1.0,
                                          ),
                                        ),
                                        child: Row(children: [
                                          Icon(
                                            _campTrainSubSkills.isEmpty
                                                ? Icons.fitness_center
                                                : Icons.check_circle_outline,
                                            color: MmaColors.bloodRed,
                                            size: 16.0,
                                          ),
                                          const SizedBox(width: 10.0),
                                          Expanded(child: Text(
                                            _campTrainSubSkills.isEmpty
                                                ? 'Ir al GYM y elegir habilidades para el camp.'
                                                : 'Camp: ${_campTrainSubSkills.map((k) => kSubSkillNames[k] ?? k).join(' + ')} · Toca para cambiar.',
                                            style: TextStyle(
                                              color: _campTrainSubSkills.isEmpty
                                                  ? MmaColors.bloodRed
                                                  : MmaColors.textSecondary,
                                              fontSize: 12.0, height: 1.4,
                                            ),
                                          )),
                                          const Icon(Icons.arrow_forward_ios,
                                              color: MmaColors.bloodRed, size: 12.0),
                                        ]),
                                      ),
                                    ),
                                    const SizedBox(height: 8.0),

                                    // Botón principal: ejecutar semana de camp
                                    _buildPrimaryActionButton(
                                      label: _campTrainSubSkills.isEmpty
                                          ? 'SELECCIONA HABILIDADES EN GYM'
                                          : 'AVANZAR 2 DÍAS — TRAINING CAMP',
                                      icon: _campTrainSubSkills.isEmpty
                                          ? Icons.fitness_center : Icons.sports_mma,
                                      color: _campTrainSubSkills.isEmpty
                                          ? MmaColors.bgCard : MmaColors.bgCard,
                                      borderColor: _campTrainSubSkills.isEmpty
                                          ? MmaColors.textMuted : MmaColors.bloodRed,
                                      onPressed: _campTrainSubSkills.isEmpty
                                          ? () => setState(() => _selectedIndex = 2)
                                          : _executeCampWeek,
                                    ),
                                    const SizedBox(height: 8.0),
                                    // Saltar el camp entero de una vez. Se
                                    // detiene solo en cuanto haya algo que
                                    // decidir, así que no salta contenido.
                                    if (_campTrainSubSkills.isNotEmpty ||
                                        _campAction != 'train')
                                      _buildSecondaryActionButton(
                                        label: t('skipToFight'),
                                        icon: Icons.fast_forward,
                                        onPressed: _skipCampWeeks,
                                      ),
                                    if (_campTrainSubSkills.isNotEmpty ||
                                        _campAction != 'train')
                                      const SizedBox(height: 8.0),
                                    // Descanso de camp desde inicio
                                    _buildSecondaryActionButton(
                                      label: t('rest2DaysCamp'),
                                      icon: Icons.bed,
                                      onPressed: () {
                                        setState(() {
                                          widget.manager.conductCampWeekRest();
                                          _checkInjuryCancelsFight();
                                        });
                                        _postActionChecks();
                                      },
                                    ),
                                  ]

                                  // CASO 4: ENTRENAMIENTO NORMAL
                                  else ...[
                                    // Igual aqui: sitio fijo aunque sea 0%.
                                    if (true)
                                      Padding(
                                        padding: const EdgeInsets.only(bottom: 10.0),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 7.0),
                                          decoration: BoxDecoration(
                                            color: fatigueColor.withValues(alpha:0.08),
                                            borderRadius: BorderRadius.circular(8.0),
                                            border: Border.all(color: fatigueColor.withValues(alpha:0.3), width: 1.0),
                                          ),
                                          child: Row(children: [
                                            Icon(
                                              widget.manager.fatigue > 75
                                                  ? Icons.warning_amber_rounded
                                                  : Icons.battery_charging_full,
                                              color: fatigueColor, size: 13.0,
                                            ),
                                            const SizedBox(width: 7.0),
                                            Expanded(
                                              child: Builder(builder: (context) {
                                                final int fat = widget.manager.fatigue.toInt();
                                                final String nivel = widget.manager.fatigue > 40 ? 'reducido' : 'normal';
                                                return Text(
                                                  widget.manager.fatigue > 75
                                                      ? 'Fatiga critica ($fat%) — lesion probable si entrenas.'
                                                      : 'Fatiga $fat% — rendimiento $nivel.',
                                                  style: TextStyle(color: fatigueColor, fontSize: 11.0),
                                                );
                                              }),
                                            ),
                                            // AD: Reset fatiga gratis viendo video
                                            GestureDetector(
                                              onTap: () async {
                                                await AdService.showRewarded(
                                                  context,
                                                  title: t('expressRecovery'),
                                                  description: 'Ve un breve anuncio para eliminar toda tu fatiga al instante.',
                                                  rewardLabel: 'Fatiga → 0%',
                                                  onRewarded: () => setState(() {
                                                    widget.manager.fatigue = 0.0;
                                                  }),
                                                );
                                              },
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: MmaColors.bloodRed.withValues(alpha:0.10),
                                                  borderRadius: BorderRadius.circular(6),
                                                  border: Border.all(color: MmaColors.bloodRed.withValues(alpha:0.4)),
                                                ),
                                                child: Row(mainAxisSize: MainAxisSize.min, children: [
                                                  Icon(Icons.play_circle_outline, color: MmaColors.bloodRed, size: 11),
                                                  SizedBox(width: 3),
                                                  Text('0%', style: TextStyle(
                                                      color: MmaColors.bloodRed, fontSize: 10,
                                                      fontWeight: FontWeight.w900)),
                                                ]),
                                              ),
                                            ),
                                          ]),
                                        ),
                                      ),

                                    // Resumen de habilidades seleccionadas — siempre toca al GYM para cambiar
                                    GestureDetector(
                                      onTap: () => setState(() => _selectedIndex = 2),
                                      child: Container(
                                        padding: const EdgeInsets.all(12.0),
                                        decoration: BoxDecoration(
                                          color: _selectedSubSkills.isEmpty
                                              ? MmaColors.bgSurface
                                              : const Color(0xFF1E3A5F).withValues(alpha:0.4),
                                          borderRadius: BorderRadius.circular(14.0),
                                          border: Border.all(
                                            color: _selectedSubSkills.isEmpty
                                                ? MmaColors.bloodRed.withValues(alpha:0.4)
                                                : MmaColors.bloodRed.withValues(alpha:0.5),
                                            width: 1.0,
                                          ),
                                        ),
                                        child: Row(children: [
                                          Icon(
                                            _selectedSubSkills.isEmpty
                                                ? Icons.fitness_center
                                                : Icons.check_circle_outline,
                                            color: MmaColors.bloodRed,
                                            size: 16.0,
                                          ),
                                          const SizedBox(width: 10.0),
                                          Expanded(child: Builder(builder: (context) {
                                            final String skills = _selectedSubSkills
                                                .map((k) => kSubSkillNames[k] ?? k)
                                                .join(' + ');
                                            return Text(
                                              _selectedSubSkills.isEmpty
                                                  ? 'Selecciona habilidades en el GYM para entrenar.'
                                                  : 'Entrenas: $skills · Toca para cambiar.',
                                              style: const TextStyle(
                                                color: MmaColors.textSecondary,
                                                fontSize: 12.0, height: 1.4,
                                              ),
                                            );
                                          })),
                                          const Icon(Icons.arrow_forward_ios,
                                              color: MmaColors.bloodRed, size: 12.0),
                                        ]),
                                      ),
                                    ),
                                    const SizedBox(height: 12.0),

                                    _buildPrimaryActionButton(
                                      label: _selectedSubSkills.isEmpty
                                          ? 'IR AL GYM — ELEGIR HABILIDADES'
                                          : 'AVANZAR 2 DÍAS — ENTRENAR',
                                      icon: _selectedSubSkills.isEmpty
                                          ? Icons.arrow_forward_ios : Icons.arrow_forward,
                                      color: _selectedSubSkills.isEmpty
                                          ? MmaColors.bgSurface : const Color(0xFF1E3A5F),
                                      borderColor: _selectedSubSkills.isEmpty
                                          ? MmaColors.bloodRed : MmaColors.bloodRed,
                                      onPressed: _selectedSubSkills.isEmpty
                                          ? () => setState(() => _selectedIndex = 2)
                                          : _doSubSkillTraining,
                                    ),
                                    const SizedBox(height: 8.0),
                                    _buildSecondaryActionButton(
                                      label: t('rest2DaysFat'),
                                      icon: Icons.bed,
                                      onPressed: _restFatigue,
                                    ),
                                  ],
                                    ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                            const SizedBox(height: 16.0),
                          ],
                        ),
                      ),
                    ),
                  ],
                  ),
                ),

                // ==============================================================
                // TAB 1: STATS E HISTORIAL
                // ==============================================================
                ListView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 4.0),
                  children: [
                    panelPeleador,
                    const SizedBox(height: 12.0),

                    // LEGACY SCORE
                    Container(
                      margin: const EdgeInsets.only(bottom: 12.0),
                      decoration: BoxDecoration(
                        color: MmaColors.bgCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFFFB300).withValues(alpha: 0.35)),
                        boxShadow: [BoxShadow(color: const Color(0xFFFFB300).withValues(alpha: 0.07), blurRadius: 12)],
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        // Header band
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: const BoxDecoration(
                            color: MmaColors.bgSurface,
                            borderRadius: BorderRadius.only(topLeft: Radius.circular(13), topRight: Radius.circular(13)),
                          ),
                          child: Row(children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFB300).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(7),
                                border: Border.all(color: const Color(0xFFFFB300).withValues(alpha: 0.4)),
                              ),
                              child: const Icon(Icons.emoji_events, color: Color(0xFFFFB300), size: 14),
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(t('legacyRecord'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: MmaColors.textPrimary, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2.5)),
                            ),
                            const Spacer(),
                            Text('${f.legacyScore} pts', style: const TextStyle(color: Color(0xFFFFB300), fontSize: 13, fontWeight: FontWeight.w900)),
                          ]),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              // Con 'CONTENDIENTE' a 22px y letterSpacing, el
                              // titulo mas las insignias se salian del ancho.
                              Flexible(
                                child: Text(f.legacyRank,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Color(0xFFFFB300), fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 1)),
                              ),
                              const SizedBox(width: 8),
                              // Hasta cinco insignias (V, D, E, KO, SUB) al
                              // lado del rango de legado no caben en un movil.
                              // El bloque entero se encoge en vez de romper.
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                                    _wldBadge('${f.wins}V', MmaColors.cyberCyan),
                                    const SizedBox(width: 5),
                                    _wldBadge('${f.losses}D', MmaColors.bloodRed),
                                    if (f.draws > 0) ...[
                                      const SizedBox(width: 5),
                                      _wldBadge('${f.draws}E', MmaColors.textMuted),
                                    ],
                                    if (f.kos > 0 || f.subs > 0) ...[
                                      const SizedBox(width: 8),
                                      Container(width: 1, height: 14, color: MmaColors.borderDark),
                                      const SizedBox(width: 8),
                                      if (f.kos > 0) ...[
                                        _wldBadge('${f.kos}KO', const Color(0xFFFF8C00)),
                                        const SizedBox(width: 5),
                                      ],
                                      if (f.subs > 0)
                                        _wldBadge('${f.subs}SUB', MmaColors.cyberCyan),
                                    ],
                                  ]),
                                ),
                              ),
                            ]),
                            const SizedBox(height: 8),
                            Stack(children: [
                              Container(height: 8, decoration: BoxDecoration(
                                  color: MmaColors.bgSurface, borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: MmaColors.borderDark))),
                              FractionallySizedBox(widthFactor: (f.legacyScore / 500.0).clamp(0.0, 1.0),
                                child: Container(height: 8, decoration: BoxDecoration(
                                    color: const Color(0xFFFFB300), borderRadius: BorderRadius.circular(4),
                                    boxShadow: [BoxShadow(color: const Color(0xFFFFB300).withValues(alpha: 0.5), blurRadius: 6)]))),
                            ]),
                            if (f.chronicInjuries.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              ...f.chronicInjuries.map((ci) => Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Row(children: [
                                  const Icon(Icons.healing, color: MmaColors.bloodRed, size: 13),
                                  const SizedBox(width: 6),
                                  Text(ci.displayName, style: const TextStyle(color: MmaColors.bloodRed, fontSize: 11)),
                                ]),
                              )),
                              // Sin esta línea el jugador ve la lista y no
                              // entiende por qué de pronto entrena peor y se
                              // rompe más: la lista era decorativa y ahora sí
                              // pesa, así que hay que decirlo.
                              const SizedBox(height: 6),
                              Text(
                                '${t('chronicCost')}'
                                '${(f.chronicBurden * 5).clamp(0, 45)}'
                                '${t('chronicCostTail')}',
                                style: TextStyle(
                                    color: MmaColors.textMuted.withValues(alpha: 0.9),
                                    fontSize: 10, height: 1.35),
                              ),
                            ],
                          ]),
                        ),
                      ]),
                    ),

                    const SizedBox(height: 8.0),

                    // HISTORIAL PROFESIONAL
                    _secHeader('HISTORIAL PROFESIONAL', Icons.history_edu),
                    Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: MmaColors.bgCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: MmaColors.borderDark),
                      ),
                      child: f.history.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(24),
                              child: Center(child: Text(t('noFights'),
                                  style: TextStyle(color: MmaColors.textMuted, fontStyle: FontStyle.italic))),
                            )
                          : Column(
                              children: f.history.asMap().entries.map((e) {
                                final i = e.key;
                                final record = e.value;
                                final Color resColor = record.result == 'W'
                                    ? MmaColors.cyberCyan
                                    : (record.result == 'L' ? MmaColors.bloodRed : MmaColors.textMuted);
                                final bool isLast = i == f.history.length - 1;
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                                  decoration: BoxDecoration(
                                    color: i == 0 ? resColor.withValues(alpha: 0.05) : Colors.transparent,
                                    border: isLast ? null : Border(bottom: BorderSide(color: MmaColors.borderDark.withValues(alpha: 0.6), width: 0.5)),
                                    borderRadius: i == 0 ? const BorderRadius.only(topLeft: Radius.circular(13), topRight: Radius.circular(13)) : null,
                                  ),
                                  child: Row(children: [
                                    Container(
                                      width: 38, height: 38,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: resColor.withValues(alpha: 0.13),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: resColor.withValues(alpha: 0.45)),
                                      ),
                                      child: Text(record.result, style: TextStyle(color: resColor, fontWeight: FontWeight.w900, fontSize: 16)),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      Row(children: [
                                        Expanded(child: Text('vs ${record.opponentName}',
                                            style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 14))),
                                        if (i == 0)
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: MmaColors.cyberCyan.withValues(alpha: 0.10),
                                              borderRadius: BorderRadius.circular(4),
                                              border: Border.all(color: MmaColors.cyberCyan.withValues(alpha: 0.3)),
                                            ),
                                            child: Text(t('latest'), style: TextStyle(color: MmaColors.cyberCyan, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
                                          ),
                                      ]),
                                      const SizedBox(height: 3),
                                      Row(children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: MmaColors.bgSurface,
                                            borderRadius: BorderRadius.circular(4),
                                            border: Border.all(color: MmaColors.borderDark),
                                          ),
                                          child: Text(record.method, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 10, fontWeight: FontWeight.w700)),
                                        ),
                                        const SizedBox(width: 6),
                                        Text('R${record.round}  ·  ${record.leagueName}',
                                            style: const TextStyle(color: MmaColors.textMuted, fontSize: 10)),
                                      ]),
                                    ])),
                                  ]),
                                );
                              }).toList(),
                            ),
                    ),

                    // ATRIBUTOS DE COMBATE — Secciones con colores semánticos coherentes
                    _secHeader('ATRIBUTOS OFENSIVOS', Icons.sports_mma),
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                      decoration: BoxDecoration(
                        color: MmaColors.bgCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: MmaColors.bloodRed.withValues(alpha: 0.2)),
                      ),
                      child: Column(children: [
                        _buildDetailedStat('Striking', f.striking, 100, MmaColors.bloodRed),
                        _buildDetailedStat('Poder de KO', f.power, f.maxPower, const Color(0xFFFF8C00)),
                      ]),
                    ),

                    _secHeader('GRAPPLING & DEFENSA', Icons.sports_kabaddi, iconColor: MmaColors.cyberCyan),
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                      decoration: BoxDecoration(
                        color: MmaColors.bgCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: MmaColors.cyberCyan.withValues(alpha: 0.2)),
                      ),
                      child: Column(children: [
                        _buildDetailedStat('Grappling', f.grappling, 100, MmaColors.cyberCyan),
                        _buildDetailedStat('Sumisiones', f.submissions, 100, MmaColors.cyberCyan),
                        _buildDetailedStat('Defensa de Derribo', f.takedownDefense, 100, MmaColors.cyberCyan),
                      ]),
                    ),

                    _secHeader('ATRIBUTOS FÍSICOS', Icons.monitor_heart, iconColor: const Color(0xFFFFB300)),
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                      decoration: BoxDecoration(
                        color: MmaColors.bgCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFFFB300).withValues(alpha: 0.2)),
                      ),
                      child: Column(children: [
                        _buildDetailedStat('Cardio', f.cardio, f.maxCardio, const Color(0xFFFFB300)),
                        _buildDetailedStat('Barbilla', f.chin, f.maxChin, const Color(0xFFFF8C00)),
                      ]),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 12),
                      child: Text(t('permanentDamage'),
                          style: TextStyle(color: MmaColors.textMuted, fontSize: 10, fontStyle: FontStyle.italic)),
                    ),

                    _secHeader('INTELIGENCIA TÁCTICA', Icons.psychology, iconColor: MmaColors.cyberCyan),
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                      decoration: BoxDecoration(
                        color: MmaColors.bgCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: MmaColors.cyberCyan.withValues(alpha: 0.2)),
                      ),
                      child: Column(children: [
                        _buildDetailedStat('Fight IQ', f.fightIq, 100, MmaColors.cyberCyan),
                        _buildDetailedStat('Disciplina', f.discipline, 100, MmaColors.cyberCyan),
                      ]),
                    ),

                    _secHeader('CARISMA & RESILIENCIA', Icons.star_outline, iconColor: const Color(0xFFFFB300)),
                    Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                      decoration: BoxDecoration(
                        color: MmaColors.bgCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFFFB300).withValues(alpha: 0.2)),
                      ),
                      child: Column(children: [
                        _buildDetailedStat('Carisma', f.charisma, 100, const Color(0xFFFFB300)),
                        _buildDetailedStat('Propensión a lesiones', f.injuryProneness, 100, MmaColors.bloodRed),
                      ]),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 16),
                      child: Text('Carisma afecta seguidores, bolsa y oportunidades de patrocinio. Propensión a lesiones aumenta con derrotas severas.',
                          style: TextStyle(color: MmaColors.textMuted, fontSize: 10, fontStyle: FontStyle.italic)),
                    ),

                    // PERKS
                    _secHeader('HABILIDADES PASIVAS', Icons.auto_awesome, iconColor: const Color(0xFFFFB300)),

                    if (f.perkPoints > 0)
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFB300).withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFFFB300).withValues(alpha: 0.45)),
                        ),
                        child: Row(children: [
                          const Icon(Icons.star, color: Color(0xFFFFB300), size: 14),
                          const SizedBox(width: 8),
                          Text('${f.perkPoints} punto(s) de habilidad disponibles',
                              style: const TextStyle(color: Color(0xFFFFB300), fontWeight: FontWeight.w900, fontSize: 12)),
                        ]),
                      ),

                    ...Perk.values.map((perk) {
                      final bool unlocked = f.hasPerk(perk);
                      final bool canAfford = f.perkPoints >= perk.cost;
                      final Color perkColor = unlocked ? const Color(0xFFFFB300) : (canAfford ? MmaColors.cyberCyan : MmaColors.textMuted);
                      return GestureDetector(
                        onTap: (!unlocked && canAfford) ? () => setState(() => f.unlockPerk(perk)) : null,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: unlocked ? const Color(0xFFFFB300).withValues(alpha: 0.07) : MmaColors.bgCard,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: perkColor.withValues(alpha: unlocked ? 0.4 : 0.2), width: unlocked ? 1.5 : 1.0),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(children: [
                              Container(
                                width: 36, height: 36,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: perkColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: perkColor.withValues(alpha: 0.35)),
                                ),
                                child: Icon(unlocked ? Icons.bolt : (canAfford ? Icons.lock_open : Icons.lock),
                                    color: perkColor, size: 16),
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(perk.displayName, style: TextStyle(color: perkColor, fontWeight: FontWeight.w900, fontSize: 13)),
                                const SizedBox(height: 2),
                                Text(perk.description, style: const TextStyle(color: MmaColors.textMuted, fontSize: 11)),
                              ])),
                              if (!unlocked)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: canAfford ? MmaColors.cyberCyan.withValues(alpha: 0.12) : MmaColors.bgSurface,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: canAfford ? MmaColors.cyberCyan.withValues(alpha: 0.4) : MmaColors.borderDark),
                                  ),
                                  child: Text('${perk.cost}pt', style: TextStyle(
                                      color: canAfford ? MmaColors.cyberCyan : MmaColors.textMuted,
                                      fontWeight: FontWeight.w900, fontSize: 11)),
                                ),
                            ]),
                          ),
                        ),
                      );
                    }).toList(),
                    // ── INFORME DE OJEADORES ───────────────────────────────────
                    _secHeader('INFORME DE OJEADORES', Icons.visibility,
                        iconColor: MmaColors.electricYellow),
                    _buildScoutingCard(),

                    // ── ESTILO DE PELEA + RATING DE PRENSA ─────────────────────
                    _secHeader('ESTILO & REPUTACIÓN DE PRENSA', Icons.style, iconColor: MmaColors.cyberCyan),
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: MmaColors.bgCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: MmaColors.borderDark),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Text(f.fightingStyle.icon, style: const TextStyle(fontSize: 20)),
                          const SizedBox(width: 10),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(f.fightingStyle.displayName,
                                style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900, fontSize: 14)),
                            Text(t('styleFromCreation'),
                                style: const TextStyle(color: MmaColors.textMuted, fontSize: 10)),
                          ])),
                        ]),
                        const SizedBox(height: 12),
                        Row(children: [
                          const Icon(Icons.newspaper, color: Color(0xFFFFB300), size: 16),
                          const SizedBox(width: 8),
                          Text(t('pressRating'), style: TextStyle(color: MmaColors.textSecondary, fontSize: 12)),
                          const Spacer(),
                          Text('${widget.manager.pressRating}/100',
                              style: TextStyle(
                                color: widget.manager.pressRating >= 80 ? MmaColors.electricYellow
                                    : widget.manager.pressRating >= 60 ? const Color(0xFFFFB300)
                                    : MmaColors.textSecondary,
                                fontWeight: FontWeight.w900, fontSize: 13)),
                        ]),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: widget.manager.pressRating / 100.0,
                            minHeight: 6,
                            backgroundColor: MmaColors.bgSurface,
                            valueColor: AlwaysStoppedAnimation(
                              widget.manager.pressRating >= 80 ? MmaColors.electricYellow
                                : widget.manager.pressRating >= 60 ? const Color(0xFFFFB300)
                                : MmaColors.textMuted,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.manager.pressRating >= 90 ? 'ÉLITE — Portada en todos los medios del deporte.'
                            : widget.manager.pressRating >= 70 ? 'ESTRELLA — Los medios principales hablan de ti.'
                            : widget.manager.pressRating >= 50 ? 'NOTABLE — Cobertura regular en prensa especializada.'
                            : widget.manager.pressRating >= 30 ? 'EMERGENTE — Apareces en la prensa local.'
                            : 'DESCONOCIDO — Los medios no te han descubierto aún.',
                          style: const TextStyle(color: MmaColors.textMuted, fontSize: 10, fontStyle: FontStyle.italic),
                        ),
                        if (widget.manager.kotsTrophies > 0) ...[
                          const SizedBox(height: 10),
                          Row(children: [
                            const Text('🏅', style: TextStyle(fontSize: 16)),
                            const SizedBox(width: 8),
                            Text('${widget.manager.kotsTrophies} ${widget.manager.kotsTrophies == 1 ? "trofeo" : "trofeos"} K.O.T.S.',
                                style: const TextStyle(color: Color(0xFFFFB300), fontWeight: FontWeight.w700, fontSize: 13)),
                          ]),
                        ],
                      ]),
                    ),

                    // ── LOGROS ─────────────────────────────────────────────────
                    _secHeader('LOGROS', Icons.emoji_events, iconColor: const Color(0xFFFFB300)),
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: MmaColors.bgCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: MmaColors.borderDark),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: Manager.achievementDefs.map((def) {
                            final unlocked = widget.manager.unlockedAchievements.contains(def['id']);
                            return Tooltip(
                              message: def['desc'] as String,
                              child: Container(
                                width: 58, height: 70,
                                decoration: BoxDecoration(
                                  color: unlocked ? const Color(0xFFFFB300).withValues(alpha: 0.12) : MmaColors.bgSurface,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: unlocked ? const Color(0xFFFFB300).withValues(alpha: 0.5) : MmaColors.borderDark),
                                ),
                                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  Text(unlocked ? (def['icon'] as String) : '🔒',
                                      style: TextStyle(fontSize: unlocked ? 22 : 18, color: unlocked ? null : MmaColors.textMuted.withValues(alpha: 0.4))),
                                  const SizedBox(height: 4),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 4),
                                    child: Text(def['name'] as String,
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: unlocked ? const Color(0xFFFFB300) : MmaColors.textMuted,
                                          fontSize: 7, fontWeight: FontWeight.w700, letterSpacing: 0.3)),
                                  ),
                                ]),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 12),
                      child: Text('${widget.manager.unlockedAchievements.length}/${Manager.achievementDefs.length} logros desbloqueados.',
                          style: const TextStyle(color: MmaColors.textMuted, fontSize: 10, fontStyle: FontStyle.italic)),
                    ),

                    _buildEndOfCareerBlock(),

                    const SizedBox(height: 30.0),
                  ],
                ),

                // ==============================================================
                // TAB 2: GIMNASIO Y CAMPAMENTOS
                // ==============================================================
                ListView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 4.0),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24.0),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: MmaColors.bloodRed.withValues(alpha: 0.2), width: 1.0),
                        boxShadow: [BoxShadow(color: MmaColors.bloodRed.withValues(alpha: 0.05), blurRadius: 14, spreadRadius: 1)],
                      ),
                      child: isInjured

                          // --- ESTADO: ENFERMERÍA ---
                          ? Column(
                              children: [
                                const Icon(Icons.local_hospital,
                                    color: MmaColors.bloodRed, size: 56.0),
                                const SizedBox(height: 20.0),
                                Text(
 t('medicalLeave'),
                                  style: TextStyle(
                                    color: MmaColors.textPrimary,
                                    fontSize: 18.0,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 12.0),
                                Text(
 'Los médicos te han prohibido entrenar.\nTe quedan ${widget.manager.injuredWeeks * 2} días de recuperación.',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: MmaColors.textSecondary,
                                      fontSize: 14.0,
                                      height: 1.5),
                                ),
                                const SizedBox(height: 8.0),
                                Text(
 t('goHomeRest'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: const Color(0xFFFF8C00),
                                      fontSize: 13.0,
                                      fontStyle: FontStyle.italic),
                                ),
                              ],
                            )

                          // --- ESTADO: SEMANA DE PELEA — GYM BLOQUEADO ---
                          : isFightWeek
                              ? Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(20.0),
                                      decoration: BoxDecoration(
                                        color:
                                            MmaColors.bloodRedDark.withValues(alpha:0.2),
                                        borderRadius:
                                            BorderRadius.circular(16.0),
                                        border: Border.all(
                                            color: MmaColors.bloodRed,
                                            width: 1.5),
                                      ),
                                      child: Column(
                                        children: [
                                          const Icon(Icons.sports_mma,
                                              color: MmaColors.bloodRed,
                                              size: 40.0),
                                          const SizedBox(height: 14.0),
                                          Text(
 t('fightDay'),
                                            style: TextStyle(
                                              color: MmaColors.bloodRed,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 16.0,
                                              letterSpacing: 1.5,
                                            ),
                                          ),
                                          const SizedBox(height: 8.0),
                                          Text(
 t('gymClosed'),
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: MmaColors.textSecondary,
                                              fontSize: 13.0,
                                              height: 1.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                )

                              // --- ESTADO: GIMNASIO OPERATIVO ---
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Selector de gimnasio
                                    widget.manager.playerGym != null
                                      ? _buildPlayerGymBadge(widget.manager.playerGym!)
                                      : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                          _secHeader('GIMNASIO AFILIADO', Icons.business, iconColor: MmaColors.cyberCyan),
                                          _buildGymDropdown(bgColor),
                                        ]),

                                    // Staff especializado
                                    const SizedBox(height: 20.0),
                                    _secHeader('STAFF ESPECIALIZADO', Icons.people, iconColor: MmaColors.cyberCyan),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14.0, vertical: 4.0),
                                      decoration: BoxDecoration(
                                        color: bgColor,
                                        borderRadius:
                                            BorderRadius.circular(16.0),
                                        border: Border.all(
                                            color: MmaColors.textMuted, width: 1.0),
                                      ),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<GymStaff>(
                                          isExpanded: true,
                                          value: widget.manager.currentStaff,
                                          dropdownColor: bgColor,
                                          icon: const Icon(Icons.people,
                                              color: MmaColors.bloodRed,
                                              size: 18.0),
                                          items:
                                              availableStaff.map((GymStaff s) {
                                            return DropdownMenuItem<GymStaff>(
                                              value: s,
                                              child: Text(
                                                s.monthlyCost > 0
                                                    ? '${s.name}  —  \$${s.monthlyCost}/mes'
                                                    : s.name,
                                                style: const TextStyle(
                                                    color: MmaColors.textPrimary,
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 13.0),
                                              ),
                                            );
                                          }).toList(),
                                          onChanged: (GymStaff? val) {
                                            setState(() {
                                              widget.manager.currentStaff =
                                                  val!;
                                            });
                                          },
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6.0),
                                    Text(
                                      widget.manager.currentStaff.description,
                                      style: TextStyle(
                                          color: MmaColors.textSecondary,
                                          fontSize: 12.0,
                                          fontStyle: FontStyle.italic),
                                    ),

                                    if (widget.manager.isProfessional || widget.manager.playerGym != null) ...[
                                      const SizedBox(height: 16.0),
                                      _buildOwnGymEntryButton(),
                                    ],

                                    // CAMPAMENTO INTENSIVO
                                    if (widget.manager.scheduledFight != null &&
                                        weeksToFight > 0) ...[
                                      const SizedBox(height: 8.0),
                                      _secHeader('TRAINING CAMP ACTIVO', Icons.local_fire_department),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        margin: const EdgeInsets.only(bottom: 10),
                                        decoration: BoxDecoration(
                                          color: MmaColors.bloodRed.withValues(alpha: 0.08),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: MmaColors.bloodRed.withValues(alpha: 0.25)),
                                        ),
                                        child: Row(children: [
                                          const Icon(Icons.timer, color: MmaColors.bloodRed, size: 14),
                                          const SizedBox(width: 8),
                                          Text('${(weeksToFight * 2)} DÍAS RESTANTES DE CAMP',
                                            style: const TextStyle(color: MmaColors.bloodRed, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1)),
                                        ]),
                                      ),
                                      const SizedBox(height: 18.0),

                                      // Selector de acción: 3 botones estilo tab
                                      Row(children: [
                                        _campTabButton('Entrenar', 'train', Icons.fitness_center),
                                        const SizedBox(width: 8.0),
                                        _campTabButton('Sparring', 'sparring', Icons.people),
                                        const SizedBox(width: 8.0),
                                        _campTabButton('Descansar', 'rest', Icons.bed),
                                      ]),
                                      const SizedBox(height: 18.0),

                                      // Contenido según acción
                                      if (_campAction == 'train') ...[
                                        Text(
                                          _campTrainSubSkills.isEmpty
                                              ? 'Elige hasta 3 habilidades para este bloque de camp:'
                                              : 'Seleccionadas: ${_campTrainSubSkills.map((k) => kSubSkillNames[k] ?? k).join(' + ')}',
                                          style: TextStyle(
                                            color: _campTrainSubSkills.isEmpty ? MmaColors.textSecondary : MmaColors.bloodRed,
                                            fontSize: 12.0,
                                          ),
                                        ),
                                        const SizedBox(height: 14.0),
                                        // Chips por categoría — hasta 3 seleccionables
                                        ...kSubSkillsByCategory.entries.map((catEntry) => Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.only(top: 12.0, bottom: 6.0),
                                              child: Text(
                                                kSubSkillCategoryLabel[catEntry.key] ?? catEntry.key,
                                                style: const TextStyle(color: MmaColors.textMuted, fontSize: 10.0,
                                                    fontWeight: FontWeight.w900, letterSpacing: 1.2),
                                              ),
                                            ),
                                            Wrap(spacing: 8.0, runSpacing: 8.0,
                                              children: catEntry.value.map((skillKey) {
                                                bool sel = _campTrainSubSkills.contains(skillKey);
                                                int sv = f.subSkills[skillKey] ?? 60;
                                                bool canSel = sel || _campTrainSubSkills.length < 3;
                                                return FilterChip(
                                                  label: Text(
 '${kSubSkillNames[skillKey] ?? skillKey}  $sv',
                                                    style: TextStyle(
                                                      fontSize: 11.5,
                                                      color: sel ? MmaColors.textPrimary : (canSel ? MmaColors.textSecondary : MmaColors.textMuted),
                                                      fontWeight: sel ? FontWeight.w900 : FontWeight.normal,
                                                    ),
                                                  ),
                                                  selected: sel,
                                                  onSelected: canSel || sel
                                                      ? (val) => setState(() {
                                                          if (val && _campTrainSubSkills.length < 3) {
                                                            _campTrainSubSkills.add(skillKey);
                                                          } else {
                                                            _campTrainSubSkills.remove(skillKey);
                                                          }
                                                        })
                                                      : null,
                                                  selectedColor: MmaColors.bloodRed,
                                                  checkmarkColor: MmaColors.textPrimary,
                                                  backgroundColor: canSel
                                                      ? MmaColors.borderDark : MmaColors.bgCard,
                                                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                                                  side: BorderSide(
                                                    color: sel
                                                        ? MmaColors.bloodRed
                                                        : (canSel ? MmaColors.textMuted : MmaColors.borderDark),
                                                    width: 1.0,
                                                  ),
                                                );
                                              }).toList(),
                                            ),
                                          ],
                                        )).toList(),
                                      ] else if (_campAction == 'sparring') ...[
                                        Text(t('inviteSparring'),
                                            style: TextStyle(color: MmaColors.textSecondary, fontSize: 12.0)),
                                        const SizedBox(height: 12.0),
                                        ...availableSparringPartners.map((partner) {
                                          bool selected = _campSparringPartner == partner;
                                          bool canAfford = widget.manager.money >= partner.cost;
                                          return GestureDetector(
                                            onTap: () {
                                              if (!canAfford) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Fondos insuficientes. Necesitas \$${partner.cost} para contratar a ${partner.name}.',
                                                      style: const TextStyle(color: MmaColors.textPrimary, fontSize: 13.0),
                                                    ),
                                                    backgroundColor: MmaColors.bloodRedDark,
                                                    behavior: SnackBarBehavior.floating,
                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                                                    duration: const Duration(seconds: 3),
                                                    margin: const EdgeInsets.all(16.0),
                                                  ),
                                                );
                                                return;
                                              }
                                              setState(() { _campSparringPartner = partner; });
                                            },
                                            child: AnimatedContainer(
                                              duration: const Duration(milliseconds: 150),
                                              margin: const EdgeInsets.only(bottom: 10.0),
                                              padding: const EdgeInsets.all(12.0),
                                              decoration: BoxDecoration(
                                                color: selected
                                                    ? MmaColors.bloodRed.withValues(alpha:0.25)
                                                    : Colors.white.withValues(alpha:canAfford ? 0.04 : 0.02),
                                                borderRadius: BorderRadius.circular(14.0),
                                                border: Border.all(
                                                  color: selected ? MmaColors.bloodRed : (canAfford ? MmaColors.borderDark : Colors.white.withValues(alpha:0.05)),
                                                  width: selected ? 1.5 : 1.0,
                                                ),
                                              ),
                                              child: Row(children: [
                                                Icon(
                                                  selected ? Icons.check_circle : Icons.radio_button_unchecked,
                                                  color: selected ? MmaColors.bloodRed : MmaColors.textMuted,
                                                  size: 16.0,
                                                ),
                                                const SizedBox(width: 10.0),
                                                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                                  Row(children: [
                                                    Text(partner.name,
                                                        style: TextStyle(
                                                          color: canAfford ? MmaColors.textPrimary : MmaColors.textMuted,
                                                          fontWeight: FontWeight.bold, fontSize: 13.0)),
                                                    const SizedBox(width: 6.0),
                                                    // Quality stars
                                                    ...List.generate(partner.qualityLevel, (_) =>
                                                      const Icon(Icons.star, color: MmaColors.electricYellow, size: 10.0)),
                                                  ]),
                                                  Text(partner.specialty,
                                                      style: const TextStyle(color: MmaColors.textMuted, fontSize: 11.0)),
                                                ])),
                                                Text(
                                                  partner.cost == 0 ? 'GRATIS' : '\$${partner.cost}',
                                                  style: TextStyle(
                                                    color: canAfford ? MmaColors.cyberCyan : MmaColors.bloodRed,
                                                    fontWeight: FontWeight.bold, fontSize: 12.0),
                                                ),
                                              ]),
                                            ),
                                          );
                                        }).toList(),
                                      ] else ...[
                                        Container(
                                          padding: const EdgeInsets.all(14.0),
                                          decoration: BoxDecoration(
                                            color: MmaColors.bgCard,
                                            borderRadius: BorderRadius.circular(14.0),
                                            border: Border.all(color: MmaColors.cyberCyan.withValues(alpha:0.3)),
                                          ),
                                          child: const Row(children: [
                                            Icon(Icons.bed, color: MmaColors.cyberCyan, size: 18.0),
                                            SizedBox(width: 10.0),
                                            Expanded(child: Text(
 'Recuperacion activa. Fatiga -30%, moral +8. Sin mejoras de habilidad pero evitas lesionarte.',
                                              style: TextStyle(color: MmaColors.cyberCyan, fontSize: 12.0, height: 1.4),
                                            )),
                                          ]),
                                        ),
                                      ],

                                      const SizedBox(height: 22.0),
                                      Builder(builder: (ctx) {
                                        final Color btnBg = _campAction == 'rest'
                                            ? MmaColors.bgCard
                                            : _campAction == 'sparring'
                                                ? MmaColors.bgCard
                                                : MmaColors.bgCard;
                                        final Color btnBorder = _campAction == 'rest'
                                            ? MmaColors.cyberCyan
                                            : _campAction == 'sparring'
                                                ? MmaColors.bloodRed
                                                : MmaColors.bloodRed;
                                        final String btnLabel = _campAction == 'train'
                                            ? 'EJECUTAR DÍA — CAMP${_campTrainSubSkills.isEmpty ? " (SELECCIONA HABILIDADES)" : ": ${_campTrainSubSkills.map((k) => kSubSkillNames[k] ?? k).join(" + ")}"}'
                                            : _campAction == 'sparring'
                                                ? 'EJECUTAR DÍA — SPARRING${_campSparringPartner != null ? " CON ${_campSparringPartner!.name.toUpperCase()}" : " (SELECCIONA UN PARTNER)"}'
                                                : 'EJECUTAR DÍA — DESCANSO';
                                        final IconData btnIcon = _campAction == 'rest'
                                            ? Icons.bed
                                            : _campAction == 'sparring'
                                                ? Icons.people
                                                : Icons.fitness_center;
                                        return _buildPrimaryActionButton(
                                          label: btnLabel,
                                          icon: btnIcon,
                                          color: btnBg,
                                          borderColor: btnBorder,
                                          onPressed: _executeCampWeek,
                                        );
                                      }),
                                    ] else ...[
                                      const SizedBox(height: 8.0),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                                        decoration: BoxDecoration(
                                          color: MmaColors.bgCard,
                                          borderRadius: BorderRadius.circular(14.0),
                                          border: Border.all(color: MmaColors.borderDark),
                                        ),
                                        child: Row(children: [
                                          const Icon(Icons.event_busy, color: MmaColors.textMuted, size: 18),
                                          const SizedBox(width: 10),
                                          Expanded(child: Text(
 t('noCamp'),
                                            style: TextStyle(color: MmaColors.textMuted, fontStyle: FontStyle.italic, fontSize: 12.0, height: 1.4),
                                          )),
                                        ]),
                                      ),
                                      const SizedBox(height: 8.0),
                                    ],

                                    // --- SELECTOR DE ENTRENAMIENTO SEMANAL ---
                                    // Solo visible cuando NO hay pelea agendada (fuera de camp)
                                    if (widget.manager.scheduledFight == null || weeksToFight <= 0) ...[
                                    Text(
 t('trainingSelect'),
                                      style: TextStyle(
                                        color: MmaColors.bloodRed,
                                        fontSize: 11.0,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.5,
                                      ),
                                    ),
                                    const SizedBox(height: 4.0),
                                    Text(
                                      _selectedSubSkills.isEmpty
                                          ? 'Elige hasta 2 habilidades para el proximo bloque de entrenamiento.'
                                          : 'Seleccionadas: ${_selectedSubSkills.map((k) => kSubSkillNames[k] ?? k).join(' + ')}.',
                                      style: TextStyle(
                                        color: _selectedSubSkills.isEmpty ? MmaColors.textMuted : MmaColors.bloodRed,
                                        fontSize: 12.0,
                                      ),
                                    ),
                                    const SizedBox(height: 12.0),

                                    // Chips por categoría
                                    ...kSubSkillsByCategory.entries.map((catEntry) => Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(top: 6.0, bottom: 5.0),
                                          child: Text(
                                            kSubSkillCategoryLabel[catEntry.key] ?? catEntry.key,
                                            style: const TextStyle(color: MmaColors.textMuted, fontSize: 10.0,
                                                fontWeight: FontWeight.w900, letterSpacing: 1.2),
                                          ),
                                        ),
                                        Wrap(spacing: 6.0, runSpacing: 5.0,
                                          children: catEntry.value.map((skillKey) {
                                            bool selected = _selectedSubSkills.contains(skillKey);
                                            int sv = f.subSkills[skillKey] ?? 60;
                                            bool canSelect = selected || _selectedSubSkills.length < 2;
                                            return FilterChip(
                                              label: Text(
 '${kSubSkillNames[skillKey] ?? skillKey}  $sv',
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  color: selected ? MmaColors.bgVoid : (canSelect ? MmaColors.textSecondary : MmaColors.textMuted),
                                                  fontWeight: selected ? FontWeight.w900 : FontWeight.normal,
                                                ),
                                              ),
                                              selected: selected,
                                              onSelected: canSelect || selected
                                                  ? (val) => setState(() {
                                                      if (val && _selectedSubSkills.length < 2) {
                                                        _selectedSubSkills.add(skillKey);
                                                      } else {
                                                        _selectedSubSkills.remove(skillKey);
                                                      }
                                                    })
                                                  : null,
                                              selectedColor: MmaColors.electricYellow,
                                              checkmarkColor: MmaColors.bgVoid,
                                              backgroundColor: canSelect
                                                  ? MmaColors.borderDark : MmaColors.bgCard,
                                              padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
                                              side: BorderSide(
                                                color: selected
                                                    ? MmaColors.electricYellow
                                                    : (canSelect ? MmaColors.textMuted : MmaColors.borderDark),
                                                width: 1.0,
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ],
                                    )).toList(),

                                    const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 14.0),
                                      child: Divider(color: MmaColors.borderDark),
                                    ),
                                    ], // fin if no camp

                                    // --- SIEMPRE: HABILIDADES DE COMBATE ---
                                    // Espaciado dinámico: si estamos en camp no hay divider arriba
                                    if (widget.manager.scheduledFight != null && weeksToFight > 0)
                                      const Padding(
                                        padding: EdgeInsets.symmetric(vertical: 14.0),
                                        child: Divider(color: MmaColors.borderDark),
                                      ),
                                    Text(t('combatSkills'),
                                        style: TextStyle(color: MmaColors.textMuted, fontSize: 11.0,
                                            fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                                    const SizedBox(height: 4.0),
                                    Text(t('improveOrInvest'),
                                        style: TextStyle(color: MmaColors.textMuted, fontSize: 11.0, fontStyle: FontStyle.italic)),
                                    const SizedBox(height: 14.0),

                                    // Sub-habilidades por categoría
                                    ...kSubSkillsByCategory.entries.map((catEntry) => Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 8.0, top: 6.0),
                                          child: Text(
                                            kSubSkillCategoryLabel[catEntry.key] ?? catEntry.key,
                                            style: const TextStyle(color: MmaColors.textMuted, fontSize: 10.0,
                                                fontWeight: FontWeight.w900, letterSpacing: 1.5),
                                          ),
                                        ),
                                        ...catEntry.value.map((skillKey) {
                                          int sv = f.subSkills[skillKey] ?? 60;
                                          int cost = subSkillBuyCost(sv);
                                          Color tierColor = sv >= 86 ? MmaColors.bloodRed
                                              : sv >= 76 ? MmaColors.electricYellow
                                              : sv >= 66 ? MmaColors.textMuted
                                              : const Color(0xFFFF8C00);

                                          return Padding(
                                            padding: const EdgeInsets.only(bottom: 10.0),
                                            child: Row(children: [
                                              SizedBox(
                                                width: 85.0,
                                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                                  Text(kSubSkillNames[skillKey] ?? skillKey,
                                                      style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11.0, fontWeight: FontWeight.bold)),
                                                  Text(subSkillTierLabel(sv),
                                                      style: TextStyle(color: tierColor, fontSize: 9.0, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                                                ]),
                                              ),
                                              const SizedBox(width: 8.0),
                                              Expanded(
                                                child: ClipRRect(
                                                  borderRadius: BorderRadius.circular(4.0),
                                                  child: LinearProgressIndicator(
                                                    value: sv / 100.0,
                                                    backgroundColor: MmaColors.bgSurface,
                                                    color: tierColor,
                                                    minHeight: 7.0,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8.0),
                                              Text('$sv', style: TextStyle(color: tierColor, fontSize: 12.0, fontWeight: FontWeight.bold)),
                                              const SizedBox(width: 8.0),
                                              if (cost >= 0)
                                                GestureDetector(
                                                  onTap: () {
                                                    setState(() {
                                                      widget.manager.buySubSkillUpgrade(skillKey);
                                                    });
                                                  },
                                                  child: Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 4.0),
                                                    decoration: BoxDecoration(
                                                      color: widget.manager.money >= cost
                                                          ? MmaColors.bgCard
                                                          : Colors.white.withValues(alpha:0.04),
                                                      borderRadius: BorderRadius.circular(6.0),
                                                      border: Border.all(
                                                        color: widget.manager.money >= cost
                                                            ? MmaColors.cyberCyan.withValues(alpha:0.4)
                                                            : MmaColors.borderDark,
                                                        width: 1.0,
                                                      ),
                                                    ),
                                                    child: Text(
 '\$$cost',
                                                      style: TextStyle(
                                                        color: widget.manager.money >= cost
                                                            ? MmaColors.cyberCyan
                                                            : MmaColors.textMuted,
                                                        fontSize: 10.0,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                )
                                              else
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 4.0),
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xFFFFB300).withValues(alpha:0.06),
                                                    borderRadius: BorderRadius.circular(6.0),
                                                    border: Border.all(color: const Color(0xFFFFB300).withValues(alpha:0.2)),
                                                  ),
                                                  child: const Text('MAX \$', style: TextStyle(color: const Color(0xFFFFB300), fontSize: 9.0)),
                                                ),
                                            ]),
                                          );
                                        }).toList(),
                                      ],
                                    )).toList(),
                                  ],
                                ),
                    ),
                    const SizedBox(height: 16.0),

                    // DIETA
                    _buildBusinessSection(
                      title: t('dietPlan'),
                      sectionIcon: Icons.restaurant,
                      cardColor: cardColor,
                      bgColor: MmaColors.bgCard,
                      borderColor: MmaColors.borderDark,
                      child: Column(children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text('Actual: ${widget.manager.currentDiet.displayName}', style: const TextStyle(color: MmaColors.bloodRed, fontWeight: FontWeight.bold)),
                          Text('Peso: ${widget.manager.currentFighter.effectiveWeightKg.toStringAsFixed(1)} kg', style: const TextStyle(color: MmaColors.textPrimary, fontSize: 13)),
                        ]),
                        const SizedBox(height: 4),
                        Text(widget.manager.currentDiet.description, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 12)),
                        const SizedBox(height: 12),
                        ...DietPlan.values.map((d) => RadioListTile<DietPlan>(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          value: d,
                          groupValue: widget.manager.currentDiet,
                          title: Text('${d.displayName}${d.monthlyCost > 0 ? " (-\$${d.monthlyCost}/mes)" : ""}',
                              style: TextStyle(color: widget.manager.currentDiet == d ? MmaColors.bloodRed : MmaColors.textPrimary, fontSize: 13, fontWeight: widget.manager.currentDiet == d ? FontWeight.bold : FontWeight.normal)),
                          subtitle: Text(d.description, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11)),
                          activeColor: MmaColors.bloodRed,
                          onChanged: (v) => setState(() { if (v != null) widget.manager.currentDiet = v; }),
                        )),
                      ]),
                    ),

                    const SizedBox(height: 16.0),

                    // ESTILO DE VIDA
                    _buildBusinessSection(
                      title: t('lifestyle'),
                      sectionIcon: Icons.self_improvement,
                      cardColor: cardColor,
                      bgColor: MmaColors.bgCard,
                      borderColor: MmaColors.borderDark,
                      child: Column(children: [
                        Text('Actual: ${widget.manager.lifestyle.displayName}', style: const TextStyle(color: MmaColors.bloodRed, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        ...LifestyleChoice.values.map((lc) => RadioListTile<LifestyleChoice>(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          value: lc,
                          groupValue: widget.manager.lifestyle,
                          title: Text(lc.displayName, style: TextStyle(color: widget.manager.lifestyle == lc ? MmaColors.bloodRed : MmaColors.textPrimary, fontSize: 13, fontWeight: widget.manager.lifestyle == lc ? FontWeight.bold : FontWeight.normal)),
                          subtitle: Text(lc.description, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11)),
                          activeColor: MmaColors.bloodRed,
                          onChanged: (v) => setState(() { if (v != null) widget.manager.lifestyle = v; }),
                        )),
                      ]),
                    ),

                    const SizedBox(height: 30.0),
                  ],
                ),

                // ==============================================================
                // TAB 3: NEGOCIOS
                // ==============================================================
                ListView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 4.0),
                  children: [

                    // ── CONTRATO CON PROMOTORA ────────────────────────────
                    _buildBusinessSection(
                      title: t('leagueContract'),
                      bgColor: bgColor, cardColor: cardColor, borderColor: MmaColors.borderDark,
                      child: widget.manager.currentLeague == null
                          ? Text(t('noContract'),
                              style: TextStyle(color: const Color(0xFFFF8C00),
                                  fontStyle: FontStyle.italic))
                          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              // Liga nombre
                              Row(children: [
                                const Icon(Icons.workspace_premium,
                                    color: MmaColors.electricYellow, size: 18.0),
                                const SizedBox(width: 8.0),
                                // Expanded obligatorio: aquí cabía "UFC" de
                                // tres letras, y en cuanto la liga pasó a
                                // llamarse "Ultimate Fighting Association" se salía
                                // 106 px por la derecha.
                                Expanded(
                                  child: Text(widget.manager.currentLeague!.name,
                                      style: const TextStyle(
                                          color: MmaColors.textPrimary,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 16.0)),
                                ),
                              ]),
                              const SizedBox(height: 12.0),
                              // Datos del contrato
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  // Expanded: con bolsas de seis cifras los
                                  // tres bloques no cabian en una fila.
                                  Expanded(
                                    child: _buildContractStat('Peleas restantes',
 '${widget.manager.fightsLeftOnContract}'),
                                  ),
                                  Expanded(
                                    child: _buildContractStat('Bolsa por pelea',
 '\$${widget.manager.currentContractPurse}'),
                                  ),
                                  Expanded(
                                    child: _buildContractStat('Total contrato',
 '${widget.manager.contractSize} peleas'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14.0),
                              // Satisfacción de la promotora
                              Text(t('promoterSat'),
                                  style: TextStyle(
                                      color: MmaColors.textMuted,
                                      fontSize: 10.0,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.2)),
                              const SizedBox(height: 6.0),
                              Row(children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4.0),
                                    child: LinearProgressIndicator(
                                      value: widget.manager.promoterSatisfaction / 100.0,
                                      backgroundColor: MmaColors.bgSurface,
                                      color: widget.manager.promoterSatisfaction >= 60
                                          ? MmaColors.cyberCyan
                                          : widget.manager.promoterSatisfaction >= 30
                                              ? const Color(0xFFFFB300)
                                              : MmaColors.bloodRed,
                                      minHeight: 8.0,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10.0),
                                Text(widget.manager.promoterSatisfactionLabel,
                                    style: const TextStyle(
                                        color: MmaColors.textSecondary,
                                        fontSize: 11.0)),
                              ]),
                            ]),
                    ),

                    const SizedBox(height: 16.0),

                    // ── PATROCINADORES (multi-slot hasta 3) ──────────────
                    _buildMultiSponsorSection(cardColor, bgColor, MmaColors.borderDark),

                                        const SizedBox(height: 16.0),

                    _buildAgentSection(cardColor, bgColor, MmaColors.borderDark),

                    const SizedBox(height: 16.0),

                    // ── EQUIPO DE ESQUINA ─────────────────────────────────
                    _buildBusinessSection(
                      title: t('cornerTeam'),
                      bgColor: bgColor, cardColor: cardColor, borderColor: MmaColors.borderDark,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: MmaColors.borderDark),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<Cornerman>(
                              isExpanded: true,
                              value: widget.manager.currentCorner,
                              dropdownColor: bgColor,
                              icon: const Icon(Icons.group,
                                  color: MmaColors.bloodRed, size: 18.0),
                              items: availableCorners
                                  .map((Cornerman cm) => DropdownMenuItem<Cornerman>(
                                        value: cm,
                                        child: Text(
 '${cm.name}  —  -\$${cm.costPerFight} por pelea',
                                          style: const TextStyle(color: MmaColors.textPrimary,
                                              fontWeight: FontWeight.bold, fontSize: 13.0),
                                        ),
                                      ))
                                  .toList(),
                              onChanged: (Cornerman? val) =>
                                  setState(() => widget.manager.currentCorner = val!),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6.0),
                        Text(t('cornerHeals'),
                            style: TextStyle(color: MmaColors.textMuted, fontSize: 12.0,
                                fontStyle: FontStyle.italic)),
                      ]),
                    ),

                    const SizedBox(height: 16.0),

                    // ── INVERSIONES Y CIRUGÍAS ────────────────────────────
                    _buildBusinessSection(
                      title: t('investSurgery'),
                      bgColor: bgColor, cardColor: cardColor, borderColor: MmaColors.borderDark,
                      child: Column(
                        children: availableShopItems.map((item) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10.0),
                            child: Row(children: [
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(item.name,
                                      style: const TextStyle(color: MmaColors.textPrimary,
                                          fontWeight: FontWeight.bold, fontSize: 14.0)),
                                  const SizedBox(height: 3.0),
                                  Text(item.description,
                                      style: const TextStyle(color: MmaColors.textMuted, fontSize: 12.0)),
                                ]),
                              ),
                              const SizedBox(width: 12.0),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFFB300).withValues(alpha: 0.14),
                                  foregroundColor: const Color(0xFFFFB300),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10.0),
                                      side: const BorderSide(color: Color(0xFFFFB300), width: 1.0)),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14.0, vertical: 10.0),
                                  elevation: 0,
                                ),
                                onPressed: () => _buyItem(item),
                                child: Text('\$${item.price}',
                                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                              ),
                            ]),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 16.0),

                    // ACADEMIA MMA
                    _buildBusinessSection(
                      title: t('mmaAcademy'),
                      sectionIcon: Icons.school,
                      cardColor: cardColor,
                      bgColor: MmaColors.bgCard,
                      borderColor: MmaColors.borderDark,
                      child: widget.manager.academyLevel == 0
                        ? Column(children: [
                            Text(t('noAcademy'),
                                style: TextStyle(color: MmaColors.textSecondary, fontSize: 13)),
                            const SizedBox(height: 12),
                            ElevatedButton.icon(
                              onPressed: () => setState(() { final r = widget.manager.buildAcademy(); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(r))); }),
                              icon: const Icon(Icons.add_business, size: 16),
                              label: const Text('Abrir Academia (\$25,000)'),
                              style: ElevatedButton.styleFrom(backgroundColor: MmaColors.borderDark, foregroundColor: MmaColors.bloodRed),
                            ),
                          ])
                        : Column(children: [
                            Row(children: [
                              const Icon(Icons.school, color: Color(0xFFFFB300), size: 18),
                              const SizedBox(width: 8),
                              Text('Nivel ${widget.manager.academyLevel}/3  —  +\$${[800,2000,4500][widget.manager.academyLevel-1]}/mes',
                                  style: const TextStyle(color: Color(0xFFFFB300), fontWeight: FontWeight.bold)),
                            ]),
                            const SizedBox(height: 8),
                            if (widget.manager.academyLevel < 3)
                              ElevatedButton(
                                onPressed: () => setState(() { final r = widget.manager.buildAcademy(); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(r))); }),
                                style: ElevatedButton.styleFrom(backgroundColor: MmaColors.borderDark, foregroundColor: MmaColors.bloodRed),
                                child: Text('Mejorar a Nivel ${widget.manager.academyLevel+1} (\$${[25000,60000,120000][widget.manager.academyLevel]})'),
                              ),
                          ]),
                    ),

                    const SizedBox(height: 16.0),

                    // MARCA PERSONAL
                    _buildBusinessSection(
                      title: t('personalBrand'),
                      sectionIcon: Icons.verified,
                      cardColor: cardColor,
                      bgColor: MmaColors.bgCard,
                      borderColor: MmaColors.borderDark,
                      child: widget.manager.hasPersonalBrand
                        ? Row(children: [
                            const Icon(Icons.verified, color: MmaColors.bloodRed, size: 18),
                            const SizedBox(width: 8),
                            Text(t('brandRegistered'),
                                style: TextStyle(color: MmaColors.cyberCyan, fontSize: 13)),
                          ])
                        : Column(children: [
                            Text(t('registerBrand'),
                                style: TextStyle(color: MmaColors.textSecondary, fontSize: 13)),
                            const SizedBox(height: 10),
                            ElevatedButton.icon(
                              onPressed: widget.manager.money >= 15000 ? () => setState(() { final r = widget.manager.buildPersonalBrand(); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(r))); }) : null,
                              icon: const Icon(Icons.verified, size: 16),
                              label: const Text('Registrar Marca (\$15,000)'),
                              style: ElevatedButton.styleFrom(backgroundColor: MmaColors.borderDark, foregroundColor: MmaColors.bloodRed),
                            ),
                          ]),
                    ),

                    const SizedBox(height: 16.0),

                    // INVERSIONES
                    _buildBusinessSection(
                      title: 'INVERSIONES',
                      sectionIcon: Icons.trending_up,
                      cardColor: cardColor,
                      bgColor: MmaColors.bgCard,
                      borderColor: MmaColors.borderDark,
                      child: Column(children: [
                        if (widget.manager.activeInvestments.isEmpty)
                          Padding(
                            padding: EdgeInsets.only(bottom: 12),
                            child: Text(t('noInvest'),
                                style: TextStyle(color: MmaColors.textSecondary, fontSize: 13)),
                          )
                        else
                          ...widget.manager.activeInvestments.map((inv) => Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: MmaColors.bgSurface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: inv.hasLost ? MmaColors.bloodRed : MmaColors.borderDark),
                            ),
                            child: Row(children: [
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(inv.name, style: TextStyle(color: inv.hasLost ? MmaColors.bloodRed : MmaColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
                                Text(inv.hasLost ? 'PERDIDA' : '${inv.returnLabel}  ·  ${inv.weeksLeft} sem restantes',
                                    style: TextStyle(color: inv.hasLost ? MmaColors.bloodRed : const Color(0xFFFFB300), fontSize: 12)),
                              ])),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: MmaColors.bgSurface, borderRadius: BorderRadius.circular(6)),
                                child: Text(inv.riskLabel, style: const TextStyle(color: Color(0xFFFFB300), fontSize: 11, fontWeight: FontWeight.bold)),
                              ),
                            ]),
                          )),

                        if (widget.manager.activeInvestments.length < 3) ...[
                          const Divider(color: MmaColors.borderDark),
                          Text(t('newInvestment'), style: TextStyle(color: MmaColors.textSecondary, fontSize: 12)),
                          const SizedBox(height: 8),
                          ...List.generate(availableInvestments.length, (i) {
                            final data = availableInvestments[i];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                                tileColor: MmaColors.bgSurface,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: const BorderSide(color: MmaColors.borderDark)),
                                title: Text(data['name'] as String, style: const TextStyle(color: MmaColors.textPrimary, fontSize: 13, fontWeight: FontWeight.bold)),
                                subtitle: Text('\$${data['cost']} invertidos · +\$${data['weeklyReturn']}/sem · ${data['weeks']} sem', style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11)),
                                trailing: ElevatedButton(
                                  onPressed: widget.manager.money >= (data['cost'] as int) ? () => setState(() { final r = widget.manager.investMoney(i); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(r))); }) : null,
                                  style: ElevatedButton.styleFrom(backgroundColor: MmaColors.borderDark, foregroundColor: const Color(0xFFFFB300), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), minimumSize: Size.zero),
                                  child: Text(t('invest'), style: TextStyle(fontSize: 12)),
                                ),
                              ),
                            );
                          }),
                        ],
                      ]),
                    ),

                    const SizedBox(height: 30.0),
                  ],
                ),

                // ==============================================================
                // TAB 4: REDES SOCIALES
                // ==============================================================
                _buildSocialTab(),

                // ==============================================================
                // TAB 5: RANKING POR LIGAS
                // ==============================================================
                StatefulBuilder(
                  builder: (context, setRankState) {
                    _selectedRankLeague ??= widget.manager.currentLeague ?? availableLeagues.last;
                    final selLeague = _selectedRankLeague!;
                    final champion = widget.manager.getChampion(selLeague.acronym, f.weightClass);
                    final ranking = widget.manager.getLeagueRanking(selLeague);
                    return ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      children: [
                        // LEAGUE SELECTOR: horizontal scrollable pill buttons
                        _secHeader('SELECCIONAR LIGA', Icons.leaderboard),
                        SizedBox(
                          height: 42,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: availableLeagues
                                .where((l) => l.acronym != 'HDH')
                                .map((l) {
                                  final bool sel = selLeague == l;
                                  return GestureDetector(
                                    onTap: () => setRankState(() => _selectedRankLeague = l),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      margin: const EdgeInsets.only(right: 8),
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: sel ? MmaColors.bloodRed.withValues(alpha: 0.15) : MmaColors.bgCard,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: sel ? MmaColors.bloodRed : MmaColors.borderDark,
                                          width: sel ? 1.5 : 1.0,
                                        ),
                                        boxShadow: sel ? [BoxShadow(color: MmaColors.bloodRed.withValues(alpha: 0.25), blurRadius: 8)] : null,
                                      ),
                                      child: Text(l.acronym,
                                        style: TextStyle(
                                          color: sel ? MmaColors.bloodRed : MmaColors.textSecondary,
                                          fontSize: 12,
                                          fontWeight: sel ? FontWeight.w900 : FontWeight.w600,
                                          letterSpacing: 1.5,
                                        )),
                                    ),
                                  );
                                }).toList(),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // CHAMPION CARD: dramatic full-width
                        if (champion != null) ...[
                          Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: MmaColors.bgCard,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFFFB300).withValues(alpha: 0.6), width: 1.5),
                              boxShadow: [
                                BoxShadow(color: const Color(0xFFFFB300).withValues(alpha: 0.15), blurRadius: 20, spreadRadius: 2),
                              ],
                            ),
                            child: Column(children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: const BoxDecoration(
                                  color: MmaColors.bgSurface,
                                  borderRadius: BorderRadius.only(topLeft: Radius.circular(15), topRight: Radius.circular(15)),
                                ),
                                child: Row(children: [
                                  Container(
                                    padding: const EdgeInsets.all(7),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFB300).withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: const Color(0xFFFFB300).withValues(alpha: 0.5)),
                                    ),
                                    child: const Icon(Icons.emoji_events, color: Color(0xFFFFB300), size: 15),
                                  ),
                                  const SizedBox(width: 10),
                                  Flexible(
                                    child: Text(t('reigningChamp'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Color(0xFFFFB300), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2.5)),
                                  ),
                                  const Spacer(),
                                  Text(selLeague.acronym, style: const TextStyle(
                                    color: Color(0xFFFFB300), fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1)),
                                ]),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(children: [
                                  Container(
                                    width: 56, height: 56,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFB300).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: const Color(0xFFFFB300).withValues(alpha: 0.4)),
                                    ),
                                    child: const Icon(Icons.military_tech, color: Color(0xFFFFB300), size: 28),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(champion.fighterName,
                                      style: TextStyle(
                                        color: champion.fighterName == f.name ? MmaColors.electricYellow : MmaColors.textPrimary,
                                        fontSize: 20, fontWeight: FontWeight.w900,
                                        shadows: champion.fighterName == f.name
                                            ? [Shadow(color: MmaColors.electricYellow.withValues(alpha: 0.4), blurRadius: 8)]
                                            : null,
                                      )),
                                    const SizedBox(height: 4),
                                    // FittedBox: defensas + fecha no caben
                                    // junto al nombre del campeon en movil.
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Row(children: [
                                      const Icon(Icons.shield, color: Color(0xFFFFB300), size: 12),
                                      const SizedBox(width: 4),
                                      Text('${champion.defenses} defensas', style: const TextStyle(
                                        color: Color(0xFFFFB300), fontSize: 12, fontWeight: FontWeight.w700)),
                                      const SizedBox(width: 12),
                                      const Icon(Icons.calendar_today, color: MmaColors.textMuted, size: 10),
                                      const SizedBox(width: 4),
                                      Text('Desde ${champion.monthWon}/${champion.yearWon}',
                                        style: const TextStyle(color: MmaColors.textMuted, fontSize: 11)),
                                    ])),
                                    if (champion.fighterName == f.name) ...[
                                      const SizedBox(height: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: MmaColors.electricYellow.withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(color: MmaColors.electricYellow.withValues(alpha: 0.4)),
                                        ),
                                        child: Text(t('thatsYou'), style: TextStyle(
                                          color: MmaColors.electricYellow, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                                      ),
                                    ],
                                  ])),
                                ]),
                              ),
                            ]),
                          ),
                        ],

                        // RANKING LIST
                        _secHeader('RANKING ${selLeague.name.toUpperCase()}', Icons.format_list_numbered),
                        Container(
                          decoration: BoxDecoration(
                            color: MmaColors.bgCard,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: MmaColors.borderDark),
                          ),
                          child: Column(
                            children: [
                              // Weight class header
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                decoration: const BoxDecoration(
                                  color: MmaColors.bgSurface,
                                  borderRadius: BorderRadius.only(topLeft: Radius.circular(13), topRight: Radius.circular(13)),
                                ),
                                child: Row(children: [
                                  const Icon(Icons.fitness_center, color: MmaColors.bloodRed, size: 13),
                                  const SizedBox(width: 8),
                                  // 'LIGHT HEAVYWEIGHT (205 LBS)' con
                                  // letterSpacing 2 no cabe en un movil.
                                  Flexible(
                                    child: Text(f.weightClass.toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: MmaColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2)),
                                  ),
                                ]),
                              ),
                              if (ranking.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Text(
                                    // La DWC y el IMAF son vías de acceso, no ligas
                                    // con clasificación: getLeagueRanking() les
                                    // devuelve siempre lista vacía.
                                    (selLeague.acronym == 'DWC' || selLeague.acronym == 'IMAF')
                                        ? 'Esta competición no tiene ranking oficial. Es una vía de acceso: se entra por invitación, no por clasificación.'
                                        : 'No hay peleadores en esta liga para tu clase de peso.',
                                    style: const TextStyle(color: MmaColors.textMuted, fontStyle: FontStyle.italic)),
                                )
                              else
                                ...(() {
                                  final champs = ranking.where((x) => x.rank == 0).toList();
                                  final ranked = (ranking.where((x) => x.rank >= 1 && x.rank <= 15).toList()
                                    ..sort((a, b) => a.rank.compareTo(b.rank)));
                                  final unranked = ranking.where((x) => x.rank == 99).toList();
                                  return [...champs, ...ranked, ...unranked];
                                })().map((fighter) {
                                  final bool isChamp = fighter.rank == 0;
                                  final bool isMe = fighter.name == f.name;
                                  final String rankLabel = isChamp ? 'C' : (fighter.rank == 99 ? 'NR' : '#${fighter.rank}');
                                  final Color rankColor = isChamp ? const Color(0xFFFFB300) : (isMe ? MmaColors.cyberCyan : MmaColors.textMuted);
                                  final Color accentColor = isChamp ? const Color(0xFFFFB300) : (isMe ? MmaColors.cyberCyan : MmaColors.borderDark);
                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: isMe ? MmaColors.cyberCyan.withValues(alpha: 0.05) : Colors.transparent,
                                      border: Border(bottom: BorderSide(color: MmaColors.borderDark.withValues(alpha: 0.5), width: 0.5)),
                                    ),
                                    child: Row(children: [
                                      Container(
                                        width: 36, height: 36,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: accentColor.withValues(alpha: isChamp || isMe ? 0.15 : 0.08),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: accentColor.withValues(alpha: isChamp || isMe ? 0.5 : 0.2)),
                                        ),
                                        child: Text(rankLabel, style: TextStyle(
                                          color: rankColor, fontWeight: FontWeight.w900, fontSize: isChamp ? 12 : 11)),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                        Row(children: [
                                          Expanded(child: Text(
                                            fighter.name + (isMe ? '  ← TÚ' : ''),
                                            style: TextStyle(
                                              color: isMe ? MmaColors.cyberCyan : (isChamp ? const Color(0xFFFFB300) : MmaColors.textPrimary),
                                              fontWeight: FontWeight.w700, fontSize: 13),
                                          )),
                                          if (isChamp) const Icon(Icons.emoji_events, color: Color(0xFFFFB300), size: 14),
                                        ]),
                                        const SizedBox(height: 2),
                                        Text('${fighter.wins}V  ${fighter.losses}D  ${fighter.draws}E',
                                          style: const TextStyle(color: MmaColors.textMuted, fontSize: 11)),
                                      ])),
                                      const SizedBox(width: 8),
                                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                                        Text('${fighter.striking}', style: TextStyle(
                                          color: rankColor, fontSize: 11, fontWeight: FontWeight.w900)),
                                        const Text('STR', style: TextStyle(
                                          color: MmaColors.textMuted, fontSize: 9, letterSpacing: 1)),
                                      ]),
                                    ]),
                                  );
                                }).toList(),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildCombatNavBar(),
    );
  }

  // ==========================================================================
  // --- COMBAT NAV BAR ---
  // ==========================================================================
  Widget _buildCombatNavBar() {
    final m = widget.manager;
    // Qué tabs tienen notificaciones pendientes
    final List<bool> hasBadge = [
      m.pendingEvent != null || m.currentOffer != null, // INICIO
      false, // PERFIL
      false, // GYM
      m.currentLeagueOffer != null || m.pendingAgentOffer != null ||
          m.pendingAgentRenewalOffer != null || m.pendingRenewalOffers.isNotEmpty ||
          m.pendingSponsorOffer != null, // BIZZ
      // SOCIAL: menciones sin responder (mismo filtro que _buildSocialTab).
      // Antes usaba isHighlight, que dejaba el badge encendido para siempre.
      m.socialFeed.any((p) => !p.isPlayer &&
          p.content.contains(m.currentFighter.name) &&
          !_dismissedMentions.contains(p)),
      false, // RANK
    ];
    const tabs = [
      (Icons.sports_mma,      Icons.sports_mma,          'INICIO'),
      (Icons.person_outline,  Icons.person,               'PERFIL'),
      (Icons.fitness_center,  Icons.fitness_center,       'GYM'),
      (Icons.work_outline,    Icons.work,                 'BIZZ'),
      (Icons.tag,             Icons.tag,                  'SOCIAL'),
      (Icons.leaderboard,     Icons.leaderboard,          'RANK'),
    ];
    return SafeArea(
      top: false,
      child: Container(
        height: 64,
        decoration: const BoxDecoration(
          color: MmaColors.bgCard,
          border: Border(top: BorderSide(color: MmaColors.borderDark, width: 1.0)),
        ),
        child: Row(
          children: List.generate(tabs.length, (i) {
            final bool active = i == _selectedIndex;
            final bool badge = hasBadge[i] && !active;
            final tab = tabs[i];
            return Expanded(
              child: GestureDetector(
                onTap: () => _onItemTapped(i),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (active)
                      Container(
                        width: 24, height: 2,
                        margin: const EdgeInsets.only(bottom: 4),
                        decoration: BoxDecoration(
                          color: MmaColors.bloodRed,
                          borderRadius: BorderRadius.circular(2),
                          boxShadow: [BoxShadow(color: MmaColors.bloodRed.withValues(alpha: 0.7), blurRadius: 6)],
                        ),
                      )
                    else
                      const SizedBox(height: 6),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: active ? BoxDecoration(
                            color: MmaColors.bloodRed.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: MmaColors.bloodRed.withValues(alpha: 0.3)),
                          ) : null,
                          child: Icon(
                            active ? tab.$2 : tab.$1,
                            color: active ? MmaColors.bloodRed : MmaColors.textMuted,
                            size: 18,
                          ),
                        ),
                        if (badge)
                          Positioned(
                            right: -3, top: -3,
                            child: Container(
                              width: 8, height: 8,
                              decoration: BoxDecoration(
                                color: MmaColors.bloodRed,
                                shape: BoxShape.circle,
                                boxShadow: [BoxShadow(color: MmaColors.bloodRed.withValues(alpha: 0.7), blurRadius: 4)],
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(tab.$3,
                      style: TextStyle(
                        color: active ? MmaColors.bloodRed : MmaColors.textMuted,
                        fontSize: 8.5,
                        fontWeight: active ? FontWeight.w900 : FontWeight.w500,
                        letterSpacing: active ? 1.2 : 0.5,
                      )),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  // ==========================================================================
  // --- WIDGETS DE APOYO PARA EL BUILD ---
  // ==========================================================================

  // REDES SOCIALES: panel de respuestas predefinidas a menciones
  // ============================================================
  // SOCIAL TAB
  // ============================================================

  Widget _buildSocialTab() {
    final m = widget.manager;
    final f = m.currentFighter;
    final String playerHandle = '@${f.name.replaceAll(' ', '').toLowerCase()}';
    // Se listan las últimas menciones, estén marcadas como vistas o no: al
    // entrar en el tab se marcan todas, y si se filtrara por no vistas la
    // pantalla se quedaría en blanco justo al abrirla.
    final pendingMentions = m.socialFeed
        .where((p) => !p.isPlayer && p.content.contains(f.name))
        .toList();
    // El feed general excluye lo que ya sale en HABLAN DE TI: si no, el mismo
    // post aparecía dos veces seguidas en la misma pantalla.
    final mostradasArriba = pendingMentions.take(4).toSet();
    final otrosPosts =
        m.socialFeed.where((p) => !mostradasArriba.contains(p)).toList();

    final bool hasFight = m.scheduledFight != null;
    final bool alreadyTrashTalked = f.trashTalkPending;
    final bool alreadyRespectful = f.wasRespectfulPending;

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      children: [
        // ── PERFIL ───────────────────────────────────────────
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: MmaColors.bgCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: MmaColors.cyberCyan.withValues(alpha: 0.25), width: 1.5),
          ),
          child: Row(children: [
            Container(
              width: 50, height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: MmaColors.cyberCyan.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: MmaColors.cyberCyan.withValues(alpha: 0.45), width: 1.5),
              ),
              child: Text(
                f.name.isNotEmpty ? f.name[0].toUpperCase() : '?',
                style: const TextStyle(color: MmaColors.cyberCyan, fontSize: 22, fontWeight: FontWeight.w900),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(f.name, style: const TextStyle(color: MmaColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w900)),
              Text(playerHandle, style: const TextStyle(color: MmaColors.textMuted, fontSize: 11)),
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.people_outline, color: MmaColors.cyberCyan, size: 13),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(f.followerString,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: MmaColors.cyberCyan, fontSize: 12, fontWeight: FontWeight.w900)),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text('seguidores',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: MmaColors.textMuted, fontSize: 11)),
                ),
              ]),
            ])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              _socialStatPill(Icons.military_tech_outlined, '${f.reputation}', MmaColors.electricYellow),
              const SizedBox(height: 5),
              _socialStatPill(Icons.emoji_events_outlined, '${f.wins}V-${f.losses}D', MmaColors.textSecondary),
            ]),
          ]),
        ),

        // ── ACCIONES PRE-PELEA (solo si hay rival programado) ────
        if (hasFight) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: MmaColors.bgCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: MmaColors.borderDark),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.sports_mma, color: MmaColors.bloodRed, size: 13),
                const SizedBox(width: 6),
                Text('vs ${m.scheduledFight!.opponent.name}',
                    style: const TextStyle(color: MmaColors.bloodRed, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: _socialActionButton(
                  label: alreadyTrashTalked ? 'TRASH TALK ✓' : 'TRASH TALK',
                  icon: Icons.whatshot,
                  color: MmaColors.bloodRed,
                  enabled: !alreadyTrashTalked && !alreadyRespectful,
                  // `doTrashTalk` ya publica el mensaje en el feed, que está
                  // justo debajo: el snackbar solo repetía lo mismo tapándolo.
                  onTap: () => setState(() => m.doTrashTalk()),
                )),
                const SizedBox(width: 8),
                Expanded(child: _socialActionButton(
                  label: alreadyRespectful ? 'RESPETAR ✓' : 'RESPETAR',
                  icon: Icons.handshake_outlined,
                  color: MmaColors.cyberCyan,
                  enabled: !alreadyTrashTalked && !alreadyRespectful,
                  onTap: () => setState(() => m.beRespectful()),
                )),
              ]),
              if (alreadyTrashTalked || alreadyRespectful)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    alreadyTrashTalked ? '⚡ Has retado al rival. Los medios te observan.' : '🤝 Has mostrado respeto. La clase suma puntos.',
                    style: const TextStyle(color: MmaColors.textMuted, fontSize: 10, fontStyle: FontStyle.italic),
                  ),
                ),
            ]),
          ),
        ],

        // Aquí iba el bloque de PUBLICAR con cuatro frases hechas. Fuera: el
        // jugador no quiere poder publicar ni responder nada. Las redes son
        // una ventana a lo que se dice de él, no una herramienta más.

        // ── LO QUE DICEN DE TI ────────────────────────────────
        // Antes esto era un carrusel con botones para responder o ignorar
        // cada mención. Ahora solo se leen: el jugador no interactúa.
        if (pendingMentions.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              Container(
                  width: 3,
                  height: 14,
                  color: MmaColors.cyberCyan,
                  margin: const EdgeInsets.only(right: 8)),
              const Icon(Icons.alternate_email,
                  color: MmaColors.cyberCyan, size: 13),
              const SizedBox(width: 6),
              Text(t('theyTalk'),
                  style: TextStyle(
                      color: MmaColors.textMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5)),
              const SizedBox(width: 8),
              Expanded(child: Container(height: 1, color: MmaColors.borderDark)),
            ]),
          ),
          ...pendingMentions.take(4).map(_buildFeedPostCard),
          const SizedBox(height: 4),
        ],

        // ── ÚLTIMAS NOTICIAS ──────────────────────────────────
        if (m.socialNewsFeed.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              Container(width: 3, height: 14, color: const Color(0xFFFFB300), margin: const EdgeInsets.only(right: 8)),
              const Icon(Icons.notifications_active, color: Color(0xFFFFB300), size: 13),
              const SizedBox(width: 6),
              const Text('NOTICIAS', style: TextStyle(color: MmaColors.textMuted, fontSize: 10,
                  fontWeight: FontWeight.w900, letterSpacing: 1.5)),
              const SizedBox(width: 8),
              Expanded(child: Container(height: 1, color: MmaColors.borderDark)),
            ]),
          ),
          ...m.socialNewsFeed.take(3).map((news) => Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              color: const Color(0xFFFFB300).withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFFFB300).withValues(alpha: 0.2)),
            ),
            child: Row(children: [
              const Icon(Icons.chevron_right, color: Color(0xFFFFB300), size: 12),
              const SizedBox(width: 6),
              Expanded(child: Text(news, style: const TextStyle(
                  color: MmaColors.textSecondary, fontSize: 11.5, height: 1.3))),
            ]),
          )),
          const SizedBox(height: 4),
        ],

        // ── FEED ─────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(children: [
            Container(width: 3, height: 14, color: MmaColors.cyberCyan, margin: const EdgeInsets.only(right: 8)),
            const Icon(Icons.dynamic_feed, color: MmaColors.cyberCyan, size: 13),
            const SizedBox(width: 6),
            const Text('FEED', style: TextStyle(color: MmaColors.textMuted, fontSize: 10,
                fontWeight: FontWeight.w900, letterSpacing: 1.5)),
            const SizedBox(width: 8),
            Expanded(child: Container(height: 1, color: MmaColors.borderDark)),
            Text('${otrosPosts.length} posts',
                style: const TextStyle(color: MmaColors.textMuted, fontSize: 9)),
          ]),
        ),

        if (otrosPosts.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Center(child: Text(t('noFeed'),
                style: const TextStyle(color: MmaColors.textMuted, fontStyle: FontStyle.italic, fontSize: 12))),
          )
        else
          ...otrosPosts.map(_buildFeedPostCard),
      ],
    );
  }

  Widget _socialStatPill(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: color, size: 10),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
      ]),
    );
  }

  Widget _socialActionButton({
    required String label, required IconData icon,
    required Color color, required bool enabled, required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: enabled ? color.withValues(alpha: 0.12) : MmaColors.bgSurface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: enabled ? color.withValues(alpha: 0.5) : MmaColors.borderDark, width: 1.5),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: enabled ? color : MmaColors.textMuted, size: 13),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(
              color: enabled ? color : MmaColors.textMuted,
              fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
        ]),
      ),
    );
  }

  Widget _buildFeedPostCard(SocialPost post) {
    final Color accent = post.isHighlight
        ? const Color(0xFFFFB300)
        : post.isPlayer
            ? MmaColors.cyberCyan
            : MmaColors.textMuted;
    final String ini = post.author.isNotEmpty ? post.author[0].toUpperCase() : '?';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: post.isHighlight
            ? const Color(0xFFFFB300).withValues(alpha: 0.06)
            : post.isPlayer
                ? MmaColors.cyberCyan.withValues(alpha: 0.04)
                : MmaColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: accent.withValues(alpha: post.isPlayer || post.isHighlight ? 0.30 : 0.12),
          width: post.isPlayer || post.isHighlight ? 1.5 : 1.0,
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
          child: Row(children: [
            Container(
              width: 30, height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: accent.withValues(alpha: 0.3)),
              ),
              child: Text(ini, style: TextStyle(color: accent, fontWeight: FontWeight.w900, fontSize: 13)),
            ),
            const SizedBox(width: 8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(post.author, style: TextStyle(
                  color: post.isPlayer ? MmaColors.cyberCyan : MmaColors.textPrimary,
                  fontWeight: FontWeight.w800, fontSize: 12)),
              Text(post.handle, style: const TextStyle(color: MmaColors.textMuted, fontSize: 10)),
            ])),
            Text(post.timeLabel, style: const TextStyle(color: MmaColors.textMuted, fontSize: 10)),
            if (post.isHighlight) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB300).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFFFB300).withValues(alpha: 0.35)),
                ),
                child: const Text('VIRAL', style: TextStyle(color: Color(0xFFFFB300), fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
              ),
            ],
            if (post.isPlayer) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: MmaColors.cyberCyan.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: MmaColors.cyberCyan.withValues(alpha: 0.3)),
                ),
                child: const Text('TÚ', style: TextStyle(color: MmaColors.cyberCyan, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
              ),
            ],
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Text(post.content,
              style: const TextStyle(color: MmaColors.textPrimary, fontSize: 12.5, height: 1.45)),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: MmaColors.borderDark.withValues(alpha: 0.4), width: 0.5)),
          ),
          child: Row(children: [
            Icon(Icons.favorite_outline, color: post.isHighlight ? MmaColors.bloodRed : MmaColors.textMuted, size: 12),
            const SizedBox(width: 4),
            Text('${post.likes}', style: TextStyle(
                color: post.isHighlight ? MmaColors.bloodRed : MmaColors.textMuted, fontSize: 10, fontWeight: FontWeight.w700)),
            const SizedBox(width: 12),
            const Icon(Icons.repeat, color: MmaColors.textMuted, size: 12),
            const SizedBox(width: 4),
            Text('${post.retweets}', style: const TextStyle(color: MmaColors.textMuted, fontSize: 10)),
          ]),
        ),
      ]),
    );
  }

  Widget _buildPrimaryActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required Color borderColor,
    required VoidCallback onPressed,
  }) {
    return MmaTactileButton(
      label: label,
      icon: icon,
      accentColor: borderColor, // We use borderColor as the neon accent color
      onTap: onPressed,
      height: 56.0,
    );
  }

  Widget _buildSecondaryActionButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 13.0),
        decoration: BoxDecoration(
          color: MmaColors.bgCard,
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: MmaColors.borderDark, width: 1.0),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15.0, color: MmaColors.textSecondary),
            const SizedBox(width: 8.0),
            // Etiquetas largas ('VER FICHA COMPLETA DEL RIVAL') se salian del
            // boton: ahora ceden con puntos suspensivos.
            Flexible(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: MmaColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.0,
                    letterSpacing: 1.0,
                  )),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // --- FICHA DEL RIVAL ---
  // ==========================================================================
  void _showRivalInfoDialog(Fighter rival) {
    // Determinar estilo de lucha dominante
    String fightingStyle;
    int maxStat = [rival.striking, rival.grappling, rival.submissions].reduce((a, b) => a > b ? a : b);
    if (maxStat == rival.striking && rival.striking > rival.grappling + 10) {
      fightingStyle = 'Striker — Busca el KO de pie';
    } else if (maxStat == rival.grappling && rival.grappling > rival.striking + 10) {
      fightingStyle = 'Grappler — Domina en el suelo';
    } else if (rival.submissions > 75 && rival.submissions >= rival.striking) {
      fightingStyle = 'Especialista en Sumisiones — BJJ';
    } else {
      fightingStyle = 'Completo — Peligroso en todas las areas';
    }

    // Tendencia KO vs SUB
    String finishTendency = '';
    if (rival.kos > rival.subs * 2) finishTendency = 'Finalizador por KO';
    else if (rival.subs > rival.kos * 2) finishTendency = 'Finalizador por Sumision';
    else if (rival.kos + rival.subs > 0) finishTendency = 'Finalizador mixto';
    else finishTendency = 'Tiende a la decision';

    // Racha actual
    String streakInfo;
    if (rival.winStreak >= 3) streakInfo = 'Racha ganadora: ${rival.winStreak} victorias seguidas';
    else if (rival.winStreak == 0 && rival.losses > 0) streakInfo = 'Viene de una derrota reciente';
    else streakInfo = 'En forma (${rival.winStreak} victorias seguidas)';

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: MmaColors.bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.0),
          side: const BorderSide(color: MmaColors.borderDark, width: 1.0),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cabecera
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10.0),
                    decoration: BoxDecoration(
                      color: MmaColors.bloodRed.withValues(alpha:0.1),
                      borderRadius: BorderRadius.circular(14.0),
                    ),
                    child: const Icon(Icons.person_search, color: MmaColors.bloodRed, size: 24.0),
                  ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(rival.name.toUpperCase(),
                            style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900, fontSize: 18.0)),
                        // 70 peleadores de la base no tienen apodo: sin esto
                        // les sale un par de comillas vacías bajo el nombre.
                        if (rival.nickname.trim().isNotEmpty)
                          Text('"${rival.nickname}"',
                              style: const TextStyle(color: MmaColors.electricYellow, fontStyle: FontStyle.italic, fontSize: 13.0)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                    decoration: BoxDecoration(
                      color: MmaColors.borderDark,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Text(rival.rankString,
                        style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 12.0)),
                  ),
                ],
              ),

              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Divider(color: MmaColors.borderDark),
              ),

              // Record y datos básicos
              _rivalInfoRow(Icons.sports_mma, 'Record Oficial', rival.recordString),
              const SizedBox(height: 8.0),
              _rivalInfoRow(Icons.cake, 'Edad', '${rival.age} años — ${rival.weightClass}'),
              const SizedBox(height: 8.0),
              _rivalInfoRow(Icons.trending_up, 'Estado de forma', streakInfo),
              const SizedBox(height: 8.0),
              _rivalInfoRow(Icons.style, 'Estilo de combate', fightingStyle),
              const SizedBox(height: 8.0),
              _rivalInfoRow(Icons.flash_on, 'Tendencia', finishTendency),

              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Divider(color: MmaColors.borderDark),
              ),

              // Stats clave
              Text(t('mainAttributes'),
                  style: TextStyle(color: MmaColors.textMuted, fontSize: 10.0, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
              const SizedBox(height: 12.0),
              _rivalStatBar('Striking', rival.striking, MmaColors.bloodRed),
              _rivalStatBar('Grappling', rival.grappling, MmaColors.bloodRed),
              _rivalStatBar('Sumisiones', rival.submissions, MmaColors.cyberCyan),
              _rivalStatBar('Def. Derribo', rival.takedownDefense, const Color(0xFFFF8C00)),
              _rivalStatBar('Poder de KO', rival.power, MmaColors.bloodRed),
              _rivalStatBar('Cardio', rival.cardio, const Color(0xFFFFB300)),
              _rivalStatBar('Barbilla', rival.chin, const Color(0xFFFF8C00)),

              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Divider(color: MmaColors.borderDark),
              ),

              // Consejo táctico
              Container(
                padding: const EdgeInsets.all(14.0),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB300).withValues(alpha:0.05),
                  borderRadius: BorderRadius.circular(14.0),
                  border: Border.all(color: const Color(0xFFFFB300).withValues(alpha:0.2)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.lightbulb_outline, color: const Color(0xFFFFB300), size: 16.0),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: Text(
                        _getRivalTacticalAdvice(rival, widget.manager.currentFighter),
                        style: const TextStyle(color: const Color(0xFFFFB300), fontSize: 12.0, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20.0),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MmaColors.borderDark,
                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.0)),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('CERRAR', style: TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rivalInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: MmaColors.textMuted, size: 14.0),
        const SizedBox(width: 8.0),
        Text('$label: ', style: const TextStyle(color: MmaColors.textMuted, fontSize: 12.0)),
        Expanded(
          child: Text(value, style: const TextStyle(color: MmaColors.textPrimary, fontSize: 12.0, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _rivalStatBar(String label, int value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Row(
        children: [
          SizedBox(width: 96.0, child: Text(label,
              style: const TextStyle(color: MmaColors.textSecondary, fontSize: 10.5, fontWeight: FontWeight.w600, letterSpacing: 0.3))),
          Expanded(
            child: Stack(children: [
              Container(
                height: 10,
                decoration: BoxDecoration(
                  color: MmaColors.bgSurface,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: MmaColors.borderDark),
                ),
              ),
              FractionallySizedBox(
                widthFactor: (value / 100).clamp(0.0, 1.0),
                child: Container(
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(5),
                    boxShadow: [BoxShadow(color: color.withValues(alpha: 0.45), blurRadius: 5)],
                  ),
                ),
              ),
            ]),
          ),
          const SizedBox(width: 10.0),
          Container(
            width: 34, height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: color.withValues(alpha: 0.4)),
            ),
            child: Text('$value', style: TextStyle(color: color, fontSize: 11.0, fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }

  String _getRivalTacticalAdvice(Fighter rival, Fighter player) {
    if (rival.grappling > rival.striking + 15 && player.takedownDefense > 75) {
      return 'Consejo: Tu defensa de derribos es buena. Mantente de pie y usa tu striking.';
    } else if (rival.grappling > rival.striking + 15) {
      return 'PELIGRO: Es un grappler nato. Evita el clinch y el suelo a toda costa.';
    } else if (rival.striking > rival.grappling + 15 && player.grappling > 70) {
      return 'Consejo: Lleva la pelea al suelo. Tu grappling supera su defensa de derribos.';
    } else if (rival.striking > rival.grappling + 15) {
      return 'PELIGRO: Striker peligroso. No te quedes parado, muevete y no te cambies.';
    } else if (rival.chin < 65) {
      return 'Punto debil detectado: Tiene la barbilla floja. Busca el KO con golpes de poder.';
    } else if (rival.cardio < 65) {
      return 'Punto debil detectado: Se cansa. Lleva la pelea a rondas tardia y presiona fuerte en el R3.';
    } else {
      return 'Rival completo. No hay puntos debiles claros. Pelea inteligente y ejecuta tu plan A.';
    }
  }

  Widget _buildLeagueOfferCard(Color cardColor, Color bgColor) {
    final oferta = widget.manager.currentLeagueOffer!;
    // Las ofertas de la UFA y de la DWC se tiñen de dorado: son el
    // techo de la carrera y tienen que distinguirse de un vistazo del resto.
    final bool esGrande =
        oferta.league.acronym == 'DWC' || oferta.league.acronym == 'UFA';
    return _panelCard(
      etiqueta: oferta.isRenewal
          ? 'RENOVACIÓN'
          : (oferta.isFirstPro && oferta.purse == 0)
              ? 'IMAF'
              : oferta.isFirstPro
                  ? 'PRIMER CONTRATO'
                  : oferta.league.acronym == 'DWC'
                      ? 'CONTENDER SERIES'
                      : oferta.league.acronym == 'UFA'
                          ? 'LA UFA LLAMA'
                          : 'OFERTA DE LIGA',
      icono: esGrande ? Icons.workspace_premium : Icons.assignment,
      acento: esGrande ? MmaColors.electricYellow : MmaColors.cyberCyan,
      children: [
          Text(
            widget.manager.currentLeagueOffer!.league.name,
            style: const TextStyle(
                color: MmaColors.textPrimary, fontSize: 16.0, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4.0),
          Text(
 '\$${widget.manager.currentLeagueOffer!.purse} por pelea  —  ${widget.manager.currentLeagueOffer!.fights} peleas',
            style: const TextStyle(color: Color(0xFFFFB300), fontSize: 14.0),
          ),
          if (widget.manager.currentLeagueOffer!.league.acronym == 'DWC') ...[
            const SizedBox(height: 8.0),
            Container(
              padding: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: MmaColors.electricYellow.withValues(alpha:0.08),
                borderRadius: BorderRadius.circular(8.0),
                border: Border.all(color: MmaColors.electricYellow.withValues(alpha:0.3)),
              ),
              child: Row(children: [
                Icon(Icons.emoji_events, color: MmaColors.electricYellow, size: 16),
                SizedBox(width: 8),
                Expanded(child: Text(
 t('oneFightDeal'),
                  style: TextStyle(color: MmaColors.electricYellow, fontSize: 12.0),
                )),
              ]),
            ),
          ],
          const SizedBox(height: 16.0),
          if (widget.manager.currentLeagueOffer!.isFirstPro) ...[
            // Primer contrato profesional: obligatorio, solo se puede aceptar
            Text(
 t('firstProContract'),
              style: TextStyle(
                  color: const Color(0xFFFFB800),
                  fontSize: 12.0,
                  fontStyle: FontStyle.italic),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10.0),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: MmaColors.cyberCyan,
                  padding: const EdgeInsets.symmetric(vertical: 14.0),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.0)),
                ),
                onPressed: () async {
                  final isRenewal = widget.manager.currentLeagueOffer!.isRenewal;
                  setState(() => widget.manager.acceptLeagueOffer());
                  _autoSave();
                  if (Random().nextInt(100) < 30) {
                    await AdService.showRewarded(
                      context,
                      title: isRenewal ? '¡Contrato renovado!' : '¡Bienvenido a la liga!',
                      description: isRenewal
                          ? 'Ve un anuncio y gana +5 de Reputación extra por renovación.'
                          : 'Ve un anuncio y gana +5 de Reputación extra como bonus de debut.',
                      rewardLabel: '+5 Reputación',
                      onRewarded: () => setState(() {
                        widget.manager.bonusReputation += 5;
                      }),
                    );
                  }
                },
                child: Text(t('signProContract'),
                    style: TextStyle(
                        color: MmaColors.textPrimary, fontWeight: FontWeight.bold)),
              ),
            ),
          ] else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: MmaColors.textSecondary,
                      side: const BorderSide(color: MmaColors.textMuted),
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.0)),
                    ),
                    onPressed: () {
                      setState(() => widget.manager.declineLeagueOffer());
                      _autoSave();
                    },
                    child: const Text('RECHAZAR',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MmaColors.cyberCyan,
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.0)),
                    ),
                    onPressed: () async {
                      final isRenewal = widget.manager.currentLeagueOffer!.isRenewal;
                      setState(() => widget.manager.acceptLeagueOffer());
                  _autoSave();
                      if (Random().nextInt(100) < 30) {
                        await AdService.showRewarded(
                          context,
                          title: isRenewal ? '¡Contrato renovado!' : '¡Bienvenido a la liga!',
                          description: isRenewal
                              ? 'Ve un anuncio y gana +5 de Reputación extra por renovación.'
                              : 'Ve un anuncio y gana +5 de Reputación extra como bonus de debut.',
                          rewardLabel: '+5 Reputación',
                          onRewarded: () => setState(() {
                            widget.manager.bonusReputation += 5;
                          }),
                        );
                      }
                    },
                    child: const Text('FIRMAR',
                        style: TextStyle(
                            color: MmaColors.textPrimary, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
      ],
    );
  }

  Widget _buildAgentOfferNotifCard(Color cardColor) {
    final m = widget.manager;
    final offer = m.pendingAgentOffer!;
    return Container(
      margin: const EdgeInsets.only(bottom: 8.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: MmaColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MmaColors.cyberCyan.withValues(alpha:0.4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.handshake, color: MmaColors.cyberCyan, size: 16),
          const SizedBox(width: 8),
          Flexible(
            child: Text(t('agentOffer'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: MmaColors.cyberCyan,
                    fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
          ),
        ]),
        const SizedBox(height: 6),
        Text(offer.agent.name, style: const TextStyle(color: MmaColors.textPrimary,
            fontWeight: FontWeight.w900, fontSize: 14)),
        const SizedBox(height: 2),
        Text(offer.pitch, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 12, height: 1.4)),
        const SizedBox(height: 4),
        Text('${offer.agent.feePercentage}% comisión  ·  ${offer.proposedMonths} meses  ·  +${offer.agent.reputationBonus} rep bonus',
            style: const TextStyle(color: MmaColors.textMuted, fontSize: 11)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: OutlinedButton(
            onPressed: () => setState(() { m.declineAgentOffer(); }),
            style: OutlinedButton.styleFrom(foregroundColor: MmaColors.textMuted,
                side: const BorderSide(color: MmaColors.textMuted), visualDensity: VisualDensity.compact),
            child: Text(t('reject')),
          )),
          const SizedBox(width: 8),
          Expanded(child: ElevatedButton(
            // Sin aviso al firmar: la tarjeta desaparece y el representante ya
            // aparece en la ficha. Un snackbar aquí es una notificación por
            // pulsar, que es justo lo que no queremos en el dashboard.
            onPressed: () {
              setState(() => m.acceptAgentOffer());
              _autoSave();
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFBF5FFF).withValues(alpha: 0.18),
                foregroundColor: const Color(0xFFBF5FFF),
                side: const BorderSide(color: Color(0xFFBF5FFF), width: 1.0),
                elevation: 0,
                visualDensity: VisualDensity.compact),
            child: Text(t('sign'), style: TextStyle(fontWeight: FontWeight.w900)),
          )),
        ]),
      ]),
    );
  }

  Widget _buildAgentRenewalNotifCard(Color cardColor) {
    final m = widget.manager;
    final offer = m.pendingAgentRenewalOffer!;
    return Container(
      margin: const EdgeInsets.only(bottom: 8.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: MmaColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MmaColors.cyberCyan.withValues(alpha:0.4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.autorenew, color: MmaColors.cyberCyan, size: 16),
          const SizedBox(width: 8),
          Text(t('contractRenewal'), style: TextStyle(color: MmaColors.cyberCyan,
              fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        ]),
        const SizedBox(height: 6),
        Text(offer.agent.name, style: const TextStyle(color: MmaColors.textPrimary,
            fontWeight: FontWeight.w900, fontSize: 14)),
        const SizedBox(height: 2),
        Text(offer.pitch, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 12, height: 1.4)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: OutlinedButton(
            onPressed: () => setState(() { m.pendingAgentRenewalOffer = null; m.agentRenewalRejected = true; }),
            style: OutlinedButton.styleFrom(foregroundColor: MmaColors.textMuted,
                side: const BorderSide(color: MmaColors.textMuted), visualDensity: VisualDensity.compact),
            child: Text(t('reject')),
          )),
          const SizedBox(width: 8),
          Expanded(child: ElevatedButton(
            onPressed: () => setState(() {
              m.agentContract = AgentContract(
                agent: offer.agent,
                monthsRemaining: offer.proposedMonths,
                monthsTotal: offer.proposedMonths,
              );
              m.pendingAgentRenewalOffer = null;
            }),
            style: ElevatedButton.styleFrom(
                backgroundColor: MmaColors.cyberCyan.withValues(alpha: 0.15),
                foregroundColor: MmaColors.cyberCyan,
                side: const BorderSide(color: MmaColors.cyberCyan, width: 1.0),
                elevation: 0,
                visualDensity: VisualDensity.compact),
            child: Text(t('renew'), style: TextStyle(fontWeight: FontWeight.w900)),
          )),
        ]),
      ]),
    );
  }

  Widget _buildFightStatCompRow(String label, int playerVal, int rivalVal) {
    final bool winning = playerVal >= rivalVal;
    final Color playerColor = winning ? MmaColors.cyberCyan : MmaColors.bloodRed;
    final Color rivalColor = winning ? MmaColors.textMuted : MmaColors.bloodRed;
    final double pFrac = (playerVal / 100).clamp(0.0, 1.0);
    final double rFrac = (rivalVal / 100).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        // 40px no daban para 'POTENCIA' con letterSpacing y se partia en dos
        // lineas ('POTENC / IA'). Visto en el emulador.
        SizedBox(width: 56, child: Text(label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: MmaColors.textMuted, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 0.5))),
        const SizedBox(width: 4),
        Expanded(child: LayoutBuilder(builder: (ctx, c) {
          final double bw = c.maxWidth;
          return Stack(children: [
            Container(height: 4, width: bw, decoration: BoxDecoration(
              color: MmaColors.bgSurface, borderRadius: BorderRadius.circular(2))),
            Container(height: 4, width: bw * pFrac, decoration: BoxDecoration(
              color: playerColor.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(2))),
          ]);
        })),
        const SizedBox(width: 6),
        SizedBox(width: 24, child: Text('$playerVal',
          textAlign: TextAlign.right,
          style: TextStyle(color: playerColor, fontSize: 10, fontWeight: FontWeight.w900))),
        const SizedBox(width: 4),
        const Text('·', style: TextStyle(color: MmaColors.textMuted, fontSize: 10)),
        const SizedBox(width: 4),
        SizedBox(width: 24, child: Text('$rivalVal',
          style: TextStyle(color: rivalColor, fontSize: 10, fontWeight: FontWeight.w700))),
        const SizedBox(width: 6),
        Expanded(child: LayoutBuilder(builder: (ctx, c) {
          final double bw = c.maxWidth;
          return Stack(children: [
            Container(height: 4, width: bw, decoration: BoxDecoration(
              color: MmaColors.bgSurface, borderRadius: BorderRadius.circular(2))),
            Container(height: 4, width: bw * rFrac, decoration: BoxDecoration(
              color: rivalColor.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(2))),
          ]);
        })),
      ]),
    );
  }

  Widget _buildFightStatComparison(Fighter opponent) {
    final f = widget.manager.currentFighter;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: MmaColors.bgSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: MmaColors.borderDark),
      ),
      child: Column(children: [
        Row(children: [
          Expanded(child: Text('TÚ', textAlign: TextAlign.center,
            style: const TextStyle(color: MmaColors.cyberCyan, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.2))),
          const SizedBox(width: 88),
          Expanded(child: Text('RIVAL', textAlign: TextAlign.center,
            style: const TextStyle(color: MmaColors.textMuted, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1.2))),
        ]),
        const SizedBox(height: 6),
        _buildFightStatCompRow('GOLPEO', f.striking, opponent.striking),
        _buildFightStatCompRow('LUCHA', f.grappling, opponent.grappling),
        _buildFightStatCompRow('CARDIO', f.cardio, opponent.cardio),
        _buildFightStatCompRow('POTENCIA', f.power, opponent.power),
      ]),
    );
  }

  Widget _buildFightOfferCard(Color cardColor) {
    final opponent = widget.manager.currentOffer!.opponent;
    // Las rivalidades existían solo por dentro: subían el press rating y
    // nada más. El jugador no tenía forma de saber que el nombre que le
    // ofrecían era el tipo que le ganó hace dos años.
    final bool esRival = widget.manager.rivals.contains(opponent.name);
    final int veces = widget.manager.rivalryFights[opponent.name] ?? 0;
    return _panelCard(
      etiqueta: esRival ? 'OFERTA DE PELEA  ·  RIVALIDAD' : 'OFERTA DE PELEA',
      icono: Icons.sports_mma,
      acento: MmaColors.bloodRed,
      children: [
          if (esRival) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 5.0),
              decoration: BoxDecoration(
                color: MmaColors.bloodRed.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6.0),
                border: Border.all(color: MmaColors.bloodRed.withValues(alpha: 0.5)),
              ),
              child: Text(
                veces >= 2
                    ? '⚔️ TRILOGÍA — bolsa +25%'
                    : (veces >= 1 ? '🔁 REMATCH — bolsa +15%' : '⚔️ CUENTA PENDIENTE'),
                style: const TextStyle(
                    color: MmaColors.bloodRed, fontSize: 11.0,
                    fontWeight: FontWeight.w900, letterSpacing: 0.5),
              ),
            ),
            const SizedBox(height: 8.0),
          ],
          Text(
            widget.manager.currentLeague?.acronym == 'DWC'
                ? opponent.name
                : '${opponent.name}  (${opponent.rankString})',
            style: const TextStyle(
                color: MmaColors.textPrimary, fontSize: 16.0, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4.0),
          Text(
 '\$${widget.manager.currentOffer!.purse}  —  Semana ${widget.manager.currentOffer!.targetWeek}, Mes ${widget.manager.currentOffer!.targetMonth}/${widget.manager.currentOffer!.targetYear}',
            style: const TextStyle(color: MmaColors.textSecondary, fontSize: 13.0),
          ),
          const SizedBox(height: 12.0),
          _buildFightStatComparison(opponent),
          const SizedBox(height: 10.0),

          // Botón ficha del rival
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: MmaColors.bloodRed,
              side: const BorderSide(color: MmaColors.bloodRed, width: 1.0),
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              minimumSize: const Size(double.infinity, 40.0),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
            ),
            onPressed: () => _showRivalInfoDialog(opponent),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.person_search, size: 16.0),
                SizedBox(width: 6.0),
                Text(t('viewRival'), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.0)),
              ],
            ),
          ),
          const SizedBox(height: 10.0),

          Row(
            children: [
              // Ocultar RECHAZAR en el torneo IMMAF (pelea obligatoria)
              if (widget.manager.isProfessional) ...[
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: MmaColors.textMuted,
                      side: BorderSide(
                          color: widget.manager.rejectedFights >= 3
                              ? MmaColors.borderDark
                              : MmaColors.textMuted),
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.0)),
                    ),
                    onPressed: widget.manager.rejectedFights >= 3
                        ? null
                        : () => setState(() => widget.manager.declineOffer()),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'RECHAZAR (${3 - widget.manager.rejectedFights} restantes)',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.0),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12.0),
              ],
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MmaColors.cyberCyan.withValues(alpha: 0.15),
                    foregroundColor: MmaColors.cyberCyan,
                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.0),
                        side: const BorderSide(color: MmaColors.cyberCyan, width: 1.5)),
                    elevation: 0,
                  ),
                  onPressed: () => setState(() => widget.manager.acceptOffer()),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.manager.isProfessional ? 'ACEPTAR' : 'ACEPTAR (OBLIGATORIO)',
                      style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1),
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  // ==========================================================================
  // BANNER K.O.T.S. — visible mientras el torneo underground está en curso
  // ==========================================================================
  Widget _buildKotsBanner(Color cardColor) {
    final m = widget.manager;
    final bool isFinal = m.kotsRound == 1;
    final Color accent = const Color(0xFFFF8C00); // naranja underground

    Widget roundPip(String label, bool active, bool done) {
      final Color c = done
          ? MmaColors.fluorGreen
          : (active ? accent : MmaColors.textMuted);
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          margin: const EdgeInsets.symmetric(horizontal: 3.0),
          decoration: BoxDecoration(
            color: c.withValues(alpha: active || done ? 0.14 : 0.05),
            borderRadius: BorderRadius.circular(6.0),
            border: Border.all(color: c.withValues(alpha: active ? 0.8 : 0.3)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (done)
                const Icon(Icons.check, color: MmaColors.fluorGreen, size: 11.0),
              if (done) const SizedBox(width: 4.0),
              Text(label,
                  style: TextStyle(
                      color: c,
                      fontSize: 10.0,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0)),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11.0, vertical: 8.0),
      margin: const EdgeInsets.only(bottom: 8.0),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: accent.withValues(alpha: 0.6), width: 1.5),
        boxShadow: [
          BoxShadow(color: accent.withValues(alpha: 0.10), blurRadius: 12.0),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6.0),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(color: accent.withValues(alpha: 0.5)),
                ),
                child: Icon(Icons.local_fire_department,
                    color: accent, size: 15.0),
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: Text(t('kotsTournament'),
                    style: TextStyle(
                        color: accent,
                        fontSize: 11.0,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5)),
              ),
              if (m.kotsTrophies > 0) ...[
                const Icon(Icons.emoji_events,
                    color: MmaColors.electricYellow, size: 13.0),
                const SizedBox(width: 3.0),
                Text('${m.kotsTrophies}',
                    style: const TextStyle(
                        color: MmaColors.electricYellow,
                        fontSize: 12.0,
                        fontWeight: FontWeight.w900)),
              ],
            ],
          ),
          const SizedBox(height: 7.0),
          Row(
            children: [
              roundPip('SEMIFINAL', !isFinal, isFinal),
              roundPip('GRAN FINAL', isFinal, false),
            ],
          ),
          const SizedBox(height: 7.0),
          Text(
            '${t('kotsNoRecord')}${t('kotsNoRecordTail')}',
            style: TextStyle(
                color: MmaColors.textSecondary, fontSize: 11.0, height: 1.25),
          ),
          if (m.kotsUFARisk) ...[
            const SizedBox(height: 6.0),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 9.0, vertical: 5.0),
              decoration: BoxDecoration(
                color: MmaColors.bloodRed.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(8.0),
                border:
                    Border.all(color: MmaColors.bloodRed.withValues(alpha: 0.5)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded,
                      color: MmaColors.bloodRed, size: 14.0),
                  SizedBox(width: 7.0),
                  Expanded(
                    child: Text(
                      t('ufaForbids'),
                      style: TextStyle(
                          color: MmaColors.bloodRed,
                          fontSize: 10.5,
                          height: 1.25,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFightCalendarCard(
      Color cardColor, bool isFightWeek, int weeksToFight) {
    final bool isKots = widget.manager.scheduledFight!.isKotsFight;
    final Color kotsAccent = const Color(0xFFFF8C00);
    final String headerLabel = isKots
        ? (widget.manager.kotsRound == 1
            ? 'K.O.T.S. — GRAN FINAL · SIN RÉCORD OFICIAL'
            : 'K.O.T.S. — SEMIFINAL · SIN RÉCORD OFICIAL')
        : 'CALENDARIO OFICIAL DE PELEA';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
      margin: const EdgeInsets.only(bottom: 8.0),
      decoration: BoxDecoration(
        color: cardColor,
        border: Border.all(
            color: isKots
                ? kotsAccent.withValues(alpha: isFightWeek ? 0.8 : 0.5)
                : (isFightWeek
                    ? MmaColors.bloodRed.withValues(alpha:0.7)
                    : MmaColors.textMuted),
            width: isFightWeek ? 2.0 : 1.0),
        borderRadius: BorderRadius.circular(16.0),
      ),
      // Compacto a proposito: los mismos datos en tres filas en vez de cinco
      // centradas. Con la tarjeta anterior el boton de "Descansar" del panel
      // de accion se salia de pantalla y habia que scrollear.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(headerLabel,
              style: TextStyle(
                  color: isKots ? kotsAccent : MmaColors.textMuted,
                  fontWeight: FontWeight.w900,
                  fontSize: 9.5,
                  letterSpacing: 1.5)),
          const SizedBox(height: 7.0),
          // Rival y cuenta atras en la misma linea.
          Row(children: [
            Expanded(
              child: Text(
                'vs ${widget.manager.scheduledFight!.opponent.name.toUpperCase()}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: MmaColors.textPrimary,
                    fontSize: 17.0,
                    fontWeight: FontWeight.w900,
                    height: 1.1),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
              decoration: BoxDecoration(
                color: isFightWeek
                    ? MmaColors.bloodRed.withValues(alpha: 0.15)
                    : MmaColors.borderDark,
                borderRadius: BorderRadius.circular(7.0),
              ),
              child: Text(
                isFightWeek
                    ? 'HOY'
                    : 'Faltan ${weeksToFight > 15 ? '${weeksToFight ~/ 15} mes${weeksToFight ~/ 15 > 1 ? 'es' : ''} y ${((weeksToFight % 15) * 2)} días' : '${weeksToFight * 2} días'}',
                style: TextStyle(
                    color: isFightWeek
                        ? MmaColors.bloodRed
                        : MmaColors.textSecondary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11.5),
              ),
            ),
          ]),
          const SizedBox(height: 3.0),
          Row(children: [
            const Icon(Icons.event, color: MmaColors.electricYellow, size: 12),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                widget.manager.scheduledFight!.dateString,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: MmaColors.electricYellow,
                    fontSize: 12.0,
                    fontWeight: FontWeight.bold),
              ),
            ),
            if (isFightWeek) ...[
              const SizedBox(width: 8),
              Flexible(
                child: Text(t('combatDay'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: MmaColors.bloodRed,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1)),
              ),
            ],
          ]),
          const SizedBox(height: 8),
          // AD: Ver ficha completa del rival
          if (!isFightWeek)
            GestureDetector(
              onTap: () async {
                final opponent = widget.manager.scheduledFight!.opponent;
                await AdService.showRewarded(
                  context,
                  title: 'Ficha completa: ${opponent.name}',
                  description: 'Ve un anuncio para desbloquear todos los stats y el historial de tu próximo rival.',
                  rewardLabel: 'Ficha desbloqueada',
                  onRewarded: () {
                    showDialog(
                      context: context,
                      builder: (_) => Dialog(
                        backgroundColor: MmaColors.bgSurface,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
                            side: const BorderSide(color: MmaColors.borderDark)),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              const Icon(Icons.person_pin, color: MmaColors.bloodRed, size: 18),
                              const SizedBox(width: 8),
                              Text(opponent.name.toUpperCase(), style: const TextStyle(
                                  color: MmaColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w900)),
                            ]),
                            const SizedBox(height: 4),
                            Text(opponent.recordString, style: const TextStyle(
                                color: MmaColors.textSecondary, fontSize: 12)),
                            const Divider(color: MmaColors.borderDark, height: 20),
                            _rivalStatRow('Striking',  opponent.striking),
                            _rivalStatRow('Grappling', opponent.grappling),
                            _rivalStatRow('Cardio',    opponent.cardio),
                            _rivalStatRow('Poder KO',  opponent.power),
                            _rivalStatRow('Barbilla',  opponent.chin),
                            _rivalStatRow('Fight IQ',  opponent.fightIq),
                            const SizedBox(height: 14),
                            SizedBox(width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: MmaColors.bloodRed.withValues(alpha:0.12),
                                    foregroundColor: MmaColors.bloodRed,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10),
                                        side: const BorderSide(color: MmaColors.bloodRed))),
                                onPressed: () => Navigator.pop(context),
                                child: const Text('CERRAR'),
                              ),
                            ),
                          ]),
                        ),
                      ),
                    );
                  },
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: MmaColors.bgSurface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: MmaColors.borderDark),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.play_circle_outline, color: MmaColors.bloodRed, size: 13),
                  SizedBox(width: 6),
                  Text(t('viewRivalFull'), style: TextStyle(
                      color: MmaColors.textSecondary, fontSize: 10.5,
                      fontWeight: FontWeight.w900, letterSpacing: 1)),
                  SizedBox(width: 4),
                  Icon(Icons.lock_open_outlined, color: MmaColors.textMuted, size: 11),
                ]),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWaitingCard(Color cardColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
      margin: const EdgeInsets.only(bottom: 10.0),
      decoration: BoxDecoration(
        color: MmaColors.bgSurface,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: MmaColors.borderDark, width: 1.0),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.hourglass_empty, color: MmaColors.textMuted, size: 20.0),
            SizedBox(height: 6.0),
            Text(
 t('waitingCall'),
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: MmaColors.textMuted,
                  fontStyle: FontStyle.italic,
                  fontSize: 13.0),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFreeAgentCard(Color cardColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
      margin: const EdgeInsets.only(bottom: 10.0),
      decoration: BoxDecoration(
        color: MmaColors.bgSurface,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: MmaColors.borderDark, width: 1.0),
      ),
      child: const Center(
        child: Column(
          children: [
            Icon(Icons.work_off, color: const Color(0xFFFF8C00), size: 20.0),
            SizedBox(height: 10.0),
            Text(
 'Eres Agente Libre.\nVe a la pestana de Negocios o avanza dias para recibir ofertas de ligas.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: MmaColors.textSecondary,
                  fontStyle: FontStyle.italic,
                  fontSize: 13.0),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBusinessSection({
    required String title,
    required Color cardColor,
    required Color bgColor,
    required Color borderColor,
    required Widget child,
    IconData sectionIcon = Icons.article_outlined,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: MmaColors.bgSurface,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: MmaColors.bloodRed.withValues(alpha: 0.3), width: 1.0),
        boxShadow: [
          BoxShadow(color: MmaColors.bloodRed.withValues(alpha: 0.06), blurRadius: 16, spreadRadius: 1),
          BoxShadow(color: MmaColors.bgVoid.withValues(alpha: 0.5), blurRadius: 8, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
            decoration: BoxDecoration(
              color: MmaColors.bgCard,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(13),
                topRight: Radius.circular(13),
              ),
              border: Border(bottom: BorderSide(color: MmaColors.bloodRed.withValues(alpha: 0.25))),
            ),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: MmaColors.bloodRed.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: MmaColors.bloodRed.withValues(alpha: 0.4)),
                ),
                child: Icon(sectionIcon, color: MmaColors.bloodRed, size: 13),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                color: MmaColors.textPrimary,
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.5,
              )),
              ),
              const Spacer(),
              Container(width: 24, height: 1, color: MmaColors.bloodRed.withValues(alpha: 0.4)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: child,
          ),
        ],
      ),
    );
  }


  // =========================================================================
  // --- POST-FIGHT STATS CON SCORECARDS DE 3 JUECES ---
  // =========================================================================
  Widget _buildPostFightStats(FightEngine engine, Fighter player, Fighter opponent) {
    const Color cardBg = MmaColors.bgCard;

    // En FightEngine, fighterA siempre es el player (se pasa primero desde home_screen)
    final String nameA = player.name;

    Widget statRow(String label, String valA, String valB, {bool highlightA = false, bool highlightB = false}) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3.0),
        child: Row(children: [
          SizedBox(width: 52, child: Text(valA,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: highlightA ? MmaColors.cyberCyan : MmaColors.textPrimary,
                fontWeight: highlightA ? FontWeight.w900 : FontWeight.w600,
                fontSize: 13,
              ))),
          Expanded(child: Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: MmaColors.textMuted, fontSize: 10, letterSpacing: 0.6))),
          SizedBox(width: 52, child: Text(valB,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: highlightB ? MmaColors.bloodRed : MmaColors.textPrimary,
                fontWeight: highlightB ? FontWeight.w900 : FontWeight.w600,
                fontSize: 13,
              ))),
        ]),
      );
    }

    // Encabezado de nombres
    Widget header = Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(children: [
        Expanded(child: Text(nameA.split(' ').first.toUpperCase(),
            textAlign: TextAlign.center,
            style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900, fontSize: 13))),
        const SizedBox(width: 8),
        Expanded(child: Text('vs', textAlign: TextAlign.center,
            style: const TextStyle(color: MmaColors.textMuted, fontSize: 11))),
        const SizedBox(width: 8),
        Expanded(child: Text(engine.fightWinner?.name != player.name
            ? (engine.fightWinner?.name.split(' ').first.toUpperCase() ?? 'RIVAL')
            : 'RIVAL',
            textAlign: TextAlign.center,
            style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900, fontSize: 13))),
      ]),
    );

    bool aWinsStrikes = engine.strikesA >= engine.strikesB;
    bool aWinsSig = engine.sigStrikesA >= engine.sigStrikesB;
    bool aWinsTD = engine.takedownsA >= engine.takedownsB;

    Widget statsBlock = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(children: [
        header,
        const Divider(color: MmaColors.borderDark, height: 10),
        statRow('GOLPES TOTALES', '${engine.strikesA}', '${engine.strikesB}',
            highlightA: aWinsStrikes, highlightB: !aWinsStrikes),
        statRow('SIGNIFICATIVOS', '${engine.sigStrikesA}', '${engine.sigStrikesB}',
            highlightA: aWinsSig, highlightB: !aWinsSig),
        statRow('DERRIBOS', '${engine.takedownsA}', '${engine.takedownsB}',
            highlightA: aWinsTD, highlightB: !aWinsTD),
        statRow('KNOCKDOWNS', '${engine.knockdownsA}', '${engine.knockdownsB}',
            highlightA: engine.knockdownsA > engine.knockdownsB,
            highlightB: engine.knockdownsB > engine.knockdownsA),
        statRow('INTENTOS SUB.', '${engine.subAttemptsA}', '${engine.subAttemptsB}'),
        statRow('CORTES', '${engine.cutsA.length}', '${engine.cutsB.length}',
            highlightA: engine.cutsA.isEmpty, highlightB: engine.cutsB.isEmpty),
      ]),
    );

    // Scorecard por juez
    Widget scorecardBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 14, bottom: 8),
          child: Text(t('judgeCards'),
              style: TextStyle(color: MmaColors.textMuted, fontSize: 10,
                  fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        ),
        ...List.generate(FightEngine.judgeNames.length, (j) {
          final int sA = j < engine.judgeScoresA.length ? engine.judgeScoresA[j] : 0;
          final int sB = j < engine.judgeScoresB.length ? engine.judgeScoresB[j] : 0;
          final bool judgeForA = sA > sB;
          final bool judgeForB = sB > sA;
          final Color judgeColor = judgeForA ? MmaColors.cyberCyan
              : (judgeForB ? MmaColors.bloodRed : MmaColors.textMuted);

          return Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: judgeColor.withValues(alpha:0.3)),
            ),
            child: Row(children: [
              Icon(Icons.person, color: MmaColors.textMuted, size: 14),
              const SizedBox(width: 6),
              Expanded(child: Text(FightEngine.judgeNames[j],
                  style: const TextStyle(color: MmaColors.textSecondary, fontSize: 12,
                      fontWeight: FontWeight.bold))),
              Text('$sA — $sB',
                  style: TextStyle(color: judgeColor, fontSize: 14,
                      fontWeight: FontWeight.w900)),
              const SizedBox(width: 8),
              Text(judgeForA ? nameA.split(' ').first
                  : (judgeForB ? opponent.name.split(' ').first
                      : 'EMPATE'),
                  style: TextStyle(color: judgeColor, fontSize: 10,
                      fontWeight: FontWeight.bold)),
            ]),
          );
        }),

        // Historial de rounds
        if (engine.judgesScorecards.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(t('roundByRound'),
              style: TextStyle(color: MmaColors.textMuted, fontSize: 10,
                  fontWeight: FontWeight.w900, letterSpacing: 1.5)),
          const SizedBox(height: 6),
          ...engine.judgesScorecards.map((card) => Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Text(card,
                style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11,
                    fontFamily: 'monospace')),
          )),
        ],
      ],
    );

    return Column(children: [statsBlock, scorecardBlock]);
  }

  // =========================================================================
  // --- SECCIÓN PATROCINADORES ---
  // =========================================================================
  Widget _buildMultiSponsorSection(Color cardColor, Color bgColor, Color borderColor) {
    final m = widget.manager;
    final newOffer = m.pendingSponsorOffer;
    final totalIncome = m.totalSponsorIncome;

    return _buildBusinessSection(
      title: 'PATROCINADORES',
      bgColor: bgColor, cardColor: cardColor, borderColor: MmaColors.borderDark,
      sectionIcon: Icons.attach_money,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // Ingresos totales
        if (m.activeSponsors.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFB300).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFFFB300).withValues(alpha: 0.25)),
            ),
            child: Row(children: [
              const Icon(Icons.payments, color: Color(0xFFFFB300), size: 16),
              const SizedBox(width: 8),
              Text(
 'Ingresos: \$$totalIncome/mes  |  ${m.activeSponsors.length}/${Manager.maxSponsorSlots} slots',
                style: const TextStyle(color: Color(0xFFFFB300),
                    fontWeight: FontWeight.bold, fontSize: 13)),
            ]),
          ),

        // Los 3 slots
        for (int _si = 0; _si < Manager.maxSponsorSlots; _si++) ...[
          if (_si < m.activeSponsors.length)
            _buildSponsorSlot(m, _si)
          else
            Container(
              margin: const EdgeInsets.only(bottom: 8, top: 2),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.02),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
              ),
              child: Row(children: [
                const Icon(Icons.add_circle_outline, color: MmaColors.textMuted, size: 15),
                const SizedBox(width: 8),
                Flexible(
                  child: Text('Slot ${_si + 1} libre — las marcas te contactarán',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: MmaColors.textMuted,
                          fontStyle: FontStyle.italic, fontSize: 12)),
                ),
              ]),
            ),
        ],

        // Oferta nueva pendiente
        if (newOffer != null) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFB300).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFFFB300).withValues(alpha: 0.35)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.star, color: Color(0xFFFFB300), size: 14),
                const SizedBox(width: 6),
                Expanded(child: Text('NUEVA OFERTA: ${newOffer.sponsor.name}',
                    style: const TextStyle(color: MmaColors.textPrimary,
                        fontWeight: FontWeight.w900, fontSize: 13))),
              ]),
              const SizedBox(height: 4),
              Text(newOffer.pitch, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11)),
              const SizedBox(height: 4),
              Text('+\$${newOffer.sponsor.monthlyIncome}/mes base',
                  style: const TextStyle(color: Color(0xFFFFB300),
                      fontWeight: FontWeight.bold, fontSize: 12)),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: MmaColors.textMuted,
                    side: const BorderSide(color: MmaColors.textMuted),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  onPressed: () => setState(() => m.declineSponsorOffer()),
                  child: const Text('RECHAZAR'),
                )),
                const SizedBox(width: 10),
                Expanded(child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: m.activeSponsors.length >= Manager.maxSponsorSlots
                        ? MmaColors.borderDark
                        : const Color(0xFFFFB300).withValues(alpha: 0.15),
                    foregroundColor: m.activeSponsors.length >= Manager.maxSponsorSlots
                        ? MmaColors.textMuted : const Color(0xFFFFB300),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(
                            color: m.activeSponsors.length >= Manager.maxSponsorSlots
                                ? MmaColors.borderDark : const Color(0xFFFFB300),
                            width: 1.0)),
                    elevation: 0,
                  ),
                  onPressed: m.activeSponsors.length >= Manager.maxSponsorSlots
                      ? null
                      : () => setState(() => m.acceptSponsorOffer()),
                  child: Text(
                    m.activeSponsors.length >= Manager.maxSponsorSlots ? 'SLOTS LLENOS' : 'FIRMAR',
                    style: const TextStyle(fontWeight: FontWeight.w900)),
                )),
              ]),
            ]),
          ),
        ],
      ]),
    );
  }

  Widget _buildSponsorSlot(Manager m, int idx) {
    final contract = m.activeSponsors[idx];
    final renewal = m.pendingRenewalOffers
        .where((o) => o.sponsor.name == contract.sponsor.name)
        .firstOrNull;
    return Container(
      margin: const EdgeInsets.only(bottom: 8, top: 2),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: MmaColors.bgVoid,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: contract.isExpiring
                ? const Color(0xFFFFB300).withValues(alpha: 0.5)
                : MmaColors.borderDark),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.handshake, color: Color(0xFFFFB300), size: 15),
          const SizedBox(width: 6),
          Expanded(child: Text(contract.sponsor.name,
              style: const TextStyle(color: MmaColors.textPrimary,
                  fontWeight: FontWeight.w900, fontSize: 13))),
          Text('\$${widget.manager.contractActualIncome(contract)}/mes',
              style: const TextStyle(color: Color(0xFFFFB300),
                  fontSize: 12, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 4),
        Text('Quedan ${contract.monthsRemaining} mes(es)  ·  ${contract.durationLabel}',
            style: TextStyle(
                color: contract.isExpiring ? const Color(0xFFFFB300) : MmaColors.textMuted,
                fontSize: 11)),
        if (renewal != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFB300).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFFFB300).withValues(alpha: 0.3)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('renewalOffer'),
                  style: TextStyle(color: const Color(0xFFFFB300),
                      fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
              const SizedBox(height: 4),
              Text(renewal.pitch,
                  style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: MmaColors.textMuted,
                    side: const BorderSide(color: MmaColors.textMuted),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  onPressed: () => setState(() {
                    m.pendingRenewalOffers
                        .removeWhere((o) => o.sponsor.name == contract.sponsor.name);
                  }),
                  child: Text(t('dontRenew'), style: TextStyle(fontSize: 11)),
                )),
                const SizedBox(width: 8),
                Expanded(child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFB300).withValues(alpha: 0.15),
                    foregroundColor: const Color(0xFFFFB300),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                        side: const BorderSide(color: Color(0xFFFFB300), width: 1.0)),
                    elevation: 0,
                  ),
                  onPressed: () => setState(() => m.renewSponsorContractAt(idx)),
                  child: const Text('RENOVAR',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                )),
              ]),
            ]),
          ),
        ] else ...[
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              icon: const Icon(Icons.cancel_outlined, color: MmaColors.bloodRed, size: 13),
              label: Text(t('terminate'),
                  style: TextStyle(color: MmaColors.bloodRed, fontSize: 11)),
              style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
              onPressed: () => setState(() => m.dropSponsorContract(idx)),
            ),
          ),
        ],
      ]),
    );
  }



  // =========================================================================
  // --- SECCIÓN REPRESENTANTE ---
  // =========================================================================
  Widget _buildAgentSection(Color cardColor, Color bgColor, Color borderColor) {
    final m = widget.manager;
    final contract = m.agentContract;
    final offer = m.pendingAgentOffer;
    final agent = m.currentAgent;

    return _buildBusinessSection(
      title: 'REPRESENTANTE',
      bgColor: bgColor, cardColor: cardColor, borderColor: MmaColors.borderDark,
      sectionIcon: Icons.person_pin_outlined,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        if (contract != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: MmaColors.bgCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: contract.isExpiring
                  ? const Color(0xFFFFB300).withValues(alpha:0.5) : MmaColors.cyberCyan.withValues(alpha:0.2)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.business_center, color: MmaColors.cyberCyan, size: 15),
                const SizedBox(width: 8),
                Expanded(child: Text(agent.name, style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900, fontSize: 13))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: MmaColors.cyberCyan.withValues(alpha:0.15), borderRadius: BorderRadius.circular(4)),
                  child: Text(agent.tier.toUpperCase(), style: const TextStyle(color: MmaColors.cyberCyan, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)),
                ),
              ]),
              const SizedBox(height: 6),
              Text(agent.description, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11, height: 1.4)),
              const SizedBox(height: 8),
              Row(children: [
                _buildContractStat('Comisión', '${agent.feePercentage}%'),
                const SizedBox(width: 12),
                _buildContractStat('Rep bonus', '+${agent.reputationBonus}'),
                const SizedBox(width: 12),
                _buildContractStat('Quedan', '${contract.monthsRemaining} mes'),
              ]),
              if (contract.isExpiring)
                Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text('️ Contrato a punto de expirar', style: TextStyle(color: const Color(0xFFFFB300), fontSize: 11)),
                ),
            ]),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              icon: const Icon(Icons.person_remove, color: MmaColors.bloodRed, size: 13),
              label: Text(t('terminate'), style: TextStyle(color: MmaColors.bloodRed, fontSize: 11)),
              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
              onPressed: () => setState(() {
                final msg = m.fireAgent();
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: MmaColors.bgCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: MmaColors.bloodRed, width: 1)),
          content: Text(msg, style: const TextStyle(color: MmaColors.bloodRed, fontWeight: FontWeight.w700))));
              }),
            ),
          ),
        ] else ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha:0.03), borderRadius: BorderRadius.circular(8), border: Border.all(color: MmaColors.borderDark)),
            child: Row(children: [
              Icon(Icons.person_off, color: MmaColors.textMuted, size: 16),
              SizedBox(width: 8),
              Expanded(child: Text(t('noManager'), style: TextStyle(color: MmaColors.textMuted, fontSize: 12, fontStyle: FontStyle.italic))),
            ]),
          ),
        ],

        if (offer != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: MmaColors.bgSurface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: MmaColors.bloodRed.withValues(alpha:0.35)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.person_add, color: MmaColors.bloodRed, size: 14),
                const SizedBox(width: 6),
                Expanded(child: Text('OFERTA: ${offer.agent.name}', style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900, fontSize: 13))),
              ]),
              const SizedBox(height: 4),
              Text(offer.pitch, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11, fontStyle: FontStyle.italic)),
              const SizedBox(height: 6),
              Text('${offer.agent.feePercentage}% comisión  ·  +${offer.agent.reputationBonus} rep  ·  ${offer.proposedMonths} meses',
                  style: const TextStyle(color: MmaColors.bloodRed, fontSize: 11, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: OutlinedButton(
                  style: OutlinedButton.styleFrom(foregroundColor: MmaColors.textMuted, side: const BorderSide(color: MmaColors.textMuted), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
                  onPressed: () => setState(() { m.declineAgentOffer(); }),
                  child: const Text('RECHAZAR'),
                )),
                const SizedBox(width: 10),
                Expanded(child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: MmaColors.bloodRed, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
                  onPressed: contract != null ? null : () => setState(() {
                    final msg = m.acceptAgentOffer();
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: MmaColors.bgCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: MmaColors.cyberCyan, width: 1)),
          content: Text(msg, style: const TextStyle(color: MmaColors.cyberCyan, fontWeight: FontWeight.w700))));
                  }),
                  child: const Text('ACEPTAR', style: TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.bold)),
                )),
              ]),
            ]),
          ),
        ],
      ]),
    );
  }

  Widget _buildGymDropdown(Color bgColor) {
    final rep = widget.manager.currentFighter.reputation;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 4.0),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(16.0), border: Border.all(color: MmaColors.textMuted, width: 1.0)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Gym>(
          isExpanded: true,
          value: () {
            final filtered = availableGyms.where((g) => rep >= g.minReputation).toList();
            final cur = widget.manager.currentGym;
            if (cur != null && filtered.contains(cur)) return cur;
            return filtered.isNotEmpty ? filtered.first : availableGyms.first;
          }(),
          dropdownColor: bgColor,
          icon: Icon(Icons.arrow_drop_down, color: MmaColors.bloodRed),
          items: availableGyms.where((g) => rep >= g.minReputation).map((Gym gym) =>
            DropdownMenuItem<Gym>(
              value: gym,
              child: Text('${gym.name}  —  \$${gym.monthlyCost}/mes',
                  style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13.0)),
            )
          ).toList(),
          onChanged: (Gym? newGym) => setState(() => widget.manager.currentGym = newGym),
        ),
      ),
    );
  }

  Widget _buildPlayerGymBadge(PlayerGym gym) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [const Color(0xFFFFB300).withValues(alpha:0.12), const Color(0xFFFF8C00).withValues(alpha:0.06)]),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFFB300).withValues(alpha:0.4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.home_work, color: const Color(0xFFFFB300), size: 16),
          const SizedBox(width: 8),
          Expanded(child: Text(gym.name, style: const TextStyle(color: const Color(0xFFFFB300), fontWeight: FontWeight.w900, fontSize: 14))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: const Color(0xFFFFB300).withValues(alpha:0.2), borderRadius: BorderRadius.circular(4)),
            child: Text('NIV ${gym.level}', style: const TextStyle(color: const Color(0xFFFFB300), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)),
          ),
        ]),
        const SizedBox(height: 4),
        Text(gym.levelLabel, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11), overflow: TextOverflow.ellipsis, maxLines: 1),
        const SizedBox(height: 6),
        Row(children: [
          _buildContractStat('Calidad', '${gym.effectiveQualityMultiplier}x'),
          const SizedBox(width: 10),
          _buildContractStat('Coaches', '${gym.coaches.length}'),
          const SizedBox(width: 10),
          _buildContractStat('Equipos', '${gym.facilities.length}'),
          const SizedBox(width: 10),
          _buildContractStat('/mes', '\$${gym.totalMonthlyCost}'),
        ]),
      ]),
    );
  }

  // =========================================================================
  // --- GYM PROPIO: BOTÓN DE ENTRADA + BOTTOM SHEET ---
  // =========================================================================

  Widget _buildOwnGymEntryButton() {
    final m = widget.manager;
    final gym = m.playerGym;
    final hasGym = gym != null;
    return GestureDetector(
      onTap: () => _showOwnGymSheet(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: hasGym ? const Color(0xFFFFB300).withValues(alpha:0.07) : Colors.white.withValues(alpha:0.03),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: hasGym ? const Color(0xFFFFB300).withValues(alpha:0.35) : MmaColors.borderDark),
        ),
        child: Row(children: [
          Icon(Icons.home_work, color: hasGym ? const Color(0xFFFFB300) : MmaColors.textMuted, size: 18),
          const SizedBox(width: 10),
          Expanded(child: hasGym
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(gym.name, style: const TextStyle(color: const Color(0xFFFFB300), fontWeight: FontWeight.w900, fontSize: 13)),
                Text('NIV ${gym.level}  ·  \$${gym.totalMonthlyCost}/mes  ·  ${gym.coaches.length} coach  ·  ${gym.facilities.length} equipos',
                    style: const TextStyle(color: MmaColors.textMuted, fontSize: 10)),
              ])
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t('myOwnGym'), style: TextStyle(color: MmaColors.textSecondary, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 0.8)),
                Text('Construye tu propia academia. Necesitas \$1,000,000.', style: TextStyle(color: MmaColors.textMuted, fontSize: 10)),
              ]),
          ),
          Icon(Icons.chevron_right, color: hasGym ? const Color(0xFFFFB300) : MmaColors.textMuted, size: 18),
        ]),
      ),
    );
  }

  void _showOwnGymSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: MmaColors.bgVoid,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          expand: false,
          builder: (_, sc) => SingleChildScrollView(
            controller: sc,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: _buildOwnGymSection(
              MmaColors.bgCard, MmaColors.bgVoid,
              onChanged: () { setSheetState((){}); setState((){}); },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOwnGymSection(Color cardColor, Color bgColor, {VoidCallback? onChanged}) {
    final m = widget.manager;
    final gym = m.playerGym;

    if (gym == null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFB300).withValues(alpha:0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFFB300).withValues(alpha:0.2)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.home_work, color: const Color(0xFFFFB300), size: 16),
            SizedBox(width: 8),
            Text(t('myOwnGym'), style: TextStyle(color: const Color(0xFFFFB300), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
          ]),
          const SizedBox(height: 8),
          const Text('Construye tu propio centro de entrenamiento. Contrata entrenadores, instala equipamiento de élite y crea las mejores condiciones posibles.',
              style: TextStyle(color: MmaColors.textSecondary, fontSize: 12, height: 1.5)),
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.attach_money, color: const Color(0xFFFFB300), size: 14),
            const SizedBox(width: 4),
            Text('Inversión inicial: \$${Manager.playerGymBuildCost}', style: const TextStyle(color: const Color(0xFFFFB300), fontWeight: FontWeight.bold, fontSize: 13)),
          ]),
          const SizedBox(height: 4),
          Text('Tu dinero actual: \$${m.money}', style: TextStyle(color: m.money >= Manager.playerGymBuildCost ? MmaColors.cyberCyan : MmaColors.bloodRed, fontSize: 12)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: m.money >= Manager.playerGymBuildCost ? const Color(0xFFFFB300) : MmaColors.bgSurface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: m.money >= Manager.playerGymBuildCost ? () => _showBuildGymDialog(m, onChanged: onChanged) : null,
              icon: const Icon(Icons.construction, color: MmaColors.textPrimary, size: 16),
              label: Text(t('buildGym'), style: TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900)),
            ),
          ),
        ]),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Icon(Icons.home_work, color: const Color(0xFFFFB300), size: 16),
        const SizedBox(width: 8),
        Text(gym.name, style: const TextStyle(color: const Color(0xFFFFB300), fontSize: 14, fontWeight: FontWeight.w900)),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(color: const Color(0xFFFFB300).withValues(alpha:0.15), borderRadius: BorderRadius.circular(6)),
          child: Text('NIV ${gym.level}', style: const TextStyle(color: const Color(0xFFFFB300), fontSize: 10, fontWeight: FontWeight.w900)),
        ),
      ]),
      const SizedBox(height: 2),
      Text(gym.levelLabel, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11), overflow: TextOverflow.ellipsis, maxLines: 1),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha:0.03), borderRadius: BorderRadius.circular(8), border: Border.all(color: MmaColors.borderDark)),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _buildGymStat('Calidad', '${gym.effectiveQualityMultiplier}x', Icons.star, const Color(0xFFFFB300)),
          _buildGymStat('Coaches', '${gym.coaches.length}', Icons.people, MmaColors.bloodRed),
          _buildGymStat('Equipos', '${gym.facilities.length}', Icons.fitness_center, MmaColors.cyberCyan),
          _buildGymStat('/mes', '\$${gym.totalMonthlyCost}', Icons.payments, const Color(0xFFFF8C00)),
        ]),
      ),
      const SizedBox(height: 12),
      if (!gym.isMaxLevel)
        Builder(builder: (ctx) {
          final fullCost = gym.upgradeCost ?? 0;
          final discCost = (fullCost * 0.80).toInt(); // 20% descuento
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(children: [
              // Botón normal — precio completo
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: m.money >= fullCost
                      ? const Color(0xFFFFB300)
                      : MmaColors.borderDark,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  minimumSize: const Size(double.infinity, 40),
                ),
                onPressed: m.money >= fullCost ? () => setState(() {
                  final msg = m.upgradePlayerGym();
                  onChanged?.call();
                  ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: const Color(0xFF1E1608),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(color: Color(0xFFFFB300), width: 1)),
                    content: Text(msg, style: const TextStyle(
                        color: Color(0xFFFFB300), fontWeight: FontWeight.w700))));
                }) : null,
                icon: const Icon(Icons.upgrade, color: MmaColors.textPrimary, size: 16),
                label: Text('MEJORAR GYM — \$$fullCost',
                    style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900)),
              ),
              const SizedBox(height: 6),
              // AD: 20% de descuento
              GestureDetector(
                onTap: () async {
                  await AdService.showRewarded(
                    ctx,
                    title: t('gymDiscount20'),
                    description:
                        'Ve un anuncio y mejora tu gimnasio por \$$discCost en vez de \$$fullCost.',
                    rewardLabel: '-20% — solo \$$discCost',
                    onRewarded: () {
                      if (m.money < discCost) {
                        ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: MmaColors.bgCard,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10),
                              side: const BorderSide(color: MmaColors.bloodRed, width: 1)),
                          content: Text(t('notEnoughEvenDiscount'),
                              style: TextStyle(color: MmaColors.bloodRed, fontWeight: FontWeight.w700))));
                        return;
                      }
                      setState(() {
                        m.money -= discCost; // Paga el precio descontado
                        m.playerGym!.level++; // Sube nivel directamente
                        onChanged?.call();
                      });
                      ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: MmaColors.bgCard,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10),
                            side: const BorderSide(color: MmaColors.cyberCyan, width: 1)),
                        content: Text('Gym mejorado con 20% de descuento (\$$discCost)',
                            style: const TextStyle(color: MmaColors.cyberCyan, fontWeight: FontWeight.w700))));
                    },
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: MmaColors.bgSurface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: MmaColors.bloodRed.withValues(alpha: 0.35)),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.play_circle_outline, color: MmaColors.bloodRed, size: 13),
                    SizedBox(width: 6),
                    Text(t('watchAd20'),
                        style: TextStyle(color: MmaColors.bloodRed, fontSize: 11,
                            fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                  ]),
                ),
              ),
            ]),
          );
        }),
      Row(children: [
        const Text('ENTRENADORES', style: TextStyle(color: MmaColors.textMuted, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        const Spacer(),
        TextButton.icon(
          icon: const Icon(Icons.add, color: MmaColors.bloodRed, size: 14),
          label: Text(t('hire'), style: TextStyle(color: MmaColors.bloodRed, fontSize: 11)),
          style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2)),
          onPressed: () => _showHireCoachDialog(m, onChanged: onChanged),
        ),
      ]),
      const SizedBox(height: 6),
      if (gym.coaches.isEmpty)
        Text(t('noCoaches'), style: TextStyle(color: MmaColors.textMuted, fontSize: 11, fontStyle: FontStyle.italic))
      else
        ...gym.coaches.map((coach) => Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(color: Colors.blue.withValues(alpha:0.06), borderRadius: BorderRadius.circular(8), border: Border.all(color: MmaColors.bloodRed.withValues(alpha:0.2))),
          child: Row(children: [
            const Icon(Icons.person, color: MmaColors.bloodRed, size: 14),
            const SizedBox(width: 8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(coach.name, style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 12)),
              Text('${coach.role}  ·  ${coach.qualityStars}  ·  \$${coach.monthlySalary}/mes', style: const TextStyle(color: MmaColors.textMuted, fontSize: 10)),
            ])),
            IconButton(
              icon: const Icon(Icons.person_remove, color: MmaColors.bloodRed, size: 16),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () => setState(() { m.fireCoach(coach.name); onChanged?.call(); }),
            ),
          ]),
        )),
      const SizedBox(height: 12),
      Row(children: [
        const Text('INSTALACIONES', style: TextStyle(color: MmaColors.textMuted, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        const Spacer(),
        TextButton.icon(
          icon: const Icon(Icons.add, color: MmaColors.cyberCyan, size: 14),
          label: Text(t('install'), style: TextStyle(color: MmaColors.cyberCyan, fontSize: 11)),
          style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2)),
          onPressed: () => _showInstallFacilityDialog(m, onChanged: onChanged),
        ),
      ]),
      const SizedBox(height: 6),
      if (gym.facilities.isEmpty)
        Text(t('noGear'), style: TextStyle(color: MmaColors.textMuted, fontSize: 11, fontStyle: FontStyle.italic))
      else
        Wrap(spacing: 6, runSpacing: 6, children: gym.facilities.map((f) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(color: MmaColors.cyberCyan.withValues(alpha:0.06), borderRadius: BorderRadius.circular(6), border: Border.all(color: MmaColors.cyberCyan.withValues(alpha:0.2))),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(facilityIconData(f.icon), color: MmaColors.cyberCyan, size: 12),
            const SizedBox(width: 4),
            Text(f.name, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11)),
          ]),
        )).toList()),
    ]);
  }

  Widget _buildGymStat(String label, String value, IconData icon, Color color) {
    return Column(children: [
      Icon(icon, color: color, size: 14),
      const SizedBox(height: 2),
      Text(value, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w900)),
      Text(label, style: const TextStyle(color: MmaColors.textMuted, fontSize: 9)),
    ]);
  }

  void _showBuildGymDialog(Manager m, {VoidCallback? onChanged}) {
    final ctrl = TextEditingController(text: '${m.currentFighter.name} MMA Academy');
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: MmaColors.bgVoid,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(t('buildMyGym'), style: TextStyle(color: MmaColors.electricYellow, fontWeight: FontWeight.w900)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(t('gymNameAsk'), style: TextStyle(color: MmaColors.textSecondary, fontSize: 13)),
        const SizedBox(height: 12),
        TextField(
          controller: ctrl,
          style: const TextStyle(color: MmaColors.textPrimary),
          decoration: InputDecoration(filled: true, fillColor: MmaColors.bgCard,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: MmaColors.textMuted)),
              hintText: t('gymNameLabel'), hintStyle: const TextStyle(color: MmaColors.textMuted)),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCELAR', style: TextStyle(color: MmaColors.textMuted))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFB300)),
          onPressed: () {
            Navigator.pop(ctx);
            setState(() {
              final msg = m.buildPlayerGym(ctrl.text.trim().isEmpty ? '${m.currentFighter.name} Academy' : ctrl.text.trim());
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF1E1608),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: Color(0xFFFFB300), width: 1)),
          content: Text(msg, style: const TextStyle(color: Color(0xFFFFB300), fontWeight: FontWeight.w700))));
            });
            onChanged?.call();
          },
          child: const Text('CONSTRUIR', style: TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900)),
        ),
      ],
    ));
  }

  void _showHireCoachDialog(Manager m, {VoidCallback? onChanged}) {
    final rep = m.currentFighter.reputation;
    final eligible = availableCoaches.where((c) =>
        rep >= c.minReputation && (m.playerGym?.coaches.every((e) => e.name != c.name) ?? true)).toList();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: MmaColors.bgVoid,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(t('hireCoach'), style: TextStyle(color: MmaColors.bloodRed, fontWeight: FontWeight.w900)),
      content: SizedBox(width: double.maxFinite,
        child: eligible.isEmpty
            ? Text(t('noCoachesLevel'), style: TextStyle(color: MmaColors.textSecondary))
            : ListView.builder(shrinkWrap: true, itemCount: eligible.length, itemBuilder: (_, i) {
                final c = eligible[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: MmaColors.bgCard, borderRadius: BorderRadius.circular(8), border: Border.all(color: MmaColors.borderDark)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(c.name, style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900, fontSize: 13))),
                      Text(c.qualityStars, style: const TextStyle(color: const Color(0xFFFFB300), fontSize: 12)),
                    ]),
                    Text('${c.role}  ·  \$${c.monthlySalary}/mes', style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11)),
                    Text(c.description, style: const TextStyle(color: MmaColors.textMuted, fontSize: 11, height: 1.3)),
                    const SizedBox(height: 6),
                    SizedBox(width: double.infinity, child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: MmaColors.bloodRed, padding: const EdgeInsets.symmetric(vertical: 6), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
                      onPressed: () { Navigator.pop(ctx); setState(() { final msg = m.hireCoach(c); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: MmaColors.bloodRed)); }); onChanged?.call(); },
                      child: const Text('CONTRATAR', style: TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900)),
                    )),
                  ]),
                );
              }),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CERRAR', style: TextStyle(color: MmaColors.textMuted)))],
    ));
  }

  void _showInstallFacilityDialog(Manager m, {VoidCallback? onChanged}) {
    final installed = m.playerGym?.facilities.map((f) => f.name).toSet() ?? <String>{};
    final available = availableFacilities.where((f) => !installed.contains(f.name)).toList();
    final cats = ['striking','grappling','fitness','recovery','tech'];
    int catIdx = 0;
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx2, setSt) {
      final filtered = available.where((f) => f.category == cats[catIdx]).toList();
      return AlertDialog(
        backgroundColor: MmaColors.bgVoid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(t('installGear'), style: TextStyle(color: MmaColors.cyberCyan, fontWeight: FontWeight.w900)),
        content: SizedBox(width: double.maxFinite, child: Column(mainAxisSize: MainAxisSize.min, children: [
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: List.generate(cats.length, (i) =>
            GestureDetector(onTap: () => setSt(() => catIdx = i), child: Container(
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: catIdx==i ? MmaColors.cyberCyan.withValues(alpha:0.15) : Colors.transparent, borderRadius: BorderRadius.circular(12), border: Border.all(color: catIdx==i ? MmaColors.cyberCyan : MmaColors.textMuted)),
              child: Text(cats[i], style: TextStyle(color: catIdx==i ? MmaColors.cyberCyan : MmaColors.textMuted, fontSize: 11, fontWeight: FontWeight.w700)),
            ))
          ))),
          const SizedBox(height: 12),
          ConstrainedBox(constraints: const BoxConstraints(maxHeight: 300), child: filtered.isEmpty
              ? Text(t('allInstalled'), style: TextStyle(color: MmaColors.textMuted))
              : ListView.builder(shrinkWrap: true, itemCount: filtered.length, itemBuilder: (_, i) {
                  final f = filtered[i];
                  final canAfford = m.money >= f.cost;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: MmaColors.bgCard, borderRadius: BorderRadius.circular(8), border: Border.all(color: MmaColors.borderDark)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Icon(facilityIconData(f.icon), color: MmaColors.cyberCyan, size: 14),
                        const SizedBox(width: 6),
                        Text(f.name, style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900, fontSize: 13)),
                      ]),
                      Text(f.description, style: const TextStyle(color: MmaColors.textMuted, fontSize: 11, height: 1.3)),
                      Text('\$${f.cost}  ·  Mant: \$${f.monthlyMaintenance}/mes', style: TextStyle(color: canAfford ? const Color(0xFFFFB300) : MmaColors.bloodRed, fontSize: 11, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      SizedBox(width: double.infinity, child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: canAfford ? MmaColors.cyberCyan : MmaColors.bgSurface, padding: const EdgeInsets.symmetric(vertical: 6), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
                        onPressed: canAfford ? () { Navigator.pop(ctx); setState(() { final msg = m.installFacility(f); ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: MmaColors.bgCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: MmaColors.cyberCyan, width: 1)),
          content: Text(msg, style: const TextStyle(color: MmaColors.cyberCyan, fontWeight: FontWeight.w700)))); }); onChanged?.call(); } : null,
                        child: Text(canAfford ? 'INSTALAR' : 'FONDOS INSUFICIENTES', style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900)),
                      )),
                    ]),
                  );
                })),
        ])),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CERRAR', style: TextStyle(color: MmaColors.textMuted)))],
      );
    }));
  }

  // ── AGENT SECTION ─────────────────────────────────────────────────────────

}

// ═══════════════════════════════════════════════════════════════════════════
// WIDGET: TUTORIAL / GUÍA DEL JUEGO
// ═══════════════════════════════════════════════════════════════════════════
class _TutorialSheet extends StatefulWidget {
  const _TutorialSheet();
  @override
  State<_TutorialSheet> createState() => _TutorialSheetState();
}

class _TutorialSheetState extends State<_TutorialSheet> {
  int _section = 0;

  static const _bg   = MmaColors.bgVoid;
  static const _card = MmaColors.bgCard;

  static const Color _amber  = Color(0xFFFFB300);
  static const Color _orange = Color(0xFFFF8C00);

  static const List<Map<String, dynamic>> _sections = [
    {
      'icon': Icons.sports_mma,
      'title': 'VISIÓN GENERAL',
      'color': MmaColors.bloodRed,
      'items': [
        ('Objetivo', 'Empieza en el IMAF World Amateur Championship (torneo de 3 peleas). Gana las 3 y serás Campeón Mundial Amateur. Luego escala por la AFL, la WOW y más hasta la UFA.'),
        ('Tiempo', 'Cada avance son 2 dias. Entrena, descansa, acepta peleas y gestiona contratos. Un mes tiene 30 dias — planifica bien.'),
        ('Dinero', 'Necesitas dinero para el gimnasio, el rincón, los sparrings y eventos de compra. Tu bolsa de pelea es tu principal ingreso.'),
        ('Reputación', 'Sube ganando peleas. Cuanta más rep, mejores ligas te ofrecen contrato.'),
      ],
    },
    {
      'icon': Icons.campaign,
      'title': 'DECISIONES',
      'color': Color(0xFFFFB300),
      'items': [
        ('Pasan cosas entre día y día', 'Un rival te provoca, un promotor turbio te ofrece dinero, un compañero te pide un favor. Salen en el Dashboard y hay que elegir.'),
        ('Todo tiene consecuencia', 'Ninguna opción es de relleno: cada una mueve dinero, moral, fatiga, reputación, stats o seguidores. Al elegir se te dice exactamente qué ha pasado.'),
        ('No hay opción correcta', 'Ganar dinero suele costar disciplina o respeto; hacer lo decente suele costar tiempo o bolsa. Elige el peleador que quieres ser.'),
        ('Lo que no interrumpe', 'Además pasan cosas pequeñas que se aplican solas: una buena sesión, una lesión tonta, una factura. No hay que hacer nada con ellas.'),
      ],
    },
    {
      'icon': Icons.emoji_events,
      'title': 'EL CINTURÓN',
      'color': MmaColors.electricYellow,
      'items': [
        ('Se escala peleando', 'Entras sin clasificar. Cada victoria te sube puestos; cada derrota te baja. Las ligas de entrada (AFL) no reparten título.'),
        ('La oportunidad llega arriba', 'Metido en el top 3 y viniendo de ganar, la promotora empieza a ofrecerte al campeón.'),
        ('Defender cuenta', 'Ganar el cinturón es media historia. Cada defensa pesa en tu legado mucho más que una victoria normal.'),
      ],
    },
    {
      'icon': Icons.flag_outlined,
      'title': 'EL FINAL',
      'color': MmaColors.bloodRed,
      'items': [
        ('Las carreras terminan', 'Por edad, por daño acumulado tras varios nocauts, o porque encadenas derrotas y dejan de llamarte. Cada carrera acaba a su manera.'),
        ('El cuerpo que te toca', 'Unos aguantan hasta los 37 y otros se rompen a los 33. Se sortea al empezar y no se ve: se nota.'),
        ('Colgar los guantes', 'También puedes retirarte tú, desde PERFIL, cuando creas que es el momento.'),
        ('Queda constancia', 'Al retirarte ves tu legado, y esa carrera pasa a tu salón de la fama: sobrevive aunque empieces una partida nueva.'),
      ],
    },
    {
      'icon': Icons.fitness_center,
      'title': 'ENTRENAMIENTO',
      'color': MmaColors.cyberCyan,
      'items': [
        ('Subhabilidades', 'Entrenas subhabilidades concretas: Jab, Cruzado, Derribos, etc. Estas dan valor a las stats principales (Striking, Grappling...).'),
        ('Entrenas la disciplina entera', 'Al trabajar una habilidad, sus hermanas de categoría también suben, a la mitad de ritmo. Una tarde de boxeo no mejora solo el jab.'),
        ('Cardio', 'El Cardio sube con cualquier entrenamiento, y respeta el techo de tu carrera como todo lo demás.'),
        ('Barbilla', 'La Barbilla mejora entrenando Striking y con sparring de contacto. Aguantar golpes endurece la mandíbula.'),
        ('Poder de KO', 'El Poder sube entrenando Striking o Grappling explosivo. Viene del físico general.'),
        ('Fight IQ — la clave de todo', 'Sale de Movimiento, Trabajo de Guardia, Def. Sumisión y Def. Clinch. Y no es un stat más: cuanta más visión de pelea tienes, MÁS RÁPIDO aprendes todo lo demás. Invertir pronto en ella acelera el resto de la carrera.'),
        ('Gimnasio', 'El gimnasio multiplica la velocidad de mejora. El Gimnasio Local es lento. El American Elite Team es el más rápido pero carísimo.'),
        ('La fatiga se paga', 'Entrenar reventado rinde mucho menos: al 50% de fatiga pierdes casi el 40% de lo que sacarías fresco. Descansar a tiempo es parte de entrenar bien.'),
        ('Tu techo', 'Cada carrera nace con un talento y un límite distintos. Un prospecto irrepetible puede llegar a la UFA con 22 años; otro peleador no llegará nunca por mucho que entrene. Se descubre jugando.'),
      ],
    },
    {
      'icon': Icons.groups,
      'title': 'SPARRING PARTNERS',
      'color': _orange,
      'items': [
        ('Qué son', 'Sparrings de pago que vienen a tu camp y suben varias subhabilidades a la vez. Solo disponibles cuando tienes una pelea programada.'),
        ('Calidad', 'Nivel 1-2: mejoran lo básico y son baratos. Nivel 3-4: mejoran varias skills de golpe. Nivel 5 (Campeón Mundial): el mejor boost posible.'),
        ('Especialización', 'Cada sparring tiene especialidad: Striking, Grappling, BJJ o MMA Completo. Elige según tu siguiente rival.'),
        ('Bonus oculto', 'El sparring también sube Cardio, Barbilla y Fight IQ automáticamente por el contacto real. Más que el entrenamiento técnico solo.'),
        ('Riesgo', 'Los sparrings intensos pueden causar lesiones, especialmente si tu fatiga es alta. Descansa antes de sparrings duros.'),
      ],
    },
    {
      'icon': Icons.person_pin,
      'title': 'REPRESENTANTE',
      'color': _amber,
      'items': [
        ('Sin agente', 'Negocias tú. Sin comisión pero sin ventajas. Las ligas mediocres tardan más en llamarte.'),
        ('Mánager Regional', '10% comisión. +15 reputación bonus. Abre puertas en ligas de nivel medio más rápido.'),
        ('Agencia Internacional', '15% comisión. +35 reputación bonus. Imprescindible para dar el salto a Europa y Asia (Rizen, ONI, KSV).'),
        ('Súper Agente', '25% comisión. +60 reputación bonus. Las puertas de la UFA se abren solas. Solo para cuando ya estés en élite.'),
        ('Consejo', 'El bonus de reputación del agente se suma a tu rep al calcular si una liga te hace oferta. Con buen agente, llegas antes a ligas altas.'),
      ],
    },
    {
      'icon': Icons.local_fire_department,
      'title': 'PELEAS Y TÁCTICA',
      'color': MmaColors.bloodRed,
      'items': [
        ('Iniciativa', 'Quien tiene más Fight IQ + Striking + Cardio controla el ritmo. Es el factor más importante para dominar intercambios.'),
        ('Táctica: Distancia', 'Puntea y muévete. Reduce el daño recibido pero haces menos daño. Ideal si eres el peleador más técnico.'),
        ('Táctica: Presionar', 'Golpeas más duro pero consumes más cardio. Úsalo si tienes ventaja física clara.'),
        ('Táctica: Derribar', 'Llevas la pelea al suelo. Útil si tu grappling supera al rival. Mal si tiene mejor Def. Derribo.'),
        ('Fatiga', 'Con fatiga alta vas peor al ring. Descansa entre peleas. El Cardio alto reduce el impacto de la fatiga en combate.'),
        ('Rincón', 'Un buen esquina cura más entre rounds y recupera cardio. El Esquina Legendaria puede marcar la diferencia en rounds tardíos.'),
      ],
    },
    {
      'icon': Icons.leaderboard,
      'title': 'LIGAS Y PROGRESIÓN',
      'color': _amber,
      'items': [
        ('Escalera', 'IMAF → AFL → WOW/AKL → Shoto/DEPTH → Oktagen/M-2/Cage Warlords/KSV → ACL/Rizen/ONI/PFC → UFA.'),
        ('Rankings', 'Ganar te da ranking en tu liga. Empieza Sin Ranking (NR), sube al top 15 y eventualmente lucha por el cinturón.'),
        ('Contratos', 'Cada contrato tiene N peleas. Al acabarlo, la liga puede renovar (o no) según tu desempeño.'),
        ('DWC', 'La Dan Whitmore Contender Series es tu pasaporte a la UFA. Una sola oportunidad en toda la carrera. Ganar = contrato automático.'),
        ('Paciencia', 'No saltes demasiado rápido. Un récord sólido de 8-0 en una liga media pesa más que un 2-0 en una liga alta.'),
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    final section = _sections[_section];
    final color = section['color'] as Color;
    final items = section['items'] as List;

    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, ctrl) => Container(
        decoration: BoxDecoration(
          color: _bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: Border.all(color: color.withValues(alpha:0.3), width: 1.5),
        ),
        child: Column(children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 4),
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: MmaColors.textMuted,
              borderRadius: BorderRadius.circular(2)),
          ),
          // Header — Combat OS
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
            decoration: BoxDecoration(
              color: MmaColors.bgCard,
              border: const Border(bottom: BorderSide(color: MmaColors.borderDark)),
            ),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha:0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: color.withValues(alpha:0.3)),
                ),
                child: Icon(section['icon'] as IconData, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t('gameGuideUp'), style: TextStyle(
                      color: MmaColors.textMuted, fontSize: 9,
                      fontWeight: FontWeight.w900, letterSpacing: 2)),
                  Text(section['title'] as String, style: TextStyle(
                      color: color, fontSize: 15,
                      fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                ],
              )),
              IconButton(
                icon: const Icon(Icons.close, color: MmaColors.textMuted, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
            ]),
          ),
          // Section tabs
          SizedBox(
            height: 52,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              itemCount: _sections.length,
              itemBuilder: (_, i) {
                final sel = i == _section;
                final sc = _sections[i]['color'] as Color;
                return GestureDetector(
                  onTap: () => setState(() => _section = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel ? sc.withValues(alpha:0.15) : MmaColors.bgSurface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: sel ? sc : MmaColors.borderDark,
                          width: sel ? 1.5 : 1),
                    ),
                    child: Icon(_sections[i]['icon'] as IconData,
                        color: sel ? sc : MmaColors.textMuted, size: 18),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          const Divider(color: MmaColors.borderDark, height: 1),
          // Content
          Expanded(
            child: ListView.builder(
              controller: ctrl,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: items.length,
              itemBuilder: (_, i) {
                final item = items[i] as (String, String);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color.withValues(alpha:0.15)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Container(width: 3, height: 14,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(item.$1,
                          style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w800,
                              fontSize: 13)),
                      ]),
                      const SizedBox(height: 6),
                      Text(item.$2,
                          style: const TextStyle(
                              color: MmaColors.textSecondary,
                              fontSize: 13,
                              height: 1.5)),
                    ],
                  ),
                );
              },
            ),
          ),
          // Navigation
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            child: Row(children: [
              if (_section > 0)
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: color.withValues(alpha:0.4)),
                      foregroundColor: color,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => setState(() => _section--),
                    child: Text(t('prev')),
                  ),
                ),
              if (_section > 0) const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _section < _sections.length - 1 ? color : MmaColors.cyberCyan,
                    foregroundColor: MmaColors.bgVoid,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: _section < _sections.length - 1
                      ? () => setState(() => _section++)
                      : () => Navigator.pop(context),
                  child: Text(
                    _section < _sections.length - 1 ? 'SIGUIENTE →' : ' ENTENDIDO',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}