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
    final double r = h * 0.22;
    final Paint borde = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = const Color(0xFF111113);
    canvas.drawOval(Rect.fromCenter(center: c + Offset(0, r * 1.45), width: r * 1.6, height: r * 0.34),
        Paint()..color = const Color(0x66000000));
    // La muñeca y la almohadilla.
    final RRect muneca = RRect.fromRectAndRadius(Rect.fromCenter(center: c + Offset(0, r), width: r * 1.0, height: r * 0.8),
        Radius.circular(r * 0.2));
    canvas.drawRRect(muneca, Paint()..color = const Color(0xFF2A2830));
    canvas.drawRRect(muneca, borde);
    final Rect cuerpo = Rect.fromCenter(center: c, width: r * 2.0, height: r * 2.1);
    canvas.drawOval(cuerpo, Paint()..color = color);
    canvas.drawOval(cuerpo, borde);
    canvas.drawOval(cuerpo.deflate(r * 0.3), Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0x8C111113));
    canvas.drawCircle(c, r * 0.34, Paint()..color = const Color(0xFFF4F2EC));
    canvas.drawCircle(c, r * 0.15, Paint()..color = color);
    canvas.drawCircle(c + Offset(-r * 0.45, -r * 0.55), r * 0.16, Paint()..color = const Color(0x59FFFFFF));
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
    // El saco, que se balancea más cuanta más carga llevas.
    canvas.save();
    canvas.translate(w * 0.18, 0);
    canvas.rotate(valor * 0.32);
    final Paint cadena = Paint()
      ..strokeWidth = 2
      ..color = AppColors.silver;
    canvas.drawLine(Offset.zero, Offset(-w * 0.045, h * 0.22), cadena);
    canvas.drawLine(Offset.zero, Offset(w * 0.045, h * 0.22), cadena);
    final RRect saco = RRect.fromRectAndRadius(Rect.fromLTRB(-w * 0.055, h * 0.22, w * 0.055, h * 0.84), Radius.circular(w * 0.035));
    canvas.drawRRect(saco, Paint()..color = const Color(0xFF7A2326));
    canvas.drawRect(Rect.fromLTRB(-w * 0.055, h * 0.34, w * 0.055, h * 0.40), Paint()..color = const Color(0xFF111113));
    canvas.drawRect(Rect.fromLTRB(-w * 0.038, h * 0.42, -w * 0.018, h * 0.76), Paint()..color = const Color(0x40FFFFFF));
    canvas.drawRRect(saco, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = const Color(0xFF111113));
    canvas.restore();
    final Rect barra = Rect.fromLTRB(w * 0.44, h * 0.1, w * 0.62, h * 0.9);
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
            SizedBox(
              width: 120,
              height: 92,
              child: CustomPaint(painter: _RivalPainter(abierto: _abierto, tinta: tinta, color: AppTheme.rival)),
            ),
            const SizedBox(height: 4),
            Tx(texto.toUpperCase(),
                style: AppTheme.display(size: 20, color: _abierto ? AppColors.text : AppColors.muted)),
          ]),
        ),
      ),
    );
  }
}

/// El rival que tienes delante: con la guardia arriba o con ella ya abajo y el
/// hueco marcado.
class _RivalPainter extends CustomPainter {
  final bool abierto;
  final Color tinta, color;
  const _RivalPainter({required this.abierto, required this.tinta, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final double h = size.height * 0.98;
    final Offset pies = Offset(size.width / 2, size.height - 2);
    _lona(canvas, pies, h * 0.55, 0);
    _figura(canvas, pies, h, pantalon: color, guardia: abierto ? 0 : 1, doblado: abierto ? 0.2 : 1);
    if (!abierto) return;
    final Offset diana = pies + Offset(0, -h * 0.36);
    final Paint aro = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = tinta;
    canvas.drawCircle(diana, h * 0.14, aro);
    canvas.drawCircle(diana, h * 0.07, aro);
  }

  @override
  bool shouldRepaint(covariant _RivalPainter old) => old.abierto != abierto || old.tinta != tinta || old.color != color;
}

/// La lona bajo los pies, con la sombra que encoge al despegar ([alto] de 0 a 1).
void _lona(Canvas canvas, Offset centro, double ancho, double alto) {
  canvas.drawOval(Rect.fromCenter(center: centro, width: ancho * 2, height: ancho * 0.30),
      Paint()..color = const Color(0x14FFFFFF));
  canvas.drawOval(
      Rect.fromCenter(center: centro, width: ancho * (1.0 - 0.35 * alto), height: ancho * 0.16 * (1.0 - 0.35 * alto)),
      Paint()..color = Color.fromRGBO(0, 0, 0, 0.55 - 0.25 * alto));
}

/// El suelo, de lado: el rival boca arriba y tú montado encima. [inclina] te
/// echa el tronco a un lado o a otro.
void _montada(Canvas canvas, Offset base, double u, {required Color pantalon, required Color rival, required double inclina}) {
  Offset p(double x, double y) => base + Offset(x * u, y * u);
  void miembro(List<Offset> puntos, double grosor, Color color) {
    final Path via = Path()..moveTo(puntos.first.dx, puntos.first.dy);
    for (final Offset o in puntos.skip(1)) {
      via.lineTo(o.dx, o.dy);
    }
    final Paint linea = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(via, linea
      ..strokeWidth = grosor * u + 3
      ..color = _kTinta);
    canvas.drawPath(via, linea
      ..strokeWidth = grosor * u
      ..color = color);
  }

  void bola(Offset centro, double radio, Color color) {
    canvas.drawCircle(centro, radio * u + 1.5, Paint()..color = _kTinta);
    canvas.drawCircle(centro, radio * u, Paint()..color = color);
  }

  void cabeza(Offset centro) {
    bola(centro, 0.15, _kPiel);
    canvas.drawArc(Rect.fromCircle(center: centro, radius: u * 0.15), pi * 1.02, pi * 0.96, false, Paint()..color = _kPelo);
  }

  const Color suPiel = Color(0xFF8E6244), suSombra = Color(0xFF6E4A33);
  _lona(canvas, base + const Offset(0, 4), u * 1.15, 0);
  // El rival, boca arriba y de lado a lado, con las rodillas levantadas.
  miembro([p(0.44, -0.14), p(0.76, -0.44), p(1.02, -0.07)], 0.15, suSombra);
  miembro([p(-0.62, -0.13), p(0.24, -0.12)], 0.24, suPiel);
  miembro([p(0.22, -0.12), p(0.46, -0.13)], 0.26, rival);
  miembro([p(0.46, -0.13), p(0.84, -0.36), p(1.12, -0.04)], 0.15, suPiel);
  bola(p(-0.88, -0.15), 0.15, suPiel);
  // Tú: la pierna de atrás, el tronco y la cabeza.
  final Offset cadera = p(-0.04, -0.42), hombro = p(-0.14 + 0.36 * inclina, -0.92), rodilla = p(0.14, -0.01);
  miembro([cadera, p(0.3, -0.2), p(0.52, -0.06)], 0.15, _kSombra);
  miembro([cadera, hombro], 0.28, _kPiel);
  cabeza(hombro + Offset(-u * 0.07, -u * 0.22));
  // La de delante, clavada en la lona a su lado, con tu pantalón.
  miembro([cadera, rodilla, p(0.5, 0.01)], 0.17, _kPiel);
  miembro([cadera, Offset.lerp(cadera, rodilla, 0.6)!], 0.24, pantalon);
  // El brazo que le controla el pecho.
  final Offset mano = p(-0.5, -0.28);
  miembro([hombro + Offset(0, u * 0.03), Offset.lerp(hombro, mano, 0.5)! + Offset(-u * 0.14, 0), mano], 0.12, _kPiel);
  bola(mano, 0.095, pantalon);
}

const Color _kPiel = Color(0xFFC9936B), _kSombra = Color(0xFFA9754F), _kTinta = Color(0xFF111113), _kPelo = Color(0xFF2A1D16);

/// Un peleador de frente, por piezas y con su contorno: [guardia] de 0 (brazos
/// caídos) a 1 (tapado), [doblado] flexiona las piernas, [inclina] ladea el
/// tronco y [manos] las pone donde se diga.
void _figura(Canvas canvas, Offset pies, double h,
    {required Color pantalon, double guardia = 1, double doblado = 0, double inclina = 0, (Offset, Offset)? manos, bool guantes = true}) {
  const Color piel = _kPiel, sombra = _kSombra, tinta = _kTinta, pelo = _kPelo;
  final double baja = h * 0.05 * doblado;
  final double dx = inclina * h * 0.16;
  Offset p(double x, double y) => pies + Offset(x * h, y * h);
  Offset arriba(double x, double y) => pies + Offset(x * h + dx, y * h + baja);
  void miembro(Offset a, Offset b, Offset c, double grosor, Color color) {
    final Path via = Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..lineTo(c.dx, c.dy);
    final Paint linea = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(via, linea
      ..strokeWidth = grosor * h + 3
      ..color = tinta);
    canvas.drawPath(via, linea
      ..strokeWidth = grosor * h
      ..color = color);
  }

  // Piernas.
  for (final double l in const [-1.0, 1.0]) {
    miembro(p(l * 0.065, -0.46) + Offset(dx * 0.4, baja), p(l * (0.10 + 0.03 * doblado), -0.24) + Offset(0, baja * 0.5),
        p(l * 0.12, -0.02), 0.085, piel);
  }
  // Tronco.
  final Path tronco = Path()
    ..moveTo(arriba(-0.15, -0.74).dx, arriba(-0.15, -0.74).dy)
    ..quadraticBezierTo(arriba(0, -0.80).dx, arriba(0, -0.80).dy, arriba(0.15, -0.74).dx, arriba(0.15, -0.74).dy)
    ..lineTo(arriba(0.085, -0.47).dx - dx * 0.6, arriba(0.085, -0.47).dy)
    ..lineTo(arriba(-0.085, -0.47).dx - dx * 0.6, arriba(-0.085, -0.47).dy)
    ..close();
  canvas.drawPath(tronco, Paint()..color = piel);
  canvas.drawPath(tronco, Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2
    ..strokeJoin = StrokeJoin.round
    ..color = tinta);
  canvas.drawLine(arriba(0, -0.70), arriba(0, -0.52) - Offset(dx * 0.5, 0), Paint()
    ..strokeWidth = 1.5
    ..color = sombra);
  // El pantalón, con su cinturilla.
  final Offset cad = Offset(dx * 0.4, baja);
  final Path corto = Path()
    ..moveTo(p(-0.095, -0.50).dx + cad.dx, p(-0.095, -0.50).dy + cad.dy)
    ..lineTo(p(0.095, -0.50).dx + cad.dx, p(0.095, -0.50).dy + cad.dy)
    ..lineTo(p(0.145, -0.31).dx + cad.dx, p(0.145, -0.31).dy + cad.dy)
    ..lineTo(p(0.025, -0.30).dx + cad.dx, p(0.025, -0.30).dy + cad.dy)
    ..lineTo(p(0, -0.39).dx + cad.dx, p(0, -0.39).dy + cad.dy)
    ..lineTo(p(-0.025, -0.30).dx + cad.dx, p(-0.025, -0.30).dy + cad.dy)
    ..lineTo(p(-0.145, -0.31).dx + cad.dx, p(-0.145, -0.31).dy + cad.dy)
    ..close();
  canvas.drawPath(corto, Paint()..color = pantalon);
  canvas.drawPath(corto, Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2
    ..strokeJoin = StrokeJoin.round
    ..color = tinta);
  canvas.drawLine(p(-0.095, -0.48) + cad, p(0.095, -0.48) + cad, Paint()
    ..strokeWidth = h * 0.03
    ..color = tinta);
  // Cabeza.
  final Offset cabeza = arriba(0, -0.885) + Offset(dx * 0.25, 0);
  final double r = h * 0.095;
  canvas.drawCircle(cabeza, r + 1.5, Paint()..color = tinta);
  canvas.drawCircle(cabeza, r, Paint()..color = piel);
  canvas.drawArc(Rect.fromCircle(center: cabeza, radius: r), pi * 1.02, pi * 0.96, false, Paint()..color = pelo);
  final Paint ojo = Paint()..color = tinta;
  canvas.drawCircle(cabeza + Offset(-r * 0.36, r * 0.08), r * 0.11, ojo);
  canvas.drawCircle(cabeza + Offset(r * 0.36, r * 0.08), r * 0.11, ojo);
  // Brazos y guantes, por delante.
  final double g = guardia.clamp(0.0, 1.0);
  final List<Offset> puntas = manos != null
      ? [manos.$1, manos.$2]
      : [
          for (final double l in const [-1.0, 1.0]) Offset.lerp(arriba(l * 0.19, -0.43), arriba(l * 0.075, -0.79), g)!,
        ];
  for (int i = 0; i < 2; i++) {
    final double l = i == 0 ? -1 : 1;
    final Offset codo = Offset.lerp(arriba(l * 0.21, -0.58), arriba(l * 0.17, -0.56), g)!;
    miembro(arriba(l * 0.14, -0.73), codo, puntas[i], 0.062, piel);
    final double rg = h * (guantes ? 0.052 : 0.036);
    canvas.drawCircle(puntas[i], rg + 1.5, Paint()..color = tinta);
    canvas.drawCircle(puntas[i], rg, Paint()..color = guantes ? pantalon : piel);
    canvas.drawCircle(puntas[i] + Offset(-rg * 0.3, -rg * 0.3), rg * 0.28, Paint()..color = const Color(0x59FFFFFF));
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
    final double cx = w / 2, suelo = h * 0.90;
    // Salta justo cuando pasa la cuerda.
    final double cerca = (1 - (giro - 0.5).abs() / 0.18).clamp(0.0, 1.0);
    final double salto = cerca * h * 0.12;
    final double alto = h * 0.72;
    final Offset pies = Offset(cx, suelo - salto);
    _lona(canvas, Offset(cx, suelo), alto * 0.55, cerca);
    // Las dos empuñaduras, a la altura de la cadera.
    final Offset izq = pies + Offset(-alto * 0.27, -alto * 0.47), der = pies + Offset(alto * 0.27, -alto * 0.47);
    // La cuerda: su punto bajo sube y baja con la vuelta.
    final double bajo = giro < 0.5 ? giro * 2 : (1 - giro) * 2; // 0 arriba, 1 abajo
    final double yCuerda = h * 0.04 + (suelo + 2 - h * 0.04) * bajo;
    final Path cuerda = Path()
      ..moveTo(izq.dx, izq.dy)
      ..cubicTo(cx - alto * 0.62, yCuerda * 1.33 - izq.dy * 0.33, cx + alto * 0.62, yCuerda * 1.33 - der.dy * 0.33, der.dx, der.dy);
    final bool delante = giro < 0.5;
    void pintaCuerda() {
      final Paint linea = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(cuerda, linea
        ..strokeWidth = delante ? 6 : 4
        ..color = const Color(0xFF111113));
      canvas.drawPath(cuerda, linea
        ..strokeWidth = delante ? 3.5 : 2
        ..color = cerca > 0 ? AppColors.gold : tinta.withValues(alpha: delante ? 1 : 0.6));
    }

    if (!delante) pintaCuerda();
    _figura(canvas, pies, alto, pantalon: tinta, doblado: cerca > 0 ? 0 : 0.5, manos: (izq, der), guantes: false);
    if (delante) pintaCuerda();
    // Los mangos.
    final Paint mango = Paint()
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..color = AppColors.silver;
    canvas.drawLine(izq, izq + const Offset(-6, 3), mango);
    canvas.drawLine(der, der + const Offset(6, 3), mango);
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
        alto: 180,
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
    canvas.drawRect(Rect.fromLTRB(cx - medio * SueloGame.franja, h * 0.04, cx + medio * SueloGame.franja, h * 0.22),
        Paint()..color = AppColors.gold.withValues(alpha: 0.28));
    canvas.drawLine(Offset(cx - medio, h * 0.13), Offset(cx + medio, h * 0.13),
        Paint()
          ..color = AppColors.border
          ..strokeWidth = 2);
    final bool bien = donde.abs() <= SueloGame.franja;
    final Color color = bien ? AppColors.success : AppColors.danger;
    final Offset c = Offset(cx + donde * medio, h * 0.13);
    canvas.drawCircle(c, h * 0.065, Paint()..color = color);
    canvas.drawCircle(c, h * 0.024, Paint()..color = AppColors.bg);
    // Tú montado encima: el tronco se te va con el peso.
    _montada(canvas, Offset(cx, h * 0.83), h * 0.42, pantalon: color, rival: AppTheme.rival, inclina: donde.clamp(-1.0, 1.0));
    // Lo que queda de tiempo.
    canvas.drawRect(Rect.fromLTWH(w * 0.08, h * 0.92, w * 0.84 * queda, 5), Paint()..color = tinta);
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
          const Align(
            alignment: Alignment(0, -0.55),
            child: SizedBox(width: 80, height: 84, child: CustomPaint(painter: _TuFiguraPainter())),
          ),
          AnimatedAlign(
            duration: Duration(milliseconds: _lanzado ? 90 : 240),
            alignment: Alignment(lado * (_lanzado ? 0.42 : 0.8), -0.35),
            child: SizedBox(
              width: 62,
              height: 48,
              child: CustomPaint(painter: _GuantePainter(lado: lado, color: _lanzado ? AppTheme.rival : AppColors.muted)),
            ),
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

/// Tú, en guardia, mientras el guante decide por dónde entra.
class _TuFiguraPainter extends CustomPainter {
  const _TuFiguraPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Offset pies = Offset(size.width / 2, size.height - 2);
    _lona(canvas, pies, size.height * 0.5, 0);
    _figura(canvas, pies, size.height * 0.98, pantalon: AppTheme.skin.primary, doblado: 0.6);
  }

  @override
  bool shouldRepaint(covariant _TuFiguraPainter old) => false;
}

/// El guante que viene: [lado] -1 entra por la izquierda, 1 por la derecha.
class _GuantePainter extends CustomPainter {
  final int lado;
  final Color color;
  const _GuantePainter({required this.lado, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width, h = size.height;
    canvas.save();
    if (lado > 0) {
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }
    // Las estelas del golpe, por detrás.
    final Paint estela = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.5
      ..color = color.withValues(alpha: 0.55);
    for (final double y in const [0.28, 0.5, 0.72]) {
      canvas.drawLine(Offset(0, h * y), Offset(w * (y == 0.5 ? 0.24 : 0.18), h * y), estela);
    }
    final Path guante = Path()
      ..moveTo(w * 0.34, h * 0.22)
      ..cubicTo(w * 0.52, -h * 0.02, w * 1.02, h * 0.06, w * 0.97, h * 0.50)
      ..cubicTo(w * 0.93, h * 0.94, w * 0.58, h * 1.0, w * 0.36, h * 0.80)
      ..close();
    final Path muneca = Path()
      ..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.22, h * 0.24, w * 0.38, h * 0.78), Radius.circular(h * 0.08)));
    final Paint borde = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFF111113);
    canvas.drawPath(guante, Paint()..color = color);
    canvas.drawPath(guante, borde);
    canvas.drawArc(Rect.fromLTRB(w * 0.46, h * 0.46, w * 0.86, h * 0.90), pi * 1.05, pi * 0.8, false, borde);
    canvas.drawCircle(Offset(w * 0.78, h * 0.28), h * 0.09, Paint()..color = const Color(0x66FFFFFF));
    canvas.drawPath(muneca, Paint()..color = const Color(0xFFF4F2EC));
    canvas.drawPath(muneca, borde);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GuantePainter old) => old.lado != lado || old.color != color;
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
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icono, size: 16, color: AppColors.text),
            const SizedBox(width: 6),
            Tx(texto.toUpperCase(), style: AppTheme.display(size: 14)),
          ]),
        ),
      ),
    );
  }
}
