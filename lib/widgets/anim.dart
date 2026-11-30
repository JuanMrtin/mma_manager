// Piezas de animación, de Draft to Glory.
//
// REGLA que siguen todas: son de UNA SOLA PASADA, nunca bucles. Un
// `AnimationController..repeat()` deja un ticker vivo para siempre: gasta
// batería con la pantalla quieta y en los tests de widget revienta.
//
// Y respetan "reducir movimiento": si está activado (en el sistema o en
// Ajustes), todo aparece ya colocado en vez de moverse.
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

/// Superficie pulsable que se hunde al tocarla. Sin esto, tocar algo y esperar
/// a que pase se siente roto.
class Pressable extends StatefulWidget {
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
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _abajo = false;

  void _set(bool v) {
    if (widget.onTap != null && _abajo != v) setState(() => _abajo = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapCancel: () => _set(false),
      onTapUp: (_) => _set(false),
      onLongPress: widget.onLongPress,
      onTap: widget.onTap == null
          ? null
          : () {
              final s = widget.sonido;
              if (s != null) sfx(s);
              widget.onTap!();
            },
      child: AnimatedScale(
        scale: _abajo ? widget.scale : 1,
        duration: AppMotion.of(context, AppMotion.press),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
