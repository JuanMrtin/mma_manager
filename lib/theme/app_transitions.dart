// Transiciones de página: el corte. La pantalla nueva entra barrida por una
// diagonal de acero con un hilo de luz de oro, la del foco del pabellón, y su
// canto proyecta sombra; la que se queda debajo se hunde a negro. Es corta a propósito: el juego se navega
// mucho. Al volver, el barrido va al revés.
//
// Respeta "reducir movimiento": con la accesibilidad activada solo hay un
// fundido, sin desplazamiento ni barrido.
import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'sin_tiron.dart';

class CortePageTransitionsBuilder extends PageTransitionsBuilder {
  const CortePageTransitionsBuilder();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 300);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 230);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut, reverseCurve: Curves.easeIn), child: child);
    }
    return SinTiron(
      entra: animation,
      debajo: secondaryAnimation,
      builder: (_, entra, debajo) => _Corte(entra: entra, debajo: debajo, child: child),
    );
  }
}

// El primer fotograma de una pantalla nueva es el caro: se construye entera.
// El barrido no arranca hasta que está pintado (sin_tiron.dart).
const Curve _salida = Curves.easeOutCubic;
const Curve _ida = Curves.easeInOut;
const Curve _vuelta = Curves.easeInCubic;

class _Corte extends StatelessWidget {
  final Animation<double> entra;
  final Animation<double> debajo;
  final Widget child;
  const _Corte({required this.entra, required this.debajo, required this.child});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: Listenable.merge([entra, debajo]),
        child: child,
        builder: (context, hijo) {
          final double d = (debajo.status == AnimationStatus.reverse ? _vuelta : _ida).transform(debajo.value);
          // Siempre los mismos widgets alrededor: así la pantalla no pierde su estado.
          final bool barriendo = entra.value < 1;
          final double v = entra.status == AnimationStatus.reverse
              ? _vuelta.transform(entra.value)
              : _salida.transform(entra.value);
          return CustomPaint(
            foregroundPainter: barriendo && v > 0 ? _Filo(v) : null,
            child: ClipPath(
              clipBehavior: barriendo ? Clip.hardEdge : Clip.none,
              clipper: _Barrido(v),
              child: Transform.translate(
                offset: Offset(-22 * d + 18 * (1 - v), 0),
                // Pintado encima y solo mientras hace falta: un filtro de color
                // sería una capa más en cada fotograma, también en reposo.
                child: CustomPaint(foregroundPainter: d > 0 ? _Sombra(d) : null, child: hijo),
              ),
            ),
          );
        },
      );
}

/// La que se queda debajo, a oscuras.
class _Sombra extends CustomPainter {
  final double d;
  const _Sombra(this.d);

  @override
  void paint(Canvas canvas, Size s) =>
      canvas.drawRect(Offset.zero & s, Paint()..color = Colors.black.withValues(alpha: 0.6 * d));

  @override
  bool shouldRepaint(covariant _Sombra o) => o.d != d;

  // No se come los toques.
  @override
  bool hitTest(Offset position) => false;
}

/// Dónde va el corte, de derecha a izquierda.
double _x(Size s, double v) {
  final double caida = s.height * 0.22;
  return (s.width + caida) * (1 - v);
}

class _Barrido extends CustomClipper<Path> {
  final double v;
  const _Barrido(this.v);

  @override
  Path getClip(Size s) {
    if (v >= 1) return Path()..addRect(Offset.zero & s);
    final double caida = s.height * 0.22, x = _x(s, v);
    return Path()
      ..moveTo(x, 0)
      ..lineTo(s.width + 1, 0)
      ..lineTo(s.width + 1, s.height)
      ..lineTo(x - caida, s.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant _Barrido o) => o.v != v;
}

/// El filo: acero, con un hilo de luz de oro que brilla, y la sombra que su
/// canto echa sobre la pantalla que entra.
class _Filo extends CustomPainter {
  final double v;
  const _Filo(this.v);

  static const Color _acero = Color(0xFF2B2B30);
  static const Color _luz = Color(0xFFFFF1C9);

  @override
  void paint(Canvas canvas, Size s) {
    final double caida = s.height * 0.22, x = _x(s, v);
    Offset a(double dx) => Offset(x + dx, 0);
    Offset b(double dx) => Offset(x - caida + dx, s.height);
    // La sombra del canto, sobre la que entra (a la derecha del corte).
    const double sombra = 70;
    canvas.drawPath(
      Path()
        ..moveTo(x, 0)
        ..lineTo(x + sombra, 0)
        ..lineTo(x - caida + sombra, s.height)
        ..lineTo(x - caida, s.height)
        ..close(),
      Paint()
        ..shader = LinearGradient(
          colors: [Colors.black.withValues(alpha: 0.55), Colors.black.withValues(alpha: 0)],
        ).createShader(Rect.fromLTWH(x - caida * 0.5, 0, sombra, s.height)),
    );
    // El acero.
    canvas.drawLine(a(0), b(0), Paint()
      ..color = _acero
      ..strokeWidth = 16);
    canvas.drawLine(a(-7), b(-7), Paint()
      ..color = const Color(0xFF5A5A62)
      ..strokeWidth = 1.5);
    // El hilo de luz y su halo.
    // El halo, en capas y sin desenfoque: difuminar una línea de lado a lado en
    // cada fotograma es lo más caro del barrido en un móvil modesto.
    for (final (double ancho, double alfa) in const [(22, 0.10), (15, 0.16), (9, 0.30)]) {
      canvas.drawLine(a(3), b(3), Paint()
        ..color = AppColors.gold.withValues(alpha: alfa)
        ..strokeWidth = ancho);
    }
    canvas.drawLine(a(3), b(3), Paint()
      ..color = _luz
      ..strokeWidth = 2.2);
    // Una ascua detrás, en la que se va.
    canvas.drawLine(a(-16), b(-16), Paint()
      ..color = AppColors.gold.withValues(alpha: 0.35)
      ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(covariant _Filo o) => o.v != v;

  @override
  bool hitTest(Offset position) => false;
}

/// Un único tema para todas las plataformas.
const PageTransitionsTheme kBroadcastPageTransitions = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: CortePageTransitionsBuilder(),
    TargetPlatform.iOS: CortePageTransitionsBuilder(),
    TargetPlatform.windows: CortePageTransitionsBuilder(),
    TargetPlatform.macOS: CortePageTransitionsBuilder(),
    TargetPlatform.linux: CortePageTransitionsBuilder(),
    TargetPlatform.fuchsia: CortePageTransitionsBuilder(),
  },
);
