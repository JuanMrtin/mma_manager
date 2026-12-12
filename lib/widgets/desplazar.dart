// Que la página se mueva sola cuando hace falta: traer a la vista lo que acaba
// de aparecer o toca ahora, volver arriba, y la pista de que hay más abajo.
// Con el tutorial en marcha manda él: lleva cada cosa a su sitio.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../theme/app_theme.dart';
import '../tutorial.dart';

void _mover(ScrollPosition p, double destino, BuildContext ctx) {
  final double d = destino.clamp(p.minScrollExtent, math.max(p.minScrollExtent, p.maxScrollExtent)).toDouble();
  if ((d - p.pixels).abs() < 1) return;
  final Duration dura = AppMotion.of(ctx, AppMotion.medium);
  if (dura == Duration.zero) {
    p.jumpTo(d);
  } else {
    p.animateTo(d, duration: dura, curve: AppMotion.enter);
  }
}

/// Trae [ctx] a la vista moviendo lo justo: nada si ya se ve entero, y su
/// principio si no cabe.
void aLaVista(BuildContext ctx, {double margen = 12}) {
  if (Tutorial.instancia.activo) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!ctx.mounted) return;
    final ScrollableState? s = Scrollable.maybeOf(ctx);
    final RenderObject? r = ctx.findRenderObject();
    if (s == null || r is! RenderBox || !r.attached || !r.hasSize) return;
    final RenderAbstractViewport? v = RenderAbstractViewport.maybeOf(r);
    final ScrollPosition p = s.position;
    if (v == null || !p.hasContentDimensions) return;
    final double principio = v.getOffsetToReveal(r, 0).offset - margen;
    final double fin = v.getOffsetToReveal(r, 1).offset + margen;
    if (p.pixels > principio) {
      _mover(p, principio, ctx);
    } else if (p.pixels < fin) {
      _mover(p, math.min(principio, fin), ctx);
    }
  });
}

/// Lo mismo que [aLaVista] para algo que quizá no está construido (una fila de
/// una lista perezosa): se da dónde empieza y dónde acaba en la página.
void aLaFranja(ScrollPosition p, double inicio, double fin, BuildContext ctx, {double margen = 12}) {
  if (Tutorial.instancia.activo || !p.hasContentDimensions || !p.hasViewportDimension) return;
  final double principio = inicio - margen;
  final double hasta = fin + margen - p.viewportDimension;
  if (p.pixels > principio) {
    _mover(p, principio, ctx);
  } else if (p.pixels < hasta) {
    _mover(p, math.min(principio, hasta), ctx);
  }
}

/// Al principio de la página de [c].
void alPrincipio(ScrollController c, BuildContext ctx) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (ctx.mounted && c.hasClients) _mover(c.positions.first, 0, ctx);
  });
}

/// Al final de la página de [c].
void alFinal(ScrollController c, BuildContext ctx) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (ctx.mounted && c.hasClients) _mover(c.positions.first, c.positions.first.maxScrollExtent, ctx);
  });
}

/// Se trae a la vista al aparecer, o cuando pasa a [cuando].
class AlAparecer extends StatefulWidget {
  final Widget child;
  final bool cuando;

  /// Espera a que acabe de desplegarse.
  final Duration espera;
  const AlAparecer({super.key, required this.child, this.cuando = true, this.espera = Duration.zero});

  @override
  State<AlAparecer> createState() => _AlAparecerState();
}

class _AlAparecerState extends State<AlAparecer> {
  @override
  void initState() {
    super.initState();
    if (widget.cuando) _traer();
  }

  @override
  void didUpdateWidget(covariant AlAparecer old) {
    super.didUpdateWidget(old);
    if (widget.cuando && !old.cuando) _traer();
  }

  void _traer() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) aLaVista(context);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Alrededor de una página que se desliza: mientras quede algo por ver debajo,
/// el borde se apaga y una flecha lo dice.
class PistaDeMas extends StatefulWidget {
  final Widget child;
  final Color fondo;
  const PistaDeMas({super.key, required this.child, this.fondo = AppColors.bg});

  @override
  State<PistaDeMas> createState() => _PistaDeMasState();
}

class _PistaDeMasState extends State<PistaDeMas> {
  bool _hayMas = false;

  bool _alMedir(ScrollMetrics m, int profundidad) {
    if (profundidad != 0 || m.axis != Axis.vertical) return false;
    final bool mas = m.extentAfter > 28;
    if (mas != _hayMas) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && mas != _hayMas) setState(() => _hayMas = mas);
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.passthrough, children: [
        NotificationListener<ScrollMetricsNotification>(
          onNotification: (n) => _alMedir(n.metrics, n.depth),
          child: NotificationListener<ScrollUpdateNotification>(
            onNotification: (n) => _alMedir(n.metrics, n.depth),
            child: widget.child,
          ),
        ),
        if (_hayMas)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 30,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [widget.fondo.withValues(alpha: 0), widget.fondo.withValues(alpha: 0.92)],
                    ),
                  ),
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Icon(Icons.keyboard_double_arrow_down, size: 18, color: AppTheme.skin.ink),
                  ),
                ),
              ),
            ),
          ),
      ]);
}
