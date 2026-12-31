part of '../home_screen.dart';

/// RANKING: tu división en cada promotora. El campeón sale de
/// `Manager.getChampion`, la misma fuente que usa todo el juego: aquí no se
/// deduce nada por el rango.
extension _TabRanking on _HomeScreenState {
  Widget _tabRanking() {
    final m = widget.manager;
    if (_miDeporte case final Deporte d? when !_rankingDeMma) return _rankingDeTuDeporte(d);
    final f = m.currentFighter;
    _selectedRankLeague ??= m.ligaDelJugador ?? availableLeagues.last;
    // Una liga que ha cerrado (lib/mercado.dart) ya no tiene ranking.
    if (!m.ligaActiva(_selectedRankLeague!)) _selectedRankLeague = m.ligaDelJugador ?? availableLeagues.last;
    final liga = _selectedRankLeague!;
    final campeon = m.getChampion(liga.acronym, f.weightClass);
    final ranking = m.getLeagueRanking(liga);
    final List<Fighter> filas = ranking.where((x) => x.rank != 0).toList();

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TutorialAncla(
        AnclaTutorial.ligas,
        child: SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            // Todas montadas: así se puede llevar a la elegida.
            cacheExtent: 4000,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            children: [
              if (_miDeporte case final Deporte d?)
                _chipDeRanking(disciplina(d).nombre, false, const Key('rankingDeMiDeporte'), () => _recarga(() => _rankingDeMma = false)),
              for (final l in availableLeagues.reversed)
                if (m.ligaActiva(l)) AlAparecer(cuando: l == liga, child: _chipLiga(l, liga)),
            ],
          ),
        ),
      ),
      Expanded(
        // Solo se construyen las filas que se ven: la plantilla de una grande
        // pasa de cincuenta y montarla entera costaba un tirón al entrar.
        child: CustomScrollView(
          // Otra liga, desde arriba.
          key: ValueKey('ranking-${liga.acronym}'),
          controller: _desliza[3],
          cacheExtent: 600,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              sliver: SliverList.list(children: [
                if (m.mercadoVivo && m.movimientosDelMercado.isNotEmpty) _tarjetaMercado(),
                Tx(liga.name.toUpperCase(),
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 22)),
                const SizedBox(height: 2),
                Tx('${nombrePeso(f.weightClass)}  ·  ${liga.region}',
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 12, color: AppColors.muted)),
                // También clasificado en otra categoría de esta liga.
                if (m.otrosRankings().isNotEmpty && m.currentLeague?.acronym == liga.acronym)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Tx('También: ${m.otrosRankings().join('  ·  ')}',
                        style: AppTheme.body(size: 12, color: AppColors.gold)),
                  ),
                const SizedBox(height: AppSpace.md),
                if (ranking.any((x) => x.name == f.name && x.rank != 0)) ...[
                  GhostButton(
                    key: const Key('irAMiPuesto'),
                    label: 'Ir a mi puesto',
                    icon: Icons.my_location,
                    height: 42,
                    color: AppTheme.skin.ink,
                    onPressed: () => _irAMiPuesto(filas.indexWhere((x) => x.name == f.name)),
                  ),
                  const SizedBox(height: AppSpace.sm),
                ],
                FilaLinea(
                  key: const Key('buscarPeleador'),
                  titulo: 'Buscar peleador',
                  icono: Icons.person_search,
                  color: AppTheme.skin.ink,
                  margin: const EdgeInsets.only(bottom: AppSpace.sm),
                  onTap: () => _abrirBuscarPeleador(),
                ),
                FilaLinea(
                  titulo: 'Libra por libra',
                  icono: Icons.public,
                  color: AppTheme.skin.ink,
                  margin: const EdgeInsets.only(bottom: AppSpace.sm),
                  onTap: _abrirLibraPorLibra,
                ),
                FilaLinea(
                  titulo: 'Récords de ${liga.siglas}',
                  icono: Icons.menu_book,
                  color: AppColors.gold,
                  margin: const EdgeInsets.only(bottom: AppSpace.md),
                  onTap: () => _abrirRecords(liga),
                ),
                if (campeon != null)
                  TutorialAncla(
                    AnclaTutorial.ranking,
                    margen: kMargenDeTarjeta,
                    child: _tarjetaCampeon(campeon, liga, f,
                        ficha: ranking.where((x) => x.name == campeon.fighterName).firstOrNull),
                  ),
                if (campeon != null)
                  FilaLinea(
                    titulo: 'Historia del cinturón',
                    icono: Icons.history_edu,
                    color: AppColors.gold,
                    margin: const EdgeInsets.only(bottom: AppSpace.md),
                    onTap: () => _abrirHistoriaCinturon(liga, f),
                  ),
                if (liga.acronym == 'DWC')
                  ..._panelContender(f)
                else if (ranking.isEmpty)
                  OctaCard(
                    child: EmptyNote(
                      icono: Icons.leaderboard,
                      texto: liga.acronym == 'IMAF'
                          ? 'Esta competición no tiene ranking: se entra por invitación.'
                          : 'No hay peleadores en esta liga para tu categoría.',
                    ),
                  ),
              ]),
            ),
            if (liga.acronym != 'DWC' && filas.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, AppSpace.md),
                sliver: DecoratedSliver(
                  decoration: AppTheme.panel(),
                  sliver: SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                    // La plantilla entera: antes se cortaba en 40. Todas las
                    // filas miden lo mismo (la de muestra lo mide con el texto
                    // del móvil), y así se sabe dónde está cada una sin montarla.
                    sliver: SliverPrototypeExtentList.builder(
                      key: _listaRanking,
                      prototypeItem: _filaRanking(filas.first, f, liga, muestra: true),
                      itemCount: filas.length,
                      itemBuilder: (_, i) => _filaRanking(filas[i], f, liga),
                    ),
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ),
      ),
    ]);
  }

  /// Lleva a la fila [i] del ranking aunque no esté construida.
  void _irAMiPuesto(int i) {
    final RenderObject? r = _listaRanking.currentContext?.findRenderObject();
    final ScrollController c = _desliza[3];
    if (i < 0 || r is! RenderSliverFixedExtentBoxAdaptor || !r.attached || !c.hasClients) return;
    final double? alto = r.itemExtent;
    if (alto == null) return;
    final double inicio = r.constraints.precedingScrollExtent + i * alto;
    aLaFranja(c.position, inicio, inicio + alto, context, margen: 90);
  }

  /// La Contender no tiene plantilla: cómo se entra, cómo lo llevas tú y
  /// quién se la ha ganado en tu peso.
  List<Widget> _panelContender(Fighter f) {
    final m = widget.manager;
    final List<CombateDeContender> noches =
        m.contenderDelMundo.where((c) => c.peso == f.weightClass).take(16).toList();
    final int racha = switch (m.contendersPerdidas) { 0 => 2, 1 => 3, _ => 4 };
    final (String estado, Color color) = m.ganasteLaContender
        ? ('Tú ya te la ganaste.', AppColors.success)
        : m.estuvisteEnLaUfa
            ? ('Ya has peleado en la UFA: la Contender es para los que aún no han llegado.', AppColors.muted)
            : m.puedeIrALaContender
                ? ('Te la has ganado: si llama, es tu noche.', AppColors.success)
                : f.winStreak < racha
                    ? ('Para que te llame: $racha victorias seguidas (llevas ${f.winStreak}).', AppColors.gold)
                    : f.wins < 5
                        ? ('Para que te llame: cinco victorias en tu carrera (llevas ${f.wins}).', AppColors.gold)
                        : ('Demasiadas derrotas para un prospecto: la Contender ya no te llamará.', AppColors.muted);
    // Lo que pide, uno a uno, con lo que llevas tú: se ve de un vistazo qué falta.
    final int maxDerrotas = 3 + m.contendersPerdidas;
    final bool abierta = !m.ganasteLaContender && !m.estuvisteEnLaUfa;
    Widget requisito(String texto, String llevas, bool cumple) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                color: cumple ? AppColors.success.withValues(alpha: 0.18) : AppColors.surface,
                shape: OctagonBorder(
                    cut: 6, side: BorderSide(color: cumple ? AppColors.success : AppColors.borderStrong, width: 1.3)),
              ),
              child: Icon(cumple ? Icons.check : Icons.close, size: 13, color: cumple ? AppColors.success : AppColors.muted),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Tx(texto,
                  style: AppTheme.body(size: 13, color: cumple ? AppColors.text : AppColors.silver, weight: FontWeight.w600)),
            ),
            Tx(llevas, style: AppTheme.stat(size: 13, color: cumple ? AppColors.success : AppColors.gold)),
          ]),
        );
    return [
      PanelCard(
        key: const Key('panelContender'),
        etiqueta: 'Cómo se entra',
        icono: Icons.how_to_reg,
        acento: AppColors.gold,
        children: [
          Tx('No tiene plantilla: cada verano llama a los prospectos que vienen ganando por debajo de las grandes. '
              'El que gana firma con la UFA; el que pierde vuelve a su liga y, con otra racha, puede volver.',
              style: AppTheme.body(size: 12.5, color: AppColors.muted)),
          if (abierta) ...[
            const SizedBox(height: 8),
            requisito('$racha victorias seguidas', '${f.winStreak}/$racha', f.winStreak >= racha),
            requisito('Cinco victorias en tu carrera', '${f.wins}/5', f.wins >= 5),
            requisito('$maxDerrotas derrotas como mucho', '${f.losses}', f.losses <= maxDerrotas),
          ],
          const SizedBox(height: 10),
          Tx(estado, style: AppTheme.body(size: 13, color: color, weight: FontWeight.w700)),
          if (m.contendersPerdidas > 0) ...[
            const SizedBox(height: 4),
            Tx(m.contendersPerdidas == 1 ? 'Ya la perdiste una vez.' : 'Ya la has perdido ${m.contendersPerdidas} veces.',
                style: AppTheme.body(size: 12, color: AppColors.muted)),
          ],
        ],
      ),
      PanelCard(
        etiqueta: 'Las últimas noches',
        icono: Icons.star,
        acento: AppColors.gold,
        extra: noches.isEmpty ? null : nombrePeso(f.weightClass),
        children: [
          if (noches.isEmpty)
            const EmptyNote(icono: Icons.star_outline, texto: 'Aún no ha habido ninguna noche de la Contender en tu peso.')
          else
            for (int i = 0; i < noches.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              _filaContender(noches[i]),
            ],
        ],
      ),
    ];
  }

  Widget _filaContender(CombateDeContender c) {
    String siglas(String acr) => availableLeagues.where((l) => l.acronym == acr).firstOrNull?.siglas ?? acr;
    final String de = c.ligaGanador.isEmpty ? '' : ' (${siglas(c.ligaGanador)})';
    // El ganador arriba, a quién y cómo debajo, y a la derecha si firmó.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 42,
          child: Text('${c.ano}', style: AppTheme.stat(size: 13, color: c.jugador ? AppColors.gold : AppColors.muted)),
        ),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx('${c.ganador}$de',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 13, color: c.jugador ? AppColors.gold : AppColors.text, weight: FontWeight.w700)),
            const SizedBox(height: 1),
            Tx('a ${c.perdedor} · ${c.metodo} · R${c.asalto}',
                maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ]),
        ),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(c.record, style: AppTheme.stat(size: 13, color: AppColors.chalk)),
          const SizedBox(height: 3),
          c.contrato
              ? const TagChip('Firma', color: AppColors.gold, icono: Icons.edit_note)
              : const TagChip('Sin contrato', color: AppColors.muted),
        ]),
      ]),
    );
  }

  /// Lo último del mercado de promotoras (lib/mercado.dart).
  Widget _tarjetaMercado() {
    final m = widget.manager;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: OctaCard(
        key: const Key('tarjetaMercado'),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Icon(Icons.swap_horiz, size: 18, color: AppTheme.skin.ink),
            const SizedBox(width: 8),
            Tx('El mercado de promotoras', style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
          ]),
          const SizedBox(height: 6),
          for (final x in m.movimientosDelMercado.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx('${x.mes}/${x.ano}', style: AppTheme.label(size: 10, color: AppColors.muted)),
                Tx(x.texto, style: AppTheme.body(size: 12, color: AppColors.chalk)),
              ]),
            ),
        ]),
      ),
    );
  }

  /// El libro de récords de una promotora (lib/records.dart).
  void _abrirRecords(League liga) {
    final m = widget.manager;
    final List<RecordDeLiga> records = m.recordsDeLiga(liga);
    _abrirPagina('Récords', [
      Tx(liga.name.toUpperCase(), style: AppTheme.display(size: 22)),
      Tx('Entre los que pelean hoy en ${liga.siglas}, todos los pesos, con su carrera entera.',
          style: AppTheme.body(size: 12.5, color: AppColors.muted)),
      const SizedBox(height: AppSpace.md),
      OctaCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(children: [
          for (final r in records)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tx(nombreDelRecord(r.tipo).toUpperCase(), style: AppTheme.label(size: 9.5)),
                    const SizedBox(height: 2),
                    Tx(
                      r.quien?.name ?? 'Nadie todavía',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(
                          size: 13.5,
                          color: r.quien == null
                              ? AppColors.muted
                              : (identical(r.quien, m.currentFighter) ? AppTheme.skin.ink : AppColors.text),
                          weight: FontWeight.w700),
                    ),
                    if (r.quien != null)
                      Tx('${nombrePeso(r.quien!.weightClass)}  ·  ${r.quien!.wins}-${r.quien!.losses}-${r.quien!.draws}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.body(size: 11, color: AppColors.muted)),
                  ]),
                ),
                Tx(r.quien == null ? '—' : '${r.valor}',
                    style: AppTheme.stat(size: 20, color: AppColors.gold)),
              ]),
            ),
        ]),
      ),
      if (m.recordsBatidos > 0) ...[
        const SizedBox(height: AppSpace.sm),
        Tx('Has batido ${m.recordsBatidos} récord${m.recordsBatidos == 1 ? '' : 's'} en tu carrera.',
            style: AppTheme.body(size: 12, color: AppColors.gold)),
      ],
    ]);
  }

  /// Los diez mejores del mundo, pese lo que pese cada uno.
  void _abrirLibraPorLibra() {
    final m = widget.manager;
    final lista = m.rankingLibraPorLibra();
    _abrirPagina('Libra por libra', [
      Tx('Los diez mejores del mundo en las grandes, sin mirar el peso: nivel, cinturón, puesto y racha.'
          '${m.mejorPuestoP4P < 99 ? ' Tu mejor puesto: ${m.mejorPuestoP4P}.' : ''}',
          style: AppTheme.body(size: 12.5, color: AppColors.muted)),
      const SizedBox(height: AppSpace.md),
      OctaCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(children: [
          for (int i = 0; i < lista.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [
                SizedBox(
                  width: 34,
                  child: Tx('#${i + 1}',
                      style: AppTheme.stat(size: 15,
                          color: identical(lista[i].$1, m.currentFighter) ? AppTheme.skin.ink : AppColors.muted)),
                ),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tx(lista[i].$1.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(size: 13.5,
                            color: identical(lista[i].$1, m.currentFighter) ? AppTheme.skin.ink : AppColors.text,
                            weight: FontWeight.w700)),
                    Tx('${codigoDePais(m.paisDe(lista[i].$1))}  ·  ${nombrePeso(lista[i].$1.weightClass)}'
                        '${lista[i].$1.rank == 0 ? '  ·  campeón de ${m.siglasDe(lista[i].$1)}' : '  ·  ${m.siglasDe(lista[i].$1)}'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(size: 11, color: lista[i].$1.rank == 0 ? AppColors.gold : AppColors.muted)),
                  ]),
                ),
                Tx('${lista[i].$1.wins}-${lista[i].$1.losses}-${lista[i].$1.draws}',
                    style: AppTheme.stat(size: 14, color: AppColors.silver)),
              ]),
            ),
        ]),
      ),
    ]);
  }

  void _abrirHistoriaCinturon(League liga, Fighter f) {
    final List<Reinado> reinados = widget.manager.historiaDelCinturon(liga.acronym, f.weightClass);
    _abrirPagina('Historia del cinturón', [
      Tx(liga.name.toUpperCase(), style: AppTheme.display(size: 22)),
      Tx(nombrePeso(f.weightClass), style: AppTheme.body(size: 12.5, color: AppColors.muted)),
      const SizedBox(height: AppSpace.md),
      for (int i = 0; i < reinados.length; i++) _filaReinado(reinados[i], f, reinados.length - i),
    ]);
  }

  Widget _filaReinado(Reinado r, Fighter f, int orden) {
    final bool tuyo = r.nombre == f.name;
    final String hasta = r.vigente ? 'hoy' : '${r.hastaMes}/${r.hastaAno}';
    final Color c = tuyo ? AppTheme.skin.ink : (r.vigente ? AppColors.gold : AppColors.text);
    return OctaCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      margin: const EdgeInsets.only(bottom: 6),
      cut: AppCut.small,
      border: r.vigente ? AppColors.gold.withValues(alpha: 0.55) : null,
      child: Row(children: [
        SizedBox(width: 30, child: Tx('$orden', style: AppTheme.stat(size: 16, color: AppColors.muted))),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(r.nombre,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 14, color: c, weight: FontWeight.w700)),
            Tx('${r.desdeMes}/${r.desdeAno} a $hasta',
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ]),
        ),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Tx('${r.defensas}', style: AppTheme.stat(size: 18, color: c)),
          Tx(r.defensas == 1 ? 'DEFENSA' : 'DEFENSAS', style: AppTheme.label(size: 8.5)),
        ]),
      ]),
    );
  }

  Widget _chipLiga(League l, League activa) {
    final bool sel = l == activa;
    final skin = PromoSkin.of(l.acronym);
    return Padding(
      key: Key('chipLiga-${l.acronym}'),
      padding: const EdgeInsets.only(right: 6),
      child: Pressable(
        sonido: Sfx.select,
        onTap: () => _recarga(() => _selectedRankLeague = l),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            gradient: sel ? AppTheme.relieve(skin.primary, 34, canto: 2) : null,
            color: sel ? null : AppColors.card,
            shape: CintaBorder(caida: 8, side: BorderSide(color: sel ? AppColors.gold : AppColors.border)),
          ),
          child: Tx(l.siglas,
              style: AppTheme.display(size: 13, color: sel ? skin.onPrimary : AppColors.muted, spacing: 0.8)),
        ),
      ),
    );
  }

  Widget _tarjetaCampeon(LeagueChampion c, League liga, Fighter f, {Fighter? ficha}) {
    final bool soyYo = c.fighterName == f.name;
    return OctaCard(
      cut: AppCut.hero,
      padding: const EdgeInsets.all(14),
      border: AppColors.gold.withValues(alpha: 0.55),
      onTap: ficha == null ? null : () => _abrirFichaPeleador(ficha, liga),
      child: Row(children: [
        const Icon(Icons.emoji_events, color: AppColors.gold, size: 36),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx('Campeón', style: AppTheme.body(size: 11.5, color: AppColors.gold, weight: FontWeight.w700)),
            Tx(c.fighterName.toUpperCase(),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 22)),
            const SizedBox(height: 2),
            Tx('${c.defenses} ${c.defenses == 1 ? 'defensa' : 'defensas'}  ·  Desde ${c.monthWon}/${c.yearWon}',
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 12, color: AppColors.silver)),
          ]),
        ),
        if (soyYo) const TagChip('TÚ', color: AppColors.gold, relleno: true),
      ]),
    );
  }

  /// [muestra]: la que mide la altura de todas, sin montarse en la lista.
  Widget _filaRanking(Fighter p, Fighter yo, League liga, {bool muestra = false}) {
    final bool soyYo = p.name == yo.name;
    return Pressable(
      key: soyYo && !muestra ? _miFila : null,
      scale: 0.99,
      sonido: Sfx.select,
      onTap: () => _abrirFichaPeleador(p, liga),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.border, width: 0.5)),
        ),
        child: Row(children: [
          SizedBox(
            width: 38,
            child: Tx(p.rank > 15 ? '–' : '#${p.rank}',
                style: AppTheme.stat(size: 15, color: soyYo ? AppTheme.skin.ink : AppColors.muted)),
          ),
          // Sin foto: las caras se repiten entre tantos peleadores. Sus iniciales.
          _Iniciales(p.name, color: soyYo ? AppTheme.skin.ink : AppColors.silver),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(size: 13.5,
                      color: soyYo ? AppTheme.skin.ink : AppColors.text, weight: FontWeight.w700)),
              if (p.cinturonPorUnificar.isNotEmpty)
                Tx(p.cinturonPorUnificar == kInterino ? 'Campeón interino' : 'Campeón de ${p.cinturonPorUnificar}, por unificar',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 11, color: AppColors.gold, weight: FontWeight.w700))
              else
                Tx('${codigoDePais(widget.manager.paisDe(p))}  ·  ${p.age} años',
                    style: AppTheme.body(size: 11, color: AppColors.muted)),
            ]),
          ),
          Tx('${p.wins}-${p.losses}-${p.draws}', style: AppTheme.stat(size: 14, color: AppColors.silver)),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, color: AppColors.muted, size: 18),
        ]),
      ),
    );
  }

  /// Ficha de cualquier peleador del ranking: récord, cara a cara contigo y
  /// sus últimas peleas.
  void _abrirFichaPeleador(Fighter p, League? liga) {
    final Fighter yo = widget.manager.currentFighter;
    final bool soyYo = p.name == yo.name;
    final List<FightRecord> contraTi =
        soyYo ? const [] : yo.history.where((r) => r.opponentName == p.name).toList();
    final int ganadas = contraTi.where((r) => r.result == 'W').length;
    final int perdidas = contraTi.where((r) => r.result == 'L').length;
    final String puesto = _puestoDe(p, liga);
    Widget cifra(int n, String etiqueta, Color color) => Expanded(
          child: Column(children: [
            Tx('$n', style: AppTheme.stat(size: 34, color: color)),
            Tx(etiqueta, style: AppTheme.label(size: 9)),
          ]),
        );

    _abrirPagina('Ficha', [
      Row(children: [
        FighterMark(p.name, color: soyYo ? AppTheme.skin.ink : AppColors.silver, size: 64),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(p.name.toUpperCase(), style: AppTheme.display(size: 24)),
            if (p.nickname.isNotEmpty)
              Tx('"${p.nickname}"', style: AppTheme.body(size: 12.5, color: AppColors.silver)),
          ]),
        ),
      ]),
      const SizedBox(height: 2),
      Tx('${liga == null || widget.manager.estaRetirado(p) ? puesto : '$puesto en ${liga.siglas}'}'
          '  ·  ${p.age} años  ·  ${nombrePeso(p.weightClass)}',
          style: AppTheme.body(size: 12, color: AppColors.muted)),
      if (!soyYo)
        Tx('Sube a la jaula con unos ${kg(pesoEnLaJaulaDe(p.name, p.power, p.weightClass))}.',
            style: AppTheme.body(size: 12, color: AppColors.muted)),
      const SizedBox(height: AppSpace.md),
      OctaCard(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(children: [
          cifra(p.wins, 'VICTORIAS', AppColors.success),
          cifra(p.losses, 'DERROTAS', AppColors.danger),
          cifra(p.draws, 'EMPATES', AppColors.muted),
        ]),
      ),
      const SizedBox(height: 8),
      Tx(
          '${p.kos} por KO  ·  ${p.subs} por sumisión'
          '${p.winStreak >= 2 ? '  ·  ${p.winStreak} victorias seguidas' : ''}',
          style: AppTheme.body(size: 12, color: AppColors.silver)),
      if (contraTi.isNotEmpty) ...[
        const SizedBox(height: 6),
        Tx('Contra ti: $ganadas ${ganadas == 1 ? 'victoria tuya' : 'victorias tuyas'} y '
            '$perdidas ${perdidas == 1 ? 'derrota' : 'derrotas'}',
            style: AppTheme.body(size: 12, color: AppTheme.skin.ink, weight: FontWeight.w700)),
      ],
      const SizedBox(height: AppSpace.md),
      AppTheme.sectionHeader('Últimas peleas'),
      OctaCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: p.history.isEmpty
            ? const EmptyNote(
                icono: Icons.history_edu,
                texto: 'No ha peleado desde que empezó tu carrera.')
            : Column(children: [
                for (int i = 0; i < p.history.length && i < 10; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  _filaPelea(p.history[i]),
                ],
              ]),
      ),
      const SizedBox(height: AppSpace.md),
      if (!soyYo) ...[
        CtaButton(
          key: const Key('compararConmigo'),
          label: 'Comparar conmigo',
          icon: Icons.compare_arrows,
          onPressed: () => _abrirComparador(yo, p),
        ),
        const SizedBox(height: AppSpace.sm),
      ],
      GhostButton(
        key: const Key('compararCon'),
        label: 'Comparar con otro',
        icon: Icons.person_search,
        onPressed: () => _abrirBuscarPeleador(contra: p),
      ),
    ]);
  }
}

/// Las iniciales de un peleador en un círculo (nombre y primer apellido).
class _Iniciales extends StatelessWidget {
  final String nombre;
  final Color color;
  final double tam;
  const _Iniciales(this.nombre, {required this.color, this.tam = 32});

  static String de(String nombre) {
    final List<String> partes =
        nombre.split(RegExp(r'\s+')).where((x) => x.isNotEmpty && RegExp(r'\p{L}', unicode: true).hasMatch(x[0])).toList();
    if (partes.isEmpty) return '?';
    final String a = partes.first.characters.first;
    final String b = partes.length > 1 ? partes[1].characters.first : '';
    return (a + b).toUpperCase();
  }

  @override
  Widget build(BuildContext context) => Container(
        width: tam,
        height: tam,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Color.alphaBlend(color.withValues(alpha: 0.14), const Color(0xFF15151A)),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Text(de(nombre), style: AppTheme.display(size: tam * 0.4, color: color, spacing: 0.4)),
      );
}
