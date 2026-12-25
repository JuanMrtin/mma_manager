/// Buscar pelea: cómo va una pelea online, lo que te llevas y el botón.
library;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/kit.dart';
import '../../widgets/tx.dart';
import '../red.dart';
import 'comun.dart';
import 'pelea.dart';

class PelearOnline extends StatelessWidget {
  const PelearOnline({super.key, required this.servicio, required this.estado, required this.alCambiar});

  final ServicioOnline servicio;
  final EstadoOnline estado;
  final Future<void> Function() alCambiar;

  Future<void> _buscar(BuildContext context) async {
    await Navigator.push<void>(
        context, MaterialPageRoute<void>(builder: (_) => PeleaOnline(servicio: servicio, antes: estado)));
    await alCambiar();
  }

  Widget _linea(IconData icono, String texto) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Icon(icono, size: 20, color: AppColors.gold),
          const SizedBox(width: 10),
          Expanded(child: Tx(texto, style: AppTheme.body(size: 14))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Expanded(
        child: ListView(
          padding: const EdgeInsets.all(AppSpace.lg),
          children: [
            PanelCard(etiqueta: 'La pelea', children: [
              _linea(Icons.timer, 'Tres asaltos de un minuto.'),
              _linea(Icons.psychology, 'Antes de cada asalto eliges táctica y esquina en 15 segundos.'),
              _linea(Icons.wifi_off, 'Si te vas a mitad, la máquina sigue por ti y el resultado cuenta.'),
            ]),
            PanelCard(etiqueta: 'Lo que te llevas', children: [
              _linea(Icons.bolt, 'Puntos de entrenamiento: 60 si ganas, 50 si empatas y 40 si pierdes.'),
              _linea(Icons.trending_up, 'Puntos de división: ganar suma 20 y perder resta 16.'),
              _linea(Icons.hourglass_bottom, 'Desde la novena pelea de la semana, los puntos de entrenamiento bajan.'),
            ]),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.lg, 8, AppSpace.lg, AppSpace.md),
        child: CtaButton(
          key: const Key('buscarPelea'),
          label: 'Buscar pelea',
          icon: Icons.sports_mma,
          onPressed: () => _buscar(context),
        ),
      ),
    ]);
  }
}
