// La app Buzón: lo que te cuentan sin parar la partida (lib/buzon.dart). Cada
// correo con quién lo manda, cuándo y su icono; los nuevos, marcados.
import 'package:flutter/material.dart';

import '../buzon.dart';
import '../manager.dart';
import '../sfx_service.dart';
import '../theme/app_theme.dart';
import '../traduccion/traducir.dart';
import '../widgets/kit.dart';
import '../widgets/tx.dart';
import '../widgets/por_partes.dart';

class AppBuzon extends StatefulWidget {
  final Manager manager;
  final VoidCallback alCambiar;
  const AppBuzon({super.key, required this.manager, required this.alCambiar});

  @override
  State<AppBuzon> createState() => _AppBuzonState();
}

class _AppBuzonState extends State<AppBuzon> {
  Manager get m => widget.manager;

  static (IconData, Color) _aspecto(String tipo) => switch (tipo) {
        'prensa' => (Icons.newspaper, const Color(0xFFFF8A4C)),
        'record' => (Icons.emoji_events, AppColors.gold),
        'medios' => (Icons.star, AppColors.gold),
        'deberes' => (Icons.menu_book, AppColors.success),
        'mercado' => (Icons.swap_horiz, AppColors.cornerBlue),
        'expertos' => (Icons.insights, AppColors.violet),
        'logro' => (Icons.flag, AppColors.success),
        'cartas' => (Icons.style, AppColors.gold),
        'gente' => (Icons.groups, AppColors.gold),
        _ => (Icons.notifications, AppColors.silver),
      };

  static const List<String> _meses = [
    'ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
  ];

  void _leer(Correo c) {
    if (c.leido) return;
    Haptics.seleccion();
    setState(() => c.leido = true);
    widget.alCambiar();
  }

  void _leerTodo() {
    Haptics.confirma();
    setState(m.leerElBuzon);
    widget.alCambiar();
  }

  @override
  Widget build(BuildContext context) {
    final List<Correo> correos = m.buzon;
    final int nuevos = m.buzonSinLeer;
    return ListaPorPartes(
      clave: const Key('appBuzon'),
      padding: EdgeInsets.fromLTRB(12, 10, 12, 16 + MediaQuery.paddingOf(context).bottom),
      children: [
        Row(children: [
          Expanded(
            child: Tx(
              nuevos == 0 ? 'Todo leído' : (nuevos == 1 ? '1 sin leer' : '$nuevos sin leer'),
              style: AppTheme.body(size: 12.5, color: nuevos == 0 ? AppColors.muted : AppColors.gold, weight: FontWeight.w700),
            ),
          ),
          if (nuevos > 0)
            GhostButton(
              key: const Key('leerTodoElBuzon'),
              label: 'Leer todo',
              icon: Icons.done_all,
              height: 34,
              color: AppColors.gold,
              onPressed: _leerTodo,
            ),
        ]),
        const SizedBox(height: 8),
        if (correos.isEmpty)
          const EmptyNote(
            icono: Icons.inbox,
            texto: 'Aquí llegan los récords, la prensa que habla de ti, los premios de los medios y los deberes '
                'hechos: lo que no hace falta parar la partida para leer.',
          )
        else
          for (final Correo c in correos) _correo(c),
      ],
    );
  }

  Widget _correo(Correo c) {
    final (IconData icono, Color color) = _aspecto(c.tipo);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: OctaCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        color: c.leido ? AppColors.card : AppColors.cardHigh,
        border: c.leido ? null : color.withValues(alpha: 0.6),
        onTap: () => _leer(c),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              color: color.withValues(alpha: c.leido ? 0.14 : 0.9),
              shape: OctagonBorder(cut: 10, side: BorderSide(color: color.withValues(alpha: 0.7))),
            ),
            child: Icon(icono, size: 18, color: c.leido ? color : AppColors.bg),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Tx(c.de.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.label(size: 10, color: color)),
                ),
                const SizedBox(width: 8),
                Text('${c.dia} ${traducir(_meses[(c.mes - 1).clamp(0, 11)])} ${c.ano}',
                    maxLines: 1, style: AppTheme.body(size: 10.5, color: AppColors.muted)),
                if (!c.leido) ...[
                  const SizedBox(width: 6),
                  Container(
                    key: const Key('correoNuevo'),
                    width: 8,
                    height: 8,
                    decoration: const ShapeDecoration(color: AppColors.gold, shape: OctagonBorder(cut: 2.5)),
                  ),
                ],
              ]),
              const SizedBox(height: 3),
              Tx(c.texto,
                  style: AppTheme.body(
                      size: 13,
                      height: 1.35,
                      color: AppColors.text,
                      weight: c.leido ? FontWeight.w400 : FontWeight.w600)),
            ]),
          ),
        ]),
      ),
    );
  }
}
