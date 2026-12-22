// Celebración de un cinturón, traída de Draft to Glory: confeti pintado a mano y
// los fuegos artificiales de `assets/animations/fireworks.json` (MIT, del propio
// repositorio del paquete `lottie`).
//
// Se reproduce una vez y nunca tapa nada: los toques pasan a través y, con
// "reducir movimiento", no se pinta en absoluto. Lo que se celebra ya está
// escrito en la pantalla de debajo.

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../azar.dart';
import '../sfx_service.dart';
import '../theme/app_theme.dart';

class ConfettiOverlay extends StatefulWidget {
  final Widget child;
  final bool trigger;

  const ConfettiOverlay({super.key, required this.child, required this.trigger});

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _Particula {
  final double x;
  final double y;
  final double velocidad;
  final double deriva;
  final double giro;
  final double velocidadGiro;
  final Color color;
  final double lado;

  const _Particula({
    required this.x,
    required this.y,
    required this.velocidad,
    required this.deriva,
    required this.giro,
    required this.velocidadGiro,
    required this.color,
    required this.lado,
  });
}

class _ConfettiOverlayState extends State<ConfettiOverlay> with SingleTickerProviderStateMixin {
  static const int _cuantas = 60;
  static const _colores = [AppColors.gold, AppColors.chalk, AppColors.cageRed, AppColors.success];

  late final AnimationController _ctrl;
  final List<_Particula> _particulas = [];
  final _rng = nuevoAzar();
  bool _lanzado = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 3));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.trigger && !_lanzado) _lanzar();
  }

  @override
  void didUpdateWidget(covariant ConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger && !oldWidget.trigger) _lanzar();
  }

  void _lanzar() {
    _lanzado = true;
    sfx(Sfx.levelUp);
    Haptics.hito();
    if (MediaQuery.disableAnimationsOf(context)) return;
    _particulas
      ..clear()
      ..addAll(List.generate(
        _cuantas,
        (_) => _Particula(
          x: _rng.nextDouble(),
          y: -_rng.nextDouble() * 0.3,
          velocidad: 0.3 + _rng.nextDouble() * 0.5,
          deriva: (_rng.nextDouble() - 0.5) * 0.3,
          giro: _rng.nextDouble() * 6.28,
          velocidadGiro: (_rng.nextDouble() - 0.5) * 8,
          color: _colores[_rng.nextInt(_colores.length)],
          lado: 4 + _rng.nextDouble() * 5,
        ),
      ));
    _ctrl.forward(from: 0);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(child: widget.child),
        AnimatedBuilder(
          animation: _ctrl,
          builder: (_, _) {
            if (!_ctrl.isAnimating) return const SizedBox.shrink();
            return Positioned.fill(
              child: IgnorePointer(
                child: Stack(children: [
                  Positioned(
                    top: -40,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Lottie.asset(
                        'assets/animations/fireworks.json',
                        repeat: false,
                        width: 420,
                        height: 420,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: CustomPaint(painter: _ConfetiPainter(_particulas, _ctrl.value)),
                  ),
                ]),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ConfetiPainter extends CustomPainter {
  final List<_Particula> particulas;
  final double t;

  _ConfetiPainter(this.particulas, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final double opacidad = (1 - t).clamp(0.0, 1.0);
    for (final p in particulas) {
      final double y = (p.y + p.velocidad * t) * size.height;
      if (y < -20 || y > size.height + 20) continue;
      canvas.save();
      canvas.translate((p.x + p.deriva * t) * size.width, y);
      canvas.rotate(p.giro + p.velocidadGiro * t);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: p.lado, height: p.lado * 1.6),
        Paint()..color = p.color.withValues(alpha: opacidad),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfetiPainter oldDelegate) => true;
}
