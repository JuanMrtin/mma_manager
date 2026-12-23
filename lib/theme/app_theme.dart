// Paleta, formas y tema global. ESTE FICHERO ES LA PALANCA: cambiar un valor
// aquí repinta la app entera sin tocar ni una pantalla.
//
// Dirección de arte: FUEGO Y ORO, la del icono y las capturas de la tienda. La
// base es la tinta vino de sus contornos; el fuego es la acción y el oro, lo que
// se gana. Lo llamativo se queda en los momentos grandes (`theme/marca.dart`: el
// inicio, el cartel, el resultado); para jugar, sereno y legible.
//
//   · Oswald en cursiva para titulares y cifras; lados rectos y una sola esquina
//     cortada; el octágono de la jaula, para el emblema.
//   · El color de acción lo pone tu promotora (ver `PromoSkin`). Estas constantes
//     son la base neutra y los semánticos.
//
// Las tipografías van empaquetadas en `assets/fonts/`: no se descarga nada en
// tiempo de ejecución.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../widgets/sfx_hooks.dart';
import 'app_transitions.dart';
import 'promo_skin.dart';
import '../widgets/tx.dart';

class AppColors {
  // Grafito: negro y grises neutros, como el pabellón en penumbra del inicio.
  static const bg = Color(0xFF0B0B0C);
  static const surface = Color(0xFF131315);
  static const card = Color(0xFF1A1A1D);
  static const cardHigh = Color(0xFF212125);
  static const border = Color(0xFF35353B);
  static const borderStrong = Color(0xFF505058);

  /// Tiza: el neutro de los acentos. Es el color de la lona.
  static const chalk = Color(0xFFFFF4E2);

  /// Rojo de la jaula: identidad del juego fuera de cualquier promotora.
  static const cageRed = Color(0xFFE8142C);

  /// Esquina azul: siempre el rival.
  static const cornerBlue = Color(0xFF3D8BFF);
  static const cornerRed = Color(0xFFFF4D5E);

  static const success = Color(0xFF2EDB7B);
  static const danger = Color(0xFFFF4040);
  static const warning = Color(0xFFFF9A1F);

  /// Oro de cinturón: títulos, dinero y estatus.
  static const gold = Color(0xFFFFC21F);

  /// El amarillo del logo (las letras de «MMA»): los botones principales de la
  /// marca, los que no llevan el color de la promotora.
  static const oroLogo = Color(0xFFF7CE50);

  /// Sumisiones y todo lo que pasa en el suelo.
  static const violet = Color(0xFFB07CFF);

  static const text = Color(0xFFFFFFFF);
  static const silver = Color(0xFFD2D2D6);
  static const muted = Color(0xFF9E9EA6);
  static const faint = Color(0xFF6E6E77);
}

/// Familias de respaldo: dibuja los emojis del texto como iconos propios (ver
/// `assets/fonts/GameIcons.otf`, de Draft to Glory).
const List<String> kEmojiIconFallback = ['GameIcons'];

class AppSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
}

/// Tamaño del corte de cada superficie. No hay radios: lados rectos y dos
/// esquinas enfrentadas cortadas.
class AppCut {
  static const chip = 8.0;
  static const small = 8.0;
  static const button = 12.0;
  static const card = 14.0;
  static const hero = 14.0;
}

/// Duraciones y curvas. Reservadas aquí para que no haya números sueltos.
class AppMotion {
  static const press = Duration(milliseconds: 110);
  static const quick = Duration(milliseconds: 180);
  static const medium = Duration(milliseconds: 320);
  static const slow = Duration(milliseconds: 550);

  /// Lo que tarda en leerse cada tarjeta de los jueces.
  static const lectura = Duration(milliseconds: 1100);
  static const enter = Curves.easeOutCubic;

  /// Un único sitio donde preguntar si se anima. Con "reducir movimiento" del
  /// sistema, todo aparece ya colocado.
  static Duration of(BuildContext context, Duration full) =>
      (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ? Duration.zero : full;
}

Color statColor(num v, {num good = 75, num ok = 60}) {
  if (v >= good) return AppColors.success;
  if (v >= ok) return AppColors.gold;
  return AppColors.danger;
}

/// La forma de tarjetas y diálogos: lados rectos y dos esquinas enfrentadas
/// cortadas, como un trozo de la jaula. La de abajo a la derecha manda; la de
/// arriba a la izquierda acompaña.
class CorteBorder extends OutlinedBorder {
  final double cut;

  const CorteBorder({this.cut = AppCut.card, super.side = BorderSide.none});

  Path _path(Rect r, [double inset = 0]) {
    final q = r.deflate(inset);
    final c = math.min(cut, q.shortestSide / 2);
    final a = c * 0.6;
    return Path()
      ..moveTo(q.left + a, q.top)
      ..lineTo(q.right, q.top)
      ..lineTo(q.right, q.bottom - c)
      ..lineTo(q.right - c, q.bottom)
      ..lineTo(q.left, q.bottom)
      ..lineTo(q.left, q.top + a)
      ..close();
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  OutlinedBorder copyWith({BorderSide? side}) =>
      CorteBorder(cut: cut, side: side ?? this.side);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect, side.width);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (rect.isEmpty || side.style == BorderStyle.none) return;
    canvas.drawPath(
      _path(rect, side.width / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = side.width
        ..color = side.color,
    );
  }

  @override
  ShapeBorder scale(double t) => CorteBorder(cut: cut * t, side: side.scale(t));

  @override
  bool operator ==(Object other) =>
      other is CorteBorder && other.cut == cut && other.side == side;

  @override
  int get hashCode => Object.hash(cut, side);
}

/// La cinta: un paralelogramo inclinado hacia la derecha, como los rótulos de la
/// marca. Es la forma de los botones y las etiquetas.
class CintaBorder extends OutlinedBorder {
  final double caida;

  const CintaBorder({this.caida = 10, super.side = BorderSide.none});

  Path _path(Rect r, [double inset = 0]) {
    final q = r.deflate(inset);
    final c = math.min(caida, math.min(q.width / 4, q.height / 2));
    return Path()
      ..moveTo(q.left + c, q.top)
      ..lineTo(q.right, q.top)
      ..lineTo(q.right - c, q.bottom)
      ..lineTo(q.left, q.bottom)
      ..close();
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  OutlinedBorder copyWith({BorderSide? side}) => CintaBorder(caida: caida, side: side ?? this.side);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => _path(rect, side.width);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (rect.isEmpty || side.style == BorderStyle.none) return;
    canvas.drawPath(
      _path(rect, side.width / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = side.width
        ..strokeJoin = StrokeJoin.miter
        ..color = side.color,
    );
  }

  @override
  ShapeBorder scale(double t) => CintaBorder(caida: caida * t, side: side.scale(t));

  @override
  bool operator ==(Object other) => other is CintaBorder && other.caida == caida && other.side == side;

  @override
  int get hashCode => Object.hash(caida, side);
}

/// El octágono de verdad: solo para el emblema del peleador y la jaula.
class OctagonBorder extends OutlinedBorder {
  final double cut;

  const OctagonBorder({this.cut = AppCut.card, super.side = BorderSide.none});

  Path _path(Rect r, [double inset = 0]) {
    final q = r.deflate(inset);
    final c = math.min(cut, q.shortestSide / 2);
    return Path()
      ..moveTo(q.left + c, q.top)
      ..lineTo(q.right - c, q.top)
      ..lineTo(q.right, q.top + c)
      ..lineTo(q.right, q.bottom - c)
      ..lineTo(q.right - c, q.bottom)
      ..lineTo(q.left + c, q.bottom)
      ..lineTo(q.left, q.bottom - c)
      ..lineTo(q.left, q.top + c)
      ..close();
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  OutlinedBorder copyWith({BorderSide? side}) =>
      OctagonBorder(cut: cut, side: side ?? this.side);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect, side.width);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (rect.isEmpty || side.style == BorderStyle.none) return;
    canvas.drawPath(
      _path(rect, side.width / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = side.width
        ..color = side.color,
    );
  }

  @override
  ShapeBorder scale(double t) => OctagonBorder(cut: cut * t, side: side.scale(t));

  @override
  bool operator ==(Object other) =>
      other is OctagonBorder && other.cut == cut && other.side == side;

  @override
  int get hashCode => Object.hash(cut, side);
}

/// La "barra inclinada" de los rótulos de televisión.
class SlashMark extends StatelessWidget {
  final Color color;
  final double width;
  final double height;
  const SlashMark({super.key, required this.color, this.width = 9, this.height = 13});

  @override
  Widget build(BuildContext context) {
    return Transform(
      transform: Matrix4.skewX(-0.32),
      alignment: Alignment.center,
      child: Container(width: width, height: height, color: color),
    );
  }
}

class AppTheme {
  static PromoSkin get skin => PromoSkin.current;

  /// Titulares: Oswald condensada. La cursiva da la inclinación de rótulo
  /// deportivo.
  static TextStyle display(
      {double size = 22, Color? color, double? spacing, FontWeight? weight, bool italic = true}) {
    return TextStyle(
      fontFamily: 'Oswald',
      fontSize: size,
      color: color ?? AppColors.text,
      letterSpacing: spacing ?? 0.6,
      fontWeight: weight ?? FontWeight.w700,
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      height: 1.1,
    );
  }

  static TextStyle body({double size = 13, Color? color, FontWeight? weight, double? height}) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: size,
      color: color ?? AppColors.silver,
      fontWeight: weight ?? FontWeight.w400,
      height: height ?? 1.35,
    );
  }

  /// Cifras tabulares: los números son protagonistas en este estilo.
  static TextStyle stat({double size = 28, Color? color, double? spacing}) {
    return TextStyle(
      fontFamily: 'Oswald',
      fontSize: size,
      color: color ?? AppColors.text,
      fontWeight: FontWeight.w700,
      letterSpacing: spacing ?? 0,
      height: 1.0,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  /// Rótulo pequeño de dato.
  static TextStyle label({double size = 10, Color? color}) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: size,
      color: color ?? AppColors.muted,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.2,
      height: 1.15,
    );
  }

  /// Superficie estándar de la app.
  static ShapeDecoration panel({
    Color? color,
    Color? border,
    double cut = AppCut.card,
    double width = 1,
    Gradient? gradient,
  }) {
    // Apenas un punto más de luz arriba: da cuerpo sin sombras ni brillos.
    final Color c = color ?? AppColors.card;
    return ShapeDecoration(
      gradient: gradient ??
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.alphaBlend(const Color(0xFFFFE9D6).withValues(alpha: 0.035 * c.a), c), c],
          ),
      shape: CorteBorder(
        cut: cut,
        side: BorderSide(color: border ?? AppColors.border, width: width),
      ),
    );
  }

  /// El relleno de un botón de acción: algo más de luz arriba y el canto oscuro
  /// abajo, como una pieza que se puede pulsar. Se apaga pulsado.
  static LinearGradient relieve(Color base, double alto, {double canto = 4}) {
    final double fin = alto <= canto * 2 ? 1 : 1 - canto / alto;
    final Color hondo = Color.alphaBlend(Colors.black.withValues(alpha: 0.40), base);
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color.alphaBlend(Colors.white.withValues(alpha: 0.14), base),
        base,
        Color.alphaBlend(Colors.black.withValues(alpha: 0.10), base),
        hondo,
        hondo,
      ],
      stops: [0, 0.42, fin, fin, 1],
    );
  }

  /// Fondo de pantalla: negro con un velo muy leve del color de la promotora.
  static LinearGradient stageGradient({Color? glow}) {
    final g = glow ?? skin.primary;
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color.alphaBlend(g.withValues(alpha: 0.16), AppColors.bg), AppColors.bg, AppColors.bg],
      stops: const [0.0, 0.30, 1.0],
    );
  }

  /// Cabecera de sección: barra inclinada, rótulo en cursiva y regla que corre
  /// hasta el borde.
  /// La esquina del rival: azul, salvo que la promotora del jugador ya vista de
  /// azul. Entonces va en rojo: como en una velada, una esquina de cada color.
  static Color get rival {
    final double tono = HSLColor.fromColor(skin.ink).hue;
    return tono >= 185 && tono <= 265 ? AppColors.cornerRed : AppColors.cornerBlue;
  }

  static Widget sectionHeader(String label, {Color? color, Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md, top: AppSpace.xs),
      child: LayoutBuilder(
        builder: (_, caja) => Row(children: [
          SlashMark(color: color ?? skin.ink, width: 8, height: 15),
          const SizedBox(width: 4),
          SlashMark(color: (color ?? skin.ink).withValues(alpha: 0.4), width: 3, height: 15),
          const SizedBox(width: 8),
          // Un Flexible junto al Expanded de la raya repartiría el sitio a medias
          // y dejaría un hueco tras el título.
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: caja.maxWidth * (trailing == null ? 0.68 : 0.61)),
            child: Tx(label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: display(size: 15, spacing: 0.9)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    colors: [(color ?? skin.ink).withValues(alpha: 0.55), AppColors.border.withValues(alpha: 0)]),
              ),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 10), trailing],
        ]),
      ),
    );
  }

  /// Cabecera de pantalla: titular enorme en cursiva con la barra de la
  /// promotora debajo.
  static Widget screenHeader(String title, {String? subtitle, List<Widget>? actions}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg, top: 2),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (subtitle != null) ...[
                Tx(subtitle, style: body(size: 12, color: AppColors.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
              ],
              // Entero siempre: si no cabe, se encoge.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Tx(title.toUpperCase(), style: display(size: 30, spacing: 0.5), maxLines: 1),
              ),
              const SizedBox(height: 8),
              Row(children: [
                SlashMark(color: skin.primary, width: 46, height: 4),
                const SizedBox(width: 5),
                SlashMark(color: skin.secondary.withValues(alpha: 0.85), width: 12, height: 4),
              ]),
            ],
          ),
        ),
        if (actions != null) ...actions,
      ]),
    );
  }

  static Widget _primaryBackground(BuildContext context, Set<WidgetState> states, Widget? child) {
    final disabled = states.contains(WidgetState.disabled);
    final pressed = states.contains(WidgetState.pressed);
    if (disabled) return ColoredBox(color: AppColors.card, child: child);
    final base = pressed ? Color.alphaBlend(Colors.black.withValues(alpha: 0.22), skin.primary) : skin.primary;
    return DecoratedBox(decoration: BoxDecoration(gradient: relieve(base, 52)), child: child);
  }

  static Widget _secondaryBackground(BuildContext context, Set<WidgetState> states, Widget? child) {
    final pressed = states.contains(WidgetState.pressed);
    return ColoredBox(color: pressed ? AppColors.card : AppColors.surface, child: child);
  }

  static ThemeData get theme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bg,
      pageTransitionsTheme: kBroadcastPageTransitions,
      splashFactory: const SfxSplashFactory(),
      colorScheme: base.colorScheme.copyWith(
        brightness: Brightness.dark,
        surface: AppColors.card,
        onSurface: AppColors.text,
        primary: AppColors.chalk,
        onPrimary: AppColors.bg,
        secondary: AppColors.cageRed,
        onSecondary: Colors.white,
        error: AppColors.danger,
        outline: AppColors.border,
        surfaceContainerHighest: AppColors.cardHigh,
        onSurfaceVariant: AppColors.silver,
      ),
      textTheme: base.textTheme.apply(
        fontFamily: 'Roboto',
        fontFamilyFallback: kEmojiIconFallback,
        bodyColor: AppColors.text,
        displayColor: AppColors.text,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bg,
        foregroundColor: AppColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        shape: Border(bottom: BorderSide(color: Color(0x8CFFC21F), width: 2)),
        titleTextStyle: TextStyle(
          fontFamily: 'Oswald',
          color: AppColors.text,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          fontStyle: FontStyle.italic,
          letterSpacing: 1.0,
        ),
        iconTheme: IconThemeData(color: AppColors.text),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.card,
        elevation: 0,
        shadowColor: Color(0x00000000),
        surfaceTintColor: Colors.transparent,
        shape: CorteBorder(side: BorderSide(color: AppColors.border)),
        margin: EdgeInsets.only(bottom: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          disabledBackgroundColor: AppColors.surface,
          disabledForegroundColor: AppColors.muted,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
          shape: const CintaBorder(),
          textStyle: const TextStyle(
              fontFamily: 'Oswald', fontSize: 18, letterSpacing: 1.2,
              fontWeight: FontWeight.w700, fontStyle: FontStyle.italic),
          elevation: 0,
        ).copyWith(
          backgroundBuilder: _primaryBackground,
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled) ? AppColors.muted : PromoSkin.current.onPrimary,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.text,
          disabledForegroundColor: AppColors.muted,
          side: const BorderSide(color: AppColors.borderStrong),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          shape: const CintaBorder(),
          textStyle: const TextStyle(
              fontFamily: 'Oswald', fontSize: 15, letterSpacing: 1.0,
              fontWeight: FontWeight.w600, fontStyle: FontStyle.italic),
        ).copyWith(backgroundBuilder: _secondaryBackground),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          // Las salidas de los diálogos: cintas, como los demás botones.
          foregroundColor: AppColors.text,
          backgroundColor: AppColors.cardHigh,
          shape: const CintaBorder(caida: 7, side: BorderSide(color: AppColors.borderStrong)),
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 18),
          textStyle: const TextStyle(
              fontFamily: 'Oswald', fontWeight: FontWeight.w600, letterSpacing: 0.6, fontStyle: FontStyle.italic, fontSize: 14.5),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        hintStyle: TextStyle(color: AppColors.muted, fontSize: 14),
        labelStyle: TextStyle(color: AppColors.silver, fontSize: 14),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: AppColors.chalk, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: AppColors.danger, width: 1.5)),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: Color(0x00000000),
        shape: CorteBorder(cut: 18, side: BorderSide(color: Color(0xA6FFC21F), width: 1.5)),
        titleTextStyle: TextStyle(
            fontFamily: 'Oswald', color: AppColors.text, fontWeight: FontWeight.w700,
            fontSize: 22, letterSpacing: 0.8, fontStyle: FontStyle.italic),
        contentTextStyle: TextStyle(color: AppColors.silver, fontSize: 14, height: 1.5),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: AppColors.card,
        showDragHandle: true,
        dragHandleColor: AppColors.border,
        shape: Border(top: BorderSide(color: AppColors.border)),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.cardHigh,
        contentTextStyle: TextStyle(color: AppColors.text, fontFamily: 'Roboto'),
        shape: CintaBorder(caida: 8, side: BorderSide(color: Color(0x99FFC21F))),
        behavior: SnackBarBehavior.floating,
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: AppColors.surface,
        labelStyle: TextStyle(color: AppColors.text, fontSize: 12),
        side: BorderSide(color: AppColors.border),
        shape: CorteBorder(cut: AppCut.chip),
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1, space: 1),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.chalk,
        linearTrackColor: Color(0xFF32222A),
        linearMinHeight: 5,
        borderRadius: BorderRadius.zero,
        circularTrackColor: Color(0xFF32222A),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return PromoSkin.current.onPrimary;
          return AppColors.muted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return PromoSkin.current.primary;
          return AppColors.border;
        }),
      ),
      iconTheme: const IconThemeData(color: AppColors.silver, size: 22),
      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.silver,
        textColor: AppColors.text,
        subtitleTextStyle: TextStyle(color: AppColors.muted, fontSize: 12),
      ),
    );
  }
}
