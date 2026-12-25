/// El online por pestañas, como el juego: Inicio (desde donde se pelea),
/// Peleador, Gimnasio y Divisiones.
library;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../theme/marca.dart';
import '../../widgets/kit.dart';
import '../../widgets/tx.dart';
import '../red.dart';
import 'clan.dart';
import 'comunidad.dart';
import 'comun.dart';
import 'crear.dart';
import 'divisiones.dart';
import 'gimnasio.dart';
import 'juego.dart';
import 'peleador.dart';
import 'pelea.dart';
import 'piezas.dart';

const List<(IconData, String)> _pestanas = [
  (Icons.home, 'Inicio'),
  (Icons.person, 'Peleador'),
  (Icons.fitness_center, 'Entreno'),
  (Icons.groups, 'Gimnasio'),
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

  Future<void> _cobrar(Mision m) async {
    try {
      await widget.servicio.cobrarMision(m.n);
      _e = await widget.servicio.estado();
    } catch (e) {
      if (mounted) avisarError(context, e);
    }
    if (mounted) setState(() {});
  }

  Future<void> _conAmigos(EstadoOnline e) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => RetoOnline(servicio: widget.servicio, estado: e),
      ),
    );
    await _cargar();
  }

  Future<void> _buscar(EstadoOnline e) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => PeleaOnline(servicio: widget.servicio, antes: e),
      ),
    );
    await _cargar();
  }

  Widget _linea(IconData icono, String texto) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Icon(icono, size: 19, color: AppColors.gold),
        const SizedBox(width: 10),
        Expanded(child: Tx(texto, style: AppTheme.body(size: 13))),
      ],
    ),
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
      // La barra de arriba del juego, no la de una app cualquiera.
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            BarraOnline(estado: e, practica: s.practica),
            // Solo se construye la pestaña abierta.
            Expanded(
              child: switch (_pestana) {
                0 => _portada(e),
                1 => PeleadorOnline(servicio: s, estado: e, alCambiar: _cargar),
                2 => GimnasioOnline(servicio: s, estado: e, alCambiar: _cargar),
                3 => ClanOnline(servicio: s, estado: e, alCambiar: _cargar),
                _ => DivisionesOnline(servicio: s, estado: e),
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: SizedBox(
          height: 58,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
            ],
          ),
        ),
      ),
    );
  }

  /// La portada: cómo vas y el botón de pelear, fijo abajo.
  Widget _portada(EstadoOnline e) {
    final int dias = e.acabaEn.inDays;
    final bool arriba = e.division == kNombreDeDivision.length;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpace.lg),
            children: [
              TiraOnline(estado: e),
              const SizedBox(height: 12),
              PanelCard(
                etiqueta: 'Tu división',
                icono: Icons.military_tech,
                children: [
                  Center(child: InsigniaQueEntra(e.division, lado: 132)),
                  const SizedBox(height: 6),
                  Tx(
                    kNombreDeDivision[e.division - 1].toUpperCase(),
                    textAlign: TextAlign.center,
                    style: AppTheme.display(size: 28, color: kColorDeDivision[e.division - 1].$1),
                  ),
                  Tx(
                    dias >= 1 ? 'Quedan $dias días de temporada' : 'Último día de temporada',
                    textAlign: TextAlign.center,
                    style: AppTheme.body(size: 12, color: AppColors.muted),
                  ),
                  if (arriba)
                    Tx(
                      '${e.puntos} puntos en lo más alto',
                      textAlign: TextAlign.center,
                      style: AppTheme.body(size: 14, color: AppColors.silver),
                    ),
                  if (!arriba) ...[
                    const SizedBox(height: 10),
                    Camino(division: e.division, puntos: e.puntos, marca: e.marca),
                  ],
                  if (e.peleaPorElAscenso) ...[
                    const SizedBox(height: 10),
                    const Center(child: CintaMarca('COMBATE DE ASCENSO', size: 15)),
                    const SizedBox(height: 8),
                    Tx(
                      'Tu próxima pelea es por subir. Si ganas, subes; si pierdes, te quedas en ${e.meta! * 7 ~/ 10}.',
                      textAlign: TextAlign.center,
                      style: AppTheme.body(size: 13),
                    ),
                  ],
                ],
              ),
              if (e.enRacha)
                Padding(
                  key: const Key('enRacha'),
                  padding: const EdgeInsets.only(bottom: AppSpace.md),
                  child: Row(
                    children: [
                      const Icon(Icons.local_fire_department, color: AppColors.gold, size: 30),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Tx(
                          'En racha: ${e.racha} seguidas. Cada victoria suma $kPuntosDeRacha puntos más.',
                          style: AppTheme.body(size: 13.5),
                        ),
                      ),
                    ],
                  ),
                ),
              if (e.huecos > 0 && e.monedas >= e.coste)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.md),
                  child: FilaLinea(
                    titulo: 'Tienes una mejora por usar',
                    detalle: 'Ve a Entreno y elige un atributo.',
                    icono: Icons.fitness_center,
                    color: AppColors.gold,
                    onTap: () => _ir(2),
                  ),
                ),
              MisionesPanel(misiones: e.misiones, alCobrar: _cobrar),
              FilaLinea(
                key: const Key('conAmigos'),
                titulo: 'Con amigos',
                detalle: 'Reta con un código o mira una pelea.',
                icono: Icons.people,
                onTap: () => _conAmigos(e),
              ),
              const SizedBox(height: 4),
              HistorialOnline(peleas: e.ultimas),
              SeccionPlegable(
                id: 'online_reglas',
                titulo: 'Cómo funciona',
                icono: Icons.help_outline,
                resumen: 'Asaltos, puntos y temporada',
                children: [
                  _linea(Icons.event_repeat, 'Al acabar la temporada solo se baja desde Mundial hacia arriba.'),
                  _linea(Icons.timer, 'Tres asaltos de un minuto.'),
                  _linea(Icons.psychology, 'Antes de cada asalto eliges táctica y esquina en 15 segundos.'),
                  _linea(Icons.wifi_off, 'Si te vas a mitad, la máquina sigue por ti y el resultado cuenta.'),
                  _linea(Icons.bolt, 'Puntos de entrenamiento: 60 si ganas, 50 si empatas y 40 si pierdes.'),
                  _linea(
                    Icons.trending_up,
                    'Puntos de división: ganar suma 30 (35 antes del límite) y perder resta entre 15 y 24.',
                  ),
                  _linea(
                    Icons.stairs,
                    'Al llegar a la meta peleas por el ascenso: ganas y subes, pierdes y te quedas en el 70 %.',
                  ),
                  _linea(
                    Icons.hourglass_bottom,
                    'Desde la novena pelea de la semana, los puntos de entrenamiento bajan.',
                  ),
                ],
              ),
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
      ],
    );
  }
}
