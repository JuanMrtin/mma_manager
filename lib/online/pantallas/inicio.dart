/// El online por pestañas, como el juego: Inicio (desde donde se pelea),
/// Peleador, Gimnasio y Divisiones.
library;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../theme/marca.dart';
import '../../traduccion/traducir.dart';
import '../../widgets/glow_bar.dart';
import '../../widgets/imagenes_apps.dart';
import '../../widgets/kit.dart';
import '../../widgets/tx.dart';
import '../red.dart';
import '../reglas_online.dart';
import 'comun.dart';
import 'crear.dart';
import 'divisiones.dart';
import 'gimnasio.dart';
import 'peleador.dart';
import 'pelea.dart';
import 'piezas.dart';

const List<(IconData, String)> _pestanas = [
  (Icons.home, 'Inicio'),
  (Icons.person, 'Peleador'),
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

  Future<void> _buscar(EstadoOnline e) async {
    await Navigator.push<void>(
        context, MaterialPageRoute<void>(builder: (_) => PeleaOnline(servicio: widget.servicio, antes: e)));
    await _cargar();
  }

  Widget _linea(IconData icono, String texto) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          Icon(icono, size: 19, color: AppColors.gold),
          const SizedBox(width: 10),
          Expanded(child: Tx(texto, style: AppTheme.body(size: 13))),
        ]),
      );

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
        2 => GimnasioOnline(servicio: s, estado: e, alCambiar: _cargar),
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
                  punto: i == 2 && e.huecos > 0 && e.monedas >= e.coste,
                  onTap: () => _ir(i),
                ),
              ),
          ]),
        ),
      ),
    );
  }

  /// La portada: cómo vas y el botón de pelear, fijo abajo.
  Widget _portada(EstadoOnline e) {
    final int dias = e.acabaEn.inDays;
    final bool arriba = e.division == kNombreDeDivision.length;
    return Column(children: [
      Expanded(
        child: ListView(
          padding: const EdgeInsets.all(AppSpace.lg),
          children: [
            Escenario(foto: Escena.guardia, clave: e.nombre, alto: 184, hijos: [
              Positioned(right: 4, bottom: 0, child: Figura(e.nombre, color: AppTheme.skin.ink, alto: 172)),
              Positioned(
                left: 14,
                right: 140,
                bottom: 14,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  // El nombre lo escribe el jugador: no se traduce.
                  FittedBox(fit: BoxFit.scaleDown, child: Text(e.nombre, style: AppTheme.display(size: 30))),
                  const SizedBox(height: 6),
                  CintaMarca(nombreDelEstilo(e.estilo), size: 13),
                ]),
              ),
            ]),
            const SizedBox(height: 12),
            PanelCard(
              etiqueta: 'Tu división',
              icono: Icons.military_tech,
              trailing: Tx(dias >= 1 ? 'Quedan $dias días' : 'Último día', style: AppTheme.label(size: 11)),
              children: [
                Row(children: [
                  EscudoDivision(e.division, lado: 62),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Tx(kNombreDeDivision[e.division - 1].toUpperCase(), style: AppTheme.display(size: 22)),
                      const SizedBox(height: 6),
                      GlowBar(value: e.meta == null ? 1 : e.puntos / e.meta!, color: kColorDeDivision[e.division - 1].$1, height: 12),
                      const SizedBox(height: 5),
                      Tx(arriba ? '${e.puntos} puntos en lo más alto' : '${e.puntos} de ${e.meta} puntos para subir',
                          style: AppTheme.body(size: 12, color: AppColors.silver)),
                    ]),
                  ),
                ]),
                if (e.peleaPorElAscenso) ...[
                  const SizedBox(height: 10),
                  const Center(child: CintaMarca('COMBATE DE ASCENSO', size: 15)),
                  const SizedBox(height: 8),
                  Tx('Tu próxima pelea es por subir. Si ganas, subes; si pierdes, te quedas en ${e.meta! * 7 ~/ 10}.',
                      textAlign: TextAlign.center, style: AppTheme.body(size: 13)),
                ],
                if (!arriba) ...[
                  const SizedBox(height: 10),
                  Row(children: [
                    EscudoDivision(e.division + 1, lado: 26),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Tx(
                          'Siguiente: ${traducir(kNombreDeDivision[e.division])}, con tope de ${kTopeDeDivision[e.division]}',
                          style: AppTheme.body(size: 12, color: AppColors.muted)),
                    ),
                  ]),
                ],
              ],
            ),
            FilaRecord(victorias: e.victorias, derrotas: e.derrotas, empates: e.empates),
            const SizedBox(height: 12),
            SeccionPlegable(id: 'online_reglas', titulo: 'Cómo funciona', icono: Icons.help_outline,
                resumen: 'Asaltos, puntos y temporada', children: [
              _linea(Icons.event_repeat, 'Al acabar la temporada solo se baja desde Mundial hacia arriba.'),
              _linea(Icons.timer, 'Tres asaltos de un minuto.'),
              _linea(Icons.psychology, 'Antes de cada asalto eliges táctica y esquina en 15 segundos.'),
              _linea(Icons.wifi_off, 'Si te vas a mitad, la máquina sigue por ti y el resultado cuenta.'),
              _linea(Icons.bolt, 'Puntos de entrenamiento: 60 si ganas, 50 si empatas y 40 si pierdes.'),
              _linea(Icons.trending_up, 'Puntos de división: ganar suma 30 (35 antes del límite) y perder resta entre 15 y 30.'),
              _linea(Icons.stairs, 'Al llegar a la meta peleas por el ascenso: ganas y subes, pierdes y te quedas en el 70 %.'),
              _linea(Icons.hourglass_bottom, 'Desde la novena pelea de la semana, los puntos de entrenamiento bajan.'),
            ]),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.lg, 8, AppSpace.lg, AppSpace.md),
        child: CtaButton(
          key: const Key('buscarPelea'),
          label: e.peleaPorElAscenso ? 'Pelear por el ascenso' : 'Buscar pelea',
          icon: Icons.sports_mma,
          onPressed: () => _buscar(e),
        ),
      ),
    ]);
  }
}
