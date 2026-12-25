// El torneo de un día, en pantalla: el cuadro, cada combate tramo a tramo y la
// ceremonia. Aquí solo se pinta y se elige: el combate está en lib/tatami.dart y
// el torneo, en lib/deportes_de_la_partida.dart.
// (test/deportes_pantalla_test.dart)
import 'dart:math';

import 'package:flutter/material.dart';

import 'deportes_de_la_partida.dart';
import 'deportistas.dart';
import 'dibujo_2d/escena.dart' show Combate2D;
import 'disciplinas.dart';
import 'manager.dart';
import 'sfx_service.dart';
import 'tatami.dart';
import 'theme/app_theme.dart';
import 'traduccion/traducir.dart';
import 'voz_de_deporte.dart';
import 'widgets/desplazar.dart';
import 'widgets/glow_bar.dart';
import 'widgets/imagenes_apps.dart';
import 'widgets/kit.dart';
import 'widgets/pospelea_tatami.dart';
import 'widgets/tx.dart';

class TatamiScreen extends StatefulWidget {
  final Manager manager;

  /// Ya jugado (la app se cerró a medias): solo se cuenta cómo acabó.
  final CuadroDeTorneo? jugado;

  /// El primer combate ha empezado: desde aquí no se repite.
  final VoidCallback? alEmpezar;

  /// El torneo está apuntado en la partida.
  final Future<void> Function(CuadroDeTorneo c)? alCerrar;

  const TatamiScreen({super.key, required this.manager, this.jugado, this.alEmpezar, this.alCerrar});

  @override
  State<TatamiScreen> createState() => _TatamiScreenState();
}

class _TatamiScreenState extends State<TatamiScreen> {
  Manager get m => widget.manager;
  late final CuadroDeTorneo _c = widget.jugado ?? m.cuadroDeHoy();
  late final Disciplina _x = disciplina(_c.org.deporte);

  /// Lo que se llamaba la noche, antes de cerrarla.
  late final String _categoria = _x.nombreDeCategoria(_c.cat);
  CombateDeTapiz? _ahora;
  CierreDeDeporte? _cierre;

  /// Las líneas del relato que ya se han visto en el dibujo.
  int _vistas = 0;
  final ScrollController _lista = ScrollController();

  @override
  void initState() {
    super.initState();
    _c;
    _categoria;
    if (widget.jugado != null) _cierre = m.cerrarElTorneo(_c);
  }

  @override
  void dispose() {
    _lista.dispose();
    super.dispose();
  }

  void _salir() {
    if (_c.hechos.isEmpty) widget.alEmpezar?.call();
    sfx(Sfx.bell);
    setState(() {
      _vistas = 0;
      _ahora = m.siguienteCombate(_c)..empezar();
    });
  }

  void _tramo(PlanDeTapiz p) {
    final c = _ahora!;
    final int antes = c.a.puntos, suyos = c.b.puntos;
    setState(() => c.tramo(p, c.planDe(c.b)));
    if (c.acabado) {
      c.ganador == c.a ? Haptics.exito() : Haptics.hito();
    } else if (c.a.puntos > antes) {
      Haptics.confirma();
    } else if (c.b.puntos > suyos) {
      Haptics.hito();
    }
    _alUltimo();
  }

  void _alUltimo() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _lista.hasClients) alFinal(_lista, context);
      });

  void _solo() {
    setState(() => _ahora!.resolver());
    Haptics.confirma();
    _alUltimo();
  }

  Future<void> _seguir() async {
    final c = _ahora!;
    _c.hechos.add(c);
    if (!_c.acabado) {
      setState(() => _ahora = null);
      return;
    }
    final r = m.cerrarElTorneo(_c);
    if (r.bien) sfx(Sfx.success);
    setState(() {
      _ahora = null;
      _cierre = r;
    });
    await widget.alCerrar?.call(_c);
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: _cierre != null || (_c.hechos.isEmpty && _ahora == null),
        child: Scaffold(
          backgroundColor: AppColors.bg,
          body: SafeArea(
            child: _cierre != null
                ? _final(_cierre!)
                : _ahora != null
                    ? _combate(_ahora!)
                    : _entreRondas(),
          ),
        ),
      );

  // ── EL CUADRO ─────────────────────────────────────────────────────────────

  Widget _conBoton(List<Widget> hijos, Widget boton) => Column(children: [
        Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(14, 10, 14, 16), children: hijos)),
        Padding(padding: const EdgeInsets.fromLTRB(14, 6, 14, 12), child: boton),
      ]);

  Widget _cabecera(String debajo) => CabeceraConFoto(_c.nombre, subtitulo: debajo, foto: Escena.golpe, clave: _c.org.deporte, baja: true);

  /// Las rondas, con lo que ya ha pasado.
  Widget _cuadro() => PanelCard(etiqueta: _c.suelta ? 'El combate' : 'Tu lado del cuadro', icono: _c.suelta ? Icons.sports_martial_arts : Icons.account_tree, children: [
        for (int i = 0; i < _c.rivales.length; i++) ...[
          if (i > 0) const Divider(height: 14, color: AppColors.border),
          Row(children: [
            SizedBox(width: 78, child: Tx(_c.ronda(i), style: AppTheme.label(size: 12, color: i == _c.hechos.length ? AppColors.gold : AppColors.muted))),
            Expanded(
              child: i > _c.hechos.length || (i == _c.hechos.length && _c.acabado)
                  ? Tx('Por decidir', style: AppTheme.body(size: 13, color: AppColors.muted))
                  : Text(_c.rivales[i].nombre, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 13.5, weight: FontWeight.w700)),
            ),
            if (i < _c.hechos.length) ...[
              const SizedBox(width: 8),
              Flexible(
                child: Tx(_c.hechos[i].resumen,
                    maxLines: 2, textAlign: TextAlign.end, style: AppTheme.body(size: 12, color: AppColors.silver)),
              ),
              const SizedBox(width: 6),
              Icon(_c.gano(_c.hechos[i]) ? Icons.check : Icons.close, size: 17, color: _c.gano(_c.hechos[i]) ? AppColors.success : AppColors.danger),
            ],
          ]),
        ],
      ]);

  Widget _entreRondas() {
    final int i = _c.hechos.length;
    final Atleta a = _c.rivales[i];
    return _conBoton([
      _cabecera('${_x.nombre}  ·  $_categoria'),
      const SizedBox(height: 10),
      PanelCard(key: const Key('siguienteDelCuadro'), etiqueta: _c.ronda(i), icono: _icono, acento: AppColors.gold, children: [
        Row(children: [
          CaraDePersona(a.nombre, tam: 54, color: AppTheme.rival, peleador: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(a.nombre, style: AppTheme.display(size: 19)),
              Text([traducir(a.pais), if (a.v + a.d > 0) a.record].join('  ·  '), style: AppTheme.body(size: 13, color: AppColors.silver)),
            ]),
          ),
        ]),
        const SizedBox(height: 8),
        Tx(_c.org.porVeladas ? 'Un rival y una noche. Mañana no hay otra ronda.' : i == 0 ? 'Báscula hecha a las siete, sin agua que sacar. Quien pierde se va a casa.' : _suyo('pausa'),
            style: AppTheme.body(size: 13, color: AppColors.silver)),
      ]),
      _cuadro(),
      PanelCard(etiqueta: 'Cómo se gana', icono: Icons.menu_book, children: [Tx(_c.org.reglas, style: AppTheme.body(size: 13, height: 1.35))]),
    ], CtaButton(key: const Key('salirAlTapiz'), label: _suyo('salir'), icon: _icono, onPressed: _salir));
  }

  // ── EL COMBATE ────────────────────────────────────────────────────────────

  Widget _marcador(CombateDeTapiz c) {
    Widget lado(EnElTapiz e, Color color, {bool dcha = false}) => Expanded(
          child: Column(crossAxisAlignment: dcha ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
            Text(e.nombre, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 13, weight: FontWeight.w700)),
            if (c.r.cincoJueces) ...[
              const SizedBox(height: 4),
              Tx('Golpes limpios: ${e.puntos}', style: AppTheme.body(size: 13, weight: FontWeight.w700, color: color)),
              const SizedBox(height: 4),
            ] else if (!c.r.jueces)
              Text('${e.puntos}', style: AppTheme.stat(size: 44, color: color)),
            GlowBar(value: e.gas / 100, color: e.gas > 55 ? AppColors.success : e.gas > 32 ? AppColors.warning : AppColors.danger, height: 6),
            const SizedBox(height: 4),
            Tx(e.gas > 75 ? 'Fresco' : e.gas > 55 ? 'Bien' : e.gas > 32 ? 'Respira fuerte' : 'Sin aire', style: AppTheme.body(size: 12, color: AppColors.muted)),
            if (e.faltas > 0) Tx('${e.faltas} ${traducir(_suyo(e.faltas == 1 ? 'f1' : 'f2'))}', style: AppTheme.body(size: 12, color: AppColors.warning)),
          ]),
        );
    final int queda = c.r.segundos - c.reloj;
    return OctaCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          lado(c.a, AppTheme.skin.ink),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(children: [
              Tx(c.oro ? c.nombreDelOro : c.r.periodos > 1 ? 'Asalto ${c.periodo} de ${c.r.periodos}' : 'Tiempo', style: AppTheme.label(size: 11, color: AppColors.muted)),
              Text(c.oro ? '--:--' : '${queda ~/ 60}:${(queda % 60).toString().padLeft(2, '0')}', style: AppTheme.stat(size: 22)),
              if (c.r.porPeriodos && !c.r.jueces) Text('${c.a.periodos}-${c.b.periodos}', style: AppTheme.stat(size: c.r.cincoJueces ? 28 : 16, color: AppColors.gold)),
              if (c.r.cincoJueces) Tx('Jueces', style: AppTheme.label(size: 10, color: AppColors.muted)),
            ]),
          ),
          lado(c.b, AppTheme.rival, dcha: true),
        ]),
        // De pie o en el suelo, solo donde se pelea en los dos sitios.
        if (c.acabado || c.haySuelo) ...[
          const SizedBox(height: 8),
          Tx(
              c.acabado
                  ? 'Combate terminado'
                  : c.arriba == null
                      ? 'De pie'
                      : identical(c.arriba, c.a)
                          ? 'En el suelo, encima'
                          : 'En el suelo, debajo',
              style: AppTheme.body(size: 12.5, color: AppColors.silver)),
        ],
      ]),
    );
  }

  /// Lo que dice su deporte de esto (lib/voz_de_deporte.dart).
  String _suyo(String clave, [String si = '']) => VozDeDeporte.fija(_x.deporte, clave) ?? si;

  /// Los que se agarran y los que se pegan.
  late final IconData _icono = _x.tapiz!.haySuelo ? Icons.sports_kabaddi : Icons.sports_martial_arts;

  /// Una línea del relato: cuándo, qué pasó y cómo queda el marcador. El color
  /// de la raya, de quien sale ganando.
  Widget _lance(CombateDeTapiz c, Lance l, {required bool reciente}) {
    final bool gordo = l.tipo == TipoDeLance.marca || l.tipo == TipoDeLance.final_;
    final Color lado = l.lado > 0 ? AppTheme.skin.ink : (l.lado < 0 ? AppTheme.rival : AppColors.muted);
    final Color color = l.tipo == TipoDeLance.falta ? AppColors.warning : (l.tipo == TipoDeLance.reloj ? AppColors.gold : lado);
    final int queda = l.oro ? l.segundo : c.r.segundos - l.segundo;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 38,
          child: Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Text('${l.oro ? '+' : ''}${queda ~/ 60}:${(queda % 60).toString().padLeft(2, '0')}', style: AppTheme.stat(size: 13, color: AppColors.muted)),
          ),
        ),
        Icon(
            switch (l.tipo) {
              TipoDeLance.marca => Icons.add_circle,
              TipoDeLance.final_ => Icons.emoji_events,
              TipoDeLance.falta => Icons.gavel,
              TipoDeLance.reloj => Icons.timer,
              TipoDeLance.tanteo => _icono,
              TipoDeLance.ambiente => Icons.record_voice_over,
            },
            size: 16,
            color: color.withValues(alpha: reciente ? 1 : 0.6)),
        const SizedBox(width: 8),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(l.texto,
                style: AppTheme.body(
                    size: gordo ? 14.5 : 13.5,
                    weight: gordo ? FontWeight.w700 : FontWeight.w400,
                    color: reciente ? AppColors.text : AppColors.muted)),
            if (l.nota.isNotEmpty) Tx(l.nota, style: AppTheme.stat(size: gordo ? 16 : 14, color: color)),
          ]),
        ),
      ]),
    );
  }

  void _alVer(int n) {
    setState(() => _vistas = n);
    _alUltimo();
  }

  Widget _combate(CombateDeTapiz c) {
    final bool enMarcha = _vistas < c.relato.length;
    final bool delante = identical(c.delante, c.a);
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('${traducir(_c.nombre)}  ·  ${traducir(_c.ronda(_c.hechos.length))}', textAlign: TextAlign.center, style: AppTheme.label(size: 13, color: AppColors.gold)),
          const SizedBox(height: 6),
          _marcador(c),
        ]),
      ),
      // El dibujo cede sitio en las pantallas bajas: los botones, siempre enteros.
      Expanded(
        child: LayoutBuilder(builder: (context, hueco) {
          final double alto = min((MediaQuery.sizeOf(context).height * 0.27).clamp(150.0, 300.0), max(0.0, hueco.maxHeight - 6));
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: SizedBox(
                height: alto,
                child: Combate2D(
                  key: ValueKey(c),
                  deporte: _x.deporte,
                  lances: List.of(c.relato),
                  yo: c.a.nombre,
                  rival: c.b.nombre,
                  alVer: _alVer,
                ),
              ),
            ),
            Expanded(
              child: ListView(
                controller: _lista,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                children: [
                  for (final (i, l) in c.relato.take(_vistas).indexed) _lance(c, l, reciente: i >= _vistas - 3),
                ],
              ),
            ),
          ]);
        }),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
        child: c.acabado && !enMarcha
            ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Tx(identical(c.ganador, c.a) ? 'Ganas tú: ${c.resumen}' : _c.suelta ? 'Gana ${c.b.nombre}: ${c.resumen}' : 'Pasa ${c.b.nombre}: ${c.resumen}',
                    key: const Key('finDelCombate'), textAlign: TextAlign.center, style: AppTheme.display(size: 19, color: identical(c.ganador, c.a) ? AppColors.success : AppColors.danger)),
                const SizedBox(height: 8),
                CtaButton(key: const Key('seguirElTorneo'), label: 'Continuar', siguiente: true, onPressed: _seguir),
              ])
            : c.acabado
            ? Tx('Toca el dibujo para saltarlo', textAlign: TextAlign.center, style: AppTheme.body(size: 12.5, color: AppColors.muted))
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (final p in PlanDeTapiz.values)
                  if (p != PlanDeTapiz.guardar || delante || c.r.jueces)
                    FilaLinea(
                      key: Key('plan_${p.name}'),
                      titulo: p.titulo,
                      detalle: _suyo('plan.${p.name}', p.texto),
                      icono: switch (p) { PlanDeTapiz.atacar => Icons.bolt, PlanDeTapiz.esperar => Icons.visibility, PlanDeTapiz.guardar => Icons.lock },
                      color: AppTheme.skin.ink,
                      onTap: () => _tramo(p),
                    ),
                const SizedBox(height: 4),
                GhostButton(key: const Key('combateSolo'), label: 'Verlo hasta el final', icon: Icons.fast_forward, onPressed: _solo),
              ]),
      ),
    ]);
  }

  // ── CÓMO HA QUEDADO ───────────────────────────────────────────────────────

  Widget _final(CierreDeDeporte r) => _conBoton([
        _cabecera('${_x.nombre}  ·  $_categoria'),
        const SizedBox(height: 14),
        PospeleaDeTatami(
          combates: _c.hechos,
          rondas: [for (int i = 0; i < _c.hechos.length; i++) _c.ronda(i)],
          resumen: [
            if (r.bien)
              Icon(_c.suelta ? Icons.emoji_events : Icons.workspace_premium,
                  size: 70, color: switch (_c.suelta ? 1 : _c.puesto) { 1 => AppColors.gold, 2 => AppColors.silver, _ => const Color(0xFFC98B5A) }),
            Tx(r.titulo, key: const Key('comoQueda'), textAlign: TextAlign.center, style: AppTheme.display(size: 34, color: r.bien ? AppColors.gold : AppColors.text)),
            const SizedBox(height: 6),
            if (widget.jugado != null)
              Tx(_c.suelta ? 'Cerraste la app a mitad del combate: se decidió sin ti.' : 'Cerraste la app con el torneo en marcha: se decidió sin ti.', textAlign: TextAlign.center, style: AppTheme.body(size: 12.5, color: AppColors.warning)),
            OctaCard(child: Tx(r.texto, style: AppTheme.body(size: 14, height: 1.4))),
            const SizedBox(height: 10),
            _cuadro(),
          ],
        ),
      ], CtaButton(key: const Key('salirDelTorneo'), label: 'Continuar', siguiente: true, onPressed: () => Navigator.of(context).pop()));
}
