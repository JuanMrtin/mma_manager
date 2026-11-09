part of '../home_screen.dart';

/// Qué le pasó al cinturón en esta pelea.
enum _Cinturon { nada, ganado, retenido, perdido }

/// El resultado oficial, a pantalla completa. Cuando se abre, la pelea ya está
/// anotada en la carrera: esto solo la cuenta.
extension _Resultado on _HomeScreenState {
  Future<void> _mostrarResultado(
    FightEngine engine,
    Fighter yo,
    Fighter rival, {
    _Cinturon cinturon = _Cinturon.nada,
    int cobrado = 0,
    int? rangoAntes,
    String? nota,
    String bono = '',
    int dineroBono = 0,
    required String registro,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      useSafeArea: false,
      builder: (ctx) => Dialog.fullscreen(
        backgroundColor: AppColors.bg,
        child: _SecuenciaResultado(
          engine: engine,
          yo: yo,
          rival: rival,
          cinturon: cinturon,
          cobrado: cobrado,
          rangoAntes: rangoAntes,
          nota: nota,
          bono: bono,
          dineroBono: dineroBono,
          registro: registro,
        ),
      ),
    );
  }
}

/// Si la pelea fue a las tarjetas, primero se leen. El confeti del cinturón
/// espera al veredicto: antes de eso, nadie sabe quién ha ganado.
class _SecuenciaResultado extends StatefulWidget {
  final FightEngine engine;
  final Fighter yo;
  final Fighter rival;
  final _Cinturon cinturon;
  final int cobrado;
  final int? rangoAntes;
  final String? nota;
  final String bono;
  final int dineroBono;
  final String registro;

  const _SecuenciaResultado({
    required this.engine,
    required this.yo,
    required this.rival,
    required this.cinturon,
    required this.cobrado,
    required this.rangoAntes,
    required this.nota,
    required this.bono,
    required this.dineroBono,
    required this.registro,
  });

  @override
  State<_SecuenciaResultado> createState() => _SecuenciaResultadoState();
}

class _SecuenciaResultadoState extends State<_SecuenciaResultado> {
  late bool _leyendo = widget.engine.seLeenTarjetas;

  @override
  Widget build(BuildContext context) {
    if (_leyendo) {
      return LecturaDecision(
        engine: widget.engine,
        yo: widget.yo,
        rival: widget.rival,
        alTerminar: () => setState(() => _leyendo = false),
      );
    }
    return ConfettiOverlay(
      trigger: widget.cinturon == _Cinturon.ganado,
      child: _PantallaResultado(
        engine: widget.engine,
        yo: widget.yo,
        rival: widget.rival,
        cinturon: widget.cinturon,
        cobrado: widget.cobrado,
        rangoAntes: widget.rangoAntes,
        nota: widget.nota,
        bono: widget.bono,
        dineroBono: widget.dineroBono,
        registro: widget.registro,
      ),
    );
  }
}

class _PantallaResultado extends StatelessWidget {
  final FightEngine engine;
  final Fighter yo;
  final Fighter rival;
  final _Cinturon cinturon;
  final int cobrado;

  /// Dónde estaba antes de la pelea. null si esta pelea no mueve el ranking.
  final int? rangoAntes;

  final String? nota;
  final String bono;
  final int dineroBono;

  /// El récord que esta pelea ha movido: el amateur no cuenta en el profesional.
  final String registro;

  const _PantallaResultado({
    required this.engine,
    required this.yo,
    required this.rival,
    required this.cinturon,
    required this.cobrado,
    required this.rangoAntes,
    required this.nota,
    required this.bono,
    required this.dineroBono,
    required this.registro,
  });

  bool get _aDecision => engine.winMethod == 'DEC' || engine.winMethod == 'DRAW';

  String get _comoAcabo {
    final String m = engine.winMethod;
    final String asalto = 'en el asalto ${engine.currentRound}';
    if (_aDecision) return engine.detalleFinal;
    if (m == 'NC') {
      final String d = engine.detalleFinal;
      return d.startsWith('Sin resultado: ')
          ? 'Por un ${d.substring('Sin resultado: '.length)}'
          : 'Combate detenido $asalto';
    }
    if (m == 'DQ') return 'Descalificación $asalto';
    if (m == 'SUB') return 'Sumisión $asalto';
    if (m.contains('Toalla')) return 'Tu esquina tira la toalla $asalto';
    if (m.contains('Cortes')) return 'TKO por cortes $asalto';
    if (engine.detalleFinal == 'TKO') return 'TKO $asalto';
    return 'KO $asalto';
  }

  @override
  Widget build(BuildContext context) {
    final bool empate = engine.isDraw;
    final bool ganaste = engine.wonBy(yo);
    final bool sinResultado = engine.winMethod == 'NC';
    final Color color = empate ? AppColors.silver : (ganaste ? AppColors.success : AppColors.danger);
    final String titular =
        sinResultado ? 'SIN RESULTADO' : (empate ? 'EMPATE' : (ganaste ? 'VICTORIA' : 'DERROTA'));

    return SafeArea(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
            children: [
              Text(t('officialResult'), style: AppTheme.label(size: 11)),
              const SizedBox(height: 4),
              Text(titular, style: AppTheme.display(size: sinResultado ? 44 : 62, color: color)),
              const SizedBox(height: 2),
              Text(_comoAcabo, style: AppTheme.display(size: 18, color: AppColors.chalk, weight: FontWeight.w500)),
              const SizedBox(height: 2),
              Text('contra ${rival.name}', style: AppTheme.body(size: 13, color: AppColors.muted)),
              if (sinResultado && engine.motivoSinResultado.isNotEmpty) ...[
                const SizedBox(height: AppSpace.sm),
                Text(engine.motivoSinResultado, style: AppTheme.body(size: 13, color: AppColors.chalk, height: 1.4)),
              ],
              const SizedBox(height: AppSpace.lg),
              if (nota != null) ...[
                Text(nota!, style: AppTheme.body(size: 13, color: AppColors.warning)),
                const SizedBox(height: AppSpace.md),
              ],
              if (cinturon != _Cinturon.nada) _bandaCinturon(),
              if (bono.isNotEmpty) _bandaBono(),
              _carrera(),
              // Recuperada de una app cerrada: del combate solo queda el final.
              if (engine.strikesA + engine.strikesB > 0) _estadisticas(),
              if (engine.seLeenTarjetas) ...[
                AppTheme.sectionHeader(t('judgeCards')),
                TarjetaOficial(engine: engine, yo: yo, rival: rival),
                const SizedBox(height: AppSpace.lg),
              ],
              if (engine.asaltos.isNotEmpty) ..._asaltos(),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: CtaButton(label: 'Continuar', siguiente: true, onPressed: () => Navigator.of(context).pop()),
        ),
      ]),
    );
  }

  /// Lo que esta pelea le ha hecho a la carrera.
  Widget _carrera() {
    Widget dato(String valor, String etiqueta, {Color color = AppColors.text}) {
      return Expanded(
        child: Column(children: [
          Text(valor, maxLines: 1, style: AppTheme.stat(size: 20, color: color)),
          const SizedBox(height: 2),
          Text(etiqueta, maxLines: 1, style: AppTheme.label(size: 8.5)),
        ]),
      );
    }

    String puesto(int r) => r == 0 ? 'C' : '#$r';
    final int? antes = rangoAntes;

    return OctaCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
      child: Row(children: [
        dato(registro, 'RÉCORD'),
        if (antes != null)
          dato(
            antes == yo.rank ? puesto(yo.rank) : '${puesto(antes)} a ${puesto(yo.rank)}',
            'RANKING',
            color: antes == yo.rank
                ? AppColors.text
                : (yo.rank < antes ? AppColors.success : AppColors.danger),
          ),
        dato(fmtDinero(cobrado), 'COBRADO', color: cobrado < 0 ? AppColors.danger : AppColors.gold),
      ]),
    );
  }

  Widget _bandaCinturon() {
    final bool perdido = cinturon == _Cinturon.perdido;
    final Color c = perdido ? AppColors.danger : AppColors.gold;
    final String titulo = switch (cinturon) {
      _Cinturon.ganado => 'Nuevo campeón',
      _Cinturon.retenido => 'Cinturón retenido',
      _ => 'Cinturón perdido',
    };
    return OctaCard(
      border: c.withValues(alpha: 0.6),
      color: c.withValues(alpha: 0.1),
      child: Row(children: [
        Icon(Icons.emoji_events, color: c, size: 30),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(titulo.toUpperCase(), style: AppTheme.display(size: 21, color: c)),
            Text(nombrePeso(yo.weightClass), style: AppTheme.body(size: 12.5, color: AppColors.silver)),
          ]),
        ),
      ]),
    );
  }

  Widget _bandaBono() {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.sm),
      child: OctaCard(
        border: AppColors.gold.withValues(alpha: 0.6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(children: [
          const Icon(Icons.star, color: AppColors.gold, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(bono.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.display(size: 16, color: AppColors.gold)),
          ),
          Text('+${fmtDinero(dineroBono)}', style: AppTheme.stat(size: 18, color: AppColors.gold)),
        ]),
      ),
    );
  }

  Widget _estadisticas() {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Text(_apellido(yo.name), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 15, color: AppTheme.skin.ink))),
        const SizedBox(width: 10),
        Expanded(
          child: Text(_apellido(rival.name),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: AppTheme.display(size: 15, color: AppTheme.rival)),
        ),
      ]),
      const SizedBox(height: 8),
      OctaCard(
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
        child: Column(children: [
          DuelRow('GOLPES', engine.strikesA, engine.strikesB),
          DuelRow('LIMPIOS', engine.sigStrikesA, engine.sigStrikesB),
          DuelRow('DERRIBOS', engine.takedownsA, engine.takedownsB),
          DuelRow('CAÍDAS', engine.knockdownsA, engine.knockdownsB),
          DuelRow('SUMISIÓN', engine.subAttemptsA, engine.subAttemptsB),
          DuelRow('CORTES', engine.cutsA.length, engine.cutsB.length),
        ]),
      ),
    ]);
  }

  /// Qué pasó en cada asalto: es lo que explica las notas de los jueces.
  List<Widget> _asaltos() {
    return [
      AppTheme.sectionHeader(t('roundByRound')),
      for (final ResumenAsalto r in engine.asaltos)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: OctaCard(
            padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Text('ASALTO ${r.numero}', style: AppTheme.display(size: 13)),
                const Spacer(),
                Text(_comoLoVieron(r), style: AppTheme.body(size: 11.5, color: AppColors.muted)),
              ]),
              const SizedBox(height: 6),
              DuelRow('LIMPIOS', r.a.golpes, r.b.golpes),
              DuelRow('DERRIBOS', r.a.derribos, r.b.derribos),
              if (r.a.caidas + r.b.caidas > 0) DuelRow('CAÍDAS', r.a.caidas, r.b.caidas),
              if (r.a.sumisiones + r.b.sumisiones > 0) DuelRow('SUMISIÓN', r.a.sumisiones, r.b.sumisiones),
              for (final Falta f in engine.faltas.where((f) => f.asalto == r.numero))
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${f.castigo == CastigoFalta.punto ? 'Punto menos' : 'Aviso'} a '
                    '${(f.deA ? yo.name : rival.name).trim().split(' ').last}: ${f.tipo.nombre}',
                    style: AppTheme.body(size: 12, color: AppColors.warning),
                  ),
                ),
            ]),
          ),
        ),
    ];
  }

  /// Qué dijeron los tres de este asalto, si llegó a las tarjetas.
  String _comoLoVieron(ResumenAsalto r) {
    final int i = r.numero - 1;
    if (!engine.seLeenTarjetas || i >= engine.roundScoresA.length) return '';
    final Set<int> sentidos = {
      for (int j = 0; j < engine.jueces.length; j++)
        (engine.roundScoresA[i][j] - engine.roundScoresB[i][j]).sign,
    };
    if (sentidos.length > 1) return 'Jueces divididos';
    final int s = sentidos.first;
    if (s == 0) return 'Tablas';
    return 'Los tres con ${(s > 0 ? yo.name : rival.name).trim().split(' ').last}';
  }

  String _apellido(String nombre) => nombre.trim().split(RegExp(r'\s+')).last.toUpperCase();
}
