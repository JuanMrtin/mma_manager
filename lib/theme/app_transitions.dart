// Transiciones de página: el corte. La pantalla nueva entra barrida por una
// diagonal de tinta con canto de oro, como el corte del cartel, y la que se
// queda debajo se hunde y se oscurece. Es corta a propósito: el juego se navega
// mucho. Al volver, el barrido va al revés.
//
// Respeta "reducir movimiento": con la accesibilidad activada solo hay un
// fundido, sin desplazamiento ni barrido.
import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'marca.dart';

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
    return _Corte(entra: animation, debajo: secondaryAnimation, child: child);
  }
}

// El primer fotograma de una pantalla nueva es el caro: se construye entera.
// Si el barrido arrancase ahí, el tirón se comería su comienzo y se vería a
// saltos. Así que espera ese primer instante (un 12 % del tiempo, dos o tres
// fotogramas) y después corre limpio. Al volver pasa lo mismo con la pantalla
// de debajo, que se repinta con lo que haya cambiado.
const Curve _salida = Interval(0.12, 1, curve: Curves.easeOutCubic);
const Curve _ida = Interval(0.12, 1, curve: Curves.easeInOut);
const Curve _vuelta = Interval(0, 0.88, curve: Curves.easeInCubic);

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
      canvas.drawRect(Offset.zero & s, Paint()..color = Colors.black.withValues(alpha: 0.45 * d));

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

/// El filo: tinta, oro y tinta.
class _Filo extends CustomPainter {
  final double v;
  const _Filo(this.v);

  @override
  void paint(Canvas canvas, Size s) {
    final double caida = s.height * 0.22, x = _x(s, v);
    for (final (double dx, double ancho, Color c) in [
      (0.0, 26.0, Marca.tinta),
      (-2.0, 6.0, AppColors.gold),
      (-15.0, 3.0, AppColors.gold.withValues(alpha: 0.55)),
    ]) {
      canvas.drawLine(
        Offset(x + dx, 0),
        Offset(x - caida + dx, s.height),
        Paint()
          ..color = c
          ..strokeWidth = ancho,
      );
    }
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
