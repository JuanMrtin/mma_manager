// La gráfica del peso: lo que has pesado cada dos días y el límite de tu
// categoría. Se ve el campamento bajando, el pesaje, la rehidratación y el
// rebote de después de la pelea.
import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class GraficaPeso extends StatelessWidget {
  final List<double> pesos;
  final double limite;
  final Color color;

  const GraficaPeso({super.key, required this.pesos, required this.limite, required this.color});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Tu peso pasó de ${_kg(pesos.first)} a ${_kg(pesos.last)}; el límite es ${_kg(limite)}',
      child: SizedBox(
        height: 92,
        child: CustomPaint(
          size: Size.infinite,
          painter: _Peso(
            pesos: pesos,
            limite: limite,
            color: color,
            estiloEje: AppTheme.body(size: 10, color: AppColors.muted),
            estiloLimite: AppTheme.body(size: 10, color: AppColors.danger, weight: FontWeight.w700),
            estiloValor: AppTheme.stat(size: 12, color: color),
          ),
        ),
      ),
    );
  }
}

String _kg(double v) => '${v.toStringAsFixed(1).replaceAll('.', ',')} kg';

class _Peso extends CustomPainter {
  final List<double> pesos;
  final double limite;
  final Color color;
  final TextStyle estiloEje;
  final TextStyle estiloLimite;
  final TextStyle estiloValor;

  _Peso({
    required this.pesos,
    required this.limite,
    required this.color,
    required this.estiloEje,
    required this.estiloLimite,
    required this.estiloValor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const double arriba = 16;
    final double alto = size.height - 14;
    final double maximo = max(pesos.reduce(max), limite) + 0.6;
    final double minimo = min(pesos.reduce(min), limite) - 0.6;
    final double rango = maximo - minimo;
    final double paso = pesos.length < 2 ? 0 : size.width / (pesos.length - 1);
    double y(double v) => arriba + (alto - arriba) * (1 - (v - minimo) / rango);
    Offset punto(int i) => Offset((paso * i).clamp(2.0, size.width - 2), y(pesos[i]));

    // El límite, a trazos.
    final Paint trazo = Paint()
      ..color = AppColors.danger.withValues(alpha: 0.7)
      ..strokeWidth = 1;
    final double yl = y(limite);
    for (double x = 0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, yl), Offset(min(x + 4, size.width), yl), trazo);
    }

    final Path area = Path()..moveTo(punto(0).dx, alto);
    final Path linea = Path();
    for (int i = 0; i < pesos.length; i++) {
      final Offset p = punto(i);
      area.lineTo(p.dx, p.dy);
      i == 0 ? linea.moveTo(p.dx, p.dy) : linea.lineTo(p.dx, p.dy);
    }
    area
      ..lineTo(punto(pesos.length - 1).dx, alto)
      ..close();
    canvas.drawPath(area, Paint()..color = color.withValues(alpha: 0.1));
    canvas.drawPath(
      linea,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawCircle(punto(pesos.length - 1), 3, Paint()..color = color);

    final TextPainter ultimo = _maquetar(_kg(pesos.last), estiloValor);
    final Offset pu = punto(pesos.length - 1);
    ultimo.paint(canvas, Offset((pu.dx - ultimo.width).clamp(0.0, size.width), max(0.0, pu.dy - 17)));
    final TextPainter lim = _maquetar('límite ${_kg(limite)}', estiloLimite);
    lim.paint(canvas, Offset(0, min(yl + 2, size.height - lim.height)));
  }

  TextPainter _maquetar(String t, TextStyle estilo) =>
      TextPainter(text: TextSpan(text: t, style: estilo), textDirection: TextDirection.ltr)..layout();

  @override
  bool shouldRepaint(covariant _Peso otro) =>
      otro.pesos != pesos || otro.limite != limite || otro.color != color;
}
