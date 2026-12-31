// La portada de la revista LONA (inventada) de cada título (lib/portadas.dart):
// tu peleador con los brazos en alto, el cinturón y el titular. Sale girando
// después de la escena del título y se guarda en la vitrina.
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../portadas.dart';
import '../sfx_service.dart';
import '../theme/app_theme.dart';
import '../theme/marca.dart';
import '../vitrina.dart' show Ambito, TipoDePieza;
import 'cinturon_ui.dart' show dibujarPiezaDeCine;
import 'kit.dart';
import 'figura_de_cine.dart';
import 'resumen_animado.dart';
import 'tx.dart';

const double _ancho = 300, _alto = 405;

/// La portada, a [ancho] puntos.
class PortadaDeRevista extends StatefulWidget {
  const PortadaDeRevista(this.portada, {super.key, required this.ancho});
  final Portada portada;
  final double ancho;

  @override
  State<PortadaDeRevista> createState() => _PortadaDeRevistaState();
}

class _PortadaDeRevistaState extends State<PortadaDeRevista> {
  LuchadorDeCine? _figura;
  ui.Image? _cinto;

  @override
  void initState() {
    super.initState();
    _dibuja();
  }

  Future<void> _dibuja() async {
    final Portada p = widget.portada;
    await cargarTexturasDeEscena(vestidos: p.deporte != null);
    if (!mounted) return;
    final double dpr = View.of(context).devicePixelRatio;
    // Lo justo para como se va a ver: una miniatura no necesita mil píxeles.
    final double alto = min(_alto * 0.62 * widget.ancho / _ancho * dpr, 620);
    setState(() {
      _figura = luchadorDeEscena(p.nombre, AppTheme.skin.primary, PoseDeCine.victoria,
          alto: alto, aspecto: p.aspecto, deporte: p.deporte);
      _cinto = dibujarPiezaDeCine(
        tipo: p.titular == '¡ORO!' ? TipoDePieza.medalla : TipoDePieza.cinturon,
        ambito: p.interino ? Ambito.interino : Ambito.mundial,
        ancho: p.titular == '¡ORO!' ? alto * 0.3 : alto * 0.8,
        org: p.org,
        siglas: p.siglas,
        peso: p.peso,
      );
    });
  }

  @override
  void dispose() {
    _figura?.dispose();
    _cinto?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Portada p = widget.portada;
    return Semantics(
      label: 'LONA. ${p.nombre}. ${p.detalle}',
      child: SizedBox(
        width: widget.ancho,
        height: widget.ancho * _alto / _ancho,
        child: FittedBox(
          child: SizedBox(
            width: _ancho,
            height: _alto,
            // La portada es un dibujo: sus letras no crecen con el móvil.
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
              child: ExcludeSemantics(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _Papel(p, _figura, _cinto),
                    child: Stack(children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 4,
                        child: const TituloMarca('LONA', size: 76, literal: true, spacing: 6),
                      ),
                      Positioned(
                        right: 12,
                        top: 92,
                        child: Text('N.º ${p.numero}  ·  ${p.mes}/${p.ano}', style: AppTheme.label(size: 10, color: Colors.white)),
                      ),
                      Positioned(
                        left: 10,
                        top: 118,
                        width: 92,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Tx('ENTREVISTA EXCLUSIVA', style: AppTheme.label(size: 10, color: Marca.oro)),
                          const SizedBox(height: 12),
                          Tx('ASÍ SE GANÓ', style: AppTheme.label(size: 10, color: Colors.white)),
                        ]),
                      ),
                      Positioned(
                        left: 10,
                        right: 10,
                        bottom: 8,
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          TituloMarca(p.titular, size: 46, color: Marca.oro, maxLines: 1),
                          TituloMarca(p.nombre, size: 26, literal: true, maxLines: 1),
                          Tx(p.detalle,
                              textAlign: TextAlign.center, maxLines: 2, style: AppTheme.body(size: 12, color: Colors.white)),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Papel extends CustomPainter {
  const _Papel(this.p, this.figura, this.cinto);
  final Portada p;
  final LuchadorDeCine? figura;
  final ui.Image? cinto;

  @override
  void paint(Canvas canvas, Size s) {
    final Rect todo = Offset.zero & s;
    final Color fondo = p.titular == '¡ORO!'
        ? const Color(0xFF8A6A12)
        : (p.interino ? const Color(0xFF3A4556) : const Color(0xFF9E1B24));
    canvas.drawRect(
        todo,
        Paint()
          ..shader = ui.Gradient.radial(Offset(s.width / 2, s.height * 0.42), s.height * 0.66, [fondo, Marca.tinta]));
    // Rayos desde detrás de la cabeza.
    final Paint rayo = Paint()..color = const Color(0x14FFFFFF);
    final Offset c = Offset(s.width / 2, s.height * 0.4);
    for (int i = 0; i < 14; i++) {
      final double a = i * 2 * pi / 14;
      canvas.drawPath(
          Path()
            ..moveTo(c.dx, c.dy)
            ..lineTo(c.dx + cos(a - 0.08) * 420, c.dy + sin(a - 0.08) * 420)
            ..lineTo(c.dx + cos(a + 0.08) * 420, c.dy + sin(a + 0.08) * 420)
            ..close(),
          rayo);
    }
    final LuchadorDeCine? f = figura;
    if (f != null) {
      final double alto = s.height * 0.6;
      final double k = alto / f.u;
      final Offset pies = Offset(s.width * 0.55, s.height * 0.96);
      Offset en(Offset o) => pies + (o - f.pies) * k;
      canvas.drawImageRect(
          f.imagen,
          Rect.fromLTWH(0, 0, f.imagen.width.toDouble(), f.imagen.height.toDouble()),
          Rect.fromLTWH(en(Offset.zero).dx, en(Offset.zero).dy, f.imagen.width * k, f.imagen.height * k),
          Paint()..filterQuality = FilterQuality.medium);
      final ui.Image? b = cinto;
      if (b != null) {
        final bool oro = p.titular == '¡ORO!';
        final double an = oro ? alto * 0.2 : alto * 0.62;
        final Offset centro = oro ? en(f.pecho) + Offset(0, an * 0.3) : en(Offset.lerp(f.manoD, f.manoT, 0.5)!);
        canvas.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()),
            Rect.fromCenter(center: centro, width: an, height: an * b.height / b.width), Paint()..filterQuality = FilterQuality.medium);
      }
    }
    // Para que se lea el titular.
    final Rect abajo = Rect.fromLTWH(0, s.height * 0.68, s.width, s.height * 0.32);
    canvas.drawRect(
        abajo,
        Paint()
          ..shader = ui.Gradient.linear(abajo.topCenter, abajo.bottomCenter, [const Color(0x00111113), const Color(0xF2111113)], const [0, 0.55]));
    canvas.drawRect(
        todo.deflate(2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = Marca.oro);
  }

  @override
  bool shouldRepaint(_Papel o) => o.figura != figura || o.cinto != cinto || o.p != p;
}

/// La portada a pantalla completa: llega girando. [quieta], al mirarla desde la
/// vitrina.
class PortadaScreen extends StatefulWidget {
  const PortadaScreen(this.portada, {super.key, this.quieta = false});
  final Portada portada;
  final bool quieta;

  @override
  State<PortadaScreen> createState() => _PortadaScreenState();
}

class _PortadaScreenState extends State<PortadaScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1100), value: widget.quieta ? 1 : 0);

  @override
  void initState() {
    super.initState();
    if (!widget.quieta) {
      // Un momento para que el dibujo esté listo antes de que llegue volando.
      Future<void>.delayed(const Duration(milliseconds: 180), () {
        if (!mounted) return;
        _c.forward().whenComplete(() {
          sfx(Sfx.impact);
          Haptics.confirma();
        });
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size s = MediaQuery.sizeOf(context);
    final double ancho = min(s.width * 0.86, (s.height - 210) * _ancho / _alto);
    return Scaffold(
      backgroundColor: Marca.tinta,
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _c.value = 1,
          child: Column(children: [
            Expanded(
              child: Center(
                child: AnimatedBuilder(
                  animation: _c,
                  child: RepaintBoundary(child: PortadaDeRevista(widget.portada, ancho: ancho)),
                  builder: (_, hijo) {
                    final double k = Curves.easeOutCubic.transform(_c.value);
                    return Transform.rotate(
                      angle: (1 - k) * 4 * pi - 0.035 * k,
                      child: Transform.scale(scale: 0.08 + 0.92 * k, child: hijo),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (!widget.quieta) ...[
                  Tx('Guardada en tu vitrina', style: AppTheme.body(size: 13, color: Colors.white70)),
                  const SizedBox(height: 10),
                ],
                CtaButton(
                    key: const Key('seguirPortada'),
                    label: 'Continuar',
                    siguiente: true,
                    onPressed: () => Navigator.of(context).maybePop()),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
