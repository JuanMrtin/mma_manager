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
    final bool bloqueado = m.pendingEvent != null || _resultadoTexto.isNotEmpty;

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (m.pendingEvent != null) _buildPendingEventCard(),
        _buildOutcomeCard(),
        Opacity(
          opacity: bloqueado ? 0.3 : 1.0,
          child: IgnorePointer(
            ignoring: bloqueado,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _tiraPeleador(f),
              _medidores(),
              if (m.currentLeagueOffer != null) _buildLeagueOfferCard(),
              if (_showMoneyAdCard) _buildMoneyAdCard(),
              if (m.currentOffer != null) _buildFightOfferCard(),
              if (m.pendingAgentOffer != null) _buildAgentOfferNotifCard(),
              if (m.pendingAgentRenewalOffer != null) _buildAgentRenewalNotifCard(),
              if (m.isInKots) _buildKotsBanner(),
              if (m.scheduledFight != null)
                _cartelProximaPelea(diaDePelea, semanas)
              else if (m.fightsLeftOnContract > 0 && m.currentOffer == null)
                _notaEstado(Icons.hourglass_empty, t('waitingCall'))
              else if (m.fightsLeftOnContract <= 0 && m.currentLeagueOffer == null)
                _notaEstado(Icons.work_off,
                    'Eres agente libre. Avanza días para recibir ofertas de ligas.'),
              _panelAccion(diaDePelea, semanas),
            ]),
          ),
        ),
      ]),
    );
  }

  /// Rótulo de televisión: quién eres, dónde estás y cómo vienes.
  Widget _tiraPeleador(Fighter f) {
    final bool campeon = f.rank == 0;
    final String detalle =
        [if (f.nickname.isNotEmpty) '"${f.nickname}"', nombrePeso(f.weightClass)].join('  ');
    return OctaCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      border: campeon ? AppColors.gold.withValues(alpha: 0.5) : null,
      child: Row(children: [
        RankBadge(f.rank, height: 36),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(f.name.toUpperCase(),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 20)),
            const SizedBox(height: 2),
            Text(detalle,
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ]),
        ),
        const SizedBox(width: 10),
        Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
          Text('${f.wins}-${f.losses}-${f.draws}', style: AppTheme.stat(size: 18, color: AppColors.chalk)),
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
          TagChip('$racha V', color: AppColors.gold, icono: Icons.local_fire_department),
        ],
      ]),
    );
  }

  Future<void> _recuperarConAnuncio() => AdService.showRewarded(
        context,
        title: t('expressRecovery'),
        description: 'Ve un breve anuncio para eliminar toda tu fatiga al instante.',
        rewardLabel: 'Fatiga → 0%',
        onRewarded: () => _recarga(() => widget.manager.fatigue = 0.0),
      );

  Widget _notaEstado(IconData icono, String texto) {
    return OctaCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      color: AppColors.surface,
      child: Row(children: [
        Icon(icono, color: AppColors.muted, size: 18),
        const SizedBox(width: 10),
        Expanded(child: Text(texto, style: AppTheme.body(size: 12.5, color: AppColors.muted))),
      ]),
    );
  }

  /// El cartel de la próxima pelea.
  Widget _cartelProximaPelea(bool diaDePelea, int semanas) {
    final m = widget.manager;
    final s = m.scheduledFight!;
    final bool kots = s.isKotsFight;
    final String cabecera = kots
        ? (m.kotsRound == 1 ? 'K.O.T.S. Gran final, sin récord oficial' : 'K.O.T.S. Semifinal, sin récord oficial')
        : (m.currentLeague?.name ?? 'Próxima pelea');
    final String cuenta = diaDePelea
        ? 'HOY ES EL DÍA'
        : 'Faltan ${semanas > 15 ? '${semanas ~/ 15} mes${semanas ~/ 15 > 1 ? 'es' : ''} y ${(semanas % 15) * 2} días' : '${semanas * 2} días'}  ·  ${s.dateString}';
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
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(opponent.name.toUpperCase(), style: AppTheme.display(size: 20)),
                const SizedBox(height: 2),
                Text('${opponent.wins}-${opponent.losses}-${opponent.draws}  ·  ${opponent.rankString}',
                    style: AppTheme.body(size: 12.5, color: AppColors.muted)),
                const SizedBox(height: 14),
                TaleOfTheTape(tu: widget.manager.currentFighter, rival: opponent),
                const SizedBox(height: 12),
                Text(_getRivalTacticalAdvice(opponent, widget.manager.currentFighter),
                    style: AppTheme.body(size: 12.5, color: AppColors.chalk)),
                if (peleas.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text('Últimas peleas', style: AppTheme.body(size: 12, color: AppColors.muted, weight: FontWeight.w700)),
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
          Text(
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
            CtaButton(label: 'Ir al pesaje oficial', icon: Icons.monitor_weight, onPressed: _showWeighInDialog)
          else if (pendiente)
            CtaButton(label: 'Volver al pesaje', icon: Icons.monitor_weight, onPressed: () => _mostrarPesaje(p.texto))
          else
            CtaButton(label: '¡A pelear!', icon: Icons.sports_mma, sonido: Sfx.bell, onPressed: _launchFight),
        ],
      );
    }

    if (lesionado) {
      final int semanasBaja = m.injuredWeeks;
      final int mitad = (semanasBaja / 2).ceil();
      return PanelCard(
        etiqueta: 'Baja médica',
        icono: Icons.local_hospital,
        acento: AppColors.warning,
        children: [
          Text('Los médicos te han prohibido entrenar. Te quedan ${semanasBaja * 2} días de recuperación.',
              style: AppTheme.body(size: 13)),
          const SizedBox(height: 12),
          CtaButton(label: t('rest2Days'), icon: Icons.healing, onPressed: _restInjury),
          const SizedBox(height: 8),
          GhostButton(
            label: semanasBaja <= 1 ? 'Ya casi recuperado' : 'Ver anuncio: reducir a ${mitad * 2} días',
            icon: Icons.play_circle_outline,
            color: semanasBaja <= 1 ? null : AppColors.gold,
            onPressed: semanasBaja <= 1
                ? null
                : () => AdService.showRewarded(
                      context,
                      title: t('fastRecovery'),
                      description: 'Ve un anuncio y reduce tu baja de ${semanasBaja * 2} días a ${mitad * 2} días.',
                      rewardLabel: '-${(semanasBaja - mitad) * 2} días de baja',
                      onRewarded: () => _recarga(() => widget.manager.injuredWeeks = mitad),
                    ),
          ),
        ],
      );
    }

    if (enCamp) {
      final skills = _campTrainSubSkills;
      final bool sinElegir = skills.isEmpty && _campAction == 'train';
      return PanelCard(
        etiqueta: t('campActive'),
        icono: Icons.fitness_center,
        children: [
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
          const SizedBox(height: 8),
          _lineaDePeso(),
          const SizedBox(height: 10),
          CtaButton(
            label: sinElegir ? 'Elegir habilidades' : 'Avanzar 2 días',
            icon: sinElegir ? Icons.fitness_center : Icons.fast_forward,
            onPressed: sinElegir ? () => _irAGym() : _executeCampWeek,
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
        const SizedBox(height: 10),
        CtaButton(
          label: skills.isEmpty ? 'Elegir habilidades' : 'Avanzar 2 días',
          icon: skills.isEmpty ? Icons.fitness_center : Icons.fast_forward,
          onPressed: skills.isEmpty ? () => _irAGym() : _doSubSkillTraining,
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
          child: Text(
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

  Widget _resumenSeleccion(String texto, {required bool vacio}) {
    return Pressable(
      onTap: _irAGym,
      scale: 0.99,
      child: Row(children: [
        Icon(vacio ? Icons.touch_app : Icons.check_circle,
            size: 15, color: vacio ? AppColors.muted : AppTheme.skin.ink),
        const SizedBox(width: 8),
        Expanded(
          child: Text(texto,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.body(size: 13, color: vacio ? AppColors.muted : AppColors.text)),
        ),
        const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
      ]),
    );
  }
}
