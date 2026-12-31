/// Las pestañas de las apps que juntan varias cosas (Dinero, Mi equipo): todo
/// lo de un mismo asunto en un sitio, a un toque. Recuerda cuál está puesta y
/// solo construye esa.
library;

import 'package:flutter/material.dart';

import '../sfx_service.dart';
import '../theme/app_theme.dart';
import 'anim.dart';
import 'kit.dart';
import 'tx.dart';

/// Una pestaña: su clave, su nombre y su icono.
typedef Pestana = ({String id, String nombre, IconData? icono});

class Pestanas extends StatefulWidget {
  final List<Pestana> pestanas;

  /// La que sale puesta al abrir. Si no está en la lista, la primera.
  final String? inicial;

  /// Lo de la pestaña [id].
  final Widget Function(String id) cuerpo;

  /// Delante de la clave de cada pestaña (`dinero_comprar`).
  final String clave;

  /// Las de arriba, grandes y con icono; las de dentro, en cinta.
  final bool principales;

  const Pestanas({
    super.key,
    required this.pestanas,
    required this.cuerpo,
    required this.clave,
    this.inicial,
    this.principales = true,
  });

  @override
  State<Pestanas> createState() => _PestanasState();
}

class _PestanasState extends State<Pestanas> {
  late String? _puesta = widget.inicial;

  @override
  Widget build(BuildContext context) {
    final List<Pestana> l = widget.pestanas;
    final String id = l.any((p) => p.id == _puesta) ? _puesta! : l.first.id;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (l.length > 1) widget.principales ? _grandes(l, id) : _cintas(l, id),
      Expanded(child: KeyedSubtree(key: ValueKey('${widget.clave}>$id'), child: widget.cuerpo(id))),
    ]);
  }

  void _poner(String id) {
    Haptics.seleccion();
    setState(() => _puesta = id);
  }

  Widget _grandes(List<Pestana> l, String id) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(children: [
          for (final p in l)
            Expanded(
              child: Semantics(
                button: true,
                selected: p.id == id,
                child: Pressable(
                  key: Key('${widget.clave}_${p.id}'),
                  sonido: Sfx.select,
                  scale: 0.96,
                  onTap: () => _poner(p.id),
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      border: Border(
                          bottom: BorderSide(color: p.id == id ? AppTheme.skin.ink : Colors.transparent, width: 3)),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      if (p.icono != null)
                        Icon(p.icono, size: 18, color: p.id == id ? AppTheme.skin.ink : AppColors.muted),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Tx(p.nombre,
                            maxLines: 1,
                            style: AppTheme.body(
                                size: 11.5,
                                color: p.id == id ? AppColors.text : AppColors.muted,
                                weight: p.id == id ? FontWeight.w800 : FontWeight.w600)),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
        ]),
      );

  // En varias líneas si hace falta: ninguna queda escondida a un lado.
  Widget _cintas(List<Pestana> l, String id) => Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 8, 6),
        child: Wrap(
          runSpacing: 6,
          children: [
            for (final p in l)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChipCinta(p.nombre,
                    key: Key('${widget.clave}_${p.id}'), elegida: p.id == id, onTap: () => _poner(p.id)),
              ),
          ],
        ),
      );
}
