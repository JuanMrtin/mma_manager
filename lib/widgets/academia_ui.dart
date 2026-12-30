// Las piezas de tu gimnasio propio: lo que da tenerlo, cuánto te falta para
// montarlo y cada cosa que se contrata o se instala.
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/marca.dart';
import 'tx.dart';

/// El emblema en octógono: de oro lo que ya es tuyo, hundido lo que no.
class EmblemaDeAcademia extends StatelessWidget {
  final IconData icono;
  final double lado;
  final bool deOro;

  const EmblemaDeAcademia(this.icono, {super.key, this.lado = 40, this.deOro = false});

  @override
  Widget build(BuildContext context) => Container(
        width: lado,
        height: lado,
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          gradient: deOro ? Marca.metal : null,
          color: deOro ? null : Marca.tinta,
          shape: OctagonBorder(
              cut: lado * 0.3,
              side: BorderSide(color: deOro ? Marca.tinta : AppColors.gold.withValues(alpha: 0.5), width: 1.4)),
        ),
        child: Icon(icono, color: deOro ? Marca.tinta : AppColors.gold, size: lado * 0.5),
      );
}

/// Una de las cosas que te da: emblema, título y en qué se nota.
class VentajaDeAcademia extends StatelessWidget {
  final IconData icono;
  final String titulo, detalle;

  const VentajaDeAcademia({super.key, required this.icono, required this.titulo, required this.detalle});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          EmblemaDeAcademia(icono),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(titulo, style: AppTheme.display(size: 15.5, color: AppColors.text)),
              const SizedBox(height: 2),
              Tx(detalle, style: AppTheme.body(size: 13, color: AppColors.silver, height: 1.4)),
            ]),
          ),
        ]),
      );
}

/// Cuánto llevas ahorrado de lo que cuesta, con su barra.
class BarraDeAhorro extends StatelessWidget {
  final int llevas, cuesta;
  final String textoLlevas, textoCuesta, pie;

  const BarraDeAhorro({
    super.key,
    required this.llevas,
    required this.cuesta,
    required this.textoLlevas,
    required this.textoCuesta,
    required this.pie,
  });

  @override
  Widget build(BuildContext context) {
    final bool llega = llevas >= cuesta;
    final double parte = cuesta <= 0 ? 1 : (llevas / cuesta).clamp(0.0, 1.0);
    final Color color = llega ? AppColors.success : AppColors.gold;
    Widget cifra(String rotulo, String valor, Color c, CrossAxisAlignment lado) => Column(crossAxisAlignment: lado, children: [
          Tx(rotulo.toUpperCase(), style: AppTheme.label(size: 10)),
          Tx(valor, maxLines: 1, style: AppTheme.stat(size: 22, color: c)),
        ]);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: cifra('Tienes', textoLlevas, llega ? AppColors.success : AppColors.text, CrossAxisAlignment.start)),
        Expanded(child: cifra('Cuesta', textoCuesta, AppColors.gold, CrossAxisAlignment.end)),
      ]),
      const SizedBox(height: 6),
      Container(
        height: 14,
        alignment: Alignment.centerLeft,
        decoration: ShapeDecoration(color: AppColors.surface, shape: const CintaBorder(caida: 5)),
        child: FractionallySizedBox(
          widthFactor: parte,
          heightFactor: 1,
          child: DecoratedBox(decoration: ShapeDecoration(color: color, shape: const CintaBorder(caida: 5))),
        ),
      ),
      const SizedBox(height: 6),
      Tx(pie, style: AppTheme.body(size: 12.5, color: llega ? AppColors.success : AppColors.silver)),
    ]);
  }
}

/// La ficha de algo que se contrata o se instala: emblema, nombre, lo que hace,
/// lo que cuesta y su botón.
class FichaDeAcademia extends StatelessWidget {
  final IconData icono;
  final String titulo, detalle;

  /// Debajo del nombre (el puesto y las estrellas de un técnico).
  final Widget? junto;
  final String precio;
  final String? notaDelPrecio;

  /// Ya es tuyo: con el emblema de oro.
  final bool tuyo;

  /// Si no llega el dinero, el precio va en rojo.
  final bool llega;
  final Widget? boton;

  const FichaDeAcademia({
    super.key,
    required this.icono,
    required this.titulo,
    required this.detalle,
    required this.precio,
    this.junto,
    this.notaDelPrecio,
    this.tuyo = false,
    this.llega = true,
    this.boton,
  });

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: ShapeDecoration(
          color: AppColors.surface,
          shape: CorteBorder(
              cut: 10, side: BorderSide(color: tuyo ? AppColors.gold.withValues(alpha: 0.6) : AppColors.borderStrong)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            EmblemaDeAcademia(icono, deOro: tuyo),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(titulo, style: AppTheme.display(size: 16, color: AppColors.text)),
                if (junto case final Widget w) ...[const SizedBox(height: 3), w],
              ]),
            ),
          ]),
          const SizedBox(height: 8),
          Tx(detalle, style: AppTheme.body(size: 13, color: AppColors.silver, height: 1.4)),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(precio, style: AppTheme.stat(size: 17, color: llega ? AppColors.gold : AppColors.danger)),
                if (notaDelPrecio case final String n) Tx(n, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
              ]),
            ),
            if (boton case final Widget b) SizedBox(width: 134, child: b),
          ]),
        ]),
      );
}
