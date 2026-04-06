import 'package:flutter/material.dart';
import 'fighter.dart';
import 'fight_engine.dart';
import 'manager.dart';
import 'home_screen.dart';
import 'fighter_database.dart';
import 'save_game.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MMAManagerApp());
}

class MMAManagerApp extends StatelessWidget {
  const MMAManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MMA Manager',
      theme: ThemeData.dark(),
      home: const MainMenuScreen(),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// PANTALLA PRINCIPAL — Nueva Partida / Continuar
// ═══════════════════════════════════════════════════════════════════════════
class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen>
    with SingleTickerProviderStateMixin {
  bool _loading = true;
  bool _hasSave = false;
  SaveSummary? _summary;
  bool _loadingGame = false;

  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn);
    _checkSave();
  }

  Future<void> _checkSave() async {
    _hasSave = await SaveGame.exists();
    if (_hasSave) _summary = await SaveGame.getSummary();
    if (mounted) {
      setState(() => _loading = false);
      _animCtrl.forward();
    }
  }

  Future<void> _startNewGame() async {
    if (_hasSave) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF1A1A1A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFD4AF37), width: 1.5),
          ),
          title: const Text('¿Borrar partida guardada?',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
          content: const Text(
            'Comenzar una nueva partida borrará tu progreso anterior. Esta acción no se puede deshacer.',
            style: TextStyle(color: Colors.white60),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('CANCELAR',
                  style: TextStyle(color: Colors.white38)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red[800]),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('BORRAR Y EMPEZAR',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
      if (confirm != true) return;
      await SaveGame.delete();
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const CharacterCreationScreen()),
    );
  }

  Future<void> _loadGame() async {
    setState(() => _loadingGame = true);
    final manager = await SaveGame.load();
    if (!mounted) return;
    setState(() => _loadingGame = false);

    if (manager == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Error al cargar la partida.'),
        backgroundColor: Colors.red,
      ));
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HomeScreen(manager: manager)),
    );
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFF0D0D0D);
    const gold = Color(0xFFD4AF37);

    return Scaffold(
      backgroundColor: bgColor,
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFD4AF37)))
          : FadeTransition(
              opacity: _fadeAnim,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    children: [
                      const Spacer(flex: 2),

                      // ── LOGO / TÍTULO ──────────────────────────────────
                      _buildLogo(gold),

                      const Spacer(flex: 2),

                      // ── PARTIDA GUARDADA ──────────────────────────────
                      if (_hasSave && _summary != null) ...[
                        _buildSaveCard(_summary!, gold),
                        const SizedBox(height: 16),
                        _buildMainButton(
                          label: _loadingGame ? 'Cargando...' : 'CONTINUAR PARTIDA',
                          icon: Icons.play_arrow_rounded,
                          color: gold,
                          textColor: Colors.black,
                          onPressed: _loadingGame ? null : _loadGame,
                        ),
                        const SizedBox(height: 12),
                      ],

                      // ── NUEVA PARTIDA ──────────────────────────────────
                      _buildMainButton(
                        label: 'NUEVA PARTIDA',
                        icon: Icons.add_circle_outline,
                        color: _hasSave
                            ? const Color(0xFF1A1A1A)
                            : gold,
                        textColor: _hasSave ? Colors.white70 : Colors.black,
                        borderColor: _hasSave ? Colors.white24 : null,
                        onPressed: _startNewGame,
                      ),

                      const Spacer(flex: 1),

                      // ── VERSION ────────────────────────────────────────
                      const Text('v1.0.0  —  MMA Manager',
                          style: TextStyle(color: Colors.white24, fontSize: 11)),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildLogo(Color gold) {
    return Column(
      children: [
        // Octágono decorativo
        Container(
          width: 110,
          height: 110,
          decoration: BoxDecoration(
            color: gold.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: gold.withOpacity(0.5), width: 2),
          ),
          child: const Icon(Icons.sports_mma, color: Color(0xFFD4AF37), size: 56),
        ),
        const SizedBox(height: 24),
        const Text(
          'MMA MANAGER',
          style: TextStyle(
            color: Color(0xFFD4AF37),
            fontSize: 32,
            fontWeight: FontWeight.w900,
            letterSpacing: 4,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'MODO CARRERA',
          style: TextStyle(
            color: Colors.white38,
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 6,
          ),
        ),
      ],
    );
  }

  Widget _buildSaveCard(SaveSummary s, Color gold) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: gold.withOpacity(0.35), width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: gold.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.save_outlined, color: Color(0xFFD4AF37), size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${s.fighterName}  "${s.nickname}"',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(s.record,
                    style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 12)),
                const SizedBox(height: 2),
                Text('${s.leagueName}  ·  ${s.date}  ·  \$${s.money}',
                    style: const TextStyle(color: Colors.white38, fontSize: 11),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainButton({
    required String label,
    required IconData icon,
    required Color color,
    required Color textColor,
    Color? borderColor,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: borderColor != null
                ? BorderSide(color: borderColor, width: 1.2)
                : BorderSide.none,
          ),
          elevation: onPressed == null ? 0 : 4,
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// PANTALLA DE CREACIÓN DE PERSONAJE
// ═══════════════════════════════════════════════════════════════════════════
class CharacterCreationScreen extends StatefulWidget {
  const CharacterCreationScreen({super.key});

  @override
  State<CharacterCreationScreen> createState() =>
      _CharacterCreationScreenState();
}

class _CharacterCreationScreenState extends State<CharacterCreationScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _nicknameController = TextEditingController();
  String _selectedWeightClass = weightClasses[3];

  static const _bgColor = Color(0xFF0D0D0D);
  static const _cardColor = Color(0xFF1A1A1A);
  static const _gold = Color(0xFFD4AF37);

  void _startCareer() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Introduce el nombre del peleador.'),
        backgroundColor: Colors.orange,
      ));
      return;
    }

    final fighter = Fighter(
      name: _nameController.text.trim(),
      nickname: _nicknameController.text.trim(),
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

    final manager = Manager(name: 'Tú (Mánager)', currentFighter: fighter);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HomeScreen(manager: manager)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white54),
          onPressed: () => Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const MainMenuScreen()),
          ),
        ),
        title: const Text(
          'CREA TU LEYENDA',
          style: TextStyle(
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
              color: Color(0xFFD4AF37)),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),

            // Icono decorativo
            Center(
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: _gold.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _gold.withOpacity(0.4), width: 1.5),
                ),
                child:
                    const Icon(Icons.person_add, color: _gold, size: 40),
              ),
            ),
            const SizedBox(height: 32),

            _buildLabel('NOMBRE DEL PELEADOR'),
            const SizedBox(height: 8),
            _buildTextField(_nameController, 'Ej: Juan Pérez'),

            const SizedBox(height: 20),
            _buildLabel('APODO'),
            const SizedBox(height: 8),
            _buildTextField(_nicknameController, 'Ej: El Destructor'),

            const SizedBox(height: 20),
            _buildLabel('CATEGORÍA DE PESO'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: _cardColor,
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: Colors.white24, width: 1),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedWeightClass,
                  dropdownColor: _cardColor,
                  isExpanded: true,
                  icon: const Icon(Icons.arrow_drop_down, color: _gold),
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  items: weightClasses
                      .map((wc) =>
                          DropdownMenuItem(value: wc, child: Text(wc)))
                      .toList(),
                  onChanged: (val) =>
                      setState(() => _selectedWeightClass = val!),
                ),
              ),
            ),

            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _gold.withOpacity(0.05),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _gold.withOpacity(0.2)),
              ),
              child: const Row(children: [
                Icon(Icons.info_outline, color: Color(0xFFD4AF37), size: 16),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Empezarás con stats base de 55-70. '
                    'El entrenamiento y las peleas forjarán tu leyenda.',
                    style: TextStyle(
                        color: Colors.white54, fontSize: 12, height: 1.4),
                  ),
                ),
              ]),
            ),

            const SizedBox(height: 36),
            SizedBox(
              height: 58,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _gold,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 6,
                ),
                onPressed: _startCareer,
                child: const Text(
                  'EMPEZAR MODO CARRERA',
                  style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      letterSpacing: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(
        text,
        style: const TextStyle(
            color: Colors.grey,
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5),
      );

  Widget _buildTextField(TextEditingController ctrl, String hint) =>
      TextField(
        controller: ctrl,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white30),
          filled: true,
          fillColor: const Color(0xFF1A1A1A),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.white24),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.white24),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: Color(0xFFD4AF37), width: 1.5),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      );
}

// ═══════════════════════════════════════════════════════════════════════════
// PANTALLA DE PELEA — igual que antes, sin cambios
// ═══════════════════════════════════════════════════════════════════════════
class FightScreen extends StatefulWidget {
  final Fighter playerFighter;
  final Fighter opponentFighter;

  const FightScreen(
      {super.key, required this.playerFighter, required this.opponentFighter});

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
      'text':
          '¡El árbitro da la señal! Comienza el combate: ${widget.playerFighter.name} vs ${widget.opponentFighter.name}.',
      'isPlayerAction': true,
    });
  }

  void _nextMinute() {
    if (engine.isFinished) return;
    setState(() {
      final result = engine.playNextMinute(
          widget.playerFighter, playerTactic,
          widget.opponentFighter, opponentTactic);
      playByPlay.insert(0, {
        'text': result,
        'isPlayerAction': result.contains(widget.playerFighter.name),
      });
    });
  }

  Widget _buildFighterCard(Fighter f, bool isPlayer) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isPlayer
              ? Colors.blue[900]?.withOpacity(0.3)
              : Colors.red[900]?.withOpacity(0.3),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: isPlayer ? Colors.blueAccent : Colors.redAccent,
              width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(f.name,
                style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    color: Colors.white),
                overflow: TextOverflow.ellipsis),
            Text('"${f.nickname}"',
                style: TextStyle(
                    color: Colors.grey[400],
                    fontStyle: FontStyle.italic,
                    fontSize: 12)),
            const SizedBox(height: 10),
            _buildBar('SALUD', f.currentHeadHealth / 100, Colors.red),
            const SizedBox(height: 8),
            _buildBar('CARDIO', f.currentStamina / 100, Colors.cyan),
          ],
        ),
      ),
    );
  }

  Widget _buildBar(String label, double value, Color color) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white70)),
            Text('${(value * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                    fontSize: 10, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
              value: value.clamp(0.0, 1.0),
              color: color,
              backgroundColor: Colors.white12,
              minHeight: 8),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('TRANSMISIÓN EN VIVO',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: Color(0xFFD4AF37))),
        backgroundColor: Colors.black,
        centerTitle: true,
        elevation: 5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context, engine),
        ),
      ),
      body: Column(
        children: [
          // Marcador de tiempo
          Container(
            width: double.infinity,
            color: Colors.black87,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                Text(
                  engine.isFinished
                      ? 'COMBATE FINALIZADO'
                      : 'ROUND ${engine.currentRound} / ${engine.maxRounds}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18),
                ),
                if (!engine.isFinished)
                  Text('0${engine.currentMinute}:00',
                      style: const TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                          fontFamily: 'Courier')),
                if (engine.isFightOnGround)
                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(
                        color: Colors.orange[800],
                        borderRadius: BorderRadius.circular(10)),
                    child: const Text('PELEA EN EL SUELO',
                        style: TextStyle(
                            fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
          ),

          // Tale of the tape
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black87, Color(0xFF121212)]),
            ),
            child: Row(
              children: [
                _buildFighterCard(widget.playerFighter, true),
                const SizedBox(width: 10),
                const Text('VS',
                    style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 24,
                        color: Colors.white38,
                        fontStyle: FontStyle.italic)),
                const SizedBox(width: 10),
                _buildFighterCard(widget.opponentFighter, false),
              ],
            ),
          ),

          // Play-by-play
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white12),
              ),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: playByPlay.length,
                itemBuilder: (context, index) {
                  final item = playByPlay[index];
                  final isLatest = index == 0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.mic,
                            size: 16,
                            color: isLatest
                                ? Colors.white
                                : Colors.grey[700]),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item['text'] as String,
                            style: TextStyle(
                              fontSize: 15,
                              color: isLatest
                                  ? ((item['text'] as String)
                                          .contains('KO') ||
                                      (item['text'] as String)
                                          .contains('TAPEAAAA')
                                      ? Colors.redAccent
                                      : Colors.white)
                                  : Colors.grey[500],
                              fontWeight: isLatest
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),

          // Panel de control
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.black,
              border: Border(
                  top: BorderSide(color: Color(0xFFD4AF37), width: 2)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('TU INSTRUCCIÓN:',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey)),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                          color: Colors.grey[900],
                          borderRadius: BorderRadius.circular(8)),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<Tactic>(
                          value: playerTactic,
                          dropdownColor: Colors.grey[850],
                          icon: const Icon(Icons.arrow_drop_down,
                              color: Color(0xFFD4AF37)),
                          items: const [
                            DropdownMenuItem(
                                value: Tactic.balanced,
                                child: Text('Equilibrada',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14))),
                            DropdownMenuItem(
                                value: Tactic.seekKnockout,
                                child: Text('Presionar (KO)',
                                    style: TextStyle(
                                        color: Colors.redAccent,
                                        fontSize: 14))),
                            DropdownMenuItem(
                                value: Tactic.takedownHeavy,
                                child: Text('Derribar',
                                    style: TextStyle(
                                        color: Colors.blueAccent,
                                        fontSize: 14))),
                            DropdownMenuItem(
                                value: Tactic.keepDistance,
                                child: Text('Puntuar',
                                    style: TextStyle(
                                        color: Colors.greenAccent,
                                        fontSize: 14))),
                          ],
                          onChanged: engine.isFinished
                              ? null
                              : (Tactic? v) {
                                  setState(() {
                                    if (v != null) playerTactic = v;
                                  });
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
                      backgroundColor: engine.isFinished
                          ? Colors.green[800]
                          : const Color(0xFFD4AF37),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: engine.isFinished
                        ? () => Navigator.pop(context, engine)
                        : _nextMinute,
                    child: Text(
                      engine.isFinished
                          ? 'LEER TARJETAS Y VOLVER'
                          : 'AVANZAR MINUTO ▶',
                      style: TextStyle(
                          fontSize: 16,
                          color: engine.isFinished
                              ? Colors.white
                              : Colors.black,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}