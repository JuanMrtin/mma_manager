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
          return ColoredBox(
            color: const Color(0xFF33232A),
            child: Stack(
              children: [
                AnimatedContainer(
                  duration: AppMotion.of(context, AppMotion.slow),
                  curve: AppMotion.enter,
                  width: w * pct,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color.alphaBlend(Colors.black.withValues(alpha: 0.22), color), color],
                    ),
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
