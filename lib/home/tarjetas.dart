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
    Color acento = AppColors.gold,
  }) {
    return PanelCard(
      etiqueta: etiqueta,
      icono: icono,
      acento: acento,
      children: [
        Text(titulo.toUpperCase(), style: AppTheme.display(size: 18)),
        const SizedBox(height: 6),
        Text(descripcion, style: AppTheme.body(size: 13, height: 1.45)),
        const SizedBox(height: 14),
        CtaButton(label: opcionA, height: 46, color: acento, onColor: AppColors.bg, onPressed: onA),
        if (opcionB != null) ...[
          const SizedBox(height: 8),
          GhostButton(label: opcionB, onPressed: onB),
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
        Text(_moneyAdMsg, style: AppTheme.body(size: 13)),
        const SizedBox(height: 10),
        CtaButton(
          label: 'Ver anuncio: $rewardLabel',
          icon: Icons.play_circle_outline,
          height: 44,
          color: AppColors.gold,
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
    if (Random().nextInt(100) < 30) {
      await AdService.showRewarded(
        context,
        title: isRenewal ? '¡Contrato renovado!' : '¡Bienvenido a la liga!',
        description: isRenewal
            ? 'Ve un anuncio y gana +5 de Reputación extra por renovación.'
            : 'Ve un anuncio y gana +5 de Reputación extra como bonus de debut.',
        rewardLabel: '+5 Reputación',
        onRewarded: () => _recarga(() => widget.manager.bonusReputation += 5),
      );
    }
  }

  Widget _buildLeagueOfferCard() {
    final oferta = widget.manager.currentLeagueOffer!;
    final bool esGrande = oferta.league.acronym == 'DWC' || oferta.league.acronym == 'UFA';
    final colorLiga = PromoSkin.of(oferta.league.acronym);
    final String etiqueta = oferta.isRenewal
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
      icono: esGrande ? Icons.workspace_premium : Icons.assignment,
      acento: esGrande ? AppColors.gold : colorLiga.ink,
      children: [
        Text(oferta.league.name.toUpperCase(), style: AppTheme.display(size: 19)),
        const SizedBox(height: 8),
        Row(children: [
          _datoOferta(fmtDinero(oferta.purse), 'si ganas'),
          const SizedBox(width: 18),
          _datoOferta('${oferta.fights}', oferta.fights == 1 ? 'pelea' : 'peleas'),
          const SizedBox(width: 18),
          _datoOferta(oferta.league.acronym, oferta.league.region),
        ]),
        if (oferta.league.acronym == 'DWC') ...[
          const SizedBox(height: 10),
          Text(t('oneFightDeal'), style: AppTheme.body(size: 12, color: AppColors.gold)),
        ],
        if (oferta.isFirstPro) ...[
          const SizedBox(height: 10),
          Text(t('firstProContract'), style: AppTheme.body(size: 12, color: AppColors.muted)),
        ],
        const SizedBox(height: 12),
        if (oferta.isFirstPro)
          CtaButton(label: t('signProContract'), height: 46, onPressed: _firmarLiga)
        else
          Row(children: [
            Expanded(
              child: GhostButton(
                label: 'Rechazar',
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
        Text(valor, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.stat(size: 18, color: AppColors.gold)),
        Text(etiqueta, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 11, color: AppColors.muted)),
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
        Text(nombre.toUpperCase(), style: AppTheme.display(size: 17)),
        const SizedBox(height: 4),
        Text(texto, style: AppTheme.body(size: 12.5)),
        if (detalle != null) ...[
          const SizedBox(height: 4),
          Text(detalle, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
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
        FightPoster(
          tu: m.currentFighter,
          rival: opponent,
          cabecera: oferta.peso != null
              ? 'Una noche en ${nombrePeso(oferta.peso!).toLowerCase()}  ·  #${opponent.rank}'
              : (sinRanking ? 'Oferta de pelea' : 'Oferta de pelea  ·  rival ${opponent.rankString}'),
          pie: '${fmtDinero(oferta.purse)}  ·  Día ${oferta.targetWeek * 2}, mes ${oferta.targetMonth} / ${oferta.targetYear}',
          trailing: rivalidad == null ? null : TagChip(rivalidad, color: AppColors.danger),
        ),
        const SizedBox(height: 8),
        OctaCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TaleOfTheTape(tu: m.currentFighter, rival: opponent, compacta: true),
            const SizedBox(height: 8),
            if (oferta.peso != null) ...[
              Text('Pelea de una sola noche en ${nombrePeso(oferta.peso!).toLowerCase()} '
                  '(límite ${limiteKg(oferta.peso!).toStringAsFixed(1)} kg): no cambia tu ranking ni el suyo.',
                  style: AppTheme.body(size: 12, color: AppColors.warning)),
              const SizedBox(height: 6),
            ],
            _previsionDePeso(oferta),
            const SizedBox(height: 6),
            // Antes se cobraba la bolsa entera pasara lo que pasara.
            Text('Cobras ${fmtDinero(oferta.purse)} si ganas y ${fmtDinero(oferta.purse ~/ 2)} '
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
              // En el torneo IMAF la pelea es obligatoria: no se puede rechazar.
              if (m.isProfessional) ...[
                Expanded(
                  child: GhostButton(
                    label: 'Rechazar (${3 - m.rejectedFights})',
                    onPressed: m.rejectedFights >= 3 ? null : () => _recarga(() => m.declineOffer()),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: CtaButton(
                  label: m.isProfessional ? 'Aceptar' : 'Aceptar (obligatorio)',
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
    return Text(
      grado == Corte.ninguno
          ? 'Pesas ${kg(m.pesoNatural)}: darías el peso sin cortar.'
          : 'Con ${avances * 2} días de aviso llegarías al pesaje con ${kg(llegada)}: ${pct1(pct)} de agua '
              '(${nombreDelCorte(grado)}).',
      style: AppTheme.body(size: 11.5, color: c, weight: grado.index >= Corte.duro.index ? FontWeight.w600 : null),
    );
  }

  /// Torneo K.O.T.S. en curso. Compacto: no puede pedir scroll.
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
        Text('${t('kotsNoRecord')}${t('kotsNoRecordTail')}',
            style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        if (m.kotsUFARisk) ...[
          const SizedBox(height: 6),
          Text(t('ufaForbids'), style: AppTheme.body(size: 11.5, color: AppColors.danger)),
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
        Text(texto.toUpperCase(), style: AppTheme.display(size: 11, color: c)),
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
