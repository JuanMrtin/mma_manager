part of '../home_screen.dart';

/// INICIO: el bucle del juego. Todo lo que hay que hacer hoy, a la vista y sin
/// scrollear; solo una oferta de liga o de representante alarga la página.
///
/// Reglas que vienen de jugarlo con el dueño delante, y que no se tocan:
///  · Nada de popups: los eventos y sus consecuencias van en su tarjeta, con el
///    resto atenuado y bloqueado detrás.
///  · Ningún aviso al entrenar.
///  · La barra de fatiga se pinta siempre, aunque marque 0%, para que el botón
///    de avanzar no cambie de sitio entre un día y el siguiente.
/// La foto del entrenamiento: la misma en el Inicio y en el Gimnasio, con
/// campamento y sin él (el jugador, diciembre de 2026: "que no cambie").
const int kFotoDelEntreno = 2;

extension _FotoDelEntreno on _HomeScreenState {
  /// La del gimnasio; viviendo de otro deporte, una de ese deporte.
  Object get _fotoDelEntreno => widget.manager.entrenando ? kFotoDelEntreno : widget.manager.deportePrincipal ?? kFotoDelEntreno;
}

extension _TabInicio on _HomeScreenState {
  Widget _tabInicio() {
    final m = widget.manager;
    final f = m.currentFighter;
    final int semanas = m.weeksUntilFight();
    final bool diaDePelea = m.scheduledFight != null && semanas <= 0;
    final bool bloqueado = m.pendingEvent != null || _resultadoTexto.isNotEmpty || m.clausulaPendiente;

    return SingleChildScrollView(
      controller: _desliza[0],
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (m.pendingEvent != null) TutorialAncla(AnclaTutorial.suceso, margen: kMargenDeTarjeta, child: _buildPendingEventCard()),
        if (m.clausulaPendiente && m.pendingEvent == null) _tarjetaClausulaDeCampeon(),
        _buildOutcomeCard(),
        // El día de pelea de alguien de tu establo: decides quién va a su esquina.
        if (m.entrenando && m.pendingEvent == null) ..._peleasDelEstabloDeHoy(),
        // Tu promotora, en el mismo calendario: la noche del evento y lo que falta.
        if (m.pendingEvent == null) ..._tuEventoEnElGimnasio(),
        Opacity(
          opacity: bloqueado ? 0.3 : 1.0,
          child: IgnorePointer(
            ignoring: bloqueado,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              // Entrenando, arriba estás tú, no un peleador.
              if (m.entrenando)
                TutorialAncla(AnclaTutorial.tuEstado, margen: kMargenDeTarjeta, child: _cabeceraDelEntrenador())
              else ...[
                _miDeporte == null ? _tiraPeleador(f) : _tiraDeTuDeporte(f, _miDeporte!),
                TutorialAncla(AnclaTutorial.tuEstado, margen: kMargenDeTarjeta, child: _medidores()),
              ],
              if (TarjetaDelEquipo.hayAlgo(m))
                TarjetaDelEquipo(manager: m, alVolver: () {
                  _recarga(() {});
                  _autoSave();
                }),
              if (m.currentLeagueOffer != null) TutorialAncla(AnclaTutorial.oferta, margen: kMargenDeTarjeta, child: _buildLeagueOfferCard()),
              if (_showMoneyAdCard) _buildMoneyAdCard(),
              if (m.currentOffer != null) _buildFightOfferCard(),
              if (_miDeporte != null) ..._ofertasDeTuDeporte(),
              if (_miDeporte != null && m.universo.oferta != null)
                FilaLinea(
                  key: const Key('verLaOferta'),
                  titulo: 'La jaula te quiere',
                  detalle: 'Hay un contrato encima de la mesa',
                  icono: Icons.edit_document,
                  color: AppColors.gold,
                  margin: const EdgeInsets.only(bottom: AppSpace.sm),
                  onTap: () => _abrirDeportes(pagina: PaginaDeDeportes.tuya),
                ),
              if (m.pendingAgentOffer != null) _buildAgentOfferNotifCard(),
              if (m.pendingAgentRenewalOffer != null) _buildAgentRenewalNotifCard(),
              if (m.isInKots) _buildKotsBanner(),
              if (m.enGrandPrix) _bandaTorneo(),
              if (m.reality != null) _bandaReality(),
              if (m.nacional != null) _bandaNacional(),
              if (_haySegunda && SaveGame.aTiempoDeRepetir(m) && !diaDePelea) _filaSegundaOportunidad(),
              if (m.suspendido && m.scheduledFight == null) _tarjetaSuspension(),
              // Lo que toca ahora, antes que nada de lo que solo informa.
              if (!diaDePelea)
                if (m.pasoQueToca case final p?) _tarjetaDePasos(p),
              if (m.scheduledFight != null) ...[
                TutorialAncla(AnclaTutorial.cartel, margen: kMargenDeTarjeta, child: _cartelProximaPelea(diaDePelea, semanas)),
                if (m.segundaFecha case final s?) _filaDeLaSegunda(s),
              ] else if (m.suspendido)
                const SizedBox.shrink()
              else if (m.fightsLeftOnContract > 0 && m.currentOffer == null) ...[
                // Entrenando, cómo está cada uno va en su fila de «Esta semana».
                // Parado en casa no se espera ninguna llamada: lo dice su panel.
                if (!m.entrenando && m.injuredWeeks <= 0 && (m.parado == null || m.parado!.lejos))
                _notaEstado(m.mesesLejos > 0 ? Icons.terrain : (m.parado != null ? Icons.event_busy : Icons.hourglass_empty),
                    m.mesesLejos > 0
                        ? 'Estás en las montañas. Hasta que vuelvas no habrá peleas.'
                        : (m.parado != null ? 'Hasta que vuelvas no habrá peleas.' : t('waitingCall')),
                    detalle: m.mesesLejos > 0
                        ? (m.mesesLejos == 1 ? 'Vuelves en un mes' : 'Vuelves en ${m.mesesLejos} meses')
                        : m.currentLeague == null
                        ? null
                        // Dos trozos pegados: el segundo, traducido por su lado.
                        : '${m.currentLeague!.siglas} · ${traducir(m.fightsLeftOnContract == 1 ? 'queda 1 pelea de contrato' : 'quedan ${m.fightsLeftOnContract} peleas de contrato')}'),
                if (m.puedesLlamarAlAgente)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: BotonDeAnuncio(
                      key: const Key('llamarAlAgente'),
                      titulo: m.entrenando ? 'Pelea para ${f.name.split(' ').first}' : 'Que te busque pelea',
                      descripcion: m.entrenando
                          ? 'Mueves el teléfono y llega una oferta de pelea para tu pupilo principal. Una vez al mes.'
                          : 'Llega una oferta de pelea sin esperar más. Una vez al mes.',
                      premio: 'una oferta ya',
                      alCobrar: () {
                        _recarga(() => m.llamarAlAgente());
                        _postActionChecks();
                      },
                    ),
                  ),
              ]
              else if (m.viveDeOtroDeporte)
                _loSiguienteDeTuDeporte()
              else if (m.fightsLeftOnContract <= 0 && m.currentLeagueOffer == null && !m.entrenando)
                _notaEstado(Icons.work_off, m.avancesSinNadie < 14
                    ? 'Eres agente libre. Avanza días para recibir ofertas de ligas.'
                    : 'Con este récord llaman pocas promotoras. Sigue entrenando: alguna de las pequeñas te dará otra oportunidad.')
              else if (m.fightsLeftOnContract > 0 && m.money < -1000 && m.scheduledFight == null && m.currentOffer == null && m.isProfessional && !m.entrenando)
                _notaEstado(Icons.money_off, 'Con deudas, tu promotora tarda más en ponerte pelea.'),
              if (m.entrenando) TutorialAncla(AnclaTutorial.semana, margen: const EdgeInsets.only(top: AppSpace.md), child: _tarjetaGimnasioDeLaSemana()),
              _panelAccion(diaDePelea, semanas),
              if (m.entrenando) _tarjetaAgendaDelEstablo(),
              if (m.entrenando && m.parteDelGimnasio.isNotEmpty) _tarjetaParteDelGimnasio(),
              if (m.objetivos.isNotEmpty) TutorialAncla(AnclaTutorial.objetivos, margen: const EdgeInsets.only(top: 10), child: _tiraObjetivos()),
              if (m.entrenador != null) _filaFueraDelGimnasio(),
            ]),
          ),
        ),
      ]),
    );
  }

  /// Tu promotora desde el gimnasio: la noche del evento (se vive pelea a
  /// pelea) o cuántos días faltan. El tiempo es el mismo para todo.
  List<Widget> _tuEventoEnElGimnasio() {
    final m = widget.manager;
    final EventoProgramado? e = m.eventoProgramado;
    if (m.esNocheDeEvento) {
      return [
        PanelCard(
          key: const Key('nocheDeEventoEnElGimnasio'),
          etiqueta: 'Noche de evento',
          foto: Escena.pabellon,
          fotoClave: 1,
          icono: Icons.stadium,
          acento: AppColors.danger,
          children: [
            Tx(m.nocheEnCurso?.evento.nombre ?? e?.nombre ?? '', style: AppTheme.display(size: 24)),
            Tx('Esta noche pelea tu promotora. Vívela pelea a pelea: si pelean los tuyos, eliges esquina.',
                style: AppTheme.body(size: 12, color: AppColors.silver)),
            const SizedBox(height: 8),
            CtaButton(
              key: const Key('vivirLaNocheDesdeElGimnasio'),
              label: 'Vivir la noche',
              icon: Icons.play_arrow,
              onPressed: _vivirLaNocheDesdeElGimnasio,
            ),
          ],
        ),
      ];
    }
    if (e == null) return const [];
    final int faltan = m.diasParaElEvento ?? 0;
    return [
      FilaLinea(
        key: const Key('tuEventoEnElGimnasio'),
        titulo: '${e.nombre} · ${traducir('en')} $faltan ${traducir('días')}',
        detalle: '${e.ciudad} · ${traducir('el tiempo pasa con el gimnasio')}',
        icono: Icons.event_available,
        onTap: () => _irAlRol(Rol.promotora),
      ),
    ];
  }

  /// Las peleas de tu establo que son hoy: vas tú a su esquina (se juega en la
  /// pantalla de combate) o va tu ayudante (se disputa sola).
  List<Widget> _peleasDelEstabloDeHoy() {
    final m = widget.manager;
    return [
      for (final p in m.peleasDelEstabloHoy)
        PanelCard(
          key: Key('hoyEstablo-${p.peleador}'),
          etiqueta: p.titulo ? 'Por el título' : 'Día de pelea',
          icono: p.titulo ? Icons.emoji_events : Icons.sports_mma,
          acento: p.titulo ? AppColors.gold : AppColors.danger,
          children: [
            Tx('${p.peleador} vs ${p.rival}',
                style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w700)),
            Tx('${_siglasDeLiga(p.liga)} · ${p.titulo ? traducir('a cinco asaltos') : traducir('a tres asaltos')} · '
                '${traducir('tu parte')}: ${fmtDinero(p.parteTuya(gana: false))}-${fmtDinero(p.parteTuya(gana: true))}',
                style: AppTheme.body(size: 12, color: AppColors.silver)),
            const SizedBox(height: 6),
            Tx(
                m.puedesIrALaEsquina(p)
                    ? 'En su esquina das tú las órdenes y los consejos entre asaltos. Si mandas a tu ayudante, se pelea sola.'
                    : 'Tu pupilo principal pelea hoy: a esta esquina va tu ayudante.',
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            const SizedBox(height: 8),
            Row(children: [
              if (m.puedesIrALaEsquina(p)) ...[
                Expanded(
                  child: CtaButton(
                    key: Key('irALaEsquina-${p.peleador}'),
                    label: 'Ir a su esquina',
                    height: 40,
                    onPressed: () => _irALaEsquinaDelEstablo(p),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: GhostButton(
                  key: Key('ayudante-${p.peleador}'),
                  label: 'Que vaya tu ayudante',
                  height: 40,
                  onPressed: () async {
                    final String r = m.resolverPeleaDelEstablo(p);
                    await _autoSave();
                    if (mounted) _recarga(() => _avisar(r));
                  },
                ),
              ),
            ]),
          ],
        ),
    ];
  }

  /// Vas a la esquina de alguien de tu establo: la pelea se juega en la
  /// pantalla de combate y luego se apunta en el mundo.
  Future<void> _irALaEsquinaDelEstablo(PeleaDelEstablo p) async {
    final m = widget.manager;
    final Fighter? suyo = m.delMundo(p.peleador), rival = m.delMundo(p.rival);
    if (suyo == null || rival == null) {
      _recarga(() => _avisar(m.resolverPeleaDelEstablo(p)));
      return;
    }
    final Object? fin = await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => FightScreen(
        playerFighter: suyo,
        momentosEnVideo: true,
        opponentFighter: rival,
        cornerman: m.esquinaDeLaPelea,
        recinto: Recinto.deLiga(availableLeagues.where((l) => l.acronym == p.liga).firstOrNull),
        cartel: '${_siglasDeLiga(p.liga)}  ·  ${p.titulo ? traducir('Por el título') : '${traducir('Esquina de')} ${suyo.name}'}',
        asaltos: p.titulo ? 5 : 3,
        obediencia: m.obedienciaDelPupilo,
        entrenador: m.entrenador?.nombre,
        entrenadorRival: m.entrenadorDelRival(rival).nombre,
        factorLesiones: m.opciones.factorLesiones,
      ),
    ));
    if (!mounted || fin is! FightEngine || !fin.isFinished) return;
    final String r = m.resolverPeleaDelEstablo(p, jugada: fin);
    await _autoSave();
    if (mounted) _recarga(() => _avisar(r));
  }

  /// Lo que viene en tu establo: las próximas fechas de los tuyos.
  Widget _tarjetaAgendaDelEstablo() {
    final m = widget.manager;
    final List<PeleaDelEstablo> proximas = [for (final p in m.agendaDelEstablo) if (p.avance > m.currentAbsWeek) p];
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: PanelCard(
        key: const Key('agendaDelEstablo'),
        etiqueta: 'Agenda del establo',
        icono: Icons.event_note,
        extra: '${1 + m.companeros.length} ${traducir('peleadores')}',
        margin: EdgeInsets.zero,
        children: [
          if (m.companeros.isEmpty)
            Tx('Solo entrenas a tu pupilo principal. En la pestaña del establo puedes fichar promesas.',
                style: AppTheme.body(size: 12.5, color: AppColors.muted))
          else if (proximas.isEmpty)
            Tx('Nadie más del establo tiene fecha. Sus promotoras les buscan rival.',
                style: AppTheme.body(size: 12.5, color: AppColors.muted)),
          for (final p in proximas.take(4))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                Icon(p.titulo ? Icons.emoji_events : Icons.circle, size: p.titulo ? 15 : 7,
                    color: p.titulo ? AppColors.gold : AppColors.muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Tx('${p.peleador} vs ${p.rival}',
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(size: 12.5, color: AppColors.text, weight: FontWeight.w600)),
                ),
                const SizedBox(width: 8),
                Tx('${_siglasDeLiga(p.liga)} · ${m.diasHasta(p)} ${traducir('días')}',
                    style: AppTheme.body(size: 11.5, color: AppColors.silver)),
              ]),
            ),
          const SizedBox(height: 8),
          GhostButton(
            key: const Key('verElEstablo'),
            label: 'Ver el establo',
            icon: Icons.groups,
            height: 36,
            onPressed: () => _onItemTapped(1),
          ),
        ],
      ),
    );
  }

  /// La mesa, tu promotora y tu agencia (lib/despues.dart), mientras entrenas.
  Widget _filaFueraDelGimnasio() {
    final m = widget.manager;
    final SegundaVida? v = m.segundaVida;
    final List<String> partes = [
      if (v?.mesa?.activa ?? false) traducir('comentarista'),
      if (v?.promotora?.activa ?? false) v!.promotora!.siglas,
      if (v?.agencia?.activa ?? false) '${v!.agencia!.representados.length} ${traducir('representados')}',
    ];
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: FilaLinea(
        key: const Key('filaFueraDelGimnasio'),
        titulo: 'Fuera del gimnasio',
        detalle: partes.isEmpty ? traducir('Comentarista, promotor o mánager, a la vez que entrenas.') : partes.join(' · '),
        icono: Icons.business_center,
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => DespuesScreen(manager: m, desdeElGimnasio: true)))
            .then((_) => _recarga(() {})),
      ),
    );
  }

  /// Rótulo de televisión: quién eres, dónde estás y cómo vienes.
  Widget _tiraPeleador(Fighter f) {
    final bool campeon = f.rank == 0;
    final bool entrenando = widget.manager.entrenando;
    // Entrenando, este es tu pupilo principal, no tú: se dice, y su liga va aquí
    // porque la etiqueta de arriba es tu rol.
    final String detalle = [
      if (entrenando && widget.manager.ligaDelJugador != null) widget.manager.ligaDelJugador!.siglas,
      if (f.nickname.isNotEmpty && !entrenando) '"${f.nickname}"',
      traducir(nombrePeso(f.weightClass)),
    ].join('  ');
    return OctaCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      border: campeon ? AppColors.gold.withValues(alpha: 0.5) : null,
      child: Row(children: [
        RankBadge(f.rank, height: 36),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            if (entrenando) Tx('TU PUPILO PRINCIPAL', style: AppTheme.label(size: 9.5, color: AppTheme.skin.ink)),
            Tx(f.name.toUpperCase(),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 20)),
            const SizedBox(height: 2),
            Tx(detalle,
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ]),
        ),
        const SizedBox(width: 10),
        Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
          Tx('${f.wins}-${f.losses}-${f.draws}', style: AppTheme.stat(size: 18, color: AppColors.chalk)),
          const SizedBox(height: 5),
          FormStrip(f.history, size: 15),
        ]),
      ]),
    );
  }

  /// Fatiga y moral. Siempre en el mismo sitio y con la misma altura.
  Widget _medidores() {
    final m = widget.manager;
    final double fat = m.fatigue;
    final int mor = m.currentFighter.morale;
    final Color cFat = fat > 75 ? AppColors.danger : (fat > 40 ? AppColors.warning : AppColors.success);
    final Color cMor = mor < 40 ? AppColors.danger : (mor < 70 ? AppColors.warning : AppColors.success);
    final int racha = m.currentFighter.winStreak;

    return OctaCard(
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
      child: Row(children: [
        Expanded(
          child: MiniMeter(
            label: 'Fatiga',
            valor: '${fat.toInt()}%',
            fraccion: fat / 100,
            color: cFat,
            icono: Icons.local_fire_department,
            alTocar: () => _queEs('fatiga'),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: MiniMeter(
            label: 'Moral',
            valor: '$mor',
            fraccion: mor / 100,
            color: cMor,
            icono: Icons.bolt,
            alTocar: () => _queEs('moral'),
          ),
        ),
        if (fat >= 20) ...[
          const SizedBox(width: 10),
          Pressable(
            onTap: _recuperarConAnuncio,
            child: const TagChip('0%', color: AppColors.gold, icono: Icons.play_circle_outline),
          ),
        ] else if (racha >= 3) ...[
          const SizedBox(width: 10),
          TagChip(appLang == 'en' ? '$racha W' : '$racha V', color: AppColors.gold, icono: Icons.local_fire_department),
        ],
      ]),
    );
  }

  void _queEs(String cual) => explicar(context, kQueEs[cual]!.$1, kQueEs[cual]!.$2);

  /// Lo que toca ahora, en una carrera nueva (lib/ayuda.dart).
  Widget _tarjetaDePasos(PasoInicial p) => TarjetaDePasos(
        key: const Key('primerosPasos'),
        paso: p,
        cuenta: widget.manager.cuentaDePasos,
        alTocar: () => _irAlPaso(p),
        alQuitar: () => _recarga(() => widget.manager.primerosPasos = null),
      );

  void _irAlPaso(PasoInicial p) {
    switch (p.destino) {
      case 'gym':
        _onItemTapped(2);
      case 'establo':
        _onItemTapped(1);
      case 'prepelea':
        _abrirPrepelea();
      case 'desarrollo':
        _abrirDesarrollo();
      case final String d when d.startsWith('app:'):
        _abrirMovil(app: d.substring(4));
      default:
        // Aquí mismo: arriba si hay algo que firmar; si no, a avanzar.
        widget.manager.currentLeagueOffer != null || widget.manager.currentOffer != null
            ? alPrincipio(_desliza[0], context)
            : alFinal(_desliza[0], context);
    }
  }

  /// Con VIP no hay anuncio que esperar: como mucho una vez cada diez días.
  bool _recompensaVipAgotada(String cual) {
    if (!Compras.vip) return false;
    final int dias = widget.manager.diasParaRecompensa(cual);
    if (dias > 0) _avisarArriba('${traducir('Vuelve a estar disponible en')} $dias ${traducir('días')}.');
    return dias > 0;
  }

  /// Tras una derrota: volver a esa noche (compra "Segunda oportunidad").
  Widget _filaSegundaOportunidad() => Padding(
        padding: const EdgeInsets.only(bottom: AppSpace.md),
        child: FilaLinea(
          key: const Key('filaSegunda'),
          titulo: 'Segunda oportunidad',
          detalle: 'Vuelve a la noche de tu última derrota. Solo durante las tres semanas siguientes.',
          icono: Icons.replay,
          color: AppColors.gold,
          margin: EdgeInsets.zero,
          onTap: () => Compras.instancia.cuantos(Articulo.segunda) > 0
              ? usarSegundaOportunidad(context)
              : _abrirMovil(app: 'tienda'),
        ),
      );

  Future<void> _recuperarConAnuncio() async {
    if (_recompensaVipAgotada('fatiga')) return;
    await AdService.showRewarded(
        context,
        preguntar: true,
        title: t('expressRecovery'),
        description: 'Ve un breve anuncio para eliminar toda tu fatiga al instante.',
        rewardLabel: 'Fatiga a 0%',
        onRewarded: () => _recarga(() {
              widget.manager.fatigue = 0.0;
              if (Compras.vip) widget.manager.apuntarRecompensa('fatiga');
            }),
      );
  }

  /// La comisión te tiene parado. Con una suspensión "hasta alta", el botón de
  /// las pruebas neurológicas.
  Widget _tarjetaSuspension() {
    final m = widget.manager;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: OctaCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        color: AppColors.surface,
        border: AppColors.warning.withValues(alpha: 0.5),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const Icon(Icons.medical_services, color: AppColors.warning, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Tx(m.textoSuspension, style: AppTheme.body(size: 12.5, color: AppColors.text)),
            ),
          ]),
          if (m.suspensionMedica > 1 && m.injuredWeeks <= 0) ...[
            const SizedBox(height: 10),
            GhostButton(
              key: const Key('saltarLaSuspension'),
              label: 'Pasar la suspensión (${m.diasDeSuspension} días)',
              icon: Icons.fast_forward,
              onPressed: _saltarHastaElAlta,
            ),
          ],
          if (m.suspensionHastaAlta && m.suspensionMedica > 0) ...[
            const SizedBox(height: 10),
            GhostButton(
              label: 'Pruebas neurológicas (${fmtDinero(m.costePruebasNeurologicas)})',
              icon: Icons.psychology_alt,
              color: AppColors.warning,
              onPressed: m.money < m.costePruebasNeurologicas
                  ? null
                  : () {
                      final String r = m.pasarPruebasNeurologicas();
                      _recarga(() {
                        _resultadoTitulo = 'Pruebas neurológicas';
                        _resultadoTexto = r;
                      });
                      _postActionChecks();
                    },
            ),
          ],
        ]),
      ),
    );
  }

  /// Mientras no pasa nada: el icono en su octógono, lo que toca y, debajo,
  /// cómo va el contrato.
  Widget _notaEstado(IconData icono, String texto, {String? detalle}) {
    return OctaCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      color: AppColors.surface,
      child: Row(children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: Marca.tinta,
            shape: OctagonBorder(cut: 10.5, side: BorderSide(color: AppColors.gold.withValues(alpha: 0.35), width: 1.3)),
          ),
          child: Icon(icono, color: AppColors.gold.withValues(alpha: 0.75), size: 18),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(texto, style: AppTheme.body(size: 12.5, color: AppColors.chalk, weight: FontWeight.w500)),
            if (detalle != null) ...[
              const SizedBox(height: 2),
              Tx(detalle, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            ],
          ]),
        ),
      ]),
    );
  }

  /// El cartel de la próxima pelea.
  Widget _cartelProximaPelea(bool diaDePelea, int semanas) {
    final m = widget.manager;
    final s = m.scheduledFight!;
    final (:cabecera, :cuenta) = _textosDelCartel(diaDePelea, semanas);
    // Con rival firmado (una velada, una superpelea), el mismo cartel que en la
    // jaula; un cuadro no es contra nadie.
    if (m.esDiaDeTorneo && s.atleta <= 0) return _cartelDelTorneo(cuenta);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: Pressable(
        scale: 0.985,
        onTap: () => _abrirPrepelea(),
        child: FightPoster(
          tu: m.deporteDeLaNoche == null ? m.currentFighter : m.comoTePresentas(m.deporteDeLaNoche!),
          rival: s.opponent,
          cabecera: cabecera,
          pie: cuenta,
          acento: s.isKotsFight ? AppColors.warning : null,
          trailing: const TagChip('PREPELEA', color: AppColors.chalk, icono: Icons.insights),
        ),
      ),
    );
  }

  /// Lo que dice el cartel de la pelea firmada: la noche y el sitio arriba,
  /// cuánto falta y dónde abajo. Lo comparten el Inicio y el centro de prepelea.
  ({String cabecera, String cuenta}) _textosDelCartel(bool diaDePelea, int semanas) {
    final m = widget.manager;
    final s = m.scheduledFight!;
    final bool kots = s.isKotsFight;
    final String? ciudad = s.sede?.ciudad;
    final String cabecera = m.esLaUltimaNoche
        ? traducir('Tu última pelea')
        : kots
        ? (m.kotsRound == 1 ? 'K.O.T.S. Gran final, sin récord oficial' : 'K.O.T.S. Semifinal, sin récord oficial')
        // Una noche de boxeo no es una noche de MMA de tu promotora.
        : s.boxeo
            ? m.deporteDeLaNoche != null ? '${m.nombreDeLaNoche}  ·  ${m.reglasDeLaNoche}' : (s.kick ? '${m.nocheDeBoxeo}  ·  Kickboxing, a 3 asaltos' : '${m.nocheDeBoxeo}  ·  Boxeo, a 12 asaltos')
        : m.unificacionContra(s.opponent) != null
            ? (m.unificacionContra(s.opponent) == kInterino
                ? '${m.eventoDeLaPelea}  ·  Contra el interino'
                : '${m.eventoDeLaPelea}  ·  Campeón contra campeón')
        : s.pueblo
            ? '${m.eventoDeLaPelea}  ·  Cinturón del Pueblo'
        : s.entrenadores
            ? '${m.eventoDeLaPelea}  ·  Los dos entrenadores'
        : s.interino
            ? '${m.eventoDeLaPelea}  ·  Cinturón interino'
        : s.eliminatoria
            ? '${m.eventoDeLaPelea}  ·  Eliminatoria por el título'
        : s.reality || s.nacional || s.granPrix || s.superpelea || !m.isProfessional || m.currentLeague == null
            ? (ciudad == null
                ? (m.currentLeague?.name ?? 'Próxima pelea')
                : '${s.reality ? kNombreReality : s.nacional ? 'Nacional' : s.granPrix ? 'Torneo' : s.superpelea ? 'Superpelea' : (m.currentLeague?.siglas ?? 'Próxima pelea')}  ·  $ciudad')
            // La noche con su nombre y el sitio en el cartel (lib/cartelera.dart).
            : '${m.eventoDeLaPelea}  ·  ${nombreDePosicion(m.posicionDe(s.opponent))}';
    // Con la noche y el sitio arriba, la ciudad baja al pie.
    final bool conNoche = !kots && cabecera.startsWith(m.eventoDeLaPelea);
    // Traducida aquí: con la ciudad detrás, "Faltan {0}" se tragaba la línea
    // entera y en inglés salía "2 to go months and 16 days", sin la ciudad.
    final String falta = traducir(
        'Faltan ${semanas > 15 ? '${semanas ~/ 15} mes${semanas ~/ 15 > 1 ? 'es' : ''} y ${(semanas % 15) * 2} días' : '${semanas * 2} días'}');
    final String cuenta = diaDePelea
        ? (conNoche && ciudad != null ? 'HOY ES EL DÍA  ·  $ciudad' : 'HOY ES EL DÍA')
        : (conNoche && ciudad != null ? '$falta  ·  $ciudad' : '$falta  ·  ${s.dateString}');
    return (cabecera: cabecera, cuenta: cuenta);
  }

  /// Con dos noches firmadas, la que viene detrás (lib/tu_casa.dart).
  Widget _filaDeLaSegunda(ScheduledFight s) {
    final m = widget.manager;
    final String que = s.boxeo ? orgDeDeporte(s.orgDeporte)?.nombre ?? 'Otro deporte' : 'MMA';
    final String cuando = 'En ${m.faltanPara(s) * 2} días';
    return FilaLinea(
      key: const Key('segundaFecha'),
      titulo: 'Después, $que',
      detalle: s.boxeo && s.atleta <= 0 ? cuando : '$cuando  ·  Contra ${s.opponent.name}',
      icono: Icons.event,
      color: AppColors.gold,
      margin: const EdgeInsets.only(bottom: AppSpace.md),
      onTap: () async {
        if (m.laCasa == null) return _abrirDeportes(pagina: PaginaDeDeportes.tuya);
        await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CasaScreen(manager: m)));
        _recarga(() {});
      },
    );
  }

  /// Un torneo no es contra nadie: el nombre, el sitio y quién manda.
  Widget _cartelDelTorneo(String cuenta, {bool tocable = true}) {
    final m = widget.manager;
    final o = m.orgDeLaNoche!;
    final int cat = disciplina(o.deporte).categoriaPara(m.currentFighter.weightClass);
    final int manda = m.mundoDeDeportes.trono(o.clave, cat)?.id ?? 0;
    // El mismo cartel que en la jaula; al otro lado, lo que diga el sorteo.
    return Padding(
      key: const Key('cartelDelTorneo'),
      padding: EdgeInsets.only(bottom: tocable ? AppSpace.md : 0),
      child: Pressable(
        scale: 0.985,
        onTap: tocable ? _abrirPrepelea : null,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          FightPoster(
            tu: m.comoTePresentas(o.deporte),
            rival: Fighter(
                name: 'Sorteo', nickname: '', age: 25, weightClass: m.currentFighter.weightClass, striking: 0, grappling: 0, submissions: 0,
                takedownDefense: 0, power: 0, cardio: 0, chin: 0, discipline: 0, injuryProneness: 0, fightIq: 0, charisma: 0),
            chapaDelRival: 'Sin rival aún',
            grande: tocable ? 21 : 19,
            cabecera: m.nombreDeLaNoche,
            pie: cuenta,
            trailing: tocable ? const TagChip('PREPELEA', color: AppColors.chalk, icono: Icons.insights) : null,
          ),
          const SizedBox(height: 6),
          Tx(m.reglasDeLaNoche, textAlign: TextAlign.center, style: AppTheme.body(size: 12.5, color: AppColors.silver)),
          if (manda > 0)
            Tx(manda == m.idDe(m.currentFighter) ? 'El último oro es tuyo.' : 'El último oro, ${m.nombreDeId(manda)}.',
                textAlign: TextAlign.center, style: AppTheme.body(size: 12.5, color: AppColors.silver)),
        ]),
      ),
    );
  }

  /// Unos días sin entrenar por algo que decidiste (lib/consecuencias.dart).
  Widget _panelDeLosDiasParado(Pausa p) {
    final int dias = widget.manager.avancesParado * 2;
    return PanelCard(
      key: const Key('panelParado'),
      etiqueta: p.porque,
      icono: Icons.event_busy,
      acento: AppColors.gold,
      children: [
        Tx('No entrenas hasta dentro de $dias días.', style: AppTheme.body(size: 13.5)),
        const SizedBox(height: 12),
        if (dias > 2) ...[
          CtaButton(
              key: const Key('saltarLosDiasParado'),
              label: 'Pasar los $dias días', icon: Icons.fast_forward, onPressed: _saltarHastaElAlta),
          const SizedBox(height: 8),
        ],
        GhostButton(label: 'Pasar 2 días', icon: Icons.today, onPressed: _restInjury),
      ],
    );
  }

  /// Unos días de sparring con otro (lib/de_sparring.dart): esto y nada más.
  Widget _panelDeSparring(DiasDeSparring s) {
    final m = widget.manager;
    return PanelCard(
      key: const Key('panelDeSparring'),
      etiqueta: 'De sparring',
      foto: Escena.entreno,
      fotoClave: _fotoDelEntreno,
      fotoAlto: 46,
      icono: Icons.luggage,
      children: [
        Tx(
          'Estás con ${m.nombreDeId(s.quien)}. Te quedan ${s.quedan * 2} días y no entrenas lo tuyo hasta volver.',
          style: AppTheme.body(size: 13.5),
        ),
        if (s.pago > 0) ...[
          const SizedBox(height: 4),
          Tx('Cobras ${enDolares(s.pago ~/ 2)} al día.', style: AppTheme.body(size: 12.5, color: AppColors.silver)),
        ],
        if (s.ultima.isNotEmpty) ...[
          const SizedBox(height: 8),
          Tx(s.ultima, style: AppTheme.body(size: 12.5, color: AppColors.gold)),
        ],
        const SizedBox(height: 12),
        CtaButton(label: 'Ir a tope', icon: Icons.local_fire_department, onPressed: () => _sesionDeSparring(Ritmo.aTope)),
        const SizedBox(height: 4),
        Tx('Aprendes más. Te cansas mucho y te puedes lesionar.',
            textAlign: TextAlign.center, style: AppTheme.body(size: 12, color: AppColors.muted)),
        const SizedBox(height: 10),
        GhostButton(
            label: 'Ir con cabeza', icon: Icons.shield_outlined, onPressed: () => _sesionDeSparring(Ritmo.conCabeza)),
        const SizedBox(height: 4),
        Tx('Aprendes menos y casi no hay riesgo.',
            textAlign: TextAlign.center, style: AppTheme.body(size: 12, color: AppColors.muted)),
        const SizedBox(height: 10),
        GhostButton(label: 'Irte antes', icon: Icons.logout, color: AppColors.muted, onPressed: _irteDelSparring),
      ],
    );
  }

  void _sesionDeSparring(Ritmo ritmo) {
    if (_paraEnElMomentoClave()) return;
    final m = widget.manager;
    final String el = m.nombreDeId(m.deSparring?.quien ?? 0);
    _recarga(() {
      final String r = m.sesionDeSparring(ritmo);
      // Lo de cada día se lee en el panel; el final, en su tarjeta.
      if (m.deSparring == null && r.isNotEmpty) {
        _resultadoTitulo = 'De sparring con $el';
        _resultadoTexto = r;
      }
      _checkInjuryCancelsFight();
    });
    _postActionChecks();
  }

  void _irteDelSparring() {
    final m = widget.manager;
    final String el = m.nombreDeId(m.deSparring?.quien ?? 0);
    _recarga(() {
      _resultadoTexto = m.dejarElSparring();
      _resultadoTitulo = 'De sparring con $el';
    });
    _postActionChecks();
  }

  /// Las fases de la rehabilitación y la decisión de hoy (Inicio y Clínica).
  List<Widget> _piezasDeRehab() {
    final m = widget.manager;
    final r = m.rehab;
    if (r == null) return const [];
    final int hoy = r.fase(m.injuredWeeks);
    final bool decidir = m.faseDeRehabPorDecidir != null;
    return [
      Tx('Rehabilitación · ${kFasesDeRehab[hoy]}', style: AppTheme.label(size: 12, color: AppColors.gold)),
      const SizedBox(height: 6),
      Row(children: [
        for (int i = 0; i < kFasesDeRehab.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Container(
              height: 8,
              color: i < hoy ? AppColors.success : (i == hoy ? AppColors.gold : AppColors.border),
            ),
          ),
        ],
      ]),
      const SizedBox(height: 8),
      if (decidir) ...[
        Tx('Puedes ir con paciencia o apretar para volver antes. Volver antes de tiempo pasa factura.',
            style: AppTheme.body(size: 12, color: AppColors.muted, height: 1.4)),
        const SizedBox(height: 8),
        GhostButton(
          key: const Key('rehabPaciencia'),
          label: 'Con paciencia',
          icon: Icons.self_improvement,
          onPressed: () => _decidirLaRehab(false),
        ),
        const SizedBox(height: 8),
        GhostButton(
          key: const Key('rehabApretar'),
          label: 'Apretar (${r.atajo * 2} días antes)',
          icon: Icons.local_fire_department,
          color: AppColors.warning,
          onPressed: () => _decidirLaRehab(true),
        ),
      ] else
        Tx(r.prisas == 0 ? 'Vas como toca.' : 'Vas apretando.',
            style: AppTheme.body(size: 12, color: AppColors.muted)),
    ];
  }

  void _decidirLaRehab(bool prisa) {
    String texto = '';
    _recarga(() => texto = widget.manager.decidirLaRehab(prisa: prisa));
    if (texto.isEmpty) return;
    Haptics.seleccion();
    _autoSave();
    _avisarArriba(texto);
  }

  /// Lo que se puede hacer hoy. Es el corazón del juego.
  Widget _panelAccion(bool diaDePelea, int semanas) {
    final m = widget.manager;
    final bool lesionado = m.injuredWeeks > 0;
    final bool enCamp = m.scheduledFight != null && semanas > 0;

    if (diaDePelea && m.esDiaDeTorneo) {
      // Con rival firmado es un día de pelea como otro cualquiera.
      final bool suelta = (m.scheduledFight?.atleta ?? 0) > 0;
      return PanelCard(
        etiqueta: suelta ? 'Día de pelea' : 'Día de torneo',
        foto: Escena.guardia,
        fotoClave: 7,
        icono: Icons.sports_kabaddi,
        acento: AppColors.danger,
        children: [
          Tx(suelta ? 'El combate es hoy.' : 'Es hoy. Todos los combates en el mismo día, y quien pierde se va a casa.', style: AppTheme.body(size: 13)),
          const SizedBox(height: 12),
          CtaButton(key: const Key('irAlTorneo'), label: suelta ? '¡A pelear!' : 'Ir al torneo', icon: Icons.sports_kabaddi, sonido: Sfx.bell, onPressed: _launchFight),
        ],
      );
    }

    if (diaDePelea) {
      final Pesaje? p = m.pesaje;
      final bool pendiente = p != null && p.pendiente != DecisionDePeso.ninguna;
      return PanelCard(
        etiqueta: 'Día de pelea',
        foto: Escena.guardia,
        fotoClave: 7,
        icono: Icons.sports_mma,
        acento: AppColors.danger,
        children: [
          Tx(
            p == null
                ? 'El combate es hoy. Antes, el pesaje: pesas ${kg(m.pesoNatural)} y el límite es '
                    '${kg(m.limiteDeLaPelea)}.'
                : (pendiente
                    ? 'Queda algo por decidir en el pesaje.'
                    : m.scheduledFight!.boxeo
                        ? 'Pesaje hecho. En el ring: tú ${kg(p.jaula)}; él, ${kg(p.rivalJaula)}.'
                        : 'Pesaje hecho. En la jaula: tú ${kg(p.jaula)}; él, ${kg(p.rivalJaula)}.'),
            style: AppTheme.body(size: 13),
          ),
          const SizedBox(height: 12),
          if (p == null)
            TutorialAncla(
              AnclaTutorial.irAlPesaje,
              child: CtaButton(label: 'Ir al pesaje oficial', icon: Icons.monitor_weight, onPressed: _showWeighInDialog),
            )
          else if (pendiente)
            TutorialAncla(
              AnclaTutorial.aPelear,
              child: CtaButton(label: 'Volver al pesaje', icon: Icons.monitor_weight, onPressed: () => _abrirPesaje(soloResultado: true)),
            )
          else
            TutorialAncla(
              AnclaTutorial.aPelear,
              child: CtaButton(label: '¡A pelear!', icon: Icons.sports_mma, sonido: Sfx.bell, onPressed: _launchFight),
            ),
        ],
      );
    }

    if (lesionado && !m.entrenando) {
      final int semanasBaja = m.injuredWeeks;
      final int mitad = (semanasBaja / 2).ceil();
      return PanelCard(
        etiqueta: 'Baja médica',
        icono: Icons.local_hospital,
        acento: AppColors.warning,
        children: [
          Tx('Los médicos te han prohibido entrenar. Te quedan ${semanasBaja * 2} días de recuperación.',
              style: AppTheme.body(size: 13)),
          if (m.rehab != null) ...[
            const SizedBox(height: 12),
            ..._piezasDeRehab(),
          ],
          const SizedBox(height: 12),
          CtaButton(label: t('rest2Days'), icon: Icons.healing, onPressed: _restInjury),
          if (semanasBaja > 1) ...[
            const SizedBox(height: 8),
            GhostButton(
              key: const Key('saltarLaBaja'),
              label: 'Pasar la baja entera (${semanasBaja * 2} días)',
              icon: Icons.fast_forward,
              onPressed: _saltarHastaElAlta,
            ),
          ],
          const SizedBox(height: 8),
          GhostButton(
            label: semanasBaja <= 1 ? 'Ya casi recuperado' : AdService.etiqueta('reducir a ${mitad * 2} días'),
            icon: Icons.play_circle_outline,
            color: semanasBaja <= 1 ? null : AppColors.gold,
            onPressed: semanasBaja <= 1
                ? null
                : () => _recompensaVipAgotada('lesion')
                    ? null
                    : AdService.showRewarded(
                      context,
                      title: t('fastRecovery'),
                      description: 'Ve un anuncio y reduce tu baja de ${semanasBaja * 2} días a ${mitad * 2} días.',
                      rewardLabel: '-${(semanasBaja - mitad) * 2} días de baja',
                      onRewarded: () => _recarga(() {
                        widget.manager.injuredWeeks = mitad;
                        if (Compras.vip) widget.manager.apuntarRecompensa('lesion');
                      }),
                    ),
          ),
        ],
      );
    }

    if (m.parado case final p?) return _panelDeLosDiasParado(p);
    if (m.deSparring case final s?) return _panelDeSparring(s);

    if (enCamp) {
      final skills = _campTrainSubSkills;
      final bool sinElegir = skills.isEmpty && _campAction == 'train';
      return PanelCard(
        etiqueta: m.entrenando ? 'Campamento de ${m.currentFighter.name.split(' ').first}' : 'Campamento para la pelea',
        // La misma foto con campamento y sin él (kFotoDelEntreno), y baja: los
        // botones del día se ven sin deslizar.
        foto: Escena.entreno,
        fotoClave: _fotoDelEntreno,
        fotoAlto: 46,
        icono: Icons.fitness_center,
        children: [
          if (m.entrenando)
            Tx(lesionado
                ? '${m.currentFighter.name.split(' ').first} está de baja ${m.injuredWeeks * 2} días: descansa mientras el resto entrena.'
                : 'Pelea en ${semanas * 2} días. Lo que trabaja, en «Esta semana».',
                style: AppTheme.body(size: 12.5, color: AppColors.silver))
          else
          _resumenSeleccion(
            _campAction == 'train'
                ? (skills.isEmpty
                    ? 'Elige en el Gimnasio qué trabajar'
                    : skills.map(widget.manager.nombreDeHabilidad).join(' + '))
                : (_campAction == 'rest'
                    ? 'Hoy, descanso'
                    : 'Sparring${_campSparringPartner != null ? ' con ${_campSparringPartner!.name}' : ''}'),
            vacio: sinElegir,
          ),
          if (m.deberes != null) ...[
            const SizedBox(height: 8),
            _lineaDeDeberes(),
          ],
          // En los torneos no se corta: báscula por la mañana y a competir.
          if (!m.esDiaDeTorneo) ...[const SizedBox(height: 8), _lineaDePeso()],
          const SizedBox(height: 8),
          // Lo de la pelea (rival, plan, campamento, la noche) vive en el
          // centro de prepelea (home/prepelea.dart); aquí, cómo llegarías.
          TutorialAncla(AnclaTutorial.detalles, child: _botonDelCentro()),
          if (m.viajePorDecidir) ...[
            const SizedBox(height: 8),
            AlAparecer(child: _decisionViaje()),
          ],
          const SizedBox(height: 10),
          if (!sinElegir) ..._loQueConviene(),
          if (m.entrenando) ...[
            TutorialAncla(
              AnclaTutorial.avanzar,
              child: CtaButton(
                key: const Key('avanzarGimnasio'),
                label: 'Avanzar 2 días',
                icon: Icons.fast_forward,
                onPressed: _avanzarElGimnasio,
              ),
            ),
            const SizedBox(height: 8),
            GhostButton(label: t('skipToFight'), icon: Icons.double_arrow, onPressed: _skipCampWeeks),
          ] else ...[
          TutorialAncla(
            AnclaTutorial.avanzar,
            child: CtaButton(
              label: sinElegir ? 'Elegir habilidades' : 'Avanzar 2 días',
              icon: sinElegir ? Icons.fitness_center : Icons.fast_forward,
              onPressed: sinElegir ? () => _irAGym() : _executeCampWeek,
            ),
          ),
          if (_campAction == 'train' && !sinElegir) ...[
            const SizedBox(height: 8),
            GhostButton(
              label: 'Jugar la sesión',
              icon: Icons.sports_esports,
              color: AppTheme.skin.ink,
              onPressed: () => _jugarSesion(camp: true),
            ),
          ],
          const SizedBox(height: 8),
          Row(children: [
            if (!sinElegir) ...[
              Expanded(child: GhostButton(label: _miDeporte == null ? t('skipToFight') : 'Saltar al día', icon: Icons.double_arrow, onPressed: _skipCampWeeks)),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: GhostButton(
                label: 'Descansar',
                icon: Icons.bed,
                color: queConvieneHoy(m)?.descansar ?? false ? AppColors.gold : null,
                onPressed: () {
                  if (_paraEnElMomentoClave()) return;
                  _recarga(() {
                    widget.manager.conductCampWeekRest();
                    _checkInjuryCancelsFight();
                  });
                  _postActionChecks();
                },
              ),
            ),
          ]),
          ],
        ],
      );
    }

    // Entrenando, fuera del campamento: un solo botón para todo el gimnasio.
    if (m.entrenando) {
      return PanelCard(
        key: const Key('panelDelGimnasio'),
        etiqueta: 'El gimnasio',
        // La misma foto con campamento y sin él (kFotoDelEntreno), y baja: los
        // botones del día se ven sin deslizar.
        foto: Escena.entreno,
        fotoClave: _fotoDelEntreno,
        fotoAlto: 46,
        icono: Icons.fitness_center,
        children: [
          Tx(
              lesionado
                  ? '${m.currentFighter.name.split(' ').first} está de baja ${m.injuredWeeks * 2} días: descansa mientras el resto entrena.'
                  : 'Avanzar mueve a todos a la vez: cada uno trabaja lo que tiene puesto en «Esta semana».',
              style: AppTheme.body(size: 12.5, color: AppColors.silver)),
          if (m.deberes != null) ...[
            const SizedBox(height: 8),
            _lineaDeDeberes(),
          ],
          const SizedBox(height: 10),
          TutorialAncla(
            AnclaTutorial.avanzar,
            child: CtaButton(
              key: const Key('avanzarGimnasio'),
              label: 'Avanzar 2 días',
              icon: Icons.fast_forward,
              onPressed: _avanzarElGimnasio,
            ),
          ),
        ],
      );
    }

    final skills = _selectedSubSkills;
    return PanelCard(
      etiqueta: 'Entrenamiento',
      // La misma foto con campamento y sin él (kFotoDelEntreno), y baja: los
      // botones del día se ven sin deslizar.
      foto: Escena.entreno,
      fotoClave: _fotoDelEntreno,
      fotoAlto: 46,
      icono: Icons.fitness_center,
      children: [
        _resumenSeleccion(
          skills.isEmpty
              ? 'Elige en el Gimnasio qué quieres entrenar'
              : skills.map(widget.manager.nombreDeHabilidad).join(' + '),
          vacio: skills.isEmpty,
        ),
        if (widget.manager.deberes != null) ...[
          const SizedBox(height: 8),
          _lineaDeDeberes(),
        ],
        const SizedBox(height: 10),
        if (skills.isNotEmpty) ..._loQueConviene(),
        TutorialAncla(
          AnclaTutorial.avanzar,
          child: CtaButton(
            label: skills.isEmpty ? 'Elegir habilidades' : 'Avanzar 2 días',
            icon: skills.isEmpty ? Icons.fitness_center : Icons.fast_forward,
            onPressed: skills.isEmpty ? () => _irAGym() : _doSubSkillTraining,
          ),
        ),
        if (skills.isNotEmpty) ...[
          const SizedBox(height: 8),
          GhostButton(
            label: 'Jugar la sesión',
            icon: Icons.sports_esports,
            color: AppTheme.skin.ink,
            onPressed: () => _jugarSesion(camp: false),
          ),
        ],
        const SizedBox(height: 8),
        GhostButton(
          label: 'Descansar 2 días',
          icon: Icons.bed,
          color: queConvieneHoy(m)?.descansar ?? false ? AppColors.gold : null,
          onPressed: _restFatigue,
        ),
      ],
    );
  }

  void _irAGym() => _onItemTapped(2);

  /// Entrenar o descansar: lo que conviene hoy, encima de los botones, mientras
  /// se juegue con consejos (lib/ayuda.dart).
  List<Widget> _loQueConviene() {
    final c = queConvieneHoy(widget.manager);
    if (c == null) return const [];
    final Color color = c.descansar ? AppColors.gold : AppColors.silver;
    return [
      Row(key: const Key('loQueConviene'), children: [
        Icon(c.descansar ? Icons.bed : Icons.lightbulb_outline, size: 15, color: color),
        const SizedBox(width: 8),
        Expanded(child: Tx(c.texto, style: AppTheme.body(size: 12, color: color))),
      ]),
      const SizedBox(height: 10),
    ];
  }

  /// El peso en el campamento: hoy, y con cuánto llegarás a la semana de pelea
  /// siguiendo el plan de dieta.
  Widget _lineaDePeso() {
    final m = widget.manager;
    final double llegada = m.llegadaPrevista();
    if (m.pesajePorHidratacion) {
      // Aquí no se saca agua: hay que llegar con el peso hecho.
      final double tope = m.limiteDeLaPelea + m.toleranciaDeLaPelea;
      final bool llega = llegada <= tope + kMargenDeHidratacion;
      final Color c = llega ? AppColors.muted : AppColors.danger;
      return Pressable(
        onTap: _irAGym,
        scale: 0.99,
        child: Row(children: [
          Icon(Icons.water_drop, size: 15, color: c),
          const SizedBox(width: 8),
          Expanded(
            child: Tx(
              'Pesaje por hidratación: hay que llegar a ${kg(tope)} sin sacar agua. Pesas ${kg(m.pesoNatural)} y '
              'llegarás con ${kg(llegada)}${llega ? '.' : ': no lo darías.'}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.body(size: 12, color: c),
            ),
          ),
        ]),
      );
    }
    final double pct = m.aguaParaLlegada(llegada);
    final Corte grado = gravedadDelCorte(pct);
    final Color c = switch (grado) {
      Corte.ninguno || Corte.normal => AppColors.muted,
      Corte.duro => AppColors.warning,
      _ => AppColors.danger,
    };
    return Pressable(
      onTap: _irAGym,
      scale: 0.99,
      child: Row(children: [
        Icon(Icons.monitor_weight, size: 15, color: c),
        const SizedBox(width: 8),
        Expanded(
          child: Tx(
            grado == Corte.ninguno
                ? 'Pesas ${kg(m.pesoNatural)}: darás el peso sin cortar.'
                : 'Pesas ${kg(m.pesoNatural)}. Llegarás a la semana de pelea con ${kg(llegada)}: '
                    '${pct1(pct)} de agua que sacar.',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.body(size: 12, color: c),
          ),
        ),
      ]),
    );
  }

  /// Lo que mejora un campamento fuera, para el centro de prepelea.
  String _loQueMejoraFuera(String cat) => switch (cat) {
        'striking' => 'El golpeo',
        'grappling' => 'La lucha',
        'submissions' => 'El jiu-jitsu',
        _ => 'La defensa',
      };

  /// Viviendo de otro deporte, solo los sitios donde se enseña algo del tuyo: a
  /// un boxeador no se le manda a dar patadas a Tailandia.
  bool _destinoConSentido(DestinoDeCampamento d) {
    if (_miDeporte == null) return true;
    final m = widget.manager;
    bool algo(String categoria) => kSubSkillsByCategory[categoria]!.any(m.seEntrena);
    return switch (d) {
      DestinoDeCampamento.tailandia => m.seEntrena(kPatadas),
      DestinoDeCampamento.daguestan => algo('grappling'),
      DestinoDeCampamento.brasil => algo('submissions'),
      DestinoDeCampamento.altura => true,
    };
  }

  Future<void> _elegirCampamentoFuera() async {
    final m = widget.manager;
    final DestinoDeCampamento? elegido = await showModalBottomSheet<DestinoDeCampamento>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx('CAMPAMENTO FUERA', style: AppTheme.display(size: 20)),
            const SizedBox(height: 4),
            Tx(
              'Lo de allí se entrena un ${((kMejoraFuera - 1) * 100).round()}% mejor hasta la pelea. El viaje cansa '
              '(+${kFatigaDelViaje.round()} de fatiga)${!m.entrenando && m.vida.conPareja ? ' y en casa se te echa de menos' : ''}.',
              style: AppTheme.body(size: 12.5, color: AppColors.muted),
            ),
            const SizedBox(height: 12),
            for (final d in DestinoDeCampamento.values)
              if (_destinoConSentido(d))
              OctaCard(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
                onTap: m.money >= costeDelDestino(d) ? () => Navigator.of(ctx).pop(d) : null,
                child: Row(children: [
                  Icon(
                    switch (d) {
                      DestinoDeCampamento.tailandia => Icons.sports_mma,
                      DestinoDeCampamento.daguestan => Icons.sports_kabaddi,
                      DestinoDeCampamento.brasil => Icons.link,
                      DestinoDeCampamento.altura => Icons.terrain,
                    },
                    color: AppColors.chalk,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Tx(nombreDelDestino(d).toUpperCase(), style: AppTheme.display(size: 16)),
                      const SizedBox(height: 2),
                      Tx(descripcionDelDestino(d), style: AppTheme.body(size: 12, color: AppColors.muted)),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  Tx(fmtDinero(costeDelDestino(d)),
                      style: AppTheme.stat(size: 15, color: m.money >= costeDelDestino(d) ? AppColors.gold : AppColors.danger)),
                ]),
              ),
            const SizedBox(height: 4),
            GhostButton(label: 'Quedarse en casa', onPressed: () => Navigator.of(ctx).pop()),
          ]),
        ),
      ),
    );
    if (elegido == null || !mounted) return;
    final String texto = m.irDeCampamento(elegido);
    _recarga(() {});
    avisar(context, texto);
    _postActionChecks();
  }

  /// Los deberes de la última pelea, a mano al elegir qué entrenar.
  Widget _lineaDeDeberes() {
    final Deberes d = widget.manager.deberes!;
    return Pressable(
      onTap: () => _abrirMovil(app: 'agenda'),
      scale: 0.99,
      child: Row(children: [
        const Icon(Icons.menu_book, size: 16, color: AppColors.gold),
        const SizedBox(width: 8),
        Expanded(
          child: Tx(
            'Deberes: ${d.claves.map(widget.manager.nombreDeHabilidad).join(' o ')} '
            '(${d.sesiones}/$kSesionesDeDeberes)',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.body(size: 12, color: AppColors.text),
          ),
        ),
        const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
      ]),
    );
  }

  /// Los objetivos del año en una línea: el siguiente que queda y cómo vas.
  Widget _tiraObjetivos() {
    final m = widget.manager;
    final MarcadorDeTemporada marcador = m.marcadorDeTemporada;
    final int hechos = m.objetivos.where((o) => o.cumplido).length;
    final Objetivo? siguiente = m.objetivos.where((o) => o.abierto).firstOrNull;
    return OctaCard(
      key: const Key('objetivosDelAno'),
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.fromLTRB(12, 9, 10, 9),
      onTap: () => _abrirMovil(app: 'agenda'),
      child: Row(children: [
        const Icon(Icons.flag, size: 18, color: AppColors.gold),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx('Objetivos de ${m.objetivosAno} · $hechos/${m.objetivos.length}',
                style: AppTheme.label(size: 9.5, color: AppColors.gold)),
            const SizedBox(height: 2),
            Tx(
              siguiente == null ? 'Nada pendiente este año.' : textoDelObjetivo(siguiente, deporte: m.viveDeOtroDeporte),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.body(size: 12.5, color: AppColors.text),
            ),
          ]),
        ),
        if (siguiente != null) ...[
          const SizedBox(width: 8),
          Tx(textoDelProgreso(siguiente, marcador), style: AppTheme.stat(size: 13, color: AppColors.chalk)),
        ],
        const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
      ]),
    );
  }

  /// Lo grande que es la noche y los nervios con los que vas a salir
  /// (lib/escenario.dart).
  Widget _lineaDeLaNoche() {
    final m = widget.manager;
    final double n = m.nerviosDeTuNoche;
    final String quien = m.entrenando ? m.currentFighter.name : 'Tú';
    final String nervios = n >= 0.6
        ? 'nervios altos en el primer asalto'
        : n >= 0.3
            ? 'algo de nervios al empezar'
            : 'sin nervios: ya sabe lo que es';
    final Color c = n >= 0.6 ? AppColors.warning : (n >= 0.3 ? AppColors.chalk : AppColors.success);
    return Row(key: const Key('lineaNoche'), children: [
      Icon(Icons.stadium, size: 16, color: c),
      const SizedBox(width: 8),
      Expanded(
        child: Tx('${traducir(nombreDelTamano(m.tamanoDeLaNoche))}  ·  ${traducir(quien)}: ${traducir(nervios)}',
            maxLines: 2, style: AppTheme.body(size: 12, color: c)),
      ),
    ]);
  }

  /// Elegir cuánto se gasta en preparar la pelea. Solo se sube: lo pagado,
  /// pagado está.
  Future<void> _elegirCampamento() async {
    final m = widget.manager;
    final ScheduledFight? sf = m.scheduledFight;
    if (sf == null) return;
    final NivelDeCampamento actual = m.nivelDelCampamento;
    final NivelDeCampamento? elegido = await showModalBottomSheet<NivelDeCampamento>(
      context: context,
      backgroundColor: AppColors.bg,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx('PREPARAR LA PELEA', style: AppTheme.display(size: 17)),
            const SizedBox(height: 4),
            Tx('Lo que te gastas sale de tu bolsillo ahora y se nota en la forma de esa noche. '
                'Hacen falta ${kAvancesParaElCampamento * 2} días de campamento para que rinda entero; '
                'lo pagado no se devuelve.',
                style: AppTheme.body(size: 12, color: AppColors.muted)),
            const SizedBox(height: 10),
            for (final n in NivelDeCampamento.values)
              if (n != NivelDeCampamento.casa)
                OctaCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  border: actual == n ? AppColors.gold : null,
                  onTap: n.index > actual.index && m.money >= m.costeDeSubirCampamento(n)
                      ? () => Navigator.of(ctx).pop(n)
                      : null,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(
                        child: Tx(nombreDelNivel(n),
                            style: AppTheme.body(
                                size: 13.5,
                                color: n.index < actual.index ? AppColors.muted : AppColors.text,
                                weight: FontWeight.w700)),
                      ),
                      if (actual == n)
                        TagChip('Pagado', color: AppColors.gold)
                      else if (n.index > actual.index)
                        Tx(fmtDinero(m.costeDeSubirCampamento(n)),
                            style: AppTheme.stat(
                                size: 13, color: m.money >= m.costeDeSubirCampamento(n) ? AppColors.gold : AppColors.muted)),
                    ]),
                    const SizedBox(height: 2),
                    Tx(descripcionDelNivel(n), style: AppTheme.body(size: 11.5, color: AppColors.muted)),
                    const SizedBox(height: 2),
                    Tx(efectoDelNivelEnTexto(n), style: AppTheme.body(size: 11.5, color: AppColors.chalk)),
                  ]),
                ),
          ]),
        ),
      ),
    );
    if (elegido == null || !mounted) return;
    final String r = m.elegirCampamento(elegido);
    _recarga(() {});
    if (r.isNotEmpty) _avisar(r);
    _postActionChecks();
  }

  /// Elegir el plan, viendo lo que tiene él y lo que tienes tú en cada cosa.
  Future<void> _elegirPlan() async {
    final m = widget.manager;
    final LecturaDeLosRivales lectura = m.lecturaDeLosRivales;
    final bool enOtro = m.scheduledFight?.deOtroDeporte ?? false;
    final Fighter? rival = m.scheduledFight?.opponent;
    if (rival == null) return;
    final PlanDePelea? elegido = await showModalBottomSheet<PlanDePelea>(
      context: context,
      backgroundColor: AppColors.bg,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx('PLAN DE PELEA CONTRA ${rival.name.toUpperCase()}', style: AppTheme.display(size: 17)),
            const SizedBox(height: 4),
            Tx('Ataca su punto débil con algo que tengas tú. Cambiar de plan empieza el trabajo de cero; '
                'hacen falta ${kAvancesParaElPlan * 2} días para que cuente entero.',
                style: AppTheme.body(size: 12, color: AppColors.muted)),
            if (!enOtro && lectura.teTienenEstudiado && lectura.patron != null) ...[
              const SizedBox(height: 8),
              Tx('Te esperan por ${nombreDelPatron(lectura.patron!)}: su campamento se ha preparado para eso. '
                  'Un plan que no esperan les pilla sin preparar.',
                  key: const Key('avisoEstudio'),
                  style: AppTheme.body(size: 12, color: AppColors.warning)),
            ],
            if (m.realismo.ajuste(Sistema.preparacion).gestion == Gestion.asistida)
              if (m.planDeTuEsquina case final PlanDePelea p) ...[
                const SizedBox(height: 8),
                LineaDeConsejo('${m.entrenadorPrincipal?.nombre ?? 'Tu esquina'} iría a esto: ${traducir(nombreDelPlan(p)).toLowerCase()}.'),
              ],
            if (m.scheduledFight case final ScheduledFight sf when sf.planFiltrado >= 0) ...[
              const SizedBox(height: 8),
              Tx(
                  sf.senuelo
                      ? 'Tu señuelo está en la calle. Elige lo que harás de verdad.'
                      : 'Ese plan se ha visto en un vídeo: elige otro.',
                  key: const Key('avisoFiltrado'),
                  style: AppTheme.body(size: 12, color: AppColors.warning)),
            ],
            const SizedBox(height: 10),
            for (final p in enOtro ? kPlanesDePie : kPlanesDeJaula)
              OctaCard(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                border: m.planActual == p ? AppTheme.skin.ink : null,
                onTap: () => Navigator.of(ctx).pop(p),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(
                      child: Tx(nombreDelPlan(p),
                          style: AppTheme.body(size: 13.5, color: AppColors.text, weight: FontWeight.w700)),
                    ),
                    if (m.scheduledFight?.planFiltrado == p.index)
                      const TagChip('Filtrado', color: AppColors.danger)
                    else if (!enOtro && lectura.teTienenEstudiado && lectura.patron != null)
                      TagChip(planEsperado(p, lectura.patron!) ? 'Lo esperan' : 'Sorpresa',
                          color: planEsperado(p, lectura.patron!) ? AppColors.warning : AppColors.success),
                  ]),
                  Tx('Su ${queSeLeMira(p)}: ${suNumero(p, rival)}  ·  lo tuyo: ${tuNumero(p, m.currentFighter)}',
                      style: AppTheme.body(size: 11.5, color: AppColors.muted)),
                ]),
              ),
          ]),
        ),
      ),
    );
    if (elegido == null || !mounted) return;
    _recarga(() => m.elegirPlan(elegido));
  }

  /// El viaje a una pelea lejos o en altura: llegar diez días antes, o justo.
  Widget _decisionViaje() {
    final m = widget.manager;
    final Sede s = m.sedeDeLaPelea!;
    final EfectoDelViaje e = m.viajeSiLlegasJusto!;
    final int coste = m.costeDeLlegarPronto;
    final String por = [
      if (e.jetLag) '${horasDeDiferencia(s, m.paisDeBase)} h de diferencia',
      if (e.altitud) '${s.altitud} m de altitud',
    ].join(' y ');
    void decidir(bool pronto) {
      final String r = m.decidirViaje(pronto: pronto);
      _recarga(() {
        _resultadoTitulo = 'El viaje';
        _resultadoTexto = r;
      });
      _postActionChecks();
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.flight_takeoff, size: 15, color: AppColors.warning),
        const SizedBox(width: 8),
        Expanded(
          child: Tx(
            'El viaje a ${s.ciudad}: $por. Llegando justo, −${e.cardio} de cardio'
            '${e.striking > 0 ? ' y −${e.striking} de striking' : ''} esa noche.',
            style: AppTheme.body(size: 12, color: AppColors.warning),
          ),
        ),
      ]),
      const SizedBox(height: 6),
      Row(children: [
        Expanded(child: GhostButton(label: 'Llegar justo', height: 36, onPressed: () => decidir(false))),
        const SizedBox(width: 8),
        Expanded(
          child: GhostButton(
            label: '10 días antes (${fmtDinero(coste)})',
            height: 36,
            color: m.money >= coste ? AppColors.gold : null,
            onPressed: m.money >= coste ? () => decidir(true) : null,
          ),
        ),
      ]),
    ]);
  }

  Widget _resumenSeleccion(String texto, {required bool vacio}) {
    return Pressable(
      onTap: _irAGym,
      scale: 0.99,
      child: Row(children: [
        Icon(vacio ? Icons.touch_app : Icons.check_circle,
            size: 15, color: vacio ? AppColors.muted : AppTheme.skin.ink),
        const SizedBox(width: 8),
        Expanded(
          child: Tx(texto,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.body(size: 13, color: vacio ? AppColors.muted : AppColors.text)),
        ),
        const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
      ]),
    );
  }
}
