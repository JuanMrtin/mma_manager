// Lo que hay en la vitrina, pintado: el cinturón de cada promotora con su forma
// y sus colores, y los trofeos, medallas, placas y guantes. Los diseños son del
// juego: no copian los de ninguna promotora real.
//
// En el cinturón, cada defensa es una piedra más en la placa. Lo que ya no está
// en casa se ve apagado, con su hueco.
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../historia_de_la_partida.dart' show siglasDelMuro;
import '../peso.dart' show nombrePeso;
import '../theme/app_theme.dart';
import '../theme/promo_skin.dart';
import '../traduccion/traducir.dart';
import '../vitrina.dart';

/// El metal: oro arriba, plata y bronce.
enum _Metal { oro, plata, bronce }

_Metal _metalDe(Ambito a) => switch (a) {
      Ambito.mundial || Ambito.torneo || Ambito.especial => _Metal.oro,
      Ambito.internacional || Ambito.interino => _Metal.plata,
      Ambito.regional || Ambito.nacional => _Metal.bronce,
    };

(Color claro, Color medio, Color oscuro) _tonos(_Metal m) => switch (m) {
      _Metal.oro => (const Color(0xFFFFF1B8), const Color(0xFFE2AE3A), const Color(0xFF7A4E0C)),
      _Metal.plata => (const Color(0xFFFFFFFF), const Color(0xFFB4BDC9), const Color(0xFF555E6B)),
      _Metal.bronce => (const Color(0xFFFFDDBA), const Color(0xFFC07B45), const Color(0xFF5E3316)),
    };

/// Una pieza de la vitrina, a cualquier tamaño ([ancho] por algo menos de la
/// mitad de alto en los cinturones; cuadrada en lo demás).
class PiezaPintada extends StatelessWidget {
  final Pieza pieza;
  final double ancho;
  const PiezaPintada(this.pieza, {super.key, required this.ancho});

  @override
  Widget build(BuildContext context) {
    final bool cinturon = pieza.tipo == TipoDePieza.cinturon;
    final PromoSkin piel = pieza.org.isEmpty ? PromoSkin.brand : PromoSkin.of(pieza.org);
    final String sitio = pieza.enCasa ? '' : ', ${traducir(dondeEsta(pieza))}';
    return Semantics(
      label: '${traducir(pieza.nombre)}$sitio',
      child: Opacity(
        opacity: pieza.enCasa ? 1 : 0.34,
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size(ancho, cinturon ? ancho * 0.44 : ancho),
            painter: cinturon
                ? _Cinturon(pieza.org, siglasDelMuro(pieza.org), nombrePeso(pieza.peso), _metalDe(pieza.ambito), pieza.ambito, piel, min(pieza.defensas, 14))
                : _Trofeo(pieza.tipo, _metalDe(pieza.ambito), piel, pieza.id.hashCode & 0xff, pieza.detalle),
          ),
        ),
      ),
    );
  }
}

/// Dónde está lo que no está en la pared.
String dondeEsta(Pieza p) => switch (p.donde) {
      DondeEsta.enCasa => 'En casa',
      DondeEsta.vendida => 'Vendido',
      DondeEsta.conLosTuyos => 'Con los tuyos',
      DondeEsta.enElGimnasio => 'En la pared del gimnasio',
      DondeEsta.enElMuseo => 'En el museo',
      DondeEsta.regalada => 'Regalado',
      DondeEsta.perdida => 'Perdido',
    };

Shader _brillo(Rect r, (Color, Color, Color) t, {double giro = 0.7}) => LinearGradient(
      begin: Alignment(-cos(giro), -sin(giro)),
      end: Alignment(cos(giro), sin(giro)),
      colors: [t.$1, t.$2, t.$3, t.$2, t.$1, t.$2, t.$3],
      stops: const [0, 0.16, 0.36, 0.52, 0.62, 0.8, 1],
    ).createShader(r);

void _texto(Canvas c, String s, Offset centro, double alto, Color color, {double ancho = double.infinity, Color? canto}) {
  TextPainter t(Paint? borde, Color? col, double al) => TextPainter(
        text: TextSpan(text: s, style: AppTheme.display(size: al, color: col ?? color).copyWith(foreground: borde, color: borde == null ? col : null, height: 1, letterSpacing: 0.4)),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
  double al = alto;
  TextPainter p = t(null, color, al);
  if (p.width > ancho) p = t(null, color, al = alto * ancho / p.width);
  final Offset o = centro - Offset(p.width / 2, p.height / 2);
  if (canto != null) {
    t(
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = al * 0.16
        ..strokeJoin = StrokeJoin.round
        ..color = canto,
      null,
      al,
    ).paint(c, o);
  }
  p.paint(c, o);
}

Path _poligono(Offset c, int lados, double r, {double giro = 0, double achata = 1}) {
  final Path p = Path();
  for (int i = 0; i < lados; i++) {
    final double a = giro + i * 2 * pi / lados;
    final Offset o = c + Offset(cos(a) * r, sin(a) * r * achata);
    i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
  }
  return p..close();
}

Path _estrella(Offset c, int puntas, double r, double dentro) {
  final Path p = Path();
  for (int i = 0; i < puntas * 2; i++) {
    final double a = -pi / 2 + i * pi / puntas, q = i.isEven ? r : dentro;
    final Offset o = c + Offset(cos(a) * q, sin(a) * q);
    i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
  }
  return p..close();
}

Path _escudo(Offset c, double r) => Path()
  ..moveTo(c.dx, c.dy - r)
  ..quadraticBezierTo(c.dx + r * 0.5, c.dy - r * 0.78, c.dx + r * 0.98, c.dy - r * 0.8)
  ..quadraticBezierTo(c.dx + r * 1.08, c.dy + r * 0.3, c.dx, c.dy + r)
  ..quadraticBezierTo(c.dx - r * 1.08, c.dy + r * 0.3, c.dx - r * 0.98, c.dy - r * 0.8)
  ..quadraticBezierTo(c.dx - r * 0.5, c.dy - r * 0.78, c.dx, c.dy - r)
  ..close();

class _Cinturon extends CustomPainter {
  final String org, siglas, peso;
  final _Metal metal;
  final Ambito ambito;
  final PromoSkin piel;
  final int piedras;
  const _Cinturon(this.org, this.siglas, this.peso, this.metal, this.ambito, this.piel, this.piedras);

  /// La forma de la placa es de cada promotora, siempre la misma.
  int get _forma => org.codeUnits.fold(5, (a, x) => a * 31 + x) % 6;

  Path _placa(Offset c, double r) => switch (_forma) {
        0 => Path()..addOval(Rect.fromCircle(center: c, radius: r)),
        1 => _escudo(c, r),
        2 => _poligono(c, 8, r * 1.05, giro: pi / 8),
        3 => _poligono(c, 6, r * 1.06, giro: pi / 6),
        4 => _estrella(c, 16, r * 1.04, r * 0.88),
        _ => Path()..addOval(Rect.fromCenter(center: c, width: r * 2.3, height: r * 1.94)),
      };

  @override
  void paint(Canvas canvas, Size s) {
    final double w = s.width, h = s.height;
    final t = _tonos(metal);
    final double alto = h * 0.42, y0 = h * 0.24, caida = h * 0.09;
    double yDe(double x) => y0 + 4 * caida * (x / w) * (1 - x / w);
    final Path correa = Path()
      ..moveTo(0, y0)
      ..quadraticBezierTo(w / 2, y0 + caida * 2, w, y0)
      ..lineTo(w, y0 + alto)
      ..quadraticBezierTo(w / 2, y0 + alto + caida * 2, 0, y0 + alto)
      ..close();
    // Sombra dura: nada de desenfoques.
    canvas.drawPath(correa.shift(Offset(0, h * 0.035)), Paint()..color = const Color(0x66000000));
    final Color cuero = Color.lerp(piel.primary, const Color(0xFF120A0C), 0.8)!;
    canvas.drawPath(
        correa,
        Paint()
          ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [
            Color.lerp(cuero, Colors.white, 0.16)!, cuero, Color.lerp(cuero, Colors.black, 0.45)!, //
          ], stops: const [0, 0.4, 1]).createShader(Offset.zero & s));
    // El pespunte.
    final Paint hilo = Paint()..color = t.$2.withValues(alpha: 0.55);
    for (double x = w * 0.012; x < w; x += w * 0.018) {
      canvas
        ..drawRect(Rect.fromLTWH(x, yDe(x) + alto * 0.08, w * 0.009, max(0.6, h * 0.008)), hilo)
        ..drawRect(Rect.fromLTWH(x, yDe(x) + alto * 0.9, w * 0.009, max(0.6, h * 0.008)), hilo);
    }
    // Los corchetes de las puntas.
    for (final x in [w * 0.03, w * 0.055, w * 0.945, w * 0.97]) {
      for (final q in [0.3, 0.7]) {
        canvas.drawCircle(Offset(x, yDe(x) + alto * q), h * 0.018, Paint()..color = t.$2);
      }
    }
    // Las placas de los lados.
    for (final (double x, double k) in [(0.135, 0.68), (0.27, 0.86), (0.73, 0.86), (0.865, 0.68)]) {
      final Offset c = Offset(w * x, yDe(w * x) + alto / 2);
      final double r = alto * 0.5 * k;
      final Path p = _forma.isEven ? _poligono(c, 8, r, giro: pi / 8) : _escudo(c, r);
      canvas
        ..drawPath(p.shift(Offset(0, h * 0.014)), Paint()..color = const Color(0x88000000))
        ..drawPath(p, Paint()..shader = _brillo(Rect.fromCircle(center: c, radius: r), t));
      final Path dentro = _forma.isEven ? _poligono(c, 8, r * 0.7, giro: pi / 8) : _escudo(c, r * 0.7);
      canvas
        ..drawPath(dentro, Paint()..color = piel.primary)
        ..drawPath(_estrella(c, 5, r * 0.42, r * 0.18), Paint()..color = t.$1);
    }
    _centro(canvas, Offset(w / 2, y0 + caida + alto / 2), h * 0.455, w, t);
  }

  void _centro(Canvas canvas, Offset c, double r, double w, (Color, Color, Color) t) {
    final Path fuera = _placa(c, r);
    final Rect caja = Rect.fromCircle(center: c, radius: r);
    // Rayos detrás en los más grandes.
    if (ambito == Ambito.mundial) {
      canvas.drawPath(_estrella(c, 24, r * 1.13, r * 0.9), Paint()..color = t.$3);
    }
    canvas
      ..drawPath(fuera.shift(Offset(0, r * 0.06)), Paint()..color = const Color(0x99000000))
      ..drawPath(fuera, Paint()..shader = _brillo(caja, t))
      ..drawPath(
          fuera,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = max(0.8, r * 0.03)
            ..color = t.$3)
      ..drawCircle(c, r * 0.79, Paint()..color = t.$3)
      ..drawCircle(
          c,
          r * 0.765,
          Paint()
            ..shader = RadialGradient(center: const Alignment(-0.35, -0.5), radius: 1.1, colors: [
              Color.lerp(piel.primary, Colors.white, 0.28)!, piel.primary, Color.lerp(piel.primary, Colors.black, 0.6)!, //
            ]).createShader(caja));
    // Las piedras: una por defensa.
    for (int i = 0; i < 14; i++) {
      final double a = -pi / 2 + i * 2 * pi / 14;
      final Offset o = c + Offset(cos(a), sin(a)) * r * 0.865;
      final double q = r * 0.052;
      canvas.drawCircle(o, q, Paint()..color = t.$3);
      if (i < piedras) {
        canvas
          ..drawPath(_poligono(o, 6, q * 0.95), Paint()..color = piel.secondary == const Color(0xFF0A0B0D) ? Colors.white : piel.secondary)
          ..drawCircle(o - Offset(q * 0.3, q * 0.35), q * 0.28, Paint()..color = Colors.white);
      }
    }
    _emblema(canvas, c, r * 0.7, t);
    // La cinta con las siglas.
    final double al = r * 0.42, an = r * 1.84;
    final Offset k = c + Offset(0, r * 0.12);
    final Path cinta = Path()
      ..moveTo(k.dx - an / 2, k.dy - al * 0.38)
      ..quadraticBezierTo(k.dx, k.dy - al * 0.72, k.dx + an / 2, k.dy - al * 0.38)
      ..lineTo(k.dx + an / 2 - al * 0.18, k.dy + al * 0.12)
      ..lineTo(k.dx + an / 2, k.dy + al * 0.62)
      ..quadraticBezierTo(k.dx, k.dy + al * 0.28, k.dx - an / 2, k.dy + al * 0.62)
      ..lineTo(k.dx - an / 2 + al * 0.18, k.dy + al * 0.12)
      ..close();
    canvas
      ..drawPath(cinta.shift(Offset(0, r * 0.05)), Paint()..color = const Color(0x99000000))
      ..drawPath(cinta, Paint()..shader = _brillo(Rect.fromCenter(center: k, width: an, height: al), t, giro: 0.2))
      ..drawPath(
          cinta,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = max(0.6, r * 0.022)
            ..color = t.$3);
    _texto(canvas, siglas, k + Offset(0, -al * 0.03), al * 0.86, const Color(0xFF1B0D10), ancho: an * 0.74);
    if (w >= 190) _texto(canvas, traducir(peso).toUpperCase(), c + Offset(0, r * 0.555), r * 0.15, t.$1, ancho: r * 1.02);
  }

  void _emblema(Canvas canvas, Offset c, double r, (Color, Color, Color) t) {
    final Paint l = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(0.7, r * 0.045)
      ..color = t.$1.withValues(alpha: 0.75);
    final Offset o = c - Offset(0, r * 0.12);
    switch (ambito) {
      case Ambito.mundial:
        // El mundo.
        final double g = r * 0.82;
        canvas.drawCircle(o, g, l);
        for (final k in [0.38, 0.78]) {
          canvas.drawOval(Rect.fromCenter(center: o, width: g * 2 * k, height: g * 2), l);
        }
        for (final k in [-0.5, 0.0, 0.5]) {
          final double x = g * sqrt(1 - k * k);
          canvas.drawLine(o + Offset(-x, g * k), o + Offset(x, g * k), l);
        }
      case Ambito.internacional || Ambito.interino:
        // Dos ramas y una estrella.
        canvas.drawPath(_estrella(o - Offset(0, r * 0.22), 5, r * 0.4, r * 0.17), Paint()..color = t.$1);
        _ramas(canvas, o, r, l);
      default:
        canvas.drawPath(_estrella(o - Offset(0, r * 0.1), 5, r * 0.6, r * 0.25), Paint()..color = t.$1);
    }
  }

  void _ramas(Canvas canvas, Offset o, double r, Paint l) {
    for (final lado in [-1.0, 1.0]) {
      for (int i = 0; i < 6; i++) {
        final double a = pi / 2 - lado * (0.55 + i * 0.36);
        final Offset q = o + Offset(cos(a), sin(a)) * r * 0.82;
        canvas.save();
        canvas.translate(q.dx, q.dy);
        canvas.rotate(a + lado * 0.6);
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: r * 0.12, height: r * 0.3), Paint()..color = l.color);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_Cinturon o) =>
      o.org != org || o.siglas != siglas || o.peso != peso || o.metal != metal || o.ambito != ambito || o.piel != piel || o.piedras != piedras;
}

/// Copas, medallas, placas y guantes, en un cuadrado.
class _Trofeo extends CustomPainter {
  final TipoDePieza tipo;
  final _Metal metal;
  final PromoSkin piel;
  final int cual;
  final String detalle;
  const _Trofeo(this.tipo, this.metal, this.piel, this.cual, this.detalle);

  @override
  void paint(Canvas canvas, Size s) {
    final double w = s.width;
    // Las medallas dicen de qué son; lo demás, por su ámbito.
    final t = _tonos(switch (detalle) { 'oro' => _Metal.oro, 'plata' => _Metal.plata, 'bronce' => _Metal.bronce, _ => metal });
    canvas.drawOval(Rect.fromCenter(center: Offset(w / 2, w * 0.92), width: w * 0.62, height: w * 0.08), Paint()..color = const Color(0x77000000));
    switch (tipo) {
      case TipoDePieza.torneo || TipoDePieza.cinturon:
        _copa(canvas, w, t);
      case TipoDePieza.medalla:
        _medalla(canvas, w, t);
      case TipoDePieza.premio:
        _figura(canvas, w, t);
      case TipoDePieza.placa:
        _placa(canvas, w, t);
      case TipoDePieza.recuerdo:
        _guantes(canvas, w);
    }
  }

  void _peana(Canvas canvas, double w, {double ancho = 0.46}) {
    final Path p = Path()
      ..moveTo(w * (0.5 - ancho / 2 + 0.04), w * 0.76)
      ..lineTo(w * (0.5 + ancho / 2 - 0.04), w * 0.76)
      ..lineTo(w * (0.5 + ancho / 2), w * 0.92)
      ..lineTo(w * (0.5 - ancho / 2), w * 0.92)
      ..close();
    canvas
      ..drawPath(p, Paint()..shader = const LinearGradient(colors: [Color(0xFF5A3A2C), Color(0xFF2A1812), Color(0xFF120A08)]).createShader(Rect.fromLTWH(0, w * 0.76, w, w * 0.16)))
      ..drawRect(Rect.fromCenter(center: Offset(w / 2, w * 0.845), width: w * ancho * 0.5, height: w * 0.055), Paint()..color = piel.primary);
  }

  void _copa(Canvas canvas, double w, (Color, Color, Color) t) {
    final Rect r = Rect.fromLTWH(w * 0.2, w * 0.1, w * 0.6, w * 0.7);
    for (final x in [-1.0, 1.0]) {
      canvas.drawArc(Rect.fromCenter(center: Offset(w * (0.5 + x * 0.25), w * 0.28), width: w * 0.26, height: w * 0.28), 0, 2 * pi, false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.045
            ..color = t.$2);
    }
    final Path copa = Path()
      ..moveTo(w * 0.24, w * 0.1)
      ..lineTo(w * 0.76, w * 0.1)
      ..quadraticBezierTo(w * 0.74, w * 0.5, w * 0.55, w * 0.55)
      ..lineTo(w * 0.55, w * 0.68)
      ..lineTo(w * 0.66, w * 0.76)
      ..lineTo(w * 0.34, w * 0.76)
      ..lineTo(w * 0.45, w * 0.68)
      ..lineTo(w * 0.45, w * 0.55)
      ..quadraticBezierTo(w * 0.26, w * 0.5, w * 0.24, w * 0.1)
      ..close();
    canvas
      ..drawPath(copa, Paint()..shader = _brillo(r, t, giro: 0.1))
      ..drawRect(Rect.fromLTWH(w * 0.225, w * 0.085, w * 0.55, w * 0.04), Paint()..color = t.$1)
      ..drawPath(_estrella(Offset(w / 2, w * 0.3), 5, w * 0.11, w * 0.045), Paint()..color = piel.primary);
    _peana(canvas, w);
  }

  void _medalla(Canvas canvas, double w, (Color, Color, Color) t) {
    final Offset c = Offset(w / 2, w * 0.62);
    for (final x in [-1.0, 1.0]) {
      final Path p = Path()
        ..moveTo(w * (0.5 + x * 0.3), w * 0.04)
        ..lineTo(w * (0.5 + x * 0.12), w * 0.04)
        ..lineTo(w * (0.5 - x * 0.02), w * 0.42)
        ..lineTo(w * (0.5 + x * 0.12), w * 0.45)
        ..close();
      canvas.drawPath(p, Paint()..color = x < 0 ? piel.primary : Color.lerp(piel.primary, Colors.black, 0.35)!);
    }
    canvas
      ..drawCircle(c + Offset(0, w * 0.02), w * 0.27, Paint()..color = const Color(0x88000000))
      ..drawCircle(c, w * 0.27, Paint()..shader = _brillo(Rect.fromCircle(center: c, radius: w * 0.27), t))
      ..drawCircle(
          c,
          w * 0.21,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.014
            ..color = t.$3)
      ..drawPath(_estrella(c, 5, w * 0.14, w * 0.058), Paint()..color = t.$3);
  }

  /// Un luchador con el brazo en alto, de una pieza.
  void _figura(Canvas canvas, double w, (Color, Color, Color) t) {
    final Paint p = Paint()
      ..shader = _brillo(Rect.fromLTWH(w * 0.3, w * 0.08, w * 0.4, w * 0.7), t, giro: 0.25)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    void linea(List<Offset> l, double g) {
      final Path q = Path()..moveTo(l.first.dx * w, l.first.dy * w);
      for (final o in l.skip(1)) {
        q.lineTo(o.dx * w, o.dy * w);
      }
      canvas.drawPath(q, p..strokeWidth = g * w);
    }

    linea(const [Offset(0.5, 0.3), Offset(0.5, 0.48)], 0.17);
    linea(const [Offset(0.46, 0.5), Offset(0.41, 0.63), Offset(0.42, 0.75)], 0.085);
    linea(const [Offset(0.54, 0.5), Offset(0.6, 0.62), Offset(0.58, 0.75)], 0.085);
    if (cual.isEven) {
      linea(const [Offset(0.57, 0.28), Offset(0.66, 0.18), Offset(0.65, 0.06)], 0.065);
      linea(const [Offset(0.43, 0.28), Offset(0.34, 0.38), Offset(0.4, 0.45)], 0.065);
    } else {
      linea(const [Offset(0.57, 0.28), Offset(0.68, 0.3), Offset(0.7, 0.18)], 0.065);
      linea(const [Offset(0.43, 0.28), Offset(0.32, 0.3), Offset(0.3, 0.18)], 0.065);
    }
    canvas.drawCircle(Offset(w / 2, w * 0.15), w * 0.068, Paint()..shader = _brillo(Rect.fromCircle(center: Offset(w / 2, w * 0.15), radius: w * 0.07), t));
    _peana(canvas, w, ancho: 0.4);
  }

  void _placa(Canvas canvas, double w, (Color, Color, Color) t) {
    final Path madera = _poligono(Offset(w / 2, w * 0.48), 8, w * 0.43, giro: pi / 8);
    canvas
      ..drawPath(madera.shift(Offset(0, w * 0.025)), Paint()..color = const Color(0x88000000))
      ..drawPath(madera, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF7A4A33), Color(0xFF3B2018), Color(0xFF231210)]).createShader(Offset.zero & Size(w, w)));
    final Rect r = Rect.fromCenter(center: Offset(w / 2, w * 0.48), width: w * 0.56, height: w * 0.56);
    canvas
      ..drawRect(r, Paint()..shader = _brillo(r, t))
      ..drawPath(_estrella(r.center - Offset(0, w * 0.08), 5, w * 0.13, w * 0.054), Paint()..color = piel.primary);
    for (final (double y, double q) in [(0.58, 0.4), (0.64, 0.3), (0.7, 0.36)]) {
      canvas.drawRect(Rect.fromCenter(center: Offset(w / 2, w * y), width: w * q, height: w * 0.018), Paint()..color = t.$3);
    }
  }

  /// Unos guantes de MMA colgados de un clavo.
  void _guantes(Canvas canvas, double w) {
    final Color c = piel.primary;
    canvas.drawCircle(Offset(w / 2, w * 0.1), w * 0.022, Paint()..color = AppColors.silver);
    for (final x in [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(w * (0.5 + x * 0.17), w * 0.5);
      canvas.rotate(-x * 0.2);
      canvas.drawLine(
          Offset(-x * w * 0.1, -w * 0.4),
          Offset(0, -w * 0.2),
          Paint()
            ..color = const Color(0xFFCFC4B4)
            ..strokeWidth = w * 0.014);
      final Color k = x < 0 ? c : Color.lerp(c, Colors.black, 0.28)!;
      final Paint p = Paint()..color = k;
      // La muñequera, el dorso y los cuatro dedos.
      canvas
        ..drawRect(Rect.fromLTWH(-w * 0.09, -w * 0.21, w * 0.18, w * 0.1), Paint()..color = Color.lerp(k, Colors.black, 0.5)!)
        ..drawRect(Rect.fromLTWH(-w * 0.09, -w * 0.18, w * 0.18, w * 0.018), Paint()..color = AppColors.text)
        ..drawPath(
            Path()
              ..moveTo(-w * 0.09, -w * 0.11)
              ..lineTo(w * 0.09, -w * 0.11)
              ..lineTo(w * 0.145, w * 0.16)
              ..lineTo(-w * 0.145, w * 0.16)
              ..close(),
            Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color.lerp(k, Colors.white, 0.3)!, k, Color.lerp(k, Colors.black, 0.5)!]).createShader(Rect.fromLTWH(-w * 0.14, -w * 0.11, w * 0.28, w * 0.3)));
      for (int i = 0; i < 4; i++) {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-w * 0.14 + i * w * 0.071, w * 0.12, w * 0.062, w * (i == 0 || i == 3 ? 0.1 : 0.13)), Radius.circular(w * 0.024)), p);
      }
      canvas
        ..drawOval(Rect.fromCenter(center: Offset(-x * w * 0.15, w * 0.0), width: w * 0.075, height: w * 0.17), p)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_Trofeo o) => o.tipo != tipo || o.metal != metal || o.piel != piel || o.cual != cual || o.detalle != detalle;
}

/// La misma pieza como imagen, para las cinemáticas (widgets/cinematica_ui.dart).
ui.Image dibujarPiezaDeCine({
  required TipoDePieza tipo,
  required Ambito ambito,
  required double ancho,
  String org = '',
  String siglas = '',
  String peso = '',
}) {
  final bool cinturon = tipo == TipoDePieza.cinturon;
  final Size s = Size(ancho, cinturon ? ancho * 0.44 : ancho);
  final PromoSkin piel = org.isEmpty ? PromoSkin.brand : PromoSkin.of(org);
  final CustomPainter pintor = cinturon
      ? _Cinturon(org, siglas, peso, _metalDe(ambito), ambito, piel, 0)
      : _Trofeo(tipo, _metalDe(ambito), piel, 7, '');
  final ui.PictureRecorder grabadora = ui.PictureRecorder();
  pintor.paint(Canvas(grabadora, Offset.zero & s), s);
  final ui.Picture dibujo = grabadora.endRecording();
  final ui.Image imagen = dibujo.toImageSync(s.width.ceil(), s.height.ceil());
  dibujo.dispose();
  return imagen;
}
