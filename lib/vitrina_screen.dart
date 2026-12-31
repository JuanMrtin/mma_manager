// La vitrina: los cinturones, trofeos y recuerdos en su pared, la ficha de cada
// uno con sus noches y lo que eres, medido de varias maneras. Lo que se enseña
// sale de lib/historia_de_la_partida.dart. (test/historia_pantalla_test.dart)
import 'package:flutter/material.dart';
import 'portadas.dart';
import 'widgets/portada_ui.dart';

import 'fighter.dart' show metodoEnPalabras;
import 'disciplinas.dart';
import 'historia_de_la_partida.dart';
import 'historia_del_mma_screen.dart';
import 'legado.dart';
import 'pelicula.dart';
import 'manager.dart';
import 'memoria.dart';
import 'theme/app_theme.dart';
import 'theme/promo_skin.dart';
import 'traduccion/traducir.dart';
import 'tu_gente.dart';
import 'vitrina.dart';
import 'widgets/cinturon_ui.dart';
import 'widgets/honores_ui.dart';
import 'widgets/imagenes_apps.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';
import 'realismo_config.dart';
import 'realismo_de_la_partida.dart';
import 'widgets/por_partes.dart';

/// "marzo 2031", en el idioma de la partida.
String fechaDe(int cuando) {
  const meses = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];
  return cuando <= 0 ? '' : '${traducir(meses[cuando % 12])} ${cuando ~/ 12}';
}

/// "3 años y 2 meses".
String duracionDe(int meses) {
  final int a = meses ~/ 12, m = meses % 12;
  String n(int x, String uno, String varios) => '$x ${traducir(x == 1 ? uno : varios)}';
  return a == 0
      ? n(m < 1 ? 1 : m, 'mes', 'meses')
      : m == 0
          ? n(a, 'año', 'años')
          : '${n(a, 'año', 'años')} ${traducir('y')} ${n(m, 'mes', 'meses')}';
}

String nombreDelAmbito(Ambito a) => switch (a) {
      Ambito.mundial => 'Mundial',
      Ambito.internacional => 'Internacional',
      Ambito.regional => 'Regional',
      Ambito.nacional => 'Nacional',
      Ambito.interino => 'Interino',
      Ambito.torneo => 'Torneo',
      Ambito.especial => 'Especial',
    };

/// La barra de arriba de estas pantallas, igual que en las demás del móvil.
class CabeceraDeHistoria extends StatelessWidget {
  final String titulo, subtitulo;
  final Escena foto;

  /// Cuál de esa escena. Un deporte (lib/disciplinas.dart) pone la suya.
  final Object clave;
  const CabeceraDeHistoria(this.titulo, this.subtitulo, this.foto, this.clave, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 4, right: 14),
        child: Row(children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, color: AppColors.text),
            tooltip: traducir('Volver'),
          ),
          Expanded(child: CabeceraConFoto(titulo, subtitulo: subtitulo, foto: foto, clave: clave, baja: true)),
        ]),
      );
}

enum _Pagina { pared, honores, eres, pelicula }

class VitrinaScreen extends StatefulWidget {
  final Manager manager;

  /// De quién es: la tuya, o la de alguien a quien entrenas.
  final int? de;
  const VitrinaScreen({super.key, required this.manager, this.de});

  @override
  State<VitrinaScreen> createState() => _VitrinaScreenState();
}

class _VitrinaScreenState extends State<VitrinaScreen> {
  _Pagina _p = _Pagina.pared;
  TipoDePieza? _tipo;
  String _org = '', _disciplina = '', _peso = '';
  int _ano = 0;
  bool _grande = false, _masFiltros = false;
  late int _de;
  Manager get m => widget.manager;

  @override
  void initState() {
    super.initState();
    m.ponerAlDiaLaVitrina();
    final duenos = _duenos;
    _de = widget.de ?? (duenos.contains(m.tuId) ? m.tuId : duenos.firstOrNull ?? m.tuId);
  }

  /// Tú y, si entrenas, los tuyos que han ganado algo.
  List<int> get _duenos {
    final Set<int> l = {for (final p in m.vitrina.todas) p.de};
    return [if (l.contains(m.tuId)) m.tuId, ...l.where((x) => x != m.tuId)];
  }

  void _ficha(Pieza p) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => FichaDePieza(m, p))).then((_) {
        if (mounted) setState(() {});
      });

  @override
  Widget build(BuildContext context) {
    final duenos = _duenos;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(children: [
          const CabeceraDeHistoria('La vitrina', 'Lo que ya no te quita nadie', Escena.celebra, 'vitrina'),
          SizedBox(
            height: 50,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(14, 8, 8, 6), children: [
              for (final (p, t) in const [(_Pagina.pared, 'La pared'), (_Pagina.honores, 'Honores'), (_Pagina.eres, 'Lo que eres'), (_Pagina.pelicula, 'Tu película')])
                if (p != _Pagina.pelicula || m.activo(Sistema.cronologia))
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChipCinta(t, key: Key('vitrina_${p.name}'), elegida: _p == p, onTap: () => setState(() => _p = p)),
                ),
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChipCinta('La historia del MMA',
                    key: const Key('vitrina_historia'),
                    icono: Icons.menu_book,
                    elegida: false,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => HistoriaDelMmaScreen(manager: m)))),
              ),
            ]),
          ),
          Expanded(
            child: ListaPorPartes(
              clave: PageStorageKey('$_p$_de'),
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
              children: [
                if (_p == _Pagina.pared && duenos.length > 1) _deQuien(duenos),
                if (_p == _Pagina.pared && _de == m.tuId && m.portadas.isNotEmpty) _portadas(),
                ...switch (_p) { _Pagina.pared => _pared(), _Pagina.honores => paginaDeHonores(m), _Pagina.eres => _eres(), _Pagina.pelicula => _pelicula() },
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _deQuien(List<int> l) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: SelectorDeOpcion<int>(
          etiqueta: 'De quién',
          icono: Icons.person,
          valor: _de,
          opciones: l,
          titulo: m.nombreDeId,
          alElegir: (x) => setState(() {
            _de = x;
            _sinFiltros();
          }),
        ),
      );

  /// Las portadas de tus títulos, la última primero.
  Widget _portadas() => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Tx('PORTADAS', style: AppTheme.label(color: AppColors.gold)),
          const SizedBox(height: 6),
          SizedBox(
            height: 150,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: m.portadas.length,
              itemBuilder: (context, i) {
                final Portada p = m.portadas[m.portadas.length - 1 - i];
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: GestureDetector(
                    key: Key('portada_${p.numero}'),
                    onTap: () => Navigator.of(context)
                        .push(MaterialPageRoute<void>(builder: (_) => PortadaScreen(p, quieta: true))),
                    child: PortadaDeRevista(p, ancho: 110),
                  ),
                );
              },
            ),
          ),
        ]),
      );

  // ── Tu película ───────────────────────────────────────────────────────────

  static Escena _fotoDe(DeQueVa x) => switch (x) {
        DeQueVa.empezar => Escena.guardia,
        DeQueVa.quienTeEnsena => Escena.entreno,
        DeQueVa.laPrimeraQueDuele || DeQueVa.loQueSePierde => Escena.suelo,
        DeQueVa.elNombre => Escena.careo,
        DeQueVa.elCinturon => Escena.celebra,
        DeQueVa.losAnosBuenos => Escena.golpe,
        DeQueVa.volver => Escena.pabellon,
        DeQueVa.fuera || DeQueVa.final_ => Escena.historia,
      };

  List<Widget> _pelicula() {
    final l = m.tuPelicula;
    if (l.isEmpty) {
      return const [OctaCard(child: EmptyNote(icono: Icons.movie_creation_outlined, texto: 'Con dos peleas no hay película. Vuelve cuando haya pasado algo.'))];
    }
    String anos(Capitulo c) {
      final int a = c.desde ~/ 12, b = c.hasta ~/ 12;
      return b > a ? '$a-$b' : '$a';
    }

    return [
      Tx(m.tituloDeTuPelicula, textAlign: TextAlign.center, style: AppTheme.display(size: 26, color: AppColors.gold)),
      Tx(m.patrimonio.documentalesHechos > 0 ? 'Así se tituló el documental.' : 'Si alguien la rodara, se titularía así.',
          textAlign: TextAlign.center, style: AppTheme.body(size: 12, color: AppColors.muted)),
      const SizedBox(height: 12),
      for (final c in l)
        PanelCard(etiqueta: c.titulo, icono: Icons.movie_creation_outlined, acento: c.peso >= 8 ? AppColors.gold : null, extra: anos(c), foto: _fotoDe(c.va), fotoClave: '${c.va.name}${m.tuId}', children: [
          for (final (i, x) in c.lineas.indexed)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 5),
              child: Tx(x, style: AppTheme.body(size: 13.5, color: i == 0 ? AppColors.text : AppColors.silver)),
            ),
        ]),
    ];
  }

  // ── La pared ──────────────────────────────────────────────────────────────

  void _sinFiltros() {
    _tipo = null;
    _org = _disciplina = _peso = '';
    _ano = 0;
    _grande = false;
  }

  bool get _filtrando => _tipo != null || _org.isNotEmpty || _disciplina.isNotEmpty || _peso.isNotEmpty || _ano > 0 || _grande;

  /// Por deporte, categoría y año: solo lo que de verdad separa algo.
  List<Widget> _selectores(List<Pieza> todas) {
    final deportes = ['', ...{for (final p in todas) p.disciplina}];
    final pesos = ['', ...{for (final p in todas) if (p.peso.isNotEmpty) p.peso}];
    final Set<int> a = {};
    for (final p in todas) {
      if (p.reinados.isNotEmpty) {
        for (final r in p.reinados) {
          final int hasta = (r.vigente ? m.mesDeHoy : r.hasta) ~/ 12;
          for (int x = r.desde ~/ 12; x <= hasta; x++) {
            a.add(x);
          }
        }
      } else if (p.veces.isNotEmpty) {
        a.addAll([for (final v in p.veces) v.cuando ~/ 12]);
      } else {
        a.add(p.cuando ~/ 12);
      }
    }
    final anos = [0, ...a.toList()..sort((x, y) => y.compareTo(x))];
    Widget uno<T>(String k, String que, IconData icono, T valor, List<T> l, String Function(T) nombre, void Function(T) pon) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: SelectorDeOpcion<T>(key: Key('filtro_$k'), etiqueta: que, icono: icono, valor: valor, opciones: l, titulo: nombre, alElegir: (x) => setState(() => pon(x))),
        );
    return [
      if (deportes.length > 2)
        uno<String>('deporte', 'Deporte', Icons.sports, _disciplina, deportes, (d) => d.isEmpty ? 'Todos' : switch (Deporte.de(d)) { final Deporte x => disciplina(x).nombre, _ => 'MMA' }, (d) => _disciplina = d),
      if (pesos.length > 2) uno<String>('peso', 'Categoría', Icons.monitor_weight, _peso, pesos, (p) => p.isEmpty ? 'Todas' : nombrePeso(p), (p) => _peso = p),
      if (anos.length > 2) uno<int>('ano', 'Año', Icons.calendar_month, _ano, anos, (x) => x == 0 ? 'Todos' : '$x', (x) => _ano = x),
    ];
  }

  List<Widget> _pared() {
    final todas = m.vitrina.enOrden(m.mesDeHoy, de: _de);
    if (todas.isEmpty) {
      return const [
        OctaCard(child: EmptyNote(icono: Icons.shelves, texto: 'La pared está vacía. El primer clavo se pone solo, el día que toque.')),
      ];
    }
    final orgs = {for (final p in todas) if (p.org.isNotEmpty && p.tipo != TipoDePieza.recuerdo) p.org};
    final tipos = {for (final p in todas) p.tipo};
    final l = m.vitrina.enOrden(m.mesDeHoy, de: _de, filtro: FiltroDeVitrina(tipo: _tipo, org: _org, disciplina: _disciplina, peso: _peso, ano: _ano, soloLoGrande: _grande));
    final selectores = _selectores(todas);
    final cinturones = [for (final p in l) if (p.tipo == TipoDePieza.cinturon) p];
    final resto = [for (final p in l) if (p.tipo != TipoDePieza.cinturon) p];
    return [
      if (todas.length > 4)
        SizedBox(
          height: 44,
          child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.only(bottom: 10), children: [
            if (selectores.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChipCinta('Filtrar',
                    key: const Key('vitrina_filtrar'), icono: Icons.tune, elegida: _masFiltros, onTap: () => setState(() => _masFiltros = !_masFiltros)),
              ),
            _filtro('Todo', !_filtrando, _sinFiltros),
            _filtro('Lo grande', _grande, () => _grande = !_grande),
            for (final t in TipoDePieza.values)
              if (tipos.length > 1 && tipos.contains(t))
                _filtro(_nombreDelTipo(t), _tipo == t, () => _tipo = _tipo == t ? null : t),
            if (orgs.length > 1)
              for (final o in orgs) _filtro(m.siglasDeOrg(o), _org == o, () => _org = _org == o ? '' : o),
          ]),
        ),
      if (_masFiltros) ...selectores,
      if (l.isEmpty) const OctaCard(child: EmptyNote(icono: Icons.filter_alt_off, texto: 'Nada con esos filtros a la vez.')),
      for (final (i, p) in cinturones.indexed) _repisaDeCinturon(p, grande: i == 0),
      for (int i = 0; i < resto.length; i += 3) _repisa(resto.sublist(i, i + 3 > resto.length ? resto.length : i + 3)),
      const SizedBox(height: 4),
      Tx(_filtrando ? '${l.length} de ${todas.length} piezas.' : todas.length == 1 ? 'Una pieza en la pared.' : '${todas.length} piezas en la pared.',
          textAlign: TextAlign.center, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
    ];
  }

  Widget _filtro(String t, bool si, VoidCallback que) => Padding(
        padding: const EdgeInsets.only(right: 6),
        child: ChipCinta(t, elegida: si, onTap: () => setState(que)),
      );

  Widget _repisaDeCinturon(Pieza p, {required bool grande}) {
    final PromoSkin piel = PromoSkin.of(p.org);
    final int n = p.reinados.length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        key: Key('pieza-${p.id}'),
        onTap: () => _ficha(p),
        child: Container(
          decoration: ShapeDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [
              Color.alphaBlend(piel.primary.withValues(alpha: 0.2), AppColors.card), AppColors.card, //
            ]),
            shape: CorteBorder(cut: 12, side: BorderSide(color: p.puesto ? AppColors.gold : AppColors.border, width: p.puesto ? 1.4 : 1)),
          ),
          child: Column(children: [
            Padding(
              padding: EdgeInsets.fromLTRB(12, grande ? 16 : 12, 12, 10),
              child: LayoutBuilder(builder: (_, c) => Center(child: PiezaPintada(p, ancho: grande ? c.maxWidth : c.maxWidth * 0.78))),
            ),
            const _Balda(),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tx(p.nombre, style: AppTheme.display(size: 17)),
                    Tx('${_deporteDe(p)}${nombrePeso(p.peso)}  ·  ${duracionDe(p.mesesConEl(m.mesDeHoy))}',
                        style: AppTheme.body(size: 12.5, color: AppColors.silver)),
                    if (!p.enCasa) Tx(dondeEsta(p), style: AppTheme.body(size: 12, color: AppColors.warning)),
                  ]),
                ),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  if (p.puesto)
                    TagChip(p.de == m.tuId ? 'Lo llevas tú' : 'Lo lleva puesto', color: AppColors.gold, relleno: true)
                  else if (n > 1)
                    TagChip('$n reinados', color: AppColors.gold),
                  const SizedBox(height: 4),
                  Tx(p.defensas == 1 ? '1 defensa' : '${p.defensas} defensas', style: AppTheme.body(size: 12, color: AppColors.muted)),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _repisa(List<Pieza> l) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(children: [
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (int i = 0; i < 3; i++)
              Expanded(
                child: i >= l.length
                    ? const SizedBox()
                    : InkWell(
                        key: Key('pieza-${l[i].id}'),
                        onTap: () => _ficha(l[i]),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
                          child: LayoutBuilder(builder: (_, c) => PiezaPintada(l[i], ancho: c.maxWidth)),
                        ),
                      ),
              ),
          ]),
          const _Balda(),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (int i = 0; i < 3; i++)
              Expanded(
                child: i >= l.length
                    ? const SizedBox()
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
                        child: Column(children: [
                          Tx(l[i].nombre,
                              textAlign: TextAlign.center,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.body(size: 11.5, color: AppColors.text, weight: FontWeight.w600)),
                          Text(
                              l[i].veces.length > 1
                                  ? '×${l[i].veces.length}'
                                  : l[i].cuando <= 0
                                      ? ''
                                      : '${l[i].cuando ~/ 12}',
                              style: AppTheme.body(size: 11, color: AppColors.muted)),
                        ]),
                      ),
              ),
          ]),
        ]),
      );

  // ── Lo que eres ───────────────────────────────────────────────────────────

  List<Widget> _eres() {
    final medidas = [for (final x in m.tusMedidas) if (x.que != Dimension.nivel || !m.isRetired || m.entrenando) x];
    final casas = [for (final c in m.tusCasas) if (c.peleas >= 2) c];
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(2, 2, 2, 10),
        child: Tx(
            m.entrenando
                ? 'De ${m.currentFighter.name}. Son cosas distintas: se puede ser bueno y que nadie te conozca.'
                : 'Son cosas distintas: se puede ser bueno y que nadie te conozca, o al revés.',
            style: AppTheme.body(size: 12.5, color: AppColors.muted)),
      ),
      PanelCard(etiqueta: 'Medido de siete maneras', icono: Icons.balance, children: [
        for (final (i, x) in medidas.indexed) ...[
          if (i > 0) const SizedBox(height: 14),
          _medida(x),
        ],
      ]),
      if (casas.isNotEmpty)
        PanelCard(etiqueta: 'Donde has peleado', icono: Icons.stadium, children: [
          for (final (i, c) in casas.take(8).indexed) ...[
            if (i > 0) const Divider(height: 18, color: AppColors.border),
            _casa(c),
          ],
        ]),
    ];
  }

  Widget _medida(Medida x) {
    final Color c = x.valor >= 70 ? AppColors.gold : x.valor >= 40 ? AppColors.text : AppColors.silver;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(child: Tx(x.que.titulo, style: AppTheme.label(color: AppColors.muted))),
        const SizedBox(width: 8),
        Expanded(child: Tx(x.enPalabras, textAlign: TextAlign.right, style: AppTheme.body(size: 13.5, color: c, weight: FontWeight.w700))),
      ]),
      const SizedBox(height: 5),
      Row(children: [
        for (int i = 0; i < 20; i++) ...[
          if (i > 0) const SizedBox(width: 2),
          Expanded(child: Container(height: 6, color: x.valor >= (i + 1) * 5 - 2 ? c : AppColors.border)),
        ],
      ]),
      const SizedBox(height: 5),
      Text(x.porque.map(traducir).join('  ·  '), style: AppTheme.body(size: 11.5, color: AppColors.muted)),
    ]);
  }

  Widget _casa(HistorialEnCasa c) => Row(children: [
        Container(width: 4, height: 38, color: PromoSkin.of(c.org).primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m.siglasDeOrg(c.org), style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w700)),
            Text(
                [
                  '${c.victorias}-${c.peleas - c.victorias}',
                  if (c.desde > 0) c.desde == c.hasta ? '${c.desde}' : '${c.desde}-${c.hasta}',
                  if (c.titulos > 0) traducir(c.titulos == 1 ? '1 cinturón' : '${c.titulos} cinturones'),
                  if (c.defensas > 0) traducir(c.defensas == 1 ? '1 defensa' : '${c.defensas} defensas'),
                ].join('  ·  '),
                style: AppTheme.body(size: 12, color: AppColors.muted)),
          ]),
        ),
        const SizedBox(width: 8),
        TagChip(Medida(Dimension.casa, c.valor, const []).enPalabras, color: c.deLosGrandes ? AppColors.gold : AppColors.silver),
      ]);
}

String _nombreDelTipo(TipoDePieza t) => switch (t) {
      TipoDePieza.cinturon => 'Cinturones',
      TipoDePieza.torneo => 'Torneos',
      TipoDePieza.medalla => 'Medallas',
      TipoDePieza.premio => 'Premios',
      TipoDePieza.placa => 'Placas',
      TipoDePieza.recuerdo => 'Recuerdos',
    };

/// La madera de la repisa.
class _Balda extends StatelessWidget {
  const _Balda();

  @override
  Widget build(BuildContext context) => Container(
        height: 9,
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF8A5A3E), Color(0xFF4A2A1E), Color(0xFF1D100C)]),
        ),
      );
}

/// La ficha de una pieza.
class FichaDePieza extends StatelessWidget {
  final Manager m;
  final Pieza p;
  const FichaDePieza(this.m, this.p, {super.key});

  bool get _tuyo => p.de == m.tuId;

  @override
  Widget build(BuildContext context) {
    final bool cinturon = p.tipo == TipoDePieza.cinturon;
    final PromoSkin piel = p.org.isEmpty ? PromoSkin.brand : PromoSkin.of(p.org);
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(14, 0, 14, 24), children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back, color: AppColors.text),
              tooltip: traducir('Volver'),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(8, 18, 8, 18),
            decoration: ShapeDecoration(
              gradient: RadialGradient(radius: 0.95, colors: [
                Color.alphaBlend(piel.primary.withValues(alpha: 0.4), AppColors.card), AppColors.bg, //
              ]),
              shape: CorteBorder(cut: 14, side: BorderSide(color: piel.ink.withValues(alpha: 0.5))),
            ),
            child: LayoutBuilder(builder: (_, c) => Center(child: PiezaPintada(p, ancho: cinturon ? c.maxWidth : c.maxWidth * 0.52))),
          ),
          const SizedBox(height: 14),
          Tx(p.nombre, textAlign: TextAlign.center, style: AppTheme.display(size: 25)),
          const SizedBox(height: 4),
          Text(
              [
                if (_deporteDe(p) case final String d when d.isNotEmpty) d.split('  ·').first,
                if (p.peso.isNotEmpty) traducir(nombrePeso(p.peso)),
                if (cinturon || p.tipo == TipoDePieza.torneo) traducir(nombreDelAmbito(p.ambito)),
                m.nombreDeId(p.de),
              ].where((x) => x.isNotEmpty).join('  ·  '),
              textAlign: TextAlign.center,
              style: AppTheme.body(size: 13, color: AppColors.silver)),
          if (!p.enCasa) ...[
            const SizedBox(height: 10),
            Center(child: TagChip(dondeEsta(p), color: AppColors.warning, icono: Icons.place)),
            if (p.hasta > 0 || (p.conQuien.isNotEmpty && p.donde != DondeEsta.enElMuseo))
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(p.hasta > 0 ? '${traducir('Vuelve en')} ${fechaDe(p.hasta)}' : traducir(p.conQuien),
                    textAlign: TextAlign.center, style: AppTheme.body(size: 12.5, color: AppColors.muted)),
              ),
          ],
          if (_detalle case final String d when d.isNotEmpty) ...[
            const SizedBox(height: 8),
            Tx(d, textAlign: TextAlign.center, style: AppTheme.body(size: 13, color: AppColors.text)),
          ],
          const SizedBox(height: 16),
          if (cinturon) ...[
            PanelCard(etiqueta: 'En total', icono: Icons.timeline, children: [
              Row(children: [
                Expanded(child: _cifra('Reinados', '${p.reinados.length}')),
                Expanded(child: _cifra('Defensas', '${p.defensas}')),
                Expanded(flex: 2, child: _cifra('Con él puesto', duracionDe(p.mesesConEl(m.mesDeHoy)))),
              ]),
            ]),
            for (final (i, r) in p.reinados.indexed.toList().reversed) _reinado(i, r),
          ] else if (p.veces.isNotEmpty)
            PanelCard(etiqueta: p.veces.length == 1 ? 'Aquella noche' : 'Las noches', icono: Icons.nightlight, children: [
              for (final (i, n) in p.veces.indexed) ...[
                if (i > 0) const Divider(height: 18, color: AppColors.border),
                _noche(n),
              ],
            ])
          else if (p.cuando > 0)
            Text(p.cuando % 12 == 0 ? '${p.cuando ~/ 12}' : fechaDe(p.cuando), textAlign: TextAlign.center, style: AppTheme.stat(size: 18, color: AppColors.gold)),
        ]),
      ),
    );
  }

  String get _detalle {
    if (p.id.startsWith('e|')) {
      final String donde = p.org.isEmpty ? 'MMA' : m.siglasDeOrg(p.org);
      return 'El muro de $donde. Dijeron que sí ${p.detalle} de cada 100.';
    }
    if (p.id.startsWith('x|doble')) return p.detalle.split('|').map((x) => traducir(nombrePeso(x))).join('  ·  ');
    if (p.tipo == TipoDePieza.medalla) return switch (p.detalle) { 'oro' => 'Oro', 'plata' => 'Plata', 'bronce' => 'Bronce', _ => p.detalle };
    return p.detalle;
  }

  Widget _cifra(String que, String n) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Tx(que, style: AppTheme.label(color: AppColors.muted)),
        Text(n, style: AppTheme.stat(size: 18, color: AppColors.gold)),
      ]);

  Widget _reinado(int i, ReinadoTuyo r) {
    final String fin = switch (r.fin) {
      FinDelReinado.sigue => _tuyo ? 'Lo llevas puesto.' : 'Lo lleva puesto.',
      FinDelReinado.perdido => _tuyo ? 'Te lo quitó ${r.aQuien}.' : 'Se lo quitó ${r.aQuien}.',
      FinDelReinado.vacante => _tuyo ? 'Lo dejaste sin que nadie te lo quitara.' : 'Lo dejó sin que nadie se lo quitara.',
      FinDelReinado.alRetirarte => _tuyo ? 'Te fuiste con él puesto.' : 'Se fue con él puesto.',
    };
    final int sin = r.cuantas - r.defensas.length;
    return PanelCard(
      etiqueta: p.reinados.length == 1 ? 'El reinado' : 'Reinado ${i + 1}',
      icono: Icons.workspace_premium,
      acento: AppColors.gold,
      extra: '${r.desde ~/ 12}-${r.vigente ? traducir('hoy') : r.hasta ~/ 12}',
      children: [
        Tx(_tuyo ? 'La noche que lo ganaste' : 'La noche que lo ganó', style: AppTheme.label(color: AppColors.muted)),
        const SizedBox(height: 6),
        if (r.como.hayDatos) _noche(r.como) else Tx('Nadie guardó los detalles.', style: AppTheme.body(size: 12.5, color: AppColors.muted)),
        if (r.cuantas > 0) ...[
          const SizedBox(height: 14),
          Tx(r.cuantas == 1 ? 'Una defensa' : '${r.cuantas} defensas', style: AppTheme.label(color: AppColors.muted)),
          for (final d in r.defensas) Padding(padding: const EdgeInsets.only(top: 8), child: _noche(d)),
          if (sin > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Tx(sin == 1 ? 'De una de ellas no quedó nada escrito.' : 'De $sin de ellas no quedó nada escrito.',
                  style: AppTheme.body(size: 12, color: AppColors.muted)),
            ),
        ],
        const SizedBox(height: 14),
        Row(children: [
          Icon(r.vigente ? Icons.check : Icons.flag, size: 16, color: r.fin == FinDelReinado.perdido ? AppColors.danger : AppColors.gold),
          const SizedBox(width: 8),
          Expanded(child: Tx(fin, style: AppTheme.body(size: 13, color: AppColors.text))),
        ]),
      ],
    );
  }

  Widget _noche(Noche n) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CaraDePersona(n.rival, tam: 40, color: AppColors.silver, peleador: true),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(n.rival, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 13.5, color: AppColors.text, weight: FontWeight.w700)),
            Text(
                [
                  if (n.metodo.isNotEmpty) traducir(metodoEnPalabras(n.metodo)),
                  if (n.asalto > 0) traducir('asalto ${n.asalto}'),
                  if (n.cuando > 0) fechaDe(n.cuando),
                ].join('  ·  '),
                style: AppTheme.body(size: 12, color: AppColors.silver)),
            if (n.evento.isNotEmpty || n.lugar.isNotEmpty)
              Text([n.evento, traducir(n.lugar)].where((x) => x.isNotEmpty).join('  ·  '), style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ]),
        ),
      ]);
}

/// En qué deporte se ganó, si no es en la jaula: «Judo  ·  ».
String _deporteDe(Pieza p) {
  final Deporte? d = Deporte.de(p.disciplina);
  return d == null ? '' : '${traducir(disciplina(d).nombre)}  ·  ';
}
