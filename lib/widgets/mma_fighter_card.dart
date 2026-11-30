import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'tx.dart';

// ============================================================================
// 1. PALETA DE COLORES — DARK MODE ABSOLUTO & ACENTOS ALTO CONTRASTE
// ============================================================================
/// Nombres históricos de la paleta. Los valores salen de `AppColors`: repintar
/// la app es cambiar `lib/theme/app_theme.dart`, no esto.
class MmaColors {
  static const Color bgVoid = AppColors.bg;
  static const Color bgCard = AppColors.card;
  static const Color bgSurface = AppColors.surface;
  static const Color bgGlass = Color(0xE6101216);

  static const Color bloodRed = AppColors.cageRed;
  static const Color bloodRedDark = Color(0xFF8B0015);
  static const Color electricYellow = AppColors.gold;
  static const Color fluorGreen = AppColors.success;
  static const Color cyberCyan = AppColors.chalk;

  static const Color textPrimary = AppColors.text;
  static const Color textSecondary = Color(0xFFA6ABB5);
  static const Color textMuted = AppColors.muted;
  static const Color borderDark = AppColors.border;
}

// ============================================================================
// 1b. TEMA GLOBAL — Inyecta la estética en TODO MaterialApp de golpe
// ============================================================================
class MmaTheme {
  static ThemeData get darkTheme => AppTheme.theme;
}

// ============================================================================
// 2. RADAR DE ATRIBUTOS
// ============================================================================

/// Renderizador CustomPainter de Gráfico de Radar (Spider Chart) para 6 estadísticas de MMA
class MmaRadarChartPainter extends CustomPainter {
  final Map<String, double> stats; // Valores normalizados de 0 a 100
  final Color accentColor;
  final Color gridColor;

  MmaRadarChartPainter({
    required this.stats,
    this.accentColor = MmaColors.bloodRed,
    this.gridColor = AppColors.border,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 20;

    final keys = stats.keys.toList();
    final count = keys.length;
    if (count < 3) return;

    final angleStep = (2 * math.pi) / count;
    const startAngle = -math.pi / 2; // Empezar arriba

    // Paint para la cuadrícula poligonal (3 niveles: 33%, 66%, 100%)
    final gridPaint = Paint()
      ..color = gridColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final axisPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // 1. Dibujar redes poligonales de nivel
    for (int level = 1; level <= 3; level++) {
      final levelRadius = radius * (level / 3);
      final gridPath = Path();
      for (int i = 0; i < count; i++) {
        final angle = startAngle + i * angleStep;
        final x = center.dx + levelRadius * math.cos(angle);
        final y = center.dy + levelRadius * math.sin(angle);
        if (i == 0) {
          gridPath.moveTo(x, y);
        } else {
          gridPath.lineTo(x, y);
        }
      }
      gridPath.close();
      canvas.drawPath(gridPath, gridPaint);
    }

    // 2. Dibujar ejes radials
    for (int i = 0; i < count; i++) {
      final angle = startAngle + i * angleStep;
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      canvas.drawLine(center, Offset(x, y), axisPaint);
    }

    // 3. Dibujar el polígono de datos del luchador
    final dataPath = Path();
    final points = <Offset>[];

    for (int i = 0; i < count; i++) {
      final val = (stats[keys[i]] ?? 0.0).clamp(0.0, 100.0) / 100.0;
      final angle = startAngle + i * angleStep;
      final r = radius * val;
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      final pt = Offset(x, y);
      points.add(pt);

      if (i == 0) {
        dataPath.moveTo(pt.dx, pt.dy);
      } else {
        dataPath.lineTo(pt.dx, pt.dy);
      }
    }
    dataPath.close();

    final fillPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawPath(dataPath, fillPaint);
    canvas.drawPath(dataPath, strokePaint);

    // 4. Vértices
    final nodePaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;

    for (var pt in points) {
      canvas.drawCircle(pt, 3.0, nodePaint);
    }
  }

  @override
  bool shouldRepaint(covariant MmaRadarChartPainter oldDelegate) => true;
}

/// Widget contenedor del Gráfico de Radar de MMA con etiquetas alrededor
class MmaRadarChartWidget extends StatelessWidget {
  final Map<String, double> stats;
  final Color accentColor;

  const MmaRadarChartWidget({
    super.key,
    required this.stats,
    this.accentColor = MmaColors.bloodRed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(200, 200),
            painter: MmaRadarChartPainter(
              stats: stats,
              accentColor: accentColor,
            ),
          ),
          // Etiquetas de texto alrededor del radar
          ..._buildChartLabels(),
        ],
      ),
    );
  }

  List<Widget> _buildChartLabels() {
    final keys = stats.keys.toList();
    final count = keys.length;
    final widgets = <Widget>[];

    const double radius = 95.0; // Distancia para posicionar texto
    final angleStep = (2 * math.pi) / count;
    const startAngle = -math.pi / 2;

    for (int i = 0; i < count; i++) {
      final angle = startAngle + i * angleStep;
      final dx = radius * math.cos(angle);
      final dy = radius * math.sin(angle);
      final val = stats[keys[i]]?.toInt() ?? 0;

      widgets.add(
        Transform.translate(
          offset: Offset(dx, dy),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Tx(keys[i].toUpperCase(), style: AppTheme.label(size: 9)),
              Tx('$val', style: AppTheme.stat(size: 14, color: accentColor)),
            ],
          ),
        ),
      );
    }
    return widgets;
  }
}
