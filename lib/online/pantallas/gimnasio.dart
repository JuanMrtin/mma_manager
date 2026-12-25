/// El gimnasio del online: aquí no se entrena por días, se gastan los puntos de
/// entrenamiento que dan las peleas.
library;

import 'package:flutter/material.dart';

import '../../aspecto.dart';
import '../../theme/app_theme.dart';
import '../../widgets/kit.dart';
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

class GimnasioOnline extends StatefulWidget {
  const GimnasioOnline({super.key, required this.servicio, required this.estado});

  final ServicioOnline servicio;
  final EstadoOnline estado;

  @override
  State<GimnasioOnline> createState() => _GimnasioOnlineState();
}

class _GimnasioOnlineState extends State<GimnasioOnline> {
  late EstadoOnline _e = widget.estado;
  bool _ocupado = false;

  Future<void> _hacer(Future<void> Function() accion) async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    try {
      await accion();
      _e = (await widget.servicio.estado()) ?? _e;
    } catch (error) {
      if (mounted) avisarError(context, error);
    }
    if (mounted) setState(() => _ocupado = false);
  }

  Future<void> _cambiarEstilo(EstiloOnline nuevo) async {
    final bool si = await preguntar(context, 'Cambiar de estilo',
        'Solo se puede una vez por temporada.', si: 'Cambiar');
    if (si) await _hacer(() => widget.servicio.cambiarEstilo(nuevo));
  }

  @override
  Widget build(BuildContext context) {
    final EstadoOnline e = _e;
    final List<int> atributos = e.atributos;
    return MarcoOnline(
      titulo: 'Gimnasio',
      hijos: [
        SizedBox(
          height: 190,
          child: Center(child: FiguraDeLuchador(aspecto: aspectoDe(e.nombre), esquina: AppColors.cornerRed, alto: 190)),
        ),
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
        PanelCard(etiqueta: 'Estilo', children: [
          Tx(
            e.puedeCambiarEstilo
                ? 'Solo se puede una vez por temporada.'
                : 'Ya has cambiado de estilo esta temporada.',
            style: AppTheme.body(size: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final s in EstiloOnline.values)
              ChipCinta(nombreDelEstilo(s),
                  elegida: s == e.estilo,
                  onTap: e.puedeCambiarEstilo && s != e.estilo && !_ocupado ? () => _cambiarEstilo(s) : null),
          ]),
        ]),
      ],
    );
  }
}
