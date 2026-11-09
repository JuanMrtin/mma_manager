part of '../home_screen.dart';

/// PELEADOR: quién eres. La ficha, el historial y los atributos. Logros,
/// patrocinios, prensa y dinero se han ido al móvil.
extension _TabPeleador on _HomeScreenState {
  Widget _tabPeleador() {
    final m = widget.manager;
    final f = m.currentFighter;

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
      children: [
        _fichaPeleador(f),
        _tarjetaLegado(f),
        _evolucion(f),
        _historial(f),
        AppTheme.sectionHeader('Atributos'),
        OctaCard(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Column(children: [
            StatLine('Golpeo', f.striking),
            StatLine('Poder de KO', f.power, techo: f.maxPower),
            StatLine('Lucha', f.grappling),
            StatLine('Sumisiones', f.submissions),
            StatLine('Defensa derribo', f.takedownDefense),
            StatLine('Cardio', f.cardio, techo: f.maxCardio),
            StatLine('Barbilla', f.chin, techo: f.maxChin),
            StatLine('Fight IQ', f.fightIq),
            StatLine('Disciplina', f.discipline),
            StatLine('Carisma', f.charisma),
            StatLine('Resistencia', f.injuryProneness),
            const SizedBox(height: 6),
            Text('La marca blanca es tu techo: los golpes recibidos lo bajan para siempre.',
                style: AppTheme.body(size: 11, color: AppColors.muted)),
          ]),
        ),
        _habilidadesPasivas(f),
        AppTheme.sectionHeader('Potencial'),
        _buildScoutingCard(),
        _buildEndOfCareerBlock(),
      ],
    );
  }

  Widget _fichaPeleador(Fighter f) {
    final skin = AppTheme.skin;
    final List<String> partes = f.name.trim().split(RegExp(r'\s+'));
    final String nombre = partes.length > 1 ? partes.sublist(0, partes.length - 1).join(' ') : '';
    final liga = widget.manager.ligaDelJugador;
    return OctaCard(
      cut: AppCut.hero,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          FighterMark(f.name, color: skin.ink, size: 64),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (nombre.isNotEmpty)
                Text(nombre.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.display(size: 14, color: AppColors.silver, weight: FontWeight.w500)),
              Text(partes.last.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.display(size: 28)),
              if (f.nickname.trim().isNotEmpty)
                Text('"${f.nickname}"',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 12.5, color: AppColors.muted)),
            ]),
          ),
        ]),
        const SizedBox(height: 10),
        Wrap(spacing: 6, runSpacing: 6, children: [
          TagChip(f.rankString, color: skin.ink),
          if (liga != null) TagChip(liga.acronym),
          TagChip(nombrePeso(f.weightClass)),
          TagChip('${f.age} años'),
        ]),
        const SizedBox(height: 6),
        MmaRadarChartWidget(
          accentColor: skin.ink,
          stats: {
            'Golpeo': f.striking.toDouble(),
            'Lucha': f.grappling.toDouble(),
            'Sumisión': f.submissions.toDouble(),
            'Potencia': f.power.toDouble(),
            'Cardio': f.cardio.toDouble(),
            'Barbilla': f.chin.toDouble(),
          },
        ),
      ]),
    );
  }

  Widget _tarjetaLegado(Fighter f) {
    return OctaCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Text(f.legacyRank.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.display(size: 20, color: AppColors.gold)),
          ),
          Text('${f.legacyScore} pts', style: AppTheme.stat(size: 16, color: AppColors.gold)),
        ]),
        const SizedBox(height: 8),
        GlowBar(value: f.legacyScore / 500, color: AppColors.gold, height: 6),
        const SizedBox(height: 10),
        Row(children: [
          _datoCarrera('${f.wins}', 'Victorias'),
          _datoCarrera('${f.losses}', 'Derrotas'),
          _datoCarrera('${f.draws}', 'Empates'),
          _datoCarrera('${f.kos}', 'KO'),
          _datoCarrera('${f.subs}', 'Sumisión'),
        ]),
        if (f.chronicInjuries.isNotEmpty) ...[
          const SizedBox(height: 12),
          for (final ci in f.chronicInjuries)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(children: [
                const Icon(Icons.healing, color: AppColors.danger, size: 13),
                const SizedBox(width: 6),
                Expanded(child: Text(ci.displayName, style: AppTheme.body(size: 12, color: AppColors.danger))),
              ]),
            ),
          Text('${t('chronicCost')}${(f.chronicBurden * 5).clamp(0, 45)}${t('chronicCostTail')}',
              style: AppTheme.body(size: 11, color: AppColors.muted)),
        ],
      ]),
    );
  }

  Widget _datoCarrera(String valor, String etiqueta) {
    return Expanded(
      child: Column(children: [
        Text(valor, style: AppTheme.stat(size: 18)),
        const SizedBox(height: 2),
        Text(etiqueta.toUpperCase(),
            maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.label(size: 8.5)),
      ]),
    );
  }

  /// El nivel pelea a pelea. Hacen falta tres peleas con el dato guardado.
  Widget _evolucion(Fighter f) {
    final List<FightRecord> peleas = f.history.reversed.where((r) => r.media > 0).toList();
    if (peleas.length < 3) return const SizedBox.shrink();

    Color punto(FightRecord r) => switch (r.result) {
          'W' => AppColors.success,
          'L' => AppColors.danger,
          _ => AppColors.muted,
        };

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AppTheme.sectionHeader('Evolución'),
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
      const SizedBox(height: AppSpace.md),
    ]);
  }

  Widget _historial(Fighter f) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AppTheme.sectionHeader('Historial'),
      OctaCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: f.history.isEmpty
            ? EmptyNote(icono: Icons.history_edu, texto: t('noFights'))
            : Column(children: [
                for (int i = 0; i < f.history.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  _filaPelea(f.history[i]),
                ],
              ]),
      ),
    ]);
  }

  Widget _filaPelea(FightRecord r) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(children: [
        ResultMark(r.result, size: 30),
        const SizedBox(width: 11),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(
                child: Text(r.opponentName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 13.5, color: AppColors.text, weight: FontWeight.w700)),
              ),
              if (r.porTitulo) ...[
                const SizedBox(width: 5),
                const Icon(Icons.emoji_events, color: AppColors.gold, size: 15, semanticLabel: 'Por el título'),
              ],
            ]),
            Text(r.ano > 0 ? '${r.leagueName}  ·  ${r.mes}/${r.ano}' : r.leagueName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 11, color: AppColors.muted)),
          ]),
        ),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 170),
            child: Text(_nombreMetodo(r),
                textAlign: TextAlign.right,
                style: AppTheme.body(size: 11.5, color: AppColors.silver, weight: FontWeight.w500)),
          ),
          Text(r.bono.isNotEmpty ? r.bono : 'Asalto ${r.round}',
              style: AppTheme.body(size: 10.5, color: r.bono.isNotEmpty ? AppColors.gold : AppColors.muted)),
        ]),
      ]),
    );
  }

  String _nombreMetodo(FightRecord r) {
    if (r.detalle.isNotEmpty) return r.detalle;
    if (r.result == 'NC') return 'Sin resultado';
    if (r.result == 'D') return 'Empate';
    final String m = r.method.toUpperCase();
    if (m == 'DQ') return 'Descalificación';
    if (m.contains('CORTES')) return 'TKO por cortes';
    if (m.contains('TOALLA')) return 'TKO por toalla';
    if (m == 'DEC') return 'Decisión';
    if (m.contains('SUB')) return 'Sumisión';
    return r.method;
  }

  Widget _habilidadesPasivas(Fighter f) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AppTheme.sectionHeader(
        'Habilidades pasivas',
        trailing: f.perkPoints > 0
            ? TagChip('${f.perkPoints} PT', color: AppColors.gold, icono: Icons.star)
            : null,
      ),
      for (final perk in Perk.values) _filaPerk(f, perk),
    ]);
  }

  Widget _filaPerk(Fighter f, Perk perk) {
    final bool tiene = f.hasPerk(perk);
    final bool alcanza = f.perkPoints >= perk.cost;
    final Color c = tiene ? AppColors.gold : (alcanza ? AppColors.chalk : AppColors.muted);
    return OctaCard(
      padding: const EdgeInsets.all(11),
      margin: const EdgeInsets.only(bottom: 8),
      border: tiene ? AppColors.gold.withValues(alpha: 0.4) : null,
      onTap: !tiene && alcanza
          ? () {
              sfx(Sfx.levelUp);
              Haptics.exito();
              _recarga(() => f.unlockPerk(perk));
            }
          : null,
      child: Row(children: [
        Icon(tiene ? Icons.bolt : (alcanza ? Icons.lock_open : Icons.lock), color: c, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(perk.displayName, style: AppTheme.body(size: 13, color: c, weight: FontWeight.w700)),
            Text(perk.description, style: AppTheme.body(size: 11, color: AppColors.muted)),
          ]),
        ),
        if (!tiene) ...[
          const SizedBox(width: 8),
          TagChip('${perk.cost} PT', color: alcanza ? AppColors.chalk : AppColors.muted),
        ],
      ]),
    );
  }
}
