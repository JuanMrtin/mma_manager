// Transiciones de página, traídas de Draft to Glory.
//
// Estilo "retransmisión": la pantalla nueva entra con un corte rápido —sube
// unos píxeles, se aclara y se asienta— y la que se queda debajo se hunde un
// poco y se oscurece, como un cambio de plano en la realización. Es corta a
// propósito (260 ms): el juego se navega mucho y una transición larga cansa.
//
// Respeta "reducir movimiento": con la accesibilidad activada solo hay un
// fundido, sin desplazamiento ni escala.
import 'package:flutter/material.dart';

class BroadcastPageTransitionsBuilder extends PageTransitionsBuilder {
  const BroadcastPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final enter = CurvedAnimation(
        parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
    final under = CurvedAnimation(parent: secondaryAnimation, curve: Curves.easeInOut);

    if (reduce) return FadeTransition(opacity: enter, child: child);

    return FadeTransition(
      // Sin esto, una ruta que se queda debajo se vería a través de la nueva.
      opacity: Tween<double>(begin: 0, end: 1)
          .animate(CurvedAnimation(parent: animation, curve: const Interval(0, 0.7))),
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.035), end: Offset.zero)
            .animate(enter),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.985, end: 1).animate(enter),
          child: ScaleTransition(
            // La pantalla que queda debajo se hunde un pelín cuando entra otra.
            scale: Tween<double>(begin: 1, end: 0.97).animate(under),
            child: FadeTransition(
              opacity: Tween<double>(begin: 1, end: 0.6).animate(under),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Un único tema para todas las plataformas.
const PageTransitionsTheme kBroadcastPageTransitions = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: BroadcastPageTransitionsBuilder(),
    TargetPlatform.iOS: BroadcastPageTransitionsBuilder(),
    TargetPlatform.windows: BroadcastPageTransitionsBuilder(),
    TargetPlatform.macOS: BroadcastPageTransitionsBuilder(),
    TargetPlatform.linux: BroadcastPageTransitionsBuilder(),
    TargetPlatform.fuchsia: BroadcastPageTransitionsBuilder(),
  },
);
