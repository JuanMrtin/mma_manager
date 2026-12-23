// Una columna larga que se construye en varios fotogramas: primero lo que se ve
// al abrir y, con la pantalla ya quieta, el resto de a poco. Construirla entera
// de golpe deja el dedo esperando en un móvil modesto. Lo que se construye se
// queda: nada se deshace al deslizar (lo escrito en un campo no se pierde).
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
      if (!mounted) return;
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
