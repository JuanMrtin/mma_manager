part of '../home_screen.dart';

/// Las tarjetas del Inicio: decisiones, ofertas y el torneo K.O.T.S.
extension _Tarjetas on _HomeScreenState {
  /// LA forma de una decisión en el juego. Una sola.
  ///
  /// Todo lo que sea "elige A o B" pasa por aquí. Sin segunda opción sirve
  /// igual para lo que no se puede rechazar.
  Widget _decisionCard({
    required String etiqueta,
    required IconData icono,
    required String titulo,
    required String descripcion,
    required String opcionA,
    required VoidCallback onA,
    String? opcionB,
    VoidCallback? onB,
    String? opcionC,
    VoidCallback? onC,
    bool iguales = false,
    String consejo = '',
    Color acento = AppColors.gold,
  }) {
    // Una sola respuesta corta ("Entendido") es un botón normal; con varias, o
    // si es una frase, cada una en su caja y entera.
    final bool unaCorta = opcionB == null && opcionA.length <= 24;
    return TarjetaDeDecision(
      etiqueta: etiqueta,
      icono: icono,
      acento: acento,
      titulo: NameOverrides.textoVisible(titulo).toUpperCase(),
      texto: NameOverrides.textoVisible(descripcion),
      consejo: consejo.isEmpty ? null : LineaDeConsejo(consejo),
      pregunta: opcionB != null,
      opciones: [
        if (unaCorta)
          CtaButton(label: opcionA, height: 46, color: acento, onColor: AppColors.bg, onPressed: onA)
        else
          BotonDeOpcion(
              texto: opcionA,
              indice: opcionB == null ? -1 : 0,
              color: acento,
              destacado: !iguales,
              onPressed: onA),
        if (opcionB != null) ...[
          const SizedBox(height: 10),
          BotonDeOpcion(texto: opcionB, indice: 1, color: acento, onPressed: onB),
        ],
        if (opcionC != null) ...[
          const SizedBox(height: 10),
          BotonDeOpcion(texto: opcionC, indice: 2, color: acento, onPressed: onC),
        ],
      ],
    );
  }

  Widget _buildMoneyAdCard() {
    final int reward = widget.manager.premioAnuncio;
    final String rewardLabel = '+${fmtDinero(reward)}';
    return PanelCard(
      etiqueta: t('extraIncome'),
      icono: Icons.monetization_on,
      acento: AppColors.gold,
      trailing: Pressable(
        onTap: () => _recarga(() => _showMoneyAdCard = false),
        child: const Icon(Icons.close, color: AppColors.muted, size: 16),
      ),
      children: [
        Tx(_moneyAdMsg, style: AppTheme.body(size: 13)),
        const SizedBox(height: 10),
        CtaButton(
          label: AdService.etiqueta(rewardLabel),
          icon: Icons.play_circle_outline,
          height: 44,
          color: AppColors.oroLogo,
          onColor: AppColors.bg,
          sonido: Sfx.coin,
          onPressed: () => AdService.showRewarded(
            context,
            title: t('extraCoins'),
            description: _moneyAdMsg,
            rewardLabel: rewardLabel,
            onRewarded: () => _recarga(() {
              widget.manager.cobrarAnuncio();
              _showMoneyAdCard = false;
            }),
          ),
        ),
      ],
    );
  }

  Future<void> _firmarLiga() async {
    final m = widget.manager;
    final bool isRenewal = m.currentLeagueOffer!.isRenewal;
    sfx(Sfx.success);
    Haptics.exito();
    _recarga(() => m.acceptLeagueOffer());
    _actualizarPiel();
    _autoSave();
    // Un anuncio no corta el tutorial guiado.
    if (!Tutorial.instancia.activo && AdService.hayRecompensado && nuevoAzar().nextInt(100) < 30) {
      await AdService.showRewarded(
        context,
        preguntar: true,
        title: isRenewal ? '¡Contrato renovado!' : '¡Bienvenido a la liga!',
        description: isRenewal
            ? 'Ve un anuncio y gana +5 de Reputación extra por renovación.'
            : 'Ve un anuncio y gana +5 de Reputación extra como bonus de debut.',
        rewardLabel: '+5 Reputación',
        onRewarded: () => _recarga(() => widget.manager.bonusReputation += 5),
      );
    }
  }

  /// La mesa de negociación de la oferta de liga. Al volver: firmar, dejarlo,
  /// o nada (la mesa se queda como estaba, con su humor y sus rondas).
  Future<void> _abrirMesa() async {
    final bool? firmar = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => MesaNegociacionScreen(manager: widget.manager)),
    );
    if (!mounted) return;
    if (firmar == true) {
      await _firmarLiga();
    } else if (firmar == false) {
      _recarga(() => widget.manager.declineLeagueOffer());
      _actualizarPiel();
      _autoSave();
    } else {
      _recarga(() {});
      _autoSave();
    }
  }

  Widget _buildLeagueOfferCard() {
    final oferta = widget.manager.currentLeagueOffer!;
    final bool negociable = Manager.sePuedeNegociar(oferta);
    final terminos = widget.manager.terminosDe(oferta);
    final mesa = oferta.mesa;
    final bool esGrande = oferta.league.acronym == 'DWC' || oferta.league.acronym == 'UFA';
    final colorLiga = PromoSkin.of(oferta.league.acronym);
    final String etiqueta = oferta.anticipada
        ? 'Contrato nuevo antes de tiempo'
        : oferta.isRenewal
        ? 'Renovación'
        : (oferta.isFirstPro && oferta.purse == 0)
            ? 'IMAF'
            : oferta.isFirstPro
                ? 'Primer contrato'
                : oferta.league.acronym == 'DWC'
                    ? 'Contender Series'
                    : oferta.league.acronym == 'UFA'
                        ? 'La UFA llama'
                        : 'Oferta de liga';
    return PanelCard(
      etiqueta: etiqueta,
      foto: Escena.firma,
      fotoClave: 1,
      icono: esGrande ? Icons.workspace_premium : Icons.assignment,
      acento: esGrande ? AppColors.gold : colorLiga.ink,
      children: [
        Tx(oferta.league.name.toUpperCase(), style: AppTheme.display(size: 19)),
        const SizedBox(height: 8),
        Row(children: [
          // El torneo amateur no tiene bolsa.
          if (oferta.purse == 0)
            _datoOferta('Amateur', 'sin bolsa')
          else ...[
            _datoOferta(fmtDinero(terminos.bolsa), 'por pelear'),
            const SizedBox(width: 14),
            _datoOferta('+${fmtDinero(terminos.bonus)}', 'si ganas'),
          ],
          const SizedBox(width: 14),
          _datoOferta('${terminos.peleas}', terminos.peleas == 1 ? 'pelea' : 'peleas'),
          const SizedBox(width: 14),
          _datoOferta(oferta.league.siglas, oferta.league.region),
        ]),
        if (oferta.otras.isNotEmpty) ...[
          const SizedBox(height: 10),
          Tx('También pujan por ti:', style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          const SizedBox(height: 4),
          for (int i = 0; i < oferta.otras.length; i++)
            Pressable(
              scale: 0.99,
              onTap: () => _recarga(() => widget.manager.elegirOfertaDeLiga(i)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  const Icon(Icons.swap_horiz, size: 16, color: AppColors.gold),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Tx('${oferta.otras[i].league.name}  ·  ${oferta.otras[i].fights} '
                        '${oferta.otras[i].fights == 1 ? 'pelea' : 'peleas'} a ${fmtDinero(oferta.otras[i].purse)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(size: 12.5, color: AppColors.text)),
                  ),
                  Tx('VER', style: AppTheme.label(size: 10, color: AppColors.gold)),
                ]),
              ),
            ),
        ],
        if (!oferta.isRenewal)
          if (widget.manager.comoVolveriasA(oferta.league) case final String s when s.isNotEmpty) ...[
            const SizedBox(height: 8),
            Tx(s, key: const Key('comoVolverias'), style: AppTheme.body(size: 12.5, color: AppColors.gold)),
          ],
        if (!reglasDe(oferta.league.acronym).unificadas) ...[
          const SizedBox(height: 8),
          Tx('Reglas propias: ${reglasDe(oferta.league.acronym).etiquetas.join(' · ')}.',
              style: AppTheme.body(size: 11.5, color: AppColors.warning)),
        ],
        if (negociable) ...[
          const SizedBox(height: 8),
          Tx(
              [
                if (terminos.prima > 0) 'prima ${fmtDinero(terminos.prima)}',
                if (terminos.escalada > 0) '+${terminos.escalada}% por victoria',
                if (terminos.taquilla > 0) '${terminos.taquilla}% de taquilla',
                if (terminos.campeon == 1) 'cláusula de campeón',
                if (terminos.exclusividad > 0) '${terminos.exclusividad} días de exclusiva',
              ].join(' · '),
              style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          if (mesa != null && mesa.cerrada && !mesa.seLevantan) ...[
            const SizedBox(height: 6),
            TagChip(mesa.acuerdo ? 'Acuerdo cerrado en la mesa' : 'Su última oferta, sobre la mesa',
                color: mesa.acuerdo ? AppColors.success : AppColors.gold),
          ] else if (mesa != null && mesa.ronda > 0) ...[
            const SizedBox(height: 6),
            TagChip('Mesa abierta: ronda ${mesa.ronda} de ${mesa.rondasMax}', color: AppColors.cornerBlue),
          ],
        ],
        if (oferta.league.acronym == 'DWC') ...[
          const SizedBox(height: 10),
          Tx(t('oneFightDeal'), style: AppTheme.body(size: 12, color: AppColors.gold)),
          if (oferta.rival != null) ...[
            const SizedBox(height: 8),
            // El rival viene en el contrato: firmar es aceptar esta pelea, y
            // ya no se puede rechazar.
            Tx('Rival: ${oferta.rival!.name} (${oferta.rival!.wins}-${oferta.rival!.losses}-${oferta.rival!.draws})',
                style: AppTheme.body(size: 13)),
            Tx('Firmar es aceptar la pelea: en la Contender no se rechaza.',
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            const SizedBox(height: 6),
            GhostButton(
              label: t('viewRival'),
              icon: Icons.person_search,
              height: 36,
              onPressed: () => _showRivalInfoDialog(oferta.rival!),
            ),
          ],
        ],
        if (oferta.isFirstPro) ...[
          const SizedBox(height: 10),
          Tx(t('firstProContract'), style: AppTheme.body(size: 12, color: AppColors.muted)),
        ],
        const SizedBox(height: 12),
        if (negociable) ...[
          GhostButton(
            label: mesa != null && mesa.cerrada ? 'Ver la mesa' : 'Negociar',
            icon: Icons.handshake,
            height: 42,
            color: AppColors.gold,
            onPressed: _abrirMesa,
          ),
          const SizedBox(height: 8),
        ],
        if (oferta.isFirstPro)
          CtaButton(label: t('signProContract'), height: 46, onPressed: _firmarLiga)
        else
          Row(children: [
            Expanded(
              child: GhostButton(
                label: oferta.anticipada ? 'Seguir con el mío' : 'Rechazar',
                onPressed: () {
                  _recarga(() => widget.manager.declineLeagueOffer());
                  _actualizarPiel();
                  _autoSave();
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: CtaButton(label: 'Firmar', height: 44, onPressed: _firmarLiga)),
          ]),
      ],
    );
  }

  Widget _datoOferta(String valor, String etiqueta) {
    return Flexible(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Tx(valor, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.stat(size: 18, color: AppColors.gold)),
        Tx(etiqueta, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 11, color: AppColors.muted)),
      ]),
    );
  }

  Widget _tarjetaAgente({
    required String etiqueta,
    required IconData icono,
    required String nombre,
    required String texto,
    String? detalle,
    required String aceptar,
    required VoidCallback onAceptar,
    required VoidCallback onRechazar,
  }) {
    return PanelCard(
      etiqueta: etiqueta,
      icono: icono,
      children: [
        Tx(nombre.toUpperCase(), style: AppTheme.display(size: 17)),
        const SizedBox(height: 4),
        Tx(texto, style: AppTheme.body(size: 12.5)),
        if (detalle != null) ...[
          const SizedBox(height: 4),
          Tx(detalle, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        ],
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: GhostButton(label: t('reject'), onPressed: onRechazar)),
          const SizedBox(width: 10),
          Expanded(child: CtaButton(label: aceptar, height: 44, onPressed: onAceptar)),
        ]),
      ],
    );
  }

  Widget _buildAgentOfferNotifCard() {
    final m = widget.manager;
    final offer = m.pendingAgentOffer!;
    return _tarjetaAgente(
      etiqueta: t('agentOffer'),
      icono: Icons.handshake,
      nombre: offer.agent.name,
      texto: offer.pitch,
      detalle: '${offer.agent.feePercentage}% de comisión  ·  ${offer.proposedMonths} meses  ·  +${offer.agent.reputationBonus} de reputación',
      aceptar: t('sign'),
      onRechazar: () => _recarga(() => m.declineAgentOffer()),
      onAceptar: () {
        // Sin aviso al firmar: la tarjeta desaparece y el representante ya
        // aparece en su app.
        _recarga(() => m.acceptAgentOffer());
        _autoSave();
      },
    );
  }

  /// La promotora quiere ejercer la cláusula de campeón: sigues y defiendes, o
  /// dejas el cinturón vacante para irte.
  Widget _tarjetaClausulaDeCampeon() {
    final m = widget.manager;
    final String liga = m.currentLeague?.name ?? '';
    return PanelCard(
      key: const Key('tarjetaClausula'),
      etiqueta: 'Cláusula de campeón',
      icono: Icons.emoji_events,
      acento: AppColors.gold,
      children: [
        Tx('${traducir(liga)} ${traducir('quiere alargar tu contrato una pelea más, con la bolsa un 10% más alta. Con el cinturón, la única forma de irte es dejarlo vacante.')}',
            style: AppTheme.body(size: 13, color: AppColors.text, height: 1.35)),
        const SizedBox(height: 12),
        CtaButton(
          key: const Key('seguirConElCinturon'),
          label: 'Seguir y defender',
          icon: Icons.shield,
          onPressed: () => _recarga(() => _resultadoTexto = m.aceptarClausulaDeCampeon()),
        ),
        const SizedBox(height: 8),
        GhostButton(
          key: const Key('dejarElCinturon'),
          label: 'Dejar el cinturón e irte',
          icon: Icons.logout,
          onPressed: () => _recarga(() => _resultadoTexto = m.dejarElCinturonEIrte()),
        ),
      ],
    );
  }

  Widget _buildAgentRenewalNotifCard() {
    final m = widget.manager;
    final offer = m.pendingAgentRenewalOffer!;
    return _tarjetaAgente(
      etiqueta: t('contractRenewal'),
      icono: Icons.autorenew,
      nombre: offer.agent.name,
      texto: offer.pitch,
      aceptar: t('renew'),
      onRechazar: () => _recarga(() {
        m.pendingAgentRenewalOffer = null;
        m.agentRenewalRejected = true;
      }),
      onAceptar: () => _recarga(() {
        m.agentContract = AgentContract(
          agent: offer.agent,
          monthsRemaining: offer.proposedMonths,
          monthsTotal: offer.proposedMonths,
        );
        m.pendingAgentRenewalOffer = null;
      }),
    );
  }

  /// Las opciones de rival que deja la promotora, una por botón. La elegida es
  /// la que se ve en el cartel y la que se acepta.
  Widget _elegirRival(FightOffer oferta) {
    final m = widget.manager;
    // Siempre en el mismo orden, para que la elegida no salte de sitio.
    const orden = ['Su propuesta', 'El salto', 'La bolsa', 'La cómoda'];
    final List<FightOffer> todas = [oferta, ...oferta.otras]
      ..sort((a, b) => orden.indexOf(a.etiqueta ?? '').compareTo(orden.indexOf(b.etiqueta ?? '')));
    String detalle(FightOffer o) =>
        '${o.opponent.rank >= 1 && o.opponent.rank <= 15 ? '#${o.opponent.rank}' : 'Sin ranking'}  ·  ${fmtDinero(o.purse)}';
    return Row(children: [
      for (int i = 0; i < todas.length; i++) ...[
        if (i > 0) const SizedBox(width: 6),
        Expanded(
          child: OctaCard(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
            border: identical(todas[i], oferta) ? AppTheme.skin.ink : null,
            onTap: identical(todas[i], oferta)
                ? null
                : () => _recarga(() => m.elegirOpcion(oferta.otras.indexOf(todas[i]))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx((todas[i].etiqueta ?? '').toUpperCase(),
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.label(size: 9)),
              const SizedBox(height: 2),
              Tx(apellidoDe(todas[i].opponent.name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(size: 12.5, color: AppColors.text, weight: FontWeight.w700)),
              Tx(detalle(todas[i]),
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 10.5, color: AppColors.muted)),
            ]),
          ),
        ),
      ],
    ]);
  }

  /// Dónde sería la pelea: en casa o fuera, y lo que costaría el viaje.
  Widget _lineaSede(Sede s) {
    final m = widget.manager;
    final bool casa = s.pais == m.paisDelJugador;
    final int horas = horasDeDiferencia(s, m.paisDeBase);
    final bool viaje = viajeQueSeNota(s, m.paisDelJugador);
    final List<String> partes = [
      casa ? 'en casa, con el público de tu lado' : 'fuera de casa',
      if (horas >= kHorasDeJetLag) '$horas h de diferencia',
      if (s.altitud >= kAltitudQueSeNota) '${s.altitud} m de altitud',
    ];
    final Color c = casa ? AppColors.success : (viaje ? AppColors.warning : AppColors.muted);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.place, size: 15, color: c),
      const SizedBox(width: 8),
      // Cada trozo por su lado: la línea entera no está en el diccionario y,
      // traducida a trozos sueltos, salía "en casa, with el público de tu lado".
      Expanded(child: Tx('${s.nombre}: ${partes.map(traducir).join(' · ')}.', style: AppTheme.body(size: 12, color: c))),
    ]);
  }

  Widget _buildFightOfferCard() {
    final m = widget.manager;
    final oferta = m.currentOffer!;
    final opponent = oferta.opponent;
    // El jugador tiene que saber que el nombre que le ofrecen es el que le ganó
    // hace dos años.
    final bool esRival = m.rivals.contains(opponent.name);
    final int veces = m.rivalryFights[opponent.name] ?? 0;
    final String? rivalidad = !esRival
        ? null
        : (veces >= 2 ? 'Trilogía: bolsa +25%' : (veces >= 1 ? 'Revancha: bolsa +15%' : 'Cuenta pendiente'));
    final bool sinRanking = m.currentLeague?.acronym == 'DWC';

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TutorialAncla(AnclaTutorial.ofertaPelea, child: FightPoster(
          tu: m.currentFighter,
          rival: opponent,
          cabecera: m.unificacionContra(opponent) != null
              ? (m.unificacionContra(opponent) == kInterino
                  ? 'Unificación  ·  con el campeón interino'
                  : 'Unificación  ·  campeón contra campeón')
              : oferta.interino
              ? 'Cinturón interino'
              : oferta.eliminatoria
              ? 'Eliminatoria  ·  el que gane, al título'
              : oferta.sinCinturon
              ? 'Cuenta pendiente  ·  sin cinturón'
              : m.tienesElTiroPrometido && opponent.rank == 0
              ? 'Tu pelea por el título'
              : oferta.granPrix
              ? '${oferta.etiqueta ?? 'Torneo'}  ·  ${opponent.rankString}'
              : oferta.superpelea
              ? 'Superpelea  ·  campeón de ${oferta.rivalLiga}'
              : oferta.peso != null
              ? 'Una noche en ${nombrePeso(oferta.peso!).toLowerCase()}  ·  #${opponent.rank}'
              : (sinRanking ? 'Oferta de pelea' : 'Oferta de pelea  ·  rival ${opponent.rankString}'),
          pie: '${fmtDinero(oferta.purse)}  ·  Día ${oferta.targetWeek * 2}, mes ${oferta.targetMonth} / ${oferta.targetYear}',
          trailing: m.esCompanero(opponent.name)
              ? const TagChip('Compañero', color: AppColors.warning)
              : (rivalidad == null ? null : TagChip(rivalidad, color: AppColors.danger)),
        )),
        const SizedBox(height: 8),
        if (oferta.otras.isNotEmpty) ...[
          _elegirRival(oferta),
          const SizedBox(height: 8),
        ],
        OctaCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TutorialAncla(AnclaTutorial.ofertaDatos, child: TaleOfTheTape(tu: m.currentFighter, rival: opponent, compacta: true)),
            const SizedBox(height: 8),
            if (oferta.peso != null) ...[
              Tx('Pelea de una sola noche en ${nombrePeso(oferta.peso!).toLowerCase()} '
                  '(límite ${limiteKg(oferta.peso!).toStringAsFixed(1)} kg): no cambia tu ranking ni el suyo.',
                  style: AppTheme.body(size: 12, color: AppColors.warning)),
              const SizedBox(height: 6),
            ],
            _previsionDePeso(oferta),
            const SizedBox(height: 6),
            if (m.isProfessional && !oferta.superpelea && !oferta.granPrix) ...[
              Row(children: [
                const Icon(Icons.event_seat, size: 15, color: AppColors.muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Tx(
                    '${m.eventoEn(oferta.targetYear, oferta.targetMonth, oferta.targetWeek, rival: opponent)}  ·  '
                    '${nombreDePosicion(m.posicionDe(opponent, ano: oferta.targetYear, mes: oferta.targetMonth, semana: oferta.targetWeek))}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 12, color: AppColors.text, weight: FontWeight.w600),
                  ),
                ),
              ]),
              const SizedBox(height: 6),
            ],
            if (m.isProfessional && !oferta.superpelea) ...[
              Builder(builder: (_) {
                final p = m.pronosticosContra(opponent,
                    ano: oferta.targetYear, mes: oferta.targetMonth, semana: oferta.targetWeek);
                final int conmigo = p.where((x) => x.conmigo).length;
                return Tx(
                  conmigo * 2 > p.length
                      ? 'Los expertos: $conmigo de ${p.length} irían contigo.'
                      : 'Los expertos: ${p.length - conmigo} de ${p.length} irían con él.',
                  style: AppTheme.body(size: 12, color: AppColors.muted),
                );
              }),
              const SizedBox(height: 6),
            ],
            if (oferta.sede != null) ...[
              _lineaSede(oferta.sede!),
              const SizedBox(height: 6),
            ],
            if (!oferta.superpelea && !reglasDe(m.currentLeague?.acronym).unificadas) ...[
              Tx(reglasDe(m.currentLeague?.acronym).explicacion.join(' '),
                  style: AppTheme.body(size: 12, color: AppColors.warning)),
              const SizedBox(height: 6),
            ],
            if (m.esCompanero(opponent.name)) ...[
              Tx('${opponent.name} entrena contigo en ${m.gimnasioDeLosCompaneros}. Rechazarla no tiene '
                  'castigo; aceptarla rompe el equipo.',
                  style: AppTheme.body(size: 12, color: AppColors.danger)),
              const SizedBox(height: 6),
            ],
            Tx(
              '${traducir(comoTeVen(m.probabilidadContra(opponent)))}.',
              style: AppTheme.body(size: 12, color: AppColors.muted),
            ),
            const SizedBox(height: 6),
            if (oferta.granPrix) ...[
              Tx('Pelea del torneo: cuenta en tu récord, no en el ranking. Si la rechazas, quedas fuera del torneo.',
                  style: AppTheme.body(size: 12, color: AppColors.gold)),
              const SizedBox(height: 6),
            ],
            if (oferta.interino) ...[
              Tx(m.eresCampeonInterino
                      ? 'A cinco asaltos: defiendes tu cinturón interino mientras el campeón sigue de baja. '
                          'Cuando vuelva, se unifican en una sola pelea.'
                      : 'El campeón está de baja. A cinco asaltos: el que gane es campeón interino y, cuando '
                          'vuelva el campeón, se pelean los dos cinturones.',
                  style: AppTheme.body(size: 12, color: AppColors.gold)),
              const SizedBox(height: 6),
            ],
            if (oferta.eliminatoria) ...[
              Tx('El que gane pelea por el título en su siguiente combate. El que pierda vuelve a la cola.',
                  style: AppTheme.body(size: 12, color: AppColors.gold)),
              const SizedBox(height: 6),
            ],
            if (m.unificacionContra(opponent) != null) ...[
              Tx(m.unificacionContra(opponent) == kInterino
                      ? 'A cinco asaltos: campeón contra campeón interino, y el que gane se queda como único campeón.'
                      : 'Campeón contra campeón, a cinco asaltos: cada uno llega con su cinturón y el que gane se '
                          'queda como único campeón.',
                  style: AppTheme.body(size: 12, color: AppColors.gold)),
              const SizedBox(height: 6),
            ],
            if (oferta.superpelea) ...[
              Tx('Campeón contra campeón, a cinco asaltos. No hay cinturón ni ranking en juego: es dinero y '
                  'legado. Ganar dice quién es el mejor del peso; perder no te quita el título.',
                  style: AppTheme.body(size: 12, color: AppColors.gold)),
              const SizedBox(height: 6),
            ],
            if (oferta.pocoAviso) ...[
              Tx('Con días de aviso: sin campamento entero y con el corte encima. La promotora te lo '
                  'agradecerá ganes o pierdas.',
                  style: AppTheme.body(size: 12, color: AppColors.warning)),
              const SizedBox(height: 6),
            ],
            // Antes se cobraba la bolsa entera pasara lo que pasara.
            Tx('Cobras ${fmtDinero(oferta.purse)} si ganas y ${fmtDinero(oferta.purse ~/ 2)} '
                'si pierdes, antes de la comisión del agente.',
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            const SizedBox(height: 10),
            GhostButton(
              label: t('viewRival'),
              icon: Icons.person_search,
              height: 36,
              onPressed: () => _showRivalInfoDialog(opponent),
            ),
            const SizedBox(height: 8),
            Row(children: [
              // En el torneo IMAF y en la Contender la pelea es obligatoria.
              if (m.isProfessional && m.currentLeague?.acronym != 'DWC') ...[
                Expanded(
                  child: GhostButton(
                    label: oferta.granPrix ? 'Dejar el torneo' : 'Rechazar (${3 - m.rejectedFights})',
                    onPressed: m.rejectedFights >= 3 && !oferta.granPrix ? null : () => _recarga(() => m.declineOffer()),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: CtaButton(
                  label: m.isProfessional && m.currentLeague?.acronym != 'DWC' ? 'Aceptar' : 'Aceptar (obligatorio)',
                  height: 44,
                  onPressed: () {
                    Haptics.confirma();
                    _recarga(() => m.acceptOffer());
                  },
                ),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }

  /// Con cuánto llegarías al pesaje de esta pelea: con poco aviso no da
  /// tiempo a hacer la dieta y el corte de agua se dispara.
  Widget _previsionDePeso(FightOffer oferta) {
    final m = widget.manager;
    final String peso = oferta.peso ?? m.currentFighter.weightClass;
    final int avances = m.avancesHasta(oferta.targetWeek, oferta.targetMonth, oferta.targetYear);
    final double llegada = m.llegadaPrevista(avances: avances, peso: peso);
    final double pct = m.aguaParaOferta(oferta, llegada);
    final Corte grado = gravedadDelCorte(pct);
    final Color c = switch (grado) {
      Corte.ninguno || Corte.normal => AppColors.muted,
      Corte.duro => AppColors.warning,
      _ => AppColors.danger,
    };
    return Tx(
      grado == Corte.ninguno
          ? 'Pesas ${kg(m.pesoNatural)}: darías el peso sin cortar.'
          : 'Con ${avances * 2} días de aviso llegarías al pesaje con ${kg(llegada)}: ${pct1(pct)} de agua '
              '(${nombreDelCorte(grado)}).',
      style: AppTheme.body(size: 11.5, color: c, weight: grado.index >= Corte.duro.index ? FontWeight.w600 : null),
    );
  }

  /// Torneo K.O.T.S. en curso. Compacto: no puede pedir scroll.
  /// El torneo de la promotora: ronda, quién sigue y el premio.
  Widget _bandaTorneo() {
    final m = widget.manager;
    final GrandPrix gp = m.granPrix!;
    final FormatoGP? f = kGrandPrix[gp.liga];
    final String nombre = f == null ? 'Torneo' : '${f.nombre[0].toUpperCase()}${f.nombre.substring(1)}';
    final String? rival = gp.rivalDe(m.currentFighter.name);
    return PanelCard(
      etiqueta: '$nombre ${gp.ano}',
      foto: Escena.golpe,
      fotoClave: 3,
      icono: Icons.emoji_events,
      acento: AppColors.gold,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
      children: [
        Row(children: [
          for (int i = 0; i < kRondasGP.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(child: _faseKots(kRondasGP[i], activa: gp.ronda == i, hecha: gp.ronda > i)),
          ],
        ]),
        const SizedBox(height: 7),
        Tx(
          '${gp.vivos.length} siguen en el cuadro'
          '${rival == null ? '' : '  ·  tu rival: $rival'}'
          '${f == null ? '' : '  ·  premio ${fmtDinero(f.premio)}'}',
          style: AppTheme.body(size: 11.5, color: AppColors.muted),
        ),
      ],
    );
  }

  /// El campeonato nacional: semifinal o final, y contra quién.
  Widget _bandaNacional() {
    final CampeonatoNacional n = widget.manager.nacional!;
    return PanelCard(
      etiqueta: n.nombre,
      icono: Icons.flag,
      acento: AppColors.gold,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
      children: [
        Row(children: [
          Expanded(child: _faseKots('Semifinal', activa: n.fase == 0, hecha: n.fase > 0)),
          const SizedBox(width: 6),
          Expanded(child: _faseKots('Final', activa: n.fase == 1, hecha: false)),
        ]),
        const SizedBox(height: 7),
        Tx('Peleas oficiales que cuentan en tu récord. El campeón se lleva '
            '${fmtDinero(premioNacional(widget.manager.currentLeague?.basePurse ?? 800))}.',
            style: AppTheme.body(size: 11.5, color: AppColors.muted)),
      ],
    );
  }

  /// El reality: en qué fase estás y con qué equipo.
  Widget _bandaReality() {
    final Reality r = widget.manager.reality!;
    return PanelCard(
      etiqueta: kNombreReality,
      icono: Icons.live_tv,
      acento: AppColors.gold,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
      children: [
        Row(children: [
          for (int i = 0; i < kFasesReality.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(child: _faseKots(kFasesReality[i], activa: r.fase == i, hecha: r.fase > i)),
          ],
        ]),
        const SizedBox(height: 7),
        Tx(
          r.fase == 0
              ? 'Gana la pelea de entrada y entras en la casa.'
              : r.esLaFinal
                  ? 'La final es oficial, en directo en la UFA. Quien gana, firma por la UFA.'
                  : 'En la casa, equipo de ${r.entrenador}. A tres asaltos, sin empates y sin récord oficial.',
          style: AppTheme.body(size: 11.5, color: AppColors.muted),
        ),
      ],
    );
  }

  Widget _buildKotsBanner() {
    final m = widget.manager;
    final bool esFinal = m.kotsRound == 1;
    return PanelCard(
      etiqueta: t('kotsTournament'),
      icono: Icons.local_fire_department,
      acento: AppColors.warning,
      trailing: m.kotsTrophies > 0
          ? TagChip('${m.kotsTrophies}', color: AppColors.gold, icono: Icons.emoji_events)
          : null,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
      children: [
        Row(children: [
          Expanded(child: _faseKots('Semifinal', activa: !esFinal, hecha: esFinal)),
          const SizedBox(width: 6),
          Expanded(child: _faseKots('Gran final', activa: esFinal, hecha: false)),
        ]),
        const SizedBox(height: 7),
        Tx('${t('kotsNoRecord')}${t('kotsNoRecordTail')}',
            style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        if (m.kotsUFARisk) ...[
          const SizedBox(height: 6),
          Tx(t('ufaForbids'), style: AppTheme.body(size: 11.5, color: AppColors.danger)),
        ],
      ],
    );
  }

  Widget _faseKots(String texto, {required bool activa, required bool hecha}) {
    final Color c = hecha ? AppColors.success : (activa ? AppColors.warning : AppColors.muted);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5),
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: c.withValues(alpha: activa || hecha ? 0.14 : 0.05),
        shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: c.withValues(alpha: activa ? 0.8 : 0.3))),
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        if (hecha) ...[
          Icon(Icons.check, color: c, size: 12),
          const SizedBox(width: 4),
        ],
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Tx(texto.toUpperCase(), maxLines: 1, style: AppTheme.display(size: 11, color: c)),
          ),
        ),
      ]),
    );
  }

  Widget _buildBusinessSection({
    required String title,
    required Widget child,
    IconData sectionIcon = Icons.article_outlined,
  }) {
    return PanelCard(etiqueta: title, icono: sectionIcon, children: [child]);
  }
}
