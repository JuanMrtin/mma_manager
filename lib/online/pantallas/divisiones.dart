/// La escalera de divisiones y la tabla de la tuya.
library;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/kit.dart';
import '../../widgets/tx.dart';
import '../red.dart';
import '../reglas_online.dart';
import 'comun.dart';

class DivisionesOnline extends StatefulWidget {
  const DivisionesOnline({super.key, required this.servicio, required this.estado});

  final ServicioOnline servicio;
  final EstadoOnline estado;

  @override
  State<DivisionesOnline> createState() => _DivisionesOnlineState();
}

class _DivisionesOnlineState extends State<DivisionesOnline> {
  late final Future<List<FilaClasificacion>> _filas = widget.servicio.clasificacion();

  @override
  Widget build(BuildContext context) {
    final int mia = widget.estado.division;
    return ListView(
      padding: const EdgeInsets.all(AppSpace.lg),
      children: [
        PanelCard(etiqueta: 'Divisiones', icono: Icons.stairs, children: [
          for (int d = kNombreDeDivision.length; d >= 1; d--)
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              color: d == mia ? AppColors.gold.withValues(alpha: 0.16) : AppColors.surface,
              child: Row(children: [
                Icon(d == mia ? Icons.arrow_right : Icons.remove, size: 18, color: AppColors.gold),
                const SizedBox(width: 6),
                Expanded(child: Tx(kNombreDeDivision[d - 1], style: AppTheme.body(size: 15))),
                Tx('Tope ${kTopeDeDivision[d - 1]}', style: AppTheme.label(size: 11)),
              ]),
            ),
          Tx('Al acabar la temporada bajas una división.',
              style: AppTheme.body(size: 13, color: AppColors.muted)),
        ]),
        PanelCard(etiqueta: 'Clasificación', icono: Icons.leaderboard, children: [
          FutureBuilder<List<FilaClasificacion>>(
            future: _filas,
            builder: (context, s) {
              if (s.hasError) return Tx(textoDelError(s.error!), style: AppTheme.body(size: 14));
              final List<FilaClasificacion> filas = s.data ?? const [];
              return Column(children: [
                for (int i = 0; i < filas.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(children: [
                      SizedBox(width: 30, child: Text('${i + 1}', style: AppTheme.stat(size: 17))),
                      Expanded(
                        // El nombre lo escribe cada jugador: no se traduce.
                        child: Text(filas[i].nombre,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.body(size: 14, color: filas[i].yo ? AppColors.gold : AppColors.text)),
                      ),
                      Text('${filas[i].victorias}-${filas[i].derrotas}', style: AppTheme.body(size: 13)),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 34,
                        child: Text('${filas[i].puntos}', textAlign: TextAlign.end, style: AppTheme.stat(size: 17)),
                      ),
                    ]),
                  ),
              ]);
            },
          ),
        ]),
      ],
    );
  }
}
