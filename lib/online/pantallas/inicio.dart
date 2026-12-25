/// La portada del online: tu división, la temporada y a dónde ir.
library;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/kit.dart';
import '../../widgets/tx.dart';
import '../red.dart';
import 'clasificacion.dart';
import 'comun.dart';
import 'crear.dart';
import 'gimnasio.dart';
import 'pelea.dart';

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
    } catch (e) {
      _fallo = e;
    }
    if (mounted) setState(() => _cargando = false);
  }

  Future<void> _ir(Widget pantalla) async {
    await Navigator.push<void>(context, MaterialPageRoute<void>(builder: (_) => pantalla));
    if (mounted) await _cargar();
  }

  Future<void> _borrar() async {
    final bool si = await preguntar(context, 'Borrar mi cuenta online',
        'Se borran tu peleador, sus peleas y sus puntos. No se puede deshacer.', si: 'Borrar', peligro: true);
    if (!si) return;
    try {
      await widget.servicio.borrarCuenta();
      await _cargar();
    } catch (e) {
      if (mounted) avisarError(context, e);
    }
  }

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

    final int dias = e.acabaEn.inDays;
    return MarcoOnline(
      titulo: widget.servicio.practica ? 'Online · práctica' : 'Online',
      abajo: CtaButton(
        key: const Key('buscarPelea'),
        label: 'Buscar pelea',
        icon: Icons.sports_mma,
        onPressed: () => _ir(PeleaOnline(servicio: widget.servicio, antes: e)),
      ),
      hijos: [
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
            const SizedBox(height: 6),
            Tx('${e.victorias} victorias · ${e.derrotas} derrotas · ${e.empates} empates',
                style: AppTheme.body(size: 13, color: AppColors.muted)),
          ],
        ),
        FilaLinea(
          key: const Key('irAlGimnasio'),
          titulo: 'Gimnasio',
          detalle: '${e.monedas} puntos de entrenamiento',
          icono: Icons.fitness_center,
          onTap: () => _ir(GimnasioOnline(servicio: widget.servicio, estado: e)),
        ),
        FilaLinea(
          titulo: 'Clasificación',
          icono: Icons.leaderboard,
          onTap: () => _ir(ClasificacionOnline(servicio: widget.servicio, division: e.division)),
        ),
        const SizedBox(height: 30),
        GhostButton(label: 'Borrar mi cuenta online', color: AppColors.muted, onPressed: _borrar),
      ],
    );
  }
}
