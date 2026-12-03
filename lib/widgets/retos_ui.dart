// La tarjeta de los retos de la semana (lib/retos.dart): los tres retos, cómo
// vas y el botón de cobrar. Va en el Inicio y en el resumen de los negocios.
import 'package:flutter/material.dart';

import '../fighter.dart' show cifraCorta;
import '../manager.dart';
import '../retos.dart';
import '../theme/app_theme.dart';
import '../traduccion/traducir.dart';
import 'glow_bar.dart';
import 'kit.dart';
import 'tx.dart';

class TarjetaDeRetos extends StatelessWidget {
  final Manager manager;

  /// Tras cobrar un reto, con el aviso.
  final void Function(String aviso) alCobrar;

  const TarjetaDeRetos({super.key, required this.manager, required this.alCobrar});

  @override
  Widget build(BuildContext context) {
    final List<Reto> l = manager.retosDeEstaSemana();
    if (l.isEmpty) return const SizedBox.shrink();
    final int hechos = l.where((r) => r.cobrado).length;
    return PanelCard(
      key: const Key('retosDeLaSemana'),
      etiqueta: 'Retos de la semana',
      icono: Icons.bolt,
      acento: AppColors.gold,
      extra: '$hechos/${l.length}',
      children: [
        for (final (int i, Reto r) in l.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Builder(builder: (_) {
              final int llevas = manager.progresoDeReto(r);
              final bool listo = llevas >= r.objetivo && !r.cobrado;
              final String texto = traducir(r.texto.replaceAll('{n}', r.deDinero ? fmtDinero(r.objetivo) : cifraCorta(r.objetivo)));
              return Row(children: [
                Icon(r.cobrado ? Icons.check_circle : Icons.bolt,
                    size: 18, color: r.cobrado ? AppColors.success : (listo ? AppColors.gold : AppColors.muted)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tx(texto,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(
                            size: 12.5, color: r.cobrado ? AppColors.muted : AppColors.text, weight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    GlowBar(
                        value: (llevas / (r.objetivo == 0 ? 1 : r.objetivo)).clamp(0.0, 1.0),
                        color: r.cobrado ? AppColors.success : AppColors.gold,
                        height: 5),
                  ]),
                ),
                const SizedBox(width: 8),
                if (listo)
                  SizedBox(
                    width: 104,
                    child: CtaButton(
                      key: Key('cobrarReto-$i'),
                      label: '+${fmtDinero(r.premio)}',
                      height: 34,
                      onPressed: () => alCobrar(manager.cobrarReto(i)),
                    ),
                  )
                else
                  Text(r.cobrado ? fmtDinero(r.premio) : '${cifraCorta(llevas)}/${cifraCorta(r.objetivo)}',
                      style: AppTheme.stat(size: 12.5, color: r.cobrado ? AppColors.muted : AppColors.chalk)),
              ]);
            }),
          ),
        Tx('Se renuevan cada lunes.', style: AppTheme.body(size: 11, color: AppColors.muted)),
      ],
    );
  }
}
