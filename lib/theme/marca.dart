// Las piezas de la marca: el fuego, la jaula de oro y el puño del icono, y el
// titular con contorno de las capturas de la tienda. Son para los momentos
// grandes (el inicio, el resultado, una cabecera): el resto del juego va sereno.
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';

import '../traduccion/traducir.dart';
import '../widgets/tx.dart';
import 'app_theme.dart';

class Marca {
  /// La tinta de los contornos.
  static const tinta = Color(0xFF14060A);
  static const brasa = Color(0xFFFF6A2B);
  static const fuego = Color(0xFFF0142F);
  static const sangre = Color(0xFF7A0016);
  static const oroClaro = Color(0xFFFFF3A6);
  static const oro = Color(0xFFFFC21F);
  static const oroHondo = Color(0xFFD97700);

  static const LinearGradient metal = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [oroClaro, oro, oroHondo],
    stops: [0, 0.45, 1],
  );

  static Path octogono(Offset c, double r) {
    final p = Path();
    for (int i = 0; i < 8; i++) {
      final double a = (22.5 + 45 * i) * math.pi / 180;
      final o = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    return p..close();
  }

  /// Los rayos que salen de [c].
  static void rayos(Canvas canvas, Offset c, double r, Color color, {int cuantos = 22}) {
    final paint = Paint()..color = color;
    final double paso = 2 * math.pi / cuantos;
    // Todos en un trazado: una sola pasada de la GPU.
    final Path p = Path();
    for (int i = 0; i < cuantos; i++) {
      final double a = paso * i - math.pi / 2, b = a + paso / 2;
      p
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + r * math.cos(a), c.dy + r * math.sin(a))
        ..lineTo(c.dx + r * math.cos(b), c.dy + r * math.sin(b))
        ..close();
    }
    canvas.drawPath(p, paint);
  }

  /// La malla de la jaula.
  static void malla(Canvas canvas, Size s, Color color, {double paso = 34}) {
    final List<Offset> puntos = [
      for (double d = -s.height; d < s.width + s.height; d += paso) ...[
        Offset(d, 0),
        Offset(d + s.height, s.height),
        Offset(d, 0),
        Offset(d - s.height, s.height),
      ],
    ];
    canvas.drawPoints(
      PointMode.lines,
      puntos,
      Paint()
        ..color = color
        ..strokeWidth = 1.2,
    );
  }
}

/// El fondo grande: el fuego del icono, con sus rayos y su malla. [foco], de
/// dónde salen los rayos (0-1).
class FondoMarca extends StatelessWidget {
  final Widget? child;
  final Alignment foco;

  /// El color de la piel en vez del fuego: más oscuro, para una cabecera.
  final Color? piel;
  const FondoMarca({super.key, this.child, this.foco = const Alignment(0, -0.35), this.piel});

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: CustomPaint(painter: _FondoPainter(foco, piel), child: child ?? const SizedBox.expand()),
      );
}

class _FondoPainter extends CustomPainter {
  final Alignment foco;
  final Color? piel;
  const _FondoPainter(this.foco, this.piel);

  @override
  void paint(Canvas canvas, Size s) {
    final Rect r = Offset.zero & s;
    final Offset c = foco.withinRect(r);
    final double radio = math.max(s.width, s.height);
    final Color? p = piel;
    canvas.save();
    canvas.clipRect(r);
    if (p == null) {
      canvas.drawRect(
        r,
        Paint()
          ..shader = const RadialGradient(
            colors: [Marca.brasa, Marca.fuego, Marca.sangre],
            stops: [0, 0.42, 1],
          ).createShader(Rect.fromCircle(center: c, radius: radio * 0.85)),
      );
      Marca.rayos(canvas, c, radio * 1.6, const Color(0xFFFFB02E).withValues(alpha: 0.18));
      Marca.malla(canvas, s, Colors.white.withValues(alpha: 0.05));
      // Abajo se apaga: ahí van los botones.
      canvas.drawRect(
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.bg.withValues(alpha: 0.35),
              AppColors.bg.withValues(alpha: 0),
              AppColors.bg.withValues(alpha: 0.72),
              AppColors.bg.withValues(alpha: 0.96),
            ],
            stops: const [0, 0.22, 0.68, 1],
          ).createShader(r),
      );
    } else {
      canvas.drawRect(
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.alphaBlend(p.withValues(alpha: 0.34), AppColors.bg),
              Color.alphaBlend(p.withValues(alpha: 0.12), AppColors.bg),
            ],
          ).createShader(r),
      );
      Marca.rayos(canvas, c, radio * 1.6, Colors.white.withValues(alpha: 0.028));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FondoPainter o) => o.foco != foco || o.piel != piel;
}

const AssetImage _puno = AssetImage('assets/marca/puno.png');

/// Deja el puño decodificado antes del primer fotograma: si no, parpadea entre
/// la pantalla nativa y el inicio. Nunca frena el arranque.
Future<void> precargarMarca() async {
  final hecho = Completer<void>();
  final ImageStream stream = _puno.resolve(ImageConfiguration.empty);
  final oyente = ImageStreamListener((_, _) {
    if (!hecho.isCompleted) hecho.complete();
  }, onError: (_, _) {
    if (!hecho.isCompleted) hecho.complete();
  });
  stream.addListener(oyente);
  await hecho.future.timeout(const Duration(milliseconds: 700), onTimeout: () {});
  stream.removeListener(oyente);
}

/// El emblema: el puño saliendo de la jaula, llena de luz.
class Emblema extends StatelessWidget {
  final double lado;
  const Emblema({super.key, this.lado = 240});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SizedBox.square(
          dimension: lado,
          child: Stack(alignment: Alignment.center, children: [
            Positioned.fill(child: CustomPaint(painter: const _JaulaDeOro())),
            Image(image: _puno, width: lado * 1.02, filterQuality: FilterQuality.medium),
          ]),
        ),
      );
}

class _JaulaDeOro extends CustomPainter {
  const _JaulaDeOro();

  @override
  void paint(Canvas canvas, Size s) {
    final Offset c = s.center(Offset.zero);
    final double r = s.shortestSide / 2;
    final Rect caja = Rect.fromCircle(center: c, radius: r);
    // Una sombra plana: la borrosa cuesta en cada fotograma y no es del estilo.
    canvas.drawPath(Marca.octogono(c.translate(0, r * 0.055), r), Paint()..color = const Color(0x59000000));
    canvas.drawPath(Marca.octogono(c, r), Paint()..color = Marca.tinta);
    canvas.drawPath(Marca.octogono(c, r * 0.95), Paint()..shader = Marca.metal.createShader(caja));
    canvas.drawPath(Marca.octogono(c, r * 0.855), Paint()..color = Marca.tinta);
    canvas.save();
    canvas.clipPath(Marca.octogono(c, r * 0.815));
    canvas.drawRect(
      caja,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFFFFEF4), Color(0xFFFFE95C), Color(0xFFFFB800)],
          stops: [0, 0.6, 1],
        ).createShader(caja),
    );
    Marca.rayos(canvas, c, r * 0.82, Colors.white.withValues(alpha: 0.5), cuantos: 12);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _JaulaDeOro o) => false;
}

/// Titular con el contorno de tinta de las capturas. Para los grandes: por
/// debajo de 24 el contorno empasta.
class TituloMarca extends StatelessWidget {
  final String texto;
  final double size;
  final Color color;
  final TextAlign align;
  final int? maxLines;
  final double spacing;
  const TituloMarca(this.texto,
      {super.key, this.size = 40, this.color = Colors.white, this.align = TextAlign.center, this.maxLines, this.spacing = 0.4});

  @override
  Widget build(BuildContext context) {
    context.dependOnInheritedWidgetOfExactType<IdiomaScope>();
    final TextStyle base = AppTheme.display(size: size, spacing: spacing);
    return Stack(children: [
      // El contorno, debajo: es dibujo, no un segundo texto.
      ExcludeSemantics(
        child: RichText(
          textAlign: align,
          maxLines: maxLines,
          textScaler: MediaQuery.textScalerOf(context),
          text: TextSpan(
            text: traducir(texto),
            // Sobre el estilo heredado, para que caiga justo debajo del texto.
            style: DefaultTextStyle.of(context).style.merge(base).copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = (size * 0.15).clamp(3, 14)
                ..strokeJoin = StrokeJoin.round
                ..color = Marca.tinta,
            ),
          ),
        ),
      ),
      Tx(texto, textAlign: align, maxLines: maxLines, style: base.copyWith(color: color)),
    ]);
  }
}

/// La cinta de debajo del titular: tinta, inclinada y con los cantos del color.
class CintaMarca extends StatelessWidget {
  final String texto;
  final Color color;
  final double size;
  const CintaMarca(this.texto, {super.key, this.color = Marca.oro, this.size = 14});

  @override
  Widget build(BuildContext context) => Transform(
        transform: Matrix4.skewX(-0.18),
        alignment: Alignment.center,
        child: Container(
          decoration: BoxDecoration(
            color: Marca.tinta,
            border: Border(left: BorderSide(color: color, width: 5), right: BorderSide(color: color, width: 5)),
          ),
          padding: EdgeInsets.symmetric(horizontal: size * 0.95, vertical: size * 0.38),
          child: Transform(
            transform: Matrix4.skewX(0.18),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Tx(texto, maxLines: 1, style: AppTheme.display(size: size, spacing: 0.6)),
            ),
          ),
        ),
      );
}
