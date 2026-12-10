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
                _tiraPeleador(f),
                TutorialAncla(AnclaTutorial.tuEstado, margen: kMargenDeTarjeta, child: _medidores()),
              ],
              if (m.currentLeagueOffer != null) TutorialAncla(AnclaTutorial.oferta, margen: kMargenDeTarjeta, child: _buildLeagueOfferCard()),
              if (_showMoneyAdCard) _buildMoneyAdCard(),
              if (m.currentOffer != null) _buildFightOfferCard(),
              if (m.pendingAgentOffer != null) _buildAgentOfferNotifCard(),
              if (m.pendingAgentRenewalOffer != null) _buildAgentRenewalNotifCard(),
              if (m.isInKots) _buildKotsBanner(),
              if (m.enGrandPrix) _bandaTorneo(),
              if (m.reality != null) _bandaReality(),
              if (m.nacional != null) _bandaNacional(),
              if (_haySegunda && !diaDePelea) _filaSegundaOportunidad(),
              if (m.suspendido && m.scheduledFight == null) _tarjetaSuspension(),
              if (m.scheduledFight != null)
                TutorialAncla(AnclaTutorial.cartel, margen: kMargenDeTarjeta, child: _cartelProximaPelea(diaDePelea, semanas))
              else if (m.suspendido)
                const SizedBox.shrink()
              else if (m.fightsLeftOnContract > 0 && m.currentOffer == null) ...[
                _notaEstado(Icons.hourglass_empty,
                    m.entrenando ? '${f.name} entrena. Su promotora aún no le ha ofrecido pelea.' : t('waitingCall'),
                    detalle: m.currentLeague == null
                        ? null
                        // Dos trozos pegados: el segundo, traducido por su lado.
                        : '${m.currentLeague!.siglas} · ${traducir(m.fightsLeftOnContract == 1 ? 'queda 1 pelea de contrato' : 'quedan ${m.fightsLeftOnContract} peleas de contrato')}'),
                if (m.puedesLlamarAlAgente)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: BotonDeAnuncio(
                      key: const Key('llamarAlAgente'),
                      titulo: 'Que te busque pelea',
                      descripcion: 'Llega una oferta de pelea sin esperar más. Una vez al mes.',
                      premio: 'una oferta ya',
                      alCobrar: () {
                        _recarga(() => m.llamarAlAgente());
                        _postActionChecks();
                      },
                    ),
                  ),
              ]
              else if (m.fightsLeftOnContract <= 0 && m.currentLeagueOffer == null)
                _notaEstado(Icons.work_off,
                    m.entrenando
                        ? '${f.name} no tiene contrato. Avanza días para que le lleguen ofertas de las ligas.'
                        : 'Eres agente libre. Avanza días para recibir ofertas de ligas.'),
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
          detalle: 'Vuelve a la noche de tu última derrota y pelea otra vez.',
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
    final bool kots = s.isKotsFight;
    final String? ciudad = s.sede?.ciudad;
    final String cabecera = kots
        ? (m.kotsRound == 1 ? 'K.O.T.S. Gran final, sin récord oficial' : 'K.O.T.S. Semifinal, sin récord oficial')
        // Una noche de boxeo no es una noche de MMA de tu promotora.
        : s.boxeo
            ? (s.kick ? '${m.nocheDeBoxeo}  ·  Kickboxing, a 3 asaltos' : '${m.nocheDeBoxeo}  ·  Boxeo, a 12 asaltos')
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
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: Pressable(
        scale: 0.985,
        onTap: diaDePelea ? null : _verFichaRival,
        child: FightPoster(
          tu: m.currentFighter,
          rival: s.opponent,
          cabecera: cabecera,
          pie: cuenta,
          acento: kots ? AppColors.warning : null,
          trailing: diaDePelea
              ? null
              : const TagChip('FICHA', color: AppColors.chalk, icono: Icons.play_circle_outline),
        ),
      ),
    );
  }

  /// Ficha completa del rival, a cambio de un anuncio.
  Future<void> _verFichaRival() async {
    final opponent = widget.manager.scheduledFight!.opponent;
    // La copia firmada se queda en el día de la firma; sus peleas de después
    // están en el mundo.
    final List<FightRecord> peleas =
        (widget.manager.delMundo(opponent.name) ?? opponent).history;
    await AdService.showRewarded(
      context,
      preguntar: true,
      title: 'Ficha completa: ${opponent.name}',
      description: 'Ve un anuncio para desbloquear todos los stats de tu próximo rival.',
      rewardLabel: 'Ficha desbloqueada',
      onRewarded: () {
        if (!mounted) return;
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          builder: (ctx) => SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Tx(opponent.name.toUpperCase(), style: AppTheme.display(size: 20)),
                const SizedBox(height: 2),
                Tx('${widget.manager.paisDe(opponent)}  ·  ${opponent.wins}-${opponent.losses}-${opponent.draws}  ·  ${opponent.rankString}',
                    style: AppTheme.body(size: 12.5, color: AppColors.muted)),
                const SizedBox(height: 14),
                TaleOfTheTape(tu: widget.manager.currentFighter, rival: opponent),
                const SizedBox(height: 18),
                Builder(builder: (_) {
                  final m = widget.manager;
                  final c = m.entrenadorDelRival(opponent);
                  final d = m.duelosDeEntrenador[c.nombre];
                  return InformeRival(
                    rival: m.delMundo(opponent.name) ?? opponent,
                    yo: m.currentFighter,
                    esquina: '${c.nombre}, ${c.gimnasio}${c.elite ? ' (élite)' : ''}',
                    duelo: m.entrenando && d != null ? '${d[0]}-${d[1]}' : null,
                  );
                }),
                if (dudasPorHistorial(opponent, widget.manager.year, widget.manager.month) >= 15) ...[
                  const SizedBox(height: 8),
                  Tx('Le noquearon en su última pelea, hace poco: puede llegar con dudas.',
                      style: AppTheme.body(size: 12.5, color: AppColors.warning)),
                ],
                if (peleas.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Tx('Últimas peleas', style: AppTheme.body(size: 12, color: AppColors.muted, weight: FontWeight.w700)),
                  for (int i = 0; i < peleas.length && i < 5; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    _filaPelea(peleas[i]),
                  ],
                ],
              ]),
            ),
          ),
        );
      },
    );
  }

  /// Lo que se puede hacer hoy. Es el corazón del juego.
  Widget _panelAccion(bool diaDePelea, int semanas) {
    final m = widget.manager;
    final bool lesionado = m.injuredWeeks > 0;
    final bool enCamp = m.scheduledFight != null && semanas > 0;

    if (diaDePelea) {
      final Pesaje? p = m.pesaje;
      final bool pendiente = p != null && p.pendiente != DecisionDePeso.ninguna;
      return PanelCard(
        etiqueta: 'Día de pelea',
        icono: Icons.sports_mma,
        acento: AppColors.danger,
        children: [
          Tx(
            p == null
                ? 'El combate es hoy. Antes, el pesaje: pesas ${kg(m.pesoNatural)} y el límite es '
                    '${kg(m.limiteDeLaPelea)}.'
                : (pendiente
                    ? 'Queda algo por decidir en el pesaje.'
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

    if (enCamp) {
      final skills = _campTrainSubSkills;
      final bool sinElegir = skills.isEmpty && _campAction == 'train';
      return PanelCard(
        etiqueta: m.entrenando ? 'Campamento de ${m.currentFighter.name.split(' ').first}' : t('campActive'),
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
                    ? 'Elige en el Gimnasio qué trabajar en el camp'
                    : skills.map((k) => kSubSkillNames[k] ?? k).join(' + '))
                : (_campAction == 'rest'
                    ? 'Descanso activo en el camp'
                    : 'Sparring${_campSparringPartner != null ? ' con ${_campSparringPartner!.name}' : ''}'),
            vacio: sinElegir,
          ),
          if (m.deberes != null) ...[
            const SizedBox(height: 8),
            _lineaDeDeberes(),
          ],
          const SizedBox(height: 8),
          _lineaDePeso(),
          const SizedBox(height: 8),
          ..._recompensasDelCampamento(),
          // Aviso del jugador: "haz un desplegable de esto, para que no ocupe
          // tanto". Plegado, se ve cómo llegarías; abierto, todo.
          TutorialAncla(AnclaTutorial.detalles, child: _cabeceraDetallesDelCamp()),
          if (_detallesDelCamp) ...[
          const SizedBox(height: 8),
          AlAparecer(child: _lineaDeLlegada()),
          if (!m.scheduledFight!.isKotsFight) ...[
            const SizedBox(height: 8),
            _lineaCampamentoFuera(),
            const SizedBox(height: 8),
            _lineaExpertos(m.scheduledFight!.opponent),
          ],
          if (!m.scheduledFight!.isKotsFight && !m.scheduledFight!.boxeo) ...[
            const SizedBox(height: 8),
            _lineaDelPlan(),
          ],
          if (m.puedePrepararElCampamento) ...[
            const SizedBox(height: 8),
            _lineaDelCampamento(),
          ],
          if (m.calorDeLaPelea >= 30) ...[
            const SizedBox(height: 6),
            Row(key: const Key('lineaNemesis'), children: [
              const Icon(Icons.local_fire_department, size: 16, color: AppColors.danger),
              const SizedBox(width: 8),
              Expanded(
                child: Tx('${traducir(nombreDelCalor(m.calorDeLaPelea))}: '
                    '${traducir('la pelea vende más y será una guerra')} (+${bonusDeBolsaPorCalor(m.calorDeLaPelea)}%)',
                    maxLines: 2, style: AppTheme.body(size: 12, color: AppColors.danger)),
              ),
            ]),
          ],
          if (m.tamanoDeLaNoche != TamanoDeNoche.normal) ...[
            const SizedBox(height: 6),
            _lineaDeLaNoche(),
          ],
          ],
          if (m.viajePorDecidir) ...[
            const SizedBox(height: 8),
            AlAparecer(child: _decisionViaje()),
          ],
          const SizedBox(height: 10),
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
              Expanded(child: GhostButton(label: t('skipToFight'), icon: Icons.double_arrow, onPressed: _skipCampWeeks)),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: GhostButton(
                label: 'Descansar',
                icon: Icons.bed,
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
      icono: Icons.fitness_center,
      children: [
        _resumenSeleccion(
          skills.isEmpty
              ? 'Elige en el Gimnasio qué quieres entrenar'
              : skills.map((k) => kSubSkillNames[k] ?? k).join(' + '),
          vacio: skills.isEmpty,
        ),
        if (widget.manager.deberes != null) ...[
          const SizedBox(height: 8),
          _lineaDeDeberes(),
        ],
        const SizedBox(height: 10),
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
        GhostButton(label: 'Descansar 2 días', icon: Icons.bed, onPressed: _restFatigue),
      ],
    );
  }

  void _irAGym() => _onItemTapped(2);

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

  /// El plan de pelea del campamento: cuál es y cuánto se ha trabajado.
  /// Dónde se prepara la pelea: en casa o fuera (lib/campamento.dart).
  Widget _lineaCampamentoFuera() {
    final m = widget.manager;
    final DestinoDeCampamento? d = m.campamentoFuera;
    final bool puede = m.puedeIrseDeCampamento;
    return Pressable(
      onTap: puede ? _elegirCampamentoFuera : null,
      scale: 0.99,
      child: Row(children: [
        Icon(Icons.flight, size: 16, color: d != null ? AppColors.gold : (puede ? AppTheme.skin.ink : AppColors.muted)),
        const SizedBox(width: 8),
        Expanded(
          child: Tx(
            d != null
                ? 'Campamento en ${nombreDelDestino(d)}: '
                    '${categoriaDelDestino(d) == null ? 'el cardio sube más' : '${nombreDeCategoria(categoriaDelDestino(d)!)} rinde un ${((kMejoraFuera - 1) * 100).round()}% más'}.'
                : (puede ? 'Campamento en casa. ¿Irse fuera a prepararla?' : 'Campamento en casa.'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.body(size: 12, color: d != null ? AppColors.gold : AppColors.text),
          ),
        ),
        if (puede) const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
      ]),
    );
  }

  String nombreDeCategoria(String cat) => switch (cat) {
        'striking' => 'el golpeo',
        'grappling' => 'la lucha',
        'submissions' => 'el jiu-jitsu',
        _ => 'la defensa',
      };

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

  /// Lo que dicen los expertos (lib/pronostico.dart).
  Widget _lineaExpertos(Fighter rival) {
    final m = widget.manager;
    final List<Pronostico> p = m.pronosticosContra(rival);
    final int conmigo = p.where((x) => x.conmigo).length;
    final bool favorito = conmigo * 2 > p.length;
    return Pressable(
      onTap: () => _verExpertos(rival, p),
      scale: 0.99,
      child: Row(children: [
        Icon(Icons.how_to_vote, size: 16, color: favorito ? AppColors.success : AppColors.warning),
        const SizedBox(width: 8),
        Expanded(
          child: Tx(
            favorito
                ? 'Los expertos: $conmigo de ${p.length} van contigo.'
                : 'Los expertos: ${p.length - conmigo} de ${p.length} van con ${rival.name.split(' ').last}.',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.body(size: 12, color: AppColors.text),
          ),
        ),
        const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
      ]),
    );
  }

  void _verExpertos(Fighter rival, List<Pronostico> p) {
    final m = widget.manager;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx('LOS EXPERTOS', style: AppTheme.display(size: 20)),
            const SizedBox(height: 4),
            Tx('Quién creen que gana. Callarles la boca también cuenta.',
                style: AppTheme.body(size: 12.5, color: AppColors.muted)),
            const SizedBox(height: 12),
            for (final x in p)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Tx(x.experto, style: AppTheme.body(size: 13.5, color: AppColors.text, weight: FontWeight.w700)),
                      Tx(x.medio, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Tx(
                      (x.conmigo ? m.currentFighter.name : rival.name).split(' ').last.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.display(size: 15, color: x.conmigo ? AppTheme.skin.ink : AppTheme.rival),
                    ),
                  ),
                ]),
              ),
          ]),
        ),
      ),
    );
  }

  /// La fila que pliega y despliega los detalles de la pelea. Plegada, enseña
  /// cómo llegarías (lo que más cambia de un día a otro).
  Widget _cabeceraDetallesDelCamp() {
    final m = widget.manager;
    final Llegada l = m.llegadaALaPelea;
    final Color color = switch (l) {
      Llegada.fresco => AppColors.success,
      Llegada.aPunto => AppColors.text,
      Llegada.cargado => AppColors.warning,
      Llegada.pasado => AppColors.danger,
    };
    return Pressable(
      key: const Key('detallesDelCamp'),
      scale: 0.99,
      onTap: () => _recarga(() => _detallesDelCamp = !_detallesDelCamp),
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
        decoration: BoxDecoration(
          color: AppColors.cardHigh,
          border: Border(left: BorderSide(color: color, width: 3)),
        ),
        child: Row(children: [
          Icon(Icons.insights, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Tx(
                _detallesDelCamp
                    ? traducir('Detalles de la pelea')
                    : '${traducir('Detalles de la pelea')} · ${traducir('llegarías')} '
                        '${traducir(nombreDeLlegada(l).toLowerCase())} (${m.fatigue.round()}%)',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 12, color: AppColors.text, weight: FontWeight.w700)),
          ),
          Icon(_detallesDelCamp ? Icons.expand_less : Icons.expand_more, size: 20, color: AppColors.muted),
        ]),
      ),
    );
  }

  /// Cómo llegarías a la pelea si fuera hoy (lib/llegada.dart).
  Widget _lineaDeLlegada() {
    final m = widget.manager;
    final Llegada l = m.llegadaALaPelea;
    final Color color = switch (l) {
      Llegada.fresco => AppColors.success,
      Llegada.aPunto => AppColors.text,
      Llegada.cargado => AppColors.warning,
      Llegada.pasado => AppColors.danger,
    };
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.battery_charging_full, size: 16, color: color),
      const SizedBox(width: 8),
      Expanded(
        child: Tx.rich(
          TextSpan(children: [
            TextSpan(
                text: 'Llegarías: ${nombreDeLlegada(l).toLowerCase()} (fatiga ${m.fatigue.round()}%). ',
                style: AppTheme.body(size: 12, color: color, weight: FontWeight.w700)),
            TextSpan(text: consejoDeLlegada(l), style: AppTheme.body(size: 12, color: AppColors.muted)),
          ]),
        ),
      ),
    ]);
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
            'Deberes: ${d.claves.map((k) => kSubSkillNames[k] ?? k).join(' o ')} '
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
              siguiente == null ? 'Nada pendiente este año.' : textoDelObjetivo(siguiente),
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

  /// El vídeo del rival y la rueda de prensa caliente: una vez por pelea,
  /// cuando tocan (lib/manager.dart, "Ocho más").
  List<Widget> _recompensasDelCampamento() {
    final m = widget.manager;
    final String rival = m.scheduledFight?.opponent.name ?? '';
    return [
      if (m.puedesVerElVideo)
        BotonDeAnuncio(
          key: const Key('videoDelRival'),
          titulo: 'Vídeo del rival',
          descripcion: 'Tu equipo estudia las últimas peleas de $rival: tu plan de pelea cuenta como trabajado '
              'entero y rinde un 30% más. Si ataca lo que mejor hace, al menos no te castiga. Una vez por pelea.',
          premio: 'Plan al 100% y +30%',
          alCobrar: () {
            _recarga(m.verElVideoDelRival);
            _autoSave();
            _avisarArriba(traducir('Vídeo estudiado: tu plan de pelea, a punto.'));
          },
        ),
      if (m.puedesHacerRuedaCaliente)
        BotonDeAnuncio(
          key: const Key('ruedaCaliente'),
          titulo: 'Rueda de prensa caliente',
          descripcion: 'Vendes la pelea con $rival ante las cámaras sin que se te vaya de las manos: la promotora '
              'sube tu bolsa un 5%, ganas seguidores y la rivalidad se calienta. Una vez por pelea.',
          premio: 'Bolsa +5% y seguidores',
          alCobrar: () {
            ({int seguidores, int bolsa})? r;
            _recarga(() => r = m.hacerRuedaCaliente());
            _autoSave();
            if (r != null && r!.bolsa > 0) {
              sfx(Sfx.coin);
              _avisarArriba('${traducir('Rueda de prensa caliente')}: '
                  '${traducir('bolsa de')} ${fmtDinero(r!.bolsa)}, +${cifraCorta(r!.seguidores)} ${traducir('seguidores')}');
            }
          },
        ),
    ];
  }

  Widget _lineaDelPlan() {
    final m = widget.manager;
    final PlanDePelea? p = m.planActual;
    final int dias = (m.scheduledFight?.avancesConPlan ?? 0) * 2;
    final bool hecho = (m.scheduledFight?.avancesConPlan ?? 0) >= kAvancesParaElPlan;
    return Pressable(
      onTap: _elegirPlan,
      scale: 0.99,
      child: Row(children: [
        Icon(Icons.edit_note, size: 16, color: p == null ? AppColors.warning : AppTheme.skin.ink),
        const SizedBox(width: 8),
        Expanded(
          child: Tx(
            p == null
                ? 'Sin plan de pelea: estudia al rival y elige uno.'
                : 'Plan: ${nombreDelPlan(p).toLowerCase()} · $dias días trabajado${hecho ? '' : ' (aún verde)'}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.body(size: 12, color: p == null ? AppColors.warning : AppColors.text),
          ),
        ),
        const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
      ]),
    );
  }

  /// El presupuesto del campamento (lib/campamento_de_elite.dart).
  Widget _lineaDelCampamento() {
    final m = widget.manager;
    final NivelDeCampamento n = m.nivelDelCampamento;
    final int dias = (m.scheduledFight?.avancesConCampamento ?? 0) * 2;
    final bool hecho = (m.scheduledFight?.avancesConCampamento ?? 0) >= kAvancesParaElCampamento;
    final bool puedeSubir = n != NivelDeCampamento.total;
    return Pressable(
      key: const Key('lineaCampamento'),
      onTap: puedeSubir ? _elegirCampamento : null,
      scale: 0.99,
      child: Row(children: [
        Icon(Icons.groups, size: 16, color: n == NivelDeCampamento.casa ? AppColors.muted : AppColors.gold),
        const SizedBox(width: 8),
        Expanded(
          child: Tx(
            n == NivelDeCampamento.casa
                ? 'Campamento con lo de casa. ¿Traer sparrings y equipo?'
                : '${nombreDelNivel(n)} · $dias días trabajado${hecho ? '' : ' (aún verde)'}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.body(size: 12, color: n == NivelDeCampamento.casa ? AppColors.text : AppColors.gold),
          ),
        ),
        if (puedeSubir) const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
      ]),
    );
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
            if (lectura.teTienenEstudiado && lectura.patron != null) ...[
              const SizedBox(height: 8),
              Tx('Te esperan por ${nombreDelPatron(lectura.patron!)}: su campamento se ha preparado para eso. '
                  'Un plan que no esperan les pilla sin preparar.',
                  key: const Key('avisoEstudio'),
                  style: AppTheme.body(size: 12, color: AppColors.warning)),
            ],
            const SizedBox(height: 10),
            for (final p in PlanDePelea.values)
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
                    if (lectura.teTienenEstudiado && lectura.patron != null)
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
