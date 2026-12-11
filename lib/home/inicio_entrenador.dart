part of '../home_screen.dart';

/// Lo de Inicio cuando entrenas. Aviso del jugador: "en la pantalla principal,
/// en vez de salir como si fueses un peleador, una pantalla de entrenador con
/// estadísticas, peleadores y demás; y que salgan todos los peleadores por
/// igual aunque tengas un principal, y les pongas fácilmente a cada uno qué
/// entrenar esa semana".
extension _InicioEntrenador on _HomeScreenState {
  /// Avanzar dos días en el gimnasio, para todos a la vez. Aviso del jugador:
  /// "siendo entrenador, que no aparezca avanzar semana y el nombre de un
  /// peleador; que sea general y avance para todos por igual". El principal
  /// hace lo que tiene puesto (entrena, su campamento, descansa o se recupera
  /// si está de baja) y el establo, lo suyo, en el mismo avance.
  void _avanzarElGimnasio() {
    final m = widget.manager;
    if (m.injuredWeeks > 0) {
      _restInjury();
      return;
    }
    final bool enCamp = m.scheduledFight != null && m.weeksUntilFight() > 0;
    final bool descansa = m.enfoqueDelPrincipal == Enfoque.descanso || m.fatigue >= 100;
    if (enCamp) {
      if (!descansa) m.asegurarPlanDelPrincipal();
      _campAction = descansa ? 'rest' : 'train';
      _executeCampWeek();
      return;
    }
    if (descansa || _selectedSubSkills.isEmpty || m.motivoParaNoEntrenar(_selectedSubSkills.toList()) != null) {
      _restFatigue();
      return;
    }
    _doSubSkillTraining();
  }

  /// Tú, arriba: rango, nivel y tus números.
  Widget _cabeceraDelEntrenador() {
    final m = widget.manager;
    final CarreraDeEntrenador e = m.entrenador!;
    final int? falta = e.faltaParaSubir;
    final int desde = e.nivel - 1 < kNivelesDeEntrenador.length ? kNivelesDeEntrenador[e.nivel - 1] : 0;
    final double progreso =
        falta == null ? 1 : ((e.experiencia - desde) / max(1, e.experiencia + falta - desde)).clamp(0.0, 1.0);
    final List<int> dias = [
      if (m.scheduledFight != null) max(0, m.weeksUntilFight() * 2),
      for (final p in m.agendaDelEstablo) m.diasHasta(p),
    ]..sort();
    return Pressable(
      key: const Key('cabeceraDelEntrenador'),
      scale: 0.99,
      onTap: () => _onItemTapped(1),
      child: OctaCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        border: AppColors.gold.withValues(alpha: 0.45),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const Icon(Icons.sports, color: AppColors.gold, size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(e.nombre.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 18)),
                Tx('${e.rango} · nivel ${e.nivel}${m.gimnasioDeLosCompaneros.isEmpty ? '' : ' · ${m.gimnasioDeLosCompaneros}'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 11.5, color: AppColors.gold, weight: FontWeight.w600)),
              ]),
            ),
            if (e.puntosLibres > 0) const TagChip('+', color: AppColors.gold, icono: Icons.auto_stories),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            _datoCarrera('${e.victorias}-${e.derrotas}', 'Dirigidas'),
            _datoCarrera('${e.victoriasDelEstablo}-${e.derrotasDelEstablo}', 'Establo'),
            _datoCarrera('${e.campeones.length}', 'Campeones'),
            _datoCarrera(dias.isEmpty ? '—' : '${dias.first}', 'Días a pelea'),
          ]),
          const SizedBox(height: 8),
          GlowBar(value: progreso, color: AppColors.gold, height: 4),
          const SizedBox(height: 6),
          Tx('${traducir('Vestuario')}: ${traducir(estadoDeLaQuimica(m.quimica)).toLowerCase()} · '
              '${traducir('cuerpo técnico')}: ${m.especialistas.length} · ${traducir(nombreDeLasNormas(m.normasDelGimnasio))}'
              '${m.haySparringDeEquipo ? ' · ${traducir('sparring de equipo')}' : ''}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.body(size: 11, color: AppColors.muted)),
        ]),
      ),
    );
  }

  /// Todos tus peleadores, por igual: cómo están y qué trabaja cada uno esta
  /// semana. Un toque cambia lo que entrena.
  Widget _tarjetaGimnasioDeLaSemana() {
    final m = widget.manager;
    final List<Fighter> establo = [...m.equipo]..sort((a, b) {
        final pa = m.peleaDelEstabloDe(a.name), pb = m.peleaDelEstabloDe(b.name);
        if (pa != null && pb != null) return pa.avance.compareTo(pb.avance);
        if (pa != null) return -1;
        if (pb != null) return 1;
        return a.name.compareTo(b.name);
      });
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: PanelCard(
        key: const Key('gimnasioDeLaSemana'),
        etiqueta: 'Esta semana',
        foto: Escena.entreno,
        fotoClave: 3,
        icono: Icons.fitness_center,
        extra: '${1 + establo.length}',
        margin: EdgeInsets.zero,
        children: [
          _filaDelGimnasio(m.currentFighter, principal: true),
          for (final f in establo) _filaDelGimnasio(f),
          const SizedBox(height: 4),
          Tx('Toca lo que trabaja cada uno. Avanzar días mueve a todo el gimnasio; descansar quita fatiga, y '
              'sobrecargado se lesiona.',
              style: AppTheme.body(size: 11, color: AppColors.muted)),
        ],
      ),
    );
  }

  /// Una fila del gimnasio: nombre, cómo está, su próxima pelea y su enfoque.
  Widget _filaDelGimnasio(Fighter f, {bool principal = false}) {
    final m = widget.manager;
    final CarreraDeEntrenador e = m.entrenador!;
    final double fatiga;
    final bool lesionado;
    final int animo;
    final int baja;
    final Enfoque enfoque;
    if (principal) {
      fatiga = m.fatigue;
      lesionado = m.injuredWeeks > 0;
      baja = m.injuredWeeks;
      animo = e.confianza;
      enfoque = m.enfoqueDelPrincipal;
    } else {
      final EstadoEnElGimnasio s = m.estadoEnElGimnasio(f.name);
      fatiga = s.fatiga;
      lesionado = s.lesionado;
      baja = s.baja;
      animo = s.animo;
      enfoque = s.enfoque;
    }
    final Color cFisico = lesionado || fatiga >= kFatigaDePeligro
        ? AppColors.danger
        : (fatiga >= 45 ? AppColors.warning : AppColors.success);
    final Color cAnimo = animo < 35 ? AppColors.danger : (animo < 55 ? AppColors.warning : AppColors.silver);
    String proxima = '';
    if (principal) {
      // Su estado va en su fila, como el de los demás (antes, un aviso aparte).
      proxima = m.scheduledFight != null
          ? _cuandoPelea(max(0, m.weeksUntilFight() * 2))
          : (m.currentOffer != null
              ? traducir('Tiene una oferta')
              : (m.fightsLeftOnContract <= 0 ? traducir('Sin contrato') : traducir('Esperando rival')));
    } else if (m.peleaDelEstabloDe(f.name) case final PeleaDelEstablo p) {
      proxima = _cuandoPelea(m.diasHasta(p));
    }
    return Container(
      key: Key('gimnasio-${f.name}'),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.cardHigh,
        border: Border(left: BorderSide(color: principal ? AppTheme.skin.ink : cFisico, width: 3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Tx(f.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 13.5, color: AppColors.text, weight: FontWeight.w700)),
          ),
          const SizedBox(width: 6),
          Tx('${f.wins}-${f.losses}-${f.draws}', style: AppTheme.stat(size: 13, color: AppColors.chalk)),
        ]),
        const SizedBox(height: 2),
        Row(children: [
          Icon(lesionado ? Icons.healing : Icons.favorite, size: 12, color: cFisico),
          const SizedBox(width: 4),
          // Cómo está, a la izquierda; lo suyo (principal o su pelea), a la
          // derecha. Con textos largos se recorta, no se desborda.
          Expanded(
            child: Row(children: [
              Flexible(
                child: Tx(lesionado ? '${traducir('De baja')} ${baja * 2} ${traducir('días')}' : traducir(estadoFisico(fatiga)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 11.5, color: cFisico, weight: FontWeight.w600)),
              ),
              Flexible(
                child: Tx('  ·  ${traducir(principal ? 'confianza' : 'ánimo')}: ${traducir(estadoDeAnimo(animo)).toLowerCase()}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 11.5, color: cAnimo)),
              ),
            ]),
          ),
          const SizedBox(width: 6),
          if (principal)
            Tx('PRINCIPAL', style: AppTheme.label(size: 9, color: AppTheme.skin.ink))
          else if (proxima.isNotEmpty)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: Tx(proxima,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: AppTheme.body(size: 11, color: AppColors.text)),
            ),
        ]),
        if (principal && proxima.isNotEmpty)
          Align(
            alignment: Alignment.centerRight,
            child: Tx(proxima, style: AppTheme.body(size: 11, color: AppColors.text)),
          ),
        const SizedBox(height: 6),
        GlowBar(value: (fatiga / 100).clamp(0.0, 1.0), color: cFisico, height: 3),
        const SizedBox(height: 7),
        Row(children: [
          for (final (i, x) in Enfoque.values.indexed) ...[
            Expanded(
              child: _chipDeEnfoque(
                x,
                elegido: x == enfoque,
                activo: !lesionado,
                key: Key('enfoque-${f.name}-${x.name}'),
                onTap: () => _recarga(() {
                  m.ponerEnfoque(f.name, x);
                  if (principal) _campAction = x == Enfoque.descanso ? 'rest' : 'train';
                }),
              ),
            ),
            if (i < Enfoque.values.length - 1) const SizedBox(width: 4),
          ],
        ]),
        if (!lesionado && enfoque != Enfoque.descanso) ...[
          const SizedBox(height: 6),
          Row(children: [
            Icon(m.tieneDetalle(f.name) ? Icons.tune : Icons.auto_awesome, size: 14, color: AppColors.muted),
            const SizedBox(width: 6),
            Expanded(
              child: Tx(_textoDeObjetivos(f),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(size: 11.5, color: AppColors.silver)),
            ),
            const SizedBox(width: 6),
            SizedBox(
              width: 92,
              child: GhostButton(
                key: Key('detalle-${f.name}'),
                label: 'Detalle',
                height: 30,
                onPressed: () => _elegirDetalle(f),
              ),
            ),
          ]),
        ],
      ]),
    );
  }

  /// Lo que trabaja en cada sesión: "Jab 62 + Ganchos 60 · automático".
  String _textoDeObjetivos(Fighter f) {
    final m = widget.manager;
    final List<String> claves = m.objetivosDeEntreno(f.name);
    if (claves.isEmpty) return traducir('Elige qué trabaja');
    final String lista = [
      for (final k in claves) '${traducir(kSubSkillNames[k] ?? k)} ${f.subSkills[k] ?? ''}',
    ].join(' + ');
    return m.tieneDetalle(f.name) ? lista : '$lista · ${traducir('automático')}';
  }

  /// La elección a mano: una o dos técnicas, viendo cómo va cada una.
  Future<void> _elegirDetalle(Fighter f) async {
    final m = widget.manager;
    f.initSubSkills();
    final Set<String> elegidas = m.tieneDetalle(f.name) ? {...m.objetivosDeEntreno(f.name)} : {};
    final String? hecho = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, repinta) => SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.9),
            child: ListView(
              key: const Key('detalleDeEntreno'),
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              children: [
                Tx('QUÉ ENTRENA', style: AppTheme.display(size: 20)),
                Tx(f.name, style: AppTheme.body(size: 13, color: AppTheme.skin.ink, weight: FontWeight.w700)),
                const SizedBox(height: 4),
                Tx('Elige una o dos técnicas. Las demás de esa disciplina suben a la mitad de ritmo. Lo más bajo '
                    'sube antes.',
                    style: AppTheme.body(size: 12, color: AppColors.muted)),
                for (final cat in kSubSkillsByCategory.entries) ...[
                  const SizedBox(height: 12),
                  Tx(nombreDelEnfoque(Enfoque.values.firstWhere((x) => categoriaDelEnfoque(x) == cat.key)).toUpperCase(),
                      style: AppTheme.label(size: 10.5, color: AppColors.muted)),
                  const SizedBox(height: 4),
                  for (final k in cat.value)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Pressable(
                        key: Key('tecnica-$k'),
                        scale: 0.99,
                        onTap: () => repinta(() {
                          if (!elegidas.remove(k)) {
                            if (elegidas.length >= 2) elegidas.remove(elegidas.first);
                            elegidas.add(k);
                          }
                        }),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
                          decoration: BoxDecoration(
                            color: elegidas.contains(k) ? AppTheme.skin.primary.withValues(alpha: 0.22) : AppColors.card,
                            border: Border(
                                left: BorderSide(
                                    color: elegidas.contains(k) ? AppTheme.skin.ink : AppColors.border, width: 3)),
                          ),
                          child: Row(children: [
                            CasillaDeMarca(marcada: elegidas.contains(k)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Tx(kSubSkillNames[k] ?? k,
                                  style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w600)),
                            ),
                            Tx('${f.subSkills[k] ?? 60}', style: AppTheme.stat(size: 15, color: AppColors.chalk)),
                          ]),
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: GhostButton(
                      key: const Key('repartoAutomatico'),
                      label: 'Automático',
                      height: 40,
                      onPressed: () => Navigator.of(ctx).pop('auto'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: CtaButton(
                      key: const Key('detalleListo'),
                      label: 'Listo',
                      height: 40,
                      onPressed: elegidas.isEmpty ? null : () => Navigator.of(ctx).pop('listo'),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
    if (hecho == null || !mounted) return;
    _recarga(() {
      m.ponerDetalle(f.name, hecho == 'auto' ? {} : elegidas);
      if (f.name == m.currentFighter.name) _campAction = 'train';
    });
  }

  Widget _chipDeEnfoque(Enfoque e, {required bool elegido, required bool activo, required VoidCallback onTap, Key? key}) {
    final skin = AppTheme.skin;
    final IconData icono = switch (e) {
      Enfoque.golpeo => Icons.sports_mma,
      Enfoque.lucha => Icons.sports_kabaddi,
      Enfoque.sumisiones => Icons.all_inclusive,
      Enfoque.defensa => Icons.shield_outlined,
      Enfoque.descanso => Icons.bed,
    };
    final Color c = !activo ? AppColors.border : (elegido ? skin.onPrimary : AppColors.muted);
    return Semantics(
      button: true,
      selected: elegido,
      label: nombreDelEnfoque(e),
      child: Pressable(
        key: key,
        scale: 0.96,
        onTap: activo && !elegido ? onTap : null,
        child: Container(
          height: 40,
          decoration: BoxDecoration(
            color: elegido && activo ? skin.primary : AppColors.card,
            border: Border.all(color: elegido && activo ? skin.primary : AppColors.border),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icono, size: 15, color: c),
            const SizedBox(height: 1),
            Tx(_enfoqueCorto(e),
                maxLines: 1,
                overflow: TextOverflow.clip,
                softWrap: false,
                style: AppTheme.label(size: 8.5, color: c).copyWith(letterSpacing: 0.2)),
          ]),
        ),
      ),
    );
  }

  String _cuandoPelea(int dias) =>
      dias == 0 ? traducir('pelea hoy') : '${traducir('pelea en')} $dias ${traducir('días')}';

  String _enfoqueCorto(Enfoque e) => switch (e) {
        Enfoque.golpeo => 'GOLPEO',
        Enfoque.lucha => 'LUCHA',
        Enfoque.sumisiones => 'SUMISIÓN',
        Enfoque.defensa => 'DEFENSA',
        Enfoque.descanso => 'DESCANSO',
      };

  /// Lo último que ha pasado en el gimnasio: mejoras, lesiones, altas y bajas.
  Widget _tarjetaParteDelGimnasio() {
    final m = widget.manager;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: PanelCard(
        key: const Key('parteDelGimnasio'),
        etiqueta: 'Parte del gimnasio',
        icono: Icons.assignment,
        margin: EdgeInsets.zero,
        children: [
          for (final l in m.parteDelGimnasio.take(5))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(
                  l.contains('lesiona') || l.contains('se va') || l.contains('se cae')
                      ? Icons.warning_amber
                      : (l.contains('mejora') ? Icons.trending_up : Icons.info_outline),
                  size: 14,
                  color: l.contains('lesiona') || l.contains('se va') || l.contains('se cae')
                      ? AppColors.warning
                      : (l.contains('mejora') ? AppColors.success : AppColors.muted),
                ),
                const SizedBox(width: 8),
                Expanded(child: Tx(l, style: AppTheme.body(size: 12, color: AppColors.text))),
              ]),
            ),
        ],
      ),
    );
  }
}
