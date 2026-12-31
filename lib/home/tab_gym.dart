part of '../home_screen.dart';

/// GIMNASIO. Antes había dos listas de lo mismo: una de chips para elegir qué
/// entrenar y otra de barras para ver el nivel y pagar mejoras. Ahora cada
/// habilidad es una sola fila: tocarla la selecciona, y el precio de la derecha
/// la mejora con dinero.
extension _TabGym on _HomeScreenState {
  Widget _tabGym() {
    final m = widget.manager;
    // Entrenando, la pestaña es la del gimnasio de todos (home/gimnasio_entrenador.dart).
    if (m.entrenando) return _tabGimnasioDelEntrenador();
    final int semanas = m.weeksUntilFight();
    final bool diaDePelea = m.scheduledFight != null && semanas <= 0;
    final bool enCamp = m.scheduledFight != null && semanas > 0;

    // La barra depende de lo elegido: se rehace sola al marcar una casilla.
    final Widget? barra = _barraDelGimnasio(enCamp, diaDePelea) == null
        ? null
        : ListenableBuilder(listenable: _seleccion, builder: (_, _) => _barraDelGimnasio(enCamp, diaDePelea)!);
    final Widget lista = ListView(
      controller: _desliza[2],
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 20),
      // Con el tutorial, todo montado: así se puede enfocar lo de más abajo.
      cacheExtent: Tutorial.instancia.activo ? 6000 : null,
      children: [
        CabeceraConFoto(
          enCamp ? 'Campamento' : 'Gimnasio',
          // La misma foto con campamento y sin él, y baja: los botones del
          // día (entrenar, sparring, descansar) se ven sin deslizar.
          foto: Escena.entreno,
          clave: _fotoDelEntreno,
          baja: true,
          subtitulo: enCamp
              ? (m.esDiaDeTorneo ? 'Quedan ${semanas * 2} días para el torneo' : 'Quedan ${semanas * 2} días para la pelea')
              : (m.currentGym?.name ??
                  (esCobraKai(m.playerGym?.name)
                      ? '${m.playerGym!.name}  ·  «$kLemaCobraKai»'
                      : m.playerGym?.name)),
        ),
        if (m.puedesDarSesionExtra)
          BotonDeAnuncio(
            key: const Key('sesionExtra'),
            titulo: 'Sesión extra',
            descripcion: 'Te quedas con tu pupilo después de cerrar: sube un punto en algo de lo que entrena. Una vez al mes.',
            premio: '+1 en una habilidad',
            alCobrar: () {
              String? cual;
              _recarga(() => cual = m.darSesionExtra());
              _autoSave();
              if (cual != null) _avisarArriba('${traducir('Sesión extra')}: ${traducir(widget.manager.nombreDeHabilidad(cual!))} +1');
            },
          ),
        if (m.puedesEntrenarConCampeon)
          BotonDeAnuncio(
            key: const Key('campeonDeVisita'),
            titulo: 'Un campeón de visita',
            descripcion: 'Un excampeón pasa por tu gimnasio y se queda a trabajar contigo una tarde: sube un punto '
                'en algo de lo que entrenas. Una vez al mes.',
            premio: '+1 en una habilidad',
            alCobrar: () {
              String? cual;
              _recarga(() => cual = m.entrenarConCampeon());
              _autoSave();
              if (cual != null) {
                sfx(Sfx.success);
                _avisarArriba('${traducir('Un campeón de visita')}: ${traducir(widget.manager.nombreDeHabilidad(cual!))} +1');
              }
            },
          ),
        if (m.injuredWeeks > 0)
          OctaCard(
            child: EmptyNote(
              icono: Icons.local_hospital,
              texto: 'Estás de baja: te quedan ${m.injuredWeeks * 2} días. Vuelve a Inicio para recuperarte.',
            ),
          )
        else if (diaDePelea)
          OctaCard(child: EmptyNote(icono: Icons.sports_mma, texto: t('gymClosed')))
        else if (m.parado != null)
          OctaCard(
            child: EmptyNote(
              icono: Icons.event_busy,
              texto: 'No entrenas hasta dentro de ${m.avancesParado * 2} días.',
            ),
          )
        else if (m.deSparring case final s?)
          OctaCard(
            child: EmptyNote(
              icono: Icons.luggage,
              texto: 'Estás de sparring con ${m.nombreDeId(s.quien)}: te quedan ${s.quedan * 2} días. '
                  'Lo tuyo se entrena al volver.',
            ),
          )
        else ...[
          if (enCamp) ...[
            _selectorCamp(),
            const SizedBox(height: AppSpace.md),
            if (_campAction == 'sparring') _listaSparring(),
            if (_campAction == 'rest')
              OctaCard(
                child: Tx(
                  'Recuperación activa: la fatiga baja y la moral sube. No mejoras ninguna habilidad, pero tampoco te expones a lesionarte.',
                  style: AppTheme.body(size: 13),
                ),
              ),
          ],
          if (_miDeporte case final Deporte d? when !enCamp || _campAction == 'train') _loQueCuentaEnTuDeporte(d),
          if (!enCamp || _campAction == 'train') _listaHabilidades(enCamp),
          _seccionEquipo(),
        ],
        // El peso, la dieta y la vida, en el centro de desarrollo. En el
        // campamento, el peso se queda también aquí: es parte del corte.
        TutorialAncla(AnclaTutorial.peso,
            margen: kMargenDeTarjeta, child: enCamp ? _seccionPeso() : _entradaPesoYDieta()),
        _seccionBase(),
      ],
    );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(child: PistaDeMas(child: lista)),
      ?barra,
    ]);
  }

  /// Lo que se hace con lo elegido, siempre a la vista: antes había que bajar
  /// hasta el final de las habilidades, o volver al Inicio.
  Widget? _barraDelGimnasio(bool enCamp, bool diaDePelea) {
    final m = widget.manager;
    if (m.injuredWeeks > 0 || diaDePelea || m.parado != null || m.deSparring != null) return null;
    final bool parado = m.pendingEvent != null || _resultadoTexto.isNotEmpty || m.clausulaPendiente;
    final Set<String> elegidas = enCamp ? _campTrainSubSkills : _selectedSubSkills;
    final bool nada = enCamp
        ? (_campAction == 'train' && elegidas.isEmpty) || (_campAction == 'sparring' && _campSparringPartner == null)
        : !m.entrenando && elegidas.isEmpty;
    final Widget boton;
    if (parado) {
      boton = CtaButton(
        label: 'Decidir en el Inicio',
        icon: Icons.priority_high,
        height: 50,
        onPressed: () => _onItemTapped(0),
      );
    } else if (enCamp) {
      boton = CtaButton(
        label: _campAction == 'rest'
            ? 'Ejecutar día: descanso'
            : (_campAction == 'sparring' ? 'Ejecutar día: sparring' : 'Ejecutar día de camp'),
        icon: Icons.fast_forward,
        height: 50,
        onPressed: nada ? null : _executeCampWeek,
      );
    } else {
      boton = CtaButton(
        label: 'Avanzar 2 días',
        icon: Icons.fast_forward,
        height: 50,
        onPressed: nada ? null : (m.entrenando ? _avanzarElGimnasio : _doSubSkillTraining),
      );
    }
    return Container(
      key: const Key('barraDelGimnasio'),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!parado && nada)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Tx(
              _campAction == 'sparring' && enCamp ? 'Elige con quién haces sparring.' : 'Elige arriba qué entrenar.',
              textAlign: TextAlign.center,
              style: AppTheme.body(size: 12, color: AppColors.silver),
            ),
          ),
        boton,
      ]),
    );
  }

  /// Dónde vives y entrenas (lib/base.dart), y mudarse.
  Widget _seccionBase() {
    final m = widget.manager;
    final BaseDeOperaciones b = m.base;
    final double dif = m.diferenciaFiscal;
    final String fisco = dif == 0
        ? 'Impuestos de casa'
        : (dif < 0
            ? 'Impuestos: un ${(-dif * 100).round()}% menos que en casa'
            : 'Impuestos: un ${(dif * 100).round()}% más que en casa');
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.lg),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AppTheme.sectionHeader(m.entrenando ? 'La sede del gimnasio' : 'Dónde vives'),
        OctaCard(
          key: const Key('tarjetaBase'),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Icon(Icons.home_work, size: 18, color: AppTheme.skin.ink),
              const SizedBox(width: 8),
              Expanded(
                child: Tx('${b.ciudad}  ·  ${b.pais}',
                    style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w700)),
              ),
              if (m.teHanAdoptado) TagChip('Te han adoptado', color: AppColors.success),
            ]),
            const SizedBox(height: 4),
            Tx(b.descripcion, style: AppTheme.body(size: 12, color: AppColors.muted)),
            const SizedBox(height: 6),
            Tx('$fisco  ·  Vivir: \$${b.costeDeVida}/mes', style: AppTheme.body(size: 12, color: AppColors.chalk)),
            if (m.vivesFuera)
              Tx('Lejos de casa: el público de allí te va olvidando y los viajes salen desde aquí.',
                  style: AppTheme.body(size: 12, color: AppColors.chalk)),
            const SizedBox(height: 10),
            GhostButton(
              key: const Key('botonMudarse'),
              label: m.entrenando ? 'Llevar el gimnasio a otra ciudad' : 'Mudarse',
              onPressed: m.puedesMudarte ? _elegirBase : null,
            ),
            if (!m.puedesMudarte)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Tx('Con una pelea firmada no es momento de mudarse.',
                    style: AppTheme.body(size: 11.5, color: AppColors.muted)),
              ),
          ]),
        ),
      ]),
    );
  }

  Future<void> _elegirBase() async {
    final m = widget.manager;
    final BaseDeOperaciones casa = baseDeCasa(m.paisDelJugador);
    final List<BaseDeOperaciones> opciones = [
      if (m.vivesFuera) casa,
      for (final b in kBases)
        if (b.id != m.base.id && b.pais != m.paisDelJugador) b,
    ];
    final BaseDeOperaciones? elegida = await showModalBottomSheet<BaseDeOperaciones>(
      context: context,
      backgroundColor: AppColors.bg,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx(m.entrenando ? 'LLEVAR EL GIMNASIO' : 'MUDARSE', style: AppTheme.display(size: 18)),
            const SizedBox(height: 4),
            Tx(m.entrenando
                ? 'Abres sede en otra ciudad. Tu pupilo viene contigo; no todo el establo se muda.'
                : 'Cada sitio tiene sus impuestos, su coste de vida y lo que mejor se entrena allí.',
                style: AppTheme.body(size: 12, color: AppColors.muted)),
            const SizedBox(height: 10),
            for (final b in opciones)
              OctaCard(
                key: Key('base-${b.id}'),
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                onTap: () => Navigator.of(ctx).pop(b),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Tx(b.id == casa.id ? 'Volver a casa: ${b.ciudad}' : '${b.ciudad}  ·  ${b.pais}',
                      style: AppTheme.body(size: 13.5, color: AppColors.text, weight: FontWeight.w700)),
                  Tx(b.descripcion, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
                  Tx('Impuestos ${(b.impuestos * 100).round()}%  ·  Vivir \$${b.costeDeVida}/mes  ·  '
                      'Mudanza \$${costeDeMudanza(b, entrenando: m.entrenando)}',
                      style: AppTheme.body(size: 11.5, color: AppColors.chalk)),
                ]),
              ),
          ]),
        ),
      ),
    );
    if (elegida == null || !mounted) return;
    final String texto = m.mudarseA(elegida.id == casa.id ? null : elegida);
    _recarga(() {
      _resultadoTitulo = m.entrenando ? 'La sede' : 'La mudanza';
      _resultadoTexto = texto;
    });
    _postActionChecks();
  }

  /// El atajo desde el gimnasio a la página del cuerpo.
  Widget _entradaPesoYDieta() {
    final m = widget.manager;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: FilaLinea(
        key: const Key('entradaPeso'),
        titulo: 'Peso, dieta y vida',
        detalle: '${kg(m.pesoNatural)}  ·  ${traducir(m.currentDiet.displayName)}  ·  ${traducir(m.lifestyle.displayName)}',
        icono: Icons.monitor_weight,
        margin: EdgeInsets.zero,
        onTap: () => _abrirDesarrollo(pagina: _PaginaDesarrollo.cuerpo),
      ),
    );
  }

  /// Tu cuerpo, el plan de dieta del campamento y el cambio de categoría.
  Widget _seccionPeso() {
    final m = widget.manager;
    final f = m.currentFighter;
    final bool enCamp = m.scheduledFight != null && m.weeksUntilFight() > 0;
    final String? arriba = categoriaVecina(f.weightClass, 1);
    final String? abajo = categoriaVecina(f.weightClass, -1);
    final double fondo = pesoConGrasa(
        m.masaMagra,
        grasaDeFondo(
            dieta: m.currentDiet, vida: m.lifestyle, disciplina: f.discipline,
            edad: f.age, lesionado: m.injuredWeeks > 0));
    return PanelCard(
      etiqueta: 'Peso y categoría',
      icono: Icons.monitor_weight,
      extra: kg(m.pesoNatural),
      children: [
        Row(children: [
          _cifraDelCuerpo('${(m.grasa * 100).round()}%', 'GRASA'),
          _cifraDelCuerpo(kg(m.masaMagra), 'MÚSCULO'),
          _cifraDelCuerpo(kg(limiteKg(f.weightClass)), 'LÍMITE'),
        ]),
        if (m.pesoReciente.length >= 3) ...[
          const SizedBox(height: 10),
          GraficaPeso(
            pesos: List.of(m.pesoReciente),
            limite: m.limiteDeLaPelea,
            color: AppTheme.skin.ink,
          ),
          Tx('Tu peso, los últimos ${m.pesoReciente.length * 2} días.',
              style: AppTheme.body(size: 11, color: AppColors.muted)),
        ],
        const SizedBox(height: 10),
        if (enCamp)
          _planDeDieta()
        else
          Tx('Sin pelea, con esta dieta y tu vida, tu cuerpo va hacia ${kg(fondo)}.',
              style: AppTheme.body(size: 12.5, color: AppColors.text)),
        if (m.etapaDelPeso > 0)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Tx(
                'Desgaste de tanto cortar: etapa ${m.etapaDelPeso} de 3. Dar el peso te cuesta más y recuperas peor.',
                key: const Key('etapaDelPeso'),
                style: AppTheme.body(size: 12.5, color: m.etapaDelPeso >= 2 ? AppColors.danger : AppColors.gold)),
          ),
        const SizedBox(height: 6),
        Tx('En ${nombrePeso(f.weightClass).toLowerCase()}', style: AppTheme.body(size: 12, color: AppColors.muted, weight: FontWeight.w700)),
        // En el campamento, el agua ya la dice el plan (con el margen de esta
        // pelea): aquí solo el tamaño, para no dar dos cifras distintas.
        for (final x in m.textoDeCategoria(f.weightClass).skip(enCamp ? 1 : 0))
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Tx(x, style: AppTheme.body(size: 12, color: AppColors.silver, height: 1.35)),
          ),
        const SizedBox(height: 10),
        Row(children: [
          if (abajo != null)
            Expanded(
              child: GhostButton(
                label: 'Bajar',
                icon: Icons.south,
                height: 38,
                onPressed: () => _confirmarCambioDePeso(-1),
              ),
            ),
          if (abajo != null && arriba != null) const SizedBox(width: 8),
          if (arriba != null)
            Expanded(
              child: GhostButton(
                key: const Key('subirDeCategoria'),
                label: 'Subir',
                icon: Icons.north,
                height: 38,
                onPressed: () => _confirmarCambioDePeso(1),
              ),
            ),
        ]),
      ],
    );
  }

  Widget _cifraDelCuerpo(String valor, String etiqueta) => Expanded(
        child: Column(children: [
          Tx(valor, style: AppTheme.stat(size: 17, color: AppColors.text)),
          const SizedBox(height: 2),
          Tx(etiqueta, style: AppTheme.label(size: 9)),
        ]),
      );

  /// En el campamento: a qué ritmo hacer la dieta y con cuánto se llegará.
  Widget _planDeDieta() {
    final m = widget.manager;
    final double objetivo = m.objetivoDeSemana();
    final double llegada = m.llegadaPrevista();
    final double pct = m.aguaParaLlegada(llegada);
    final Corte grado = gravedadDelCorte(pct);
    final Color c = switch (grado) {
      Corte.ninguno || Corte.normal => AppColors.success,
      Corte.duro => AppColors.warning,
      _ => AppColors.danger,
    };
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Tx('Dieta del campamento', style: AppTheme.body(size: 12.5, color: AppColors.text, weight: FontWeight.w700)),
      const SizedBox(height: 6),
      Row(children: [
        for (final r in RitmoDeCorte.values) ...[
          if (r != RitmoDeCorte.values.first) const SizedBox(width: 6),
          Expanded(child: _botonDeRitmo(r)),
        ],
      ]),
      const SizedBox(height: 6),
      Tx(explicacionDelRitmo(m.ritmoDeCorte), style: AppTheme.body(size: 11.5, color: AppColors.muted)),
      const SizedBox(height: 6),
      Tx(
        grado == Corte.ninguno
            ? 'Darás el peso sin cortar.'
            : '${(llegada - objetivo).abs() < 0.15 ? 'Llegarás a la semana de pelea con ${kg(llegada)}, lo planeado: ' : 'El plan es llegar a la semana de pelea con ${kg(objetivo)}, pero llegarás con ${kg(llegada)}: '}'
                '${pct1(pct)} de agua que sacar, ${nombreDelCorte(grado)}.',
        style: AppTheme.body(size: 12.5, color: c, weight: FontWeight.w600),
      ),
    ]);
  }

  Widget _botonDeRitmo(RitmoDeCorte r) {
    final m = widget.manager;
    final bool sel = m.ritmoDeCorte == r;
    return Pressable(
      sonido: Sfx.select,
      onTap: () => _recarga(() => m.ritmoDeCorte = r),
      child: Container(
        height: 34,
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: sel ? AppTheme.skin.primary : AppColors.card,
          shape: CorteBorder(
              cut: AppCut.chip, side: BorderSide(color: sel ? AppTheme.skin.primary : AppColors.border)),
        ),
        child: Tx(nombreDelRitmo(r),
            style: AppTheme.display(size: 13, color: sel ? AppTheme.skin.onPrimary : AppColors.muted, spacing: 0.6)),
      ),
    );
  }

  /// Antes de cambiar de categoría se cuenta lo que pasa, con tu cuerpo de hoy.
  Future<void> _confirmarCambioDePeso(int paso) async {
    final m = widget.manager;
    final f = m.currentFighter;
    final String nueva = categoriaVecina(f.weightClass, paso)!;
    // Una pelea firmada, haber cambiado hace menos de un año o la edad.
    final String? no = m.motivoParaNoCambiar(paso);
    if (no != null) {
      avisar(context, no);
      return;
    }
    final List<String> puntos = [
      'Límite de ${kg(limiteKg(nueva))}. Pesas ${kg(m.pesoNatural)}, con ${kg(m.masaMagra)} de músculo.',
      ...m.textoDeCategoria(nueva),
      ...m.previsionDeCambio(paso),
      'Se cae la oferta de pelea que tengas sobre la mesa.',
    ];
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Tx('${paso > 0 ? 'Subir' : 'Bajar'} a ${nombrePeso(nueva).toLowerCase()}'.toUpperCase(),
            style: AppTheme.display(size: 19)),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final p in puntos)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Tx(p, style: AppTheme.body(size: 13, height: 1.4)),
            ),
        ]),
        actions: [
          BotonesDeDialogo(
            no: t('cancel2'),
            alNo: () => Navigator.of(ctx).pop(false),
            si: paso > 0 ? 'Subir' : 'Bajar',
            alSi: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    String texto = '';
    _recarga(() => texto = m.cambiarDeCategoria(paso));
    avisar(context, texto);
  }

  Widget _selectorCamp() {
    return Row(children: [
      _campTabButton('Entrenar', 'train', Icons.fitness_center),
      const SizedBox(width: 8),
      _campTabButton('Sparring', 'sparring', Icons.people),
      const SizedBox(width: 8),
      _campTabButton('Descansar', 'rest', Icons.bed),
    ]);
  }

  Widget _listaHabilidades(bool enCamp) {
    final m = widget.manager;
    final f = m.currentFighter;
    final Set<String> elegidas = enCamp ? _campTrainSubSkills : _selectedSubSkills;
    final int maximo = enCamp ? 3 : 2;

    // Con el entrenamiento en sus manos, aquí se ve lo que toca y ya está.
    if (m.entrenaTuEntrenador) {
      return PanelCard(key: const Key('entrenaTuEntrenador'), etiqueta: 'Lo que toca hoy', icono: Icons.assignment_ind_outlined, children: [
        for (final k in m.loQueTocaEntrenar(cuantas: maximo))
          StatLine(widget.manager.nombreDeHabilidad(k), f.subSkills[k] ?? 60),
        const SizedBox(height: 6),
        Tx('Lo elige ${m.entrenadorPrincipal?.nombre ?? 'tu equipo'}. Si quieres elegirlo tú, se cambia en Ajustes, en Realismo.',
            style: AppTheme.body(size: 12, color: AppColors.muted)),
      ]);
    }

    return ListenableBuilder(listenable: _seleccion, builder: (_, _) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AppTheme.sectionHeader(
        'Qué entrenar',
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          Semantics(
            button: true,
            label: traducir('Qué es cada habilidad'),
            child: Pressable(
              key: const Key('queEsCadaHabilidad'),
              onTap: _queEsCadaHabilidad,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Icon(Icons.help_outline, size: 20, color: AppColors.muted),
              ),
            ),
          ),
          TagChip('${elegidas.length}/$maximo', color: elegidas.isEmpty ? AppColors.muted : AppTheme.skin.ink),
        ]),
      ),
      // Para quien no sabe qué elegir: lo que él pondría hoy.
      if (elegidas.isEmpty) ...[
        GhostButton(
          key: const Key('queElijaElEntrenador'),
          label: 'Que elija tu entrenador',
          icon: Icons.assignment_ind_outlined,
          onPressed: () => _cambiarSeleccion(() => elegidas.addAll(m.loQueTocaEntrenar(cuantas: maximo))),
        ),
        const SizedBox(height: AppSpace.md),
      ],
      for (final (i, cat) in _categoriasDeHabilidad().indexed)
        TutorialAncla(
          // El tutorial enfoca la primera categoría.
          i == 0 ? AnclaTutorial.habilidades : 'habilidades-$i',
          margen: kMargenDeTarjeta,
          child: OctaCard(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Tx(_categoria(cat.key),
                  style: AppTheme.label(size: 10)),
              const SizedBox(height: 6),
              for (final skill in cat.value)
                _filaHabilidad(skill, f.subSkills[skill] ?? 60, elegidas, maximo),
            ]),
          ),
        ),
    ]));
  }

  /// El rótulo de cada grupo. Fuera de la jaula, sin «BJJ» ni «derribo».
  String _categoria(String clave) => _miDeporte == null
      ? (kSubSkillCategoryLabel[clave] ?? clave).toUpperCase()
      : switch (clave) {
          'striking' => 'GOLPEO',
          'grappling' => 'LUCHA',
          'submissions' => 'SUMISIONES',
          'defense' => 'DEFENSA',
          _ => clave.toUpperCase(),
        };

  void _queEsCadaHabilidad() => explicar(context, 'Qué es cada habilidad', [
        'Marca las que quieras y avanza días: van subiendo solas.',
        'El precio de la derecha es para subirla ya, pagando.',
        // Solo las que salen en la pantalla: a un boxeador no se le habla de llaves.
        for (final cat in _categoriasDeHabilidad())
          for (final k in cat.value)
            if (kQueHaceCadaHabilidad[k] case final String que) '${traducir(widget.manager.nombreDeHabilidad(k))}: ${traducir(que)}',
      ]);

  /// El precio sube la habilidad al momento. La primera vez se dice, para que
  /// nadie pague creyendo que solo la marca.
  Future<void> _comprarHabilidad(String skill) async {
    if (widget.manager.primerosPasos != null && !AppPrefs.paseVisto('comprarHabilidad')) {
      AppPrefs.setPaseVisto('comprarHabilidad', true);
      await explicar(context, 'Esto se paga', [
        'El precio sube esa habilidad al momento, sin entrenar.',
        'Si la quieres, vuelve a tocarlo. Para entrenarla, marca su casilla.',
      ]);
      return;
    }
    _recarga(() => widget.manager.buySubSkillUpgrade(skill));
  }

  Widget _filaHabilidad(String skill, int valor, Set<String> elegidas, int maximo) {
    final m = widget.manager;
    final bool marcada = elegidas.contains(skill);
    final bool puede = marcada || elegidas.length < maximo;
    final int coste = subSkillBuyCost(valor);
    final Color c = tierColor(valor);

    return Pressable(
      scale: 0.99,
      sonido: Sfx.select,
      onTap: puede
          ? () => _cambiarSeleccion(() {
                if (marcada) {
                  elegidas.remove(skill);
                } else {
                  elegidas.add(skill);
                }
              })
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          CasillaDeMarca(marcada: marcada, activa: puede),
          const SizedBox(width: 9),
          Expanded(
            flex: 5,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(
                  child: Tx(m.nombreDeHabilidad(skill),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(size: 12.5, color: marcada ? AppColors.text : AppColors.silver,
                          weight: marcada ? FontWeight.w700 : FontWeight.w400)),
                ),
                // Lo que cuenta en el deporte del que vives.
                if (_miDeporte case final Deporte d? when disciplina(d).cuenta.containsKey(skill)) ...[
                  const SizedBox(width: 5),
                  Icon(iconoDeDeporte(d), size: 14, color: AppColors.gold),
                ],
                // Los deberes de la última pelea: entrenarla rinde más.
                if (m.deberes?.cuenta(skill) ?? false) ...[
                  const SizedBox(width: 5),
                  const Icon(Icons.menu_book, size: 13, color: AppColors.gold, semanticLabel: 'Deberes'),
                ],
              ]),
              Tx(subSkillTierLabel(valor), style: AppTheme.label(size: 8.5, color: c)),
            ]),
          ),
          const SizedBox(width: 8),
          Expanded(flex: 4, child: GlowBar(value: valor / 100, color: c, height: 6)),
          const SizedBox(width: 8),
          SizedBox(width: 24, child: Tx('$valor', textAlign: TextAlign.right, style: AppTheme.stat(size: 15, color: c))),
          const SizedBox(width: 8),
          SizedBox(
            width: 58,
            child: coste < 0
                ? Tx('MÁX', textAlign: TextAlign.center, style: AppTheme.label(size: 9))
                : Pressable(
                    sonido: Sfx.coin,
                    onTap: m.money >= coste
                        ? () => _comprarHabilidad(skill)
                        : null,
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: ShapeDecoration(
                        color: m.money >= coste
                            ? AppColors.gold.withValues(alpha: 0.12)
                            : AppColors.surface,
                        shape: CorteBorder(cut: AppCut.chip,
                          side: BorderSide(
                              color: m.money >= coste
                                  ? AppColors.gold.withValues(alpha: 0.5)
                                  : AppColors.border),
                        ),
                      ),
                      child: Tx(fmtDinero(coste),
                          maxLines: 1,
                          style: AppTheme.stat(
                              size: 12, color: m.money >= coste ? AppColors.gold : AppColors.faint)),
                    ),
                  ),
          ),
        ]),
      ),
    );
  }

  Widget _listaSparring() {
    final m = widget.manager;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AppTheme.sectionHeader('Compañero de sparring'),
      // Tus compañeros de equipo sustituyen al compañero genérico.
      for (final p in [
        ...m.sparringsDelEquipo,
        // Sin equipo, el compañero de siempre (gratis).
        if (m.sparringsDelEquipo.isEmpty) availableSparringPartners.first,
        // Los de pago, los que pasan por tu gimnasio ahora (región, nivel y
        // tanda: cambian cada dos meses).
        ...m.sparringsDePagoDelGimnasio,
      ])
        OctaCard(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 8),
          border: _campSparringPartner == p ? AppTheme.skin.ink : null,
          onTap: m.money >= p.cost ? () => _recarga(() => _campSparringPartner = p) : null,
          child: Row(children: [
            MarcaDeEleccion(activa: _campSparringPartner == p),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(
                    child: Tx(p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(
                            size: 13,
                            color: m.money >= p.cost ? AppColors.text : AppColors.muted,
                            weight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 6),
                  for (int i = 0; i < p.qualityLevel; i++)
                    const Icon(Icons.star, color: AppColors.gold, size: 10),
                ]),
                Tx(p.specialty,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 11, color: AppColors.muted)),
              ]),
            ),
            const SizedBox(width: 8),
            Tx(p.cost == 0 ? 'GRATIS' : fmtDinero(p.cost),
                style: AppTheme.stat(size: 14, color: m.money >= p.cost ? AppColors.gold : AppColors.danger)),
          ]),
        ),
    ]);
  }

  /// La gente con la que entrenas: récord, liga y puesto.
  Widget _tusCompaneros() {
    final m = widget.manager;
    final List<Fighter> apadrinables = m.candidatosAAhijadoAhora;
    return OctaCard(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Tx('Tus compañeros', style: AppTheme.body(size: 12, color: AppColors.muted, weight: FontWeight.w700)),
        const SizedBox(height: 6),
        for (final f in m.equipo)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Tx(f.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w600)),
                  if (f.name == m.ahijado)
                    Tx('TU AHIJADO', style: AppTheme.label(size: 8.5, color: AppColors.gold)),
                  // Lo que vas sabiendo de él (lib/metas_de_la_gente.dart).
                  if (m.loQueSeVeDe(f) case final String q)
                    Tx(q, key: Key('sabes_${f.name}'), style: AppTheme.body(size: 11, color: AppColors.silver)),
                  // Con el botón al lado no cabe a la derecha: va debajo.
                  if (apadrinables.contains(f))
                    Tx(_lineaCompanero(f),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(size: 11.5, color: f.rank == 0 ? AppColors.gold : AppColors.muted)),
                ]),
              ),
              if (!apadrinables.contains(f)) ...[
                const SizedBox(width: 8),
                Tx(_lineaCompanero(f),
                    style: AppTheme.body(size: 11.5, color: f.rank == 0 ? AppColors.gold : AppColors.muted)),
              ],
              if (apadrinables.contains(f)) ...[
                const SizedBox(width: 8),
                SizedBox(
                  width: 84,
                  child: GhostButton(
                    label: 'Apadrinar',
                    height: 30,
                    color: AppColors.gold,
                    onPressed: () => _recarga(() => _avisoGym(m.apadrinar(f))),
                  ),
                ),
              ],
            ]),
          ),
        const SizedBox(height: 4),
        Tx(m.viveDeOtroDeporte
            ? 'Entrenan MMA en tu gimnasio y son tus sparrings gratis en el campamento.'
            : 'Son tus sparrings gratis en el campamento. Si te ofrecen pelear con uno, puedes decir que no sin castigo.',
            style: AppTheme.body(size: 11, color: AppColors.muted)),
        if (apadrinables.isNotEmpty) ...[
          const SizedBox(height: 4),
          Tx('Puedes apadrinar a uno de los jóvenes: mejora contigo cada mes, sus victorias te suben la moral '
              'y, cuando te retires, será el primero que quiera que le entrenes.',
              style: AppTheme.body(size: 11, color: AppColors.gold)),
        ],
        if (m.ahijado != null && m.ahijadoDelMundo != null && !m.equipo.any((f) => f.name == m.ahijado)) ...[
          const SizedBox(height: 4),
          Tx('Tu ahijado, ${m.ahijado}, entrena en otro gimnasio, pero sigue contando contigo.',
              style: AppTheme.body(size: 11, color: AppColors.gold)),
        ],
      ]),
    );
  }

  // Viviendo de otro deporte hay que decir de qué es ese récord: no es del tuyo.
  String _lineaCompanero(Fighter f) => '${widget.manager.viveDeOtroDeporte ? 'MMA ' : ''}${f.wins}-${f.losses}-${f.draws}  ·  ${widget.manager.ligaDeCompanero(f)}'
      '${f.rank == 0 ? '  ·  C' : (f.rank >= 1 && f.rank <= 15 ? '  ·  #${f.rank}' : '')}';

  /// Los cinturones de la pared: los tuyos y los de tu gente.
  Widget _paredDelGimnasio() {
    final m = widget.manager;
    return OctaCard(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      border: AppColors.gold.withValues(alpha: 0.35),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Icon(Icons.emoji_events, size: 16, color: AppColors.gold),
          const SizedBox(width: 8),
          Tx('LA PARED DEL GIMNASIO', style: AppTheme.label(size: 10, color: AppColors.gold)),
        ]),
        const SizedBox(height: 8),
        for (final (titulo, detalle) in m.paredDelGimnasio)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: 3, height: 30, margin: const EdgeInsets.only(right: 10), color: AppColors.gold),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Tx(titulo, style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
                  Tx(detalle, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
                ]),
              ),
            ]),
          ),
      ]),
    );
  }

  void _avisoGym(String texto) {
    if (texto.isEmpty) return;
    avisar(context, texto);
  }

  /// Gimnasio y staff.
  Widget _seccionEquipo() {
    final m = widget.manager;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: AppSpace.sm),
      AppTheme.sectionHeader('Equipo'),
      TutorialAncla(AnclaTutorial.equipo,
          child: m.playerGym != null ? _buildPlayerGymBadge(m.playerGym!) : _buildGymDropdown()),
      if (m.modoDeGimnasios != Modo.apagado) ...[
        const SizedBox(height: AppSpace.sm),
        FilaLinea(
          key: const Key('verGimnasios'),
          titulo: 'Los gimnasios del mundo',
          detalle: m.tuCasa == null ? 'Quién entrena dónde y cómo le va a cada uno' : 'El tuyo: ${estadoDelGimnasio(m.tuCasa!).$1.toLowerCase()}',
          icono: Icons.public,
          margin: EdgeInsets.zero,
          onTap: () async {
            await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => GimnasiosScreen(manager: m)));
            if (mounted) _recarga(() {});
          },
        ),
      ],
      // Con gimnasio propio, quién entrena contigo está en su centro.
      if (m.equipo.isNotEmpty && (m.playerGym == null || m.entrenador != null)) ...[
        const SizedBox(height: AppSpace.sm),
        _tusCompaneros(),
      ],
      if (m.paredDelGimnasio.isNotEmpty) ...[
        const SizedBox(height: AppSpace.sm),
        _paredDelGimnasio(),
      ],
      // Lejos, lo tuyo te espera en casa.
      if (m.mesesLejos > 0) ...[
        const SizedBox(height: AppSpace.sm),
        Tx('Tu equipo te espera en casa.', style: AppTheme.body(size: 12.5, color: AppColors.muted)),
        const SizedBox(height: AppSpace.md),
      ] else ...[
      const SizedBox(height: AppSpace.sm),
      _tuPersonal(),
      const SizedBox(height: AppSpace.md),
      if (m.modoDelEquipo != Modo.apagado && !m.entrenando && m.cuerpoTecnico.isNotEmpty)
        PanelCard(
          key: const Key('tuGente'),
          etiqueta: 'Tu gente',
          icono: Icons.diversity_3,
          children: [FilasDelEquipo(manager: m, alVolver: () => _recarga(() {}))],
        ),
      ],
      // Con gimnasio propio, la entrada es su tarjeta de arriba.
      if (m.mesesLejos == 0 && m.isProfessional && m.playerGym == null) ...[
        _buildOwnGymEntryButton(),
        const SizedBox(height: AppSpace.md),
      ],
    ]);
  }

  /// El personal que contratas aparte del gimnasio: a los que quieras.
  Widget _tuPersonal() {
    final m = widget.manager;
    return KeyedSubtree(
      key: const Key('selectorStaff'),
      child: SeccionPlegable(
        id: 'personal',
        titulo: 'Tu personal',
        icono: Icons.people,
        resumen: m.personal.isEmpty ? 'Puedes tener a varios a la vez' : m.personal.map((s) => s.name).join(' · '),
        cifra: m.personal.isEmpty ? null : '${m.personal.length}',
        children: _fichasDelPersonal(),
      ),
    );
  }

  /// Uno por ficha, con su botón. También en la app Mi equipo del móvil.
  List<Widget> _fichasDelPersonal() {
    final m = widget.manager;
    return [
      for (final s in availableStaff.skip(1))
        if (!m.noVolveria(s.name))
          FichaDeAcademia(
            icono: _iconoDelPersonal(s),
            tuyo: m.personal.contains(s),
            titulo: s.name,
            junto: Tx(s.role, style: AppTheme.body(size: 12, color: AppColors.silver)),
            detalle: s.description,
            precio: traducir(m.textoDeLaPaga(s.name)),
            boton: GhostButton(
              key: Key(m.personal.contains(s) ? 'despedir-${s.name}' : 'contratar-${s.name}'),
              label: m.personal.contains(s) ? 'Despedir' : 'Contratar',
              height: 40,
              color: m.personal.contains(s) ? AppColors.danger : AppColors.gold,
              onPressed: () => _recarga(() => m.personal.contains(s) ? m.despedirPersonal(s) : m.contratarPersonal(s)),
            ),
          ),
    ];
  }

  IconData _iconoDelPersonal(GymStaff s) => s.weightCutBonus > 0
      ? Icons.restaurant
      : s.injuryReduction > 0
          ? Icons.healing
          : s.strikingBonus > 0
              ? Icons.sports_mma
              : s.grapplingBonus > 0
                  ? Icons.sports_kabaddi
                  : s.descanso > 0
                      ? Icons.fitness_center
                      : s.quitaDudas
                          ? Icons.psychology
                          : s.estudio > 0
                              ? Icons.videocam
                              : Icons.campaign;

  Widget _seccionDieta() {
    final m = widget.manager;
    return PanelCard(
      etiqueta: t('dietPlan'),
      icono: Icons.restaurant,
      extra: kg(m.pesoNatural),
      children: [
        if (m.scheduledFight != null && m.weeksUntilFight() > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Tx('En el campamento manda la dieta del corte; esta vuelve al acabar la pelea.',
                style: AppTheme.body(size: 11.5, color: AppColors.warning)),
          ),
        for (final d in DietPlan.values)
          _opcionRadio(
            activa: m.currentDiet == d,
            titulo: d.displayName,
            precio: d.monthlyCost > 0 ? '${fmtDinero(d.monthlyCost)}/mes' : '',
            texto: d.description,
            onTap: () => _recarga(() => m.currentDiet = d),
          ),
      ],
    );
  }

  Widget _seccionVida() {
    final m = widget.manager;
    return PanelCard(
      etiqueta: t('lifestyle'),
      icono: Icons.self_improvement,
      children: [
        for (final lc in LifestyleChoice.values)
          _opcionRadio(
            activa: m.lifestyle == lc,
            titulo: lc.displayName,
            texto: lc.description,
            onTap: () => _recarga(() => m.lifestyle = lc),
          ),
      ],
    );
  }

  /// Una de varias (dieta, vida, esquina): la marca octogonal de la casa, el
  /// nombre, lo que hace y, si cuesta, el precio a la derecha.
  Widget _opcionRadio({
    required bool activa,
    required String titulo,
    required String texto,
    required VoidCallback onTap,
    String precio = '',
  }) {
    return Pressable(
      onTap: onTap,
      scale: 0.99,
      sonido: Sfx.select,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: MarcaDeEleccion(activa: activa),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(titulo,
                  style: AppTheme.body(size: 13, color: activa ? AppColors.text : AppColors.silver,
                      weight: activa ? FontWeight.w700 : FontWeight.w500)),
              Tx(texto, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            ]),
          ),
          if (precio.isNotEmpty) ...[
            const SizedBox(width: 8),
            Tx(precio, style: AppTheme.stat(size: 13, color: activa ? AppColors.gold : AppColors.silver)),
          ],
        ]),
      ),
    );
  }
}
