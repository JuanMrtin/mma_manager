/// Las banderas de las nacionalidades del juego, ondeando. Cada una se dibuja
/// una vez en una imagen y se mueve como una malla: barato en cada fotograma.
library;

import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

const double _ancho = 180, _alto = 120;

final Map<String, ui.Image> _hechas = {};

ui.Image imagenDeBandera(String pais) => _hechas[pais] ??= _dibuja(pais);

ui.Image _dibuja(String pais) {
  final ui.PictureRecorder rec = ui.PictureRecorder();
  final Canvas c = Canvas(rec, const Rect.fromLTWH(0, 0, _ancho, _alto));
  final Paint p = Paint();
  void rect(double x, double y, double w, double h, int color) {
    c.drawRect(Rect.fromLTWH(x, y, w, h), p..color = Color(color));
  }

  void horizontales(List<(int, double)> franjas) {
    final double suma = franjas.fold(0, (a, f) => a + f.$2);
    double y = 0;
    for (final (color, parte) in franjas) {
      final double h = _alto * parte / suma;
      rect(0, y, _ancho, h + 0.5, color);
      y += h;
    }
  }

  void verticales(List<int> colores) {
    for (int i = 0; i < colores.length; i++) {
      rect(_ancho * i / colores.length, 0, _ancho / colores.length + 0.5, _alto, colores[i]);
    }
  }

  void circulo(double x, double y, double r, int color) => c.drawCircle(Offset(x, y), r, p..color = Color(color));

  void estrella(double x, double y, double r, int color) {
    final Path e = Path();
    for (int i = 0; i < 10; i++) {
      final double a = -pi / 2 + i * pi / 5, rr = i.isEven ? r : r * 0.42;
      final Offset o = Offset(x + cos(a) * rr, y + sin(a) * rr);
      i == 0 ? e.moveTo(o.dx, o.dy) : e.lineTo(o.dx, o.dy);
    }
    c.drawPath(e..close(), p..color = Color(color));
  }

  const int blanco = 0xFFF4F2EC, rojo = 0xFFC8102E, azul = 0xFF0B3D91, verde = 0xFF0C7A3D, amarillo = 0xFFF6C20E, negro = 0xFF16161A;
  switch (pais) {
    case 'España':
      horizontales([(rojo, 1), (amarillo, 2), (rojo, 1)]);
    case 'Brasil':
      rect(0, 0, _ancho, _alto, 0xFF149B45);
      c.drawPath(
          Path()..addPolygon(const [Offset(14, 60), Offset(90, 10), Offset(166, 60), Offset(90, 110)], true),
          p..color = const Color(amarillo));
      circulo(90, 60, 27, azul);
    case 'EE.UU.':
      horizontales([for (int i = 0; i < 13; i++) (i.isEven ? rojo : blanco, 1)]);
      rect(0, 0, 80, _alto * 7 / 13, azul);
      for (int f = 0; f < 4; f++) {
        for (int k = 0; k < 6; k++) {
          circulo(8 + k * 13, 9 + f * 15, 2.4, blanco);
        }
      }
    case 'Rusia':
      horizontales([(blanco, 1), (azul, 1), (rojo, 1)]);
    case 'Japón':
      rect(0, 0, _ancho, _alto, blanco);
      circulo(90, 60, 36, rojo);
    case 'Corea del Sur':
      rect(0, 0, _ancho, _alto, blanco);
      c.drawArc(Rect.fromCircle(center: const Offset(90, 60), radius: 30), pi, pi, true, p..color = const Color(rojo));
      c.drawArc(Rect.fromCircle(center: const Offset(90, 60), radius: 30), 0, pi, true, p..color = const Color(azul));
      for (final (double x, double y) in const [(34.0, 30.0), (146.0, 30.0), (34.0, 90.0), (146.0, 90.0)]) {
        for (int i = -1; i <= 1; i++) {
          rect(x - 11, y + i * 7 - 2, 22, 4, negro);
        }
      }
    case 'Polonia':
      horizontales([(blanco, 1), (rojo, 1)]);
    case 'Reino Unido':
      rect(0, 0, _ancho, _alto, azul);
      c.drawLine(Offset.zero, const Offset(_ancho, _alto), Paint()..color = const Color(blanco)..strokeWidth = 24);
      c.drawLine(const Offset(_ancho, 0), const Offset(0, _alto), Paint()..color = const Color(blanco)..strokeWidth = 24);
      c.drawLine(Offset.zero, const Offset(_ancho, _alto), Paint()..color = const Color(rojo)..strokeWidth = 10);
      c.drawLine(const Offset(_ancho, 0), const Offset(0, _alto), Paint()..color = const Color(rojo)..strokeWidth = 10);
      rect(72, 0, 36, _alto, blanco);
      rect(0, 42, _ancho, 36, blanco);
      rect(80, 0, 20, _alto, rojo);
      rect(0, 50, _ancho, 20, rojo);
    case 'Rep. Checa':
      horizontales([(blanco, 1), (rojo, 1)]);
      c.drawPath(Path()..addPolygon(const [Offset.zero, Offset(90, 60), Offset(0, _alto)], true), p..color = const Color(azul));
    case 'Irlanda':
      verticales([verde, blanco, 0xFFF5821F]);
    case 'México':
      verticales([verde, blanco, rojo]);
      circulo(90, 60, 13, 0xFF7A5A28);
    case 'Kazajistán':
      rect(0, 0, _ancho, _alto, 0xFF00A8C6);
      circulo(92, 52, 22, amarillo);
      rect(58, 82, 68, 7, amarillo);
      rect(10, 0, 9, _alto, amarillo);
    case 'Georgia':
      rect(0, 0, _ancho, _alto, blanco);
      rect(80, 0, 20, _alto, rojo);
      rect(0, 50, _ancho, 20, rojo);
      for (final (double x, double y) in const [(40.0, 25.0), (140.0, 25.0), (40.0, 95.0), (140.0, 95.0)]) {
        rect(x - 10, y - 3, 20, 6, rojo);
        rect(x - 3, y - 10, 6, 20, rojo);
      }
    case 'Francia':
      verticales([0xFF0055A4, blanco, 0xFFEF4135]);
    case 'Australia':
      rect(0, 0, _ancho, _alto, azul);
      rect(34, 0, 12, 60, blanco);
      rect(0, 24, 80, 12, blanco);
      rect(37, 0, 6, 60, rojo);
      rect(0, 27, 80, 6, rojo);
      estrella(40, 92, 16, blanco);
      estrella(128, 24, 8, blanco);
      estrella(108, 58, 8, blanco);
      estrella(150, 50, 8, blanco);
      estrella(130, 96, 9, blanco);
    case 'Canadá':
      rect(0, 0, _ancho, _alto, blanco);
      rect(0, 0, 45, _alto, rojo);
      rect(135, 0, 45, _alto, rojo);
      estrella(90, 56, 30, rojo);
      rect(87, 68, 6, 26, rojo);
    case 'Daguestán':
      horizontales([(verde, 1), (azul, 1), (rojo, 1)]);
    case 'Chechenya':
      horizontales([(verde, 6), (blanco, 1), (rojo, 3)]);
      rect(16, 0, 12, _alto, blanco);
    default:
      // Un país sin dibujo: una bandera lisa con su estrella.
      rect(0, 0, _ancho, _alto, 0xFF2A2D3A);
      estrella(90, 60, 30, amarillo);
  }
  final ui.Picture foto = rec.endRecording();
  final ui.Image im = foto.toImageSync(_ancho.toInt(), _alto.toInt());
  foto.dispose();
  return im;
}

/// Las que se ha comprobado que tienen dibujo propio (para las pruebas).
const List<String> kPaisesConBandera = [
  'España', 'Brasil', 'EE.UU.', 'Rusia', 'Japón', 'Corea del Sur', 'Polonia', 'Reino Unido', 'Rep. Checa', 'Irlanda', 'México',
  'Kazajistán', 'Georgia', 'Francia', 'Australia', 'Canadá', 'Daguestán', 'Chechenya',
];

/// Pinta la bandera de [pais] sobre la malla que da [en] (u a lo ancho y v
/// a lo alto, de 0 a 1). [sombra] oscurece los pliegues según [fase].
void pintarBandera(Canvas canvas, String pais, Offset Function(double u, double v) en, {double fase = 0, double alfa = 1}) {
  const int nc = 12, nf = 2;
  final ui.Image im = imagenDeBandera(pais);
  final List<Offset> pos = [], tex = [];
  final List<Color> tonos = [];
  for (int i = 0; i < nc; i++) {
    for (int j = 0; j < nf; j++) {
      final double u0 = i / nc, u1 = (i + 1) / nc, v0 = j / nf, v1 = (j + 1) / nf;
      for (final (double u, double v) in [(u0, v0), (u1, v0), (u0, v1), (u1, v0), (u1, v1), (u0, v1)]) {
        pos.add(en(u, v));
        tex.add(Offset(u * _ancho, v * _alto));
        // Los pliegues: más oscuros donde la tela se hunde.
        final double luz = 0.82 + 0.18 * cos(u * 3 * pi - fase);
        tonos.add(Color.fromRGBO((255 * luz).round(), (255 * luz).round(), (255 * luz).round(), alfa));
      }
    }
  }
  final Paint pintura = Paint()..shader = ui.ImageShader(im, TileMode.clamp, TileMode.clamp, Matrix4.identity().storage);
  final ui.Vertices malla = ui.Vertices(VertexMode.triangles, pos, textureCoordinates: tex, colors: tonos);
  canvas.drawVertices(malla, BlendMode.modulate, pintura);
  malla.dispose();
}
