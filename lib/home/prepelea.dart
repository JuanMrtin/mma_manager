part of '../home_screen.dart';

/// Las tres páginas del centro de prepelea.
enum _PaginaPrepelea { rival, preparacion, noche }

/// El centro de prepelea: todo lo de la pelea firmada en una pantalla, como
/// el de un partido. El rival (ficha pública, el estudio completo con anuncio,
/// sus últimas peleas y su vídeo), tu preparación (cómo llegas, el plan, el
/// campamento) y la noche (cartel, sede, público, expertos, la rivalidad y la
/// rueda de prensa). Se repinta con [_revision], como las apps del móvil.
extension _Prepelea on _HomeScreenState {
  Future<void> _abrirPrepelea({_PaginaPrepelea pagina = _PaginaPrepelea.rival}) {
    widget.manager.hasEstadoEn('prepelea');
    final ValueNotifier<_PaginaPrepelea> elegida = ValueNotifier(pagina);
    return Navigator.of(context)
        .push(MaterialPageRoute<void>(
          builder: (ctx) => Scaffold(
            backgroundColor: AppColors.bg,
            body: SafeArea(
              child: ValueListenableBuilder<int>(
                valueListenable: _revision,
                builder: (_, _, _) {
                  final ScheduledFight? s = widget.manager.scheduledFight;
                  if (s == null) {
                    return Column(children: [
                      _barraDelCentro(ctx),
                      const Expanded(
                        child: EmptyNote(icono: Icons.event_busy, texto: 'Ya no tienes esta pelea firmada.'),
                      ),
                    ]);
                  }
                  return ValueListenableBuilder<_PaginaPrepelea>(
                    valueListenable: elegida,
                    // El cartel sube con la página y las pestañas se quedan
                    // arriba: en un móvil pequeño, lo de cada página se ve entero.
                    builder: (_, p, _) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      _barraDelCentro(ctx),
                      Expanded(
                        child: CustomScrollView(
                          key: PageStorageKey<_PaginaPrepelea>(p),
                          slivers: [
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                                child: widget.manager.esDiaDeTorneo
                                    ? _cartelDelTorneo(_textosDelCartel(widget.manager.weeksUntilFight() <= 0, widget.manager.weeksUntilFight()).cuenta, tocable: false)
                                    : _cartelDelCentro(s),
                              ),
                            ),
                            SliverPersistentHeader(
                              pinned: true,
                              delegate: _PestanasFijas(_pestanasDelCentro(p, (n) => elegida.value = n)),
                            ),
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
                              sliver: SliverList.list(
                                children: switch (p) {
                                  _PaginaPrepelea.rival => _paginaRival(s),
                                  _PaginaPrepelea.preparacion => _paginaPreparacion(s),
                                  _PaginaPrepelea.noche => _paginaNoche(s),
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ]),
                  );
                },
              ),
            ),
          ),
        ))
        .whenComplete(elegida.dispose);
  }

  Widget _barraDelCentro(BuildContext ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 12, 6),
        child: Row(children: [
          IconButton(
            key: const Key('cerrarPrepelea'),
            icon: const Icon(Icons.arrow_back, color: AppColors.text),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          Expanded(child: Tx('CENTRO DE PREPELEA', style: AppTheme.display(size: 18))),
        ]),
      );

  /// El cartel de arriba: el mismo que el del Inicio, sin la etiqueta.
  Widget _cartelDelCentro(ScheduledFight s) {
    final m = widget.manager;
    final int semanas = m.weeksUntilFight();
    final (:cabecera, :cuenta) = _textosDelCartel(semanas <= 0, semanas);
    return FightPoster(
      tu: m.deporteDeLaNoche == null ? m.currentFighter : m.comoTePresentas(m.deporteDeLaNoche!),
      rival: s.opponent,
      grande: 19,
      cabecera: cabecera,
      pie: cuenta,
      acento: s.isKotsFight ? AppColors.warning : null,
    );
  }

  Widget _pestanasDelCentro(_PaginaPrepelea actual, ValueChanged<_PaginaPrepelea> elegir) {
    Widget una(_PaginaPrepelea p, String texto, IconData icono) => Expanded(
          child: ChipCinta(texto,
              key: Key('prepelea_${p.name}'),
              icono: icono,
              elegida: actual == p,
              onTap: () {
                if (actual != p) elegir(p);
              }),
        );
    return Container(
      height: _PestanasFijas.alto,
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(children: [
        widget.manager.esDiaDeTorneo
            ? una(_PaginaPrepelea.rival, 'Favoritos', Icons.leaderboard)
            : una(_PaginaPrepelea.rival, 'Rival', Icons.person_search),
        const SizedBox(width: 6),
        una(_PaginaPrepelea.preparacion, 'Tu plan', Icons.fitness_center),
        const SizedBox(width: 6),
        una(_PaginaPrepelea.noche, 'La noche', Icons.stadium),
      ]),
    );
  }

  // ── EL RIVAL ───────────────────────────────────────────────────────────

  List<Widget> _paginaRival(ScheduledFight s) {
    final m = widget.manager;
    if (m.esDiaDeTorneo) return _paginaDeFavoritos();
    final Fighter rival = s.opponent;
    // La copia firmada se queda en el día de la firma; sus peleas de después
    // están en el mundo.
    final Fighter vivo = m.delMundo(rival.name) ?? rival;
    final List<FightRecord> peleas = vivo.history;
    final bool estudiado = _fichaDelRivalVista == rival.name;
    // En otro deporte, lo que se sabe de él es lo de allí.
    final Atleta? atleta = m.deporteDeLaNoche != null && s.atleta != 0 ? m.mundoDeDeportes.porId(s.atleta) : null;
    Widget dato(String valor, String etiqueta) => Expanded(
          child: Column(children: [
            Tx(valor, maxLines: 1, style: AppTheme.stat(size: 19)),
            const SizedBox(height: 2),
            Tx(etiqueta, maxLines: 1, style: AppTheme.label(size: 8.5)),
          ]),
        );
    return [
      OctaCard(
        key: const Key('fichaPublicaRival'),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Container(width: 4, height: 34, color: AppTheme.rival),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(rival.name.toUpperCase(),
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 18)),
                Tx('${m.paisDe(rival)}  ·  ${rival.age} ${traducir('años')}',
                    maxLines: 1, style: AppTheme.body(size: 12, color: AppColors.muted)),
              ]),
            ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            dato('${vivo.wins}-${vivo.losses}-${vivo.draws}', 'RÉCORD'),
            dato(_puestoDelRival(s) ?? (vivo.cinturonPorUnificar.isNotEmpty && vivo.cinturonPorUnificar != kInterino ? 'Campeón' : vivo.rankString), 'RANKING'),
            Expanded(
              child: Column(children: [
                SizedBox(
                  height: 24,
                  child: atleta != null
                      ? _rachaDe(atleta)
                      : peleas.isEmpty
                      ? Tx('—', style: AppTheme.stat(size: 19, color: AppColors.muted))
                      : FittedBox(fit: BoxFit.scaleDown, child: FormStrip(peleas, size: 18)),
                ),
                const SizedBox(height: 2),
                Tx('FORMA', maxLines: 1, style: AppTheme.label(size: 8.5)),
              ]),
            ),
          ]),
          if (dudasPorHistorial(rival, m.year, m.month) >= 15) ...[
            const SizedBox(height: 10),
            Row(children: [
              const Icon(Icons.psychology_alt, size: 16, color: AppColors.warning),
              const SizedBox(width: 8),
              Expanded(
                child: Tx('Le noquearon en su última pelea, hace poco: puede llegar con dudas.',
                    style: AppTheme.body(size: 12.5, color: AppColors.warning)),
              ),
            ]),
          ],
          if (atleta == null)
            for (final String x in m.loQueSeLeVe(rival)) ...[
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.healing, size: 16, color: AppColors.success),
                const SizedBox(width: 8),
                Expanded(child: Tx(x, style: AppTheme.body(size: 12.5, color: AppColors.silver))),
              ]),
            ],
        ]),
      ),
      ..._vuestraHistoria(vivo),
      AppTheme.sectionHeader('El estudio completo'),
      if (estudiado) ...[
        m.deporteDeLaNoche == null ? TaleOfTheTape(tu: m.currentFighter, rival: rival) : TaleOfTheTape(tu: m.comoTePresentas(m.deporteDeLaNoche!), rival: rival, dePie: true),
        const SizedBox(height: 14),
        if (atleta != null) _estudioDelAtleta(atleta) else Builder(builder: (_) {
          final c = m.entrenadorDelRival(rival);
          final d = m.duelosDeEntrenador[c.nombre];
          return InformeRival(
            rival: vivo,
            yo: m.currentFighter,
            esquina: '${c.nombre}, ${c.gimnasio}${c.elite ? ' (élite)' : ''}',
            duelo: m.entrenando && d != null ? '${d[0]}-${d[1]}' : null,
          );
        }),
        if (atleta == null && m.modoDeGimnasios != Modo.apagado)
          if (m.dondeEntrena(vivo).casa case final GimnasioVivo g when m.exTecnicoDe(vivo) == null)
            FilaLinea(
              key: const Key('gimnasioDelRival'),
              titulo: g.nombre,
              detalle: m.ultimaMudanza(vivo).isEmpty ? 'Donde entrena ${rival.name}' : m.ultimaMudanza(vivo),
              icono: Icons.home_work_outlined,
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => FichaDeGimnasio(manager: m, clave: g.clave))),
            ),
        const SizedBox(height: 12),
      ] else
        BotonDeAnuncio(
          key: const Key('estudioDelRival'),
          titulo: 'Estudio completo del rival',
          descripcion: 'Todos sus números frente a los tuyos, cómo gana, cómo pierde y quién lleva su esquina. '
              'Queda abierto hasta la pelea.',
          premio: 'Ficha desbloqueada',
          alCobrar: () => _recarga(() => _fichaDelRivalVista = rival.name),
        ),
      if (m.puedesVerElVideo)
        BotonDeAnuncio(
          key: const Key('videoDelRival'),
          titulo: 'Vídeo del rival',
          descripcion: 'Tu equipo estudia las últimas peleas de ${rival.name}: tu plan de pelea cuenta como trabajado '
              'entero y rinde un 30% más. Si ataca lo que mejor hace, al menos no te castiga. Una vez por pelea.',
          premio: 'Plan al 100% y +30%',
          alCobrar: () {
            _recarga(m.verElVideoDelRival);
            _autoSave();
            _avisarArriba(traducir('Vídeo estudiado: tu plan de pelea, a punto.'));
          },
        ),
      if (peleas.isNotEmpty) ...[
        AppTheme.sectionHeader('Sus últimas peleas'),
        OctaCard(
          padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
          child: Column(children: [
            for (int i = 0; i < peleas.length && i < 5; i++) ...[
              if (i > 0) const Divider(height: 1, color: AppColors.border),
              _filaPelea(peleas[i]),
            ],
          ]),
        ),
      ],
    ];
  }

  /// Un torneo no tiene rival hasta el sorteo: se mira quién manda en él.
  List<Widget> _paginaDeFavoritos() {
    final m = widget.manager;
    final o = m.orgDeLaNoche!;
    final int cat = disciplina(o.deporte).categoriaPara(m.currentFighter.weightClass);
    final int yo = m.idDe(m.currentFighter);
    final lista = m.mundoDeDeportes.ranking(o.clave, cat).where((a) => a.id != yo).take(8).toList();
    return [
      AppTheme.sectionHeader('Los que mandan en tu peso'),
      OctaCard(
        key: const Key('favoritosDelTorneo'),
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
        child: lista.isEmpty
            ? const EmptyNote(icono: Icons.leaderboard, texto: 'Aquí no hay clasificación: en el cuadro te puede tocar cualquiera.')
            : Column(children: [
                for (final (i, a) in lista.indexed) ...[
                  if (i > 0) const Divider(height: 1, color: AppColors.border),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(children: [
                      SizedBox(width: 26, child: Text('${i + 1}', style: AppTheme.stat(size: 14, color: AppColors.gold))),
                      CaraDePersona(a.nombre, tam: 34, color: AppTheme.rival, peleador: true),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(a.nombre, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 13.5, weight: FontWeight.w700)),
                          Text([traducir(a.pais), if (a.v + a.d > 0) a.record].join('  ·  '), style: AppTheme.body(size: 12, color: AppColors.muted)),
                        ]),
                      ),
                      _rachaDe(a),
                    ]),
                  ),
                ],
              ]),
      ),
      AppTheme.sectionHeader('Cómo se gana'),
      OctaCard(child: Tx(o.reglas, style: AppTheme.body(size: 13, height: 1.35))),
    ];
  }

  /// En otro deporte, su puesto es el de allí.
  String? _puestoDelRival(ScheduledFight s) {
    final m = widget.manager;
    final o = m.orgDeLaNoche;
    if (o == null || s.atleta == 0) return null;
    final l = m.mundoDeDeportes.ranking(o.clave, disciplina(o.deporte).categoriaPara(m.currentFighter.weightClass));
    final int i = l.indexWhere((a) => a.id == s.atleta);
    if (i < 0) return '—';
    final bool campeon = m.mundoDeDeportes.trono(o.clave, disciplina(o.deporte).categoriaPara(m.currentFighter.weightClass))?.id == l.first.id;
    return i == 0 && campeon ? 'Campeón' : '#${campeon ? i : i + 1}';
  }

  /// Lo que habéis vivido, si no es la primera vez (lib/archivo.dart).
  List<Widget> _vuestraHistoria(Fighter rival) {
    final m = widget.manager;
    final List<(Hecho, String)> lineas = m.lineasDeVuestraHistoria(rival);
    if (lineas.isEmpty) return const [];
    return [
      AppTheme.sectionHeader('Vuestra historia'),
      VuestraHistoria(
        key: const Key('vuestraHistoria'),
        resumen: m.comoEstais(rival),
        lineas: [for (final (h, t) in lineas.take(5)) ('${h.mes}/${h.ano}', t)],
        deMas: max(0, lineas.length - 5),
      ),
    ];
  }

  // ── TU PREPARACIÓN ─────────────────────────────────────────────────────

  List<Widget> _paginaPreparacion(ScheduledFight s) {
    final m = widget.manager;
    final bool hayPlan = !s.isKotsFight && (!s.boxeo || (s.deOtroDeporte && s.atleta != 0));
    final PlanDePelea? plan = m.planActual;
    final int diasPlan = s.avancesConPlan * 2;
    final bool planHecho = s.avancesConPlan >= kAvancesParaElPlan;
    final DestinoDeCampamento? fuera = m.campamentoFuera;
    final NivelDeCampamento nivel = m.nivelDelCampamento;
    final int diasCamp = s.avancesConCampamento * 2;
    final bool campHecho = s.avancesConCampamento >= kAvancesParaElCampamento;
    return [
      OctaCard(
        key: const Key('llegadaPrepelea'),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: MedidorDeLlegada(m.fatigue),
      ),
      AppTheme.sectionHeader('Tus decisiones'),
      if (hayPlan)
        TarjetaDePrepelea(
          key: const Key('tarjetaPlan'),
          icono: Icons.edit_note,
          titulo: 'Plan de pelea',
          estado: plan == null ? 'Sin plan de pelea' : nombreDelPlan(plan),
          detalle: plan == null
              ? 'Estudia al rival y elige por dónde atacarle.'
              : '$diasPlan días trabajado${planHecho ? '' : ' (aún verde)'}',
          color: plan == null ? AppColors.warning : AppTheme.skin.ink,
          onTap: _elegirPlan,
        ),
      if (!s.isKotsFight)
        TarjetaDePrepelea(
          key: const Key('tarjetaCampamentoFuera'),
          icono: Icons.flight,
          titulo: 'Dónde te preparas',
          estado: fuera == null ? 'Campamento en casa' : nombreDelDestino(fuera),
          detalle: fuera != null
              ? (categoriaDelDestino(fuera) == null
                  ? 'El cardio sube más.'
                  : '${_loQueMejoraFuera(categoriaDelDestino(fuera)!)} rinde un ${((kMejoraFuera - 1) * 100).round()}% más.')
              : (m.puedeIrseDeCampamento ? '¿Irse fuera a prepararla?' : null),
          color: fuera != null ? AppColors.gold : AppColors.chalk,
          onTap: m.puedeIrseDeCampamento ? _elegirCampamentoFuera : null,
        ),
      if (m.puedePrepararElCampamento)
        TarjetaDePrepelea(
          key: const Key('lineaCampamento'),
          icono: Icons.groups,
          titulo: 'Equipo del campamento',
          estado: nivel == NivelDeCampamento.casa ? 'Lo de casa' : nombreDelNivel(nivel),
          detalle: nivel == NivelDeCampamento.casa
              ? '¿Traer sparrings y equipo?'
              : '$diasCamp días trabajado${campHecho ? '' : ' (aún verde)'}',
          color: nivel == NivelDeCampamento.casa ? AppColors.chalk : AppColors.gold,
          onTap: nivel != NivelDeCampamento.total ? _elegirCampamento : null,
        ),
      if (m.entrenasContraSuDoble || m.puedesTraerSuDoble)
        TarjetaDePrepelea(
          key: const Key('tarjetaDoble'),
          icono: Icons.people_alt,
          titulo: 'Un sparring como él',
          estado: m.entrenasContraSuDoble ? 'Entrenando contra su doble' : 'Sin traer',
          detalle: m.entrenasContraSuDoble
              ? 'Con su guardia y su estilo: en la jaula te sorprende menos.'
              : '${guardiaDe(s.opponent)}, como ${s.opponent.name}. Cuesta \$${m.costeDelSparringImitador} y cansa.',
          color: m.entrenasContraSuDoble ? AppColors.gold : AppColors.chalk,
          onTap: m.entrenasContraSuDoble
              ? null
              : () {
                  late String texto;
                  _recarga(() => texto = m.traerSuDoble());
                  _autoSave();
                  _avisarArriba(traducir(texto));
                },
        ),
    ];
  }

  // ── LA NOCHE ───────────────────────────────────────────────────────────

  List<Widget> _paginaNoche(ScheduledFight s) {
    final m = widget.manager;
    if (m.esDiaDeTorneo) {
      return [
        AppTheme.sectionHeader('El torneo'),
        OctaCard(
          key: const Key('nocheDelTorneo'),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx(m.nombreDeLaNoche, style: AppTheme.display(size: 19)),
            const SizedBox(height: 4),
            Tx(m.reglasDeLaNoche, style: AppTheme.body(size: 13, color: AppColors.silver)),
            const SizedBox(height: 4),
            Tx(_textosDelCartel(m.weeksUntilFight() <= 0, m.weeksUntilFight()).cuenta, style: AppTheme.label(size: 13, color: AppColors.gold)),
            if (s.sede != null) Tx('${s.sede!.ciudad}  ·  ${traducir(s.sede!.pais)}', style: AppTheme.body(size: 12.5, color: AppColors.muted)),
          ]),
        ),
      ];
    }
    final Fighter rival = s.opponent;
    final Sede? sede = s.sede;
    final int publico = m.localiaDeLaPelea;
    final List<Pronostico> expertos = s.isKotsFight ? const [] : m.pronosticosContra(rival);
    final int conmigo = expertos.where((x) => x.conmigo).length;
    final int horas = sede == null ? 0 : horasDeDiferencia(sede, m.paisDeBase);
    Widget fila(List<Widget> dos) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(children: [
            Expanded(child: dos[0]),
            const SizedBox(width: 8),
            Expanded(child: dos.length > 1 ? dos[1] : const SizedBox.shrink()),
          ]),
        );
    return [
      if (m.esNocheDeTapiz) Padding(padding: const EdgeInsets.only(bottom: 8), child: Tx(m.reglasDeLaNoche, style: AppTheme.body(size: 13, color: AppColors.silver))),
      if (sede != null) ...[
        AppTheme.sectionHeader('La sede'),
        fila([
          DatoDeLaNoche(icono: Icons.location_city, valor: sede.ciudad, etiqueta: sede.pais.toUpperCase()),
          DatoDeLaNoche(
            icono: Icons.groups,
            valor: publico > 0 ? 'Contigo' : (publico < 0 ? 'Con él' : 'Neutral'),
            etiqueta: 'EL PÚBLICO',
            color: publico > 0 ? AppColors.success : (publico < 0 ? AppColors.danger : AppColors.text),
          ),
        ]),
        fila([
          DatoDeLaNoche(
            icono: Icons.schedule,
            valor: horas == 0 ? 'Tu hora' : '$horas h',
            etiqueta: 'DIFERENCIA HORARIA',
            color: horas >= 5 ? AppColors.warning : AppColors.text,
          ),
          if (sede.altitud >= 500)
            DatoDeLaNoche(
              icono: Icons.terrain,
              valor: '${sede.altitud} m',
              etiqueta: 'ALTITUD',
              color: sede.altitud >= kAltitudQueSeNota ? AppColors.warning : AppColors.text,
            )
          else
            DatoDeLaNoche(
              icono: Icons.flight,
              valor: !viajeQueSeNota(sede, m.paisDeBase)
                  ? 'Sin efecto'
                  : (s.llegadaPronto == true ? 'Llegas antes' : 'Se nota'),
              etiqueta: 'EL VIAJE',
              color: viajeQueSeNota(sede, m.paisDeBase) && s.llegadaPronto != true ? AppColors.warning : AppColors.text,
            ),
        ]),
      ],
      AppTheme.sectionHeader('El cartel'),
      fila([
        DatoDeLaNoche(icono: Icons.payments, valor: fmtDinero(s.basePurse), etiqueta: 'TU BOLSA', color: AppColors.gold),
        DatoDeLaNoche(
            icono: Icons.event,
            valor: '${traducir('Día')} ${s.targetWeek * 2}, ${traducir('mes')} ${s.targetMonth}',
            etiqueta: 'LA FECHA'),
      ]),
      if (!s.isKotsFight && m.tamanoDeLaNoche != TamanoDeNoche.normal)
        Padding(padding: const EdgeInsets.only(bottom: 8), child: OctaCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: _lineaDeLaNoche(),
        )),
      if (!s.boxeo && !s.isKotsFight) ?_tarjetaDelArbitro(s),
      if (m.calorDeLaPelea >= 30)
        OctaCard(
          key: const Key('lineaNemesis'),
          border: AppColors.danger.withValues(alpha: 0.5),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(children: [
            const Icon(Icons.local_fire_department, size: 20, color: AppColors.danger),
            const SizedBox(width: 10),
            Expanded(
              child: Tx('${traducir(nombreDelCalor(m.calorDeLaPelea))}: '
                  '${traducir('la pelea vende más y será una guerra')} (+${bonusDeBolsaPorCalor(m.calorDeLaPelea)}%)',
                  style: AppTheme.body(size: 12.5, color: AppColors.danger)),
            ),
          ]),
        ),
      if (!s.isKotsFight && lasDosGradas(m, rival) != null)
        OctaCard(
          key: const Key('lasDosGradas'),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(children: [
            Icon(Icons.flag, size: 20, color: m.picadosCon(rival) >= 35 ? AppColors.danger : AppTheme.skin.ink),
            const SizedBox(width: 10),
            Expanded(child: Tx(lasDosGradas(m, rival)!, style: AppTheme.body(size: 12.5))),
          ]),
        ),
      if (m.puedesHacerRuedaCaliente)
        BotonDeAnuncio(
          key: const Key('ruedaCaliente'),
          titulo: 'Rueda de prensa caliente',
          descripcion: 'Vendes la pelea con ${rival.name} ante las cámaras sin que se te vaya de las manos: la promotora '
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
      if (expertos.isNotEmpty) ...[
        AppTheme.sectionHeader('Los expertos'),
        OctaCard(
          key: const Key('expertosPrepelea'),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx(conmigo * 2 > expertos.length
                    ? 'Partes como favorito: $conmigo de ${expertos.length} van contigo.'
                    : (conmigo * 2 == expertos.length
                        ? 'Los expertos, partidos por la mitad.'
                        : 'Parte como favorito: ${expertos.length - conmigo} de ${expertos.length} van con ${apellidoDe(rival.name)}.'),
                style: AppTheme.body(size: 12.5, color: AppColors.silver)),
            const SizedBox(height: 8),
            VotoDeExpertos(conmigo: conmigo, total: expertos.length, mio: AppTheme.skin.ink, suyo: AppTheme.rival),
            const SizedBox(height: 8),
            for (final x in expertos)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(children: [
                  Container(width: 3, height: 26, color: x.conmigo ? AppTheme.skin.ink : AppTheme.rival),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Tx(x.experto, style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
                      Tx(x.medio, style: AppTheme.body(size: 11, color: AppColors.muted)),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Tx(
                      apellidoDe(x.conmigo ? m.currentFighter.name : rival.name).toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.display(size: 14, color: x.conmigo ? AppTheme.skin.ink : AppTheme.rival),
                    ),
                  ),
                ]),
              ),
          ]),
        ),
      ],
    ];
  }

  /// Quién arbitra, cómo es y lo que hay entre vosotros (lib/arbitros.dart).
  Widget? _tarjetaDelArbitro(ScheduledFight s) {
    final m = widget.manager;
    final Referee? r = m.assignedReferee;
    if (r == null) return null;
    final String historia = m.historiaConArbitro(r);
    final bool mal = m.loQueTeVigila > 0;
    return OctaCard(
      key: const Key('tarjetaArbitro'),
      border: mal ? AppColors.warning.withValues(alpha: 0.6) : null,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Icon(Icons.sports, size: 20, color: mal ? AppColors.warning : AppTheme.skin.ink),
          const SizedBox(width: 10),
          Expanded(child: Tx(r.name, style: AppTheme.body(size: 14, weight: FontWeight.w700))),
          TagChip(estiloDelArbitro(r.style).toUpperCase(), color: AppColors.chalk),
        ]),
        const SizedBox(height: 6),
        Tx(r.description, style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.35)),
        if (historia.isNotEmpty) ...[
          const SizedBox(height: 4),
          Tx(historia, style: AppTheme.body(size: 12.5, color: mal ? AppColors.warning : AppColors.silver, height: 1.35)),
        ],
        if (m.puedesPedirOtroArbitro) ...[
          const SizedBox(height: 8),
          GhostButton(
            key: const Key('pedirOtroArbitro'),
            label: 'Pedir otro árbitro',
            height: 38,
            onPressed: () async {
              final bool? si = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Tx('Pedir otro árbitro'),
                  content: const Tx('La comisión casi nunca lo cambia, y quien arbitre se entera de que lo has pedido.'),
                  actions: [
                    BotonesDeDialogo(
                      si: 'Pedirlo',
                      no: 'Dejarlo así',
                      alSi: () => Navigator.of(ctx).pop(true),
                      alNo: () => Navigator.of(ctx).pop(false),
                    ),
                  ],
                ),
              );
              if (si != true || !mounted) return;
              final r = m.pedirOtroArbitro();
              _recarga(() {});
              _autoSave();
              _avisarArriba(r.dice);
            },
          ),
        ],
      ]),
    );
  }

  /// La entrada al centro desde el campamento. Plegada enseñaba cómo llegarías;
  /// ahora lo dice igual y abre el centro.
  Widget _botonDelCentro() {
    final m = widget.manager;
    final Llegada l = m.llegadaALaPelea;
    final Color color = colorDeLlegada(l);
    return Pressable(
      key: const Key('detallesDelCamp'),
      scale: 0.99,
      onTap: () => _abrirPrepelea(),
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 9, 6, 9),
        decoration: ShapeDecoration(
          color: AppColors.cardHigh,
          shape: CorteBorder(cut: AppCut.small, side: BorderSide(color: color.withValues(alpha: 0.5))),
        ),
        child: Row(children: [
          Icon(Icons.insights, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(m.esDiaDeTorneo ? 'El torneo' : 'Centro de prepelea', style: AppTheme.body(size: 12.5, color: AppColors.text, weight: FontWeight.w700)),
              Tx('${traducir('llegarías')} ${traducir(nombreDeLlegada(l).toLowerCase())} (${m.fatigue.round()}%)',
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 11.5, color: color)),
            ]),
          ),
          const Icon(Icons.chevron_right, size: 20, color: AppColors.muted),
        ]),
      ),
    );
  }
}

/// Las pestañas del centro, fijas arriba al desplazar.
class _PestanasFijas extends SliverPersistentHeaderDelegate {
  static const double alto = 54;
  final Widget hijo;

  const _PestanasFijas(this.hijo);

  @override
  double get minExtent => alto;

  @override
  double get maxExtent => alto;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => hijo;

  @override
  bool shouldRebuild(_PestanasFijas old) => true;
}
