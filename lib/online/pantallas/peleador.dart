/// Tu ficha: quién es, en qué es bueno, su estilo y su récord.
library;

import 'package:flutter/material.dart';

import '../../aspecto.dart';
import '../../theme/app_theme.dart';
import '../../widgets/kit.dart';
import '../../widgets/mma_fighter_card.dart';
import '../../widgets/tx.dart';
import '../dibujo/escena.dart' show FiguraDeLuchador;
import '../red.dart';
import '../reglas_online.dart';
import 'comun.dart';

/// El aspecto sale del nombre: siempre el mismo para el mismo peleador.
AspectoElegido aspectoDe(String nombre) {
  final int n = nombre.codeUnits.fold(7, (s, c) => (s * 31 + c) & 0xffff);
  return AspectoElegido(piel: n % 3, pelo: (n >> 3) % 3, peinado: (n >> 5) % 3, barba: (n >> 7) % 3);
}

/// Los nombres cortos del radar, en el orden de los atributos.
const List<String> _cortos = ['GOL', 'LUC', 'SUM', 'DEF', 'PEG', 'CAR', 'MAN', 'INT'];

class PeleadorOnline extends StatelessWidget {
  const PeleadorOnline({super.key, required this.servicio, required this.estado, required this.alCambiar});

  final ServicioOnline servicio;
  final EstadoOnline estado;
  final Future<void> Function() alCambiar;

  Future<void> _cambiarEstilo(BuildContext context, EstiloOnline nuevo) async {
    final bool si =
        await preguntar(context, 'Cambiar de estilo', 'Solo se puede una vez por temporada.', si: 'Cambiar');
    if (!si) return;
    try {
      await servicio.cambiarEstilo(nuevo);
      await alCambiar();
    } catch (e) {
      if (context.mounted) avisarError(context, e);
    }
  }

  Future<void> _borrar(BuildContext context) async {
    final bool si = await preguntar(context, 'Borrar mi cuenta online',
        'Se borran tu peleador, sus peleas y sus puntos. No se puede deshacer.', si: 'Borrar', peligro: true);
    if (!si) return;
    try {
      await servicio.borrarCuenta();
      await alCambiar();
    } catch (e) {
      if (context.mounted) avisarError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final EstadoOnline e = estado;
    final List<int> atributos = e.atributos;
    return ListView(
      padding: const EdgeInsets.all(AppSpace.lg),
      children: [
        Text(e.nombre, textAlign: TextAlign.center, style: AppTheme.display(size: 28)),
        SizedBox(
          height: 180,
          child: Center(child: FiguraDeLuchador(aspecto: aspectoDe(e.nombre), esquina: AppColors.cornerRed, alto: 180)),
        ),
        PanelCard(etiqueta: 'Atributos', children: [
          SizedBox(
            height: 230,
            child: MmaRadarChartWidget(
              accentColor: AppColors.gold,
              stats: {for (int i = 0; i < atributos.length; i++) _cortos[i]: atributos[i].toDouble()},
            ),
          ),
        ]),
        PanelCard(etiqueta: 'Récord', children: [
          Tx('${e.victorias} victorias · ${e.derrotas} derrotas · ${e.empates} empates',
              style: AppTheme.body(size: 14)),
        ]),
        PanelCard(etiqueta: 'Estilo', children: [
          Tx(
            e.puedeCambiarEstilo ? 'Solo se puede una vez por temporada.' : 'Ya has cambiado de estilo esta temporada.',
            style: AppTheme.body(size: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final s in EstiloOnline.values)
              ChipCinta(nombreDelEstilo(s),
                  elegida: s == e.estilo,
                  onTap: e.puedeCambiarEstilo && s != e.estilo ? () => _cambiarEstilo(context, s) : null),
          ]),
        ]),
        const SizedBox(height: 16),
        GhostButton(label: 'Borrar mi cuenta online', color: AppColors.muted, onPressed: () => _borrar(context)),
      ],
    );
  }
}
