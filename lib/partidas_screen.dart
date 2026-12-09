// Mis partidas: las tres ranuras de guardado (compra "Tres partidas a la vez").
// Elegir una la deja activa; el menú la continúa o empieza otra en ella.
import 'package:flutter/material.dart';

import 'save_game.dart';
import 'sfx_service.dart';
import 'theme/app_theme.dart';
import 'theme/marca.dart';
import 'traduccion/traducir.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';

class PartidasScreen extends StatefulWidget {
  const PartidasScreen({super.key});

  @override
  State<PartidasScreen> createState() => _PartidasScreenState();
}

class _PartidasScreenState extends State<PartidasScreen> {
  List<SaveSummary?>? _resumenes;

  @override
  void initState() {
    super.initState();
    _leer();
  }

  Future<void> _leer() async {
    final List<SaveSummary?> l = [for (int i = 0; i < SaveGame.kRanuras; i++) await SaveGame.resumenDe(i)];
    if (mounted) setState(() => _resumenes = l);
  }

  Future<void> _elegir(int i) async {
    sfx(Sfx.select);
    await SaveGame.ponerRanura(i);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final List<SaveSummary?>? l = _resumenes;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(backgroundColor: AppColors.bg, title: Tx('MIS PARTIDAS', style: AppTheme.display(size: 20))),
      body: l == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
              children: [
                Tx('La elegida es la que se continúa, y en la que empieza una partida nueva.',
                    style: AppTheme.body(size: 12.5, color: AppColors.muted)),
                const SizedBox(height: 14),
                for (int i = 0; i < l.length; i++) _ranura(i, l[i]),
              ],
            ),
    );
  }

  /// Una ranura, como la ficha de un cartel: el número en el octógono, el
  /// nombre grande y lo que lleva. La elegida, con el borde de oro.
  Widget _ranura(int i, SaveSummary? s) {
    final bool elegida = i == SaveGame.ranura;
    final Color oro = elegida ? AppColors.gold : AppColors.borderStrong;
    final Widget numero = Container(
      width: 46,
      height: 46,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        gradient: elegida ? Marca.metal : null,
        color: elegida ? null : Marca.tinta,
        shape: OctagonBorder(cut: 13, side: BorderSide(color: elegida ? Marca.tinta : oro, width: 1.5)),
      ),
      child: s == null
          ? const Icon(Icons.add, color: AppColors.muted, size: 22)
          : Text('${i + 1}', style: AppTheme.stat(size: 22, color: elegida ? Marca.tinta : AppColors.text)),
    );
    return OctaCard(
      key: Key('ranura-$i'),
      cut: AppCut.hero,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      color: s == null ? AppColors.surface : null,
      border: elegida ? AppColors.gold.withValues(alpha: 0.8) : null,
      onTap: () => _elegir(i),
      child: Row(children: [
        numero,
        const SizedBox(width: 12),
        Expanded(
          child: s == null
              ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Tx('Ranura libre'.toUpperCase(), style: AppTheme.display(size: 17, color: AppColors.silver)),
                  const SizedBox(height: 2),
                  Tx('Empieza aquí otra carrera.', style: AppTheme.body(size: 12.5, color: AppColors.muted)),
                ])
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Tx(s.fighterName.toUpperCase(),
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 18)),
                  if (s.nickname.isNotEmpty || elegida)
                    Row(children: [
                      Expanded(
                        child: Tx(s.nickname.isEmpty ? '' : '"${s.nickname}"',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.body(size: 12, color: AppColors.silver)),
                      ),
                      if (elegida) const TagChip('En juego', color: AppColors.gold, relleno: true),
                    ]),
                  const SizedBox(height: 7),
                  Row(children: [
                    Flexible(
                      child: Text(s.record.split(' (').first,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.stat(size: 16, color: elegida ? AppColors.gold : AppColors.text)),
                    ),
                    if (s.leagueName.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Flexible(child: TagChip(s.leagueName)),
                    ],
                    const SizedBox(width: 8),
                    Text(fmtDinero(s.money), style: AppTheme.stat(size: 15, color: AppColors.gold)),
                  ]),
                  const SizedBox(height: 5),
                  // Dos trozos traducibles pegados: cada uno por su lado.
                  Text(
                      s.weightClass.isEmpty
                          ? traducir(s.date)
                          : '${traducir(nombrePeso(s.weightClass))}  ·  ${traducir(s.date)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(size: 11.5, color: AppColors.muted)),
                ]),
        ),
      ]),
    );
  }
}
