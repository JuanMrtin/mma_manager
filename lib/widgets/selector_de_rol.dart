// El selector de rol. Aviso del jugador: "si eres varias cosas a la vez, que
// haya un selector simple y eficaz para pasar de un rol a otro fácilmente".
//
// Es la etiqueta de la izquierda de la barra superior: dice en qué rol estás
// (GIMNASIO, PROMOTORA...) y, si llevas más de uno, al tocarla se abre la lista
// de tus oficios con cómo va cada uno. Un toque y estás en el otro.
import 'package:flutter/material.dart';

import '../despues.dart';
import '../manager.dart';
import '../theme/app_theme.dart';
import 'kit.dart';
import 'tx.dart';

/// Los papeles que puedes llevar a la vez. [resumen] es la vista de todos tus
/// negocios juntos.
enum Rol { peleador, gimnasio, resumen, mesa, promotora, agencia }

String nombreDelRol(Rol r) => switch (r) {
      Rol.peleador => 'Peleador',
      Rol.gimnasio => 'Gimnasio',
      Rol.resumen => 'Resumen',
      Rol.mesa => 'La mesa',
      Rol.promotora => 'Promotora',
      Rol.agencia => 'Agencia',
    };

IconData iconoDelRol(Rol r) => switch (r) {
      Rol.peleador => Icons.sports_mma,
      Rol.gimnasio => Icons.sports,
      Rol.resumen => Icons.dashboard_outlined,
      Rol.mesa => Icons.mic,
      Rol.promotora => Icons.stadium,
      Rol.agencia => Icons.handshake,
    };

/// Tus oficios de ahora, en el orden del selector. [conResumen]: la vista de
/// todos los negocios, solo si llevas más de uno.
List<Rol> rolesDe(Manager m, {bool conResumen = false}) {
  final SegundaVida? v = m.segundaVida;
  final List<Rol> negocios = [
    if (v?.mesa?.activa ?? false) Rol.mesa,
    if (v?.promotora?.activa ?? false) Rol.promotora,
    if (v?.agencia?.activa ?? false) Rol.agencia,
  ];
  return [
    if (m.entrenando) Rol.gimnasio else if (!m.isRetired) Rol.peleador,
    if (conResumen) Rol.resumen,
    ...negocios,
  ];
}

/// Cómo va cada oficio, en una línea.
String estadoDelRol(Manager m, Rol r) {
  final SegundaVida? v = m.segundaVida;
  switch (r) {
    case Rol.peleador:
      return '${m.currentFighter.wins}-${m.currentFighter.losses}-${m.currentFighter.draws}';
    case Rol.gimnasio:
      final int n = 1 + m.companeros.length;
      return '$n ${n == 1 ? 'peleador' : 'peleadores'} · ${m.entrenador?.rango ?? ''}';
    case Rol.resumen:
      return 'Todos tus negocios y pasar el mes';
    case Rol.mesa:
      final mesa = v?.mesa;
      return mesa == null ? '' : '${mesa.cadena} · credibilidad ${mesa.credibilidad}';
    case Rol.promotora:
      final p = v?.promotora;
      return p == null ? '' : '${p.siglas} · caja ${fmtDinero(p.caja)}';
    case Rol.agencia:
      final a = v?.agencia;
      return a == null ? '' : '${a.representados.length} representados';
  }
}

/// La etiqueta del rol en la barra superior. Con un solo rol es solo un
/// rótulo; con más, un botón.
class ChipDeRol extends StatelessWidget {
  final Manager manager;
  final Rol actual;

  /// El texto del rótulo; por defecto, el nombre del rol.
  final String? texto;
  final bool conResumen;
  final ValueChanged<Rol> alElegir;

  const ChipDeRol({
    super.key,
    required this.manager,
    required this.actual,
    required this.alElegir,
    this.texto,
    this.conResumen = false,
  });

  @override
  Widget build(BuildContext context) {
    final skin = AppTheme.skin;
    final List<Rol> roles = rolesDe(manager, conResumen: conResumen);
    final bool varios = roles.length > 1;
    final Widget rotulo = Transform(
      transform: Matrix4.skewX(-0.2),
      alignment: Alignment.center,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        color: skin.primary,
        child: Transform(
          transform: Matrix4.skewX(0.2),
          alignment: Alignment.center,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Tx((texto ?? nombreDelRol(actual)).toUpperCase(),
                style: AppTheme.display(size: 14, color: skin.onPrimary, spacing: 0.8)),
            if (varios) ...[
              const SizedBox(width: 2),
              Icon(Icons.arrow_drop_down, size: 18, color: skin.onPrimary),
            ],
          ]),
        ),
      ),
    );
    if (!varios) return rotulo;
    return Semantics(
      button: true,
      label: 'Cambiar de rol',
      child: InkWell(
        key: const Key('selectorDeRol'),
        onTap: () async {
          final Rol? r = await elegirRol(context, manager, actual, conResumen: conResumen);
          if (r != null && r != actual) alElegir(r);
        },
        child: rotulo,
      ),
    );
  }
}

/// La hoja con tus oficios. Devuelve el elegido.
Future<Rol?> elegirRol(BuildContext context, Manager m, Rol actual, {bool conResumen = false}) =>
    showModalBottomSheet<Rol>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.8),
          child: ListView(
            key: const Key('listaDeRoles'),
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            children: [
            Tx('TUS OFICIOS', style: AppTheme.display(size: 20)),
            const SizedBox(height: 4),
            Tx('Elige dónde quieres estar. Lo demás sigue su curso.',
                style: AppTheme.body(size: 12.5, color: AppColors.muted)),
            const SizedBox(height: 12),
            for (final r in rolesDe(m, conResumen: conResumen))
              FilaLinea(
                key: Key('rol-${r.name}'),
                titulo: r == actual ? '${nombreDelRol(r)} · aquí' : nombreDelRol(r),
                detalle: estadoDelRol(m, r),
                icono: iconoDelRol(r),
                color: r == actual ? AppColors.muted : null,
                onTap: () => Navigator.of(ctx).pop(r),
              ),
            ],
          ),
        ),
      ),
    );
