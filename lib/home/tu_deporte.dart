part of '../home_screen.dart';

/// Viviendo de otro deporte, las pestañas son las mismas que en la jaula con lo
/// de ese deporte dentro: la oferta con su cartel, el récord, el historial, lo
/// que cuenta al entrenar y la clasificación. La app Deportes queda para
/// cambiarte, buscar por tu cuenta y mirar lo demás.
extension _TuDeporte on _HomeScreenState {
  Deporte? get _miDeporte => widget.manager.viveDeOtroDeporte ? widget.manager.deportePrincipal : null;

  void _hazEnDeporte(String Function() que, IconData icono) {
    String r = '';
    _recarga(() => r = que());
    if (r.isNotEmpty) avisar(context, r, app: 'Deportes', icono: icono, color: AppColors.gold);
    _postActionChecks();
    _autoSave();
  }

  Future<void> _seguroEnDeporte(String titulo, String texto, String si, String Function() que, {bool peligro = false}) async {
    if (await seguroDelDeporte(context, titulo, texto, si, peligro: peligro) && mounted) _hazEnDeporte(que, Icons.edit);
  }

  List<Solicitud> get _hablandoEnDeporte {
    final m = widget.manager;
    final l = [...m.losDeportes.abiertas]..sort((a, b) => (b.propuesta != null ? 1 : 0).compareTo(a.propuesta != null ? 1 : 0));
    return l;
  }

  // ── INICIO ────────────────────────────────────────────────────────────────

  FightRecord _comoRegistro(CombateDeporte c) => FightRecord(
        opponentName: c.rival,
        result: switch (c.salio) { Salio.gana => 'W', Salio.pierde => 'L', Salio.empata => 'D', Salio.nulo => 'NC' },
        method: c.como,
        round: c.asalto,
        leagueName: orgDeDeporte(c.org)?.nombre ?? '',
      );

  Widget _tiraDeTuDeporte(Fighter f, Deporte d) {
    final m = widget.manager;
    final x = disciplina(d);
    final FichaDeporte ficha = m.fichaDe(d);
    return OctaCard(
      key: const Key('tiraDeTuDeporte'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      border: ficha.campeon ? AppColors.gold.withValues(alpha: 0.5) : null,
      child: Row(children: [
        RankBadge(ficha.campeon ? 0 : m.tuPuestoEn(d) ?? 99, height: 36),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Tx(f.name.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 20)),
            const SizedBox(height: 2),
            Tx('${f.nickname.isEmpty ? '' : '"${f.nickname}"  '}${traducir(x.nombre)}  ·  ${x.nombreDeCategoria(x.categoriaPara(f.weightClass))}',
                maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ]),
        ),
        const SizedBox(width: 10),
        Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
          Text(ficha.record, style: AppTheme.stat(size: 18, color: AppColors.chalk)),
          const SizedBox(height: 5),
          FormStrip([for (final c in ficha.combates.reversed.take(5)) _comoRegistro(c)], size: 15),
        ]),
      ]),
    );
  }

  /// Lo que hay sobre la mesa. Con fecha firmada no se puede estar en dos sitios:
  /// esperan en la app.
  List<Widget> _ofertasDeTuDeporte() {
    final m = widget.manager;
    if (m.scheduledFight != null) return const [];
    return [
      for (final s in _hablandoEnDeporte)
        if (s.propuesta != null || s.estado == EstadoDeSolicitud.prueba)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.sm),
            child: ConversacionDeporte(key: ValueKey('oferta${s.id}'), m: m, s: s, enInicio: true, alHacer: _hazEnDeporte, alPreguntar: _seguroEnDeporte),
          ),
    ];
  }

  Widget _loSiguienteDeTuDeporte() {
    final m = widget.manager;
    return TutorialAncla(
      AnclaTutorial.tuDeporte,
      margen: const EdgeInsets.only(top: 10),
      child: TarjetaDeTuDeporte(
        m: m,
        alIr: (o) => hablarConEllos(context, m, o, _hazEnDeporte),
        alAbrir: () => _abrirDeportes(pagina: PaginaDeDeportes.donde),
        alCambiar: () => _abrirDeportes(pagina: PaginaDeDeportes.tuya),
      ),
    );
  }

  // ── PELEADOR ──────────────────────────────────────────────────────────────

  /// Las seis cosas que más cuentan en tu deporte, con lo que tienes tú.
  Map<String, double> _radarDeTuDeporte(Fighter f, Deporte d) {
    const Map<String, String> cortos = {'cardio': 'Cardio', 'chin': 'Barbilla', 'fightIq': 'IQ', 'power': 'Potencia', 'striking': 'Golpeo', 'submissions': 'Sumisión'};
    final c = disciplina(d).cuenta.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return {
      for (final e in c.take(6))
        cortos[e.key] ?? nombreDeHabilidadEn(e.key, d): (f.subSkills[e.key] ??
                switch (e.key) { 'cardio' => f.cardio, 'chin' => f.chin, 'fightIq' => f.fightIq, 'power' => f.power, 'submissions' => f.submissions, _ => f.striking })
            .toDouble(),
    };
  }

  /// Los números y los títulos de tu deporte: lo que en la jaula es el legado.
  Widget _numerosDeTuDeporte(Deporte d) {
    final m = widget.manager;
    final FichaDeporte f = m.fichaDe(d);
    final int oros = f.titulos.where((t) => t.puesto == 1).length;
    return OctaCard(
      key: const Key('numerosDeTuDeporte'),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Tx(m.comoTeConocen, style: AppTheme.display(size: 19, color: AppColors.gold)),
        const SizedBox(height: 2),
        Tx(m.loQueDiceElMaestro(d), style: AppTheme.body(size: 12.5, color: AppColors.silver)),
        const SizedBox(height: 12),
        Row(children: [
          _datoCarrera('${f.v}', 'Victorias'),
          _datoCarrera('${f.d}', 'Derrotas'),
          _datoCarrera('${f.e}', 'Empates'),
          _datoCarrera('${f.antes}', _antesDelFinal(d)),
          _datoCarrera('$oros', 'Títulos'),
        ]),
        for (final t in f.titulos.reversed.take(4))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(children: [
              Icon(Icons.workspace_premium, size: 18, color: switch (t.puesto) { 2 => AppColors.silver, 3 => const Color(0xFFC98B5A), _ => AppColors.gold }),
              const SizedBox(width: 6),
              Expanded(child: Tx(tituloEnUnaLinea(t), style: AppTheme.body(size: 13))),
            ]),
          ),
        const SizedBox(height: 12),
        GhostButton(
          key: const Key('entradaVitrina'),
          label: 'La vitrina',
          icon: Icons.workspace_premium,
          height: 40,
          color: AppColors.gold,
          onPressed: () => Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => VitrinaScreen(manager: m, de: m.idDe(m.currentFighter)))),
        ),
      ]),
    );
  }

  /// Cómo viene el rival en su deporte.
  Widget _rachaDe(Atleta a) => Tx(a.racha == 0 ? '—' : a.racha > 0 ? '${a.racha} V' : '${-a.racha} D',
      maxLines: 1, style: AppTheme.stat(size: 19, color: a.racha == 0 ? AppColors.muted : a.racha > 0 ? AppColors.success : AppColors.danger));

  /// El estudio del rival en tu deporte: cómo gana, cómo viene y vuestros cruces.
  Widget _estudioDelAtleta(Atleta a) {
    final m = widget.manager;
    final Deporte d = a.deporte;
    final int antes = min(a.antes, a.v), ptsV = a.v - antes;
    final int pct = a.v == 0 ? 0 : (antes * 100 / a.v).round();
    final yo = m.fichaDe(d);
    final cruces = [for (final c in yo.combates.reversed) if (c.rivalId == a.id) c];
    final int mias = yo.v + yo.d + yo.e, suyas = a.v + a.d + a.e;
    final double dif = a.nivel - m.nivelEn(d);
    Widget linea(IconData i, String t) => Padding(
          padding: const EdgeInsets.only(top: 9),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(i, size: 17, color: AppColors.gold),
            const SizedBox(width: 9),
            Expanded(child: Tx(t, style: AppTheme.body(size: 13, height: 1.35))),
          ]),
        );
    return OctaCard(
      key: const Key('estudioDelAtleta'),
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 13),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Tx('CÓMO GANA', style: AppTheme.label(size: 9.5)),
        const SizedBox(height: 8),
        if (a.v == 0)
          Tx('Aún no ha ganado a nadie.', style: AppTheme.body(size: 12.5, color: AppColors.muted))
        else ...[
          SizedBox(
            height: 10,
            child: Row(children: [
              if (antes > 0) Expanded(flex: antes, child: Container(color: AppColors.danger)),
              if (antes > 0 && ptsV > 0) const SizedBox(width: 2),
              if (ptsV > 0) Expanded(flex: ptsV, child: Container(color: AppColors.silver)),
            ]),
          ),
          const SizedBox(height: 7),
          Wrap(spacing: 14, runSpacing: 4, children: [
            Tx('${traducir(_antesDelFinal(d))} $antes', style: AppTheme.body(size: 12, color: AppColors.danger)),
            Tx('${traducir('A los puntos')} $ptsV', style: AppTheme.body(size: 12, color: AppColors.silver)),
          ]),
        ],
        const SizedBox(height: 4),
        linea(
            Icons.bolt,
            pct >= 60
                ? 'Si te descuidas, no llegas al final: acaba lo que empieza.'
                : pct >= 30
                    ? 'Sabe acabar, y también sabe esperar.'
                    : 'Suma y administra. Si vas por detrás, tendrás que ir a buscarle.'),
        linea(
            Icons.trending_up,
            a.racha >= 3
                ? 'Lleva ${a.racha} ganadas seguidas.'
                : a.racha <= -3
                    ? 'Lleva ${-a.racha} perdidas seguidas. Se juega el sitio.'
                    : a.racha > 0
                        ? 'Viene de ganar.'
                        : a.racha < 0
                            ? 'Viene de perder.'
                            : 'No se sabe cómo llega.'),
        linea(
            Icons.hourglass_bottom,
            suyas > mias * 2 + 5
                ? 'Ha competido mucho más que tú: $suyas veces. No se va a poner nervioso.'
                : mias > suyas * 2 + 5
                    ? 'Tú has competido mucho más que él. Hazle ir rápido.'
                    : 'De noches así, los dos sabéis parecido.'),
        linea(
            Icons.balance,
            dif > 8
                ? 'Sobre el papel, es mejor que tú.'
                : dif < -8
                    ? 'Sobre el papel, eres mejor que él.'
                    : 'Sobre el papel, una moneda al aire.'),
        if (a.enLaJaula) linea(Icons.sports_mma, 'Viene de la jaula: no se asusta de nada.'),
        for (final c in cruces.take(3))
          linea(Icons.history, c.salio == Salio.gana ? 'Ya le ganaste, en ${c.cuando % 12 + 1}/${c.cuando ~/ 12}.' : c.salio == Salio.pierde ? 'Ya te ganó, en ${c.cuando % 12 + 1}/${c.cuando ~/ 12}.' : 'Ya empatasteis, en ${c.cuando % 12 + 1}/${c.cuando ~/ 12}.'),
      ]),
    );
  }

  /// Cómo se llama ahí ganar antes de que se acabe el tiempo.
  String _antesDelFinal(Deporte d) => switch (d) {
        Deporte.judo => 'Ippon',
        Deporte.sambo || Deporte.combatSambo => 'Totales',
        Deporte.jiujitsu || Deporte.sinGi || Deporte.soloSumision || Deporte.combateDeSuelo => 'Sumisión',
        _ => disciplina(d).ring != null ? 'KO' : 'Técnica',
      };

  Widget _historialDeTuDeporte(Deporte d) {
    final l = widget.manager.fichaDe(d).combates.reversed.toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AppTheme.sectionHeader('Historial'),
      OctaCard(
        key: const Key('historialDeTuDeporte'),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: l.isEmpty
            ? const EmptyNote(icono: Icons.history_edu, texto: 'Todavía no has competido.')
            : Column(children: [
                for (final (i, c) in l.take(30).indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  _filaCombate(c),
                ],
                if (l.length > 30)
                  FilaLinea(titulo: 'Todo lo peleado', icono: Icons.timeline, onTap: () => _abrirDeportes(pagina: PaginaDeDeportes.todo)),
              ]),
      ),
    ]);
  }

  Widget _filaCombate(CombateDeporte c) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(children: [
          ResultMark(_comoRegistro(c).result, size: 30),
          const SizedBox(width: 11),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(
                  child: Text(c.rival,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 13.5, color: AppColors.text, weight: FontWeight.w700)),
                ),
                if (c.titulo) ...[
                  const SizedBox(width: 5),
                  const Icon(Icons.emoji_events, color: AppColors.gold, size: 15),
                ],
              ]),
              Tx([if (orgDeDeporte(c.org) case final o?) o.nombre, '${c.cuando % 12 + 1}/${c.cuando ~/ 12}'].join('  ·  '),
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 11, color: AppColors.muted)),
            ]),
          ),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 130),
              child: Tx(c.como, textAlign: TextAlign.right, style: AppTheme.body(size: 11.5, color: AppColors.silver, weight: FontWeight.w500)),
            ),
            if (c.ronda.isNotEmpty || c.asalto > 0)
              Tx(c.ronda.isNotEmpty ? c.ronda : 'Asalto ${c.asalto}', style: AppTheme.body(size: 10.5, color: AppColors.muted)),
          ]),
        ]),
      );

  /// Lo hecho en la jaula por quien ya no vive de ella: plegado, pero ahí.
  Widget _loDeLaJaula(Fighter f) => SeccionPlegable(
        key: const Key('loDeLaJaula'),
        id: 'loDeLaJaula',
        titulo: 'En la jaula',
        icono: Icons.sports_mma,
        resumen: '${f.wins}-${f.losses}-${f.draws}',
        children: [_tarjetaLegado(f), _historial(f), _estadisticasCarrera(f)],
      );

  // ── GIMNASIO ──────────────────────────────────────────────────────────────

  Widget _loQueCuentaEnTuDeporte(Deporte d) {
    final m = widget.manager;
    final x = disciplina(d);
    final FichaDeporte f = m.fichaDe(d);
    final c = x.cuenta.entries.where((e) => kSubSkillNames.containsKey(e.key)).toList()..sort((a, b) => b.value.compareTo(a.value));
    return PanelCard(
      key: const Key('loQueCuentaEnTuDeporte'),
      etiqueta: x.nombre,
      icono: iconoDeDeporte(d),
      acento: AppColors.gold,
      children: [
        Tx(m.comoSeTeVe(d), style: AppTheme.display(size: 17)),
        const SizedBox(height: 4),
        Tx('Lo que más cuenta aquí: ${[for (final e in c.take(3)) traducir(nombreDeHabilidadEn(e.key, widget.manager.deportePrincipal)).toLowerCase()].join(', ')}. Va marcado abajo.',
            style: AppTheme.body(size: 12.5, color: AppColors.silver)),
        const SizedBox(height: 10),
        SelectorDeOpcion<int>(
          key: const Key('maestroDeTuDeporte'),
          etiqueta: 'Quién te enseña',
          icono: Icons.school,
          valor: f.maestro,
          opciones: const [0, 1, 2],
          titulo: (i) => kMaestros[i],
          detalle: (i) => i == 0 ? 'Gratis' : '${enDolares(kPrecioDelMaestro[i] * max(1, f.dedicas))} al mes',
          alElegir: (i) {
            _recarga(() => m.elegirMaestro(d, i));
            _autoSave();
          },
        ),
      ],
    );
  }

  /// Lo que entrenas, con lo de tu deporte delante.
  Iterable<MapEntry<String, List<String>>> _categoriasDeHabilidad() {
    final Deporte? d = _miDeporte;
    if (d == null) return kSubSkillsByCategory.entries;
    final c = disciplina(d).cuenta;
    double peso(MapEntry<String, List<String>> e) => e.value.fold(0.0, (t, k) => t + (c[k] ?? 0));
    // Lo que no es de tu deporte no sale (salvo lo que ya tengas marcado, para
    // poder desmarcarlo).
    bool sale(String k) => widget.manager.seEntrena(k) || _selectedSubSkills.contains(k) || _campTrainSubSkills.contains(k);
    final l = kSubSkillsByCategory.entries.toList()..sort((a, b) => peso(b).compareTo(peso(a)));
    return [
      for (final e in l)
        if (e.value.any(sale)) MapEntry(e.key, [for (final k in e.value) if (sale(k)) k]),
    ];
  }

  // ── RANKING ───────────────────────────────────────────────────────────────

  Widget _chipDeRanking(String texto, bool elegida, Key clave, VoidCallback alTocar) => Padding(
        padding: const EdgeInsets.only(right: 6),
        child: ChipCinta(texto, key: clave, elegida: elegida, onTap: alTocar),
      );

  Widget _rankingDeTuDeporte(Deporte d) {
    final m = widget.manager;
    m.abrirLosDeportes();
    final x = disciplina(d);
    final f = m.currentFighter;
    final int yo = m.idDe(f), cat = x.categoriaPara(f.weightClass);
    final FichaDeporte ficha = m.fichaDe(d);
    final orgs = [
      for (final n in NivelDeOrg.values.reversed)
        for (final o in orgsDe(d))
          if (o.nivel == n && m.mundoDeDeportes.ranking(o.clave, cat).isNotEmpty) o,
    ];
    final OrgDeporte o = orgs.where((o) => o.clave == _orgDelRanking).firstOrNull ?? orgs.where((o) => o.clave == ficha.contrato?.org).firstOrNull ?? orgs.first;
    final t = m.mundoDeDeportes.trono(o.clave, cat);
    final gente = [for (final a in m.mundoDeDeportes.ranking(o.clave, cat)) if (a.id != t?.id) a];
    // Tú, donde te tocaría por lo que llevas ganado.
    final int? puesto = m.tuPuestoEn(d);
    final int miSitio = t?.id == yo || ficha.total == 0 ? -1 : gente.where((a) => a.id != yo && a.puntos > ficha.puntos).length;
    final Color tinta = AppTheme.skin.ink;
    Widget fila(int n, String nombre, String detalle, String record, {bool mia = false, VoidCallback? alTocar}) => Pressable(
          key: mia ? _miFila : null,
          scale: 0.99,
          onTap: alTocar,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border, width: 0.5))),
            child: Row(children: [
              SizedBox(width: 38, child: Text('#$n', style: AppTheme.stat(size: 15, color: mia ? tinta : AppColors.muted))),
              _Iniciales(nombre, color: mia ? tinta : AppColors.silver),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(nombre, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 13.5, color: mia ? tinta : AppColors.text, weight: FontWeight.w700)),
                  Tx(detalle, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 11, color: AppColors.muted)),
                ]),
              ),
              Text(record, style: AppTheme.stat(size: 14, color: AppColors.silver)),
            ]),
          ),
        );
    int n = 0;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TutorialAncla(
        AnclaTutorial.ligas,
        child: SizedBox(
          height: 48,
          child: ListView(scrollDirection: Axis.horizontal, cacheExtent: 4000, padding: const EdgeInsets.fromLTRB(12, 8, 12, 4), children: [
            for (final y in orgs) _chipDeRanking(y.nombre, y == o, Key('chipOrg-${y.clave}'), () => _recarga(() => _orgDelRanking = y.clave)),
            _chipDeRanking('MMA', false, const Key('rankingDeLaJaula'), () => _recarga(() => _rankingDeMma = true)),
          ]),
        ),
      ),
      Expanded(
        child: ListView(
          key: ValueKey('ranking-${o.clave}'),
          controller: _desliza[3],
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
          children: [
            Tx(o.nombre.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 22)),
            const SizedBox(height: 2),
            Tx('${traducir(x.nombre)}  ·  ${x.nombreDeCategoria(cat)}  ·  ${traducir(o.escalon)}',
                maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 12, color: AppColors.muted)),
            if (puesto != null) ...[
              const SizedBox(height: 4),
              Tx('Entre todos los de tu categoría, el $puesto.', style: AppTheme.body(size: 12.5, color: AppColors.gold)),
            ],
            const SizedBox(height: AppSpace.md),
            TutorialAncla(
              AnclaTutorial.ranking,
              margen: kMargenDeTarjeta,
              child: t == null
                  ? const OctaCard(child: EmptyNote(icono: Icons.emoji_events_outlined, texto: 'Vacante. Alguien se lo va a pelear.'))
                  : OctaCard(
                      cut: AppCut.hero,
                      padding: const EdgeInsets.all(14),
                      border: AppColors.gold.withValues(alpha: 0.55),
                      child: Row(children: [
                        const Icon(Icons.emoji_events, color: AppColors.gold, size: 36),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Tx(!o.porVeladas ? 'Último oro' : 'Campeón', style: AppTheme.body(size: 11.5, color: AppColors.gold, weight: FontWeight.w700)),
                            Text(m.nombreDeId(t.id).toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 22)),
                            const SizedBox(height: 2),
                            Tx('${!o.porVeladas ? '' : '${traducir(t.defensas == 1 ? '1 defensa' : '${t.defensas} defensas')}  ·  '}${traducir('Desde ${t.desde % 12 + 1}/${t.desde ~/ 12}')}',
                                maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 12, color: AppColors.silver)),
                          ]),
                        ),
                        if (t.id == yo) const TagChip('TÚ', color: AppColors.gold, relleno: true),
                      ]),
                    ),
            ),
            OctaCard(
              key: const Key('listaDeTuDeporte'),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              child: Column(children: [
                for (final (i, a) in gente.where((a) => a.id != yo).indexed) ...[
                  if (i == miSitio) fila(++n, f.name, '${m.paisDelJugador}  ·  ${f.age} años', ficha.record, mia: true),
                  fila(++n, a.nombre, '${a.pais}  ·  ${a.edad(m.year)} años', a.record),
                ],
                if (miSitio >= 0 && miSitio >= gente.where((a) => a.id != yo).length) fila(++n, f.name, '${m.paisDelJugador}  ·  ${f.age} años', ficha.record, mia: true),
              ]),
            ),
            CinturonesDelDeporte(
              m: m,
              d: d,
              cat: cat,
              elegida: o.clave,
              alTocar: (y) => _recarga(() => _orgDelRanking = y.clave),
            ),
            FilaLinea(
              key: const Key('todoElRanking'),
              titulo: 'Los de antes y lo que ha pasado',
              icono: Icons.history_edu,
              color: AppColors.gold,
              margin: const EdgeInsets.only(bottom: AppSpace.md),
              onTap: () => _abrirDeportes(pagina: PaginaDeDeportes.mandan),
            ),
          ],
        ),
      ),
    ]);
  }
}
