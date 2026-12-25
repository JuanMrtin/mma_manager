/// El gimnasio online: hasta 30 peleadores que van a la guerra contra otro
/// gimnasio, a 10, 20 o 30 contra los mismos.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../theme/marca.dart';
import '../../traduccion/traducir.dart';
import '../../widgets/kit.dart';
import '../../widgets/tx.dart';
import '../red.dart';
import '../reglas_online.dart';
import 'comun.dart';
import 'juego.dart';
import 'pelea.dart';
import 'piezas.dart';

const int kPlazasDeGimnasio = 30;

String _queda(Duration d) =>
    d.inHours >= 1 ? 'Quedan ${d.inHours} h ${d.inMinutes % 60} min' : 'Quedan ${d.inMinutes} min';

class ClanOnline extends StatefulWidget {
  const ClanOnline({super.key, required this.servicio, required this.estado, required this.alCambiar});

  final ServicioOnline servicio;
  final EstadoOnline estado;
  final Future<void> Function() alCambiar;

  @override
  State<ClanOnline> createState() => _ClanOnlineState();
}

class _ClanOnlineState extends State<ClanOnline> {
  Gimnasio? _g;
  List<FilaGimnasio> _lista = const [];
  bool _cargando = true, _ocupado = false;
  Object? _fallo;
  Timer? _pulso;
  final TextEditingController _nombre = TextEditingController(), _buscar = TextEditingController();
  int _insignia = 0, _tamano = 10;

  @override
  void initState() {
    super.initState();
    _cargar();
    // Con guerra abierta, el marcador se mueve solo.
    _pulso = Timer.periodic(const Duration(seconds: 8), (_) {
      final Guerra? w = _g?.guerra;
      if (w != null && !w.acabada && (ModalRoute.of(context)?.isCurrent ?? false)) _cargar();
    });
  }

  @override
  void dispose() {
    _pulso?.cancel();
    _nombre.dispose();
    _buscar.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    try {
      final Gimnasio? g = await widget.servicio.gimnasio();
      final List<FilaGimnasio> lista = g == null ? await widget.servicio.buscarGimnasios(_buscar.text) : const [];
      if (!mounted) return;
      _g = g;
      _lista = lista;
      _fallo = null;
    } catch (e) {
      _fallo = e;
    }
    if (mounted) setState(() => _cargando = false);
  }

  Future<void> _hacer(Future<void> Function() accion) async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    try {
      await accion();
    } catch (e) {
      if (mounted) avisarError(context, e);
    }
    await _cargar();
    if (mounted) setState(() => _ocupado = false);
  }

  Future<void> _salir(Gimnasio g) async {
    final bool si = await preguntar(
      context,
      'Dejar el gimnasio',
      g.soyLider
          ? 'Mandará el miembro más antiguo. Si no queda nadie, el gimnasio se cierra.'
          : 'Podrás entrar en otro.',
      si: 'Salir',
      peligro: true,
    );
    if (si) await _hacer(widget.servicio.salirDelGimnasio);
  }

  Future<void> _expulsar(Miembro m) async {
    final bool si = await preguntar(context, 'Expulsar', m.nombre, si: 'Expulsar', peligro: true);
    if (si) await _hacer(() => widget.servicio.expulsar(m.id));
  }

  Future<void> _abrirGuerra() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => GuerraOnline(servicio: widget.servicio, estado: widget.estado),
      ),
    );
    await widget.alCambiar();
    await _cargar();
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) return const Center(child: CircularProgressIndicator());
    final Gimnasio? g = _g;
    return ListView(
      padding: const EdgeInsets.all(AppSpace.lg),
      children: [
        if (_fallo != null) Tx(textoDelError(_fallo!), style: AppTheme.body(size: 14)),
        if (g == null) ..._sinGimnasio() else ..._mio(g),
      ],
    );
  }

  // ── Sin gimnasio ────────────────────────────────────────────────
  List<Widget> _sinGimnasio() => [
    const CabeceraDeZona(linea: 'Guerras de 10, 20 o 30', titulo: 'Gimnasios'),
    PanelCard(
      etiqueta: 'Unirse a uno',
      icono: Icons.group_add,
      children: [
        TextField(
          controller: _buscar,
          maxLength: 20,
          onSubmitted: (_) => _cargar(),
          style: AppTheme.body(size: 15),
          decoration: InputDecoration(
            hintText: traducir('Buscar por nombre'),
            prefixIcon: const Icon(Icons.search),
            counterText: '',
          ),
        ),
        const SizedBox(height: 8),
        if (_lista.isEmpty)
          Tx('No hay gimnasios con sitio. Crea el tuyo.', style: AppTheme.body(size: 13, color: AppColors.muted)),
        for (final FilaGimnasio f in _lista)
          Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.all(8),
            color: AppColors.cardHigh,
            child: Row(
              children: [
                EscudoGimnasio(f.insignia, lado: 40),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(f.nombre, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 16)),
                      Tx(
                        '${f.miembros}/$kPlazasDeGimnasio · ${f.trofeos} trofeos',
                        style: AppTheme.body(size: 12, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 96,
                  child: GhostButton(
                    key: Key('unirse_${f.id}'),
                    label: 'Unirme',
                    height: 38,
                    onPressed: _ocupado ? null : () => _hacer(() => widget.servicio.unirse(f.id)),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
    PanelCard(
      etiqueta: 'Crear el tuyo',
      icono: Icons.add_home_work,
      children: [
        TextField(
          key: const Key('nombreGimnasio'),
          controller: _nombre,
          maxLength: 20,
          onChanged: (_) => setState(() {}),
          style: AppTheme.body(size: 15),
          decoration: InputDecoration(hintText: traducir('Nombre del gimnasio'), counterText: ''),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (int i = 0; i < kInsigniasDeGimnasio; i++)
              GestureDetector(
                onTap: () => setState(() => _insignia = i),
                child: EscudoGimnasio(i, lado: 44, elegido: i == _insignia),
              ),
          ],
        ),
        const SizedBox(height: 10),
        CtaButton(
          key: const Key('crearGimnasio'),
          label: 'Crear gimnasio',
          height: 50,
          onPressed: _nombre.text.trim().length >= 3 && !_ocupado
              ? () => _hacer(() => widget.servicio.crearGimnasio(_nombre.text, _insignia))
              : null,
        ),
      ],
    ),
  ];

  // ── Con gimnasio ────────────────────────────────────────────────
  List<Widget> _mio(Gimnasio g) {
    final List<Miembro> miembros = g.miembros;
    return [
      OctaCard(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            EscudoGimnasio(g.insignia, lado: 64),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(g.nombre.toUpperCase(), style: AppTheme.display(size: 21)),
                  Tx(
                    '${miembros.length}/$kPlazasDeGimnasio peleadores',
                    style: AppTheme.body(size: 12, color: AppColors.muted),
                  ),
                  Tx(
                    '${g.ganadas} guerras ganadas · ${g.perdidas} perdidas',
                    style: AppTheme.body(size: 12, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                const Icon(Icons.emoji_events, color: AppColors.gold),
                Text('${g.trofeos}', style: AppTheme.stat(size: 22, color: AppColors.gold)),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      _guerra(g),
      PanelCard(
        etiqueta: 'Peleadores',
        icono: Icons.groups,
        children: [
          for (final Miembro m in miembros)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  EscudoDivision(m.division, lado: 32),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      m.nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(size: 14, color: m.yo ? AppColors.gold : AppColors.text),
                    ),
                  ),
                  if (m.lider)
                    const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: Icon(Icons.star, size: 17, color: AppColors.gold),
                    ),
                  Text('${m.victorias}-${m.derrotas}', style: AppTheme.label(size: 11)),
                  if (g.soyLider && !m.yo)
                    IconButton(
                      onPressed: _ocupado ? null : () => _expulsar(m),
                      tooltip: traducir('Expulsar'),
                      icon: const Icon(Icons.person_remove, size: 18, color: AppColors.muted),
                    ),
                ],
              ),
            ),
        ],
      ),
      GhostButton(label: 'Dejar el gimnasio', color: AppColors.muted, onPressed: _ocupado ? null : () => _salir(g)),
    ];
  }

  Widget _elegirTamano(Gimnasio g) => g.soyLider || widget.servicio.practica
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final int n in const [10, 20, 30])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChipCinta('$n vs $n', elegida: n == _tamano, onTap: () => setState(() => _tamano = n)),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            CtaButton(
              key: const Key('declararGuerra'),
              label: 'Declarar guerra',
              icon: Icons.local_fire_department,
              height: 52,
              onPressed: _ocupado ? null : () => _hacer(() => widget.servicio.declararGuerra(_tamano)),
            ),
            const SizedBox(height: 6),
            Tx(
              'Los huecos que falten se llenan con sparrings, que pelean solos.',
              textAlign: TextAlign.center,
              style: AppTheme.body(size: 12, color: AppColors.muted),
            ),
          ],
        )
      : Tx('El líder declara las guerras.', style: AppTheme.body(size: 13, color: AppColors.muted));

  Widget _guerra(Gimnasio g) {
    final Guerra? w = g.guerra;
    return PanelCard(
      etiqueta: 'Guerra de gimnasios',
      icono: Icons.local_fire_department,
      children: [
        if (w == null) _elegirTamano(g),
        if (w != null && w.buscando) ...[
          const Center(child: CircularProgressIndicator()),
          const SizedBox(height: 10),
          Tx(
            'Buscando un gimnasio para un ${w.tamano} contra ${w.tamano}…',
            textAlign: TextAlign.center,
            style: AppTheme.body(size: 14),
          ),
          const SizedBox(height: 8),
          if (g.soyLider || widget.servicio.practica)
            GhostButton(label: 'Cancelar', height: 42, onPressed: () => _hacer(widget.servicio.cancelarGuerra)),
        ],
        if (w != null && !w.buscando) ...[
          _Marcador(gimnasio: g, guerra: w),
          const SizedBox(height: 10),
          if (w.enCurso) ...[
            Tx(
              _queda(w.quedan),
              textAlign: TextAlign.center,
              style: AppTheme.body(size: 13, color: AppColors.silver),
            ),
            Tx(
              !w.alineado
                  ? 'No estás en esta guerra. Entrarás en la siguiente.'
                  : w.ataques >= 2
                  ? 'Ya has usado tus dos ataques.'
                  : 'Te quedan ${2 - w.ataques} ataques.',
              textAlign: TextAlign.center,
              style: AppTheme.body(size: 13, color: AppColors.gold),
            ),
            const SizedBox(height: 10),
            CtaButton(key: const Key('verGuerra'), label: 'Entrar en la guerra', height: 52, onPressed: _abrirGuerra),
          ],
          if (w.acabada) ...[
            Center(
              child: TituloMarca(
                w.resultado == 'V' ? 'VICTORIA' : (w.resultado == 'D' ? 'DERROTA' : 'EMPATE'),
                size: 34,
                color: w.resultado == 'V' ? AppColors.gold : (w.resultado == 'D' ? AppColors.danger : AppColors.silver),
              ),
            ),
            const SizedBox(height: 10),
            _elegirTamano(g),
          ],
        ],
      ],
    );
  }
}

/// Los dos gimnasios y sus estrellas.
class _Marcador extends StatelessWidget {
  const _Marcador({required this.gimnasio, required this.guerra});

  final Gimnasio gimnasio;
  final Guerra guerra;

  Widget _lado(String nombre, int insignia, int estrellas, Color color) => Expanded(
    child: Column(
      children: [
        EscudoGimnasio(insignia, lado: 46),
        const SizedBox(height: 4),
        Text(nombre, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 14)),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('$estrellas', style: AppTheme.stat(size: 30, color: color)),
            const Icon(Icons.star, size: 20, color: AppColors.gold),
          ],
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _lado(gimnasio.nombre, gimnasio.insignia, guerra.estrellas, AppTheme.skin.ink),
      Column(
        children: [
          Text('VS', style: AppTheme.display(size: 18, color: AppColors.muted)),
          Text('${guerra.tamano}', style: AppTheme.label(size: 12)),
        ],
      ),
      _lado(guerra.rival, guerra.insigniaRival, guerra.suyas, AppTheme.rival),
    ],
  );
}

/// La guerra por dentro: a quién atacar y cómo va cada uno de los tuyos.
class GuerraOnline extends StatefulWidget {
  const GuerraOnline({super.key, required this.servicio, required this.estado});

  final ServicioOnline servicio;
  final EstadoOnline estado;

  @override
  State<GuerraOnline> createState() => _GuerraOnlineState();
}

class _GuerraOnlineState extends State<GuerraOnline> {
  Gimnasio? _g;
  bool _ocupado = false, _mios = false;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final Gimnasio? g = await widget.servicio.gimnasio();
      if (mounted) setState(() => _g = g);
    } catch (e) {
      if (mounted) avisarError(context, e);
    }
  }

  Future<void> _atacar(Objetivo o) async {
    if (_ocupado) return;
    final bool si = await preguntar(context, 'Atacar', o.nombre, si: 'Atacar');
    if (!si || !mounted) return;
    setState(() => _ocupado = true);
    try {
      final String id = await widget.servicio.atacar(o.pos);
      if (!mounted) return;
      await Navigator.push<void>(
        context,
        MaterialPageRoute<void>(
          builder: (_) => PeleaOnline(servicio: widget.servicio, antes: widget.estado, pelea: id),
        ),
      );
    } catch (e) {
      if (mounted) avisarError(context, e);
    }
    await _cargar();
    if (mounted) setState(() => _ocupado = false);
  }

  static Widget _estrellas(int n, {double lado = 18}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (int i = 0; i < 3; i++)
        Icon(i < n ? Icons.star : Icons.star_border, size: lado, color: i < n ? AppColors.gold : AppColors.faint),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final Guerra? w = _g?.guerra;
    if (w == null || w.buscando) {
      return const MarcoOnline(
        titulo: 'Guerra',
        hijos: [Center(child: CircularProgressIndicator())],
      );
    }
    final bool puedo = w.enCurso && w.alineado && w.ataques < 2 && !_ocupado;
    return MarcoOnline(
      titulo: 'Guerra',
      noche: true,
      hijos: [
        OctaCard(
          padding: const EdgeInsets.all(10),
          child: _Marcador(gimnasio: _g!, guerra: w),
        ),
        const SizedBox(height: 8),
        Tx(
          w.enCurso ? _queda(w.quedan) : 'La guerra ha terminado.',
          textAlign: TextAlign.center,
          style: AppTheme.body(size: 13),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ChipCinta('Rivales', elegida: !_mios, onTap: () => setState(() => _mios = false)),
            const SizedBox(width: 8),
            ChipCinta('Los nuestros', elegida: _mios, onTap: () => setState(() => _mios = true)),
          ],
        ),
        const SizedBox(height: 10),
        if (!_mios)
          Tx(
            'Ganar antes del límite da 3 estrellas; a los puntos, 2; empatar, 1. Cuenta el mejor ataque sobre cada rival.',
            textAlign: TextAlign.center,
            style: AppTheme.body(size: 12, color: AppColors.muted),
          ),
        const SizedBox(height: 8),
        if (!_mios)
          for (final Objetivo o in w.rivales)
            _fila(
              '${o.pos}',
              o.nombre,
              '${traducir('Media')} ${o.media} · ${traducir(_estilo(o.estilo))}',
              _estrellas(o.estrellas),
              o.atacado || o.estrellas == 3 && !puedo ? null : (puedo ? () => _atacar(o) : null),
              boton: o.atacado ? 'Atacado' : 'Atacar',
              llave: Key('atacar_${o.pos}'),
            )
        else
          for (final (i, m) in w.mios.indexed)
            _fila(
              '${i + 1}',
              m.nombre,
              traducir(m.sparring ? 'Sparring · ${m.hechos}/2 ataques' : '${m.hechos}/2 ataques'),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${m.estrellas}', style: AppTheme.stat(size: 18)),
                  const Icon(Icons.star, size: 16, color: AppColors.gold),
                ],
              ),
              null,
            ),
      ],
    );
  }

  static String _estilo(String nombre) =>
      nombreDelEstilo(EstiloOnline.values.firstWhere((e) => e.name == nombre, orElse: () => EstiloOnline.completo));

  Widget _fila(
    String n,
    String nombre,
    String detalle,
    Widget derecha,
    VoidCallback? alAtacar, {
    String? boton,
    Key? llave,
  }) => Container(
    margin: const EdgeInsets.only(bottom: 6),
    padding: const EdgeInsets.fromLTRB(10, 7, 8, 7),
    color: AppColors.card,
    child: Row(
      children: [
        SizedBox(
          width: 26,
          child: Text(n, style: AppTheme.stat(size: 16, color: AppColors.muted)),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(nombre, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 15)),
              Text(detalle, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            ],
          ),
        ),
        derecha,
        if (boton != null) ...[
          const SizedBox(width: 8),
          SizedBox(
            width: 92,
            child: GhostButton(key: llave, label: boton, height: 36, color: AppColors.gold, onPressed: alAtacar),
          ),
        ],
      ],
    ),
  );
}
