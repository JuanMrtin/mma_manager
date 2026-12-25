/// El gimnasio del online: aquí no se entrena por días, se gastan los puntos de
/// entrenamiento que dan las peleas.
library;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/glow_bar.dart';
import '../../widgets/imagenes_apps.dart';
import '../../widgets/kit.dart';
import '../../widgets/tx.dart';
import '../red.dart';
import '../reglas_online.dart';
import 'comun.dart';
import 'piezas.dart';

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
        Escenario(
          foto: Escena.entreno,
          alto: 190,
          hijos: [
            Positioned(right: -6, bottom: 0, child: Figura(e.nombre, color: AppTheme.skin.ink, alto: 184)),
            Positioned(
              left: 14,
              right: 130,
              bottom: 12,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Icon(Icons.bolt, size: 40, color: AppColors.gold),
                  Text('${e.monedas}', style: AppTheme.stat(size: 44, color: AppColors.gold)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Tx('Puntos de entrenamiento', style: AppTheme.body(size: 13, color: AppColors.silver)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        PanelCard(
          etiqueta: 'Siguiente mejora',
          icono: Icons.trending_up,
          children: [
            GlowBar(value: e.monedas / e.coste, color: AppColors.gold, height: 12),
            const SizedBox(height: 6),
            Tx('Los ganas peleando. La siguiente mejora cuesta ${e.coste}.', style: AppTheme.body(size: 13)),
            Tx(
              e.huecos > 0
                  ? 'Mejoras desbloqueadas sin usar: ${e.huecos}.'
                  : e.marca < kMarcas
                  ? 'La próxima mejora se desbloquea al llegar a ${puntosDeLaMarca(e.division, e.marca + 1)} puntos.'
                  : 'Has llegado al tope de tu división. Sube para seguir mejorando.',
              style: AppTheme.body(size: 13, color: AppColors.muted),
            ),
          ],
        ),
        PanelCard(
          etiqueta: 'Atributos',
          children: [
            for (int i = 0; i < atributos.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Icon(kIconoDeAtributo[i], size: 22, color: AppTheme.skin.ink),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Tx(kNombreDeAtributo[i], style: AppTheme.body(size: 13)),
                          const SizedBox(height: 5),
                          GlowBar(value: atributos[i] / kTopeDeAtributo, color: AppTheme.skin.ink, height: 9),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(width: 26, child: Text('${atributos[i]}', style: AppTheme.stat(size: 19))),
                    const SizedBox(width: 8),
                    BotonDePaso(
                      key: Key('mejorar_$i'),
                      icono: Icons.add,
                      ayuda: 'Mejorar',
                      lado: 40,
                      alPulsar: !_ocupado && e.huecos > 0 && e.monedas >= e.coste && atributos[i] < kTopeDeAtributo
                          ? () => _hacer(() => widget.servicio.mejorar(i))
                          : null,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
