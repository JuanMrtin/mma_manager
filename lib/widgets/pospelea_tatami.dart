// El centro de pospelea de un torneo o de un combate de tapiz o de ring: las
// mismas tres pestañas que en la jaula (Resumen, Datos y Asaltos). Solo lee lo
// que ya ha pasado.
// (test/deportes_pantalla_test.dart)
import 'package:flutter/material.dart';

import '../disciplinas.dart';
import '../tatami.dart';
import '../theme/app_theme.dart';
import '../traduccion/traducir.dart';
import 'kit.dart';
import 'tx.dart';

class PospeleaDeTatami extends StatefulWidget {
  final List<CombateDeTapiz> combates;

  /// Cómo se llama cada uno: «Cuartos», «Final»...
  final List<String> rondas;

  /// Lo que cuenta la noche, para la pestaña de Resumen.
  final List<Widget> resumen;

  const PospeleaDeTatami({super.key, required this.combates, required this.rondas, required this.resumen});

  @override
  State<PospeleaDeTatami> createState() => _PospeleaDeTatamiState();
}

class _PospeleaDeTatamiState extends State<PospeleaDeTatami> {
  int _p = 0;

  Widget _pestana(int i, String texto, IconData icono) => Expanded(
        child: ChipCinta(texto, key: Key('pospelea_$i'), icono: icono, elegida: _p == i, onTap: () => setState(() => _p = i)),
      );

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          _pestana(0, 'Resumen', Icons.emoji_events),
          const SizedBox(width: 6),
          _pestana(1, 'Datos', Icons.bar_chart),
          const SizedBox(width: 6),
          _pestana(2, 'Asaltos', Icons.timer),
        ]),
        const SizedBox(height: 10),
        ...switch (_p) {
          0 => widget.resumen,
          1 => [for (final (i, c) in widget.combates.indexed) _datos(i, c)],
          _ => [for (final (i, c) in widget.combates.indexed) _asaltos(i, c)],
        },
      ]);

  Widget _titulo(int i, CombateDeTapiz c) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          Expanded(child: Text('${traducir(widget.rondas[i])}  ·  ${c.b.nombre}', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 16))),
          Icon(identical(c.ganador, c.a) ? Icons.check : Icons.close, size: 17, color: identical(c.ganador, c.a) ? AppColors.success : AppColors.danger),
        ]),
      );

  Widget _datos(int i, CombateDeTapiz c) => OctaCard(
        key: Key('datos_$i'),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _titulo(i, c),
          // Peleado en el ring (sin relato del tapiz): golpes y caídas.
          if (c.relato.isEmpty && kRingDeTorneo.containsKey(c.disciplina.deporte)) ...[
            DuelRow('GOLPES LIMPIOS', c.a.total, c.b.total),
            DuelRow(c.disciplina.deporte == Deporte.sanda ? 'PROYECCIONES' : 'CAÍDAS', c.a.marcados, c.b.marcados),
          ] else ...[
            if (!c.r.jueces) DuelRow('PUNTOS', c.a.total, c.b.total),
            DuelRow('ACCIONES', c.a.marcados, c.b.marcados),
          ],
          DuelRow('FALTAS', c.a.faltas, c.b.faltas),
          DuelRow('FONDO', c.a.gas.round(), c.b.gas.round(), maximo: 100),
          const SizedBox(height: 6),
          Tx(c.resumen, textAlign: TextAlign.center, style: AppTheme.body(size: 13, color: AppColors.silver)),
        ]),
      );

  Widget _fila(String que, String valor) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Expanded(child: Tx(que, style: AppTheme.body(size: 13, color: AppColors.muted))),
          Text(valor, style: AppTheme.stat(size: 15)),
        ]),
      );

  Widget _asaltos(int i, CombateDeTapiz c) => OctaCard(
        key: Key('asaltos_$i'),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _titulo(i, c),
          if (c.cerrados.isEmpty)
            Tx('Se acabó antes de cerrar el primer asalto.', style: AppTheme.body(size: 13, color: AppColors.silver))
          else
            for (final (n, a) in c.cerrados.indexed) _fila('Asalto ${n + 1}', '${a.$1}-${a.$2}'),
          if (c.r.cincoJueces && c.cerrados.isNotEmpty) ...[
            const Divider(height: 16, color: AppColors.border),
            for (final (n, t) in c.tarjetas.indexed) _fila('Juez ${n + 1}', '${t.$1}-${t.$2}'),
          ],
        ]),
      );
}
