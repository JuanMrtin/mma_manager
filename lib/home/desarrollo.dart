part of '../home_screen.dart';

/// Las páginas del centro de desarrollo.
enum _PaginaDesarrollo { atributos, cuerpo, evolucion, potencial }

/// El centro de desarrollo: todo lo de tu peleador en un sitio. Cómo es, su
/// cuerpo y su cabeza, el peso y la dieta, cómo ha cambiado y hasta dónde
/// puede llegar. Los atributos, las habilidades, la evolución, el informe del
/// techo y el reloj de la retirada viven aquí, no en la ficha.
/// Se repinta con [_revision], como el centro de prepelea.
extension _Desarrollo on _HomeScreenState {
  Future<void> _abrirDesarrollo({_PaginaDesarrollo pagina = _PaginaDesarrollo.atributos}) {
    widget.manager.hasEstadoEn('desarrollo');
    final ValueNotifier<_PaginaDesarrollo> elegida = ValueNotifier(pagina);
    return Navigator.of(context)
        .push(MaterialPageRoute<void>(
          builder: (ctx) => Scaffold(
            backgroundColor: AppColors.bg,
            body: SafeArea(
              child: ValueListenableBuilder<int>(
                valueListenable: _revision,
                builder: (_, _, _) => ValueListenableBuilder<_PaginaDesarrollo>(
                  valueListenable: elegida,
                  builder: (_, p, _) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 4, 12, 6),
                      child: Row(children: [
                        IconButton(
                          key: const Key('cerrarDesarrollo'),
                          icon: const Icon(Icons.arrow_back, color: AppColors.text),
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                        Expanded(child: Tx('CENTRO DE DESARROLLO', style: AppTheme.display(size: 18))),
                      ]),
                    ),
                    Expanded(
                      child: CustomScrollView(
                        key: PageStorageKey<_PaginaDesarrollo>(p),
                        slivers: [
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                              child: _cabeceraDelDesarrollo(),
                            ),
                          ),
                          SliverPersistentHeader(
                            pinned: true,
                            delegate: _PestanasFijas(_pestanasDelDesarrollo(p, (n) => elegida.value = n)),
                          ),
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
                            sliver: SliverList.list(
                              children: switch (p) {
                                _PaginaDesarrollo.atributos => _paginaAtributos(),
                                _PaginaDesarrollo.cuerpo => _paginaCuerpo(),
                                _PaginaDesarrollo.evolucion => _paginaEvolucion(),
                                _PaginaDesarrollo.potencial => _paginaPotencial(),
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ))
        .whenComplete(elegida.dispose);
  }

  /// El techo natural, solo cuando ya se ha formado con peleas y trabajo: antes
  /// nadie lo sabe (CLAUDE.md, información oculta).
  int? get _techoConocido => widget.manager.techoConocido ? widget.manager.currentFighter.potentialCap : null;

  /// Arriba: la media con el techo, quién es y en qué momento está.
  Widget _cabeceraDelDesarrollo() {
    final m = widget.manager;
    final Fighter f = m.currentFighter;
    final EtapaDeCarrera etapa = m.etapaDeLaCarrera;
    final int? mes = m.cambiosEnLosUltimos(1)?['media'];
    return Container(
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.skin.primary.withValues(alpha: 0.30), AppColors.card],
          stops: const [0, 0.7],
        ),
        shape: CorteBorder(cut: AppCut.hero, side: BorderSide(color: AppColors.gold.withValues(alpha: 0.6), width: 1.2)),
      ),
      // Una foto del entreno a la derecha, fundida con la tarjeta (sin cara:
      // las caras se repetían entre peleadores).
      child: FotoEnTarjeta(
        foto: Escena.entreno,
        clave: f.name,
        ancho: 0.42,
        cut: AppCut.hero,
        child: Padding(
      padding: const EdgeInsets.fromLTRB(13, 13, 13, 13),
      child: Row(children: [
        AnilloDeMedia(media: f.mediaGeneral, techo: _techoConocido, color: AppTheme.skin.ink),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(f.name.toUpperCase(), maxLines: 2, style: AppTheme.display(size: 17)),
            const SizedBox(height: 2),
            Tx('${f.age} ${traducir('años')}  ·  ${traducir(nombreDeEtapa(etapa))}',
                maxLines: 1, style: AppTheme.body(size: 12.5, color: AppColors.silver)),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              if (mes != null && mes != 0)
                TagChip(mes > 0 ? '+$mes este mes' : '$mes este mes',
                    color: mes > 0 ? AppColors.success : AppColors.danger,
                    icono: mes > 0 ? Icons.trending_up : Icons.trending_down),
              if (_techoConocido != null)
                TagChip('Techo $_techoConocido', color: AppColors.gold, icono: Icons.flag)
              else
                TagChip(switch (m.techoEnRango) { (final int a, final int b) => 'Techo entre $a y $b', null => 'Techo por ver' },
                    color: AppColors.muted, icono: Icons.help_outline),
              if (f.perkPoints > 0 && _pasivasQueCuentan(f).isNotEmpty) TagChip('${f.perkPoints} PT', color: AppColors.gold, icono: Icons.star),
            ]),
          ]),
        ),
      ]),
      ),
      ),
    );
  }

  Widget _pestanasDelDesarrollo(_PaginaDesarrollo actual, ValueChanged<_PaginaDesarrollo> elegir) {
    Widget una(_PaginaDesarrollo p, String texto, IconData icono) {
      final bool puesta = actual == p;
      return Expanded(
        child: Semantics(
          button: true,
          selected: puesta,
          child: Pressable(
            key: Key('desarrollo_${p.name}'),
            sonido: Sfx.select,
            scale: 0.96,
            onTap: () {
              if (!puesta) elegir(p);
            },
            child: Container(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: puesta ? AppTheme.skin.ink : Colors.transparent, width: 3)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(icono, size: 18, color: puesta ? AppTheme.skin.ink : AppColors.muted),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Tx(texto,
                      maxLines: 1,
                      style: AppTheme.body(
                          size: 11.5,
                          color: puesta ? AppColors.text : AppColors.muted,
                          weight: puesta ? FontWeight.w800 : FontWeight.w600)),
                ),
              ]),
            ),
          ),
        ),
      );
    }

    return Container(
      height: _PestanasFijas.alto,
      color: AppColors.surface,
      child: Row(children: [
        una(_PaginaDesarrollo.atributos, 'Atributos', Icons.bar_chart),
        una(_PaginaDesarrollo.cuerpo, 'Cuerpo', Icons.monitor_weight),
        una(_PaginaDesarrollo.evolucion, 'Evolución', Icons.show_chart),
        una(_PaginaDesarrollo.potencial, 'Potencial', Icons.auto_awesome),
      ]),
    );
  }

  // ── CUERPO ─────────────────────────────────────────────────────────────

  /// El peso, la dieta y la vida; la cabeza, las marcas, el golpe de firma y
  /// cómo te estudian. Entrenando, el peso de tu pupilo sigue en su ficha.
  List<Widget> _paginaCuerpo() {
    final m = widget.manager;
    final Fighter f = m.currentFighter;
    return [
      // Cómo estás, arriba; luego lo que se cambia.
      _tarjetaCabeza(f),
      _tarjetaCuerpo(f),
      if (!m.entrenando) ...[const SizedBox(height: AppSpace.md), _seccionPeso(), _seccionDieta(), _seccionVida()],
      _tarjetaFirma(f),
      _tarjetaEstudio(),
    ];
  }

  // ── ATRIBUTOS ──────────────────────────────────────────────────────────

  /// Viviendo de otro deporte, lo que allí no existe no sale: ni sumisiones para
  /// un boxeador ni poder de KO para quien compite sin golpes.
  bool _cuentaElAtributo(String clave) {
    if (_miDeporte == null) return true;
    final m = widget.manager;
    bool algo(String categoria) => kSubSkillsByCategory[categoria]!.any(m.seEntrena);
    return switch (clave) {
      'striking' || 'power' || 'chin' => algo('striking'),
      'grappling' => algo('grappling'),
      'submissions' => algo('submissions'),
      'takedownDefense' => m.seEntrena(kSprawl),
      _ => true,
    };
  }

  List<Widget> _paginaAtributos() {
    final m = widget.manager;
    final Fighter f = m.currentFighter;
    final Map<String, int>? mes = m.cambiosEnLosUltimos(1);
    final Map<String, int> valores = valoresDe(f);
    final Map<String, int> techos = {'power': f.maxPower, 'cardio': f.maxCardio, 'chin': f.maxChin};
    return [
      OctaCard(
        key: const Key('atributosDesarrollo'),
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final (clave, nombre) in kAtributosDeLaFicha)
            if (_cuentaElAtributo(clave))
              FilaDeAtributo(nombre, valores[clave]!, techo: techos[clave] ?? 100, cambio: mes?[clave]),
          const SizedBox(height: 6),
          Tx(
              mes == null
                  ? 'La marca blanca es tu techo: los golpes recibidos lo bajan para siempre. Lo que cambia cada mes se verá aquí desde el mes que viene.'
                  : 'La marca blanca es tu techo: los golpes recibidos lo bajan para siempre. A la derecha, lo que ha cambiado desde que empezó el mes.',
              style: AppTheme.body(size: 11, color: AppColors.muted, height: 1.35)),
        ]),
      ),
      _habilidadesPasivas(f),
    ];
  }

  // ── EVOLUCIÓN ──────────────────────────────────────────────────────────

  List<Widget> _paginaEvolucion() {
    final m = widget.manager;
    final Fighter f = m.currentFighter;
    final List<FotoDelMes> fotos = m.fotosDelPeleador;
    // Las fotos y hoy: el último punto es cómo está ahora.
    final List<int> medias = [for (final x in fotos) x.valores['media'] ?? 0, f.mediaGeneral];
    final FotoDelMes? haceUnAno = fotoDeHace(fotos, ano: m.year, mes: m.month, meses: 12) ?? (fotos.isEmpty ? null : fotos.first);
    final List<MapEntry<String, int>> cambios = haceUnAno == null
        ? const []
        : (cambiosDesde(haceUnAno, f).entries.where((e) => e.value != 0 && e.key != 'media').toList()
          ..sort((a, b) => b.value.abs().compareTo(a.value.abs())));
    final List<FightRecord> peleas = f.history.reversed.where((r) => r.media > 0).toList();
    Color punto(FightRecord r) => switch (r.result) {
          'W' => AppColors.success,
          'L' => AppColors.danger,
          _ => AppColors.muted,
        };
    return [
      AppTheme.sectionHeader('Tu media, mes a mes'),
      if (fotos.isEmpty)
        const EmptyNote(
            icono: Icons.hourglass_empty,
            texto: 'Cada mes se apunta cómo estás. Vuelve cuando empiece el mes que viene y aquí verás la línea.')
      else
        OctaCard(
          key: const Key('mediaMesAMes'),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: GraficaEvolucion(
            valores: medias,
            puntos: [for (int i = 0; i < medias.length; i++) i == medias.length - 1 ? AppColors.gold : AppTheme.skin.ink],
            desde: '${traducir('Mes')} ${fotos.first.mes} · ${fotos.first.ano}',
            hasta: traducir('Hoy'),
            color: AppTheme.skin.ink,
          ),
        ),
      if (cambios.isNotEmpty) ...[
        AppTheme.sectionHeader(haceUnAno!.indice <= m.year * 12 + m.month - 13 ? 'Cambios en un año' : 'Cambios desde la primera foto'),
        OctaCard(
          key: const Key('cambiosDelAno'),
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          child: BarrasDeCambio(cambios.take(7).toList(), deporte: widget.manager.deportePrincipal),
        ),
      ],
      if (peleas.length >= 3) ...[
        AppTheme.sectionHeader('Tu nivel en cada pelea'),
        OctaCard(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: GraficaEvolucion(
            valores: [for (final r in peleas) r.media],
            puntos: [for (final r in peleas) punto(r)],
            desde: '${peleas.first.ano}',
            hasta: '${peleas.last.ano}',
            color: AppTheme.skin.ink,
          ),
        ),
      ],
    ];
  }

  // ── POTENCIAL ──────────────────────────────────────────────────────────

  List<Widget> _paginaPotencial() {
    final m = widget.manager;
    final Fighter f = m.currentFighter;
    final EtapaDeCarrera etapa = m.etapaDeLaCarrera;
    final int declive = f.edadDelDeclive(retraso: m.opciones.anosDeGracia);
    final int faltan = declive - f.age;
    return [
      OctaCard(
        key: const Key('curvaDeCarrera'),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Tx('TU MOMENTO', style: AppTheme.label(size: 9.5)),
            const SizedBox(width: 10),
            Expanded(child: Tx(nombreDeEtapa(etapa).toUpperCase(), textAlign: TextAlign.end, style: AppTheme.display(size: 14, color: AppTheme.skin.ink))),
          ]),
          const SizedBox(height: 8),
          CurvaDeCarrera(edad: f.age, declive: declive, color: AppTheme.skin.ink),
          const SizedBox(height: 8),
          Tx(explicacionDeEtapa(etapa), style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.35)),
          const SizedBox(height: 6),
          Row(children: [
            Icon(faltan > 0 ? Icons.hourglass_bottom : Icons.trending_down,
                size: 15, color: faltan > 0 ? AppColors.muted : AppColors.warning),
            const SizedBox(width: 8),
            Expanded(
              child: Tx(
                faltan > 0
                    ? 'Con tu resistencia, la edad empieza a pesar a los $declive: te quedan $faltan ${faltan == 1 ? 'año' : 'años'}.'
                    : 'Con tu resistencia, la edad pesa desde los $declive. El servicio médico frena el declive.',
                style: AppTheme.body(size: 11.5, color: faltan > 0 ? AppColors.muted : AppColors.warning),
              ),
            ),
          ]),
        ]),
      ),
      const SizedBox(height: AppSpace.md),
      _buildScoutingCard(),
      if (m.opciones.realismo.activo(Sistema.opiniones) && !m.isRetired) _loQueDicenDeTi(),
      ..._loQueTeCambia(),
      _buildEndOfCareerBlock(),
    ];
  }

  /// Tu entrenador, un ojeador y la prensa: hasta dónde te ve cada uno.
  Widget _loQueDicenDeTi() {
    final m = widget.manager;
    final t = m.entrenadorPrincipal;
    final List<Opinion> l = opinionesSobre(m.currentFighter,
        entrenador: t?.nombre ?? '', ensena: t?.ensena ?? 50, meses: t == null ? 0 : m.estadoDe(t.nombre).meses, ano: m.year);
    return PanelCard(
      key: const Key('loQueDicenDeTi'),
      etiqueta: 'Hasta dónde te ven',
      icono: Icons.forum_outlined,
      margin: const EdgeInsets.only(top: AppSpace.md),
      children: [
        for (final o in l)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(quienLoDice(o.de), style: AppTheme.body(size: 11.5, color: AppTheme.skin.ink, weight: FontWeight.w700)),
              const SizedBox(height: 2),
              Tx(loQueDice(o), style: AppTheme.body(size: 13, height: 1.35)),
            ]),
          ),
        const SizedBox(height: 4),
        Tx(cuantoCoinciden(l), style: AppTheme.body(size: 12, color: AppColors.muted)),
      ],
    );
  }

  /// Lo que has decidido y te está haciendo mejor o peor: el ritmo de estos
  /// meses y las veces que se movió tu techo, con su porqué. El techo se dice si
  /// subió o bajó, sin la cifra: esa la da el informe.
  List<Widget> _loQueTeCambia() {
    final m = widget.manager;
    final List<Racha> rachas = m.rachasDeHoy.toList();
    final List<CambioDeTecho> techo = m.consecuencias.techo.reversed.take(5).toList();
    final int formacion = m.consecuencias.formacion ?? 0;
    final int casa = m.ritmoDeTuCasa(null);
    if (rachas.isEmpty && techo.isEmpty && casa == 0 && formacion == 0) return const [];
    Widget fila(bool? sube, String porque, String cuando) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(sube == null ? Icons.help_outline : sube ? Icons.trending_up : Icons.trending_down,
                  size: 17, color: sube == null ? AppColors.gold : sube ? AppColors.success : AppColors.danger),
            ),
            const SizedBox(width: 9),
            Expanded(child: Tx(porque, style: AppTheme.body(size: 13))),
            const SizedBox(width: 10),
            Tx(cuando, style: AppTheme.body(size: 12, color: AppColors.silver)),
          ]),
        );
    String faltan(Racha r) => r.hasta - m.mesDeHoy == 1 ? 'Queda un mes' : 'Quedan ${r.hasta - m.mesDeHoy} meses';
    return [
      const SizedBox(height: AppSpace.md),
      OctaCard(
        key: const Key('loQueTeCambia'),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (rachas.isNotEmpty || casa != 0) ...[
            Tx(m.ritmoQueSeVe >= 1 ? 'AHORA MEJORAS MÁS DEPRISA' : 'AHORA MEJORAS MÁS DESPACIO', style: AppTheme.label(size: 9.5)),
            const SizedBox(height: 4),
            for (final r in rachas) fila(r.secreta ? null : r.porCiento > 0, r.porque, r.secreta ? 'Por ver' : faltan(r)),
            if (casa != 0) fila(casa > 0, casa > 0 ? 'Tu gimnasio pasa por su mejor momento' : 'Tu gimnasio pasa apuros', ''),
          ],
          if ((rachas.isNotEmpty || casa != 0) && (techo.isNotEmpty || formacion != 0)) const SizedBox(height: 10),
          if (techo.isNotEmpty || formacion != 0) ...[
            Tx('LO QUE HA MOVIDO TU TECHO', style: AppTheme.label(size: 9.5)),
            const SizedBox(height: 4),
            for (final t in techo) fila(t.cuanto > 0, t.porque, '${t.mes ~/ 12}'),
            if (formacion != 0) fila(formacion > 0, 'Cómo te fueron las primeras peleas', ''),
          ],
        ]),
      ),
    ];
  }

  /// La entrada al centro desde la ficha: la media, cómo va el mes y lo que
  /// pide atención (puntos de habilidad, el reloj de la retirada).
  Widget _entradaAlDesarrollo() {
    final m = widget.manager;
    final Fighter f = m.currentFighter;
    final int? mes = m.cambiosEnLosUltimos(1)?['media'];
    final bool reloj = m.isProfessional && !m.isRetired && m.retirementWarning != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: Pressable(
        key: const Key('entradaDesarrollo'),
        scale: 0.985,
        onTap: () => _abrirDesarrollo(),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
          decoration: ShapeDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.skin.primary.withValues(alpha: 0.18), AppColors.card],
              stops: const [0, 0.6],
            ),
            shape: CorteBorder(cut: AppCut.card, side: BorderSide(color: AppTheme.skin.ink.withValues(alpha: 0.5))),
          ),
          child: Row(children: [
            AnilloDeMedia(media: f.mediaGeneral, techo: _techoConocido, color: AppTheme.skin.ink, lado: 58),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx('CENTRO DE DESARROLLO', style: AppTheme.display(size: 15)),
                const SizedBox(height: 2),
                Tx(m.entrenando ? 'Atributos, cuerpo, evolución y potencial' : 'Atributos, peso, cuerpo y potencial',
                    style: AppTheme.body(size: 12, color: AppColors.muted)),
                if ((mes != null && mes != 0) || (f.perkPoints > 0 && _pasivasQueCuentan(f).isNotEmpty) || reloj) ...[
                  const SizedBox(height: 6),
                  Wrap(spacing: 6, runSpacing: 4, children: [
                    if (mes != null && mes != 0)
                      TagChip(mes > 0 ? '+$mes este mes' : '$mes este mes',
                          color: mes > 0 ? AppColors.success : AppColors.danger),
                    if (f.perkPoints > 0 && _pasivasQueCuentan(f).isNotEmpty) TagChip('${f.perkPoints} PT', color: AppColors.gold, icono: Icons.star),
                    if (reloj) const TagChip('Retirada', color: AppColors.danger, icono: Icons.timer),
                  ]),
                ],
              ]),
            ),
            const Icon(Icons.chevron_right, size: 22, color: AppColors.muted),
          ]),
        ),
      ),
    );
  }
}
