// La rueda de prensa. Cada respuesta enseña lo que va a costar antes de elegirla,
// como en Draft to Glory, y al responder se ve el titular del día siguiente.
import 'package:flutter/material.dart';

import '../creadores.dart';
import '../rueda_prensa.dart';
import '../sfx_service.dart';
import '../theme/app_theme.dart';
import 'canal_ui.dart';
import 'kit.dart';
import 'tx.dart';

class RuedaPrensaScreen extends StatefulWidget {
  final PreguntaPrensa pregunta;
  final String nombreRival;

  /// Anota la respuesta y devuelve el titular.
  final String Function(RespuestaPrensa) alResponder;

  const RuedaPrensaScreen({
    super.key,
    required this.pregunta,
    required this.nombreRival,
    required this.alResponder,
  });

  @override
  State<RuedaPrensaScreen> createState() => _RuedaPrensaScreenState();
}

class _RuedaPrensaScreenState extends State<RuedaPrensaScreen> {
  static const RespuestaPrensa _sinComentarios = RespuestaPrensa(
    texto: 'Sin comentarios',
    prensa: -1,
    titular: '{yo} se marcha sin responder a la prensa',
  );

  String? _titular;

  String _rellena(String t) => t.replaceAll('{rival}', widget.nombreRival);

  void _responder(RespuestaPrensa r) {
    sfx(Sfx.confirm);
    Haptics.confirma();
    setState(() => _titular = widget.alResponder(r));
  }

  @override
  Widget build(BuildContext context) {
    final PreguntaPrensa p = widget.pregunta;
    final String? titular = _titular;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx('RUEDA DE PRENSA', style: AppTheme.display(size: 30, color: AppColors.gold)),
            const SizedBox(height: AppSpace.lg),
            Row(children: [
              if (creadorDeFirma(p.periodista) case final Creador c)
                FotoDeCreador(c, tam: 42)
              else
                Container(
                  width: 38,
                  height: 38,
                  color: AppColors.gold,
                  alignment: Alignment.center,
                  child: const Icon(Icons.mic, size: 20, color: AppColors.bg),
                ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Tx(p.periodista, style: AppTheme.body(size: 13.5, color: AppColors.text, weight: FontWeight.w700)),
                  Tx(p.medio, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
                ]),
              ),
            ]),
            const SizedBox(height: AppSpace.md),
            Tx(_rellena(p.pregunta), style: AppTheme.display(size: 23).copyWith(height: 1.15)),
            const SizedBox(height: AppSpace.lg),
            Expanded(
              child: titular == null
                  ? ListView(children: [
                      for (final RespuestaPrensa r in p.respuestas) _respuesta(r),
                    ])
                  : _publicado(titular),
            ),
            const SizedBox(height: AppSpace.sm),
            if (titular == null)
              GhostButton(label: _sinComentarios.texto, height: 44, onPressed: () => _responder(_sinComentarios))
            else
              CtaButton(label: 'Continuar', siguiente: true, onPressed: () => Navigator.of(context).pop()),
          ]),
        ),
      ),
    );
  }

  Widget _respuesta(RespuestaPrensa r) {
    String firma(int v) => v > 0 ? '+$v' : '$v';
    return OctaCard(
      cut: AppCut.small,
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      margin: const EdgeInsets.only(bottom: 8),
      onTap: () => _responder(r),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Tx(_rellena(r.texto), style: AppTheme.body(size: 14, color: AppColors.text, height: 1.35)),
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 4, children: [
          if (r.prensa != 0)
            TagChip('Prensa ${firma(r.prensa)}', color: r.prensa > 0 ? AppColors.success : AppColors.danger),
          if (r.moral != 0)
            TagChip('Moral ${firma(r.moral)}', color: r.moral > 0 ? AppColors.success : AppColors.danger),
          if (r.seguidores > 0)
            TagChip('Seguidores +${(r.seguidores / 1000).round()}K', color: AppColors.cornerBlue),
        ]),
      ]),
    );
  }

  Widget _publicado(String titular) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AppTheme.sectionHeader('Mañana en la prensa'),
      OctaCard(
        cut: AppCut.card,
        child: Tx(titular, style: AppTheme.display(size: 20).copyWith(height: 1.2)),
      ),
    ]);
  }
}
