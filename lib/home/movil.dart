part of '../home_screen.dart';

/// El móvil del peleador. Todo lo que no es pelear ni entrenar vive aquí:
/// prensa, redes, marcas, representante, dinero y negocios (los ajustes, en la barra de arriba). Las
/// pestañas de Negocios y Social han desaparecido de la pantalla principal.
extension _Movil on _HomeScreenState {
  static const List<String> _dock = ['prensa', 'redes', 'marcas', 'banco'];

  int get _noticiasSinLeer => widget.manager.noticiasNuevas;

  int get _mencionesSinLeer {
    final m = widget.manager;
    return m.socialFeed
        .where((p) =>
            !p.isPlayer &&
            p.content.contains(m.currentFighter.name) &&
            !_dismissedMentions.contains(p))
        .length;
  }

  int get _pendientesMarcas =>
      widget.manager.pendingRenewalOffers.length +
      (widget.manager.pendingSponsorOffer != null ? 1 : 0);

  /// Globo del botón del móvil.
  int _pendientesMovil() =>
      _noticiasSinLeer + _mencionesSinLeer + _pendientesMarcas + widget.manager.mensajesSinLeer +
      widget.manager.buzonSinLeer + widget.manager.tubo.nuevosSobreTi();

  /// El móvil cambia con cada oficio. Aviso del jugador: "el móvil cambiará
  /// para cada modo, o si eres varias cosas a la vez pues tendrás más apps".
  /// El peleador tiene Imagen; el entrenador, Vídeo y Tu negocio (y no Esquina:
  /// la esquina es él); y cada negocio que lleves a la vez trae la suya.
  List<PhoneApp> _appsDeOficio() {
    final m = widget.manager;
    final v = m.segundaVida;
    void cambio() => _recarga(() {});
    return [
      if (!m.entrenando && !m.isRetired)
        PhoneApp(
          id: 'imagen', label: 'Imagen', icon: Icons.music_note,
          colors: const [Color(0xFFFF6FD8), Color(0xFFB0207F)],
          builder: (_) => AppImagen(manager: m, alCambiar: cambio),
        ),
      if (m.entrenando) ...[
        PhoneApp(
          id: 'video', label: 'Vídeo', icon: Icons.ondemand_video,
          colors: const [Color(0xFFFF6B6B), Color(0xFF9E1F2C)],
          badge: () => m.agendaDelEstablo.where((p) => !m.rivalesEstudiados.contains(p.peleador)).length,
          builder: (_) => AppVideo(manager: m, alCambiar: cambio),
        ),
        PhoneApp(
          id: 'tuGimnasio', label: 'Tu negocio', icon: Icons.store_mall_directory,
          colors: const [Color(0xFF59C3FF), Color(0xFF1E6FA8)],
          builder: (_) => AppTuGimnasio(manager: m, alCambiar: cambio),
        ),
      ],
      if (v?.promotora?.activa ?? false)
        PhoneApp(
          id: 'despacho', label: 'Despacho', icon: Icons.stadium,
          colors: const [Color(0xFFFFB347), Color(0xFFB25E00)],
          badge: () => m.rivalDelMes != null && !m.contraprogramado ? 1 : 0,
          builder: (_) => AppDespacho(manager: m, alCambiar: cambio),
        ),
      if (v?.agencia?.activa ?? false)
        PhoneApp(
          id: 'contactos', label: 'Contactos', icon: Icons.contacts,
          colors: const [Color(0xFF8C9BFF), Color(0xFF3A3FA8)],
          badge: () => m.pujas.length + m.exhibiciones.length,
          builder: (_) => AppContactos(manager: m, alCambiar: cambio),
        ),
      if (v?.mesa?.activa ?? false)
        PhoneApp(
          id: 'laMesa', label: 'La mesa', icon: Icons.mic,
          colors: const [Color(0xFFE0E0E0), Color(0xFF6A6A6A)],
          builder: (ctx) => AppAccesoAlRol(
            manager: m, rol: Rol.mesa,
            abrir: () {
              Navigator.of(ctx, rootNavigator: true).pop();
              _irAlRol(Rol.mesa);
            },
          ),
        ),
      if ((v?.promotora?.activa ?? false) || (v?.agencia?.activa ?? false))
        PhoneApp(
          id: 'cuentas', label: 'Cuentas', icon: Icons.receipt_long,
          colors: const [Color(0xFF7FD66A), Color(0xFF1F6B2A)],
          builder: (_) => AppCuentas(manager: m, alCambiar: cambio),
        ),
    ];
  }

  List<PhoneApp> _appsDelMovil() => [
        // Las del oficio, delante: lo primero que ves al abrir el móvil.
        ..._appsDeOficio(),
        // Entrenando, todo esto está en la pestaña del establo.
        if (widget.manager.entrenador != null && !widget.manager.entrenando)
          PhoneApp(
            id: 'equipo', label: 'Equipo', icon: Icons.sports,
            colors: const [Color(0xFFF6C744), Color(0xFF9A6A00)],
            badge: () => widget.manager.entrenador!.puntosLibres,
            builder: (_) => _appEquipo(),
          ),
        PhoneApp(
          id: 'buzon', label: 'Buzón', icon: Icons.inbox,
          colors: const [Color(0xFFFFD86B), Color(0xFFD98A00)],
          badge: () => widget.manager.buzonSinLeer,
          builder: (_) => AppBuzon(manager: widget.manager, alCambiar: () => _recarga(() {})),
        ),
        PhoneApp(
          id: 'mensajes', label: 'Mensajes', icon: Icons.chat_bubble,
          colors: const [Color(0xFF5BE38C), Color(0xFF1E9E52)],
          badge: () => widget.manager.mensajesSinLeer,
          builder: (_) => AppMensajes(manager: widget.manager, alCambiar: () => _recarga(() {})),
        ),
        PhoneApp(
          id: 'prensa', label: 'Prensa', icon: Icons.newspaper,
          colors: const [Color(0xFFFF8A4C), Color(0xFFD64A1E)],
          badge: () => _noticiasSinLeer,
          builder: (_) => AppPrensa(manager: widget.manager, alCambiar: () => _revision.value++),
        ),
        PhoneApp(
          id: 'redes', label: 'Redes', icon: Icons.forum,
          colors: const [Color(0xFF5AA8FF), Color(0xFF2A5FD6)],
          badge: () => _mencionesSinLeer,
          builder: (_) {
            // Que salgan todos los creadores, también en partidas de antes.
            widget.manager.asegurarCreadoresEnRedes();
            return _buildSocialTab();
          },
        ),
        // Los vídeos (lib/phone/app_tubo.dart): análisis, reacciones, MMARC.
        PhoneApp(
          id: 'tubo', label: 'Tubo', icon: Icons.play_circle_fill,
          colors: const [Color(0xFFFF8A3D), Color(0xFFC4120C)],
          badge: () => widget.manager.tubo.nuevosSobreTi(),
          pantallaCompleta: true,
          builder: (_) => AppTubo(manager: widget.manager, alCambiar: () => _revision.value++),
        ),
        PhoneApp(
          id: 'marcas', label: 'Marcas', icon: Icons.workspace_premium,
          colors: const [Color(0xFFF6C744), Color(0xFFB8860B)],
          badge: () => _pendientesMarcas,
          builder: (_) => _pagina([
            if (widget.manager.puedesHacerCampana)
              BotonDeAnuncio(
                key: const Key('campanaEnRedes'),
                titulo: 'Campaña en redes',
                descripcion: 'Más gente te sigue, y las marcas lo miran. Una vez al mes.',
                premio:
                    '+${cifraCorta(seguidoresDeCampana(widget.manager.currentFighter.socialMediaFollowers))} ${traducir('seguidores')}',
                alCobrar: () {
                  _recarga(() => widget.manager.hacerCampana());
                  _autoSave();
                },
              ),
            if (widget.manager.puedesHacerActoDeMarca)
              BotonDeAnuncio(
                key: const Key('actoDeMarca'),
                titulo: 'Acto con tus marcas',
                descripcion: 'Fotos, autógrafos y un vídeo para tus patrocinadores: te pagan una mensualidad más. '
                    'Una vez al mes.',
                premio: '+${fmtDinero(widget.manager.mensualidadDeMarcas)} de tus marcas',
                alCobrar: () {
                  int n = 0;
                  _recarga(() => n = widget.manager.hacerActoDeMarca());
                  if (n == 0) return;
                  sfx(Sfx.coin);
                  _autoSave();
                  _avisar('Tus marcas te pagan ${fmtDinero(n)} por el acto');
                },
              ),
            _buildMultiSponsorSection(),
          ]),
        ),
        PhoneApp(
          id: 'banco', label: 'Banco', icon: Icons.account_balance,
          colors: const [Color(0xFF7FD66A), Color(0xFF2F8F2A)],
          builder: (_) => _appBanco(),
        ),
        PhoneApp(
          id: 'patrimonio', label: 'Patrimonio', icon: Icons.villa,
          colors: const [Color(0xFFFFD36B), Color(0xFFB8860B)],
          builder: (_) => _appPatrimonio(),
        ),
        if (widget.manager.conVida)
        PhoneApp(
          id: 'mi-vida', label: 'Mi vida', icon: Icons.favorite,
          colors: const [Color(0xFFFF7D8E), Color(0xFFB4234E)],
          builder: (_) => MiVida(
            manager: widget.manager,
            alCambiar: () {
              _recarga(() {});
              _autoSave();
            },
          ),
        ),
        // Las promotoras de la jaula: quien vive de otro deporte tiene las suyas en Deportes.
        if (!widget.manager.viveDeOtroDeporte || widget.manager.currentLeague != null)
        PhoneApp(
          id: 'promotora', label: 'Promotora', icon: Icons.assignment,
          colors: const [Color(0xFFFF5C6C), Color(0xFFC21F3A)],
          builder: (_) => _appPromotora(),
        ),
        PhoneApp(
          id: 'agente', label: 'Agente', icon: Icons.business_center,
          colors: const [Color(0xFF6C8CFF), Color(0xFF3446C9)],
          builder: (_) => _pagina([_buildAgentSection()]),
        ),
        // Entrenando, la esquina eres tú: se lleva desde el establo.
        if (!widget.manager.entrenando)
        PhoneApp(
          id: 'esquina', label: 'Esquina', icon: Icons.groups,
          colors: const [Color(0xFF2ED1A3), Color(0xFF0E7C66)],
          builder: (_) => _appEsquina(),
        ),
        PhoneApp(
          id: 'negocios', label: 'Negocios', icon: Icons.storefront,
          colors: const [Color(0xFFFFD04D), Color(0xFFE08A00)],
          builder: (ctx) => _appNegocios(ctx),
        ),
        PhoneApp(
          id: 'clinica', label: 'Clínica', icon: Icons.local_hospital,
          colors: const [Color(0xFF4FE0D6), Color(0xFF148F9C)],
          builder: (_) => _appClinica(),
        ),
        PhoneApp(
          id: 'agenda', label: 'Agenda', icon: Icons.event,
          colors: const [Color(0xFFFF7BAC), Color(0xFFC2306B)],
          builder: (_) => _appAgenda(),
        ),
        PhoneApp(
          id: 'cartas', label: 'Cartas', icon: Icons.style,
          colors: const [Color(0xFFE8574A), Color(0xFF7A1230)],
          badge: () => widget.manager.cartas.nuevas,
          builder: (_) => CartasScreen(
            manager: widget.manager,
            alCambiar: () {
              _recarga(() {});
              _autoSave();
            },
          ),
        ),
        PhoneApp(
          id: 'logros', label: 'Logros', icon: Icons.emoji_events,
          colors: const [Color(0xFFB07CFF), Color(0xFF6B3CD6)],
          builder: (_) => _appLogros(),
        ),
        if (widget.manager.modoDeDeportes != Modo.apagado)
          PhoneApp(
            id: 'deportes', label: 'Deportes', icon: Icons.sports_martial_arts,
            colors: const [Color(0xFFFF9A5C), Color(0xFF8C2F0D)],
            badge: () => widget.manager.losDeportes.abiertas.where((s) => s.propuesta != null || s.estado == EstadoDeSolicitud.prueba).length,
            builder: (_) => DeportesScreen(manager: widget.manager, alCambiar: () => _recarga(() {})),
          ),
        PhoneApp(
          id: 'vitrina', label: 'Vitrina', icon: Icons.workspace_premium,
          colors: const [Color(0xFFFFD76A), Color(0xFF8A4B00)],
          builder: (_) => VitrinaScreen(manager: widget.manager),
        ),
        PhoneApp(
          id: 'archivo', label: 'Archivo', icon: Icons.inventory_2,
          colors: const [Color(0xFFC6CAD1), Color(0xFF6A707A)],
          builder: (_) => _appArchivo(),
        ),
        PhoneApp(
          id: 'guia', label: 'Guía', icon: Icons.menu_book,
          colors: const [Color(0xFFB4E26B), Color(0xFF5E9A1F)],
          pantallaCompleta: true,
          badge: () => widget.manager.guiaPorLeer.length,
          builder: (_) => GuiaScreen(manager: widget.manager, rapida: (_) => _TutorialSheet(entrenador: widget.manager.entrenando)),
        ),
        // Huevo de Pascua: aparece cuando se encuentra (siete toques al
        // octógono de la ficha) y ya se queda.
        if (widget.manager.unlockedAchievements.contains('vestuario'))
          PhoneApp(
            id: 'vestuario', label: 'Vestuario', icon: Icons.checkroom,
            colors: const [Color(0xFF3A3F48), Color(0xFF15171B)],
            builder: (_) => _appVestuario(),
          ),
      ];

  void _abrirMovil({String? app}) {
    final m = widget.manager;
    Tutorial.instancia.informarMovil(true);
    if (app != null) m.hasEstadoEn('app:$app');
    // La primera vez que se coge el móvil, qué es (si no va directo a una app).
    if (app == null) Tutorial.instancia.quizaPase(FaseTutorial.movil);
    Navigator.of(context)
        .push(phoneRoute(PhoneHubScreen(
          apps: _appsDelMovil(),
          dock: _dock,
          fecha: m.currentDate,
          hora: '${m.week * 2} ${const ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'][(m.month - 1).clamp(0, 11)]}',
          // Entrenando, el móvil es el del entrenador: su nombre y su cargo.
          subtitulo: m.entrenando
              ? '${m.entrenador!.nombre}  ·  ${traducir(m.entrenador!.rango)}'
              : '${m.currentFighter.name}  ·  ${m.currentFighter.followerString} seguidores',
          nombre: m.entrenando ? m.entrenador!.nombre : m.currentFighter.name,
          bateria: (100 - m.fatigue).round(),
          revision: _revision,
          appInicial: app,
          resumen: (ctx) => _resumenMovil(ctx),
          avisos: _avisosMovil,
          alAbrirApp: _alAbrirApp,
          explicarApps: m.primerosPasos != null,
        )))
        .then((_) {
      Tutorial.instancia.informarMovil(false);
      if (!mounted) return;
      setState(() {});
      _actualizarPiel();
      guardarAlAcabarDeCerrar(_autoSave);
    });
  }

  /// Abrir una app cuenta como haber visto lo que tenía pendiente.
  void _alAbrirApp(String id) {
    final m = widget.manager..hasEstadoEn('app:$id');
    if (id == 'prensa') {
      m.marcarPrensaVista();
    } else if (id == 'redes') {
      _marcarMencionesVistas();
    }
    _revision.value++;
  }

  /// Los bloques del inicio del móvil: seguidores, marcas, la próxima pelea y
  /// la última noticia. Cada uno abre su app.
  Widget _resumenMovil(BuildContext ctx) {
    final m = widget.manager;
    final f = m.currentFighter;
    Widget tocable(String app, Widget hijo) => MarcaAlApoyar(child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => PhoneHubScreen.abrirApp(ctx, app),
          child: hijo,
        ));
    if (m.entrenando) return _resumenMovilDelEntrenador(tocable);
    final s = m.scheduledFight;
    Noticia? ultima;
    for (final n in m.noticias) {
      if (n.tipo != 'breve') {
        ultima = n;
        break;
      }
    }
    ultima ??= m.noticias.firstOrNull;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Row(children: [
        Expanded(
          child: tocable(
            'redes',
            PhoneWidgetTile(
              icono: Icons.people, color: AppColors.cornerBlue,
              titulo: 'SEGUIDORES', valor: f.followerString, sub: 'Prensa ${m.pressRating}/100',
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: tocable(
            'marcas',
            PhoneWidgetTile(
              icono: Icons.payments, color: AppColors.gold,
              titulo: 'MARCAS',
              valor: '${fmtDinero(m.totalSponsorIncome)}/mes',
              sub: '${m.activeSponsors.length} de ${Manager.maxSponsorSlots} contratos',
            ),
          ),
        ),
      ]),
      if (s != null) ...[
        const SizedBox(height: 10),
        tocable(
          'agenda',
          PhoneWidgetTile(
            icono: Icons.sports_mma, color: AppColors.danger,
            titulo: m.esDiaDeTorneo ? 'PRÓXIMO TORNEO' : 'PRÓXIMA PELEA',
            valor: m.esDiaDeTorneo ? m.orgDeLaNoche!.nombre : 'vs ${s.opponent.name}',
            sub: '${s.dateString}  ·  en ${m.daysUntilFight()} días',
          ),
        ),
      ],
      if (ultima != null) ...[
        const SizedBox(height: 10),
        tocable(
          'prensa',
          PhoneWidgetTile(
            icono: Icons.newspaper, color: colorDeImportancia(ultima.importancia),
            titulo: medioDe(ultima.medio).nombre.toUpperCase(),
            valor: ultima.titular,
            sub: ultima.fecha,
            lineas: 2,
          ),
        ),
      ],
    ]);
  }

  /// Entrenando, el inicio del móvil habla del establo: cuántos son, el
  /// negocio del gimnasio y la próxima pelea de uno de los tuyos.
  Widget _resumenMovilDelEntrenador(Widget Function(String, Widget) tocable) {
    final m = widget.manager;
    final CarreraDeEntrenador e = m.entrenador!;
    final List<PeleaDelEstablo> agenda = [...m.agendaDelEstablo]..sort((a, b) => a.avance.compareTo(b.avance));
    final PeleaDelEstablo? proxima = agenda.firstOrNull;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Row(children: [
        Expanded(
          child: tocable(
            'video',
            PhoneWidgetTile(
              icono: Icons.groups, color: AppColors.gold,
              titulo: 'ESTABLO', valor: '${1 + m.companeros.length}',
              sub: '${e.victorias}-${e.derrotas} ${traducir('dirigidas')}',
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: tocable(
            'tuGimnasio',
            PhoneWidgetTile(
              icono: Icons.storefront, color: AppColors.cornerBlue,
              titulo: 'SOCIOS',
              valor: m.clasesAbiertas ? '${m.sociosAhora}' : traducir('Sin clases'),
              sub: m.clasesAbiertas ? '${fmtDinero(m.sociosAhora * kCuotaDeSocio)}/${traducir('mes')}' : traducir('Ábrelas en Tu negocio'),
            ),
          ),
        ),
      ]),
      if (proxima != null) ...[
        const SizedBox(height: 10),
        tocable(
          'video',
          PhoneWidgetTile(
            icono: Icons.sports_mma, color: AppColors.danger,
            titulo: 'PRÓXIMA PELEA DEL ESTABLO',
            valor: '${proxima.peleador} vs ${proxima.rival}',
            sub: '${traducir('en')} ${m.diasHasta(proxima)} ${traducir('días')}'
                '${m.rivalesEstudiados.contains(proxima.peleador) ? '' : '  ·  ${traducir('sin estudiar')}'}',
            lineas: 2,
          ),
        ),
      ],
    ]);
  }

  List<PhoneNotice> _avisosMovil() {
    final m = widget.manager;
    return [
      for (final o in m.pendingRenewalOffers)
        PhoneNotice('${o.sponsor.name} quiere renovar contigo', 'marcas', Icons.workspace_premium),
      for (final n in m.noticias.take(_noticiasSinLeer.clamp(0, 6)))
        PhoneNotice('${medioDe(n.medio).nombre}: ${n.titular}', 'prensa', Icons.newspaper),
    ];
  }

  Widget _pagina(List<Widget> hijos) => ListaPorPartes(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 30),
        children: hijos,
      );

  Widget _filaImporte(String texto, int valor, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Expanded(child: Tx(texto, style: AppTheme.body(size: 12.5))),
        Tx('${valor >= 0 ? '+' : ''}${fmtDinero(valor)}',
            style: AppTheme.stat(size: 14, color: color ?? (valor >= 0 ? AppColors.success : AppColors.silver))),
      ]),
    );
  }

  Widget _appBanco() {
    final m = widget.manager;
    final int academia = m.academyLevel > 0 ? [0, 800, 2000, 4500][m.academyLevel] : 0;
    final int gym = (m.currentGym == null ? 0 : m.cuotaDe(m.currentGym!)) + m.costeDeTuGimnasio;
    final int equipo = m.costeDeTuEquipo;
    final int especialistas = m.entrenando ? m.sueldosDelCuerpoTecnico : 0;
    final int medicos = costeDelServicio(m.servicioMedico);
    final int vida = m.costeDeVida;
    final int casa = m.mantenimientoDeLaCasa;
    final int documental = m.patrimonio.mesesDeRegalias > 0 ? m.patrimonio.regaliaMensual : 0;
    final List<PagoAlMes> pagos = m.consecuencias.pagos;
    final int entra = pagos.where((p) => p.alMes > 0).fold(0, (a, p) => a + p.alMes);
    final Bolsillo b = m.bolsillo;
    final int cuotas = b.deudas.where((d) => d.con != Acreedor.promotora).fold(0, (a, d) => a + d.cuota);
    final int coche = b.coche?.alMes ?? 0;
    final int aMedias = b.aMedias.fold(0, (a, x) => a + x.deEsteMes);
    final int sale = -pagos.where((p) => p.alMes < 0).fold(0, (a, p) => a + p.alMes);
    final int ingresos = m.totalSponsorIncome + academia + documental + m.sueldoDeEntrenador + entra + max(0, aMedias);
    final int gastos = m.vida.manutencion + gym + equipo + especialistas + medicos + m.currentDiet.monthlyCost + vida + casa + sale + cuotas + coche + b.papeles.alMes + max(0, -aMedias);
    return _pagina([
      TarjetaDelBanco(
        titular: m.entrenando ? (m.entrenador?.nombre ?? m.currentFighter.name) : m.currentFighter.name,
        saldo: m.money,
        ingresosMes: ingresos,
        gastosMes: gastos,
      ),
      const SizedBox(height: 14),
      if (m.modoDeEconomia != Modo.apagado) ...[
        FilaLinea(
          key: const Key('verBolsillo'),
          titulo: 'Tu bolsillo',
          detalle: m.bolsillo.deudas.isEmpty
              ? 'Cómo vives, lo que debes y en qué estás metido'
              : 'Debes ${fmtDinero(m.bolsillo.loQueDebes)}',
          icono: Icons.account_balance_wallet,
          margin: EdgeInsets.zero,
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => BolsilloScreen(manager: m, alCambiar: () => _recarga(() {}))))
              .then((_) => _recarga(() {})),
        ),
        const SizedBox(height: 14),
      ],
      Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Tx('Cada mes', style: AppTheme.body(size: 15, color: AppColors.text, weight: FontWeight.w800)),
          const SizedBox(height: 6),
          _filaImporte('Patrocinios', m.totalSponsorIncome),
          if (m.sueldoDeEntrenador > 0) _filaImporte('Entrenador', m.sueldoDeEntrenador),
          if (academia > 0) _filaImporte('Academia', academia),
          if (documental > 0) _filaImporte('Documental', documental),
          _filaImporte('Gimnasio', -gym),
          if (equipo > 0) _filaImporte('Equipo', -equipo),
          if (especialistas > 0) _filaImporte('Cuerpo técnico', -especialistas),
          if (medicos > 0) _filaImporte('Servicio médico', -medicos),
          if (m.currentDiet.monthlyCost > 0) _filaImporte('Dieta', -m.currentDiet.monthlyCost),
          _filaImporte('Coste de vida', -vida),
          if (casa > 0) _filaImporte('Tu casa', -casa),
          if (m.vida.manutencion > 0) _filaImporte('Manutención', -m.vida.manutencion),
          if (cuotas > 0) _filaImporte('Deudas', -cuotas),
          if (coche > 0) _filaImporte('Coche', -coche),
          if (b.papeles.alMes > 0) _filaImporte('Papeles', -b.papeles.alMes),
          if (aMedias != 0) _filaImporte('A medias', aMedias),
          for (final p in pagos) _filaImporte(p.concepto, p.alMes),
          const Divider(height: 14),
          _filaImporte('Balance mensual', ingresos - gastos,
              color: ingresos >= gastos ? AppColors.success : AppColors.danger),
        ]),
      ),
      if (m.cuentasDelAno.isNotEmpty) MovimientosDelAno(titulo: 'Movimientos de ${m.year}', cuentas: m.cuentasDelAno),
      if (m.cuentasAnoPasado.isNotEmpty) MovimientosDelAno(titulo: 'Movimientos de ${m.year - 1}', cuentas: m.cuentasAnoPasado),
      const SizedBox(height: 14),
      _seccionInversiones(),
    ]);
  }

  Widget _seccionInversiones() {
    final m = widget.manager;
    return _buildBusinessSection(
      title: 'Inversiones',
      sectionIcon: Icons.trending_up,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (m.activeInvestments.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Tx(t('noInvest'), style: AppTheme.body(size: 12.5, color: AppColors.muted)),
          )
        else
          for (final inv in m.activeInvestments)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tx(inv.name,
                        style: AppTheme.body(size: 13, color: inv.hasLost ? AppColors.danger : AppColors.text, weight: FontWeight.w700)),
                    Tx(inv.hasLost ? 'Perdida' : '${inv.returnLabel}  ·  quedan ${inv.monthsLeft} meses',
                        style: AppTheme.body(size: 11.5, color: inv.hasLost ? AppColors.danger : AppColors.gold)),
                  ]),
                ),
                TagChip(inv.riskLabel, color: AppColors.gold),
              ]),
            ),
        if (m.activeInvestments.length < 3 && m.activo(Sistema.inversiones)) ...[
          const Divider(height: 16),
          for (int i = 0; i < availableInvestments.length; i++)
            _filaInversion(i),
        ],
      ]),
    );
  }

  Widget _filaInversion(int i) {
    final m = widget.manager;
    final data = availableInvestments[i];
    final int coste = data['cost'] as int;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(data['name'] as String, style: AppTheme.body(size: 12.5, color: AppColors.text, weight: FontWeight.w700)),
            Tx('+${fmtDinero(data['monthlyReturn'] as int)}/mes  ·  ${data['months']} meses',
                style: AppTheme.body(size: 11, color: AppColors.muted)),
          ]),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 86,
          child: GhostButton(
            label: fmtDinero(coste),
            height: 34,
            color: m.money >= coste ? AppColors.gold : null,
            onPressed: m.money >= coste ? () => _recarga(() => _avisar(m.investMoney(i))) : null,
          ),
        ),
      ]),
    );
  }

  void _avisar(String texto) {
    avisar(context, texto);
  }

  Widget _appPromotora() {
    final m = widget.manager;
    final liga = m.currentLeague;
    final int sat = m.promoterSatisfaction;
    final Color cSat = sat >= 60 ? AppColors.success : (sat >= 30 ? AppColors.warning : AppColors.danger);
    return _pagina([
      if (liga == null)
        OctaCard(child: EmptyNote(icono: Icons.work_off, texto: t('noContract')))
      else
        OctaCard(
          cut: AppCut.hero,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx(liga.name.toUpperCase(), style: AppTheme.display(size: 20)),
            const SizedBox(height: 2),
            Tx(liga.region, style: AppTheme.body(size: 12, color: AppColors.muted)),
            const SizedBox(height: 12),
            Row(children: [
              _datoCarrera('${m.fightsLeftOnContract}', 'Quedan'),
              // Bolsa y bonus juntos: lo que cobras si ganas.
              _datoCarrera(fmtDinero(m.currentContractPurse), 'Si ganas'),
              _datoCarrera('${m.contractSize}', 'Contrato'),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: Tx('SATISFACCIÓN', style: AppTheme.label())),
              Tx(m.promoterSatisfactionLabel, style: AppTheme.body(size: 11.5, color: cSat)),
            ]),
            const SizedBox(height: 6),
            GlowBar(value: sat / 100, color: cSat, height: 7),
          ]),
        ),
      filaDeTuCasa(context, m, alVolver: () => _recarga(() {})),
      if (liga != null && m.promotoraDe(liga) != null) filaDeLasPromotoras(context, m, una: liga, alVolver: () => _recarga(() {})),
      if (liga != null && m.contrato != null) _loFirmado(m.contrato!, liga),
      filaDeLasPromotoras(context, m, alVolver: () => _recarga(() {})),
    ]);
  }

  /// Lo firmado en la mesa de negociación, término a término.
  Widget _loFirmado(Contrato c, League liga) {
    Widget linea(String etiqueta, String valor, {Color? color}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            Expanded(child: Tx(etiqueta, style: AppTheme.body(size: 12.5))),
            const SizedBox(width: 8),
            Flexible(
              child: Tx(valor,
                  textAlign: TextAlign.right, style: AppTheme.body(size: 12.5, color: color ?? AppColors.text, weight: FontWeight.w700)),
            ),
          ]),
        );
    const marcas = ['solo las suyas', 'con límites', 'libres'];
    return PanelCard(
      etiqueta: 'Lo firmado',
      icono: Icons.handshake,
      children: [
        linea('Por pelear', fmtDinero(c.bolsa)),
        linea('Si ganas, además', fmtDinero(c.bonus), color: AppColors.gold),
        if (c.escalada > 0) linea('Subida por victoria', '+${c.escalada}%'),
        if (c.taquilla > 0) linea('Taquilla', '${c.taquilla}% de tus entradas'),
        if (c.ppv > 0) linea('PPV', '${c.ppv} punto${c.ppv == 1 ? '' : 's'}'),
        if (c.patrocinio < 0)
          linea('Marca oficial', '${fmtDinero(pagoMarcaOficial(widget.manager.peleasEnLaUfa + 1))} por pelea')
        else
          linea('Tus marcas en la jaula', marcas[c.patrocinio.clamp(0, 2)]),
        if (c.campeon >= 0) linea('Cláusula de campeón', c.campeon == 1 ? 'sí' : 'no'),
        linea('Negociación exclusiva al acabar', c.exclusividad > 0 ? '${c.exclusividad} días' : 'no'),
        linea('Viaje de tu esquina', c.esquina == 0 ? 'lo pagas tú' : '${c.esquina} pagado${c.esquina == 1 ? '' : 's'}'),
        linea('Pruebas médicas', c.pruebas ? 'las paga ${liga.siglas}' : 'las pagas tú'),
        linea('Seguro de lesiones', c.seguro ? 'sí' : 'no'),
      ],
    );
  }

  Widget _appEsquina() {
    final m = widget.manager;
    return _pagina([
      PanelCard(
        etiqueta: t('cornerTeam'),
        icono: Icons.groups,
        children: [
          for (final c in availableCorners)
            if (!m.noVolveria(c.name))
            _opcionRadio(
              activa: m.currentCorner == c,
              titulo: c.name,
              precio: c.costPerFight > 0 ? m.textoDeLaPaga(c.name) : '',
              texto: c.description,
              onTap: () => _recarga(() => m.currentCorner = c),
            ),
          const SizedBox(height: 6),
          Tx(t('cornerHeals'), style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        ],
      ),
      if (m.modoDelEquipo != Modo.apagado && m.cuerpoTecnico.isNotEmpty)
        PanelCard(
          key: const Key('panelEquipoTecnico'),
          etiqueta: m.entrenando ? 'Tus ayudantes' : 'Tu gente',
          icono: Icons.diversity_3,
          children: [FilasDelEquipo(manager: m, alVolver: () => _recarga(() {}))],
        )
      else if (m.miEquipo.isNotEmpty)
        _panelEquipoTecnico(),
    ]);
  }

  /// Tu equipo técnico, con su carácter y su lealtad (lib/equipo_tecnico.dart).
  Widget _panelEquipoTecnico() {
    final m = widget.manager;
    final double f = m.factorDeTuEquipo;
    return PanelCard(
      key: const Key('panelEquipoTecnico'),
      etiqueta: m.entrenando ? 'Tus ayudantes' : 'Tu equipo técnico',
      icono: Icons.diversity_3,
      children: [
        for (final (n, rol) in m.miEquipo) ...[
          Row(children: [
            Expanded(
              child: Tx('$n  ·  $rol',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w600)),
            ),
            TagChip(nombreDelCaracter(caracterDelMiembro(n))),
          ]),
          const SizedBox(height: 4),
          GlowBar(
            value: m.estadoDe(n).lealtad / 100,
            color: m.estadoDe(n).lealtad >= 60
                ? AppColors.success
                : (m.estadoDe(n).lealtad >= 40 ? AppColors.warning : AppColors.danger),
            height: 5,
          ),
          const SizedBox(height: 2),
          Tx('${estadoDeLealtad(m.estadoDe(n).lealtad)}'
              '  ·  ${m.textoDeLaPaga(n)}',
              style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          const SizedBox(height: 10),
        ],
        Tx(f > 1
            ? 'Un equipo unido: se entrena algo mejor.'
            : (f < 1 ? 'Hay desgana en el equipo: se entrena peor.' : 'Las victorias unen al equipo; las derrotas y el dinero que no llega, lo rompen.'),
            style: AppTheme.body(size: 11.5, color: AppColors.chalk)),
      ],
    );
  }

  /// Tu carrera de entrenador: nivel, métodos, establo, pupilos y campeones.
  Widget _appEquipo() => _pagina(_panelesDelEntrenador());

  /// Lo del entrenador: su carrera, los métodos, el establo, los seminarios,
  /// el ojeo, los duelos y el legado. En la pestaña del establo
  /// ([enLaPestana]) la carrera y la lista de los tuyos ya salen arriba.
  List<Widget> _panelesDelEntrenador({bool enLaPestana = false}) {
    final m = widget.manager;
    final CarreraDeEntrenador e = m.entrenador!;
    final int? falta = e.faltaParaSubir;
    final int cupo = e.capacidadDelEstablo;
    return [
      if (!enLaPestana)
      PanelCard(
        etiqueta: '${e.rango} · nivel ${e.nivel}',
        icono: Icons.sports,
        acento: AppColors.gold,
        children: [
          Tx(e.nombre, style: AppTheme.display(size: 20)),
          Tx('${e.edad} años  ·  especialidad: ${e.especialidad.toLowerCase()}',
              style: AppTheme.body(size: 12, color: AppColors.muted)),
          const SizedBox(height: 8),
          Tx(
            '${e.victorias}-${e.derrotas} en peleas dirigidas  ·  ${e.campeones.length} '
            'campeón${e.campeones.length == 1 ? '' : 'es'}  ·  ${e.premios.length} '
            'premio${e.premios.length == 1 ? '' : 's'} de entrenador del año'
            '${e.objetivosCumplidos > 0 ? '  ·  ${e.objetivosCumplidos} objetivo${e.objetivosCumplidos == 1 ? '' : 's'} cumplido${e.objetivosCumplidos == 1 ? '' : 's'}' : ''}',
            style: AppTheme.body(size: 12.5),
          ),
          const SizedBox(height: 6),
          Tx(
              falta == null
                  ? 'Nivel máximo.'
                  : 'Te faltan $falta de experiencia para el nivel ${e.nivel + 1}. Suman las peleas que diriges, '
                      'los campeones, los premios, los objetivos de tus pupilos y las victorias de tu establo.',
              style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        ],
      ),
      PanelCard(
        key: const ValueKey('pe-metodos'),
        etiqueta: e.puntosLibres > 0 ? 'Métodos · ${e.puntosLibres} por aprender' : 'Métodos',
        icono: Icons.auto_stories,
        acento: e.puntosLibres > 0 ? AppColors.gold : null,
        children: [
          for (final mt in MetodoEntrenador.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                MarcaDeEleccion(activa: e.tiene(mt), lado: 17),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tx(nombreDelMetodo(mt),
                        style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
                    Tx(descripcionDelMetodo(mt), style: AppTheme.body(size: 11.5, color: AppColors.muted)),
                  ]),
                ),
                if (!e.tiene(mt) && e.puntosLibres > 0)
                  SizedBox(
                    width: 96,
                    child: GhostButton(
                      label: 'Aprender',
                      height: 32,
                      color: AppColors.gold,
                      onPressed: () => _recarga(() => _avisar(m.aprenderMetodo(mt))),
                    ),
                  ),
              ]),
            ),
        ],
      ),
      PanelCard(
        key: const ValueKey('pe-fichar'),
        etiqueta: enLaPestana ? 'Fichar para el establo · ${m.companeros.length}/$cupo' : 'Establo · ${m.companeros.length}/$cupo',
        icono: enLaPestana ? Icons.person_add : Icons.groups,
        children: [
          if (m.equipo.isEmpty && !enLaPestana)
            Tx('Aún no entrena nadie más contigo.', style: AppTheme.body(size: 12.5, color: AppColors.muted)),
          if (enLaPestana && m.companeros.length >= cupo)
            Tx('El establo está lleno. Sube de nivel o deja ir a alguien para fichar.',
                style: AppTheme.body(size: 12.5, color: AppColors.muted)),
          if (!enLaPestana)
          for (final f in m.equipo)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                Expanded(
                  child: Tx('${f.name}  ·  ${f.wins}-${f.losses}  ·  ${m.ligaDeCompanero(f)}'
                      '${f.rank == 0 ? '  ·  campeón' : (f.rank >= 1 && f.rank <= 15 ? '  ·  #${f.rank}' : '')}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(size: 12.5, color: f.rank == 0 ? AppColors.gold : AppColors.text)),
                ),
                SizedBox(
                  width: 86,
                  child: GhostButton(
                    label: 'Dejar ir',
                    height: 30,
                    onPressed: () => _recarga(() => _avisar(m.dejarIrDelEstablo(f.name))),
                  ),
                ),
              ]),
            ),
          if (m.companeros.length < cupo) ...[
            const SizedBox(height: 8),
            Tx('Promesas que vendrían:', style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            for (final p in m.candidatosAlEstablo(rng: Random(m.year * 100 + m.month)))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(children: [
                  Expanded(
                    child: Tx('${p.name}  ·  ${p.age} años  ·  techo ${m.techoDe(p).texto}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(size: 12.5, color: AppColors.text)),
                  ),
                  SizedBox(
                    width: 86,
                    child: GhostButton(
                      label: 'Fichar',
                      height: 30,
                      color: AppColors.gold,
                      onPressed: () => _recarga(() => _avisar(m.ficharParaElEstablo(p))),
                    ),
                  ),
                ]),
              ),
          ],
          if (e.victoriasDelEstablo + e.derrotasDelEstablo > 0) ...[
            const SizedBox(height: 6),
            Tx('Récord del establo contigo: ${e.victoriasDelEstablo}-${e.derrotasDelEstablo}',
                style: AppTheme.body(size: 12, color: AppColors.text, weight: FontWeight.w700)),
          ],
          const SizedBox(height: 6),
          Tx('Tu establo mejora contigo cada año, hace de sparring y sus cinturones cuentan como tuyos. '
              'Si cambias de gimnasio, viene contigo.',
              style: AppTheme.body(size: 11, color: AppColors.muted)),
        ],
      ),
      PanelCard(
        key: const ValueKey('pe-seminarios'),
        etiqueta: 'Seminarios',
        icono: Icons.co_present,
        children: [
          Tx(
            'Un fin de semana enseñando ${e.especialidad.toLowerCase()} en otros gimnasios: cobras según tu nombre '
            '(nivel y campeones) y ganas oficio. Uno al mes; ${m.entrenando ? 'tu pupilo entrena solo ese fin de semana.' : 'ahora no dejas a nadie solo.'}',
            style: AppTheme.body(size: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          GhostButton(
            label: m.puedeDarSeminario ? 'Dar un seminario (+${fmtDinero(m.pagoDelSeminario)})' : 'Ya diste el de este mes',
            icon: Icons.co_present,
            height: 38,
            color: m.puedeDarSeminario ? AppColors.gold : null,
            onPressed: m.puedeDarSeminario ? () => _recarga(() => _avisar(m.darSeminario())) : null,
          ),
          if (e.seminarios > 0) ...[
            const SizedBox(height: 6),
            Tx('${e.seminarios} seminario${e.seminarios == 1 ? '' : 's'} dado${e.seminarios == 1 ? '' : 's'}.',
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ],
        ],
      ),
      PanelCard(
        key: const ValueKey('pe-ojeo'),
        etiqueta: 'Ojeo',
        icono: Icons.travel_explore,
        children: [
          Tx(
            'Un viaje por torneos amateur y ligas pequeñas: vuelves con las promesas que mejor pintan, las '
            'que nadie te ofrece, y las conoces mejor. Pintar no es ser: el techo se afina con el tiempo. '
            'Cuesta ${fmtDinero(Manager.kCosteDelOjeo)} y se puede cada ${Manager.kMesesEntreOjeos} meses.',
            style: AppTheme.body(size: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          GhostButton(
            label: m.mesesParaOjear > 0 ? 'Próximo viaje en ${m.mesesParaOjear} meses' : 'Viaje de ojeo',
            icon: Icons.flight_takeoff,
            height: 38,
            color: m.mesesParaOjear > 0 ? null : AppColors.gold,
            onPressed: m.mesesParaOjear > 0 ? null : () => _recarga(() => _avisar(m.viajeDeOjeo())),
          ),
          for (final p in m.promesasOjeadas)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tx(p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
                    Tx('${p.age} años  ·  ${p.wins}-${p.losses}-${p.draws}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(size: 11.5, color: AppColors.muted)),
                    Tx('MEDIA ${p.mediaGeneral}  ·  TECHO ${m.techoDe(p).texto}',
                        style: AppTheme.label(size: 9.5, color: AppColors.gold)),
                  ]),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 80,
                  child: GhostButton(
                    label: 'Fichar',
                    height: 30,
                    color: AppColors.gold,
                    onPressed: () => _recarga(() => _avisar(m.ficharParaElEstablo(p))),
                  ),
                ),
              ]),
            ),
        ],
      ),
      if (m.duelosDeEntrenador.isNotEmpty)
        PanelCard(
          key: const ValueKey('pe-duelos'),
          etiqueta: 'Duelos',
          icono: Icons.compare_arrows,
          children: [
            Tx('Contra los entrenadores de enfrente, en las peleas de tus pupilos.',
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            const SizedBox(height: 6),
            for (final d in (m.duelosDeEntrenador.entries.toList()
                  ..sort((a, b) => (b.value[0] + b.value[1]).compareTo(a.value[0] + a.value[1])))
                .take(6))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(children: [
                  Expanded(
                    child: Tx(d.key,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(
                            size: 13,
                            color: kEntrenadoresDeElite.any((k) => k.nombre == d.key) ? AppColors.gold : AppColors.text,
                            weight: FontWeight.w600)),
                  ),
                  Tx('${d.value[0]}-${d.value[1]}',
                      style: AppTheme.stat(
                          size: 14,
                          color: d.value[0] > d.value[1]
                              ? AppColors.success
                              : (d.value[0] < d.value[1] ? AppColors.danger : AppColors.silver))),
                ]),
              ),
          ],
        ),
      if (e.historial.isNotEmpty || e.campeones.isNotEmpty || e.escuela.isNotEmpty)
        PanelCard(
          key: const ValueKey('pe-legado'),
          etiqueta: 'Tu legado',
          foto: Escena.historia,
          fotoClave: 1,
          icono: Icons.history_edu,
          children: [
            for (final h in e.historial.reversed)
              Tx('${h.nombre} (${h.desde}-${h.hasta}): ${h.victorias}-${h.derrotas}'
                  '${h.titulos > 0 ? ', ${h.titulos} título${h.titulos == 1 ? '' : 's'}' : ''} · ${h.fin}',
                  style: AppTheme.body(size: 12.5)),
            if (e.campeones.isNotEmpty) ...[
              const SizedBox(height: 6),
              Tx('Campeones: ${e.campeones.join(', ')}', style: AppTheme.body(size: 12.5, color: AppColors.gold)),
            ],
            if (e.escuela.isNotEmpty) ...[
              const SizedBox(height: 6),
              Tx('Tu escuela: ${e.escuela.join(', ')} ${e.escuela.length == 1 ? 'entrena' : 'entrenan'} ya a otros.',
                  style: AppTheme.body(size: 12.5, color: AppColors.chalk)),
            ],
          ],
        ),
    ];
  }

  Widget _appClinica() {
    final m = widget.manager;
    final f = m.currentFighter;
    final int esperaPsicologo = m.avancesParaPsicologo;
    final int costeSesion = m.tienePsicologo ? 0 : m.costeSesionPsicologo;
    return _pagina([
      PanelCard(
        etiqueta: 'La cabeza',
        icono: Icons.psychology,
        children: [
          // Dos frases del diccionario pegadas: cada una por su lado.
          Tx('${traducir(estadoMental(f))}. ${traducir(explicacionMental(f))}', style: AppTheme.body(size: 12.5)),
          const SizedBox(height: 10),
          GhostButton(
            label: esperaPsicologo > 0
                ? 'Próxima sesión en ${esperaPsicologo * 2} días'
                : (costeSesion == 0
                    ? 'Sesión con tu psicólogo'
                    : 'Sesión con el psicólogo (${fmtDinero(costeSesion)})'),
            icon: Icons.chair,
            color: esperaPsicologo == 0 && m.money >= costeSesion ? AppTheme.skin.ink : null,
            onPressed: esperaPsicologo > 0 || m.money < costeSesion
                ? null
                : () => _recarga(() => _avisar(m.sesionConPsicologo())),
          ),
          if (m.puedesPsicologoGratis) ...[
            const SizedBox(height: 10),
            BotonDeAnuncio(
              key: const Key('psicologoGratis'),
              titulo: 'Sesión gratis con el psicólogo',
              descripcion: 'La sesión te la paga el anuncio: menos dudas y algo más de moral. Una vez al mes.',
              premio: 'Sesión gratis',
              alCobrar: () {
                String texto = '';
                _recarga(() => texto = m.sesionConPsicologoGratis());
                if (texto.isEmpty) return;
                _autoSave();
                _avisar(texto);
              },
            ),
          ],
        ],
      ),
      PanelCard(
        etiqueta: 'La comisión',
        icono: Icons.gavel,
        acento: m.suspendido ? AppColors.warning : null,
        children: [
          Tx(m.suspendido ? m.textoSuspension : 'Sin suspensiones: puedes pelear.',
              style: AppTheme.body(size: 12.5, color: m.suspendido ? AppColors.warning : AppColors.text)),
          if (m.suspensionHastaAlta && m.suspensionMedica > 0) ...[
            const SizedBox(height: 10),
            GhostButton(
              label: 'Pruebas neurológicas (${fmtDinero(m.costePruebasNeurologicas)})',
              icon: Icons.psychology_alt,
              color: AppColors.warning,
              onPressed: m.money < m.costePruebasNeurologicas
                  ? null
                  : () => _recarga(() => _avisar(m.pasarPruebasNeurologicas())),
            ),
          ],
        ],
      ),
      if (f.chronicInjuries.isNotEmpty)
        PanelCard(
          etiqueta: 'Lesiones crónicas',
          icono: Icons.healing,
          acento: AppColors.danger,
          children: [
            for (int i = 0; i < f.chronicInjuries.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(children: [
                  Expanded(
                    child: Tx(f.chronicInjuries[i].displayName,
                        style: AppTheme.body(size: 12.5, color: AppColors.danger)),
                  ),
                  SizedBox(
                    width: 120,
                    child: GhostButton(
                      label: 'Operar',
                      height: 32,
                      onPressed: () => _recarga(() => _avisar(m.operarCronica(i))),
                    ),
                  ),
                ]),
              ),
            Tx('Operar cuesta ${fmtDinero(m.costeDeCirugia)} (nada con seguro) y deja de baja unas semanas; '
                'la lesión se va para siempre.',
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            const SizedBox(height: 6),
            Tx('${t('chronicCost')}${(f.chronicBurden * 5).clamp(0, 45)}${t('chronicCostTail')}',
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ],
        ),
      if ([for (final z in ZonaMarcada.values) if (seOpera(z) && m.gradoDe(z) > 0) z] case final zonas when zonas.isNotEmpty)
        PanelCard(
          key: const ValueKey('cl-cara'),
          etiqueta: 'La cara',
          icono: Icons.face,
          children: [
            for (final z in zonas)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Tx(nombreDeLaZona(z), style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
                      Tx(enQueSeNota(z, m.gradoDe(z))!, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
                      Tx('${bajaDeOperar(z) * 2} días de baja', style: AppTheme.body(size: 11, color: AppColors.chalk)),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 96,
                    child: GhostButton(
                      label: fmtDinero(costeDeOperar(z, m.gradoDe(z))),
                      height: 34,
                      color: m.money >= costeDeOperar(z, m.gradoDe(z)) ? AppColors.gold : null,
                      onPressed: m.money >= costeDeOperar(z, m.gradoDe(z)) ? () => _recarga(() => _avisar(m.operarLaCara(z))) : null,
                    ),
                  ),
                ]),
              ),
          ],
        ),
      ..._cuidarElCuerpo(),
    ]);
  }

  /// El servicio médico y los tratamientos (lib/cuerpo.dart).
  List<Widget> _cuidarElCuerpo() {
    final m = widget.manager;
    final ServicioMedico s = m.servicioMedico;
    final int rinde = (m.rendimientoDelServicio * 100).round();
    return [
      PanelCard(
        key: const ValueKey('cl-servicio'),
        etiqueta: 'Tu servicio médico',
        icono: Icons.monitor_heart,
        acento: s == ServicioMedico.ninguno ? null : AppColors.success,
        children: [
          Tx(
            s == ServicioMedico.ninguno
                ? 'Sin servicio médico: la edad y los golpes hacen su trabajo enteros.'
                : '${nombreDelServicio(s)} · ${fmtDinero(costeDelServicio(s))}/mes · rinde al $rinde%',
            style: AppTheme.body(
                size: 12.5, color: s == ServicioMedico.ninguno ? AppColors.muted : AppColors.text, weight: FontWeight.w700),
          ),
          if (s != ServicioMedico.ninguno) ...[
            const SizedBox(height: 2),
            Tx(m.efectoDelServicioEnTexto, style: AppTheme.body(size: 11.5, color: AppColors.success)),
          ],
          const SizedBox(height: 4),
          Tx('Necesita $kMesesParaConocerte meses contigo para rendir entero. Cambiar de servicio pierde la mitad de lo hecho.',
              style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          const SizedBox(height: 8),
          for (final o in ServicioMedico.values)
            if (o != s)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Tx(nombreDelServicio(o),
                          style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
                      Tx(descripcionDelServicio(o), style: AppTheme.body(size: 11.5, color: AppColors.muted)),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 96,
                    child: GhostButton(
                      label: o == ServicioMedico.ninguno ? 'Dejarlo' : '${fmtDinero(costeDelServicio(o))}/mes',
                      height: 34,
                      color: o != ServicioMedico.ninguno && m.money >= costeDelServicio(o) ? AppColors.gold : null,
                      onPressed: m.money >= costeDelServicio(o)
                          ? () => _recarga(() => _avisar(m.contratarServicio(o)))
                          : null,
                    ),
                  ),
                ]),
              ),
        ],
      ),
      PanelCard(
        key: const ValueKey('cl-tratamientos'),
        etiqueta: 'Tratamientos',
        icono: Icons.medical_services,
        children: [
          Tx('Recuperan algo de lo que la edad y los golpes se llevan. Cada vez cuestan más, y el cuerpo no da para muchos.',
              style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          const SizedBox(height: 6),
          for (final t in Tratamiento.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tx(nombreDelTratamiento(t),
                        style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
                    Tx(descripcionDelTratamiento(t), style: AppTheme.body(size: 11.5, color: AppColors.muted)),
                    Tx(m.lineaDelTratamiento(t), style: AppTheme.body(size: 11, color: AppColors.chalk)),
                  ]),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 96,
                  child: GhostButton(
                    label: m.tratamientoAgotado(t) ? 'Agotado' : fmtDinero(m.precioDe(t)),
                    height: 34,
                    color: m.puedeTratamiento(t) ? AppColors.gold : null,
                    onPressed: m.puedeTratamiento(t) ? () => _recarga(() => _avisar(m.hacerTratamiento(t))) : null,
                  ),
                ),
              ]),
            ),
        ],
      ),
    ];
  }

  // Lo que cuesta cada nivel de la academia y lo que deja al mes (los mismos
  // números que `Manager.buildAcademy`).
  static const List<int> _precioDeAcademia = [25000, 60000, 120000];
  static const List<int> _ingresoDeAcademia = [800, 2000, 4500];

  Widget _appNegocios(BuildContext ctx) {
    final m = widget.manager;
    final int nivel = m.academyLevel;
    const int precioMarca = 15000;
    final SegundaVida? v = m.segundaVida;
    final bool conAlguno =
        (v?.promotora?.activa ?? false) || (v?.agencia?.activa ?? false) || (v?.mesa?.activa ?? false);
    return _pagina([
      // Entrenando, también puedes ser promotor, mánager o comentarista: aquí
      // es donde se busca (antes solo estaba al final del Inicio).
      if (m.entrenador != null)
        _buildBusinessSection(
          title: 'Fuera del gimnasio',
          sectionIcon: Icons.business_center,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx(
                conAlguno
                    ? 'Tu promotora, tu agencia y la mesa, a la vez que entrenas.'
                    : 'Monta una promotora, una agencia de mánager o siéntate en la mesa de comentaristas, a la vez que entrenas.',
                style: AppTheme.body(size: 12.5, color: AppColors.muted)),
            const SizedBox(height: 10),
            CtaButton(
              key: const Key('negociosFueraDelGimnasio'),
              label: conAlguno ? 'Ir a tus negocios' : 'Montar una promotora o una agencia',
              icon: Icons.stadium,
              height: 48,
              siguiente: true,
              onPressed: () {
                Navigator.of(ctx, rootNavigator: true).pop();
                Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => DespuesScreen(manager: m, desdeElGimnasio: true)))
                    .then((_) => _recarga(() {}));
              },
            ),
          ]),
        ),
      _buildBusinessSection(
        title: m.viveDeOtroDeporte ? 'ACADEMIA' : t('mmaAcademy'),
        sectionIcon: Icons.school,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Tx(
              m.viveDeOtroDeporte
                  ? (nivel == 0 ? 'Sin academia. Abre una y cobra cada mes dando clases.' : 'Das clases y cobras cada mes, compitas o no.')
                  : nivel == 0 ? t('noAcademy') : 'Enseñas MMA y cobras cada mes, peleando o no.',
              style: AppTheme.body(size: 12.5, color: AppColors.muted)),
          const SizedBox(height: 10),
          // La escalera: los tres niveles, el tuyo en oro y el siguiente marcado.
          Row(children: [
            for (int n = 1; n <= 3; n++) ...[
              if (n > 1) const SizedBox(width: 6),
              Expanded(child: _escalonDeAcademia(n, nivel)),
            ],
          ]),
          const SizedBox(height: 12),
          if (nivel < 3) ...[
            _precioDeNegocio(_precioDeAcademia[nivel], m.money),
            const SizedBox(height: 8),
            CtaButton(
              key: const Key('negocioAcademia'),
              label: nivel == 0 ? 'Abrir academia' : traducir('Mejorar a nivel ${nivel + 1}'),
              icon: nivel == 0 ? Icons.school : Icons.trending_up,
              height: 48,
              onPressed: () => _recarga(() => _avisar(m.buildAcademy())),
            ),
          ] else
            const TagChip('Nivel máximo', icono: Icons.emoji_events, color: AppColors.gold),
        ]),
      ),
      _buildBusinessSection(
        title: t('personalBrand'),
        sectionIcon: Icons.verified,
        child: m.hasPersonalBrand
            ? Row(children: [
                const MarcaDeEleccion(activa: true, lado: 20),
                const SizedBox(width: 10),
                Expanded(child: Tx(t('brandRegistered'), style: AppTheme.body(size: 13, color: AppColors.success))),
              ])
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Tx(t('registerBrand'), style: AppTheme.body(size: 12.5, color: AppColors.muted)),
                const SizedBox(height: 10),
                _precioDeNegocio(precioMarca, m.money),
                const SizedBox(height: 8),
                CtaButton(
                  key: const Key('negocioMarca'),
                  label: 'Registrar marca',
                  icon: Icons.verified,
                  height: 48,
                  onPressed: m.money >= precioMarca
                      ? () => _recarga(() => _avisar(m.buildPersonalBrand()))
                      : null,
                ),
              ]),
      ),
    ]);
  }

  /// Un nivel de la academia: lo que deja al mes y lo que cuesta, o la marca
  /// de hecho si ya lo tienes.
  Widget _escalonDeAcademia(int n, int nivel) {
    final bool hecho = nivel >= n;
    final bool siguiente = nivel + 1 == n;
    final Color borde = hecho
        ? AppColors.gold.withValues(alpha: 0.75)
        : (siguiente ? AppTheme.skin.ink.withValues(alpha: 0.7) : AppColors.border);
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 8, 9, 9),
      decoration: ShapeDecoration(
        color: hecho ? Color.alphaBlend(AppColors.gold.withValues(alpha: 0.12), AppColors.card) : AppColors.card,
        shape: CorteBorder(cut: 8, side: BorderSide(color: borde, width: hecho || siguiente ? 1.4 : 1)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Tx('${traducir('Nivel')} $n',
                maxLines: 1, style: AppTheme.label(size: 9.5, color: hecho ? AppColors.gold : AppColors.muted)),
          ),
          if (hecho) const Icon(Icons.check, size: 13, color: AppColors.gold),
        ]),
        const SizedBox(height: 4),
        Text('+${fmtDinero(_ingresoDeAcademia[n - 1])}',
            maxLines: 1, style: AppTheme.stat(size: 15, color: hecho ? AppColors.gold : AppColors.text)),
        Tx('al mes', style: AppTheme.body(size: 10.5, color: AppColors.muted)),
        if (!hecho) ...[
          const SizedBox(height: 4),
          Text(fmtDinero(_precioDeAcademia[n - 1]),
              maxLines: 1, style: AppTheme.body(size: 11, color: AppColors.silver, weight: FontWeight.w700)),
        ],
      ]),
    );
  }

  /// Lo que cuesta, y lo que te falta si no llegas.
  Widget _precioDeNegocio(int precio, int dinero) => Wrap(alignment: WrapAlignment.spaceBetween, spacing: 12, runSpacing: 2, children: [
        Tx(traducir('Cuesta ${fmtDinero(precio)}'),
            style: AppTheme.body(size: 12.5, color: AppColors.text, weight: FontWeight.w700)),
        if (dinero < precio)
          Tx(traducir('Te faltan ${fmtDinero(precio - dinero)}'),
              style: AppTheme.body(size: 12, color: AppColors.warning, weight: FontWeight.w700)),
      ]);

  /// Una cifra del vestuario: el número manda, grande y con su unidad al
  /// lado; la frase, debajo.
  Widget _cifraDeVestuario(IconData icono, String cifra, String unidad, String detalle, {Color? color}) {
    final Color c = color ?? AppColors.text;
    return OctaCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
      margin: const EdgeInsets.only(bottom: 7),
      cut: 7,
      child: Row(children: [
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: Marca.tinta,
            shape: OctagonBorder(cut: 10, side: BorderSide(color: (color ?? AppColors.gold).withValues(alpha: 0.4), width: 1.2)),
          ),
          child: Icon(icono, size: 17, color: (color ?? AppColors.gold).withValues(alpha: 0.85)),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text.rich(
              TextSpan(children: [
                TextSpan(text: cifra, style: AppTheme.stat(size: 21, color: c)),
                const TextSpan(text: '  '),
                TextSpan(text: traducir(unidad), style: AppTheme.body(size: 12, color: AppColors.silver, weight: FontWeight.w600)),
              ]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 1),
            Tx(detalle, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ]),
        ),
      ]),
    );
  }

  Widget _filaAgenda(IconData icono, String titulo, String detalle, {Color? color}) {
    return OctaCard(
      padding: const EdgeInsets.all(11),
      margin: const EdgeInsets.only(bottom: 7),
      cut: 7,
      child: Row(children: [
        Icon(icono, size: 18, color: color ?? AppColors.silver),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(titulo, style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
            Tx(detalle, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ]),
        ),
      ]),
    );
  }

  /// Lo que va al calendario de la agenda.
  List<EventoDeAgenda> _eventosDeAgenda() {
    final m = widget.manager;
    final List<EventoDeAgenda> l = [];
    (int, int, int) dentroDe(int dias) {
      final int abs = (m.year * 12 + m.month - 1) * 30 + m.week * 2 - 1 + dias;
      final int mesAbs = abs ~/ 30;
      return (mesAbs ~/ 12, mesAbs % 12 + 1, abs % 30 + 1);
    }

    final s = m.scheduledFight;
    if (s != null) {
      final bool torneo = m.esDiaDeTorneo;
      l.add(EventoDeAgenda(s.targetYear, s.targetMonth, s.targetWeek * 2, torneo ? 'Torneo: ${m.orgDeLaNoche!.nombre}' : 'Pelea vs ${s.opponent.name}',
          s.sede == null ? '' : s.sede!.nombre, AppColors.danger, Icons.sports_mma));
      // En un torneo la báscula es la misma mañana.
      if (!torneo && s.targetWeek * 2 > 2) {
        l.add(EventoDeAgenda(s.targetYear, s.targetMonth, s.targetWeek * 2 - 2, 'Pesaje', 'vs ${s.opponent.name}',
            AppColors.warning, Icons.monitor_weight));
      }
    }
    final EventoProgramado? ev = m.eventoProgramado;
    if (ev != null) {
      l.add(EventoDeAgenda(ev.ano, ev.mes, ev.dia, ev.nombre, ev.ciudad, AppTheme.skin.ink, Icons.stadium));
    }
    for (final p in m.agendaDelEstablo) {
      l.add(EventoDeAgenda(p.ano, p.mes, p.semana * 2, '${p.peleador} vs ${p.rival}', p.titulo ? 'Por el título' : '',
          AppColors.cornerBlue, Icons.sports));
    }
    if (m.suspendido) {
      final (a, me, d) = dentroDe(m.diasDeSuspension);
      l.add(EventoDeAgenda(a, me, d, 'Fin de la suspensión', '', AppColors.warning, Icons.gavel));
    }
    for (final c in m.activeSponsors) {
      final (a, me, _) = dentroDe(c.monthsRemaining * 30);
      l.add(EventoDeAgenda(a, me, 30, 'Acaba el contrato con ${c.sponsor.name}', '', AppColors.gold, Icons.workspace_premium));
    }
    for (final inv in m.activeInvestments.where((i) => !i.hasLost)) {
      final (a, me, _) = dentroDe(inv.monthsLeft * 30);
      l.add(EventoDeAgenda(a, me, 30, inv.name, 'Vence la inversión', AppColors.success, Icons.trending_up));
    }
    if (m.objetivos.isNotEmpty) {
      l.add(EventoDeAgenda(m.objetivosAno, 12, 30, 'Cierre de la temporada', 'Se cuentan los objetivos', AppColors.gold, Icons.flag));
    }
    for (final c in m.loQueTieneFecha) {
      final (Color color, IconData icono) = _pintaDe(c.es);
      l.add(EventoDeAgenda(c.ano, c.mes, c.dia, c.titulo, c.detalle, color, icono));
    }
    return l;
  }

  static (Color, IconData) _pintaDe(DeQueEs e) => switch (e) {
        DeQueEs.dinero => (AppColors.warning, Icons.payments),
        DeQueEs.contrato => (AppColors.gold, Icons.assignment),
        DeQueEs.respuesta => (AppColors.cornerBlue, Icons.mark_email_unread),
        DeQueEs.vuelta => (AppColors.success, Icons.keyboard_return),
        DeQueEs.cuerpo => (AppColors.danger, Icons.healing),
        DeQueEs.permiso => (AppColors.silver, Icons.lock_open),
        DeQueEs.combate => (AppColors.danger, Icons.event),
      };

  Widget _appAgenda() {
    final m = widget.manager;
    final fechas = m.loQueTieneFecha;
    final s = m.scheduledFight;
    return _pagina([
      CalendarioDeAgenda(ano: m.year, mes: m.month, hoy: m.week * 2, eventos: _eventosDeAgenda()),
      const SizedBox(height: 14),
      if (m.objetivos.isNotEmpty) _panelObjetivos(),
      if (m.deberes != null) _panelDeberes(m.deberes!),
      if (s != null)
        _filaAgenda(Icons.sports_mma, m.esDiaDeTorneo ? 'Torneo: ${m.orgDeLaNoche!.nombre}' : 'Pelea vs ${s.opponent.name}',
            '${s.dateString}  ·  en ${m.daysUntilFight()} días${s.sede == null ? '' : '  ·  ${s.sede!.nombre}'}',
            color: AppColors.danger),
      if (m.suspendido)
        _filaAgenda(Icons.gavel, 'Suspendido', m.textoSuspension, color: AppColors.warning),
      if (m.currentLeague != null)
        _filaAgenda(
            Icons.assignment,
            'Contrato con ${m.currentLeague!.name}',
            (m.contrato?.campeon ?? -1) == 1
                ? '${traducir('Quedan ${m.fightsLeftOnContract} de ${m.contractSize} peleas')} · '
                    '${traducir('con cláusula de campeón: con el cinturón se alarga')}'
                : 'Quedan ${m.fightsLeftOnContract} de ${m.contractSize} peleas'),
      if (m.agentContract != null)
        _filaAgenda(Icons.business_center, 'Representante: ${m.currentAgent.name}',
            'Quedan ${m.agentContract!.monthsRemaining} meses'),
      for (final c in m.activeSponsors)
        _filaAgenda(Icons.workspace_premium, c.sponsor.name,
            'Quedan ${c.monthsRemaining} meses', color: AppColors.gold),
      for (final inv in m.activeInvestments.where((i) => !i.hasLost))
        _filaAgenda(Icons.trending_up, inv.name, 'Quedan ${inv.monthsLeft} meses'),
      if (fechas.isNotEmpty)
        PanelCard(etiqueta: 'Con fecha', icono: Icons.event_note, children: [
          for (final (i, c) in fechas.take(12).indexed)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 9),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(_pintaDe(c.es).$2, size: 17, color: _pintaDe(c.es).$1),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tx(c.titulo, style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
                    if (c.detalle.isNotEmpty) Tx(c.detalle, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
                  ]),
                ),
                const SizedBox(width: 8),
                Text(fechaDe(c.cuando), style: AppTheme.body(size: 12, color: AppColors.silver)),
              ]),
            ),
        ]),
      if (s == null && m.currentLeague == null && m.activeSponsors.isEmpty && fechas.isEmpty)
        const EmptyNote(icono: Icons.event, texto: 'Sin nada en el calendario. Las ofertas llegarán solas.'),
    ]);
  }

  /// Los mensajes: una fila por persona, con lo último que te ha dicho.
  /// Los objetivos del año: lo que se marca tu equipo, o tu pupilo.
  Widget _panelObjetivos() {
    final m = widget.manager;
    final MarcadorDeTemporada marcador = m.marcadorDeTemporada;
    final int hechos = m.objetivos.where((o) => o.cumplido).length;
    return PanelCard(
      etiqueta: 'Objetivos',
      icono: Icons.flag,
      acento: AppColors.gold,
      children: [
        Tx(
          m.entrenando
              ? 'Lo que quiere ${m.currentFighter.name.split(' ').first} en ${m.objetivosAno}: $hechos de ${m.objetivos.length}'
              : 'Temporada ${m.objetivosAno}: $hechos de ${m.objetivos.length} cumplidos',
          style: AppTheme.body(size: 12, color: AppColors.muted),
        ),
        const SizedBox(height: 4),
        for (final o in m.objetivos)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              if (o.fallado)
                Container(
                  width: 17,
                  height: 17,
                  alignment: Alignment.center,
                  decoration: const ShapeDecoration(
                    color: AppColors.danger,
                    shape: OctagonBorder(cut: 5),
                  ),
                  child: const Icon(Icons.close, size: 12, color: Colors.white),
                )
              else
                MarcaDeEleccion(activa: o.cumplido, lado: 17),
              const SizedBox(width: 8),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Tx(textoDelObjetivo(o, deporte: m.viveDeOtroDeporte),
                      style: AppTheme.body(
                          size: 13,
                          color: o.fallado ? AppColors.muted : AppColors.text,
                          weight: FontWeight.w700)),
                  Tx(
                    o.cumplido
                        ? 'Cumplido'
                        : (o.fallado
                            ? 'Fallado'
                            : 'Premio: ${fmtDinero(premioDelObjetivo(o.tipo, m.bolsaDeReferencia))} y reputación'),
                    style: AppTheme.body(size: 11, color: AppColors.muted),
                  ),
                ]),
              ),
              const SizedBox(width: 8),
              Tx(textoDelProgreso(o, marcador),
                  style: AppTheme.stat(size: 13, color: o.cumplido ? AppColors.success : AppColors.chalk)),
            ]),
          ),
        const SizedBox(height: 4),
        Tx(
          m.entrenando
              ? 'Si los cumple, se fía más de ti. Los que no, al cerrar el año, le pesan.'
              : 'Los que quedan sin cumplir al cerrar el año pesan en la moral.',
          style: AppTheme.body(size: 11, color: AppColors.muted),
        ),
      ],
    );
  }

  /// Lo que la esquina vio en la última pelea.
  Widget _panelDeberes(Deberes d) {
    return PanelCard(
      etiqueta: 'Deberes',
      icono: Icons.menu_book,
      children: [
        Tx(d.foco[0].toUpperCase() + d.foco.substring(1),
            style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
        Tx(d.motivo, style: AppTheme.body(size: 12, color: AppColors.muted)),
        const SizedBox(height: 4),
        Tx(
          'Entrena ${d.claves.map((k) => kSubSkillNames[k] ?? k).join(' o ')}: rinde un '
          '${((kMejoraConDeberes - 1) * 100).round()}% más. Llevas ${d.sesiones} de $kSesionesDeDeberes sesiones; '
          'quedan ${d.quedan * 2} días.',
          style: AppTheme.body(size: 12),
        ),
      ],
    );
  }

  Widget _appLogros() {
    final m = widget.manager;
    final f = m.currentFighter;
    // Cada uno ve lo de su deporte: viviendo de otro, los de MMA que no tienes
    // no salen (no los vas a conseguir).
    final Deporte? d = m.viveDeOtroDeporte ? m.deportePrincipal : null;
    bool tiene(Map<String, dynamic> def) => m.unlockedAchievements.contains(def['id']);
    // Los que se consiguen igual en cualquier deporte.
    const comunes = {'followers_100k', 'followers_1m', 'first_sponsor'};
    // Los secretos (huevos.dart) van aparte y no se ven hasta conseguirlos.
    final normales = Manager.achievementDefs
        .where((x) => x['secreto'] != true && (d == null || tiene(x) || comunes.contains(x['id'])))
        .toList();
    final secretos = Manager.achievementDefs
        .where((x) => x['secreto'] == true && (d == null || tiene(x) || x['id'] == 'vestuario'))
        .toList();

    List<InsigniaDeLogro> insignias(List<(String, String, String, bool)> l) => [
          // Primero los conseguidos, como en las consolas.
          for (final hecho in [true, false])
            for (final x in l)
              if (x.$4 == hecho) InsigniaDeLogro(id: x.$1, nombre: x.$2, descripcion: x.$3, hecho: hecho),
        ];
    List<(String, String, String, bool)> deDeporte(Deporte x, {bool soloHechos = false}) {
      final ficha = m.losDeportes.siHay(m.idDe(f), x);
      return [
        for (final l in logrosDeDeporte(x))
          if (m.unlockedAchievements.contains(l.id) || (ficha != null && l.hecho(ficha)))
            (l.id, l.nombre, l.desc, true)
          else if (!soloHechos)
            (l.id, l.nombre, l.desc, false),
      ];
    }

    final suyos = d == null ? const <(String, String, String, bool)>[] : deDeporte(d);
    final generales = [
      for (final x in normales) (x['id'] as String, x['name'] as String, x['desc'] as String, tiene(x)),
    ];
    // Lo que conseguiste en otros deportes no se pierde de vista.
    final otros = <Deporte, List<(String, String, String, bool)>>{
      for (final x in Deporte.values)
        if (x != d)
          if (deDeporte(x, soloHechos: true) case final l when l.isNotEmpty) x: l,
    };
    final todos = [...suyos, ...generales, for (final l in otros.values) ...l];
    final int hechosSecretos = secretos.where(tiene).length;
    final int titulos = d == null
        ? f.titleWins
        : (m.losDeportes.siHay(m.idDe(f), d)?.titulos.where((t) => t.puesto1).length ?? 0);
    return _pagina([
      AnilloDeLogros(
          hechos: todos.where((x) => x.$4).length, total: todos.length, secretos: hechosSecretos, totalSecretos: secretos.length),
      const SizedBox(height: 12),
      if (d == null && m.kotsTrophies > 0)
        _filaAgenda(Icons.local_fire_department,
            '${m.kotsTrophies} ${m.kotsTrophies == 1 ? 'trofeo' : 'trofeos'} K.O.T.S.',
            'Rey de la calle', color: AppColors.warning),
      if (d == null && titulos > 0)
        _filaAgenda(Icons.emoji_events,
            '$titulos ${titulos == 1 ? 'título' : 'títulos'} y ${f.titleDefenses} ${f.titleDefenses == 1 ? 'defensa' : 'defensas'}',
            'Cinturones de tu carrera', color: AppColors.gold),
      if (d != null) AppTheme.sectionHeader(disciplina(d).nombre),
      ...filasDeLogros(insignias(suyos)),
      if (d != null) AppTheme.sectionHeader('Generales'),
      ...filasDeLogros(insignias(generales)),
      for (final e in otros.entries) ...[
        AppTheme.sectionHeader(disciplina(e.key).nombre),
        ...filasDeLogros(insignias(e.value)),
      ],
      AppTheme.sectionHeader('Secretos'),
      Padding(
        padding: const EdgeInsets.only(bottom: AppSpace.sm),
        child: Tx('$hechosSecretos de ${secretos.length} encontrados',
            style: AppTheme.body(size: 12.5, color: AppColors.muted)),
      ),
      ...filasDeLogros([
        for (final def in secretos)
          InsigniaDeLogro(
            id: def['id'] as String,
            nombre: def['name'] as String,
            descripcion: def['desc'] as String,
            hecho: tiene(def),
            secreto: true,
          ),
      ]),
    ]);
  }

  /// La app escondida: lo que no sale en ninguna estadística oficial.
  Widget _appVestuario() {
    final m = widget.manager;
    final f = m.currentFighter;
    String miles(num n) =>
        n.round().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
    final int s = m.segundosEnLaJaula;
    final String jaula = s >= 3600
        ? '${s ~/ 3600} h ${(s % 3600) ~/ 60} min'
        : '${s ~/ 60} min ${s % 60} s';
    final int secretos = Manager.achievementDefs
        .where((d) => d['secreto'] == true && m.unlockedAchievements.contains(d['id']))
        .length;
    final int totalSecretos = Manager.achievementDefs.where((d) => d['secreto'] == true).length;
    return _pagina([
      Tx('Lo que no sale en ninguna estadística oficial.',
          style: AppTheme.body(size: 12.5, color: AppColors.muted)),
      const SizedBox(height: AppSpace.md),
      _cifraDeVestuario(Icons.sports_mma, miles(m.golpesDados), 'golpes lanzados',
          'En peleas profesionales. Encajados: ${miles(m.golpesRecibidos)}.'),
      _cifraDeVestuario(Icons.timer_outlined, jaula, 'en la jaula', 'Contando cada asalto.'),
      _cifraDeVestuario(Icons.directions_run, miles(m.kmCorridos), 'km corridos',
          'Calentamientos, carrera continua y escaleras del barrio.'),
      _cifraDeVestuario(Icons.water_drop_outlined, kg(m.kilosCortados), 'de agua sacados',
          'En la sauna y con plásticos, semana de pelea tras semana de pelea.'),
      _cifraDeVestuario(Icons.fitness_center, '${m.trainingSessions}', 'sesiones de entrenamiento',
          'Y ${m.pesosFalladosCarrera} ${m.pesosFalladosCarrera == 1 ? 'peso fallado' : 'pesos fallados'} en la báscula.'),
      _cifraDeVestuario(Icons.people_outline, f.followerString, 'seguidores',
          'Tu madre sigue siendo la que más comenta.'),
      _cifraDeVestuario(Icons.lock_open, '$secretos/$totalSecretos', 'secretos encontrados',
          secretos >= totalSecretos ? 'No queda nada por descubrir.' : 'Quedan cosas por descubrir.',
          color: AppColors.gold),
      AppTheme.sectionHeader('Créditos'),
      OctaCard(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const LogoDelNombre(ancho: 190),
          const SizedBox(height: 6),
          Tx(
              'Hecho en España, entre semana y a deshoras. Diseñado, escrito y probado a golpes en un '
              'emulador, pelea a pelea.\n\nGracias a quien ha llegado hasta aquí tocando donde no había '
              'que tocar.',
              style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.45)),
        ]),
      ),
    ]);
  }

  /// La memoria del deporte: quiénes se han ido mientras peleabas.
  /// Una página normal por encima de lo que haya abierto.
  void _abrirPagina(String titulo, List<Widget> hijos) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(title: Tx(titulo.toUpperCase(), style: AppTheme.display(size: 18))),
        body: ListView(padding: const EdgeInsets.fromLTRB(12, 10, 12, 30), children: hijos),
      ),
    ));
  }

  void _abrirCaraACara(CaraACara c) {
    final m = widget.manager;
    final f = m.currentFighter;
    Widget cifra(int n, String etiqueta, Color color) => Expanded(
          child: Column(children: [
            Tx('$n', style: AppTheme.stat(size: 40, color: color)),
            Tx(etiqueta, style: AppTheme.label(size: 9)),
          ]),
        );

    _abrirPagina('Cara a cara', [
      Tx(c.nombre.toUpperCase(), style: AppTheme.display(size: 24)),
      if (c.esRival) Tx('Rival', style: AppTheme.body(size: 12.5, color: AppColors.danger)),
      const SizedBox(height: AppSpace.md),
      OctaCard(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(children: [
          cifra(c.ganadas, 'GANADAS', AppColors.success),
          cifra(c.empates, 'EMPATES', AppColors.muted),
          cifra(c.perdidas, 'PERDIDAS', AppColors.danger),
        ]),
      ),
      const SizedBox(height: AppSpace.md),
      OctaCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(children: [
          for (int i = 0; i < c.peleas.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            _filaPelea(c.peleas[i]),
          ],
        ]),
      ),
      if (f.rank != 0 || c.perdidas > 0) ...[
        const SizedBox(height: AppSpace.lg),
        Builder(
          builder: (ctx) => CtaButton(
            label: 'Pedir la revancha',
            icon: Icons.replay,
            onPressed: () {
              final String respuesta = m.pedirRevancha(c.nombre);
              avisar(ctx, respuesta);
              _revision.value++;
            },
          ),
        ),
      ],
    ]);
  }

  /// Una sección del archivo aún sin nada: una línea, no un hueco grande.
  Widget _vacioDelArchivo(String texto) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 2, 4, 6),
        child: Tx(texto, style: AppTheme.body(size: 12, color: AppColors.muted)),
      );

  /// Lo que irá llegando al archivo, con su icono.
  Widget _queLlegaAlArchivo(IconData icono, String titulo, String texto) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: ShapeDecoration(
          color: AppColors.card,
          shape: CorteBorder(cut: 9, side: const BorderSide(color: AppColors.border)),
        ),
        child: Row(children: [
          Icon(icono, size: 20, color: AppColors.gold.withValues(alpha: 0.7)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(titulo, style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
              Tx(texto, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            ]),
          ),
        ]),
      );

  Widget _appArchivo() {
    final m = widget.manager;
    final leyendas = m.leyendasRetiradas;
    final List<CaraACara> caras = m.carasACara;
    // Todo vacío (una carrera que empieza): una sola nota que cuenta qué
    // irá llegando, no tres huecos iguales.
    if (m.palmares.isEmpty && caras.isEmpty && leyendas.isEmpty) {
      return _pagina([
        const SizedBox(height: AppSpace.lg),
        const EmptyNote(icono: Icons.inventory_2, texto: 'Tu archivo está vacío: la carrera acaba de empezar.'),
        const SizedBox(height: AppSpace.md),
        _queLlegaAlArchivo(Icons.emoji_events, 'Palmarés', 'Los premios de la gala de fin de año.'),
        _queLlegaAlArchivo(Icons.compare_arrows, 'Cara a cara', 'Los nombres con los que tienes historia.'),
        _queLlegaAlArchivo(Icons.history, 'Retirados', 'Los nombres importantes que cuelgan los guantes.'),
      ]);
    }
    return _pagina([
      AppTheme.sectionHeader('Palmarés'),
      if (m.palmares.isEmpty)
        _vacioDelArchivo('Los premios de la gala de fin de año aparecerán aquí.')
      else
        for (final p in m.palmares)
          FilaLinea(titulo: p.titulo, detalle: '${p.ano}', icono: Icons.emoji_events, color: AppColors.gold, onTap: null),
      const SizedBox(height: AppSpace.md),
      AppTheme.sectionHeader('Cara a cara'),
      if (caras.isEmpty)
        _vacioDelArchivo('Aquí estarán los nombres con los que tienes historia.')
      else
        for (final c in caras)
          FilaLinea(
            titulo: c.nombre,
            detalle: c.esRival ? traducir('Rival') : null,
            icono: Icons.compare_arrows,
            color: c.esRival ? AppColors.danger : AppColors.silver,
            trailing: Text('${c.ganadas}-${c.perdidas}${c.empates > 0 ? '-${c.empates}' : ''}',
                style: AppTheme.stat(
                    size: 16,
                    color: c.ganadas > c.perdidas
                        ? AppColors.success
                        : (c.ganadas < c.perdidas ? AppColors.danger : AppColors.silver))),
            onTap: () => _abrirCaraACara(c),
          ),
      const SizedBox(height: AppSpace.md),
      AppTheme.sectionHeader('Retirados'),
      if (leyendas.isEmpty)
        _vacioDelArchivo('Aún no se ha retirado ningún nombre importante.')
      else
        for (final l in leyendas.take(60))
          OctaCard(
            padding: const EdgeInsets.all(10),
            margin: const EdgeInsets.only(bottom: 6),
            cut: 7,
            child: Row(children: [
              Icon(l.fueCampeon ? Icons.emoji_events : Icons.history,
                  size: 17, color: l.fueCampeon ? AppColors.gold : AppColors.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Tx(l.nombre, style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
                  Tx('${l.liga}  ·  ${l.edad} años  ·  ${l.ano}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(size: 11, color: AppColors.muted)),
                ]),
              ),
              Tx(l.record, style: AppTheme.stat(size: 14, color: AppColors.silver)),
            ]),
          ),
    ]);
  }
}
