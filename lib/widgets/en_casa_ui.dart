// El perro dibujado (Mi vida y la tarjeta).
import 'package:flutter/material.dart';

/// Los colores de pelo, por índice.
const List<Color> kColoresDePerro = [Color(0xFFC68642), Color(0xFF3A2E2A), Color(0xFFE7D7B8)];

/// Un perro sentado, de lado. Cuadrado de [tam].
class DibujoDePerro extends StatelessWidget {
  final int color;
  final double tam;
  const DibujoDePerro({super.key, required this.color, this.tam = 64});

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: CustomPaint(size: Size.square(tam), painter: _Perro(kColoresDePerro[color % 3])));
}

class _Perro extends CustomPainter {
  final Color pelo;
  const _Perro(this.pelo);

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width / 100;
    canvas.scale(s);
    final Paint cuerpo = Paint()..color = pelo;
    final Paint oscuro = Paint()..color = Color.lerp(pelo, Colors.black, 0.3)!;
    // Cola.
    canvas.drawPath(
        Path()
          ..moveTo(24, 74)
          ..quadraticBezierTo(4, 66, 10, 46),
        Paint()
          ..color = pelo
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round);
    // Lomo y pecho, sentado.
    canvas.drawPath(
        Path()
          ..moveTo(22, 88)
          ..quadraticBezierTo(20, 56, 48, 46)
          ..lineTo(70, 40)
          ..quadraticBezierTo(76, 62, 70, 88)
          ..close(),
        cuerpo);
    // Patas delanteras y la de atrás doblada.
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(60, 60, 9, 30), const Radius.circular(4)), cuerpo);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(71, 60, 9, 30), const Radius.circular(4)), oscuro);
    canvas.drawOval(const Rect.fromLTWH(24, 68, 30, 22), oscuro);
    // Cabeza, hocico, oreja, ojo y nariz.
    canvas.drawCircle(const Offset(68, 30), 17, cuerpo);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(74, 28, 22, 13), const Radius.circular(6)), cuerpo);
    canvas.drawPath(
        Path()
          ..moveTo(56, 18)
          ..quadraticBezierTo(48, 34, 58, 42)
          ..quadraticBezierTo(66, 30, 64, 17)
          ..close(),
        oscuro);
    canvas.drawCircle(const Offset(75, 24), 2.4, Paint()..color = Colors.black);
    canvas.drawCircle(const Offset(95, 31), 3.4, Paint()..color = Colors.black);
    // El collar.
    canvas.drawLine(
        const Offset(57, 44),
        const Offset(72, 46),
        Paint()
          ..color = const Color(0xFFE53935)
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(covariant _Perro old) => old.pelo != pelo;
}
