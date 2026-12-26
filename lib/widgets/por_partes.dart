// Una columna larga que se construye en varios fotogramas: primero lo que se ve
// al abrir y, con la pantalla ya quieta, el resto de a poco. Construirla entera
// de golpe deja el dedo esperando en un móvil modesto. Lo que se construye se
// queda: nada se deshace al deslizar (lo escrito en un campo no se pierde).
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

class ColumnaPorPartes extends StatefulWidget {
  final List<Widget> children;

  /// Cuántos hijos van en el primer fotograma: los que llenan la pantalla.
  final int alAbrir;
  const ColumnaPorPartes({super.key, required this.children, this.alAbrir = 4});

  @override
  State<ColumnaPorPartes> createState() => _ColumnaPorPartesState();
}

class _ColumnaPorPartesState extends State<ColumnaPorPartes> {
  late int _hay = widget.alAbrir;
  Animation<double>? _entra;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Animation<double>? a = ModalRoute.of(context)?.animation;
    if (identical(a, _entra)) return;
    _entra?.removeStatusListener(_alEntrar);
    _entra = a?..addStatusListener(_alEntrar);
    _sigue();
  }

  @override
  void didUpdateWidget(ColumnaPorPartes old) {
    super.didUpdateWidget(old);
    _sigue();
  }

  @override
  void dispose() {
    _entra?.removeStatusListener(_alEntrar);
    super.dispose();
  }

  void _alEntrar(AnimationStatus s) => _sigue();

  bool _pedido = false;

  void _sigue() {
    if (_pedido || _hay >= widget.children.length || !(_entra?.isCompleted ?? true)) return;
    _pedido = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _pedido = false;
      // En su primer fotograma, una ruta que entra dice que ya ha entrado (así
      // la mide Flutter): se vuelve a mirar. Al entrar de verdad, avisa.
      if (!mounted || !(_entra?.isCompleted ?? true)) return;
      setState(() => _hay++);
      _sigue();
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [...widget.children.take(_hay)],
      );
}

/// Una lista que tiene lista más página de la que se ve ([hasta], para que al
/// deslizar esté ya pintada), pero que la prepara de a poco: al abrir, solo
/// [alAbrir] por debajo de la pantalla; con la página ya quieta, [_paso] más en
/// cada fotograma. Prepararlo todo al abrir eran de 25 a 40 ms de golpe en un
/// móvil. Va alrededor de la lista, que tiene que coger su `cacheExtent` de lo
/// que se le da; crecer no reconstruye nada de lo que ya hay.
class AlcancePorPartes extends StatefulWidget {
  final double alAbrir, hasta;
  final Widget Function(BuildContext context, double alcance) builder;
  const AlcancePorPartes({super.key, this.alAbrir = 120, required this.hasta, required this.builder});

  @override
  State<AlcancePorPartes> createState() => _AlcancePorPartesState();
}

class _AlcancePorPartesState extends State<AlcancePorPartes> {
  /// Lo que se prepara en cada fotograma: una fila o dos.
  static const double _paso = 160;

  late double _hay = widget.alAbrir;
  Animation<double>? _entra;
  bool _pedido = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Animation<double>? a = ModalRoute.of(context)?.animation;
    if (!identical(a, _entra)) {
      _entra?.removeStatusListener(_alEntrar);
      _entra = a?..addStatusListener(_alEntrar);
    }
    _sigue();
  }

  /// Fuera del árbol (cambiando de sitio o a punto de irse): no se mira.
  bool _fuera = false;

  @override
  void deactivate() {
    _fuera = true;
    super.deactivate();
  }

  @override
  void activate() {
    super.activate();
    _fuera = false;
  }

  @override
  void dispose() {
    _entra?.removeStatusListener(_alEntrar);
    super.dispose();
  }

  void _alEntrar(AnimationStatus s) => _sigue();

  void _sigue() {
    if (_pedido || _hay >= widget.hasta || !(_entra?.isCompleted ?? true)) return;
    _pedido = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _pedido = false;
      // En su primer fotograma, una ruta que entra dice que ya ha entrado (así
      // la mide Flutter): se vuelve a mirar. Al entrar de verdad, avisa.
      if (!mounted || _fuera || !(_entra?.isCompleted ?? true)) return;
      _hay = (_hay + _paso).clamp(0, widget.hasta);
      // Al propio visor: rehacer la lista por esto costaría más que lo que ahorra.
      final RenderViewportBase? v = _visor(context.findRenderObject());
      if (v == null) return;
      v.cacheExtent = _hay;
      _sigue();
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  /// El de la lista: el primero en vertical (dentro puede haber otros de lado).
  static RenderViewportBase? _visor(RenderObject? r) {
    if (r == null) return null;
    if (r is RenderViewportBase && r.axis == Axis.vertical) return r;
    RenderViewportBase? hallado;
    r.visitChildren((h) => hallado ??= _visor(h));
    return hallado;
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _hay);
}

/// Un `ListView` de siempre que al abrir construye solo lo que se ve y, con la
/// página quieta, va preparando [hasta] puntos más por debajo: se abre antes y,
/// al deslizar, lo que llega ya está hecho. Para cualquier página larga.
class ListaPorPartes extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;
  final ScrollController? controller;

  /// La clave de la lista (la buscan las pruebas y quien la desliza).
  final Key? clave;
  final double hasta;
  const ListaPorPartes({super.key, this.clave, this.controller, this.padding, this.hasta = 700, required this.children});

  @override
  Widget build(BuildContext context) => AlcancePorPartes(
        // Otra página en el mismo sitio (otra clave) empieza de nuevo.
        key: ValueKey((clave, 'porPartes')),
        alAbrir: 0,
        hasta: hasta,
        builder: (_, alcance) => ListView(
          key: clave,
          controller: controller,
          cacheExtent: alcance,
          padding: padding,
          children: children,
        ),
      );
}
