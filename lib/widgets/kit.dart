// Piezas de interfaz del juego. Todo lo que se repite vive aquí para que las
// pantallas solo digan QUÉ enseñan, nunca cómo se pinta.
import 'package:flutter/material.dart';

import '../app_lang.dart';
import '../fighter.dart';
import '../nacionalidad.dart';
import '../sfx_service.dart';
import '../theme/app_theme.dart';
import '../theme/marca.dart';
import '../theme/promo_skin.dart';
import 'anim.dart';
import 'glow_bar.dart';
import 'tx.dart';
// El nombre de cada peso vive en lib/peso.dart (lo usa también Manager).
export '../peso.dart' show nombrePeso;

/// `$184.5K`, `$1.2M`. Pensado para que quepa siempre.
String fmtDinero(int v) {
  final String signo = v < 0 ? '-' : '';
  final int a = v.abs();
  if (a >= 1000000) return '$signo\$${(a / 1000000).toStringAsFixed(a >= 10000000 ? 1 : 2)}M';
  if (a >= 10000) return '$signo\$${(a / 1000).toStringAsFixed(1)}K';
  return '$signo\$$a';
}


/// Tarjeta estándar: plana, de lados rectos y filo fino.
class OctaCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color? color;
  final Color? border;
  final double cut;
  final VoidCallback? onTap;

  const OctaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpace.lg),
    this.margin = const EdgeInsets.only(bottom: AppSpace.md),
    this.color,
    this.border,
    this.cut = AppCut.card,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Widget caja = Container(
      padding: padding,
      decoration: AppTheme.panel(color: color, border: border, cut: cut),
      child: child,
    );
    return Padding(
      padding: margin,
      child: onTap == null ? caja : Pressable(onTap: onTap, scale: 0.985, child: caja),
    );
  }
}

/// Tarjeta con rótulo: barra inclinada, título y cuerpo debajo. Es el chasis de
/// las decisiones, las ofertas y los paneles.
class PanelCard extends StatelessWidget {
  final String etiqueta;
  final Color? acento;
  final IconData? icono;
  final String? extra;
  final Widget? trailing;
  final List<Widget> children;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;

  const PanelCard({
    super.key,
    required this.etiqueta,
    required this.children,
    this.acento,
    this.icono,
    this.extra,
    this.trailing,
    this.margin = const EdgeInsets.only(bottom: AppSpace.md),
    this.padding = const EdgeInsets.fromLTRB(14, 12, 14, 14),
  });

  @override
  Widget build(BuildContext context) {
    final Color c = acento ?? AppTheme.skin.ink;
    return Padding(
      padding: margin,
      child: Container(
        decoration: AppTheme.panel(border: Color.alphaBlend(c.withValues(alpha: 0.34), AppColors.border)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // La cabecera, en su banda: se lee de qué va sin buscarlo.
            Container(
              margin: const EdgeInsets.fromLTRB(1, 1, 1, 0),
              padding: const EdgeInsets.fromLTRB(13, 8, 13, 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [c.withValues(alpha: 0.20), c.withValues(alpha: 0.03)]),
                border: Border(bottom: BorderSide(color: c.withValues(alpha: 0.22))),
              ),
              child: Row(children: [
                SlashMark(color: c, width: 7, height: 14),
                const SizedBox(width: 9),
                if (icono != null) ...[
                  Icon(icono, color: c, size: 16),
                  const SizedBox(width: 7),
                ],
                // Sin cifra a la derecha, el título usa todo el ancho; con ella,
                // hasta tres quintos (antes, solo la mitad: se cortaba).
                Flexible(
                  flex: extra != null ? 3 : 1,
                  fit: extra != null ? FlexFit.loose : FlexFit.tight,
                  child: Tx(etiqueta.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.display(size: 13.5, color: Color.lerp(c, Colors.white, 0.25), spacing: 0.8)),
                ),
                if (extra != null) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: Tx(extra!.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: AppTheme.label(size: 10)),
                  ),
                ],
                if (trailing != null) ...[const SizedBox(width: 8), trailing!],
              ]),
            ),
            Padding(
              padding: padding,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Botón principal, el de Draft to Glory: bloque de lados rectos con la esquina
/// inferior derecha cortada, que se oscurece al pulsarlo. Relleno del color de la
/// promotora, salvo que se pida otro.
class CtaButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color? color;
  final Color? onColor;
  final double height;
  final Sfx sonido;

  /// Lleva a la pantalla siguiente: flecha detrás del texto.
  final bool siguiente;

  const CtaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color,
    this.onColor,
    this.height = 58,
    this.sonido = Sfx.confirm,
    this.siguiente = false,
  });

  @override
  Widget build(BuildContext context) {
    final skin = AppTheme.skin;
    final Color fondo = onPressed == null ? AppColors.card : (color ?? skin.primary);
    final Color tinta = onPressed == null ? AppColors.muted : (onColor ?? skin.onPrimary);
    return SizedBox(
      height: height,
      child: Material(
        color: fondo,
        shape: CorteBorder(
            cut: AppCut.button,
            side: BorderSide(color: onPressed == null ? AppColors.border : Marca.tinta, width: onPressed == null ? 1 : 1.5)),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: onPressed == null ? null : BoxDecoration(gradient: AppTheme.relieve(fondo, height)),
          child: InkWell(
          onTap: onPressed == null
              ? null
              : () {
                  sfx(sonido);
                  onPressed!();
                },
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.black.withValues(alpha: 0.22),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 3),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (icon != null) ...[
                    Icon(icon, color: tinta, size: 19),
                    const SizedBox(width: 9),
                  ],
                  Tx(label.toUpperCase(),
                      maxLines: 1,
                      style: AppTheme.display(size: 18, color: tinta, spacing: 1.2)),
                  if (siguiente) ...[
                    const SizedBox(width: 9),
                    Icon(Icons.arrow_forward_rounded, color: tinta, size: 18),
                  ],
                ]),
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }
}

/// Botón secundario: superficie neutra y filo discreto.
class GhostButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final double height;
  final Color? color;

  const GhostButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = 50,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final Color tinta = onPressed == null ? AppColors.faint : (color ?? AppColors.text);
    return SizedBox(
      height: height,
      child: Material(
        color: AppColors.surface.withValues(alpha: 0.92),
        shape: CorteBorder(
          cut: AppCut.button,
          side: BorderSide(
              color: onPressed == null ? AppColors.border : (color?.withValues(alpha: 0.55) ?? AppColors.borderStrong),
              width: 1.25),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed == null
              ? null
              : () {
                  sfx(Sfx.tap);
                  onPressed!();
                },
          splashFactory: NoSplash.splashFactory,
          highlightColor: AppColors.card,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (icon != null) ...[
                    Icon(icon, color: tinta, size: 17),
                    const SizedBox(width: 8),
                  ],
                  Tx(label.toUpperCase(),
                      maxLines: 1,
                      style: AppTheme.display(size: 15, color: tinta, spacing: 1, weight: FontWeight.w600)),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fila de menú con la línea de color en el lado, como en BeStar Football.
class FilaLinea extends StatelessWidget {
  final String titulo;
  final String? detalle;
  final IconData? icono;
  final Color? color;
  final Color? colorDetalle;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry margin;

  const FilaLinea({
    super.key,
    required this.titulo,
    required this.onTap,
    this.detalle,
    this.icono,
    this.color,
    this.colorDetalle,
    this.margin = const EdgeInsets.only(bottom: 8),
  });

  @override
  Widget build(BuildContext context) {
    final Color c = color ?? AppTheme.skin.ink;
    return Padding(
      padding: margin,
      child: Material(
        color: AppColors.card,
        shape: const CorteBorder(side: BorderSide(color: AppColors.border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap == null
              ? null
              : () {
                  sfx(Sfx.tap);
                  onTap!();
                },
          splashFactory: NoSplash.splashFactory,
          highlightColor: AppColors.cardHigh,
          child: Ink(
            padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [c.withValues(alpha: 0.13), c.withValues(alpha: 0)], stops: const [0, 0.55]),
              border: Border(left: BorderSide(color: c, width: 5)),
            ),
            child: Row(children: [
              if (icono != null) ...[
                Icon(icono, color: c, size: 22),
                const SizedBox(width: 13),
              ],
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Tx(titulo.toUpperCase(), style: AppTheme.display(size: 17)),
                  if (detalle != null) ...[
                    const SizedBox(height: 1),
                    Tx(detalle!, style: AppTheme.body(size: 12.5, color: colorDetalle ?? AppColors.muted)),
                  ],
                ]),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: AppColors.muted, size: 22),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Etiqueta pequeña de estado o dato.
class TagChip extends StatelessWidget {
  final String texto;
  final Color color;
  final IconData? icono;
  final bool relleno;

  const TagChip(this.texto, {super.key, this.color = AppColors.silver, this.icono, this.relleno = false});

  @override
  Widget build(BuildContext context) {
    final Color tinta = relleno ? AppColors.bg : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: relleno ? color : color.withValues(alpha: 0.12),
        border: relleno ? null : Border(left: BorderSide(color: color, width: 3)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icono != null) ...[
          Icon(icono, color: tinta, size: 11),
          const SizedBox(width: 4),
        ],
        // Un texto largo ("Esquina: Tu Hermano (Amateur)") no puede salirse.
        Flexible(
          child: Tx(texto,
              maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.label(size: 10, color: tinta)),
        ),
      ]),
    );
  }
}

/// Puesto en el ranking. El campeón va en oro con el cinturón; es lo primero
/// que se busca con la vista.
class RankBadge extends StatelessWidget {
  final int rank;
  final double height;

  const RankBadge(this.rank, {super.key, this.height = 34});

  @override
  Widget build(BuildContext context) {
    final bool campeon = rank == 0;
    final bool sinRanking = rank > 15;
    final Color fondo = campeon
        ? AppColors.gold
        : (sinRanking ? AppColors.cardHigh : AppTheme.skin.primary);
    final Color tinta = campeon
        ? AppColors.bg
        : (sinRanking ? AppColors.silver : AppTheme.skin.onPrimary);
    return Transform(
      transform: Matrix4.skewX(-0.2),
      alignment: Alignment.center,
      child: Container(
        height: height,
        constraints: BoxConstraints(minWidth: height * 1.25),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        color: fondo,
        child: Transform(
          transform: Matrix4.skewX(0.2),
          alignment: Alignment.center,
          child: campeon
              ? Icon(Icons.emoji_events, color: tinta, size: height * 0.58)
              : Tx(sinRanking ? 'NR' : '#$rank',
                  style: AppTheme.stat(size: height * 0.5, color: tinta)),
        ),
      ),
    );
  }
}

/// Resultado de una pelea: V, D o E, con forma y color.
///
/// Aquí salían las letras en inglés: W, L y D. Esa D era "draw" (empate), pero
/// en un juego en español se lee "derrota", y un empate parecía una derrota en
/// el historial.
class ResultMark extends StatelessWidget {
  final String resultado; // 'W', 'L', 'D' o 'NC'
  final double size;

  const ResultMark(this.resultado, {super.key, this.size = 22});

  @override
  Widget build(BuildContext context) {
    final bool v = resultado == 'W';
    final bool d = resultado == 'L';
    final Color c = v ? AppColors.success : (d ? AppColors.danger : AppColors.muted);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: v ? c : c.withValues(alpha: 0.16),
        shape: CorteBorder(
            cut: size * 0.22,
            side: v ? BorderSide.none : BorderSide(color: c.withValues(alpha: 0.65))),
      ),
      // Las iniciales: victoria, derrota y empate; en inglés, W, L y D.
      child: Tx(resultado == 'NC' ? 'NC' : (appLang == 'en' ? (v ? 'W' : (d ? 'L' : 'D')) : (v ? 'V' : (d ? 'D' : 'E'))),
          style: AppTheme.stat(size: size * (resultado == 'NC' ? 0.4 : 0.56), color: v ? AppColors.bg : c)),
    );
  }
}

/// Las últimas peleas de un vistazo, de más antigua a más reciente.
class FormStrip extends StatelessWidget {
  final List<FightRecord> historial;
  final int cuantas;
  final double size;

  const FormStrip(this.historial, {super.key, this.cuantas = 5, this.size = 18});

  @override
  Widget build(BuildContext context) {
    final recientes = historial.take(cuantas).toList().reversed.toList();
    if (recientes.isEmpty) return const SizedBox.shrink();
    return Row(mainAxisSize: MainAxisSize.min, children: [
      for (int i = 0; i < recientes.length; i++) ...[
        if (i > 0) const SizedBox(width: 3),
        ResultMark(recientes[i].result, size: size),
      ],
    ]);
  }
}

/// Medidor con rótulo: fatiga, moral.
class MiniMeter extends StatelessWidget {
  final String label;
  final String valor;
  final double fraccion;
  final Color color;
  final IconData? icono;

  const MiniMeter({
    super.key,
    required this.label,
    required this.valor,
    required this.fraccion,
    required this.color,
    this.icono,
  });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Row(children: [
        if (icono != null) ...[
          Icon(icono, color: color, size: 13),
          const SizedBox(width: 5),
        ],
        Expanded(
          child: Tx(label.toUpperCase(),
              maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.label(size: 10)),
        ),
        Tx(valor, style: AppTheme.stat(size: 14, color: color)),
      ]),
      const SizedBox(height: 5),
      GlowBar(value: fraccion, color: color, height: 6),
    ]);
  }
}

/// Fila de atributo: nombre, barra y número.
class StatLine extends StatelessWidget {
  final String label;
  final int valor;
  final int techo;
  final Color? color;

  const StatLine(this.label, this.valor, {super.key, this.techo = 100, this.color});

  @override
  Widget build(BuildContext context) {
    final Color c = color ?? tierColor(valor);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        SizedBox(
          width: 108,
          child: Tx(label,
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: AppTheme.body(size: 12.5, color: AppColors.silver)),
        ),
        Expanded(child: GlowBar(value: valor / 100, color: c, height: 7, mark: techo < 100 ? techo / 100 : null)),
        const SizedBox(width: 10),
        SizedBox(
          width: 26,
          child: Tx('$valor', textAlign: TextAlign.right, style: AppTheme.stat(size: 15, color: c)),
        ),
      ]),
    );
  }
}

/// Color de un nivel de habilidad.
Color tierColor(int v) {
  if (v >= 86) return AppColors.gold;
  if (v >= 76) return AppColors.success;
  if (v >= 66) return AppColors.chalk;
  if (v >= 56) return AppColors.silver;
  return AppColors.muted;
}

/// Iniciales del peleador en un octógono, a falta de foto.
class FighterMark extends StatelessWidget {
  final String nombre;
  final Color color;
  final double size;

  const FighterMark(this.nombre, {super.key, required this.color, this.size = 54});

  String get _iniciales {
    final partes = nombre.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (partes.isEmpty) return '?';
    if (partes.length == 1) return partes.first[0].toUpperCase();
    return (partes.first[0] + partes.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: color.withValues(alpha: 0.16),
        shape: OctagonBorder(cut: size * 0.28, side: BorderSide(color: color, width: 1.5)),
      ),
      child: Tx(_iniciales, style: AppTheme.display(size: size * 0.42, color: color, spacing: 0)),
    );
  }
}

/// Mensaje de pantalla vacía o de estado: dice qué pasa y qué hacer.
class EmptyNote extends StatelessWidget {
  final IconData icono;
  final String texto;

  const EmptyNote({super.key, required this.icono, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 12),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icono, color: AppColors.faint, size: 26),
        const SizedBox(height: 8),
        Tx(texto, textAlign: TextAlign.center, style: AppTheme.body(size: 13, color: AppColors.muted)),
      ]),
    );
  }
}

/// Lámina del cartel, la de Draft to Glory: dos bloques sólidos, un corte en
/// diagonal y dos franjas finas de velocidad paralelas a él.
class _CartelPainter extends CustomPainter {
  final Color izquierda;
  final Color derecha;

  const _CartelPainter(this.izquierda, this.derecha);

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width, h = size.height;
    const double caida = 26;
    final double medio = w / 2;
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(medio + caida, 0)
        ..lineTo(medio - caida, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = izquierda,
    );
    canvas.drawPath(
      Path()
        ..moveTo(medio + caida, 0)
        ..lineTo(w, 0)
        ..lineTo(w, h)
        ..lineTo(medio - caida, h)
        ..close(),
      Paint()..color = derecha,
    );
    // Los rayos salen de donde se cruzan.
    Marca.rayos(canvas, Offset(medio, h * 0.5), w, Colors.white.withValues(alpha: 0.055), cuantos: 20);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black.withValues(alpha: 0), Colors.black.withValues(alpha: 0.30)],
        ).createShader(Offset.zero & size),
    );
    final Offset arriba = Offset(medio + caida, 0), abajo = Offset(medio - caida, h);
    canvas.drawLine(
      arriba,
      abajo,
      Paint()
        ..color = Marca.tinta
        ..strokeWidth = 9,
    );
    canvas.drawLine(
      arriba,
      abajo,
      Paint()
        ..shader = Marca.metal.createShader(Rect.fromLTWH(medio - caida, 0, caida * 2, h))
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant _CartelPainter old) =>
      old.izquierda != izquierda || old.derecha != derecha;
}

/// Una esquina del cartel.
class _Esquina extends StatelessWidget {
  final Fighter f;
  final Color tinta;
  final bool derecha;
  final double grande;

  const _Esquina({required this.f, required this.tinta, required this.derecha, required this.grande});

  @override
  Widget build(BuildContext context) {
    final partes = f.name.trim().split(RegExp(r'\s+'));
    final String apellido = partes.length > 1 ? partes.sublist(1).join(' ') : partes.first;
    final String nombre = partes.length > 1 ? partes.first : '';
    return Column(
      crossAxisAlignment: derecha ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (nombre.isNotEmpty)
          Tx(nombre.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.display(
                  size: grande * 0.55, color: tinta.withValues(alpha: 0.82), weight: FontWeight.w500)),
        // Un apellido de una sola palabra no se parte ("NURLANO / VICH"): se
        // encoge hasta caber. Uno compuesto sí puede ir en dos líneas.
        if (!apellido.trim().contains(' '))
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: derecha ? Alignment.centerRight : Alignment.centerLeft,
            child: Tx(apellido.toUpperCase(),
                maxLines: 1,
                softWrap: false,
                style: AppTheme.display(size: grande, color: tinta, spacing: 0.3).copyWith(height: 1.05)),
          )
        else
          Tx(apellido.toUpperCase(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: derecha ? TextAlign.right : TextAlign.left,
              style: AppTheme.display(size: grande, color: tinta, spacing: 0.3).copyWith(height: 1.05)),
        const SizedBox(height: 3),
        Tx('${f.pais.isEmpty ? '' : '${codigoDePais(f.pais)}  '}${f.wins}-${f.losses}-${f.draws}',
            style: AppTheme.stat(size: grande * 0.62, color: tinta)),
      ],
    );
  }
}

/// EL momento del juego: el cartel de la pelea. Tú contra él, con la fecha.
class FightPoster extends StatelessWidget {
  final Fighter tu;
  final Fighter rival;
  final String cabecera;
  final String? pie;
  final Color? acento;
  final double grande;
  final Widget? trailing;

  const FightPoster({
    super.key,
    required this.tu,
    required this.rival,
    required this.cabecera,
    this.pie,
    this.acento,
    this.grande = 21,
    this.trailing,
  });

  static Color _fondo(Color c) => Color.alphaBlend(Colors.black.withValues(alpha: 0.30), c);

  static Color _tinta(Color c) => c.computeLuminance() > 0.45 ? AppColors.bg : Colors.white;

  @override
  Widget build(BuildContext context) {
    final Color izquierda = _fondo(acento ?? AppTheme.skin.primary);
    final Color derecha = _fondo(AppTheme.rival);
    return Container(
      foregroundDecoration: ShapeDecoration(
          shape: CorteBorder(cut: AppCut.hero, side: BorderSide(color: AppColors.gold.withValues(alpha: 0.85), width: 1.5))),
      child: ClipPath(
      clipper: const ShapeBorderClipper(shape: CorteBorder(cut: AppCut.hero)),
      child: CustomPaint(
        painter: _CartelPainter(izquierda, derecha),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              Expanded(
                child: Tx(cabecera.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.label(size: 10, color: Colors.white.withValues(alpha: 0.85))),
              ),
              if (trailing != null) trailing!,
            ]),
            const SizedBox(height: 10),
            Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Expanded(child: _Esquina(f: tu, tinta: _tinta(izquierda), derecha: false, grande: grande)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Transform(
                  transform: Matrix4.skewX(-0.24),
                  alignment: Alignment.center,
                  child: Container(
                    decoration: BoxDecoration(color: Marca.tinta, border: Border.all(color: AppColors.gold, width: 1.5)),
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    child: Tx('VS', style: AppTheme.display(size: 15, spacing: 1, color: AppColors.gold)),
                  ),
                ),
              ),
              Expanded(child: _Esquina(f: rival, tinta: _tinta(derecha), derecha: true, grande: grande)),
            ]),
            if (pie != null) ...[
              const SizedBox(height: 10),
              Tx(pie!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTheme.body(size: 12, color: Colors.white, weight: FontWeight.w500)),
            ],
          ]),
        ),
      ),
      ),
    );
  }
}

/// Una cifra de cada esquina, con la barra del que manda iluminada. `maximo` es
/// la escala: sin él, cada fila se mide contra su propia cifra mayor.
class DuelRow extends StatelessWidget {
  final String label;
  final int a;
  final int b;
  final int? maximo;

  const DuelRow(this.label, this.a, this.b, {super.key, this.maximo});

  @override
  Widget build(BuildContext context) {
    final bool ganaA = a > b;
    final bool ganaB = b > a;
    final int tope = maximo ?? (a > b ? a : b);
    double parte(int v) => v <= 0 || tope <= 0 ? 0.0 : (v / tope).clamp(0.03, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Expanded(child: Align(
          alignment: Alignment.centerRight,
          child: FractionallySizedBox(
            widthFactor: parte(a),
            child: Container(height: 6, color: ganaA ? AppTheme.skin.ink : AppColors.borderStrong),
          ),
        )),
        SizedBox(
          width: 28,
          child: Tx('$a',
              textAlign: TextAlign.right,
              style: AppTheme.stat(size: 14, color: ganaA ? AppColors.text : AppColors.muted)),
        ),
        SizedBox(
          width: 76,
          child: Tx(label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.label(size: 9.5)),
        ),
        SizedBox(
          width: 28,
          child: Tx('$b', style: AppTheme.stat(size: 14, color: ganaB ? AppColors.text : AppColors.muted)),
        ),
        Expanded(child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: parte(b),
            child: Container(height: 6, color: ganaB ? AppTheme.rival : AppColors.borderStrong),
          ),
        )),
      ]),
    );
  }
}

class TaleOfTheTape extends StatelessWidget {
  final Fighter tu;
  final Fighter rival;

  /// Solo lo esencial, para que una oferta no empuje la página.
  final bool compacta;

  /// Lo que pesa cada uno en la jaula, si ya ha habido pesaje.
  final double? pesoTu;
  final double? pesoRival;

  const TaleOfTheTape({
    super.key,
    required this.tu,
    required this.rival,
    this.compacta = false,
    this.pesoTu,
    this.pesoRival,
  });

  @override
  Widget build(BuildContext context) {
    Widget fila(String label, int a, int b) => DuelRow(label, a, b, maximo: 100);
    String kilos(double v) => '${v.toStringAsFixed(1).replaceAll('.', ',')} kg';
    final double? a = pesoTu, b = pesoRival;

    return Column(mainAxisSize: MainAxisSize.min, children: [
      if (a != null && b != null)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            Expanded(
              child: Tx(kilos(a),
                  textAlign: TextAlign.right,
                  style: AppTheme.stat(size: 14, color: a > b ? AppColors.text : AppColors.muted)),
            ),
            SizedBox(
              width: 76,
              child: Tx('PESO', textAlign: TextAlign.center, style: AppTheme.label(size: 9.5)),
            ),
            Expanded(
              child: Tx(kilos(b), style: AppTheme.stat(size: 14, color: b > a ? AppColors.text : AppColors.muted)),
            ),
          ]),
        ),
      fila('GOLPEO', tu.striking, rival.striking),
      fila('LUCHA', tu.grappling, rival.grappling),
      if (!compacta) fila('SUMISIÓN', tu.submissions, rival.submissions),
      fila('POTENCIA', tu.power, rival.power),
      fila('CARDIO', tu.cardio, rival.cardio),
      if (!compacta) fila('BARBILLA', tu.chin, rival.chin),
      if (!compacta) fila('IQ', tu.fightIq, rival.fightIq),
    ]);
  }
}

/// Atajo para quien solo necesita la piel actual en un `const`-libre.
PromoSkin get skinActual => PromoSkin.current;

/// Un capítulo de una pantalla larga: cabecera con icono, título, una línea
/// que resume lo de dentro y una cifra destacada; se pliega y se despliega.
/// Aviso del jugador: "mejora la interfaz para que con tantas cosas se siga
/// viendo bien y que todo parezca importante". Plegado, se ve de un vistazo
/// cómo va; desplegado, todo lo de dentro. Se acuerda de cómo lo dejaste.
class SeccionPlegable extends StatefulWidget {
  /// Clave para recordar si estaba abierta (durante la partida).
  final String id;
  final String titulo;
  final IconData icono;

  /// Cómo va lo de dentro, en una línea.
  final String resumen;

  /// Una cifra a la derecha (plazas, avisos...), opcional.
  final String? cifra;

  /// Algo que pide tu atención dentro: la cabecera se marca en oro.
  final bool aviso;
  final bool abiertaAlEmpezar;
  final List<Widget> children;

  const SeccionPlegable({
    super.key,
    required this.id,
    required this.titulo,
    required this.icono,
    required this.resumen,
    required this.children,
    this.cifra,
    this.aviso = false,
    this.abiertaAlEmpezar = false,
  });

  /// Cuáles están abiertas ahora (por [id]).
  static final Map<String, bool> abiertas = {};

  @override
  State<SeccionPlegable> createState() => _SeccionPlegableState();
}

class _SeccionPlegableState extends State<SeccionPlegable> {
  late bool _abierta = SeccionPlegable.abiertas[widget.id] ?? widget.abiertaAlEmpezar;

  @override
  void initState() {
    super.initState();
    SeccionPlegable.abiertas[widget.id] = _abierta;
  }

  void _alternar() {
    Haptics.seleccion();
    setState(() {
      _abierta = !_abierta;
      SeccionPlegable.abiertas[widget.id] = _abierta;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Color c = widget.aviso ? AppColors.gold : AppTheme.skin.ink;
    final Duration d = AppMotion.of(context, AppMotion.quick);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.sm, bottom: AppSpace.sm),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(
          button: true,
          expanded: _abierta,
          child: GestureDetector(
            key: Key('seccion-${widget.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: _alternar,
            child: Container(
              decoration: AppTheme.panel(
                gradient: LinearGradient(colors: [
                  c.withValues(alpha: _abierta ? 0.20 : 0.12),
                  AppColors.card,
                ], stops: const [0, 0.65]),
                border: c.withValues(alpha: _abierta ? 0.55 : 0.30),
              ),
              padding: const EdgeInsets.fromLTRB(12, 11, 10, 11),
              child: Row(children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: ShapeDecoration(
                    color: c.withValues(alpha: 0.16),
                    shape: CorteBorder(cut: AppCut.small, side: BorderSide(color: c.withValues(alpha: 0.5))),
                  ),
                  child: Icon(widget.icono, color: c, size: 19),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tx(widget.titulo.toUpperCase(),
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 17)),
                    const SizedBox(height: 1),
                    Tx(widget.resumen,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(size: 11.5, color: AppColors.silver)),
                  ]),
                ),
                if (widget.cifra != null) ...[
                  const SizedBox(width: 8),
                  Tx(widget.cifra!, style: AppTheme.stat(size: 17, color: c)),
                ],
                const SizedBox(width: 4),
                AnimatedRotation(
                  turns: _abierta ? 0.5 : 0,
                  duration: d,
                  child: const Icon(Icons.expand_more, color: AppColors.muted),
                ),
              ]),
            ),
          ),
        ),
        AnimatedSize(
          duration: d,
          curve: AppMotion.enter,
          alignment: Alignment.topCenter,
          child: _abierta
              ? Padding(
                  padding: const EdgeInsets.only(top: AppSpace.sm),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: widget.children),
                )
              : const SizedBox(width: double.infinity),
        ),
      ]),
    );
  }
}

/// Una pestaña de la barra de abajo: la activa, rellena y con su línea de oro.
class CeldaNav extends StatelessWidget {
  final IconData icono;
  final String texto;
  final bool activa;
  final VoidCallback onTap;

  /// Algo pendiente.
  final bool punto;

  const CeldaNav({
    super.key,
    required this.icono,
    required this.texto,
    required this.activa,
    required this.onTap,
    this.punto = false,
  });

  @override
  Widget build(BuildContext context) {
    final skin = AppTheme.skin;
    final Color tinta = activa ? skin.onPrimary : AppColors.muted;
    return Semantics(
      button: true,
      selected: activa,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.of(context, AppMotion.quick),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: activa
                  ? [skin.primary, Color.alphaBlend(Colors.black.withValues(alpha: 0.24), skin.primary)]
                  : [skin.primary.withValues(alpha: 0), skin.primary.withValues(alpha: 0)],
            ),
            border: Border(top: BorderSide(color: activa ? AppColors.gold : Colors.transparent, width: 3)),
          ),
          alignment: Alignment.center,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Stack(clipBehavior: Clip.none, children: [
              Icon(icono, size: 20, color: tinta),
              if (punto && !activa)
                Positioned(
                  right: -3,
                  top: -2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
                  ),
                ),
            ]),
            const SizedBox(height: 4),
            Tx(texto.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.clip,
                softWrap: false,
                style: AppTheme.display(
                    size: 10.5, spacing: 0.6, weight: activa ? FontWeight.w700 : FontWeight.w500, color: tinta)),
          ]),
        ),
      ),
    );
  }
}

/// El rótulo inclinado de la barra superior: tu promotora o tu oficio.
class RotuloInclinado extends StatelessWidget {
  final Widget child;
  const RotuloInclinado({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Transform(
        transform: Matrix4.skewX(-0.2),
        alignment: Alignment.center,
        child: Container(
          padding: const EdgeInsets.fromLTRB(7, 4, 8, 4),
          decoration: BoxDecoration(
            gradient: AppTheme.relieve(AppTheme.skin.primary, 28, canto: 2),
            border: const Border(left: BorderSide(color: AppColors.gold, width: 3)),
          ),
          child: Transform(transform: Matrix4.skewX(0.2), alignment: Alignment.center, child: child),
        ),
      );
}
