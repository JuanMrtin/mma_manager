// El aviso que baja por arriba cuando pasa algo tuyo, como un push de verdad.
// Viene de `phone_push_layer` de Draft to Glory: tócalo y se abre el móvil justo
// ahí, deslízalo hacia arriba y se va. No bloquea nada y se quita solo.
import 'dart:async';

import 'package:flutter/material.dart';

import '../sfx_service.dart';
import '../theme/app_theme.dart';
import 'anim.dart';
import 'tx.dart';

OverlayEntry? _activo;

void mostrarAvisoMovil(
  BuildContext context, {
  required String app,
  required IconData icono,
  required Color color,
  required String texto,
  required VoidCallback alTocar,
}) {
  final OverlayState capa = Overlay.of(context, rootOverlay: true);
  if (_activo?.mounted == true) _activo!.remove();

  late final OverlayEntry entrada;
  void cerrar() {
    if (entrada.mounted) entrada.remove();
    if (identical(_activo, entrada)) _activo = null;
  }

  entrada = OverlayEntry(
    builder: (_) => _Aviso(
      app: app,
      icono: icono,
      color: color,
      texto: texto,
      alCerrar: cerrar,
      alTocar: () {
        cerrar();
        alTocar();
      },
    ),
  );
  _activo = entrada;
  capa.insert(entrada);
  sfx(Sfx.notify);
}

/// Un aviso corto del juego, con el mismo aspecto que los del móvil. Todos los
/// avisos van así: antes unos eran barras grises de abajo y otros, estos.
void avisar(BuildContext context, String texto,
    {String app = 'BeStar MMA', IconData icono = Icons.notifications_active, Color? color, VoidCallback? alTocar}) {
  mostrarAvisoMovil(context,
      app: app, icono: icono, color: color ?? AppTheme.skin.ink, texto: texto, alTocar: alTocar ?? () {});
}

class _Aviso extends StatefulWidget {
  final String app;
  final IconData icono;
  final Color color;
  final String texto;
  final VoidCallback alCerrar;
  final VoidCallback alTocar;

  const _Aviso({
    required this.app,
    required this.icono,
    required this.color,
    required this.texto,
    required this.alCerrar,
    required this.alTocar,
  });

  @override
  State<_Aviso> createState() => _AvisoState();
}

class _AvisoState extends State<_Aviso> {
  static const Duration _visible = Duration(seconds: 4);

  double _bajada = -1;
  Timer? _reloj;

  @override
  void initState() {
    super.initState();
    _reloj = Timer(_visible, widget.alCerrar);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _bajada = 0);
    });
  }

  @override
  void dispose() {
    _reloj?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.paddingOf(context).top + 8,
      left: 10,
      right: 10,
      child: AnimatedSlide(
        offset: Offset(0, _bajada),
        duration: AppMotion.of(context, AppMotion.quick),
        curve: AppMotion.enter,
        child: Dismissible(
          key: const ValueKey('aviso-movil'),
          direction: DismissDirection.up,
          onDismissed: (_) => widget.alCerrar(),
          child: Semantics(
            button: true,
            label: 'Aviso de ${widget.app}: ${widget.texto}',
            child: Material(
              color: AppColors.cardHigh,
              shape: CorteBorder(cut: AppCut.small, side: BorderSide(color: widget.color.withValues(alpha: 0.6))),
              clipBehavior: Clip.antiAlias,
              child: MarcaAlApoyar(forma: const CorteBorder(cut: AppCut.small), child: InkWell(
                onTap: widget.alTocar,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: ShapeDecoration(
                        color: widget.color,
                        shape: const OctagonBorder(cut: 10, side: BorderSide(color: Color(0xFF111113), width: 1.5)),
                      ),
                      child: Icon(widget.icono, size: 19, color: const Color(0xFF111113)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                        Tx(widget.app.toUpperCase(), style: AppTheme.label(size: 9.5, color: widget.color)),
                        const SizedBox(height: 2),
                        Tx(widget.texto,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.body(size: 13, color: AppColors.text)),
                      ]),
                    ),
                  ]),
                ),
              )),
            ),
          ),
        ),
      ),
    );
  }
}
