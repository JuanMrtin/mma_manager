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
  int _selectedCampWeeks = 1;
  String _selectedTrainingFocus = 'striking';

  final Map<String, String> trainingOptions = {
    'striking': 'Striking (Golpeo de Pie)',
    'grappling': 'Grappling (Lucha y Derribos)',
    'submissions': 'Sumisiones y Jiu-Jitsu',
    'defense': 'Defensa de Derribos (Sprawl)',
    'power': 'Poder de KO (Fuerza)',
    'cardio': 'Cardio y Resistencia',
    'chin': 'Barbilla y Acondicionamiento',
  };

  @override
  void initState() {
    super.initState();
    
    if (widget.manager.currentGym == null) {
      widget.manager.currentGym = availableGyms.last; 
    }
    
    globalFighters = generateDatabase(); 
    widget.manager.initGlobalFighters(globalFighters); 
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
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
          backgroundColor: const Color(0xFF1E1E1E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
            side: const BorderSide(color: Color(0xFFD4AF37), width: 2.0),
          ),
          title: const Text(
            "BÁSCULA OFICIAL: CORTE DE PESO", 
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFFD4AF37), 
              fontWeight: FontWeight.w900,
              fontSize: 22.0,
              letterSpacing: 1.5,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "El pesaje es mañana. Tienes que elegir cómo afrontarás las últimas 24 horas de deshidratación. ¡Cuidado con tu decisión!",
                style: TextStyle(color: Colors.white70, fontSize: 14.0),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20.0),
              
              // Opción 1: Corte Normal
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[800],
                  padding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 10.0),
                  minimumSize: const Size(double.infinity, 50.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                  _executeWeighIn(0); // 0 = Normal
                },
                child: const Text(
                  "CORTE NORMAL (Equilibrado)", 
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 10.0),

              // Opción 2: Corte Extremo
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[800],
                  padding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 10.0),
                  minimumSize: const Size(double.infinity, 50.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                  _executeWeighIn(1); // 1 = Extremo
                },
                child: const Text(
                  "CORTE EXTREMO (+Fuerza, -Cardio/Barbilla)", 
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 10.0),

              // Opción 3: Fallar Peso
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[800],
                  padding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 10.0),
                  minimumSize: const Size(double.infinity, 50.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                  _executeWeighIn(2); // 2 = Fallar a propósito
                },
                child: const Text(
                  "NO CORTAR (Fallar Peso, Multa 20%)", 
                  style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  void _executeWeighIn(int aggressionLevel) {
    setState(() {
      String resultMessage = widget.manager.attemptWeightCut(aggressionLevel);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            resultMessage,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0),
          ), 
          backgroundColor: resultMessage.contains("FALLASTE") ? Colors.redAccent : Colors.teal,
          duration: const Duration(seconds: 4),
          behavior: SnackBarBehavior.floating,
        )
      );
    });
    
    // Un pequeño retraso para que el jugador lea el Snackbar antes de ir a pelear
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
      if (resultEngine != null && resultEngine is FightEngine && resultEngine.isFinished) {
        
        // MOSTRAR RESULTADOS AL FINALIZAR COMBATE
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E1E),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.0),
                side: const BorderSide(color: Color(0xFFD4AF37), width: 1.0),
              ),
              title: const Text(
                "RESULTADO OFICIAL", 
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFD4AF37), 
                  fontWeight: FontWeight.w900,
                  fontSize: 20.0,
                  letterSpacing: 2.0,
                ),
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
                      backgroundColor: Colors.greenAccent[700],
                      padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 15.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(
                      "CONTINUAR", 
                      style: TextStyle(
                        color: Colors.black, 
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                )
              ]
            );
          }
        );

        setState(() {
          int originalContractSize = widget.manager.contractSize;
          int basePurse = widget.manager.scheduledFight!.basePurse;
          
          // Calcular comisión del agente y multas por fallar peso
          int agentFee = (basePurse * widget.manager.currentAgent.feePercentage) ~/ 100;
          int weightPenalty = (basePurse * widget.manager.activePursePenalty) ~/ 100;
          
          int finalPurse = basePurse - agentFee - weightPenalty;
          
          widget.manager.money += finalPurse; 
          widget.manager.fightsLeftOnContract -= 1; 
          
          String recordResult = "L";
          if (resultEngine.winMethod == "DRAW") {
            player.draws++; 
            player.winStreak = 0; 
            recordResult = "D";
          } else if (resultEngine.fightWinner?.name == player.name) {
            player.wins++; 
            player.winStreak++; 
            recordResult = "W";
            if (resultEngine.winMethod == "KO") player.kos++;
            if (resultEngine.winMethod == "SUB") player.subs++;
            
            // Robar ranking si ganas a alguien superior
            if (opponent.rank < player.rank) {
              int oldRank = player.rank;
              player.rank = opponent.rank;
              opponent.rank = oldRank == 99 ? 99 : oldRank;
            }
          } else {
            player.losses++; 
            player.winStreak = 0;
            // Si pierdes siendo campeón, bajas de posición
            if (player.rank == 0) player.rank = 1;
          }

          // Guardar en el historial visual
          player.history.insert(0, FightRecord(
            opponentName: opponent.name, 
            result: recordResult, 
            method: resultEngine.winMethod, 
            round: resultEngine.currentRound, 
            leagueName: widget.manager.currentLeague!.name,
          ));
          
          // Limpiar el estado de la pelea y avanzar
          widget.manager.scheduledFight = null;
          widget.manager.weeksSinceLastFight = 0; 
          widget.manager.advanceWeek(); 
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                weightPenalty > 0 
                  ? "Bolsa: \$${basePurse} | Agente: -\$${agentFee} | Multa Peso: -\$${weightPenalty} | NETO: \$${finalPurse}"
                  : "Bolsa: \$${basePurse} | Agente: -\$${agentFee} | NETO: \$${finalPurse}",
              ), 
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 5),
            )
          );
          
          // Comprobar renovación si se acabó el contrato
          if (widget.manager.fightsLeftOnContract == 0) {
            widget.manager.evaluateContractRenewal(originalContractSize);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  widget.manager.currentLeagueOffer != null 
                    ? "¡Tienes una oferta de renovación en la mesa esperando!" 
                    : "Contrato expirado. La promotora te ha dejado libre."
                ), 
                backgroundColor: widget.manager.currentLeagueOffer != null 
                  ? Colors.purple 
                  : Colors.orange,
                duration: const Duration(seconds: 5),
              )
            );
          }
        });
      }
    });
  }

  // ==========================================================================
  // --- ACCIONES DEL GIMNASIO ---
  // ==========================================================================
  void _doTraining() {
    setState(() {
      String resultMessage = widget.manager.conductTargetedTraining(_selectedTrainingFocus);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            resultMessage,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ), 
          backgroundColor: resultMessage.contains("LESIÓN") ? Colors.redAccent : Colors.teal,
          behavior: SnackBarBehavior.floating,
        )
      );
    });
  }

  void _doCamp() {
    setState(() {
      String resultMessage = widget.manager.conductCamp(_selectedCampWeeks);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            resultMessage,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ), 
          backgroundColor: resultMessage.contains("DESASTRE") ? Colors.redAccent : Colors.indigo,
          behavior: SnackBarBehavior.floating,
        )
      );
      _selectedCampWeeks = 1; 
    });
  }

  void _restFatigue() {
    setState(() {
      widget.manager.restFighter();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Semana de descanso completada. Has recuperado energía y moral.",
            style: TextStyle(fontWeight: FontWeight.bold),
          ), 
          backgroundColor: Colors.lightBlue,
          behavior: SnackBarBehavior.floating,
        )
      );
    });
  }

  void _restInjury() {
    setState(() {
      widget.manager.advanceWeek();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Has descansado 1 semana para recuperarte de la lesión.",
            style: TextStyle(fontWeight: FontWeight.bold),
          ), 
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        )
      );
    });
  }

  void _buyItem(ShopItem item) {
    if (widget.manager.money >= item.price) {
      setState(() {
        widget.manager.money -= item.price;
        item.applyEffect(widget.manager.currentFighter);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "¡Operación/Mejora completada: ${item.name}!",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ), 
          backgroundColor: Colors.greenAccent[700],
          behavior: SnackBarBehavior.floating,
        )
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Fondos insuficientes para esta compra.",
            style: TextStyle(fontWeight: FontWeight.bold),
          ), 
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        )
      );
    }
  }

  // ==========================================================================
  // --- WIDGETS VISUALES ---
  // ==========================================================================
  Widget _buildStatColumn(String label, int value) {
    return Column(
      children: [
        Text(
          label, 
          style: const TextStyle(
            color: Colors.grey, 
            fontSize: 12.0, 
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          )
        ), 
        const SizedBox(height: 6.0), 
        Text(
          "$value", 
          style: const TextStyle(
            fontSize: 22.0, 
            color: Colors.white, 
            fontWeight: FontWeight.w900,
          )
        )
      ]
    );
  }

  Widget _buildDetailedStat(String label, int value, int maxValue, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                )
              ),
              Text(
                "$value / $maxValue", 
                style: TextStyle(
                  color: color, 
                  fontWeight: FontWeight.bold,
                )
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
    List<Fighter> weightClassFighters = globalFighters.where((f) => f.weightClass == playerFighter.weightClass).toList();
    if (!weightClassFighters.contains(playerFighter)) {
      weightClassFighters.add(playerFighter);
    }
    weightClassFighters.sort((a, b) => a.rank.compareTo(b.rank));

    return weightClassFighters.where((f) => f.rank <= 15).map((f) {
      bool isPlayer = f == playerFighter;
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 4.0),
        leading: CircleAvatar(
          backgroundColor: f.rank == 0 ? Colors.amber.withOpacity(0.2) : Colors.white12,
          child: Text(
            f.rank == 0 ? "C" : "${f.rank}", 
            style: TextStyle(
              color: f.rank == 0 ? Colors.amber : Colors.white, 
              fontWeight: FontWeight.bold, 
              fontSize: 16.0,
            )
          ),
        ),
        title: Text(
          f.name, 
          style: TextStyle(
            color: isPlayer ? Colors.greenAccent : Colors.white, 
            fontWeight: isPlayer ? FontWeight.w900 : FontWeight.bold,
            letterSpacing: 0.5,
          )
        ),
        trailing: Text(
          f.recordString, 
          style: const TextStyle(
            color: Colors.grey, 
            fontSize: 13.0,
            fontWeight: FontWeight.w600,
          )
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
    const Color bgColor = Color(0xFF121212);
    const Color cardColor = Color(0xFF1E1E1E);
    const Color accentColor = Color(0xFFD4AF37); 

    int totalReputation = f.reputation + widget.manager.currentAgent.reputationBonus;
    int weeksToFight = widget.manager.weeksUntilFight();
    bool isFightWeek = widget.manager.scheduledFight != null && weeksToFight <= 0;

    // Colores dinámicos para Fatiga y Moral
    Color fatigueColor = widget.manager.fatigue > 75.0 ? Colors.redAccent : (widget.manager.fatigue > 40.0 ? Colors.orangeAccent : Colors.greenAccent);
    Color moraleColor = f.morale < 40 ? Colors.redAccent : (f.morale < 70 ? Colors.amberAccent : Colors.blueAccent);

    // --- PANEL DE DINERO Y FECHA ---
    Widget panelDinero = Container(
      padding: const EdgeInsets.all(20.0), 
      decoration: BoxDecoration(
        color: cardColor, 
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8.0,
            offset: const Offset(0, 4),
          )
        ]
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start, 
            children: [
              const Text(
                "SALDO BANCARIO", 
                style: TextStyle(
                  color: Colors.grey, 
                  fontSize: 12.0, 
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                )
              ), 
              const SizedBox(height: 6.0), 
              Text(
                "\$${widget.manager.money}", 
                style: const TextStyle(
                  fontSize: 22.0, 
                  color: Colors.greenAccent, 
                  fontWeight: FontWeight.w900,
                )
              )
            ]
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end, 
            children: [
              const Text(
                "CALENDARIO", 
                style: TextStyle(
                  color: Colors.grey, 
                  fontSize: 12.0, 
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                )
              ), 
              const SizedBox(height: 6.0), 
              Text(
                widget.manager.currentDate, 
                style: const TextStyle(
                  fontSize: 18.0, 
                  color: Colors.white, 
                  fontWeight: FontWeight.bold,
                )
              )
            ]
          ),
        ],
      ),
    );

    // --- PANEL PRINCIPAL DEL PELEADOR ---
    Widget panelPeleador = Container(
      padding: const EdgeInsets.all(20.0), 
      decoration: BoxDecoration(
        color: cardColor, 
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8.0,
            offset: const Offset(0, 4),
          )
        ]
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
                        fontSize: 24.0, 
                        fontWeight: FontWeight.w900, 
                        color: Colors.white,
                        letterSpacing: 1.2,
                      )
                    ), 
                    const SizedBox(height: 4.0),
                    Text(
                      '"${f.nickname}"', 
                      style: const TextStyle(
                        fontSize: 16.0, 
                        color: accentColor, 
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w600,
                      )
                    ), 
                    const SizedBox(height: 6.0),
                    Text(
                      "${f.weightClass} | Edad: ${f.age} | ${f.rankString}", 
                      style: TextStyle(
                        color: Colors.grey[400], 
                        fontSize: 13.0, 
                        fontWeight: FontWeight.bold,
                      )
                    )
                  ]
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0), 
                decoration: BoxDecoration(
                  color: Colors.grey[900], 
                  borderRadius: BorderRadius.circular(20.0),
                  border: Border.all(color: Colors.white12, width: 1.0),
                ), 
                child: Text(
                  f.recordString, 
                  style: const TextStyle(
                    fontWeight: FontWeight.w900, 
                    fontSize: 16.0,
                    color: Colors.white,
                  )
                )
              )
            ],
          ),
          
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20.0), 
            child: Divider(color: Colors.white24, height: 1.0, thickness: 1.0),
          ),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatColumn("STR", f.striking), 
              _buildStatColumn("GRP", f.grappling), 
              _buildStatColumn("CAR", f.cardio), 
              _buildStatColumn("REP", totalReputation),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20.0), 
            child: Divider(color: Colors.white24, height: 1.0, thickness: 1.0),
          ),

          // Barras de Estado Vital (Fatiga y Moral)
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("FATIGA", style: TextStyle(color: Colors.grey, fontSize: 11.0, fontWeight: FontWeight.bold)),
                        Text("${widget.manager.fatigue.toInt()}%", style: TextStyle(color: fatigueColor, fontSize: 11.0, fontWeight: FontWeight.bold)),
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
                        const Text("MORAL", style: TextStyle(color: Colors.grey, fontSize: 11.0, fontWeight: FontWeight.bold)),
                        Text("${f.morale}%", style: TextStyle(color: moraleColor, fontSize: 11.0, fontWeight: FontWeight.bold)),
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
            fontSize: 18.0,
            color: Colors.white,
          )
        ), 
        backgroundColor: Colors.transparent, 
        elevation: 0.0, 
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20.0, 5.0, 20.0, 15.0), 
            child: panelDinero,
          ),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: [
                // ========================================================================
                // TAB 0: DASHBOARD (Inicio y Eventos)
                // ========================================================================
                ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
                  children: [
                    
                    // --- SISTEMA DE EVENTOS ALEATORIOS ---
                    if (widget.manager.pendingEvent != null)
                      Container(
                        padding: const EdgeInsets.all(25.0), 
                        margin: const EdgeInsets.only(bottom: 25.0), 
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.indigo[900]!, Colors.blueGrey[900]!],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          border: Border.all(color: Colors.indigoAccent, width: 2.0), 
                          borderRadius: BorderRadius.circular(20.0),
                          boxShadow: [
                            BoxShadow(color: Colors.indigoAccent.withOpacity(0.3), blurRadius: 10.0, spreadRadius: 2.0)
                          ]
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Icon(Icons.warning_amber_rounded, color: Colors.amber, size: 40.0),
                            const SizedBox(height: 10.0),
                            Text(
                              widget.manager.pendingEvent!.title.toUpperCase(), 
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white, 
                                fontWeight: FontWeight.w900, 
                                fontSize: 18.0,
                                letterSpacing: 1.2,
                              )
                            ),
                            const SizedBox(height: 15.0),
                            Text(
                              widget.manager.pendingEvent!.description, 
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white70, 
                                fontSize: 15.0,
                                height: 1.4,
                              )
                            ),
                            const SizedBox(height: 25.0),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white12, 
                                    padding: const EdgeInsets.symmetric(vertical: 15.0),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      widget.manager.pendingEvent!.onOptionA(widget.manager);
                                    });
                                  }, 
                                  child: Text(
                                    widget.manager.pendingEvent!.optionA, 
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
                                  )
                                ),
                                const SizedBox(height: 12.0),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.black26, 
                                    padding: const EdgeInsets.symmetric(vertical: 15.0),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      widget.manager.pendingEvent!.onOptionB(widget.manager);
                                    });
                                  }, 
                                  child: Text(
                                    widget.manager.pendingEvent!.optionB, 
                                    style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)
                                  )
                                ),
                              ],
                            )
                          ],
                        )
                      ),

                    // Si hay un evento pendiente, bloqueamos la UI debajo visualmente (Opacidad)
                    Opacity(
                      opacity: widget.manager.pendingEvent != null ? 0.3 : 1.0,
                      child: IgnorePointer(
                        ignoring: widget.manager.pendingEvent != null,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            panelPeleador, 
                            const SizedBox(height: 25.0),

                            // --- RENOVACIONES DE LIGA ---
                            if (widget.manager.currentLeagueOffer != null)
                              Container(
                                padding: const EdgeInsets.all(20.0), 
                                margin: const EdgeInsets.only(bottom: 25.0), 
                                decoration: BoxDecoration(
                                  color: Colors.purple[900]?.withOpacity(0.4), 
                                  border: Border.all(color: Colors.purpleAccent, width: 1.5), 
                                  borderRadius: BorderRadius.circular(16.0),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.assignment, color: Colors.purpleAccent, size: 20.0),
                                        const SizedBox(width: 10.0),
                                        Text(
                                          widget.manager.currentLeagueOffer!.isRenewal ? "¡OFERTA DE RENOVACIÓN!" : "¡OFERTA DE LIGA RECIBIDA!", 
                                          style: const TextStyle(
                                            color: Colors.purpleAccent, 
                                            fontWeight: FontWeight.w900, 
                                            fontSize: 15.0,
                                            letterSpacing: 1.0,
                                          )
                                        ),
                                      ],
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 12.0),
                                      child: Divider(color: Colors.white24, height: 1.0),
                                    ),
                                    Text(
                                      "Promotora: ${widget.manager.currentLeagueOffer!.league.name}", 
                                      style: const TextStyle(color: Colors.white, fontSize: 16.0, fontWeight: FontWeight.bold)
                                    ),
                                    const SizedBox(height: 6.0),
                                    Text(
                                      "Bolsa Base por Pelea: \$${widget.manager.currentLeagueOffer!.purse}", 
                                      style: const TextStyle(color: Colors.greenAccent, fontSize: 15.0, fontWeight: FontWeight.w600)
                                    ),
                                    const SizedBox(height: 6.0),
                                    Text(
                                      "Extensión del Contrato: ${widget.manager.currentLeagueOffer!.fights} peleas", 
                                      style: const TextStyle(color: Colors.white70, fontSize: 14.0)
                                    ),
                                    const SizedBox(height: 20.0),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.red[800],
                                              padding: const EdgeInsets.symmetric(vertical: 14.0),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
                                            ), 
                                            onPressed: () => setState(() => widget.manager.declineLeagueOffer()), 
                                            child: const Text("RECHAZAR", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.0))
                                          ),
                                        ),
                                        const SizedBox(width: 15.0),
                                        Expanded(
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.green[700],
                                              padding: const EdgeInsets.symmetric(vertical: 14.0),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
                                            ), 
                                            onPressed: () => setState(() => widget.manager.acceptLeagueOffer()), 
                                            child: const Text("FIRMAR", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.0))
                                          ),
                                        ),
                                      ],
                                    )
                                  ],
                                )
                              ),

                            // --- OFERTAS DE PELEA ---
                            if (widget.manager.currentOffer != null)
                              Container(
                                padding: const EdgeInsets.all(20.0), 
                                margin: const EdgeInsets.only(bottom: 25.0), 
                                decoration: BoxDecoration(
                                  color: Colors.blueGrey[900]?.withOpacity(0.6), 
                                  border: Border.all(color: Colors.blueAccent, width: 1.5), 
                                  borderRadius: BorderRadius.circular(16.0),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.sports_mma, color: Colors.blueAccent, size: 22.0),
                                        const SizedBox(width: 10.0),
                                        const Text(
                                          "¡OFERTA DE PELEA RECIBIDA!", 
                                          style: TextStyle(
                                            color: Colors.blueAccent, 
                                            fontWeight: FontWeight.w900, 
                                            fontSize: 15.0,
                                            letterSpacing: 1.0,
                                          )
                                        ),
                                      ],
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 12.0),
                                      child: Divider(color: Colors.white24, height: 1.0),
                                    ),
                                    Text(
                                      "Oponente: ${widget.manager.currentOffer!.opponent.name} (${widget.manager.currentOffer!.opponent.rankString})", 
                                      style: const TextStyle(color: Colors.white, fontSize: 16.0, fontWeight: FontWeight.bold)
                                    ),
                                    const SizedBox(height: 6.0),
                                    Text(
                                      "Bolsa Acordada: \$${widget.manager.currentOffer!.purse}", 
                                      style: const TextStyle(color: Colors.greenAccent, fontSize: 15.0, fontWeight: FontWeight.bold)
                                    ),
                                    const SizedBox(height: 6.0),
                                    Text(
                                      "Fecha Propuesta: Semana ${widget.manager.currentOffer!.targetWeek}, Mes ${widget.manager.currentOffer!.targetMonth}/${widget.manager.currentOffer!.targetYear}", 
                                      style: const TextStyle(color: Colors.white70, fontSize: 14.0)
                                    ),
                                    const SizedBox(height: 20.0),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: widget.manager.rejectedFights >= 3 ? Colors.grey[800] : Colors.red[800],
                                              padding: const EdgeInsets.symmetric(vertical: 14.0),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
                                            ), 
                                            onPressed: widget.manager.rejectedFights >= 3 ? null : () => setState(() => widget.manager.declineOffer()), 
                                            child: Text(
                                              "RECHAZAR (${3 - widget.manager.rejectedFights})", 
                                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
                                            )
                                          ),
                                        ),
                                        const SizedBox(width: 15.0),
                                        Expanded(
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.green[700],
                                              padding: const EdgeInsets.symmetric(vertical: 14.0),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
                                            ), 
                                            onPressed: () => setState(() => widget.manager.acceptOffer()), 
                                            child: const Text("ACEPTAR", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
                                          ),
                                        ),
                                      ],
                                    )
                                  ],
                                )
                              ),

                            // --- CALENDARIO DE PELEA ACTIVA ---
                            if (widget.manager.scheduledFight != null)
                              Container(
                                padding: const EdgeInsets.all(20.0), 
                                margin: const EdgeInsets.only(bottom: 25.0), 
                                decoration: BoxDecoration(
                                  color: cardColor, 
                                  border: Border.all(color: isFightWeek ? Colors.redAccent : Colors.white24, width: isFightWeek ? 2.0 : 1.0), 
                                  borderRadius: BorderRadius.circular(16.0),
                                ),
                                child: Column(
                                  children: [
                                    const Text(
                                      "CALENDARIO OFICIAL DE PELEA", 
                                      style: TextStyle(
                                        color: Colors.grey, 
                                        fontWeight: FontWeight.w900, 
                                        fontSize: 13.0,
                                        letterSpacing: 1.5,
                                      )
                                    ),
                                    const SizedBox(height: 15.0),
                                    Text(
                                      "vs ${widget.manager.scheduledFight!.opponent.name.toUpperCase()}", 
                                      style: const TextStyle(
                                        color: Colors.white, 
                                        fontSize: 22.0, 
                                        fontWeight: FontWeight.w900,
                                      )
                                    ),
                                    const SizedBox(height: 8.0),
                                    Text(
                                      "Fecha del Evento: ${widget.manager.scheduledFight!.dateString}", 
                                      style: const TextStyle(color: accentColor, fontSize: 15.0, fontWeight: FontWeight.bold)
                                    ),
                                    const SizedBox(height: 15.0),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 8.0),
                                      decoration: BoxDecoration(
                                        color: isFightWeek ? Colors.redAccent.withOpacity(0.2) : Colors.white12,
                                        borderRadius: BorderRadius.circular(8.0),
                                      ),
                                      child: Text(
                                        isFightWeek ? "¡ES LA SEMANA DE PELEA!" : "Faltan $weeksToFight semanas para el combate", 
                                        style: TextStyle(
                                          color: isFightWeek ? Colors.redAccent : Colors.white70, 
                                          fontWeight: FontWeight.bold,
                                        )
                                      ),
                                    ),
                                  ],
                                )
                              )
                            else if (widget.manager.fightsLeftOnContract > 0 && widget.manager.currentOffer == null)
                               Container(
                                padding: const EdgeInsets.all(25.0), 
                                margin: const EdgeInsets.only(bottom: 25.0), 
                                decoration: BoxDecoration(
                                  color: cardColor, 
                                  borderRadius: BorderRadius.circular(16.0),
                                  border: Border.all(color: Colors.white12, width: 1.0),
                                ),
                                child: const Center(
                                  child: Column(
                                    children: [
                                      Icon(Icons.hourglass_empty, color: Colors.white38, size: 30.0),
                                      SizedBox(height: 10.0),
                                      Text(
                                        "Entrenando duro. Esperando la llamada de los promotores...", 
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.grey, 
                                          fontStyle: FontStyle.italic,
                                          fontSize: 14.0,
                                        )
                                      ),
                                    ],
                                  )
                                )
                              )
                            else if (widget.manager.fightsLeftOnContract <= 0 && widget.manager.currentLeagueOffer == null)
                              Container(
                                padding: const EdgeInsets.all(25.0), 
                                margin: const EdgeInsets.only(bottom: 25.0), 
                                decoration: BoxDecoration(
                                  color: cardColor, 
                                  borderRadius: BorderRadius.circular(16.0),
                                  border: Border.all(color: Colors.white12, width: 1.0),
                                ),
                                child: const Center(
                                  child: Column(
                                    children: [
                                      Icon(Icons.work_off, color: Colors.orangeAccent, size: 30.0),
                                      SizedBox(height: 10.0),
                                      Text(
                                        "Eres Agente Libre.\nVe a la pestaña de Negocios o espera ofertas de Ligas.", 
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.white70, 
                                          fontStyle: FontStyle.italic,
                                          fontSize: 14.0,
                                        )
                                      ),
                                    ],
                                  )
                                )
                              ),

                            // --- BOTÓN PRINCIPAL DE ACCIÓN (PESAJE / PELEA) ---
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isFightWeek ? Colors.redAccent[700] : Colors.grey[900], 
                                foregroundColor: Colors.white, 
                                padding: const EdgeInsets.symmetric(vertical: 22.0), 
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16.0),
                                  side: BorderSide(color: isFightWeek ? Colors.red : Colors.transparent, width: 2.0),
                                ),
                                elevation: isFightWeek ? 8.0 : 0.0,
                              ),
                              onPressed: isFightWeek ? _showWeighInDialog : null, 
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (isFightWeek) const Icon(Icons.monitor_weight, color: Colors.white, size: 24.0),
                                  if (isFightWeek) const SizedBox(width: 10.0),
                                  Text(
                                    isFightWeek ? "IR AL PESAJE OFICIAL" : "PESAJE BLOQUEADO (Aún no es fecha)", 
                                    style: TextStyle(
                                      fontSize: 16.0, 
                                      fontWeight: FontWeight.w900, 
                                      letterSpacing: isFightWeek ? 2.0 : 1.0,
                                      color: isFightWeek ? Colors.white : Colors.white38,
                                    )
                                  ),
                                ],
                              )
                            ),
                            const SizedBox(height: 30.0),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                
                // ========================================================================
                // TAB 1: STATS & HISTORIAL (Detalle Físico)
                // ========================================================================
                ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
                  children: [
                    panelPeleador, 
                    const SizedBox(height: 25.0),

                    Container(
                      padding: const EdgeInsets.all(25.0), 
                      decoration: BoxDecoration(
                        color: cardColor, 
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: Colors.white12, width: 1.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "HISTORIAL PROFESIONAL", 
                            style: TextStyle(
                              color: Colors.grey, 
                              fontSize: 13.0, 
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            )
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
                                    "Sin peleas registradas en tu palmarés.", 
                                    style: TextStyle(color: Colors.white54, fontStyle: FontStyle.italic)
                                  ),
                                ),
                              )
                            : ListView.separated(
                                shrinkWrap: true, 
                                physics: const NeverScrollableScrollPhysics(), 
                                itemCount: f.history.length,
                                separatorBuilder: (context, index) => const Divider(color: Colors.white12, height: 1.0),
                                itemBuilder: (context, index) {
                                  var record = f.history[index];
                                  Color resColor = record.result == "W" ? Colors.green : (record.result == "L" ? Colors.red : Colors.grey);
                                  
                                  return ListTile(
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 8.0),
                                    leading: CircleAvatar(
                                      radius: 22.0,
                                      backgroundColor: resColor.withOpacity(0.2), 
                                      child: Text(
                                        record.result, 
                                        style: TextStyle(color: resColor, fontWeight: FontWeight.w900, fontSize: 18.0)
                                      )
                                    ),
                                    title: Text(
                                      "vs ${record.opponentName}", 
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16.0)
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: Text(
                                        "${record.leagueName} | ${record.method} (R${record.round})", 
                                        style: const TextStyle(color: Colors.white70, fontSize: 13.0)
                                      ),
                                    ),
                                  );
                                }
                              ),
                          
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 25.0),
                            child: Divider(color: Colors.white24, height: 1.0, thickness: 1.0),
                          ),
                          
                          const Text(
                            "ATRIBUTOS DE COMBATE (Límites)", 
                            style: TextStyle(
                              color: Colors.grey, 
                              fontSize: 13.0, 
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            )
                          ),
                          const SizedBox(height: 15.0),
                          
                          _buildDetailedStat("Striking (Golpeo)", f.striking, 100, Colors.redAccent),
                          _buildDetailedStat("Grappling (Lucha)", f.grappling, 100, Colors.blueAccent),
                          _buildDetailedStat("Sumisiones (BJJ)", f.submissions, 100, Colors.purpleAccent),
                          _buildDetailedStat("Defensa de Derribo", f.takedownDefense, 100, Colors.orangeAccent),
                          
                          const SizedBox(height: 10.0),
                          const Text("Nota: El Poder, Cardio y Barbilla pueden reducirse de forma permanente por recibir daños severos (KOs).", style: TextStyle(color: Colors.white38, fontSize: 11.0, fontStyle: FontStyle.italic)),
                          const SizedBox(height: 10.0),

                          _buildDetailedStat("Poder de KO", f.power, f.maxPower, Colors.red),
                          _buildDetailedStat("Cardio (Estamina)", f.cardio, f.maxCardio, Colors.greenAccent),
                          _buildDetailedStat("Barbilla (Encaje)", f.chin, f.maxChin, Colors.tealAccent),
                        ]
                      )
                    ),
                    const SizedBox(height: 40.0),
                  ],
                ),
                
                // ========================================================================
                // TAB 2: GYM Y ENTRENAMIENTOS
                // ========================================================================
                ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(25.0), 
                      decoration: BoxDecoration(
                        color: cardColor, 
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: Colors.white12, width: 1.0),
                      ),
                      child: widget.manager.injuredWeeks > 0 
                      
                      // --- ESTADO: ENFERMERÍA (LESIONADO) ---
                      ? Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20.0),
                              decoration: BoxDecoration(
                                color: Colors.redAccent.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.local_hospital, color: Colors.redAccent, size: 70.0),
                            ),
                            const SizedBox(height: 25.0),
                            const Text(
                              "¡BAJA MÉDICA OBLIGATORIA!", 
                              style: TextStyle(
                                color: Colors.white, 
                                fontSize: 20.0, 
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.2,
                              )
                            ),
                            const SizedBox(height: 15.0),
                            Text(
                              "Los médicos te han prohibido entrenar.\nTe quedan ${widget.manager.injuredWeeks} semanas de recuperación.", 
                              textAlign: TextAlign.center, 
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 15.0,
                                height: 1.5,
                              )
                            ),
                            const SizedBox(height: 35.0),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange[800], 
                                foregroundColor: Colors.white, 
                                padding: const EdgeInsets.symmetric(vertical: 18.0), 
                                minimumSize: const Size(double.infinity, 55.0),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                              ),
                              onPressed: _restInjury, 
                              child: const Text(
                                "DESCANSAR 1 SEMANA", 
                                style: TextStyle(
                                  fontWeight: FontWeight.w900, 
                                  fontSize: 16.0,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                          ],
                        )
                        
                      // --- ESTADO: GIMNASIO OPERATIVO ---
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "GIMNASIO AFILIADO", 
                              style: TextStyle(
                                color: Colors.grey, 
                                fontSize: 12.0, 
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                              )
                            ),
                            const SizedBox(height: 12.0),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 4.0), 
                              decoration: BoxDecoration(
                                color: bgColor, 
                                borderRadius: BorderRadius.circular(12.0), 
                                border: Border.all(color: Colors.white24, width: 1.0),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<Gym>(
                                  isExpanded: true, 
                                  value: widget.manager.currentGym, 
                                  dropdownColor: bgColor,
                                  icon: const Icon(Icons.arrow_drop_down, color: accentColor),
                                  items: availableGyms.map((Gym gym) { 
                                    return DropdownMenuItem<Gym>(
                                      value: gym, 
                                      child: Text(
                                        "${gym.name} (\$${gym.monthlyCost}/mes)", 
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                                      )
                                    ); 
                                  }).toList(),
                                  onChanged: (Gym? newGym) { setState(() { widget.manager.currentGym = newGym; }); },
                                ),
                              ),
                            ),
                            
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 25.0),
                              child: Divider(color: Colors.white24, height: 1.0),
                            ),
                            
                            // BOTÓN DE DESCANSO (SISTEMA DE FATIGA)
                            const Text(
                              "RECUPERACIÓN ACTIVA", 
                              style: TextStyle(
                                color: Colors.lightBlueAccent, 
                                fontSize: 12.0, 
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                              )
                            ),
                            const SizedBox(height: 12.0),
                            Text(
                              "Fatiga actual: ${widget.manager.fatigue.toInt()}%. Si entrenas muy cansado, el riesgo de lesión se multiplica.",
                              style: const TextStyle(color: Colors.white54, fontSize: 13.0),
                            ),
                            const SizedBox(height: 15.0),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.lightBlue[800]?.withOpacity(0.3), 
                                foregroundColor: Colors.lightBlueAccent, 
                                padding: const EdgeInsets.symmetric(vertical: 16.0), 
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.0),
                                  side: const BorderSide(color: Colors.lightBlueAccent, width: 1.0),
                                ), 
                                minimumSize: const Size(double.infinity, 50.0),
                              ),
                              onPressed: _restFatigue, 
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.bed, size: 20.0),
                                  SizedBox(width: 10.0),
                                  Text(
                                    "TOMARSE LA SEMANA LIBRE (-40% Fatiga)", 
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0),
                                  ),
                                ],
                              ),
                            ),

                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 25.0),
                              child: Divider(color: Colors.white24, height: 1.0),
                            ),
                            
                            // ENTRENAMIENTO ESPECÍFICO Y CAMPAMENTOS
                            const Text(
                              "RUTINA DE ENTRENAMIENTO", 
                              style: TextStyle(
                                color: Colors.grey, 
                                fontSize: 12.0, 
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                              )
                            ),
                            const SizedBox(height: 12.0),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 4.0), 
                              decoration: BoxDecoration(
                                color: bgColor, 
                                borderRadius: BorderRadius.circular(12.0), 
                                border: Border.all(color: Colors.white24, width: 1.0),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  isExpanded: true, 
                                  value: _selectedTrainingFocus, 
                                  dropdownColor: bgColor,
                                  icon: const Icon(Icons.sports_martial_arts, color: Colors.white54),
                                  items: trainingOptions.entries.map((entry) { 
                                    return DropdownMenuItem<String>(
                                      value: entry.key, 
                                      child: Text(
                                        entry.value, 
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                                      )
                                    ); 
                                  }).toList(),
                                  onChanged: (String? newVal) { setState(() { _selectedTrainingFocus = newVal!; }); },
                                ),
                              ),
                            ),
                            const SizedBox(height: 15.0),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white12, 
                                foregroundColor: Colors.white, 
                                padding: const EdgeInsets.symmetric(vertical: 18.0), 
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)), 
                                minimumSize: const Size(double.infinity, 50.0),
                              ),
                              onPressed: _doTraining, 
                              child: const Text(
                                "ENTRENAR ESE ATRIBUTO (Avanza 1 Semana)", 
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0),
                              ),
                            ),

                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 25.0),
                              child: Divider(color: Colors.white24, height: 1.0),
                            ),

                            if (widget.manager.scheduledFight != null && weeksToFight > 0) ...[
                              const Text(
                                "CAMPAMENTO DE PELEA (TRAINING CAMP)", 
                                style: TextStyle(
                                  color: Colors.indigoAccent, 
                                  fontSize: 12.0, 
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.5,
                                )
                              ),
                              const SizedBox(height: 12.0),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text("Semanas de Campamento:", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 15.0),
                                    decoration: BoxDecoration(
                                      color: bgColor,
                                      borderRadius: BorderRadius.circular(8.0),
                                      border: Border.all(color: Colors.indigoAccent, width: 1.0),
                                    ),
                                    child: DropdownButton<int>(
                                      dropdownColor: bgColor,
                                      underline: const SizedBox(),
                                      icon: const Icon(Icons.arrow_drop_down, color: Colors.indigoAccent),
                                      value: _selectedCampWeeks > weeksToFight ? weeksToFight : _selectedCampWeeks,
                                      items: List.generate(weeksToFight, (i) => i + 1).map((int val) { 
                                        return DropdownMenuItem<int>(
                                          value: val, 
                                          child: Text("$val Semanas", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
                                        ); 
                                      }).toList(),
                                      onChanged: (int? val) { setState(() { _selectedCampWeeks = val!; }); },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20.0),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.indigo[600], 
                                  foregroundColor: Colors.white, 
                                  padding: const EdgeInsets.symmetric(vertical: 18.0), 
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)), 
                                  minimumSize: const Size(double.infinity, 50.0),
                                  elevation: 5.0,
                                ),
                                onPressed: _doCamp, 
                                child: Text(
                                  "INICIAR CAMPAMENTO INTENSIVO ($_selectedCampWeeks Semanas)", 
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900, 
                                    letterSpacing: 1.0,
                                  )
                                ),
                              ),
                            ] else if (isFightWeek) ...[
                              Container(
                                padding: const EdgeInsets.all(20.0),
                                decoration: BoxDecoration(
                                  color: Colors.red[900]?.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(12.0),
                                  border: Border.all(color: Colors.redAccent, width: 1.0),
                                ),
                                child: const Center(
                                  child: Text(
                                    "¡ES LA SEMANA DE LA PELEA!\nVe a la pestaña de Inicio para afrontar la báscula.", 
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white, 
                                      fontWeight: FontWeight.bold,
                                      height: 1.5,
                                    )
                                  )
                                ),
                              ),
                            ] else ...[
                              Container(
                                padding: const EdgeInsets.all(20.0),
                                decoration: BoxDecoration(
                                  color: Colors.white12,
                                  borderRadius: BorderRadius.circular(12.0),
                                ),
                                child: const Center(
                                  child: Text(
                                    "No hay peleas agendadas en el calendario para hacer un Campamento Intensivo.", 
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.white54, fontStyle: FontStyle.italic),
                                  )
                                ),
                              ),
                            ]
                          ],
                        )
                    )
                  ],
                ),
                
                // ========================================================================
                // TAB 3: NEGOCIOS (Contratos, Esquina, Cirugías)
                // ========================================================================
                ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(25.0), 
                      decoration: BoxDecoration(
                        color: cardColor, 
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: Colors.white12, width: 1.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start, 
                        children: [
                          const Text(
                            "REPRESENTANTE LEGAL Y LIGA", 
                            style: TextStyle(
                              color: Colors.grey, 
                              fontSize: 12.0, 
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            )
                          ),
                          const SizedBox(height: 15.0),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 4.0),
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(12.0),
                              border: Border.all(color: Colors.white24, width: 1.0),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<Agent>(
                                isExpanded: true, 
                                value: widget.manager.currentAgent, 
                                dropdownColor: bgColor,
                                icon: const Icon(Icons.business_center, color: Colors.white54),
                                items: availableAgents.map((Agent a) => DropdownMenuItem<Agent>(
                                  value: a, 
                                  child: Text(
                                    "${a.name} (Cobra el ${a.feePercentage}%)", 
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                                  )
                                )).toList(),
                                onChanged: (Agent? val) { setState(() { widget.manager.currentAgent = val!; }); },
                              ),
                            ),
                          ),
                          const SizedBox(height: 20.0),
                          Container(
                            padding: const EdgeInsets.all(15.0),
                            decoration: BoxDecoration(
                              color: Colors.black26,
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text("Contrato Actual:", style: TextStyle(color: Colors.grey, fontSize: 12.0)),
                                      const SizedBox(height: 4.0),
                                      Text(
                                        widget.manager.currentLeague?.name ?? "AGENTE LIBRE (Desempleado)", 
                                        style: TextStyle(
                                          color: widget.manager.currentLeague != null ? Colors.white : Colors.orangeAccent, 
                                          fontWeight: FontWeight.w900,
                                          fontSize: 16.0,
                                        )
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuButton<League>(
                                  icon: const Icon(Icons.handshake, color: accentColor, size: 30.0), 
                                  tooltip: "Negociar con Promotoras",
                                  color: const Color(0xFF2C2C2C),
                                  onSelected: (l) {
                                    setState(() {
                                      String res = widget.manager.signWithLeague(l);
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res)));
                                    });
                                  },
                                  itemBuilder: (context) => availableLeagues.map((l) => PopupMenuItem(
                                    value: l, 
                                    child: Text(
                                      "${l.acronym} (Exige: ${l.minReputation} de Reputación)",
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    )
                                  )).toList(),
                                ),
                              ],
                            ),
                          )
                        ]
                      )
                    ),
                    const SizedBox(height: 20.0),

                    // PATROCINADORES Y ESQUINA (NUEVO)
                    Container(
                      padding: const EdgeInsets.all(25.0), 
                      decoration: BoxDecoration(
                        color: cardColor, 
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: Colors.white12, width: 1.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start, 
                        children: [
                          const Text(
                            "PATROCINADORES OFICIALES", 
                            style: TextStyle(
                              color: Colors.grey, 
                              fontSize: 12.0, 
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            )
                          ),
                          const SizedBox(height: 15.0),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 4.0),
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(12.0),
                              border: Border.all(color: Colors.white24, width: 1.0),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<Sponsor>(
                                isExpanded: true, 
                                value: widget.manager.currentSponsor, 
                                dropdownColor: bgColor,
                                icon: const Icon(Icons.attach_money, color: Colors.greenAccent),
                                items: availableSponsors.map((Sponsor s) => DropdownMenuItem<Sponsor>(
                                  value: s, 
                                  child: Text(
                                    "${s.name} (+\$${s.monthlyIncome}/mes)", 
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: (f.reputation + widget.manager.currentAgent.reputationBonus) >= s.minReputation ? Colors.white : Colors.red[300],
                                    )
                                  )
                                )).toList(),
                                onChanged: (Sponsor? val) { 
                                  if ((f.reputation + widget.manager.currentAgent.reputationBonus) >= val!.minReputation) {
                                    setState(() { widget.manager.currentSponsor = val; }); 
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("No tienes suficiente Atractivo Comercial para firmar con esta marca."), 
                                        backgroundColor: Colors.red,
                                      )
                                    );
                                  }
                                },
                              ),
                            ),
                          ),
                          
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20.0),
                            child: Divider(color: Colors.white24, height: 1.0),
                          ),

                          const Text(
                            "EQUIPO DE ESQUINA (CÓRNERS)", 
                            style: TextStyle(
                              color: Colors.grey, 
                              fontSize: 12.0, 
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            )
                          ),
                          const SizedBox(height: 15.0),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 4.0),
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(12.0),
                              border: Border.all(color: Colors.white24, width: 1.0),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<Cornerman>(
                                isExpanded: true, 
                                value: widget.manager.currentCorner, 
                                dropdownColor: bgColor,
                                icon: const Icon(Icons.group, color: Colors.blueAccent),
                                items: availableCorners.map((Cornerman c) => DropdownMenuItem<Cornerman>(
                                  value: c, 
                                  child: Text(
                                    "${c.name} (-\$${c.costPerFight} por pelea)", 
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                                  )
                                )).toList(),
                                onChanged: (Cornerman? val) { 
                                  setState(() { widget.manager.currentCorner = val!; }); 
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 8.0),
                          Text(
                            "Tu esquina te curará vida y estamina entre los rounds durante la pelea.", 
                            style: TextStyle(color: Colors.grey[500], fontSize: 12.0, fontStyle: FontStyle.italic),
                          ),
                        ]
                      )
                    ),
                    const SizedBox(height: 25.0),
                    
                    // TIENDA Y CIRUGÍAS
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.0),
                      child: Text(
                        "INVERSIONES Y CIRUGÍAS CLÍNICAS", 
                        style: TextStyle(
                          color: Colors.white, 
                          fontWeight: FontWeight.w900, 
                          fontSize: 15.0,
                          letterSpacing: 1.5,
                        )
                      ),
                    ),
                    const SizedBox(height: 15.0),
                    ...availableShopItems.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Card(
                        color: cardColor,
                        elevation: 4.0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.0),
                          side: const BorderSide(color: Colors.white12, width: 1.0),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: ListTile(
                            title: Text(
                              item.name, 
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15.0)
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6.0),
                              child: Text(
                                item.description, 
                                style: const TextStyle(
                                  color: Colors.grey, 
                                  fontSize: 13.0,
                                )
                              ),
                            ),
                            trailing: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green[700],
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
                                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                              ),
                              onPressed: () => _buyItem(item),
                              child: Text(
                                "\$${item.price}", 
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
                              ),
                            ),
                          ),
                        ),
                      ),
                    )).toList(),
                    const SizedBox(height: 40.0),
                  ],
                ),
                
                // ========================================================================
                // TAB 4: RANKING MUNDIAL Y LIGAS
                // ========================================================================
                ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(25.0), 
                      decoration: BoxDecoration(
                        color: cardColor, 
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: Colors.white12, width: 1.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "RANKING TOP 15 MUNDIAL", 
                                style: TextStyle(
                                  color: Colors.amber[400], 
                                  fontSize: 14.0, 
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.5,
                                )
                              ),
                              const Icon(Icons.emoji_events, color: Colors.amber, size: 24.0),
                            ],
                          ),
                          const SizedBox(height: 5.0),
                          Text(
                            "División: ${f.weightClass}",
                            style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 15.0),
                            child: Divider(color: Colors.white24, height: 1.0, thickness: 1.0),
                          ),
                          ..._buildRankingList(f),
                        ]
                      )
                    ),
                    const SizedBox(height: 40.0),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 10.0,
              offset: const Offset(0, -2),
            )
          ]
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: cardColor,
          elevation: 0.0,
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Padding(padding: EdgeInsets.only(bottom: 4.0), child: Icon(Icons.home)), 
              label: 'Inicio'
            ),
            BottomNavigationBarItem(
              icon: Padding(padding: EdgeInsets.only(bottom: 4.0), child: Icon(Icons.history)), 
              label: 'Historial'
            ),
            BottomNavigationBarItem(
              icon: Padding(padding: EdgeInsets.only(bottom: 4.0), child: Icon(Icons.fitness_center)), 
              label: 'Gym'
            ),
            BottomNavigationBarItem(
              icon: Padding(padding: EdgeInsets.only(bottom: 4.0), child: Icon(Icons.business_center)), 
              label: 'Negocios'
            ),
            BottomNavigationBarItem(
              icon: Padding(padding: EdgeInsets.only(bottom: 4.0), child: Icon(Icons.emoji_events)), 
              label: 'Ranking'
            ),
          ],
          currentIndex: _selectedIndex, 
          selectedItemColor: accentColor, 
          unselectedItemColor: Colors.grey[600], 
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.0),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontSize: 11.0),
          onTap: _onItemTapped,
        ),
      ),
    );
  }
}