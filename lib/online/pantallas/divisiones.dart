/// La escalera de divisiones y la tabla de la tuya.
library;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/glow_bar.dart';
import '../../widgets/kit.dart';
import '../../widgets/tx.dart';
import '../aspecto_online.dart';
import '../red.dart';
import '../reglas_online.dart';
import 'comun.dart';
import 'piezas.dart';

class DivisionesOnline extends StatefulWidget {
  const DivisionesOnline({super.key, required this.servicio, required this.estado});

  final ServicioOnline servicio;
  final EstadoOnline estado;

  @override
  State<DivisionesOnline> createState() => _DivisionesOnlineState();
}

class _DivisionesOnlineState extends State<DivisionesOnline> {
  late final Future<List<FilaClasificacion>> _filas = widget.servicio.clasificacion();

  Widget _peldano(int d, int mia) {
    final bool aqui = d == mia, cerrada = d > mia;
    final Color color = kColorDeDivision[d - 1].$1;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: aqui ? color.withValues(alpha: 0.18) : AppColors.surface,
        border: Border.all(color: aqui ? color : AppColors.border, width: aqui ? 2 : 1),
      ),
      child: Row(
        children: [
          EscudoDivision(d, lado: aqui ? 46 : 36, apagado: cerrada),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Tx(
                  kNombreDeDivision[d - 1].toUpperCase(),
                  style: AppTheme.display(size: aqui ? 19 : 16, color: cerrada ? AppColors.muted : Colors.white),
                ),
                Tx(
                  d <= kMetaDeDivision.length
                      ? 'Tope ${kTopeDeDivision[d - 1]} · ${kMetaDeDivision[d - 1]} puntos para subir'
                      : 'Tope ${kTopeDeDivision[d - 1]}',
                  style: AppTheme.label(size: 11, color: AppColors.muted),
                ),
                if (aqui && d <= kMetaDeDivision.length) ...[
                  const SizedBox(height: 6),
                  GlowBar(value: widget.estado.puntos / kMetaDeDivision[d - 1], color: color, height: 8),
                ],
              ],
            ),
          ),
          if (aqui)
            Container(
              foregroundDecoration: BoxDecoration(border: Border.all(color: color, width: 2)),
              color: AppColors.cardHigh,
              child: CaraOnline(retratoDe(widget.estado.nombre), lado: 52),
            )
          else
            Icon(cerrada ? Icons.lock : Icons.check_circle, size: 18, color: cerrada ? AppColors.faint : color),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int mia = widget.estado.division;
    return ListView(
      padding: const EdgeInsets.all(AppSpace.lg),
      children: [
        PanelCard(
          etiqueta: 'Divisiones',
          icono: Icons.stairs,
          children: [
            for (int d = kNombreDeDivision.length; d >= 1; d--) _peldano(d, mia),
            const SizedBox(height: 4),
            Tx(
              'Al llegar a la meta peleas por el ascenso: ganas y subes, pierdes y te quedas en el 70 %.',
              style: AppTheme.body(size: 13),
            ),
            Tx('En Leyenda, el 10 % mejor de cada temporada se lleva una corona.', style: AppTheme.body(size: 13)),
            Tx(
              'Al acabar la temporada solo se baja desde Mundial hacia arriba.',
              style: AppTheme.body(size: 13, color: AppColors.muted),
            ),
          ],
        ),
        PanelCard(
          etiqueta: 'Clasificación',
          icono: Icons.leaderboard,
          children: [
            FutureBuilder<List<FilaClasificacion>>(
              future: _filas,
              builder: (context, s) {
                if (s.hasError) return Tx(textoDelError(s.error!), style: AppTheme.body(size: 14));
                final List<FilaClasificacion> filas = s.data ?? const [];
                return Column(
                  children: [
                    for (int i = 0; i < filas.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 30,
                              child: Text(
                                '${i + 1}',
                                style: AppTheme.stat(
                                  size: i < 3 ? 22 : 17,
                                  color: i < 3 ? kColorDeDivision[const [4, 2, 1][i]].$1 : AppColors.silver,
                                ),
                              ),
                            ),
                            Expanded(
                              // El nombre lo escribe cada jugador: no se traduce.
                              child: Text(
                                filas[i].nombre,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.body(size: 14, color: filas[i].yo ? AppColors.gold : AppColors.text),
                              ),
                            ),
                            Text('${filas[i].victorias}-${filas[i].derrotas}', style: AppTheme.body(size: 13)),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 34,
                              child: Text(
                                '${filas[i].puntos}',
                                textAlign: TextAlign.end,
                                style: AppTheme.stat(size: 17),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}
