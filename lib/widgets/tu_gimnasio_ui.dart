// El atractivo de tu gimnasio propio (lib/tu_gimnasio.dart): de qué sale, lo
// que te da y lo siguiente que se gana.
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/marca.dart';
import '../traduccion/traducir.dart';
import '../tu_gimnasio.dart';
import 'tx.dart';

class PanelDeAtractivo extends StatelessWidget {
  final ({int nivel, int instalaciones, int tecnicos}) local;
  final ({int nivel, int liga, int ranking, int record}) tuyos;
  final TironDelGimnasio tiron;
  final int companeros;
  final Color tuColor;

  const PanelDeAtractivo({
    super.key,
    required this.local,
    required this.tuyos,
    required this.tiron,
    required this.companeros,
    required this.tuColor,
  });

  @override
  Widget build(BuildContext context) {
    final int at = tiron.atractivo;
    // Las siete partes, con su tope: el local en oro, lo tuyo en tu color.
    final List<(String, int, int, Color)> partes = [
      ('Nivel del local', local.nivel, 36, AppColors.gold),
      ('Instalaciones', local.instalaciones, 20, Color.lerp(AppColors.gold, Colors.white, 0.25)!),
      ('Técnicos', local.tecnicos, 14, Color.lerp(AppColors.gold, Colors.black, 0.25)!),
      ('Tu nivel', tuyos.nivel, 12, tuColor),
      ('Tu liga', tuyos.liga, 8, Color.lerp(tuColor, Colors.white, 0.25)!),
      ('Tu ranking', tuyos.ranking, 6, Color.lerp(tuColor, Colors.black, 0.2)!),
      ('Tu récord', tuyos.record, 4, Color.lerp(tuColor, Colors.white, 0.45)!),
    ];
    final (int, String)? siguiente = kUmbralesDelGimnasio.where((u) => u.$1 > at).firstOrNull;
    final List<Widget> tejas = [
      _teja(context, '$companeros/${tiron.plazas}', 'GENTE', Icons.groups, AppColors.text),
      _teja(context, '${tiron.minimo.round()}-${tiron.maximo.round()}', 'SU NIVEL', Icons.trending_up, AppColors.text),
      _teja(context, '', 'SPARRING', Icons.sports_mma, AppColors.gold, estrellas: tiron.techoDeSparring),
      _teja(context, switch (tiron.alcance) {
        AlcanceDelGimnasio.pais => traducir('País'),
        AlcanceDelGimnasio.liga => traducir('Tu liga'),
        AlcanceDelGimnasio.mundo => traducir('Mundo'),
      }, 'DE DÓNDE', Icons.public, AppColors.text),
    ];
    return Container(
      key: const Key('atractivoDelGimnasio'),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: AppTheme.panel(color: AppColors.card, border: AppColors.gold.withValues(alpha: 0.35)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx('QUIÉN QUIERE ENTRENAR AQUÍ', style: AppTheme.label(size: 9.5, color: AppColors.gold)),
              const SizedBox(height: 2),
              Tx(nombreDelAlcance(tiron.alcance), style: AppTheme.display(size: 15)),
            ]),
          ),
          Tx('$at', style: AppTheme.stat(size: 30, color: AppColors.gold)),
          Padding(
            padding: const EdgeInsets.only(bottom: 5, left: 2),
            child: Tx('/100', style: AppTheme.body(size: 11, color: AppColors.muted)),
          ),
        ]),
        const SizedBox(height: 10),
        // La barra por partes: lo que pone el local y lo que pones tú.
        SizedBox(
          height: 12,
          child: Row(children: [
            for (final (_, v, _, c) in partes)
              if (v > 0)
                Expanded(
                  flex: v,
                  child: Container(
                    margin: const EdgeInsets.only(right: 1.5),
                    decoration: BoxDecoration(color: c, boxShadow: [BoxShadow(color: c.withValues(alpha: 0.35), blurRadius: 5)]),
                  ),
                ),
            if (at < 100)
              Expanded(flex: 100 - at, child: Container(color: AppColors.border)),
          ]),
        ),
        const SizedBox(height: 10),
        for (int i = 0; i < partes.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(children: [
              Expanded(child: _parte(partes[i])),
              const SizedBox(width: 10),
              Expanded(child: i + 1 < partes.length ? _parte(partes[i + 1]) : const SizedBox.shrink()),
            ]),
          ),
        const SizedBox(height: 8),
        Row(children: [
          for (int i = 0; i < tejas.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(child: tejas[i]),
          ],
        ]),
        const SizedBox(height: 10),
        Tx('Cuanto mejor es tu gimnasio y más nombre tienes, mejores peleadores quieren entrenar contigo: '
            'son tus sparrings, gratis, y cuanto mejores, más mejoras en cada sesión.',
            style: AppTheme.body(size: 11.5, color: AppColors.muted, height: 1.35)),
        if (siguiente != null) ...[
          const SizedBox(height: 8),
          Row(children: [
            const Icon(Icons.flag, size: 15, color: AppColors.gold),
            const SizedBox(width: 8),
            Expanded(
              child: Tx('A ${siguiente.$1}: ${traducir(siguiente.$2).toLowerCase()} (te faltan ${siguiente.$1 - at}).',
                  style: AppTheme.body(size: 12, color: AppColors.gold)),
            ),
          ]),
        ],
      ]),
    );
  }

  Widget _parte((String, int, int, Color) p) {
    final (nombre, v, tope, c) = p;
    return Row(children: [
      Container(width: 8, height: 8, color: c),
      const SizedBox(width: 6),
      Expanded(
        child: Tx(nombre, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 11.5, color: AppColors.silver)),
      ),
      Tx('$v', style: AppTheme.stat(size: 12.5, color: v >= tope ? c : AppColors.text)),
      Tx('/$tope', style: AppTheme.body(size: 10, color: AppColors.muted)),
    ]);
  }

  Widget _teja(BuildContext context, String valor, String etiqueta, IconData icono, Color color, {int estrellas = 0}) =>
      Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: AppTheme.panel(color: AppColors.surface, cut: AppCut.chip),
        child: Column(children: [
          Icon(icono, size: 15, color: AppColors.muted),
          const SizedBox(height: 3),
          if (estrellas > 0)
            SizedBox(
              height: 19,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Semantics(
                  label: '$estrellas/5',
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    for (int i = 0; i < 5; i++)
                      Icon(i < estrellas ? Icons.star : Icons.star_border,
                          size: 14, color: i < estrellas ? color : AppColors.border),
                  ]),
                ),
              ),
            )
          else
            SizedBox(
              height: 19,
              child: FittedBox(fit: BoxFit.scaleDown, child: Tx(valor, maxLines: 1, style: AppTheme.stat(size: 14, color: color))),
            ),
          const SizedBox(height: 1),
          Tx(etiqueta, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.label(size: 7.5)),
        ]),
      );
}

/// Uno de los que entrenan contigo: su nivel en el octógono, su récord y
/// liga, y las estrellas de su sparring.
class FilaDeCompanero extends StatelessWidget {
  final String nombre;
  final String linea;
  final int nivel;
  final int estrellas;
  final bool campeon;
  final String? etiqueta;
  final Widget? accion;

  const FilaDeCompanero({
    super.key,
    required this.nombre,
    required this.linea,
    required this.nivel,
    required this.estrellas,
    this.campeon = false,
    this.etiqueta,
    this.accion,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = estrellas >= 5
        ? AppColors.gold
        : (estrellas >= 3 ? AppColors.silver : AppColors.muted);
    return Container(
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.fromLTRB(8, 8, 10, 8),
      decoration: AppTheme.panel(color: AppColors.card, cut: AppCut.chip),
      child: Row(children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: Marca.tinta,
            shape: OctagonBorder(cut: 12, side: BorderSide(color: color.withValues(alpha: 0.7), width: 1.4)),
          ),
          child: Tx('$nivel', style: AppTheme.stat(size: 16, color: color)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(nombre,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
            Tx(linea,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 11.5, color: campeon ? AppColors.gold : AppColors.muted)),
            if (etiqueta != null) Tx(etiqueta!, style: AppTheme.label(size: 8.5, color: AppColors.gold)),
          ]),
        ),
        const SizedBox(width: 8),
        if (accion != null)
          accion!
        else
          Semantics(
            label: '$estrellas/5',
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              for (int i = 0; i < 5; i++)
                Icon(i < estrellas ? Icons.star : Icons.star_border,
                    size: 13, color: i < estrellas ? AppColors.gold : AppColors.border),
            ]),
          ),
      ]),
    );
  }
}
