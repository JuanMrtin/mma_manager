// La vida fuera de la jaula (lib/despues.dart): la mesa de comentaristas, tu
// promotora y tu agencia, a la vez y junto al gimnasio si entrenas. Sin
// gimnasio, el mes se pasa aquí; entrenando, pasa con el gimnasio.
import 'dart:math';

import 'package:flutter/material.dart';

import 'anuncios.dart';
import 'mi_vida_screen.dart';
import 'tu_gente.dart';
import 'azar.dart';
import 'prensa.dart' show kMesesCortos;
import 'favoritos.dart';
import 'tienda_screen.dart';
import 'deportes_de_la_partida.dart';
import 'deportes_screen.dart';
import 'cartas_screen.dart';
import 'despues.dart';
import 'elegir_pupilo_screen.dart';
import 'fighter.dart';
import 'fighter_database.dart' show weightClasses;
import 'home_screen.dart';
import 'league.dart';
import 'main.dart';
import 'bolsillo_screen.dart';
import 'inversiones_screen.dart';
import 'economia_de_la_partida.dart';
import 'realismo_config.dart';
import 'manager.dart';
import 'metas_de_negocio.dart';
import 'oficios.dart';
import 'oficios_screen.dart';
import 'noche.dart';
import 'noche_screen.dart';
import 'phone/apps_de_oficio.dart';
import 'promotoras_screen.dart';
import 'phone/phone_hub_screen.dart';
import 'save_game.dart';
import 'sfx_service.dart';
import 'theme/app_theme.dart';
import 'traduccion/traducir.dart';
import 'theme/marca.dart';
import 'theme/sin_tiron.dart';
import 'tutorial.dart';
import 'widgets/anim.dart';
import 'widgets/cinematica_ui.dart';
import 'widgets/desplazar.dart';
import 'widgets/glow_bar.dart';
import 'widgets/imagenes_apps.dart';
import 'widgets/kit.dart';
import 'widgets/por_partes.dart';
import 'widgets/selector_de_rol.dart';
import 'widgets/tutorial_ui.dart';
import 'guia.dart';
import 'guia_screen.dart';
import 'historia_de_la_partida.dart';
import 'vitrina_screen.dart';
import 'widgets/pestanas_ui.dart';
import 'widgets/tx.dart';
import 'world_sim.dart' show ligaDeEtiqueta;

class DespuesScreen extends StatefulWidget {
  final Manager manager;

  /// Abierta desde el gimnasio: el tiempo pasa allí, no aquí.
  final bool desdeElGimnasio;

  /// El oficio con el que se abre (el selector de rol de la barra superior).
  final Rol? rolInicial;

  const DespuesScreen({super.key, required this.manager, this.desdeElGimnasio = false, this.rolInicial});

  @override
  State<DespuesScreen> createState() => _DespuesScreenState();
}

class _DespuesScreenState extends State<DespuesScreen> with GuardaAlCerrar {
  Manager get m => widget.manager;
  SegundaVida? get v => m.segundaVida;

  // El pronóstico.
  bool? _ganaA;
  MetodoPronosticado? _metodo;
  bool _teMojas = false;

  // El evento.
  int _recinto = 0;
  int _promocion = 0;

  /// Dentro de cuántos días se programa el evento.
  int _dias = 14;

  /// El peso que se mira en la plantilla.
  String? _pesoVisto;

  String _aviso = '';

  Future<void> _guardar() => SaveGame.save(m);

  Future<void> _hecho(String aviso) async {
    await _guardar();
    if (!mounted) return;
    setState(() {
      _aviso = aviso;
      // Si el oficio de esta página se ha cerrado, se vuelve al resumen.
      if (_rol != Rol.resumen && !rolesDe(m).contains(_rol)) _rol = Rol.resumen;
    });
  }

  /// El oficio que se ve. Aviso del jugador: "si eres varias cosas a la vez,
  /// que haya un selector simple y eficaz para pasar de un rol a otro".
  late Rol _rol = widget.rolInicial ?? _rolPorDefecto();

  /// La página de cada oficio (la promotora y la agencia tienen varias).
  final Map<Rol, int> _paginas = {};

  /// Las páginas con mucho dentro se parten en subpáginas, con un selector
  /// arriba. Aviso del jugador: "si algunas pestañas tienen muchas cosas puedes
  /// crear más páginas para encontrarlo todo más fácil".
  static const Map<String, List<(String, IconData)>> _subpaginasDe = {
    'promotora-1': [('Cartel', Icons.view_list), ('Promoción', Icons.campaign)],
    'promotora-2': [('Tu plantilla', Icons.groups), ('Fichar', Icons.person_add)],
    'agencia-2': [('Promesas', Icons.person_search), ('Viajes', Icons.flight)],
  };

  /// La subpágina que se ve de cada página.
  final Map<String, int> _subs = {};

  int get _pagina => (_paginas[_rol] ?? 0).clamp(0, (_paginasDe[_rol]?.length ?? 1) - 1);
  int _subDe(int pagina) => _subs['${_rol.name}-$pagina'] ?? 0;

  /// Sube al volver a lo de hoy: la lista se rehace desde arriba.
  int _vuelta = 0;

  // ── El tutorial de cada oficio (lib/tutorial.dart) ──

  /// Lo que escucha el tutorial: sube con cada cambio de esta pantalla.
  final ValueNotifier<int> _revision = ValueNotifier(0);

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _revision.value++;
  }

  @override
  void initState() {
    super.initState();
    Tutorial.instancia.adjuntar(m, _revision, inicioALaVista: () => mounted && (ModalRoute.of(context)?.isCurrent ?? true));
    Tutorial.instancia.paginaPedida.addListener(_alPedirPagina);
    WidgetsBinding.instance.addPostFrameCallback((_) => _quizaTutorial());
  }

  /// El pase del oficio que se ve, la primera vez.
  void _quizaTutorial() {
    if (!mounted) return;
    final FaseTutorial? f = _faseDe(_rol);
    if (f != null) Tutorial.instancia.quizaPaseDeOficio(f);
  }

  FaseTutorial? _faseDe(Rol r) => switch (r) {
        Rol.promotora when v?.promotora?.activa ?? false => FaseTutorial.promotora,
        Rol.agencia when v?.agencia?.activa ?? false => FaseTutorial.agencia,
        Rol.mesa when v?.mesa?.activa ?? false => FaseTutorial.mesa,
        _ => null,
      };

  void _alPedirPagina() {
    final (int, int)? x = Tutorial.instancia.paginaPedida.value;
    if (x == null || !mounted) return;
    Tutorial.instancia.paginaPedida.value = null;
    setState(() {
      _paginas[_rol] = x.$1;
      _subs['${_rol.name}-${x.$1}'] = x.$2;
      _aviso = '';
    });
  }

  /// Con un solo negocio se abre en él; con varios, o ninguno, en el resumen.
  Rol _rolPorDefecto() {
    final List<Rol> negocios = [for (final r in rolesDe(m)) if (r != Rol.gimnasio && r != Rol.peleador) r];
    return negocios.length == 1 ? negocios.single : Rol.resumen;
  }

  /// Las páginas de la promotora y de la agencia, con lo que hay en cada una.
  static const Map<Rol, List<(String, IconData, String)>> _paginasDe = {
    Rol.promotora: [
      ('Hoy', Icons.today, 'Lo que espera una decisión y cómo va tu promotora.'),
      ('Eventos', Icons.stadium, 'Monta el cartel, elige recinto y ciudad, y celebra la noche.'),
      ('Plantilla', Icons.groups, 'Tus peleadores por peso, como un ranking, y a quién fichar en cada uno.'),
      ('Empresa', Icons.business, 'Las cuentas, tu equipo, el personal y tu sitio entre las promotoras.'),
    ],
    Rol.agencia: [
      ('Hoy', Icons.today, 'Las ofertas para tus clientes y cómo va la agencia.'),
      ('Clientes', Icons.groups, 'A quién representas y qué puedes hacer por cada uno.'),
      ('Fichajes', Icons.person_search, 'Las promesas ojeadas y a quién podrías representar.'),
      ('Oficina', Icons.business_center, 'Tu comisión, tu personal y las cuentas de la agencia.'),
    ],
  };

  // ── EL MÓVIL DE LOS NEGOCIOS ─────────────────────────────────────────────
  //
  // Aviso del jugador: "el móvil cambiará para cada modo, o si eres varias
  // cosas a la vez pues tendrás más apps". Fuera de la jaula, el móvil trae el
  // diario, las cuentas, el despacho del promotor, los contactos del agente y
  // un acceso a cada uno de tus otros oficios.

  final ValueNotifier<int> _revisionMovil = ValueNotifier(0);

  @override
  void dispose() {
    Tutorial.instancia.paginaPedida.removeListener(_alPedirPagina);
    Tutorial.instancia.soltar(_revision);
    _revisionMovil.dispose();
    _revision.dispose();
    super.dispose();
  }

  int get _pendientesDelMovil =>
      ((v?.agencia?.activa ?? false) ? m.pujas.length + m.exhibiciones.length : 0) +
      ((v?.promotora?.activa ?? false) && m.rivalDelMes != null && !m.contraprogramado ? 1 : 0);

  void _abrirMovil() {
    final bool promo = v?.promotora?.activa ?? false;
    final bool agencia = v?.agencia?.activa ?? false;
    void cambio() {
      _revisionMovil.value++;
      _guardar();
    }

    PhoneApp acceso(Rol r, List<Color> colores) => PhoneApp(
          id: 'rol-${r.name}', label: nombreDelRol(r), icon: iconoDelRol(r), colors: colores,
          builder: (ctx) => AppAccesoAlRol(
            manager: m, rol: r,
            abrir: () {
              Navigator.of(ctx, rootNavigator: true).pop();
              _cambiarRol(r);
            },
          ),
        );

    final List<PhoneApp> apps = [
      PhoneApp(
        id: 'diario', label: 'Diario', icon: Icons.history_edu,
        colors: const [Color(0xFFFF8A4C), Color(0xFFD64A1E)],
        builder: (_) => AppDiario(manager: m, alCambiar: cambio),
      ),
      if (m.conVida)
        PhoneApp(
          id: 'mi-vida', label: 'Mi vida', icon: Icons.favorite,
          colors: const [Color(0xFFFF7D8E), Color(0xFFB4234E)],
          builder: (_) => MiVida(manager: m, alCambiar: cambio),
        ),
      if (m.modoDeEconomia != Modo.apagado || m.activeInvestments.isNotEmpty || m.participaciones.isNotEmpty)
        PhoneApp(
          id: 'dinero', label: 'Dinero', icon: Icons.account_balance,
          colors: const [Color(0xFF7FD66A), Color(0xFF2F8F2A)],
          badge: () => m.bolsillo.deudas.where((d) => d.impagos > 0).length,
          builder: (_) => _appDineroDeNegocios(cambio),
        ),
      if (m.modoDeDeportes != Modo.apagado)
        PhoneApp(
          id: 'deportes', label: 'Deportes', icon: Icons.sports_martial_arts,
          colors: const [Color(0xFFFF9A5C), Color(0xFF8C2F0D)],
          builder: (_) => DeportesScreen(manager: m, alCambiar: cambio),
        ),
      PhoneApp(
        id: 'logros', label: 'Trofeos', icon: Icons.emoji_events,
        colors: const [Color(0xFFB07CFF), Color(0xFF6B3CD6)],
        badge: () => m.cartas.nuevas,
        builder: (_) => Pestanas(
          clave: 'trofeos',
          pestanas: [
            if (!m.vitrina.vacia || m.modoDeHistoria != Modo.apagado)
              (id: 'vitrina', nombre: 'Vitrina', icono: Icons.workspace_premium),
            (id: 'cartas', nombre: 'Cartas', icono: Icons.style),
          ],
          cuerpo: (id) => id == 'vitrina' ? VitrinaScreen(manager: m) : CartasScreen(manager: m, alCambiar: cambio),
        ),
      ),
      PhoneApp(
        id: 'guia', label: 'Guía', icon: Icons.menu_book,
        colors: const [Color(0xFFB4E26B), Color(0xFF5E9A1F)],
        pantallaCompleta: true,
        badge: () => m.guiaPorLeer.length,
        builder: (_) => GuiaScreen(manager: m),
      ),
      if (promo || agencia)
        PhoneApp(
          id: 'cuentas', label: 'Cuentas', icon: Icons.receipt_long,
          colors: const [Color(0xFF7FD66A), Color(0xFF1F6B2A)],
          builder: (_) => AppCuentas(manager: m, alCambiar: cambio),
        ),
      if (promo)
        PhoneApp(
          id: 'despacho', label: 'Despacho', icon: Icons.stadium,
          colors: const [Color(0xFFFFB347), Color(0xFFB25E00)],
          badge: () => m.rivalDelMes != null && !m.contraprogramado ? 1 : 0,
          builder: (_) => AppDespacho(manager: m, alCambiar: cambio),
        ),
      if (agencia)
        PhoneApp(
          id: 'contactos', label: 'Contactos', icon: Icons.contacts,
          colors: const [Color(0xFF8C9BFF), Color(0xFF3A3FA8)],
          badge: () => m.pujas.length + m.exhibiciones.length,
          builder: (_) => AppContactos(manager: m, alCambiar: cambio),
        ),
      for (final r in rolesDe(m))
        if (r != _rol)
          acceso(r, switch (r) {
            Rol.mesa => const [Color(0xFFE0E0E0), Color(0xFF6A6A6A)],
            Rol.promotora => const [Color(0xFFFF5C6C), Color(0xFFC21F3A)],
            Rol.agencia => const [Color(0xFF6C8CFF), Color(0xFF3446C9)],
            _ => const [Color(0xFF2ED1A3), Color(0xFF0E7C66)],
          }),
    ];
    final Set<String> ids = {for (final a in apps) a.id};
    final List<String> dock = [
      for (final id in ['diario', 'cuentas', 'despacho', 'contactos'])
        if (ids.contains(id)) id,
    ].take(4).toList();
    final String nombre = m.currentFighter.name;
    final String hora =
        '${m.week * 2} ${const ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'][(m.month - 1).clamp(0, 11)]}';
    Navigator.of(context)
        .push(phoneRoute(PhoneHubScreen(
          apps: apps,
          dock: dock,
          nombre: nombre,
          subtitulo: [for (final r in rolesDe(m)) traducir(nombreDelRol(r))].join('  ·  '),
          fecha: m.currentDate,
          hora: hora,
          bateria: 100,
          revision: _revisionMovil,
          resumen: _resumenDelMovil,
          avisos: _avisosDelMovil,
        )))
        .then((_) {
      if (!mounted) return;
      setState(() {
        if (_rol != Rol.resumen && !rolesDe(m).contains(_rol)) _rol = Rol.resumen;
      });
      guardarAlAcabarDeCerrar(_guardar);
    });
  }

  /// La app Dinero fuera de la jaula: invertir y las deudas, como la del
  /// peleador (home/app_dinero.dart).
  Widget _appDineroDeNegocios(VoidCallback cambio) {
    final bool economia = m.modoDeEconomia != Modo.apagado;
    return Pestanas(
      clave: 'dinero',
      pestanas: [
        (id: 'invertir', nombre: 'Invertir', icono: Icons.trending_up),
        if (economia) (id: 'deudas', nombre: 'Deudas y gastos', icono: Icons.account_balance_wallet),
      ],
      cuerpo: (id) => id == 'deudas'
          ? BolsilloScreen(
              manager: m,
              incrustada: true,
              alCambiar: cambio,
              paginas: const [PaginaDelBolsillo.vives, PaginaDelBolsillo.debes],
            )
          : InversionesScreen(
              manager: m,
              incrustada: true,
              alCambiar: cambio,
              extras: [
                if (economia && m.conPatrimonio)
                  (
                    'aMedias',
                    'A medias',
                    () => BolsilloScreen(
                        manager: m, incrustada: true, alCambiar: cambio, paginas: const [PaginaDelBolsillo.aMedias]),
                  ),
              ],
            ),
    );
  }

  /// El inicio del móvil de los negocios: tu dinero y cómo va cada negocio.
  Widget _resumenDelMovil(BuildContext ctx) {
    final Promotora? p = (v?.promotora?.activa ?? false) ? v!.promotora : null;
    final Agencia? a = (v?.agencia?.activa ?? false) ? v!.agencia : null;
    Widget tocable(String app, Widget hijo) => MarcaAlApoyar(child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => PhoneHubScreen.abrirApp(ctx, app),
          child: hijo,
        ));
    return Row(children: [
      Expanded(
        child: tocable(
          (p != null || a != null) ? 'cuentas' : 'diario',
          PhoneWidgetTile(
            icono: Icons.account_balance_wallet, color: AppColors.gold,
            titulo: 'DINERO', valor: cifraCorta(m.money), sub: '${m.year}',
          ),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: p != null
            ? tocable(
                'despacho',
                PhoneWidgetTile(
                  icono: Icons.stadium, color: AppColors.cornerRed,
                  titulo: 'PROMOTORA', valor: cifraCorta(p.caja), sub: '${traducir('prestigio')} ${p.prestigio}',
                ),
              )
            : a != null
                ? tocable(
                    'contactos',
                    PhoneWidgetTile(
                      icono: Icons.handshake, color: AppColors.cornerBlue,
                      titulo: 'AGENCIA', valor: '${a.representados.length}', sub: traducir('clientes'),
                    ),
                  )
                : tocable(
                    'diario',
                    PhoneWidgetTile(
                      icono: Icons.history_edu, color: AppColors.cornerBlue,
                      titulo: 'DIARIO', valor: '${v?.diario.length ?? 0}', sub: traducir('apuntes'),
                    ),
                  ),
      ),
    ]);
  }

  List<PhoneNotice> _avisosDelMovil() => [
        if ((v?.promotora?.activa ?? false) && m.rivalDelMes != null && !m.contraprogramado)
          PhoneNotice(
              '${traducir('La')} ${m.rivalDelMes} ${traducir('monta evento en tu país el mes que viene')}', 'despacho', Icons.warning_amber),
        if (v?.agencia?.activa ?? false)
          for (final n in m.pujas.keys)
            PhoneNotice('${traducir('Pujan por')} $n', 'contactos', Icons.gavel),
        if (v?.agencia?.activa ?? false)
          for (final e in m.exhibiciones)
            PhoneNotice('${traducir('Exhibición para')} ${e.cliente}', 'contactos', Icons.sports_kabaddi),
      ];

  void _cambiarRol(Rol r) {
    if (r == Rol.gimnasio || r == Rol.peleador) {
      // Desde el gimnasio o tu carrera se vuelve atrás; si esta es la primera
      // pantalla (una partida de antes), se abre tu carrera en su lugar.
      final NavigatorState nav = Navigator.of(context);
      if (nav.canPop()) {
        nav.pop();
      } else {
        _guardar();
        nav.pushAndRemoveUntil(MaterialPageRoute(builder: (_) => HomeScreen(manager: m)), (route) => false);
      }
      return;
    }
    Tutorial.instancia.aplazarOficio();
    setState(() {
      _rol = r;
      _aviso = '';
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _quizaTutorial());
  }

  @override
  Widget build(BuildContext context) {
    final List<(String, IconData, String)>? paginas = _paginasDe[_rol];
    final int pagina = _pagina;
    Tutorial.instancia.paginaDelOficio = (pagina, _subDe(pagina));
    final _Paso? siguiente = _loSiguiente();
    final bool conMes = _rol != Rol.resumen && !widget.desdeElGimnasio && (v?.algoEnMarcha ?? false);
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        automaticallyImplyLeading: widget.desdeElGimnasio,
        backgroundColor: AppColors.bg,
        titleSpacing: widget.desdeElGimnasio ? 0 : 16,
        // Solo el rol: la página ya la dice la barra de abajo. Con el título al
        // lado, en un móvil estrecho los dos salían cortados ("RESUM…", "Fuera …").
        title: Row(children: [
          Flexible(child: ChipDeRol(manager: m, actual: _rol, conResumen: true, alElegir: _cambiarRol)),
        ]),
        bottom: _barraDelTiempo(),
        actions: [
          IconButton(
            key: const Key('movilDeNegocios'),
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 44),
            tooltip: traducir('Tu móvil'),
            icon: Badge(
              isLabelVisible: _pendientesDelMovil > 0,
              label: Text('$_pendientesDelMovil'),
              child: const Icon(Icons.smartphone, color: AppColors.silver),
            ),
            onPressed: _abrirMovil,
          ),
          IconButton(
            key: const Key('tiendaNegocios'),
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 44),
            tooltip: traducir('Tienda'),
            icon: const Icon(Icons.shopping_bag, color: AppColors.gold),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => TiendaScreen(manager: m, alUsar: () => setState(() {}))))
                .then((_) {
              if (mounted) setState(() {});
              guardarAlAcabarDeCerrar(_guardar);
            }),
          ),
          IconButton(
            key: const Key('ajustesNegocios'),
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 44),
            tooltip: traducir('Ajustes'),
            icon: const Icon(Icons.settings, color: AppColors.silver),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(
                    builder: (_) => SettingsScreen(partida: widget.manager, alCambiarIdioma: () => setState(() {}), alSalirAlMenu: _guardar)))
                .then((_) {
              if (mounted) setState(() {});
              guardarAlAcabarDeCerrar(_guardar);
            }),
          ),
          IconButton(
            key: const Key('ayudaDespues'),
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 44),
            tooltip: traducir('Cómo funciona'),
            icon: const TutorialAncla(AnclaTutorial.ayudaOficio, child: Icon(Icons.help_outline, color: AppColors.muted)),
            onPressed: _ayuda,
          ),
        ],
      ),
      body: SafeArea(
        child: KeyedSubtree(
          key: Key('rol-${_rol.name}-$pagina-${_subDe(pagina)}-$_vuelta'),
          child: switch (_rol) {
            Rol.mesa => _pestanaMesa(),
            Rol.promotora => _pestanaPromotora(pagina),
            Rol.agencia => _pestanaAgencia(pagina),
            _ => _resumen(),
          },
        ),
      ),
      bottomNavigationBar: _rol == Rol.resumen
          ? null
          : Column(mainAxisSize: MainAxisSize.min, children: [
              if (siguiente != null || conMes) _barraDeLoSiguiente(siguiente, conMes),
              if (paginas != null) TutorialAncla(AnclaTutorial.paginasOficio, child: _barraDePaginas(paginas, pagina)),
            ]),
    );
  }

  // ── LO SIGUIENTE ─────────────────────────────────────────────────────────
  //
  // Aviso del jugador: "que todos los modos scrolleen solos y te manden al
  // siguiente botón igual que el de peleador, más sencillo e intuitivo". Abajo,
  // fijo, el siguiente paso de tu oficio (te lleva a él) y pasar el mes.

  _Paso? _loSiguiente() {
    final SegundaVida? vida = v;
    if (vida == null) return null;
    switch (_rol) {
      case Rol.promotora:
        final Promotora? pr = vida.promotora;
        if (pr == null || !pr.activa || m.esNocheDeEvento) return null;
        if (_hayPendientesDeLaPromotora) {
          return const _Paso('Decidir lo pendiente', Icons.notifications_active, 0, 0, 'pendientes');
        }
        final List<String> pesos = m.pesosDeLaPromotora;
        if (pesos.isEmpty) return const _Paso('Abrir una categoría', Icons.add, 2, 0, 'selectorDePesos');
        final String? corto = pesos.where((w) => m.disponiblesEnElPeso(w) < 2).firstOrNull;
        if (corto != null) {
          return _Paso('${traducir('Fichar en')} ${traducir(nombrePeso(corto)).toLowerCase()}', Icons.person_add, 2, 1,
              'fichajes', peso: corto);
        }
        if (m.eventoProgramado != null) return null;
        if (pr.cartel.isEmpty) return const _Paso('Montar el cartel', Icons.view_list, 1, 0, 'anadirPelea');
        return const _Paso('Programar el evento', Icons.event_available, 1, 0, 'celebrarEvento');
      case Rol.agencia:
        final Agencia? ag = vida.agencia;
        if (ag == null || !ag.activa) return null;
        if (ag.ofertas.isNotEmpty) {
          return _Paso('Responder las ofertas', Icons.sports_mma, 0, 0, 'oferta-${ag.ofertas.first.cliente}');
        }
        if (ag.representados.isEmpty) {
          return m.representables().isEmpty
              ? const _Paso('Viajar a ojear', Icons.flight, 2, 1, 'viajesDeOjeo')
              : const _Paso('Buscar a quién representar', Icons.person_search, 2, 0, 'representables');
        }
        final Set<String> conPelea = {for (final o in [...ag.pactadas, ...ag.ofertas]) o.cliente};
        if (ag.representados.entries.any((e) => e.value.mesesSinPelear >= 3 && !conPelea.contains(e.key))) {
          return const _Paso('Buscar pelea a tus clientes', Icons.groups, 1, 0, 'representados');
        }
        return null;
      case Rol.mesa:
        final MesaDeComentarista? mesa = vida.mesa;
        if (mesa == null || !mesa.activa || mesa.narradaEsteMes) return null;
        return const _Paso('Narrar la estelar', Icons.mic, 0, 0, 'estelar');
      default:
        return null;
    }
  }

  bool get _hayPendientesDeLaPromotora =>
      p.ofertaDeTele != null || p.ofertaDePatrocinio != null || p.ofertasDeFuera.isNotEmpty || m.pendientesDeRenovar.isNotEmpty;

  Widget _barraDeLoSiguiente(_Paso? paso, bool conMes) {
    return TutorialAncla(
      AnclaTutorial.loSiguiente,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        decoration: const BoxDecoration(
          color: AppColors.bg,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(children: [
          if (paso != null)
            Expanded(
              flex: conMes ? 6 : 1,
              child: conMes
                  ? GhostButton(
                      key: const Key('loSiguiente'), label: paso.texto, icon: paso.icono, height: 46, onPressed: () => _irA(paso))
                  : CtaButton(
                      key: const Key('loSiguiente'),
                      label: paso.texto,
                      icon: paso.icono,
                      height: 46,
                      siguiente: true,
                      onPressed: () => _irA(paso)),
            ),
          if (paso != null && conMes) const SizedBox(width: 8),
          if (conMes)
            Expanded(
              flex: 5,
              child: CtaButton(
                key: const Key('pasarMes'),
                label: m.algoDeHoy == AlgoDeHoy.nocheDelEvento ? 'Vivir la noche' : 'Pasar el mes',
                icon: m.algoDeHoy == AlgoDeHoy.nocheDelEvento ? Icons.stadium : Icons.calendar_month,
                height: 46,
                onPressed: _pasarMes,
              ),
            ),
        ]),
      ),
    );
  }

  /// Lleva al paso: su página y subpágina, y lo trae a la vista.
  void _irA(_Paso paso) {
    sfx(Sfx.select);
    Haptics.seleccion();
    final bool mismaPagina = _pagina == paso.pagina && _subDe(paso.pagina) == paso.sub;
    setState(() {
      _paginas[_rol] = paso.pagina;
      _subs['${_rol.name}-${paso.pagina}'] = paso.sub;
      if (paso.peso != null) _pesoVisto = paso.peso;
      _aviso = '';
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _traer(paso.clave, mismaPagina ? 0 : 1));
  }

  /// Busca lo que tenga la clave y lo trae a la vista. La lista construye por
  /// adelantado lo que hay debajo (`cacheExtent`), así que suele estar.
  void _traer(String clave, [int espera = 0, int veces = 30]) {
    if (!mounted) return;
    if (espera > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _traer(clave, espera - 1, veces));
      return;
    }
    Element? hallado;
    void mirar(Element e) {
      if (hallado != null) return;
      if (e.widget.key == Key(clave)) {
        hallado = e;
        return;
      }
      e.visitChildren(mirar);
    }

    (context as Element).visitChildren(mirar);
    if (hallado != null) return aLaVista(hallado!);
    // Aún no le ha tocado prepararse (AlcancePorPartes): al fotograma siguiente.
    if (veces > 0) {
      WidgetsBinding.instance
        ..addPostFrameCallback((_) => _traer(clave, 0, veces - 1))
        ..ensureVisualUpdate();
    }
  }

  /// Tras pasar el mes, si llega algo que decidir, a Hoy y arriba: como el
  /// Inicio del modo peleador.
  void _aLoNuevo() {
    final bool hay = switch (_rol) {
      Rol.promotora => (v?.promotora?.activa ?? false) &&
          (_hayPendientesDeLaPromotora || m.avisosDeLaPromotora.any((x) => x.$1)),
      Rol.agencia => (v?.agencia?.activa ?? false) && (a.ofertas.isNotEmpty || m.crisisDeClientes.isNotEmpty),
      _ => false,
    };
    if (!hay) return;
    setState(() {
      _paginas[_rol] = 0;
      _vuelta++;
    });
  }

  /// Las páginas de un oficio abajo, como la navegación del modo peleador.
  Widget _barraDePaginas(List<(String, IconData, String)> paginas, int actual) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(children: [
            for (final (i, (nombre, icono, _)) in paginas.indexed)
              Expanded(
                child: CeldaNav(
                  key: Key('pagina-$nombre'),
                  icono: icono,
                  texto: nombre,
                  activa: i == actual,
                  onTap: () {
                    sfx(Sfx.select);
                    setState(() {
                      // La que ya está puesta: al principio, como en el gimnasio.
                      if (i == actual) _vuelta++;
                      _paginas[_rol] = i;
                      _aviso = '';
                    });
                  },
                ),
              ),
          ]),
        ),
      ),
    );
  }

  /// Las subpáginas de una página, arriba: una cinta por cada una.
  Widget _selectorDeSub(int pagina) {
    final List<(String, IconData)>? subs = _subpaginasDe['${_rol.name}-$pagina'];
    if (subs == null) return const SizedBox.shrink();
    final int actual = _subDe(pagina);
    return TutorialAncla(
      AnclaTutorial.subpaginas,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpace.md),
        child: Row(children: [
          for (final (i, (nombre, icono)) in subs.indexed) ...[
            Expanded(
              // Llena su mitad; si el texto no cabe (inglés, letra grande), se
              // encoge en vez de desbordar.
              child: LayoutBuilder(
                builder: (_, caja) => FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: caja.maxWidth),
                    child: ChipCinta(
                      key: Key('sub-$nombre'),
                      nombre,
                      icono: icono,
                      elegida: i == actual,
                      onTap: () {
                        if (i == actual) return;
                        sfx(Sfx.select);
                        setState(() {
                          _subs['${_rol.name}-$pagina'] = i;
                          _aviso = '';
                        });
                      },
                    ),
                  ),
                ),
              ),
            ),
            if (i < subs.length - 1) const SizedBox(width: 8),
          ],
        ]),
      ),
    );
  }

  /// Para qué sirve la página, en una línea, arriba del todo.
  Widget _paraQue(int pagina) {
    final String? texto = _paginasDe[_rol]?[pagina].$3;
    if (texto == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: Tx(texto, style: AppTheme.body(size: 12, color: AppColors.muted)),
    );
  }

  /// Lo que necesita atención, arriba del todo de la página de hoy. Sin nada
  /// pendiente, una línea verde.
  Widget _avisos(List<(bool, String)> avisos) =>
      TutorialAncla(AnclaTutorial.avisosOficio, margen: kMargenDeTarjeta, child: _avisosSinAncla(avisos));

  Widget _avisosSinAncla(List<(bool, String)> avisos) {
    if (avisos.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpace.md),
        child: Row(children: [
          const Icon(Icons.check_circle, size: 16, color: AppColors.success),
          const SizedBox(width: 8),
          Expanded(
            child: Tx('Todo en orden: nada que no pueda esperar.',
                style: AppTheme.body(size: 12.5, color: AppColors.success)),
          ),
        ]),
      );
    }
    final bool urgente = avisos.any((x) => x.$1);
    return PanelCard(
      key: const Key('avisos'),
      etiqueta: 'Necesita atención',
      icono: Icons.notifications_active,
      acento: urgente ? AppColors.danger : AppColors.warning,
      children: [
        for (final (u, t) in avisos)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(u ? Icons.error : Icons.warning_amber, size: 16, color: u ? AppColors.danger : AppColors.warning),
              const SizedBox(width: 8),
              Expanded(child: Tx(t, style: AppTheme.body(size: 12.5, color: AppColors.text))),
            ]),
          ),
      ],
    );
  }

  /// Pasar el mes, si el tiempo se lleva desde aquí (sin gimnasio).
  List<Widget> _bloqueDelMes() {
    final SegundaVida? vida = v;
    // En las páginas de un oficio el botón va fijo abajo: aquí, lo que trae.
    if (_rol != Rol.resumen && !widget.desdeElGimnasio) {
      if (vida == null || !vida.algoEnMarcha) return const [];
      return [Tx(_queTraeElMes(), style: AppTheme.body(size: 11.5, color: AppColors.muted))];
    }
    if (widget.desdeElGimnasio) {
      return [
        Tx('El tiempo pasa con el gimnasio: cada mes la mesa, la promotora y la agencia siguen su curso.',
            style: AppTheme.body(size: 12, color: AppColors.muted)),
      ];
    }
    if (vida == null || !vida.algoEnMarcha) return const [];
    return [
      CtaButton(key: const Key('pasarMes'), label: 'Pasar el mes', icon: Icons.calendar_month, onPressed: _pasarMes),
      const SizedBox(height: 6),
      Tx(_queTraeElMes(), style: AppTheme.body(size: 11.5, color: AppColors.muted)),
    ];
  }

  /// Cómo funciona cada oficio.
  static const List<(String, List<(String, String)>)> _guia = [
      ('El tiempo', [
        ('Pasar el mes', 'Sin gimnasio, el mes pasa cuando tú lo dices. Entrenando, pasa con el gimnasio.'),
      ]),
      ('La mesa', [
        ('Narrar y mojarse', 'Cada mes narras la estelar de tu cadena: aciertos contra las casas dan credibilidad; fallar con el gran favorito la quita. Con credibilidad te renuevan o te sube una cadena mayor.'),
      ]),
      ('Tu promotora', [
        ('La caja', 'Es de la empresa: de ella salen bolsas, recinto, producción, oficina, equipo, personal y tu sueldo. El banco presta con intereses. Si cierra el mes con más de 20K en rojo, quiebra.'),
        ('Tus categorías', 'Eliges en qué pesos montas peleas y puedes abrir más. En Plantilla ves cada peso como un ranking de tu promotora: el campeón y, debajo, por racha y récord.'),
        ('Fichar', 'Firman por interés: tu prestigio frente a su nivel, tu nombre, pelear en casa y el dinero. Al lado de cada uno ves por cuánto firma; negociando eliges bolsa y peleas. "Completar hasta cuatro" llena un peso de una vez. Tu gente (establo, representados, ojeados, ganadores de tus series) pelea para ti.'),
        ('El título', 'Quien encadena tres victorias contigo (dos con el cinturón vacante) pide pelear por él; si no se lo das, se impacienta. Un campeón que lleva medio año sin defender enfada a la afición.'),
        ('Contratos', 'Cada peleador firma varias peleas. Al acabar pide renovar, más si gana o tiene el cinturón; tu abogado puede hacerlo por ti. Sin pelear se enfrían y piden irse.'),
        ('Ciudades', 'Cada ciudad tiene su público, sus precios y su comisión atlética. Fuera pagas viajes y, la primera vez, la licencia. Algunos gobiernos pagan por acogerte si tienes nombre.'),
        ('Tele, PPV y marcas', 'Llegan con el prestigio. La tele paga por evento y exige un número al año; con una plataforma o una gran cadena, tus grandes noches van en PPV.'),
        ('Series de aspirantes', 'Veladas baratas de promesas sin contrato: los que ganan quieren firmar contigo.'),
        ('Crecer', 'El prestigio sube llenando recintos, con la tele, el PPV, los cinturones y las guerras; las grandes vendrán a por tus estrellas. Con años y cabeza, puedes superar a la UFA.'),
      ]),
      ('Tu agencia', [
        ('Ofertas y bolsas', 'A tus representados les llegan ofertas (o las buscas tú). Pedir más puede subir la bolsa o hacer que la retiren. La pelea se disputa en su mes y cobras tu comisión.'),
        ('Hacer carrera', 'Campaña por el título para un top 3, patrocinadores, campamentos de élite, rondas de medios y buscarles una promotora mayor.'),
        ('Que estén contentos', 'Sin pelear se enfrían. Al acabar el contrato renuevan si están contentos; si no, otra agencia se los lleva.'),
        ('Ojear', 'Viaja a ojear o pon ojeadores fijos: te mandan promesas con su techo estimado.'),
      ]),
  ];

  Future<void> _ayuda() => showModalBottomSheet<void>(
        context: context,
        backgroundColor: AppColors.surface,
        isScrollControlled: true,
        builder: (ctx) => SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.85),
            child: ListView(
              key: const Key('guiaDespues'),
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              children: [
                Tx('CÓMO FUNCIONA', style: AppTheme.display(size: 20)),
                if (_faseDe(_rol) case final FaseTutorial f) ...[
                  const SizedBox(height: 10),
                  GhostButton(
                    key: const Key('repetirTutorialOficio'),
                    label: 'Ver el tutorial de este modo',
                    icon: Icons.school,
                    height: 40,
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      Tutorial.instancia.repetirOficio(f);
                    },
                  ),
                ],
                for (final (titulo, items) in _guia) ...[
                  const SizedBox(height: 12),
                  Tx(titulo.toUpperCase(), style: AppTheme.label(size: 11, color: AppTheme.skin.ink)),
                  for (final (t, d) in items) ...[
                    const SizedBox(height: 6),
                    Tx(t, style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
                    Tx(d, style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.35)),
                  ],
                ],
              ],
            ),
          ),
        ),
      );

  /// Una página. Lo que acaba de pasar se queda arriba, se esté donde se esté.
  Widget _lista(List<Widget> hijos, {Key? key}) => Column(children: [
        if (_aviso.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 9, 4, 9),
            decoration: const BoxDecoration(
              color: AppColors.cardHigh,
              border: Border(bottom: BorderSide(color: AppColors.warning, width: 1.5)),
            ),
            child: Row(children: [
              const Icon(Icons.campaign, size: 17, color: AppColors.warning),
              const SizedBox(width: 9),
              Expanded(
                child: Tx(_aviso,
                    key: const Key('avisoDespues'), style: AppTheme.body(size: 12.5, color: AppColors.text, height: 1.35)),
              ),
              IconButton(
                key: const Key('cerrarAviso'),
                tooltip: traducir('Cerrar'),
                visualDensity: VisualDensity.compact,
                onPressed: () => setState(() => _aviso = ''),
                icon: const Icon(Icons.close, size: 17, color: AppColors.muted),
              ),
            ]),
          ),
        Expanded(
          child: PistaDeMas(
            // Lo de debajo se construye antes de llegar: "lo siguiente" lo
            // encuentra para traerlo a la vista. Con el tutorial, ya: enfoca
            // lo que haga falta; si no, de a poco (la página sale al momento).
            child: AlcancePorPartes(
              alAbrir: Tutorial.instancia.activo ? 2500 : 120,
              hasta: 2500,
              builder: (_, alcance) => ListView(
                key: key,
                cacheExtent: alcance,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                children: hijos,
              ),
            ),
          ),
        ),
      ]);

  // ── Resumen ──────────────────────────────────────────────────────────────

  Widget _resumen() {
    final SegundaVida? vida = v;
    final bool puedeEntrenar = !m.entrenando && !(m.entrenador?.retirado ?? false) && m.isProfessional;
    return _lista(key: const Key('despuesLista'), [
      _cabecera(),
      if (m.hijoPorEntrenar != null) _tuHijoQuierePelear(),
      PanelCard(
        etiqueta: 'Tus oficios',
        icono: Icons.work,
        children: [
          _filaOficio(
            Icons.mic,
            'Comentarista',
            vida?.mesa?.activa ?? false
                ? '${_siglas(vida!.mesa!.cadena)} · ${traducir('credibilidad')} ${vida.mesa!.credibilidad}'
                : null,
            () => _empezar(m.empezarComoComentarista),
            key: const Key('serComentarista'),
            sinPoder: m.cadenaPara(vida?.fama ?? m.famaDeRetirado) == null ? 'Ninguna cadena busca comentaristas.' : null,
          ),
          _filaOficio(
            Icons.stadium,
            'Promotor',
            vida?.promotora?.activa ?? false
                ? '${vida!.promotora!.siglas} · ${traducir('caja')} ${fmtDinero(vida.promotora!.caja)}'
                : null,
            () => _empezar(m.empezarComoPromotor),
            key: const Key('montarPromotora'),
            sinPoder: m.motivoParaNoPromotor,
          ),
          _filaOficio(
            Icons.handshake,
            'Mánager',
            vida?.agencia?.activa ?? false ? '${vida!.agencia!.representados.length} ${traducir('representados')}' : null,
            () => _empezar(m.empezarComoManager),
            key: const Key('serManager'),
          ),
          _filaOficio(
            Icons.sports,
            'Entrenador',
            m.entrenando ? '${traducir('Entrenas a')} ${m.currentFighter.name}' : null,
            puedeEntrenar
                ? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ElegirPupiloScreen(manager: m)))
                : null,
            sinPoder: m.entrenador?.retirado ?? false ? 'Ya colgaste la pizarra.' : null,
            accion: 'Elegir pupilo',
          ),
        ],
      ),
      ..._bloqueDelMes(),
      const SizedBox(height: AppSpace.md),
      _diario(),
      if (!widget.desdeElGimnasio && !m.entrenando) ...[
        const SizedBox(height: 8),
        GhostButton(label: 'Terminar la partida', icon: Icons.flag, onPressed: _terminar),
      ],
    ]);
  }

  String _siglas(String acr) => availableLeagues.where((l) => l.acronym == acr).map((l) => l.siglas).firstOrNull ?? acr;

  String _queTraeElMes() {
    final SegundaVida vida = v!;
    final List<String> l = [
      if (vida.mesa?.activa ?? false)
        vida.mesa!.narradaEsteMes
            ? traducir('La estelar ya está narrada.')
            : traducir('Si no narras la estelar, la narras sin mojarte.'),
      if (vida.promotora?.activa ?? false)
        '${traducir('Gastos fijos de la promotora')}: '
            '${fmtDinero(kGastosDeOficina + costeDelEquipo(vida.promotora!.equipo) + vida.promotora!.sueldoPropio)}.',
      if (vida.agencia?.activa ?? false) traducir('Cobras la comisión de los que peleen.'),
    ];
    return l.join(' ');
  }

  Widget _filaOficio(IconData icono, String titulo, String? estado, VoidCallback? empezar,
      {Key? key, String? sinPoder, String accion = 'Empezar'}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Icon(icono, size: 20, color: estado != null ? AppTheme.skin.ink : AppColors.muted),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(titulo, style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
            Tx(estado ?? sinPoder ?? 'Aún no.',
                maxLines: 2,
                style: AppTheme.body(size: 11.5, color: estado != null ? AppColors.success : AppColors.muted)),
          ]),
        ),
        if (estado == null) ...[
          const SizedBox(width: 8),
          SizedBox(
            width: 112,
            child: GhostButton(key: key, label: accion, height: 36, onPressed: sinPoder == null ? empezar : null),
          ),
        ],
      ]),
    );
  }

  /// Empiezas un oficio y vas a él.
  Future<void> _empezar(void Function() como) async {
    final Set<Rol> antes = rolesDe(m).toSet();
    como();
    final Rol? nuevo = rolesDe(m).where((r) => !antes.contains(r)).firstOrNull;
    if (nuevo != null) _rol = nuevo;
    await _hecho('');
    WidgetsBinding.instance.addPostFrameCallback((_) => _quizaTutorial());
  }

  Future<void> _pasarMes() async {
    // La noche de hoy no se salta: avanzar lleva a vivirla.
    if (m.algoDeHoy == AlgoDeHoy.nocheDelEvento) return _vivirLaNoche();
    // Día a día: si llega la noche de tu evento, se para ahí para vivirla.
    final int mes = m.month;
    for (int i = 0; i < 20 && m.month == mes && !m.esNocheDeEvento; i++) {
      m.avanzarDosDias();
    }
    setState(() {
      _ganaA = null;
      _metodo = null;
      _teMojas = false;
    });
    await _hecho('');
    if (!mounted) return;
    // Lo que se ve como una escena (la boda, un hijo, el salón de la fama).
    await verCinesPendientes(context, m.cinesPendientes);
    if (!mounted) return;
    if (m.esNocheDeEvento) return _vivirLaNoche();
    if (m.pendingEvent != null) {
      // La vida sigue aunque ya no pelees (lib/historias_de_casa.dart).
      await ensenarDecision(context, m);
      await _hecho('');
      if (!mounted) return;
    }
    _aLoNuevo();
    await _pausa(kAnuncioAlPasarElMes);
  }

  /// Una pausa del negocio: a veces, un anuncio a pantalla completa.
  Future<void> _pausa(int probabilidad) async {
    if (++m.pausasVividas <= kPausasSinAnuncios) return;
    await AdService.showInterstitialIfNeeded(context, probabilidad: probabilidad);
  }

  Widget _cabecera() {
    return OctaCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(children: [
        Icon(Icons.person, color: AppTheme.skin.ink, size: 28),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(m.tuNombreDeSiempre.toUpperCase(),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 18)),
            const SizedBox(height: 2),
            Tx('${traducir('Año')} ${m.year}, ${traducir('mes')} ${m.month}',
                style: AppTheme.body(size: 12, color: AppColors.muted)),
          ]),
        ),
        const SizedBox(width: 10),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Tx(fmtDinero(m.money),
              style: AppTheme.stat(size: 18, color: m.money >= 0 ? AppColors.success : AppColors.danger)),
          Tx('${traducir('Fama')} ${v?.fama ?? m.famaDeRetirado}',
              style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        ]),
      ]),
    );
  }

  Widget _diario() {
    final SegundaVida? vida = v;
    if (vida == null || vida.diario.isEmpty) return const SizedBox.shrink();
    return PanelCard(
      etiqueta: 'Lo último',
      icono: Icons.history,
      acento: AppColors.silver,
      children: [
        for (final l in vida.diario.take(10))
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Tx(l, style: AppTheme.body(size: 12.5, color: AppColors.silver)),
          ),
      ],
    );
  }

  Future<bool> _confirmar(String titulo, String texto) async {
    final bool? si = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Tx(titulo, style: AppTheme.display(size: 22)),
        content: Tx(texto, style: AppTheme.body(size: 13.5)),
        actions: [
          BotonesDeDialogo(
            no: 'No',
            alNo: () => Navigator.of(ctx).pop(false),
            si: 'Sí',
            claveSi: const Key('confirmarSi'),
            alSi: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    return si == true;
  }

  Future<void> _terminar() async {
    if (!await _confirmar('¿TERMINAS?', 'Se acaba la partida: cierras lo que tengas en marcha y vuelves al menú.')) {
      return;
    }
    m.dejarLaSegundaVida();
    await SaveGame.delete();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
        context, MaterialPageRoute(builder: (_) => const MainMenuScreen()), (route) => false);
  }

  /// Un botón de elección: marcado, con la línea de color.
  Widget _opcion(String titulo, String? detalle, bool marcada, VoidCallback? onTap, {Key? key}) {
    final Color c = onTap == null ? AppColors.faint : (marcada ? AppTheme.skin.ink : AppColors.border);
    return Pressable(
      key: key,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
        decoration: ShapeDecoration(
          color: marcada ? Color.alphaBlend(AppTheme.skin.primary.withValues(alpha: 0.28), AppColors.card) : AppColors.card,
          shape: CorteBorder(cut: 9, side: BorderSide(color: marcada ? c : AppColors.border, width: marcada ? 1.5 : 1)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Tx(titulo,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.body(
                  size: 12.5, color: onTap == null ? AppColors.faint : AppColors.text, weight: FontWeight.w700)),
          if (detalle != null)
            Tx(detalle,
                maxLines: 3, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 11, color: AppColors.muted)),
        ]),
      ),
    );
  }

  String _record(Fighter f) => '${f.wins}-${f.losses}-${f.draws}';

  String _ligaDe(Fighter f) => _siglas(ligaDeEtiqueta(f.leagueTag) ?? '');

  // ── La mesa ──────────────────────────────────────────────────────────────

  Widget _pestanaMesa() {
    final MesaDeComentarista mesa = v!.mesa!;
    if (!mesa.activa) {
      return _lista([
        PanelCard(
          etiqueta: 'Fuera de la mesa',
          icono: Icons.mic_off,
          acento: AppColors.warning,
          children: [
            Tx(mesa.fin!, style: AppTheme.body(size: 13.5, color: AppColors.text)),
            const SizedBox(height: 6),
            Tx('${traducir('Pronósticos')}: ${mesa.aciertos} ${traducir('aciertos')}, ${mesa.fallos} ${traducir('fallos')}',
                style: AppTheme.body(size: 12.5, color: AppColors.silver)),
            const SizedBox(height: 12),
            GhostButton(
              label: 'Buscar otra cadena',
              icon: Icons.mic,
              onPressed: () async {
                final String? t = m.buscarOtraCadena();
                await _hecho(t ?? 'Ninguna cadena te quiere ya en su mesa.');
              },
            ),
          ],
        ),
      ]);
    }
    return _lista(key: const Key('listaMesa'), [
      TutorialAncla(AnclaTutorial.mesaCredibilidad, margen: kMargenDeTarjeta, child: PanelCard(
        etiqueta: 'Tu mesa',
        foto: Escena.prensa,
        fotoClave: 1,
        icono: Icons.mic,
        extra: _siglas(mesa.cadena),
        children: [
          Row(children: [
            _cifraDeMesa('Aciertos', '${mesa.aciertos}', AppColors.success),
            _cifraDeMesa('Fallos', '${mesa.fallos}', mesa.fallos > mesa.aciertos ? AppColors.danger : AppColors.text),
            _cifraDeMesa('Por evento', fmtDinero(mesa.sueldo), AppColors.gold),
          ]),
          const SizedBox(height: 12),
          MiniMeter(
            label: 'Credibilidad',
            valor: '${mesa.credibilidad}',
            fraccion: mesa.credibilidad / 100,
            color: _colorDeMedidor(mesa.credibilidad),
            icono: Icons.verified,
          ),
          const SizedBox(height: 10),
          MiniMeter(
            label: 'Con la promotora',
            valor: '${mesa.relacion}',
            fraccion: mesa.relacion / 100,
            color: _colorDeMedidor(mesa.relacion),
            icono: Icons.handshake,
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: TagChip(
              traducir(mesa.eventosQueQuedan == 1
                  ? 'Queda 1 evento de contrato'
                  : 'Quedan ${mesa.eventosQueQuedan} eventos de contrato'),
              icono: Icons.event_note,
              color: mesa.eventosQueQuedan <= 2 ? AppColors.warning : AppColors.silver,
            ),
          ),
        ],
      )),
      if (mesa.narradaEsteMes)
        const OctaCard(child: EmptyNote(icono: Icons.check, texto: 'La estelar de este mes ya está narrada.'))
      else
        TutorialAncla(AnclaTutorial.mesaEstelar,
            margen: kMargenDeTarjeta, child: KeyedSubtree(key: const Key('estelar'), child: _estelar(mesa))),
      TarjetaDelOficio(m, Camino.mesa, alCambiar: _hecho),
      _metas(OficioDeMeta.mesa),
      if (m.puedesHacerViralTuNarracion)
        BotonDeAnuncio(
          key: const Key('clipDeLaMesa'),
          titulo: 'Tu narración, viral',
          descripcion: 'Un clip de tu mejor narración da la vuelta a las redes: más gente se fía de lo que dices. '
              'Una vez al mes.',
          premio: '+$kCredibilidadPorClip ${traducir('de credibilidad')}',
          alCobrar: () async {
            final int n = m.hacerViralTuNarracion();
            await _hecho(n > 0 ? '${traducir('Tu narración, viral')}: +$n ${traducir('de credibilidad')}' : '');
          },
        ),
      if (m.puedesIrDeInvitado)
        BotonDeAnuncio(
          key: const Key('invitadoEnOtroPrograma'),
          titulo: 'Invitado en otro programa',
          descripcion: 'Otro programa de deportes te quiere de invitado para analizar la semana. '
              'Cobras lo mismo que por un evento. Una vez al mes.',
          premio: '+${fmtDinero(mesa.sueldo)}',
          alCobrar: () async {
            final int n = m.irDeInvitado();
            await _hecho(n > 0 ? '${traducir('Invitado en otro programa')}: +${fmtDinero(n)}' : '');
          },
        ),
      if (m.puedesComerConLaPromotora)
        BotonDeAnuncio(
          key: const Key('comidaConLaPromotora'),
          titulo: 'Comida con la promotora',
          descripcion: 'Comes con la gente de la promotora que retransmites: se fían de ti y te dan mejores noches. '
              'Una vez al mes.',
          premio: '+$kRelacionPorComidaDeMesa ${traducir('con la promotora')}',
          alCobrar: () async {
            final int n = m.comerConLaPromotora();
            await _hecho(n > 0 ? '${traducir('Comida con la promotora')}: +$n ${traducir('con la promotora')}' : '');
          },
        ),
      const SizedBox(height: 8),
      GhostButton(
        label: 'Dejar la mesa',
        onPressed: () async {
          if (!await _confirmar('¿DEJAS LA MESA?', 'Dejas la mesa de comentaristas.')) return;
          m.dejarLaMesa();
          await _hecho('');
        },
      ),
      const SizedBox(height: AppSpace.md),
      ..._bloqueDelMes(),
    ]);
  }

  /// Una cifra de la mesa: aciertos, fallos, sueldo.
  Widget _cifraDeMesa(String rotulo, String valor, Color color) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Tx(rotulo, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.label(size: 9.5, color: AppColors.muted)),
          const SizedBox(height: 2),
          Text(valor, maxLines: 1, style: AppTheme.stat(size: 20, color: color)),
        ]),
      );

  /// Rojo si va mal, verde si va bien y el color de la casa en medio.
  Color _colorDeMedidor(int v) =>
      v < 35 ? AppColors.danger : (v >= 70 ? AppColors.success : AppTheme.skin.ink);

  Widget _estelar(MesaDeComentarista mesa) {
    final PeleaComentada? p = mesa.proxima ?? m.proximaPeleaComentada();
    final Fighter? a = p == null ? null : m.delMundo(p.a), b = p == null ? null : m.delMundo(p.b);
    if (p == null || a == null || b == null) {
      return const OctaCard(child: EmptyNote(icono: Icons.event_busy, texto: 'Este mes no hay estelar que narrar.'));
    }
    final bool listo = _ganaA != null && _metodo != null;
    return PanelCard(
      key: const Key('estelarComentada'),
      etiqueta: 'La estelar',
      icono: Icons.sports_mma,
      extra: nombrePeso(p.peso),
      acento: p.titulo ? AppColors.gold : null,
      children: [
        if (p.titulo) ...[
          const Align(alignment: Alignment.centerLeft, child: TagChip('Por el título', color: AppColors.gold)),
          const SizedBox(height: 8),
        ],
        Tx('¿Quién gana?', style: AppTheme.label(size: 10.5, color: AppColors.muted)),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(
            child: _opcion(a.name, '${_record(a)} · ${traducir(comoLeVen(p.pA))}', _ganaA == true,
                () => setState(() => _ganaA = true),
                key: const Key('pronosticoA')),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _opcion(b.name, '${_record(b)} · ${traducir(comoLeVen(1 - p.pA))}', _ganaA == false,
                () => setState(() => _ganaA = false)),
          ),
        ]),
        const SizedBox(height: 10),
        Tx('¿Cómo?', style: AppTheme.label(size: 10.5, color: AppColors.muted)),
        const SizedBox(height: 6),
        Row(children: [
          for (final mt in MetodoPronosticado.values) ...[
            Expanded(
              child: _opcion(nombreDelMetodoPronosticado(mt), null, _metodo == mt, () => setState(() => _metodo = mt),
                  key: Key('metodo_${mt.name}')),
            ),
            if (mt != MetodoPronosticado.values.last) const SizedBox(width: 6),
          ],
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Interruptor(
            value: _teMojas,
            onChanged: (x) => setState(() => _teMojas = x),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Tx('Mojarte en directo: si aciertas, el doble de credibilidad; si fallas, el doble de palos.',
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ),
        ]),
        const SizedBox(height: 8),
        CtaButton(
          key: const Key('narrarPelea'),
          label: 'Narrar la pelea',
          icon: Icons.mic,
          onPressed: listo ? _narrar : null,
        ),
        if (!listo) ...[
          const SizedBox(height: 6),
          Tx('Elige ganador y cómo acaba.', style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        ],
      ],
    );
  }

  Future<void> _narrar() async {
    final PeleaNarrada? r = m.narrarPelea(ganaA: _ganaA!, metodo: _metodo!, teMojas: _teMojas);
    setState(() {
      _ganaA = null;
      _metodo = null;
      _teMojas = false;
    });
    await _hecho('');
    if (!mounted || r == null) return;
    sfx(r.acertaste ? Sfx.success : Sfx.tap);
    if (r.acertaste) Haptics.hito();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Tx(
            r.clavasteElMetodo
                ? '¡LO CLAVASTE!'
                : r.acertaste
                    ? 'ACERTASTE'
                    : 'FALLASTE',
            style: AppTheme.display(size: 22, color: r.acertaste ? AppColors.success : AppColors.danger)),
        content: SizedBox(
          width: 320,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx('${r.ganador} ${traducir('gana a')} ${r.perdedor}', style: AppTheme.body(size: 14, weight: FontWeight.w700)),
            Tx('${traducir(nombreDelMetodoPronosticado(r.metodo))}, ${traducir('asalto')} ${r.asalto}',
                style: AppTheme.body(size: 12.5, color: AppColors.silver)),
            if (r.momento != null) ...[
              const SizedBox(height: 8),
              Tx('«${r.momento!.trim()}»', maxLines: 4, style: AppTheme.body(size: 12, color: AppColors.muted)),
            ],
            const SizedBox(height: 10),
            Tx('${r.credibilidad >= 0 ? '+' : ''}${r.credibilidad} ${traducir('de credibilidad')}',
                style: AppTheme.stat(size: 16, color: r.credibilidad >= 0 ? AppColors.success : AppColors.danger)),
            if (r.renovacion != null) ...[
              const SizedBox(height: 10),
              Tx(r.renovacion!, style: AppTheme.body(size: 13, color: AppColors.warning)),
            ],
            const SizedBox(height: 14),
            CtaButton(label: 'Seguir', onPressed: () => Navigator.of(ctx).pop()),
          ]),
        ),
      ),
    );
    // Las decisiones dan que hablar: a veces te preguntan en directo.
    if (!mounted ||
        !(v?.mesa?.activa ?? false) ||
        r.metodo != MetodoPronosticado.decision ||
        nuevoAzar().nextInt(100) >= 40) {
      return;
    }
    final bool? sinPelos = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Tx('EN DIRECTO', style: AppTheme.display(size: 22)),
        content: SizedBox(
          width: 320,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx('La decisión deja dudas y el presentador te pregunta en directo qué te ha parecido la puntuación de los jueces.',
                style: AppTheme.body(size: 13.5)),
            const SizedBox(height: 14),
            CtaButton(label: 'Decir lo que piensas', onPressed: () => Navigator.of(ctx).pop(true)),
            const SizedBox(height: 8),
            GhostButton(label: 'Ser diplomático', onPressed: () => Navigator.of(ctx).pop(false)),
          ]),
        ),
      ),
    );
    if (sinPelos == null) return;
    await _hecho(m.opinarEnDirecto(sinPelos: sinPelos));
  }

  // ── Tu promotora ─────────────────────────────────────────────────────────

  Promotora get p => v!.promotora!;

  /// La ciudad elegida para el próximo evento.
  String? _ciudad;
  bool _ppv = false;

  Ciudad get _sede {
    final List<Ciudad> l = m.sedesPosibles;
    return l.where((c) => c.ciudad == _ciudad).firstOrNull ?? (l.isEmpty ? kCiudades.first : l.first);
  }

  Widget _fila(String k, String v, {Color? color}) => Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child: Row(children: [
          Expanded(child: Tx(k, style: AppTheme.body(size: 12, color: AppColors.silver))),
          const SizedBox(width: 8),
          Flexible(
            child: Tx(v,
                textAlign: TextAlign.right,
                style: AppTheme.body(size: 12, color: color ?? AppColors.text, weight: FontWeight.w700)),
          ),
        ]),
      );

  /// Los anuncios con recompensa de la promotora: una vez al mes cada uno.
  List<Widget> _anunciosDeLaPromotora() => [
        if (m.puedesBuscarPatrocinioDeLaNoche)
          BotonDeAnuncio(
            key: const Key('patrocinioDeLaNoche'),
            titulo: 'Patrocinador de la noche',
            descripcion: 'Una marca pone su nombre en tu próximo evento: el dinero va a la caja de la promotora. '
                'Paga más cuanto más prestigio tienes. Una vez al mes.',
            premio: '+${fmtDinero(m.patrocinioDeLaNoche)} ${traducir('a la caja')}',
            alCobrar: () async {
              final int n = m.buscarPatrocinioDeLaNoche();
              await _hecho(n > 0 ? '${traducir('Patrocinador de la noche')}: +${fmtDinero(n)} ${traducir('a la caja')}' : '');
            },
          ),
        if (m.puedesHacerGiraDePromocion)
          BotonDeAnuncio(
            key: const Key('giraDePromocion'),
            titulo: 'Gira de promoción',
            descripcion: 'Tus peleadores recorren la ciudad: carteles, firmas y entrevistas en la radio. '
                'Más aficionados para tu promotora. Una vez al mes.',
            premio: '+${cifraCorta(aficionadosDeGira(p.fans))} ${traducir('aficionados')}',
            alCobrar: () async {
              final int n = m.hacerGiraDePromocion();
              await _hecho(n > 0 ? '${traducir('Gira de promoción')}: +${cifraCorta(n)} ${traducir('aficionados')}' : '');
            },
          ),
        if (m.puedesHacerGalaBenefica)
          BotonDeAnuncio(
            key: const Key('galaBenefica'),
            titulo: 'Gala benéfica',
            descripcion: 'Tus peleadores firman guantes y entrenan con niños del barrio para una buena causa. '
                'La prensa lo cuenta y tu promotora gana prestigio. Una vez al mes.',
            premio: '+$kPrestigioPorGala ${traducir('de prestigio')}',
            alCobrar: () async {
              final int n = m.hacerGalaBenefica();
              await _hecho(n > 0 ? '${traducir('Gala benéfica')}: +$n ${traducir('de prestigio')}' : '');
            },
          ),
      ];

  Widget _pestanaPromotora(int pagina) {
    if (!p.activa) {
      return _lista([
        PanelCard(
          etiqueta: p.nombre,
          icono: Icons.stadium,
          acento: AppColors.warning,
          children: [
            Tx(p.fin!, style: AppTheme.body(size: 13.5, color: AppColors.text)),
            const SizedBox(height: 6),
            Tx('${traducir('Eventos')}: ${p.eventos} · ${traducir('balance')}: ${fmtDinero(p.balance)}',
                style: AppTheme.body(size: 12.5, color: AppColors.silver)),
          ],
        ),
        _legado(),
      ]);
    }
    return switch (pagina) {
      // Primero el cartel y luego venderlo: antes la semana de pelea iba
      // delante y el botón de programar quedaba a tres pantallas.
      1 => _lista(key: const Key('listaPromotora'), [
          _paraQue(1),
          _selectorDeSub(1),
          if (_subDe(1) == 0) ...[
            ..._tuProximoEvento(),
            ..._revanchasEInterinos(),
            TutorialAncla(AnclaTutorial.promoCartel, margen: kMargenDeTarjeta, child: _cartel()),
          ] else ...[
            TutorialAncla(AnclaTutorial.promoSemana, margen: kMargenDeTarjeta, child: _semanaDePelea()),
            _torneo(),
          ],
        ]),
      2 => _lista(key: const Key('listaPromotora'), [
          _paraQue(2),
          _selectorDeSub(2),
          TutorialAncla(AnclaTutorial.promoCategorias, child: _selectorDePesos()),
          if (_subDe(2) == 0) ...[
            TutorialAncla(AnclaTutorial.promoPlantilla, margen: kMargenDeTarjeta, child: _plantilla()),
            if (m.tuyosSinFichar.isNotEmpty) _losTuyos(),
          ] else
            TutorialAncla(AnclaTutorial.promoFichajes, margen: kMargenDeTarjeta, child: _fichajes()),
        ]),
      3 => _lista(key: const Key('listaPromotora'), [
          _paraQue(3),
          // Por capítulos plegables: con tanto que llevar, de un vistazo se
          // ve cómo va cada cosa.
          TutorialAncla(AnclaTutorial.promoDinero, child: SeccionPlegable(
            id: 'promotora-dinero',
            titulo: 'El dinero',
            icono: Icons.account_balance,
            resumen: '${traducir('Caja')}: ${fmtDinero(p.caja)} · ${traducir('balance')}: ${fmtDinero(p.balance)}',
            cifra: cifraCorta(p.caja),
            aviso: p.caja < 0,
            abiertaAlEmpezar: true,
            children: [_cuentas()],
          )),
          SeccionPlegable(
            id: 'promotora-gente',
            titulo: 'Tu gente',
            icono: Icons.badge,
            resumen: '${p.personal.length} ${traducir('puestos de personal')} · '
                '${p.organizaElEquipo ? traducir('el equipo organiza') : traducir('organizas tú')}',
            cifra: '${p.personal.length}',
            children: [_equipo(), _personal()],
          ),
          SeccionPlegable(
            id: 'promotora-negocio',
            titulo: 'El negocio',
            icono: Icons.storefront,
            resumen: '${p.patrocinios.length} ${traducir('patrocinios')} · '
                '${p.tele == null ? traducir('sin tele') : traducir(p.tele!.cadena)}'
                '${m.plataformaPropia ? ' · ${traducir('plataforma propia')}' : ''}',
            children: [_negocioDeLaPromotora()],
          ),
          SeccionPlegable(
            id: 'promotora-sitio',
            titulo: 'Tu sitio',
            icono: Icons.leaderboard,
            resumen: '${traducir('Prestigio')} ${p.prestigio} · ${cifraCorta(p.fans)} ${traducir('aficionados')}',
            cifra: '${p.prestigio}',
            children: [_rankingDePromotoras(), filaDeLasPromotoras(context, m)],
          ),
          TarjetaDelOficio(m, Camino.promotora, alCambiar: _hecho),
          _metas(OficioDeMeta.promotora),
          _legado(),
          const SizedBox(height: 8),
          CtaButton(
            key: const Key('venderPromotora'),
            label: '${traducir('Vender la promotora por')} ${fmtDinero(m.valorDeLaPromotora)}',
            icon: Icons.sell,
            height: 42,
            onPressed: m.motivoParaNoVender != null
                ? null
                : () async {
                    if (!await _confirmar('¿LA VENDES?',
                        '${traducir('Un grupo inversor se queda con la caja, las deudas y los contratos. Tú cobras')} ${fmtDinero(m.valorDeLaPromotora)}. ${traducir('Queda en tu legado.')}')) {
                      return;
                    }
                    await _hecho(m.venderPromotora());
                  },
          ),
          if (m.motivoParaNoVender != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Tx(m.motivoParaNoVender!, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            ),
          const SizedBox(height: 8),
          GhostButton(
            label: 'Cerrar la promotora',
            onPressed: () async {
              if (!await _confirmar('¿CIERRAS?',
                  'Cierras la promotora y das la carta de libertad a todos. Lo que quede en la caja vuelve a tu cuenta.')) {
                return;
              }
              m.cerrarLaPromotora();
              await _hecho('');
            },
          ),
        ]),
      _ => _lista(key: const Key('listaPromotora'), [
          _paraQue(0),
          _avisos(m.avisosDeLaPromotora),
          _tuPromotora(),
          Column(
            key: const Key('pendientes'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _pendientesDeLaPromotora(),
          ),
          _proximoEvento(),
          ..._anunciosDeLaPromotora(),
          ..._bloqueDelMes(),
        ]),
    };
  }

  /// La semana de pelea del próximo evento: lo que se hace para venderlo.
  Widget _semanaDePelea() {
    Widget fila(String titulo, String detalle, bool si, ValueChanged<bool> cambia, {Key? key}) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(titulo, style: AppTheme.body(size: 12.5, color: AppColors.text, weight: FontWeight.w700)),
                Tx(detalle, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
              ]),
            ),
            Interruptor(key: key, value: si, onChanged: (x) => setState(() => cambia(x))),
          ]),
        );
    return PanelCard(
      key: const Key('semanaDePelea'),
      etiqueta: 'Semana de pelea',
      foto: Escena.prensa,
      fotoClave: 2,
      icono: Icons.campaign,
      children: [
        fila('Rueda de prensa', '${traducir('Cuesta')} ${fmtDinero(costeDeLaRuedaDePrensa(p.prestigio))}; vende un 12% más.',
            m.ruedaDePrensa, (x) => m.ponerSemanaDePelea(rueda: x), key: const Key('ruedaDePrensa')),
        fila('Cara a cara caliente', 'Vende un 8% más, pero puede acabar en tangana y multa.', m.caraACara,
            (x) => m.ponerSemanaDePelea(caraACara: x), key: const Key('caraACara')),
        const SizedBox(height: 4),
        Tx('Precio de las entradas', style: AppTheme.label(size: 10.5, color: AppColors.muted)),
        const SizedBox(height: 6),
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final (i, x) in PrecioDeEntradas.values.indexed) ...[
            Expanded(
              child: _opcion(nombreDelPrecio(x), descripcionDelPrecio(x), m.precioDeLasEntradas == x,
                  () => setState(() => m.ponerPrecioDeLasEntradas(x)), key: Key('precio-${x.name}')),
            ),
            if (i < PrecioDeEntradas.values.length - 1) const SizedBox(width: 6),
          ],
        ]),
        ),
        const SizedBox(height: 8),
        Tx('Si alguien no da el peso', style: AppTheme.label(size: 10.5, color: AppColors.muted)),
        const SizedBox(height: 6),
        Row(children: [
          for (final (i, x) in PoliticaDePeso.values.indexed) ...[
            Expanded(
              child: _opcion(nombreDeLaPoliticaDePeso(x), null, m.politicaDePeso == x,
                  () => setState(() => m.ponerPoliticaDePeso(x)), key: Key('peso-${x.name}')),
            ),
            if (i < PoliticaDePeso.values.length - 1) const SizedBox(width: 6),
          ],
        ]),
        const SizedBox(height: 8),
        FilaLinea(
          key: const Key('coPromocion'),
          titulo: m.coPromocionCon == null ? 'Co-promocionar el evento' : 'Co-promoción con ${m.coPromocionCon}',
          detalle: m.coPromocionCon == null
              ? traducir('Con otra promotora: más público y nombres, a cambio de parte del beneficio.')
              : traducir('Toca para cambiar o hacerlo solo.'),
          icono: Icons.handshake,
          onTap: _elegirSocio,
        ),
      ],
    );
  }

  Future<void> _elegirSocio() async {
    final List<String> socios = m.sociosPosibles();
    final String? x = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.8),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            children: [
              Tx('CO-PROMOCIÓN', style: AppTheme.display(size: 20)),
              Tx('Promotoras de un prestigio parecido al tuyo.', style: AppTheme.body(size: 12, color: AppColors.muted)),
              const SizedBox(height: 10),
              FilaLinea(titulo: 'Solo, sin socio', icono: Icons.person, onTap: () => Navigator.of(ctx).pop('')),
              for (final s in socios)
                FilaLinea(key: Key('socio-$s'), titulo: s, icono: Icons.handshake, onTap: () => Navigator.of(ctx).pop(s)),
            ],
          ),
        ),
      ),
    );
    if (x == null) return;
    await _hecho(m.coPromocionar(x.isEmpty ? null : x));
  }

  /// Las revanchas que pide el público y los cinturones interinos posibles.
  List<Widget> _revanchasEInterinos() {
    final List<String> pesos = m.pesosParaInterino();
    final List<String> revanchas = [...m.revanchasPedidas];
    if (pesos.isEmpty && revanchas.isEmpty) return const [];
    return [
      PanelCard(
        key: const Key('revanchasEInterinos'),
        etiqueta: 'Lo que pide el público',
        icono: Icons.campaign,
        acento: AppColors.gold,
        children: [
          for (final peso in pesos)
            FilaLinea(
              key: Key('interino-$peso'),
              titulo: '${traducir('Cinturón interino')} · ${traducir(nombrePeso(peso))}',
              detalle: '${traducir('El campeón está lesionado')}: ${p.campeones[peso]}.',
              icono: Icons.emoji_events,
              color: AppColors.gold,
              onTap: () => _hecho(m.montarInterino(peso)),
            ),
          for (final r in revanchas)
            Builder(builder: (_) {
              final List<String> x = r.split('|');
              return FilaLinea(
                key: Key('revancha-$r'),
                titulo: '${traducir('Revancha')}: ${x[0]} vs ${x[1]}',
                detalle: traducir('Tras una decisión polémica: vende un 15% más.'),
                icono: Icons.replay,
                onTap: () async {
                  final String? error = m.ponerPelea(x[0], x[1]);
                  await _hecho(error ?? '');
                },
              );
            }),
        ],
      ),
    ];
  }

  /// El negocio de la promotora: programa de salud, plataforma, contenido y fan fest.
  Widget _negocioDeLaPromotora() {
    return PanelCard(
      key: const Key('negocioPromotora'),
      etiqueta: 'Negocio',
      icono: Icons.trending_up,
      children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx('Programa de salud', style: AppTheme.body(size: 12.5, color: AppColors.text, weight: FontWeight.w700)),
              Tx('${fmtDinero(costeDelProgramaDeSalud(p.prestigio))}/${traducir('mes')}: ${traducir('revisiones médicas y más prestigio')}.',
                  style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            ]),
          ),
          Interruptor(
              key: const Key('programaDeSalud'),
              value: m.programaDeSalud,
              onChanged: (x) => _hecho(() {
                    m.cambiarProgramaDeSalud(x);
                    return '';
                  }())),
        ]),
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx('Contenido y documentales', style: AppTheme.body(size: 12.5, color: AppColors.text, weight: FontWeight.w700)),
              Tx('${fmtDinero(kCosteDelContenido)}/${traducir('mes')}: ${traducir('más aficionados cada mes')}.',
                  style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            ]),
          ),
          Interruptor(
              key: const Key('contenido'),
              value: m.contenidoActivo,
              onChanged: (x) => _hecho(() {
                    m.cambiarContenido(x);
                    return '';
                  }())),
        ]),
        const SizedBox(height: 6),
        FilaLinea(
          key: const Key('plataforma'),
          titulo: m.plataformaPropia
              ? '${traducir('Tu plataforma')}: ${cifraCorta(m.suscriptores)} ${traducir('suscriptores')}'
              : 'Lanzar tu plataforma de streaming',
          detalle: m.plataformaPropia
              ? '${fmtDinero(m.suscriptores * kCuotaDeSuscripcion)} ${traducir('al mes en cuotas')}.'
              : '${traducir('Cuesta')} ${fmtDinero(kCosteDeLaPlataforma)}; ${traducir('pide')} $kPrestigioParaPlataforma ${traducir('de prestigio')}.',
          icono: Icons.live_tv,
          onTap: m.plataformaPropia ? null : () => _hecho(m.lanzarPlataforma()),
        ),
        FilaLinea(
          key: const Key('fanFest'),
          titulo: 'Fan fest',
          detalle: '${traducir('Cuesta')} ${fmtDinero(kCosteDelFanFest)}: ${traducir('aficionados nuevos en el país que elijas')}.',
          icono: Icons.celebration,
          onTap: _elegirFanFest,
        ),
      ],
    );
  }

  Future<void> _elegirFanFest() async {
    final Ciudad? c = await showModalBottomSheet<Ciudad>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.8),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            children: [
              Tx('FAN FEST', style: AppTheme.display(size: 20)),
              const SizedBox(height: 10),
              for (final x in m.sedesPosibles)
                FilaLinea(
                  titulo: '${x.ciudad} · ${x.pais}',
                  detalle: '${cifraCorta(p.fansPorPais[x.pais] ?? 0)} ${traducir('aficionados allí')}',
                  icono: Icons.place,
                  onTap: () => Navigator.of(ctx).pop(x),
                ),
            ],
          ),
        ),
      ),
    );
    if (c == null) return;
    await _hecho(m.hacerFanFest(c));
  }

  /// En la página de hoy: el cartel que hay montado y un atajo a la página
  /// de eventos.
  Widget _proximoEvento() {
    final int peleas = p.cartel.length;
    return FilaLinea(
      key: const Key('irAEventos'),
      titulo: peleas == 0 ? 'Sin cartel para el próximo evento' : 'Próximo evento: $peleas ${peleas == 1 ? 'pelea' : 'peleas'}',
      detalle: peleas == 0
          ? traducir('Móntalo en Eventos: tu matchmaker puede proponerlo.')
          : traducir('Recinto, ciudad y promoción, en Eventos.'),
      icono: Icons.event,
      onTap: () => setState(() => _paginas[Rol.promotora] = 1),
    );
  }

  Widget _tuPromotora() {
    final int puesto = m.puestoDeTuPromotora;
    final int total = m.rankingDePromotoras().length;
    return PanelCard(
      etiqueta: p.nombre,
      icono: Icons.stadium,
      extra: p.siglas,
      children: [
        Tx(categoriaDePromotora(p.prestigio), style: AppTheme.body(size: 12.5, color: AppTheme.skin.ink, weight: FontWeight.w700)),
        const SizedBox(height: 4),
        StatLine('Prestigio', p.prestigio),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(child: Tx('Caja', style: AppTheme.body(size: 13, color: AppColors.silver))),
          Tx(fmtDinero(p.caja),
              key: const Key('cajaPromotora'),
              style: AppTheme.stat(size: 17, color: p.caja >= 0 ? AppColors.success : AppColors.danger)),
        ]),
        if (p.deuda > 0) _fila('Deuda con el banco', fmtDinero(p.deuda), color: AppColors.danger),
        _fila('Aficionados', cifraCorta(p.fans)),
        _fila('Entre las promotoras del mundo', '#$puesto ${traducir('de')} $total'),
        _fila('Eventos', '${p.eventos} · ${traducir('mejor entrada')}: ${cifraCorta(p.mejorEntrada)}'),
        _fila('Tele', p.tele == null ? traducir('Sin tele') : '${traducir(p.tele!.cadena)} · ${fmtDinero(p.tele!.porEvento)}'),
        if (p.tele != null)
          Tx('${traducir('Este año')}: ${p.anoDeLosEventos == m.year ? p.eventosDelAno : 0}/${p.tele!.eventosAlAno} '
              '${traducir('eventos que pide la tele')}',
              style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        for (final x in p.patrocinios)
          _fila(x.marca, '${fmtDinero(x.porEvento)} ${traducir('por evento')}'),
        if (p.campeones.isNotEmpty) ...[
          const SizedBox(height: 6),
          for (final e in p.campeones.entries)
            Row(children: [
              const Icon(Icons.emoji_events, size: 14, color: AppColors.gold),
              const SizedBox(width: 6),
              Expanded(
                child: Tx('${traducir(nombrePeso(e.key))}: ${e.value}',
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 12, color: AppColors.gold)),
              ),
            ]),
        ],
      ],
    );
  }

  /// Lo que espera una decisión tuya: la tele, una marca, una grande que
  /// quiere a uno de los tuyos y las renovaciones.
  List<Widget> _pendientesDeLaPromotora() {
    final List<Widget> l = [];
    final ContratoDeTele? tv = p.ofertaDeTele;
    if (tv != null) {
      l.add(_decision(
        key: const Key('ofertaTele'),
        icono: Icons.live_tv,
        titulo: traducir(tv.cadena),
        texto: '${fmtDinero(tv.porEvento)} ${traducir('por evento')} · ${tv.eventosAlAno} ${traducir('eventos al año')}'
            '${tv.ppv ? ' · PPV' : ''} · ${traducir('dos años')}',
        si: 'Firmar',
        alSi: () => _hecho(m.firmarTele()),
        alNo: () async {
          m.rechazarTele();
          await _hecho('');
        },
      ));
    }
    final PatrocinioDePromotora? pa = p.ofertaDePatrocinio;
    if (pa != null) {
      l.add(_decision(
        icono: Icons.workspace_premium,
        titulo: '${pa.marca} · ${traducir(nombreDelSector(pa.sector))}',
        texto: '${fmtDinero(pa.porEvento)} ${traducir('por evento')} · ${traducir('pide')} ${pa.eventosAlAno} '
            '${traducir('eventos al año')}',
        si: 'Firmar',
        alSi: () => _hecho(m.firmarPatrocinio()),
        alNo: () async {
          m.rechazarPatrocinio();
          await _hecho('');
        },
      ));
    }
    for (final e in p.ofertasDeFuera.entries.toList()) {
      final String liga = availableLeagues.where((x) => x.acronym == e.value.$1).map((x) => x.name).firstOrNull ?? e.value.$1;
      l.add(_decision(
        icono: Icons.swap_horiz,
        titulo: '$liga ${traducir('quiere a')} ${e.key}',
        texto: '${traducir('Paga su rescisión')}: ${fmtDinero(e.value.$2)}',
        si: 'Vender',
        alSi: () => _hecho(m.aceptarOfertaDeFuera(e.key)),
        no: 'No vender',
        alNo: () => _hecho(m.rechazarOfertaDeFuera(e.key)),
        extra: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          GhostButton(
            key: Key('despedida-${e.key}'),
            label: 'Una última pelea en casa',
            height: 34,
            onPressed: () => _hecho(m.despedidaAnteOfertaDeFuera(e.key)),
          ),
          const SizedBox(height: 6),
          GhostButton(
            key: Key('retener-${e.key}'),
            label: '${traducir('Retenerle por')} ${fmtDinero(m.bolsaParaRetener(e.key))} ${traducir('por pelea')}',
            height: 34,
            onPressed: () => _hecho(m.retenerAnteOfertaDeFuera(e.key)),
          ),
        ]),
      ));
    }
    for (final n in m.pendientesDeRenovar) {
      final int pide = m.pideAlRenovar(n);
      final ContratoDePeleador? c = p.contratos[n];
      l.add(_decision(
        key: Key('renovar-$n'),
        icono: Icons.autorenew,
        titulo: '${traducir('Renovar a')} $n',
        texto: '${traducir('Cobraba')} ${fmtDinero(c?.bolsa ?? 0)} · ${traducir('pide')} ${fmtDinero(pide)} '
            '${traducir('por pelea')}',
        si: 'Lo que pide',
        alSi: () => _hecho(m.renovar(n, bolsa: pide)),
        no: 'Ofrecer menos',
        alNo: () => _hecho(m.renovar(n, bolsa: ((pide * 0.85) / 50).round() * 50)),
        extra: GhostButton(label: 'Dejarle ir', height: 34, onPressed: () async {
          m.soltar(n);
          await _hecho('');
        }),
      ));
    }
    return l;
  }

  /// Tu hijo ha cumplido 18 y quiere pelear: ¿le entrenas tú?
  Widget _tuHijoQuierePelear() {
    final String n = m.hijoPorEntrenar!;
    final Fighter? f = m.delMundo(n);
    return PanelCard(
      key: const Key('tuHijoQuierePelear'),
      etiqueta: 'Tu hijo quiere pelear',
      foto: Escena.entreno,
      fotoClave: 3,
      icono: Icons.family_restroom,
      acento: AppColors.gold,
      children: [
        Tx(n, style: AppTheme.display(size: 24)),
        Tx(
            f == null
                ? 'Quiere pelear.'
                : '${f.age} ${traducir('años')} · ${traducir(nombrePeso(f.weightClass))} · ${traducir('debuta en')} ${_ligaDe(f)} ${traducir('con 0-0')}',
            style: AppTheme.body(size: 12.5, color: AppColors.silver)),
        const SizedBox(height: 6),
        Tx('Lleva toda la vida viéndote. Quiere que seas tú quien le lleve: sus entrenamientos, sus contratos y su esquina.',
            style: AppTheme.body(size: 12.5, color: AppColors.text)),
        const SizedBox(height: 10),
        CtaButton(
          key: const Key('entrenarATuHijo'),
          label: 'Ser su entrenador',
          icon: Icons.sports_mma,
          onPressed: () async {
            m.entrenarATuHijo();
            await SaveGame.save(m);
            if (!mounted) return;
            Navigator.pushAndRemoveUntil(
                context, MaterialPageRoute(builder: (_) => HomeScreen(manager: m)), (route) => false);
          },
        ),
        const SizedBox(height: 6),
        GhostButton(
          key: const Key('noEntrenarATuHijo'),
          label: 'Que le entrene otro',
          height: 38,
          onPressed: () => _hecho(m.noEntrenarATuHijo()),
        ),
      ],
    );
  }

  /// Las metas de tu negocio, con su barra.
  Widget _metas(OficioDeMeta oficio) => metasDelOficio(m, oficio);

  /// Tu legado: los negocios que cerraste o vendiste.
  Widget _legado() {
    final List<String> l = v?.legado ?? const [];
    if (l.isEmpty) return const SizedBox.shrink();
    return PanelCard(
      key: const Key('legado'),
      etiqueta: 'Tu legado',
      foto: Escena.historia,
      fotoClave: 2,
      icono: Icons.history_edu,
      acento: AppColors.gold,
      children: [
        for (final x in l)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Tx(x, style: AppTheme.body(size: 12, color: AppColors.silver)),
          ),
      ],
    );
  }

  /// El torneo de tu promotora: montarlo, y cómo va el cuadro.
  Widget _torneo() {
    final TorneoDePromotora? t = p.torneo;
    if (t == null) {
      final List<String> pesos = [for (final w in m.pesosDeLaPromotora) if (m.candidatosAlTorneo(w).length >= 4) w];
      return SeccionPlegable(
        id: 'promotora-torneo',
        titulo: 'Torneo',
        icono: Icons.account_tree,
        resumen: p.torneosCelebrados > 0
            ? '${p.torneosCelebrados} ${traducir('celebrados')}'
            : traducir('Cuatro u ocho de un peso; el ganador pide el título'),
        children: [
          Tx('Un cuadro de cuatro u ocho de un peso, ronda a ronda en tus eventos. Las peleas del torneo venden más, la final más aún; el ganador se lleva el premio y pide el título.',
              style: AppTheme.body(size: 12, color: AppColors.silver)),
          const SizedBox(height: 8),
          if (pesos.isEmpty)
            Tx('Necesitas cuatro con contrato en un peso (sin contar al campeón).',
                style: AppTheme.body(size: 12, color: AppColors.muted))
          else
            for (final w in pesos)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(children: [
                  Expanded(
                    child: Tx(nombrePeso(w),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(size: 12.5, color: AppColors.text, weight: FontWeight.w600)),
                  ),
                  for (final n in [4, 8])
                    if (m.candidatosAlTorneo(w).length >= n)
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: GhostButton(
                          key: Key('torneo-$n-$w'),
                          label: '${traducir('De')} $n',
                          height: 34,
                          onPressed: () async {
                            final int premio = premioDelTorneo(p.prestigio, n);
                            if (!await _confirmar('¿MONTAS EL TORNEO?',
                                '${traducir('Entran los')} $n ${traducir('mejores de')} ${traducir(nombrePeso(w))}. ${traducir('Premio para el ganador, de tu caja')}: ${fmtDinero(premio)}.')) {
                              return;
                            }
                            await _hecho(m.montarTorneo(w, n));
                          },
                        ),
                      ),
                ]),
              ),
        ],
      );
    }
    final Set<String> enElCartel = {for (final x in p.cartel) '${x.a}|${x.b}'};
    final List<(String, String)> cruces = t.crucesPendientes;
    final bool faltanEnElCartel = cruces.any((c) => !enElCartel.contains('${c.$1}|${c.$2}') && !enElCartel.contains('${c.$2}|${c.$1}'));
    return PanelCard(
      key: const Key('torneo'),
      etiqueta: '${traducir('Torneo')} · ${traducir(nombrePeso(t.peso))}',
      icono: Icons.account_tree,
      acento: AppColors.violet,
      extra: traducir(t.nombreDeLaRonda),
      children: [
        Tx('${traducir('Premio')}: ${fmtDinero(t.premio)} · ${traducir('quedan')} ${t.vivos.length}',
            style: AppTheme.body(size: 12, color: AppColors.silver)),
        const SizedBox(height: 8),
        for (final (a, b) in cruces)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(children: [
              const Icon(Icons.sports_mma, size: 16, color: AppColors.violet),
              const SizedBox(width: 6),
              Expanded(
                child: Tx('$a vs $b',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 12.5, color: AppColors.text)),
              ),
              if (enElCartel.contains('$a|$b') || enElCartel.contains('$b|$a'))
                const TagChip('En el cartel', color: AppColors.success),
            ]),
          ),
        for (final r in t.resultados.reversed.take(6))
          Tx(r, style: AppTheme.body(size: 11, color: AppColors.muted)),
        if (faltanEnElCartel) ...[
          const SizedBox(height: 8),
          CtaButton(
            key: const Key('meterRonda'),
            label: 'Meter la ronda en el cartel',
            icon: Icons.playlist_add,
            height: 40,
            onPressed: () async {
              final int n = m.meterRondaDelTorneo();
              await _hecho(n == 0 ? traducir('No cabe ninguna pelea del torneo: cartel lleno o alguien lesionado.') : '');
            },
          ),
        ],
      ],
    );
  }

  Widget _decision({
    Key? key,
    required IconData icono,
    required String titulo,
    required String texto,
    required String si,
    required VoidCallback alSi,
    String no = 'Rechazar',
    required VoidCallback alNo,
    Widget? extra,
  }) {
    return PanelCard(
      key: key,
      etiqueta: 'Pendiente',
      icono: icono,
      acento: AppColors.gold,
      children: [
        Tx(titulo, style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
        Tx(texto, style: AppTheme.body(size: 12, color: AppColors.silver)),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: CtaButton(label: si, height: 38, onPressed: alSi)),
          const SizedBox(width: 8),
          Expanded(child: GhostButton(label: no, height: 38, onPressed: alNo)),
        ]),
        if (extra != null) ...[const SizedBox(height: 6), extra],
      ],
    );
  }

  Widget _cartel() {
    final Ciudad sede = _sede;
    final TipoDeRecinto tipo = kTiposDeRecinto[_recinto.clamp(0, kTiposDeRecinto.length - 1)];
    final String? motivo = m.motivoParaNoEvento(tipo, sede);
    int bolsas = 0;
    for (final x in p.cartel) {
      for (final n in [x.a, x.b]) {
        final Fighter? f = m.delMundo(n);
        bolsas += p.contratos[n]?.bolsa ?? (f == null ? 0 : bolsaDeMercado(f));
      }
    }
    final int alquiler = (tipo.alquiler * sede.coste).round();
    final int produccion = (tipo.produccion * sede.coste * produccionPorEquipo(p.equipo)).round();
    final int viajes = m.viajesDelCartel(sede, p.cartel.expand((x) => [x.a, x.b]));
    final int licencia = p.licencias.contains(sede.pais) ? 0 : licenciaDePais(sede);
    final int canon = canonDeLaSede(sede, p.prestigio);
    final int fijos = alquiler + produccion + kPromocion[_promocion] + p.cartel.length * 2 * kSeguroPorPeleador + viajes + licencia;
    final bool conMatchmaker = p.equipo != EquipoDePromotora.ninguno;
    return PanelCard(
      key: const Key('proximoEvento'),
      etiqueta: 'El cartel',
      foto: Escena.careo,
      fotoClave: 3,
      icono: Icons.event,
      extra: '${p.cartel.length}/$kPeleasPorCartel',
      children: [
        if (p.organizaElEquipo)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Tx('Tu equipo organiza el evento de cada mes. Si montas tú este, mandas tú.',
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ),
        if (p.cartel.isEmpty)
          Tx('Cartel vacío: monta las peleas tú o usa la propuesta.',
              style: AppTheme.body(size: 12.5, color: AppColors.muted))
        else
          for (int i = 0; i < p.cartel.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(children: [
                Expanded(
                  child: Tx('${p.cartel[i].a} vs ${p.cartel[i].b}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(size: 12.5, color: AppColors.text)),
                ),
                if (p.cartel[i].titulo) const TagChip('Título', color: AppColors.gold),
                if (m.esDelTorneo(p.cartel[i].a, p.cartel[i].b)) const TagChip('Torneo', color: AppColors.violet),
                IconButton(
                  tooltip: traducir('Quitar'),
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.close, size: 16, color: AppColors.muted),
                  onPressed: () => setState(() => m.quitarPelea(i)),
                ),
              ]),
            ),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(
            child: GhostButton(
              key: const Key('anadirPelea'),
              label: 'Añadir pelea',
              icon: Icons.add,
              height: 40,
              onPressed: p.cartel.length < kPeleasPorCartel && m.libresParaElCartel().length >= 2 ? _anadirPelea : null,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: GhostButton(
              key: const Key('usarPropuesta'),
              label: conMatchmaker ? 'Propuesta del matchmaker' : 'Propuesta rápida',
              height: 40,
              onPressed: () => setState(m.usarLaPropuesta),
            ),
          ),
        ]),
        if (m.eventoProgramado != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Tx('El cartel de ${m.eventoProgramado!.nombre}: lo que pongas aquí es lo que se pelea esa noche.',
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          )
        else ...[
        const SizedBox(height: 10),
        SelectorDeOpcion<String>(
          key: const Key('elegirCiudad'),
          etiqueta: 'Ciudad',
          icono: Icons.location_city,
          valor: sede.ciudad,
          opciones: [for (final c in m.sedesPosibles) c.ciudad],
          titulo: (x) {
            final c = m.sedesPosibles.firstWhere((s) => s.ciudad == x, orElse: () => sede);
            return '${c.ciudad} (${traducir(c.pais)})';
          },
          detalle: (x) {
            final c = m.sedesPosibles.firstWhere((s) => s.ciudad == x, orElse: () => sede);
            return canonDeLaSede(c, p.prestigio) > 0 ? traducir('paga por acogerte') : '';
          },
          alElegir: (x) => setState(() => _ciudad = x),
        ),
        const SizedBox(height: 6),
        Tx(
            '${traducir('Entrada')}: ${fmtDinero((precioDeLaEntrada(p.prestigio) * sede.precio).round())} · '
            '${traducir('afición')} ${(sede.aficion * 100).round()}% · ${traducir('comisión atlética')} ${sede.tasa}%',
            style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        const SizedBox(height: 10),
        Tx('Recinto', style: AppTheme.label(size: 10.5, color: AppColors.muted)),
        const SizedBox(height: 6),
        for (int i = 0; i < kTiposDeRecinto.length; i++)
          if (kTiposDeRecinto[i].prestigioMinimo <= p.prestigio + 15)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _opcion(
                '${traducir(kTiposDeRecinto[i].nombre)} · ${cifraCorta(kTiposDeRecinto[i].aforo)} ${traducir('plazas')}',
                '${fmtDinero((kTiposDeRecinto[i].alquiler * sede.coste).round())} ${traducir('de alquiler')}'
                    '${kTiposDeRecinto[i].prestigioMinimo > p.prestigio ? ' · ${traducir('pide')} ${kTiposDeRecinto[i].prestigioMinimo} ${traducir('de prestigio')}' : ''}',
                _recinto == i,
                kTiposDeRecinto[i].prestigioMinimo <= p.prestigio ? () => setState(() => _recinto = i) : null,
              ),
            ),
        const SizedBox(height: 4),
        Tx('Promoción', style: AppTheme.label(size: 10.5, color: AppColors.muted)),
        const SizedBox(height: 6),
        Row(children: [
          for (int i = 0; i < kPromocion.length; i++) ...[
            Expanded(
              child: _opcion(
                const ['Boca a boca', 'Carteles y redes', 'Campaña'][i],
                fmtDinero(kPromocion[i]),
                _promocion == i,
                () => setState(() => _promocion = i),
              ),
            ),
            if (i < kPromocion.length - 1) const SizedBox(width: 6),
          ],
        ]),
        if (m.puedeHacerPpv)
          Row(children: [
            Interruptor(
              key: const Key('ppv'),
              value: _ppv,
              onChanged: (x) => setState(() => _ppv = x),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Tx('En PPV: tus estrellas venden compras; la mitad para la plataforma.',
                  style: AppTheme.body(size: 12, color: AppColors.text)),
            ),
          ]),
        const SizedBox(height: 10),
        _fila('Recinto y producción', fmtDinero(alquiler + produccion)),
        if (viajes > 0) _fila('Viajes y hoteles', fmtDinero(viajes)),
        if (licencia > 0) _fila('Licencia del país', fmtDinero(licencia)),
        if (canon > 0) _fila('Canon que te pagan', fmtDinero(canon), color: AppColors.success),
        _fila('Gastos fijos', fmtDinero(fijos)),
        _fila('Bolsas', '${fmtDinero(bolsas)} ${traducir('más las de victoria')}'),
        const SizedBox(height: 12),
        // La fecha: esta noche o dentro de unos días; luego se avanza hasta ella.
        Tx('Fecha', style: AppTheme.label(size: 10.5, color: AppColors.muted)),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final dias in const [0, 6, 10, 14, 20, 28])
            Builder(builder: (_) {
              final String? no = m.motivoParaNoProgramar(tipo, sede, dias);
              final (int, int) f = _fechaDentroDe(dias);
              return ChipCinta(
                dias == 0 ? 'Esta noche' : '${f.$1} ${_mesCorto(f.$2)}',
                key: Key('fecha-$dias'),
                elegida: _dias == dias,
                onTap: no == null ? () => setState(() => _dias = dias) : null,
              );
            }),
        ]),
        const SizedBox(height: 10),
        Builder(builder: (_) {
          final String? noProgramar = _dias == 0 ? motivo : m.motivoParaNoProgramar(tipo, sede, _dias);
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            CtaButton(
              key: const Key('celebrarEvento'),
              label: _dias == 0 ? 'Celebrar esta noche' : 'Programar el evento',
              icon: _dias == 0 ? Icons.stadium : Icons.event_available,
              onPressed: noProgramar == null ? _programar : null,
            ),
            if (noProgramar != null) ...[
              const SizedBox(height: 6),
              Tx(noProgramar, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            ] else if (_dias > 0) ...[
              const SizedBox(height: 6),
              Tx('Hasta el día del evento puedes cambiar el cartel. El día llega avanzando: desde aquí o, si entrenas, con el gimnasio.',
                  style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            ],
          ]);
        }),
        ],
        const SizedBox(height: 8),
        GhostButton(
          key: const Key('celebrarSeries'),
          label: 'Series de aspirantes',
          icon: Icons.school,
          onPressed: m.motivoParaNoSeries(sede) == null ? _celebrarSeries : null,
        ),
        const SizedBox(height: 4),
        Tx('Una velada barata de promesas sin contrato en ${sede.ciudad}: los que ganan quieren firmar contigo.',
            style: AppTheme.body(size: 11, color: AppColors.muted)),
      ],
    );
  }

  /// Eliges uno de tu plantilla y luego su rival.
  Future<void> _anadirPelea() async {
    final Fighter? a = await _elegir('¿Quién pelea?', m.libresParaElCartel());
    if (a == null || !mounted) return;
    final List<Fighter> rivales = m.rivalesPosibles(a.name);
    if (rivales.isEmpty) {
      setState(() => _aviso = traducir('No hay rival libre de su peso en tu plantilla.'));
      return;
    }
    final Fighter? b = await _elegir('¿Contra quién?', rivales, referencia: a);
    if (b == null || !mounted) return;
    final String? campeon = p.campeones[a.weightClass];
    bool titulo = false;
    if (campeon == null || campeon == a.name || campeon == b.name) {
      titulo = await _confirmar('¿POR EL CINTURÓN?',
          campeon == null ? 'Aún no hay campeón de este peso: el que gane lo será.' : '$campeon defiende el cinturón.');
    }
    final String? no = m.ponerPelea(a.name, b.name, titulo: titulo);
    setState(() => _aviso = no ?? '');
  }

  /// Elegir a quién pelea: por pesos (cada uno con su puesto en tu
  /// promotora) y, para el rival, el más parecido primero.
  Future<Fighter?> _elegir(String titulo, List<Fighter> lista, {Fighter? referencia}) {
    final Map<String, int> puesto = {};
    for (final w in {for (final f in lista) f.weightClass, if (referencia != null) referencia.weightClass}) {
      final String? campeon = p.campeones[w];
      for (final (int i, Fighter f) in m.plantillaDelPeso(w).indexed) {
        puesto[f.name] = campeon == null ? i + 1 : i;
      }
    }
    final Set<String> pidenTitulo = m.pidenElTitulo.toSet();
    final List<Fighter> orden = referencia != null
        ? lista
        : ([...lista]..sort((a, b) {
            final int pa = weightClasses.indexOf(a.weightClass), pb = weightClasses.indexOf(b.weightClass);
            return pa != pb ? pa.compareTo(pb) : (puesto[a.name] ?? 99).compareTo(puesto[b.name] ?? 99);
          }));
    String quien(Fighter f) {
      final int? n = puesto[f.name];
      return p.campeones[f.weightClass] == f.name ? traducir('Campeón') : (n == null ? '' : '#$n');
    }

    return showModalBottomSheet<Fighter>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.75),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            children: [
              Tx(titulo, style: AppTheme.display(size: 20)),
              if (referencia != null)
                Tx('${referencia.name} · ${_record(referencia)}', style: AppTheme.body(size: 12, color: AppColors.muted)),
              const SizedBox(height: 10),
              for (final (int i, Fighter f) in orden.indexed) ...[
                if (referencia == null && (i == 0 || orden[i - 1].weightClass != f.weightClass))
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 8, bottom: 6),
                    child: Tx(nombrePeso(f.weightClass).toUpperCase(),
                        style: AppTheme.label(size: 11, color: AppTheme.skin.ink)),
                  ),
                FilaLinea(
                  key: Key('elegir-${f.name}'),
                  titulo: '${quien(f).isEmpty ? '' : '${quien(f)}  '}${f.name}',
                  detalle: '${_record(f)}'
                      '${(p.rachas[f.name] ?? 0) >= 2 ? ' · ${traducir('racha')} ${p.rachas[f.name]}' : ''}'
                      '${pidenTitulo.contains(f.name) ? ' · ${traducir('pide el título')}' : ''}',
                  onTap: () => Navigator.of(ctx).pop(f),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  (int, int) _fechaDentroDe(int dias) {
    final int d = m.diaDeHoy + dias;
    final int mesAbs = (d - 1) ~/ 30;
    int dia = d - mesAbs * 30;
    if (dia.isOdd) dia = dia + 1 > 30 ? 30 : dia + 1;
    return (dia, mesAbs % 12 == 0 ? 12 : mesAbs % 12);
  }

  String _mesCorto(int mes) =>
      traducir(const ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'][(mes - 1).clamp(0, 11)]);

  /// Programas el evento (o lo celebras esta noche, pelea a pelea).
  Future<void> _programar() async {
    final TipoDeRecinto tipo = kTiposDeRecinto[_recinto.clamp(0, kTiposDeRecinto.length - 1)];
    final String? no =
        m.programarEvento(tipo, _sede, kPromocion[_promocion], dias: _dias, ppv: _ppv && m.puedeHacerPpv);
    await _hecho(no ?? '');
    if (no == null && _dias == 0 && mounted) await _vivirLaNoche();
  }

  /// La noche del evento, pelea a pelea.
  Future<void> _vivirLaNoche({bool soloVer = false}) async {
    final NocheDelEvento? antes = m.ultimaNoche;
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => NocheScreen(manager: m, soloVer: soloVer)));
    await _hecho('');
    if (!mounted || identical(antes, m.ultimaNoche)) return;
    await _pausa(kAnuncioTrasTuEvento);
  }

  /// Dos días más (sin gimnasio): si llega el evento, se vive.
  Future<void> _avanzar({bool hastaElEvento = false}) async {
    // La noche de hoy no se salta: avanzar lleva a vivirla.
    if (m.algoDeHoy == AlgoDeHoy.nocheDelEvento) return _vivirLaNoche();
    final int mes = m.month;
    if (hastaElEvento) {
      m.avanzarHastaElEvento();
    } else {
      m.avanzarDosDias();
    }
    await _hecho('');
    if (!mounted) return;
    if (m.esNocheDeEvento) return _vivirLaNoche();
    // Al cambiar de mes, a veces, uno a pantalla completa.
    if (mes != m.month) await _pausa(kAnuncioAlPasarElMes);
  }

  /// Si el tiempo se lleva desde aquí: sin carrera en marcha (peleador o
  /// entrenador), los negocios mandan; con ella, el gimnasio.
  bool get _llevasElTiempo => !widget.desdeElGimnasio && m.isRetired && !m.entrenando;

  /// La barra del tiempo: el día, cuánto falta para tu evento y avanzar.
  PreferredSizeWidget? _barraDelTiempo() {
    final EventoProgramado? e = m.eventoProgramado;
    final int? faltan = m.diasParaElEvento;
    if (!_llevasElTiempo && e == null) return null;
    return PreferredSize(
      preferredSize: const Size.fromHeight(44),
      child: Container(
        key: const Key('barraDelTiempo'),
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
        child: Row(children: [
          const Icon(Icons.calendar_today, size: 15, color: AppColors.muted),
          const SizedBox(width: 6),
          Expanded(
            child: Tx(
                e == null
                    ? '${traducir('Día')} ${m.week * 2} ${_mesCorto(m.month)} ${m.year}'
                    : (faltan == 0
                        ? '${e.nombre}: ${traducir('es hoy')}'
                        : '${e.nombre}: ${traducir('en $faltan días')}'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 12.5, color: e == null ? AppColors.silver : AppColors.text, weight: FontWeight.w700)),
          ),
          if (_llevasElTiempo && m.esNocheDeEvento)
            TextButton.icon(
              key: const Key('vivirLaNocheBarra'),
              style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  minimumSize: const Size(0, 34),
                  tapTargetSize: MaterialTapTargetSize.padded),
              onPressed: _vivirLaNoche,
              icon: const Icon(Icons.stadium, size: 18, color: AppColors.danger),
              label: Tx('Vivir la noche', style: AppTheme.body(size: 12.5, color: AppColors.danger, weight: FontWeight.w700)),
            )
          else if (_llevasElTiempo) ...[
            TextButton.icon(
              key: const Key('avanzarDosDias'),
              style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  minimumSize: const Size(0, 34),
                  tapTargetSize: MaterialTapTargetSize.padded),
              onPressed: _avanzar,
              icon: Icon(Icons.fast_forward, size: 18, color: AppTheme.skin.ink),
              label: Tx('2 días', style: AppTheme.body(size: 12.5, color: AppTheme.skin.ink, weight: FontWeight.w700)),
            ),
            if (e != null && (faltan ?? 0) > 0)
              TextButton(
                key: const Key('irAlEvento'),
              style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  minimumSize: const Size(0, 34),
                  tapTargetSize: MaterialTapTargetSize.padded),
                onPressed: () => _avanzar(hastaElEvento: true),
                child: Tx('Ir al evento', style: AppTheme.body(size: 12.5, color: AppTheme.skin.ink, weight: FontWeight.w700)),
              ),
          ] else if (e != null)
            Tx('con el gimnasio', style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        ]),
      ),
    );
  }

  /// Arriba de los eventos: la noche de hoy, el próximo evento con su cuenta
  /// atrás y su esquina, y la última noche.
  List<Widget> _tuProximoEvento() {
    final EventoProgramado? e = m.eventoProgramado;
    final List<Widget> l = [];
    if (m.esNocheDeEvento) {
      l.add(PanelCard(
        key: const Key('esNocheDeEvento'),
        etiqueta: 'Noche de evento',
        foto: Escena.pabellon,
        fotoClave: 3,
        icono: Icons.stadium,
        acento: AppColors.danger,
        children: [
          Tx(m.nocheEnCurso?.evento.nombre ?? e?.nombre ?? '', style: AppTheme.display(size: 26)),
          Tx('El público ya entra. Vive la noche pelea a pelea.', style: AppTheme.body(size: 12.5, color: AppColors.silver)),
          const SizedBox(height: 10),
          CtaButton(key: const Key('vivirLaNoche'), label: 'Vivir la noche', icon: Icons.play_arrow, onPressed: _vivirLaNoche),
        ],
      ));
    } else if (e != null) {
      final Set<String> tuyos = {
        for (final x in p.cartel) ...[x.a, x.b].where(m.esCompanero),
      };
      l.add(PanelCard(
        key: const Key('eventoProgramado'),
        etiqueta: 'Tu próximo evento',
        foto: Escena.pabellon,
        fotoClave: 1,
        icono: Icons.event_available,
        acento: AppTheme.skin.ink,
        extra: m.diasParaElEvento == 0 ? traducir('hoy') : '${m.diasParaElEvento} ${traducir('días')}',
        children: [
          Tx(e.nombre, style: AppTheme.display(size: 26)),
          Text('${traducir(kTiposDeRecinto[e.recinto.clamp(0, kTiposDeRecinto.length - 1)].nombre)} · ${e.ciudad} · '
              '${e.dia} ${_mesCorto(e.mes)} ${e.ano}',
              style: AppTheme.body(size: 12.5, color: AppColors.silver)),
          const SizedBox(height: 4),
          Tx('${p.cartel.length} ${traducir('peleas en el cartel')}${p.cartel.length < 2 ? ' · ${traducir('faltan peleas: si no, el matchmaker propone')}' : ''}',
              style: AppTheme.body(size: 12, color: p.cartel.length < 2 ? AppColors.warning : AppColors.muted)),
          if (tuyos.isNotEmpty) ...[
            const SizedBox(height: 10),
            Tx('Tu esquina esa noche', style: AppTheme.label(size: 10.5, color: AppColors.muted)),
            for (final n in tuyos)
              Row(children: [
                Expanded(child: Tx(n, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 12.5, color: AppColors.text))),
                ChipCinta(
                  'Tú',
                  key: Key('esquinaTu-$n'),
                  elegida: e.esquinaPropia.contains(n),
                  onTap: m.puedesIrALaEsquinaDe(n) ? () => setState(() => m.irALaEsquinaEnTuEvento(n, true)) : null,
                ),
                const SizedBox(width: 6),
                ChipCinta(
                  'Tu ayudante',
                  key: Key('esquinaAyudante-$n'),
                  elegida: !e.esquinaPropia.contains(n),
                  onTap: () => setState(() => m.irALaEsquinaEnTuEvento(n, false)),
                ),
              ]),
          ],
          const SizedBox(height: 10),
          if (m.puedesAnunciarElEvento)
            BotonDeAnuncio(
              key: const Key('campanaDelEvento'),
              titulo: 'Campaña del evento',
              descripcion: 'Que se hable de tu noche: un 10% más de público, y si ya se llena, entradas un 10% más caras. Una vez por evento.',
              premio: '+10% de público',
              alCobrar: () {
                m.anunciarElEvento();
                _hecho('');
              },
            )
          else if (e.campana)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Tx('Campaña en marcha: más público o entradas más caras.', style: AppTheme.body(size: 12, color: AppColors.success)),
            ),
          if (_llevasElTiempo)
            Row(children: [
              Expanded(
                child: GhostButton(key: const Key('avanzarEvento'), label: 'Avanzar 2 días', height: 40, onPressed: _avanzar),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CtaButton(
                    key: const Key('irAlDiaDelEvento'), label: 'Ir al día del evento', height: 40, onPressed: () => _avanzar(hastaElEvento: true)),
              ),
            ])
          else
            Tx('El tiempo pasa con el gimnasio: avanza desde el botón del entrenador y la noche llegará sola.',
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          const SizedBox(height: 6),
          GhostButton(
            key: const Key('cancelarEvento'),
            label: 'Cancelar el evento',
            icon: Icons.event_busy,
            height: 38,
            color: AppColors.danger,
            onPressed: () async {
              if (!await _confirmar('¿CANCELAS EL EVENTO?', 'No cuesta nada, pero el cartel se queda sin fecha.')) return;
              m.cancelarEventoProgramado();
              await _hecho('');
            },
          ),
        ],
      ));
    }
    if (m.ultimaNoche != null && !m.esNocheDeEvento) {
      final NocheDelEvento u = m.ultimaNoche!;
      l.add(FilaLinea(
        key: const Key('ultimaNoche'),
        titulo: '${traducir('La última noche')}: ${u.nombre}',
        detalle: '${u.ciudad} · ${cifraCorta(u.publico)} ${traducir('espectadores')} · '
            '${u.cuentas.resultado >= 0 ? '+' : ''}${fmtDinero(u.cuentas.resultado)}',
        icono: Icons.replay,
        onTap: () => _vivirLaNoche(soloVer: true),
      ));
    }
    return l;
  }

  Future<void> _celebrarSeries() async {
    final CuentasDelEvento? c = m.celebrarSeries(_sede);
    await _hecho(c == null ? traducir('No hay aspirantes suficientes este mes.') : '');
    if (!mounted || c == null) return;
    await _mostrarCuentas(c, titulo: '${p.siglas} Series');
  }

  Future<void> _mostrarCuentas(CuentasDelEvento c, {String? titulo}) async {
    sfx(c.resultado >= 0 ? Sfx.success : Sfx.tap);
    Widget fila(String k, int v, {bool gasto = false}) => v == 0
        ? const SizedBox.shrink()
        : Row(children: [
            Expanded(child: Tx(k, style: AppTheme.body(size: 12.5, color: AppColors.silver))),
            Tx('${gasto ? '-' : '+'}${fmtDinero(v)}',
                style: AppTheme.body(size: 12.5, color: gasto ? AppColors.danger : AppColors.success)),
          ]);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Tx(titulo ?? '${p.siglas} ${p.eventos}', style: AppTheme.display(size: 22)),
        content: SizedBox(
          width: 340,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Tx('${c.publico} ${traducir('espectadores')}', style: AppTheme.stat(size: 18)),
              const SizedBox(height: 8),
              for (final l in c.peleas)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Tx(l, style: AppTheme.body(size: 12, color: AppColors.text)),
                ),
              const SizedBox(height: 8),
              fila('Entradas', c.entradas),
              fila('Tele', c.tv),
              fila('PPV', c.ppv),
              fila('Patrocinio', c.patrocinio),
              fila('Bar y merchandising', c.bar),
              fila('Canon de la sede', c.canon),
              fila('Bolsas', c.bolsas, gasto: true),
              fila('Bonos', c.bonos, gasto: true),
              fila('Recinto', c.recinto, gasto: true),
              fila('Producción', c.produccion, gasto: true),
              fila('Promoción', c.promocion, gasto: true),
              fila('Seguro médico', c.seguro, gasto: true),
              fila('Comisión atlética', c.comision, gasto: true),
              fila('Viajes', c.viajes, gasto: true),
              fila('Licencias', c.licencia, gasto: true),
              const Divider(color: AppColors.border),
              Row(children: [
                Expanded(child: Tx('Resultado', style: AppTheme.body(size: 13.5, weight: FontWeight.w700))),
                Tx(fmtDinero(c.resultado),
                    style: AppTheme.stat(size: 16, color: c.resultado >= 0 ? AppColors.success : AppColors.danger)),
              ]),
              for (final a in c.avisos) ...[
                const SizedBox(height: 6),
                Tx(a, style: AppTheme.body(size: 12, color: AppColors.warning)),
              ],
              const SizedBox(height: 14),
              CtaButton(label: 'Seguir', onPressed: () => Navigator.of(ctx).pop()),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _cuentas() {
    final int ano = m.year;
    final Map<String, int> r = p.resumenDelAno(ano)..removeWhere((k, _) => kConceptosDelDueno.contains(k));
    final List<MapEntry<String, int>> ingresos = r.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final List<MapEntry<String, int>> gastos = r.entries.where((e) => e.value < 0).toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    final int resultado = p.resultadoDelAno(ano);
    Widget fila(String k, int v) => Row(children: [
          Expanded(child: Tx(k, style: AppTheme.body(size: 12, color: AppColors.silver))),
          Tx(fmtDinero(v), style: AppTheme.body(size: 12, color: v >= 0 ? AppColors.success : AppColors.danger)),
        ]);
    return PanelCard(
      key: const Key('cuentasPromotora'),
      etiqueta: 'Las cuentas',
      icono: Icons.account_balance,
      extra: '$ano',
      children: [
        if (r.isEmpty)
          Tx('Este año aún no hay movimientos.', style: AppTheme.body(size: 12, color: AppColors.muted))
        else ...[
          for (final e in ingresos) fila(e.key, e.value),
          for (final e in gastos) fila(e.key, e.value),
          const Divider(color: AppColors.border),
          Row(children: [
            Expanded(child: Tx('Resultado del año', style: AppTheme.body(size: 13, weight: FontWeight.w700))),
            Tx(fmtDinero(resultado),
                style: AppTheme.stat(size: 15, color: resultado >= 0 ? AppColors.success : AppColors.danger)),
          ]),
        ],
        Tx('${traducir('Desde que existe')}: ${fmtDinero(p.balance)}',
            style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        const SizedBox(height: 10),
        Tx('Tu sueldo', style: AppTheme.label(size: 10.5, color: AppColors.muted)),
        const SizedBox(height: 6),
        Row(children: [
          for (final (i, s) in const [0, 2000, 5000, 10000].indexed) ...[
            Expanded(
              child: _opcion(s == 0 ? traducir('Nada') : fmtDinero(s), traducir('al mes'), p.sueldoPropio == s,
                  () => setState(() => m.ponerSueldoPropio(s))),
            ),
            if (i < 3) const SizedBox(width: 6),
          ],
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: GhostButton(
              key: const Key('meterCaja'),
              label: 'Poner 10K',
              height: 40,
              onPressed: () => _hecho(m.meterEnLaCaja(10000)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: GhostButton(
              key: const Key('sacarCaja'),
              label: 'Sacar 10K',
              height: 40,
              onPressed: p.caja >= 10000 ? () => _hecho(m.sacarDeLaCaja(10000)) : null,
            ),
          ),
        ]),
        const SizedBox(height: 8),
        Tx('El banco', style: AppTheme.label(size: 10.5, color: AppColors.muted)),
        const SizedBox(height: 4),
        Tx('${traducir('Te presta hasta')} ${fmtDinero(creditoMaximo(p.prestigio))} '
            '${traducir('al')} ${(kInteresMensual * 100).toStringAsFixed(1)}% ${traducir('al mes')}.',
            style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(
            child: GhostButton(
              key: const Key('pedirPrestamo'),
              label: 'Pedir 20K',
              height: 40,
              onPressed: () => _hecho(m.pedirPrestamo(20000)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: GhostButton(
              label: 'Devolver 20K',
              height: 40,
              onPressed: p.deuda > 0 ? () => _hecho(m.devolverPrestamo(20000)) : null,
            ),
          ),
        ]),
        const SizedBox(height: 6),
        Tx('La caja es de la empresa: tu sueldo y lo que saques pasan a tu cuenta. Si cierra el mes con más de 20K en rojo, la promotora quiebra.',
            style: AppTheme.body(size: 11, color: AppColors.muted)),
      ],
    );
  }

  Widget _equipo() {
    return PanelCard(
      key: const Key('equipoPromotora'),
      etiqueta: 'Tu equipo',
      icono: Icons.groups_2,
      children: [
        for (final e in EquipoDePromotora.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: _opcion(
              costeDelEquipo(e) > 0
                  ? '${traducir(nombreDelEquipo(e))} · ${fmtDinero(costeDelEquipo(e))}/${traducir('mes')}'
                  : nombreDelEquipo(e),
              descripcionDelEquipo(e),
              p.equipo == e,
              () async {
                m.contratarEquipo(e);
                await _hecho('');
              },
            ),
          ),
        if (p.equipo != EquipoDePromotora.ninguno)
          Row(children: [
            Interruptor(
              key: const Key('organizaElEquipo'),
              value: p.organizaElEquipo,
              onChanged: (x) async {
                m.dejarQueOrganiceElEquipo(x);
                await _hecho('');
              },
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Tx('Que organice él el evento de cada mes', style: AppTheme.body(size: 12, color: AppColors.text)),
            ),
          ]),
      ],
    );
  }

  Widget _personal() {
    return PanelCard(
      key: const Key('personalPromotora'),
      etiqueta: 'Personal',
      icono: Icons.badge,
      children: [
        for (final puesto in PuestoDePersonal.values)
          Row(children: [
            Interruptor(
              value: p.tiene(puesto),
              onChanged: (x) async {
                m.cambiarPersonal(puesto, x);
                await _hecho('');
              },
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx('${traducir(nombreDelPuesto(puesto))} · ${fmtDinero(sueldoDelPuesto(puesto))}/${traducir('mes')}',
                    style: AppTheme.body(size: 12, color: AppColors.text, weight: FontWeight.w700)),
                Tx(queHaceElPuesto(puesto), style: AppTheme.body(size: 11, color: AppColors.muted)),
              ]),
            ),
          ]),
        const SizedBox(height: 8),
        Tx('Bono de la noche', style: AppTheme.label(size: 10.5, color: AppColors.muted)),
        const SizedBox(height: 6),
        Row(children: [
          for (final (i, b) in const [0, 1000, 5000, 20000].indexed) ...[
            Expanded(
              child: _opcion(b == 0 ? traducir('Nada') : fmtDinero(b), null, p.bonoDeLaNoche == b,
                  () => setState(() => m.ponerBonoDeLaNoche(b))),
            ),
            if (i < 3) const SizedBox(width: 6),
          ],
        ]),
        const SizedBox(height: 4),
        Tx('Dos bonos por evento: los peleadores pelean más contentos.',
            style: AppTheme.body(size: 11, color: AppColors.muted)),
      ],
    );
  }

  Widget _rankingDePromotoras() {
    final List<(String, int, bool)> l = m.rankingDePromotoras();
    final int mia = l.indexWhere((x) => x.$3);
    final List<int> ver = {0, 1, 2, 3, 4, mia - 1, mia, mia + 1}.where((i) => i >= 0 && i < l.length).toList()..sort();
    return PanelCard(
      key: const Key('rankingPromotoras'),
      etiqueta: 'Las promotoras del mundo',
      icono: Icons.leaderboard,
      children: [
        for (final i in ver)
          Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Row(children: [
              SizedBox(
                width: 34,
                child: Tx('#${i + 1}', style: AppTheme.body(size: 12, color: AppColors.muted)),
              ),
              Expanded(
                child: Tx(l[i].$1,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(
                        size: 12,
                        color: l[i].$3 ? AppTheme.skin.ink : AppColors.text,
                        weight: l[i].$3 ? FontWeight.w700 : FontWeight.w400)),
              ),
              Tx('${l[i].$2}', style: AppTheme.body(size: 12, color: AppColors.silver)),
            ]),
          ),
        const SizedBox(height: 4),
        Tx(p.superasteALaUfa
            ? traducir('Has superado a la UFA.')
            : traducir('El prestigio sube llenando recintos, con la tele, el PPV, los cinturones y las guerras.'),
            style: AppTheme.body(size: 11, color: p.superasteALaUfa ? AppColors.gold : AppColors.muted)),
      ],
    );
  }

  /// El peso que se mira: el elegido o, al entrar, el primero al que le falta
  /// gente para una pelea.
  String? get _peso {
    final List<String> pesos = m.pesosDeLaPromotora;
    if (pesos.isEmpty) return null;
    if (_pesoVisto != null && pesos.contains(_pesoVisto)) return _pesoVisto;
    return pesos.firstWhere((w) => m.disponiblesEnElPeso(w) < 2, orElse: () => pesos.first);
  }

  /// Tus categorías, arriba: una cinta por peso con cuántos tienes, y abrir otra.
  Widget _selectorDePesos() {
    final List<String> pesos = m.pesosDeLaPromotora;
    final String? visto = _peso;
    return Padding(
      key: const Key('selectorDePesos'),
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Tx('Tus categorías', style: AppTheme.label(size: 11, color: AppTheme.skin.ink)),
        const SizedBox(height: 6),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final w in pesos)
            ChipCinta(
              key: Key('verPeso-$w'),
              nombrePeso(w),
              elegida: w == visto,
              cifra: '${m.plantillaDelPeso(w).length}',
              onTap: () => setState(() => _pesoVisto = w),
            ),
          ChipCinta(
            key: const Key('abrirCategoria'),
            'Abrir otra',
            icono: Icons.add,
            elegida: false,
            onTap: pesos.length >= weightClasses.length ? null : _abrirCategoria,
          ),
        ]),
        if (pesos.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Tx('Aún no tienes categorías: abre la primera para empezar a fichar.',
                style: AppTheme.body(size: 12, color: AppColors.warning)),
          ),
      ]),
    );
  }

  Future<void> _abrirCategoria() async {
    final List<String> cerradas = [for (final w in weightClasses) if (!m.pesosDeLaPromotora.contains(w)) w];
    final String? w = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          children: [
            Tx('ABRIR UNA CATEGORÍA', style: AppTheme.display(size: 20)),
            const SizedBox(height: 4),
            Tx('Cada peso nuevo necesita al menos dos peleadores para montar una pelea.',
                style: AppTheme.body(size: 12.5, color: AppColors.silver)),
            const SizedBox(height: 10),
            for (final c in cerradas)
              FilaLinea(
                key: Key('abrirPeso-$c'),
                titulo: nombrePeso(c),
                icono: Icons.add,
                onTap: () => Navigator.pop(ctx, c),
              ),
          ],
        ),
      ),
    );
    if (w == null || !mounted) return;
    _pesoVisto = w;
    await _hecho(m.abrirCategoria(w));
  }

  /// Los tuyos en el peso que se mira, como un ranking de tu promotora: el
  /// campeón y luego por racha, récord y nivel.
  Widget _plantilla() {
    final String? peso = _peso;
    final int ahora = mesAbsoluto(m.year, m.month);
    if (peso == null) {
      return PanelCard(
        etiqueta: 'Tu plantilla',
        icono: Icons.groups,
        extra: '${p.contratos.length}/$kPlantillaMaxima',
        children: [Tx('Nadie todavía.', style: AppTheme.body(size: 12.5, color: AppColors.muted))],
      );
    }
    final List<Fighter> l = m.plantillaDelPeso(peso);
    final String? campeon = p.campeones[peso];
    final int listos = m.disponiblesEnElPeso(peso);
    final Set<String> pidenTitulo = m.pidenElTitulo.toSet();
    final Set<String> sinDefender = m.campeonesSinDefender.toSet();
    return PanelCard(
      key: const Key('plantillaDelPeso'),
      etiqueta: nombrePeso(peso),
      icono: Icons.format_list_numbered,
      // Los de este peso: el total de la plantilla, arriba en "Tus categorías".
      extra: '${l.length}',
      children: [
        Tx(
          campeon == null
              ? (l.length >= 2 ? 'Cinturón vacante: monta una pelea por el título en Eventos.' : 'Sin campeón todavía.')
              : '${traducir('Campeón')}: $campeon',
          style: AppTheme.body(size: 12, color: campeon == null ? AppColors.muted : AppColors.gold, weight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        if (l.isEmpty)
          Tx('Nadie en este peso todavía: ficha abajo.', style: AppTheme.body(size: 12.5, color: AppColors.muted))
        else
          for (final (int i, Fighter f) in l.indexed)
            Builder(builder: (_) {
              final ContratoDePeleador c = p.contratos[f.name]!;
              final int racha = p.rachas[f.name] ?? 0;
              final bool esCampeon = f.name == campeon;
              final int puesto = campeon == null ? i + 1 : i;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(children: [
                  SizedBox(
                    width: 30,
                    child: esCampeon
                        ? const Icon(Icons.emoji_events, size: 20, color: AppColors.gold)
                        : Text('#$puesto', style: AppTheme.stat(size: 14, color: AppColors.silver)),
                  ),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Flexible(
                          child: Tx(f.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
                        ),
                        if (p.despedidas.containsKey(f.name)) ...[
                          const SizedBox(width: 6),
                          const TagChip('Se despide', color: AppColors.cornerBlue),
                        ] else if (c.lesionado(ahora)) ...[
                          const SizedBox(width: 6),
                          const TagChip('Lesionado', color: AppColors.danger),
                        ] else if (c.peleas <= 0) ...[
                          const SizedBox(width: 6),
                          const TagChip('Sin contrato', color: AppColors.warning),
                        ] else if (pidenTitulo.contains(f.name)) ...[
                          const SizedBox(width: 6),
                          const TagChip('Pide el título', color: AppColors.gold),
                        ] else if (sinDefender.contains(f.name)) ...[
                          const SizedBox(width: 6),
                          const TagChip('Sin defender', color: AppColors.warning),
                        ],
                      ]),
                      Tx(
                          '${traducir('media')} ${f.mediaGeneral} · ${_record(f)} · ${fmtDinero(c.bolsa)} · ${c.peleas} ${traducir('peleas')} · ${traducir('ánimo')} ${c.animo}'
                          '${racha >= 2 ? ' · ${traducir('racha')} $racha' : ''}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.body(size: 11, color: c.animo < 35 ? AppColors.warning : AppColors.muted)),
                    ]),
                  ),
                  IconButton(
                    key: Key('cara-${f.name}'),
                    tooltip: traducir(p.cara == f.name ? 'La cara de la promotora' : 'Hacerle la cara de la promotora'),
                    icon: Icon(p.cara == f.name ? Icons.star : Icons.star_border,
                        size: 20, color: p.cara == f.name ? AppColors.gold : AppColors.muted),
                    onPressed: () async {
                      if (p.cara == f.name) {
                        m.quitarCara();
                        await _hecho('');
                        return;
                      }
                      if (!await _confirmar('¿TU CARA?',
                          '${f.name} vende más entradas cuando pelea, y más cuanto más gana. Si gana, llegan aficionados; si pierde, se van. Al renovar pedirá un 20% más.')) {
                        return;
                      }
                      await _hecho(m.elegirCara(f.name));
                    },
                  ),
                  IconButton(
                    key: Key('soltar-${f.name}'),
                    tooltip: traducir('Darle la carta de libertad'),
                    icon: const Icon(Icons.person_remove, size: 18, color: AppColors.muted),
                    onPressed: () async {
                      if (!await _confirmar('¿LE SUELTAS?',
                          '${f.name} queda libre y puede firmar con otra promotora.')) {
                        return;
                      }
                      m.soltar(f.name);
                      await _hecho('');
                    },
                  ),
                ]),
              );
            }),
        if (listos < 2 && l.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Tx('Con menos de dos listos no puedes montar una pelea en este peso.',
                style: AppTheme.body(size: 11.5, color: AppColors.warning)),
          ),
        if (l.length < 4)
          CtaButton(
            key: const Key('completarPeso'),
            label: l.isEmpty ? 'Fichar a cuatro' : 'Completar hasta cuatro',
            icon: Icons.group_add,
            height: 42,
            onPressed: p.contratos.length >= kPlantillaMaxima ? null : () async => _hecho(m.completarElPeso(peso)),
          ),
        if (l.isEmpty) ...[
          const SizedBox(height: 6),
          GhostButton(
            key: const Key('cerrarCategoria'),
            label: 'Cerrar la categoría',
            height: 38,
            onPressed: () async {
              _pesoVisto = null;
              await _hecho(m.cerrarCategoria(peso));
            },
          ),
        ],
      ],
    );
  }
  /// Los tuyos (establo, clientes, ojeados, ganadores de tus series): con un
  /// toque pelean en tu promotora. Aviso del jugador: "que puedas meter a tus
  /// luchadores más fácil en tu promotora".
  Widget _losTuyos() {
    final List<Fighter> l = m.tuyosSinFichar;
    return PanelCard(
      key: const Key('losTuyos'),
      etiqueta: 'Los tuyos',
      icono: Icons.diversity_3,
      acento: AppColors.success,
      extra: '${l.length}',
      children: [
        if (l.isEmpty)
          Tx('Todos los tuyos ya pelean para ti (o no tienes establo, clientes ni ojeados).',
              style: AppTheme.body(size: 12, color: AppColors.muted))
        else ...[
          Tx('Tu establo, tus clientes, los que ojeaste y los ganadores de tus series pelean en tus carteles sin pedir más.',
              style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          const SizedBox(height: 8),
          for (final f in l)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    // El nombre, entero: la etiqueta va debajo, no a su lado.
                    Tx(f.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    TagChip(m.deDondeEs(f), color: AppColors.success),
                    const SizedBox(height: 3),
                    Tx('${traducir(nombrePeso(f.weightClass))} · ${_record(f)} · ${fmtDinero(bolsaDeMercado(f))} ${traducir('por pelea')}',
                        maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 11, color: AppColors.muted)),
                    if (m.porQueNoFirma(f) case final String no)
                      Tx(no, style: AppTheme.body(size: 11, color: AppColors.warning)),
                  ]),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 92,
                  child: GhostButton(
                    key: Key('ficharTuyo-${f.name}'),
                    label: 'Fichar',
                    height: 34,
                    color: AppColors.success,
                    onPressed: m.porQueNoFirma(f) == null ? () async => _hecho(m.fichar(f)) : null,
                  ),
                ),
              ]),
            ),
          if (l.length > 1)
            CtaButton(
              key: const Key('ficharATodos'),
              label: '${traducir('Fichar a todos los tuyos')} (${l.length})',
              icon: Icons.group_add,
              height: 42,
              onPressed: () async => _hecho(m.ficharATodosLosTuyos()),
            ),
        ],
      ],
    );
  }

  /// A quién fichar en el peso que se mira: con el precio al que firma cada
  /// uno, y negociar la bolsa y las peleas.
  Widget _fichajes() {
    final String? peso = _peso;
    if (peso == null) return const SizedBox.shrink();
    final List<Fighter> l = [for (final f in m.fichablesDelPeso(peso)) if (!m.esDeTuGente(f)) f];
    return PanelCard(
      key: const Key('fichajes'),
      etiqueta: '${traducir('Fichajes')}: ${traducir(nombrePeso(peso))}',
      icono: Icons.person_add,
      acento: AppColors.success,
      children: [
        Tx('Firman por tu prestigio, tu nombre, pelear en casa y el dinero. Al lado de cada uno, lo que pide por pelea '
            '(y otro tanto si gana); negociando eliges bolsa y peleas.',
            style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        const SizedBox(height: 8),
        if (l.isEmpty)
          Tx('Nadie a tu alcance en este peso ahora mismo.', style: AppTheme.body(size: 12, color: AppColors.muted))
        else
          ColumnaPorPartes(key: ValueKey(peso), alAbrir: 3, children: [
          for (final f in l)
            Builder(builder: (_) {
              final int? firma = m.bolsaParaQueFirme(f);
              final bool deCasa = m.paisDe(f) == p.paisDeCasa;
              final int interes = m.interesDe(f).clamp(0, 100).toInt();
              final Color cInteres =
                  interes >= 60 ? AppColors.success : (interes >= 40 ? AppColors.gold : AppColors.warning);
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.fromLTRB(11, 9, 9, 9),
                decoration: const ShapeDecoration(
                  color: AppColors.card,
                  shape: CorteBorder(cut: 9, side: BorderSide(color: AppColors.border)),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Tx(f.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.body(size: 13.5, color: AppColors.text, weight: FontWeight.w700)),
                        // Su media de hoy: que no se fiche a ciegas.
                        Tx('${_ligaDe(f)} · ${_record(f)} · ${f.age} ${traducir('años')} · ${traducir('media')} ${f.mediaGeneral}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.body(size: 11, color: AppColors.muted)),
                      ]),
                    ),
                    if (deCasa) ...[
                      const SizedBox(width: 6),
                      const TagChip('De casa', color: AppColors.cornerBlue),
                    ],
                    if (firma == null) ...[
                      const SizedBox(width: 6),
                      const TagChip('Aún no', color: AppColors.warning),
                    ],
                  ]),
                  const SizedBox(height: 7),
                  // Cuánto le apetece firmar contigo.
                  Row(children: [
                    Tx('Interés', style: AppTheme.label(size: 9.5, color: AppColors.muted)),
                    const SizedBox(width: 8),
                    Expanded(child: GlowBar(value: interes / 100, color: cInteres, height: 5)),
                    const SizedBox(width: 8),
                    Text('$interes', style: AppTheme.stat(size: 13, color: cInteres)),
                  ]),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(
                      child: GhostButton(
                        key: Key('fichar-${f.name}'),
                        label: firma == null ? 'No firma' : '${traducir('Fichar')} · ${fmtDinero(firma)}',
                        height: 34,
                        color: AppColors.success,
                        onPressed: firma == null ? null : () async => _hecho(m.fichar(f, bolsa: firma)),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: GhostButton(
                        key: Key('negociar-${f.name}'),
                        label: 'Negociar',
                        height: 34,
                        onPressed: () => _negociar(f),
                      ),
                    ),
                  ]),
                ]),
              );
            }),
          ]),
      ],
    );
  }

  /// La mesa de un fichaje: la bolsa (de la mitad al triple de la de
  /// mercado) y cuántas peleas firma, con su interés al momento.
  Future<void> _negociar(Fighter f) async {
    final int mercado = bolsaDeMercado(f);
    final int paso = max(50, ((mercado * 0.1) / 50).round() * 50);
    int bolsa = m.bolsaParaQueFirme(f) ?? mercado;
    int peleas = 3;
    final (int, int)? trato = await showModalBottomSheet<(int, int)>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(builder: (ctx, set) {
        final int interes = m.interesDe(f, bolsa: bolsa);
        final bool firma = m.porQueNoFirma(f, bolsa: bolsa) == null;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Tx(f.name.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 20)),
              Tx('${traducir(nombrePeso(f.weightClass))} · ${_ligaDe(f)} · ${_record(f)} · ${traducir('pide')} ${fmtDinero(mercado)}',
                  style: AppTheme.body(size: 12, color: AppColors.silver)),
              const SizedBox(height: 14),
              Tx('Bolsa por pelea', style: AppTheme.label(size: 11, color: AppTheme.skin.ink)),
              const SizedBox(height: 4),
              Contador(
                ancho: true,
                valor: fmtDinero(bolsa),
                tamano: 26,
                color: AppColors.gold,
                claveMenos: const Key('menosBolsa'),
                claveMas: const Key('masBolsa'),
                alMenos: bolsa - paso >= (mercado / 2).round() ? () => set(() => bolsa -= paso) : null,
                alMas: bolsa + paso <= mercado * 3 ? () => set(() => bolsa += paso) : null,
              ),
              Tx('Si gana, el doble: ${fmtDinero(bolsa * 2)}.',
                  style: AppTheme.body(size: 11.5, color: AppColors.muted)),
              const SizedBox(height: 12),
              Tx('Peleas de contrato', style: AppTheme.label(size: 11, color: AppTheme.skin.ink)),
              const SizedBox(height: 6),
              Wrap(spacing: 8, children: [
                for (final n in const [1, 3, 5])
                  ChipCinta(
                    key: Key('peleasContrato-$n'),
                    n == 1 ? '1 pelea' : '$n peleas',
                    elegida: peleas == n,
                    onTap: () => set(() => peleas = n),
                  ),
              ]),
              const SizedBox(height: 14),
              MiniMeter(
                label: 'Interés',
                valor: '$interes',
                fraccion: interes / 100,
                color: firma ? AppColors.success : AppColors.warning,
                icono: Icons.handshake,
              ),
              const SizedBox(height: 6),
              Tx(
                firma
                    ? 'Firma por esto.'
                    : (m.porQueNoFirma(f, bolsa: bolsa) ?? ''),
                style: AppTheme.body(size: 12, color: firma ? AppColors.success : AppColors.warning),
              ),
              const SizedBox(height: 12),
              CtaButton(
                key: const Key('firmarFichaje'),
                label: 'Firmar',
                icon: Icons.draw,
                onPressed: firma ? () => Navigator.pop(ctx, (bolsa, peleas)) : null,
              ),
            ]),
          ),
        );
      }),
    );
    if (trato == null || !mounted) return;
    await _hecho(m.fichar(f, bolsa: trato.$1, peleas: trato.$2));
  }
  // ── Tu agencia ───────────────────────────────────────────────────────────

  Agencia get a => v!.agencia!;

  /// Los anuncios con recompensa de la agencia: una vez al mes cada uno.
  List<Widget> _anunciosDeLaAgencia() => [
        if (m.puedesHacerCenaConClientes)
          BotonDeAnuncio(
            key: const Key('cenaConClientes'),
            titulo: 'Cena con tus clientes',
            descripcion: 'Invitas a cenar a todos los que representas: se sienten cuidados y se quejan menos. '
                'Una vez al mes.',
            premio: '+$kSatisfaccionPorCena ${traducir('de contento a cada uno')}',
            alCobrar: () async {
              final int n = m.hacerCenaConClientes();
              await _hecho(n > 0 ? '${traducir('Cena con tus clientes')}: +$kSatisfaccionPorCena ${traducir('de contento a cada uno')}' : '');
            },
          ),
        if (m.puedesIrAlPodcast)
          BotonDeAnuncio(
            key: const Key('podcastDeAgencia'),
            titulo: 'Entrevista en un podcast',
            descripcion: 'Te sientas en un podcast de MMA a contar cómo llevas a tus peleadores. '
                'Tu agencia gana nombre y más peleadores querrán firmar contigo. Una vez al mes.',
            premio: '+$kFamaPorPodcast ${traducir('de nombre')}',
            alCobrar: () async {
              final int n = m.irAlPodcast();
              await _hecho(n > 0 ? '${traducir('Entrevista en un podcast')}: +$n ${traducir('de nombre')}' : '');
            },
          ),
        if (m.puedesHacerRondaDeLlamadas)
          BotonDeAnuncio(
            key: const Key('rondaDeLlamadas'),
            titulo: 'Ronda de llamadas',
            descripcion: 'Una mañana al teléfono con los matchmakers de las promotoras de tus clientes. '
                'Con mejor relación, mejores bolsas. Una vez al mes.',
            premio: '+$kRelacionPorLlamadas ${traducir('con cada promotora')}',
            alCobrar: () async {
              final int n = m.hacerRondaDeLlamadas();
              await _hecho(n > 0 ? '${traducir('Ronda de llamadas')}: +$kRelacionPorLlamadas ${traducir('con cada promotora')}' : '');
            },
          ),
      ];

  Widget _pestanaAgencia(int pagina) {
    if (!a.activa) {
      return _lista([
        PanelCard(
          etiqueta: 'Tu agencia',
          icono: Icons.handshake,
          acento: AppColors.warning,
          children: [
            Tx(a.fin!, style: AppTheme.body(size: 13.5, color: AppColors.text)),
            Tx('${traducir('Comisiones cobradas')}: ${fmtDinero(a.ganado)}',
                style: AppTheme.body(size: 12.5, color: AppColors.silver)),
          ],
        ),
      ]);
    }
    return switch (pagina) {
      1 => _lista(key: const Key('listaAgencia'), [
          _paraQue(1),
          TutorialAncla(AnclaTutorial.agClientes, margen: kMargenDeTarjeta, child: _representados()),
        ]),
      2 => _lista(key: const Key('listaAgencia'), [
          _paraQue(2),
          _selectorDeSub(2),
          if (_subDe(2) == 0)
            TutorialAncla(AnclaTutorial.agRepresentables, margen: kMargenDeTarjeta, child: _ojeadosYRepresentables())
          else
            _viajes(),
        ]),
      3 => _lista(key: const Key('listaAgencia'), [
          _paraQue(3),
          TutorialAncla(AnclaTutorial.agComision, margen: kMargenDeTarjeta, child: PanelCard(
            key: const Key('comisionAgencia'),
            etiqueta: 'Tu comisión',
            icono: Icons.percent,
            children: [
              Tx('Con menos comisión firman más; con más, ganas más por cada uno.',
                  style: AppTheme.body(size: 12, color: AppColors.muted)),
              const SizedBox(height: 8),
              Row(children: [
                for (final (i, c) in kComisiones.indexed) ...[
                  Expanded(
                    child: _opcion('$c%', i == 0 ? traducir('firman más') : (i == 2 ? traducir('firman menos') : null),
                        a.comision == c, () => setState(() => m.ponerComision(c))),
                  ),
                  if (i < kComisiones.length - 1) const SizedBox(width: 6),
                ],
              ]),
            ],
          )),
          SeccionPlegable(
            id: 'agencia-personal',
            titulo: 'Tu personal',
            icono: Icons.badge,
            resumen: '${a.personal.values.fold(0, (x, y) => x + y)} ${traducir('personas en nómina')} · '
                '${a.ojeadoresFijos.length} ${traducir('ojeadores fijos')}',
            cifra: '${a.personal.values.fold(0, (x, y) => x + y)}',
            children: [_personalDeAgencia()],
          ),
          SeccionPlegable(
            id: 'agencia-promotoras',
            titulo: 'Las promotoras',
            icono: Icons.handshake,
            resumen: 'Cómo te llevas con cada una: con buena relación, mejores bolsas.',
            children: [_relacionesConPromotoras()],
          ),
          SeccionPlegable(
            id: 'agencia-cuentas',
            titulo: 'El dinero',
            icono: Icons.receipt_long,
            resumen: '${traducir('Comisiones cobradas')}: ${fmtDinero(a.ganado)}',
            cifra: cifraCorta(a.ganado),
            abiertaAlEmpezar: true,
            children: [_cuentasDeLaAgencia()],
          ),
          TarjetaDelOficio(m, Camino.agencia, alCambiar: _hecho),
          _metas(OficioDeMeta.agencia),
          _legado(),
          const SizedBox(height: 8),
          CtaButton(
            key: const Key('venderAgencia'),
            label: '${traducir('Vender la agencia por')} ${fmtDinero(m.valorDeLaAgencia)}',
            icon: Icons.sell,
            height: 42,
            onPressed: () async {
              if (!await _confirmar('¿LA VENDES?',
                  '${traducir('Otra agencia se queda con tus clientes. Tú cobras')} ${fmtDinero(m.valorDeLaAgencia)}. ${traducir('Queda en tu legado.')}')) {
                return;
              }
              await _hecho(m.venderAgencia());
            },
          ),
          const SizedBox(height: 8),
          GhostButton(
            label: 'Cerrar la agencia',
            onPressed: () async {
              if (!await _confirmar('¿CIERRAS LA AGENCIA?', 'Dejas de representar a todos.')) return;
              m.cerrarLaAgencia();
              await _hecho('');
            },
          ),
        ]),
      _ => _lista(key: const Key('listaAgencia'), [
          _paraQue(0),
          _avisos(m.avisosDeLaAgencia),
          PanelCard(
            etiqueta: 'Tu agencia',
            icono: Icons.handshake,
            extra: '${a.representados.length}/${m.representadosMaximosAhora}',
            children: [
              Tx(categoriaDeAgencia(a.fama),
                  style: AppTheme.body(size: 12.5, color: AppTheme.skin.ink, weight: FontWeight.w700)),
              const SizedBox(height: 4),
              StatLine('Nombre', a.fama),
              _fila('Comisiones cobradas', fmtDinero(a.ganado)),
              _fila('Cinturones de los tuyos', '${a.titulos}'),
              _fila('Tu comisión', '${a.comision}%'),
            ],
          ),
          ..._crisisDeLosClientes(),
          ..._ofertasDeLaAgencia(),
          // Lo urgente (crisis, ofertas) antes que los anuncios.
          ..._anunciosDeLaAgencia(),
          if (a.ofertas.isEmpty && a.pactadas.isEmpty)
            FilaLinea(
              key: const Key('irAClientes'),
              titulo: a.representados.isEmpty ? 'Aún no representas a nadie' : 'Busca pelea a tus clientes',
              detalle: a.representados.isEmpty
                  ? traducir('En Fichajes tienes a quién representar.')
                  : traducir('En Clientes, cada uno tiene sus acciones.'),
              icono: a.representados.isEmpty ? Icons.person_search : Icons.groups,
              onTap: () => setState(() => _paginas[Rol.agencia] = a.representados.isEmpty ? 2 : 1),
            ),
          ..._bloqueDelMes(),
        ]),
    };
  }

  String _mesTexto(int mesAbs) {
    final int ano = (mesAbs - 1) ~/ 12;
    final int mes = mesAbs - ano * 12;
    return '${traducir(kMesesCortos[(mes - 1).clamp(0, 11)])} $ano';
  }

  List<Widget> _ofertasDeLaAgencia() {
    final List<Widget> l = [];
    // Dos tarjetas con la misma clave rompen la lista: una partida de antes
    // puede traer dos ofertas para el mismo.
    final Set<String> vistos = {};
    for (final o in List<OfertaDePelea>.from(a.ofertas)) {
      final String liga = _siglas(o.liga);
      final String clave = vistos.add(o.cliente) ? o.cliente : '${o.cliente}-${l.length}';
      l.add(PanelCard(
        key: Key('oferta-$clave'),
        etiqueta: o.titulo ? 'Por el título' : 'Oferta de pelea',
        icono: o.titulo ? Icons.emoji_events : Icons.sports_mma,
        acento: o.titulo ? AppColors.gold : AppColors.success,
        children: [
          Tx('${o.cliente} vs ${o.rival}', style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
          if (o.conflicto)
            Tx('Los dos son tuyos: cobras de los dos, pero el que pierda te lo tendrá en cuenta.',
                style: AppTheme.body(size: 11.5, color: AppColors.warning)),
          Tx('$liga · ${_mesTexto(o.mes)} · ${traducir('bolsa')} ${fmtDinero(o.bolsa)} '
              '(${traducir('el doble si gana')})',
              style: AppTheme.body(size: 12, color: AppColors.silver)),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
                child: CtaButton(
                    key: Key('aceptar-$clave'), label: 'Aceptar', height: 38, onPressed: () => _negociarClausula(o))),
            const SizedBox(width: 6),
            Expanded(child: GhostButton(label: 'Pedir más', height: 38, onPressed: () => _hecho(m.pedirMas(o)))),
            const SizedBox(width: 6),
            Expanded(
              child: GhostButton(
                label: 'No',
                height: 38,
                onPressed: () async {
                  m.rechazarOferta(o);
                  await _hecho('');
                },
              ),
            ),
          ]),
        ],
      ));
    }
    if (a.pactadas.isNotEmpty) {
      l.add(PanelCard(
        etiqueta: 'Peleas pactadas',
        icono: Icons.event_available,
        children: [
          for (final o in a.pactadas)
            _fila('${o.cliente} vs ${o.rival}${o.titulo ? ' (${traducir('título')})' : ''}',
                '${_mesTexto(o.mes)} · ${fmtDinero(o.bolsa)}'),
        ],
      ));
    }
    return l;
  }

  Widget _representados() {
    final int ahora = mesAbsoluto(m.year, m.month);
    return PanelCard(
      key: const Key('representados'),
      etiqueta: 'Tus representados',
      icono: Icons.badge,
      children: [
        if (a.representados.isEmpty)
          Tx('Aún no representas a nadie.', style: AppTheme.body(size: 12.5, color: AppColors.muted))
        else
          for (final e in a.representados.entries)
            Builder(builder: (_) {
              final Fighter? f = m.delMundo(e.key);
              if (f == null) return const SizedBox.shrink();
              final Representado rep = e.value;
              final int patrocinio =
                  a.patrocinios.where((x) => x.cliente == f.name).fold(0, (s, x) => s + x.mensual);
              return _tarjetaDeCliente(f, rep, patrocinio: patrocinio, acaba: rep.hasta - ahora <= 3);
            }),
      ],
    );
  }

  /// Un representado: quién es, cuánto vale y cómo está contigo.
  Widget _tarjetaDeCliente(Fighter f, Representado rep, {required int patrocinio, required bool acaba}) {
    final bool campeon = f.rank == 0;
    final Color animo = rep.satisfaccion < 45
        ? AppColors.warning
        : (rep.satisfaccion >= 70 ? AppColors.success : AppTheme.skin.ink);
    Widget dato(String rotulo, String valor, {Color? color}) => Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(rotulo, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.label(size: 9.5, color: AppColors.muted)),
            const SizedBox(height: 2),
            Text(valor, maxLines: 1, style: AppTheme.stat(size: 14, color: color ?? AppColors.text)),
          ]),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Pressable(
        key: Key('cliente-${f.name}'),
        onTap: () => _accionesDeCliente(f),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
          decoration: ShapeDecoration(
            color: AppColors.card,
            shape: CorteBorder(
                cut: 10,
                side: BorderSide(color: campeon ? AppColors.gold.withValues(alpha: 0.6) : AppColors.border)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  color: campeon ? null : AppColors.surface,
                  gradient: campeon ? Marca.metal : null,
                  shape: OctagonBorder(
                      cut: 11,
                      side: BorderSide(color: campeon ? Marca.tinta : AppTheme.skin.ink.withValues(alpha: 0.5))),
                ),
                child: campeon
                    ? const Icon(Icons.emoji_events, size: 19, color: Marca.tinta)
                    : Text(f.rank <= 15 ? '#${f.rank}' : '—',
                        style: AppTheme.stat(size: 13, color: AppTheme.skin.ink)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Tx(f.name.toUpperCase(),
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 17)),
                  Tx('${_ligaDe(f)} · ${traducir(nombrePeso(f.weightClass))} · ${_record(f)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(size: 11.5, color: AppColors.silver)),
                ]),
              ),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              dato('Valor', fmtDinero(valorDeMercado(f)), color: AppColors.gold),
              dato('Sin pelear', '${rep.mesesSinPelear} ${traducir(rep.mesesSinPelear == 1 ? 'mes' : 'meses')}',
                  color: rep.mesesSinPelear >= 6 ? AppColors.warning : null),
              dato('Contrato hasta', _mesTexto(rep.hasta), color: acaba ? AppColors.warning : null),
            ]),
            const SizedBox(height: 10),
            MiniMeter(
              label: 'Contento contigo',
              valor: '${rep.satisfaccion}',
              fraccion: rep.satisfaccion / 100,
              color: animo,
              icono: Icons.favorite,
            ),
            if (patrocinio > 0 || acaba) ...[
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: [
                if (patrocinio > 0) TagChip('${traducir('Patrocinio')} ${fmtDinero(patrocinio)}', color: AppColors.success),
                if (acaba) const TagChip('El contrato acaba pronto', color: AppColors.warning),
              ]),
            ],
          ]),
        ),
      ),
    );
  }

  /// Aceptar es negociar: cómo se cobra la bolsa.
  Future<void> _negociarClausula(OfertaDePelea o) async {
    final ClausulaDeBolsa? c = await showModalBottomSheet<ClausulaDeBolsa>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (ctx) => SafeArea(
        child: ListView(
          key: const Key('negociarClausula'),
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          children: [
            Tx('CÓMO SE COBRA', style: AppTheme.display(size: 20)),
            Tx('${o.cliente} vs ${o.rival} · ${traducir('bolsa')} ${fmtDinero(o.bolsa)}',
                style: AppTheme.body(size: 12.5, color: AppColors.muted)),
            const SizedBox(height: 10),
            for (final x in ClausulaDeBolsa.values)
              FilaLinea(
                key: Key('clausula-${x.name}'),
                titulo: nombreDeLaClausula(x),
                detalle: descripcionDeLaClausula(x),
                icono: Icons.request_quote,
                onTap: () => Navigator.of(ctx).pop(x),
              ),
          ],
        ),
      ),
    );
    if (c == null) return;
    await _hecho(m.aceptarOferta(o, clausula: c));
  }

  /// Las crisis de imagen de tus clientes: respondes tú.
  List<Widget> _crisisDeLosClientes() => [
        for (final c in [...m.crisisDeClientes])
          PanelCard(
            key: Key('crisis-${c.cliente}'),
            etiqueta: 'Crisis de imagen',
            icono: Icons.report,
            acento: AppColors.danger,
            children: [
              Tx('${c.cliente}: ${traducir(nombreDeLaCrisis(c.tipo)).toLowerCase()}',
                  style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
              Tx('Comunicado: barato y se pasa página. Abogado: lo arregla (gratis si lo tienes en plantilla). '
                  'Silencio: puede olvidarse o costarle los patrocinios.',
                  style: AppTheme.body(size: 11.5, color: AppColors.muted)),
              const SizedBox(height: 8),
              Row(children: [
                for (final (i, r) in RespuestaACrisis.values.indexed) ...[
                  Expanded(
                    child: GhostButton(
                      key: Key('crisis-${r.name}'),
                      label: r == RespuestaACrisis.comunicado
                          ? 'Comunicado'
                          : (r == RespuestaACrisis.abogado ? 'Abogado' : 'Silencio'),
                      height: 36,
                      onPressed: () => _hecho(m.resolverCrisis(c, r)),
                    ),
                  ),
                  if (i < RespuestaACrisis.values.length - 1) const SizedBox(width: 6),
                ],
              ]),
            ],
          ),
      ];

  /// La relación con las promotoras de tus clientes.
  Widget _relacionesConPromotoras() {
    final Set<String> ligas = {
      for (final n in a.representados.keys)
        if (m.delMundo(n) case final Fighter f)
          if (ligaDeEtiqueta(f.leagueTag) case final String l) l,
      ...m.relacionConPromotoras.keys,
    };
    return PanelCard(
      key: const Key('relacionesPromotoras'),
      etiqueta: 'Relación con las promotoras',
      icono: Icons.handshake_outlined,
      children: [
        if (ligas.isEmpty)
          Tx('Cuando representes a alguien, aquí verás cómo te llevas con su promotora.',
              style: AppTheme.body(size: 12, color: AppColors.muted)),
        for (final l in ligas)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(children: [
              SizedBox(width: 56, child: Tx(_siglas(l), style: AppTheme.body(size: 12.5, color: AppColors.text, weight: FontWeight.w700))),
              Expanded(
                child: GlowBar(
                  value: m.relacionCon(l) / 100,
                  color: m.relacionCon(l) >= 60
                      ? AppColors.success
                      : (m.relacionCon(l) >= 40 ? AppColors.warning : AppColors.danger),
                  height: 5,
                ),
              ),
              const SizedBox(width: 8),
              Tx('${m.relacionCon(l)}', style: AppTheme.stat(size: 13)),
            ]),
          ),
        const SizedBox(height: 4),
        Tx('Sube aceptando sus ofertas; baja rechazando y apretando. Con buena relación llegan más ofertas y mejor pagadas.',
            style: AppTheme.body(size: 11, color: AppColors.muted)),
      ],
    );
  }

  Future<void> _accionesDeCliente(Fighter f) async {
    final String? r = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (ctx) {
        Widget accion(String titulo, String detalle, String Function() hacer) => FilaLinea(
              titulo: titulo,
              detalle: detalle,
              onTap: () => Navigator.of(ctx).pop(hacer()),
            );
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.8),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              children: [
                Tx(f.name, style: AppTheme.display(size: 20)),
                Tx('${_ligaDe(f)} · ${_record(f)} · ${traducir('techo')} ${m.techoDe(f).texto}',
                    style: AppTheme.body(size: 12, color: AppColors.muted)),
                const SizedBox(height: 10),
                accion('Buscarle pelea', 'Una oferta de su promotora, una vez al mes.', () => m.buscarPelea(f.name)),
                if (f.rank >= 1 && f.rank <= 3)
                  accion('Campaña por el título', 'Cuesta 3.000 y no siempre sale.', () => m.campanaPorElTitulo(f.name)),
                accion('Buscarle patrocinador', 'Te llevas tu parte cada mes.', () => m.buscarPatrocinioParaCliente(f.name)),
                accion('Pagarle un campamento', 'Mejora un poco, sin pasar de su techo.', () => m.pagarCampamento(f.name)),
                accion('Ronda de medios', 'Entrevistas y pódcast: más seguidores.', () => m.rondaDeMedios(f.name)),
                accion('Buscarle una promotora mayor', 'Una vez cada tres meses.', () => m.buscarleUnaPromotoraMejor(f.name)),
                const SizedBox(height: 8),
                Tx('PLAN DE CARRERA', style: AppTheme.label(size: 10.5, color: AppColors.muted)),
                const SizedBox(height: 4),
                for (final p in PlanDeCarrera.values)
                  accion(
                      '${traducir(nombreDelPlanDeCarrera(p))}${(m.planesDeCarrera[f.name] ?? PlanDeCarrera.dinero) == p ? ' · ${traducir('ahora')}' : ''}',
                      descripcionDelPlanDeCarrera(p), () {
                    m.ponerPlanDeCarrera(f.name, p);
                    return '${traducir('Plan de carrera de')} ${f.name}: ${traducir(nombreDelPlanDeCarrera(p)).toLowerCase()}.';
                  }),
                const SizedBox(height: 8),
                Tx('IMAGEN Y NEGOCIO', style: AppTheme.label(size: 10.5, color: AppColors.muted)),
                const SizedBox(height: 4),
                if (f.rank >= 1 && f.rank <= 10)
                  accion('Provocar en redes a uno de arriba', 'Si cuela, pelea grande y mejor bolsa; si no, el ridículo.',
                      () => m.provocarEnRedes(f.name)),
                accion(
                    m.lineasDeRopa.containsKey(f.name) ? 'Su línea de ropa' : 'Lanzar su línea de ropa',
                    m.lineasDeRopa.containsKey(f.name)
                        ? '${fmtDinero(m.lineasDeRopa[f.name]!)} de ventas al mes; el $kParteDeLaRopa% es tuyo.'
                        : '${traducir('Cuesta')} ${fmtDinero(kCosteDeLaLineaDeRopa)}; hace falta nombre en redes.',
                    () => m.lanzarLineaDeRopa(f.name)),
                accion('Adelantarle ${fmtDinero(kAdelantoDeBolsa)}', 'Lo devuelve de sus bolsas. Le ganas para siempre.',
                    () => m.adelantarBolsa(f.name)),
                const SizedBox(height: 8),
                Tx('CATEGORÍA', style: AppTheme.label(size: 10.5, color: AppColors.muted)),
                const SizedBox(height: 4),
                accion('Subir de categoría', 'Más rápido, pero pega menos para el peso. Empieza sin ranking.',
                    () => m.cambiarDeCategoriaAlCliente(f.name, subir: true)),
                accion('Bajar de categoría', 'Más grande y duro, pero el corte le quita aire. Empieza sin ranking.',
                    () => m.cambiarDeCategoriaAlCliente(f.name, subir: false)),
                accion('Dejar de representarle', 'Termina vuestra relación.', () {
                  m.dejarDeRepresentar(f.name);
                  return '';
                }),
              ],
            ),
          ),
        );
      },
    );
    if (r != null) await _hecho(r);
  }

  Widget _personalDeAgencia() {
    return PanelCard(
      key: const Key('personalAgencia'),
      etiqueta: 'Personal',
      icono: Icons.groups_2,
      children: [
        for (final puesto in PuestoDeAgencia.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Tx('${traducir(nombreDelPuestoDeAgencia(puesto))} · ${fmtDinero(sueldoDelPuestoDeAgencia(puesto))}/${traducir('mes')}',
                      style: AppTheme.body(size: 12, color: AppColors.text, weight: FontWeight.w700)),
                  Tx(queHaceElPuestoDeAgencia(puesto), style: AppTheme.body(size: 11, color: AppColors.muted)),
                ]),
              ),
              Contador(
                valor: '${a.cuantos(puesto)}',
                color: a.cuantos(puesto) > 0 ? AppColors.gold : AppColors.muted,
                alMenos: a.cuantos(puesto) > 0
                    ? () async {
                        m.cambiarPersonalDeAgencia(puesto, -1);
                        await _hecho('');
                      }
                    : null,
                alMas: () async {
                  m.cambiarPersonalDeAgencia(puesto, 1);
                  await _hecho('');
                },
              ),
            ]),
          ),
      ],
    );
  }

  Widget _viajes() {
    final int faltan = m.mesesParaViajar;
    return PanelCard(
      key: const Key('viajesDeOjeo'),
      etiqueta: 'Viajes de ojeo',
      foto: Escena.entreno,
      fotoClave: 2,
      icono: Icons.flight,
      children: [
        Tx(
            faltan > 0
                ? '${traducir('Próximo viaje en')} $faltan ${traducir(faltan == 1 ? 'mes' : 'meses')}.'
                : traducir('Viajas a ver promesas: vuelves con nombres y sabiendo más de su techo.'),
            style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        const SizedBox(height: 8),
        if (m.puedesViajarYa)
          BotonDeAnuncio(
            key: const Key('viajarYa'),
            titulo: 'Ojeo exprés',
            descripcion: 'Puedes volver a viajar sin esperar. El viaje se paga igual. Una vez al mes.',
            premio: 'otro viaje ya',
            alCobrar: () {
              m.viajarYa();
              _hecho('');
            },
          ),
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(children: [
            Expanded(child: Tx('Destino y viaje', style: AppTheme.label(size: 10.5, color: AppColors.muted))),
            Flexible(
              child: Tx('${traducir('Ojeador fijo')} · ${fmtDinero(kSueldoDeOjeador)}/${traducir('mes')}',
                  textAlign: TextAlign.end, style: AppTheme.label(size: 10.5, color: AppColors.muted)),
            ),
          ]),
        ),
        for (final d in kDestinosDeOjeo)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              Expanded(
                child: _opcion(
                    d.nombre,
                    a.ojeadoresFijos.contains(d.nombre)
                        ? '${fmtDinero(d.coste)} · ${traducir('tienes a alguien allí')}'
                        : fmtDinero(d.coste),
                    a.ojeadoresFijos.contains(d.nombre),
                    faltan == 0 && m.money >= d.coste ? () => _viajar(d) : null),
              ),
              const SizedBox(width: 4),
              Interruptor(
                value: a.ojeadoresFijos.contains(d.nombre),
                onChanged: (x) async {
                  m.cambiarOjeadorFijo(d.nombre, x);
                  await _hecho('');
                },
              ),
            ]),
          ),
      ],
    );
  }

  Future<void> _viajar(DestinoDeOjeo d) async {
    final List<Fighter> vistos = m.viajarAOjear(d);
    await _hecho('');
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Tx(d.nombre.toUpperCase(), style: AppTheme.display(size: 20)),
        content: SizedBox(
          width: 340,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (vistos.isEmpty)
              Tx('No encuentras a nadie que merezca la pena.', style: AppTheme.body(size: 13))
            else
              for (final f in vistos)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Tx('${f.name}, ${f.age} · ${_record(f)} · ${traducir('techo')} ${m.techoDe(f).texto}',
                      style: AppTheme.body(size: 12.5, color: AppColors.text)),
                ),
            const SizedBox(height: 12),
            CtaButton(label: 'Seguir', onPressed: () => Navigator.of(ctx).pop()),
          ]),
        ),
      ),
    );
  }

  Widget _ojeadosYRepresentables() {
    final List<Fighter> l = m.representables();
    return PanelCard(
      key: const Key('representables'),
      etiqueta: 'A quién representar',
      icono: Icons.person_search,
      acento: AppColors.success,
      children: [
        if (l.isEmpty)
          Tx('Nadie a la vista. Viaja a ojear.', style: AppTheme.body(size: 12.5, color: AppColors.muted))
        else
          for (final f in l)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  Flexible(
                    child: Tx(f.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(size: 12.5, color: AppColors.text, weight: FontWeight.w700)),
                  ),
                  if (a.ojeados.contains(f.name) || m.esCompanero(f.name)) ...[
                    const SizedBox(width: 6),
                    const TagChip('Tu gente', color: AppColors.success),
                  ],
                ]),
                Tx(
                    '${_ligaDe(f)} · ${f.age} ${traducir('años')} · ${_record(f)} · ${traducir('valor')} ${fmtDinero(valorDeMercado(f))}'
                    '${a.ojeados.contains(f.name) ? ' · ${traducir('techo')} ${m.techoDe(f).texto}' : ''}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 11, color: AppColors.muted)),
                const SizedBox(height: 4),
                Row(children: [
                  Expanded(
                    child: GhostButton(label: 'Representar', height: 34, onPressed: () async => _hecho(m.representar(f))),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: GhostButton(
                      label: '${traducir('Con prima')} ${fmtDinero(10000)}',
                      height: 34,
                      onPressed: () async => _hecho(m.representar(f, primaDeFichaje: 10000)),
                    ),
                  ),
                ]),
              ]),
            ),
      ],
    );
  }

  Widget _cuentasDeLaAgencia() {
    final int ano = m.year;
    final Map<String, int> r = a.resumenDelAno(ano);
    final int resultado = a.resultadoDelAno(ano);
    return PanelCard(
      key: const Key('cuentasAgencia'),
      etiqueta: 'Las cuentas',
      icono: Icons.account_balance,
      extra: '$ano',
      children: [
        if (r.isEmpty)
          Tx('Este año aún no hay movimientos.', style: AppTheme.body(size: 12, color: AppColors.muted))
        else ...[
          for (final e in r.entries.toList()..sort((x, y) => y.value.compareTo(x.value)))
            _fila(e.key, fmtDinero(e.value), color: e.value >= 0 ? AppColors.success : AppColors.danger),
          const Divider(color: AppColors.border),
          _fila('Resultado del año', fmtDinero(resultado), color: resultado >= 0 ? AppColors.success : AppColors.danger),
        ],
      ],
    );
  }
}

/// Los caminos de la segunda vida para la pantalla de la retirada y para el
/// entrenador entre pupilos: cada uno lo empieza y abre la pantalla.
List<Widget> botonesDeSegundaVida(BuildContext context, Manager m) {
  final int fama = m.famaDeRetirado;
  final String? cadena = m.cadenaPara(fama)?.siglas;
  final String? sinPromotora = m.motivoParaNoPromotor;
  Future<void> empezar(void Function() como) async {
    como();
    await SaveGame.save(m);
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
        context, MaterialPageRoute(builder: (_) => DespuesScreen(manager: m)), (route) => false);
  }

  return [
    TarjetaDeOpcion(
      key: const Key('serComentarista'),
      icono: Icons.mic,
      titulo: 'Ser comentarista',
      foto: Escena.prensa,
      fotoClave: 0,
      flecha: true,
      detalle: cadena == null
          ? 'Ahora mismo ninguna cadena busca comentaristas.'
          : '${traducir('Con tu fama')} ($fama), $cadena ${traducir('te sentaría en su mesa: narras la estelar y te mojas con un pronóstico.')}',
      alElegir: cadena == null ? null : () => empezar(m.empezarComoComentarista),
    ),
    TarjetaDeOpcion(
      key: const Key('montarPromotora'),
      icono: Icons.stadium,
      titulo: 'Montar una promotora',
      foto: Escena.pabellon,
      fotoClave: 1,
      flecha: true,
      detalle: 'Tu propia liga regional, con su caja: fichas, montas los carteles y cuadras las cuentas.',
      nota: sinPromotora,
      alElegir: sinPromotora == null ? () => empezar(m.empezarComoPromotor) : null,
    ),
    TarjetaDeOpcion(
      key: const Key('serManager'),
      icono: Icons.handshake,
      titulo: 'Ser mánager',
      foto: Escena.firma,
      fotoClave: 1,
      flecha: true,
      detalle: 'Representa a peleadores, viaja a ojear promesas y cobra tu parte de cada bolsa. Todo se puede llevar a la vez.',
      alElegir: () => empezar(m.empezarComoManager),
    ),
    TarjetaDeOpcion(
      key: const Key('loQueTeLlevas'),
      icono: Icons.phone_in_talk,
      titulo: 'Quién te coge el teléfono',
      foto: Escena.historia,
      fotoClave: 1,
      flecha: true,
      detalle: 'Lo que ven en ti, la gente que te debe una, un sitio en la agencia de otro o el nombre de una promotora cerrada.',
      alElegir: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => OficiosScreen(manager: m, alEmpezar: () => empezar(() {})))),
    ),
  ];
}

/// El siguiente paso de un oficio: qué es, a qué página lleva y qué traer a la
/// vista allí.
class _Paso {
  final String texto;
  final IconData icono;
  final int pagina;
  final int sub;
  final String clave;

  /// En la plantilla, el peso que enseñar.
  final String? peso;

  const _Paso(this.texto, this.icono, this.pagina, this.sub, this.clave, {this.peso});
}

/// Las metas de un oficio, plegadas (lib/metas_de_negocio.dart).
Widget metasDelOficio(Manager m, OficioDeMeta oficio) {
  final List<(MetaDeNegocio, int, int, bool)> l = m.metasDe(oficio);
  if (l.isEmpty) return const SizedBox.shrink();
  final int hechas = l.where((x) => x.$4).length;
  // Primero las que faltan, las más cerca de cumplirse arriba.
  final List<(MetaDeNegocio, int, int, bool)> orden = [...l]..sort((x, y) {
      if (x.$4 != y.$4) return x.$4 ? 1 : -1;
      return (y.$2 / y.$3).compareTo(x.$2 / x.$3);
    });
  return SeccionPlegable(
    id: 'metas-${oficio.name}',
    titulo: 'Metas',
    icono: Icons.flag,
    resumen: '$hechas ${traducir('de')} ${l.length} ${traducir('cumplidas')}',
    cifra: '$hechas/${l.length}',
    children: [
      for (final (meta, llevas, hace, hecha) in orden)
        Padding(
          key: Key('meta-${meta.id}'),
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(hecha ? Icons.check_circle : Icons.flag_outlined,
                  size: 16, color: hecha ? AppColors.success : AppColors.muted),
              const SizedBox(width: 6),
              Expanded(
                child: Tx(meta.titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 12.5, color: hecha ? AppColors.success : AppColors.text, weight: FontWeight.w700)),
              ),
              if (meta.dinero > 0)
                Text(fmtDinero(meta.dinero), style: AppTheme.stat(size: 12, color: hecha ? AppColors.muted : AppColors.gold)),
            ]),
            Tx(meta.texto, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            if (!hecha) ...[
              const SizedBox(height: 4),
              GlowBar(value: (llevas / max(1, hace)).clamp(0.0, 1.0), color: AppTheme.skin.ink, height: 5),
            ],
          ]),
        ),
    ],
  );
}
