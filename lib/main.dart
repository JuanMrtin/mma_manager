import 'package:flutter/material.dart';
import 'fighter.dart';
import 'fight_engine.dart';
import 'manager.dart';
import 'home_screen.dart';
import 'fighter_database.dart'; // Importamos los pesos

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

// --- NUEVA PANTALLA: Creación de Personaje ---
class CharacterCreationScreen extends StatefulWidget {
  const CharacterCreationScreen({super.key});

  @override
  State<CharacterCreationScreen> createState() => _CharacterCreationScreenState();
}

class _CharacterCreationScreenState extends State<CharacterCreationScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _nicknameController = TextEditingController();
  String _selectedWeightClass = weightClasses[3]; // Lightweight por defecto

  void _startCareer() {
    if (_nameController.text.isEmpty) return;

    // Creas a tu novato. Las stats son muy bajas (60-70) a propósito.
    Fighter myFighter = Fighter(
      name: _nameController.text,
      nickname: _nicknameController.text,
      age: 20, // Empiezas joven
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

    // Navegamos al menú principal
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

// --- PANTALLA DE PELEA (No cambia mucho, solo espera al rival dinámico) ---
class FightScreen extends StatefulWidget {
  final Fighter playerFighter; 
  final Fighter opponentFighter; // AHORA RECIBIMOS AL RIVAL

  const FightScreen({super.key, required this.playerFighter, required this.opponentFighter});

  @override
  State<FightScreen> createState() => _FightScreenState();
}

class _FightScreenState extends State<FightScreen> {
  late FightEngine engine;
  List<String> playByPlay = [];
  Tactic playerTactic = Tactic.balanced;
  Tactic opponentTactic = Tactic.balanced;

  @override
  void initState() {
    super.initState();
    widget.playerFighter.resetFightStatus();
    widget.opponentFighter.resetFightStatus();

    engine = FightEngine();
    playByPlay.add("¡Comienza el combate! ${widget.playerFighter.name} vs ${widget.opponentFighter.name}");
  }

  void _nextMinute() {
    if (engine.isFinished) return;
    setState(() {
      String result = engine.playNextMinute(widget.playerFighter, playerTactic, widget.opponentFighter, opponentTactic);
      playByPlay.insert(0, result); 
    });
  }

  Widget _buildFighterStats(Fighter f) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(f.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 5),
          Text("Cabeza: ${f.currentHeadHealth.toStringAsFixed(0)}", style: const TextStyle(fontSize: 12)),
          LinearProgressIndicator(value: f.currentHeadHealth / 100, color: Colors.red),
          const SizedBox(height: 5),
          Text("Estamina: ${f.currentStamina.toStringAsFixed(0)}", style: const TextStyle(fontSize: 12)),
          LinearProgressIndicator(value: f.currentStamina / 100, color: Colors.blue),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simulador de Pelea', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context, engine)),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[900],
            child: Row(
              children: [
                _buildFighterStats(widget.playerFighter),
                const SizedBox(width: 15),
                const Text("VS", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.amber)),
                const SizedBox(width: 15),
                _buildFighterStats(widget.opponentFighter),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: playByPlay.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(playByPlay[index], style: TextStyle(fontSize: 16, color: index == 0 ? Colors.white : Colors.grey[600], fontWeight: index == 0 ? FontWeight.bold : FontWeight.normal)),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.black,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Tu Táctica:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    DropdownButton<Tactic>(
                      value: playerTactic,
                      dropdownColor: Colors.grey[850],
                      items: const [
                        DropdownMenuItem(value: Tactic.balanced, child: Text("Equilibrada")),
                        DropdownMenuItem(value: Tactic.seekKnockout, child: Text("Buscar KO")),
                        DropdownMenuItem(value: Tactic.takedownHeavy, child: Text("Buscar Derribo")),
                        DropdownMenuItem(value: Tactic.keepDistance, child: Text("Mantener Distancia")),
                      ],
                      onChanged: engine.isFinished ? null : (Tactic? newValue) {
                        setState(() { if (newValue != null) playerTactic = newValue; });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15), backgroundColor: engine.isFinished ? Colors.grey : Colors.red[800]),
                    onPressed: engine.isFinished ? () => Navigator.pop(context, engine) : _nextMinute,
                    child: Text(engine.isFinished ? "VOLVER AL MENÚ" : "Siguiente Minuto", style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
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