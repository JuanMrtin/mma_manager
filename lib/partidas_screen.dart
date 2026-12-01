// Mis partidas: las tres ranuras de guardado (compra "Tres partidas a la vez").
// Elegir una la deja activa; el menú la continúa o empieza otra en ella.
import 'package:flutter/material.dart';

import 'save_game.dart';
import 'sfx_service.dart';
import 'theme/app_theme.dart';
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
                for (int i = 0; i < l.length; i++)
                  FilaLinea(
                    key: Key('ranura-$i'),
                    titulo: l[i]?.fighterName ?? 'Vacía',
                    detalle: l[i] == null
                        ? 'Empieza aquí otra carrera.'
                        : '${l[i]!.record}  ·  ${traducir(l[i]!.leagueName)}  ·  ${traducir(l[i]!.date)}',
                    icono: i == SaveGame.ranura ? Icons.check_circle : Icons.save,
                    color: i == SaveGame.ranura ? AppColors.success : null,
                    onTap: () => _elegir(i),
                  ),
                const SizedBox(height: 8),
                Tx('La elegida es la que se continúa, y en la que empieza una partida nueva.',
                    style: AppTheme.body(size: 12, color: AppColors.muted)),
              ],
            ),
    );
  }
}
