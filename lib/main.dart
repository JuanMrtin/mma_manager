import 'package:flutter/material.dart';
import 'fighter.dart';
import 'fight_engine.dart';
import 'manager.dart';
import 'home_screen.dart';
import 'fighter_database.dart'; 

void main() {
  runApp(const MMAManagerApp());
}

class MMAManagerApp extends StatelessWidget {
  const MMAManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MMA Manager',
      theme: ThemeData.dark(),
      home: const CharacterCreationScreen(), 
    );
  }
}

// --- PANTALLA: Creación de Personaje ---
class CharacterCreationScreen extends StatefulWidget {
  const CharacterCreationScreen({super.key});

  @override
  State<CharacterCreationScreen> createState() => _CharacterCreationScreenState();
}

class _CharacterCreationScreenState extends State<CharacterCreationScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _nicknameController = TextEditingController();
  String _selectedWeightClass = weightClasses[3]; 

  void _startCareer() {
    if (_nameController.text.isEmpty) return;

    Fighter myFighter = Fighter(
      name: _nameController.text,
      nickname: _nicknameController.text,
      age: 20, 
      weightClass: _selectedWeightClass,
      striking: 65,
      grappling: 60,
      submissions: 55,
      takedownDefense: 65,
      power: 65,
      cardio: 70,
      chin: 75,
      discipline: 85,
      injuryProneness: 80,
      fightIq: 70,
      charisma: 70,
    );

    Manager myManager = Manager(
      name: "Tú (Mánager)",
      currentFighter: myFighter,
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => HomeScreen(manager: myManager)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(title: const Text("CREA TU LEYENDA", style: TextStyle(fontWeight: FontWeight.bold)), backgroundColor: Colors.black),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text("Nombre del Peleador:", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            TextField(controller: _nameController, decoration: const InputDecoration(hintText: "Ej: Juan Pérez", filled: true, fillColor: Color(0xFF1E1E1E))),
            const SizedBox(height: 20),
            
            const Text("Apodo:", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            TextField(controller: _nicknameController, decoration: const InputDecoration(hintText: "Ej: El Destructor", filled: true, fillColor: Color(0xFF1E1E1E))),
            const SizedBox(height: 20),

            const Text("Categoría de Peso:", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              color: const Color(0xFF1E1E1E),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedWeightClass,
                  dropdownColor: const Color(0xFF1E1E1E),
                  isExpanded: true,
                  items: weightClasses.map((String wc) => DropdownMenuItem(value: wc, child: Text(wc))).toList(),
                  onChanged: (val) => setState(() => _selectedWeightClass = val!),
                ),
              ),
            ),
            
            const Spacer(),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), padding: const EdgeInsets.symmetric(vertical: 20)),
              onPressed: _startCareer,
              child: const Text("EMPEZAR MODO CARRERA", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
            )
          ],
        ),
      ),
    );
  }
}

// --- PANTALLA DE PELEA MEJORADA AL ESTILO PPV ---
class FightScreen extends StatefulWidget {
  final Fighter playerFighter; 
  final Fighter opponentFighter; 

  const FightScreen({super.key, required this.playerFighter, required this.opponentFighter});

  @override
  State<FightScreen> createState() => _FightScreenState();
}

class _FightScreenState extends State<FightScreen> {
  late FightEngine engine;
  List<Map<String, dynamic>> playByPlay = [];
  Tactic playerTactic = Tactic.balanced;
  Tactic opponentTactic = Tactic.balanced;

  @override
  void initState() {
    super.initState();
    widget.playerFighter.resetFightStatus();
    widget.opponentFighter.resetFightStatus();

    engine = FightEngine();
    playByPlay.add({
      "text": "¡El árbitro da la señal! Comienza el combate: ${widget.playerFighter.name} vs ${widget.opponentFighter.name}.",
      "isPlayerAction": true 
    });
  }

  void _nextMinute() {
    if (engine.isFinished) return;
    setState(() {
      String result = engine.playNextMinute(widget.playerFighter, playerTactic, widget.opponentFighter, opponentTactic);
      
      // Color dinámico según si menciona tu nombre
      bool isPlayerAction = result.contains(widget.playerFighter.name);
      
      playByPlay.insert(0, {
        "text": result,
        "isPlayerAction": isPlayerAction
      }); 
    });
  }

  Widget _buildFighterCard(Fighter f, bool isPlayer) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isPlayer ? Colors.blue[900]?.withOpacity(0.3) : Colors.red[900]?.withOpacity(0.3),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isPlayer ? Colors.blueAccent : Colors.redAccent, width: 1)
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(f.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.white), overflow: TextOverflow.ellipsis),
            Text('"${f.nickname}"', style: TextStyle(color: Colors.grey[400], fontStyle: FontStyle.italic, fontSize: 12)),
            const SizedBox(height: 10),
            
            // Barra de Salud
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("SALUD", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white70)),
                Text("${f.currentHeadHealth.toStringAsFixed(0)}%", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              ]
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: f.currentHeadHealth / 100, color: Colors.red, backgroundColor: Colors.white12, minHeight: 8),
            ),
            const SizedBox(height: 10),
            
            // Barra de Estamina
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("CARDIO", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white70)),
                Text("${f.currentStamina.toStringAsFixed(0)}%", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
              ]
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: f.currentStamina / 100, color: Colors.cyan, backgroundColor: Colors.white12, minHeight: 8),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('TRANSMISIÓN EN VIVO', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Color(0xFFD4AF37))),
        backgroundColor: Colors.black,
        centerTitle: true,
        elevation: 5,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context, engine)),
      ),
      body: Column(
        children: [
          // MARCADOR DE TIEMPO
          Container(
            width: double.infinity,
            color: Colors.black87,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                Text(
                  engine.isFinished ? "COMBATE FINALIZADO" : "ROUND ${engine.currentRound} / ${engine.maxRounds}", 
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)
                ),
                if (!engine.isFinished)
                  Text("0${engine.currentMinute}:00", style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 24, fontFamily: "Courier")),
                if (engine.isFightOnGround)
                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(color: Colors.orange[800], borderRadius: BorderRadius.circular(10)),
                    child: const Text("PELEA EN EL SUELO", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  )
              ],
            ),
          ),
          
          // TALE OF THE TAPE
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black87, Color(0xFF121212)]),
            ),
            child: Row(
              children: [
                _buildFighterCard(widget.playerFighter, true),
                const SizedBox(width: 10),
                const Text("VS", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: Colors.white38, fontStyle: FontStyle.italic)),
                const SizedBox(width: 10),
                _buildFighterCard(widget.opponentFighter, false),
              ],
            ),
          ),
          
          // PLAY-BY-PLAY DE COMENTARISTAS
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white12)
              ),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: playByPlay.length,
                itemBuilder: (context, index) {
                  var item = playByPlay[index];
                  bool isLatest = index == 0;
                  
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.mic, size: 16, color: isLatest ? Colors.white : Colors.grey[700]),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item["text"], 
                            style: TextStyle(
                              fontSize: 15, 
                              color: isLatest 
                                ? (item["text"].contains("KO") || item["text"].contains("TAPEAAAA") ? Colors.redAccent : Colors.white) 
                                : Colors.grey[500], 
                              fontWeight: isLatest ? FontWeight.bold : FontWeight.normal
                            )
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          
          // PANEL DE CONTROL DEL MANAGER
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.black,
              border: Border(top: BorderSide(color: Color(0xFFD4AF37), width: 2))
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("TU INSTRUCCIÓN:", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(color: Colors.grey[900], borderRadius: BorderRadius.circular(8)),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<Tactic>(
                          value: playerTactic,
                          dropdownColor: Colors.grey[850],
                          icon: const Icon(Icons.arrow_drop_down, color: Color(0xFFD4AF37)),
                          items: const [
                            DropdownMenuItem(value: Tactic.balanced, child: Text("Equilibrada (Boxeo y Lucha)", style: TextStyle(color: Colors.white, fontSize: 14))),
                            DropdownMenuItem(value: Tactic.seekKnockout, child: Text("Presionar (Buscar el KO)", style: TextStyle(color: Colors.redAccent, fontSize: 14))),
                            DropdownMenuItem(value: Tactic.takedownHeavy, child: Text("Derribar (Control en Suelo)", style: TextStyle(color: Colors.blueAccent, fontSize: 14))),
                            DropdownMenuItem(value: Tactic.keepDistance, child: Text("Puntuar (Mantener Distancia)", style: TextStyle(color: Colors.greenAccent, fontSize: 14))),
                          ],
                          onChanged: engine.isFinished ? null : (Tactic? newValue) {
                            setState(() { if (newValue != null) playerTactic = newValue; });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18), 
                      backgroundColor: engine.isFinished ? Colors.green[800] : const Color(0xFFD4AF37),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                    ),
                    onPressed: engine.isFinished ? () => Navigator.pop(context, engine) : _nextMinute,
                    child: Text(
                      engine.isFinished ? "LEER TARJETAS Y VOLVER" : "AVANZAR MINUTO ▶", 
                      style: TextStyle(fontSize: 16, color: engine.isFinished ? Colors.white : Colors.black, fontWeight: FontWeight.w900, letterSpacing: 1.2)
                    ),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}