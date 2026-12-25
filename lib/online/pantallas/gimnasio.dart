/// El gimnasio del online: aquí no se entrena por días, se gastan los puntos de
/// entrenamiento que dan las peleas.
library;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/kit.dart';
import '../../widgets/tx.dart';
import '../red.dart';
import '../reglas_online.dart';
import 'comun.dart';

class GimnasioOnline extends StatefulWidget {
  const GimnasioOnline({super.key, required this.servicio, required this.estado, required this.alCambiar});

  final ServicioOnline servicio;
  final EstadoOnline estado;

  /// Algo ha cambiado: que la portada vuelva a leer.
  final Future<void> Function() alCambiar;

  @override
  State<GimnasioOnline> createState() => _GimnasioOnlineState();
}

class _GimnasioOnlineState extends State<GimnasioOnline> {
  bool _ocupado = false;

  Future<void> _hacer(Future<void> Function() accion) async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    try {
      await accion();
      await widget.alCambiar();
    } catch (error) {
      if (mounted) avisarError(context, error);
    }
    if (mounted) setState(() => _ocupado = false);
  }

  @override
  Widget build(BuildContext context) {
    final EstadoOnline e = widget.estado;
    final List<int> atributos = e.atributos;
    return ListView(
      padding: const EdgeInsets.all(AppSpace.lg),
      children: [
        PanelCard(etiqueta: 'Puntos de entrenamiento', icono: Icons.bolt, children: [
          Tx('${e.monedas}', style: AppTheme.stat(size: 34, color: AppColors.gold)),
          Tx('Los ganas peleando. La siguiente mejora cuesta ${e.coste}.', style: AppTheme.body(size: 13)),
          Tx(
            e.huecos > 0
                ? 'Te caben ${e.huecos} mejoras en esta división.'
                : 'Has llegado al tope de tu división. Sube para seguir mejorando.',
            style: AppTheme.body(size: 13, color: AppColors.muted),
          ),
        ]),
        PanelCard(etiqueta: 'Atributos', children: [
          for (int i = 0; i < atributos.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tx(kNombreDeAtributo[i], style: AppTheme.body(size: 13)),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                        value: atributos[i] / kTopeDeAtributo, minHeight: 6, color: AppColors.gold),
                  ]),
                ),
                const SizedBox(width: 12),
                Text('${atributos[i]}', style: AppTheme.stat(size: 18)),
                const SizedBox(width: 8),
                IconButton(
                  key: Key('mejorar_$i'),
                  icon: const Icon(Icons.add_box, size: 30),
                  color: AppColors.gold,
                  onPressed: !_ocupado && e.huecos > 0 && e.monedas >= e.coste && atributos[i] < kTopeDeAtributo
                      ? () => _hacer(() => widget.servicio.mejorar(i))
                      : null,
                ),
              ]),
            ),
        ]),
      ],
    );
  }
}
