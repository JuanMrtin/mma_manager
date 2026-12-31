// La salida a la jaula (lib/widgets/cinematica_ui.dart): el pabellón con su
// puerta octogonal, la pasarela y la jaula al fondo, y la bandera de tela.
//
// Todo lo quieto es una sola imagen, más ancha que la pantalla, que la cámara
// recorre; en cada fotograma solo se mueven las luces, la gente y la bandera.
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/marca.dart';
import 'banderas.dart';

double _azar(int i, int k) {
  final double v = sin(i * 127.1 + k * 311.7) * 43758.5453;
  return v - v.floorToDouble();
}

class Decorado {
  /// Cuánto más ancho que la pantalla es el decorado.
  static const double ancho = 1.3;

  /// Dónde está el centro de la puerta, en anchos de pantalla.
  static const double puerta = 0.36;

  /// El radio de la puerta, en estaturas del que sale.
  static const double radio = 0.66;

  static Path octogono(Offset c, double r) => Marca.octogono(c, r);

  /// [camiseta] y [publico]: parte de la grada va con tu camiseta.
  static ui.Image hornear(Size pantalla, double escala, Color esquina, {Color? camiseta, double publico = 0}) {
    final double w = pantalla.width, h = pantalla.height;
    final double total = w * ancho;
    final double piso = h * 0.76, alto = h * 0.40;
    final int pw = max(2, (total * escala).round()), ph = max(2, (h * escala).round());
    final ui.PictureRecorder rec = ui.PictureRecorder();
    final Canvas c = Canvas(rec, Rect.fromLTWH(0, 0, pw.toDouble(), ph.toDouble()));
    c.scale(escala);
    _fondo(c, total, h, piso);
    _grada(c, w, total, h, piso, alto, esquina, camiseta, publico);
    _estructura(c, w, total, h, piso);
    _puerta(c, Offset(w * puerta, piso - alto * radio * 0.924), alto * radio, piso, h, esquina);
    _jaula(c, w, total, h, piso, alto, esquina);
    _valla(c, w, total, h, piso, alto);
    _pasarela(c, w, total, h, piso, alto, esquina);
    final ui.Picture p = rec.endRecording();
    final ui.Image im = p.toImageSync(pw, ph);
    p.dispose();
    return im;
  }

  static void _fondo(Canvas c, double total, double h, double piso) {
    c.drawRect(
        Rect.fromLTWH(0, 0, total, h),
        Paint()
          ..shader = ui.Gradient.linear(Offset.zero, Offset(0, piso),
              const [Color(0xFF050409), Color(0xFF110B16), Color(0xFF1D111B)], const [0, 0.55, 1]));
  }

  /// La grada, fila a fila, de lo lejano a lo cercano.
  static void _grada(
      Canvas c, double w, double total, double h, double piso, double alto, Color esquina, Color? camiseta, double publico) {
    const int filas = 8;
    final double arriba = h * 0.25, abajo = piso - alto * 0.16;
    final Paint p = Paint();
    for (int f = 0; f < filas; f++) {
      final double q = f / (filas - 1);
      final double y = arriba + (abajo - arriba) * q;
      final double r = w * (0.0105 + 0.0125 * q);
      final Color tela = Color.lerp(const Color(0xFF130F1A), const Color(0xFF2C2030), q)!;
      int i = 0;
      for (double x = -r * _azar(f, 3) * 2; x < total + r * 2; x += r * 2.55, i++) {
        final int n = f * 97 + i;
        final Offset o = Offset(x + (_azar(n, 4) - 0.5) * r, y + (_azar(n, 5) - 0.5) * r * 0.9);
        final double z = 0.85 + 0.3 * _azar(n, 6);
        final bool tuyo = camiseta != null && _azar(n, 12) < publico * 0.45;
        final Color suyo = tuyo
            // Más apagados cuanto más lejos.
            ? Color.lerp(camiseta, const Color(0xFF140F1A), 0.62 - 0.34 * q)!
            : Color.lerp(tela, _azar(n, 7) > 0.82 ? esquina : const Color(0xFF4A3A4E), 0.18 * _azar(n, 8) + 0.05)!;
        // Uno de cada nueve, en pie con los brazos arriba.
        if (_azar(n, 9) > 0.89) {
          final Paint brazo = Paint()
            ..strokeWidth = r * 0.62 * z
            ..strokeCap = StrokeCap.round
            ..color = suyo;
          c.drawLine(o + Offset(-r * 0.9, r * 1.4), o + Offset(-r * 1.5, -r * 1.3), brazo);
          c.drawLine(o + Offset(r * 0.9, r * 1.4), o + Offset(r * 1.5, -r * 1.3), brazo);
        }
        c.drawOval(Rect.fromCenter(center: o + Offset(0, r * 2.1 * z), width: r * 3.1 * z, height: r * 2.8 * z), p..color = suyo);
        c.drawCircle(o, r * 0.86 * z, p..color = Color.lerp(suyo, const Color(0xFF8A6A66), 0.22)!);
        if (_azar(n, 10) > 0.55) {
          c.drawArc(Rect.fromCircle(center: o, radius: r * 0.86 * z), pi * 1.08, pi * 0.84, false, Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * 0.22
            ..color = (_azar(n, 11) > 0.5 ? const Color(0xFFFFC866) : esquina).withValues(alpha: 0.16 + 0.22 * q));
        }
      }
      // La neblina entre filas: las de atrás, más lejos.
      c.drawRect(Rect.fromLTWH(0, y - r, total, r * 4.5), Paint()..color = const Color(0xFF1A0F1E).withValues(alpha: 0.20 * (1 - q)));
    }
    // Pantallas de móvil grabando.
    for (int i = 0; i < 40; i++) {
      final Offset o = Offset(total * _azar(i, 21), arriba + (abajo - arriba) * _azar(i, 22));
      c.drawCircle(o, w * 0.0085, Paint()..color = const Color(0x22CFE4FF));
      c.drawRect(Rect.fromCenter(center: o, width: w * 0.006, height: w * 0.011), Paint()..color = const Color(0xB3DDEBFF));
    }
  }

  /// La estructura del techo con sus focos.
  static void _estructura(Canvas c, double w, double total, double h, double piso) {
    final double y0 = h * 0.185, y1 = h * 0.212;
    final Paint barra = Paint()
      ..strokeWidth = w * 0.008
      ..color = const Color(0xFF3A3542);
    c.drawLine(Offset(0, y0), Offset(total, y0), barra);
    c.drawLine(Offset(0, y1), Offset(total, y1), barra);
    final Paint riostra = Paint()
      ..strokeWidth = w * 0.004
      ..color = const Color(0xFF2C2833);
    final double paso = w * 0.055;
    for (double x = 0; x < total; x += paso) {
      c.drawLine(Offset(x, y1), Offset(x + paso / 2, y0), riostra);
      c.drawLine(Offset(x + paso / 2, y0), Offset(x + paso, y1), riostra);
    }
    for (double x = w * 0.08; x < total; x += w * 0.19) {
      final Offset o = Offset(x, y1 + h * 0.014);
      c.drawRect(Rect.fromCenter(center: o - Offset(0, h * 0.007), width: w * 0.05, height: h * 0.018), Paint()..color = const Color(0xFF17141C));
      c.drawCircle(o + Offset(0, h * 0.005), w * 0.075, Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(o + Offset(0, h * 0.005), w * 0.075, const [Color(0x66FFE9B0), Color(0x00FFE9B0)]));
      c.drawOval(Rect.fromCenter(center: o + Offset(0, h * 0.004), width: w * 0.038, height: h * 0.010), Paint()..color = const Color(0xFFFFF6D8));
    }
  }

  /// La puerta octogonal por la que sales, con la luz de detrás.
  static void _puerta(Canvas c, Offset o, double r, double piso, double h, Color esquina) {
    // Las dos columnas de luces.
    for (final double lado in const [-1.0, 1.0]) {
      final double x = o.dx + lado * r * 1.42;
      final Rect col = Rect.fromLTRB(x - r * 0.11, h * 0.235, x + r * 0.11, piso);
      c.drawRect(col, Paint()..color = const Color(0xFF15121B));
      c.drawRect(col, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0xFF3A3542));
      final Rect tira = Rect.fromLTRB(x - r * 0.028, h * 0.25, x + r * 0.028, piso - 4);
      c.drawRect(tira.inflate(r * 0.03), Paint()
        ..color = esquina.withValues(alpha: 0.55)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.06));
      c.drawRect(tira, Paint()..color = Color.lerp(esquina, Colors.white, 0.45)!);
      for (double y = tira.top; y < tira.bottom; y += r * 0.12) {
        c.drawRect(Rect.fromLTWH(tira.left, y, tira.width, r * 0.022), Paint()..color = const Color(0xFF15121B));
      }
    }
    c.save();
    c.clipRect(Rect.fromLTRB(o.dx - r * 1.6, 0, o.dx + r * 1.6, piso));
    c.drawPath(octogono(o, r * 1.2), Paint()..color = const Color(0xFF07060A));
    c.drawPath(octogono(o, r * 1.13), Paint()
      ..shader = ui.Gradient.linear(o - Offset(r, r), o + Offset(r, r), const [Color(0xFF4A4254), Color(0xFF1B1721), Color(0xFF332C3C)],
          const [0, 0.5, 1]));
    // El neón de tu esquina, con su resplandor.
    c.drawPath(octogono(o, r * 1.055), Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.10
      ..color = esquina.withValues(alpha: 0.75)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.07));
    c.drawPath(octogono(o, r * 1.055), Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.032
      ..color = Color.lerp(esquina, Colors.white, 0.55)!);
    // El hueco: luz fuerte que viene de dentro.
    final Path hueco = octogono(o, r);
    c.drawPath(hueco, Paint()
      ..shader = ui.Gradient.radial(o + Offset(0, r * 0.25), r * 1.15, [
        const Color(0xFFFFF8E2),
        const Color(0xFFFFC866),
        Color.lerp(esquina, const Color(0xFF2A0E12), 0.35)!,
        const Color(0xFF17090E),
      ], const [0, 0.34, 0.72, 1]));
    c.save();
    c.clipPath(hueco);
    final Paint lama = Paint()..color = const Color(0x33120508);
    for (int i = -6; i <= 6; i++) {
      c.drawRect(Rect.fromLTWH(o.dx + i * r * 0.17 - r * 0.028, o.dy - r, r * 0.056, r * 2), lama);
    }
    c.restore();
    c.drawPath(hueco, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.022
      ..color = Marca.oro);
    for (int i = 0; i < 24; i++) {
      final double a = i * 2 * pi / 24 + pi / 24;
      // Sobre el octógono, no sobre un círculo: el radio de cada lado.
      final double seg = ((a - pi / 8) % (pi / 4)) - pi / 8;
      final double rr = r * 1.13 * cos(pi / 8) / cos(seg) * 0.985;
      final Offset b = o + Offset(cos(a), sin(a)) * rr;
      c.drawCircle(b, r * 0.022, Paint()..color = const Color(0xFFFFF0C0));
    }
    c.restore();
  }

  /// La jaula a la que vas, al otro lado del pabellón.
  static void _jaula(Canvas c, double w, double total, double h, double piso, double alto, Color esquina) {
    final double x0 = total - w * 0.27, x1 = total + w * 0.02;
    final double suelo = piso - h * 0.040, techo = suelo - alto * 0.62;
    // La tarima, con su faldón.
    final Rect tarima = Rect.fromLTRB(x0 - w * 0.03, suelo, x1, piso);
    c.drawRect(tarima, Paint()..color = const Color(0xFF100C14));
    c.drawRect(Rect.fromLTWH(tarima.left, suelo, tarima.width, h * 0.007), Paint()..color = esquina);
    c.save();
    c.clipRect(Rect.fromLTRB(x0, techo, x1, suelo));
    c.drawRect(Rect.fromLTRB(x0, techo, x1, suelo), Paint()..color = const Color(0x59000000));
    final Paint malla = Paint()
      ..strokeWidth = 1
      ..color = const Color(0x59C9CEDB);
    final double paso = w * 0.028;
    for (double d = -(suelo - techo); d < x1 - x0; d += paso) {
      c.drawLine(Offset(x0 + d, suelo), Offset(x0 + d + (suelo - techo), techo), malla);
      c.drawLine(Offset(x0 + d, techo), Offset(x0 + d + (suelo - techo), suelo), malla);
    }
    c.restore();
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(x0 - w * 0.012, techo - h * 0.012, x1, techo + h * 0.008), Radius.circular(h * 0.01)),
        Paint()..color = const Color(0xFF24202C));
    for (final (double x, Color tono) in [(x0, esquina), (x0 + w * 0.17, const Color(0xFF2E2A38))]) {
      final RRect poste = RRect.fromRectAndRadius(
          Rect.fromLTRB(x - w * 0.02, techo - h * 0.028, x + w * 0.02, suelo), Radius.circular(w * 0.018));
      c.drawRRect(poste, Paint()..color = tono);
      c.drawRRect(poste.deflate(w * 0.008), Paint()..color = Colors.white.withValues(alpha: 0.10));
      c.drawRRect(poste, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Marca.tinta);
    }
  }

  /// La valla que separa a la gente de la pasarela.
  static void _valla(Canvas c, double w, double total, double h, double piso, double alto) {
    final double y0 = piso - alto * 0.20, y1 = piso - h * 0.012;
    final double fin = total - w * 0.31;
    c.drawRect(Rect.fromLTRB(0, y0, fin, y1), Paint()..color = const Color(0x8C0A070E));
    final Paint barra = Paint()
      ..strokeWidth = w * 0.0075
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF6E7282);
    final Paint fina = Paint()
      ..strokeWidth = w * 0.0038
      ..color = const Color(0xFF4A4D5B);
    for (double x = w * 0.01; x < fin; x += w * 0.028) {
      c.drawLine(Offset(x, y0), Offset(x, y1), fina);
    }
    for (double x = 0; x < fin; x += w * 0.17) {
      c.drawLine(Offset(x, y0), Offset(x, y1), barra);
    }
    c.drawLine(Offset(0, y0), Offset(fin, y0), barra);
    c.drawLine(Offset(0, y0 + 1), Offset(fin, y0 + 1), Paint()
      ..strokeWidth = 1
      ..color = const Color(0x80FFFFFF));
  }

  /// La pasarela, brillante, y lo que queda por debajo (donde van los textos).
  static void _pasarela(Canvas c, double w, double total, double h, double piso, double alto, Color esquina) {
    final double atras = piso - h * 0.016, delante = piso + h * 0.030;
    c.drawRect(
        Rect.fromLTRB(0, atras, total, delante),
        Paint()
          ..shader = ui.Gradient.linear(Offset(0, atras), Offset(0, delante), const [Color(0xFF3A2E42), Color(0xFF16101C)]));
    // El reflejo de la puerta en el suelo.
    final Offset luz = Offset(w * puerta, atras);
    c.save();
    c.clipRect(Rect.fromLTRB(0, atras, total, delante + h * 0.05));
    c.translate(luz.dx, luz.dy);
    c.scale(1, 0.24);
    c.drawCircle(Offset.zero, alto * 0.8, Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(Offset.zero, alto * 0.8, const [Color(0x99FFC866), Color(0x00FFC866)]));
    c.restore();
    for (final (double y, double g) in [(atras, h * 0.003), (delante, h * 0.0055)]) {
      c.drawRect(Rect.fromLTWH(0, y - g / 2, total, g), Paint()..color = Color.lerp(esquina, Marca.oro, 0.55)!);
      c.drawRect(Rect.fromLTWH(0, y - g * 1.6, total, g * 3.2), Paint()..color = esquina.withValues(alpha: 0.22));
    }
    c.drawRect(Rect.fromLTRB(0, delante + h * 0.003, total, h), Paint()..color = const Color(0xFF0B080D));
    c.drawRect(
        Rect.fromLTRB(0, delante, total, h),
        Paint()
          ..shader = ui.Gradient.linear(
              Offset(0, delante), Offset(0, h), const [Color(0x661D111B), Color(0xFF0B0508)], const [0, 0.55]));
    c.drawRect(Rect.fromLTWH(0, 0, total, h * 0.17),
        Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, h * 0.17), const [Color(0xE6050409), Color(0x00050409)]));
  }
}

const int _nc = 22, _nf = 8;
final Float32List _pos = Float32List((_nc + 1) * (_nf + 1) * 2);
final Float32List _tex = Float32List((_nc + 1) * (_nf + 1) * 2);
final Int32List _luz = Int32List((_nc + 1) * (_nf + 1));
final Uint16List _indices = () {
  final Uint16List l = Uint16List(_nc * _nf * 6);
  int k = 0;
  for (int i = 0; i < _nc; i++) {
    for (int j = 0; j < _nf; j++) {
      final int a = i * (_nf + 1) + j, b = a + _nf + 1;
      l[k++] = a;
      l[k++] = b;
      l[k++] = a + 1;
      l[k++] = b;
      l[k++] = b + 1;
      l[k++] = a + 1;
    }
  }
  return l;
}();

/// Una bandera de tela cogida por sus dos esquinas de arriba, en [izq] y [der]:
/// el borde cuelga entre las manos, abajo vuela más que arriba y cada pliegue
/// cambia de luz. Una sola malla.
void pintarBanderaEnManos(Canvas canvas, String pais, Offset izq, Offset der, double t, {double alfa = 1, bool borde = true}) {
  final ui.Image im = imagenDeBandera(pais);
  final double iw = im.width.toDouble(), ih = im.height.toDouble();
  final double ancho = (der - izq).distance;
  final double alto = ancho * ih / iw, amp = ancho * 0.075;
  final int a = (255 * alfa.clamp(0.0, 1.0)).round();
  for (int i = 0; i <= _nc; i++) {
    final double u = i / _nc;
    final Offset arriba = Offset.lerp(izq, der, u)!;
    // Las manos no se mueven; lo de en medio se descuelga.
    final double panza = sin(u * pi);
    for (int j = 0; j <= _nf; j++) {
      final double v = j / _nf;
      final double f = u * 3.2 * pi - t * 6.2 + v * 1.7;
      final double rizo = sin(u * 6.1 * pi - t * 10.0 + v * 3.4) * v * v;
      // Cuánto vuela este punto: nada en las manos, todo en el bajo.
      final double suelto = (panza * 0.45 + v * 0.75).clamp(0.0, 1.0);
      final int n = i * (_nf + 1) + j;
      _pos[n * 2] = arriba.dx + (u - 0.5) * ancho * 0.10 * v - ancho * 0.09 * v * v + amp * 0.45 * cos(f) * suelto;
      _pos[n * 2 + 1] = arriba.dy +
          panza * ancho * 0.07 * (1 + 0.25 * sin(t * 3.1)) +
          v * alto +
          amp * (sin(f) * suelto + 0.35 * rizo);
      _tex[n * 2] = u * iw;
      _tex[n * 2 + 1] = v * ih;
      // La cresta recibe la luz y el fondo del pliegue se queda en sombra.
      final double l = (0.82 + 0.24 * cos(f) * min(1.0, v + 0.3) + 0.08 * cos(u * 11 - t * 8 + v * 4) * v - 0.06 * v).clamp(0.50, 1.0);
      final int g = (255 * l).round();
      _luz[n] = (a << 24) | (g << 16) | (g << 8) | g;
    }
  }
  final Paint pintura = Paint()
    ..filterQuality = FilterQuality.medium
    ..shader = ui.ImageShader(im, TileMode.clamp, TileMode.clamp, Matrix4.identity().storage);
  final ui.Vertices malla =
      ui.Vertices.raw(ui.VertexMode.triangles, _pos, textureCoordinates: _tex, colors: _luz, indices: _indices);
  canvas.drawVertices(malla, BlendMode.modulate, pintura);
  malla.dispose();
  if (!borde) return;
  Offset punto(int i, int j) {
    final int n = i * (_nf + 1) + j;
    return Offset(_pos[n * 2], _pos[n * 2 + 1]);
  }

  final Path contorno = Path()..moveTo(punto(0, 0).dx, punto(0, 0).dy);
  for (int i = 1; i <= _nc; i++) {
    contorno.lineTo(punto(i, 0).dx, punto(i, 0).dy);
  }
  for (int j = 1; j <= _nf; j++) {
    contorno.lineTo(punto(_nc, j).dx, punto(_nc, j).dy);
  }
  for (int i = _nc - 1; i >= 0; i--) {
    contorno.lineTo(punto(i, _nf).dx, punto(i, _nf).dy);
  }
  contorno.close();
  canvas.drawPath(
      contorno,
      Paint()
        ..style = PaintingStyle.stroke
        // En proporción: aquí puede venir en puntos o en estaturas.
        ..strokeWidth = ancho * 0.012
        ..strokeJoin = StrokeJoin.round
        ..color = Marca.tinta.withValues(alpha: alfa));
}
