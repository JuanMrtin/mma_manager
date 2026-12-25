/// Las piezas propias del online: el escudo de cada división, la cabecera con
/// foto y peleador, el cara a cara y las cifras.
library;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../theme/marca.dart';
import '../../widgets/foto_fundida.dart';
import '../../widgets/imagenes_apps.dart';
import '../../widgets/kit.dart';
import '../../widgets/tx.dart';
import '../aspecto_online.dart';
import '../dibujo/escena.dart' show FiguraDeLuchador;

/// El color de cada división, de Amateur a Leyenda: claro y hondo.
const List<(Color, Color)> kColorDeDivision = [
  (Color(0xFFA7A7AE), Color(0xFF55555C)),
  (Color(0xFFD99A62), Color(0xFF7A4A22)),
  (Color(0xFFE6E9EF), Color(0xFF7C8699)),
  (Color(0xFF5FD6C4), Color(0xFF12655C)),
  (Color(0xFFFFE27A), Color(0xFFB57A00)),
  (Color(0xFFFF8A4C), Color(0xFF9E1024)),
  (Color(0xFFD9A6FF), Color(0xFF5B1FA8)),
];

const List<String> _romanos = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII'];

/// El octógono con el número de la división.
class EscudoDivision extends StatelessWidget {
  const EscudoDivision(this.division, {super.key, this.lado = 48, this.apagado = false});

  final int division;
  final double lado;
  final bool apagado;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: lado,
        child: CustomPaint(
          painter: _Escudo(division, apagado),
          child: Center(
            child: Text(
              _romanos[division - 1],
              textScaler: TextScaler.noScaling,
              style: AppTheme.display(size: lado * 0.36, color: apagado ? AppColors.faint : Marca.tinta),
            ),
          ),
        ),
      );
}

class _Escudo extends CustomPainter {
  const _Escudo(this.division, this.apagado);

  final int division;
  final bool apagado;

  @override
  void paint(Canvas canvas, Size s) {
    final Offset c = s.center(Offset.zero);
    final double r = s.shortestSide / 2;
    final (Color claro, Color hondo) =
        apagado ? (const Color(0xFF2A2A2F), const Color(0xFF1C1C20)) : kColorDeDivision[division - 1];
    canvas.drawPath(Marca.octogono(c, r), Paint()..color = Marca.tinta);
    canvas.drawPath(
      Marca.octogono(c, r * 0.92),
      Paint()
        ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [claro, hondo])
            .createShader(Offset.zero & s),
    );
    canvas.drawPath(
      Marca.octogono(c, r * 0.72),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.06
        ..color = Marca.tinta.withValues(alpha: apagado ? 0.6 : 0.45),
    );
  }

  @override
  bool shouldRepaint(_Escudo old) => old.division != division || old.apagado != apagado;
}

/// Una foto de fondo con las esquinas cortadas y lo que se ponga encima.
class Escenario extends StatelessWidget {
  const Escenario({super.key, required this.foto, required this.hijos, this.alto = 176, this.clave = 0});

  final Escena foto;
  final Object clave;
  final double alto;
  final List<Widget> hijos;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: alto,
        child: ClipPath(
          clipper: const ShapeBorderClipper(shape: CorteBorder(cut: AppCut.hero)),
          child: ColoredBox(
            color: AppColors.surface,
            child: Stack(fit: StackFit.expand, children: [
              FotoFundida(
                rutaDeEscena(foto, clave),
                lados: const [(hacia: Alignment.bottomCenter, lleno: 0.45)],
                alignment: const Alignment(0, -0.3),
              ),
              const ColoredBox(color: Color(0x66000000)),
              ...hijos,
            ]),
          ),
        ),
      );
}

/// El peleador de cuerpo entero. [espejo] para que el rival mire hacia ti.
class Figura extends StatelessWidget {
  const Figura(this.nombre, {super.key, required this.color, required this.alto, this.espejo = false});

  final String nombre;
  final Color color;
  final double alto;
  final bool espejo;

  @override
  Widget build(BuildContext context) {
    final Widget f = FiguraDeLuchador(aspecto: aspectoDe(nombre), esquina: color, alto: alto);
    return espejo ? Transform.flip(flipX: true, child: f) : f;
  }
}

/// El cara a cara: tú a la izquierda, el rival a la derecha. Sin [rival],
/// todavía no se sabe quién es.
class Duelo extends StatelessWidget {
  const Duelo({super.key, required this.yo, required this.rival, this.alto = 170, this.enMedio});

  final String yo;
  final String? rival;
  final double alto;

  /// Lo que va entre los dos; por defecto, VS.
  final Widget? enMedio;

  Widget _lado(String? nombre, Color color, {required bool derecha}) => Expanded(
        child: Column(children: [
          SizedBox(
            height: alto,
            child: nombre == null
                ? Center(child: Text('?', style: AppTheme.display(size: alto * 0.6, color: AppColors.faint)))
                : Figura(nombre, color: color, alto: alto, espejo: derecha),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              border: Border(bottom: BorderSide(color: color, width: 3)),
            ),
            child: Text(nombre ?? '…',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTheme.display(size: 15, color: Colors.white)),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        _lado(yo, AppTheme.skin.ink, derecha: false),
        SizedBox(width: 76, child: Center(child: enMedio ?? const TituloMarca('VS', size: 30, color: Marca.oro))),
        _lado(rival, AppTheme.rival, derecha: true),
      ]);
}

/// Una cifra grande con su rótulo, en su caja.
class Cifra extends StatelessWidget {
  const Cifra(this.valor, this.rotulo, {super.key, this.color = Colors.white, this.alPulsar});

  final String valor;
  final String rotulo;
  final Color color;
  final VoidCallback? alPulsar;

  @override
  Widget build(BuildContext context) => Expanded(
        child: GestureDetector(
          onTap: alPulsar,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            decoration: AppTheme.panel(),
            child: Column(children: [
              Text(valor, style: AppTheme.stat(size: 26, color: color)),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Tx(rotulo, maxLines: 1, style: AppTheme.label(size: 10, color: AppColors.muted)),
              ),
            ]),
          ),
        ),
      );
}

/// Las tres cifras del récord.
class FilaRecord extends StatelessWidget {
  const FilaRecord({super.key, required this.victorias, required this.derrotas, required this.empates});

  final int victorias, derrotas, empates;

  @override
  Widget build(BuildContext context) => Row(children: [
        Cifra('$victorias', 'VICTORIAS', color: AppColors.success),
        const SizedBox(width: 8),
        Cifra('$derrotas', 'DERROTAS', color: AppColors.danger),
        const SizedBox(width: 8),
        Cifra('$empates', 'EMPATES', color: AppColors.silver),
      ]);
}
