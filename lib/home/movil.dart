part of '../home_screen.dart';

/// El móvil del peleador. Todo lo que no es pelear ni entrenar vive aquí:
/// prensa, redes, marcas, representante, dinero, negocios y ajustes. Las
/// pestañas de Negocios y Social han desaparecido de la pantalla principal.
extension _Movil on _HomeScreenState {
  static const List<String> _dock = ['prensa', 'redes', 'marcas', 'banco'];

  int get _noticiasSinLeer {
    final feed = widget.manager.socialNewsFeed;
    if (feed.isEmpty) return 0;
    final int i = _ultimaNoticiaLeida == null ? feed.length : feed.indexOf(_ultimaNoticiaLeida!);
    return i < 0 ? feed.length : i;
  }

  int get _mencionesSinLeer {
    final m = widget.manager;
    return m.socialFeed
        .where((p) =>
            !p.isPlayer &&
            p.content.contains(m.currentFighter.name) &&
            !_dismissedMentions.contains(p))
        .length;
  }

  int get _pendientesMarcas =>
      widget.manager.pendingRenewalOffers.length +
      (widget.manager.pendingSponsorOffer != null ? 1 : 0);

  /// Globo del botón del móvil.
  int _pendientesMovil() => _noticiasSinLeer + _mencionesSinLeer + _pendientesMarcas;

  List<PhoneApp> _appsDelMovil() => [
        PhoneApp(
          id: 'prensa', label: 'Prensa', icon: Icons.newspaper,
          colors: const [Color(0xFFFF8A4C), Color(0xFFD64A1E)],
          badge: () => _noticiasSinLeer,
          builder: (_) => _appPrensa(),
        ),
        PhoneApp(
          id: 'redes', label: 'Redes', icon: Icons.forum,
          colors: const [Color(0xFF5AA8FF), Color(0xFF2A5FD6)],
          badge: () => _mencionesSinLeer,
          builder: (_) => _buildSocialTab(),
        ),
        PhoneApp(
          id: 'marcas', label: 'Marcas', icon: Icons.workspace_premium,
          colors: const [Color(0xFFF6C744), Color(0xFFB8860B)],
          badge: () => _pendientesMarcas,
          builder: (_) => _pagina([_buildMultiSponsorSection()]),
        ),
        PhoneApp(
          id: 'banco', label: 'Banco', icon: Icons.account_balance,
          colors: const [Color(0xFF7FD66A), Color(0xFF2F8F2A)],
          builder: (_) => _appBanco(),
        ),
        PhoneApp(
          id: 'promotora', label: 'Promotora', icon: Icons.assignment,
          colors: const [Color(0xFFFF5C6C), Color(0xFFC21F3A)],
          builder: (_) => _appPromotora(),
        ),
        PhoneApp(
          id: 'agente', label: 'Agente', icon: Icons.business_center,
          colors: const [Color(0xFF6C8CFF), Color(0xFF3446C9)],
          builder: (_) => _pagina([_buildAgentSection()]),
        ),
        PhoneApp(
          id: 'esquina', label: 'Esquina', icon: Icons.groups,
          colors: const [Color(0xFF2ED1A3), Color(0xFF0E7C66)],
          builder: (_) => _appEsquina(),
        ),
        PhoneApp(
          id: 'negocios', label: 'Negocios', icon: Icons.storefront,
          colors: const [Color(0xFFFFD04D), Color(0xFFE08A00)],
          builder: (_) => _appNegocios(),
        ),
        PhoneApp(
          id: 'clinica', label: 'Clínica', icon: Icons.local_hospital,
          colors: const [Color(0xFF4FE0D6), Color(0xFF148F9C)],
          builder: (_) => _appClinica(),
        ),
        PhoneApp(
          id: 'agenda', label: 'Agenda', icon: Icons.event,
          colors: const [Color(0xFFFF7BAC), Color(0xFFC2306B)],
          builder: (_) => _appAgenda(),
        ),
        PhoneApp(
          id: 'logros', label: 'Logros', icon: Icons.emoji_events,
          colors: const [Color(0xFFB07CFF), Color(0xFF6B3CD6)],
          builder: (_) => _appLogros(),
        ),
        PhoneApp(
          id: 'archivo', label: 'Archivo', icon: Icons.inventory_2,
          colors: const [Color(0xFFC6CAD1), Color(0xFF6A707A)],
          builder: (_) => _appArchivo(),
        ),
        PhoneApp(
          id: 'guia', label: 'Guía', icon: Icons.menu_book,
          colors: const [Color(0xFFB4E26B), Color(0xFF5E9A1F)],
          builder: (_) => const _TutorialSheet(),
        ),
        PhoneApp(
          id: 'ajustes', label: 'Ajustes', icon: Icons.settings,
          colors: const [Color(0xFF9AA3B2), Color(0xFF4A5160)],
          pantallaCompleta: true,
          builder: (_) => SettingsScreen(alCambiarIdioma: () => _recarga(() {})),
        ),
      ];

  void _abrirMovil({String? app}) {
    final m = widget.manager;
    Navigator.of(context)
        .push(phoneRoute(PhoneHubScreen(
          apps: _appsDelMovil(),
          dock: _dock,
          fecha: m.currentDate,
          subtitulo: '${m.currentFighter.name}  ·  ${m.currentFighter.followerString} seguidores',
          nombre: m.currentFighter.name,
          bateria: (100 - m.fatigue).round(),
          revision: _revision,
          appInicial: app,
          resumen: (_) => _resumenMovil(),
          avisos: _avisosMovil,
          alAbrirApp: _alAbrirApp,
        )))
        .then((_) {
      if (!mounted) return;
      setState(() {});
      _actualizarPiel();
      _autoSave();
    });
  }

  /// Abrir una app cuenta como haber visto lo que tenía pendiente.
  void _alAbrirApp(String id) {
    final m = widget.manager;
    if (id == 'prensa' && m.socialNewsFeed.isNotEmpty) {
      _ultimaNoticiaLeida = m.socialNewsFeed.first;
    } else if (id == 'redes') {
      _marcarMencionesVistas();
    }
    _revision.value++;
  }

  Widget _resumenMovil() {
    final m = widget.manager;
    final f = m.currentFighter;
    return Row(children: [
      Expanded(
        child: PhoneWidgetTile(
          icono: Icons.people, color: AppColors.cornerBlue,
          titulo: 'SEGUIDORES', valor: f.followerString, sub: 'Prensa ${m.pressRating}/100',
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: PhoneWidgetTile(
          icono: Icons.payments, color: AppColors.gold,
          titulo: 'MARCAS',
          valor: '${fmtDinero(m.totalSponsorIncome)}/mes',
          sub: '${m.activeSponsors.length} de ${Manager.maxSponsorSlots} contratos',
        ),
      ),
    ]);
  }

  List<PhoneNotice> _avisosMovil() {
    final m = widget.manager;
    return [
      for (final o in m.pendingRenewalOffers)
        PhoneNotice('${o.sponsor.name} quiere renovar contigo', 'marcas', Icons.workspace_premium),
      for (final n in m.socialNewsFeed.take(_noticiasSinLeer.clamp(0, 6)))
        PhoneNotice(n, 'prensa', Icons.newspaper),
    ];
  }

  Widget _pagina(List<Widget> hijos) => ListView(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 30),
        children: hijos,
      );

  Widget _appPrensa() {
    final m = widget.manager;
    final int r = m.pressRating;
    final String lectura = r >= 90
        ? 'Élite: portada en todos los medios del deporte.'
        : r >= 70
            ? 'Estrella: los medios principales hablan de ti.'
            : r >= 50
                ? 'Notable: cobertura regular en prensa especializada.'
                : r >= 30
                    ? 'Emergente: apareces en la prensa local.'
                    : 'Desconocido: los medios no te han descubierto aún.';
    return _pagina([
      OctaCard(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text('REPUTACIÓN EN PRENSA', style: AppTheme.label())),
            Text('$r/100', style: AppTheme.stat(size: 16, color: AppColors.gold)),
          ]),
          const SizedBox(height: 6),
          GlowBar(value: r / 100, color: AppColors.gold, height: 6),
          const SizedBox(height: 6),
          Text(lectura, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        ]),
      ),
      if (m.socialNewsFeed.isEmpty)
        const EmptyNote(icono: Icons.newspaper, texto: 'Todavía no hay noticias sobre ti. Pelea y la prensa hablará.')
      else
        for (final n in m.socialNewsFeed)
          OctaCard(
            padding: const EdgeInsets.all(11),
            margin: const EdgeInsets.only(bottom: 7),
            cut: 7,
            child: Text(n, style: AppTheme.body(size: 12.5, color: AppColors.text)),
          ),
    ]);
  }

  Widget _filaImporte(String texto, int valor, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Expanded(child: Text(texto, style: AppTheme.body(size: 12.5))),
        Text('${valor >= 0 ? '+' : ''}${fmtDinero(valor)}',
            style: AppTheme.stat(size: 14, color: color ?? (valor >= 0 ? AppColors.success : AppColors.silver))),
      ]),
    );
  }

  Widget _appBanco() {
    final m = widget.manager;
    final int academia = m.academyLevel > 0 ? [0, 800, 2000, 4500][m.academyLevel] : 0;
    final int gym = (m.currentGym?.monthlyCost ?? 0) + (m.playerGym?.totalMonthlyCost ?? 0);
    final int vida = m.money > 100000 ? 4000 : (m.money > 50000 ? 1500 : (m.money > 10000 ? 700 : 300));
    final int ingresos = m.totalSponsorIncome + academia;
    final int gastos = gym + m.currentStaff.monthlyCost + m.currentDiet.monthlyCost + vida;
    return _pagina([
      OctaCard(
        cut: AppCut.hero,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('SALDO', style: AppTheme.label()),
          const SizedBox(height: 4),
          Text(fmtDinero(m.money), style: AppTheme.stat(size: 34, color: AppColors.gold)),
          const SizedBox(height: 10),
          _filaImporte('Patrocinios', m.totalSponsorIncome),
          if (academia > 0) _filaImporte('Academia', academia),
          _filaImporte('Gimnasio', -gym),
          if (m.currentStaff.monthlyCost > 0) _filaImporte('Staff', -m.currentStaff.monthlyCost),
          if (m.currentDiet.monthlyCost > 0) _filaImporte('Dieta', -m.currentDiet.monthlyCost),
          _filaImporte('Coste de vida', -vida),
          const Divider(height: 14),
          _filaImporte('Balance mensual', ingresos - gastos,
              color: ingresos >= gastos ? AppColors.success : AppColors.danger),
        ]),
      ),
      if (m.cuentasDelAno.isNotEmpty) _cuentas('Este año', m.cuentasDelAno),
      if (m.cuentasAnoPasado.isNotEmpty) _cuentas('El año pasado', m.cuentasAnoPasado),
      _seccionInversiones(),
    ]);
  }

  /// De dónde ha salido el dinero: lo que entra primero, de más a menos.
  Widget _cuentas(String titulo, Map<String, int> cuentas) {
    final List<MapEntry<String, int>> filas = cuentas.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final int total = cuentas.values.fold(0, (a, b) => a + b);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: AppSpace.md),
      AppTheme.sectionHeader(titulo),
      OctaCard(
        child: Column(children: [
          for (final e in filas) _filaImporte(e.key, e.value),
          const Divider(height: 14),
          _filaImporte('Total', total, color: total >= 0 ? AppColors.success : AppColors.danger),
        ]),
      ),
    ]);
  }

  Widget _seccionInversiones() {
    final m = widget.manager;
    return _buildBusinessSection(
      title: 'Inversiones',
      sectionIcon: Icons.trending_up,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (m.activeInvestments.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(t('noInvest'), style: AppTheme.body(size: 12.5, color: AppColors.muted)),
          )
        else
          for (final inv in m.activeInvestments)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(inv.name,
                        style: AppTheme.body(size: 13, color: inv.hasLost ? AppColors.danger : AppColors.text, weight: FontWeight.w700)),
                    Text(inv.hasLost ? 'Perdida' : '${inv.returnLabel}  ·  quedan ${inv.monthsLeft} meses',
                        style: AppTheme.body(size: 11.5, color: inv.hasLost ? AppColors.danger : AppColors.gold)),
                  ]),
                ),
                TagChip(inv.riskLabel, color: AppColors.gold),
              ]),
            ),
        if (m.activeInvestments.length < 3) ...[
          const Divider(height: 16),
          for (int i = 0; i < availableInvestments.length; i++)
            _filaInversion(i),
        ],
      ]),
    );
  }

  Widget _filaInversion(int i) {
    final m = widget.manager;
    final data = availableInvestments[i];
    final int coste = data['cost'] as int;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(data['name'] as String, style: AppTheme.body(size: 12.5, color: AppColors.text, weight: FontWeight.w700)),
            Text('+${fmtDinero(data['monthlyReturn'] as int)}/mes  ·  ${data['months']} meses',
                style: AppTheme.body(size: 11, color: AppColors.muted)),
          ]),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 86,
          child: GhostButton(
            label: fmtDinero(coste),
            height: 34,
            color: m.money >= coste ? AppColors.gold : null,
            onPressed: m.money >= coste ? () => _recarga(() => _avisar(m.investMoney(i))) : null,
          ),
        ),
      ]),
    );
  }

  void _avisar(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Widget _appPromotora() {
    final m = widget.manager;
    final liga = m.currentLeague;
    final int sat = m.promoterSatisfaction;
    final Color cSat = sat >= 60 ? AppColors.success : (sat >= 30 ? AppColors.warning : AppColors.danger);
    return _pagina([
      if (liga == null)
        OctaCard(child: EmptyNote(icono: Icons.work_off, texto: t('noContract')))
      else
        OctaCard(
          cut: AppCut.hero,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(liga.name.toUpperCase(), style: AppTheme.display(size: 20)),
            const SizedBox(height: 2),
            Text(liga.region, style: AppTheme.body(size: 12, color: AppColors.muted)),
            const SizedBox(height: 12),
            Row(children: [
              _datoCarrera('${m.fightsLeftOnContract}', 'Quedan'),
              _datoCarrera(fmtDinero(m.currentContractPurse), 'Bolsa'),
              _datoCarrera('${m.contractSize}', 'Contrato'),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: Text('SATISFACCIÓN', style: AppTheme.label())),
              Text(m.promoterSatisfactionLabel, style: AppTheme.body(size: 11.5, color: cSat)),
            ]),
            const SizedBox(height: 6),
            GlowBar(value: sat / 100, color: cSat, height: 7),
          ]),
        ),
    ]);
  }

  Widget _appEsquina() {
    final m = widget.manager;
    return _pagina([
      PanelCard(
        etiqueta: t('cornerTeam'),
        icono: Icons.groups,
        children: [
          for (final c in availableCorners)
            _opcionRadio(
              activa: m.currentCorner == c,
              titulo: '${c.name}  ·  ${fmtDinero(c.costPerFight)} por pelea',
              texto: c.description,
              onTap: () => _recarga(() => m.currentCorner = c),
            ),
          const SizedBox(height: 6),
          Text(t('cornerHeals'), style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        ],
      ),
    ]);
  }

  Widget _appClinica() {
    final m = widget.manager;
    final f = m.currentFighter;
    return _pagina([
      if (f.chronicInjuries.isNotEmpty)
        PanelCard(
          etiqueta: 'Lesiones crónicas',
          icono: Icons.healing,
          acento: AppColors.danger,
          children: [
            for (final ci in f.chronicInjuries)
              Text(ci.displayName, style: AppTheme.body(size: 12.5, color: AppColors.danger)),
            const SizedBox(height: 6),
            Text('${t('chronicCost')}${(f.chronicBurden * 5).clamp(0, 45)}${t('chronicCostTail')}',
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ],
        ),
      _buildBusinessSection(
        title: t('investSurgery'),
        sectionIcon: Icons.medical_services,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final item in availableShopItems)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item.name, style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
                    Text(item.description, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
                  ]),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 86,
                  child: GhostButton(
                    label: fmtDinero(item.price),
                    height: 34,
                    color: m.money >= item.price ? AppColors.gold : null,
                    onPressed: m.money >= item.price ? () => _buyItem(item) : null,
                  ),
                ),
              ]),
            ),
        ]),
      ),
    ]);
  }

  Widget _appNegocios() {
    final m = widget.manager;
    final int nivel = m.academyLevel;
    return _pagina([
      _buildBusinessSection(
        title: t('mmaAcademy'),
        sectionIcon: Icons.school,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (nivel == 0) ...[
            Text(t('noAcademy'), style: AppTheme.body(size: 12.5, color: AppColors.muted)),
            const SizedBox(height: 10),
            CtaButton(
              label: 'Abrir academia (${fmtDinero(25000)})',
              height: 44,
              onPressed: () => _recarga(() => _avisar(m.buildAcademy())),
            ),
          ] else ...[
            Text('Nivel $nivel/3  ·  +${fmtDinero([800, 2000, 4500][nivel - 1])}/mes',
                style: AppTheme.body(size: 13, color: AppColors.gold, weight: FontWeight.w700)),
            if (nivel < 3) ...[
              const SizedBox(height: 10),
              GhostButton(
                label: 'Mejorar a nivel ${nivel + 1} (${fmtDinero([25000, 60000, 120000][nivel])})',
                onPressed: () => _recarga(() => _avisar(m.buildAcademy())),
              ),
            ],
          ],
        ]),
      ),
      _buildBusinessSection(
        title: t('personalBrand'),
        sectionIcon: Icons.verified,
        child: m.hasPersonalBrand
            ? Text(t('brandRegistered'), style: AppTheme.body(size: 13, color: AppColors.success))
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(t('registerBrand'), style: AppTheme.body(size: 12.5, color: AppColors.muted)),
                const SizedBox(height: 10),
                CtaButton(
                  label: 'Registrar marca (${fmtDinero(15000)})',
                  height: 44,
                  onPressed: m.money >= 15000
                      ? () => _recarga(() => _avisar(m.buildPersonalBrand()))
                      : null,
                ),
              ]),
      ),
    ]);
  }

  Widget _filaAgenda(IconData icono, String titulo, String detalle, {Color? color}) {
    return OctaCard(
      padding: const EdgeInsets.all(11),
      margin: const EdgeInsets.only(bottom: 7),
      cut: 7,
      child: Row(children: [
        Icon(icono, size: 18, color: color ?? AppColors.silver),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(titulo, style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
            Text(detalle, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ]),
        ),
      ]),
    );
  }

  Widget _appAgenda() {
    final m = widget.manager;
    final s = m.scheduledFight;
    return _pagina([
      if (s != null)
        _filaAgenda(Icons.sports_mma, 'Pelea vs ${s.opponent.name}',
            '${s.dateString}  ·  en ${m.daysUntilFight()} días', color: AppColors.danger),
      if (m.currentLeague != null)
        _filaAgenda(Icons.assignment, 'Contrato con ${m.currentLeague!.name}',
            'Quedan ${m.fightsLeftOnContract} de ${m.contractSize} peleas'),
      if (m.agentContract != null)
        _filaAgenda(Icons.business_center, 'Representante: ${m.currentAgent.name}',
            'Quedan ${m.agentContract!.monthsRemaining} meses'),
      for (final c in m.activeSponsors)
        _filaAgenda(Icons.workspace_premium, c.sponsor.name,
            'Quedan ${c.monthsRemaining} meses', color: AppColors.gold),
      for (final inv in m.activeInvestments.where((i) => !i.hasLost))
        _filaAgenda(Icons.trending_up, inv.name, 'Quedan ${inv.monthsLeft} meses'),
      if (s == null && m.currentLeague == null && m.activeSponsors.isEmpty)
        const EmptyNote(icono: Icons.event, texto: 'Sin nada en el calendario. Las ofertas llegarán solas.'),
    ]);
  }

  Widget _appLogros() {
    final m = widget.manager;
    final f = m.currentFighter;
    return _pagina([
      Padding(
        padding: const EdgeInsets.only(bottom: AppSpace.md),
        child: Text(
          '${m.unlockedAchievements.length} de ${Manager.achievementDefs.length} desbloqueados',
          style: AppTheme.body(size: 12.5, color: AppColors.muted),
        ),
      ),
      if (m.kotsTrophies > 0)
        _filaAgenda(Icons.local_fire_department,
            '${m.kotsTrophies} ${m.kotsTrophies == 1 ? 'trofeo' : 'trofeos'} K.O.T.S.',
            'Rey de la calle', color: AppColors.warning),
      if (f.titleWins > 0)
        _filaAgenda(Icons.emoji_events,
            '${f.titleWins} ${f.titleWins == 1 ? 'título' : 'títulos'} y ${f.titleDefenses} ${f.titleDefenses == 1 ? 'defensa' : 'defensas'}',
            'Cinturones de tu carrera', color: AppColors.gold),
      for (final def in Manager.achievementDefs)
        _filaLogro(def, m.unlockedAchievements.contains(def['id'])),
    ]);
  }

  Widget _filaLogro(Map<String, dynamic> def, bool hecho) {
    final Color c = hecho ? AppColors.gold : AppColors.faint;
    return OctaCard(
      padding: const EdgeInsets.all(10),
      margin: const EdgeInsets.only(bottom: 6),
      cut: 7,
      border: hecho ? AppColors.gold.withValues(alpha: 0.4) : null,
      child: Row(children: [
        Icon(hecho ? Icons.emoji_events : Icons.lock_outline, size: 18, color: c),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(def['name'] as String,
                style: AppTheme.body(size: 12.5, color: hecho ? AppColors.text : AppColors.muted, weight: FontWeight.w700)),
            Text(def['desc'] as String, style: AppTheme.body(size: 11, color: AppColors.muted)),
          ]),
        ),
      ]),
    );
  }

  /// La memoria del deporte: quiénes se han ido mientras peleabas.
  /// Una página normal por encima de lo que haya abierto.
  void _abrirPagina(String titulo, List<Widget> hijos) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(title: Text(titulo.toUpperCase(), style: AppTheme.display(size: 18))),
        body: ListView(padding: const EdgeInsets.fromLTRB(12, 10, 12, 30), children: hijos),
      ),
    ));
  }

  void _abrirCaraACara(CaraACara c) {
    final m = widget.manager;
    final f = m.currentFighter;
    Widget cifra(int n, String etiqueta, Color color) => Expanded(
          child: Column(children: [
            Text('$n', style: AppTheme.stat(size: 40, color: color)),
            Text(etiqueta, style: AppTheme.label(size: 9)),
          ]),
        );

    _abrirPagina('Cara a cara', [
      Text(c.nombre.toUpperCase(), style: AppTheme.display(size: 24)),
      if (c.esRival) Text('Rival', style: AppTheme.body(size: 12.5, color: AppColors.danger)),
      const SizedBox(height: AppSpace.md),
      OctaCard(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(children: [
          cifra(c.ganadas, 'GANADAS', AppColors.success),
          cifra(c.empates, 'EMPATES', AppColors.muted),
          cifra(c.perdidas, 'PERDIDAS', AppColors.danger),
        ]),
      ),
      const SizedBox(height: AppSpace.md),
      OctaCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(children: [
          for (int i = 0; i < c.peleas.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            _filaPelea(c.peleas[i]),
          ],
        ]),
      ),
      if (f.rank != 0 || c.perdidas > 0) ...[
        const SizedBox(height: AppSpace.lg),
        Builder(
          builder: (ctx) => CtaButton(
            label: 'Pedir la revancha',
            icon: Icons.replay,
            onPressed: () {
              final String respuesta = m.pedirRevancha(c.nombre);
              ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(respuesta)));
              _revision.value++;
            },
          ),
        ),
      ],
    ]);
  }

  Widget _appArchivo() {
    final m = widget.manager;
    final leyendas = m.leyendasRetiradas;
    final List<CaraACara> caras = m.carasACara;
    return _pagina([
      AppTheme.sectionHeader('Palmarés'),
      if (m.palmares.isEmpty)
        const EmptyNote(icono: Icons.emoji_events, texto: 'Los premios de la gala de fin de año aparecerán aquí.')
      else
        for (final p in m.palmares)
          FilaLinea(titulo: p.titulo, detalle: '${p.ano}', icono: Icons.emoji_events, color: AppColors.gold, onTap: null),
      const SizedBox(height: AppSpace.md),
      AppTheme.sectionHeader('Cara a cara'),
      if (caras.isEmpty)
        const EmptyNote(icono: Icons.compare_arrows, texto: 'Aquí estarán los nombres con los que tienes historia.')
      else
        for (final c in caras)
          FilaLinea(
            titulo: c.nombre,
            detalle: '${c.ganadas}-${c.perdidas}${c.empates > 0 ? '-${c.empates}' : ''}',
            icono: Icons.compare_arrows,
            color: c.esRival ? AppColors.danger : AppColors.silver,
            onTap: () => _abrirCaraACara(c),
          ),
      const SizedBox(height: AppSpace.md),
      AppTheme.sectionHeader('Retirados'),
      if (leyendas.isEmpty)
        const EmptyNote(icono: Icons.inventory_2, texto: 'Aún no se ha retirado ningún nombre importante.')
      else
        for (final l in leyendas.take(60))
          OctaCard(
            padding: const EdgeInsets.all(10),
            margin: const EdgeInsets.only(bottom: 6),
            cut: 7,
            child: Row(children: [
              Icon(l.fueCampeon ? Icons.emoji_events : Icons.history,
                  size: 17, color: l.fueCampeon ? AppColors.gold : AppColors.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.nombre, style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
                  Text('${l.liga}  ·  ${l.edad} años  ·  ${l.ano}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(size: 11, color: AppColors.muted)),
                ]),
              ),
              Text(l.record, style: AppTheme.stat(size: 14, color: AppColors.silver)),
            ]),
          ),
    ]);
  }
}
