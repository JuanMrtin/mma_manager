/// El online por pestañas, como el juego: Inicio, Peleador, Pelear, Gimnasio y
/// Divisiones.
library;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/kit.dart';
import '../../widgets/tx.dart';
import '../red.dart';
import 'comun.dart';
import 'crear.dart';
import 'divisiones.dart';
import 'gimnasio.dart';
import 'peleador.dart';
import 'pelear.dart';

const List<(IconData, String)> _pestanas = [
  (Icons.home, 'Inicio'),
  (Icons.person, 'Peleador'),
  (Icons.sports_mma, 'Pelear'),
  (Icons.fitness_center, 'Gimnasio'),
  (Icons.leaderboard, 'Divisiones'),
];

class InicioOnline extends StatefulWidget {
  const InicioOnline({super.key, required this.servicio});

  final ServicioOnline servicio;

  @override
  State<InicioOnline> createState() => _InicioOnlineState();
}

class _InicioOnlineState extends State<InicioOnline> {
  EstadoOnline? _e;
  bool _cargando = true;
  Object? _fallo;
  int _pestana = 0;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _fallo = null;
    });
    try {
      _e = await widget.servicio.estado();
      // Sin peleador (recién borrado), se vuelve a la primera pestaña.
      if (_e == null) _pestana = 0;
    } catch (e) {
      _fallo = e;
    }
    if (mounted) setState(() => _cargando = false);
  }

  void _ir(int i) => setState(() => _pestana = i);

  @override
  Widget build(BuildContext context) {
    final EstadoOnline? e = _e;
    if (_cargando && e == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_fallo != null) {
      return MarcoOnline(
        titulo: 'Online',
        abajo: CtaButton(label: 'Reintentar', onPressed: _cargar),
        hijos: [Tx(textoDelError(_fallo!), style: AppTheme.body(size: 15))],
      );
    }
    if (e == null) return CrearOnline(servicio: widget.servicio, alCrear: _cargar);

    final ServicioOnline s = widget.servicio;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Tx(
          _pestana == 0 ? (s.practica ? 'Online · práctica' : 'Online') : _pestanas[_pestana].$2,
          style: AppTheme.display(size: 20),
        ),
      ),
      // Solo se construye la pestaña abierta: la ficha y su dibujo no gastan
      // nada mientras no se miran.
      body: switch (_pestana) {
        0 => _portada(e),
        1 => PeleadorOnline(servicio: s, estado: e, alCambiar: _cargar),
        2 => PelearOnline(servicio: s, estado: e, alCambiar: _cargar),
        3 => GimnasioOnline(servicio: s, estado: e, alCambiar: _cargar),
        _ => DivisionesOnline(servicio: s, estado: e),
      },
      bottomNavigationBar: SafeArea(
        child: SizedBox(
          height: 58,
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (int i = 0; i < _pestanas.length; i++)
              Expanded(
                child: CeldaNav(
                  key: Key('pestana_$i'),
                  icono: _pestanas[i].$1,
                  texto: _pestanas[i].$2,
                  activa: i == _pestana,
                  // Aviso de que hay puntos por gastar.
                  punto: i == 3 && e.huecos > 0 && e.monedas >= e.coste,
                  onTap: () => _ir(i),
                ),
              ),
          ]),
        ),
      ),
    );
  }

  Widget _portada(EstadoOnline e) {
    final int dias = e.acabaEn.inDays;
    return ListView(
      padding: const EdgeInsets.all(AppSpace.lg),
      children: [
        // El nombre lo escribe el jugador: no se traduce.
        Text(e.nombre, style: AppTheme.display(size: 30)),
        Tx(nombreDelEstilo(e.estilo), style: AppTheme.body(size: 14, color: AppColors.muted)),
        const SizedBox(height: 14),
        PanelCard(
          etiqueta: kNombreDeDivision[e.division - 1],
          icono: Icons.military_tech,
          trailing: Tx(dias >= 1 ? 'Quedan $dias días' : 'Último día', style: AppTheme.label(size: 11)),
          children: [
            LinearProgressIndicator(value: e.puntos / 100, minHeight: 10, color: AppColors.gold),
            const SizedBox(height: 6),
            Tx('${e.puntos} de 100 puntos para subir', style: AppTheme.body(size: 13)),
          ],
        ),
        FilaLinea(
          titulo: 'Buscar pelea',
          detalle: '${e.victorias} victorias · ${e.derrotas} derrotas · ${e.empates} empates',
          icono: Icons.sports_mma,
          onTap: () => _ir(2),
        ),
        FilaLinea(
          titulo: 'Gimnasio',
          detalle: '${e.monedas} puntos de entrenamiento',
          icono: Icons.fitness_center,
          onTap: () => _ir(3),
        ),
      ],
    );
  }
}
