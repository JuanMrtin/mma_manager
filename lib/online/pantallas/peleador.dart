/// Tu ficha: quién es, en qué es bueno, su estilo y su récord.
library;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/kit.dart';
import '../../widgets/tx.dart';
import '../red.dart';
import '../reglas_online.dart';
import 'comunidad.dart';
import 'comun.dart';
import 'juego.dart';
import 'piezas.dart';

class PeleadorOnline extends StatelessWidget {
  const PeleadorOnline({super.key, required this.servicio, required this.estado, required this.alCambiar});

  final ServicioOnline servicio;
  final EstadoOnline estado;
  final Future<void> Function() alCambiar;

  Future<void> _cambiarEstilo(BuildContext context, EstiloOnline nuevo) async {
    final bool si = await preguntar(
      context,
      'Cambiar de estilo',
      'Solo se puede una vez por temporada.',
      si: 'Cambiar',
    );
    if (!si) return;
    try {
      await servicio.cambiarEstilo(nuevo);
      await alCambiar();
    } catch (e) {
      if (context.mounted) avisarError(context, e);
    }
  }

  Future<void> _borrar(BuildContext context) async {
    final bool si = await preguntar(
      context,
      'Borrar mi cuenta online',
      'Se borran tu peleador, sus peleas y sus puntos. No se puede deshacer.',
      si: 'Borrar',
      peligro: true,
    );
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
    return ListView(
      padding: const EdgeInsets.all(AppSpace.lg),
      children: [
        // Solo si le has dado tu toque: si no, repetiría la ficha.
        if (e.apodo.isNotEmpty || e.entrada != 0 || e.titulo != 'novato')
          Presentacion(nombre: e.nombre, apodo: e.apodo, titulo: e.titulo, entrada: e.entrada, calzon: e.calzon),
        FichaTarjeta(estado: e),
        const SizedBox(height: 12),
        FilaLinea(
          key: const Key('tuEstilo'),
          titulo: 'Tu estilo',
          detalle: 'Apodo, pantalón, entrada y título.',
          icono: Icons.brush,
          onTap: () async {
            await Navigator.push<void>(
              context,
              MaterialPageRoute<void>(
                builder: (_) => PersonalizarOnline(servicio: servicio, estado: e),
              ),
            );
            await alCambiar();
          },
        ),
        FilaLinea(
          key: const Key('salon'),
          titulo: 'Salón de campeones',
          detalle: 'Los mejores de cada temporada.',
          icono: Icons.emoji_events,
          color: AppColors.gold,
          onTap: () =>
              Navigator.push<void>(context, MaterialPageRoute<void>(builder: (_) => SalonOnline(servicio: servicio))),
        ),
        const SizedBox(height: 4),
        FilaRecord(victorias: e.victorias, derrotas: e.derrotas, empates: e.empates),
        const SizedBox(height: 12),
        HistorialOnline(peleas: e.ultimas),
        if (e.coronas > 0)
          PanelCard(
            etiqueta: 'Coronas de Leyenda',
            icono: Icons.workspace_premium,
            children: [Text('${e.coronas}', style: AppTheme.stat(size: 30, color: AppColors.gold))],
          ),
        PanelCard(
          etiqueta: 'Estilo',
          children: [
            AjustesDeEstilo(e.estilo),
            const SizedBox(height: 10),
            Tx(
              e.puedeCambiarEstilo
                  ? 'Solo se puede una vez por temporada.'
                  : 'Ya has cambiado de estilo esta temporada.',
              style: AppTheme.body(size: 13, color: AppColors.muted),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in EstiloOnline.values)
                  ChipCinta(
                    nombreDelEstilo(s),
                    elegida: s == e.estilo,
                    onTap: e.puedeCambiarEstilo && s != e.estilo ? () => _cambiarEstilo(context, s) : null,
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        GhostButton(label: 'Borrar mi cuenta online', color: AppColors.muted, onPressed: () => _borrar(context)),
      ],
    );
  }
}
