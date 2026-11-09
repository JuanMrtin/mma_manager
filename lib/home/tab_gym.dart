part of '../home_screen.dart';

/// GIMNASIO. Antes había dos listas de lo mismo: una de chips para elegir qué
/// entrenar y otra de barras para ver el nivel y pagar mejoras. Ahora cada
/// habilidad es una sola fila: tocarla la selecciona, y el precio de la derecha
/// la mejora con dinero.
extension _TabGym on _HomeScreenState {
  Widget _tabGym() {
    final m = widget.manager;
    final int semanas = m.weeksUntilFight();
    final bool diaDePelea = m.scheduledFight != null && semanas <= 0;
    final bool enCamp = m.scheduledFight != null && semanas > 0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 20),
      children: [
        AppTheme.screenHeader(
          enCamp ? 'Training camp' : 'Gimnasio',
          subtitle: enCamp ? 'Quedan ${semanas * 2} días para la pelea' : (m.currentGym?.name ?? m.playerGym?.name),
        ),
        if (m.injuredWeeks > 0)
          OctaCard(
            child: EmptyNote(
              icono: Icons.local_hospital,
              texto: 'Estás de baja: te quedan ${m.injuredWeeks * 2} días. Vuelve a Inicio para recuperarte.',
            ),
          )
        else if (diaDePelea)
          OctaCard(child: EmptyNote(icono: Icons.sports_mma, texto: t('gymClosed')))
        else ...[
          if (enCamp) ...[
            _selectorCamp(),
            const SizedBox(height: AppSpace.md),
            if (_campAction == 'sparring') _listaSparring(),
            if (_campAction == 'rest')
              OctaCard(
                child: Text(
                  'Recuperación activa: la fatiga baja y la moral sube. No mejoras ninguna habilidad, pero tampoco te expones a lesionarte.',
                  style: AppTheme.body(size: 13),
                ),
              ),
          ],
          if (!enCamp || _campAction == 'train') _listaHabilidades(enCamp),
          if (enCamp) ...[
            const SizedBox(height: 4),
            CtaButton(
              label: _campAction == 'rest'
                  ? 'Ejecutar día: descanso'
                  : (_campAction == 'sparring' ? 'Ejecutar día: sparring' : 'Ejecutar día de camp'),
              icon: Icons.fast_forward,
              onPressed: (_campAction == 'train' && _campTrainSubSkills.isEmpty) ||
                      (_campAction == 'sparring' && _campSparringPartner == null)
                  ? null
                  : _executeCampWeek,
            ),
            const SizedBox(height: AppSpace.lg),
          ],
          _seccionEquipo(),
        ],
        _seccionPeso(),
        _seccionDieta(),
        _seccionVida(),
      ],
    );
  }

  /// Tu cuerpo, el plan de dieta del campamento y el cambio de categoría.
  Widget _seccionPeso() {
    final m = widget.manager;
    final f = m.currentFighter;
    final bool enCamp = m.scheduledFight != null && m.weeksUntilFight() > 0;
    final String? arriba = categoriaVecina(f.weightClass, 1);
    final String? abajo = categoriaVecina(f.weightClass, -1);
    final double fondo = pesoConGrasa(
        m.masaMagra,
        grasaDeFondo(
            dieta: m.currentDiet, vida: m.lifestyle, disciplina: f.discipline,
            edad: f.age, lesionado: m.injuredWeeks > 0));
    return PanelCard(
      etiqueta: 'Peso y categoría',
      icono: Icons.monitor_weight,
      extra: kg(m.pesoNatural),
      children: [
        Row(children: [
          _cifraDelCuerpo('${(m.grasa * 100).round()}%', 'GRASA'),
          _cifraDelCuerpo(kg(m.masaMagra), 'MÚSCULO'),
          _cifraDelCuerpo(kg(limiteKg(f.weightClass)), 'LÍMITE'),
        ]),
        if (m.pesoReciente.length >= 3) ...[
          const SizedBox(height: 10),
          GraficaPeso(
            pesos: List.of(m.pesoReciente),
            limite: m.limiteDeLaPelea,
            color: AppTheme.skin.ink,
          ),
          Text('Tu peso, los últimos ${m.pesoReciente.length * 2} días.',
              style: AppTheme.body(size: 11, color: AppColors.muted)),
        ],
        const SizedBox(height: 10),
        if (enCamp)
          _planDeDieta()
        else
          Text('Sin pelea, con esta dieta y tu vida, tu cuerpo va hacia ${kg(fondo)}.',
              style: AppTheme.body(size: 12.5, color: AppColors.text)),
        const SizedBox(height: 6),
        Text('En ${nombrePeso(f.weightClass).toLowerCase()}', style: AppTheme.body(size: 12, color: AppColors.muted, weight: FontWeight.w700)),
        // En el campamento, el agua ya la dice el plan (con el margen de esta
        // pelea): aquí solo el tamaño, para no dar dos cifras distintas.
        for (final x in m.textoDeCategoria(f.weightClass).skip(enCamp ? 1 : 0))
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(x, style: AppTheme.body(size: 12, color: AppColors.silver, height: 1.35)),
          ),
        const SizedBox(height: 10),
        Row(children: [
          if (abajo != null)
            Expanded(
              child: GhostButton(
                label: 'Bajar',
                icon: Icons.south,
                height: 38,
                onPressed: () => _confirmarCambioDePeso(-1),
              ),
            ),
          if (abajo != null && arriba != null) const SizedBox(width: 8),
          if (arriba != null)
            Expanded(
              child: GhostButton(
                label: 'Subir',
                icon: Icons.north,
                height: 38,
                onPressed: () => _confirmarCambioDePeso(1),
              ),
            ),
        ]),
      ],
    );
  }

  Widget _cifraDelCuerpo(String valor, String etiqueta) => Expanded(
        child: Column(children: [
          Text(valor, style: AppTheme.stat(size: 17, color: AppColors.text)),
          const SizedBox(height: 2),
          Text(etiqueta, style: AppTheme.label(size: 9)),
        ]),
      );

  /// En el campamento: a qué ritmo hacer la dieta y con cuánto se llegará.
  Widget _planDeDieta() {
    final m = widget.manager;
    final double objetivo = m.objetivoDeSemana();
    final double llegada = m.llegadaPrevista();
    final double pct = m.aguaParaLlegada(llegada);
    final Corte grado = gravedadDelCorte(pct);
    final Color c = switch (grado) {
      Corte.ninguno || Corte.normal => AppColors.success,
      Corte.duro => AppColors.warning,
      _ => AppColors.danger,
    };
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('Dieta del campamento', style: AppTheme.body(size: 12.5, color: AppColors.text, weight: FontWeight.w700)),
      const SizedBox(height: 6),
      Row(children: [
        for (final r in RitmoDeCorte.values) ...[
          if (r != RitmoDeCorte.values.first) const SizedBox(width: 6),
          Expanded(child: _botonDeRitmo(r)),
        ],
      ]),
      const SizedBox(height: 6),
      Text(explicacionDelRitmo(m.ritmoDeCorte), style: AppTheme.body(size: 11.5, color: AppColors.muted)),
      const SizedBox(height: 6),
      Text(
        grado == Corte.ninguno
            ? 'Darás el peso sin cortar.'
            : '${(llegada - objetivo).abs() < 0.15 ? 'Llegarás a la semana de pelea con ${kg(llegada)}, lo planeado: ' : 'El plan es llegar a la semana de pelea con ${kg(objetivo)}, pero llegarás con ${kg(llegada)}: '}'
                '${pct1(pct)} de agua que sacar, ${nombreDelCorte(grado)}.',
        style: AppTheme.body(size: 12.5, color: c, weight: FontWeight.w600),
      ),
    ]);
  }

  Widget _botonDeRitmo(RitmoDeCorte r) {
    final m = widget.manager;
    final bool sel = m.ritmoDeCorte == r;
    return Pressable(
      sonido: Sfx.select,
      onTap: () => _recarga(() => m.ritmoDeCorte = r),
      child: Container(
        height: 34,
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: sel ? AppTheme.skin.primary : AppColors.card,
          shape: CorteBorder(
              cut: AppCut.chip, side: BorderSide(color: sel ? AppTheme.skin.primary : AppColors.border)),
        ),
        child: Text(nombreDelRitmo(r),
            style: AppTheme.display(size: 13, color: sel ? AppTheme.skin.onPrimary : AppColors.muted, spacing: 0.6)),
      ),
    );
  }

  /// Antes de cambiar de categoría se cuenta lo que pasa, con tu cuerpo de hoy.
  Future<void> _confirmarCambioDePeso(int paso) async {
    final m = widget.manager;
    final f = m.currentFighter;
    final String nueva = categoriaVecina(f.weightClass, paso)!;
    if (m.scheduledFight != null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Tienes una pelea firmada: primero hay que pelearla.'),
      ));
      return;
    }
    final bool campeon = f.rank == 0;
    final List<String> puntos = [
      'Límite de ${kg(limiteKg(nueva))}. Pesas ${kg(m.pesoNatural)}, con ${kg(m.masaMagra)} de músculo.',
      ...m.textoDeCategoria(nueva),
      f.rank <= 5 ? 'Llegas con nombre: entras en el #10.' : 'Empiezas sin ranking.',
      if (campeon) 'Dejas vacante tu cinturón: lo hereda el aspirante.',
      'Se cae la oferta de pelea que tengas sobre la mesa.',
    ];
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text('${paso > 0 ? 'Subir' : 'Bajar'} a ${nombrePeso(nueva).toLowerCase()}'.toUpperCase(),
            style: AppTheme.display(size: 19)),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final p in puntos)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(p, style: AppTheme.body(size: 13, height: 1.4)),
            ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(t('cancel2'))),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(paso > 0 ? 'Subir' : 'Bajar')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    String texto = '';
    _recarga(() => texto = m.cambiarDeCategoria(paso));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Widget _selectorCamp() {
    return Row(children: [
      _campTabButton('Entrenar', 'train', Icons.fitness_center),
      const SizedBox(width: 8),
      _campTabButton('Sparring', 'sparring', Icons.people),
      const SizedBox(width: 8),
      _campTabButton('Descansar', 'rest', Icons.bed),
    ]);
  }

  Widget _listaHabilidades(bool enCamp) {
    final m = widget.manager;
    final f = m.currentFighter;
    final Set<String> elegidas = enCamp ? _campTrainSubSkills : _selectedSubSkills;
    final int maximo = enCamp ? 3 : 2;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AppTheme.sectionHeader(
        'Qué entrenar',
        trailing: TagChip('${elegidas.length}/$maximo',
            color: elegidas.isEmpty ? AppColors.muted : AppTheme.skin.ink),
      ),
      for (final cat in kSubSkillsByCategory.entries)
        OctaCard(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text((kSubSkillCategoryLabel[cat.key] ?? cat.key).toUpperCase(),
                style: AppTheme.label(size: 10)),
            const SizedBox(height: 6),
            for (final skill in cat.value)
              _filaHabilidad(skill, f.subSkills[skill] ?? 60, elegidas, maximo),
          ]),
        ),
    ]);
  }

  Widget _filaHabilidad(String skill, int valor, Set<String> elegidas, int maximo) {
    final m = widget.manager;
    final bool marcada = elegidas.contains(skill);
    final bool puede = marcada || elegidas.length < maximo;
    final int coste = subSkillBuyCost(valor);
    final Color c = tierColor(valor);

    return Pressable(
      scale: 0.99,
      sonido: Sfx.select,
      onTap: puede
          ? () => _recarga(() {
                if (marcada) {
                  elegidas.remove(skill);
                } else {
                  elegidas.add(skill);
                }
              })
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Icon(marcada ? Icons.check_box : Icons.check_box_outline_blank,
              size: 18,
              color: marcada ? AppTheme.skin.ink : (puede ? AppColors.muted : AppColors.border)),
          const SizedBox(width: 9),
          Expanded(
            flex: 5,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(kSubSkillNames[skill] ?? skill,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(size: 12.5, color: marcada ? AppColors.text : AppColors.silver,
                      weight: marcada ? FontWeight.w700 : FontWeight.w400)),
              Text(subSkillTierLabel(valor), style: AppTheme.label(size: 8.5, color: c)),
            ]),
          ),
          const SizedBox(width: 8),
          Expanded(flex: 4, child: GlowBar(value: valor / 100, color: c, height: 6)),
          const SizedBox(width: 8),
          SizedBox(width: 24, child: Text('$valor', textAlign: TextAlign.right, style: AppTheme.stat(size: 15, color: c))),
          const SizedBox(width: 8),
          SizedBox(
            width: 58,
            child: coste < 0
                ? Text('MÁX', textAlign: TextAlign.center, style: AppTheme.label(size: 9))
                : Pressable(
                    sonido: Sfx.coin,
                    onTap: m.money >= coste
                        ? () => _recarga(() => m.buySubSkillUpgrade(skill))
                        : null,
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: ShapeDecoration(
                        color: m.money >= coste
                            ? AppColors.gold.withValues(alpha: 0.12)
                            : AppColors.surface,
                        shape: CorteBorder(cut: AppCut.chip,
                          side: BorderSide(
                              color: m.money >= coste
                                  ? AppColors.gold.withValues(alpha: 0.5)
                                  : AppColors.border),
                        ),
                      ),
                      child: Text(fmtDinero(coste),
                          maxLines: 1,
                          style: AppTheme.stat(
                              size: 12, color: m.money >= coste ? AppColors.gold : AppColors.faint)),
                    ),
                  ),
          ),
        ]),
      ),
    );
  }

  Widget _listaSparring() {
    final m = widget.manager;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AppTheme.sectionHeader('Compañero de sparring'),
      for (final p in availableSparringPartners)
        OctaCard(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 8),
          border: _campSparringPartner == p ? AppTheme.skin.ink : null,
          onTap: m.money >= p.cost ? () => _recarga(() => _campSparringPartner = p) : null,
          child: Row(children: [
            Icon(_campSparringPartner == p ? Icons.radio_button_checked : Icons.radio_button_off,
                size: 18,
                color: _campSparringPartner == p ? AppTheme.skin.ink : AppColors.muted),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(
                    child: Text(p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(
                            size: 13,
                            color: m.money >= p.cost ? AppColors.text : AppColors.muted,
                            weight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 6),
                  for (int i = 0; i < p.qualityLevel; i++)
                    const Icon(Icons.star, color: AppColors.gold, size: 10),
                ]),
                Text(p.specialty,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 11, color: AppColors.muted)),
              ]),
            ),
            const SizedBox(width: 8),
            Text(p.cost == 0 ? 'GRATIS' : fmtDinero(p.cost),
                style: AppTheme.stat(size: 14, color: m.money >= p.cost ? AppColors.gold : AppColors.danger)),
          ]),
        ),
    ]);
  }

  /// Gimnasio y staff.
  Widget _seccionEquipo() {
    final m = widget.manager;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: AppSpace.sm),
      AppTheme.sectionHeader('Equipo'),
      if (m.playerGym != null) _buildPlayerGymBadge(m.playerGym!) else _buildGymDropdown(),
      const SizedBox(height: AppSpace.sm),
      _desplegable<GymStaff>(
        valor: m.currentStaff,
        items: availableStaff,
        icono: Icons.people,
        texto: (s) => s.monthlyCost > 0 ? '${s.name}  ·  ${fmtDinero(s.monthlyCost)}/mes' : s.name,
        onChanged: (v) => _recarga(() => m.currentStaff = v),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 6, bottom: AppSpace.md),
        child: Text(m.currentStaff.description, style: AppTheme.body(size: 12, color: AppColors.muted)),
      ),
      if (m.isProfessional || m.playerGym != null) ...[
        _buildOwnGymEntryButton(),
        const SizedBox(height: AppSpace.md),
      ],
    ]);
  }

  /// Selector plano para listas cortas de opciones.
  Widget _desplegable<T>({
    required T valor,
    required List<T> items,
    required IconData icono,
    required String Function(T) texto,
    required ValueChanged<T> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: AppTheme.panel(color: AppColors.surface, cut: AppCut.button),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          isExpanded: true,
          value: valor,
          dropdownColor: AppColors.cardHigh,
          icon: Icon(icono, color: AppColors.muted, size: 18),
          items: [
            for (final v in items)
              DropdownMenuItem<T>(
                value: v,
                child: Text(texto(v),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w500)),
              ),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }

  Widget _seccionDieta() {
    final m = widget.manager;
    return PanelCard(
      etiqueta: t('dietPlan'),
      icono: Icons.restaurant,
      extra: kg(m.pesoNatural),
      children: [
        if (m.scheduledFight != null && m.weeksUntilFight() > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text('En el campamento manda la dieta del corte; esta vuelve al acabar la pelea.',
                style: AppTheme.body(size: 11.5, color: AppColors.warning)),
          ),
        for (final d in DietPlan.values)
          _opcionRadio(
            activa: m.currentDiet == d,
            titulo: '${d.displayName}${d.monthlyCost > 0 ? '  ·  ${fmtDinero(d.monthlyCost)}/mes' : ''}',
            texto: d.description,
            onTap: () => _recarga(() => m.currentDiet = d),
          ),
      ],
    );
  }

  Widget _seccionVida() {
    final m = widget.manager;
    return PanelCard(
      etiqueta: t('lifestyle'),
      icono: Icons.self_improvement,
      children: [
        for (final lc in LifestyleChoice.values)
          _opcionRadio(
            activa: m.lifestyle == lc,
            titulo: lc.displayName,
            texto: lc.description,
            onTap: () => _recarga(() => m.lifestyle = lc),
          ),
      ],
    );
  }

  Widget _opcionRadio({
    required bool activa,
    required String titulo,
    required String texto,
    required VoidCallback onTap,
  }) {
    return Pressable(
      onTap: onTap,
      scale: 0.99,
      sonido: Sfx.select,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(activa ? Icons.radio_button_checked : Icons.radio_button_off,
                size: 17, color: activa ? AppTheme.skin.ink : AppColors.muted),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(titulo,
                  style: AppTheme.body(size: 13, color: activa ? AppColors.text : AppColors.silver,
                      weight: activa ? FontWeight.w700 : FontWeight.w500)),
              Text(texto, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            ]),
          ),
        ]),
      ),
    );
  }
}
