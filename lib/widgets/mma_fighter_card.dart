import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../fighter.dart';
import '../app_lang.dart';

// ============================================================================
// 1. PALETA DE COLORES — DARK MODE ABSOLUTO & ACENTOS ALTO CONTRASTE
// ============================================================================
class MmaColors {
  static const Color bgVoid = Color(0xFF0F1014);          // Negro profundo de fondo
  static const Color bgCard = Color(0xFF1A1B22);          // Tarjetas y contenedores oscuros
  static const Color bgSurface = Color(0xFF14151C);       // Paneles secundarios
  static const Color bgGlass = Color(0xCC16171E);         // Glassmorphism traslúcido
  
  // Acentos de impacto (combate & energía)
  static const Color bloodRed = Color(0xFFFF1E38);        // Rojo sangre - CTAs primarios, peligro, striking
  static const Color bloodRedDark = Color(0xFF8B0015);    // Rojo profundo para degradados
  static const Color electricYellow = Color(0xFFFFB800);  // Amarillo eléctrico - Ránkings, títulos, IQ
  static const Color fluorGreen = Color(0xFF00FF88);      // Verde flúor - Salud, estamina, éxito
  static const Color cyberCyan = Color(0xFF00E5FF);        // Cian neón - Tech, grappling, bordes activos

  // Texto
  static const Color textPrimary = Color(0xFFFFFFFF);     // Blanco puro
  static const Color textSecondary = Color(0xFF8E95A5);   // Gris neutro frío
  static const Color textMuted = Color(0xFF555B6E);       // Muted / inactivo
  static const Color borderDark = Color(0xFF282A36);      // Bordes base
}

// ============================================================================
// 1b. TEMA GLOBAL — Inyecta la estética en TODO MaterialApp de golpe
// ============================================================================
class MmaTheme {
  static ThemeData get darkTheme {
    const _bg    = MmaColors.bgVoid;
    const _card  = MmaColors.bgCard;
    const _surf  = MmaColors.bgSurface;
    const _cyan  = MmaColors.cyberCyan;
    const _red   = MmaColors.bloodRed;
    const _border = MmaColors.borderDark;
    const _text  = MmaColors.textPrimary;
    const _muted = MmaColors.textMuted;

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: _bg,
      fontFamily: 'Roboto',
      colorScheme: const ColorScheme.dark(
        primary: _cyan,
        secondary: _red,
        surface: _card,
        onPrimary: MmaColors.bgVoid,
        onSecondary: MmaColors.textPrimary,
        onSurface: MmaColors.textPrimary,
      ),

      // ── AppBar ───────────────────────────────────────────────────────────
      appBarTheme: const AppBarTheme(
        backgroundColor: _bg,
        foregroundColor: _text,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: _text,
          fontSize: 18,
          fontWeight: FontWeight.w900,
          letterSpacing: 2.0,
        ),
        iconTheme: IconThemeData(color: _cyan),
      ),

      // ── Cards ────────────────────────────────────────────────────────────
      cardTheme: CardThemeData(
        color: _card,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: _border, width: 1.0),
        ),
      ),

      // ── ElevatedButton ───────────────────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _cyan.withValues(alpha: 0.12),
          foregroundColor: _cyan,
          disabledBackgroundColor: _surf,
          disabledForegroundColor: _muted,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: _cyan, width: 1.5),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 14,
            letterSpacing: 1.2,
          ),
        ),
      ),

      // ── OutlinedButton ───────────────────────────────────────────────────
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: MmaColors.textSecondary,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          side: const BorderSide(color: _border, width: 1.0),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, letterSpacing: 0.8),
        ),
      ),

      // ── TextButton ───────────────────────────────────────────────────────
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: _cyan,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.5),
        ),
      ),

      // ── TextField / Input ────────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _surf,
        hintStyle: const TextStyle(color: _muted, fontSize: 14),
        labelStyle: const TextStyle(color: MmaColors.textSecondary, fontSize: 14),
        prefixIconColor: MmaColors.textSecondary,
        suffixIconColor: MmaColors.textSecondary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _border, width: 1.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _border, width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _cyan, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _red, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _red, width: 2.0),
        ),
      ),

      // ── Slider ───────────────────────────────────────────────────────────
      sliderTheme: SliderThemeData(
        activeTrackColor: _cyan,
        inactiveTrackColor: _border,
        thumbColor: _red,
        overlayColor: _red.withValues(alpha: 0.2),
        trackHeight: 4.0,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8.0),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 18.0),
        valueIndicatorColor: _card,
        valueIndicatorTextStyle: const TextStyle(color: _cyan, fontWeight: FontWeight.w900),
      ),

      // ── BottomNavigationBar ───────────────────────────────────────────────
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: _bg,
        selectedItemColor: _cyan,
        unselectedItemColor: _muted,
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 0.8),
        unselectedLabelStyle: TextStyle(fontWeight: FontWeight.normal, fontSize: 10),
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),

      // ── Dialog ───────────────────────────────────────────────────────────
      dialogTheme: DialogThemeData(
        backgroundColor: _card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: _border, width: 1.0),
        ),
        titleTextStyle: const TextStyle(
          color: _text, fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: 1.5),
        contentTextStyle: const TextStyle(color: MmaColors.textSecondary, fontSize: 14, height: 1.5),
      ),

      // ── SnackBar ─────────────────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: _card,
        contentTextStyle: const TextStyle(color: _text),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: _border),
        ),
        behavior: SnackBarBehavior.floating,
      ),

      // ── Chip / Badge ──────────────────────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: _surf,
        selectedColor: _cyan.withValues(alpha: 0.2),
        labelStyle: const TextStyle(color: _text, fontSize: 12),
        side: const BorderSide(color: _border, width: 1.0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      ),

      // ── Divider ───────────────────────────────────────────────────────────
      dividerTheme: const DividerThemeData(
        color: _border,
        thickness: 1,
        space: 1,
      ),

      // ── Progress Indicator ────────────────────────────────────────────────
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: _cyan,
        linearTrackColor: _border,
        circularTrackColor: _border,
      ),

      // ── Switch / Checkbox / Radio ─────────────────────────────────────────
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return _cyan;
          return _muted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return _cyan.withValues(alpha: 0.3);
          return _border;
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return _cyan;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(MmaColors.bgVoid),
        side: const BorderSide(color: _border, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return _cyan;
          return _muted;
        }),
      ),

      // ── IconButton / Icon defaults ────────────────────────────────────────
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: MmaColors.textSecondary,
        ),
      ),
      iconTheme: const IconThemeData(color: MmaColors.textSecondary, size: 22),

      // ── ListTile ──────────────────────────────────────────────────────────
      listTileTheme: const ListTileThemeData(
        tileColor: _card,
        iconColor: _cyan,
        textColor: _text,
        subtitleTextStyle: TextStyle(color: MmaColors.textSecondary, fontSize: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
      ),

      // ── Dropdown ──────────────────────────────────────────────────────────
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(_card),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(8),
              side: const BorderSide(color: _border)),
          ),
        ),
      ),

      // ── Text Defaults ─────────────────────────────────────────────────────
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: _text, fontWeight: FontWeight.w900, letterSpacing: -0.5),
        displayMedium: TextStyle(color: _text, fontWeight: FontWeight.w900),
        displaySmall: TextStyle(color: _text, fontWeight: FontWeight.w900),
        headlineLarge: TextStyle(color: _text, fontWeight: FontWeight.w900, letterSpacing: 1.5),
        headlineMedium: TextStyle(color: _text, fontWeight: FontWeight.w800),
        headlineSmall: TextStyle(color: _text, fontWeight: FontWeight.w700),
        titleLarge: TextStyle(color: _text, fontWeight: FontWeight.w700, fontSize: 20),
        titleMedium: TextStyle(color: _text, fontWeight: FontWeight.w600, fontSize: 16),
        titleSmall: TextStyle(color: MmaColors.textSecondary, fontWeight: FontWeight.w600, fontSize: 13),
        bodyLarge: TextStyle(color: _text, fontSize: 15, height: 1.5),
        bodyMedium: TextStyle(color: MmaColors.textSecondary, fontSize: 14, height: 1.5),
        bodySmall: TextStyle(color: _muted, fontSize: 12, height: 1.4),
        labelLarge: TextStyle(color: _cyan, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1.0),
        labelMedium: TextStyle(color: MmaColors.textSecondary, fontSize: 11, letterSpacing: 0.8),
        labelSmall: TextStyle(color: _muted, fontSize: 10, letterSpacing: 0.5),
      ),
    );
  }
}

// ============================================================================
// 2. GEOMETRÍA Y FORMAS AGRESIVAS (CUSTOM CLIPPERS)
// ============================================================================

/// Corte diagonal agresivo en la esquina superior derecha y la esquina inferior izquierda.
class AngledCutClipper extends CustomClipper<Path> {
  final double cutSize;

  AngledCutClipper({this.cutSize = 16.0});

  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, cutSize);
    path.lineTo(cutSize, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height - cutSize);
    path.lineTo(size.width - cutSize, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant AngledCutClipper oldClipper) => oldClipper.cutSize != cutSize;
}

/// Corte en paralelogramo (inclinación estilo velocidad/combate)
class SlantedBadgeClipper extends CustomClipper<Path> {
  final double slant;

  SlantedBadgeClipper({this.slant = 12.0});

  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(slant, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width - slant, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant SlantedBadgeClipper oldClipper) => oldClipper.slant != slant;
}

// ============================================================================
// 6. MICRO-INTERACCIONES (BOTONES Y CONTENEDORES CON RESPUESTA TÁCTIL)
// ============================================================================

/// Botón con física de escala (50ms), borde neón y sombra Glow al presionar.
class MmaTactileButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final Color accentColor;
  final bool isSecondary;
  final double height;

  const MmaTactileButton({
    super.key,
    required this.label,
    this.icon,
    required this.onTap,
    this.accentColor = MmaColors.bloodRed,
    this.isSecondary = false,
    this.height = 48.0,
  });

  @override
  State<MmaTactileButton> createState() => _MmaTactileButtonState();
}

class _MmaTactileButtonState extends State<MmaTactileButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 50),
      reverseDuration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.94).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _controller.forward();
    HapticFeedback.lightImpact();
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _controller.reverse();
    widget.onTap();
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final Color mainColor = widget.accentColor;
    final bool sec = widget.isSecondary;

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTapDown: _handleTapDown,
            onTapUp: _handleTapUp,
            onTapCancel: _handleTapCancel,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              height: widget.height,
              decoration: BoxDecoration(
                color: sec
                    ? (_isPressed ? mainColor.withValues(alpha: 0.2) : MmaColors.bgSurface)
                    : (_isPressed ? mainColor : mainColor),
                borderRadius: BorderRadius.circular(4.0), // Bordes afilados (4px)
                border: Border.all(
                  color: mainColor,
                  width: sec ? 1.5 : 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: mainColor.withValues(alpha: _isPressed ? 0.6 : (sec ? 0.1 : 0.35)),
                    blurRadius: _isPressed ? 16 : 8,
                    spreadRadius: _isPressed ? 2 : 0,
                  ),
                ],
              ),
              child: ClipPath(
                clipper: AngledCutClipper(cutSize: 8.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(
                          widget.icon,
                          color: sec ? mainColor : MmaColors.textPrimary,
                          size: 18.0,
                        ),
                        const SizedBox(width: 8.0),
                      ],
                      // Etiquetas largas con letterSpacing 1,5 desbordaban
                      // el boton tactil en pantallas de movil.
                      Flexible(
                        child: Text(
                          widget.label.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: sec ? mainColor : MmaColors.textPrimary,
                            fontFamily: 'Oswald', // Fallback estilizado si no está cargada
                            fontWeight: FontWeight.w900,
                            fontSize: 14.0,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ============================================================================
// 4. VISUALIZACIÓN DE DATOS — SPIDER / RADAR CHART & METRICAS DE ENERGÍA
// ============================================================================

/// Renderizador CustomPainter de Gráfico de Radar (Spider Chart) para 6 estadísticas de MMA
class MmaRadarChartPainter extends CustomPainter {
  final Map<String, double> stats; // Valores normalizados de 0 a 100
  final Color accentColor;
  final Color gridColor;

  MmaRadarChartPainter({
    required this.stats,
    this.accentColor = MmaColors.bloodRed,
    this.gridColor = const Color(0xFF2C303E),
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

    // Relleno translúcido con gradiente neón
    final fillPaint = Paint()
      ..shader = RadialGradient(
          colors: [
            accentColor.withValues(alpha: 0.6),
            accentColor.withValues(alpha: 0.2),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.fill;

    // Borde brillante de datos
    final strokePaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    canvas.drawPath(dataPath, fillPaint);
    canvas.drawPath(dataPath, strokePaint);

    // 4. Dibujar puntos de los vértices (Nodos neón)
    final nodePaint = Paint()
      ..color = MmaColors.textPrimary
      ..style = PaintingStyle.fill;

    final glowNodePaint = Paint()
      ..color = accentColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);

    for (var pt in points) {
      canvas.drawCircle(pt, 5.0, glowNodePaint);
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
              Text(
                keys[i].toUpperCase(),
                style: const TextStyle(
                  color: MmaColors.textSecondary,
                  fontSize: 9.0,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                ),
              ),
              Text(
                '$val',
                style: TextStyle(
                  color: accentColor,
                  fontSize: 12.0,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return widgets;
  }
}

/// Barra de progreso estilizada en bloques angulares
class MmaStatProgressBar extends StatelessWidget {
  final String label;
  final int value; // 0 - 100
  final Color accentColor;

  const MmaStatProgressBar({
    super.key,
    required this.label,
    required this.value,
    this.accentColor = MmaColors.cyberCyan,
  });

  @override
  Widget build(BuildContext context) {
    final double pct = (value.clamp(0, 100)) / 100.0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  color: MmaColors.textSecondary,
                  fontSize: 11.0,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                '$value / 100',
                style: TextStyle(
                  color: accentColor,
                  fontSize: 12.0,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5.0),
          Container(
            height: 10.0,
            width: double.infinity,
            padding: const EdgeInsets.all(1.5),
            decoration: BoxDecoration(
              color: MmaColors.bgVoid,
              borderRadius: BorderRadius.circular(2.0),
              border: Border.all(color: MmaColors.borderDark),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    // Fondo de riel
                    Container(color: Colors.transparent),
                    // Relleno angular con Glow
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOutCubic,
                      width: constraints.maxWidth * pct,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            accentColor.withValues(alpha: 0.7),
                            accentColor,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: accentColor.withValues(alpha: 0.5),
                            blurRadius: 6,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Indicador circular radial de energía/estamina estilizado
class MmaCircularEnergyGauge extends StatelessWidget {
  final String title;
  final double percentage; // 0.0 a 1.0
  final Color color;

  const MmaCircularEnergyGauge({
    super.key,
    required this.title,
    required this.percentage,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 58,
          height: 58,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(58, 58),
                painter: _GaugeArcPainter(
                  progress: percentage,
                  color: color,
                ),
              ),
              Text(
                '${(percentage * 100).toInt()}%',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w900,
                  fontSize: 12.0,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6.0),
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            color: MmaColors.textSecondary,
            fontSize: 9.0,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }
}

class _GaugeArcPainter extends CustomPainter {
  final double progress;
  final Color color;

  _GaugeArcPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 6) / 2;

    final trackPaint = Paint()
      ..color = MmaColors.bgVoid
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square
      ..strokeWidth = 4.0;

    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0)
      ..strokeWidth = 4.0;

    canvas.drawCircle(center, radius, trackPaint);

    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      glowPaint,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GaugeArcPainter oldDelegate) => true;
}

// ============================================================================
// 5. MATERIALES Y PROFUNDIDAD — GLASSMORPHISM & MODAL FLUIDO
// ============================================================================

/// Contenedor Glassmorphism Oscuro con blur de fondo y bordes Neón
class MmaGlassCard extends StatelessWidget {
  final Widget child;
  final Color accentColor;
  final double blur;
  final EdgeInsetsGeometry padding;

  const MmaGlassCard({
    super.key,
    required this.child,
    this.accentColor = MmaColors.bloodRed,
    this.blur = 12.0,
    this.padding = const EdgeInsets.all(16.0),
  });

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: AngledCutClipper(cutSize: 12.0),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: MmaColors.bgGlass,
            borderRadius: BorderRadius.circular(4.0),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.35),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: accentColor.withValues(alpha: 0.15),
                blurRadius: 16.0,
                spreadRadius: 0.0,
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

// ============================================================================
// 3. COMPONENTE PRINCIPAL REESCRITO — TARJETA Y PANEL DE LUCHADOR DE ÉLITE
// ============================================================================

class MmaFighterCardWidget extends StatefulWidget {
  final String fighterName;
  final String nickname;
  final String weightClass;
  final String record;
  final int rank;
  final double headHealth;
  final double bodyHealth;
  final double stamina;
  final Map<String, int> mainStats; // Striking, Grappling, Submissions, Defense, Power, Cardio
  final VoidCallback? onTrainPressed;
  final VoidCallback? onChallengePressed;

  const MmaFighterCardWidget({
    super.key,
    required this.fighterName,
    this.nickname = "THE BLOODHOUND",
    this.weightClass = "WELTERWEIGHT",
    this.record = "18-2-0 (12 KO)",
    this.rank = 1,
    this.headHealth = 0.90,
    this.bodyHealth = 0.95,
    this.stamina = 0.85,
    required this.mainStats,
    this.onTrainPressed,
    this.onChallengePressed,
  });

  factory MmaFighterCardWidget.fromFighter({
    required Fighter fighter,
    VoidCallback? onTrainPressed,
    VoidCallback? onChallengePressed,
  }) {
    return MmaFighterCardWidget(
      fighterName: fighter.name,
      nickname: fighter.nickname.isNotEmpty ? fighter.nickname : "THE FIGHTER",
      weightClass: fighter.weightClass,
      record: fighter.recordString,
      rank: fighter.rank,
      headHealth: (fighter.currentHeadHealth / 100.0).clamp(0.0, 1.0),
      bodyHealth: (fighter.currentBodyHealth / 100.0).clamp(0.0, 1.0),
      stamina: (fighter.currentStamina / 100.0).clamp(0.0, 1.0),
      mainStats: {
        'Striking': fighter.striking,
        'Grappling': fighter.grappling,
        'Submissions': fighter.submissions,
        'Defense': fighter.takedownDefense,
        'Power': fighter.power,
        'Cardio': fighter.cardio,
      },
      onTrainPressed: onTrainPressed,
      onChallengePressed: onChallengePressed,
    );
  }

  @override
  State<MmaFighterCardWidget> createState() => _MmaFighterCardWidgetState();
}

class _MmaFighterCardWidgetState extends State<MmaFighterCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _entranceController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  int _selectedViewTab = 0; // 0 = RADAR, 1 = STATS, 2 = SALUD

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _scaleAnimation = Tween<double>(begin: 0.94, end: 1.0).animate(
      CurvedAnimation(parent: _entranceController, curve: Curves.easeOutCubic),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _entranceController, curve: Curves.easeIn),
    );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  void _showDetailsModal() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: MmaGlassCard(
            accentColor: MmaColors.cyberCyan,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      t('strategyDetails').toUpperCase(),
                      style: const TextStyle(
                        color: MmaColors.cyberCyan,
                        fontSize: 16.0,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: MmaColors.textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 12.0),
                const Text(
                  'Analítica táctica generada por el motor de combate. Mantén la distancia en el primer asalto para desgastar la estamina del oponente.',
                  style: TextStyle(
                    color: MmaColors.textPrimary,
                    fontSize: 13.0,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20.0),
                MmaTactileButton(
                  label: 'ENTENDIDO',
                  accentColor: MmaColors.cyberCyan,
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Convertir mapa de enteros a dobles para el gráfico de radar
    final radarStats = <String, double>{
      'Striking': (widget.mainStats['Striking'] ?? 75).toDouble(),
      'Grappling': (widget.mainStats['Grappling'] ?? 70).toDouble(),
      'Subs': (widget.mainStats['Submissions'] ?? 65).toDouble(),
      'Defense': (widget.mainStats['Defense'] ?? 80).toDouble(),
      'Power': (widget.mainStats['Power'] ?? 85).toDouble(),
      'Cardio': (widget.mainStats['Cardio'] ?? 90).toDouble(),
    };

    return FadeTransition(
      opacity: _fadeAnimation,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          margin: const EdgeInsets.all(12.0),
          decoration: BoxDecoration(
            color: MmaColors.bgCard,
            borderRadius: BorderRadius.circular(6.0),
            border: Border.all(
              color: MmaColors.bloodRed.withValues(alpha: 0.6),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: MmaColors.bloodRed.withValues(alpha: 0.25),
                blurRadius: 18.0,
                spreadRadius: 1.0,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // -------------------------------------------------------------
              // HEADER DEL LUCHADOR (ENCABEZADO AGRESIVO EN MAYÚSCULAS)
              // -------------------------------------------------------------
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: const BoxDecoration(
                  color: MmaColors.bgSurface,
                  border: Border(
                    bottom: BorderSide(color: MmaColors.borderDark, width: 1.5),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Badge del Rank estilo UFA Champion / Contender
                    ClipPath(
                      clipper: SlantedBadgeClipper(slant: 8.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                        color: widget.rank == 0 ? MmaColors.electricYellow : MmaColors.bloodRed,
                        child: Text(
                          widget.rank == 0 ? 'CHAMP' : '#${widget.rank}',
                          style: TextStyle(
                            color: widget.rank == 0 ? Colors.black : MmaColors.textPrimary,
                            fontWeight: FontWeight.w900,
                            fontSize: 15.0,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14.0),
                    // Nombre y apodo con tipografía condensada mayúsculas
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '"${widget.nickname.toUpperCase()}"',
                            style: const TextStyle(
                              color: MmaColors.electricYellow,
                              fontSize: 10.0,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2.0,
                            ),
                          ),
                          const SizedBox(height: 2.0),
                          Text(
                            widget.fighterName.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: MmaColors.textPrimary,
                              fontSize: 22.0,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(height: 4.0),
                          // "LIGHTWEIGHT (155 LBS) • 12-3" con letterSpacing
                          // no cabe al lado del badge de rango en un móvil de
                          // 360dp: la fila se salía por la derecha. El bloque
                          // se encoge en vez de romper y la categoría, que es
                          // lo más largo, cede primero con puntos suspensivos.
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            // Dentro del FittedBox el ancho es no acotado, así
                            // que aquí NO puede haber Flexible ni Expanded:
                            // un hijo con flex y restricciones infinitas es
                            // un error de layout. El FittedBox ya se encarga
                            // de encoger la fila entera.
                            child: Row(
                            children: [
                              Text(
                                widget.weightClass.toUpperCase(),
                                maxLines: 1,
                                style: const TextStyle(
                                  color: MmaColors.textSecondary,
                                  fontSize: 11.0,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              const SizedBox(width: 8.0),
                              const Text('•', style: TextStyle(color: MmaColors.bloodRed)),
                              const SizedBox(width: 8.0),
                              Text(
                                widget.record,
                                style: const TextStyle(
                                  color: MmaColors.cyberCyan,
                                  fontSize: 11.0,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // -------------------------------------------------------------
              // SELECTOR DE PESTAÑAS (OVERALL / METRICAS / ENERGÍA)
              // -------------------------------------------------------------
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Row(
                  children: [
                    _buildTabChip(0, 'RADAR', Icons.radar),
                    const SizedBox(width: 8.0),
                    _buildTabChip(1, 'STATS', Icons.bar_chart),
                    const SizedBox(width: 8.0),
                    _buildTabChip(2, 'VITAL', Icons.bolt),
                  ],
                ),
              ),

              // -------------------------------------------------------------
              // CUERPO DINÁMICO DE DATOS
              // -------------------------------------------------------------
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _buildSelectedTabContent(radarStats),
                ),
              ),

              const SizedBox(height: 8.0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabChip(int index, String label, IconData icon) {
    final bool isSelected = _selectedViewTab == index;
    final Color activeColor = index == 0
        ? MmaColors.bloodRed
        : (index == 1 ? MmaColors.cyberCyan : MmaColors.electricYellow);

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _selectedViewTab = index);
          HapticFeedback.selectionClick();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          decoration: BoxDecoration(
            color: isSelected ? activeColor.withValues(alpha: 0.15) : MmaColors.bgVoid,
            borderRadius: BorderRadius.circular(4.0),
            border: Border.all(
              color: isSelected ? activeColor : MmaColors.borderDark,
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 13.0,
                  color: isSelected ? activeColor : MmaColors.textMuted,
                ),
                const SizedBox(width: 5.0),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? MmaColors.textPrimary : MmaColors.textMuted,
                    fontSize: 9.5,
                    fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedTabContent(Map<String, double> radarStats) {
    if (_selectedViewTab == 0) {
      return MmaRadarChartWidget(
        key: const ValueKey(0),
        stats: radarStats,
        accentColor: MmaColors.bloodRed,
      );
    } else if (_selectedViewTab == 1) {
      return Column(
        key: const ValueKey(1),
        children: [
          MmaStatProgressBar(
            label: t('strikingLbl'),
            value: widget.mainStats['Striking'] ?? 75,
            accentColor: MmaColors.bloodRed,
          ),
          MmaStatProgressBar(
            label: t('grapplingLbl'),
            value: widget.mainStats['Grappling'] ?? 70,
            accentColor: MmaColors.cyberCyan,
          ),
          MmaStatProgressBar(
            label: t('subsLbl'),
            value: widget.mainStats['Submissions'] ?? 65,
            accentColor: MmaColors.electricYellow,
          ),
          MmaStatProgressBar(
            label: t('tdDefLbl'),
            value: widget.mainStats['Defense'] ?? 80,
            accentColor: MmaColors.cyberCyan,
          ),
        ],
      );
    } else {
      return Padding(
        key: const ValueKey(2),
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            MmaCircularEnergyGauge(
              title: t('headLbl'),
              percentage: widget.headHealth,
              color: MmaColors.bloodRed,
            ),
            MmaCircularEnergyGauge(
              title: t('bodyLbl'),
              percentage: widget.bodyHealth,
              color: MmaColors.electricYellow,
            ),
            MmaCircularEnergyGauge(
              title: t('staminaLbl'),
              percentage: widget.stamina,
              color: MmaColors.cyberCyan,
            ),
          ],
        ),
      );
    }
  }
}

// ============================================================================
// SHOWCASE DEMO SCREEN — DEMOSTRACIÓN DE LA INTERFAZ DE ÉLITE EN ACCIÓN
// ============================================================================

class MmaFighterShowcaseScreen extends StatelessWidget {
  const MmaFighterShowcaseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MmaColors.bgVoid,
      appBar: AppBar(
        backgroundColor: MmaColors.bgSurface,
        elevation: 0,
        title: const Text(
          'COMBAT OS — FIGHTER INTERFACE',
          style: TextStyle(
            color: MmaColors.textPrimary,
            fontWeight: FontWeight.w900,
            fontSize: 16.0,
            letterSpacing: 2.0,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Column(
          children: [
            // Componente Reescrito 1: Tarjeta de Peleador Principal
            const MmaFighterCardWidget(
              fighterName: 'ALEXANDER SILVA',
              nickname: 'THE REAPER',
              weightClass: 'WELTERWEIGHT',
              record: '24-2-0 (16 KO)',
              rank: 0, // Campeón
              headHealth: 0.95,
              bodyHealth: 0.88,
              stamina: 0.92,
              mainStats: {
                'Striking': 92,
                'Grappling': 84,
                'Submissions': 78,
                'Defense': 88,
                'Power': 95,
                'Cardio': 90,
              },
            ),

            const SizedBox(height: 12.0),

            // Componente Reescrito 2: Rival Seleccionado con Glassmorphism
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: MmaGlassCard(
                accentColor: MmaColors.electricYellow,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          t('nextMainEvent'),
                          style: TextStyle(
                            color: MmaColors.electricYellow,
                            fontSize: 12.0,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: MmaColors.bloodRed,
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Text(
                            t('mainEvent'),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12.0),
                    const Row(
                      children: [
                        Icon(Icons.shield_sharp, color: MmaColors.textSecondary, size: 36),
                        SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'VICTOR "EL TORO" RAMIREZ',
                              style: TextStyle(
                                color: MmaColors.textPrimary,
                                fontSize: 16.0,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Récord: 21-3-0 • Estilo: Sambo / Wrestler',
                              style: TextStyle(
                                color: MmaColors.textSecondary,
                                fontSize: 11.0,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
