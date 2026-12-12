// El informe del rival pintado (lib/informe.dart): cómo gana, su forma, cómo
// ha perdido, el choque de estilos y lo que hay que saber. Va dentro de la
// ficha del rival y no depende de la pantalla que lo abra.
import 'package:flutter/material.dart';

import '../fighter.dart';
import '../informe.dart';
import '../theme/app_theme.dart';
import 'kit.dart';
import 'tx.dart';

class InformeRival extends StatelessWidget {
  final Fighter rival;
  final Fighter yo;

  /// Quién lleva su esquina ("Víctor Salas, Salas Fight Team"), si se sabe.
  final String? esquina;

  /// Tus duelos contra ese entrenador, si entrenas ("1-0").
  final String? duelo;

  const InformeRival({super.key, required this.rival, required this.yo, this.esquina, this.duelo});

  @override
  Widget build(BuildContext context) {
    final InformeDelRival inf = informeDe(rival, yo);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      Row(children: [
        Tx('INFORME DEL RIVAL', style: AppTheme.label(size: 10, color: AppColors.gold)),
        const Spacer(),
        TagChip(inf.estilo, icono: Icons.sports_mma),
      ]),
      if (esquina != null) ...[
        const SizedBox(height: 8),
        Row(children: [
          const Icon(Icons.support_agent, size: 16, color: AppColors.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Tx('Su esquina: $esquina${duelo == null ? '' : '  ·  tus duelos con él, $duelo'}',
                style: AppTheme.body(size: 12, color: AppColors.silver)),
          ),
        ]),
      ],
      const SizedBox(height: 10),
      OctaCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _titulo('Cómo gana', inf.victorias == 0 ? null : '${inf.pctFinalizador}% antes del límite'),
          const SizedBox(height: 8),
          if (inf.victorias == 0)
            Tx('Aún no ha ganado como profesional.', style: AppTheme.body(size: 12.5, color: AppColors.muted))
          else ...[
            _barraMetodos(inf),
            const SizedBox(height: 7),
            // En Wrap: con textos grandes la leyenda baja de línea en vez de salirse.
            Wrap(spacing: 14, runSpacing: 4, children: [
              _leyenda(AppColors.danger, 'KO', inf.ganaKo),
              _leyenda(AppColors.gold, 'Sumisión', inf.ganaSub),
              _leyenda(AppColors.silver, 'Decisión', inf.ganaDec),
            ]),
          ],
          if (inf.forma.isNotEmpty) ...[
            const SizedBox(height: 14),
            _titulo('Forma', 'la más reciente, a la izquierda'),
            const SizedBox(height: 8),
            Row(children: [
              for (final r in inf.forma) ...[ResultMark(r, size: 24), const SizedBox(width: 6)],
            ]),
          ],
          if (inf.conocidas > 0) ...[
            const SizedBox(height: 14),
            _titulo('Cómo ha perdido', 'en sus últimas ${inf.conocidas}'),
            const SizedBox(height: 4),
            Tx(_derrotas(inf), style: AppTheme.body(size: 12.5, color: AppColors.text)),
          ] else ...[
            const SizedBox(height: 12),
            Tx('Aún no hay vídeo de sus peleas recientes: la forma y cómo pierde se verán cuando vuelva a pelear.',
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ],
        ]),
      ),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(left: BorderSide(color: AppColors.gold, width: 3)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Tx('CHOQUE DE ESTILOS', style: AppTheme.label(size: 9.5, color: AppColors.gold)),
          const SizedBox(height: 4),
          Tx(inf.choque, style: AppTheme.body(size: 13, color: AppColors.text, height: 1.4)),
        ]),
      ),
      if (inf.datos.isNotEmpty) ...[
        const SizedBox(height: 12),
        Tx('LO QUE HAY QUE SABER', style: AppTheme.label(size: 9.5)),
        const SizedBox(height: 6),
        for (final d in inf.datos) _dato(d),
      ],
    ]);
  }

  Widget _titulo(String texto, String? detalle) => Row(crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic, children: [
        Tx(texto.toUpperCase(), style: AppTheme.label(size: 9.5)),
        if (detalle != null) ...[
          const SizedBox(width: 8),
          Flexible(
            child: Tx(detalle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 11, color: AppColors.muted)),
          ),
        ],
      ]);

  /// Una barra partida en tres: KO, sumisión y decisión, a escala.
  Widget _barraMetodos(InformeDelRival inf) {
    Widget tramo(int n, Color c) => n <= 0 ? const SizedBox.shrink() : Expanded(flex: n, child: Container(color: c));
    return SizedBox(
      height: 10,
      child: Row(children: [
        tramo(inf.ganaKo, AppColors.danger),
        if (inf.ganaKo > 0 && inf.ganaSub + inf.ganaDec > 0) const SizedBox(width: 2),
        tramo(inf.ganaSub, AppColors.gold),
        if (inf.ganaSub > 0 && inf.ganaDec > 0) const SizedBox(width: 2),
        tramo(inf.ganaDec, AppColors.silver),
      ]),
    );
  }

  Widget _leyenda(Color c, String texto, int n) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 8, height: 8, color: c),
        const SizedBox(width: 5),
        Tx('$texto $n', style: AppTheme.body(size: 11.5, color: AppColors.silver)),
      ]);

  String _derrotas(InformeDelRival inf) {
    final List<String> partes = [
      if (inf.pierdeKo > 0) '${inf.pierdeKo} por KO',
      if (inf.pierdeSub > 0) '${inf.pierdeSub} por sumisión',
      if (inf.pierdeDec > 0) '${inf.pierdeDec} a los puntos',
    ];
    if (partes.isEmpty) return 'No ha perdido ninguna.';
    if (partes.length == 1) return partes.first[0].toUpperCase() + partes.first.substring(1);
    final String todas = '${partes.sublist(0, partes.length - 1).join(', ')} y ${partes.last}';
    return todas[0].toUpperCase() + todas.substring(1);
  }

  Widget _dato(DatoDelInforme d) {
    final (IconData icono, Color color) = switch (d.tono) {
      1 => (Icons.warning_amber_rounded, AppColors.danger),
      -1 => (Icons.check_circle_outline, AppColors.success),
      _ => (Icons.info_outline, AppColors.muted),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.only(top: 1), child: Icon(icono, size: 16, color: color)),
        const SizedBox(width: 8),
        Expanded(child: Tx(d.texto, style: AppTheme.body(size: 12.5, color: AppColors.text, height: 1.35))),
      ]),
    );
  }
}
