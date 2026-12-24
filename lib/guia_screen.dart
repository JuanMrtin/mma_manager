// La guía en pantalla: el índice, un capítulo, un deporte y las páginas de la
// enciclopedia. Lo que cuenta sale de lib/guia.dart. Se abre desde el menú (sin
// partida) y desde el móvil; en la partida enseña primero lo que hoy te toca.
// (test/guia_test.dart)
import 'package:flutter/material.dart';

import 'deportes_screen.dart' show iconoDeDeporte;
import 'disciplinas.dart';
import 'fighter.dart' show kSubSkillNames;
import 'guia.dart';
import 'manager.dart';
import 'theme/app_theme.dart';
import 'traduccion/traducir.dart';
import 'transferencias.dart';
import 'universo.dart';
import 'vitrina_screen.dart' show CabeceraDeHistoria;
import 'vivir_del_deporte.dart';
import 'widgets/imagenes_apps.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';
import 'widgets/por_partes.dart';

/// [rapida], la hoja con lo básico, si la hay donde se abre.
Future<void> abrirLaGuia(BuildContext context, {Manager? manager, String? en}) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => en == null ? GuiaScreen(manager: manager) : paginaDeGuia(en, manager)));

Widget paginaDeGuia(String id, Manager? m) => id.startsWith('d.') ? GuiaDeDeporte(Deporte.values.byName(id.substring(2)), manager: m) : GuiaDeCapitulo(capituloDe(id)!, manager: m);

IconData iconoDeGuia(String id) => id.startsWith('d.')
    ? iconoDeDeporte(Deporte.values.byName(id.substring(2)))
    : switch (id) {
        'creacion' => Icons.person_add, 'atributos' => Icons.bar_chart, 'potencial' => Icons.trending_up, 'entrenamiento' => Icons.fitness_center, 'fatiga' => Icons.battery_3_bar, 'lesiones' => Icons.healing,
        'gimnasios' => Icons.home_work, 'entrenadores' => Icons.sports, 'companeros' => Icons.groups, 'sparring' => Icons.sports_mma, 'peso' => Icons.monitor_weight, 'salud' => Icons.favorite, 'preparacion' => Icons.event_note,
        'estrategia' => Icons.psychology, 'estilos' => Icons.compare_arrows, 'puntuar' => Icons.scoreboard, 'amateur' => Icons.emoji_people, 'debut' => Icons.flag, 'contratos' => Icons.description, 'negociar' => Icons.handshake,
        'representante' => Icons.badge, 'organizaciones' => Icons.stadium, 'ranking' => Icons.leaderboard, 'campeonatos' => Icons.emoji_events, 'pesos' => Icons.scale, 'especiales' => Icons.star, 'relaciones' => Icons.diversity_1,
        'rivalidades' => Icons.whatshot, 'prensa' => Icons.newspaper, 'patrocinios' => Icons.sell, 'economia' => Icons.account_balance_wallet, 'vida' => Icons.alt_route, 'gestion' => Icons.event_available, 'realismo' => Icons.tune,
        'compaginar' => Icons.call_split, 'transiciones' => Icons.swap_horiz, 'permisos' => Icons.approval, 'seleccion' => Icons.outlined_flag, 'juegos' => Icons.military_tech, 'edad' => Icons.hourglass_bottom,
        'premios' => Icons.workspace_premium, 'retirada' => Icons.nights_stay, 'legado' => Icons.history_edu, 'salon' => Icons.account_balance, _ => Icons.work,
      };

Widget _parrafo(String s, {double arriba = 0, Color color = AppColors.silver, FontWeight? peso}) =>
    Padding(padding: EdgeInsets.only(top: arriba), child: Tx(s, style: AppTheme.body(size: 13.5, color: color, height: 1.4, weight: peso ?? FontWeight.w400)));

Widget _punto(String s, {Color color = AppColors.silver}) => Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.only(top: 6, right: 10), child: SizedBox(width: 9, height: 4, child: ColoredBox(color: AppTheme.skin.ink))),
        Expanded(child: _parrafo(s, color: color)),
      ]),
    );

Widget _definicion(String que, String texto) => Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Tx(que, style: AppTheme.body(size: 14, weight: FontWeight.w700)),
        _parrafo(texto, arriba: 1),
      ]),
    );

Widget _pantalla(String titulo, String subtitulo, Escena foto, Object clave, List<Widget> hijos, {Key? key}) => Scaffold(
      key: key,
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(children: [
          CabeceraDeHistoria(titulo, subtitulo, foto, clave),
          Expanded(child: ListaPorPartes(padding: const EdgeInsets.fromLTRB(14, 8, 14, 24), children: hijos)),
        ]),
      ),
    );

enum _Hoja { capitulos, deportes, manual, glosario }

class GuiaScreen extends StatefulWidget {
  final Manager? manager;

  /// La hoja de siempre, con lo básico.
  final WidgetBuilder? rapida;
  const GuiaScreen({super.key, this.manager, this.rapida});

  @override
  State<GuiaScreen> createState() => _GuiaScreenState();
}

class _GuiaScreenState extends State<GuiaScreen> {
  final TextEditingController _busca = TextEditingController();
  _Hoja _hoja = _Hoja.capitulos;
  Manager? get m => widget.manager;

  @override
  void initState() {
    super.initState();
    m?.abrirTuGuia();
  }

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  Future<void> _abre(String id) async {
    await abrirLaGuia(context, manager: m, en: id);
    if (mounted) setState(() {});
  }

  Widget _fila(String id) {
    final bool abierto = m == null || m!.universo.abiertos.contains(id), leido = m?.universo.leidos.contains(id) ?? false;
    final c = id.startsWith('d.') ? null : capituloDe(id);
    return FilaLinea(
      key: Key('guia_$id'),
      titulo: tituloDeGuia(id),
      detalle: c?.que ?? disciplina(Deporte.values.byName(id.substring(2))).reglas,
      icono: iconoDeGuia(id),
      color: abierto ? null : AppColors.faint,
      trailing: leido ? const Icon(Icons.check, size: 18, color: AppColors.muted) : null,
      onTap: () => _abre(id),
    );
  }

  List<Widget> _capitulos() {
    final abiertos = m?.universo.abiertos;
    final luego = [for (final c in kCapitulos) if (abiertos != null && !abiertos.contains(c.id)) c.id];
    final porLeer = m?.guiaPorLeer ?? const <String>{};
    return [
      if (porLeer.isNotEmpty)
        PanelCard(key: const Key('guiaPorLeer'), etiqueta: 'Nuevo para ti', icono: Icons.auto_stories, acento: AppColors.gold, children: [
          for (final id in porLeer.take(4)) _fila(id),
        ]),
      if (widget.rapida != null)
        FilaLinea(
          key: const Key('guiaRapida'),
          titulo: 'Lo básico, en una hoja',
          icono: Icons.bolt,
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (c) => Scaffold(backgroundColor: AppColors.bg, body: SafeArea(child: widget.rapida!(c))))),
        ),
      for (final p in ParteDeGuia.values)
        if ([for (final c in kCapitulos) if (c.parte == p && !luego.contains(c.id)) c.id] case final l when l.isNotEmpty) ...[
          Padding(padding: const EdgeInsets.fromLTRB(2, 14, 0, 8), child: Tx(p.titulo.toUpperCase(), style: AppTheme.label(size: 11.5, color: AppTheme.skin.ink))),
          for (final id in l) _fila(id),
        ],
      if (luego.isNotEmpty) ...[
        const SizedBox(height: 14),
        SeccionPlegable(
          key: const Key('guiaMasAdelante'),
          id: 'guiaMasAdelante',
          titulo: 'Más adelante',
          icono: Icons.schedule,
          resumen: 'Todavía no te hace falta, y también se puede leer.',
          cifra: '${luego.length}',
          children: [for (final id in luego) _fila(id)],
        ),
      ],
    ];
  }

  List<Widget> _deportes() {
    final tuyos = [for (final d in m?.deportesDeTuGuia ?? const <Deporte>[]) d];
    Widget grupo(String titulo, List<Deporte> l) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(padding: const EdgeInsets.fromLTRB(2, 12, 0, 8), child: Tx(titulo.toUpperCase(), style: AppTheme.label(size: 11.5, color: AppTheme.skin.ink))),
          for (final d in l) _fila('d.${d.name}'),
        ]);
    return [
      if (tuyos.isNotEmpty) grupo('Los tuyos', tuyos),
      for (final (titulo, g) in const [('De golpeo', Grupo.golpeo), ('Los más duros', Grupo.duro), ('De federación', Grupo.federado), ('De suelo', Grupo.suelo)])
        if ([for (final d in Deporte.values) if (grupoDe(d) == g && !tuyos.contains(d)) d] case final l when l.isNotEmpty) grupo(titulo, l),
    ];
  }

  Widget _tomo(String id, String titulo, IconData icono, String resumen, List<(String, String)> l) =>
      SeccionPlegable(key: Key('tomo_$id'), id: 'guia_$id', titulo: titulo, icono: icono, resumen: resumen, children: [for (final (q, t) in l) _definicion(q, t)]);

  List<Widget> _manual() => [
        _tomo('atributos', 'Los atributos', Icons.bar_chart, 'Qué es cada número y para qué sirve.', kLosAtributos),
        const SizedBox(height: 8),
        _tomo('contratos', 'Tipos de contrato', Icons.description, 'Lo que ata cada uno.', kLosContratos),
        const SizedBox(height: 8),
        _tomo('torneos', 'Tipos de competición', Icons.account_tree, 'Una noche, un cuadro o una liga.', kLosTorneos),
        const SizedBox(height: 8),
        _tomo('puntos', 'Cómo se puntúa', Icons.scoreboard, 'De los diez puntos al ippon.', kComoSePuntuan),
        const SizedBox(height: 8),
        _tomo('premios', 'Los premios', Icons.workspace_premium, 'Quién los da y qué miran.', kLosPremios),
        const SizedBox(height: 8),
        _tomo('consejos', 'Consejos', Icons.lightbulb, 'Diez cosas que se aprenden tarde.', kLosConsejos),
      ];

  bool _tiene(String s, String q) => _llano(traducir(s)).contains(q);

  List<Widget> _resultados(String q) {
    final caps = [
      for (final c in kCapitulos) if ([c.titulo, c.que, ...c.como, ...c.decides, ...c.trae].any((s) => _tiene(s, q))) c.id,
      for (final d in Deporte.values) if ([disciplina(d).nombre, disciplina(d).reglas, ...kDeCadaDeporte[d]!].any((s) => _tiene(s, q))) 'd.${d.name}',
    ];
    final voces = [for (final (a, b) in [...kElGlosario, ...kLosAtributos, ...kLosContratos, ...kLosTorneos, ...kComoSePuntuan, ...kLosPremios]) if (_tiene(a, q) || _tiene(b, q)) (a, b)];
    return [
      if (caps.isEmpty && voces.isEmpty) _parrafo('No hay nada con ese nombre. Prueba con una palabra más corta.', arriba: 10),
      for (final v in voces.take(8)) _definicion(v.$1, v.$2),
      for (final id in caps.take(14)) _fila(id),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final String q = _llano(_busca.text.trim());
    final leidos = m == null ? 0 : [for (final id in m!.universo.leidos) if (m!.universo.abiertos.contains(id)) id].length;
    return Scaffold(
      key: const Key('laGuia'),
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(children: [
          CabeceraDeHistoria('La guía', m == null ? 'Todo lo que hay en el juego, explicado' : 'Has leído $leidos de ${m!.universo.abiertos.length} capítulos', Escena.entreno, 'guia'),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: TextField(
              key: const Key('buscarEnLaGuia'),
              controller: _busca,
              onChanged: (_) => setState(() {}),
              style: AppTheme.body(size: 14, weight: FontWeight.w600),
              decoration: InputDecoration(
                isDense: true,
                hintText: traducir('Buscar: ippon, permiso, reja'),
                prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.muted),
                suffixIcon: _busca.text.isEmpty
                    ? null
                    : IconButton(tooltip: traducir('Borrar'), icon: const Icon(Icons.close, size: 18, color: AppColors.muted), onPressed: () => setState(_busca.clear)),
              ),
            ),
          ),
          if (q.length < 2)
            SizedBox(
              height: 50,
              child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(14, 8, 8, 6), children: [
                for (final (h, t) in const [(_Hoja.capitulos, 'Capítulos'), (_Hoja.deportes, 'Deportes'), (_Hoja.manual, 'Manual'), (_Hoja.glosario, 'Glosario')])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChipCinta(t, key: Key('hoja_${h.name}'), elegida: _hoja == h, onTap: () => setState(() => _hoja = h)),
                  ),
              ]),
            ),
          Expanded(
            child: ListaPorPartes(
              clave: PageStorageKey('guia$_hoja'),
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
              children: q.length >= 2
                  ? _resultados(q)
                  : switch (_hoja) {
                      _Hoja.capitulos => _capitulos(),
                      _Hoja.deportes => _deportes(),
                      _Hoja.manual => _manual(),
                      _Hoja.glosario => [for (final (a, b) in _enOrden(kElGlosario)) _definicion(a, b)],
                    },
            ),
          ),
        ]),
      ),
    );
  }
}

String _llano(String s) {
  const con = 'áéíóúüñàâãêôõç', sin = 'aeiouunaaaeooc';
  final b = StringBuffer();
  for (final c in s.toLowerCase().split('')) {
    final int i = con.indexOf(c);
    b.write(i < 0 ? c : sin[i]);
  }
  return b.toString();
}

/// Por orden alfabético en el idioma de la partida.
List<(String, String)> _enOrden(List<(String, String)> l) => [...l]..sort((a, b) => _llano(traducir(a.$1)).compareTo(_llano(traducir(b.$1))));

class GuiaDeCapitulo extends StatefulWidget {
  final Capitulo c;
  final Manager? manager;
  const GuiaDeCapitulo(this.c, {super.key, this.manager});

  @override
  State<GuiaDeCapitulo> createState() => _GuiaDeCapituloState();
}

class _GuiaDeCapituloState extends State<GuiaDeCapitulo> {
  int? _dicho;

  @override
  void initState() {
    super.initState();
    widget.manager?.universo.leidos.add(widget.c.id);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final String? tuyo = widget.manager == null ? null : c.tuyo?.call(widget.manager!);
    final p = c.pregunta;
    return _pantalla(c.titulo, c.parte.titulo, _fotoDe(c.parte), 'guia${c.id}', [
      _parrafo(c.que, color: AppColors.text, peso: FontWeight.w600),
      if (tuyo != null) ...[
        const SizedBox(height: 10),
        PanelCard(key: const Key('guiaTuyo'), etiqueta: 'En tu partida', icono: Icons.person, acento: AppColors.gold, children: [_parrafo(tuyo, color: AppColors.text)]),
      ],
      const SizedBox(height: 10),
      PanelCard(etiqueta: 'Cómo funciona', icono: Icons.settings, children: [for (final s in c.como) _punto(s)]),
      PanelCard(etiqueta: 'Lo que decides', icono: Icons.alt_route, children: [for (final s in c.decides) _punto(s)]),
      PanelCard(etiqueta: 'Lo que puede pasar', icono: Icons.bolt, children: [for (final s in c.trae) _punto(s)]),
      if (p != null)
        PanelCard(key: const Key('guiaPregunta'), etiqueta: 'A ver', icono: Icons.help_outline, children: [
          _parrafo(p.que, color: AppColors.text, peso: FontWeight.w600),
          const SizedBox(height: 8),
          for (final (i, o) in p.opciones.indexed)
            FilaLinea(
              key: Key('respuesta_$i'),
              titulo: o,
              color: _dicho == null ? null : i == p.buena ? AppColors.success : i == _dicho ? AppColors.danger : AppColors.faint,
              icono: _dicho == null ? Icons.circle_outlined : i == p.buena ? Icons.check : i == _dicho ? Icons.close : Icons.circle_outlined,
              onTap: _dicho != null ? null : () => setState(() => _dicho = i),
            ),
          if (_dicho != null) _parrafo(p.porque, arriba: 4, color: _dicho == p.buena ? AppColors.success : AppColors.silver),
        ]),
      if (c.donde.isNotEmpty) PanelCard(etiqueta: 'Dónde está', icono: Icons.place, children: [_parrafo(c.donde)]),
      if (c.toca.isNotEmpty)
        PanelCard(etiqueta: 'Va con', icono: Icons.link, children: [
          for (final id in c.toca)
            FilaLinea(key: Key('vaCon_$id'), titulo: tituloDeGuia(id), icono: iconoDeGuia(id), onTap: () => abrirLaGuia(context, manager: widget.manager, en: id)),
        ]),
    ], key: Key('capitulo_${c.id}'));
  }
}

Escena _fotoDe(ParteDeGuia p) => switch (p) {
      ParteDeGuia.empezar || ParteDeGuia.oficios => Escena.guardia,
      ParteDeGuia.entrenar => Escena.entreno,
      ParteDeGuia.pelear => Escena.golpe,
      ParteDeGuia.carrera => Escena.celebra,
      ParteDeGuia.fuera => Escena.careo,
      ParteDeGuia.deportes => Escena.suelo,
      ParteDeGuia.queda => Escena.celebra,
    };

/// De cuántos a cuántos, según lo que haya en juego.
String _asaltosDe(Deporte d, ReglasDeRing r) {
  final l = {for (final o in orgsDe(d)) for (final t in const [false, true]) o.asaltos(titulo: t)}.toList()..sort();
  return l.length < 2 ? '${r.asaltos} de ${r.minutos} minutos' : 'De ${l.first} a ${l.last}, de ${r.minutos} minutos';
}

/// Un deporte: reglas, puntos, pesos, organizaciones y el paso a la jaula.
class GuiaDeDeporte extends StatelessWidget {
  final Deporte d;
  final Manager? manager;
  const GuiaDeDeporte(this.d, {super.key, this.manager});

  @override
  Widget build(BuildContext context) {
    manager?.universo.leidos.add('d.${d.name}');
    final x = disciplina(d);
    final r = x.ring, t = x.tapiz;
    final orgs = [for (final o in kOrgsDeDeporte) if (o.deporte == d) o]..sort((a, b) => a.nivel.index.compareTo(b.nivel.index));
    String lista(List<String> l) => [for (final k in l) traducir(kSubSkillNames[k] ?? k)].join(', ');
    return _pantalla(x.nombre, x.formato == Formato.torneo ? 'Torneos de un día' : 'Una noche, un rival', Escena.golpe, d, [
      _parrafo(x.reglas, color: AppColors.text, peso: FontWeight.w600),
      const SizedBox(height: 10),
      PanelCard(etiqueta: 'Lo que hay que saber', icono: Icons.menu_book, children: [for (final s in kDeCadaDeporte[d]!) _punto(s)]),
      PanelCard(etiqueta: 'El reglamento', icono: Icons.gavel, children: [
        if (r != null) _Dato('Asaltos', _asaltosDe(d, r)) else if (t != null) _Dato('Duración', t.periodos == 1 ? '${_minutos(t.segundos)} minutos' : '${t.periodos} de ${_minutos(t.segundos)} minutos'),
        if ((t?.superioridad ?? 0) > 0) _Dato('Se acaba con', '${t!.superioridad} de ventaja'),
        if ((t?.faltasPorAsalto ?? 0) > 0) _Dato('Asalto perdido', 'A las ${t!.faltasPorAsalto} faltas'),
        if ((t?.faltas ?? 0) > 0) _Dato('Descalificado', 'A las ${t!.faltas} faltas'),
        if (t != null)
          _Dato('Si empatan',
              switch (t.desempate) { Desempate.oro => 'El primero que marque', Desempate.ultimoEnMarcar => 'Quien marcó el último', Desempate.primeroEnMarcar => 'Quien marcó primero', Desempate.arbitro => 'Deciden los árbitros', Desempate.prorroga => 'Prórroga' }),
        _parrafo(x.equipo, arriba: 6),
      ]),
      if (comoSePuntuaEn(d) case final l when l.isNotEmpty)
        PanelCard(key: const Key('puntosDelDeporte'), etiqueta: 'Lo que vale cada cosa', icono: Icons.scoreboard, children: [for (final (q, v) in l) _Dato(q, v)]),
      PanelCard(etiqueta: 'Los pesos', icono: Icons.scale, children: [_parrafo([for (int i = 0; i < x.kilos.length; i++) x.nombreDeCategoria(i)].join('  ·  '))]),
      PanelCard(key: const Key('caminoDelDeporte'), etiqueta: 'El camino, de abajo arriba', icono: Icons.stairs, children: [
        for (final o in orgs) _definicion(o.nombre, queAbre(o.criterio)),
      ]),
      PanelCard(etiqueta: 'La edad', icono: Icons.hourglass_bottom, children: [_parrafo('Se empieza a bajar hacia los ${x.declive}.')]),
      PanelCard(key: const Key('delDeporteALaJaula'), etiqueta: 'De aquí a la jaula', icono: Icons.sports_mma, children: [
        _definicion('Lo que ya traes', lista(loQueSirve(d, kLoQueCuentaEnLaJaula))),
        _definicion('Lo que te falta', lista(loQueFalta(d, kLoQueCuentaEnLaJaula))),
        FilaLinea(titulo: tituloDeGuia('transiciones'), icono: iconoDeGuia('transiciones'), onTap: () => abrirLaGuia(context, manager: manager, en: 'transiciones')),
      ]),
    ], key: Key('deporte_${d.name}'));
  }
}

class _Dato extends StatelessWidget {
  final String que, valor;
  const _Dato(this.que, this.valor);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 7, child: Tx(que, style: AppTheme.body(size: 13.5, color: AppColors.silver))),
          const SizedBox(width: 8),
          Expanded(flex: 5, child: Tx(valor, textAlign: TextAlign.end, style: AppTheme.body(size: 13.5, weight: FontWeight.w700))),
        ]),
      );
}

String _minutos(int s) => s % 60 == 0 ? '${s ~/ 60}' : '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
