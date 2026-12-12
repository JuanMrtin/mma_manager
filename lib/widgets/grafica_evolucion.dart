// Gráfica de evolución, de Draft to Glory: una línea con puntos, sin paquetes
// externos. Cada punto es una pelea y su color dice cómo acabó.
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class GraficaEvolucion extends StatelessWidget {
  final List<int> valores;
  final List<Color> puntos;
  final String desde;
  final String hasta;
  final Color color;

  const GraficaEvolucion({
    super.key,
    required this.valores,
    required this.puntos,
    required this.desde,
    required this.hasta,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Tu nivel pasó de ${valores.first} a ${valores.last}',
      child: SizedBox(
        height: 120,
        child: CustomPaint(
          size: Size.infinite,
          painter: _Lineas(
            valores: valores,
            puntos: puntos,
            desde: desde,
            hasta: hasta,
            color: color,
            estiloEje: AppTheme.body(size: 10, color: AppColors.muted),
            estiloValor: AppTheme.stat(size: 12, color: color),
          ),
        ),
      ),
    );
  }
}

class _Lineas extends CustomPainter {
  final List<int> valores;
  final List<Color> puntos;
  final String desde;
  final String hasta;
  final Color color;
  final TextStyle estiloEje;
  final TextStyle estiloValor;

  _Lineas({
    required this.valores,
    required this.puntos,
    required this.desde,
    required this.hasta,
    required this.color,
    required this.estiloEje,
    required this.estiloValor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double alto = size.height - 18;
    final double maximo = valores.reduce((a, b) => a > b ? a : b).toDouble();
    final double minimo = valores.reduce((a, b) => a < b ? a : b).toDouble();
    final double rango = maximo == minimo ? 1 : maximo - minimo;
    final double paso = size.width / (valores.length - 1);

    Offset punto(int i) {
      final double x = (paso * i).clamp(4.0, size.width - 4);
      return Offset(x, alto - ((valores[i] - minimo) / rango) * alto * 0.72 - alto * 0.12);
    }

    canvas.drawLine(
      Offset(0, alto),
      Offset(size.width, alto),
      Paint()
        ..color = AppColors.border
        ..strokeWidth = 1,
    );

    final Path area = Path()..moveTo(0, alto);
    final Path linea = Path();
    for (int i = 0; i < valores.length; i++) {
      final Offset p = punto(i);
      area.lineTo(p.dx, p.dy);
      i == 0 ? linea.moveTo(p.dx, p.dy) : linea.lineTo(p.dx, p.dy);
    }
    area
      ..lineTo(size.width, alto)
      ..close();
    canvas.drawPath(area, Paint()..color = color.withValues(alpha: 0.1));
    canvas.drawPath(
      linea,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    for (int i = 0; i < valores.length; i++) {
      canvas.drawCircle(punto(i), 3, Paint()..color = puntos[i]);
    }

    _texto(canvas, '${valores.first}', punto(0) + const Offset(0, -18), estiloValor);
    _texto(canvas, '${valores.last}', punto(valores.length - 1) + const Offset(-16, -18), estiloValor);
    _texto(canvas, desde, Offset(0, alto + 4), estiloEje);
    final TextPainter fin = _maquetar(hasta, estiloEje);
    fin.paint(canvas, Offset(size.width - fin.width, alto + 4));
  }

  TextPainter _maquetar(String t, TextStyle estilo) =>
      TextPainter(text: TextSpan(text: t, style: estilo), textDirection: TextDirection.ltr)..layout();

  void _texto(Canvas canvas, String t, Offset en, TextStyle estilo) =>
      _maquetar(t, estilo).paint(canvas, en);

  @override
  bool shouldRepaint(covariant _Lineas otro) => otro.valores != valores || otro.color != color;
}
