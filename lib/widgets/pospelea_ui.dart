// Las piezas del centro de pospelea: lo bueno y lo malo, dónde entraron los
// golpes, la precisión de cada uno y la pelea asalto a asalto. Solo pintan lo
// que les llega; los datos salen de lib/pospelea.dart y del motor.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../pospelea.dart';
import '../theme/app_theme.dart';
import 'kit.dart';
import 'tx.dart';

/// Lo bueno y lo malo de la pelea, con su pulgar, como en el vestuario.
class TarjetaDePuntos extends StatelessWidget {
  final AnalisisDePelea analisis;

  const TarjetaDePuntos(this.analisis, {super.key});

  static IconData _icono(TemaDePunto t) => switch (t) {
        TemaDePunto.golpeo => Icons.sports_mma,
        TemaDePunto.lucha => Icons.swap_vert,
        TemaDePunto.suelo => Icons.layers,
        TemaDePunto.dano => Icons.flash_on,
        TemaDePunto.final_ => Icons.flag,
        TemaDePunto.cardio => Icons.favorite,
        TemaDePunto.disciplina => Icons.gavel,
      };

  Widget _bloque(String titulo, List<PuntoDePelea> puntos, bool bueno, String vacio) {
    final Color c = bueno ? AppColors.success : AppColors.danger;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        color: AppColors.cardHigh,
        alignment: Alignment.center,
        child: Tx(titulo, style: AppTheme.label(size: 10, color: AppColors.silver)),
      ),
      if (puntos.isEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Tx(vacio, style: AppTheme.body(size: 12.5, color: AppColors.muted)),
        ),
      for (final p in puntos)
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Row(children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c,
                boxShadow: [BoxShadow(color: c.withValues(alpha: 0.35), blurRadius: 8)],
              ),
              child: Icon(bueno ? Icons.thumb_up : Icons.thumb_down, size: 16, color: AppColors.bg),
            ),
            const SizedBox(width: 12),
            Expanded(child: Tx(p.texto, style: AppTheme.body(size: 13, color: AppColors.text, height: 1.3))),
            const SizedBox(width: 8),
            Icon(_icono(p.tema), size: 15, color: AppColors.faint),
          ]),
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return OctaCard(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _bloque('POSITIVOS', analisis.positivos, true, 'Poco que sacar de esta noche.'),
        _bloque('NEGATIVOS', analisis.negativos, false, 'Nada que reprochar.'),
      ]),
    );
  }
}

/// Una silueta de frente con la cabeza, el cuerpo y las piernas teñidos según
/// cuántos golpes limpios entraron en cada sitio, y sus cifras al lado.
class SiluetaDeGolpes extends StatelessWidget {
  final String titulo;

  /// Cabeza, cuerpo y piernas.
  final List<int> zonas;
  final Color color;

  const SiluetaDeGolpes({super.key, required this.titulo, required this.zonas, required this.color});

  @override
  Widget build(BuildContext context) {
    final int total = zonas.fold(0, (a, b) => a + b);
    String pct(int i) => total == 0 ? '0%' : '${(zonas[i] * 100 / total).round()}%';
    Widget cifra(int i, String nombre) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Tx(pct(i), style: AppTheme.stat(size: 17, color: zonas[i] == 0 ? AppColors.faint : color)),
          Tx('$nombre · ${zonas[i]}', maxLines: 1, style: AppTheme.label(size: 8.5)),
        ]);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Tx(titulo, textAlign: TextAlign.center, maxLines: 1, style: AppTheme.label(size: 9.5, color: color)),
      const SizedBox(height: 6),
      SizedBox(
        height: 150,
        child: Row(children: [
          SizedBox(
            width: 70,
            child: RepaintBoundary(
              child: CustomPaint(painter: _PintorDeSilueta(zonas, color), size: const Size(70, 150)),
            ),
          ),
          const SizedBox(width: 6),
          // Cada cifra a la altura de su zona.
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 4),
              cifra(0, 'CABEZA'),
              const Spacer(),
              cifra(1, 'CUERPO'),
              const Spacer(flex: 2),
              cifra(2, 'PIERNAS'),
              const SizedBox(height: 14),
            ]),
          ),
        ]),
      ),
    ]);
  }
}

class _PintorDeSilueta extends CustomPainter {
  final List<int> zonas;
  final Color color;

  _PintorDeSilueta(this.zonas, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    // Se dibuja en una caja de 100 × 200 y se escala.
    final double k = math.min(size.width / 100, size.height / 200);
    canvas.save();
    canvas.translate((size.width - 100 * k) / 2, (size.height - 200 * k) / 2);
    canvas.scale(k);

    // Un peleador de frente, con hombros y piernas de atleta.
    final Path cabeza = Path()
      ..addOval(Rect.fromCenter(center: const Offset(50, 15), width: 21, height: 25))
      ..addRect(const Rect.fromLTWH(44.5, 25, 11, 9));
    final Path cuerpo = Path()
      ..moveTo(26, 37)
      ..quadraticBezierTo(50, 30, 74, 37)
      ..lineTo(73, 52)
      ..quadraticBezierTo(70, 78, 63, 96)
      ..lineTo(37, 96)
      ..quadraticBezierTo(30, 78, 27, 52)
      ..close();
    Path brazo(double s) {
      double x(double v) => 50 + (v - 50) * s;
      return Path()
        ..moveTo(x(25), 37)
        ..quadraticBezierTo(x(14), 40, x(13), 56)
        ..lineTo(x(11), 76)
        ..lineTo(x(12), 99)
        ..lineTo(x(20), 100)
        ..lineTo(x(21), 77)
        ..lineTo(x(25.5), 58)
        ..close();
    }

    final Path brazos = Path()
      ..addPath(brazo(1), Offset.zero)
      ..addPath(brazo(-1), Offset.zero);
    final Path piernas = Path()
      ..moveTo(37, 97)
      ..lineTo(63, 97)
      ..quadraticBezierTo(69, 112, 66, 130)
      ..lineTo(63, 170)
      ..lineTo(61, 193)
      ..lineTo(52.5, 193)
      ..lineTo(51.5, 150)
      ..lineTo(50.6, 119)
      ..lineTo(49.4, 119)
      ..lineTo(48.5, 150)
      ..lineTo(47.5, 193)
      ..lineTo(39, 193)
      ..lineTo(37, 170)
      ..lineTo(34, 130)
      ..quadraticBezierTo(31, 112, 37, 97)
      ..close();

    final int maximo = zonas.fold(0, math.max);
    final Paint relleno = Paint()..isAntiAlias = true;
    final Paint borde = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = AppColors.borderStrong;

    relleno.color = AppColors.cardHigh;
    canvas.drawPath(brazos, relleno);
    canvas.drawPath(brazos, borde);

    final List<(Path, Rect)> partes = [
      (cabeza, const Rect.fromLTWH(39, 3, 22, 31)),
      (cuerpo, const Rect.fromLTWH(26, 32, 48, 64)),
      (piernas, const Rect.fromLTWH(31, 97, 38, 96)),
    ];
    for (int i = 0; i < 3; i++) {
      final double v = maximo == 0 ? 0 : zonas[i] / maximo;
      final (Path forma, Rect caja) = partes[i];
      relleno
        ..shader = null
        ..color = Color.lerp(AppColors.cardHigh, color, 0.18 + 0.72 * v)!;
      canvas.drawPath(forma, relleno);
      // El calor: un foco en el centro de la zona, más fuerte donde más entró.
      if (v > 0) {
        canvas.save();
        canvas.clipPath(forma);
        relleno.shader = RadialGradient(colors: [
          Colors.white.withValues(alpha: 0.42 * v),
          color.withValues(alpha: 0.0),
        ]).createShader(Rect.fromCircle(center: caja.center, radius: caja.longestSide * 0.55));
        canvas.drawRect(caja, relleno);
        canvas.restore();
      }
      // El pantalón: una franja más oscura en las caderas.
      if (i == 2) {
        canvas.save();
        canvas.clipPath(forma);
        canvas.drawRect(const Rect.fromLTWH(30, 96, 40, 22), Paint()..color = const Color(0x55000000));
        canvas.restore();
      }
      canvas.drawPath(forma, borde..color = v > 0 ? color.withValues(alpha: 0.9) : AppColors.borderStrong);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorDeSilueta old) =>
      old.color != color || old.zonas[0] != zonas[0] || old.zonas[1] != zonas[1] || old.zonas[2] != zonas[2];
}

/// Un porcentaje de cada uno frente a frente, en dos anillos.
class AnillosDePorcentaje extends StatelessWidget {
  final String etiqueta;
  final int? mio;
  final int? suyo;
  final String detalleMio;
  final String detalleSuyo;
  final Color colorMio;
  final Color colorSuyo;

  const AnillosDePorcentaje({
    super.key,
    required this.etiqueta,
    required this.mio,
    required this.suyo,
    required this.detalleMio,
    required this.detalleSuyo,
    required this.colorMio,
    required this.colorSuyo,
  });

  Widget _anillo(int? p, Color c, String detalle) => Column(children: [
        SizedBox(
          width: 58,
          height: 58,
          child: CustomPaint(
            painter: _PintorDeAnillo(p == null ? 0 : p / 100, c),
            child: Center(
              child: Tx(p == null ? '—' : '$p%', style: AppTheme.stat(size: 15, color: p == null ? AppColors.faint : c)),
            ),
          ),
        ),
        const SizedBox(height: 3),
        Tx(detalle, maxLines: 1, style: AppTheme.label(size: 8.5)),
      ]);

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      _anillo(mio, colorMio, detalleMio),
      Expanded(
        child: Tx(etiqueta,
            textAlign: TextAlign.center, maxLines: 2, style: AppTheme.label(size: 9.5, color: AppColors.silver)),
      ),
      _anillo(suyo, colorSuyo, detalleSuyo),
    ]);
  }
}

class _PintorDeAnillo extends CustomPainter {
  final double v;
  final Color color;

  _PintorDeAnillo(this.v, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = (Offset.zero & size).deflate(4);
    final Paint p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5
      ..strokeCap = StrokeCap.butt
      ..color = AppColors.border;
    canvas.drawArc(r, 0, math.pi * 2, false, p);
    if (v > 0) {
      canvas.drawArc(r, -math.pi / 2, math.pi * 2 * v.clamp(0.0, 1.0), false, p..color = color);
    }
  }

  @override
  bool shouldRepaint(_PintorDeAnillo old) => old.v != v || old.color != color;
}

/// Un asalto para la gráfica: los golpes limpios de cada uno, las caídas y
/// quién se lo llevó en las tarjetas (1 tú, -1 él, 0 tablas, null sin tarjetas
/// o jueces divididos). [acabo]: la pelea terminó en este asalto.
typedef BarraDeAsalto = ({int numero, int mios, int suyos, int caidasMias, int caidasSuyas, int derribosMios,
    int derribosSuyos, int? ganador, bool divididos, bool acabo});

/// Los golpes limpios asalto a asalto, en columnas, con quién se llevó cada uno.
class GraficaDeAsaltos extends StatelessWidget {
  final List<BarraDeAsalto> asaltos;
  final Color colorMio;
  final Color colorSuyo;

  const GraficaDeAsaltos({super.key, required this.asaltos, required this.colorMio, required this.colorSuyo});

  @override
  Widget build(BuildContext context) {
    final int tope = asaltos.fold(1, (a, x) => math.max(a, math.max(x.mios, x.suyos)));
    const double alto = 110;
    Widget columna(int v, Color c, bool gana) => Column(mainAxisAlignment: MainAxisAlignment.end, children: [
          Tx('$v', style: AppTheme.stat(size: 11.5, color: gana ? AppColors.text : AppColors.muted)),
          const SizedBox(height: 2),
          Container(
            width: 16,
            height: math.max(3, alto * v / tope),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [c, c.withValues(alpha: gana ? 0.55 : 0.3)],
              ),
              boxShadow: gana ? [BoxShadow(color: c.withValues(alpha: 0.35), blurRadius: 6)] : null,
            ),
          ),
        ]);
    // Las marcas de cada uno, con su color: arriba las tuyas, debajo las suyas.
    Widget marcas(int caidas, int derribos, Color c) => SizedBox(
          height: 14,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
            for (int i = 0; i < math.min(caidas, 3); i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1),
                child: Icon(Icons.flash_on, size: 12, color: c),
              ),
            for (int i = 0; i < math.min(derribos, 3); i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1),
                child: Icon(Icons.south, size: 11, color: c),
              ),
            ]),
          ),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SizedBox(
        height: alto + 40,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (final a in asaltos)
            Expanded(
              child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                  columna(a.mios, colorMio, a.mios > a.suyos),
                  const SizedBox(width: 4),
                  columna(a.suyos, colorSuyo, a.suyos > a.mios),
                ]),
                const SizedBox(height: 4),
                Container(height: 1, color: AppColors.borderStrong),
              ]),
            ),
        ]),
      ),
      const SizedBox(height: 4),
      Row(children: [
        for (final a in asaltos)
          Expanded(
            child: Column(children: [
              Tx('R${a.numero}', style: AppTheme.stat(size: 12, color: AppColors.silver)),
              const SizedBox(height: 3),
              FittedBox(fit: BoxFit.scaleDown, child: _CintaDelAsalto(a.ganador, a.divididos, a.acabo, colorMio, colorSuyo)),
              const SizedBox(height: 3),
              marcas(a.caidasMias, a.derribosMios, colorMio),
              marcas(a.caidasSuyas, a.derribosSuyos, colorSuyo),
            ]),
          ),
      ]),
    ]);
  }
}

class _CintaDelAsalto extends StatelessWidget {
  final int? ganador;
  final bool divididos;
  final bool acabo;
  final Color mio;
  final Color suyo;

  const _CintaDelAsalto(this.ganador, this.divididos, this.acabo, this.mio, this.suyo);

  @override
  Widget build(BuildContext context) {
    final (String texto, Color c) = acabo
        ? ('FINAL', AppColors.gold)
        : switch (ganador) {
            1 => ('TUYO', mio),
            -1 => ('SUYO', suyo),
            0 => ('TABLAS', AppColors.muted),
            _ => (divididos ? 'DIVIDIDO' : '—', AppColors.faint),
          };
    final bool apagada = !acabo && ganador == null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: ShapeDecoration(
        color: c.withValues(alpha: apagada ? 0.08 : 0.18),
        shape: CintaBorder(caida: 4, side: BorderSide(color: c.withValues(alpha: 0.6))),
      ),
      child: Tx(texto, maxLines: 1, style: AppTheme.label(size: 8, color: apagada ? AppColors.muted : c)),
    );
  }
}

/// La leyenda de la gráfica: tus columnas, las suyas y las marcas.
class LeyendaDeAsaltos extends StatelessWidget {
  final String yo;
  final String rival;
  final Color colorMio;
  final Color colorSuyo;

  const LeyendaDeAsaltos(
      {super.key, required this.yo, required this.rival, required this.colorMio, required this.colorSuyo});

  @override
  Widget build(BuildContext context) {
    Widget pieza(Widget marca, String texto) => Row(mainAxisSize: MainAxisSize.min, children: [
          marca,
          const SizedBox(width: 4),
          Tx(texto, maxLines: 1, style: AppTheme.label(size: 8.5)),
        ]);
    Widget cuadro(Color c) => Container(width: 10, height: 10, color: c);
    return Wrap(spacing: 12, runSpacing: 4, alignment: WrapAlignment.center, children: [
      pieza(cuadro(colorMio), yo),
      pieza(cuadro(colorSuyo), rival),
      pieza(const Icon(Icons.flash_on, size: 12, color: AppColors.silver), 'CAÍDA'),
      pieza(const Icon(Icons.south, size: 11, color: AppColors.silver), 'DERRIBO'),
    ]);
  }
}
