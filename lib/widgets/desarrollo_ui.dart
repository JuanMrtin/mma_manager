// Las piezas del centro de desarrollo: el atributo con lo que ha cambiado,
// las barras de lo que más se ha movido, la curva de la carrera y el anillo
// de la media. Solo pintan lo que les llega (lib/home/desarrollo.dart).
import 'dart:math';

import 'package:flutter/material.dart';

import '../desarrollo.dart';
import '../disciplinas.dart' show Deporte;
import '../theme/app_theme.dart';
import '../traduccion/traducir.dart';
import 'glow_bar.dart';
import 'kit.dart';
import 'tx.dart';

/// Un atributo con su barra, su techo y lo que ha cambiado desde la última
/// foto (null: aún no hay con qué comparar).
class FilaDeAtributo extends StatelessWidget {
  final String nombre;
  final int valor;
  final int techo;
  final int? cambio;

  const FilaDeAtributo(this.nombre, this.valor, {super.key, this.techo = 100, this.cambio});

  @override
  Widget build(BuildContext context) {
    final Color c = tierColor(valor);
    final int d = cambio ?? 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        SizedBox(
          width: 104,
          child: Tx(nombre, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 12.5, color: AppColors.silver)),
        ),
        Expanded(child: GlowBar(value: valor / 100, color: c, height: 7, mark: techo < 100 ? techo / 100 : null)),
        const SizedBox(width: 8),
        SizedBox(
          width: 26,
          child: Tx('$valor', textAlign: TextAlign.right, style: AppTheme.stat(size: 15, color: c)),
        ),
        SizedBox(
          width: 30,
          child: cambio == null || d == 0
              ? const SizedBox.shrink()
              : Tx(d > 0 ? '+$d' : '$d',
                  textAlign: TextAlign.right,
                  style: AppTheme.stat(size: 12, color: d > 0 ? AppColors.success : AppColors.danger)),
        ),
      ]),
    );
  }
}

/// Lo que más se ha movido: una barra hacia la derecha si sube y hacia la
/// izquierda si baja, desde el centro.
class BarrasDeCambio extends StatelessWidget {
  final List<MapEntry<String, int>> cambios;

  /// De qué vives: cada habilidad, con su nombre de allí.
  final Deporte? deporte;

  const BarrasDeCambio(this.cambios, {this.deporte, super.key});

  @override
  Widget build(BuildContext context) {
    final int tope = cambios.fold(1, (a, e) => max(a, e.value.abs()));
    return Column(children: [
      for (final e in cambios)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            SizedBox(
              width: 112,
              child: Tx(nombreDelValor(e.key, deporte),
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 12.5, color: AppColors.silver)),
            ),
            Expanded(
              child: LayoutBuilder(builder: (_, caja) {
                final double mitad = caja.maxWidth / 2;
                final double largo = max(4, mitad * e.value.abs() / tope);
                final bool sube = e.value > 0;
                final Color c = sube ? AppColors.success : AppColors.danger;
                return SizedBox(
                  height: 14,
                  child: Stack(children: [
                    Positioned(left: mitad - 0.5, top: 0, bottom: 0, child: Container(width: 1, color: AppColors.border)),
                    Positioned(
                      left: sube ? mitad : mitad - largo,
                      top: 3,
                      bottom: 3,
                      width: largo,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: sube ? Alignment.centerLeft : Alignment.centerRight,
                            end: sube ? Alignment.centerRight : Alignment.centerLeft,
                            colors: [c.withValues(alpha: 0.35), c],
                          ),
                          boxShadow: [BoxShadow(color: c.withValues(alpha: 0.35), blurRadius: 6)],
                        ),
                      ),
                    ),
                  ]),
                );
              }),
            ),
            SizedBox(
              width: 34,
              child: Tx(e.value > 0 ? '+${e.value}' : '${e.value}',
                  textAlign: TextAlign.right,
                  style: AppTheme.stat(size: 14, color: e.value > 0 ? AppColors.success : AppColors.danger)),
            ),
          ]),
        ),
    ]);
  }
}

/// El anillo de la media: lleno hasta la media, con la marca del techo
/// natural si se sabe.
class AnilloDeMedia extends StatelessWidget {
  final int media;
  final int? techo;
  final Color color;
  final double lado;

  const AnilloDeMedia({super.key, required this.media, this.techo, required this.color, this.lado = 84});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: lado,
      height: lado,
      child: CustomPaint(
        painter: _PintorDeAnillo(media / 100, techo == null ? null : techo! / 100, color),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Tx('$media', style: AppTheme.stat(size: lado * 0.34, color: AppColors.text)),
            Tx('MEDIA', style: AppTheme.label(size: lado * 0.1)),
          ]),
        ),
      ),
    );
  }
}

class _PintorDeAnillo extends CustomPainter {
  final double valor;
  final double? techo;
  final Color color;

  _PintorDeAnillo(this.valor, this.techo, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final double grosor = size.width * 0.09;
    final Rect r = Offset.zero & size;
    final Rect arco = r.deflate(grosor / 2 + 2);
    const double inicio = -pi / 2;
    canvas.drawArc(arco, 0, 2 * pi, false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = grosor
          ..color = AppColors.border);
    canvas.drawArc(arco, inicio, 2 * pi * valor.clamp(0, 1), false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = grosor
          ..strokeCap = StrokeCap.butt
          ..shader = SweepGradient(
            startAngle: 0,
            endAngle: 2 * pi,
            transform: const GradientRotation(inicio),
            colors: [color.withValues(alpha: 0.55), color],
          ).createShader(arco));
    if (techo != null) {
      final double a = inicio + 2 * pi * techo!.clamp(0, 1);
      final Offset c = arco.center;
      final double rIn = arco.width / 2 - grosor * 0.8;
      final double rOut = arco.width / 2 + grosor * 0.8;
      canvas.drawLine(c + Offset(cos(a), sin(a)) * rIn, c + Offset(cos(a), sin(a)) * rOut,
          Paint()
            ..color = AppColors.text
            ..strokeWidth = 2.5);
    }
  }

  @override
  bool shouldRepaint(_PintorDeAnillo old) => old.valor != valor || old.techo != techo || old.color != color;
}

/// La forma de una carrera por edad: sube, se mantiene y cae a partir de la
/// edad del declive; la marca dice dónde estás.
class CurvaDeCarrera extends StatelessWidget {
  final int edad;
  final int declive;
  final Color color;

  const CurvaDeCarrera({super.key, required this.edad, required this.declive, required this.color});

  @override
  Widget build(BuildContext context) {
    final TextStyle eje = AppTheme.label(size: 7.5).copyWith(letterSpacing: 0.4);
    return SizedBox(
      height: 138,
      child: CustomPaint(
        size: Size.infinite,
        painter: _PintorDeCurva(
          edad: edad,
          declive: declive,
          color: color,
          etapas: [for (final e in EtapaDeCarrera.values) traducir(nombreDeEtapa(e)).toUpperCase()],
          estiloEje: eje,
        ),
      ),
    );
  }
}

class _PintorDeCurva extends CustomPainter {
  final int edad;
  final int declive;
  final Color color;
  final List<String> etapas;
  final TextStyle estiloEje;

  _PintorDeCurva({required this.edad, required this.declive, required this.color, required this.etapas, required this.estiloEje});

  static const int _desde = 18;
  static const int _hasta = 44;

  /// La forma: crece rápido de joven, se aplana en la plenitud y cae.
  double _nivel(double a) {
    final double d = declive.toDouble();
    if (a <= d - 6) return 0.35 + 0.55 * (1 - pow(1 - (a - _desde) / (d - 6 - _desde), 2).toDouble());
    if (a <= d) return 0.90 + 0.08 * sin(pi * (a - (d - 6)) / 6);
    final double t = (a - d) / (_hasta - d);
    return 0.90 - 0.62 * pow(t, 1.35).toDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    const double abajo = 30;
    final double alto = size.height - abajo;
    double x(double a) => (a - _desde) / (_hasta - _desde) * size.width;
    double y(double n) => 6 + (1 - n) * (alto - 6);

    // Las cuatro etapas, de fondo, con su nombre abajo.
    final List<double> cortes = [_desde.toDouble(), declive - 6.0, declive.toDouble(), declive + 4.0, _hasta.toDouble()];
    final EtapaDeCarrera aqui = etapaDe(edad, declive);
    for (int i = 0; i < 4; i++) {
      final double x0 = x(cortes[i].clamp(_desde, _hasta).toDouble());
      final double x1 = x(cortes[i + 1].clamp(_desde, _hasta).toDouble());
      if (x1 <= x0) continue;
      final bool esta = EtapaDeCarrera.values[i] == aqui;
      canvas.drawRect(Rect.fromLTRB(x0, 0, x1, alto), Paint()..color = color.withValues(alpha: esta ? 0.10 : 0.0));
      if (i > 0) {
        canvas.drawLine(Offset(x0, 0), Offset(x0, alto),
            Paint()
              ..color = AppColors.border
              ..strokeWidth = 1);
      }
      final tp = TextPainter(
        text: TextSpan(text: etapas[i], style: estiloEje.copyWith(color: esta ? color : AppColors.faint)),
        textDirection: TextDirection.ltr,
        maxLines: 2,
        textAlign: TextAlign.center,
      )..layout(maxWidth: max(0, x1 - x0 + 2));
      tp.paint(canvas, Offset(x0 + (x1 - x0 - tp.width) / 2, alto + 6));
    }

    // La curva, rellena por debajo.
    final Path linea = Path();
    for (double a = _desde.toDouble(); a <= _hasta; a += 0.25) {
      final Offset p = Offset(x(a), y(_nivel(a)));
      if (a == _desde) {
        linea.moveTo(p.dx, p.dy);
      } else {
        linea.lineTo(p.dx, p.dy);
      }
    }
    final Path relleno = Path.from(linea)
      ..lineTo(size.width, alto)
      ..lineTo(0, alto)
      ..close();
    canvas.drawPath(
        relleno,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: 0.30), color.withValues(alpha: 0.0)],
          ).createShader(Rect.fromLTWH(0, 0, size.width, alto)));
    canvas.drawPath(
        linea,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..color = color);

    // Tú.
    final double a = edad.clamp(_desde, _hasta).toDouble();
    final Offset tu = Offset(x(a), y(_nivel(a)));
    canvas.drawLine(Offset(tu.dx, tu.dy), Offset(tu.dx, alto),
        Paint()
          ..color = AppColors.text.withValues(alpha: 0.5)
          ..strokeWidth = 1);
    canvas.drawCircle(tu, 9, Paint()..color = color.withValues(alpha: 0.25));
    canvas.drawCircle(tu, 5.5, Paint()..color = AppColors.text);
    canvas.drawCircle(tu, 3.5, Paint()..color = color);
    final tp = TextPainter(
      text: TextSpan(text: '$edad', style: estiloEje.copyWith(color: AppColors.text, fontSize: 11)),
      textDirection: TextDirection.ltr,
    )..layout();
    final double tx = (tu.dx - tp.width / 2).clamp(0, size.width - tp.width).toDouble();
    tp.paint(canvas, Offset(tx, max(0, tu.dy - 24)));
  }

  @override
  bool shouldRepaint(_PintorDeCurva old) => old.edad != edad || old.declive != declive || old.color != color;
}
