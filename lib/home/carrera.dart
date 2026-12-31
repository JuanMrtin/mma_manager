part of '../home_screen.dart';

/// Tu carrera: lo que ya has hecho, en un sitio. Las peleas con sus
/// estadísticas, tu tirón con el público y tu historia. La ficha se queda con
/// quién eres y un toque lleva aquí, como al centro de desarrollo.
extension _Carrera on _HomeScreenState {
  Widget _entradaALaCarrera() => FilaLinea(
        key: const Key('entradaCarrera'),
        titulo: widget.manager.entrenando ? 'Su carrera' : 'Tu carrera',
        detalle: widget.manager.entrenando
            ? (_miDeporte == null ? 'Peleas, estadísticas y público' : 'Lo que ha competido')
            : (_miDeporte == null ? 'Peleas, estadísticas, público e historia' : 'Lo que has competido y tu historia'),
        icono: Icons.timeline,
        margin: const EdgeInsets.only(bottom: AppSpace.md),
        onTap: () => _abrirCarrera(),
      );

  void _abrirCarrera({String pagina = 'peleas'}) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (ctx) => Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          child: ValueListenableBuilder<int>(
            valueListenable: _revision,
            builder: (_, _, _) {
              final m = widget.manager;
              return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 12, 6),
                  child: Row(children: [
                    IconButton(
                      key: const Key('cerrarCarrera'),
                      icon: const Icon(Icons.arrow_back, color: AppColors.text),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                    Expanded(child: Tx(m.entrenando ? 'SU CARRERA' : 'TU CARRERA', style: AppTheme.display(size: 18))),
                  ]),
                ),
                Expanded(
                  child: Pestanas(
                    clave: 'carrera',
                    inicial: pagina,
                    pestanas: [
                      (id: 'peleas', nombre: 'Peleas', icono: Icons.sports_mma),
                      (id: 'carteles', nombre: 'Carteles', icono: Icons.collections),
                      (id: 'mapas', nombre: 'Mapas', icono: Icons.map),
                      if (_miDeporte == null) (id: 'publico', nombre: 'Público', icono: Icons.groups),
                      if (m.hitos.isNotEmpty && !m.entrenando) (id: 'historia', nombre: 'Historia', icono: Icons.auto_stories),
                    ],
                    cuerpo: (id) => ListView(
                      key: PageStorageKey<String>('carrera_lista_$id'),
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
                      children: switch (id) {
                        'publico' => [_tarjetaTiron(m.currentFighter)],
                        'carteles' => _paginaDeCarteles(),
                        'mapas' => _paginaDeMapas(),
                        'historia' => _lineaDeHistoria(),
                        _ => _paginaDePeleas(),
                      },
                    ),
                  ),
                ),
              ]);
            },
          ),
        ),
      ),
    ));
  }

  List<Widget> _paginaDePeleas() {
    final m = widget.manager;
    final Fighter f = m.currentFighter;
    return [
      FilaLinea(
        key: const Key('entradaTarjeta'),
        titulo: m.entrenando ? 'Su tarjeta' : 'Tu tarjeta',
        detalle: 'Una imagen con el récord y el cinturón, para compartir',
        icono: Icons.ios_share,
        margin: const EdgeInsets.only(bottom: AppSpace.md),
        onTap: () => abrirTarjetaDePeleador(context, DatosDeTarjeta.de(m)),
      ),
      if (_miDeporte case final Deporte d?) ...[
        _historialDeTuDeporte(d),
        if (f.history.isNotEmpty) _loDeLaJaula(f),
      ] else ...[
        _historial(f),
        _estadisticasCarrera(f),
      ],
      // Los cruces desde la jaula. Quien vive de otro deporte tiene su récord
      // en su historial, y «no cuenta en el de MMA» no le dice nada.
      if (_miDeporte == null && m.victoriasBoxeo + m.derrotasBoxeo + m.empatesBoxeo > 0)
        Padding(
          padding: const EdgeInsets.only(top: AppSpace.sm),
          child: _notaEstado(Icons.sports_mma, 'Récord de boxeo: ${m.recordBoxeo}. No cuenta en el de MMA.'),
        ),
      if (_miDeporte == null && m.victoriasKick + m.derrotasKick + m.empatesKick > 0)
        Padding(
          padding: const EdgeInsets.only(top: AppSpace.sm),
          child: _notaEstado(Icons.sports_martial_arts, 'Récord de kickboxing: ${m.recordKick}. No cuenta en el de MMA.'),
        ),
    ];
  }

  /// Todo lo que has peleado, lo último primero: en la jaula y en cada deporte.
  List<FightRecord> _todoLoPeleado() {
    final m = widget.manager;
    final List<FightRecord> todo = [
      ...m.currentFighter.history,
      for (final ficha in m.losDeportes.tocados(m.idDe(m.currentFighter)))
        for (final c in ficha.combates.reversed)
          _comoRegistro(c)
            ..ano = c.cuando ~/ 12
            ..mes = c.cuando % 12 + 1
            ..porTitulo = c.titulo
            ..evento = c.ronda
            ..lugar = c.donde,
    ];
    // Por fecha; lo del mismo mes y lo que no la tiene, como estaba.
    final List<int> orden = [for (int i = 0; i < todo.length; i++) i]
      ..sort((a, b) {
        final int x = todo[b].ano * 12 + todo[b].mes, y = todo[a].ano * 12 + todo[a].mes;
        return x != y ? x - y : a - b;
      });
    return [for (final i in orden) todo[i]];
  }

  /// Un cartel por cada pelea, de dos en dos. Cada fila es un hijo de la lista:
  /// solo se maquetan las que se ven.
  List<Widget> _paginaDeCarteles() {
    final List<FightRecord> todo = _todoLoPeleado();
    if (todo.isEmpty) {
      return [
        EmptyNote(
            icono: Icons.collections,
            texto: widget.manager.entrenando ? 'Su primer cartel llega con su primera pelea.' : 'Tu primer cartel llega con tu primera pelea.')
      ];
    }
    Widget cartel(FightRecord r) => CartelDeRecuerdo(
          r,
          donde: ligaPorNombre(r.leagueName)?.siglas ?? r.leagueName,
          onTap: r.stats == null ? null : () => _verEstadisticas(r, r.stats!),
        );
    return [
      for (int i = 0; i < todo.length; i += 2)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.sm),
          child: IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: cartel(todo[i])),
              const SizedBox(width: AppSpace.sm),
              Expanded(child: i + 1 < todo.length ? cartel(todo[i + 1]) : const SizedBox.shrink()),
            ]),
          ),
        ),
    ];
  }

  /// Dónde has peleado, y dónde pegas y te pegan.
  List<Widget> _paginaDeMapas() {
    final List<FightRecord> todo = _todoLoPeleado();
    final List<CiudadPeleada> ciudades = ciudadesPeleadas(todo);
    final golpes = golpesPorZona(widget.manager.currentFighter.history);
    final bool su = widget.manager.entrenando;
    return [
      AppTheme.sectionHeader(su ? 'Dónde ha peleado' : 'Dónde has peleado'),
      if (ciudades.isEmpty)
        const EmptyNote(icono: Icons.public, texto: 'Aún no hay ciudades: llegan con las veladas con nombre.')
      else ...[
        OctaCard(
          key: const Key('mapaDelMundo'),
          padding: const EdgeInsets.all(8),
          child: MapaDelMundo(ciudades),
        ),
        const SizedBox(height: AppSpace.sm),
        OctaCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Column(children: [
            for (final c in ciudades.take(12))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  Expanded(child: Tx(c.donde, style: AppTheme.body(size: 13, color: AppColors.text))),
                  const SizedBox(width: 8),
                  Text('${c.ganadas}-${c.perdidas}${c.otras > 0 ? '-${c.otras}' : ''}',
                      style: AppTheme.stat(size: 14, color: c.ganadas >= c.perdidas ? AppColors.gold : AppColors.silver)),
                ]),
              ),
            if (ciudades.length > 12)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Tx('Y ${ciudades.length - 12} ciudades más.', style: AppTheme.body(size: 12, color: AppColors.muted)),
              ),
          ]),
        ),
      ],
      const SizedBox(height: AppSpace.md),
      AppTheme.sectionHeader(su ? 'Dónde pega y le pegan' : 'Dónde pegas y te pegan'),
      if (golpes.peleas == 0)
        const EmptyNote(icono: Icons.accessibility_new, texto: 'Se cuentan en las peleas de jaula a partir de ahora.')
      else
        OctaCard(
          key: const Key('mapaDeGolpes'),
          child: Column(children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: SiluetaDeGolpes(titulo: su ? 'LOS QUE DIO' : 'LOS QUE DISTE', zonas: golpes.dados, color: AppTheme.skin.ink)),
              const SizedBox(width: 8),
              Expanded(child: SiluetaDeGolpes(titulo: su ? 'LOS QUE RECIBIÓ' : 'LOS QUE RECIBISTE', zonas: golpes.recibidos, color: AppTheme.rival)),
            ]),
            const SizedBox(height: 6),
            Tx('En ${golpes.peleas} ${golpes.peleas == 1 ? 'pelea contada' : 'peleas contadas'}.',
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ]),
        ),
    ];
  }

  /// Tu historia, entera y por años.
  List<Widget> _lineaDeHistoria() {
    final Map<int, List<Hito>> porAno = hitosPorAno(widget.manager.hitos);
    final List<int> anos = porAno.keys.toList()..sort((a, b) => b.compareTo(a));
    return [
      for (final a in anos) ...[
        Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 8),
          child: Tx('$a', style: AppTheme.display(size: 22, color: AppTheme.skin.ink)),
        ),
        for (int i = 0; i < porAno[a]!.length; i++)
          _filaHito(porAno[a]!.reversed.toList()[i], ultimo: i == porAno[a]!.length - 1),
      ],
    ];
  }
}
