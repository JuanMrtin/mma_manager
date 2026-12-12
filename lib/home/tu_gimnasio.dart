part of '../home_screen.dart';

/// Las tres páginas del centro de tu gimnasio.
enum _PaginaTuGimnasio { gente, local, tecnicos }

/// El centro de tu gimnasio propio, como el de prepelea: la cabecera arriba y
/// tres pestañas fijas. La gente (lo que atraes y quién entrena contigo, con
/// su nivel y su sparring), el local (subir de nivel e instalaciones) y los
/// técnicos. Sin gimnasio, lo que cuesta construirlo. Se repinta con
/// [_revision], como las apps del móvil.
extension _TuGimnasio on _HomeScreenState {
  Future<void> _abrirTuGimnasio({_PaginaTuGimnasio pagina = _PaginaTuGimnasio.gente}) {
    final ValueNotifier<_PaginaTuGimnasio> elegida = ValueNotifier(pagina);
    return Navigator.of(context)
        .push(MaterialPageRoute<void>(
          builder: (ctx) => Scaffold(
            backgroundColor: AppColors.bg,
            body: SafeArea(
              child: ValueListenableBuilder<int>(
                valueListenable: _revision,
                builder: (_, _, _) {
                  final PlayerGym? gym = widget.manager.playerGym;
                  if (gym == null) {
                    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      _barraDeTuGimnasio(ctx),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
                          children: [_construirTuGimnasio()],
                        ),
                      ),
                    ]);
                  }
                  return ValueListenableBuilder<_PaginaTuGimnasio>(
                    valueListenable: elegida,
                    builder: (_, p, _) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      _barraDeTuGimnasio(ctx),
                      Expanded(
                        child: CustomScrollView(
                          key: PageStorageKey<_PaginaTuGimnasio>(p),
                          slivers: [
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                                child: _cabeceraDeTuGimnasio(gym),
                              ),
                            ),
                            SliverPersistentHeader(
                              pinned: true,
                              delegate: _PestanasFijas(_pestanasDeTuGimnasio(p, (n) => elegida.value = n)),
                            ),
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
                              sliver: SliverList.list(
                                children: switch (p) {
                                  _PaginaTuGimnasio.gente => _paginaGente(gym),
                                  _PaginaTuGimnasio.local => [
                                      // Lo que da subir: nueve puntos de atractivo por nivel.
                                      if (!gym.isMaxLevel && widget.manager.entrenador == null)
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 10),
                                          child: Row(children: [
                                            const Icon(Icons.trending_up, size: 16, color: AppColors.gold),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Tx(
                                                  'Nivel ${gym.level + 1}: +9 de atractivo. Más gente, y mejor, querrá entrenar aquí.',
                                                  style: AppTheme.body(size: 12, color: AppColors.gold)),
                                            ),
                                          ]),
                                        ),
                                      ..._mejorarTuGimnasio(gym),
                                      ..._instalacionesDeTuGimnasio(gym),
                                    ],
                                  _PaginaTuGimnasio.tecnicos => _entrenadoresDeTuGimnasio(gym),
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

  Widget _barraDeTuGimnasio(BuildContext ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 12, 6),
        child: Row(children: [
          IconButton(
            key: const Key('cerrarTuGimnasio'),
            icon: const Icon(Icons.arrow_back, color: AppColors.text),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          Expanded(child: Tx('TU GIMNASIO', style: AppTheme.display(size: 18))),
        ]),
      );

  Widget _pestanasDeTuGimnasio(_PaginaTuGimnasio actual, ValueChanged<_PaginaTuGimnasio> elegir) {
    Widget una(_PaginaTuGimnasio p, String texto, IconData icono) => Expanded(
          child: ChipCinta(texto,
              key: Key('tuGimnasio_${p.name}'),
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
        una(_PaginaTuGimnasio.gente, 'Gente', Icons.groups),
        const SizedBox(width: 6),
        una(_PaginaTuGimnasio.local, 'Local', Icons.fitness_center),
        const SizedBox(width: 6),
        una(_PaginaTuGimnasio.tecnicos, 'Técnicos', Icons.sports_kabaddi),
      ]),
    );
  }

  // ── LA GENTE ───────────────────────────────────────────────────────────

  List<Widget> _paginaGente(PlayerGym gym) {
    final m = widget.manager;
    // Entrenando, quien está contigo es tu establo: se lleva desde ESTABLO.
    if (m.entrenador != null) {
      return [
        EmptyNote(
          icono: Icons.groups,
          texto: 'Tu establo entrena aquí. Quién entra y quién sale se decide en la pestaña ESTABLO.',
        ),
      ];
    }
    final List<Fighter> gente = [...m.equipo]..sort((a, b) => nivelDe(b).compareTo(nivelDe(a)));
    final Map<String, int> estrellas = {for (final p in m.sparringsDelEquipo) p.name: p.qualityLevel};
    final List<Fighter> apadrinables = m.candidatosAAhijadoAhora;
    return [
      PanelDeAtractivo(
        local: m.puntosDelLocalDeTuGimnasio!,
        tuyos: m.puntosTuyosEnElGimnasio,
        tiron: m.tironDeTuGimnasio,
        companeros: gente.length,
        tuColor: AppTheme.skin.ink,
      ),
      const SizedBox(height: 14),
      _rotuloAcademia('Entrenan contigo'),
      if (gente.isEmpty)
        const EmptyNote(icono: Icons.groups, texto: 'Aún no viene nadie. Mejora el local o haz nombre en la jaula.')
      else
        for (final f in gente)
          FilaDeCompanero(
            key: Key('companero-${f.name}'),
            nombre: f.name,
            linea: _lineaCompanero(f),
            nivel: nivelDe(f).round(),
            estrellas: estrellas[f.name] ?? 1,
            campeon: f.rank == 0,
            etiqueta: f.name == m.ahijado
                ? 'TU AHIJADO'
                : (m.esTuHijo(f.name) ? 'TU HIJO' : null),
            accion: apadrinables.contains(f)
                ? SizedBox(
                    width: 92,
                    child: GhostButton(
                      label: 'Apadrinar',
                      height: 30,
                      color: AppColors.gold,
                      onPressed: () => setState(() {
                        final String msg = m.apadrinar(f);
                        if (msg.isNotEmpty) avisar(context, msg);
                      }),
                    ),
                  )
                : null,
          ),
      const SizedBox(height: 6),
      Tx('Son tus sparrings gratis en el campamento: las estrellas dicen cuánto te hacen mejorar. '
          'Si te ofrecen pelear con uno, puedes decir que no sin castigo.',
          style: AppTheme.body(size: 11.5, color: AppColors.muted, height: 1.35)),
      if (apadrinables.isNotEmpty) ...[
        const SizedBox(height: 6),
        Tx('Puedes apadrinar a uno de los jóvenes: mejora contigo cada mes, sus victorias te suben la moral '
            'y, cuando te retires, será el primero que quiera que le entrenes.',
            style: AppTheme.body(size: 11.5, color: AppColors.gold, height: 1.35)),
      ],
      if (m.ahijado != null && m.ahijadoDelMundo != null && !gente.any((f) => f.name == m.ahijado)) ...[
        const SizedBox(height: 6),
        Tx('Tu ahijado, ${m.ahijado}, entrena en otro gimnasio, pero sigue contando contigo.',
            style: AppTheme.body(size: 11.5, color: AppColors.gold, height: 1.35)),
      ],
    ];
  }
}
