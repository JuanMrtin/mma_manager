// El arranque: del icono que pinta Android al inicio, sin corte. El emblema está
// donde lo deja la pantalla nativa, coge impulso, golpea (la tinta se abre en
// octógono y deja ver el fuego) y se va a su sitio; entonces entran el título y
// los botones. Una sola pasada, se salta tocando y, con "reducir movimiento", no
// hay animación.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'sfx_service.dart';
import 'theme/app_theme.dart';
import 'theme/marca.dart';

/// Lo que mide el emblema en la pantalla nativa de arranque, medido en Android
/// (tool/icon/build_marca.py).
const double kEmblemaDeArranque = 155;

class Arranque extends StatefulWidget {
  /// Se puede empezar: lo de debajo ya está montado.
  final bool listo;

  /// Dónde acaba el emblema.
  final GlobalKey destino;

  /// Pinta lo de debajo: t va de 0 a 1 en toda la secuencia.
  final Widget Function(BuildContext context, Animation<double> t, bool acabado) builder;

  const Arranque({super.key, required this.listo, required this.destino, required this.builder});

  @override
  State<Arranque> createState() => _ArranqueState();
}

class _ArranqueState extends State<Arranque> with TickerProviderStateMixin {
  static const Duration _dura = Duration(milliseconds: 1750);
  late final AnimationController _c = AnimationController(vsync: this, duration: _dura);

  /// Avanza por fotogramas, como mucho 34 ms en cada uno: en un móvil que va
  /// cargado al abrir la app, por reloj se perdería media animación.
  Ticker? _reloj;
  Duration _antes = Duration.zero;
  int _fluidos = 0, _fotogramas = 0;

  void _avanza(Duration ahora) {
    final int dt = (ahora - _antes).inMilliseconds;
    _antes = ahora;
    // Empieza cuando ya va fluido (o tras medio segundo largo de fotogramas).
    _fotogramas++;
    if (dt <= 50) _fluidos++;
    if (_fluidos < 4 && _fotogramas < 25) return;
    _c.value = math.min(1, _c.value + math.min(dt, 34) / _dura.inMilliseconds);
    if (_c.value >= 1) _reloj?.stop();
  }
  bool _golpeado = false;
  bool _empezado = false;

  static const double _golpe = 0.34;

  /// Con qué tamaño se pinta: se escala desde aquí.
  static const double _base = 260;

  @override
  void initState() {
    super.initState();
    _c.addListener(() {
      if (!_golpeado && _c.value >= _golpe && _c.value < 0.9) {
        _golpeado = true;
        sfx(Sfx.impact);
        Haptics.hito();
      }
    });
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) setState(() {});
    });
    _quizaEmpezar();
  }

  @override
  void didUpdateWidget(covariant Arranque old) {
    super.didUpdateWidget(old);
    _quizaEmpezar();
  }

  void _quizaEmpezar() {
    if (_empezado || !widget.listo) return;
    _empezado = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
        _c.value = 1;
        setState(() {});
      } else {
        _reloj = createTicker(_avanza)..start();
      }
    });
  }

  @override
  void dispose() {
    _reloj?.dispose();
    _c.dispose();
    super.dispose();
  }

  Rect? get _sitio {
    final RenderObject? r = widget.destino.currentContext?.findRenderObject();
    if (r is! RenderBox || !r.hasSize) return null;
    final RenderObject? yo = context.findRenderObject();
    // Con las esquinas: lo de dentro puede ir escalado para que quepa.
    final Offset a = r.localToGlobal(Offset.zero, ancestor: yo);
    final Offset b = r.localToGlobal(r.size.bottomRight(Offset.zero), ancestor: yo);
    return Rect.fromPoints(a, b);
  }

  double _tramo(double de, double a, Curve curva) =>
      curva.transform(((_c.value - de) / (a - de)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final bool acabado = _c.isCompleted;
    final Widget debajo = widget.builder(context, _c, acabado);
    if (acabado) return debajo;
    return Stack(fit: StackFit.expand, children: [
      debajo,
      Positioned.fill(
        child: GestureDetector(
          key: const Key('saltarArranque'),
          behavior: HitTestBehavior.opaque,
          onTap: _empezado
              ? () {
                  _reloj?.stop();
                  _c.animateTo(1, duration: AppMotion.quick);
                }
              : null,
          child: AnimatedBuilder(
            animation: _c,
            // Se pinta una vez; luego solo se mueve y se escala.
            child: const RepaintBoundary(child: Emblema(lado: _base)),
            builder: (context, emblema) => LayoutBuilder(builder: (context, caja) {
              final Size s = caja.biggest;
              final Offset centro = s.center(Offset.zero);
              // Impulso, golpe y asentarse.
              final double impulso = _tramo(0.10, 0.28, Curves.easeOut);
              final double pega = _tramo(0.28, _golpe, Curves.easeIn);
              final double asienta = _tramo(_golpe, 0.56, Curves.elasticOut);
              final double vuelo = _tramo(0.58, 0.82, Curves.easeInOutCubic);
              double escala = 1 - 0.16 * impulso + 0.46 * pega;
              if (_c.value >= _golpe) escala = 1.30 - 0.22 * asienta;
              final Rect? sitio = _sitio;
              Offset c = centro;
              double lado = kEmblemaDeArranque * escala;
              if (sitio != null && vuelo > 0) {
                c = Offset.lerp(centro, sitio.center, vuelo)!;
                lado = lado + (sitio.width - lado) * vuelo;
              }
              // Un temblor corto, al golpear.
              final double tiembla = _c.value < _golpe ? 0 : 1 - _tramo(_golpe, 0.52, Curves.easeOut);
              c += Offset(math.sin(_c.value * 260) * 7 * tiembla, math.cos(_c.value * 210) * 4 * tiembla);
              return Stack(clipBehavior: Clip.hardEdge, children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _TelonDeTinta(
                      abre: _tramo(_golpe, 0.66, Curves.easeOutCubic),
                      estalla: _c.value < _golpe ? 0 : _tramo(_golpe, 0.56, Curves.easeOut),
                      centro: centro,
                    ),
                  ),
                ),
                Positioned(
                  left: c.dx - _base / 2,
                  top: c.dy - _base / 2,
                  child: Transform.rotate(
                    angle: -0.10 * impulso * (1 - pega) + 0.05 * tiembla,
                    child: Transform.scale(scale: lado / _base, child: emblema),
                  ),
                ),
              ]);
            }),
          ),
        ),
      ),
    ]);
  }
}

/// La tinta, que se abre en octógono desde el golpe, con el canto de oro, y el
/// estallido de detrás del puño.
class _TelonDeTinta extends CustomPainter {
  final double abre;
  final double estalla;
  final Offset centro;
  const _TelonDeTinta({required this.abre, required this.estalla, required this.centro});

  @override
  void paint(Canvas canvas, Size s) {
    final double maximo = s.longestSide * 1.15;
    if (abre < 1) {
      final Path tinta = Path()..addRect(Offset.zero & s);
      if (abre <= 0) {
        canvas.drawPath(tinta, Paint()..color = AppColors.bg);
      } else {
        // Rellenos con hueco, sin combinar trazados ni trazos gordos: barato para
        // la GPU de cualquier móvil.
        final double r = maximo * abre, canto = 22 * (1 - abre) + 4;
        canvas.drawPath(
          tinta
            ..addPath(Marca.octogono(centro, r), Offset.zero)
            ..fillType = PathFillType.evenOdd,
          Paint()..color = AppColors.bg,
        );
        canvas.drawPath(
          Path()
            ..addPath(Marca.octogono(centro, r), Offset.zero)
            ..addPath(Marca.octogono(centro, math.max(0, r - canto)), Offset.zero)
            ..fillType = PathFillType.evenOdd,
          Paint()..color = AppColors.gold.withValues(alpha: 1 - abre),
        );
      }
    }
    if (estalla > 0 && estalla < 1) {
      for (final (double r, Color c) in [
        (1.0, Marca.tinta),
        (0.92, AppColors.gold),
        (0.74, const Color(0xFFFF3427)),
      ]) {
        canvas.drawPath(
          _estallido(centro, (120 + 120 * estalla) * r),
          Paint()..color = c.withValues(alpha: 1 - estalla * estalla),
        );
      }
    }
  }

  static Path _estallido(Offset c, double r) {
    final p = Path();
    for (int i = 0; i < 28; i++) {
      final double radio = (i.isEven ? r : r * 0.66) * (i % 4 == 0 ? 1.14 : 1);
      final double a = math.pi * i / 14 + 0.07;
      final o = Offset(c.dx + radio * math.cos(a), c.dy + radio * math.sin(a));
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    return p..close();
  }

  @override
  bool shouldRepaint(covariant _TelonDeTinta o) => o.abre != abre || o.estalla != estalla || o.centro != centro;
}

/// Entra desde [de] hasta [a] de la secuencia: desde un lado ([lado]) o desde
/// abajo ([sube]). No escala: el texto se volvería a dibujar a cada tamaño.
class EntraEnArranque extends StatelessWidget {
  final Animation<double> t;
  final double de, a;
  final double lado;
  final double sube;
  final Widget child;
  const EntraEnArranque(
      {super.key, required this.t, required this.de, required this.a, this.lado = 0, this.sube = 0, required this.child});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: t,
        child: child,
        builder: (_, hijo) {
          final double v = Curves.easeOutCubic.transform(((t.value - de) / (a - de)).clamp(0.0, 1.0));
          // Sin transparencia: viene de fuera de la pantalla.
          return Visibility(
            visible: v > 0,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: Transform.translate(offset: Offset(lado * (1 - v), sube * (1 - v)), child: hijo),
          );
        },
      );
}
