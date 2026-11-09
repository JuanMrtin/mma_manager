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
import 'package:flutter/material.dart';

import '../sfx_service.dart';
import '../theme/app_theme.dart';
import '../widgets/anim.dart';
import '../widgets/kit.dart';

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

  /// La app ya trae su propio Scaffold (Ajustes): no se le pone cabecera.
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

/// Un aviso del panel de notificaciones.
class PhoneNotice {
  final String texto;
  final String appId;
  final IconData icono;
  const PhoneNotice(this.texto, this.appId, this.icono);
}

/// Ruta para abrir el móvil con la animación de sacarlo del bolsillo.
Route<void> phoneRoute(PhoneHubScreen pantalla) => PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, _, _) => pantalla,
      transitionsBuilder: (context, anim, _, child) {
        if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
        final curved = CurvedAnimation(
            parent: anim, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.18), end: Offset.zero).animate(curved),
            child: ScaleTransition(
              scale: Tween(begin: 0.94, end: 1.0).animate(curved),
              child: child,
            ),
          ),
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
  });

  @override
  State<PhoneHubScreen> createState() => _PhoneHubScreenState();
}

class _PhoneHubScreenState extends State<PhoneHubScreen> {
  final GlobalKey<NavigatorState> _nav = GlobalKey<NavigatorState>();
  final GlobalKey _pantallaKey = GlobalKey();
  late final Map<String, GlobalKey> _iconos = {for (final a in widget.apps) a.id: GlobalKey()};
  final ValueNotifier<int> _profundidad = ValueNotifier(0);
  bool _panel = false;

  PhoneApp _app(String id) => widget.apps.firstWhere((a) => a.id == id);

  @override
  void dispose() {
    _profundidad.dispose();
    super.dispose();
  }

  /// Desde dónde crece la app al abrirse: desde su propio icono.
  Alignment _origen(String id) {
    final box = _iconos[id]?.currentContext?.findRenderObject() as RenderBox?;
    final pantalla = _pantallaKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || pantalla == null || !box.attached) return const Alignment(0, 0.3);
    final c = box.localToGlobal(box.size.center(Offset.zero), ancestor: pantalla);
    return Alignment((c.dx / pantalla.size.width) * 2 - 1, (c.dy / pantalla.size.height) * 2 - 1);
  }

  Widget _marco(PhoneApp app) {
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
            child: Text(app.label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.display(size: 18, spacing: 1)),
          ),
        ]),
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
      transitionDuration: instantanea ? Duration.zero : const Duration(milliseconds: 340),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (_, _, _) => _marco(app),
      transitionsBuilder: (context, anim, _, child) {
        if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
        final curved = CurvedAnimation(
            parent: anim, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
        return FadeTransition(
          opacity: Tween(begin: 0.0, end: 1.0)
              .animate(CurvedAnimation(parent: anim, curve: const Interval(0, 0.6))),
          child: ScaleTransition(
            alignment: origen,
            scale: Tween(begin: 0.12, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  void _abrir(String id) {
    final nav = _nav.currentState;
    if (nav == null) return;
    final desde = _origen(id);
    sfx(Sfx.select);
    Haptics.seleccion();
    nav.popUntil((r) => r.isFirst);
    widget.alAbrirApp?.call(id);
    nav.push(_rutaApp(_app(id), desde: desde));
  }

  void _inicio() => _nav.currentState?.popUntil((r) => r.isFirst);

  @override
  Widget build(BuildContext context) {
    final skin = AppTheme.skin;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final nav = _nav.currentState;
        if (_panel) {
          setState(() => _panel = false);
        } else if (nav != null && nav.canPop()) {
          nav.pop();
        } else {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF050608),
        body: Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.3),
              radius: 1.1,
              colors: [skin.primary.withValues(alpha: 0.14), const Color(0xFF050608)],
            ),
          ),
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
                  padding: const EdgeInsets.only(top: 34, bottom: 22),
                  viewPadding: const EdgeInsets.only(top: 34, bottom: 22),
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
                    if (widget.appInicial != null)
                      _rutaApp(_app(widget.appInicial!), instantanea: true),
                  ],
                  onGenerateRoute: (s) =>
                      MaterialPageRoute<void>(builder: (_) => const SizedBox()),
                ),
              );
            }),
            _barraEstado(),
            _panelAvisos(),
            // Barra inferior: vuelve al inicio del móvil.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: GestureDetector(
                key: const Key('phoneHomeBar'),
                behavior: HitTestBehavior.opaque,
                onTap: _inicio,
                onVerticalDragEnd: (d) {
                  if ((d.primaryVelocity ?? 0) < -150) _inicio();
                },
                child: SizedBox(
                  height: 24,
                  child: Center(
                    child: Container(
                      width: 110,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
            ),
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
              Align(
                alignment: Alignment.centerLeft,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  // Guardar el móvil en el bolsillo, desde cualquier pantalla.
                  GestureDetector(
                    key: const Key('phoneExit'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 24,
                      height: 24,
                      margin: const EdgeInsets.only(right: 7),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.16),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                      ),
                      child: const Icon(Icons.close, size: 15, color: Colors.white),
                    ),
                  ),
                ]),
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
                  Text('$e',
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
            Text('NOTIFICACIONES', style: AppTheme.display(size: 11, color: AppColors.muted, spacing: 1.2)),
            const SizedBox(height: 6),
            if (lista.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text('Sin notificaciones.', style: AppTheme.body(size: 12, color: AppColors.muted)),
              ),
            for (final n in lista)
              GestureDetector(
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
                      child: Text(n.texto,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.body(size: 11, color: AppColors.text, weight: FontWeight.w500)),
                    ),
                  ]),
                ),
              ),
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
        child: Text(cuenta > 99 ? '99+' : '$cuenta',
            style: const TextStyle(
                fontFamily: 'Roboto', color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

/// Pantalla de inicio del móvil: resumen, rejilla de apps y dock.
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
                  child: _Icono(app: app, size: 54),
                ),
                Positioned(top: -6, right: -7, child: _Globo(app.badge())),
              ]),
              if (etiqueta) ...[
                const SizedBox(height: 5),
                Text(app.label,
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
                child: Text(w.fecha,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.display(size: 24, color: Colors.white)),
              ),
            ]),
            Text(w.subtitulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 11.5, color: Colors.white70)),
            const SizedBox(height: 10),
            ListenableBuilder(
              listenable: w.revision,
              builder: (context, _) => w.resumen(context),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: LayoutBuilder(builder: (context, area) {
                const int columnas = 4;
                final filas = <List<PhoneApp>>[];
                for (int i = 0; i < rejilla.length; i += columnas) {
                  filas.add(rejilla.sublist(i, (i + columnas).clamp(0, rejilla.length)));
                }
                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(children: [
                    for (final fila in filas)
                      SizedBox(
                        height: 88,
                        child: Row(children: [
                          for (int k = 0; k < columnas; k++)
                            Expanded(
                              child: k < fila.length
                                  ? Center(child: icono(fila[k]))
                                  : const SizedBox.shrink(),
                            ),
                        ]),
                      ),
                  ]),
                );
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
                  Expanded(child: Center(child: icono(estado._app(id), etiqueta: false))),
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

  const PhoneWidgetTile({
    super.key,
    required this.icono,
    required this.color,
    required this.titulo,
    required this.valor,
    required this.sub,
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
            child: Text(titulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 9.5, color: Colors.white54, weight: FontWeight.w500)),
          ),
        ]),
        const SizedBox(height: 3),
        Text(valor, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.stat(size: 18, color: color)),
        Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 9.5, color: Colors.white54)),
      ]),
    );
  }
}

/// Conveniencia para reutilizar el formateo dentro de las apps.
String dineroDe(int v) => fmtDinero(v);
