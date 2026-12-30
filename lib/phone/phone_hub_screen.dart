// El móvil del peleador, traído de Draft to Glory: una silueta de teléfono con
// pantalla de inicio y una app para cada función.
//
// Cada app se abre con una animación desde su icono y vive DENTRO del marco del
// móvil, con un Navigator propio. Barra de estado con la fecha y la batería (=
// lo fresco que estás), panel de notificaciones y barra inferior para volver al
// inicio.
//
// La carcasa no sabe nada del juego: recibe la lista de apps. Lo que contienen
// se monta en `home_screen.dart`, que es donde está la lógica de cada acción.
import 'dart:math';

import 'package:flutter/material.dart';

import '../app_prefs.dart';
import '../ayuda.dart';
import '../sfx_service.dart';
import '../theme/app_theme.dart';
import '../theme/marca.dart';
import '../theme/sin_tiron.dart';
import '../traduccion/traducir.dart';
import '../widgets/anim.dart';
import '../widgets/ayuda_ui.dart';
import '../widgets/kit.dart';
import '../tutorial.dart';
import '../widgets/tutorial_ui.dart';
import '../widgets/tx.dart';

/// Una aplicación del móvil.
class PhoneApp {
  final String id;
  final String label;
  final IconData icon;
  final List<Color> colors;

  /// Contenido de la app. Se vuelve a pintar cuando cambia [PhoneHubScreen.revision].
  final WidgetBuilder builder;

  /// Pendientes de atender (el globo rojo del icono).
  final int Function() badge;

  /// La app ya trae su propio Scaffold: no se le pone cabecera.
  final bool pantallaCompleta;

  const PhoneApp({
    required this.id,
    required this.label,
    required this.icon,
    required this.colors,
    required this.builder,
    this.badge = _sinGlobo,
    this.pantallaCompleta = false,
  });

  static int _sinGlobo() => 0;
}

/// Alto de la barra de navegación del móvil (atrás, inicio, guardar).
const double _altoNavegacion = 40;

/// Un aviso del panel de notificaciones.
class PhoneNotice {
  final String texto;
  final String appId;
  final IconData icono;
  const PhoneNotice(this.texto, this.appId, this.icono);
}

/// Ruta para abrir el móvil con la animación de sacarlo del bolsillo. Corta: se
/// abre a cada rato. El fundido, solo al principio: mientras dura, la pantalla
/// entera se pinta dos veces en cada fotograma.
Route<void> phoneRoute(PhoneHubScreen pantalla) => PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, _, _) => pantalla,
      transitionsBuilder: (context, anim, _, child) {
        if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
        return SinTiron(
          entra: anim,
          builder: (_, entra, _) {
            final curved = CurvedAnimation(
                parent: entra, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
            return FadeTransition(
              opacity: CurvedAnimation(parent: entra, curve: const Interval(0, 0.35)),
              child: SlideTransition(
                position: Tween(begin: const Offset(0, 0.18), end: Offset.zero).animate(curved),
                child: ScaleTransition(
                  scale: Tween(begin: 0.94, end: 1.0).animate(curved),
                  filterQuality: FilterQuality.low,
                  child: child,
                ),
              ),
            );
          },
        );
      },
    );

class PhoneHubScreen extends StatefulWidget {
  final List<PhoneApp> apps;
  final List<String> dock;
  final String nombre;
  final String subtitulo;
  final String fecha;

  /// 0-100. La batería del móvil es lo fresco que está el peleador.
  final int bateria;

  /// Bloque de resumen de la pantalla de inicio.
  final Widget Function(BuildContext) resumen;

  /// Avisos del panel desplegable.
  final List<PhoneNotice> Function() avisos;

  /// Cambia cuando hay algo nuevo que pintar (ver `home_screen.dart`).
  final Listenable revision;

  /// Se abre directamente esta app al entrar.
  final String? appInicial;

  /// Avisa de qué app se ha abierto (marca lo pendiente como visto).
  final void Function(String id)? alAbrirApp;

  /// Lo que sale arriba a la izquierda, donde un móvil pone la hora: la fecha
  /// corta del juego ("4 abr").
  final String hora;

  /// En una carrera nueva, la primera vez que se abre cada app dice arriba para
  /// qué sirve (lib/ayuda.dart).
  final bool explicarApps;

  const PhoneHubScreen({
    super.key,
    required this.apps,
    required this.dock,
    required this.nombre,
    required this.subtitulo,
    required this.fecha,
    required this.bateria,
    required this.resumen,
    required this.avisos,
    required this.revision,
    this.appInicial,
    this.alAbrirApp,
    this.hora = '',
    this.explicarApps = false,
  });

  @override
  State<PhoneHubScreen> createState() => _PhoneHubScreenState();

  /// Abre una app desde algo que está dentro del móvil (los bloques del
  /// inicio). Fuera del móvil no hace nada.
  static void abrirApp(BuildContext context, String id) =>
      context.findAncestorStateOfType<_PhoneHubScreenState>()?._abrir(id);
}

class _PhoneHubScreenState extends State<PhoneHubScreen> {
  final GlobalKey<NavigatorState> _nav = GlobalKey<NavigatorState>();
  final GlobalKey _pantallaKey = GlobalKey();
  late final Map<String, GlobalKey> _iconos = {for (final a in widget.apps) a.id: GlobalKey()};
  final ValueNotifier<int> _profundidad = ValueNotifier(0);
  bool _panel = false;

  /// Las páginas de apps, como en un móvil de verdad: las que no caben en la
  /// primera van a la siguiente, deslizando de lado.
  final PageController _paginas = PageController();
  int _pagina = 0;

  /// La app [id], o null si ahora no está: un aviso o un paso pueden señalar
  /// una que ya no tienes (la del entrenador, la de los deportes apagados).
  PhoneApp? _app(String id) => widget.apps.where((a) => a.id == id).firstOrNull;

  @override
  void dispose() {
    _profundidad.dispose();
    _paginas.dispose();
    super.dispose();
  }

  /// Desde dónde crece la app al abrirse: desde su propio icono.
  Alignment _origen(String id) {
    final box = _iconos[id]?.currentContext?.findRenderObject() as RenderBox?;
    final pantalla = _pantallaKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || pantalla == null || !box.attached || !box.hasSize || !pantalla.hasSize) return const Alignment(0, 0.3);
    final c = box.localToGlobal(box.size.center(Offset.zero), ancestor: pantalla);
    return Alignment((c.dx / pantalla.size.width) * 2 - 1, (c.dy / pantalla.size.height) * 2 - 1);
  }

  Widget _marco(PhoneApp app) {
    final Widget pantalla = _sinExplicar(app);
    if (!widget.explicarApps || !kParaQueSirve.containsKey(app.id) || AppPrefs.paseVisto('app.${app.id}')) return pantalla;
    bool puesta = true;
    return StatefulBuilder(
      builder: (ctx, pinta) => Material(
        color: AppColors.bg,
        child: Column(children: [
          if (puesta)
            TarjetaDeApp(
              id: app.id,
              alEntender: () {
                AppPrefs.setPaseVisto('app.${app.id}', true);
                pinta(() => puesta = false);
              },
            ),
          Expanded(child: puesta ? MediaQuery.removePadding(context: ctx, removeTop: true, child: pantalla) : pantalla),
        ]),
      ),
    );
  }

  Widget _sinExplicar(PhoneApp app) {
    if (app.pantallaCompleta) return app.builder(context);
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        automaticallyImplyLeading: false,
        titleSpacing: 14,
        title: Row(children: [
          _Icono(app: app, size: 28),
          const SizedBox(width: 10),
          Flexible(
            child: Tx(app.label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.display(size: 18, spacing: 1)),
          ),
        ]),
        actions: [
          if (kParaQueSirve[app.id] case (final String que, final List<String> lineas))
            Semantics(
              button: true,
              label: traducir('Para qué sirve'),
              child: Pressable(
                key: const Key('ayudaDeLaApp'),
                sonido: null,
                onTap: () => explicar(_nav.currentContext ?? context, que, lineas, icono: app.icon),
                child: const SizedBox(width: 48, height: 48, child: Icon(Icons.help_outline, size: 20, color: AppColors.muted)),
              ),
            ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.revision,
        builder: (context, _) => app.builder(context),
      ),
    );
  }

  Route<void> _rutaApp(PhoneApp app, {Alignment? desde, bool instantanea = false}) {
    final origen = desde ?? const Alignment(0, 0.3);
    return PageRouteBuilder<void>(
      settings: RouteSettings(name: 'app:${app.id}'),
      transitionDuration: instantanea ? Duration.zero : const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, _, _) => _marco(app),
      transitionsBuilder: (context, anim, _, child) {
        if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
        return SinTiron(
          entra: anim,
          builder: (_, entra, _) => FadeTransition(
            opacity: CurvedAnimation(parent: entra, curve: const Interval(0, 0.35)),
            child: ScaleTransition(
              alignment: origen,
              // Se agranda la imagen ya pintada: si no, cada fotograma
              // vuelve a dibujar todas las letras a otro tamaño.
              filterQuality: FilterQuality.low,
              scale: Tween(begin: 0.12, end: 1.0).animate(
                  CurvedAnimation(parent: entra, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic)),
              child: child,
            ),
          ),
        );
      },
    );
  }

  void _abrir(String id) {
    final nav = _nav.currentState;
    final app = _app(id);
    if (nav == null || app == null) return;
    final desde = _origen(id);
    sfx(Sfx.select);
    Haptics.seleccion();
    nav.popUntil((r) => r.isFirst);
    widget.alAbrirApp?.call(id);
    nav.push(_rutaApp(app, desde: desde));
  }

  /// Inicio: cierra la app abierta y, si ya estabas en el inicio, vuelve a la
  /// primera página, como el botón de un iPhone.
  void _inicio() {
    final nav = _nav.currentState;
    if (nav != null && nav.canPop()) {
      nav.popUntil((r) => r.isFirst);
    } else if (_paginas.hasClients && _pagina != 0) {
      _paginas.animateToPage(0,
          duration: AppMotion.of(context, const Duration(milliseconds: 320)), curve: Curves.easeOutCubic);
    }
  }

  /// Atrás: cierra el panel, vuelve a la pantalla anterior dentro del móvil o,
  /// desde el inicio, guarda el móvil. Lo mismo que el botón atrás del sistema.
  void _atras() {
    final nav = _nav.currentState;
    if (_panel) {
      setState(() => _panel = false);
    } else if (nav != null && nav.canPop()) {
      nav.pop();
    } else {
      _guardar();
    }
  }

  /// Guardar el móvil en el bolsillo, desde cualquier pantalla.
  void _guardar() => Navigator.of(context).pop();

  Widget _barraNavegacion() {
    Widget boton(Key key, IconData icono, String etiqueta, VoidCallback alPulsar,
            {double tam = 19, String? ancla}) =>
        Expanded(
          child: Semantics(
            button: true,
            label: etiqueta,
            child: Pressable(
              key: key,
              scale: 0.86,
              sonido: null,
              onTap: () {
                Haptics.seleccion();
                alPulsar();
              },
              child: SizedBox(
                height: _altoNavegacion,
                child: Center(
                  child: TutorialAncla(ancla ?? 'movil-$etiqueta',
                      child: Icon(icono, size: tam, color: Colors.white.withValues(alpha: 0.78))),
                ),
              ),
            ),
          ),
        );
    return Container(
      height: _altoNavegacion,
      decoration: BoxDecoration(
        color: const Color(0xEE07080B),
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.06))),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: Row(children: [
        boton(const Key('phoneBack'), Icons.arrow_back_ios_new_rounded, 'Atrás', _atras, tam: 17),
        boton(const Key('phoneHomeBar'), Icons.circle_outlined, 'Inicio del móvil', _inicio, tam: 18),
        boton(const Key('phoneExit'), Icons.keyboard_arrow_down_rounded, 'Guardar el móvil', _guardar,
            tam: 26, ancla: AnclaTutorial.movilGuardar),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final skin = AppTheme.skin;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _atras();
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        // Detrás del móvil, el pabellón a oscuras con el color de tu promotora.
        body: FondoMarca(
          foco: const Alignment(0, -0.3),
          noche: true,
          piel: skin.primary,
          child: SafeArea(
            child: LayoutBuilder(builder: (context, box) {
              final maxH = box.maxHeight - 20;
              final w = (box.maxWidth - 20).clamp(240.0, 420.0);
              final h = maxH.clamp(420.0, w * 2.12);
              final width = h < w * 2.0 ? h / 2.0 : w;
              return Center(
                child: SizedBox(
                  width: width,
                  height: h,
                  child: Stack(clipBehavior: Clip.none, children: [
                    _carcasa(),
                    // Botón lateral
                    Positioned(
                      top: 90,
                      right: -3,
                      child: Container(
                        width: 4,
                        height: 54,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2E35),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ]),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _carcasa() {
    final skin = AppTheme.skin;
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(46),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3A3F48), Color(0xFF15171B), Color(0xFF2A2E35)],
        ),
        boxShadow: [
          BoxShadow(color: skin.primary.withValues(alpha: 0.25), blurRadius: 36, spreadRadius: 1),
          const BoxShadow(color: Colors.black, blurRadius: 18, offset: Offset(0, 10)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(37),
        child: Container(
          key: _pantallaKey,
          color: AppColors.bg,
          child: Stack(children: [
            Builder(builder: (context) {
              final mq = MediaQuery.of(context);
              return MediaQuery(
                data: mq.copyWith(
                  padding: const EdgeInsets.only(top: 34, bottom: _altoNavegacion),
                  viewPadding: const EdgeInsets.only(top: 34, bottom: _altoNavegacion),
                ),
                child: Navigator(
                  key: _nav,
                  observers: [_Observador(_profundidad)],
                  onGenerateInitialRoutes: (nav, _) => [
                    PageRouteBuilder<void>(
                      settings: const RouteSettings(name: 'home'),
                      transitionDuration: Duration.zero,
                      pageBuilder: (_, _, _) => _Inicio(estado: this),
                    ),
                    if (widget.appInicial != null && _app(widget.appInicial!) != null)
                      _rutaApp(_app(widget.appInicial!)!, instantanea: true),
                  ],
                  onGenerateRoute: (s) =>
                      MaterialPageRoute<void>(builder: (_) => const SizedBox()),
                ),
              );
            }),
            _barraEstado(),
            _panelAvisos(),
            // Barra de navegación, como la de un Android: atrás, inicio y
            // guardar el móvil. El jugador (noviembre de 2026): "un botón de
            // atrás para que sea más cómodo, y la cruz de salir queda muy fea".
            Positioned(left: 0, right: 0, bottom: 0, child: _barraNavegacion()),
          ]),
        ),
      ),
    );
  }

  Widget _barraEstado() {
    final int e = widget.bateria.clamp(0, 100);
    final Color c = e < 25
        ? AppColors.danger
        : (e < 50 ? AppColors.warning : AppColors.success);
    final IconData icono = e > 85
        ? Icons.battery_full
        : e > 60
            ? Icons.battery_5_bar
            : e > 35
                ? Icons.battery_3_bar
                : e > 15
                    ? Icons.battery_1_bar
                    : Icons.battery_alert;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: ValueListenableBuilder<int>(
        valueListenable: _profundidad,
        builder: (_, profundidad, _) => GestureDetector(
          key: const Key('phoneStatusBar'),
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _panel = !_panel),
          onVerticalDragEnd: (d) {
            if ((d.primaryVelocity ?? 0) > 100) setState(() => _panel = true);
            if ((d.primaryVelocity ?? 0) < -100) setState(() => _panel = false);
          },
          child: Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            color: profundidad > 0 || _panel ? AppColors.bg : Colors.transparent,
            child: Stack(alignment: Alignment.center, children: [
              // La hora, como en cualquier móvil (la del día de juego).
              Align(
                alignment: Alignment.centerLeft,
                child: Tx(widget.hora,
                    style: AppTheme.body(size: 11, color: Colors.white, weight: FontWeight.w700)),
              ),
              // Isla de la cámara
              Container(
                width: 84,
                height: 22,
                decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(12)),
                child: Align(
                  alignment: const Alignment(0.55, 0),
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(color: Color(0xFF1B2A44), shape: BoxShape.circle),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.signal_cellular_alt, size: 13, color: Colors.white),
                  const SizedBox(width: 3),
                  const Icon(Icons.wifi, size: 13, color: Colors.white),
                  const SizedBox(width: 3),
                  Icon(icono, size: 16, color: c),
                  Tx('$e',
                      style: AppTheme.body(size: 9.5, color: c, weight: FontWeight.w700)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _panelAvisos() {
    final lista = _panel ? widget.avisos().take(6).toList() : const <PhoneNotice>[];
    return AnimatedPositioned(
      duration: AppMotion.of(context, AppMotion.medium),
      curve: AppMotion.enter,
      top: _panel ? 34 : -420,
      left: 0,
      right: 0,
      child: Container(
        key: const Key('phoneShade'),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        decoration: BoxDecoration(
          color: const Color(0xF0101216),
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(22)),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Tx('NOTIFICACIONES', style: AppTheme.display(size: 11, color: AppColors.muted, spacing: 1.2)),
            const SizedBox(height: 6),
            if (lista.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Tx('Sin notificaciones.', style: AppTheme.body(size: 12, color: AppColors.muted)),
              ),
            for (final n in lista)
              MarcaAlApoyar(child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  setState(() => _panel = false);
                  _abrir(n.appId);
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 5),
                  padding: const EdgeInsets.all(8),
                  decoration: AppTheme.panel(color: AppColors.surface, cut: 6),
                  child: Row(children: [
                    Icon(n.icono, size: 15, color: AppColors.chalk),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Tx(n.texto,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.body(size: 11, color: AppColors.text, weight: FontWeight.w500)),
                    ),
                  ]),
                ),
              )),
          ],
        ),
      ),
    );
  }
}

class _Observador extends NavigatorObserver {
  final ValueNotifier<int> profundidad;
  _Observador(this.profundidad);

  void _actualiza() => WidgetsBinding.instance.addPostFrameCallback((_) {
        final puede = navigator?.canPop() ?? false;
        profundidad.value = puede ? 1 : 0;
      });

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => _actualiza();
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _actualiza();
  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => _actualiza();
}

class _Icono extends StatelessWidget {
  final PhoneApp app;
  final double size;

  const _Icono({required this.app, required this.size});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.28),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: app.colors,
          ),
        ),
        child: Icon(app.icon, size: size * 0.52, color: Colors.white),
      );
}

class _Globo extends StatelessWidget {
  final int cuenta;
  const _Globo(this.cuenta);

  @override
  Widget build(BuildContext context) {
    if (cuenta <= 0) return const SizedBox.shrink();
    return Container(
      constraints: const BoxConstraints(minWidth: 19, minHeight: 19),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFFF3B4D),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.bg, width: 1.5),
      ),
      child: Center(
        child: Tx(cuenta > 99 ? '99+' : '$cuenta',
            style: const TextStyle(
                fontFamily: 'Roboto', color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

/// Las apps, por para qué son. Lo que no esté aquí va al final, en «Más».
const List<(String, List<String>)> kGruposDeApps = [
  // Ocho como mucho: lo del día a día se ve entero en la primera página.
  ('Cada día', ['mensajes', 'buzon', 'agenda', 'mi-vida', 'agente', 'promotora', 'esquina', 'clinica', 'video']),
  ('Tu vida fuera', ['imagen', 'tuGimnasio', 'despacho', 'contactos', 'laMesa', 'cuentas', 'equipo', 'negocios', 'inversiones', 'patrimonio', 'deportes']),
  ('Ver y consultar', ['tubo', 'cartas', 'guia', 'logros', 'vitrina', 'archivo', 'vestuario']),
];

/// Una página: el título de su grupo y sus filas.
typedef _PaginaDeApps = ({String? titulo, List<List<PhoneApp>> filas});

/// Cada grupo, en su página, y con su título también si sigue en la siguiente:
/// así las apps salen a la misma altura en todas.
List<_PaginaDeApps> _repartir(List<PhoneApp> apps, {required int columnas, required int filas}) {
  final Set<String> puestas = {for (final g in kGruposDeApps) ...g.$2};
  final grupos = <(String?, List<PhoneApp>)>[
    // Si caben de un vistazo (tres filas como mucho), sin repartir: los cambios
    // de oficio no se esconden en otra página.
    if (apps.length <= columnas * min(filas, 3) && filas > 1)
      (null, apps)
    else ...[
      for (final (nombre, ids) in kGruposDeApps) (nombre, [for (final id in ids) ...apps.where((a) => a.id == id)]),
      ('Más', [for (final a in apps) if (!puestas.contains(a.id)) a]),
    ],
  ];
  List<List<T>> trozos<T>(List<T> l, int n) => [for (int i = 0; i < l.length; i += n) l.sublist(i, min(i + n, l.length))];
  return [
    for (final (nombre, suyas) in grupos)
      for (final filasDeAqui in trozos(trozos(suyas, columnas), filas)) (titulo: nombre, filas: filasDeAqui),
  ];
}

/// Los puntos de las páginas, encima del dock.
class _Puntos extends StatelessWidget {
  final int total;
  final int actual;
  const _Puntos({required this.total, required this.actual});

  @override
  Widget build(BuildContext context) => Semantics(
        label: traducir('Página ${actual + 1} de $total'),
        child: Padding(
          padding: const EdgeInsets.only(top: 2, bottom: 4),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (int i = 0; i < total; i++)
              AnimatedContainer(
                duration: AppMotion.of(context, const Duration(milliseconds: 200)),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: i == actual ? 0.95 : 0.32),
                ),
              ),
          ]),
        ),
      );
}

/// Pantalla de inicio del móvil: resumen, rejilla de apps por páginas y dock.
class _Inicio extends StatelessWidget {
  final _PhoneHubScreenState estado;
  const _Inicio({required this.estado});

  @override
  Widget build(BuildContext context) {
    final w = estado.widget;
    final skin = AppTheme.skin;
    final rejilla = w.apps.where((a) => !w.dock.contains(a.id)).toList();

    Widget icono(PhoneApp app, {bool etiqueta = true}) {
      return ListenableBuilder(
        listenable: w.revision,
        builder: (context, _) => Pressable(
          key: Key('app-${app.id}'),
          sonido: null,
          scale: 0.92,
          onTap: () => estado._abrir(app.id),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Stack(clipBehavior: Clip.none, children: [
                KeyedSubtree(
                  key: estado._iconos[app.id],
                  child: TutorialAncla(
                    'app-${app.id}',
                    child: _Icono(app: app, size: 54),
                  ),
                ),
                Positioned(top: -6, right: -7, child: _Globo(app.badge())),
              ]),
              if (etiqueta) ...[
                const SizedBox(height: 5),
                Tx(app.label,
                    style: AppTheme.body(size: 10.5, color: Colors.white, weight: FontWeight.w500)),
              ],
            ]),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.alphaBlend(skin.primary.withValues(alpha: 0.30), const Color(0xFF0B0D12)),
            const Color(0xFF07080B),
            Color.alphaBlend(skin.secondary.withValues(alpha: 0.08), const Color(0xFF07080B)),
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(
                child: Tx(w.fecha,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.display(size: 24, color: Colors.white)),
              ),
            ]),
            Tx(w.subtitulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 11.5, color: Colors.white70)),
            const SizedBox(height: 10),
            ListenableBuilder(
              listenable: w.revision,
              builder: (context, _) => w.resumen(context),
            ),
            const SizedBox(height: 10),
            // Las apps, por grupos y por páginas: lo que no cabe, en la siguiente.
            Expanded(
              child: LayoutBuilder(builder: (context, area) {
                const int columnas = 4;
                const double altoTitulo = 22;
                // 13, los puntos de las páginas. Con 72 cabe una app entera: si
                // entra otra fila apretando un poco, entra.
                final double sitio = max(0, area.maxHeight - 13 - altoTitulo);
                final int filas = max(1, sitio ~/ 72);
                final double alto = min(88, sitio / filas);
                final paginas = _repartir(rejilla, columnas: columnas, filas: filas);
                return Column(children: [
                  Expanded(
                    child: TutorialAncla(AnclaTutorial.movilApps, child: PageView.builder(
                      key: const Key('paginasApps'),
                      controller: estado._paginas,
                      itemCount: paginas.length,
                      onPageChanged: (i) {
                        Haptics.seleccion();
                        // ignore: invalid_use_of_protected_member
                        estado.setState(() => estado._pagina = i);
                      },
                      itemBuilder: (context, n) {
                        final pagina = paginas[n];
                        return Column(children: [
                          if (pagina.titulo case final String titulo)
                            Container(
                                height: altoTitulo,
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.only(left: 6),
                                child: Tx(titulo, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 12, color: Colors.white70, weight: FontWeight.w600)),
                              ),
                            for (final fila in pagina.filas)
                              SizedBox(
                                height: alto,
                                child: Row(children: [
                                  for (int k = 0; k < columnas; k++)
                                    Expanded(child: k < fila.length ? Center(child: icono(fila[k])) : const SizedBox.shrink()),
                                ]),
                              ),
                        ]);
                      },
                    )),
                  ),
                  if (paginas.length > 1) _Puntos(total: paginas.length, actual: estado._pagina),
                ]);
              }),
            ),
            // Dock: lo importante, siempre abajo.
            Container(
              margin: const EdgeInsets.only(bottom: 8, top: 6),
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Row(children: [
                for (final id in w.dock)
                  if (estado._app(id) case final app?) Expanded(child: Center(child: icono(app, etiqueta: false))),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Bloque pequeño para la pantalla de inicio del móvil.
class PhoneWidgetTile extends StatelessWidget {
  final IconData icono;
  final Color color;
  final String titulo;
  final String valor;
  final String sub;

  /// Líneas del valor: una para una cifra, dos para un titular.
  final int lineas;

  const PhoneWidgetTile({
    super.key,
    required this.icono,
    required this.color,
    required this.titulo,
    required this.valor,
    required this.sub,
    this.lineas = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          Icon(icono, size: 12, color: color),
          const SizedBox(width: 5),
          Flexible(
            child: Tx(titulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 9.5, color: Colors.white54, weight: FontWeight.w500)),
          ),
        ]),
        const SizedBox(height: 3),
        lineas > 1
            ? Tx(valor,
                maxLines: lineas,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 13, color: Colors.white, weight: FontWeight.w700, height: 1.25))
            : Tx(valor, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.stat(size: 18, color: color)),
        Tx(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 9.5, color: Colors.white54)),
      ]),
    );
  }
}

/// Conveniencia para reutilizar el formateo dentro de las apps.
String dineroDe(int v) => fmtDinero(v);
