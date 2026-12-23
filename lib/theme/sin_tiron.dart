// Que una transición se vea entera. El primer fotograma de una pantalla nueva es
// el caro (se construye toda) y, mientras, el reloj de la animación sigue
// corriendo: al segundo fotograma ya iba por la mitad y se veía a saltos. Aquí
// la animación espera quieta a que ese fotograma esté pintado y desde ahí hace
// el recorrido completo en el tiempo que queda. Igual al volver, con la de
// debajo, que se repinta con lo que haya cambiado.
import 'dart:async';


import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// [parent], pero sin contar lo que tarda el primer fotograma de cada sentido.
class AnimacionSinTiron extends Animation<double> with AnimationWithParentMixin<double> {
  AnimacionSinTiron(this.parent) {
    parent.addStatusListener(_cambia);
    _cambia(parent.status);
  }

  @override
  final Animation<double> parent;

  /// Desde dónde sale (lo que se veía al cambiar de sentido) y por dónde iba
  /// [parent] al acabar el primer fotograma.
  double _sale = 0;
  double? _ancla;

  /// Por dónde iba al pintarse; null, si aún no se ha pintado.
  double? _alPintar;
  int _vez = 0;

  void soltar() => parent.removeStatusListener(_cambia);

  void _cambia(AnimationStatus s) {
    if (s != AnimationStatus.forward && s != AnimationStatus.reverse) {
      _alPintar = parent.value;
      return;
    }
    _sale = _ultimo ?? parent.value;
    _ancla = null;
    _alPintar = null;
    final int vez = ++_vez;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (vez == _vez) _alPintar = parent.value;
    });
  }

  double? _ultimo;

  @override
  double get value => _ultimo = _valor();

  double _valor() {
    final double p = parent.value;
    final double fin = switch (parent.status) {
      AnimationStatus.forward => 1,
      AnimationStatus.reverse => 0,
      _ => p,
    };
    if (p == fin) return p;
    // Hasta el fotograma siguiente al primero, quieta.
    if (_ancla == null && (_alPintar == null || p == _alPintar)) return _sale;
    final double a = _ancla ??= p;
    if (a == fin) return fin;
    return (_sale + (p - a) / (fin - a) * (fin - _sale)).clamp(0.0, 1.0);
  }
}

/// Le da a [builder] las animaciones de una ruta sin ese tirón.
class SinTiron extends StatefulWidget {
  final Animation<double> entra;
  final Animation<double>? debajo;
  final Widget Function(BuildContext context, Animation<double> entra, Animation<double> debajo) builder;
  const SinTiron({super.key, required this.entra, this.debajo, required this.builder});

  @override
  State<SinTiron> createState() => _SinTironState();
}

class _SinTironState extends State<SinTiron> {
  late AnimacionSinTiron _entra = AnimacionSinTiron(widget.entra);
  late AnimacionSinTiron _debajo = AnimacionSinTiron(widget.debajo ?? kAlwaysDismissedAnimation);

  @override
  void didUpdateWidget(SinTiron o) {
    super.didUpdateWidget(o);
    if (o.entra != widget.entra) {
      _entra.soltar();
      _entra = AnimacionSinTiron(widget.entra);
    }
    if (o.debajo != widget.debajo) {
      _debajo.soltar();
      _debajo = AnimacionSinTiron(widget.debajo ?? kAlwaysDismissedAnimation);
    }
  }

  @override
  void dispose() {
    _entra.soltar();
    _debajo.soltar();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _entra, _debajo);
}

/// Guardar cuando la pantalla que se cierra ya se ha ido: pasar la partida a
/// texto en mitad de la animación la paraba. Si esta pantalla se va antes (o el
/// móvil deja la app en segundo plano, que ya guarda por su cuenta), al momento.
mixin GuardaAlCerrar<T extends StatefulWidget> on State<T> {
  Timer? _alCerrar;
  VoidCallback? _loQueGuarda;

  void guardarAlAcabarDeCerrar(VoidCallback guardar) {
    _loQueGuarda = guardar;
    _alCerrar?.cancel();
    if (!mounted) return _guardaYa();
    _alCerrar = Timer(const Duration(milliseconds: 450), _guardaYa);
  }

  void _guardaYa() {
    _alCerrar?.cancel();
    final VoidCallback? g = _loQueGuarda;
    _loQueGuarda = null;
    g?.call();
  }

  @override
  void dispose() {
    _guardaYa();
    super.dispose();
  }
}
