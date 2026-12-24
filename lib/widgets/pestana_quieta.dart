// Una pestaña de un `IndexedStack` que solo se construye cuando se ve.
//
// Un `IndexedStack` construye todas sus pestañas en cada `setState`, aunque
// solo se vea una: en el gimnasio, cada toque rehacía el inicio, la ficha, el
// gimnasio y el ranking (este, ordenando el mundo entero). Escondida, la
// pestaña devuelve lo último que pintó, el mismo widget, y Flutter no baja por
// ella. Al volver a verse solo se rehace si ha cambiado algo ([version]): solo
// cambiar de pestaña costaba rehacerla entera, un tirón en cada toque. El
// estado de dentro (desplazamiento, plegables) se conserva como antes.
//
// Una que no se ha abierto nunca se construye escondida al rato
// ([calentarTras]), con la pantalla ya quieta: la primera vez que se monta una
// pestaña (texto, radar, listas) es lo caro, y hacerlo al tocarla se notaba
// como un tirón.
import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

class PestanaQuieta extends StatefulWidget {
  final bool visible;
  final WidgetBuilder builder;
  final Duration? calentarTras;

  /// Sube cuando cambia algo de lo que se enseña. Con la misma, se reusa lo hecho.
  final int version;

  const PestanaQuieta(
      {super.key, required this.visible, required this.builder, required this.version, this.calentarTras});

  @override
  State<PestanaQuieta> createState() => _PestanaQuietaState();
}

class _PestanaQuietaState extends State<PestanaQuieta> {
  Widget? _hecha;
  int? _deVersion;
  Timer? _reloj;
  bool _calentar = false;

  @override
  void initState() {
    super.initState();
    final Duration? espera = widget.calentarTras;
    if (!widget.visible && espera != null) {
      _reloj = Timer(espera, _calienta);
      _mira = true;
      GestureBinding.instance.pointerRouter.addGlobalRoute(_alTocar);
    }
  }

  /// El dedo en la pantalla: se mira solo hasta que la pestaña está hecha.
  bool _dedo = false, _mira = false;
  void _alTocar(PointerEvent e) => _dedo = e.down;

  void _dejaDeMirar() {
    _reloj?.cancel();
    if (!_mira) return;
    _mira = false;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_alTocar);
  }

  /// Con algo moviéndose (un dedo deslizando, una transición) se espera: aquí se
  /// construye una pestaña entera y se notaría. Como mucho, unos segundos.
  int _esperas = 0;
  void _calienta() {
    if (!mounted) return;
    if (_hecha != null) return _dejaDeMirar();
    if ((_dedo || SchedulerBinding.instance.transientCallbackCount > 0) && _esperas++ < 20) {
      _reloj = Timer(const Duration(milliseconds: 250), _calienta);
      return;
    }
    _dejaDeMirar();
    setState(() => _calentar = true);
  }

  @override
  void dispose() {
    _dejaDeMirar();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget? hecha = _hecha;
    final bool alDia = hecha != null && _deVersion == widget.version;
    if (alDia || !(widget.visible || (_calentar && hecha == null))) return hecha ?? const SizedBox.shrink();
    _deVersion = widget.version;
    return _hecha = widget.builder(context);
  }
}
