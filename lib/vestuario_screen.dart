// El vestuario, en pantalla: una página corta antes de la jaula. Las reglas, en
// lib/vestuario.dart. El botón de abajo sale directo con lo que sugiere tu
// equipo: quien tenga prisa, un toque.
import 'package:flutter/material.dart';

import 'arbitros.dart';
import 'deportes_de_la_partida.dart';
import 'esquina.dart';
import 'fight_engine.dart' show Tactic;
import 'informe.dart';
import 'manager.dart';
import 'sfx_service.dart';
import 'theme/app_theme.dart';
import 'theme/marca.dart';
import 'ultima_pelea.dart';
import 'vestuario.dart';
import 'widgets/anim.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';

(String, IconData) _queEs(Tactic t) => switch (t) {
      Tactic.balanced => ('Equilibrado', Icons.balance),
      Tactic.seekKnockout => ('A por el KO', Icons.flash_on),
      Tactic.takedownHeavy => ('Al suelo', Icons.sports_kabaddi),
      Tactic.keepDistance => ('Distancia', Icons.open_with),
    };

class VestuarioScreen extends StatefulWidget {
  final Manager manager;

  /// Sales: la pantalla de la pelea sustituye a esta.
  final ValueChanged<SalidaDelVestuario> alSalir;
  const VestuarioScreen({super.key, required this.manager, required this.alSalir});

  @override
  State<VestuarioScreen> createState() => _VestuarioScreenState();
}

class _VestuarioScreenState extends State<VestuarioScreen> {
  Manager get m => widget.manager;
  late final EstudioDelRival _estudio;
  late final (String, String) _charla;
  late final List<(String, String)> _vuelven;
  late Tactic _tactica;
  late ConsejoDeEsquina _consejo;
  bool _salio = false;

  @override
  void initState() {
    super.initState();
    m.entrarEnElVestuario();
    // Una vez: recorren historiales y no cambian mientras estás aquí.
    _estudio = m.estudioDelRival();
    _charla = m.charlaDelVestuario;
    _vuelven = m.esLaUltimaNoche ? m.vuelvenPorTi : const [];
    _tactica = _estudio.sugiere.tactica;
    _consejo = _estudio.sugiere.consejo;
  }

  void _salir() {
    if (_salio) return;
    _salio = true;
    final SalidaDelVestuario s = (tactica: _tactica, consejo: _consejo);
    m.salirDelVestuario(_estudio, s);
    Haptics.confirma();
    widget.alSalir(s);
  }

  Widget _loQuePasa(EscenaDeVestuario e) {
    final String? hecho = m.loQueHicisteEnElVestuario;
    return OctaCard(
      key: const Key('momentoDeVestuario'),
      border: hecho == null ? AppColors.gold.withValues(alpha: 0.7) : null,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Tx(e.titulo, style: AppTheme.display(size: 19, color: AppColors.gold)),
        const SizedBox(height: 6),
        Tx(e.texto, style: AppTheme.body(size: 14, height: 1.4)),
        const SizedBox(height: 10),
        if (hecho != null)
          Tx(hecho, style: AppTheme.body(size: 14, color: AppColors.silver, height: 1.4))
        else
          for (final (int i, String o) in e.opciones.indexed)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
              child: BotonDeOpcion(
                key: Key('vestuario_$i'),
                texto: o,
                indice: i,
                color: AppColors.gold,
                onPressed: () {
                  sfx(Sfx.select);
                  setState(() => m.hacerEnElVestuario(i));
                },
              ),
            ),
      ]),
    );
  }

  Widget _loEstudiado() {
    final Color c = switch (_estudio.nivel) {
      NivelDeEstudio.poco => AppColors.warning,
      NivelDeEstudio.bien => AppColors.chalk,
      NivelDeEstudio.fondo => AppColors.success,
    };
    final (String que, _) = _queEs(_estudio.sugiere.tactica);
    return PanelCard(
      etiqueta: 'LO QUE HAN VISTO DE ÉL',
      icono: Icons.manage_search,
      acento: c,
      children: [
        Tx(nombreDelEstudio(_estudio.nivel), style: AppTheme.body(size: 13, color: c, weight: FontWeight.w700)),
        const SizedBox(height: 6),
        for (final DatoDelInforme d in _estudio.notas)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(d.tono > 0 ? Icons.warning_amber : d.tono < 0 ? Icons.gps_fixed : Icons.remove,
                  size: 16, color: d.tono > 0 ? AppColors.warning : d.tono < 0 ? AppColors.success : AppColors.muted),
              const SizedBox(width: 8),
              Expanded(child: Tx(d.texto, style: AppTheme.body(size: 13.5, height: 1.35))),
            ]),
          ),
        const SizedBox(height: 8),
        Tx('Tu equipo saldría así: $que', style: AppTheme.body(size: 13.5, color: AppColors.gold, weight: FontWeight.w700)),
        Tx(porQueSaleAsi(_estudio.ve), style: AppTheme.body(size: 13, color: AppColors.silver, height: 1.35)),
      ],
    );
  }

  Widget _comoSales() {
    final bool dePie = m.scheduledFight?.boxeo ?? false;
    final List<Tactic> tacticas = [
      for (final t in Tactic.values)
        if (!dePie || t != Tactic.takedownHeavy) t,
    ];
    return PanelCard(
      etiqueta: 'CÓMO SALES',
      icono: Icons.sports_mma,
      children: [
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final t in tacticas)
            ChipCinta(_queEs(t).$1,
                key: Key('salida_${t.name}'),
                icono: _queEs(t).$2,
                elegida: _tactica == t,
                onTap: () => setState(() => _tactica = t)),
        ]),
        const SizedBox(height: 12),
        Tx('Lo primero que oirás de tu esquina', style: AppTheme.body(size: 12.5, color: AppColors.muted)),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final c in ConsejoDeEsquina.values)
            ChipCinta(nombreDelConsejo(c),
                key: Key('primero_${c.name}'), elegida: _consejo == c, onTap: () => setState(() => _consejo = c)),
        ]),
        const SizedBox(height: 6),
        Tx(descripcionDelConsejo(_consejo), style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.35)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final EscenaDeVestuario? escena = m.escenaDelVestuario;
    final Referee? arbitro = m.scheduledFight?.boxeo == true ? null : m.assignedReferee;
    return Scaffold(
      body: FondoMarca(
        noche: true,
        child: SafeArea(
          child: Column(children: [
            Expanded(
              child: EntranceFade(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  children: [
                    Row(children: [
                      const Expanded(child: TituloMarca('El vestuario', size: 30, align: TextAlign.left)),
                      IconButton(
                        key: const Key('salirAlInicio'),
                        icon: const Icon(Icons.close, color: AppColors.chalk),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ]),
                    const SizedBox(height: 4),
                    Tx(m.loQueSeOye, style: AppTheme.body(size: 14, color: AppColors.chalk, height: 1.4)),
                    const SizedBox(height: 12),
                    if (escena != null) _loQuePasa(escena),
                    OctaCard(
                      key: const Key('charlaDeVestuario'),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Icon(Icons.format_quote, color: AppTheme.skin.ink, size: 24),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Tx(_charla.$2, style: AppTheme.body(size: 15.5, height: 1.4, weight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Tx(_charla.$1, style: AppTheme.body(size: 12.5, color: AppColors.muted)),
                          ]),
                        ),
                      ]),
                    ),
                    _loEstudiado(),
                    if (_vuelven.isNotEmpty)
                      PanelCard(etiqueta: 'HAN VENIDO', icono: Icons.groups, acento: AppColors.gold, children: [
                        for (final (String quien, String que) in _vuelven)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Tx(quien, style: AppTheme.body(size: 14, weight: FontWeight.w700)),
                              Tx(que, style: AppTheme.body(size: 12.5, color: AppColors.silver)),
                            ]),
                          ),
                      ]),
                    if (arbitro != null)
                      OctaCard(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Icon(Icons.sports, size: 19, color: AppColors.chalk),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Tx(arbitro.frase, style: AppTheme.body(size: 13.5, height: 1.35)),
                              Tx('${arbitro.name}, tu árbitro esta noche', style: AppTheme.body(size: 12, color: AppColors.muted)),
                            ]),
                          ),
                        ]),
                      ),
                    _comoSales(),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
              child: CtaButton(
                key: const Key('aLaJaula'),
                label: m.esNocheDeTapiz ? 'Al tapiz' : m.scheduledFight?.boxeo == true ? 'Al ring' : 'A la jaula',
                siguiente: true,
                color: AppColors.oroLogo,
                onColor: Marca.tinta,
                onPressed: _salir,
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
