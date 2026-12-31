// Minijuegos de entrenamiento, como los de Draft to Glory.
//
// Aviso del jugador: "minijuegos para entrenar igual que en Draft to Glory".
// Cada sesión se puede simular (el botón de siempre) o jugar: tu precisión hace
// la sesión de ×0,7 (floja) a ×1,3 (perfecta) y eso multiplica la probabilidad
// de mejorar. Nunca la sustituye: entrenar sigue dependiendo del gimnasio, el
// talento, la fatiga y lo alto que estés.
//
// Seis juegos, uno por tipo de trabajo:
//  · Manoplas (golpes de puño): toca cuando la manopla pase por la diana.
//  · Saco (patadas): mantén para cargar y suelta en la franja dorada.
//  · Comba (movimiento): toca justo cuando la cuerda pasa por tus pies.
//  · Entrada (derribos y clinch): espera a que baje la guardia y entra rápido.
//  · Suelo (control, guardia y sumisiones): empuja para no perder la posición.
//  · Esquiva (defensa): el golpe viene por un lado; apártate al otro.
//
// Los tiempos se miden con AnimationController, no con el reloj: así
// `tester.pump` los avanza en las pruebas.
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../azar.dart';
import '../fighter.dart';
import '../sfx_service.dart';
import '../theme/app_theme.dart';
import 'kit.dart';
import 'tx.dart';

enum Minijuego { manoplas, saco, comba, entrada, suelo, esquiva }

/// El juego que toca según lo que se entrena: manda la primera habilidad.
Minijuego minijuegoPara(List<String> habilidades) {
  final String k = habilidades.isEmpty ? kJab : habilidades.first;
  if (k == kPatadas) return Minijuego.saco;
  if (k == kMovimiento) return Minijuego.comba;
  if (k == kSprawl || k == kDefClinch || k == kDefSub) return Minijuego.esquiva;
  if (kSubSkillsByCategory['striking']!.contains(k)) return Minijuego.manoplas;
  if (k == kDerribo || k == kClinch) return Minijuego.entrada;
  return Minijuego.suelo;
}

/// Lo que vale la sesión jugada: de ×0,7 a ×1,3 según la precisión.
double calidadDeSesion(double precision) => 0.7 + 0.6 * precision.clamp(0.0, 1.0);

String _titulo(Minijuego j) => switch (j) {
      Minijuego.manoplas => 'Manoplas',
      Minijuego.saco => 'Saco',
      Minijuego.comba => 'Comba',
      Minijuego.entrada => 'Entrada',
      Minijuego.suelo => 'Suelo',
      Minijuego.esquiva => 'Esquiva',
    };

String _comoSeJuega(Minijuego j) => switch (j) {
      Minijuego.manoplas =>
        'Tu entrenador mueve la manopla de lado a lado. Toca cuando pase por la diana dorada: cuanto más centrado, mejor golpe.',
      Minijuego.saco =>
        'Mantén pulsado para cargar la patada y suelta cuando la barra esté en la franja dorada. Si sueltas pronto se queda corta; si te pasas, pierdes el equilibrio.',
      Minijuego.comba =>
        'La cuerda gira a ritmo. Toca justo cuando pase por tus pies, seis saltos seguidos: cuanto más clavado, mejor.',
      Minijuego.suelo =>
        'Estás encima y tu compañero se revuelve. Empuja a un lado o a otro para que el centro de gravedad no salga de la franja.',
      Minijuego.entrada =>
        'Tu compañero tiene la guardia alta. Espera a que la baje y toca en cuanto veas "¡ENTRA!". Si te adelantas, te frena.',
      Minijuego.esquiva =>
        'Tu compañero amaga y suelta el golpe por un lado. Apártate hacia el otro lo antes posible. Si te mueves al lado del golpe, te come.',
    };

Widget _juego(Minijuego j, ValueChanged<double> alResolver) => switch (j) {
      Minijuego.manoplas => ManoplasGame(alResolver: alResolver),
      Minijuego.saco => SacoGame(alResolver: alResolver),
      Minijuego.comba => CombaGame(alResolver: alResolver),
      Minijuego.entrada => EntradaGame(alResolver: alResolver),
      Minijuego.suelo => SueloGame(alResolver: alResolver),
      Minijuego.esquiva => EsquivaGame(alResolver: alResolver),
    };

String _veredicto(double p) => p >= 0.85 ? '¡Perfecto!' : (p >= 0.55 ? 'Bien' : 'Flojo');
Color _colorVeredicto(double p) =>
    p >= 0.85 ? AppColors.gold : (p >= 0.55 ? AppColors.success : AppColors.danger);

/// Juega una sesión. Devuelve la precisión (0-1) o null si se cancela.
Future<double?> jugarSesion(BuildContext context, Minijuego juego, {required String entrenando}) {
  return showDialog<double>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _SesionDialog(juego: juego, entrenando: entrenando),
  );
}

enum _Fase { explicacion, juego, resultado }

class _SesionDialog extends StatefulWidget {
  final Minijuego juego;
  final String entrenando;
  const _SesionDialog({required this.juego, required this.entrenando});

  @override
  State<_SesionDialog> createState() => _SesionDialogState();
}

class _SesionDialogState extends State<_SesionDialog> {
  _Fase _fase = _Fase.explicacion;
  double _precision = 0;

  void _resuelto(double p) {
    if (!mounted || _fase == _Fase.resultado) return;
    // Un momento para ver el golpe antes del resultado.
    Future.delayed(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      setState(() {
        _precision = p;
        _fase = _Fase.resultado;
      });
      if (p >= 0.85) {
        sfx(Sfx.success);
        Haptics.exito();
      } else {
        Haptics.confirma();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: AppColors.surface,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: const CorteBorder(cut: AppCut.card),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx(_titulo(widget.juego).toUpperCase(), style: AppTheme.display(size: 22)),
            Tx(widget.entrenando, style: AppTheme.body(size: 12, color: AppColors.muted)),
            const SizedBox(height: 12),
            ...switch (_fase) {
              _Fase.explicacion => _explicacion(),
              _Fase.juego => [_juego(widget.juego, _resuelto)],
              _Fase.resultado => _resultado(),
            },
          ]),
        ),
      ),
    );
  }

  List<Widget> _explicacion() => [
        Tx(_comoSeJuega(widget.juego), style: AppTheme.body(size: 13, height: 1.45)),
        const SizedBox(height: 8),
        Tx('Tu resultado hace la sesión de ×0,7 (floja) a ×1,3 (perfecta): multiplica lo que '
            'sacarías simulándola, no lo sustituye.',
            style: AppTheme.body(size: 11.5, color: AppColors.muted, height: 1.4)),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: GhostButton(label: 'Cancelar', onPressed: () => Navigator.of(context).pop())),
          const SizedBox(width: 10),
          Expanded(
            child: CtaButton(
              label: 'Empezar',
              icon: Icons.sports_mma,
              onPressed: () => setState(() => _fase = _Fase.juego),
            ),
          ),
        ]),
      ];

  List<Widget> _resultado() {
    final double q = calidadDeSesion(_precision);
    final Color c = _colorVeredicto(_precision);
    return [
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Tx('${(_precision * 100).round()}%', style: AppTheme.stat(size: 44, color: c)),
        const SizedBox(width: 12),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Tx(_veredicto(_precision).toUpperCase(), style: AppTheme.display(size: 20, color: c)),
        ),
      ]),
      Tx('Sesión ×${q.toStringAsFixed(2).replaceAll('.', ',')}: '
          '${q >= 1 ? 'más' : 'menos'} probabilidades de mejorar que simulándola.',
          style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.4)),
      const SizedBox(height: 14),
      CtaButton(label: 'Continuar', siguiente: true, onPressed: () => Navigator.of(context).pop(_precision)),
    ];
  }
}

/// El escenario de los juegos: una tarjeta oscura con el rótulo de lo que
/// hay que hacer.
class _Escena extends StatelessWidget {
  final String instruccion;
  final Widget child;
  final double alto;
  const _Escena({required this.instruccion, required this.child, this.alto = 150});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Tx(instruccion, style: AppTheme.body(size: 12.5, color: AppColors.chalk, weight: FontWeight.w600)),
      const SizedBox(height: 8),
      Container(
        height: alto,
        decoration: const ShapeDecoration(
          color: AppColors.card,
          shape: CorteBorder(cut: AppCut.small, side: BorderSide(color: AppColors.border)),
        ),
        child: child,
      ),
    ]);
  }
}

// ── Manoplas ────────────────────────────────────────────────────────────

class ManoplasGame extends StatefulWidget {
  final ValueChanged<double> alResolver;
  const ManoplasGame({super.key, required this.alResolver});

  @override
  State<ManoplasGame> createState() => _ManoplasGameState();
}

class _ManoplasGameState extends State<ManoplasGame> with SingleTickerProviderStateMixin {
  late final AnimationController _barrido =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 950))..repeat(reverse: true);
  Timer? _limite;
  double? _resultado;
  double _donde = 0.5;

  @override
  void initState() {
    super.initState();
    // Si no tocas, se golpea donde esté la manopla.
    _limite = Timer(const Duration(seconds: 4), _golpea);
  }

  @override
  void dispose() {
    _limite?.cancel();
    _barrido.dispose();
    super.dispose();
  }

  void _golpea() {
    if (_resultado != null) return;
    _limite?.cancel();
    _barrido.stop();
    final double t = _barrido.value;
    final double p = (1 - (t - 0.5).abs() * 2).clamp(0.0, 1.0);
    sfx(Sfx.punch);
    setState(() {
      _resultado = p;
      _donde = t;
    });
    widget.alResolver(p);
  }

  @override
  Widget build(BuildContext context) {
    final Color tinta = AppTheme.skin.ink;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _golpea,
      child: _Escena(
        instruccion: _resultado == null ? 'Toca cuando la manopla pase por la diana' : _veredicto(_resultado!),
        child: AnimatedBuilder(
          animation: _barrido,
          builder: (_, _) => CustomPaint(
            size: Size.infinite,
            painter: _PistaPainter(
              posicion: _resultado == null ? _barrido.value : _donde,
              tinta: tinta,
              golpeado: _resultado,
            ),
          ),
        ),
      ),
    );
  }
}

/// Una pista horizontal con la diana en el centro y un marcador que se mueve.
class _PistaPainter extends CustomPainter {
  final double posicion; // 0-1
  final Color tinta;
  final double? golpeado;
  const _PistaPainter({required this.posicion, required this.tinta, this.golpeado});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width, h = size.height;
    final double x0 = w * 0.08, x1 = w * 0.92, ancho = x1 - x0;
    double xDe(double t) => x0 + ancho * t;
    // Zonas: verde amplia, dorada estrecha.
    canvas.drawRect(Rect.fromLTRB(xDe(0.275), h * 0.18, xDe(0.725), h * 0.82),
        Paint()..color = AppColors.success.withValues(alpha: 0.14));
    canvas.drawRect(Rect.fromLTRB(xDe(0.425), h * 0.18, xDe(0.575), h * 0.82),
        Paint()..color = AppColors.gold.withValues(alpha: 0.32));
    final linea = Paint()
      ..color = AppColors.border
      ..strokeWidth = 2;
    canvas.drawLine(Offset(x0, h / 2), Offset(x1, h / 2), linea);
    canvas.drawLine(Offset(xDe(0.5), h * 0.18), Offset(xDe(0.5), h * 0.82),
        Paint()
          ..color = AppColors.gold
          ..strokeWidth = 2);
    // La manopla.
    final Offset c = Offset(xDe(posicion), h / 2);
    final Color color = golpeado == null ? tinta : _colorVeredicto(golpeado!);
    canvas.drawCircle(c, h * 0.2, Paint()..color = color);
    canvas.drawCircle(c, h * 0.2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = AppColors.bg);
    canvas.drawCircle(c, h * 0.07, Paint()..color = AppColors.bg.withValues(alpha: 0.6));
  }

  @override
  bool shouldRepaint(covariant _PistaPainter old) =>
      old.posicion != posicion || old.golpeado != golpeado || old.tinta != tinta;
}

// ── Saco ────────────────────────────────────────────────────────────────

class SacoGame extends StatefulWidget {
  final ValueChanged<double> alResolver;
  const SacoGame({super.key, required this.alResolver});

  @override
  State<SacoGame> createState() => _SacoGameState();
}

class _SacoGameState extends State<SacoGame> with SingleTickerProviderStateMixin {
  static const double _objetivo = 0.82;
  late final AnimationController _carga =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));
  double? _resultado;

  @override
  void initState() {
    super.initState();
    // Si cargas hasta el final, la patada sale sola y pasada.
    _carga.addStatusListener((s) {
      if (s == AnimationStatus.completed) _suelta();
    });
  }

  @override
  void dispose() {
    _carga.dispose();
    super.dispose();
  }

  void _empieza() {
    if (_resultado != null) return;
    _carga.forward(from: 0);
  }

  void _suelta() {
    if (_resultado != null || _carga.value == 0) return;
    _carga.stop();
    final double v = _carga.value;
    final double p = (1 - (v - _objetivo).abs() / 0.45).clamp(0.0, 1.0);
    sfx(Sfx.impact);
    setState(() => _resultado = p);
    widget.alResolver(p);
  }

  @override
  Widget build(BuildContext context) {
    final Color tinta = AppTheme.skin.ink;
    // Punteros directos: el detector de toques avisa de la pulsación con
    // retraso y cargar-y-soltar necesita el momento exacto.
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => _empieza(),
      onPointerUp: (_) => _suelta(),
      onPointerCancel: (_) => _suelta(),
      child: _Escena(
        instruccion: _resultado != null
            ? _veredicto(_resultado!)
            : (_carga.isAnimating ? 'Suelta en la franja dorada' : 'Mantén pulsado para cargar la patada'),
        child: AnimatedBuilder(
          animation: _carga,
          builder: (_, _) => CustomPaint(
            size: Size.infinite,
            painter: _BarraPainter(
              valor: _carga.value,
              objetivo: _objetivo,
              tinta: _resultado == null ? tinta : _colorVeredicto(_resultado!),
            ),
          ),
        ),
      ),
    );
  }
}

/// Una barra vertical que se llena, con la franja dorada.
class _BarraPainter extends CustomPainter {
  final double valor, objetivo;
  final Color tinta;
  const _BarraPainter({required this.valor, required this.objetivo, required this.tinta});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width, h = size.height;
    final Rect barra = Rect.fromLTRB(w * 0.4, h * 0.1, w * 0.6, h * 0.9);
    canvas.drawRect(barra, Paint()..color = AppColors.bg);
    double yDe(double v) => barra.bottom - barra.height * v;
    canvas.drawRect(Rect.fromLTRB(barra.left, yDe(objetivo + 0.05), barra.right, yDe(objetivo - 0.05)),
        Paint()..color = AppColors.gold.withValues(alpha: 0.45));
    canvas.drawRect(Rect.fromLTRB(barra.left, yDe(valor), barra.right, barra.bottom), Paint()..color = tinta);
    canvas.drawRect(barra,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = AppColors.border);
    canvas.drawLine(Offset(barra.left - 12, yDe(objetivo)), Offset(barra.right + 12, yDe(objetivo)),
        Paint()
          ..color = AppColors.gold
          ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(covariant _BarraPainter old) => old.valor != valor || old.tinta != tinta;
}

// ── Entrada (reacción) ──────────────────────────────────────────────────

class EntradaGame extends StatefulWidget {
  final ValueChanged<double> alResolver;

  /// Solo para pruebas: cuánto tarda en bajar la guardia.
  final Duration? esperaFija;
  const EntradaGame({super.key, required this.alResolver, this.esperaFija});

  @override
  State<EntradaGame> createState() => _EntradaGameState();
}

class _EntradaGameState extends State<EntradaGame> with SingleTickerProviderStateMixin {
  static const int _rapido = 180, _lento = 650;
  static const Duration _ventana = Duration(milliseconds: 1100);
  late final AnimationController _reloj = AnimationController(vsync: this, duration: _ventana);
  Timer? _espera;
  bool _abierto = false;
  double? _resultado;

  @override
  void initState() {
    super.initState();
    _reloj.addStatusListener((s) {
      if (s == AnimationStatus.completed) _resuelve(0); // se cerró el hueco
    });
    _espera = Timer(widget.esperaFija ?? Duration(milliseconds: 900 + nuevoAzar().nextInt(1400)), () {
      if (!mounted) return;
      setState(() => _abierto = true);
      _reloj.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _espera?.cancel();
    _reloj.dispose();
    super.dispose();
  }

  void _resuelve(double p) {
    if (_resultado != null) return;
    _espera?.cancel();
    _reloj.stop();
    setState(() => _resultado = p);
    widget.alResolver(p);
  }

  void _toca() {
    if (_resultado != null) return;
    if (!_abierto) {
      _resuelve(0); // te adelantas y te frena
      return;
    }
    final double ms = _reloj.value * _ventana.inMilliseconds;
    sfx(Sfx.impact);
    _resuelve(ms <= _rapido ? 1.0 : (ms >= _lento ? 0.0 : 1 - (ms - _rapido) / (_lento - _rapido)));
  }

  @override
  Widget build(BuildContext context) {
    final Color tinta = AppTheme.skin.ink;
    final String texto = _resultado != null
        ? (_resultado == 0 && !_abierto ? 'Te has adelantado' : _veredicto(_resultado!))
        : (_abierto ? '¡ENTRA!' : 'Guardia alta…');
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toca,
      child: _Escena(
        instruccion: 'Espera a que baje la guardia y toca en cuanto puedas',
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          color: _abierto && _resultado == null ? tinta.withValues(alpha: 0.28) : Colors.transparent,
          alignment: Alignment.center,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(_abierto ? Icons.sports_kabaddi : Icons.shield, size: 48,
                color: _abierto ? tinta : AppColors.muted),
            const SizedBox(height: 8),
            Tx(texto.toUpperCase(),
                style: AppTheme.display(size: 22, color: _abierto ? AppColors.text : AppColors.muted)),
          ]),
        ),
      ),
    );
  }
}

// ── Comba ───────────────────────────────────────────────────────────────

class CombaGame extends StatefulWidget {
  final ValueChanged<double> alResolver;
  const CombaGame({super.key, required this.alResolver});

  static const int saltos = 6;
  static const Duration vuelta = Duration(milliseconds: 700);

  @override
  State<CombaGame> createState() => _CombaGameState();
}

class _CombaGameState extends State<CombaGame> with SingleTickerProviderStateMixin {
  late final AnimationController _giro =
      AnimationController(vsync: this, duration: CombaGame.vuelta * CombaGame.saltos);
  // Lo que vale cada salto: null hasta que se toca (o se deja pasar).
  final List<double?> _notas = List<double?>.filled(CombaGame.saltos, null);
  bool _acabado = false;

  @override
  void initState() {
    super.initState();
    _giro.addStatusListener((s) {
      if (s == AnimationStatus.completed) _termina();
    });
    _giro.forward();
  }

  @override
  void dispose() {
    _giro.dispose();
    super.dispose();
  }

  void _salta() {
    if (_acabado) return;
    final double v = _giro.value * CombaGame.saltos;
    final int k = v.floor().clamp(0, CombaGame.saltos - 1);
    if (_notas[k] != null) return;
    // La cuerda pasa por los pies a mitad de cada vuelta.
    final double lejos = (v - k - 0.5).abs();
    setState(() => _notas[k] = (1 - (lejos - 0.06).clamp(0.0, 1.0) * 5).clamp(0.0, 1.0));
    sfx(Sfx.punch, volumen: 0.5);
  }

  void _termina() {
    if (_acabado) return;
    _acabado = true;
    final double p = _notas.fold<double>(0, (a, n) => a + (n ?? 0)) / CombaGame.saltos;
    setState(() {});
    widget.alResolver(p);
  }

  @override
  Widget build(BuildContext context) {
    final Color tinta = AppTheme.skin.ink;
    final int buenos = _notas.where((n) => (n ?? 0) >= 0.55).length;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _salta(),
      child: _Escena(
        instruccion: 'Toca cuando la cuerda pase por los pies',
        child: Stack(children: [
          AnimatedBuilder(
            animation: _giro,
            builder: (_, _) => CustomPaint(
              size: Size.infinite,
              painter: _CombaPainter(giro: (_giro.value * CombaGame.saltos) % 1.0, tinta: tinta),
            ),
          ),
          Positioned(
            left: 10,
            top: 8,
            child: Tx('$buenos/${CombaGame.saltos}', style: AppTheme.stat(size: 20, color: AppColors.text)),
          ),
        ]),
      ),
    );
  }
}

/// El saltador y la cuerda, que abajo va por delante y arriba por detrás.
class _CombaPainter extends CustomPainter {
  final double giro; // 0-1: a 0,5 la cuerda está en los pies
  final Color tinta;
  const _CombaPainter({required this.giro, required this.tinta});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width, h = size.height;
    final double cx = w / 2, suelo = h * 0.86;
    // Salta justo cuando pasa la cuerda.
    final double cerca = (1 - (giro - 0.5).abs() / 0.18).clamp(0.0, 1.0);
    final double alto = cerca * h * 0.12;
    final Paint cuerpo = Paint()
      ..color = AppColors.silver
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    final double pies = suelo - alto;
    canvas.drawLine(Offset(cx - 8, pies), Offset(cx, pies - h * 0.24), cuerpo);
    canvas.drawLine(Offset(cx + 8, pies), Offset(cx, pies - h * 0.24), cuerpo);
    canvas.drawLine(Offset(cx, pies - h * 0.24), Offset(cx, pies - h * 0.48), cuerpo);
    canvas.drawCircle(Offset(cx, pies - h * 0.57), h * 0.07, Paint()..color = AppColors.silver);
    final double manoY = pies - h * 0.3;
    canvas.drawLine(Offset(cx, pies - h * 0.42), Offset(cx - 24, manoY), cuerpo);
    canvas.drawLine(Offset(cx, pies - h * 0.42), Offset(cx + 24, manoY), cuerpo);
    // La cuerda: su punto bajo sube y baja con la vuelta.
    final double bajo = giro < 0.5 ? giro * 2 : (1 - giro) * 2; // 0 arriba, 1 abajo
    final double yCuerda = h * 0.06 + (suelo - h * 0.06) * bajo;
    final Path cuerda = Path()
      ..moveTo(cx - 24, manoY)
      ..quadraticBezierTo(cx, yCuerda * 2 - manoY, cx + 24, manoY);
    canvas.drawPath(cuerda,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = cerca > 0 ? AppColors.gold : tinta);
    canvas.drawLine(Offset(w * 0.18, suelo + 4), Offset(w * 0.82, suelo + 4),
        Paint()
          ..color = AppColors.border
          ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(covariant _CombaPainter old) => old.giro != giro || old.tinta != tinta;
}

// ── Suelo (posición) ────────────────────────────────────────────────────

class SueloGame extends StatefulWidget {
  final ValueChanged<double> alResolver;

  /// Solo para pruebas: cómo empieza a revolverse.
  final double? faseFija;
  const SueloGame({super.key, required this.alResolver, this.faseFija});

  static const Duration duracion = Duration(seconds: 6);
  static const double empujon = 0.3, franja = 0.3;

  @override
  State<SueloGame> createState() => _SueloGameState();
}

class _SueloGameState extends State<SueloGame> with SingleTickerProviderStateMixin {
  late final AnimationController _reloj = AnimationController(vsync: this, duration: SueloGame.duracion);
  late final double _fase = widget.faseFija ?? nuevoAzar().nextDouble() * 6.28;
  double _empuje = 0, _antes = 0, _dentro = 0;
  bool _acabado = false;

  /// Dónde está el peso: lo que se revuelve él menos lo que empujas tú.
  double get _donde {
    final double t = _reloj.value * SueloGame.duracion.inMilliseconds / 1000;
    final double el = 0.62 * sin(t * 1.9 + _fase) + 0.3 * sin(t * 4.3 + _fase * 2);
    return (el + _empuje).clamp(-1.0, 1.0);
  }

  @override
  void initState() {
    super.initState();
    _reloj.addListener(() {
      final double paso = _reloj.value - _antes;
      _antes = _reloj.value;
      if (_donde.abs() <= SueloGame.franja) _dentro += paso;
    });
    _reloj.addStatusListener((s) {
      if (s == AnimationStatus.completed) _termina();
    });
    _reloj.forward();
  }

  @override
  void dispose() {
    _reloj.dispose();
    super.dispose();
  }

  void _empuja(int lado) {
    if (_acabado) return;
    setState(() => _empuje = (_empuje + lado * SueloGame.empujon).clamp(-1.2, 1.2));
  }

  void _termina() {
    if (_acabado) return;
    _acabado = true;
    // Con aguantar tres cuartos del tiempo ya es perfecto.
    final double p = (_dentro / 0.75).clamp(0.0, 1.0);
    sfx(Sfx.impact);
    setState(() {});
    widget.alResolver(p);
  }

  @override
  Widget build(BuildContext context) {
    final Color tinta = AppTheme.skin.ink;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _Escena(
        instruccion: 'Que el peso no salga de la franja',
        alto: 120,
        child: AnimatedBuilder(
          animation: _reloj,
          builder: (_, _) => CustomPaint(
            size: Size.infinite,
            painter: _PesoPainter(donde: _donde, queda: 1 - _reloj.value, tinta: tinta),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: _BotonDeLado(
            texto: 'Izquierda', icono: Icons.arrow_back, alTocar: () => _empuja(-1), tinta: tinta)),
        const SizedBox(width: 8),
        Expanded(child: _BotonDeLado(
            texto: 'Derecha', icono: Icons.arrow_forward, alTocar: () => _empuja(1), tinta: tinta)),
      ]),
    ]);
  }
}

class _PesoPainter extends CustomPainter {
  final double donde, queda;
  final Color tinta;
  const _PesoPainter({required this.donde, required this.queda, required this.tinta});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width, h = size.height;
    final double cx = w / 2, medio = w * 0.42;
    canvas.drawRect(Rect.fromLTRB(cx - medio * SueloGame.franja, h * 0.16, cx + medio * SueloGame.franja, h * 0.74),
        Paint()..color = AppColors.gold.withValues(alpha: 0.28));
    canvas.drawLine(Offset(cx - medio, h * 0.45), Offset(cx + medio, h * 0.45),
        Paint()
          ..color = AppColors.border
          ..strokeWidth = 2);
    final bool bien = donde.abs() <= SueloGame.franja;
    final Offset c = Offset(cx + donde * medio, h * 0.45);
    canvas.drawCircle(c, h * 0.16, Paint()..color = bien ? AppColors.success : AppColors.danger);
    canvas.drawCircle(c, h * 0.06, Paint()..color = AppColors.bg);
    // Lo que queda de tiempo.
    canvas.drawRect(Rect.fromLTWH(w * 0.08, h * 0.86, w * 0.84 * queda, 5), Paint()..color = tinta);
  }

  @override
  bool shouldRepaint(covariant _PesoPainter old) => old.donde != donde || old.queda != queda || old.tinta != tinta;
}

// ── Esquiva ─────────────────────────────────────────────────────────────

class EsquivaGame extends StatefulWidget {
  final ValueChanged<double> alResolver;

  /// Solo para pruebas: por dónde viene el golpe (-1 izquierda, 1 derecha).
  final int? ladoFijo;
  const EsquivaGame({super.key, required this.alResolver, this.ladoFijo});

  @override
  State<EsquivaGame> createState() => _EsquivaGameState();
}

class _EsquivaGameState extends State<EsquivaGame> with SingleTickerProviderStateMixin {
  static const int _rapido = 160, _lento = 620;
  static const Duration _ventana = Duration(milliseconds: 1100);
  late final AnimationController _reloj = AnimationController(vsync: this, duration: _ventana);
  late final int _golpe = widget.ladoFijo ?? (nuevoAzar().nextBool() ? -1 : 1);
  late final int _amago = nuevoAzar().nextBool() ? -1 : 1;
  Timer? _espera;
  bool _lanzado = false;
  double? _resultado;

  @override
  void initState() {
    super.initState();
    _reloj.addStatusListener((s) {
      if (s == AnimationStatus.completed) _resuelve(0); // te come el golpe
    });
    _espera = Timer(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() => _lanzado = true);
      _reloj.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _espera?.cancel();
    _reloj.dispose();
    super.dispose();
  }

  void _resuelve(double p) {
    if (_resultado != null) return;
    _espera?.cancel();
    _reloj.stop();
    setState(() => _resultado = p);
    widget.alResolver(p);
  }

  void _apartate(int lado) {
    if (_resultado != null) return;
    // Hay que apartarse al lado contrario del golpe, y no antes de que salga.
    if (!_lanzado || lado == _golpe) {
      sfx(Sfx.punch);
      _resuelve(0);
      return;
    }
    final double ms = _reloj.value * _ventana.inMilliseconds;
    _resuelve(ms <= _rapido ? 1.0 : (ms >= _lento ? 0.0 : 1 - (ms - _rapido) / (_lento - _rapido)));
  }

  @override
  Widget build(BuildContext context) {
    final Color tinta = AppTheme.skin.ink;
    final int lado = _lanzado ? _golpe : _amago;
    final String texto = _resultado != null
        ? (_resultado == 0 ? 'Te ha comido' : _veredicto(_resultado!))
        : (_lanzado ? '¡Golpe por la ${_golpe < 0 ? 'izquierda' : 'derecha'}!' : 'Amaga…');
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _Escena(
        instruccion: 'Apártate al lado contrario del golpe',
        alto: 130,
        child: Stack(children: [
          AnimatedAlign(
            duration: Duration(milliseconds: _lanzado ? 90 : 240),
            alignment: Alignment(lado * (_lanzado ? 0.7 : 0.25), 0),
            child: Icon(Icons.sports_mma, size: 56,
                color: _lanzado ? AppTheme.rival : AppColors.muted),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Tx(texto.toUpperCase(), style: AppTheme.display(size: 16, color: AppColors.text)),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: _BotonDeLado(
            texto: 'Izquierda', icono: Icons.arrow_back, alTocar: () => _apartate(-1), tinta: tinta, activo: _lanzado)),
        const SizedBox(width: 8),
        Expanded(child: _BotonDeLado(
            texto: 'Derecha', icono: Icons.arrow_forward, alTocar: () => _apartate(1), tinta: tinta, activo: _lanzado)),
      ]),
    ]);
  }

}

/// Un botón grande de izquierda o derecha.
class _BotonDeLado extends StatelessWidget {
  final String texto;
  final IconData icono;
  final VoidCallback alTocar;
  final Color tinta;
  final bool activo;
  const _BotonDeLado(
      {required this.texto, required this.icono, required this.alTocar, required this.tinta, this.activo = true});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: alTocar,
      child: Container(
        height: 52,
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: AppColors.bg,
          shape: CorteBorder(
            cut: AppCut.chip,
            side: BorderSide(color: activo ? tinta : AppColors.border, width: activo ? 1.5 : 1),
          ),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icono, size: 16, color: AppColors.text),
          const SizedBox(width: 6),
          Tx(texto.toUpperCase(), style: AppTheme.display(size: 14)),
        ]),
      ),
    );
  }
}
