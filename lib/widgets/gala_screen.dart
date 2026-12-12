// La gala de fin de año, de Draft to Glory: premio a premio, los nominados, el
// sobre y el ganador. Al final, lo que te llevas. Los premios ya están anotados
// cuando se abre: esto solo los cuenta.
import 'package:flutter/material.dart';

import '../premios.dart';
import '../sfx_service.dart';
import '../theme/app_theme.dart';
import 'confetti_overlay.dart';
import 'kit.dart';
import 'tx.dart';

class GalaScreen extends StatefulWidget {
  final GalaAnual gala;

  /// Lo que se puede cobrar al final, si has ganado algo (el premio doble con
  /// anuncio): lo pone quien abre la gala.
  final Widget? recompensa;

  const GalaScreen({super.key, required this.gala, this.recompensa});

  @override
  State<GalaScreen> createState() => _GalaScreenState();
}

class _GalaScreenState extends State<GalaScreen> {
  int _i = 0;
  bool _abierto = false;

  List<PremioGala> get _premios => widget.gala.premios;
  bool get _resumen => _i >= _premios.length;

  void _abrir() {
    final PremioGala p = _premios[_i];
    setState(() => _abierto = true);
    if (p.ganaste) {
      sfx(Sfx.success);
      Haptics.exito();
    } else {
      sfx(Sfx.select);
    }
  }

  void _siguiente() => setState(() {
        _i++;
        _abierto = false;
      });

  @override
  Widget build(BuildContext context) {
    final PremioGala? actual = _resumen ? null : _premios[_i];
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: ConfettiOverlay(
        trigger: _abierto && actual?.ganaste == true,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Tx('GALA ${widget.gala.ano}', style: AppTheme.display(size: 34, color: AppColors.gold)),
              const SizedBox(height: 8),
              Row(children: [
                for (int k = 0; k < _premios.length; k++)
                  Container(
                    width: 22,
                    height: 4,
                    margin: const EdgeInsets.only(right: 4),
                    color: k <= _i ? AppColors.gold : AppColors.border,
                  ),
              ]),
              const SizedBox(height: AppSpace.lg),
              Expanded(
                child: SingleChildScrollView(
                  child: AnimatedSwitcher(
                    duration: AppMotion.of(context, AppMotion.quick),
                    child: KeyedSubtree(
                      key: ValueKey('$_i-$_abierto'),
                      child: _resumen
                          ? _vistaResumen()
                          : (_abierto ? _vistaGanador(actual!) : _vistaSobre(actual!)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.md),
              ..._mandos(),
            ]),
          ),
        ),
      ),
    );
  }

  List<Widget> _mandos() {
    if (_resumen) {
      return [
        CtaButton(label: 'Continuar', siguiente: true, onPressed: () => Navigator.of(context).pop()),
      ];
    }
    if (!_abierto) {
      return [
        CtaButton(label: 'Abrir el sobre', onPressed: _abrir),
        const SizedBox(height: AppSpace.sm),
        GhostButton(
          label: 'Saltar a los resultados',
          height: 44,
          onPressed: () => setState(() => _i = _premios.length),
        ),
      ];
    }
    return [
      CtaButton(
        label: _i == _premios.length - 1 ? 'Ver el resumen' : 'Siguiente premio',
        siguiente: true,
        onPressed: _siguiente,
      ),
    ];
  }

  Widget _vistaSobre(PremioGala p) {
    final List<NominadoPremio> nominados = [...p.nominados]..sort((a, b) => a.nombre.compareTo(b.nombre));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Tx(p.titulo.toUpperCase(), style: AppTheme.display(size: 28)),
      const SizedBox(height: 2),
      Tx(p.lema, style: AppTheme.body(size: 13.5, color: AppColors.silver)),
      const SizedBox(height: AppSpace.lg),
      AppTheme.sectionHeader('Nominados', color: AppColors.gold),
      for (final NominadoPremio n in nominados) _filaNominado(n),
    ]);
  }

  Widget _filaNominado(NominadoPremio n) {
    final Color c = n.eresTu ? AppTheme.skin.ink : AppColors.text;
    return OctaCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      margin: const EdgeInsets.only(bottom: 6),
      cut: AppCut.small,
      border: n.eresTu ? AppTheme.skin.ink.withValues(alpha: 0.6) : null,
      child: Row(children: [
        Expanded(
          child: Tx(n.eresTu ? '${n.nombre} (tú)' : n.nombre,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.body(size: 14, color: c, weight: FontWeight.w700)),
        ),
        const SizedBox(width: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 150),
          child: Tx(n.detalle,
              maxLines: 2,
              textAlign: TextAlign.right,
              style: AppTheme.body(size: 11, color: AppColors.muted)),
        ),
      ]),
    );
  }

  Widget _vistaGanador(PremioGala p) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Tx(p.titulo.toUpperCase(), style: AppTheme.display(size: 18, color: AppColors.silver)),
      const SizedBox(height: AppSpace.lg),
      Tx('Y el ganador es', style: AppTheme.body(size: 14, color: AppColors.gold)),
      const SizedBox(height: AppSpace.sm),
      OctaCard(
        cut: AppCut.hero,
        color: AppColors.gold.withValues(alpha: 0.12),
        border: AppColors.gold,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.emoji_events, size: 40, color: AppColors.gold),
          const SizedBox(height: 6),
          Tx(p.ganaste ? 'ERES TÚ' : p.ganador.nombre.toUpperCase(),
              style: AppTheme.display(size: 32, color: AppColors.gold)),
          Tx(p.ganador.detalle, style: AppTheme.body(size: 13, color: AppColors.silver)),
        ]),
      ),
      const SizedBox(height: AppSpace.md),
      if (p.ganaste)
        Tx('Te llevas ${fmtDinero(widget.gala.dineroPorPremio)}.',
            style: AppTheme.body(size: 14, color: AppColors.chalk))
      else
        Tx('Esta vez te quedas sin premio.',
            style: AppTheme.body(size: 14, color: AppColors.muted)),
    ]);
  }

  Widget _vistaResumen() {
    final int ganados = widget.gala.ganados;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Tx('LA NOCHE, EN RESUMEN', style: AppTheme.display(size: 24)),
      const SizedBox(height: 2),
      Tx(
        ganados == 0
            ? 'Hoy no hay premio. El año que viene hay otra gala.'
            : 'Te llevas $ganados ${ganados == 1 ? 'premio' : 'premios'} y '
                '${fmtDinero(ganados * widget.gala.dineroPorPremio)}.',
        style: AppTheme.body(size: 13.5, color: AppColors.silver),
      ),
      const SizedBox(height: AppSpace.lg),
      if (ganados > 0 && widget.recompensa != null) widget.recompensa!,
      for (final PremioGala p in _premios)
        FilaLinea(
          titulo: p.titulo,
          detalle: p.ganaste ? 'Ganador' : p.ganador.nombre,
          icono: p.ganaste ? Icons.emoji_events : Icons.how_to_vote,
          color: p.ganaste ? AppColors.gold : AppColors.muted,
          colorDetalle: p.ganaste ? AppColors.gold : AppColors.muted,
          onTap: null,
        ),
    ]);
  }
}
