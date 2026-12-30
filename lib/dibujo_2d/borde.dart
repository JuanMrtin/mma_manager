// Contra la reja, las cuerdas o la pared: cuando a alguien lo arrinconan, se
// ve el borde justo detrás de él. Solo es cómo se ve: quién pega y si entra lo
// sigue diciendo el guion.
part of 'escena.dart';

/// Dónde cae el borde, a cada lado, cuando alguien se queda contra él.
const double _xDelBorde = 1.45;

/// Cuánto ocupa, hacia su borde, quien está acorralado: en el suelo, tumbado,
/// mucho más que de pie.
double _hastaElBorde(_Sitio s) => switch (s) {
      _Sitio.pie => 0.46,
      _Sitio.clinch => 0.34,
      _Sitio.suelo => 0.76,
    };

/// Cuánto hay que correr a los dos para que el de [lado] quede contra el borde.
double _correHasta(int lado, _Sitio s) => lado * (_xDelBorde - _hastaElBorde(s));

/// El rato que alguien está contra el borde. [lado]: -1 el de la izquierda, 1
/// el de la derecha.
typedef _Arrimado = ({double desde, double hasta, int lado});

/// El trozo de reja (de cuerdas en el ring, de valla en la calle) en el que se
/// apoya el acorralado. [apoyo] es hasta dónde le empuja la espalda hacia
/// fuera y [tiembla], lo que se sacude con los golpes.
void _pintarElBorde(Canvas canvas, int lado, double alfa, {double apoyo = 0, double tiembla = 0}) {
  if (alfa <= 0 || lado == 0) return;
  final bool ring = _lugarDelOnline.esRing;
  final bool calle = !ring && _recinto.tipo == TipoDeArena.calle;
  // Un plano de canto y algo abierto: del fondo (detrás de su espalda) hacia
  // delante y hacia fuera, para que no tape a ninguno.
  final Offset fondo = Offset(lado * (_xDelBorde - 0.12), -0.25);
  final Offset frente = Offset(lado * (_xDelBorde + 0.24), 0.18);
  const double alto = 0.98;
  Color c(int argb) {
    final Color x = Color(argb);
    return x.withValues(alpha: x.a * alfa);
  }

  Offset en(double u, double v) {
    final Offset p = Offset.lerp(fondo, frente, u)!;
    final double h = alto * (0.9 + 0.14 * u);
    // Donde se apoya, cede.
    final double cede = (apoyo + tiembla) * sin(pi * u) * sin(pi * v.clamp(0.0, 1.0));
    return Offset(p.dx + lado * cede, p.dy - v * h);
  }

  final Paint trazo = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  void linea(Offset a, Offset b, int argb, double grueso) {
    canvas.drawLine(a, b, trazo
      ..color = c(argb)
      ..strokeWidth = grueso);
  }

  final Path panel = Path()..addPolygon([en(0, 0), en(1, 0), en(1, 1), en(0, 1)], true);
  final int esquina = lado < 0 ? 0xFF8E2029 : 0xFF233F78;

  if (ring) {
    const List<int> colores = [0xFFE9E4DE, 0xFFC22B36, 0xFFE9E4DE, 0xFFC22B36];
    for (int i = 0; i < 4; i++) {
      final double v = (0.28 + 0.2 * i) / alto;
      for (int k = 0; k < 6; k++) {
        final Offset a = en(k / 6, v), b = en((k + 1) / 6, v);
        linea(a + const Offset(0, 0.012), b + const Offset(0, 0.012), 0x73000000, 0.036);
        linea(a, b, colores[i], 0.029);
      }
    }
  } else if (calle) {
    // La valla de la calle, la misma que sujeta al público, a la altura del
    // pecho.
    for (double u = 0; u <= 1.001; u += 0.125) {
      linea(en(u, 0.06), en(u, 0.62), 0xFFC96A22, 0.02);
    }
    for (int k = 0; k < 6; k++) {
      for (final double v in const [0.62, 0.12]) {
        linea(en(k / 6, v), en((k + 1) / 6, v), 0xFFE8802E, 0.045);
      }
      linea(en(k / 6, 0.635), en((k + 1) / 6, 0.635), 0x59FFFFFF, 0.012);
    }
    for (final double u in const [0.0, 1.0]) {
      linea(en(u, 0), en(u, 0.66), 0xFFB35C1C, 0.045);
    }
  } else {
    canvas.drawPath(panel, Paint()..color = c(0x73090B10));
    // La malla: rombos, cediendo donde se apoya.
    final List<double> puntos = [];
    const double pendiente = 1.25, paso = 0.115;
    for (final double s in const [pendiente, -pendiente]) {
      for (double corte = -1.4; corte < 2.4; corte += paso) {
        // v = s·u + corte, dentro del panel.
        double u0 = (0.04 - corte) / s, u1 = (0.94 - corte) / s;
        if (u0 > u1) (u0, u1) = (u1, u0);
        u0 = max(u0, 0);
        u1 = min(u1, 1);
        if (u1 - u0 < 0.02) continue;
        for (int k = 0; k < 3; k++) {
          final double a = u0 + (u1 - u0) * k / 3, b = u0 + (u1 - u0) * (k + 1) / 3;
          final Offset p = en(a, s * a + corte), q = en(b, s * b + corte);
          puntos
            ..add(p.dx)
            ..add(p.dy)
            ..add(q.dx)
            ..add(q.dy);
        }
      }
    }
    canvas.drawRawPoints(
        ui.PointMode.lines, Float32List.fromList(puntos), trazo..color = c(0x8CB9C2CC)..strokeWidth = 0.007);
    // El acolchado de arriba y el de abajo.
    for (int k = 0; k < 6; k++) {
      linea(en(k / 6, 1), en((k + 1) / 6, 1), 0xFF14171C, 0.075);
      linea(en(k / 6, 0.985), en((k + 1) / 6, 0.985), esquina, 0.022);
      linea(en(k / 6, 0), en((k + 1) / 6, 0), 0xFF14171C, 0.06);
    }
  }
  // Los postes, con su protector.
  for (final double u in const [0.0, 1.0]) {
    if (calle) break;
    linea(en(u, 0), en(u, 1.04), 0xFF14171C, 0.05);
    linea(en(u, 0.3), en(u, 0.86), esquina, 0.07);
    linea(en(u, 0.33), en(u, 0.83), 0x26FFFFFF, 0.016);
  }
}

/// Acorralado contra el borde y de pie: el de [lado] se cubre y el otro le
/// busca. Cada vez, una cosa.
_Par _bregaContraElBorde(int vez, int lado) {
  final _Postura cubre = switch (vez % 7) {
    0 => _bloqueoP.con(tronco: 22, y: 0.44),
    1 => _atrasP.con(tronco: -12, hD: 60, cD: 165),
    2 => _ladeoP,
    3 => _bloqueoP.con(tronco: 34, cabeza: 24, y: 0.42),
    4 => _guardia(0, 1, 1).con(tronco: -4),
    5 => _agacheP.con(tronco: 40),
    _ => _apartaP.con(tronco: -8),
  };
  final _Postura busca = switch (vez % 5) {
    0 => _jabP.con(hD: 76, cD: 128, tronco: 18),
    1 => _agacheP.con(y: 0.42, tronco: 28),
    2 => _cargaP,
    3 => _oblicuaP.con(mD: 34, rD: 24),
    _ => _guardia(0, 1, 1),
  };
  return lado > 0 ? (busca.en(-0.26), cubre.en(0.31, -1)) : (cubre.en(-0.31), busca.en(0.26, -1));
}


/// Lo que se planta cada uno de una manera: mismo movimiento, otra guardia.
_Postura _suPlante(_Postura p, int manera) => switch (manera % 5) {
      // Agachado y metido.
      1 => p.con(tronco: p.tronco + 9, y: p.alto - 0.025, cabeza: p.cabeza + 4),
      // Las manos bajas, a la contra.
      2 => p.con(hD: p.hD - 26, cD: p.cD - 40, tronco: p.tronco - 5),
      // Las piernas abiertas.
      3 => p.con(mD: p.mD + 11, mT: p.mT - 11, y: p.alto - 0.016),
      // Erguido, con las manos altas y largas.
      4 => p.con(tronco: p.tronco - 7, hD: p.hD + 12, cD: p.cD - 16, y: p.alto + 0.01),
      _ => p,
    };

/// Un número de los nombres de los dos, siempre el mismo para la misma pelea:
/// de él salen con qué empieza cada cosa, para que ninguna empiece igual.
int _semillaDeLaPelea(String texto) {
  int h = 7;
  for (final int c in texto.codeUnits) {
    h = (h * 31 + c) & 0x3fffffff;
  }
  return h;
}
