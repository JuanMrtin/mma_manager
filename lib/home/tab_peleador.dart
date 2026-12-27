part of '../home_screen.dart';

/// PELEADOR: quién eres. La ficha, el historial y los atributos. Logros,
/// patrocinios, prensa y dinero se han ido al móvil.
extension _TabPeleador on _HomeScreenState {
  Widget _tabPeleador() {
    final m = widget.manager;
    final f = m.currentFighter;

    return ListView(
      controller: _desliza[1],
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
      cacheExtent: Tutorial.instancia.activo ? 6000 : null,
      children: [
        TutorialAncla(AnclaTutorial.ficha, margen: kMargenDeTarjeta, child: _fichaPeleador(f)),
        if (m.entrenador != null) _tarjetaEntrenador(m.entrenador!),
        // Entrenando, el peso y la dieta de tu pupilo van en su ficha.
        if (m.entrenando) ...[
          TutorialAncla(AnclaTutorial.peso, margen: kMargenDeTarjeta, child: _seccionPeso()),
          _seccionDieta(),
        ],
        _tarjetaCabeza(f),
        _tarjetaCuerpo(f),
        _tarjetaFirma(f),
        _tarjetaEstudio(),
        _tarjetaNemesis(),
        if (_miDeporte case final Deporte d?) _numerosDeTuDeporte(d) else ...[_tarjetaLegado(f), _tarjetaTiron(f)],
        if (widget.manager.hitos.isNotEmpty && !widget.manager.entrenando) _tarjetaHistoria(),
        if (!widget.manager.entrenando && widget.manager.compiteDeVerdad) _tarjetaVida(),
        if (_miDeporte case final Deporte d?) ...[
          _historialDeTuDeporte(d),
          if (f.history.isNotEmpty) _loDeLaJaula(f),
        ] else ...[
          _historial(f),
          _estadisticasCarrera(f),
        ],
        if (m.modoDeDeportes != Modo.apagado && (m.isProfessional || m.viveDeOtroDeporte))
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.sm),
            child: FilaLinea(
              key: const Key('entradaDeportes'),
              titulo: _miDeporte == null ? 'Otros deportes' : 'Cambiar de deporte o ir a la jaula',
              detalle: m.deportesTocados.isEmpty
                  ? 'Boxeo, judo, lucha, jiu-jitsu… Fuera de la jaula también se pelea.'
                  : [for (final x in m.deportesTocados.take(3)) '${traducir(disciplina(x.deporte).nombre)} ${x.record}'].join('  ·  '),
              icono: Icons.sports_martial_arts,
              onTap: _abrirDeportes,
            ),
          ),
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
        // Atributos, habilidades, evolución, informe y retirada: en el centro
        // de desarrollo (home/desarrollo.dart).
        TutorialAncla(AnclaTutorial.atributos, child: _entradaAlDesarrollo()),
      ],
    );
  }

  /// Tú, como entrenador de este peleador: especialidad, confianza y legado.
  Widget _tarjetaEntrenador(CarreraDeEntrenador e) {
    final Color c = e.confianza >= 60
        ? AppColors.success
        : (e.confianza >= 30 ? AppColors.warning : AppColors.danger);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: OctaCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        border: AppColors.gold.withValues(alpha: 0.4),
        foto: Escena.entreno,
        fotoClave: e.nivel,
        fotoAncho: 0.45,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const Icon(Icons.sports, size: 18, color: AppColors.gold),
            const SizedBox(width: 8),
            Expanded(
              child: Tx('Le entrenas tú: ${e.nombre}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(size: 13, color: AppColors.gold, weight: FontWeight.w700)),
            ),
          ]),
          const SizedBox(height: 4),
          Tx(
            '${e.rango}, nivel ${e.nivel}  ·  especialidad: ${e.especialidad.toLowerCase()}  ·  '
            '${e.victorias}-${e.derrotas} en peleas dirigidas'
            '${e.campeones.isEmpty ? '' : '  ·  ${e.campeones.length} campeón${e.campeones.length == 1 ? '' : 'es'}'}',
            style: AppTheme.body(size: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 4),
          Tx('Carácter: ${caracterDe(widget.manager.currentFighter).toLowerCase()}. '
              '${explicacionDelCaracter(caracterDe(widget.manager.currentFighter))}',
              style: AppTheme.body(size: 11.5, color: AppColors.text)),
          const SizedBox(height: 4),
          Builder(builder: (_) {
            final t = widget.manager.techoDe(widget.manager.currentFighter);
            return Tx(
                t.exacto
                    ? 'Su techo: ${t.texto}. Ya sabes hasta dónde puede llegar.'
                    : 'Su techo, a ojo: entre ${t.min} y ${t.max}. Cada mes con él lo afinas.',
                style: AppTheme.body(size: 11.5, color: AppColors.gold));
          }),
          const SizedBox(height: 8),
          Row(children: [
            Tx('Confianza', style: AppTheme.label(size: 10)),
            const SizedBox(width: 10),
            Expanded(
              child: GlowBar(value: e.confianza / 100, color: c, height: 6),
            ),
            const SizedBox(width: 10),
            Tx('${e.confianza}', style: AppTheme.stat(size: 14, color: c)),
          ]),
          const SizedBox(height: 4),
          Tx(
            e.confianza < 30
                ? 'No está contento: si sigue así, buscará otro entrenador. Y en la pelea te hace menos caso.'
                : 'Sube con las victorias; baja con las derrotas y con el sobreentrenamiento. Cuanto más se fía, '
                    'más caso te hace en la pelea (ahora, un ${(widget.manager.obedienciaDelPupilo * 100).round()}%).',
            style: AppTheme.body(size: 11, color: AppColors.muted),
          ),
          if (e.puntosLibres > 0) ...[
            const SizedBox(height: 6),
            Tx('Tienes ${e.puntosLibres} método${e.puntosLibres == 1 ? '' : 's'} por aprender en la app Equipo.',
                style: AppTheme.body(size: 11.5, color: AppColors.gold)),
          ],
          const SizedBox(height: 8),
          GhostButton(
            label: 'Dejar de entrenarle',
            icon: Icons.logout,
            height: 36,
            onPressed: _confirmarDejarDeEntrenar,
          ),
        ]),
      ),
    );
  }

  Future<void> _confirmarDejarDeEntrenar() async {
    final m = widget.manager;
    final bool? si = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Tx('DEJAR DE ENTRENARLE', style: AppTheme.display(size: 20)),
        content: SizedBox(
          width: 320,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx('${m.currentFighter.name} seguirá su carrera por su cuenta y tú elegirás a otro pupilo.',
                style: AppTheme.body(size: 13.5)),
            const SizedBox(height: 16),
            CtaButton(label: 'Dejarle ir', onPressed: () => Navigator.of(ctx).pop(true)),
            const SizedBox(height: 8),
            GhostButton(label: 'Seguir con él', onPressed: () => Navigator.of(ctx).pop(false)),
          ]),
        ),
      ),
    );
    if (si != true || !mounted) return;
    m.dejarDeEntrenarle();
    _postActionChecks();
  }

  /// La cabeza (lib/mente.dart) y lo que tiene pendiente con la comisión.
  Widget _tarjetaCabeza(Fighter f) {
    final m = widget.manager;
    final Color c = f.dudas >= 35
        ? AppColors.danger
        : (f.dudas >= 15 ? AppColors.warning : (f.winStreak >= 3 ? AppColors.success : AppColors.muted));
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: OctaCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Icon(Icons.psychology, size: 18, color: c),
            const SizedBox(width: 8),
            Tx('Cabeza: ${estadoMental(f)}', style: AppTheme.body(size: 13, color: c, weight: FontWeight.w700)),
          ]),
          const SizedBox(height: 4),
          Tx(explicacionMental(f), style: AppTheme.body(size: 12, color: AppColors.muted)),
          if (m.textoSuspension.isNotEmpty) ...[
            const SizedBox(height: 6),
            Tx(m.textoSuspension, style: AppTheme.body(size: 12, color: AppColors.warning)),
          ],
        ]),
      ),
    );
  }

  /// Lo que le han dejado las peleas (lib/cicatrices.dart): la cara, lo que se
  /// nota y, al tocar, la historia de cada marca. Sin nada, no sale.
  Widget _tarjetaCuerpo(Fighter f) {
    final m = widget.manager;
    final List<Cicatriz> l = m.misCicatrices;
    final Senales s = senalesDe(f);
    if (l.isEmpty && s.canas == 0) return const SizedBox.shrink();
    final List<ZonaMarcada> zonas = {for (final c in l.reversed) if (!c.operada) c.zona}.toList();
    final ZonaMarcada? peor = zonas.where((z) => enQueSeNota(z, m.gradoDe(z)) != null).fold<ZonaMarcada?>(
        null, (a, z) => a == null || m.gradoDe(z) > m.gradoDe(a) ? z : a);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: OctaCard(
        key: const Key('tarjetaCuerpo'),
        padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
        onTap: l.isEmpty ? null : () => _historiaDeTuCuerpo(f),
        child: Row(children: [
          CaraDeLuchador(nombre: f.name, senales: s, esquina: AppTheme.skin.primary, lado: 88),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx('Lo que cuenta tu cuerpo', style: AppTheme.body(size: 13, color: AppColors.gold, weight: FontWeight.w700)),
              const SizedBox(height: 5),
              Wrap(spacing: 5, runSpacing: 5, children: [
                for (final z in zonas.take(4))
                  TagChip(nombreDeLaZona(z), color: m.gradoDe(z) >= 2 ? AppColors.warning : AppColors.silver),
                if (s.canas > 0) const TagChip('Canas', color: AppColors.muted),
              ]),
              if (peor != null) ...[
                const SizedBox(height: 6),
                Tx(enQueSeNota(peor, m.gradoDe(peor))!, style: AppTheme.body(size: 12, color: AppColors.muted)),
              ],
            ]),
          ),
          if (l.isNotEmpty) const Icon(Icons.chevron_right, size: 20, color: AppColors.muted),
        ]),
      ),
    );
  }

  /// Cada marca con quién te la hizo, la última primero.
  Future<void> _historiaDeTuCuerpo(Fighter f) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.surface,
        builder: (ctx) => SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.8),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              children: [
                Center(child: CaraDeLuchador(nombre: f.name, senales: senalesDe(f), esquina: AppTheme.skin.primary, lado: 170)),
                const SizedBox(height: 10),
                Tx('LO QUE CUENTA TU CUERPO', textAlign: TextAlign.center, style: AppTheme.display(size: 19)),
                const SizedBox(height: 12),
                for (final Cicatriz c in widget.manager.misCicatrices.reversed)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(width: 3, height: 32, color: c.operada ? AppColors.muted : AppColors.danger),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Tx(nombreDeLaZona(c.zona),
                              style: AppTheme.body(size: 13.5, color: AppColors.text, weight: FontWeight.w700)),
                          Tx(widget.manager.historiaDeLaMarca(c), style: AppTheme.body(size: 12, color: AppColors.muted)),
                        ]),
                      ),
                      if (c.operada) const TagChip('Operada', color: AppColors.muted),
                    ]),
                  ),
                const SizedBox(height: 8),
                Tx('La ceja y la nariz se pueden operar en la Clínica del móvil.',
                    style: AppTheme.body(size: 11.5, color: AppColors.muted)),
              ],
            ),
          ),
        ),
      );

  /// El golpe de firma (lib/firma.dart): el que tiene, o lo cerca que está.
  Widget _tarjetaFirma(Fighter f) {
    final m = widget.manager;
    final ArmaDeFinal? firma = firmaDe(f);
    final (ArmaDeFinal, int)? cerca = firma == null ? armaFavorita(f) : null;
    final ArmaDeFinal? delEntrenador = m.entrenando ? armaPorNombre(m.entrenador?.firma) : null;
    if (firma == null && cerca == null && delEntrenador == null) return const SizedBox.shrink();
    final Color c = firma != null ? AppTheme.skin.ink : AppColors.muted;
    final String titulo = firma != null ? 'Golpe de firma: ${firma.nombre}' : 'Sin golpe de firma todavía';
    final String detalle;
    if (firma != null) {
      final int n = finalesConLaFirma(f);
      detalle = 'Lleva $n ${n == 1 ? 'final' : 'finales'} con él. Sale más a menudo y rinde algo más, '
          'pero los rivales lo traen estudiado.';
    } else if (cerca != null) {
      final int faltan = (delEntrenador == cerca.$1 ? finalesParaFirma - 1 : finalesParaFirma) - cerca.$2;
      detalle = '${cerca.$2} ${cerca.$2 == 1 ? 'pelea acabada' : 'peleas acabadas'} con ${cerca.$1.conArticulo}. '
          '${faltan == 1 ? 'Una más' : '$faltan más'} y la prensa le pondrá nombre.';
    } else {
      detalle = 'Tu firma de cuando peleabas, ${delEntrenador!.conArticulo}, la aprende antes: dos finales con ella bastan.';
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: OctaCard(
        key: const Key('tarjetaFirma'),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Icon(Icons.bolt, size: 18, color: c),
            const SizedBox(width: 8),
            Expanded(
              child: Tx(titulo, style: AppTheme.body(size: 13, color: c, weight: FontWeight.w700)),
            ),
          ]),
          const SizedBox(height: 4),
          Tx(detalle, style: AppTheme.body(size: 12, color: AppColors.muted)),
        ]),
      ),
    );
  }

  /// Cómo te ven los rivales en el vídeo (lib/estudio.dart).
  Widget _tarjetaEstudio() {
    final m = widget.manager;
    final LecturaDeLosRivales l = m.lecturaDeLosRivales;
    if (l.miradas < 3) return const SizedBox.shrink();
    final bool estudiado = l.teTienenEstudiado;
    final Color c = estudiado ? AppColors.warning : AppColors.success;
    final String quien = m.entrenando ? 'tu pupilo' : 'tú';
    final String titulo = estudiado ? 'Previsible: ${l.previsibilidad}/100' : 'Difícil de leer: ${l.previsibilidad}/100';
    final PatronDeVictoria? pat = l.patron;
    final String detalle = estudiado && pat != null
        ? 'Gana${m.entrenando ? '' : 's'} casi siempre por ${nombreDelPatron(pat)} (${l.conElPatron} de ${l.miradas}). '
            'Los rivales llegan preparados para eso; un plan de pelea distinto les pilla a contrapié.'
        : 'Los rivales no saben por dónde va a salir $quien: ganar de varias maneras es lo que mejor protege.';
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: OctaCard(
        key: const Key('tarjetaEstudio'),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Icon(Icons.visibility, size: 18, color: c),
            const SizedBox(width: 8),
            Expanded(child: Tx(titulo, style: AppTheme.body(size: 13, color: c, weight: FontWeight.w700))),
          ]),
          const SizedBox(height: 4),
          Tx(detalle, style: AppTheme.body(size: 12, color: AppColors.muted)),
          if (m.medallasDeGrappling.isNotEmpty) ...[
            const SizedBox(height: 6),
            Tx('Grappling: ${[
              for (final x in [Medalla.oro, Medalla.plata, Medalla.bronce])
                if ((m.medallasPorTipo[x] ?? 0) > 0) '${m.medallasPorTipo[x]} de ${nombreDeMedalla(x).toLowerCase()}',
            ].join(', ')}.', style: AppTheme.body(size: 12, color: AppColors.chalk)),
          ],
          if (m.nochesGrandes > 0) ...[
            const SizedBox(height: 6),
            Tx('Rodaje: ${m.nochesGrandes} ${m.nochesGrandes == 1 ? 'noche grande' : 'noches grandes'}'
                '${m.nochesEnormes > 0 ? ', ${m.nochesEnormes} de ellas enormes' : ''}.',
                style: AppTheme.body(size: 12, color: AppColors.chalk)),
          ],
        ]),
      ),
    );
  }

  /// Tu némesis (lib/nemesis.dart): con quién es algo personal.
  Widget _tarjetaNemesis() {
    final m = widget.manager;
    final List<MapEntry<String, int>> calientes = m.calorDeRivalidad.entries.where((e) => e.value >= 30).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (calientes.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: OctaCard(
        key: const Key('tarjetaNemesis'),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        foto: Escena.careo,
        fotoClave: calientes.first.key,
        fotoAncho: 0.45,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const Icon(Icons.local_fire_department, size: 18, color: AppColors.danger),
            const SizedBox(width: 8),
            Tx(m.entrenando ? 'Rivalidades: peleadores y gimnasios' : 'Rivalidades',
                style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
          ]),
          const SizedBox(height: 6),
          for (final e in calientes.take(3)) ...[
            Row(children: [
              Expanded(
                child: Tx(
                    m.duelosDeEntrenador[e.key] == null
                        ? e.key
                        : '${e.key} · ${traducir('duelos')} ${textoDelDuelo(m.duelosDeEntrenador[e.key]!)}',
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 12.5, color: AppColors.text)),
              ),
              TagChip(nombreDelCalor(e.value), color: e.value >= kCalorDeNemesis ? AppColors.danger : AppColors.warning),
            ]),
            const SizedBox(height: 3),
            GlowBar(value: e.value / 100, color: e.value >= kCalorDeNemesis ? AppColors.danger : AppColors.warning, height: 4),
            const SizedBox(height: 8),
          ],
          Tx('Con calor, la pelea vende más y es una guerra. Si no pasa nada, se enfría.',
              style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        ]),
      ),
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
      // Detrás, una foto en guardia que se funde hacia el emblema.
      foto: Escena.guardia,
      fotoClave: f.name,
      fotoAncho: 0.55,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          // Huevo de Pascua: siete toques seguidos al octógono abren el vestuario.
          GestureDetector(
            key: const Key('emblemaPeleador'),
            behavior: HitTestBehavior.opaque,
            onTap: _tocarEmblema,
            child: FighterMark(f.name, color: skin.ink, size: 72),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (nombre.isNotEmpty)
                Tx(nombre.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.display(size: 14, color: AppColors.silver, weight: FontWeight.w500)),
              Tx(partes.last.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.display(size: 28)),
              if (f.nickname.trim().isNotEmpty)
                Tx('"${f.nickname}"',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 12.5, color: AppColors.muted)),
            ]),
          ),
        ]),
        const SizedBox(height: 10),
        Wrap(spacing: 6, runSpacing: 6, children: [
          if (_miDeporte case final Deporte d?) ...[
            TagChip(disciplina(d).nombre, color: skin.ink, icono: iconoDeDeporte(d)),
            TagChip(disciplina(d).nombreDeCategoria(disciplina(d).categoriaPara(f.weightClass))),
          ] else ...[
            TagChip(f.rankString, color: skin.ink),
            if (widget.manager.tienesElCinturonDelPueblo)
              const TagChip('Cinturón del Pueblo', color: AppColors.gold, icono: Icons.emoji_events),
            if (liga != null) TagChip(liga.siglas),
            TagChip(nombrePeso(f.weightClass)),
          ],
          TagChip(widget.manager.paisDelJugador),
          TagChip('${f.age} años'),
          // El cuerpo (lib/realismo.dart): estatura, envergadura y guardia.
          TagChip('${estaturaDe(f)} cm', icono: Icons.height),
          TagChip('${traducir('Alcance')} ${envergaduraDe(f)} cm', icono: Icons.straighten),
          TagChip(guardiaDe(f)),
          // Cuándo es el cumpleaños: pelear esa semana tiene premio (huevos.dart).
          if (widget.manager.cumpleanos.isNotEmpty)
            TagChip(widget.manager.cumpleanos, icono: Icons.cake_outlined),
        ]),
        const SizedBox(height: 6),
        MmaRadarChartWidget(
          accentColor: skin.ink,
          stats: _miDeporte != null ? _radarDeTuDeporte(f, _miDeporte!) : {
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

  /// La vida fuera de la jaula: con quién, los hijos y lo que pesa la carrera.
  Widget _tarjetaVida() {
    final Vida v = widget.manager.vida;
    return OctaCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Icon(Icons.favorite, size: 17, color: AppColors.chalk),
          const SizedBox(width: 8),
          Expanded(child: Tx(_miDeporte == null ? 'FUERA DE LA JAULA' : 'TU VIDA', style: AppTheme.display(size: 18))),
        ]),
        const SizedBox(height: 8),
        Tx(
          v.conPareja
              ? '${nombreDelEstado(v.estado)} con ${v.pareja}'
                  '${v.hijos > 0 ? '  ·  ${v.hijos} hijo${v.hijos == 1 ? '' : 's'}' : ''}'
              : (v.hijos > 0 ? 'Sin pareja  ·  ${v.hijos} hijo${v.hijos == 1 ? '' : 's'}' : _miDeporte == null ? 'Sin pareja. Toda tu vida es la jaula.' : 'Sin pareja. Toda tu vida es competir.'),
          style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w600),
        ),
        if (v.bebeEnCamino > 0) ...[
          const SizedBox(height: 4),
          Tx('Viene un bebé: faltan ${v.bebeEnCamino} meses.', style: AppTheme.body(size: 12, color: AppColors.gold)),
        ],
        for (final l in widget.manager.loFirmadoEnCasa) ...[
          const SizedBox(height: 4),
          Tx(l, style: AppTheme.body(size: 12, color: AppColors.silver)),
        ],
        if (v.conPareja) ...[
          const SizedBox(height: 10),
          MedidoresDeCasa(v),
          const SizedBox(height: 6),
          Tx(
            v.tension >= 70
                ? 'Casi no te ven. Los campamentos y el cansancio pasan factura en casa.'
                : 'La tensión sube con los campamentos y el cansancio; baja con los meses tranquilos. Con la casa en calma, '
                    'la moral se sostiene sola.',
            style: AppTheme.body(size: 11.5, color: AppColors.muted),
          ),
          const SizedBox(height: 4),
          Tx(
            v.confianza < kSinFiarse
                ? (v.estado == EstadoSentimental.casado
                    ? 'No se fía de ti. Todo pesa más en casa, y si se acaba, acabará con abogados.'
                    : 'No se fía de ti, y todo pesa más en casa.')
                : 'La confianza se gana despacio y se pierde de golpe.',
            style: AppTheme.body(size: 11.5, color: AppColors.muted),
          ),
        ],
      ]),
    );
  }

  IconData _iconoHito(TipoHito t) => switch (t) {
        TipoHito.debut => Icons.flag,
        TipoHito.victoria => Icons.check_circle,
        TipoHito.finalizacion => Icons.flash_on,
        TipoHito.titulo => Icons.emoji_events,
        TipoHito.defensa => Icons.shield,
        TipoHito.record => Icons.menu_book,
        TipoHito.actuacion => Icons.star,
        TipoHito.temporada => Icons.flag_circle,
        TipoHito.entrenador => Icons.sports,
        TipoHito.pupilo => Icons.person_add_alt_1,
        TipoHito.retirada => Icons.waving_hand,
        TipoHito.otro => Icons.circle,
        TipoHito.vida => Icons.favorite,
      };

  Color _colorHito(TipoHito t) => switch (t) {
        TipoHito.titulo || TipoHito.defensa || TipoHito.record => AppColors.gold,
        TipoHito.actuacion || TipoHito.temporada => AppColors.success,
        _ => AppColors.chalk,
      };

  /// Una fila de la línea del tiempo: el punto, la línea y el texto.
  Widget _filaHito(Hito h, {required bool ultimo}) {
    final Color c = _colorHito(h.tipo);
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: 28,
          child: Column(children: [
            Icon(_iconoHito(h.tipo), size: 17, color: c),
            if (!ultimo) Expanded(child: Container(width: 2, color: AppColors.border)),
          ]),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(h.titulo, style: AppTheme.body(size: 13.5, color: AppColors.text, weight: FontWeight.w700)),
              if (h.detalle.isNotEmpty)
                Tx(h.detalle, style: AppTheme.body(size: 12, color: AppColors.muted)),
              Tx('${h.mes}/${h.ano}', style: AppTheme.label(size: 8.5)),
            ]),
          ),
        ),
      ]),
    );
  }

  /// Tu historia: los últimos momentos y, entera, en su página.
  Widget _tarjetaHistoria() {
    final List<Hito> h = widget.manager.hitos;
    final List<Hito> ultimos = h.reversed.take(3).toList();
    return OctaCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
      onTap: _abrirHistoria,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: Tx('TU HISTORIA', style: AppTheme.display(size: 18))),
          Tx('${h.length} momentos', style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
        ]),
        const SizedBox(height: 10),
        for (int i = 0; i < ultimos.length; i++) _filaHito(ultimos[i], ultimo: i == ultimos.length - 1),
      ]),
    );
  }

  void _abrirHistoria() {
    final Map<int, List<Hito>> porAno = hitosPorAno(widget.manager.hitos);
    final List<int> anos = porAno.keys.toList()..sort((a, b) => b.compareTo(a));
    _abrirPagina('Tu historia', [
      for (final a in anos) ...[
        Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 8),
          child: Tx('$a', style: AppTheme.display(size: 22, color: AppTheme.skin.ink)),
        ),
        for (int i = 0; i < porAno[a]!.length; i++)
          _filaHito(porAno[a]!.reversed.toList()[i], ultimo: i == porAno[a]!.length - 1),
      ],
    ]);
  }

  /// El tirón con el público y las notas de las actuaciones.
  Widget _tarjetaTiron(Fighter f) {
    final m = widget.manager;
    final double? media = m.notaMedia;
    final int taquilla = taquillaPorTiron(
        bolsa: m.currentLeague?.basePurse ?? 0, tiron: m.tiron, prestigio: m.currentLeague?.prestige ?? 0);
    return OctaCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Icon(Icons.groups, size: 18, color: AppColors.chalk),
          const SizedBox(width: 8),
          Expanded(
            child: Tx(nombreDelTiron(m.tiron).toUpperCase(),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 18)),
          ),
          Tx('${m.tiron}', style: AppTheme.stat(size: 18, color: AppColors.chalk)),
          Tx(' /100', style: AppTheme.body(size: 11, color: AppColors.muted)),
        ]),
        const SizedBox(height: 8),
        GlowBar(value: m.tiron / 100, color: AppColors.chalk, height: 6, mark: 0.5),
        const SizedBox(height: 8),
        Tx(
          taquilla > 0
              ? 'El público paga por verte: cobras unos ${fmtDinero(taquilla)} de taquilla por pelea.'
              : 'Tirón con el público. Por encima de 50, en una liga con nombre, se cobra en taquilla. Sube con '
                  'las buenas actuaciones y los finales; baja con las derrotas y con meses sin pelear.',
          style: AppTheme.body(size: 11.5, color: AppColors.muted),
        ),
        if (media != null) ...[
          const SizedBox(height: 10),
          Row(children: [
            _datoCarrera(media.toStringAsFixed(1), 'Nota media'),
            _datoCarrera(m.mejorNota.toStringAsFixed(1), 'Mejor nota'),
            _datoCarrera('${f.history.where((r) => r.nota >= 8).length}', 'Exhibiciones'),
          ]),
        ],
      ]),
    );
  }

  Widget _tarjetaLegado(Fighter f) {
    return OctaCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Tx(f.legacyRank.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.display(size: 20, color: AppColors.gold)),
          ),
          Tx('${f.legacyScore} pts', style: AppTheme.stat(size: 16, color: AppColors.gold)),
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
                Expanded(child: Tx(ci.displayName, style: AppTheme.body(size: 12, color: AppColors.danger))),
              ]),
            ),
          Tx('${t('chronicCost')}${(f.chronicBurden * 5).clamp(0, 45)}${t('chronicCostTail')}',
              style: AppTheme.body(size: 11, color: AppColors.muted)),
        ],
        const SizedBox(height: 12),
        GhostButton(
          key: const Key('entradaVitrina'),
          label: 'La vitrina',
          icon: Icons.workspace_premium,
          height: 40,
          color: AppColors.gold,
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => VitrinaScreen(manager: widget.manager, de: widget.manager.idDe(f)))),
        ),
      ]),
    );
  }

  Widget _datoCarrera(String valor, String etiqueta) {
    return Expanded(
      child: Column(children: [
        Tx(valor, style: AppTheme.stat(size: 18)),
        const SizedBox(height: 2),
        Tx(etiqueta.toUpperCase(),
            maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.label(size: 8.5)),
      ]),
    );
  }

  /// El nivel pelea a pelea. Hacen falta tres peleas con el dato guardado.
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
    final EstadisticasPelea? st = r.stats;
    return Pressable(
      scale: 0.99,
      onTap: st == null ? null : () => _verEstadisticas(r, st),
      child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(children: [
        ResultMark(r.result, size: 30),
        const SizedBox(width: 11),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(
                child: Tx(r.opponentName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 13.5, color: AppColors.text, weight: FontWeight.w700)),
              ),
              if (r.porTitulo) ...[
                const SizedBox(width: 5),
                const Icon(Icons.emoji_events, color: AppColors.gold, size: 15, semanticLabel: 'Por el título'),
              ],
            ]),
            Tx(r.ano > 0 ? '${r.leagueName}  ·  ${r.mes}/${r.ano}' : r.leagueName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 11, color: AppColors.muted)),
          ]),
        ),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 170),
            child: Tx(_nombreMetodo(r),
                textAlign: TextAlign.right,
                style: AppTheme.body(size: 11.5, color: AppColors.silver, weight: FontWeight.w500)),
          ),
          Tx(r.bono.isNotEmpty ? r.bono : 'Asalto ${r.round}${r.nota > 0 ? '  ·  nota ${r.nota.toStringAsFixed(1)}' : ''}',
              style: AppTheme.body(size: 10.5, color: r.bono.isNotEmpty ? AppColors.gold : AppColors.muted)),
        ]),
        if (st != null) ...[
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, size: 16, color: AppColors.muted),
        ],
      ]),
      ),
    );
  }

  /// Las estadísticas oficiales de una pelea, como las publica la promotora.
  void _verEstadisticas(FightRecord r, EstadisticasPelea s) {
    Widget fila(String etiqueta, String tu, String el) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            Expanded(child: Tx(tu, style: AppTheme.stat(size: 15, color: AppTheme.skin.ink))),
            Tx(etiqueta, style: AppTheme.label(size: 10)),
            Expanded(
                child: Tx(el, textAlign: TextAlign.right, style: AppTheme.stat(size: 15, color: AppTheme.rival))),
          ]),
        );
    String conPct(int h, int i) => '$h/$i  ${textoPct(porcentaje(h, i))}';
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.bg,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx('Tú contra ${r.opponentName}'.toUpperCase(), style: AppTheme.display(size: 18)),
            const SizedBox(height: 2),
            Tx('${_nombreMetodo(r)}  ·  ${r.leagueName}${r.ano > 0 ? '  ·  ${r.mes}/${r.ano}' : ''}',
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            const SizedBox(height: 12),
            fila('GOLPES SIGNIFICATIVOS', conPct(s.golpes, s.golpesLanzados), conPct(s.golpesRival, s.golpesLanzadosRival)),
            fila('DERRIBOS', conPct(s.derribos, s.derribosIntentados), conPct(s.derribosRival, s.derribosIntentadosRival)),
            fila('CAÍDAS', '${s.caidas}', '${s.caidasRival}'),
            fila('SUMISIONES INTENTADAS', '${s.sumisiones}', '${s.sumisionesRival}'),
            fila('CONTROL', textoControl(s.controlSeg), textoControl(s.controlSegRival)),
          ]),
        ),
      ),
    );
  }

  /// Lo de toda la carrera, sumando las peleas con estadísticas.
  Widget _estadisticasCarrera(Fighter f) {
    final lista = [
      for (final r in f.history)
        if (r.stats != null) (r.stats!, r.segundos > 0 ? r.segundos : r.round * 300),
    ];
    if (lista.isEmpty) return const SizedBox.shrink();
    final c = EstadisticasCarrera.de(lista);
    Widget dato(String etiqueta, String valor) => Expanded(
          child: Column(children: [
            Tx(valor, style: AppTheme.stat(size: 18, color: AppColors.chalk)),
            const SizedBox(height: 2),
            Tx(etiqueta, textAlign: TextAlign.center, style: AppTheme.label(size: 9)),
          ]),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AppTheme.sectionHeader('Estadísticas de carrera'),
      OctaCard(
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
        child: Column(children: [
          Row(children: [
            dato('CONECTA/MIN', c.golpesPorMinuto.toStringAsFixed(2)),
            dato('PRECISIÓN', textoPct(c.precisionGolpeo)),
            dato('RECIBE/MIN', c.recibidosPorMinuto.toStringAsFixed(2)),
            dato('DEFENSA', textoPct(c.defensaGolpeo)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            dato('DERRIBOS/15', c.derribosCada15.toStringAsFixed(2)),
            dato('PRECISIÓN', textoPct(c.precisionDerribo)),
            dato('DEF. DERRIBO', textoPct(c.defensaDerribo)),
            dato('CAÍDAS', '${c.caidas}'),
          ]),
          const SizedBox(height: 8),
          Tx('${c.peleas} pelea${c.peleas == 1 ? '' : 's'} con estadísticas oficiales. Toca una pelea del historial '
              'para ver las suyas.',
              style: AppTheme.body(size: 11, color: AppColors.muted)),
        ]),
      ),
    ]);
  }

  String _nombreMetodo(FightRecord r) {
    if (r.detalle.isNotEmpty) return r.detalle;
    if (r.result == 'NC') return 'Sin resultado';
    if (r.result == 'D') return 'Empate';
    return metodoEnPalabras(r.method);
  }

  /// Las que hacen algo donde compites: en el tapiz, ninguna; en un ring, las de
  /// pie. Lo que ya tengas se sigue viendo.
  List<Perk> _pasivasQueCuentan(Fighter f) {
    final Deporte? d = _miDeporte;
    if (d == null) return Perk.values;
    const Set<Perk> depie = {Perk.corazonDeGuerrero, Perk.manosDePiedra, Perk.motorDiesel, Perk.reflexosDeVibora};
    final bool ring = disciplina(d).ring != null;
    return [for (final p in Perk.values) if (f.hasPerk(p) || (ring && depie.contains(p))) p];
  }

  Widget _habilidadesPasivas(Fighter f) {
    final List<Perk> pasivas = _pasivasQueCuentan(f);
    if (pasivas.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AppTheme.sectionHeader(
        'Habilidades pasivas',
        trailing: f.perkPoints > 0
            ? TagChip('${f.perkPoints} PT', color: AppColors.gold, icono: Icons.star)
            : null,
      ),
      for (final perk in pasivas) _filaPerk(f, perk),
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
            Tx(perk.displayName, style: AppTheme.body(size: 13, color: c, weight: FontWeight.w700)),
            Tx(perk.description, style: AppTheme.body(size: 11, color: AppColors.muted)),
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
