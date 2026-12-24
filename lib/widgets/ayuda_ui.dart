// La ayuda en pantalla (los textos y las reglas, en lib/ayuda.dart): la tarjeta
// de los primeros pasos, la explicación de cada app y la hoja «¿Qué es?».
import 'package:flutter/material.dart';

import '../ayuda.dart';
import '../sfx_service.dart';
import '../theme/app_theme.dart';
import 'anim.dart';
import 'kit.dart';
import 'tx.dart';

/// Una hoja corta que explica algo: un título y dos o tres frases.
Future<void> explicar(BuildContext context, String titulo, List<String> lineas, {IconData icono = Icons.help_outline}) {
  sfx(Sfx.select);
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Icon(icono, color: AppColors.gold, size: 22),
            const SizedBox(width: 10),
            Expanded(child: Tx(titulo, style: AppTheme.display(size: 21))),
          ]),
          const SizedBox(height: 10),
          for (final l in lineas)
            Padding(padding: const EdgeInsets.only(bottom: 8), child: Tx(l, style: AppTheme.body(size: 14.5, color: AppColors.silver))),
          const SizedBox(height: 6),
          GhostButton(key: const Key('ayudaEntendido'), label: 'Entendido', onPressed: () => Navigator.of(ctx).pop()),
        ]),
      ),
    ),
  );
}

/// Lo que toca ahora en una carrera nueva. Se quita con la equis.
class TarjetaDePasos extends StatelessWidget {
  final PasoInicial paso;
  final (int, int) cuenta;
  final VoidCallback alTocar;
  final VoidCallback alQuitar;

  const TarjetaDePasos({super.key, required this.paso, required this.cuenta, required this.alTocar, required this.alQuitar});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpace.md),
        child: OctaCard(
          padding: const EdgeInsets.fromLTRB(12, 9, 4, 10),
          border: AppColors.gold.withValues(alpha: 0.55),
          onTap: alTocar,
          child: Row(children: [
            const Icon(Icons.flag, color: AppColors.gold, size: 22),
            const SizedBox(width: 11),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx('PASO ${cuenta.$1 + 1} DE ${cuenta.$2}', style: AppTheme.label(size: 9.5, color: AppColors.gold)),
                const SizedBox(height: 2),
                Tx(paso.titulo, style: AppTheme.body(size: 14.5, color: AppColors.text, weight: FontWeight.w700)),
                Tx(paso.porque, style: AppTheme.body(size: 12, color: AppColors.silver)),
              ]),
            ),
            Semantics(
              button: true,
              label: 'Quitar los primeros pasos',
              child: Pressable(
                key: const Key('quitarPasos'),
                onTap: alQuitar,
                child: const SizedBox(width: 44, height: 44, child: Icon(Icons.close, size: 18, color: AppColors.muted)),
              ),
            ),
          ]),
        ),
      );
}

/// Para qué sirve una app, arriba del todo la primera vez que se abre.
class TarjetaDeApp extends StatelessWidget {
  final String id;
  final VoidCallback alEntender;
  const TarjetaDeApp({super.key, required this.id, required this.alEntender});

  @override
  Widget build(BuildContext context) {
    final (que, lineas) = kParaQueSirve[id]!;
    return Container(
      color: AppColors.surface,
      padding: EdgeInsets.fromLTRB(14, 10 + MediaQuery.paddingOf(context).top, 8, 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.lightbulb_outline, color: AppColors.gold, size: 20)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(que, style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w700)),
            for (final l in lineas) Tx(l, style: AppTheme.body(size: 12.5, color: AppColors.silver)),
          ]),
        ),
        Semantics(
          button: true,
          label: 'Entendido',
          child: Pressable(
            key: const Key('appEntendida'),
            onTap: alEntender,
            child: const SizedBox(width: 44, height: 44, child: Icon(Icons.check, size: 20, color: AppColors.gold)),
          ),
        ),
      ]),
    );
  }
}
