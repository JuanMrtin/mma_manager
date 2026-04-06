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

class HomeScreen extends StatefulWidget {
  final Manager manager;

  const HomeScreen({
    super.key,
    required this.manager,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late List<Fighter> globalFighters;

  int _selectedIndex = 0;

  // --- NUEVO SISTEMA DE ENTRENAMIENTO ---
  // Hasta 2 sub-habilidades seleccionadas para entrenar en la semana normal
  Set<String> _selectedSubSkills = {};

  // Estado del training camp semana a semana
  String _campAction = 'train'; // 'train' | 'sparring' | 'rest'
  Set<String> _campTrainSubSkills = {kJab}; // Hasta 3 habilidades en camp
  SparringPartner? _campSparringPartner;

  // Flag para evitar que el diálogo de corte de peso se repita tras la pelea
  bool _weighInDone = false;

  // Ranking tab: liga seleccionada
  League? _selectedRankLeague;

  // Social tab: controlador del campo de texto
  final TextEditingController _socialController = TextEditingController();

  @override
  void initState() {
    super.initState();

    if (widget.manager.currentGym == null) {
      widget.manager.currentGym = availableGyms.last;
    }

    globalFighters = generateDatabase();
    widget.manager.initGlobalFighters(globalFighters);

    // Inicializar sub-habilidades del peleador del jugador
    widget.manager.currentFighter.initSubSkills();
  }

  /// Guarda automáticamente el estado del juego.
  Future<void> _autoSave() async {
    await SaveGame.save(widget.manager);
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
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
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'COMBATE CANCELADO POR LESIÓN. Los médicos han retirado tu licencia para esta pelea.',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              backgroundColor: Colors.deepOrange,
              duration: Duration(seconds: 5),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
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
          backgroundColor: const Color(0xFF1A1A1A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
            side: const BorderSide(color: Color(0xFFD4AF37), width: 2.0),
          ),
          title: const Text(
            'BÁSCULA OFICIAL — CORTE DE PESO',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFFD4AF37),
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
                style: TextStyle(color: Colors.white60, fontSize: 14.0, height: 1.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24.0),

              // Opción 1: Corte Normal
              _buildWeighInButton(
                label: 'CORTE NORMAL',
                sublabel: 'Equilibrado — sin penalizaciones',
                color: Colors.blue[800]!,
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
                sublabel: 'Mas fuerza en pelea — Cardio y Barbilla penalizados',
                color: Colors.red[800]!,
                icon: Icons.whatshot,
                onPressed: () {
                  Navigator.of(context).pop();
                  _executeWeighIn(1);
                },
              ),
              const SizedBox(height: 10.0),

              // Opción 3: Fallar Peso
              _buildWeighInButton(
                label: 'NO CORTAR — FALLAR PESO',
                sublabel: 'Multa del 20% sobre la bolsa',
                color: const Color(0xFF2C2C2C),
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
      borderRadius: BorderRadius.circular(12.0),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12.0),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 16.0),
          child: Row(
            children: [
              Icon(icon, color: Colors.white70, size: 20.0),
              const SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 13.0,
                            letterSpacing: 0.8)),
                    const SizedBox(height: 2.0),
                    Text(sublabel,
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 11.0)),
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
      String resultMessage =
          widget.manager.attemptWeightCut(aggressionLevel);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            resultMessage,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0),
          ),
          backgroundColor: resultMessage.contains('FALLASTE')
              ? Colors.redAccent
              : Colors.teal,
          duration: const Duration(seconds: 4),
          behavior: SnackBarBehavior.floating,
        ),
      );
    });

    // Pequeño delay para que el jugador lea el Snackbar antes de ir a pelear
    Future.delayed(const Duration(seconds: 2), () {
      _launchFight();
    });
  }

  // ==========================================================================
  // --- LANZAMIENTO DEL COMBATE Y RESULTADOS ---
  // ==========================================================================
  void _launchFight() {
    if (widget.manager.scheduledFight == null) return;

    Fighter player = widget.manager.currentFighter;
    Fighter opponent = widget.manager.scheduledFight!.opponent;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FightScreen(
          playerFighter: player,
          opponentFighter: opponent,
        ),
      ),
    ).then((resultEngine) {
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
              backgroundColor: const Color(0xFF1A1A1A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0),
                side: BorderSide(
                  color: isDraw
                      ? Colors.grey
                      : (playerWon
                          ? const Color(0xFFD4AF37)
                          : Colors.redAccent),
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
                        ? Colors.grey
                        : (playerWon
                            ? const Color(0xFFD4AF37)
                            : Colors.redAccent),
                    size: 40.0,
                  ),
                  const SizedBox(height: 10.0),
                  const Text(
                    'RESULTADO OFICIAL',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFD4AF37),
                      fontWeight: FontWeight.w900,
                      fontSize: 18.0,
                      letterSpacing: 2.0,
                    ),
                  ),
                ],
              ),
              content: Text(
                resultEngine.matchResult,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15.0,
                  height: 1.5,
                ),
              ),
              actions: [
                Center(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD4AF37),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40.0, vertical: 15.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(
                      'CONTINUAR',
                      style: TextStyle(
                        color: Colors.black,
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

          if (isAmateur) {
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

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(playerWonResult
                    ? '¡Victoria amateur! No cuenta en el récord profesional.'
                    : 'Derrota amateur. Sigue aprendiendo. No cuenta en el récord.'),
                backgroundColor:
                    playerWonResult ? Colors.green[800] : Colors.red[800],
                duration: const Duration(seconds: 4),
              ),
            );
          } else {
            // ── PELEA PROFESIONAL: lógica completa ──
            widget.manager.money += finalPurse;
            widget.manager.fightsLeftOnContract -= 1;

            if (isDrawResult) {
              player.draws++;
              player.winStreak = 0;
            } else if (playerWonResult) {
              player.wins++;
              player.winStreak++;
              if (resultEngine.winMethod == 'KO') player.kos++;
              if (resultEngine.winMethod == 'SUB') player.subs++;

              // Perks: comprobar punto de habilidad cada 5 victorias
              player.checkAndGrantPerkPoint();

              // Robar ranking si ganas a alguien superior
              if (opponent.rank < player.rank) {
                int oldRank = player.rank;
                player.rank = opponent.rank;
                opponent.rank = oldRank == 99 ? 99 : oldRank;
              }

              // Subida de moral por victoria
              player.morale = (player.morale + 10).clamp(0, 100);
            } else {
              player.losses++;
              player.winStreak = 0;

              // KO recibido: daño permanente
              if (resultEngine.winMethod == 'KO') {
                player.takePermanentDamage(1);
              } else if (resultEngine.winMethod == 'SUB') {
                player.takePermanentDamage(2);
              }

              if (player.rank == 0) player.rank = 1;
            }

            // Guardar en historial profesional
            player.history.insert(
                0,
                FightRecord(
                  opponentName: opponent.name,
                  result: recordResult,
                  method: resultEngine.winMethod,
                  round: resultEngine.currentRound,
                  leagueName: widget.manager.currentLeague!.name,
                ));

            // Actualizar campeón si corresponde
            widget.manager.checkAndUpdateChampion(playerWonResult, opponent);

            // Actualizar satisfacción de la promotora
            widget.manager.updatePromoterSatisfaction(playerWonResult, isDrawResult);

            // Limpiar estado de la pelea y avanzar
            widget.manager.scheduledFight = null;
            _weighInDone = false; // Resetear para la próxima pelea
            widget.manager.weeksSinceLastFight = 0;
            widget.manager.advanceWeek();

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  weightPenalty > 0
                      ? 'Bolsa: \$$basePurse  |  Agente: -\$$agentFee  |  Multa Peso: -\$$weightPenalty  |  NETO: \$$finalPurse'
                      : 'Bolsa: \$$basePurse  |  Agente: -\$$agentFee  |  NETO: \$$finalPurse',
                ),
                backgroundColor: Colors.green[800],
                duration: const Duration(seconds: 5),
              ),
            );

            // Comprobar renovación de contrato
            if (widget.manager.fightsLeftOnContract == 0) {
              widget.manager.evaluateContractRenewal(originalContractSize);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    widget.manager.currentLeagueOffer != null
                        ? 'Tienes una oferta de renovación esperando tu firma.'
                        : 'Contrato expirado. La promotora te ha dejado libre.',
                  ),
                  backgroundColor: widget.manager.currentLeagueOffer != null
                      ? Colors.purple[800]
                      : Colors.orange[800],
                  duration: const Duration(seconds: 5),
                ),
              );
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
    if (_selectedSubSkills.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Selecciona al menos 1 habilidad para entrenar.'),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    setState(() {
      String result = widget.manager.trainSubSkills(_selectedSubSkills.toList());
      _checkInjuryCancelsFight();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: result.contains('LESION') ? Colors.redAccent : Colors.teal,
        behavior: SnackBarBehavior.floating,
      ));
    });
    _autoSave();
  }

  void _executeCampWeek() {
    setState(() {
      String result;
      if (_campAction == 'train') {
        result = widget.manager.conductCampWeekTrainingMulti(_campTrainSubSkills.toList());
      } else if (_campAction == 'sparring' && _campSparringPartner != null) {
        result = widget.manager.conductCampWeekSparring(_campSparringPartner!);
      } else if (_campAction == 'rest') {
        result = widget.manager.conductCampWeekRest();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Selecciona un sparring partner primero.'),
          backgroundColor: Colors.orange, behavior: SnackBarBehavior.floating,
        ));
        return;
      }
      _checkInjuryCancelsFight();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: result.contains('LESION') ? Colors.redAccent
            : result.contains('excelente') || result.contains('Mejoras') ? Colors.indigo
            : Colors.blueGrey,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ));
    });
    _autoSave();
  }

  void _restFatigue() {
    setState(() {
      widget.manager.restFighter();
      _checkInjuryCancelsFight();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Semana de descanso completada. Has recuperado energía y moral.',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.lightBlue,
          behavior: SnackBarBehavior.floating,
        ),
      );
    });
    _autoSave();
  }

  void _restInjury() {
    setState(() {
      widget.manager.advanceWeek();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Has descansado 1 semana para recuperarte de la lesión.',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
    });
    _autoSave();
  }

  void _buyItem(ShopItem item) {
    if (widget.manager.money >= item.price) {
      setState(() {
        widget.manager.money -= item.price;
        item.applyEffect(widget.manager.currentFighter);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('${item.name} aplicado con éxito.'),
            backgroundColor: Colors.green[800],
          ),
        );
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fondos insuficientes.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ==========================================================================
  // --- HELPERS DE UI ---
  // ==========================================================================
  Widget _buildStatColumn(String label, int value) {
    const Color accentColor = Color(0xFFD4AF37);
    Color valueColor = value >= 80
        ? Colors.greenAccent
        : (value >= 50 ? accentColor : Colors.redAccent);

    return Column(
      children: [
        Text(
          '$value',
          style: TextStyle(
            fontSize: 22.0,
            fontWeight: FontWeight.w900,
            color: valueColor,
          ),
        ),
        const SizedBox(height: 4.0),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 11.0,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }

  Widget _buildContractStat(String label, String value) {
    return Column(children: [
      Text(value,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16.0)),
      const SizedBox(height: 2.0),
      Text(label,
          style: const TextStyle(color: Colors.grey, fontSize: 10.0)),
    ]);
  }

  Widget _campTabButton(String label, String action, IconData icon) {
    bool selected = _campAction == action;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() { _campAction = action; }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 10.0),
          decoration: BoxDecoration(
            color: selected ? Colors.indigo[700] : const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(8.0),
            border: Border.all(
              color: selected ? Colors.indigoAccent : Colors.white12,
              width: selected ? 1.5 : 1.0,
            ),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: selected ? Colors.white : Colors.white38, size: 18.0),
            const SizedBox(height: 4.0),
            Text(label, style: TextStyle(
              color: selected ? Colors.white : Colors.white38,
              fontSize: 10.0, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          ]),
        ),
      ),
    );
  }

  Widget _buildGymStatBar({
    required String label,
    required double value,
    required String displayText,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 10.0,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0)),
            Text(displayText,
                style: TextStyle(
                    color: color,
                    fontSize: 10.0,
                    fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 6.0),
        ClipRRect(
          borderRadius: BorderRadius.circular(4.0),
          child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0),
            backgroundColor: Colors.white12,
            color: color,
            minHeight: 7.0,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailedStat(
      String label, int value, int maxValue, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                '$value / $maxValue',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          ClipRRect(
            borderRadius: BorderRadius.circular(6.0),
            child: LinearProgressIndicator(
              value: value / 100,
              backgroundColor: Colors.white12,
              color: color,
              minHeight: 10.0,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildRankingList(Fighter playerFighter) {
    List<Fighter> weightClassFighters = globalFighters
        .where((f) => f.weightClass == playerFighter.weightClass)
        .toList();
    if (!weightClassFighters.contains(playerFighter)) {
      weightClassFighters.add(playerFighter);
    }
    weightClassFighters.sort((a, b) => a.rank.compareTo(b.rank));

    return weightClassFighters.where((f) => f.rank <= 15).map((f) {
      bool isPlayer = f == playerFighter;
      return ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 0.0, vertical: 4.0),
        leading: CircleAvatar(
          backgroundColor: f.rank == 0
              ? Colors.amber.withOpacity(0.2)
              : Colors.white12,
          child: Text(
            f.rank == 0 ? 'C' : '${f.rank}',
            style: TextStyle(
              color: f.rank == 0 ? Colors.amber : Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16.0,
            ),
          ),
        ),
        title: Text(
          f.name,
          style: TextStyle(
            color: isPlayer ? Colors.greenAccent : Colors.white,
            fontWeight: isPlayer ? FontWeight.w900 : FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        trailing: Text(
          f.recordString,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 13.0,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }).toList();
  }

  // ==========================================================================
  // --- BUILD PRINCIPAL ---
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    Fighter f = widget.manager.currentFighter;
    const Color bgColor = Color(0xFF0D0D0D);
    const Color cardColor = Color(0xFF1A1A1A);
    const Color cardBorder = Color(0xFF2A2A2A);
    const Color accentColor = Color(0xFFD4AF37);

    int totalReputation =
        f.reputation + widget.manager.currentAgent.reputationBonus;
    int weeksToFight = widget.manager.weeksUntilFight();
    bool isFightWeek =
        widget.manager.scheduledFight != null && weeksToFight <= 0;
    bool isInjured = widget.manager.injuredWeeks > 0;

    Color fatigueColor = widget.manager.fatigue > 75.0
        ? Colors.redAccent
        : (widget.manager.fatigue > 40.0
            ? Colors.orangeAccent
            : Colors.greenAccent);
    Color moraleColor = f.morale < 40
        ? Colors.redAccent
        : (f.morale < 70 ? Colors.amberAccent : Colors.blueAccent);

    // -------------------------------------------------------------------------
    // PANEL DINERO / FECHA
    // -------------------------------------------------------------------------
    Widget panelDinero = Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: cardBorder, width: 1.0),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_wallet,
                  color: Colors.greenAccent, size: 18.0),
              const SizedBox(width: 10.0),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('SALDO',
                      style: TextStyle(
                          color: Colors.grey,
                          fontSize: 10.0,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0)),
                  const SizedBox(height: 2.0),
                  Text(
                    '\$${widget.manager.money}',
                    style: const TextStyle(
                      fontSize: 20.0,
                      color: Colors.greenAccent,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('CALENDARIO',
                      style: TextStyle(
                          color: Colors.grey,
                          fontSize: 10.0,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0)),
                  const SizedBox(height: 2.0),
                  Text(
                    widget.manager.currentDate,
                    style: const TextStyle(
                      fontSize: 15.0,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 10.0),
              const Icon(Icons.calendar_today,
                  color: Colors.white38, size: 16.0),
            ],
          ),
        ],
      ),
    );

    // -------------------------------------------------------------------------
    // PANEL PELEADOR
    // -------------------------------------------------------------------------
    Widget panelPeleador = Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: cardBorder, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      f.name.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 22.0,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3.0),
                    Text(
                      '"${f.nickname}"',
                      style: const TextStyle(
                        fontSize: 15.0,
                        color: accentColor,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5.0),
                    Text(
                      '${f.weightClass}  |  Edad: ${f.age}  |  ${f.rankString}',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 12.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12.0, vertical: 6.0),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D0D0D),
                  borderRadius: BorderRadius.circular(18.0),
                  border: Border.all(color: cardBorder, width: 1.0),
                ),
                child: Text(
                  f.recordString,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14.0,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18.0),
            child: Divider(color: Color(0xFF2A2A2A), height: 1.0),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatColumn('STR', f.striking),
              _buildStatColumn('GRP', f.grappling),
              _buildStatColumn('CAR', f.cardio),
              _buildStatColumn('REP', totalReputation),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18.0),
            child: Divider(color: Color(0xFF2A2A2A), height: 1.0),
          ),

          // Barras de fatiga y moral
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('FATIGA',
                            style: TextStyle(
                                color: Colors.grey,
                                fontSize: 10.0,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0)),
                        Text('${widget.manager.fatigue.toInt()}%',
                            style: TextStyle(
                                color: fatigueColor,
                                fontSize: 10.0,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 6.0),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4.0),
                      child: LinearProgressIndicator(
                        value: widget.manager.fatigue / 100.0,
                        backgroundColor: Colors.white12,
                        color: fatigueColor,
                        minHeight: 6.0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('MORAL',
                            style: TextStyle(
                                color: Colors.grey,
                                fontSize: 10.0,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0)),
                        Text('${f.morale}%',
                            style: TextStyle(
                                color: moraleColor,
                                fontSize: 10.0,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 6.0),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4.0),
                      child: LinearProgressIndicator(
                        value: f.morale / 100.0,
                        backgroundColor: Colors.white12,
                        color: moraleColor,
                        minHeight: 6.0,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text(
          'CENTRO DE MANDO',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 2.0,
            fontSize: 16.0,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0.0,
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Row(
              children: [
                const Icon(Icons.people_alt, color: Colors.white38, size: 16.0),
                const SizedBox(width: 5.0),
                Text(
                  f.followerString,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 13.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 4.0, 16.0, 12.0),
            child: panelDinero,
          ),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: [

                // ==============================================================
                // TAB 0: DASHBOARD — INICIO Y ACCIÓN SEMANAL
                // ==============================================================
                ListView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 4.0),
                  children: [

                    // EVENTO ALEATORIO PENDIENTE
                    if (widget.manager.pendingEvent != null)
                      Container(
                        padding: const EdgeInsets.all(24.0),
                        margin: const EdgeInsets.only(bottom: 20.0),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.indigo[900]!,
                              Colors.blueGrey[900]!
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          border:
                              Border.all(color: Colors.indigoAccent, width: 2.0),
                          borderRadius: BorderRadius.circular(20.0),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.indigoAccent.withOpacity(0.3),
                                blurRadius: 10.0,
                                spreadRadius: 2.0),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Icon(Icons.campaign,
                                color: Colors.amber, size: 36.0),
                            const SizedBox(height: 10.0),
                            Text(
                              widget.manager.pendingEvent!.title.toUpperCase(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 17.0,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 12.0),
                            Text(
                              widget.manager.pendingEvent!.description,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14.0,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 22.0),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white12,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14.0),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12.0)),
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      widget.manager.pendingEvent!
                                          .onOptionA(widget.manager);
                                    });
                                  },
                                  child: Text(
                                    widget.manager.pendingEvent!.optionA,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(height: 10.0),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.black26,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14.0),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12.0)),
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      widget.manager.pendingEvent!
                                          .onOptionB(widget.manager);
                                    });
                                  },
                                  child: Text(
                                    widget.manager.pendingEvent!.optionB,
                                    style: const TextStyle(
                                        color: Colors.grey,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                    // BLOQUEAR UI SI HAY EVENTO PENDIENTE
                    Opacity(
                      opacity: widget.manager.pendingEvent != null ? 0.3 : 1.0,
                      child: IgnorePointer(
                        ignoring: widget.manager.pendingEvent != null,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [

                            panelPeleador,
                            const SizedBox(height: 20.0),

                            // OFERTA DE LIGA
                            if (widget.manager.currentLeagueOffer != null)
                              _buildLeagueOfferCard(cardColor, bgColor),

                            // OFERTA DE PELEA
                            if (widget.manager.currentOffer != null)
                              _buildFightOfferCard(cardColor),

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

                            const SizedBox(height: 20.0),

                            // =================================================
                            // PANEL DE ACCIÓN SEMANAL (EL CORAZÓN DEL JUEGO)
                            // =================================================
                            Container(
                              padding: const EdgeInsets.all(20.0),
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius: BorderRadius.circular(16.0),
                                border: Border.all(
                                  color: isFightWeek
                                      ? Colors.redAccent.withOpacity(0.6)
                                      : cardBorder,
                                  width: isFightWeek ? 2.0 : 1.0,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        isFightWeek
                                            ? Icons.sports_mma
                                            : (isInjured
                                                ? Icons.local_hospital
                                                : Icons.fitness_center),
                                        color: isFightWeek
                                            ? Colors.redAccent
                                            : (isInjured
                                                ? Colors.orange
                                                : accentColor),
                                        size: 18.0,
                                      ),
                                      const SizedBox(width: 10.0),
                                      Text(
                                        isFightWeek
                                            ? 'SEMANA DE PELEA'
                                            : (isInjured
                                                ? 'BAJA MÉDICA'
                                                : 'ACCIÓN SEMANAL'),
                                        style: TextStyle(
                                          color: isFightWeek
                                              ? Colors.redAccent
                                              : (isInjured
                                                  ? Colors.orange
                                                  : Colors.grey),
                                          fontSize: 11.0,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16.0),

                                  // CASO 1: SEMANA DE PELEA
                                  if (isFightWeek) ...[
                                    Text(
                                      _weighInDone
                                          ? 'Pesaje completado. El combate es inminente. ¡Descansa y espera!'
                                          : 'El combate es esta semana. No puedes entrenar ni descansar. Solo puedes ir al pesaje.',
                                      style: TextStyle(
                                          color: Colors.grey[500],
                                          fontSize: 13.0,
                                          height: 1.4),
                                    ),
                                    const SizedBox(height: 20.0),
                                    if (!_weighInDone)
                                      _buildPrimaryActionButton(
                                        label: 'IR AL PESAJE OFICIAL',
                                        icon: Icons.monitor_weight,
                                        color: Colors.redAccent[700]!,
                                        borderColor: Colors.red,
                                        onPressed: _showWeighInDialog,
                                      )
                                    else
                                      Container(
                                        padding: const EdgeInsets.all(14.0),
                                        decoration: BoxDecoration(
                                          color: Colors.green.withOpacity(0.08),
                                          borderRadius: BorderRadius.circular(10.0),
                                          border: Border.all(color: Colors.green.withOpacity(0.3)),
                                        ),
                                        child: const Row(children: [
                                          Icon(Icons.check_circle, color: Colors.greenAccent, size: 18.0),
                                          SizedBox(width: 10.0),
                                          Expanded(child: Text(
                                            'Pesaje superado. Estás en el límite. ¡A pelear!',
                                            style: TextStyle(color: Colors.greenAccent, fontSize: 13.0),
                                          )),
                                        ]),
                                      ),
                                  ]

                                  // CASO 2: LESIONADO
                                  else if (isInjured) ...[
                                    Text(
                                      'Los médicos te han prohibido entrenar. Te quedan ${widget.manager.injuredWeeks} semana(s) de recuperación.',
                                      style: TextStyle(
                                          color: Colors.grey[500],
                                          fontSize: 13.0,
                                          height: 1.4),
                                    ),
                                    const SizedBox(height: 20.0),
                                    _buildPrimaryActionButton(
                                      label: 'DESCANSAR 1 SEMANA',
                                      icon: Icons.healing,
                                      color: Colors.orange[800]!,
                                      borderColor: Colors.orange,
                                      onPressed: _restInjury,
                                    ),
                                  ]

                                  // CASO 3: TRAINING CAMP (si hay pelea agendada) o entrenamiento normal
                                  else if (widget.manager.scheduledFight != null && weeksToFight > 0) ...[
                                    // ── TRAINING CAMP desde Inicio ──
                                    const Text(
                                      'TRAINING CAMP ACTIVO',
                                      style: TextStyle(
                                        color: Colors.indigoAccent,
                                        fontSize: 11.0,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.5,
                                      ),
                                    ),
                                    const SizedBox(height: 6.0),
                                    Text(
                                      '$weeksToFight semana(s) hasta el combate. Ve al tab GYM para el camp completo.',
                                      style: const TextStyle(color: Colors.white54, fontSize: 12.0),
                                    ),
                                    const SizedBox(height: 14.0),
                                    _buildPrimaryActionButton(
                                      label: 'IR AL TRAINING CAMP',
                                      icon: Icons.sports_mma,
                                      color: Colors.indigo[700]!,
                                      borderColor: Colors.indigoAccent,
                                      onPressed: () => setState(() => _selectedIndex = 2),
                                    ),
                                  ]

                                  // CASO 4: ENTRENAMIENTO NORMAL — la selección de habilidades se hace en el tab GYM
                                  else ...[
                                    // Indicador de fatiga
                                    if (widget.manager.fatigue > 0)
                                      Padding(
                                        padding: const EdgeInsets.only(bottom: 10.0),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 7.0),
                                          decoration: BoxDecoration(
                                            color: fatigueColor.withOpacity(0.08),
                                            borderRadius: BorderRadius.circular(8.0),
                                            border: Border.all(color: fatigueColor.withOpacity(0.3), width: 1.0),
                                          ),
                                          child: Row(children: [
                                            Icon(widget.manager.fatigue > 75
                                                ? Icons.warning_amber_rounded : Icons.battery_charging_full,
                                                color: fatigueColor, size: 13.0),
                                            const SizedBox(width: 7.0),
                                            Expanded(child: Text(
                                              widget.manager.fatigue > 75
                                                  ? 'Fatiga critica (${widget.manager.fatigue.toInt()}%) — lesion probable si entrenas.'
                                                  : 'Fatiga ${widget.manager.fatigue.toInt()}% — rendimiento ${widget.manager.fatigue > 40 ? "reducido" : "normal"}.',
                                              style: TextStyle(color: fatigueColor, fontSize: 11.0),
                                            )),
                                          ]),
                                        ),
                                      ),

                                    // Resumen de habilidades seleccionadas
                                    Container(
                                      padding: const EdgeInsets.all(12.0),
                                      decoration: BoxDecoration(
                                        color: _selectedSubSkills.isEmpty
                                            ? Colors.white.withOpacity(0.03)
                                            : const Color(0xFF1E3A5F).withOpacity(0.4),
                                        borderRadius: BorderRadius.circular(10.0),
                                        border: Border.all(
                                          color: _selectedSubSkills.isEmpty
                                              ? Colors.white12 : Colors.blueAccent.withOpacity(0.4),
                                          width: 1.0,
                                        ),
                                      ),
                                      child: Row(children: [
                                        Icon(
                                          _selectedSubSkills.isEmpty ? Icons.touch_app : Icons.check_circle_outline,
                                          color: _selectedSubSkills.isEmpty ? Colors.white24 : Colors.blueAccent,
                                          size: 16.0,
                                        ),
                                        const SizedBox(width: 10.0),
                                        Expanded(child: Text(
                                          _selectedSubSkills.isEmpty
                                              ? 'Ve al tab GYM y selecciona las habilidades que quieres entrenar esta semana.'
                                              : 'Esta semana entrenas: ${_selectedSubSkills.map((k) => kSubSkillNames[k] ?? k).join(' + ')}.',
                                          style: TextStyle(
                                            color: _selectedSubSkills.isEmpty ? Colors.white38 : Colors.white70,
                                            fontSize: 12.0, height: 1.4,
                                          ),
                                        )),
                                      ]),
                                    ),
                                    const SizedBox(height: 14.0),

                                    _buildPrimaryActionButton(
                                      label: _selectedSubSkills.isEmpty
                                          ? 'SELECCIONA HABILIDADES EN GYM'
                                          : 'AVANZAR SEMANA — ENTRENAR',
                                      icon: _selectedSubSkills.isEmpty ? Icons.fitness_center : Icons.arrow_forward,
                                      color: _selectedSubSkills.isEmpty
                                          ? const Color(0xFF1A1A1A) : const Color(0xFF1E3A5F),
                                      borderColor: _selectedSubSkills.isEmpty
                                          ? Colors.white24 : Colors.blueAccent,
                                      onPressed: _doSubSkillTraining,
                                    ),
                                    const SizedBox(height: 8.0),
                                    _buildSecondaryActionButton(
                                      label: 'Semana libre — Descanso (-40% fatiga)',
                                      icon: Icons.bed,
                                      onPressed: _restFatigue,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 30.0),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // ==============================================================
                // TAB 1: STATS E HISTORIAL
                // ==============================================================
                ListView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 4.0),
                  children: [
                    panelPeleador,
                    const SizedBox(height: 20.0),

                    Container(
                      padding: const EdgeInsets.all(24.0),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: cardBorder, width: 1.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'HISTORIAL PROFESIONAL',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 11.0,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 15.0),
                          f.history.isEmpty
                              ? Container(
                                  padding: const EdgeInsets.all(20.0),
                                  decoration: BoxDecoration(
                                    color: Colors.white12,
                                    borderRadius: BorderRadius.circular(10.0),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      'Sin peleas registradas en tu palmarés.',
                                      style: TextStyle(
                                          color: Colors.white54,
                                          fontStyle: FontStyle.italic),
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  shrinkWrap: true,
                                  physics:
                                      const NeverScrollableScrollPhysics(),
                                  itemCount: f.history.length,
                                  separatorBuilder: (context, index) =>
                                      const Divider(
                                          color: Colors.white12, height: 1.0),
                                  itemBuilder: (context, index) {
                                    var record = f.history[index];
                                    Color resColor = record.result == 'W'
                                        ? Colors.green
                                        : (record.result == 'L'
                                            ? Colors.red
                                            : Colors.grey);
                                    return ListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 0.0, vertical: 8.0),
                                      leading: CircleAvatar(
                                        radius: 22.0,
                                        backgroundColor:
                                            resColor.withOpacity(0.15),
                                        child: Text(
                                          record.result,
                                          style: TextStyle(
                                              color: resColor,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 18.0),
                                        ),
                                      ),
                                      title: Text(
                                        'vs ${record.opponentName}',
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15.0),
                                      ),
                                      subtitle: Padding(
                                        padding:
                                            const EdgeInsets.only(top: 4.0),
                                        child: Text(
                                          '${record.leagueName}  |  ${record.method} (R${record.round})',
                                          style: const TextStyle(
                                              color: Colors.white54,
                                              fontSize: 12.0),
                                        ),
                                      ),
                                    );
                                  },
                                ),

                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 22.0),
                            child: Divider(color: Color(0xFF2A2A2A)),
                          ),

                          const Text(
                            'ATRIBUTOS DE COMBATE',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 11.0,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 15.0),

                          _buildDetailedStat(
                              'Striking', f.striking, 100, Colors.redAccent),
                          _buildDetailedStat(
                              'Grappling', f.grappling, 100, Colors.blueAccent),
                          _buildDetailedStat('Sumisiones', f.submissions, 100,
                              Colors.purpleAccent),
                          _buildDetailedStat('Defensa de Derribo',
                              f.takedownDefense, 100, Colors.orangeAccent),

                          const SizedBox(height: 6.0),
                          const Text(
                            'El Poder, Cardio y Barbilla pueden reducirse de forma permanente por KOs severos.',
                            style: TextStyle(
                                color: Colors.white30,
                                fontSize: 11.0,
                                fontStyle: FontStyle.italic),
                          ),
                          const SizedBox(height: 12.0),

                          _buildDetailedStat(
                              'Poder de KO', f.power, f.maxPower, Colors.red),
                          _buildDetailedStat('Cardio', f.cardio, f.maxCardio,
                              Colors.greenAccent),
                          _buildDetailedStat(
                              'Barbilla', f.chin, f.maxChin, Colors.tealAccent),

                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 22.0),
                            child: Divider(color: Color(0xFF2A2A2A)),
                          ),

                          // PERKS DESBLOQUEADOS
                          const Text(
                            'HABILIDADES PASIVAS (PERKS)',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 11.0,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 12.0),

                          if (f.perkPoints > 0)
                            Container(
                              padding: const EdgeInsets.all(12.0),
                              margin: const EdgeInsets.only(bottom: 12.0),
                              decoration: BoxDecoration(
                                color: Colors.amber.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10.0),
                                border: Border.all(
                                    color: Colors.amber.withOpacity(0.4)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.star,
                                      color: Colors.amber, size: 16.0),
                                  const SizedBox(width: 8.0),
                                  Text(
                                    'Tienes ${f.perkPoints} punto(s) de habilidad disponibles.',
                                    style: const TextStyle(
                                        color: Colors.amber,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13.0),
                                  ),
                                ],
                              ),
                            ),

                          ...Perk.values.map((perk) {
                            bool unlocked = f.hasPerk(perk);
                            bool canAfford = f.perkPoints >= perk.cost;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10.0),
                              child: Material(
                                color: unlocked
                                    ? Colors.amber.withOpacity(0.08)
                                    : Colors.white.withOpacity(0.03),
                                borderRadius: BorderRadius.circular(10.0),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(10.0),
                                  onTap: (!unlocked && canAfford)
                                      ? () {
                                          setState(() {
                                            String msg = f.unlockPerk(perk);
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(SnackBar(
                                                    content: Text(msg),
                                                    backgroundColor:
                                                        Colors.amber[800]));
                                          });
                                        }
                                      : null,
                                  child: Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Row(
                                      children: [
                                        Icon(
                                          unlocked
                                              ? Icons.lock_open
                                              : Icons.lock,
                                          color: unlocked
                                              ? Colors.amber
                                              : Colors.white38,
                                          size: 18.0,
                                        ),
                                        const SizedBox(width: 12.0),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                perk.displayName,
                                                style: TextStyle(
                                                  color: unlocked
                                                      ? Colors.amber
                                                      : Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13.0,
                                                ),
                                              ),
                                              const SizedBox(height: 2.0),
                                              Text(
                                                perk.description,
                                                style: const TextStyle(
                                                    color: Colors.white38,
                                                    fontSize: 11.0),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (!unlocked)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8.0, vertical: 4.0),
                                            decoration: BoxDecoration(
                                              color: canAfford
                                                  ? Colors.amber
                                                      .withOpacity(0.2)
                                                  : Colors.white12,
                                              borderRadius:
                                                  BorderRadius.circular(6.0),
                                            ),
                                            child: Text(
                                              '${perk.cost}pt',
                                              style: TextStyle(
                                                color: canAfford
                                                    ? Colors.amber
                                                    : Colors.white38,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 11.0,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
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
                        border: Border.all(color: cardBorder, width: 1.0),
                      ),
                      child: isInjured

                          // --- ESTADO: ENFERMERÍA ---
                          ? Column(
                              children: [
                                const Icon(Icons.local_hospital,
                                    color: Colors.redAccent, size: 56.0),
                                const SizedBox(height: 20.0),
                                const Text(
                                  'BAJA MÉDICA OBLIGATORIA',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18.0,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 12.0),
                                Text(
                                  'Los médicos te han prohibido entrenar.\nTe quedan ${widget.manager.injuredWeeks} semana(s) de recuperación.',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: Colors.white54,
                                      fontSize: 14.0,
                                      height: 1.5),
                                ),
                                const SizedBox(height: 8.0),
                                const Text(
                                  'Ve al tab de Inicio para descansar y avanzar el tiempo.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: Colors.orange,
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
                                            Colors.red[900]!.withOpacity(0.2),
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                        border: Border.all(
                                            color: Colors.redAccent,
                                            width: 1.5),
                                      ),
                                      child: Column(
                                        children: [
                                          const Icon(Icons.sports_mma,
                                              color: Colors.redAccent,
                                              size: 40.0),
                                          const SizedBox(height: 14.0),
                                          const Text(
                                            'SEMANA DE PELEA',
                                            style: TextStyle(
                                              color: Colors.redAccent,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 16.0,
                                              letterSpacing: 1.5,
                                            ),
                                          ),
                                          const SizedBox(height: 8.0),
                                          const Text(
                                            'El gimnasio está cerrado para ti esta semana. Tu trabajo ya está hecho. Ve al tab de Inicio y afronta el pesaje.',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: Colors.white54,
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
                                    const Text(
                                      'GIMNASIO AFILIADO',
                                      style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 11.0,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.5),
                                    ),
                                    const SizedBox(height: 10.0),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14.0, vertical: 4.0),
                                      decoration: BoxDecoration(
                                        color: bgColor,
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                        border: Border.all(
                                            color: Colors.white24, width: 1.0),
                                      ),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<Gym>(
                                          isExpanded: true,
                                          value: widget.manager.currentGym,
                                          dropdownColor: bgColor,
                                          icon: const Icon(Icons.arrow_drop_down,
                                              color: accentColor),
                                          items: availableGyms.map((Gym gym) {
                                            return DropdownMenuItem<Gym>(
                                              value: gym,
                                              child: Text(
                                                '${gym.name}  —  \$${gym.monthlyCost}/mes',
                                                style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 13.0),
                                              ),
                                            );
                                          }).toList(),
                                          onChanged: (Gym? newGym) {
                                            setState(() {
                                              widget.manager.currentGym =
                                                  newGym;
                                            });
                                          },
                                        ),
                                      ),
                                    ),

                                    // Staff especializado
                                    const SizedBox(height: 20.0),
                                    const Text(
                                      'STAFF ESPECIALIZADO',
                                      style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 11.0,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.5),
                                    ),
                                    const SizedBox(height: 10.0),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14.0, vertical: 4.0),
                                      decoration: BoxDecoration(
                                        color: bgColor,
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                        border: Border.all(
                                            color: Colors.white24, width: 1.0),
                                      ),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<GymStaff>(
                                          isExpanded: true,
                                          value: widget.manager.currentStaff,
                                          dropdownColor: bgColor,
                                          icon: const Icon(Icons.people,
                                              color: Colors.blueAccent,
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
                                                    color: Colors.white,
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
                                          color: Colors.grey[600],
                                          fontSize: 12.0,
                                          fontStyle: FontStyle.italic),
                                    ),

                                    const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 22.0),
                                      child: Divider(color: Color(0xFF2A2A2A)),
                                    ),

                                    // CAMPAMENTO INTENSIVO
                                    if (widget.manager.scheduledFight != null &&
                                        weeksToFight > 0) ...[
                                      const Text(
                                        'TRAINING CAMP — SEMANA A SEMANA',
                                        style: TextStyle(
                                          color: Colors.indigoAccent,
                                          fontSize: 11.0,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.5,
                                        ),
                                      ),
                                      const SizedBox(height: 4.0),
                                      Text(
                                        '$weeksToFight semana(s) restantes de campamento.',
                                        style: const TextStyle(color: Colors.white54, fontSize: 12.0),
                                      ),
                                      const SizedBox(height: 14.0),

                                      // Selector de acción: 3 botones estilo tab
                                      Row(children: [
                                        _campTabButton('Entrenar', 'train', Icons.fitness_center),
                                        const SizedBox(width: 8.0),
                                        _campTabButton('Sparring', 'sparring', Icons.people),
                                        const SizedBox(width: 8.0),
                                        _campTabButton('Descansar', 'rest', Icons.bed),
                                      ]),
                                      const SizedBox(height: 14.0),

                                      // Contenido según acción
                                      if (_campAction == 'train') ...[
                                        Text(
                                          _campTrainSubSkills.isEmpty
                                              ? 'Elige hasta 3 habilidades para esta semana de camp:'
                                              : 'Seleccionadas: ${_campTrainSubSkills.map((k) => kSubSkillNames[k] ?? k).join(' + ')}',
                                          style: TextStyle(
                                            color: _campTrainSubSkills.isEmpty ? Colors.white54 : Colors.indigoAccent,
                                            fontSize: 12.0,
                                          ),
                                        ),
                                        const SizedBox(height: 10.0),
                                        // Chips por categoría — hasta 3 seleccionables
                                        ...kSubSkillsByCategory.entries.map((catEntry) => Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.only(top: 6.0, bottom: 5.0),
                                              child: Text(
                                                kSubSkillCategoryLabel[catEntry.key] ?? catEntry.key,
                                                style: const TextStyle(color: Colors.grey, fontSize: 10.0,
                                                    fontWeight: FontWeight.w900, letterSpacing: 1.2),
                                              ),
                                            ),
                                            Wrap(spacing: 6.0, runSpacing: 5.0,
                                              children: catEntry.value.map((skillKey) {
                                                bool sel = _campTrainSubSkills.contains(skillKey);
                                                int sv = f.subSkills[skillKey] ?? 60;
                                                bool canSel = sel || _campTrainSubSkills.length < 3;
                                                return FilterChip(
                                                  label: Text(
                                                    '${kSubSkillNames[skillKey] ?? skillKey}  $sv',
                                                    style: TextStyle(
                                                      fontSize: 11.5,
                                                      color: sel ? Colors.white : (canSel ? Colors.white70 : Colors.white30),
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
                                                  selectedColor: Colors.indigoAccent,
                                                  checkmarkColor: Colors.white,
                                                  backgroundColor: canSel
                                                      ? const Color(0xFF2A2A2A) : const Color(0xFF1A1A1A),
                                                  padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
                                                  side: BorderSide(
                                                    color: sel
                                                        ? Colors.indigoAccent
                                                        : (canSel ? Colors.white24 : Colors.white12),
                                                    width: 1.0,
                                                  ),
                                                );
                                              }).toList(),
                                            ),
                                          ],
                                        )).toList(),
                                      ] else if (_campAction == 'sparring') ...[
                                        const Text('Invitar sparring partner:',
                                            style: TextStyle(color: Colors.white54, fontSize: 12.0)),
                                        const SizedBox(height: 8.0),
                                        ...availableSparringPartners.map((partner) {
                                          bool selected = _campSparringPartner == partner;
                                          bool canAfford = widget.manager.money >= partner.cost;
                                          return GestureDetector(
                                            onTap: canAfford ? () => setState(() { _campSparringPartner = partner; }) : null,
                                            child: AnimatedContainer(
                                              duration: const Duration(milliseconds: 150),
                                              margin: const EdgeInsets.only(bottom: 6.0),
                                              padding: const EdgeInsets.all(10.0),
                                              decoration: BoxDecoration(
                                                color: selected
                                                    ? Colors.indigo.withOpacity(0.25)
                                                    : Colors.white.withOpacity(canAfford ? 0.04 : 0.02),
                                                borderRadius: BorderRadius.circular(10.0),
                                                border: Border.all(
                                                  color: selected ? Colors.indigoAccent : (canAfford ? Colors.white12 : Colors.white.withOpacity(0.05)),
                                                  width: selected ? 1.5 : 1.0,
                                                ),
                                              ),
                                              child: Row(children: [
                                                Icon(
                                                  selected ? Icons.check_circle : Icons.radio_button_unchecked,
                                                  color: selected ? Colors.indigoAccent : Colors.white24,
                                                  size: 16.0,
                                                ),
                                                const SizedBox(width: 10.0),
                                                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                                  Row(children: [
                                                    Text(partner.name,
                                                        style: TextStyle(
                                                          color: canAfford ? Colors.white : Colors.white38,
                                                          fontWeight: FontWeight.bold, fontSize: 13.0)),
                                                    const SizedBox(width: 6.0),
                                                    // Quality stars
                                                    ...List.generate(partner.qualityLevel, (_) =>
                                                      const Icon(Icons.star, color: Color(0xFFD4AF37), size: 10.0)),
                                                  ]),
                                                  Text(partner.specialty,
                                                      style: const TextStyle(color: Colors.grey, fontSize: 11.0)),
                                                ])),
                                                Text(
                                                  partner.cost == 0 ? 'GRATIS' : '\$${partner.cost}',
                                                  style: TextStyle(
                                                    color: canAfford ? Colors.greenAccent : Colors.red[300],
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
                                            color: Colors.lightBlue.withOpacity(0.08),
                                            borderRadius: BorderRadius.circular(10.0),
                                            border: Border.all(color: Colors.lightBlue.withOpacity(0.3)),
                                          ),
                                          child: const Row(children: [
                                            Icon(Icons.bed, color: Colors.lightBlueAccent, size: 18.0),
                                            SizedBox(width: 10.0),
                                            Expanded(child: Text(
                                              'Semana de recuperacion activa. Fatiga -30%, moral +8. No hay mejoras de habilidad pero evitas lesionarte.',
                                              style: TextStyle(color: Colors.lightBlueAccent, fontSize: 12.0, height: 1.4),
                                            )),
                                          ]),
                                        ),
                                      ],

                                      const SizedBox(height: 16.0),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: _campAction == 'rest'
                                              ? Colors.lightBlue[800]
                                              : Colors.indigo[600],
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                                          minimumSize: const Size(double.infinity, 50.0),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                                          elevation: 5.0,
                                        ),
                                        onPressed: _executeCampWeek,
                                        child: Text(
                                          _campAction == 'train'
                                              ? 'EJECUTAR SEMANA — CAMP${_campTrainSubSkills.isEmpty ? " (SELECCIONA HABILIDADES)" : ": ${_campTrainSubSkills.map((k) => kSubSkillNames[k] ?? k).join(" + ")}"}'
                                              : _campAction == 'sparring'
                                                  ? 'EJECUTAR SEMANA — SPARRING${_campSparringPartner != null ? " CON ${_campSparringPartner!.name.toUpperCase()}" : " (SELECCIONA UN PARTNER)"}'
                                                  : 'EJECUTAR SEMANA — DESCANSO',
                                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12.0, letterSpacing: 0.8),
                                        ),
                                      ),
                                    ] else ...[
                                      Container(
                                        padding: const EdgeInsets.all(16.0),
                                        decoration: BoxDecoration(
                                          color: Colors.white12,
                                          borderRadius: BorderRadius.circular(10.0),
                                        ),
                                        child: const Center(child: Text(
                                          'Sin peleas agendadas. Acepta un combate para activar el Training Camp.',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(color: Colors.white38, fontStyle: FontStyle.italic, fontSize: 13.0),
                                        )),
                                      ),
                                    ],

                                    // --- SELECTOR DE ENTRENAMIENTO SEMANAL ---
                                    const Text(
                                      'SELECCION DE ENTRENAMIENTO SEMANAL',
                                      style: TextStyle(
                                        color: Colors.blueAccent,
                                        fontSize: 11.0,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.5,
                                      ),
                                    ),
                                    const SizedBox(height: 4.0),
                                    Text(
                                      _selectedSubSkills.isEmpty
                                          ? 'Elige hasta 2 habilidades para la proxima semana de entrenamiento.'
                                          : 'Seleccionadas: ${_selectedSubSkills.map((k) => kSubSkillNames[k] ?? k).join(' + ')}.',
                                      style: TextStyle(
                                        color: _selectedSubSkills.isEmpty ? Colors.white38 : Colors.blueAccent,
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
                                            style: const TextStyle(color: Colors.grey, fontSize: 10.0,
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
                                                  color: selected ? Colors.black : (canSelect ? Colors.white70 : Colors.white30),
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
                                              selectedColor: const Color(0xFFD4AF37),
                                              checkmarkColor: Colors.black,
                                              backgroundColor: canSelect
                                                  ? const Color(0xFF2A2A2A) : const Color(0xFF1A1A1A),
                                              padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
                                              side: BorderSide(
                                                color: selected
                                                    ? const Color(0xFFD4AF37)
                                                    : (canSelect ? Colors.white24 : Colors.white12),
                                                width: 1.0,
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ],
                                    )).toList(),

                                    const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 22.0),
                                      child: Divider(color: Color(0xFF2A2A2A)),
                                    ),

                                    // --- SIEMPRE: HABILIDADES DE COMBATE ---
                                    const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 22.0),
                                      child: Divider(color: Color(0xFF2A2A2A)),
                                    ),
                                    const Text('HABILIDADES DE COMBATE',
                                        style: TextStyle(color: Colors.grey, fontSize: 11.0,
                                            fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                                    const SizedBox(height: 4.0),
                                    const Text('Mejora con entrenamiento o invierte dinero (hasta nivel 80).',
                                        style: TextStyle(color: Colors.white30, fontSize: 11.0, fontStyle: FontStyle.italic)),
                                    const SizedBox(height: 14.0),

                                    // Sub-habilidades por categoría
                                    ...kSubSkillsByCategory.entries.map((catEntry) => Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 8.0, top: 6.0),
                                          child: Text(
                                            kSubSkillCategoryLabel[catEntry.key] ?? catEntry.key,
                                            style: const TextStyle(color: Colors.grey, fontSize: 10.0,
                                                fontWeight: FontWeight.w900, letterSpacing: 1.5),
                                          ),
                                        ),
                                        ...catEntry.value.map((skillKey) {
                                          int sv = f.subSkills[skillKey] ?? 60;
                                          int cost = subSkillBuyCost(sv);
                                          Color tierColor = sv >= 86 ? Colors.blueAccent
                                              : sv >= 76 ? const Color(0xFFD4AF37)
                                              : sv >= 66 ? Colors.grey
                                              : Colors.brown;

                                          return Padding(
                                            padding: const EdgeInsets.only(bottom: 10.0),
                                            child: Row(children: [
                                              SizedBox(
                                                width: 85.0,
                                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                                  Text(kSubSkillNames[skillKey] ?? skillKey,
                                                      style: const TextStyle(color: Colors.white70, fontSize: 11.0, fontWeight: FontWeight.bold)),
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
                                                    backgroundColor: Colors.white12,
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
                                                      String result = widget.manager.buySubSkillUpgrade(skillKey);
                                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                                        content: Text(result, style: const TextStyle(fontWeight: FontWeight.bold)),
                                                        backgroundColor: result.contains('insuf') || result.contains('ya') ? Colors.red : Colors.green[800],
                                                        behavior: SnackBarBehavior.floating,
                                                      ));
                                                    });
                                                  },
                                                  child: Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 4.0),
                                                    decoration: BoxDecoration(
                                                      color: widget.manager.money >= cost
                                                          ? Colors.green[900]
                                                          : Colors.white.withOpacity(0.04),
                                                      borderRadius: BorderRadius.circular(6.0),
                                                      border: Border.all(
                                                        color: widget.manager.money >= cost
                                                            ? Colors.greenAccent.withOpacity(0.4)
                                                            : Colors.white12,
                                                        width: 1.0,
                                                      ),
                                                    ),
                                                    child: Text(
                                                      '\$$cost',
                                                      style: TextStyle(
                                                        color: widget.manager.money >= cost
                                                            ? Colors.greenAccent
                                                            : Colors.white24,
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
                                                    color: Colors.amber.withOpacity(0.06),
                                                    borderRadius: BorderRadius.circular(6.0),
                                                    border: Border.all(color: Colors.amber.withOpacity(0.2)),
                                                  ),
                                                  child: const Text('MAX \$', style: TextStyle(color: Colors.amber, fontSize: 9.0)),
                                                ),
                                            ]),
                                          );
                                        }).toList(),
                                      ],
                                    )).toList(),
                                  ],
                                ),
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
                      title: 'CONTRATO CON PROMOTORA',
                      bgColor: bgColor, cardColor: cardColor, cardBorder: cardBorder,
                      child: widget.manager.currentLeague == null
                          ? const Text('Sin contrato activo. Eres agente libre.',
                              style: TextStyle(color: Colors.orangeAccent,
                                  fontStyle: FontStyle.italic))
                          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              // Liga nombre
                              Row(children: [
                                const Icon(Icons.workspace_premium,
                                    color: Color(0xFFD4AF37), size: 18.0),
                                const SizedBox(width: 8.0),
                                Text(widget.manager.currentLeague!.name,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 16.0)),
                              ]),
                              const SizedBox(height: 12.0),
                              // Datos del contrato
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildContractStat('Peleas restantes',
                                      '${widget.manager.fightsLeftOnContract}'),
                                  _buildContractStat('Bolsa por pelea',
                                      '\$${widget.manager.currentContractPurse}'),
                                  _buildContractStat('Total contrato',
                                      '${widget.manager.contractSize} peleas'),
                                ],
                              ),
                              const SizedBox(height: 14.0),
                              // Satisfacción de la promotora
                              const Text('SATISFACCIÓN DE LA PROMOTORA',
                                  style: TextStyle(
                                      color: Colors.grey,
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
                                      backgroundColor: Colors.white12,
                                      color: widget.manager.promoterSatisfaction >= 60
                                          ? Colors.greenAccent
                                          : widget.manager.promoterSatisfaction >= 30
                                              ? Colors.orange
                                              : Colors.redAccent,
                                      minHeight: 8.0,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10.0),
                                Text(widget.manager.promoterSatisfactionLabel,
                                    style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 11.0)),
                              ]),
                            ]),
                    ),

                    const SizedBox(height: 16.0),

                    // ── PATROCINIO ACTIVO ─────────────────────────────────
                    _buildBusinessSection(
                      title: 'PATROCINIO ACTIVO',
                      bgColor: bgColor, cardColor: cardColor, cardBorder: cardBorder,
                      child: widget.manager.activeSponsorContract == null &&
                              widget.manager.pendingSponsorOffer == null
                          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              const Text('Sin patrocinador activo. Las marcas te contactarán cuando crezcas.',
                                  style: TextStyle(color: Colors.white38,
                                      fontStyle: FontStyle.italic, fontSize: 12.0)),
                            ])
                          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              // Oferta de patrocinio pendiente (nueva)
                              if (widget.manager.pendingSponsorOffer != null &&
                                  widget.manager.pendingRenewalOffer == null) ...[
                                Container(
                                  padding: const EdgeInsets.all(14.0),
                                  decoration: BoxDecoration(
                                    color: Colors.green[900]!.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12.0),
                                    border: Border.all(color: Colors.greenAccent.withOpacity(0.4)),
                                  ),
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Row(children: [
                                      const Icon(Icons.star, color: Colors.greenAccent, size: 16.0),
                                      const SizedBox(width: 6.0),
                                      Text(widget.manager.pendingSponsorOffer!.sponsor.name,
                                          style: const TextStyle(color: Colors.white,
                                              fontWeight: FontWeight.w900, fontSize: 15.0)),
                                    ]),
                                    const SizedBox(height: 6.0),
                                    Text(widget.manager.pendingSponsorOffer!.pitch,
                                        style: const TextStyle(color: Colors.white60, fontSize: 12.0)),
                                    const SizedBox(height: 4.0),
                                    Text('+\$${widget.manager.pendingSponsorOffer!.sponsor.monthlyIncome}/mes',
                                        style: const TextStyle(color: Colors.greenAccent,
                                            fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 12.0),
                                    Row(children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: Colors.white54,
                                            side: const BorderSide(color: Colors.white24),
                                            shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(8.0)),
                                          ),
                                          onPressed: () => setState(() {
                                            widget.manager.declineSponsorOffer();
                                          }),
                                          child: const Text('RECHAZAR'),
                                        ),
                                      ),
                                      const SizedBox(width: 10.0),
                                      Expanded(
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.green[700],
                                            shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(8.0)),
                                          ),
                                          onPressed: () => setState(() {
                                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                              content: Text(widget.manager.acceptSponsorOffer()),
                                              backgroundColor: Colors.green[800],
                                            ));
                                          }),
                                          child: const Text('ACEPTAR',
                                              style: TextStyle(color: Colors.white,
                                                  fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                    ]),
                                  ]),
                                ),
                              ],

                              // Contrato activo
                              if (widget.manager.activeSponsorContract != null) ...[
                                Row(children: [
                                  const Icon(Icons.handshake, color: Colors.greenAccent, size: 18.0),
                                  const SizedBox(width: 8.0),
                                  Text(widget.manager.activeSponsorContract!.sponsor.name,
                                      style: const TextStyle(color: Colors.white,
                                          fontWeight: FontWeight.w900, fontSize: 15.0)),
                                ]),
                                const SizedBox(height: 8.0),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    _buildContractStat('Mensualidad',
                                        '\$${widget.manager.activeSponsorContract!.sponsor.monthlyIncome}'),
                                    _buildContractStat('Meses restantes',
                                        '${widget.manager.activeSponsorContract!.monthsRemaining}'),
                                    _buildContractStat('Duración total',
                                        widget.manager.activeSponsorContract!.durationLabel),
                                  ],
                                ),
                                const SizedBox(height: 10.0),
                                // Oferta de renovación
                                if (widget.manager.pendingRenewalOffer != null) ...[
                                  Container(
                                    margin: const EdgeInsets.only(top: 6.0),
                                    padding: const EdgeInsets.all(12.0),
                                    decoration: BoxDecoration(
                                      color: Colors.amber[900]!.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(10.0),
                                      border: Border.all(color: Colors.amber.withOpacity(0.4)),
                                    ),
                                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      const Text('⏳ OFERTA DE RENOVACIÓN',
                                          style: TextStyle(color: Colors.amber,
                                              fontWeight: FontWeight.w900, fontSize: 11.0)),
                                      const SizedBox(height: 4.0),
                                      Text(widget.manager.pendingRenewalOffer!.pitch,
                                          style: const TextStyle(color: Colors.white60, fontSize: 12.0)),
                                      const SizedBox(height: 10.0),
                                      Row(children: [
                                        Expanded(
                                          child: OutlinedButton(
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: Colors.white54,
                                              side: const BorderSide(color: Colors.white24),
                                              shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(8.0)),
                                            ),
                                            onPressed: () => setState(
                                                () => widget.manager.dropSponsorContract()),
                                            child: const Text('NO RENOVAR'),
                                          ),
                                        ),
                                        const SizedBox(width: 10.0),
                                        Expanded(
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.amber[700],
                                              shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(8.0)),
                                            ),
                                            onPressed: () => setState(
                                                () => widget.manager.renewSponsorContract()),
                                            child: const Text('RENOVAR',
                                                style: TextStyle(color: Colors.white,
                                                    fontWeight: FontWeight.bold)),
                                          ),
                                        ),
                                      ]),
                                    ]),
                                  ),
                                ] else ...[
                                  OutlinedButton.icon(
                                    icon: const Icon(Icons.cancel_outlined,
                                        color: Colors.red, size: 16.0),
                                    label: const Text('Rescindir contrato',
                                        style: TextStyle(color: Colors.red, fontSize: 12.0)),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(color: Colors.red, width: 0.8),
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8.0)),
                                      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                                    ),
                                    onPressed: () => setState(
                                        () => widget.manager.dropSponsorContract()),
                                  ),
                                ],
                              ],
                            ]),
                    ),

                    const SizedBox(height: 16.0),

                    // ── REPRESENTANTE ─────────────────────────────────────
                    _buildBusinessSection(
                      title: 'REPRESENTANTE',
                      bgColor: bgColor, cardColor: cardColor, cardBorder: cardBorder,
                      child: _buildDropdownContainer(
                        bgColor: bgColor,
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<Agent>(
                            isExpanded: true,
                            value: widget.manager.currentAgent,
                            dropdownColor: bgColor,
                            icon: const Icon(Icons.business_center,
                                color: Colors.white38, size: 18.0),
                            items: availableAgents
                                .map((Agent a) => DropdownMenuItem<Agent>(
                                      value: a,
                                      child: Text(
                                        '${a.name}  —  ${a.feePercentage}% comisión',
                                        style: const TextStyle(color: Colors.white,
                                            fontWeight: FontWeight.w600, fontSize: 13.0),
                                      ),
                                    ))
                                .toList(),
                            onChanged: (Agent? val) =>
                                setState(() => widget.manager.currentAgent = val!),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16.0),

                    // ── EQUIPO DE ESQUINA ─────────────────────────────────
                    _buildBusinessSection(
                      title: 'EQUIPO DE ESQUINA',
                      bgColor: bgColor, cardColor: cardColor, cardBorder: cardBorder,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        _buildDropdownContainer(
                          bgColor: bgColor,
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<Cornerman>(
                              isExpanded: true,
                              value: widget.manager.currentCorner,
                              dropdownColor: bgColor,
                              icon: const Icon(Icons.group,
                                  color: Colors.blueAccent, size: 18.0),
                              items: availableCorners
                                  .map((Cornerman cm) => DropdownMenuItem<Cornerman>(
                                        value: cm,
                                        child: Text(
                                          '${cm.name}  —  -\$${cm.costPerFight} por pelea',
                                          style: const TextStyle(color: Colors.white,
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
                        const Text('Tu esquina curará vida y estamina entre rounds durante la pelea.',
                            style: TextStyle(color: Colors.grey, fontSize: 12.0,
                                fontStyle: FontStyle.italic)),
                      ]),
                    ),

                    const SizedBox(height: 16.0),

                    // ── INVERSIONES Y CIRUGÍAS ────────────────────────────
                    _buildBusinessSection(
                      title: 'INVERSIONES Y CIRUGÍAS',
                      bgColor: bgColor, cardColor: cardColor, cardBorder: cardBorder,
                      child: Column(
                        children: availableShopItems.map((item) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10.0),
                            child: Row(children: [
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(item.name,
                                      style: const TextStyle(color: Colors.white,
                                          fontWeight: FontWeight.bold, fontSize: 14.0)),
                                  const SizedBox(height: 3.0),
                                  Text(item.description,
                                      style: const TextStyle(color: Colors.grey, fontSize: 12.0)),
                                ]),
                              ),
                              const SizedBox(width: 12.0),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green[800],
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8.0)),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14.0, vertical: 10.0),
                                ),
                                onPressed: () => _buyItem(item),
                                child: Text('\$${item.price}',
                                    style: const TextStyle(color: Colors.white,
                                        fontWeight: FontWeight.w900)),
                              ),
                            ]),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 30.0),
                  ],
                ),

                // ==============================================================
                // TAB 4: REDES SOCIALES
                // ==============================================================
                Column(children: [
                  // Campo de texto para postear
                  Container(
                    padding: const EdgeInsets.all(12.0),
                    color: cardColor,
                    child: Row(children: [
                      Expanded(
                        child: TextField(
                          controller: _socialController,
                          style: const TextStyle(color: Colors.white, fontSize: 13.0),
                          maxLines: 2,
                          decoration: InputDecoration(
                            hintText: '¿Qué quieres decirle al mundo?',
                            hintStyle: const TextStyle(color: Colors.white38),
                            filled: true,
                            fillColor: bgColor,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.0),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12.0, vertical: 10.0),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1DA1F2),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20.0)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16.0, vertical: 12.0),
                        ),
                        onPressed: () {
                          final text = _socialController.text.trim();
                          if (text.isNotEmpty) {
                            setState(() {
                              widget.manager.playerPost(text);
                              _socialController.clear();
                            });
                          }
                        },
                        child: const Text('Publicar',
                            style: TextStyle(
                                color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ]),
                  ),
                  // Feed de posts
                  Expanded(
                    child: widget.manager.socialFeed.isEmpty
                        ? const Center(
                            child: Text('El feed está vacío. ¡Pelea y haz ruido!',
                                style: TextStyle(
                                    color: Colors.white38,
                                    fontStyle: FontStyle.italic)))
                        : ListView.builder(
                            itemCount: widget.manager.socialFeed.length,
                            itemBuilder: (ctx, i) {
                              final post = widget.manager.socialFeed[i];
                              return Container(
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 12.0, vertical: 4.0),
                                padding: const EdgeInsets.all(14.0),
                                decoration: BoxDecoration(
                                  color: post.isHighlight
                                      ? Colors.amber[900]!.withOpacity(0.15)
                                      : post.isPlayer
                                          ? const Color(0xFF1DA1F2).withOpacity(0.08)
                                          : cardColor,
                                  borderRadius: BorderRadius.circular(14.0),
                                  border: Border.all(
                                    color: post.isHighlight
                                        ? Colors.amber.withOpacity(0.4)
                                        : post.isPlayer
                                            ? const Color(0xFF1DA1F2).withOpacity(0.3)
                                            : Colors.white12,
                                    width: 1.0,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(children: [
                                      CircleAvatar(
                                        radius: 18.0,
                                        backgroundColor: post.isPlayer
                                            ? const Color(0xFF1DA1F2)
                                            : Colors.white24,
                                        child: Text(
                                          post.author.isNotEmpty
                                              ? post.author[0].toUpperCase()
                                              : '?',
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      const SizedBox(width: 10.0),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(post.author,
                                                style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.w900,
                                                    fontSize: 13.0)),
                                            Text(post.handle,
                                                style: const TextStyle(
                                                    color: Colors.white38,
                                                    fontSize: 11.0)),
                                          ],
                                        ),
                                      ),
                                      Text(post.timeLabel,
                                          style: const TextStyle(
                                              color: Colors.white38,
                                              fontSize: 11.0)),
                                    ]),
                                    const SizedBox(height: 10.0),
                                    Text(post.content,
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 13.0,
                                            height: 1.4)),
                                    const SizedBox(height: 10.0),
                                    Row(children: [
                                      const Icon(Icons.favorite_border,
                                          color: Colors.white38, size: 14.0),
                                      const SizedBox(width: 4.0),
                                      Text('${post.likes}',
                                          style: const TextStyle(
                                              color: Colors.white38,
                                              fontSize: 11.0)),
                                      const SizedBox(width: 16.0),
                                      const Icon(Icons.repeat,
                                          color: Colors.white38, size: 14.0),
                                      const SizedBox(width: 4.0),
                                      Text('${post.retweets}',
                                          style: const TextStyle(
                                              color: Colors.white38,
                                              fontSize: 11.0)),
                                    ]),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ]),

                // ==============================================================
                // TAB 5: RANKING POR LIGAS
                // ==============================================================
                StatefulBuilder(
                  builder: (context, setRankState) {
                    // Liga seleccionada (por defecto: la del jugador o UFA)
                    _selectedRankLeague ??= widget.manager.currentLeague ??
                        availableLeagues.last;
                    final selLeague = _selectedRankLeague!;
                    final champion = widget.manager.getChampion(
                        selLeague.acronym, f.weightClass);
                    final ranking = widget.manager.getLeagueRanking(selLeague);
                    return ListView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 4.0),
                      children: [
                        // Selector de liga
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14.0, vertical: 4.0),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(12.0),
                            border: Border.all(color: cardBorder),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<League>(
                              isExpanded: true,
                              value: selLeague,
                              dropdownColor: cardColor,
                              icon: const Icon(Icons.arrow_drop_down,
                                  color: accentColor),
                              items: availableLeagues
                                  .where((l) => l.acronym != 'HDH')
                                  .map((l) => DropdownMenuItem(
                                        value: l,
                                        child: Text('${l.name}  (${l.acronym})',
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13.0)),
                                      ))
                                  .toList(),
                              onChanged: (l) =>
                                  setRankState(() => _selectedRankLeague = l),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12.0),

                        // Card campeón
                        if (champion != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 12.0),
                            padding: const EdgeInsets.all(16.0),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.amber[900]!.withOpacity(0.4),
                                         Colors.amber[700]!.withOpacity(0.15)],
                              ),
                              borderRadius: BorderRadius.circular(14.0),
                              border: Border.all(
                                  color: Colors.amber[600]!, width: 1.5),
                            ),
                            child: Row(children: [
                              const Icon(Icons.emoji_events,
                                  color: Colors.amber, size: 32.0),
                              const SizedBox(width: 12.0),
                              Expanded(child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('CAMPEÓN',
                                      style: TextStyle(
                                          color: Colors.amber,
                                          fontSize: 10.0,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.5)),
                                  Text(champion.fighterName,
                                      style: TextStyle(
                                          color: champion.fighterName ==
                                                  f.name
                                              ? Colors.greenAccent
                                              : Colors.white,
                                          fontSize: 18.0,
                                          fontWeight: FontWeight.w900)),
                                  Text(
                                      '${champion.defenses} defensa(s) · Desde ${champion.monthWon}/${champion.yearWon}',
                                      style: const TextStyle(
                                          color: Colors.white54,
                                          fontSize: 11.0)),
                                ],
                              )),
                            ]),
                          ),

                        // Ranking
                        Container(
                          padding: const EdgeInsets.all(20.0),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(16.0),
                            border: Border.all(color: cardBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'RANKING ${selLeague.name.toUpperCase()}',
                                style: TextStyle(
                                    color: Colors.amber[400],
                                    fontSize: 11.0,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.5),
                              ),
                              Text(f.weightClass,
                                  style: const TextStyle(
                                      color: Colors.grey, fontSize: 12.0)),
                              const Padding(
                                padding:
                                    EdgeInsets.symmetric(vertical: 10.0),
                                child: Divider(
                                    color: Color(0xFF2A2A2A), height: 1.0),
                              ),
                              if (ranking.isEmpty)
                                const Text(
                                    'No hay peleadores en esta liga para tu clase de peso.',
                                    style: TextStyle(
                                        color: Colors.white38,
                                        fontStyle: FontStyle.italic))
                              else
                                ...ranking.take(15).toList().asMap().entries.map((e) {
                                  final idx = e.key;
                                  final fighter = e.value;
                                  final bool isChamp =
                                      fighter.name == champion?.fighterName;
                                  final bool isMe = fighter.name == f.name;
                                  return ListTile(
                                    contentPadding:
                                        const EdgeInsets.symmetric(
                                            horizontal: 0.0, vertical: 2.0),
                                    leading: CircleAvatar(
                                      backgroundColor: isChamp
                                          ? Colors.amber.withOpacity(0.25)
                                          : Colors.white12,
                                      child: Text(
                                        isChamp ? 'C' : '${idx + 1}',
                                        style: TextStyle(
                                            color: isChamp
                                                ? Colors.amber
                                                : Colors.white,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    title: Text(
                                      fighter.name +
                                          (isChamp ? '  🏆' : '') +
                                          (isMe ? '  ← TÚ' : ''),
                                      style: TextStyle(
                                          color: isMe
                                              ? Colors.greenAccent
                                              : Colors.white,
                                          fontWeight: isMe
                                              ? FontWeight.w900
                                              : FontWeight.bold,
                                          fontSize: 13.0),
                                    ),
                                    subtitle: Text(
                                      '${fighter.wins}V-${fighter.losses}D · ${fighter.weightClass.split(' ').first}',
                                      style: const TextStyle(
                                          color: Colors.white38,
                                          fontSize: 11.0),
                                    ),
                                  );
                                }),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30.0),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border:
              const Border(top: BorderSide(color: Color(0xFF2A2A2A), width: 1.0)),
          color: cardColor,
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: cardColor,
          elevation: 0.0,
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Padding(
                  padding: EdgeInsets.only(bottom: 3.0),
                  child: Icon(Icons.home_outlined)),
              activeIcon: Padding(
                  padding: EdgeInsets.only(bottom: 3.0),
                  child: Icon(Icons.home)),
              label: 'Inicio',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                  padding: EdgeInsets.only(bottom: 3.0),
                  child: Icon(Icons.person_outline)),
              activeIcon: Padding(
                  padding: EdgeInsets.only(bottom: 3.0),
                  child: Icon(Icons.person)),
              label: 'Perfil',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                  padding: EdgeInsets.only(bottom: 3.0),
                  child: Icon(Icons.fitness_center_outlined)),
              activeIcon: Padding(
                  padding: EdgeInsets.only(bottom: 3.0),
                  child: Icon(Icons.fitness_center)),
              label: 'Gym',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                  padding: EdgeInsets.only(bottom: 3.0),
                  child: Icon(Icons.work_outline)),
              activeIcon: Padding(
                  padding: EdgeInsets.only(bottom: 3.0),
                  child: Icon(Icons.work)),
              label: 'Negocios',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                  padding: EdgeInsets.only(bottom: 3.0),
                  child: Icon(Icons.tag_outlined)),
              activeIcon: Padding(
                  padding: EdgeInsets.only(bottom: 3.0),
                  child: Icon(Icons.tag)),
              label: 'Social',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                  padding: EdgeInsets.only(bottom: 3.0),
                  child: Icon(Icons.leaderboard_outlined)),
              activeIcon: Padding(
                  padding: EdgeInsets.only(bottom: 3.0),
                  child: Icon(Icons.leaderboard)),
              label: 'Ranking',
            ),
          ],
          currentIndex: _selectedIndex,
          selectedItemColor: accentColor,
          unselectedItemColor: Colors.grey[600],
          selectedLabelStyle:
              const TextStyle(fontWeight: FontWeight.bold, fontSize: 10.0),
          unselectedLabelStyle:
              const TextStyle(fontWeight: FontWeight.normal, fontSize: 10.0),
          onTap: _onItemTapped,
        ),
      ),
    );
  }

  // ==========================================================================
  // --- WIDGETS DE APOYO PARA EL BUILD ---
  // ==========================================================================

  Widget _buildPrimaryActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required Color borderColor,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 20.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.0),
            side: BorderSide(color: borderColor.withOpacity(0.6), width: 1.5),
          ),
          elevation: 4.0,
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20.0),
            const SizedBox(width: 10.0),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14.0,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecondaryActionButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.lightBlueAccent,
          padding: const EdgeInsets.symmetric(vertical: 14.0),
          side: const BorderSide(color: Colors.lightBlueAccent, width: 1.0),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0)),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16.0),
            const SizedBox(width: 8.0),
            Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 13.0)),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // --- FICHA DEL RIVAL ---
  // ==========================================================================
  void _showRivalInfoDialog(Fighter rival) {
    const Color bgColor = Color(0xFF0D0D0D);
    const Color cardBorder = Color(0xFF2A2A2A);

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
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.0),
          side: const BorderSide(color: Color(0xFF2A2A2A), width: 1.0),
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
                      color: Colors.redAccent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    child: const Icon(Icons.person_search, color: Colors.redAccent, size: 24.0),
                  ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(rival.name.toUpperCase(),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18.0)),
                        Text('"${rival.nickname}"',
                            style: const TextStyle(color: Color(0xFFD4AF37), fontStyle: FontStyle.italic, fontSize: 13.0)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                    decoration: BoxDecoration(
                      color: Colors.white12,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Text(rival.rankString,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12.0)),
                  ),
                ],
              ),

              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Divider(color: Color(0xFF2A2A2A)),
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
                child: Divider(color: Color(0xFF2A2A2A)),
              ),

              // Stats clave
              const Text('ATRIBUTOS PRINCIPALES',
                  style: TextStyle(color: Colors.grey, fontSize: 10.0, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
              const SizedBox(height: 12.0),
              _rivalStatBar('Striking', rival.striking, Colors.redAccent),
              _rivalStatBar('Grappling', rival.grappling, Colors.blueAccent),
              _rivalStatBar('Sumisiones', rival.submissions, Colors.purpleAccent),
              _rivalStatBar('Def. Derribo', rival.takedownDefense, Colors.orangeAccent),
              _rivalStatBar('Poder de KO', rival.power, Colors.red),
              _rivalStatBar('Cardio', rival.cardio, Colors.greenAccent),
              _rivalStatBar('Barbilla', rival.chin, Colors.tealAccent),

              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Divider(color: Color(0xFF2A2A2A)),
              ),

              // Consejo táctico
              Container(
                padding: const EdgeInsets.all(14.0),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(10.0),
                  border: Border.all(color: Colors.amber.withOpacity(0.2)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.lightbulb_outline, color: Colors.amber, size: 16.0),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: Text(
                        _getRivalTacticalAdvice(rival, widget.manager.currentFighter),
                        style: const TextStyle(color: Colors.amber, fontSize: 12.0, height: 1.4),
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
                    backgroundColor: const Color(0xFF2A2A2A),
                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('CERRAR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
        Icon(icon, color: Colors.white38, size: 14.0),
        const SizedBox(width: 8.0),
        Text('$label: ', style: const TextStyle(color: Colors.grey, fontSize: 12.0)),
        Expanded(
          child: Text(value, style: const TextStyle(color: Colors.white, fontSize: 12.0, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _rivalStatBar(String label, int value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          SizedBox(width: 90.0, child: Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11.0))),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4.0),
              child: LinearProgressIndicator(
                value: value / 100,
                backgroundColor: Colors.white12,
                color: color,
                minHeight: 6.0,
              ),
            ),
          ),
          const SizedBox(width: 8.0),
          Text('$value', style: TextStyle(color: color, fontSize: 11.0, fontWeight: FontWeight.bold)),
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
    return Container(
      padding: const EdgeInsets.all(20.0),
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: Colors.purple[900]!.withOpacity(0.3),
        border: Border.all(color: Colors.purpleAccent, width: 1.5),
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.assignment, color: Colors.purpleAccent, size: 18.0),
              const SizedBox(width: 8.0),
              Text(
                widget.manager.currentLeagueOffer!.isRenewal
                    ? 'OFERTA DE RENOVACION'
                    : 'OFERTA DE LIGA RECIBIDA',
                style: const TextStyle(
                    color: Colors.purpleAccent,
                    fontWeight: FontWeight.w900,
                    fontSize: 13.0,
                    letterSpacing: 1.0),
              ),
            ],
          ),
          const Padding(
              padding: EdgeInsets.symmetric(vertical: 10.0),
              child: Divider(color: Colors.white24)),
          Text(
            widget.manager.currentLeagueOffer!.league.name,
            style: const TextStyle(
                color: Colors.white, fontSize: 16.0, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4.0),
          Text(
            '\$${widget.manager.currentLeagueOffer!.purse} por pelea  —  ${widget.manager.currentLeagueOffer!.fights} peleas',
            style: const TextStyle(color: Colors.greenAccent, fontSize: 14.0),
          ),
          const SizedBox(height: 16.0),
          if (widget.manager.currentLeagueOffer!.isFirstPro) ...[
            // Primer contrato profesional: obligatorio, solo se puede aceptar
            const Text(
              '¡Tu primer contrato profesional! Debes aceptarlo para comenzar tu carrera.',
              style: TextStyle(
                  color: Colors.amberAccent,
                  fontSize: 12.0,
                  fontStyle: FontStyle.italic),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10.0),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  padding: const EdgeInsets.symmetric(vertical: 14.0),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0)),
                ),
                onPressed: () =>
                    setState(() => widget.manager.acceptLeagueOffer()),
                child: const Text('FIRMAR CONTRATO PROFESIONAL',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ] else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white54,
                      side: const BorderSide(color: Colors.white24),
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0)),
                    ),
                    onPressed: () =>
                        setState(() => widget.manager.declineLeagueOffer()),
                    child: const Text('RECHAZAR',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[700],
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0)),
                    ),
                    onPressed: () =>
                        setState(() => widget.manager.acceptLeagueOffer()),
                    child: const Text('FIRMAR',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildFightOfferCard(Color cardColor) {
    final opponent = widget.manager.currentOffer!.opponent;
    return Container(
      padding: const EdgeInsets.all(20.0),
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: Colors.blueGrey[900]!.withOpacity(0.5),
        border: Border.all(color: Colors.blueAccent, width: 1.5),
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.sports_mma, color: Colors.blueAccent, size: 18.0),
              const SizedBox(width: 8.0),
              const Text('OFERTA DE PELEA',
                  style: TextStyle(
                      color: Colors.blueAccent,
                      fontWeight: FontWeight.w900,
                      fontSize: 13.0,
                      letterSpacing: 1.0)),
            ],
          ),
          const Padding(
              padding: EdgeInsets.symmetric(vertical: 10.0),
              child: Divider(color: Colors.white24)),
          Text(
            '${opponent.name}  (${opponent.rankString})',
            style: const TextStyle(
                color: Colors.white, fontSize: 16.0, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4.0),
          Text(
            '\$${widget.manager.currentOffer!.purse}  —  Semana ${widget.manager.currentOffer!.targetWeek}, Mes ${widget.manager.currentOffer!.targetMonth}/${widget.manager.currentOffer!.targetYear}',
            style: const TextStyle(color: Colors.white54, fontSize: 13.0),
          ),
          const SizedBox(height: 14.0),

          // Botón ficha del rival
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.blueAccent,
              side: const BorderSide(color: Colors.blueAccent, width: 1.0),
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              minimumSize: const Size(double.infinity, 40.0),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
            ),
            onPressed: () => _showRivalInfoDialog(opponent),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.person_search, size: 16.0),
                SizedBox(width: 6.0),
                Text('VER FICHA DEL RIVAL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.0)),
              ],
            ),
          ),
          const SizedBox(height: 10.0),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white38,
                    side: BorderSide(
                        color: widget.manager.rejectedFights >= 3
                            ? Colors.white12
                            : Colors.white24),
                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0)),
                  ),
                  onPressed: widget.manager.rejectedFights >= 3
                      ? null
                      : () => setState(() => widget.manager.declineOffer()),
                  child: Text(
                    'RECHAZAR (${3 - widget.manager.rejectedFights} restantes)',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.0),
                  ),
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0)),
                  ),
                  onPressed: () => setState(() => widget.manager.acceptOffer()),
                  child: const Text('ACEPTAR',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFightCalendarCard(
      Color cardColor, bool isFightWeek, int weeksToFight) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: cardColor,
        border: Border.all(
            color: isFightWeek
                ? Colors.redAccent.withOpacity(0.7)
                : Colors.white24,
            width: isFightWeek ? 2.0 : 1.0),
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Column(
        children: [
          const Text('CALENDARIO OFICIAL DE PELEA',
              style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.w900,
                  fontSize: 11.0,
                  letterSpacing: 1.5)),
          const SizedBox(height: 14.0),
          Text(
            'vs ${widget.manager.scheduledFight!.opponent.name.toUpperCase()}',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 20.0,
                fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6.0),
          Text(
            widget.manager.scheduledFight!.dateString,
            style: const TextStyle(
                color: Color(0xFFD4AF37),
                fontSize: 14.0,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12.0),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6.0),
            decoration: BoxDecoration(
              color: isFightWeek
                  ? Colors.redAccent.withOpacity(0.15)
                  : Colors.white12,
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Text(
              isFightWeek
                  ? 'SEMANA DE COMBATE — VE AL INICIO'
                  : 'Faltan $weeksToFight semana(s)',
              style: TextStyle(
                  color: isFightWeek ? Colors.redAccent : Colors.white54,
                  fontWeight: FontWeight.bold,
                  fontSize: 13.0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaitingCard(Color cardColor) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: Colors.white12, width: 1.0),
      ),
      child: const Center(
        child: Column(
          children: [
            Icon(Icons.hourglass_empty, color: Colors.white24, size: 28.0),
            SizedBox(height: 10.0),
            Text(
              'Entrenando duro. Esperando la llamada de los promotores...',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.grey,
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
      padding: const EdgeInsets.all(24.0),
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: Colors.white12, width: 1.0),
      ),
      child: const Center(
        child: Column(
          children: [
            Icon(Icons.work_off, color: Colors.orangeAccent, size: 28.0),
            SizedBox(height: 10.0),
            Text(
              'Eres Agente Libre.\nVe a la pestana de Negocios o avanza semanas para recibir ofertas de ligas.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white54,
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
    required Color cardBorder,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: cardBorder, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
                color: Colors.grey,
                fontSize: 11.0,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5),
          ),
          const SizedBox(height: 14.0),
          child,
        ],
      ),
    );
  }

  Widget _buildDropdownContainer({
    required Color bgColor,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: Colors.white24, width: 1.0),
      ),
      child: child,
    );
  }
}