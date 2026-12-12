// Piezas de animación, de Draft to Glory.
//
// REGLA que siguen todas: son de UNA SOLA PASADA, nunca bucles. Un
// `AnimationController..repeat()` deja un ticker vivo para siempre: gasta
// batería con la pantalla quieta y en los tests de widget revienta.
//
// Y respetan "reducir movimiento": si está activado (en el sistema o en
// Ajustes), todo aparece ya colocado en vez de moverse.
import 'dart:async';

import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/material.dart';

import '../sfx_service.dart';
import '../theme/app_theme.dart';
import 'tx.dart';

bool _reducido(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Entrada escalonada: cada elemento aparece un poco después que el anterior.
/// Se corta a los seis primeros: con listas largas, la última tarjeta entraba
/// casi un segundo tarde.
class EntranceFade extends StatelessWidget {
  final Widget child;
  final int index;
  final Duration duration;
  final double offsetY;
  final int maxStagger;

  const EntranceFade({
    super.key,
    required this.child,
    this.index = 0,
    this.duration = const Duration(milliseconds: 380),
    this.offsetY = 12,
    this.maxStagger = 6,
  });

  @override
  Widget build(BuildContext context) {
    if (_reducido(context)) return child;
    final delay = Duration(milliseconds: 45 * (index.clamp(0, maxStagger)));
    return TweenAnimationBuilder<double>(
      key: ValueKey('entrance-$index'),
      tween: Tween(begin: 0, end: 1),
      duration: duration + delay,
      curve: Interval(
        delay.inMilliseconds / (duration + delay).inMilliseconds,
        1,
        curve: AppMotion.enter,
      ),
      builder: (_, t, c) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.translate(offset: Offset(0, offsetY * (1 - t)), child: c),
      ),
      child: child,
    );
  }
}

/// Cifra que SUBE hasta su valor en vez de aparecer puesta. Lleva cifras
/// tabulares: sin ellas el número baila de ancho mientras cuenta.
class AnimatedCount extends StatelessWidget {
  final num value;
  final double size;
  final Color? color;
  final Duration duration;
  final String prefix;
  final String suffix;

  const AnimatedCount({
    super.key,
    required this.value,
    this.size = 20,
    this.color,
    this.duration = const Duration(milliseconds: 900),
    this.prefix = '',
    this.suffix = '',
  });

  @override
  Widget build(BuildContext context) {
    final style = AppTheme.stat(size: size, color: color);
    String fmt(num v) => '$prefix${v.round()}$suffix';
    if (_reducido(context)) return Tx(fmt(value), style: style);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: AppMotion.enter,
      builder: (_, v, _) => Tx(fmt(v), style: style),
    );
  }
}

/// Se entera del dedo en cuanto se apoya, sin esperar a nadie.
///
/// El reconocedor de toques, dentro de una lista que se desliza, espera 100 ms
/// a ver si el dedo va a deslizar antes de avisar del "abajo", y el resaltado
/// de Material tarda después otros 200 ms en fundirse: el botón parecía no
/// enterarse de que lo tocabas. Esto escucha el puntero en crudo: marca al
/// apoyar, suelta al levantar y, si el dedo se desliza (es un desplazamiento,
/// no un toque), suelta en ese momento. No decide nada: el toque lo sigue
/// resolviendo el `onTap` de siempre.
class AlApoyar extends StatefulWidget {
  final bool activo;
  final Widget? child;
  final Widget Function(BuildContext context, bool abajo, Widget? child) builder;

  const AlApoyar({super.key, required this.builder, this.activo = true, this.child});

  @override
  State<AlApoyar> createState() => _AlApoyarState();
}

class _AlApoyarState extends State<AlApoyar> {
  /// Lo mínimo que se ve marcado: un toque rápido baja y sube en 40 ms, y sin
  /// esto la marca no llegaba ni a un fotograma.
  static const int _minimoMs = 90;

  bool _abajo = false;
  int? _puntero;
  Offset _inicio = Offset.zero;
  final Stopwatch _desde = Stopwatch();
  Timer? _suelta;

  void _poner(bool v) {
    if (_abajo != v && mounted) setState(() => _abajo = v);
  }

  void _soltar({bool ya = false}) {
    _puntero = null;
    _suelta?.cancel();
    final int pasado = _desde.elapsedMilliseconds;
    if (ya || pasado >= _minimoMs) {
      _poner(false);
    } else {
      _suelta = Timer(Duration(milliseconds: _minimoMs - pasado), () => _poner(false));
    }
  }

  @override
  void didUpdateWidget(AlApoyar old) {
    super.didUpdateWidget(old);
    if (!widget.activo && _abajo) {
      _puntero = null;
      _suelta?.cancel();
      _abajo = false;
    }
  }

  @override
  void dispose() {
    _suelta?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (e) {
        if (!widget.activo || _puntero != null) return;
        _puntero = e.pointer;
        _inicio = e.position;
        _suelta?.cancel();
        _desde
          ..reset()
          ..start();
        _poner(true);
      },
      onPointerMove: (e) {
        if (e.pointer == _puntero && (e.position - _inicio).distance > kTouchSlop) _soltar(ya: true);
      },
      onPointerUp: (e) {
        if (e.pointer == _puntero) _soltar();
      },
      onPointerCancel: (e) {
        if (e.pointer == _puntero) _soltar(ya: true);
      },
      child: widget.builder(context, _abajo, widget.child),
    );
  }
}

/// Marca de "pulsado" que sale al apoyar el dedo: una capa encima con la forma
/// del botón y, si se pide, que se hunda un poco. Para los botones sueltos que
/// no son del kit.
class MarcaAlApoyar extends StatelessWidget {
  final Widget child;
  final bool activo;
  final ShapeBorder forma;
  final Color? color;
  final double escala;

  const MarcaAlApoyar({
    super.key,
    required this.child,
    this.activo = true,
    this.forma = const RoundedRectangleBorder(),
    this.color,
    this.escala = 1,
  });

  @override
  Widget build(BuildContext context) {
    return AlApoyar(
      activo: activo,
      child: child,
      builder: (context, abajo, hijo) {
        Widget w = DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: abajo
              ? ShapeDecoration(color: color ?? Colors.white.withValues(alpha: 0.08), shape: forma)
              : const BoxDecoration(),
          child: hijo,
        );
        if (escala != 1) {
          w = AnimatedScale(
            scale: abajo ? escala : 1,
            duration: AppMotion.of(context, AppMotion.press),
            curve: Curves.easeOut,
            child: w,
          );
        }
        return w;
      },
    );
  }
}

/// Superficie pulsable que se hunde al tocarla. Sin esto, tocar algo y esperar
/// a que pase se siente roto. Se hunde al apoyar el dedo ([AlApoyar]), no
/// cuando el reconocedor se decide.
class Pressable extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final Sfx? sonido;

  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.97,
    this.sonido = Sfx.tap,
  });

  @override
  Widget build(BuildContext context) {
    return AlApoyar(
      activo: onTap != null,
      child: child,
      builder: (context, abajo, hijo) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPress: onLongPress,
        onTap: onTap == null
            ? null
            : () {
                final s = sonido;
                if (s != null) sfx(s);
                onTap!();
              },
        child: AnimatedScale(
          scale: abajo ? scale : 1,
          duration: AppMotion.of(context, AppMotion.press),
          curve: Curves.easeOut,
          child: hijo,
        ),
      ),
    );
  }
}
