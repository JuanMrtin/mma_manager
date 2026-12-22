// Las piezas del centro de prepelea: cómo llegas, qué dicen los expertos, las
// tarjetas de cada decisión y los datos de la noche. Solo pintan lo que les
// llega; las decisiones las toma la pantalla (lib/home/prepelea.dart).
import 'package:flutter/material.dart';

import '../llegada.dart';
import '../theme/app_theme.dart';
import 'anim.dart';
import 'kit.dart';
import 'tx.dart';

Color colorDeLlegada(Llegada l) => switch (l) {
      Llegada.fresco => AppColors.success,
      Llegada.aPunto => AppColors.chalk,
      Llegada.cargado => AppColors.warning,
      Llegada.pasado => AppColors.danger,
    };

/// La fatiga sobre las cuatro franjas de la llegada, con una marca donde estás.
class MedidorDeLlegada extends StatelessWidget {
  final double fatiga;

  const MedidorDeLlegada(this.fatiga, {super.key});

  // Los cortes de lib/llegada.dart, sobre 100.
  static const List<(double, double, Llegada)> _franjas = [
    (0, 15, Llegada.fresco),
    (15, 35, Llegada.aPunto),
    (35, 55, Llegada.cargado),
    (55, 100, Llegada.pasado),
  ];

  @override
  Widget build(BuildContext context) {
    final Llegada l = llegadaPorFatiga(fatiga);
    final double f = fatiga.clamp(0, 100) / 100;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx('LLEGARÍAS', style: AppTheme.label(size: 9.5)),
            const SizedBox(height: 2),
            Tx(nombreDeLlegada(l).toUpperCase(), style: AppTheme.display(size: 22, color: colorDeLlegada(l))),
          ]),
        ),
        Tx('${fatiga.round()}%', style: AppTheme.stat(size: 30, color: colorDeLlegada(l))),
        const SizedBox(width: 4),
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Tx('FATIGA', style: AppTheme.label(size: 8.5)),
        ),
      ]),
      const SizedBox(height: 10),
      LayoutBuilder(builder: (_, caja) {
        final double ancho = caja.maxWidth;
        return SizedBox(
          height: 18,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              top: 5,
              bottom: 5,
              child: Row(children: [
                for (final (desde, hasta, franja) in _franjas)
                  Expanded(
                    flex: (hasta - desde).round(),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      color: colorDeLlegada(franja).withValues(alpha: franja == l ? 0.95 : 0.28),
                    ),
                  ),
              ]),
            ),
            Positioned(
              left: (ancho * f - 2).clamp(0, ancho - 4),
              top: 0,
              bottom: 0,
              child: Container(
                width: 4,
                decoration: BoxDecoration(
                  color: AppColors.text,
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.6), blurRadius: 4)],
                ),
              ),
            ),
          ]),
        );
      }),
      const SizedBox(height: 4),
      Row(children: [
        for (final (desde, hasta, franja) in _franjas)
          Expanded(
            flex: (hasta - desde).round(),
            child: Tx(nombreDeLlegada(franja).toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTheme.label(size: 7.5, color: franja == l ? colorDeLlegada(franja) : AppColors.faint)),
          ),
      ]),
      const SizedBox(height: 8),
      Tx(consejoDeLlegada(l), style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.35)),
    ]);
  }
}

/// Los votos de los expertos: un bloque por cada uno, de tu color o del suyo.
class VotoDeExpertos extends StatelessWidget {
  final int conmigo;
  final int total;
  final Color mio;
  final Color suyo;

  const VotoDeExpertos({super.key, required this.conmigo, required this.total, required this.mio, required this.suyo});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Tx('$conmigo', style: AppTheme.stat(size: 26, color: mio)),
        const Spacer(),
        Tx('${total - conmigo}', style: AppTheme.stat(size: 26, color: suyo)),
      ]),
      const SizedBox(height: 4),
      Row(children: [
        for (int i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 3),
          Expanded(
            child: Container(
              height: 12,
              decoration: BoxDecoration(
                color: i < conmigo ? mio : suyo,
                boxShadow: [BoxShadow(color: (i < conmigo ? mio : suyo).withValues(alpha: 0.3), blurRadius: 5)],
              ),
            ),
          ),
        ],
      ]),
    ]);
  }
}

/// Una decisión de la preparación: su icono en el octógono, lo que es y cómo
/// está. Tocarla la abre.
class TarjetaDePrepelea extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String estado;
  final String? detalle;
  final Color color;
  final VoidCallback? onTap;

  const TarjetaDePrepelea({
    super.key,
    required this.icono,
    required this.titulo,
    required this.estado,
    this.detalle,
    this.color = AppColors.chalk,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: Pressable(
        scale: 0.985,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
          decoration: ShapeDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [color.withValues(alpha: 0.12), AppColors.card],
              stops: const [0, 0.55],
            ),
            shape: CorteBorder(cut: AppCut.card, side: BorderSide(color: color.withValues(alpha: 0.45))),
          ),
          child: Row(children: [
            Container(
              width: 42,
              height: 42,
              decoration: ShapeDecoration(
                color: color.withValues(alpha: 0.16),
                shape: OctagonBorder(side: BorderSide(color: color.withValues(alpha: 0.7), width: 1.4)),
              ),
              child: Icon(icono, size: 21, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(titulo.toUpperCase(), maxLines: 1, style: AppTheme.label(size: 9.5)),
                const SizedBox(height: 2),
                Tx(estado, maxLines: 2, style: AppTheme.display(size: 15, color: color)),
                if (detalle != null) ...[
                  const SizedBox(height: 3),
                  Tx(detalle!, style: AppTheme.body(size: 12, color: AppColors.muted, height: 1.3)),
                ],
              ]),
            ),
            if (onTap != null) const Icon(Icons.chevron_right, size: 22, color: AppColors.muted),
          ]),
        ),
      ),
    );
  }
}

/// Un dato de la noche, con su icono: la ciudad, la hora, el público...
class DatoDeLaNoche extends StatelessWidget {
  final IconData icono;
  final String valor;
  final String etiqueta;
  final Color color;

  const DatoDeLaNoche({
    super.key,
    required this.icono,
    required this.valor,
    required this.etiqueta,
    this.color = AppColors.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: ShapeDecoration(
        color: AppColors.card,
        shape: CorteBorder(cut: AppCut.small, side: const BorderSide(color: AppColors.border)),
      ),
      child: Row(children: [
        Icon(icono, size: 20, color: color == AppColors.text ? AppColors.muted : color),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(valor, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 14, color: color)),
            Tx(etiqueta, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.label(size: 8.5)),
          ]),
        ),
      ]),
    );
  }
}

/// Lo que ya habéis vivido: en qué punto estáis y cada cosa con su fecha, de la
/// última a la primera.
class VuestraHistoria extends StatelessWidget {
  final String resumen;
  final List<(String, String)> lineas;

  /// Las que no caben.
  final int deMas;

  const VuestraHistoria({super.key, required this.resumen, required this.lineas, this.deMas = 0});

  @override
  Widget build(BuildContext context) {
    return OctaCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Icon(Icons.history, size: 18, color: AppColors.gold),
          const SizedBox(width: 8),
          Expanded(child: Tx(resumen.toUpperCase(), style: AppTheme.display(size: 17, color: AppColors.gold))),
        ]),
        const SizedBox(height: 6),
        for (int i = 0; i < lineas.length; i++) ...[
          if (i > 0) const Divider(height: 1, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 62, child: Tx(lineas[i].$1, style: AppTheme.label(size: 10.5, color: AppColors.muted))),
              Expanded(child: Tx(lineas[i].$2, style: AppTheme.body(size: 13, color: AppColors.text, height: 1.3))),
            ]),
          ),
        ],
        if (deMas > 0) Tx(deMas == 1 ? 'Y una cosa más' : 'Y $deMas cosas más', style: AppTheme.body(size: 11.5, color: AppColors.muted)),
      ]),
    );
  }
}
