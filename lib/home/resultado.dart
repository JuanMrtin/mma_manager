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
    ValueChanged<int>? alCobrarElBonus,
    int Function(int ganados)? alViralizar,
    int seguidoresGanados = 0,
    int? rangoAntes,
    String? nota,
    String bono = '',
    int dineroBono = 0,
    NotaDeActuacion? actuacion,
    ({String? rival, String Function(OpcionEntrevista) responder})? entrevista,
    int? tironAntes,
    int tironAhora = 0,
    int taquilla = 0,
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
          alCobrarElBonus: alCobrarElBonus,
          alViralizar: alViralizar,
          seguidoresGanados: seguidoresGanados,
          rangoAntes: rangoAntes,
          nota: nota,
          bono: bono,
          dineroBono: dineroBono,
          actuacion: actuacion,
          entrevista: entrevista,
          tironAntes: tironAntes,
          tironAhora: tironAhora,
          taquilla: taquilla,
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
  final ValueChanged<int>? alCobrarElBonus;

  /// El final viral (anuncio): recibe los seguidores de la pelea y devuelve los de más.
  final int Function(int ganados)? alViralizar;
  final int seguidoresGanados;
  final int? rangoAntes;
  final String? nota;
  final String bono;
  final int dineroBono;
  final NotaDeActuacion? actuacion;
  final ({String? rival, String Function(OpcionEntrevista) responder})? entrevista;
  final int? tironAntes;
  final int tironAhora;
  final int taquilla;
  final String registro;

  const _SecuenciaResultado({
    required this.engine,
    required this.yo,
    required this.rival,
    required this.cinturon,
    required this.cobrado,
    this.alCobrarElBonus,
    this.alViralizar,
    this.seguidoresGanados = 0,
    required this.rangoAntes,
    required this.nota,
    required this.bono,
    required this.dineroBono,
    required this.actuacion,
    required this.entrevista,
    required this.tironAntes,
    required this.tironAhora,
    required this.taquilla,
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
        alCobrarElBonus: widget.alCobrarElBonus,
        alViralizar: widget.alViralizar,
        seguidoresGanados: widget.seguidoresGanados,
        rangoAntes: widget.rangoAntes,
        nota: widget.nota,
        bono: widget.bono,
        dineroBono: widget.dineroBono,
        actuacion: widget.actuacion,
        entrevista: widget.entrevista,
        tironAntes: widget.tironAntes,
        tironAhora: widget.tironAhora,
        taquilla: widget.taquilla,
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

  /// El bonus de la noche, si lo hay.
  final ValueChanged<int>? alCobrarElBonus;
  final int Function(int ganados)? alViralizar;
  final int seguidoresGanados;

  /// Dónde estaba antes de la pelea. null si esta pelea no mueve el ranking.
  final int? rangoAntes;

  final String? nota;
  final String bono;
  final int dineroBono;

  /// La nota de la actuación y el tirón antes y después (lib/actuacion.dart).
  final NotaDeActuacion? actuacion;
  final int? tironAntes;
  final int tironAhora;
  final int taquilla;

  /// El micrófono tras ganar (lib/entrevista.dart), o null.
  final ({String? rival, String Function(OpcionEntrevista) responder})? entrevista;

  /// El récord que esta pelea ha movido: el amateur no cuenta en el profesional.
  final String registro;

  const _PantallaResultado({
    required this.engine,
    required this.yo,
    required this.rival,
    required this.cinturon,
    required this.cobrado,
    this.alCobrarElBonus,
    this.alViralizar,
    this.seguidoresGanados = 0,
    required this.rangoAntes,
    required this.nota,
    required this.bono,
    required this.dineroBono,
    required this.actuacion,
    required this.entrevista,
    required this.tironAntes,
    required this.tironAhora,
    required this.taquilla,
    required this.registro,
  });

  bool get _aDecision => engine.winMethod == 'DEC' || engine.winMethod == 'DRAW';

  /// Un final de los que se ven en las redes: KO, TKO o sumisión.
  bool get _antesDelFinal => !_aDecision && engine.winMethod != 'NC' && engine.winMethod != 'DQ';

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
    final String titular =
        sinResultado ? 'SIN RESULTADO' : (empate ? 'EMPATE' : (ganaste ? 'VICTORIA' : 'DERROTA'));

    return SafeArea(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _cabeceraDelResultado(titular, ganaste, empate || sinResultado),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (sinResultado && engine.motivoSinResultado.isNotEmpty) ...[
                const SizedBox(height: AppSpace.sm),
                Tx(engine.motivoSinResultado, style: AppTheme.body(size: 13, color: AppColors.chalk, height: 1.4)),
                const SizedBox(height: AppSpace.lg),
              ],
              if (nota != null) ...[
                Tx(nota!, style: AppTheme.body(size: 13, color: AppColors.warning)),
                const SizedBox(height: AppSpace.md),
              ],
              if (cinturon != _Cinturon.nada) _bandaCinturon(),
              if (bono.isNotEmpty) _bandaBono(),
              _carrera(),
              if (alCobrarElBonus != null && bonusDeLaNoche(cobrado, ganaste: ganaste) > 0)
                _BonusDeLaNoche(
                    cantidad: bonusDeLaNoche(cobrado, ganaste: ganaste), ganaste: ganaste, alCobrar: alCobrarElBonus!),
              if (alViralizar != null && ganaste && _antesDelFinal)
                RecompensaUnaVez(
                  key: const Key('finalViral'),
                  titulo: 'Que se haga viral',
                  descripcion: 'Tu equipo mueve el vídeo del final por todas las redes: otra vez los seguidores que te '
                      'ha dado esta pelea. Solo tras ganar antes del límite.',
                  premio: 'El doble de seguidores',
                  alCobrar: () {
                    final int n = alViralizar!(seguidoresGanados);
                    sfx(Sfx.success);
                    return '${traducir('El final da la vuelta a las redes')}: +${cifraCorta(n)} ${traducir('seguidores')}';
                  },
                ),
              if (actuacion != null && !sinResultado) _actuacion(actuacion!),
              if (entrevista != null && ganaste) _EntrevistaEnLaJaula(rival: entrevista!.rival, responder: entrevista!.responder),
              // Siempre que haya resultado: un KO rápido también tiene su momento.
              if (!sinResultado) _momentos(context, ganaste),
              // Recuperada de una app cerrada: del combate solo queda el final.
              if (engine.strikesA + engine.strikesB > 0) _estadisticas(),
              if (engine.seLeenTarjetas) ...[
                AppTheme.sectionHeader(t('judgeCards')),
                TarjetaOficial(engine: engine, yo: yo, rival: rival),
                const SizedBox(height: AppSpace.lg),
              ],
              if (engine.asaltos.isNotEmpty) ..._asaltos(),
                ]),
              ),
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

  /// El titular, sobre el fuego si has ganado; si no, sobre la noche.
  Widget _cabeceraDelResultado(String titular, bool ganaste, bool nulo) {
    return SizedBox(
      width: double.infinity,
      child: FondoMarca(
        foco: const Alignment(0, 0.1),
        piel: ganaste ? AppTheme.skin.primary : (nulo ? AppColors.silver : AppColors.faint),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
          child: Column(children: [
            Tx(t('officialResult'), textAlign: TextAlign.center, style: AppTheme.label(size: 11, color: AppColors.silver)),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: TituloMarca(titular,
                    size: 64, color: ganaste ? AppColors.gold : (nulo ? AppColors.chalk : AppColors.cornerRed), maxLines: 1),
              ),
            ),
            const SizedBox(height: 8),
            CintaMarca(_comoAcabo, size: 16, color: ganaste ? AppColors.gold : AppColors.silver),
            const SizedBox(height: 10),
            Tx('contra ${rival.name}',
                textAlign: TextAlign.center, style: AppTheme.body(size: 13.5, color: AppColors.silver)),
          ]),
        ),
      ),
    );
  }

  /// Lo que esta pelea le ha hecho a la carrera.
  Widget _carrera() {
    Widget dato(String valor, String etiqueta, {Color color = AppColors.text}) {
      return Expanded(
        child: Column(children: [
          Tx(valor, maxLines: 1, style: AppTheme.stat(size: 20, color: color)),
          const SizedBox(height: 2),
          Tx(etiqueta, maxLines: 1, style: AppTheme.label(size: 8.5)),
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

  /// La nota de la actuación, desglosada, y lo que ha hecho con el tirón.
  Widget _actuacion(NotaDeActuacion n) {
    final Color c = n.nota >= 8
        ? AppColors.gold
        : (n.nota >= 6 ? AppColors.success : (n.nota >= 4.5 ? AppColors.silver : AppColors.danger));
    Widget barra(String etiqueta, double v) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(children: [
            SizedBox(width: 62, child: Tx(etiqueta, style: AppTheme.label(size: 8.5))),
            Expanded(child: GlowBar(value: v / 10, color: c, height: 5)),
            const SizedBox(width: 8),
            SizedBox(
              width: 26,
              child: Tx(v.toStringAsFixed(1),
                  textAlign: TextAlign.right, style: AppTheme.stat(size: 12, color: AppColors.silver)),
            ),
          ]),
        );
    final int? antes = tironAntes;
    final int cambio = antes == null ? 0 : tironAhora - antes;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.sm),
      child: OctaCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx('NOTA DE LA ACTUACIÓN', style: AppTheme.label(size: 9.5)),
                const SizedBox(height: 3),
                Tx(n.etiqueta.toUpperCase(), style: AppTheme.display(size: 17, color: c)),
              ]),
            ),
            Tx(n.nota.toStringAsFixed(1), style: AppTheme.stat(size: 40, color: c)),
          ]),
          const SizedBox(height: 10),
          barra('ATAQUE', n.ataque),
          barra('DEFENSA', n.defensa),
          barra('CONTROL', n.control),
          barra('FINAL', n.cierre),
          if (antes != null) ...[
            const Divider(height: 18, color: AppColors.border),
            Row(children: [
              const Icon(Icons.groups, size: 16, color: AppColors.muted),
              const SizedBox(width: 8),
              Expanded(
                child: Tx('Tirón con el público: de $antes a $tironAhora (${nombreDelTiron(tironAhora).toLowerCase()})',
                    style: AppTheme.body(size: 12.5, color: AppColors.text)),
              ),
              Tx(cambio == 0 ? '=' : (cambio > 0 ? '+$cambio' : '$cambio'),
                  style: AppTheme.stat(
                      size: 14,
                      color: cambio > 0 ? AppColors.success : (cambio < 0 ? AppColors.danger : AppColors.muted))),
            ]),
            if (taquilla > 0) ...[
              const SizedBox(height: 6),
              Row(children: [
                const Icon(Icons.confirmation_number_outlined, size: 16, color: AppColors.gold),
                const SizedBox(width: 8),
                Expanded(
                  child: Tx('Taquilla por tu tirón', style: AppTheme.body(size: 12.5, color: AppColors.text)),
                ),
                Tx('+${fmtDinero(taquilla)}', style: AppTheme.stat(size: 14, color: AppColors.gold)),
              ]),
            ],
          ],
        ]),
      ),
    );
  }

  /// Lo que se verá en el resumen de la tele (lib/momentos.dart).
  Widget _momentos(BuildContext context, bool ganaste) {
    final List<MomentoClave> ms = momentosClave(
      engine.asaltos,
      rival: _apellido(rival.name)[0] + _apellido(rival.name).substring(1).toLowerCase(),
      comoAcabo: _comoAcabo,
      asaltoFinal: engine.asaltoFinal,
      ganaste: ganaste,
    );
    // Las gradas del resumen, pintadas mientras se lee el resultado.
    ResumenAnimado.prepararElFondo(MediaQuery.sizeOf(context));
    ResumenAnimado.prepararElMovimiento(ms,
        empate: engine.isDraw,
        arma: engine.armaDelFinal,
        vivo: AppMotion.of(context, AppMotion.slow) != Duration.zero);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AppTheme.sectionHeader('Momentos clave'),
        GhostButton(
          key: const Key('verElResumen'),
          label: 'Ver el resumen',
          icon: Icons.play_circle_outline,
          height: 40,
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
            fullscreenDialog: true,
            builder: (_) => ResumenAnimado(
                momentos: ms, yo: yo.name, rival: rival.name, empate: engine.isDraw, arma: engine.armaDelFinal),
          )),
        ),
        const SizedBox(height: AppSpace.sm),
        OctaCard(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          child: Column(children: [
            for (final x in ms)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(
                    width: 30,
                    child: Tx('R${x.asalto}', style: AppTheme.stat(size: 13, color: AppColors.muted)),
                  ),
                  Container(
                    width: 3,
                    height: 18,
                    margin: const EdgeInsets.only(right: 10, top: 1),
                    color: x.tono > 0 ? AppTheme.skin.ink : (x.tono < 0 ? AppTheme.rival : AppColors.border),
                  ),
                  Expanded(child: Tx(x.texto, style: AppTheme.body(size: 13, color: AppColors.text, height: 1.35))),
                ]),
              ),
          ]),
        ),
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
            Tx(titulo.toUpperCase(), style: AppTheme.display(size: 21, color: c)),
            Tx(nombrePeso(yo.weightClass), style: AppTheme.body(size: 12.5, color: AppColors.silver)),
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
            child: Tx(bono.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.display(size: 16, color: AppColors.gold)),
          ),
          Tx('+${fmtDinero(dineroBono)}', style: AppTheme.stat(size: 18, color: AppColors.gold)),
        ]),
      ),
    );
  }

  Widget _estadisticas() {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Tx(_apellido(yo.name), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 15, color: AppTheme.skin.ink))),
        const SizedBox(width: 10),
        Expanded(
          child: Tx(_apellido(rival.name),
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
          DuelRow('LANZADOS', engine.sigLanzadosA, engine.sigLanzadosB),
          DuelRow('DERRIBOS', engine.takedownsA, engine.takedownsB),
          DuelRow('INTENTOS', engine.derribosIntentadosA, engine.derribosIntentadosB),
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
                Tx('ASALTO ${r.numero}', style: AppTheme.display(size: 13)),
                const Spacer(),
                Tx(_comoLoVieron(r), style: AppTheme.body(size: 11.5, color: AppColors.muted)),
              ]),
              const SizedBox(height: 6),
              DuelRow('LIMPIOS', r.a.golpes, r.b.golpes),
              DuelRow('DERRIBOS', r.a.derribos, r.b.derribos),
              if (r.a.caidas + r.b.caidas > 0) DuelRow('CAÍDAS', r.a.caidas, r.b.caidas),
              if (r.a.sumisiones + r.b.sumisiones > 0) DuelRow('SUMISIÓN', r.a.sumisiones, r.b.sumisiones),
              for (final Falta f in engine.faltas.where((f) => f.asalto == r.numero))
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Tx(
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

/// La entrevista en la jaula: tres respuestas, se elige una y queda dicha.
class _EntrevistaEnLaJaula extends StatefulWidget {
  final String? rival;
  final String Function(OpcionEntrevista) responder;

  const _EntrevistaEnLaJaula({required this.rival, required this.responder});

  @override
  State<_EntrevistaEnLaJaula> createState() => _EntrevistaEnLaJaulaState();
}

class _EntrevistaEnLaJaulaState extends State<_EntrevistaEnLaJaula> {
  OpcionEntrevista? _dicha;
  String _titular = '';

  static const Map<OpcionEntrevista, IconData> _iconos = {
    OpcionEntrevista.agradecer: Icons.favorite_border,
    OpcionEntrevista.pedirRival: Icons.record_voice_over,
    OpcionEntrevista.provocar: Icons.campaign,
  };

  @override
  Widget build(BuildContext context) {
    final List<OpcionEntrevista> opciones = [
      OpcionEntrevista.agradecer,
      if (widget.rival != null) OpcionEntrevista.pedirRival,
      OpcionEntrevista.provocar,
    ];
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.sm),
      child: OctaCard(
        key: const Key('entrevistaJaula'),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        border: AppColors.gold.withValues(alpha: 0.5),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const Icon(Icons.mic, size: 18, color: AppColors.gold),
            const SizedBox(width: 8),
            Expanded(child: Tx('LA ENTREVISTA EN LA JAULA', style: AppTheme.label(size: 10, color: AppColors.gold))),
          ]),
          const SizedBox(height: 8),
          if (_dicha == null)
            for (final o in opciones)
              Pressable(
                onTap: () {
                  sfx(Sfx.select);
                  Haptics.seleccion();
                  final String t = widget.responder(o);
                  setState(() {
                    _dicha = o;
                    _titular = t;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  decoration: ShapeDecoration(
                    color: AppColors.card,
                    shape: CorteBorder(cut: AppCut.small, side: const BorderSide(color: AppColors.border)),
                  ),
                  child: Row(children: [
                    Icon(_iconos[o], size: 20, color: AppColors.chalk),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Tx(nombreDeOpcion(o, rival: widget.rival).toUpperCase(),
                            style: AppTheme.display(size: 15)),
                        const SizedBox(height: 2),
                        Tx(detalleDeOpcion(o), style: AppTheme.body(size: 12, color: AppColors.muted)),
                      ]),
                    ),
                  ]),
                ),
              )
          else ...[
            Tx(nombreDeOpcion(_dicha!, rival: widget.rival).toUpperCase(),
                style: AppTheme.display(size: 16, color: AppColors.gold)),
            const SizedBox(height: 4),
            Tx(_titular, style: AppTheme.body(size: 13, color: AppColors.text, height: 1.4)),
          ],
        ]),
      ),
    );
  }
}

/// La bolsa con anuncio: un 25% más de lo cobrado si has ganado y un 20% si has
/// perdido, una vez por pelea.
class _BonusDeLaNoche extends StatefulWidget {
  final int cantidad;
  final bool ganaste;
  final ValueChanged<int> alCobrar;
  const _BonusDeLaNoche({required this.cantidad, required this.ganaste, required this.alCobrar});

  @override
  State<_BonusDeLaNoche> createState() => _BonusDeLaNocheState();
}

class _BonusDeLaNocheState extends State<_BonusDeLaNoche> {
  bool _cobrado = false;

  @override
  Widget build(BuildContext context) {
    final String premio = '+${fmtDinero(widget.cantidad)}';
    final String titulo = widget.ganaste ? 'Bolsa +25%' : 'Bolsa +20%';
    if (_cobrado) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Tx('${traducir(titulo)}: $premio',
            textAlign: TextAlign.center, style: AppTheme.body(size: 13, color: AppColors.success, weight: FontWeight.w700)),
      );
    }
    return BotonDeAnuncio(
      key: const Key('bonusDeLaNoche'),
      titulo: titulo,
      descripcion: widget.ganaste
          ? 'Un 25% más de lo que has cobrado en esta pelea.'
          : 'Un 20% más de lo que has cobrado en esta pelea, aunque hayas perdido.',
      premio: premio,
      alCobrar: () {
        if (_cobrado || !mounted) return;
        sfx(Sfx.coin);
        widget.alCobrar(widget.cantidad);
        setState(() => _cobrado = true);
      },
    );
  }
}
