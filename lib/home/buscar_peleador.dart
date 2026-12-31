part of '../home_screen.dart';

/// Buscar a cualquiera del mundo y comparar a dos. Se entra desde Ranking
/// («Buscar peleador») y desde la ficha de cada uno. Solo se compara lo que
/// sabe todo el mundo: récord, físico y puesto. Ni atributos ni techos.
extension _BuscarPeleadores on _HomeScreenState {
  void _abrirBuscarPeleador({Fighter? contra}) {
    final m = widget.manager;
    final Fighter yo = m.currentFighter;
    final List<Fighter> todos = [
      if (contra == null || contra.name != yo.name) yo,
      for (final f in m.mundo)
        if (f.name != yo.name && f.name != contra?.name) f,
      for (final r in m.reserva)
        if (r.f.name != yo.name && r.f.name != contra?.name) r.f,
    ];
    // Tus últimos rivales, a mano sin escribir nada.
    final Map<String, Fighter> porNombre = {for (final f in todos) f.name: f};
    final List<Fighter> rivales = [
      for (final n in {for (final r in yo.history.take(40)) r.opponentName}.take(12))
        ?porNombre[n],
    ];
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
            title: Tx(contra == null ? 'BUSCAR PELEADOR' : 'COMPARAR CON', style: AppTheme.display(size: 18))),
        body: BuscarPeleador(
          todos: todos,
          sugeridos: rivales,
          detalle: _lineaDeBusqueda,
          alElegir: (ctx, f) {
            if (contra == null) {
              _abrirFichaPeleador(f, m.ligaDeUn(f));
            } else {
              _abrirComparador(contra, f);
            }
          },
        ),
      ),
    ));
  }

  String _lineaDeBusqueda(Fighter f) {
    final m = widget.manager;
    final League? liga = m.ligaDeUn(f);
    final String donde = m.estaRetirado(f) ? 'Retirado' : (liga?.siglas ?? 'Sin promotora');
    return '${f.wins}-${f.losses}-${f.draws}  ·  $donde  ·  ${nombrePeso(f.weightClass)}';
  }

  /// El puesto, solo si se sabe: el ranking es el de tu peso; en los demás,
  /// quién tiene el cinturón.
  String _puestoDe(Fighter f, League? liga) {
    final m = widget.manager;
    if (m.estaRetirado(f)) return 'Retirado';
    if (liga == null) return 'Sin promotora';
    if (liga.acronym == 'DWC' || liga.acronym == 'IMAF') return 'Sin ranking';
    if (f.weightClass == m.currentFighter.weightClass) m.getLeagueRanking(liga);
    if (m.getChampion(liga.acronym, f.weightClass)?.fighterName == f.name) return 'Campeón';
    if (f.weightClass != m.currentFighter.weightClass) return 'Sin ranking';
    if (f.cinturonPorUnificar == kInterino) return 'Campeón interino';
    if (f.cinturonPorUnificar.isNotEmpty) return 'Campeón de ${f.cinturonPorUnificar}';
    return f.rank >= 1 && f.rank <= 15 ? '#${f.rank}' : 'Sin ranking';
  }

  void _abrirComparador(Fighter a, Fighter b) {
    final m = widget.manager;
    final League? la = m.ligaDeUn(a), lb = m.ligaDeUn(b);
    final String yo = m.currentFighter.name;

    Widget cabecera(Fighter f, Color color) => Expanded(
          child: Column(children: [
            FighterMark(f.name, color: color, size: 56),
            const SizedBox(height: 6),
            Tx(f.name.toUpperCase(), textAlign: TextAlign.center, maxLines: 2, style: AppTheme.display(size: 16)),
            Tx('${f.wins}-${f.losses}-${f.draws}', style: AppTheme.stat(size: 20, color: color)),
          ]),
        );
    Widget fila(String etiqueta, String x, String y) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Tx(x, style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700))),
            SizedBox(
              width: 92,
              child: Tx(etiqueta, textAlign: TextAlign.center, style: AppTheme.label(size: 10, color: AppColors.muted)),
            ),
            Expanded(
              child: Tx(y,
                  textAlign: TextAlign.right,
                  style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
            ),
          ]),
        );
    Widget ultimas(Fighter f, MainAxisAlignment lado) => Expanded(
          child: Row(mainAxisAlignment: lado, children: [
            if (f.history.isEmpty) Tx('—', style: AppTheme.body(size: 13, color: AppColors.muted)),
            // De más antigua a más reciente; la historia va al revés.
            for (final r in f.history.take(5).toList().reversed)
              Padding(padding: const EdgeInsets.symmetric(horizontal: 1.5), child: ResultMark(r.result, size: 20)),
          ]),
        );
    final List<FightRecord> entreVosotros = a.name == yo
        ? a.history.where((r) => r.opponentName == b.name).toList()
        : b.name == yo
            ? b.history.where((r) => r.opponentName == a.name).toList()
            : const [];
    final int tuyas = entreVosotros.where((r) => r.result == 'W').length;
    final int suyas = entreVosotros.where((r) => r.result == 'L').length;

    _abrirPagina('Comparador', [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        cabecera(a, AppTheme.skin.ink),
        Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Text('VS', style: AppTheme.display(size: 18, color: AppColors.gold)),
        ),
        cabecera(b, AppTheme.rival),
      ]),
      const SizedBox(height: AppSpace.md),
      OctaCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(children: [
          DuelRow('Victorias', a.wins, b.wins),
          DuelRow('Por KO', a.kos, b.kos),
          DuelRow('Sumisión', a.subs, b.subs),
          DuelRow('Racha', a.winStreak, b.winStreak),
          DuelRow('Estatura', estaturaDe(a), estaturaDe(b), maximo: 210),
          DuelRow('Alcance', envergaduraDe(a), envergaduraDe(b), maximo: 220),
        ]),
      ),
      const SizedBox(height: AppSpace.sm),
      OctaCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(children: [
          fila('DERROTAS', '${a.losses}', '${b.losses}'),
          fila('EDAD', '${a.age}', '${b.age}'),
          fila('GUARDIA', guardiaDe(a), guardiaDe(b)),
          fila('PESO', nombrePeso(a.weightClass), nombrePeso(b.weightClass)),
          fila('DÓNDE', la?.siglas ?? 'Sin promotora', lb?.siglas ?? 'Sin promotora'),
          fila('PUESTO', _puestoDe(a, la), _puestoDe(b, lb)),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(children: [
              Tx('ÚLTIMAS PELEAS', style: AppTheme.label(size: 10, color: AppColors.muted)),
              const SizedBox(height: 4),
              Row(children: [
                ultimas(a, MainAxisAlignment.start),
                const SizedBox(width: 8),
                ultimas(b, MainAxisAlignment.end),
              ]),
            ]),
          ),
        ]),
      ),
      if (entreVosotros.isNotEmpty) ...[
        const SizedBox(height: AppSpace.sm),
        Tx('Entre vosotros: $tuyas ${tuyas == 1 ? 'victoria tuya' : 'victorias tuyas'} y '
            '$suyas ${suyas == 1 ? 'derrota' : 'derrotas'}',
            textAlign: TextAlign.center,
            style: AppTheme.body(size: 13, color: AppTheme.skin.ink, weight: FontWeight.w700)),
      ],
      const SizedBox(height: AppSpace.md),
      GhostButton(
        key: const Key('compararConOtro'),
        label: 'Comparar con otro',
        icon: Icons.compare_arrows,
        onPressed: () => _abrirBuscarPeleador(contra: a),
      ),
    ]);
  }
}
