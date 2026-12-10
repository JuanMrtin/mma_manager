// La parte visible del tutorial guiado (lib/tutorial.dart), traída de BeStar
// Football (`tour_anchor.dart` y `tour_overlay.dart`): las anclas y la capa.
//
// La capa se monta en `MaterialApp.builder`, para quedar por encima de TODAS
// las rutas (la jaula, el móvil). Oscurece la pantalla, recorta un foco
// alrededor de lo que toca mirar y enseña una tarjeta con la explicación y el
// "Siguiente" o el "toca aquí".
import 'dart:async';

import 'package:flutter/material.dart';

import '../sfx_service.dart';
import '../theme/app_theme.dart';
import '../tutorial.dart';
import 'anim.dart';
import 'kit.dart';
import 'tx.dart';

/// Lo que deja por debajo una tarjeta (`OctaCard`, `PanelCard`).
const EdgeInsets kMargenDeTarjeta = EdgeInsets.only(bottom: AppSpace.md);

/// Envuelve lo que el tutorial puede enfocar. No pinta ni escucha nada: solo
/// apunta dónde está. Sin GlobalKey, para que dos pantallas a la vez (una
/// entrando y otra saliendo) no se quiten la misma.
class TutorialAncla extends StatefulWidget {
  final String id;
  final Widget child;

  /// El hueco que [child] deja a su alrededor: el foco se ciñe a lo que se ve.
  final EdgeInsets margen;

  const TutorialAncla(this.id, {super.key, required this.child, this.margen = EdgeInsets.zero});

  static final Map<String, List<_TutorialAnclaState>> _montadas = {};

  /// El ancla montada más reciente, o null si no está en pantalla.
  static BuildContext? contextoDe(String id) {
    final l = _montadas[id];
    if (l == null || l.isEmpty || !l.last.mounted) return null;
    return l.last.context;
  }

  static Rect? rectDe(String id) {
    final BuildContext? ctx = contextoDe(id);
    if (ctx == null) return null;
    final RenderObject? caja = ctx.findRenderObject();
    if (caja is! RenderBox || !caja.attached || !caja.hasSize) return null;
    return _montadas[id]!.last.widget.margen.deflateRect(caja.localToGlobal(Offset.zero) & caja.size);
  }

  @override
  State<TutorialAncla> createState() => _TutorialAnclaState();
}

class _TutorialAnclaState extends State<TutorialAncla> {
  @override
  void initState() {
    super.initState();
    TutorialAncla._montadas.putIfAbsent(widget.id, () => []).add(this);
  }

  @override
  void didUpdateWidget(TutorialAncla old) {
    super.didUpdateWidget(old);
    if (old.id == widget.id) return;
    TutorialAncla._montadas[old.id]?.remove(this);
    TutorialAncla._montadas.putIfAbsent(widget.id, () => []).add(this);
  }

  @override
  void dispose() {
    TutorialAncla._montadas[widget.id]?.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Envuelve la app y añade la capa del tutorial cuando está en marcha.
class TutorialHost extends StatelessWidget {
  final Widget child;
  const TutorialHost({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Tutorial.instancia,
      child: child,
      builder: (context, hijo) => Stack(children: [
        hijo!,
        if (Tutorial.instancia.activo) const Positioned.fill(child: TutorialCapa()),
      ]),
    );
  }
}

class TutorialCapa extends StatefulWidget {
  const TutorialCapa({super.key});

  @override
  State<TutorialCapa> createState() => _TutorialCapaState();
}

class _TutorialCapaState extends State<TutorialCapa> with SingleTickerProviderStateMixin {
  late final AnimationController _pulso =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100), value: 1);
  Timer? _medidor;

  /// El paso ya traído a la vista, y las veces que se ha intentado: después no
  /// se vuelve a mover, que el jugador puede querer deslizar.
  String _pasoALaVista = '';
  int _intentos = 0;

  @override
  void initState() {
    super.initState();
    Tutorial.instancia.addListener(_alCambiar);
    // Se vuelve a medir cada poco: lo enfocado puede aparecer un momento
    // después (un cambio de pestaña, una pantalla que entra).
    // Solo se repinta si ha cambiado lo medido: el paso, dónde está lo
    // enfocado y si se puede enseñar.
    _medidor = Timer.periodic(const Duration(milliseconds: 260), (_) {
      if (_reintentar || _firma() != _firmaPintada) _alCambiar();
    });
  }

  void _alCambiar() {
    if (mounted) setState(() {});
  }

  /// Queda por volver a traer lo enfocado a la vista (se intenta tres veces).
  bool _reintentar = false;

  /// Lo que decide lo que se pinta, para no repintar si no cambia.
  String _firmaPintada = '';
  String _firma() {
    final Tutorial t = Tutorial.instancia;
    final PasoTutorial? p = t.paso;
    if (p == null) return '';
    final BuildContext? ancla = p.ancla == null ? null : TutorialAncla.contextoDe(p.ancla!);
    final Rect? foco = p.ancla == null ? null : TutorialAncla.rectDe(p.ancla!);
    return '${p.id}|${t.inicioALaVista}|${t.paginaDelOficio}|${ancla == null ? '-' : (ModalRoute.of(ancla)?.isCurrent ?? true)}|'
        '${foco == null ? '-' : '${foco.left.round()},${foco.top.round()},${foco.width.round()},${foco.height.round()}'}';
  }

  /// El marco late solo mientras se pinta, y nunca con "reducir movimiento":
  /// un controlador en bucle pide fotogramas aunque nadie lo mire.
  bool _quiereLatir = false;
  void _latir(bool si) {
    final bool quieto = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final bool late = si && !quieto;
    if (late == _quiereLatir && (late == _pulso.isAnimating)) return;
    _quiereLatir = late;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_quiereLatir && !_pulso.isAnimating) {
        _pulso.repeat(reverse: true);
      } else if (!_quiereLatir && _pulso.isAnimating) {
        _pulso
          ..stop()
          ..value = 1;
      }
    });
  }

  @override
  void dispose() {
    Tutorial.instancia.removeListener(_alCambiar);
    _medidor?.cancel();
    _pulso.dispose();
    super.dispose();
  }

  void _llevarALaPestana(Tutorial t, PasoTutorial p) {
    final int? pag = p.pagina;
    if (pag != null && t.paginaDelOficio != (pag, p.subpagina)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && t.paso?.id == p.id && t.paginaDelOficio != (pag, p.subpagina)) {
          t.paginaPedida.value = (pag, p.subpagina);
        }
      });
      return;
    }
    if (p.pestana == null || t.pestanaActual.value == p.pestana) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && t.paso?.id == p.id && t.pestanaActual.value != p.pestana) {
        t.pestanaPedida.value = p.pestana;
      }
    });
  }

  /// Trae el ancla a la vista si está en algo que se desliza.
  void _traerALaVista(PasoTutorial p) {
    if (_pasoALaVista != p.id) {
      _pasoALaVista = p.id;
      _intentos = 0;
    }
    _reintentar = false;
    if (p.ancla == null || _intentos >= 3) return;
    final BuildContext? ctx = TutorialAncla.contextoDe(p.ancla!);
    if (ctx == null || Scrollable.maybeOf(ctx) == null) return;
    _intentos++;
    _reintentar = _intentos < 3;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? c = TutorialAncla.contextoDe(p.ancla!);
      if (!mounted || c == null || !c.mounted) return;
      Scrollable.ensureVisible(c,
          duration: AppMotion.of(context, const Duration(milliseconds: 240)), alignment: 0.3);
    });
  }

  @override
  Widget build(BuildContext context) {
    final Tutorial t = Tutorial.instancia;
    final PasoTutorial? p = t.paso;
    _firmaPintada = _firma();
    // Sin pintar, nada que reintentar: lo vuelve a pedir `_traerALaVista`.
    _reintentar = false;
    if (p == null) {
      _latir(false);
      return const SizedBox.shrink();
    }

    // Un paso del Inicio espera a que el Inicio sea lo que se ve: con un
    // diálogo, la mesa o el resultado encima, no se pinta nada.
    if ((p.pestana != null || kPasesDeOficio.contains(p.fase)) && !t.inicioALaVista) {
      _latir(false);
      return const SizedBox.shrink();
    }
    // Fuera de la jaula, se espera a que el oficio esté en la página del paso.
    if (p.pagina != null && t.paginaDelOficio != (p.pagina!, p.subpagina)) {
      _llevarALaPestana(t, p);
      _latir(false);
      return const SizedBox.shrink();
    }
    final BuildContext? ancla = p.ancla == null ? null : TutorialAncla.contextoDe(p.ancla!);
    if (p.avance == AvanceTutorial.accion && ancla != null && !(ModalRoute.of(ancla)?.isCurrent ?? true)) {
      _latir(false);
      return const SizedBox.shrink();
    }

    _llevarALaPestana(t, p);
    _traerALaVista(p);

    final Rect? foco = p.ancla == null ? null : TutorialAncla.rectDe(p.ancla!);
    final MediaQueryData media = MediaQuery.of(context);
    final Size tam = media.size;
    final bool bloquea = p.avance == AvanceTutorial.siguiente;

    // La tarjeta no tapa el foco: arriba si está en la mitad de abajo, abajo si
    // está en la de arriba, centrada si no hay. En la jaula, sin foco, arriba:
    // los mandos están abajo.
    final Alignment sitio = foco == null
        ? (bloquea
            ? Alignment.center
            : (p.fase == FaseTutorial.pelea ? Alignment.topCenter : Alignment.bottomCenter))
        : (foco.center.dy > tam.height * 0.52 ? Alignment.topCenter : Alignment.bottomCenter);

    // Sin foco y con algo que hacer (jugar la pelea), no se oscurece nada.
    _latir(!(foco == null && !bloquea));
    final Widget sombra = foco == null && !bloquea
        ? const SizedBox.expand()
        : AnimatedBuilder(
            animation: _pulso,
            builder: (context, _) => CustomPaint(
              size: tam,
              painter: _FocoPainter(foco: foco, brillo: _pulso.value, color: AppTheme.skin.ink),
            ),
          );

    return Stack(children: [
      // En los pasos de acción, los toques llegan a la pantalla de verdad; en
      // los explicativos, no.
      Positioned.fill(
        child: bloquea
            ? GestureDetector(behavior: HitTestBehavior.opaque, onTap: () {}, child: sombra)
            : IgnorePointer(child: sombra),
      ),
      Positioned(
        left: 14,
        right: 14,
        top: media.padding.top + 14,
        bottom: media.padding.bottom + 14,
        child: Align(alignment: sitio, child: _TarjetaTutorial(tutorial: t, paso: p)),
      ),
    ]);
  }
}

class _TarjetaTutorial extends StatefulWidget {
  final Tutorial tutorial;
  final PasoTutorial paso;

  const _TarjetaTutorial({required this.tutorial, required this.paso});

  @override
  State<_TarjetaTutorial> createState() => _TarjetaTutorialState();
}

class _TarjetaTutorialState extends State<_TarjetaTutorial> {
  bool _confirmando = false;

  @override
  void didUpdateWidget(covariant _TarjetaTutorial old) {
    super.didUpdateWidget(old);
    // Al cambiar de paso se recoge la confirmación de saltar.
    if (old.paso.id != widget.paso.id) _confirmando = false;
  }

  @override
  Widget build(BuildContext context) {
    final Tutorial t = widget.tutorial;
    final PasoTutorial p = widget.paso;
    final (int actual, int total) = t.progreso;
    final Color tinta = AppTheme.skin.ink;

    return Material(
      key: const Key('tarjetaTutorial'),
      type: MaterialType.transparency,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          decoration: ShapeDecoration(
            color: AppColors.card,
            shape: CorteBorder(side: BorderSide(color: tinta, width: 2)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Icon(Icons.school, size: 16, color: tinta),
                ),
                const SizedBox(width: 8),
                Expanded(child: Tx(p.titulo.toUpperCase(), style: AppTheme.display(size: 16))),
                if (total > 1) ...[
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Tx('$actual / $total', style: AppTheme.body(size: 11, color: AppColors.muted)),
                  ),
                ],
              ]),
              const SizedBox(height: 8),
              Flexible(
                child: SingleChildScrollView(
                  child: Tx(t.cuerpoDe(p), style: AppTheme.body(size: 13, color: AppColors.text, height: 1.45)),
                ),
              ),
              const SizedBox(height: 12),
              if (p.avance == AvanceTutorial.siguiente)
                CtaButton(
                  key: const Key('tutorialSiguiente'),
                  label: 'Siguiente',
                  siguiente: true,
                  height: 46,
                  sonido: Sfx.select,
                  onPressed: () {
                    Haptics.seleccion();
                    t.siguiente();
                  },
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: ShapeDecoration(
                    color: tinta.withValues(alpha: 0.10),
                    shape: CorteBorder(cut: AppCut.small, side: BorderSide(color: tinta.withValues(alpha: 0.45))),
                  ),
                  child: Row(children: [
                    Icon(Icons.touch_app, size: 16, color: tinta),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Tx(p.indicacion ?? 'Toca donde se indica para continuar',
                          style: AppTheme.body(size: 12.5, color: AppColors.text, weight: FontWeight.w700)),
                    ),
                  ]),
                ),
              const SizedBox(height: 2),
              _filaSaltar(t),
            ],
          ),
        ),
      ),
    );
  }

  // Se confirma aquí mismo y no con un diálogo: la capa va por encima del
  // Navigator y `showDialog` no lo encuentra.
  Widget _filaSaltar(Tutorial t) {
    if (_confirmando) {
      return Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Tx('¿Salir del tutorial? Puedes repetirlo desde Ajustes.',
              style: AppTheme.body(size: 12, color: AppColors.silver)),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(
              child: GhostButton(
                key: const Key('tutorialSeguir'),
                label: 'Seguir',
                height: 40,
                onPressed: () => setState(() => _confirmando = false),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GhostButton(
                key: const Key('tutorialSaltar'),
                label: 'Saltar',
                height: 40,
                color: AppColors.danger,
                onPressed: t.saltar,
              ),
            ),
          ]),
        ]),
      );
    }
    return Align(
      alignment: Alignment.centerRight,
      child: Pressable(
        key: const Key('saltarTutorial'),
        sonido: Sfx.tap,
        onTap: () => setState(() => _confirmando = true),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
          child: Tx('Saltar tutorial',
              style: AppTheme.body(size: 12, color: AppColors.muted).copyWith(decoration: TextDecoration.underline)),
        ),
      ),
    );
  }
}

class _FocoPainter extends CustomPainter {
  final Rect? foco;
  final double brillo;
  final Color color;

  _FocoPainter({required this.foco, required this.brillo, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint sombra = Paint()..color = Colors.black.withValues(alpha: 0.72);
    Rect? h = foco == null
        ? null
        : Rect.fromLTRB(
            foco!.left.clamp(0.0, size.width),
            foco!.top.clamp(0.0, size.height),
            foco!.right.clamp(0.0, size.width),
            foco!.bottom.clamp(0.0, size.height),
          );
    if (h == null || h.width < 2 || h.height < 2) {
      canvas.drawRect(Offset.zero & size, sombra);
      return;
    }
    h = h.inflate(6);
    // Cuatro bandas alrededor del hueco: sobre el foco no se pinta nada y se ve
    // a pleno brillo.
    canvas.drawRect(Rect.fromLTRB(0, 0, size.width, h.top), sombra);
    canvas.drawRect(Rect.fromLTRB(0, h.bottom, size.width, size.height), sombra);
    canvas.drawRect(Rect.fromLTRB(0, h.top, h.left, h.bottom), sombra);
    canvas.drawRect(Rect.fromLTRB(h.right, h.top, size.width, h.bottom), sombra);
    // El marco, de canto duro, que late.
    canvas.drawRect(
        h.inflate(3 + 3 * brillo),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = color.withValues(alpha: 0.55 + 0.45 * brillo));
  }

  @override
  bool shouldRepaint(_FocoPainter old) => old.foco != foco || old.brillo != brillo || old.color != color;
}
