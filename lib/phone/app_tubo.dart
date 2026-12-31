// La app Tubo, como una app de vídeos: arriba el logo y los filtros, una
// lista de vídeos con su miniatura grande, la estantería de MMARC, la página
// de cada vídeo (reproductor, canal, descripción con capítulos, comentarios
// y lo que viene a continuación) y la de cada canal. Los datos los escribe
// lib/videos.dart.
//
// Rendimiento: las listas son perezosas (builder), lo filtrado se calcula al
// cambiar de filtro y no en cada build, las miniaturas no se animan y van con
// su RepaintBoundary, y las imágenes se decodifican al tamaño en que se ven.
import 'dart:math';

import 'package:flutter/material.dart';

import '../creadores.dart';
import '../manager.dart';
import '../sfx_service.dart';
import '../theme/app_theme.dart';
import '../traduccion/traducir.dart';
import '../videos.dart';
import 'perfil_redes.dart';
import '../widgets/anim.dart';
import '../widgets/canal_ui.dart';
import '../widgets/imagenes_apps.dart';
import '../widgets/por_partes.dart';
import '../widgets/tx.dart';
import 'estilo_apps.dart';
import 'mi_canal_ui.dart';

enum _Filtro {
  todo('Todo'),
  sobreTi('Sobre ti'),
  tendencias('Tendencias'),
  suscripciones('Suscripciones'),
  analisis('Análisis'),
  polemica('Polémicas'),
  reaccion('Reacciones'),
  previa('Previas'),
  ranking('Rankings'),
  lista('Listas'),
  historia('Historia'),
  tecnica('Técnica'),
  noticias('Noticias');

  final String texto;
  const _Filtro(this.texto);

  bool deja(Video v, Tubo t) => switch (this) {
        todo || tendencias => true,
        sobreTi => v.sobreTi,
        suscripciones => t.suscripciones.contains(v.canal),
        analisis => v.tipo == 'analisis' || v.tipo == 'perfil',
        reaccion => v.tipo == 'reaccion' || v.tipo == 'directo',
        lista => v.tipo == 'lista',
        _ => v.tipo == name,
      };
}

/// "MMARC · 52 K visualizaciones · hace 3 días": cada trozo se traduce solo.
String _lineaDe(Video v, int hoy, {bool conCanal = true}) => [
      if (conCanal) canalDe(v.canal).nombre,
      v.directo ? 'EN DIRECTO' : '${cifraDeVideo(v.visitasA(hoy))} visualizaciones',
      haceCuanto(hoy - v.dia),
    ].join(' · ');

TextStyle _estilo(double size, {Color color = VideoColors.texto, FontWeight weight = FontWeight.w400, double? height}) =>
    AppTheme.body(size: size, color: color, weight: weight, height: height);

/// Un toque que se marca al apoyar el dedo, como todos los del juego.
Widget _tocable({required VoidCallback onTap, required Widget child, Key? key, ShapeBorder? forma}) => MarcaAlApoyar(
      forma: forma ?? const RoundedRectangleBorder(),
      child: GestureDetector(key: key, behavior: HitTestBehavior.opaque, onTap: onTap, child: child),
    );

void _abrirVideo(BuildContext context, Manager m, Video v, {VoidCallback? alCambiar, VoidCallback? alVolver}) {
  sfx(Sfx.select);
  Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => PaginaVideo(manager: m, video: v, alCambiar: alCambiar)))
      .then((_) => alVolver?.call());
}

void _abrirCanal(BuildContext context, Manager m, Canal c, {VoidCallback? alCambiar, VoidCallback? alVolver}) {
  sfx(Sfx.select);
  Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => PaginaCanal(manager: m, canal: c, alCambiar: alCambiar)))
      .then((_) => alVolver?.call());
}

class AppTubo extends StatefulWidget {
  final Manager manager;
  final VoidCallback? alCambiar;
  const AppTubo({super.key, required this.manager, this.alCambiar});

  @override
  State<AppTubo> createState() => _AppTuboState();
}

class _AppTuboState extends State<AppTubo> {
  _Filtro _filtro = _Filtro.todo;
  List<Video> _lista = const [];
  List<Video> _deMmarc = const [];
  int _hoy = 0;

  /// Lo que había al calcular la lista: si cambia, se recalcula.
  int _contador = -1;

  /// El último vídeo sobre ti que ya habías visto al abrir: lo de después
  /// lleva la etiqueta de nuevo mientras estás en la app.
  int _vistoAntes = 0;

  Manager get m => widget.manager;
  Tubo get t => m.tubo;

  @override
  void initState() {
    super.initState();
    m.asegurarVideos();
    _vistoAntes = t.ultimoVisto;
    t.marcarVistos();
    _recalcular();
    // El globo del icono: ya está visto.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.alCambiar?.call();
    });
  }

  @override
  void didUpdateWidget(covariant AppTubo old) {
    super.didUpdateWidget(old);
    if (t.contador != _contador || m.diaAbsoluto != _hoy) _recalcular();
  }

  void _recalcular() {
    _hoy = m.diaAbsoluto;
    _contador = t.contador;
    final List<Video> l = [for (final v in t.videos) if (v.dia <= _hoy && _filtro.deja(v, t)) v];
    if (_filtro == _Filtro.tendencias) {
      // Lo más visto del último mes.
      l.removeWhere((v) => _hoy - v.dia > 30);
      final Map<int, int> vistas = {for (final v in l) v.numero: v.visitasA(_hoy)};
      l.sort((a, b) => vistas[b.numero]!.compareTo(vistas[a.numero]!));
    }
    _lista = l;
    _deMmarc = [for (final v in t.videos) if (v.canal == kIdMmarc && v.dia <= _hoy) v].take(8).toList();
  }

  void _elegir(_Filtro f) {
    if (f == _filtro) return;
    sfx(Sfx.tap);
    setState(() {
      _filtro = f;
      _recalcular();
    });
  }

  void _alVolver() {
    if (!mounted) return;
    setState(_recalcular);
    widget.alCambiar?.call();
  }

  /// La estantería de MMARC va después del tercer vídeo, en "Todo".
  bool get _conEstanteria => _filtro == _Filtro.todo && _deMmarc.length >= 3 && _lista.length > 3;

  @override
  Widget build(BuildContext context) {
    final int n = _lista.length + (_conEstanteria ? 1 : 0);
    return Material(
      key: const Key('appTubo'),
      color: VideoColors.fondo,
      child: Column(children: [
        // La barra de arriba, debajo de la barra de estado del móvil.
        Padding(
          padding: EdgeInsets.fromLTRB(14, 10 + MediaQuery.paddingOf(context).top, 6, 4),
          child: Row(children: [
            const LogoTubo(alto: 22),
            const Spacer(),
            const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(Icons.search, color: VideoColors.texto, size: 24),
            ),
            _tocable(
              key: const Key('tuboMiCanal'),
              onTap: () {
                sfx(Sfx.select);
                Navigator.of(context)
                    .push(MaterialPageRoute<void>(
                        builder: (_) => PaginaMiCanal(manager: m, alCambiar: widget.alCambiar)))
                    .then((_) => _alVolver());
              },
              forma: const CircleBorder(),
              child: Semantics(
                button: true,
                label: traducir('Tu canal'),
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.account_circle_outlined, color: VideoColors.texto, size: 25),
                ),
              ),
            ),
            _tocable(
              key: const Key('tuboSuscripciones'),
              onTap: () => _elegir(_Filtro.suscripciones),
              forma: const CircleBorder(),
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(Icons.subscriptions_outlined, color: VideoColors.texto, size: 23),
              ),
            ),
          ]),
        ),
        // Los filtros.
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            itemCount: _Filtro.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final _Filtro f = _Filtro.values[i];
              final bool activo = f == _filtro;
              return _tocable(
                key: Key('filtroTubo-${f.name}'),
                onTap: () => _elegir(f),
                forma: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: activo ? VideoColors.chipActivo : VideoColors.chip,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Tx(f.texto,
                      style: _estilo(13.5,
                          color: activo ? VideoColors.fondo : VideoColors.texto, weight: FontWeight.w600, height: 1.2)),
                ),
              );
            },
          ),
        ),
        Expanded(
          child: n == 0
              ? _Vacio(_filtro)
              // Las de más abajo se preparan antes de llegar: al deslizar ya
              // están pintadas. Al abrir, casi nada: que la app salga al momento.
              : AlcancePorPartes(key: ValueKey(_filtro), hasta: 1400, builder: (context, alcance) => ListView.builder(
                  key: const Key('listaTubo'),
                  cacheExtent: alcance,
                  padding: EdgeInsets.only(bottom: 24 + MediaQuery.paddingOf(context).bottom),
                  itemCount: n,
                  itemBuilder: (context, i) {
                    if (_conEstanteria && i == 3) return _estanteria(context);
                    final Video v = _lista[_conEstanteria && i > 3 ? i - 1 : i];
                    return _TarjetaVideo(
                      key: ValueKey(v.numero),
                      video: v,
                      hoy: _hoy,
                      visto: t.vistoDe(v),
                      nuevo: v.sobreTi && v.numero > _vistoAntes,
                      onTap: () => _abrirVideo(context, m, v, alCambiar: widget.alCambiar, alVolver: _alVolver),
                      onCanal: () =>
                          _abrirCanal(context, m, canalDe(v.canal), alCambiar: widget.alCambiar, alVolver: _alVolver),
                    );
                  },
                )),
        ),
      ]),
    );
  }

  /// Lo último de MMARC, en fila, como las estanterías de un canal.
  Widget _estanteria(BuildContext context) {
    final Canal c = canalDe(kIdMmarc);
    return Container(
      padding: const EdgeInsets.only(top: 6, bottom: 16),
      decoration: const BoxDecoration(
        border: Border.symmetric(horizontal: BorderSide(color: VideoColors.divisor, width: 4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _tocable(
          key: const Key('estanteriaMmarc'),
          onTap: () => _abrirCanal(context, m, c, alCambiar: widget.alCambiar, alVolver: _alVolver),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
            child: Row(children: [
              AvatarDeCanal(c, tam: 28),
              const SizedBox(width: 10),
              Text(c.nombre, style: _estilo(16, weight: FontWeight.w800)),
              const SizedBox(width: 4),
              const Icon(Icons.check_circle, size: 14, color: VideoColors.secundario),
              const Spacer(),
              const Icon(Icons.chevron_right, color: VideoColors.secundario),
            ]),
          ),
        ),
        SizedBox(
          height: 186,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            itemCount: _deMmarc.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final Video v = _deMmarc[i];
              return SizedBox(
                width: 210,
                child: _tocable(
                  onTap: () => _abrirVideo(context, m, v, alCambiar: widget.alCambiar, alVolver: _alVolver),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Miniatura(v, visto: t.vistoDe(v), radio: 10),
                    const SizedBox(height: 6),
                    Tx(v.titulo, maxLines: 2, overflow: TextOverflow.ellipsis, style: _estilo(13, weight: FontWeight.w600, height: 1.25)),
                    const SizedBox(height: 2),
                    Tx(_lineaDe(v, _hoy, conCanal: false),
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: _estilo(11.5, color: VideoColors.secundario)),
                  ]),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}

class _Vacio extends StatelessWidget {
  final _Filtro filtro;
  const _Vacio(this.filtro);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(30, 50, 30, 0),
        child: Column(children: [
          const Icon(Icons.video_library_outlined, size: 44, color: VideoColors.secundario),
          const SizedBox(height: 12),
          Tx(
              switch (filtro) {
                _Filtro.suscripciones => 'Aún no te has suscrito a ningún canal.',
                _Filtro.sobreTi => 'Nadie ha subido vídeos sobre ti todavía.',
                _ => 'Sin vídeos todavía',
              },
              textAlign: TextAlign.center,
              style: _estilo(15, weight: FontWeight.w700)),
          const SizedBox(height: 6),
          Tx('Cuando pase algo en el mundo de las MMA, los creadores subirán sus vídeos aquí.',
              textAlign: TextAlign.center, style: _estilo(13, color: VideoColors.secundario)),
        ]),
      );
}

/// Un vídeo de la lista: la miniatura a lo ancho y debajo el canal y el título.
class _TarjetaVideo extends StatelessWidget {
  final Video video;
  final int hoy;
  final double visto;
  final bool nuevo;
  final VoidCallback onTap;
  final VoidCallback onCanal;
  const _TarjetaVideo({
    super.key,
    required this.video,
    required this.hoy,
    required this.visto,
    required this.nuevo,
    required this.onTap,
    required this.onCanal,
  });

  @override
  Widget build(BuildContext context) {
    final Canal c = canalDe(video.canal);
    return _tocable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Miniatura(video, visto: visto, radio: 0),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 4, 0),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _tocable(onTap: onCanal, forma: const CircleBorder(), child: AvatarDeCanal(c, tam: 36)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Tx(video.titulo,
                      maxLines: 2, overflow: TextOverflow.ellipsis, style: _estilo(14.5, weight: FontWeight.w600, height: 1.3)),
                  const SizedBox(height: 3),
                  Row(children: [
                    if (nuevo) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(color: VideoColors.chip, borderRadius: BorderRadius.circular(3)),
                        child: Tx('NUEVO', style: _estilo(10, weight: FontWeight.w700, height: 1.2)),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: Tx(_lineaDe(video, hoy),
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: _estilo(12, color: VideoColors.secundario)),
                    ),
                  ]),
                ]),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(Icons.more_vert, size: 20, color: VideoColors.texto),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Una fila pequeña: miniatura a la izquierda y el título al lado (lo que
/// viene a continuación y los vídeos de un canal).
class _FilaVideo extends StatelessWidget {
  final Video video;
  final int hoy;
  final double visto;
  final bool conCanal;
  final VoidCallback onTap;
  const _FilaVideo({required this.video, required this.hoy, required this.visto, required this.onTap, this.conCanal = true});

  @override
  Widget build(BuildContext context) => _tocable(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 158, child: Miniatura(video, visto: visto, radio: 8)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(video.titulo, maxLines: 3, overflow: TextOverflow.ellipsis, style: _estilo(13.5, weight: FontWeight.w600, height: 1.25)),
                const SizedBox(height: 4),
                Tx(_lineaDe(video, hoy, conCanal: conCanal),
                    maxLines: 2, overflow: TextOverflow.ellipsis, style: _estilo(11.5, color: VideoColors.secundario)),
              ]),
            ),
          ]),
        ),
      );
}

/// El botón de suscribirse: blanco si no lo estás, gris si ya.
class _BotonSuscribirse extends StatelessWidget {
  final bool suscrito;
  final VoidCallback onTap;
  final bool ancho;
  const _BotonSuscribirse({required this.suscrito, required this.onTap, this.ancho = false});

  @override
  Widget build(BuildContext context) => _tocable(
        key: const Key('botonSuscribirse'),
        onTap: onTap,
        forma: const StadiumBorder(),
        child: Container(
          height: 36,
          width: ancho ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            color: suscrito ? VideoColors.chip : VideoColors.chipActivo,
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (suscrito) ...[
              const Icon(Icons.notifications_none, size: 18, color: VideoColors.texto),
              const SizedBox(width: 6),
            ],
            Tx(suscrito ? 'Suscrito' : 'Suscribirse',
                style: _estilo(13.5, color: suscrito ? VideoColors.texto : VideoColors.fondo, weight: FontWeight.w700, height: 1.2)),
          ]),
        ),
      );
}

/// Una píldora de acción (me gusta, compartir, guardar).
Widget _pildora({required Widget child, VoidCallback? onTap}) => _tocable(
      onTap: onTap ?? () {},
      forma: const StadiumBorder(),
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: const ShapeDecoration(shape: StadiumBorder(), color: VideoColors.chip),
        child: child,
      ),
    );

// ── LA PÁGINA DE UN VÍDEO ──────────────────────────────────────────────────

class PaginaVideo extends StatefulWidget {
  final Manager manager;
  final Video video;
  final VoidCallback? alCambiar;
  const PaginaVideo({super.key, required this.manager, required this.video, this.alCambiar});

  @override
  State<PaginaVideo> createState() => _PaginaVideoState();
}

class _PaginaVideoState extends State<PaginaVideo> {
  late final int _hoy;
  late final List<Comentario> _comentarios;
  late final List<(int, String)> _capitulos;
  late final List<Video> _siguientes;
  bool _descripcion = false;
  bool _todosLosComentarios = false;
  bool _meGusta = false;
  bool _reproduciendo = false;

  Manager get m => widget.manager;
  Video get v => widget.video;

  @override
  void initState() {
    super.initState();
    _hoy = m.diaAbsoluto;
    m.tubo.ver(v);
    _comentarios = comentariosDe(v, _hoy, cuantos: 8);
    _capitulos = capitulosDe(v);
    // A continuación: del mismo protagonista, del mismo canal y del mismo tipo.
    int puntos(Video x) =>
        (v.protagonista.isNotEmpty && x.protagonista == v.protagonista ? 4 : 0) +
        (x.canal == v.canal ? 2 : 0) +
        (x.tipo == v.tipo ? 1 : 0);
    final List<Video> otros = [for (final x in m.tubo.videos) if (x.numero != v.numero && x.dia <= _hoy) x];
    final Map<int, int> p = {for (final x in otros) x.numero: puntos(x)};
    otros.sort((a, b) => p[b.numero] != p[a.numero] ? p[b.numero]!.compareTo(p[a.numero]!) : b.dia.compareTo(a.dia));
    _siguientes = otros.take(12).toList();
  }

  void _suscribir(Canal c) {
    sfx(Sfx.tap);
    setState(() {
      final Set<String> s = m.tubo.suscripciones;
      if (!s.remove(c.id)) s.add(c.id);
    });
    widget.alCambiar?.call();
  }

  @override
  Widget build(BuildContext context) {
    final Canal c = canalDe(v.canal);
    final bool suscrito = m.tubo.suscripciones.contains(c.id);
    final int meGusta = v.meGustaA(_hoy) + (_meGusta ? 1 : 0);
    // Nunca menos de los que se enseñan: un vídeo pequeño marcaba 0 con
    // comentarios a la vista.
    final int nComentarios = max(v.comentariosA(_hoy), _comentarios.length);
    final List<String> parrafos = v.descripcion.split('\n\n');
    return Scaffold(
      key: const Key('paginaVideo'),
      backgroundColor: VideoColors.fondo,
      body: SafeArea(child: AlcancePorPartes(hasta: 1400, builder: (context, alcance) => CustomScrollView(cacheExtent: alcance, slivers: [
        SliverToBoxAdapter(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // El reproductor: la miniatura con los mandos.
            GestureDetector(
              key: const Key('reproductor'),
              onTap: () {
                sfx(Sfx.tap);
                setState(() => _reproduciendo = !_reproduciendo);
              },
              child: Stack(children: [
                Miniatura(v, radio: 0, grande: true, visto: m.tubo.vistoDe(v)),
                Positioned.fill(
                  child: ColoredBox(
                    color: const Color(0x33000000),
                    child: Center(
                      child: Container(
                        width: 54,
                        height: 54,
                        decoration: const BoxDecoration(color: Color(0x99000000), shape: BoxShape.circle),
                        child: Icon(_reproduciendo ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 34),
                      ),
                    ),
                  ),
                ),
                // El tiempo, en su pastilla oscura: encima de las letras de
                // la miniatura también se lee.
                Positioned(
                  left: 8,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: const Color(0xCC000000), borderRadius: BorderRadius.circular(4)),
                    child: Text(
                        v.directo
                            ? duracionDeVideo(v.segundos)
                            : '${duracionDeVideo((v.segundos * m.tubo.vistoDe(v)).round())} / ${duracionDeVideo(v.segundos)}',
                        style: _estilo(11.5, color: Colors.white, weight: FontWeight.w600)),
                  ),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(v.titulo, style: _estilo(17.5, weight: FontWeight.w700, height: 1.3)),
                const SizedBox(height: 6),
                _tocable(
                  onTap: () => setState(() => _descripcion = !_descripcion),
                  child: Row(children: [
                    Flexible(
                      child: Tx(_lineaDe(v, _hoy, conCanal: false),
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: _estilo(12, color: VideoColors.secundario)),
                    ),
                    const SizedBox(width: 6),
                    Tx('...más', style: _estilo(12, weight: FontWeight.w700)),
                  ]),
                ),
                const SizedBox(height: 14),
                // El canal.
                Row(children: [
                  Expanded(
                    child: Align(
                    alignment: Alignment.centerLeft,
                    child: _tocable(
                    key: const Key('canalDelVideo'),
                    onTap: () => _abrirCanal(context, m, c, alCambiar: widget.alCambiar, alVolver: () => setState(() {})),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      AvatarDeCanal(c, tam: 38),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(mainAxisSize: MainAxisSize.min, children: [
                            Flexible(
                              child: Text(c.nombre,
                                  maxLines: 1, overflow: TextOverflow.ellipsis, style: _estilo(14.5, weight: FontWeight.w700)),
                            ),
                            if (m.tubo.subsDe(c.id) >= 100000) ...[
                              const SizedBox(width: 4),
                              const Icon(Icons.check_circle, size: 13, color: VideoColors.secundario),
                            ],
                          ]),
                          Tx(cifraDeVideo(m.tubo.subsDe(c.id)), style: _estilo(12, color: VideoColors.secundario)),
                        ]),
                      ),
                    ]),
                  ),
                  ),
                  ),
                  const SizedBox(width: 10),
                  // Con letra grande o un idioma largo, el botón encoge: que se lea el canal.
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 170),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _BotonSuscribirse(suscrito: suscrito, onTap: () => _suscribir(c)),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                // Me gusta, compartir, guardar.
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    _pildora(
                      onTap: () {
                        sfx(Sfx.tap);
                        setState(() => _meGusta = !_meGusta);
                      },
                      child: Row(children: [
                        Icon(_meGusta ? Icons.thumb_up : Icons.thumb_up_outlined, size: 18, color: VideoColors.texto),
                        const SizedBox(width: 6),
                        Text(cifraDeVideo(meGusta), style: _estilo(13, weight: FontWeight.w600)),
                        Container(width: 1, height: 20, margin: const EdgeInsets.symmetric(horizontal: 10), color: VideoColors.divisor),
                        const Icon(Icons.thumb_down_outlined, size: 18, color: VideoColors.texto),
                      ]),
                    ),
                    const SizedBox(width: 8),
                    _pildora(
                      child: Row(children: [
                        const Icon(Icons.reply, size: 18, color: VideoColors.texto, textDirection: TextDirection.rtl),
                        const SizedBox(width: 6),
                        Tx('Compartir', style: _estilo(13, weight: FontWeight.w600)),
                      ]),
                    ),
                    const SizedBox(width: 8),
                    _pildora(
                      child: Row(children: [
                        const Icon(Icons.bookmark_border, size: 18, color: VideoColors.texto),
                        const SizedBox(width: 6),
                        Tx('Guardar', style: _estilo(13, weight: FontWeight.w600)),
                      ]),
                    ),
                  ]),
                ),
                const SizedBox(height: 14),
                // La descripción.
                _tocable(
                  key: const Key('descripcionVideo'),
                  onTap: () => setState(() => _descripcion = !_descripcion),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: VideoColors.superficie, borderRadius: BorderRadius.circular(12)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Tx(
                          [
                            if (!v.directo) '${cifraConPuntos(v.visitasA(_hoy))} visualizaciones',
                            haceCuanto(_hoy - v.dia),
                          ].join(' · '),
                          style: _estilo(13, weight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      if (!_descripcion)
                        Tx(parrafos.first, maxLines: 2, overflow: TextOverflow.ellipsis, style: _estilo(13, height: 1.4))
                      else ...[
                        for (final p in parrafos)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Tx(p, style: _estilo(13, height: 1.45)),
                          ),
                        if (_capitulos.isNotEmpty) ...[
                          Tx('Capítulos', style: _estilo(14, weight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          for (final (s, texto) in _capitulos)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 5),
                              child: Row(children: [
                                SizedBox(
                                  width: 56,
                                  child: Text(duracionDeVideo(s), style: _estilo(13, color: VideoColors.enlace, weight: FontWeight.w600)),
                                ),
                                Expanded(child: Tx(texto, style: _estilo(13))),
                              ]),
                            ),
                          const SizedBox(height: 6),
                        ],
                      ],
                      Tx(_descripcion ? 'Mostrar menos' : '...más', style: _estilo(13, weight: FontWeight.w700)),
                    ]),
                  ),
                ),
                const SizedBox(height: 12),
                // Los comentarios.
                _tocable(
                  key: const Key('comentariosVideo'),
                  onTap: () => setState(() => _todosLosComentarios = !_todosLosComentarios),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: VideoColors.superficie, borderRadius: BorderRadius.circular(12)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Tx('Comentarios', style: _estilo(14, weight: FontWeight.w700)),
                        const SizedBox(width: 8),
                        Text(cifraDeVideo(nComentarios), style: _estilo(13, color: VideoColors.secundario)),
                        const Spacer(),
                        Icon(_todosLosComentarios ? Icons.expand_less : Icons.expand_more, color: VideoColors.secundario, size: 20),
                      ]),
                      const SizedBox(height: 8),
                      if (_comentarios.isNotEmpty)
                        for (final x in _todosLosComentarios ? _comentarios : _comentarios.take(1))
                          _ComentarioFila(x, completo: _todosLosComentarios),
                    ]),
                  ),
                ),
                const SizedBox(height: 16),
                Tx('A continuación', style: _estilo(16, weight: FontWeight.w800)),
                const SizedBox(height: 4),
              ]),
            ),
          ]),
        ),
        SliverList.builder(
          itemCount: _siguientes.length,
          itemBuilder: (context, i) {
            final Video x = _siguientes[i];
            return _FilaVideo(
              video: x,
              hoy: _hoy,
              visto: m.tubo.vistoDe(x),
              onTap: () {
                sfx(Sfx.select);
                Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
                    builder: (_) => PaginaVideo(manager: m, video: x, alCambiar: widget.alCambiar)));
              },
            );
          },
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 30)),
      ]))),
    );
  }
}

class _ComentarioFila extends StatelessWidget {
  final Comentario c;
  final bool completo;
  const _ComentarioFila(this.c, {required this.completo});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Quien comenta y es real (Alexandre Zurawski), con su foto.
        if (creadorDeCuenta('', c.autor) case final Creador real)
          FotoDeCreador(real, tam: 26)
        else
          AvatarDeComentario(c.autor, tam: 26),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (completo)
              Tx('${c.autor} · ${haceCuanto(c.dias)}', style: _estilo(11.5, color: VideoColors.secundario)),
            Tx(c.texto, maxLines: completo ? null : 2, overflow: completo ? null : TextOverflow.ellipsis, style: _estilo(13, height: 1.35)),
            if (completo)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(children: [
                  const Icon(Icons.thumb_up_outlined, size: 14, color: VideoColors.secundario),
                  const SizedBox(width: 5),
                  Text(cifraDeVideo(c.meGusta), style: _estilo(11.5, color: VideoColors.secundario)),
                  const SizedBox(width: 18),
                  const Icon(Icons.thumb_down_outlined, size: 14, color: VideoColors.secundario),
                ]),
              ),
          ]),
        ),
      ]),
    );
  }
}

// ── LA PÁGINA DE UN CANAL ──────────────────────────────────────────────────

class PaginaCanal extends StatefulWidget {
  final Manager manager;
  final Canal canal;
  final VoidCallback? alCambiar;
  const PaginaCanal({super.key, required this.manager, required this.canal, this.alCambiar});

  @override
  State<PaginaCanal> createState() => _PaginaCanalState();
}

class _PaginaCanalState extends State<PaginaCanal> {
  late final int _hoy;
  late List<Video> _videos;

  /// 0: Inicio (lo más visto); 1: Vídeos (lo último).
  int _pestana = 0;

  Manager get m => widget.manager;
  Canal get c => widget.canal;

  @override
  void initState() {
    super.initState();
    _hoy = m.diaAbsoluto;
    _ordenar();
  }

  void _ordenar() {
    final List<Video> l = [for (final v in m.tubo.videos) if (v.canal == c.id && v.dia <= _hoy) v];
    if (_pestana == 0) {
      final Map<int, int> vistas = {for (final v in l) v.numero: v.visitasA(_hoy)};
      l.sort((a, b) => vistas[b.numero]!.compareTo(vistas[a.numero]!));
    }
    _videos = l;
  }

  void _suscribir() {
    sfx(Sfx.tap);
    setState(() {
      final Set<String> s = m.tubo.suscripciones;
      if (!s.remove(c.id)) s.add(c.id);
    });
    widget.alCambiar?.call();
  }

  void _masInformacion() {
    sfx(Sfx.select);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: VideoColors.superficie,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => _MasInformacion(
        canal: c,
        tubo: m.tubo,
        alAbrirRedes: (cr) {
          Navigator.of(ctx).pop();
          abrirPerfilEnRedes(context, m, cr, alCambiar: widget.alCambiar);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool suscrito = m.tubo.suscripciones.contains(c.id);
    return Scaffold(
      key: const Key('paginaCanal'),
      backgroundColor: VideoColors.fondo,
      body: SafeArea(child: AlcancePorPartes(hasta: 1400, builder: (context, alcance) => CustomScrollView(cacheExtent: alcance, slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // La cabecera.
              CabeceraDeCanal(c),
              const SizedBox(height: 14),
              Row(children: [
                AvatarDeCanal(c, tam: 64),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Flexible(
                        child: Text(c.nombre,
                            maxLines: 2, overflow: TextOverflow.ellipsis, style: _estilo(22, weight: FontWeight.w800, height: 1.15)),
                      ),
                      if (m.tubo.subsDe(c.id) >= 100000) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.check_circle, size: 18, color: VideoColors.secundario),
                      ],
                    ]),
                    const SizedBox(height: 4),
                    Text(c.handle, style: _estilo(13, weight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Tx(
                        '${cifraDeVideo(m.tubo.subsDe(c.id))} suscriptores · '
                        '${m.tubo.videosDe(c.id)} vídeos',
                        style: _estilo(12.5, color: VideoColors.secundario)),
                  ]),
                ),
              ]),
              const SizedBox(height: 12),
              _tocable(
                key: const Key('masInformacionCanal'),
                onTap: _masInformacion,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Flexible(
                      child: Tx(c.descripcion,
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: _estilo(13, color: VideoColors.secundario)),
                    ),
                    const SizedBox(width: 4),
                    Tx('...más', style: _estilo(13, weight: FontWeight.w700)),
                  ]),
                ]),
              ),
              // Su perfil en Redes, la red del juego (no las de verdad).
              if (creadorDeCanal(c) case final Creador cr) ...[
                const SizedBox(height: 6),
                _tocable(
                  key: const Key('enlaceRedesCanal'),
                  onTap: () => abrirPerfilEnRedes(context, m, cr, alCambiar: widget.alCambiar),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(children: [
                      const Icon(Icons.forum, size: 16, color: VideoColors.enlace),
                      const SizedBox(width: 6),
                      Tx('Redes', style: _estilo(13, color: VideoColors.enlace, weight: FontWeight.w700)),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(cr.handleX,
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: _estilo(13, color: VideoColors.enlace)),
                      ),
                    ]),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              _BotonSuscribirse(suscrito: suscrito, onTap: _suscribir, ancho: true),
              const SizedBox(height: 10),
              // Las pestañas.
              Container(
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: VideoColors.divisor))),
                child: Row(children: [
                  for (final (i, texto) in [(0, 'Inicio'), (1, 'Vídeos')])
                    _tocable(
                      key: Key('pestanaCanal-$i'),
                      onTap: () {
                        if (_pestana == i) return;
                        sfx(Sfx.tap);
                        setState(() {
                          _pestana = i;
                          _ordenar();
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
                        margin: const EdgeInsets.only(right: 22),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: _pestana == i ? VideoColors.texto : Colors.transparent, width: 2),
                          ),
                        ),
                        child: Tx(texto,
                            style: _estilo(14.5,
                                color: _pestana == i ? VideoColors.texto : VideoColors.secundario, weight: FontWeight.w600)),
                      ),
                    ),
                ]),
              ),
              const SizedBox(height: 8),
            ]),
          ),
        ),
        if (_videos.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Tx('Sin vídeos todavía', textAlign: TextAlign.center, style: _estilo(14, color: VideoColors.secundario)),
            ),
          )
        else
          SliverList.builder(
            itemCount: _videos.length,
            itemBuilder: (context, i) {
              final Video v = _videos[i];
              void abrir() => _abrirVideo(context, m, v, alCambiar: widget.alCambiar, alVolver: () {
                    if (mounted) setState(() {});
                  });
              // En Inicio, el más visto va grande.
              if (_pestana == 0 && i == 0) {
                return _TarjetaVideo(
                  video: v,
                  hoy: _hoy,
                  visto: m.tubo.vistoDe(v),
                  nuevo: false,
                  onTap: abrir,
                  onCanal: () {},
                );
              }
              return _FilaVideo(video: v, hoy: _hoy, visto: m.tubo.vistoDe(v), conCanal: false, onTap: abrir);
            },
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 30)),
      ]))),
    );
  }
}

/// "Más información" de un canal: enlaces, país, alta y cifras.
class _MasInformacion extends StatelessWidget {
  final Canal canal;
  final Tubo tubo;
  final void Function(Creador) alAbrirRedes;
  const _MasInformacion({required this.canal, required this.tubo, required this.alAbrirRedes});

  @override
  Widget build(BuildContext context) {
    final Canal c = canal;
    const List<String> meses = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];
    Widget fila(IconData icono, String texto, {bool traducir = true}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(children: [
            Icon(icono, size: 22, color: VideoColors.texto),
            const SizedBox(width: 16),
            Expanded(child: traducir ? Tx(texto, style: _estilo(14)) : Text(texto, style: _estilo(14))),
          ]),
        );
    final Creador? cr = creadorDeCanal(c);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
        child: ListView(
          key: const Key('masInformacion'),
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          children: [
            Text(c.nombre, style: _estilo(20, weight: FontWeight.w800)),
            const SizedBox(height: 12),
            Tx(c.descripcion, style: _estilo(14, height: 1.45)),
            if (cr != null) ...[
              const SizedBox(height: 16),
              Tx('Enlaces', style: _estilo(17, weight: FontWeight.w800)),
              const SizedBox(height: 4),
              // Las redes del juego: al tocarlo, su perfil en Redes.
              _tocable(
                key: const Key('enlaceRedesMasInfo'),
                onTap: () => alAbrirRedes(cr),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(children: [
                    const Icon(Icons.forum, size: 22, color: VideoColors.texto),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Tx('Redes', style: _estilo(14, weight: FontWeight.w600)),
                        Text(cr.handleX, style: _estilo(13, color: VideoColors.enlace)),
                      ]),
                    ),
                    const Icon(Icons.chevron_right, size: 20, color: VideoColors.secundario),
                  ]),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Tx('Más información', style: _estilo(17, weight: FontWeight.w800)),
            const SizedBox(height: 4),
            fila(Icons.public, c.pais),
            fila(Icons.info_outline, 'Se unió el ${c.altaDia} ${meses[c.altaMes - 1]} ${c.altaAno}'),
            fila(Icons.person_outline, '${cifraDeVideo(tubo.subsDe(c.id))} suscriptores'),
            fila(Icons.video_library_outlined, '${tubo.videosDe(c.id)} vídeos'),
            fila(Icons.trending_up, '${cifraConPuntos(tubo.visitasDe(c.id))} visualizaciones'),
          ],
        ),
      ),
    );
  }
}
