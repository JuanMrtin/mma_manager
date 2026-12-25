/// Los treinta primeros de tu división.
library;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/tx.dart';
import '../red.dart';
import 'comun.dart';

class ClasificacionOnline extends StatefulWidget {
  const ClasificacionOnline({super.key, required this.servicio, required this.division});

  final ServicioOnline servicio;
  final int division;

  @override
  State<ClasificacionOnline> createState() => _ClasificacionOnlineState();
}

class _ClasificacionOnlineState extends State<ClasificacionOnline> {
  late final Future<List<FilaClasificacion>> _filas = widget.servicio.clasificacion();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<FilaClasificacion>>(
      future: _filas,
      builder: (context, s) {
        final List<FilaClasificacion> filas = s.data ?? const [];
        return MarcoOnline(
          titulo: kNombreDeDivision[widget.division - 1],
          hijos: [
            if (s.hasError)
              Tx(textoDelError(s.error!), style: AppTheme.body(size: 14))
            else if (!s.hasData)
              const Center(child: CircularProgressIndicator())
            else
              for (int i = 0; i < filas.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(children: [
                    SizedBox(width: 34, child: Text('${i + 1}', style: AppTheme.stat(size: 18))),
                    Expanded(
                      // El nombre lo escribe cada jugador: no se traduce.
                      child: Text(filas[i].nombre,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.body(size: 15, color: filas[i].yo ? AppColors.gold : AppColors.text)),
                    ),
                    Text('${filas[i].victorias}-${filas[i].derrotas}', style: AppTheme.body(size: 13)),
                    const SizedBox(width: 14),
                    SizedBox(
                      width: 34,
                      child: Text('${filas[i].puntos}', textAlign: TextAlign.end, style: AppTheme.stat(size: 18)),
                    ),
                  ]),
                ),
          ],
        );
      },
    );
  }
}
