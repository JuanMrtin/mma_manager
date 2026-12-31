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
                      if (_miDeporte == null) (id: 'publico', nombre: 'Público', icono: Icons.groups),
                      if (m.hitos.isNotEmpty && !m.entrenando) (id: 'historia', nombre: 'Historia', icono: Icons.auto_stories),
                    ],
                    cuerpo: (id) => ListView(
                      key: PageStorageKey<String>('carrera_lista_$id'),
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
                      children: switch (id) {
                        'publico' => [_tarjetaTiron(m.currentFighter)],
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
