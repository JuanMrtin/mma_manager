part of '../home_screen.dart';

/// ESTABLO (modo entrenador): tú y tus peleadores. Aviso del jugador: "en el
/// modo entrenador parece que tú eres el peleador; que no sea así: puedes coger
/// varios peleadores, aunque muchos no, y lo ves desde tu perspectiva, con
/// páginas con las necesidades del entrenador, que salgan todos tus
/// peleadores". Arriba, tú; luego todos los tuyos con su próxima pelea; luego
/// fichar, aprender, enseñar y tu legado.
extension _TabEstablo on _HomeScreenState {
  Widget _tabEstablo() {
    final m = widget.manager;
    final CarreraDeEntrenador e = m.entrenador!;
    final List<Fighter> establo = [...m.equipo]..sort((a, b) {
        // Primero quien pelea antes; luego por puesto.
        final pa = m.peleaDelEstabloDe(a.name), pb = m.peleaDelEstabloDe(b.name);
        if (pa != null && pb != null) return pa.avance.compareTo(pb.avance);
        if (pa != null) return -1;
        if (pb != null) return 1;
        int r(Fighter f) => f.rank > 15 ? 99 : f.rank;
        return r(a).compareTo(r(b));
      });
    return ListView(
      key: const Key('listaEstablo'),
      controller: _desliza[1],
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
      cacheExtent: Tutorial.instancia.activo ? 6000 : null,
      children: [
        TutorialAncla(AnclaTutorial.entrenador, margen: kMargenDeTarjeta, child: _tarjetaDelEntrenador(e)),
        AppTheme.sectionHeader('Tus peleadores'),
        TutorialAncla(AnclaTutorial.peleadores, margen: kMargenDeTarjeta, child: _filaDelEstablo(m.currentFighter, principal: true)),
        for (final f in establo) _filaDelEstablo(f),
        Padding(
          padding: const EdgeInsets.only(top: 2, bottom: AppSpace.sm),
          child: Tx(
            m.companeros.length > e.capacidadDelEstablo
                ? 'Tienes ${m.companeros.length} peleadores y ${e.capacidadDelEstablo} plazas: los que vinieron contigo se quedan, pero no cabe nadie más. '
                    'Cada nivel de entrenador abre sitio. Cobras el ${(kParteDelEntrenador * 100).round()}% de las bolsas de los tuyos.'
                : '${m.companeros.length} de ${e.capacidadDelEstablo} plazas del establo ocupadas, además de tu pupilo principal. '
                    'Cada nivel de entrenador abre sitio. Cobras el ${(kParteDelEntrenador * 100).round()}% de las bolsas de los tuyos.',
            style: AppTheme.body(size: 11.5, color: AppColors.muted),
          ),
        ),
        // Lo demás, por capítulos plegables con su resumen. El vestuario, el
        // cuerpo técnico y las normas están en la pestaña Gimnasio.
        TutorialAncla(
          AnclaTutorial.capitulos,
          child: SeccionPlegable(
          id: 'establo-fichar',
          titulo: 'Fichar y ojear',
          icono: Icons.person_search,
          resumen: '${m.plazasLibresDelEstablo} '
              '${traducir(m.plazasLibresDelEstablo == 1 ? 'plaza libre' : 'plazas libres')} · '
              '${m.ojeados.length} ${traducir(m.ojeados.length == 1 ? 'ojeado' : 'ojeados')}',
          cifra: '${m.companeros.length}/${e.capacidadDelEstablo}',
          children: _piezasDelEntrenador(const ['pe-fichar', 'pe-ojeo']),
        ),
        ),
        SeccionPlegable(
          id: 'establo-carrera',
          titulo: 'Tu carrera',
          icono: Icons.school,
          resumen: '${traducir(e.rango)} · ${traducir('nivel')} ${e.nivel}'
              '${e.puntosLibres > 0 ? ' · ${e.puntosLibres} ${traducir(e.puntosLibres == 1 ? 'método por aprender' : 'métodos por aprender')}' : ''}',
          cifra: '${e.victorias}-${e.derrotas}',
          aviso: e.puntosLibres > 0,
          children: [
            TarjetaDelOficio(m, Camino.entrenador, alCambiar: (t) => _recarga(() => _avisar(t))),
            metasDelOficio(m, OficioDeMeta.entrenador),
            ..._piezasDelEntrenador(const ['pe-metodos', 'pe-seminarios', 'pe-duelos', 'pe-legado']),
          ],
        ),
        // Tu historia (la línea del tiempo): la tuya, no la de tu pupilo.
        if (m.hitos.isNotEmpty) _tarjetaHistoria(),
      ],
    );
  }

  /// Las piezas del entrenador que van en un capítulo, en ese orden.
  List<Widget> _piezasDelEntrenador(List<String> claves) {
    final List<Widget> todas = _panelesDelEntrenador(enLaPestana: true);
    return [
      for (final k in claves)
        for (final w in todas)
          if (w.key == ValueKey(k)) w,
    ];
  }

  /// El vestuario: cómo se llevan y el sparring de equipo.
  Widget _panelVestuario() {
    final m = widget.manager;
    final int q = m.quimica;
    final Color c = q >= 60 ? AppColors.success : (q >= 40 ? AppColors.warning : AppColors.danger);
    final int quedan = m.haySparringDeEquipo ? (m.sparringDeEquipoHasta - m.currentAbsWeek + 1) * 2 : 0;
    return PanelCard(
      key: const Key('panelVestuario'),
      etiqueta: 'Vestuario',
      foto: Escena.entreno,
      fotoClave: 1,
      icono: Icons.diversity_3,
      extra: traducir(estadoDeLaQuimica(q)),
      children: [
        GlowBar(value: q / 100, color: c, height: 5),
        const SizedBox(height: 6),
        Tx('Un vestuario unido entrena mejor: de un 10% menos a un 10% más. Suben las victorias, el sparring de equipo '
            'y el tiempo juntos; bajan las derrotas y quien se va.',
            style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        const SizedBox(height: 8),
        GhostButton(
          key: const Key('sparringDeEquipo'),
          label: m.haySparringDeEquipo ? 'Sparring de equipo: quedan $quedan días' : 'Dos semanas de sparring de equipo',
          icon: Icons.sports_mma,
          height: 38,
          color: m.haySparringDeEquipo ? null : AppTheme.skin.ink,
          onPressed: m.haySparringDeEquipo ? null : () => _recarga(() => _avisar(m.empezarSparringDeEquipo())),
        ),
      ],
    );
  }

  /// Tu cuerpo técnico: los especialistas que contratas.
  Widget _panelCuerpoTecnico() {
    final m = widget.manager;
    return PanelCard(
      key: const Key('panelCuerpoTecnico'),
      etiqueta: 'Cuerpo técnico',
      icono: Icons.groups_3,
      extra: m.especialistas.isEmpty ? null : '${fmtDinero(m.sueldosDelCuerpoTecnico)}/${traducir('mes')}',
      children: [
        const SizedBox(height: 4),
        for (final e in Especialista.values)
          FichaDeAcademia(
            icono: switch (e) {
              Especialista.golpeo => Icons.sports_mma,
              Especialista.lucha => Icons.sports_kabaddi,
              Especialista.bjj => Icons.sports_martial_arts,
              Especialista.preparadorFisico => Icons.fitness_center,
              Especialista.fisio => Icons.healing,
              Especialista.nutricionista => Icons.restaurant,
            },
            tuyo: m.especialistas.contains(e),
            titulo: nombreDelEspecialista(e),
            detalle: descripcionDelEspecialista(e),
            precio: '${fmtDinero(sueldoDelEspecialista(e))}/${traducir('mes')}',
            notaDelPrecio: m.especialistas.contains(e) ? 'En tu equipo' : null,
            boton: GhostButton(
              key: Key('especialista-${e.name}'),
              label: m.especialistas.contains(e) ? 'Despedir' : 'Contratar',
              height: 40,
              color: m.especialistas.contains(e) ? AppColors.danger : AppColors.gold,
              onPressed: () => _recarga(() => _avisar(m.cambiarEspecialista(e, !m.especialistas.contains(e)))),
            ),
          ),
      ],
    );
  }

  /// Las normas del gimnasio.
  Widget _panelNormas() {
    final m = widget.manager;
    return PanelCard(
      key: const Key('panelNormas'),
      etiqueta: 'Normas',
      icono: Icons.rule,
      children: [
        for (final n in NormasDelGimnasio.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Pressable(
              key: Key('normas-${n.name}'),
              scale: 0.99,
              onTap: () => _recarga(() => m.ponerNormas(n)),
              child: Container(
                padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
                decoration: ShapeDecoration(
                  color: m.normasDelGimnasio == n
                      ? Color.alphaBlend(AppTheme.skin.primary.withValues(alpha: 0.22), AppColors.surface)
                      : AppColors.surface,
                  shape: CorteBorder(
                      cut: 9,
                      side: BorderSide(
                          color: m.normasDelGimnasio == n ? AppTheme.skin.ink : AppColors.border,
                          width: m.normasDelGimnasio == n ? 1.6 : 1)),
                ),
                child: Row(children: [
                  MarcaDeEleccion(activa: m.normasDelGimnasio == n, lado: 20),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Tx(nombreDeLasNormas(n), style: AppTheme.display(size: 15, color: AppColors.text)),
                      const SizedBox(height: 2),
                      Tx(descripcionDeLasNormas(n),
                          style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.35)),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
      ],
    );
  }

  /// Tú: tu rango, tu nivel y lo que te falta, tu récord y tus campeones.
  Widget _tarjetaDelEntrenador(CarreraDeEntrenador e) {
    final int? falta = e.faltaParaSubir;
    final int desde = e.nivel - 1 < kNivelesDeEntrenador.length ? kNivelesDeEntrenador[e.nivel - 1] : 0;
    final int hasta = falta == null ? e.experiencia : e.experiencia + falta;
    final double progreso = falta == null ? 1 : ((e.experiencia - desde) / max(1, hasta - desde)).clamp(0.0, 1.0);
    return OctaCard(
      key: const Key('tarjetaDelEntrenador'),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      foto: Escena.entreno,
      fotoClave: e.nivel,
      fotoAncho: 0.45,
      border: AppColors.gold.withValues(alpha: 0.45),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Icon(Icons.sports, color: AppColors.gold, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(e.nombre.toUpperCase(),
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 19)),
              Tx('${e.rango} · nivel ${e.nivel} · ${e.especialidad.toLowerCase()}',
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(size: 12, color: AppColors.gold, weight: FontWeight.w600)),
            ]),
          ),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          _datoCarrera('${e.victorias}-${e.derrotas}', 'Dirigidas'),
          _datoCarrera('${e.victoriasDelEstablo}-${e.derrotasDelEstablo}', 'Establo'),
          _datoCarrera('${e.campeones.length}', 'Campeones'),
          _datoCarrera('${e.premios.length}', 'Premios'),
        ]),
        const SizedBox(height: 10),
        GlowBar(value: progreso, color: AppColors.gold, height: 6),
        const SizedBox(height: 4),
        Tx(falta == null ? 'Nivel máximo.' : 'Te faltan $falta de experiencia para el nivel ${e.nivel + 1}.',
            style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        // En casa crece alguien que no se pierde una pelea de tu establo.
        if (widget.manager.edadDelHijoQueCrece case final int edad when edad >= 8) ...[
          const SizedBox(height: 6),
          Row(children: [
            const Icon(Icons.family_restroom, size: 15, color: AppColors.gold),
            const SizedBox(width: 6),
            Expanded(
              child: Tx(
                  '${traducir('Tu hijo tiene')} $edad ${traducir('años')}. '
                  '${traducir(edad >= 15 ? 'Ya entrena con los tuyos cuando puede.' : 'No se pierde una pelea de tu establo.')}',
                  style: AppTheme.body(size: 11.5, color: AppColors.silver)),
            ),
          ]),
        ],
        if (e.puntosLibres > 0) ...[
          const SizedBox(height: 8),
          TagChip('${e.puntosLibres} ${e.puntosLibres == 1 ? 'método por aprender' : 'métodos por aprender'}',
              color: AppColors.gold, icono: Icons.auto_stories),
        ],
      ]),
    );
  }

  /// Una fila de tus peleadores: quién es, dónde está y qué le toca.
  Widget _filaDelEstablo(Fighter f, {bool principal = false}) {
    final m = widget.manager;
    final String liga = m.siglasDe(f);
    final String proxima;
    Color colorProxima = AppColors.silver;
    if (principal) {
      final ScheduledFight? s = m.scheduledFight;
      if (s != null) {
        final int dias = max(0, m.weeksUntilFight() * 2);
        proxima = '${traducir('vs')} ${s.opponent.name} · ${dias == 0 ? traducir('hoy') : '${traducir('en')} $dias ${traducir('días')}'}';
        colorProxima = dias == 0 ? AppColors.danger : AppColors.text;
      } else if (m.currentOffer != null) {
        proxima = '${traducir('Oferta')}: ${m.currentOffer!.opponent.name}';
        colorProxima = AppColors.warning;
      } else if (m.fightsLeftOnContract <= 0) {
        proxima = traducir('Sin contrato: esperando ofertas de las promotoras');
      } else {
        proxima = traducir('Esperando rival de su promotora');
      }
    } else {
      final PeleaDelEstablo? p = m.peleaDelEstabloDe(f.name);
      if (p != null) {
        final int dias = m.diasHasta(p);
        proxima = '${p.titulo ? '${traducir('Por el título')}: ' : ''}${traducir('vs')} ${p.rival} · '
            '${dias == 0 ? traducir('hoy') : '${traducir('en')} $dias ${traducir('días')}'}';
        colorProxima = p.titulo ? AppColors.gold : (dias == 0 ? AppColors.danger : AppColors.text);
      } else if (m.estadoEnElGimnasio(f.name).lesionado) {
        proxima = '${traducir('De baja')} ${m.estadoEnElGimnasio(f.name).baja * 2} ${traducir('días')}';
        colorProxima = AppColors.danger;
      } else if (!puedePelear(f, m.year, m.month)) {
        proxima = traducir('Descansa de su última pelea');
      } else {
        proxima = traducir('Su promotora le busca rival');
      }
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: Pressable(
        key: Key('establo-${f.name}'),
        scale: 0.99,
        onTap: () => principal ? _abrirFichaPrincipal() : _abrirFichaDelEstablo(f),
        child: OctaCard(
          padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
          border: principal ? AppTheme.skin.ink.withValues(alpha: 0.55) : (f.rank == 0 ? AppColors.gold.withValues(alpha: 0.5) : null),
          child: Row(children: [
            RankBadge(f.rank > 15 ? 99 : f.rank, height: 32),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (principal || m.esTuHijo(f.name))
                  Tx(
                      [
                        if (principal) traducir('PUPILO PRINCIPAL'),
                        if (m.esTuHijo(f.name)) traducir('TU HIJO'),
                      ].join(' · '),
                      style: AppTheme.label(size: 9.5, color: m.esTuHijo(f.name) ? AppColors.gold : AppTheme.skin.ink)),
                Tx(f.name.toUpperCase(),
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 16)),
                Tx('${liga.isEmpty ? traducir('Sin promotora') : liga} · ${traducir(nombrePeso(f.weightClass))} · ${f.age} ${traducir('años')}',
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 11.5, color: AppColors.muted)),
                const SizedBox(height: 2),
                Tx(proxima,
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 12, color: colorProxima, weight: FontWeight.w600)),
              ]),
            ),
            const SizedBox(width: 8),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Tx('${f.wins}-${f.losses}-${f.draws}', style: AppTheme.stat(size: 15, color: AppColors.chalk)),
              const SizedBox(height: 4),
              FormStrip(f.history, size: 12),
            ]),
            const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
          ]),
        ),
      ),
    );
  }

  /// La ficha completa del pupilo principal, en su propia página.
  Future<void> _abrirFichaPrincipal() => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: AppColors.bg,
            title: Tx('TU PUPILO PRINCIPAL', style: AppTheme.display(size: 18)),
          ),
          body: SafeArea(
            child: ValueListenableBuilder<int>(
              valueListenable: _revision,
              builder: (_, _, _) => _tabPeleador(),
            ),
          ),
        ),
      ));

  /// La ficha de alguien del establo: cómo está, su pelea y su historial.
  Future<void> _abrirFichaDelEstablo(Fighter f) {
    final m = widget.manager;
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(builder: (ctx, repinta) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.88),
          child: ListView(
            key: const Key('fichaDelEstablo'),
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            children: [
              Tx(f.name.toUpperCase(), style: AppTheme.display(size: 21)),
              Tx('${f.wins}-${f.losses}-${f.draws} · ${puestoEnTexto(f.rank > 15 ? 99 : f.rank)} · ${m.siglasDe(f)} · '
                  '${traducir(nombrePeso(f.weightClass))} · ${f.age} ${traducir('años')}',
                  style: AppTheme.body(size: 12.5, color: AppColors.silver)),
              const SizedBox(height: 4),
              Tx('${traducir('Carácter')}: ${traducir(caracterDe(f)).toLowerCase()} · ${traducir('techo')} ${m.techoDe(f).texto}',
                  style: AppTheme.body(size: 12, color: AppColors.muted)),
              Builder(builder: (_) {
                final EstadoEnElGimnasio s = m.estadoEnElGimnasio(f.name);
                return Tx(
                    '${traducir('En el gimnasio')}: ${traducir(estadoFisico(s.fatiga, lesionado: s.lesionado)).toLowerCase()} · '
                    '${traducir(estadoDeAnimo(s.animo)).toLowerCase()} · ${traducir('trabaja')} '
                    '${traducir(nombreDelEnfoque(s.enfoque)).toLowerCase()}',
                    style: AppTheme.body(size: 12, color: AppColors.silver));
              }),
              if (m.cinturonesDeBjj[f.name] case final String cinto)
                Tx('${traducir('Cinturón de BJJ')}: $cinto', style: AppTheme.body(size: 12, color: AppColors.gold)),
              if (m.peleaDelEstabloDe(f.name) case final PeleaDelEstablo p) ...[
                const SizedBox(height: 12),
                PanelCard(
                  etiqueta: p.titulo ? 'Pelea por el título' : 'Próxima pelea',
                  foto: Escena.careo,
                  fotoClave: p.rival,
                  icono: p.titulo ? Icons.emoji_events : Icons.event,
                  acento: p.titulo ? AppColors.gold : null,
                  margin: EdgeInsets.zero,
                  children: [
                    Tx('${traducir('vs')} ${p.rival}',
                        style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w700)),
                    Tx('${p.liga == '' ? '' : (_siglasDeLiga(p.liga))} · ${m.diasHasta(p) == 0 ? traducir('hoy') : '${traducir('en')} ${m.diasHasta(p)} ${traducir('días')}'} · '
                        '${traducir('bolsa')} ${fmtDinero(p.bolsa)} (${traducir('tu parte')}: ${fmtDinero(p.parteTuya(gana: false))}-${fmtDinero(p.parteTuya(gana: true))})',
                        style: AppTheme.body(size: 12, color: AppColors.silver)),
                    ..._preparacionDeLaPelea(f, p, ctx, () => repinta(() {})),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Tx('ATRIBUTOS', style: AppTheme.label(size: 10.5, color: AppColors.muted)),
              const SizedBox(height: 4),
              StatLine('Golpeo', f.striking),
              StatLine('Poder de KO', f.power),
              StatLine('Lucha', f.grappling),
              StatLine('Sumisiones', f.submissions),
              StatLine('Defensa derribo', f.takedownDefense),
              StatLine('Cardio', f.cardio),
              StatLine('Barbilla', f.chin),
              StatLine('Fight IQ', f.fightIq),
              if (f.history.isNotEmpty) ...[
                const SizedBox(height: 12),
                Tx('ÚLTIMAS PELEAS', style: AppTheme.label(size: 10.5, color: AppColors.muted)),
                const SizedBox(height: 4),
                for (final r in f.history.take(5))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(children: [
                      SizedBox(
                        width: 20,
                        child: Tx(r.result,
                            style: AppTheme.stat(
                                size: 13,
                                color: r.result == 'W'
                                    ? AppColors.success
                                    : (r.result == 'L' ? AppColors.danger : AppColors.silver))),
                      ),
                      Expanded(
                        child: Tx('${r.opponentName} · ${r.method}${r.porTitulo ? ' · ${traducir('título')}' : ''}',
                            maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: AppTheme.body(size: 12, color: AppColors.text)),
                      ),
                    ]),
                  ),
              ],
              const SizedBox(height: 14),
              // Si también eres promotor: que pelee en tus carteles.
              if ((m.segundaVida?.promotora?.activa ?? false) &&
                  !(m.segundaVida!.promotora!.contratos.containsKey(f.name))) ...[
                CtaButton(
                  key: const Key('llevarATuPromotora'),
                  label: 'Que pelee en tu promotora',
                  icon: Icons.stadium,
                  height: 42,
                  onPressed: m.porQueNoFirma(f) == null
                      ? () {
                          Navigator.of(ctx).pop();
                          _recarga(() => _avisar(m.fichar(f)));
                        }
                      : null,
                ),
                if (m.porQueNoFirma(f) case final String no)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Tx(no, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
                  ),
                const SizedBox(height: 8),
              ],
              if (f.age >= kEdadParaAconsejarRetirada) ...[
                GhostButton(
                  key: const Key('aconsejarRetirada'),
                  label: 'Aconsejar la retirada',
                  icon: Icons.waving_hand,
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    _recarga(() => _avisar(m.aconsejarRetirada(f.name)));
                  },
                ),
                const SizedBox(height: 8),
              ],
              GhostButton(
                label: 'Dejar ir del establo',
                icon: Icons.logout,
                onPressed: () {
                  Navigator.of(ctx).pop();
                  _recarga(() => _avisar(m.dejarIrDelEstablo(f.name)));
                },
              ),
            ],
          ),
        ),
      )),
    );
  }

  /// Lo que haces tú antes de su pelea: el plan con vídeo, el campamento, el
  /// sparring invitado y, si no le ves listo, pedir que la cancelen.
  List<Widget> _preparacionDeLaPelea(Fighter f, PeleaDelEstablo p, BuildContext ctx, VoidCallback repinta) {
    final m = widget.manager;
    final Fighter? rival = m.delMundo(p.rival);
    final PlanDeEstablo? elegido = m.planesDelEstablo[f.name];
    return [
      const SizedBox(height: 10),
      Tx('PLAN DE PELEA', style: AppTheme.label(size: 10, color: AppColors.muted)),
      const SizedBox(height: 4),
      if (rival != null)
        Row(children: [
          for (final (i, pl) in PlanDeEstablo.values.indexed) ...[
            Expanded(
              child: Pressable(
                key: Key('plan-${pl.name}'),
                scale: 0.97,
                onTap: () {
                  m.ponerPlanDelEstablo(f.name, pl);
                  repinta();
                  _recarga(() {});
                },
                child: Container(
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: elegido == pl ? AppTheme.skin.primary : AppColors.card,
                    border: Border.all(color: elegido == pl ? AppTheme.skin.primary : AppColors.border),
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Tx(nombreDelPlanDeEstablo(pl),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(
                            size: 11, color: elegido == pl ? AppTheme.skin.onPrimary : AppColors.text, weight: FontWeight.w700)),
                    Builder(builder: (_) {
                      final int en = encajeDelPlan(pl, f, rival);
                      return Tx(en > 0 ? '+$en' : '$en',
                          style: AppTheme.stat(
                              size: 12,
                              color: elegido == pl
                                  ? AppTheme.skin.onPrimary
                                  : (en > 0 ? AppColors.success : (en < 0 ? AppColors.danger : AppColors.muted))));
                    }),
                  ]),
                ),
              ),
            ),
            if (i < PlanDeEstablo.values.length - 1) const SizedBox(width: 4),
          ],
        ]),
      const SizedBox(height: 4),
      Tx('El número es lo que suma (o resta) a su lectura de pelea frente a lo que ves de ${p.rival} en vídeo.',
          style: AppTheme.body(size: 11, color: AppColors.muted)),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(
          child: GhostButton(
            key: const Key('campamentoFueraEstablo'),
            label: m.campamentoFueraDelEstablo[f.name] == null
                ? 'Campamento fuera'
                : nombreDelDestino(m.campamentoFueraDelEstablo[f.name]!),
            icon: Icons.flight_takeoff,
            height: 36,
            onPressed: m.campamentoFueraDelEstablo[f.name] != null ? null : () => _elegirCampamentoDelEstablo(f, repinta),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: GhostButton(
            key: const Key('sparringInvitado'),
            label: m.sparringInvitado.contains(f.name) ? 'Con sparring' : 'Sparring invitado',
            icon: Icons.person_add_alt,
            height: 36,
            onPressed: m.sparringInvitado.contains(f.name)
                ? null
                : () {
                    _avisar(m.traerSparringInvitado(f.name));
                    repinta();
                    _recarga(() {});
                  },
          ),
        ),
      ]),
      const SizedBox(height: 6),
      GhostButton(
        key: const Key('pedirQueCancelen'),
        label: 'No está listo: pedir que la cancelen',
        icon: Icons.block,
        height: 36,
        onPressed: () {
          Navigator.of(ctx).pop();
          _recarga(() => _avisar(m.pedirQueCancelen(f.name)));
        },
      ),
    ];
  }

  /// Dónde se va de campamento alguien del establo.
  Future<void> _elegirCampamentoDelEstablo(Fighter f, VoidCallback repinta) async {
    final m = widget.manager;
    final DestinoDeCampamento? d = await showModalBottomSheet<DestinoDeCampamento>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          children: [
            Tx('CAMPAMENTO FUERA', style: AppTheme.display(size: 20)),
            Tx('Lo de allí rinde un ${((kMejoraFuera - 1) * 100).round()}% más hasta su pelea.',
                style: AppTheme.body(size: 12, color: AppColors.muted)),
            const SizedBox(height: 10),
            for (final x in DestinoDeCampamento.values)
              FilaLinea(
                key: Key('destino-${x.name}'),
                titulo: '${nombreDelDestino(x)} · ${fmtDinero(costeDelDestino(x))}',
                detalle: descripcionDelDestino(x),
                icono: Icons.flight,
                onTap: () => Navigator.of(ctx).pop(x),
              ),
          ],
        ),
      ),
    );
    if (d == null || !mounted) return;
    _avisar(m.mandarDeCampamentoFuera(f.name, d));
    repinta();
    _recarga(() {});
  }

  String _siglasDeLiga(String acronimo) =>
      availableLeagues.where((l) => l.acronym == acronimo).firstOrNull?.siglas ?? acronimo;
}
