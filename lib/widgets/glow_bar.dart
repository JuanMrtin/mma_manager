// LA barra de la app: cualquier medidor 0-1 (atributos, fatiga, satisfacción de
// la promotora). Sustituye al `LinearProgressIndicator` plano de Material.
//
// Plana a propósito (estilo retransmisión): canal gris, relleno de color sólido
// y, si hay `mark`, una raya blanca de umbral. Se anima al cambiar.
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class GlowBar extends StatelessWidget {
  /// 0.0 - 1.0
  final double value;
  final Color color;
  final double height;

  /// Umbral de referencia 0-1 (techo, objetivo...). null = sin marca.
  final double? mark;

  const GlowBar({
    super.key,
    required this.value,
    required this.color,
    this.height = 8,
    this.mark,
  });

  @override
  Widget build(BuildContext context) {
    final pct = value.clamp(0.0, 1.0);
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          // Las formas las pinta la decoración: sin recortes, que en una lista de
          // habilidades son decenas.
          final forma = CintaBorder(caida: height * 0.5);
          return Container(
            decoration: ShapeDecoration(color: const Color(0xFF33232A), shape: forma),
            child: Stack(
              children: [
                if (pct > 0)
                  AnimatedContainer(
                    duration: AppMotion.of(context, AppMotion.slow),
                    curve: AppMotion.enter,
                    width: w * pct,
                    decoration: ShapeDecoration(
                      gradient: LinearGradient(
                        colors: [Color.alphaBlend(Colors.black.withValues(alpha: 0.22), color), color],
                      ),
                      shape: forma,
                    ),
                  ),
                if (mark != null)
                  Positioned(
                    left: (w * mark!.clamp(0.0, 1.0)) - 1,
                    top: 0,
                    bottom: 0,
                    child: Container(width: 2, color: AppColors.text),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
