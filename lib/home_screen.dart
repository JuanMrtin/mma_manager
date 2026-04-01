import 'package:flutter/material.dart';
import 'manager.dart';
import 'fighter.dart';
import 'gym.dart';
import 'league.dart';
import 'agent.dart'; // Importamos los agentes
import 'main.dart'; 
import 'fight_engine.dart'; 
import 'fighter_database.dart'; 
import 'dart:math';

class HomeScreen extends StatefulWidget {
  final Manager manager;

  const HomeScreen({super.key, required this.manager});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late List<Fighter> globalFighters;

  @override
  void initState() {
    super.initState();
    if (widget.manager.currentGym == null) {
      widget.manager.currentGym = availableGyms.last; 
    }
    globalFighters = generateDatabase(); 
  }

  void _goToFight() {
    if (widget.manager.fightsLeftOnContract <= 0 || widget.manager.currentLeague == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("ERES AGENTE LIBRE. Firma un contrato con una liga antes de pelear."), 
          backgroundColor: Colors.redAccent
        )
      );
      return;
    }

    List<Fighter> sameWeightFighters = globalFighters.where((f) => f.weightClass == widget.manager.currentFighter.weightClass).toList();
    
    Fighter opponent;
    if (sameWeightFighters.isEmpty) {
      opponent = Fighter(
        name: "Peleador Local", 
        nickname: "Rookie", 
        age: 22, 
        weightClass: widget.manager.currentFighter.weightClass, 
        striking: 65, grappling: 65, submissions: 60, takedownDefense: 65, power: 65, cardio: 70, chin: 75, discipline: 80, injuryProneness: 80, fightIq: 70, charisma: 50
      );
    } else {
      opponent = sameWeightFighters[Random().nextInt(sameWeightFighters.length)];
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FightScreen(
          playerFighter: widget.manager.currentFighter, 
          opponentFighter: opponent
        ),
      ),
    ).then((resultEngine) {
      if (resultEngine != null && resultEngine is FightEngine && resultEngine.isFinished) {
        setState(() {
          widget.manager.advanceMonth();
          
          // --- NUEVO: CÁLCULO DE LA BOLSA Y EL CORTE DEL AGENTE ---
          int basePurse = widget.manager.currentLeague!.basePurse;
          int agentFee = (basePurse * widget.manager.currentAgent.feePercentage) ~/ 100;
          int finalPurse = basePurse - agentFee;
          
          widget.manager.money += finalPurse; 
          widget.manager.fightsLeftOnContract -= 1; 
          
          Fighter f = widget.manager.currentFighter;
          
          if (resultEngine.winMethod == "DRAW") {
            f.draws++;
            f.winStreak = 0; 
          } else if (resultEngine.fightWinner?.name == f.name) {
            f.wins++;
            f.winStreak++; 
            if (resultEngine.winMethod == "KO") f.kos++;
            if (resultEngine.winMethod == "SUB") f.subs++;
          } else {
            f.losses++;
            f.winStreak = 0; 
          }
          
          // Mostramos un mensaje detallado con el desglose del dinero
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Bolsa cobrada: \$${basePurse}\nComisión Agente: -\$${agentFee}\nIngreso Neto: \$${finalPurse}"), 
              backgroundColor: Colors.green, 
              duration: const Duration(seconds: 4)
            )
          );

          if (widget.manager.fightsLeftOnContract == 0) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("¡Tu contrato ha expirado! Vuelves a ser Agente Libre."), 
                backgroundColor: Colors.orange, 
                duration: Duration(seconds: 4)
              )
            );
          }
        });
      }
    });
  }

  void _doTrainingCamp() {
    setState(() {
      String resultMessage = widget.manager.conductTrainingCamp();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(resultMessage, style: const TextStyle(color: Colors.white)), 
          backgroundColor: resultMessage.contains("DESASTRE") ? Colors.redAccent : Colors.teal, 
          behavior: SnackBarBehavior.floating
        )
      );
    });
  }

  void _tryChangeLeague(League newLeague) {
    setState(() {
      String result = widget.manager.signWithLeague(newLeague);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result), 
          backgroundColor: result.contains("Rechazado") ? Colors.redAccent : Colors.green, 
          behavior: SnackBarBehavior.floating
        )
      );
    });
  }

  void _showLeagueTiers() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.8, 
          minChildSize: 0.5, 
          maxChildSize: 0.95, 
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16.0), 
                  child: Text(
                    "RANKING OFICIAL DE LIGAS", 
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.5)
                  )
                ),
                const Divider(color: Colors.white24),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: availableLeagues.length,
                    itemBuilder: (context, index) {
                      League league = availableLeagues[availableLeagues.length - 1 - index];
                      String tierText = "Tier Desconocido";
                      Color tierColor = Colors.grey;

                      if (league.prestige >= 100) { tierText = "TIER 5 - LA CIMA"; tierColor = Colors.amber; }
                      else if (league.prestige >= 75) { tierText = "TIER 4 - ÉLITE"; tierColor = Colors.purpleAccent; }
                      else if (league.prestige >= 50) { tierText = "TIER 3 - INTERNACIONAL"; tierColor = Colors.blueAccent; }
                      else if (league.prestige >= 25) { tierText = "TIER 2 - DESARROLLO"; tierColor = Colors.greenAccent; }
                      else { tierText = "TIER 1 - REGIONAL"; tierColor = Colors.white54; }

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: tierColor.withOpacity(0.2), 
                          child: Text(league.acronym, style: TextStyle(color: tierColor, fontSize: 12, fontWeight: FontWeight.bold))
                        ),
                        title: Text(
                          "${league.name} (${league.region})", 
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
                        ),
                        subtitle: Text(
                          "$tierText | Prestigio: ${league.prestige}", 
                          style: TextStyle(color: Colors.grey[400], fontSize: 12)
                        ),
                        trailing: Text(
                          "\$${league.basePurse}", 
                          style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    Fighter f = widget.manager.currentFighter;
    const Color bgColor = Color(0xFF121212);
    const Color cardColor = Color(0xFF1E1E1E);
    const Color accentColor = Color(0xFFD4AF37); 

    String leagueName = widget.manager.currentLeague?.name ?? "AGENTE LIBRE";
    String purseText = widget.manager.currentLeague != null ? "\$${widget.manager.currentLeague!.basePurse}" : "\$0";
    String contractStatus = widget.manager.fightsLeftOnContract > 0 ? "${widget.manager.fightsLeftOnContract} Peleas Restantes" : "Sin contrato activo";
    Color contractColor = widget.manager.fightsLeftOnContract > 0 ? Colors.greenAccent : Colors.redAccent;
    
    int totalReputation = f.reputation + widget.manager.currentAgent.reputationBonus;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text('CENTRO DE MANDO', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.5, fontSize: 18)),
        backgroundColor: Colors.transparent, 
        elevation: 0, 
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.leaderboard, color: accentColor), 
            tooltip: 'Ver Ranking de Ligas', 
            onPressed: _showLeagueTiers
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- HEADER DE DINERO Y FECHA ---
            Container(
              padding: const EdgeInsets.all(20), 
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start, 
                    children: [
                      const Text("SALDO DISPONIBLE", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)), 
                      const SizedBox(height: 5), 
                      Text("\$${widget.manager.money}", style: const TextStyle(fontSize: 24, color: Colors.greenAccent, fontWeight: FontWeight.bold))
                    ]
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end, 
                    children: [
                      const Text("FECHA", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)), 
                      const SizedBox(height: 5), 
                      Text(widget.manager.currentDate, style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w600))
                    ]
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // --- TARJETA DEL PELEADOR ---
            Container(
              padding: const EdgeInsets.all(20), 
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start, 
                        children: [
                          Text(f.name.toUpperCase(), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)), 
                          Text('"${f.nickname}"', style: const TextStyle(fontSize: 16, color: accentColor, fontStyle: FontStyle.italic)), 
                          Text(f.weightClass, style: const TextStyle(color: Colors.grey, fontSize: 12))
                        ]
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), 
                        decoration: BoxDecoration(color: Colors.grey[850], borderRadius: BorderRadius.circular(20)), 
                        child: Text(f.recordString, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))
                      )
                    ],
                  ),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 15), child: Divider(color: Colors.white24, height: 1)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatColumn("STR", f.striking), 
                      _buildStatColumn("GRP", f.grappling), 
                      _buildStatColumn("CAR", f.cardio), 
                      _buildStatColumn("REP", totalReputation), // Mostramos la rep total (base + agente)
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),

            // --- PANEL DE REPRESENTANTE (NUEVO) ---
            Container(
              padding: const EdgeInsets.all(20), 
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("REPRESENTANTE LEGAL", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15), 
                    decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white12)),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<Agent>(
                        isExpanded: true, 
                        value: widget.manager.currentAgent, 
                        dropdownColor: bgColor, 
                        icon: const Icon(Icons.arrow_drop_down, color: Colors.white54),
                        items: availableAgents.map((Agent agent) { 
                          return DropdownMenuItem<Agent>(
                            value: agent, 
                            child: Text("${agent.name} (${agent.feePercentage}% Comisión)", style: const TextStyle(color: Colors.white))
                          ); 
                        }).toList(),
                        onChanged: (Agent? newAgent) { 
                          setState(() { widget.manager.currentAgent = newAgent!; }); 
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.manager.currentAgent.description, 
                    style: const TextStyle(color: Colors.grey, fontSize: 12, fontStyle: FontStyle.italic)
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "Bonus de Reputación comercial: +${widget.manager.currentAgent.reputationBonus}", 
                    style: const TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold)
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // --- PANEL DE CONTRATOS ---
            Container(
              padding: const EdgeInsets.all(20), 
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: contractColor, width: 1)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween, 
                    children: [
                      Text(contractStatus, style: TextStyle(color: contractColor, fontSize: 12, fontWeight: FontWeight.bold)), 
                      Text("Bolsa base: $purseText", style: const TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold))
                    ]
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(leagueName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                      PopupMenuButton<League>(
                        icon: const Icon(Icons.handshake, color: accentColor), 
                        tooltip: "Negociar Contrato", 
                        color: Colors.grey[900],
                        onSelected: _tryChangeLeague,
                        itemBuilder: (context) => availableLeagues.map((l) => PopupMenuItem(
                          value: l, 
                          child: Text("${l.acronym} (Req: ${l.minReputation} Rep)")
                        )).toList(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // --- PANEL DE ENTRENAMIENTO ---
            Container(
              padding: const EdgeInsets.all(20), 
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("ENTRENAMIENTO", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15), 
                    decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white12)),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<Gym>(
                        isExpanded: true, 
                        value: widget.manager.currentGym, 
                        dropdownColor: bgColor, 
                        icon: const Icon(Icons.arrow_drop_down, color: Colors.white54),
                        items: availableGyms.map((Gym gym) { 
                          return DropdownMenuItem<Gym>(
                            value: gym, 
                            child: Text("${gym.name} (\$${gym.monthlyCost})", style: const TextStyle(color: Colors.white))
                          ); 
                        }).toList(),
                        onChanged: (Gym? newGym) { 
                          setState(() { widget.manager.currentGym = newGym; }); 
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white12, 
                      foregroundColor: Colors.white, 
                      padding: const EdgeInsets.symmetric(vertical: 15), 
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), 
                      minimumSize: const Size(double.infinity, 50)
                    ),
                    onPressed: _doTrainingCamp, 
                    child: const Text("INICIAR CAMPAMENTO", style: TextStyle(letterSpacing: 1.2, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // --- BOTÓN DE IR A PELEAR ---
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.manager.fightsLeftOnContract > 0 ? accentColor : Colors.grey, 
                foregroundColor: Colors.black, 
                padding: const EdgeInsets.symmetric(vertical: 20), 
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), 
                elevation: 5
              ),
              onPressed: _goToFight, 
              child: Text(
                widget.manager.fightsLeftOnContract > 0 ? "IR AL PESAJE" : "BLOQUEADO (AGENTE LIBRE)", 
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 2.0)
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // Widget para organizar las stats
  Widget _buildStatColumn(String label, int value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)), 
        const SizedBox(height: 4), 
        Text("$value", style: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.w900))
      ]
    );
  }
}