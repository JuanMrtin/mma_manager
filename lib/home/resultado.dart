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
    List<Carta> cartas = const [],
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
          cartas: cartas,
          manager: widget.manager,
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
  final List<Carta> cartas;
  final Manager manager;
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
    required this.cartas,
    required this.manager,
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
        cartas: widget.cartas,
        manager: widget.manager,
        registro: widget.registro,
      ),
    );
  }
}

/// Las tres páginas del centro de pospelea.
enum _PaginaPospelea { resumen, estadisticas, asaltos }

/// El centro de pospelea: el resultado oficial arriba y, debajo, el resumen,
/// los datos y la pelea asalto a asalto.
class _PantallaResultado extends StatefulWidget {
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
  final List<Carta> cartas;
  final Manager manager;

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
    required this.cartas,
    required this.manager,
    required this.registro,
  });

  @override
  State<_PantallaResultado> createState() => _PantallaResultadoState();
}

class _PantallaResultadoState extends State<_PantallaResultado> {
  _PaginaPospelea _pagina = _PaginaPospelea.resumen;

  FightEngine get engine => widget.engine;
  Fighter get yo => widget.yo;
  Fighter get rival => widget.rival;

  late final bool _soyA = engine.esLadoA(yo);

  /// Hay estadísticas del combate. Una pelea recuperada de una app cerrada
  /// solo trae el final.
  bool get _hayCombate => engine.strikesA + engine.strikesB > 0;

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

  Color get _mio => AppTheme.skin.ink;
  Color get _suyo => AppTheme.rival;

  /// Los asaltos peleados, con el último aunque se cortara antes de la bocina.
  late final List<ResumenAsalto> _todos = [...engine.asaltos, ?engine.asaltoSinTerminar];

  /// Los mismos, vistos desde el jugador.
  late final List<AsaltoVisto> _asaltosVistos = [
    for (final r in _todos) _soyA ? (yo: r.a, rival: r.b) : (yo: r.b, rival: r.a),
  ];

  late final AnalisisDePelea _analisis = () {
    final (List<int> dados, List<int> recibidos) = engine.zonasDe(yo);
    final bool ganaste = engine.wonBy(yo);
    final bool empate = engine.isDraw || engine.winMethod == 'NC';
    return analizarPelea(
      s: engine.estadisticasDe(yo),
      asaltos: _asaltosVistos,
      gane: ganaste,
      perdi: !ganaste && !empate,
      antesDelLimite: _antesDelFinal,
      asaltoFinal: engine.asaltoFinal,
      zonas: dados,
      zonasRecibidas: recibidos,
      cortesSuyos: (_soyA ? engine.cutsB : engine.cutsA).length,
      cortesMios: (_soyA ? engine.cutsA : engine.cutsB).length,
      puntosQuitados: _soyA ? engine.puntosQuitadosA : engine.puntosQuitadosB,
      avisos: engine.faltas.where((f) => f.deA == _soyA && f.castigo == CastigoFalta.aviso).length,
    );
  }();

  @override
  Widget build(BuildContext context) {
    final bool empate = engine.isDraw;
    final bool ganaste = engine.wonBy(yo);
    final bool sinResultado = engine.winMethod == 'NC';
    final String titular =
        sinResultado ? 'SIN RESULTADO' : (empate ? 'EMPATE' : (ganaste ? 'VICTORIA' : 'DERROTA'));

    final List<Widget> contenido = switch (_pagina) {
      _PaginaPospelea.resumen => _resumen(context, ganaste, sinResultado),
      _PaginaPospelea.estadisticas => _estadisticas(),
      _PaginaPospelea.asaltos => _asaltos(),
    };

    return SafeArea(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _cabeceraDelResultado(titular, ganaste, empate || sinResultado),
        _pestanas(),
        Expanded(
          child: ListView(
            key: PageStorageKey<_PaginaPospelea>(_pagina),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: contenido,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: CtaButton(label: 'Continuar', siguiente: true, onPressed: () => Navigator.of(context).pop()),
        ),
      ]),
    );
  }

  /// El titular sobre la noche: la foto de quien celebra si has ganado, la del
  /// golpe si no, con el color de tu promotora o en gris. Debajo, los dos
  /// nombres como en un marcador.
  Widget _cabeceraDelResultado(String titular, bool ganaste, bool nulo) {
    Widget nombre(String n, TextAlign a) => Expanded(
          child: Tx(_apellido(n),
              textAlign: a,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.display(size: 15, color: AppColors.text)),
        );
    return SizedBox(
      width: double.infinity,
      child: FondoMarca(
        foco: const Alignment(0, 0.1),
        noche: true,
        foto: AssetImage(rutaDeEscena(ganaste ? Escena.celebra : Escena.golpe, rival.name)),
        piel: ganaste ? AppTheme.skin.primary : (nulo ? AppColors.silver : AppColors.faint),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(children: [
            Tx(t('officialResult'), textAlign: TextAlign.center, style: AppTheme.label(size: 10, color: AppColors.silver)),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: TituloMarca(titular,
                    size: 50, color: ganaste ? AppColors.gold : (nulo ? AppColors.chalk : AppColors.cornerRed), maxLines: 1),
              ),
            ),
            const SizedBox(height: 4),
            CintaMarca(_comoAcabo, size: 14, color: ganaste ? AppColors.gold : AppColors.silver),
            const SizedBox(height: 8),
            Row(children: [
              Container(width: 4, height: 16, color: _mio),
              const SizedBox(width: 6),
              nombre(yo.name, TextAlign.left),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Tx('contra', style: AppTheme.body(size: 12, color: AppColors.silver)),
              ),
              nombre(rival.name, TextAlign.right),
              const SizedBox(width: 6),
              Container(width: 4, height: 16, color: _suyo),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _pestanas() {
    Widget una(_PaginaPospelea p, String texto, IconData icono) => Expanded(
          child: ChipCinta(texto,
              key: Key('pospelea_${p.name}'),
              icono: icono,
              elegida: _pagina == p,
              onTap: () {
                if (_pagina != p) setState(() => _pagina = p);
              }),
        );
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(children: [
        una(_PaginaPospelea.resumen, 'Resumen', Icons.summarize_outlined),
        const SizedBox(width: 6),
        una(_PaginaPospelea.estadisticas, 'Datos', Icons.bar_chart),
        const SizedBox(width: 6),
        una(_PaginaPospelea.asaltos, 'Asaltos', Icons.timer_outlined),
      ]),
    );
  }

  // ── RESUMEN ────────────────────────────────────────────────────────────

  List<Widget> _resumen(BuildContext context, bool ganaste, bool sinResultado) {
    final w = widget;
    return [
      if (sinResultado && engine.motivoSinResultado.isNotEmpty) ...[
        Tx(engine.motivoSinResultado, style: AppTheme.body(size: 13, color: AppColors.chalk, height: 1.4)),
        const SizedBox(height: AppSpace.lg),
      ],
      if (w.nota != null) ...[
        Tx(w.nota!, style: AppTheme.body(size: 13, color: AppColors.warning)),
        const SizedBox(height: AppSpace.md),
      ],
      if (w.cinturon != _Cinturon.nada) _bandaCinturon(),
      if (w.bono.isNotEmpty) _bandaBono(),
      _carrera(),
      if (w.alCobrarElBonus != null && bonusDeLaNoche(w.cobrado, ganaste: ganaste) > 0)
        _BonusDeLaNoche(
            cantidad: bonusDeLaNoche(w.cobrado, ganaste: ganaste), ganaste: ganaste, alCobrar: w.alCobrarElBonus!),
      if (w.alViralizar != null && ganaste && _antesDelFinal)
        RecompensaUnaVez(
          key: const Key('finalViral'),
          titulo: 'Que se haga viral',
          descripcion: 'Tu equipo mueve el vídeo del final por todas las redes: otra vez los seguidores que te '
              'ha dado esta pelea. Solo tras ganar antes del límite.',
          premio: 'El doble de seguidores',
          alCobrar: () {
            final int n = w.alViralizar!(w.seguidoresGanados);
            sfx(Sfx.success);
            return '${traducir('El final da la vuelta a las redes')}: +${cifraCorta(n)} ${traducir('seguidores')}';
          },
        ),
      if (!sinResultado && _hayCombate) ...[
        const SizedBox(height: AppSpace.sm),
        AppTheme.sectionHeader('Lo que dejó la pelea'),
        TarjetaDePuntos(_analisis, key: const Key('positivosNegativos')),
      ],
      if (w.actuacion != null && !sinResultado) _actuacion(w.actuacion!),
      if (w.cartas.isNotEmpty) CartasGanadas(manager: w.manager, cartas: w.cartas),
      if (w.entrevista != null && ganaste)
        _EntrevistaEnLaJaula(rival: w.entrevista!.rival, responder: w.entrevista!.responder),
      // Siempre que haya resultado: un KO rápido también tiene su momento.
      if (!sinResultado) _momentos(context, ganaste),
    ];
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
    final int? antes = widget.rangoAntes;

    return OctaCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
      child: Row(children: [
        dato(widget.registro, 'RÉCORD'),
        if (antes != null)
          dato(
            antes == yo.rank ? puesto(yo.rank) : '${puesto(antes)} a ${puesto(yo.rank)}',
            'RANKING',
            color: antes == yo.rank ? AppColors.text : (yo.rank < antes ? AppColors.success : AppColors.danger),
          ),
        dato(fmtDinero(widget.cobrado), 'COBRADO', color: widget.cobrado < 0 ? AppColors.danger : AppColors.gold),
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
    final int? antes = widget.tironAntes;
    final int cambio = antes == null ? 0 : widget.tironAhora - antes;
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
                child: Tx(
                    'Tirón con el público: de $antes a ${widget.tironAhora} '
                    '(${nombreDelTiron(widget.tironAhora).toLowerCase()})',
                    style: AppTheme.body(size: 12.5, color: AppColors.text)),
              ),
              Tx(cambio == 0 ? '=' : (cambio > 0 ? '+$cambio' : '$cambio'),
                  style: AppTheme.stat(
                      size: 14,
                      color: cambio > 0 ? AppColors.success : (cambio < 0 ? AppColors.danger : AppColors.muted))),
            ]),
            if (widget.taquilla > 0) ...[
              const SizedBox(height: 6),
              Row(children: [
                const Icon(Icons.confirmation_number_outlined, size: 16, color: AppColors.gold),
                const SizedBox(width: 8),
                Expanded(
                  child: Tx('Taquilla por tu tirón', style: AppTheme.body(size: 12.5, color: AppColors.text)),
                ),
                Tx('+${fmtDinero(widget.taquilla)}', style: AppTheme.stat(size: 14, color: AppColors.gold)),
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
    // En vídeo, los que se ven con la opción de Ajustes (en 3D, nada del
    // suelo sin final); en la lista, todos.
    final List<MomentoClave> enVideo = ResumenAnimado.losQueSeVen(ms, arma: engine.armaDelFinal);
    ResumenAnimado.prepararElMovimiento(enVideo,
        empate: engine.isDraw,
        arma: engine.armaDelFinal,
        vivo: AppMotion.of(context, AppMotion.slow) != Duration.zero,
        soloPunos: engine.soloPunos);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AppTheme.sectionHeader('Momentos clave'),
        if (enVideo.isNotEmpty) GhostButton(
          key: const Key('verElResumen'),
          label: 'Ver el resumen',
          icon: Icons.play_circle_outline,
          height: 40,
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
            fullscreenDialog: true,
            builder: (_) => ResumenAnimado(
                momentos: enVideo,
                yo: yo.name,
                rival: rival.name,
                empate: engine.isDraw,
                arma: engine.armaDelFinal,
                soloPunos: engine.soloPunos),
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
                    color: x.tono > 0 ? _mio : (x.tono < 0 ? _suyo : AppColors.border),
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
    final bool perdido = widget.cinturon == _Cinturon.perdido;
    final Color c = perdido ? AppColors.danger : AppColors.gold;
    final String titulo = switch (widget.cinturon) {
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
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: OctaCard(
        border: AppColors.gold.withValues(alpha: 0.6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(children: [
          const Icon(Icons.star, color: AppColors.gold, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Tx(widget.bono.toUpperCase(),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 16, color: AppColors.gold)),
          ),
          Tx('+${fmtDinero(widget.dineroBono)}', style: AppTheme.stat(size: 18, color: AppColors.gold)),
        ]),
      ),
    );
  }

  // ── DATOS ──────────────────────────────────────────────────────────────

  static const String _sinCombate = 'La pelea se cerró sin ti delante: de ella solo queda el final.';

  List<Widget> _estadisticas() {
    if (!_hayCombate) return const [EmptyNote(icono: Icons.bar_chart, texto: _sinCombate)];
    final EstadisticasPelea s = engine.estadisticasDe(yo);
    final (List<int> dados, List<int> recibidos) = engine.zonasDe(yo);
    final int golpesMios = _soyA ? engine.strikesA : engine.strikesB;
    final int golpesSuyos = _soyA ? engine.strikesB : engine.strikesA;
    final int cortesQueLeHice = (_soyA ? engine.cutsB : engine.cutsA).length;
    final int cortesQueMeHizo = (_soyA ? engine.cutsA : engine.cutsB).length;
    final int control = s.controlSeg + s.controlSegRival;
    return [
      _nombres(),
      const SizedBox(height: 8),
      OctaCard(
        key: const Key('datosDeLaPelea'),
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
        child: Column(children: [
          DuelRow('GOLPES', golpesMios, golpesSuyos),
          DuelRow('LIMPIOS', s.golpes, s.golpesRival),
          DuelRow('LANZADOS', s.golpesLanzados, s.golpesLanzadosRival),
          DuelRow('DERRIBOS', s.derribos, s.derribosRival),
          DuelRow('INTENTOS', s.derribosIntentados, s.derribosIntentadosRival),
          DuelRow('CAÍDAS', s.caidas, s.caidasRival),
          DuelRow('SUMISIÓN', s.sumisiones, s.sumisionesRival),
          DuelRow('CORTES', cortesQueLeHice, cortesQueMeHizo),
        ]),
      ),
      AppTheme.sectionHeader('Precisión'),
      OctaCard(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
        child: Column(children: [
          AnillosDePorcentaje(
            etiqueta: 'GOLPES LIMPIOS',
            mio: porcentaje(s.golpes, s.golpesLanzados),
            suyo: porcentaje(s.golpesRival, s.golpesLanzadosRival),
            detalleMio: '${s.golpes} de ${s.golpesLanzados}',
            detalleSuyo: '${s.golpesRival} de ${s.golpesLanzadosRival}',
            colorMio: _mio,
            colorSuyo: _suyo,
          ),
          const Divider(height: 18, color: AppColors.border),
          AnillosDePorcentaje(
            etiqueta: 'DERRIBOS',
            mio: porcentaje(s.derribos, s.derribosIntentados),
            suyo: porcentaje(s.derribosRival, s.derribosIntentadosRival),
            detalleMio: '${s.derribos} de ${s.derribosIntentados}',
            detalleSuyo: '${s.derribosRival} de ${s.derribosIntentadosRival}',
            colorMio: _mio,
            colorSuyo: _suyo,
          ),
        ]),
      ),
      AppTheme.sectionHeader('Dónde entraron los golpes'),
      OctaCard(
        key: const Key('siluetasDeGolpes'),
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: SiluetaDeGolpes(titulo: 'LOS QUE DISTE', zonas: dados, color: _mio)),
          Container(width: 1, height: 160, color: AppColors.border, margin: const EdgeInsets.symmetric(horizontal: 8)),
          Expanded(child: SiluetaDeGolpes(titulo: 'LOS QUE RECIBISTE', zonas: recibidos, color: _suyo)),
        ]),
      ),
      if (control > 0) ...[
        AppTheme.sectionHeader('Control en el suelo'),
        OctaCard(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          child: Column(children: [
            Row(children: [
              Tx(textoControl(s.controlSeg), style: AppTheme.stat(size: 18, color: _mio)),
              const Spacer(),
              Tx(textoControl(s.controlSegRival), style: AppTheme.stat(size: 18, color: _suyo)),
            ]),
            const SizedBox(height: 6),
            Row(children: [
              if (s.controlSeg > 0) Expanded(flex: s.controlSeg, child: Container(height: 8, color: _mio)),
              if (s.controlSeg > 0 && s.controlSegRival > 0) const SizedBox(width: 2),
              if (s.controlSegRival > 0) Expanded(flex: s.controlSegRival, child: Container(height: 8, color: _suyo)),
            ]),
          ]),
        ),
      ],
    ];
  }

  Widget _nombres() => Row(children: [
        Expanded(
            child: Tx(_apellido(yo.name),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 15, color: _mio))),
        const SizedBox(width: 10),
        Expanded(
          child: Tx(_apellido(rival.name),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: AppTheme.display(size: 15, color: _suyo)),
        ),
      ]);

  // ── ASALTOS ────────────────────────────────────────────────────────────

  List<Widget> _asaltos() {
    if (_todos.isEmpty) return const [EmptyNote(icono: Icons.timer_outlined, texto: _sinCombate)];
    final List<BarraDeAsalto> barras = [
      for (int i = 0; i < _todos.length; i++) _barra(i),
    ];
    return [
      AppTheme.sectionHeader('Golpes limpios por asalto'),
      OctaCard(
        key: const Key('graficaDeAsaltos'),
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
        child: Column(children: [
          GraficaDeAsaltos(asaltos: barras, colorMio: _mio, colorSuyo: _suyo),
          const SizedBox(height: 8),
          LeyendaDeAsaltos(yo: _apellido(yo.name), rival: _apellido(rival.name), colorMio: _mio, colorSuyo: _suyo),
        ]),
      ),
      if (engine.seLeenTarjetas) ...[
        AppTheme.sectionHeader(t('judgeCards')),
        TarjetaOficial(engine: engine, yo: yo, rival: rival),
        const SizedBox(height: AppSpace.lg),
      ],
      AppTheme.sectionHeader(t('roundByRound')),
      for (int i = 0; i < _todos.length; i++) _tarjetaDelAsalto(i),
    ];
  }

  BarraDeAsalto _barra(int i) {
    final AsaltoVisto v = _asaltosVistos[i];
    final int numero = _todos[i].numero;
    final (int? ganador, bool divididos) = _quienSeLoLlevo(numero);
    return (
      numero: numero,
      mios: v.yo.golpes,
      suyos: v.rival.golpes,
      caidasMias: v.yo.caidas,
      caidasSuyas: v.rival.caidas,
      derribosMios: v.yo.derribos,
      derribosSuyos: v.rival.derribos,
      ganador: ganador,
      divididos: divididos,
      acabo: _acaboEn(numero),
    );
  }

  Widget _tarjetaDelAsalto(int i) {
    final AsaltoVisto v = _asaltosVistos[i];
    final int numero = _todos[i].numero;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: OctaCard(
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Tx('ASALTO $numero', style: AppTheme.display(size: 13)),
            const SizedBox(width: 10),
            Expanded(
              child: Tx(_comoLoVieron(numero),
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            ),
          ]),
          const SizedBox(height: 6),
          DuelRow('LIMPIOS', v.yo.golpes, v.rival.golpes),
          DuelRow('DERRIBOS', v.yo.derribos, v.rival.derribos),
          if (v.yo.caidas + v.rival.caidas > 0) DuelRow('CAÍDAS', v.yo.caidas, v.rival.caidas),
          if (v.yo.sumisiones + v.rival.sumisiones > 0) DuelRow('SUMISIÓN', v.yo.sumisiones, v.rival.sumisiones),
          for (final Falta f in engine.faltas.where((f) => f.asalto == numero))
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Tx(
                '${f.castigo == CastigoFalta.punto ? 'Punto menos' : 'Aviso'} a '
                '${(f.deA == _soyA ? yo.name : rival.name).trim().split(' ').last}: ${f.tipo.nombre}',
                style: AppTheme.body(size: 12, color: AppColors.warning),
              ),
            ),
        ]),
      ),
    );
  }

  /// La pelea acabó dentro de este asalto, antes de la bocina.
  bool _acaboEn(int numero) => _antesDelFinal && numero == engine.asaltoFinal;

  /// Quién se llevó el asalto en las tres tarjetas, aunque la pelea no
  /// llegara a leerlas: 1 tú, -1 él, 0 tablas; null si no se puntuó o los
  /// jueces no coincidieron.
  (int?, bool) _quienSeLoLlevo(int numero) {
    final int i = numero - 1;
    if (i >= engine.roundScoresA.length) return (null, false);
    final Set<int> sentidos = {
      for (int j = 0; j < engine.jueces.length; j++) (engine.roundScoresA[i][j] - engine.roundScoresB[i][j]).sign,
    };
    if (sentidos.length > 1) return (null, true);
    final int s = sentidos.first;
    return (_soyA ? s : -s, false);
  }

  /// Qué dijeron los tres de este asalto, si llegó a las tarjetas.
  String _comoLoVieron(int numero) {
    if (_acaboEn(numero)) return 'Aquí se acabó';
    final (int? g, bool divididos) = _quienSeLoLlevo(numero);
    if (divididos) return 'Jueces divididos';
    if (g == null) return '';
    if (g == 0) return 'Tablas';
    return 'Los tres con ${(g > 0 ? yo.name : rival.name).trim().split(' ').last}';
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
