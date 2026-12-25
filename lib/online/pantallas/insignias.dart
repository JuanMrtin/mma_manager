/// Las insignias de división: vectores, sin imágenes. Cada una con su símbolo y
/// más adornos cuanto más arriba: galones, estrella, alas, laurel y corona.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../theme/marca.dart';

/// El color de cada división, de Amateur a Leyenda: claro y hondo.
const List<(Color, Color)> kColorDeDivision = [
  (Color(0xFFA7A7AE), Color(0xFF55555C)),
  (Color(0xFFD99A62), Color(0xFF7A4A22)),
  (Color(0xFFE6E9EF), Color(0xFF7C8699)),
  (Color(0xFF5FD6C4), Color(0xFF12655C)),
  (Color(0xFFFFE27A), Color(0xFFB57A00)),
  (Color(0xFFFF8A4C), Color(0xFF9E1024)),
  (Color(0xFFD9A6FF), Color(0xFF5B1FA8)),
];

const List<String> _romanos = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII'];

/// La insignia de una división en un cuadrado de [lado]; [apagado] si aún no es tuya.
class EscudoDivision extends StatelessWidget {
  const EscudoDivision(this.division, {super.key, this.lado = 48, this.apagado = false});

  final int division;
  final double lado;
  final bool apagado;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(size: Size.square(lado), painter: _Insignia(division, apagado)),
  );
}

/// La insignia que entra de golpe: al subir de división y en los grandes momentos.
class InsigniaQueEntra extends StatelessWidget {
  const InsigniaQueEntra(this.division, {super.key, this.lado = 120});

  final int division;
  final double lado;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: AppMotion.of(context, AppMotion.lectura),
    curve: Curves.elasticOut,
    builder: (context, p, hijo) => Transform.scale(scale: 0.4 + 0.6 * p, child: hijo),
    child: EscudoDivision(division, lado: lado),
  );
}

// Las formas, en unidades de medio lado desde el centro.
const List<Offset> _octogono = [
  Offset(-0.30, -0.72),
  Offset(0.30, -0.72),
  Offset(0.72, -0.30),
  Offset(0.72, 0.30),
  Offset(0.30, 0.72),
  Offset(-0.30, 0.72),
  Offset(-0.72, 0.30),
  Offset(-0.72, -0.30),
];
const List<Offset> _blason = [
  Offset(-0.40, -0.70),
  Offset(0.40, -0.70),
  Offset(0.60, -0.50),
  Offset(0.60, 0.18),
  Offset(0.34, 0.55),
  Offset(0, 0.78),
  Offset(-0.34, 0.55),
  Offset(-0.60, 0.18),
  Offset(-0.60, -0.50),
];
const List<double> _talla = [1, 1, 1.05, 0.95, 0.92, 0.90, 0.84];

Path _trazo(List<Offset> p) => Path()..addPolygon(p, true);

List<Offset> _por(List<Offset> p, double k) => [for (final o in p) o * k];

List<Offset> _estrella(double x, double y, double r) => [
  for (int i = 0; i < 10; i++)
    Offset(
      x + math.sin(i * math.pi / 5) * (i.isEven ? r : r * 0.45),
      y - math.cos(i * math.pi / 5) * (i.isEven ? r : r * 0.45),
    ),
];

List<Offset> _galon(double y) => [
  Offset(-0.36, y + 0.2),
  Offset(0, y),
  Offset(0.36, y + 0.2),
  Offset(0.36, y + 0.35),
  Offset(0, y + 0.15),
  Offset(-0.36, y + 0.35),
];

class _Insignia extends CustomPainter {
  const _Insignia(this.division, this.apagado);

  final int division;
  final bool apagado;

  Color get _claro => apagado ? const Color(0xFF55555E) : kColorDeDivision[division - 1].$1;
  Color get _hondo => apagado ? const Color(0xFF26262C) : kColorDeDivision[division - 1].$2;

  /// Relleno (liso o degradado de arriba abajo) y, si [linea], contorno de tinta.
  void _forma(Canvas canvas, Path p, Color arriba, {Color? abajo, double linea = 0.055}) {
    final Rect r = p.getBounds();
    final Paint relleno = Paint()..color = arriba;
    if (abajo != null) {
      relleno.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [arriba, abajo],
      ).createShader(r);
    }
    if (linea > 0) {
      canvas.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = linea * 2
          ..color = Marca.tinta,
      );
    }
    canvas.drawPath(p, relleno);
  }

  @override
  void paint(Canvas canvas, Size s) {
    canvas
      ..save()
      ..translate(s.width / 2, s.height / 2)
      ..scale(s.shortestSide / 2);
    final int d = division;
    final double k = _talla[d - 1];
    final Color claro = _claro, hondo = _hondo;
    final Color luz = Color.lerp(claro, Colors.white, apagado ? 0 : 0.55)!;

    // Rayos detrás de la Leyenda.
    if (d == 7 && !apagado) {
      final Paint rayo = Paint()..color = claro.withValues(alpha: 0.28);
      for (int i = 0; i < 12; i++) {
        final double a = i * math.pi / 6 + math.pi / 12;
        canvas.drawPath(_trazo([Offset.zero, Offset.fromDirection(a - 0.09), Offset.fromDirection(a + 0.09)]), rayo);
      }
    }

    // Alas.
    final int plumas = d == 4 ? 2 : (d >= 6 ? 3 : 0);
    for (final double lado in const [-1, 1]) {
      for (int i = plumas - 1; i >= 0; i--) {
        final double y = -0.42 + i * 0.25, x = 0.99 - i * 0.09;
        _forma(
          canvas,
          _trazo([
            Offset(0.35 * lado, y + 0.02),
            Offset(x * lado, y - 0.22),
            Offset((x - 0.06) * lado, y + 0.02),
            Offset(0.35 * lado, y + 0.26),
          ]),
          claro,
          abajo: hondo,
          linea: 0.025,
        );
      }
    }

    // Laurel: un tallo y hojas a los dos lados, de abajo arriba.
    if (d == 5 || d == 7) {
      final int n = d == 5 ? 7 : 4;
      const double radio = 0.78, paso = 21 * math.pi / 180;
      for (final double lado in const [-1, 1]) {
        canvas
          ..save()
          ..scale(lado, 1);
        final Rect arco = Rect.fromCircle(center: Offset.zero, radius: radio);
        for (final (double ancho, Color color) in [(0.075, Marca.tinta), (0.032, claro)]) {
          canvas.drawArc(
            arco,
            112 * math.pi / 180,
            -(n - 1) * paso,
            false,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = ancho
              ..color = color,
          );
        }
        for (int i = 0; i < n; i++) {
          final double a = 108 * math.pi / 180 - i * paso;
          for (final (double fuera, double giro) in const [(0.09, -0.55), (-0.05, 0.35)]) {
            final Offset c = Offset.fromDirection(a, radio + fuera);
            canvas
              ..save()
              ..translate(c.dx, c.dy)
              ..rotate(a - math.pi / 2 + giro);
            _forma(
              canvas,
              _trazo(const [Offset(-0.12, 0), Offset(-0.02, -0.065), Offset(0.13, 0), Offset(-0.02, 0.065)]),
              luz,
              abajo: Color.lerp(claro, hondo, 0.45),
              linea: 0.018,
            );
            canvas.restore();
          }
        }
        canvas.restore();
      }
    }

    // El cuerpo: canto, bisel y campo.
    final List<Offset> base = d <= 2 ? _octogono : _blason;
    final Path cuerpo = _trazo(_por(base, k));
    _forma(canvas, cuerpo, hondo, linea: 0.07);
    _forma(canvas, cuerpo, luz, abajo: hondo, linea: 0);
    _forma(canvas, _trazo(_por(base, k * 0.86)), hondo, abajo: claro, linea: 0.015);
    _forma(
      canvas,
      _trazo(_por(base, k * 0.72)),
      Color.lerp(hondo, Marca.tinta, 0.35)!,
      abajo: Color.lerp(hondo, Marca.tinta, 0.72),
      linea: 0.018,
    );
    canvas
      ..save()
      ..clipPath(cuerpo)
      ..drawPath(
        _trazo(const [Offset(-1, -1), Offset(1, -1), Offset(1, -0.42), Offset(-1, 0.12)]),
        Paint()..color = Colors.white.withValues(alpha: apagado ? 0.03 : 0.14),
      )
      ..restore();

    // El símbolo.
    canvas
      ..save()
      ..scale(k)
      ..translate(0, -0.06);
    void marca(List<Offset> p) => _forma(canvas, _trazo(p), luz, abajo: claro, linea: 0.022);
    final Paint tinta = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.045
      ..color = Color.lerp(hondo, Marca.tinta, 0.3)!;
    switch (d) {
      case 1:
        marca(_galon(-0.20));
      case 2:
        marca(_galon(-0.31));
        marca(_galon(-0.04));
      case 3:
        marca(_estrella(0, -0.02, 0.36));
      case 4:
        marca(_estrella(-0.22, 0.10, 0.18));
        marca(_estrella(0.22, 0.10, 0.18));
        marca(_estrella(0, -0.17, 0.24));
      case 5: // El globo del Mundial.
        const Offset c = Offset(0, -0.01);
        _forma(canvas, Path()..addOval(Rect.fromCircle(center: c, radius: 0.33)), luz, linea: 0.025);
        canvas.drawOval(Rect.fromCenter(center: c, width: 0.30, height: 0.66), tinta);
        for (final (double y, double w) in const [(-0.01, 0.33), (-0.18, 0.28), (0.16, 0.28)]) {
          canvas.drawLine(Offset(-w, y), Offset(w, y), tinta);
        }
      case 6: // El diamante.
        marca(const [
          Offset(-0.20, -0.30),
          Offset(0.20, -0.30),
          Offset(0.36, -0.09),
          Offset(0, 0.36),
          Offset(-0.36, -0.09),
        ]);
        final Paint faceta = Paint()
          ..strokeWidth = 0.03
          ..color = Marca.tinta.withValues(alpha: 0.55);
        for (final (Offset a, Offset b) in const [
          (Offset(-0.36, -0.09), Offset(0.36, -0.09)),
          (Offset(-0.20, -0.30), Offset(-0.11, -0.09)),
          (Offset(-0.11, -0.09), Offset(0, 0.36)),
          (Offset(0.20, -0.30), Offset(0.11, -0.09)),
          (Offset(0.11, -0.09), Offset(0, 0.36)),
          (Offset(-0.11, -0.09), Offset(0, -0.30)),
          (Offset(0, -0.30), Offset(0.11, -0.09)),
        ]) {
          canvas.drawLine(a, b, faceta);
        }
      case _: // La corona.
        marca(const [
          Offset(-0.38, 0.14),
          Offset(-0.42, -0.26),
          Offset(-0.18, -0.06),
          Offset(0, -0.36),
          Offset(0.18, -0.06),
          Offset(0.42, -0.26),
          Offset(0.38, 0.14),
        ]);
        marca(const [Offset(-0.38, 0.19), Offset(0.38, 0.19), Offset(0.38, 0.31), Offset(-0.38, 0.31)]);
        for (final Offset c in const [Offset(-0.42, -0.30), Offset(0, -0.40), Offset(0.42, -0.30)]) {
          _forma(canvas, Path()..addOval(Rect.fromCircle(center: c, radius: 0.065)), luz, linea: 0.02);
        }
    }
    canvas.restore();

    // La estrella de arriba.
    if (d == 5 || d == 6) {
      _forma(canvas, _trazo(_estrella(0, -0.72 * k - 0.06, 0.19)), luz, abajo: claro, linea: 0.025);
    }

    // La placa con el número.
    final double y1 = math.min(0.62 * k + 0.34, 0.98), y0 = y1 - 0.30;
    _forma(
      canvas,
      _trazo([Offset(-0.27, y0), Offset(0.37, y0), Offset(0.27, y1), Offset(-0.37, y1)]),
      luz,
      abajo: claro,
      linea: 0.03,
    );
    canvas.restore();

    // El número, en puntos de pantalla: las letras no se escalan bien desde 1.
    final double r = s.shortestSide / 2;
    final TextPainter t = TextPainter(
      text: TextSpan(
        text: _romanos[d - 1],
        style: AppTheme.display(size: r * 0.26, color: Marca.tinta),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    t.paint(canvas, s.center(Offset(-t.width / 2, (y0 + y1) / 2 * r - t.height / 2)));
    t.dispose();
  }

  @override
  bool shouldRepaint(_Insignia old) => old.division != division || old.apagado != apagado;
}
