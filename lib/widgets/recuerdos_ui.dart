/// Los carteles de tus peleas y el mapa de las ciudades donde has peleado.
library;

import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../fighter.dart';
import '../recuerdos_de_carrera.dart';
import '../theme/app_theme.dart';
import '../theme/marca.dart';
import 'anim.dart';
import 'imagenes_apps.dart';
import 'tx.dart';

/// El cartel de una pelea: quién, cómo acabó, dónde y cuándo.
class CartelDeRecuerdo extends StatelessWidget {
  const CartelDeRecuerdo(this.pelea, {super.key, required this.donde, this.onTap});

  final FightRecord pelea;

  /// Las siglas o el nombre de quien la organizó.
  final String donde;

  /// Null si no hay más que ver.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final r = pelea;
    final (Color fondo, Color tinta, String resultado) = switch (r.result) {
      'W' => (const Color(0xFF5C3A08), Marca.oro, 'VICTORIA'),
      'L' => (const Color(0xFF26303F), AppColors.silver, 'DERROTA'),
      'D' => (const Color(0xFF2C2C31), AppColors.silver, 'EMPATE'),
      _ => (const Color(0xFF2C2C31), AppColors.muted, 'SIN RESULTADO'),
    };
    final String como = [r.method, if (r.round > 0) 'R${r.round}'].where((x) => x.isNotEmpty).join(' ');
    final Widget cartel = DecoratedBox(
      decoration: ShapeDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [fondo, Marca.tinta]),
        shape: CorteBorder(side: BorderSide(color: r.porTitulo ? Marca.oro : AppColors.border, width: r.porTitulo ? 2 : 1)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(9, 10, 9, 10),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Tx([donde, if (r.ano > 0) '${r.mes}/${r.ano}'].where((x) => x.isNotEmpty).join('  ·  '),
              textAlign: TextAlign.center, maxLines: 2, style: AppTheme.label(size: 10, color: Colors.white)),
          const SizedBox(height: 2),
          // Siempre dos líneas de alto, para que los carteles queden a la par.
          SizedBox(
            height: 30,
            child: Center(
              child: Tx(r.porTitulo && r.evento.isEmpty ? 'POR EL TÍTULO' : r.evento,
                  textAlign: TextAlign.center, maxLines: 2, style: AppTheme.body(size: 11, color: AppColors.silver)),
            ),
          ),
          const SizedBox(height: 4),
          CaraDePersona(r.opponentName, tam: 62, color: tinta, peleador: true),
          const SizedBox(height: 6),
          Text(r.opponentName,
              textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: AppTheme.display(size: 14, color: Colors.white)),
          const SizedBox(height: 4),
          Tx(resultado, maxLines: 1, style: AppTheme.label(size: 11, color: tinta)),
          Tx(como, textAlign: TextAlign.center, maxLines: 2, style: AppTheme.body(size: 10.5, color: AppColors.silver)),
          if (r.lugar.isNotEmpty)
            Tx(r.lugar, textAlign: TextAlign.center, maxLines: 2, style: AppTheme.body(size: 10, color: AppColors.muted)),
        ]),
      ),
    );
    if (onTap == null) return cartel;
    return Pressable(onTap: onTap, child: cartel);
  }
}

/// El mundo en puntos: cada '#' es tierra. 90 columnas (de -180 a 180) por 40
/// filas (de 74 a -56 grados).
const List<String> _kTierra = [
  '..............#####.##.####....#########..................#...##.############...##........',
  '....#####################.##....#######..........#####...#.###############################',
  '##.#####################..###...####...##.......##########################################',
  '....##################....#.#...###............###########################################',
  '....###...############....###.................####.#################################.#....',
  '...........############...####.............##..##.##############################....##....',
  '.............##################...........###.###################################...#.....',
  '..............#################.............####################################..........',
  '..............################..............####################################..........',
  '..............##############...............####.####...########################.#.........',
  '..............#############................##.....###########################.............',
  '..............############.................#.###....#######################....#..........',
  '...............##########..................#####......#####################...............',
  '................#########.................##################################..............',
  '.................####...#................##################################...............',
  '..................###....................###################..############................',
  '...................##.#..................###################...####.#####.................',
  '....................###..................##################....###...###...#..............',
  '......................##.................################.......#....###...#..............',
  '..........................##.............#################......#......#..................',
  '........................######............################..................#.............',
  '..........................######...............##########............##..##...............',
  '.........................########..............#########..............#.###...............',
  '.........................##########............########...............#..#.#..##..........',
  '.........................###########............#######........................###........',
  '.........................###########............#######.........................#.........',
  '..........................##########............#######.......................#...........',
  '..........................#########.............#######.##..................###.#.........',
  '...........................########.............######..#..................#######........',
  '...........................########.............######..#................##########.......',
  '...........................######................#####..#................##########.......',
  '...........................######................####....................##########.......',
  '...........................#####.................###......................#########.......',
  '...........................####...........................................#....####.......',
  '...........................####.................................................##........',
  '..........................###....................................................#......#.',
  '..........................###..........................................................#..',
  '..........................##..............................................................',
  '..........................##..............................................................',
  '...........................#..............................................................',
];

const double _latArriba = 74, _latAbajo = -56;

class MapaDelMundo extends StatelessWidget {
  const MapaDelMundo(this.ciudades, {super.key});
  final List<CiudadPeleada> ciudades;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Mapa: ${[for (final c in ciudades) c.ciudad].join(', ')}',
        child: AspectRatio(
          aspectRatio: 90 / 40,
          child: RepaintBoundary(child: CustomPaint(painter: _Mapa(ciudades, AppTheme.skin.ink), size: Size.infinite)),
        ),
      );
}

class _Mapa extends CustomPainter {
  const _Mapa(this.ciudades, this.color);
  final List<CiudadPeleada> ciudades;
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final double paso = s.width / 90;
    final List<Offset> puntos = [];
    for (int f = 0; f < _kTierra.length; f++) {
      final String fila = _kTierra[f];
      for (int c = 0; c < fila.length; c++) {
        if (fila.codeUnitAt(c) == 35) puntos.add(Offset((c + 0.5) * paso, (f + 0.5) * s.height / _kTierra.length));
      }
    }
    canvas.drawPoints(
        ui.PointMode.points,
        puntos,
        Paint()
          ..color = const Color(0xFF4A4A55)
          ..strokeCap = StrokeCap.round
          ..strokeWidth = paso * 0.68);
    // Primero las menos repetidas, para que las grandes queden encima.
    for (final c in ciudades.reversed) {
      final (double, double)? en = kCoordenadas[c.ciudad];
      if (en == null) continue;
      final Offset p = Offset((en.$2 + 180) / 360 * s.width, (_latArriba - en.$1) / (_latArriba - _latAbajo) * s.height);
      final double radio = paso * (0.9 + (c.total.clamp(1, 8) - 1) * 0.16);
      final Color tono = c.ganadas >= c.perdidas ? Marca.oro : color;
      canvas.drawCircle(p, radio * 1.9, Paint()..color = tono.withValues(alpha: 0.22));
      canvas.drawCircle(p, radio, Paint()..color = tono);
      canvas.drawCircle(
          p,
          radio,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = Marca.tinta);
    }
  }

  @override
  bool shouldRepaint(_Mapa o) => o.color != color || o.ciudades.length != ciudades.length || !identical(o.ciudades, ciudades);
}
