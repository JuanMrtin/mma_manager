part of '../home_screen.dart';

/// RANKING: tu división en cada promotora. El campeón sale de
/// `Manager.getChampion`, la misma fuente que usa todo el juego: aquí no se
/// deduce nada por el rango.
extension _TabRanking on _HomeScreenState {
  Widget _tabRanking() {
    final m = widget.manager;
    final f = m.currentFighter;
    _selectedRankLeague ??= m.ligaDelJugador ?? availableLeagues.last;
    final liga = _selectedRankLeague!;
    final campeon = m.getChampion(liga.acronym, f.weightClass);
    final ranking = m.getLeagueRanking(liga);

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SizedBox(
        height: 46,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          children: [
            for (final l in availableLeagues.reversed.where((l) => l.acronym != 'HDH')) _chipLiga(l, liga),
          ],
        ),
      ),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
          children: [
            Text(liga.name.toUpperCase(),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 22)),
            const SizedBox(height: 2),
            Text('${nombrePeso(f.weightClass)}  ·  ${liga.region}',
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 12, color: AppColors.muted)),
            const SizedBox(height: AppSpace.md),
            if (campeon != null)
              _tarjetaCampeon(campeon, liga, f,
                  ficha: ranking.where((x) => x.name == campeon.fighterName).firstOrNull),
            if (campeon != null)
              FilaLinea(
                titulo: 'Historia del cinturón',
                icono: Icons.history_edu,
                color: AppColors.gold,
                margin: const EdgeInsets.only(bottom: AppSpace.md),
                onTap: () => _abrirHistoriaCinturon(liga, f),
              ),
            if (ranking.isEmpty)
              OctaCard(
                child: EmptyNote(
                  icono: Icons.leaderboard,
                  texto: (liga.acronym == 'DWC' || liga.acronym == 'IMAF')
                      ? 'Esta competición no tiene ranking: se entra por invitación.'
                      : 'No hay peleadores en esta liga para tu categoría.',
                ),
              )
            else
              OctaCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                child: Column(children: [
                  // La plantilla entera: antes se cortaba en 40.
                  for (final p in ranking.where((x) => x.rank != 0)) _filaRanking(p, f, liga),
                ]),
              ),
          ],
        ),
      ),
    ]);
  }

  void _abrirHistoriaCinturon(League liga, Fighter f) {
    final List<Reinado> reinados = widget.manager.historiaDelCinturon(liga.acronym, f.weightClass);
    _abrirPagina('Historia del cinturón', [
      Text(liga.name.toUpperCase(), style: AppTheme.display(size: 22)),
      Text(nombrePeso(f.weightClass), style: AppTheme.body(size: 12.5, color: AppColors.muted)),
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
        SizedBox(width: 30, child: Text('$orden', style: AppTheme.stat(size: 16, color: AppColors.muted))),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.nombre,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 14, color: c, weight: FontWeight.w700)),
            Text('${r.desdeMes}/${r.desdeAno} a $hasta',
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ]),
        ),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${r.defensas}', style: AppTheme.stat(size: 18, color: c)),
          Text(r.defensas == 1 ? 'DEFENSA' : 'DEFENSAS', style: AppTheme.label(size: 8.5)),
        ]),
      ]),
    );
  }

  Widget _chipLiga(League l, League activa) {
    final bool sel = l == activa;
    final skin = PromoSkin.of(l.acronym);
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Pressable(
        sonido: Sfx.select,
        onTap: () => _recarga(() => _selectedRankLeague = l),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: sel ? skin.primary : AppColors.card,
            shape: CorteBorder(cut: AppCut.chip,
                side: BorderSide(color: sel ? skin.primary : AppColors.border)),
          ),
          child: Text(l.acronym,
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
            Text('Campeón', style: AppTheme.body(size: 11.5, color: AppColors.gold, weight: FontWeight.w700)),
            Text(c.fighterName.toUpperCase(),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 22)),
            const SizedBox(height: 2),
            Text('${c.defenses} ${c.defenses == 1 ? 'defensa' : 'defensas'}  ·  Desde ${c.monthWon}/${c.yearWon}',
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 12, color: AppColors.silver)),
          ]),
        ),
        if (soyYo) const TagChip('TÚ', color: AppColors.gold, relleno: true),
      ]),
    );
  }

  Widget _filaRanking(Fighter p, Fighter yo, League liga) {
    final bool soyYo = p.name == yo.name;
    return Pressable(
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
            child: Text(p.rank > 15 ? 'NR' : '#${p.rank}',
                style: AppTheme.stat(size: 15, color: soyYo ? AppTheme.skin.ink : AppColors.muted)),
          ),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(size: 13.5,
                      color: soyYo ? AppTheme.skin.ink : AppColors.text, weight: FontWeight.w700)),
              Text('${p.age} años',
                  style: AppTheme.body(size: 11, color: AppColors.muted)),
            ]),
          ),
          Text('${p.wins}-${p.losses}-${p.draws}', style: AppTheme.stat(size: 14, color: AppColors.silver)),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, color: AppColors.muted, size: 18),
        ]),
      ),
    );
  }

  /// Ficha de cualquier peleador del ranking: récord, cara a cara contigo y
  /// sus últimas peleas.
  void _abrirFichaPeleador(Fighter p, League liga) {
    final Fighter yo = widget.manager.currentFighter;
    final bool soyYo = p.name == yo.name;
    final List<FightRecord> contraTi =
        soyYo ? const [] : yo.history.where((r) => r.opponentName == p.name).toList();
    final int ganadas = contraTi.where((r) => r.result == 'W').length;
    final int perdidas = contraTi.where((r) => r.result == 'L').length;
    final String puesto = p.rank == 0 ? 'Campeón' : (p.rank <= 15 ? '#${p.rank}' : 'Sin ranking');
    Widget cifra(int n, String etiqueta, Color color) => Expanded(
          child: Column(children: [
            Text('$n', style: AppTheme.stat(size: 34, color: color)),
            Text(etiqueta, style: AppTheme.label(size: 9)),
          ]),
        );

    _abrirPagina('Ficha', [
      Text(p.name.toUpperCase(), style: AppTheme.display(size: 24)),
      if (p.nickname.isNotEmpty)
        Text('"${p.nickname}"', style: AppTheme.body(size: 12.5, color: AppColors.silver)),
      const SizedBox(height: 2),
      Text('$puesto en ${liga.acronym}  ·  ${p.age} años  ·  ${nombrePeso(p.weightClass)}',
          style: AppTheme.body(size: 12, color: AppColors.muted)),
      if (!soyYo)
        Text('Sube a la jaula con unos ${kg(pesoEnLaJaulaDe(p.name, p.power, p.weightClass))}.',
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
      Text(
          '${p.kos} por KO  ·  ${p.subs} por sumisión'
          '${p.winStreak >= 2 ? '  ·  ${p.winStreak} victorias seguidas' : ''}',
          style: AppTheme.body(size: 12, color: AppColors.silver)),
      if (contraTi.isNotEmpty) ...[
        const SizedBox(height: 6),
        Text('Contra ti: $ganadas ${ganadas == 1 ? 'victoria tuya' : 'victorias tuyas'} y '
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
    ]);
  }
}
