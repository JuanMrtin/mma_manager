// La historia del MMA de esta partida: los Eternos y su muro, las épocas de cada
// cinturón, las escuelas, la crónica año a año y dos carreras cara a cara. Todo
// sale del archivo; lo que no pasó, no está. (test/historia_pantalla_test.dart)
import 'package:flutter/material.dart';

import 'eras.dart';
import 'eternos.dart';
import 'historia_de_la_partida.dart';
import 'historicos_screen.dart';
import 'legado.dart';
import 'manager.dart';
import 'que_fue_de.dart';
import 'memoria.dart';
import 'realismo_config.dart';
import 'theme/app_theme.dart';
import 'theme/promo_skin.dart';
import 'traduccion/traducir.dart';
import 'tu_gente.dart';
import 'vitrina_screen.dart';
import 'widgets/imagenes_apps.dart';
import 'widgets/kit.dart';
import 'widgets/por_partes.dart';
import 'widgets/tx.dart';

enum PaginaDeHistoria {
  eternos('Los Eternos'),
  eras('Épocas'),
  escuelas('Escuelas'),
  cronica('Hemeroteca'),
  queFue('Qué fue de…'),
  comparar('Cara a cara');

  const PaginaDeHistoria(this.titulo);
  final String titulo;
}

class HistoriaDelMmaScreen extends StatefulWidget {
  final Manager manager;
  final PaginaDeHistoria pagina;
  const HistoriaDelMmaScreen({super.key, required this.manager, this.pagina = PaginaDeHistoria.eternos});

  @override
  State<HistoriaDelMmaScreen> createState() => _HistoriaDelMmaScreenState();
}

class _HistoriaDelMmaScreenState extends State<HistoriaDelMmaScreen> {
  late PaginaDeHistoria _p = widget.pagina;
  String _muro = kMuroDelMma;
  int? _ano;
  int _a = 0, _b = 0;
  Manager get m => widget.manager;

  @override
  void initState() {
    super.initState();
    if (m.modoDeHistoria != Modo.apagado) m.losEternos;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          child: Column(children: [
            const CabeceraDeHistoria('La historia', 'Lo que pasó, y a quién se recuerda', Escena.historia, 'historia'),
            SizedBox(
              height: 50,
              child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(14, 8, 8, 6), children: [
                for (final p in PaginaDeHistoria.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChipCinta(p.titulo, key: Key('historia_${p.name}'), elegida: _p == p, onTap: () => setState(() => _p = p)),
                  ),
              ]),
            ),
            Expanded(
              child: ListaPorPartes(
                clave: PageStorageKey(_p),
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
                children: switch (_p) {
                  PaginaDeHistoria.eternos => _losEternos(),
                  PaginaDeHistoria.eras => _eras(),
                  PaginaDeHistoria.escuelas => _escuelas(),
                  PaginaDeHistoria.cronica => _cronica(),
                  PaginaDeHistoria.queFue => _queFue(),
                  PaginaDeHistoria.comparar => _comparar(),
                },
              ),
            ),
          ]),
        ),
      );

  Color _colorDe(String org) => org == kMuroDelMma ? AppColors.gold : PromoSkin.of(org).ink;

  Widget _nombre(int id, String debajo, {Widget? fin, double cara = 40, Color color = AppColors.gold}) => Row(children: [
        CaraDePersona(m.nombreDeId(id), tam: cara, color: id == m.tuId ? AppColors.gold : color, peleador: true),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m.nombreDeId(id), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 13.5, color: id == m.tuId ? AppColors.gold : AppColors.text, weight: FontWeight.w700)),
            if (debajo.isNotEmpty) Text(debajo, style: AppTheme.body(size: 12, color: AppColors.muted)),
          ]),
        ),
        ?fin,
      ]);

  // ── Los Eternos ───────────────────────────────────────────────────────────

  List<Widget> _losEternos() {
    final muros = m.eternos.muros.values.toList();
    if (muros.isEmpty) {
      return const [OctaCard(child: EmptyNote(icono: Icons.account_balance, texto: 'Este mundo no guarda muro. Se enciende en la configuración de realismo.'))];
    }
    if (!m.eternos.muros.containsKey(_muro)) _muro = muros.first.org;
    final Muro x = m.eternos.muros[_muro]!;
    final dentro = m.eternos.deMuro(_muro);
    final lista = [for (final c in m.eternos.candidatos) if (c.org == _muro) c]
      ..sort((a, b) => b.ultimoVoto != a.ultimoVoto ? b.ultimoVoto.compareTo(a.ultimoVoto) : a.fin.compareTo(b.fin));
    final Color c = _colorDe(_muro);
    final tuya = m.eternos.candidato(m.tuId, _muro);
    return [
      FilaLinea(
        key: const Key('losMasGrandes'),
        titulo: 'Los más grandes',
        detalle: 'El ranking de siempre y el salón de la fama',
        icono: Icons.emoji_events,
        color: AppColors.gold,
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => HistoricosScreen(manager: m))),
      ),
      SelectorDeOpcion<String>(
        key: const Key('elegirMuro'),
        etiqueta: 'El muro de',
        icono: Icons.account_balance,
        valor: _muro,
        opciones: [for (final e in muros) e.org],
        titulo: m.siglasDeOrg,
        detalle: (o) => _cuantos(m.eternos.deMuro(o).length),
        alElegir: (o) => setState(() => _muro = o),
      ),
      const SizedBox(height: 10),
      PanelCard(etiqueta: 'Lo que miran aquí', icono: Icons.how_to_vote, acento: c, children: [
        for (final r in x.loQueMiran)
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Row(children: [
              Icon(Icons.chevron_right, size: 17, color: c),
              const SizedBox(width: 6),
              Expanded(child: Tx(razonDe(r), style: AppTheme.body(size: 13, color: AppColors.text))),
            ]),
          ),
        const SizedBox(height: 4),
        Tx(
            x.cerrado > 0
                ? 'Cerró en ${x.cerrado}. Los nombres siguen; ya no entra nadie.'
                : 'Se vota en junio. Hacen falta ${x.espera} años sin pelear y $kCorteDeEntrada votos de cada 100. Sitios al año: ${x.plazas}.',
            style: AppTheme.body(size: 12, color: AppColors.muted)),
      ]),
      if (tuya != null)
        PanelCard(etiqueta: 'Tú', icono: Icons.star, acento: AppColors.gold, children: [
          Tx(
              tuya.votos.isEmpty
                  ? 'Estás en la lista. La primera votación, en ${tuya.fin + x.espera < m.year ? m.year : tuya.fin + x.espera}.'
                  : 'La última vez: ${tuya.ultimoVoto} de cada 100. Llevas ${tuya.votos.length}.',
              style: AppTheme.body(size: 13, color: AppColors.text)),
        ]),
      PanelCard(etiqueta: 'El muro', icono: Icons.account_balance, acento: c, extra: dentro.isEmpty ? null : '${dentro.length}', foto: Escena.pabellon, fotoClave: 'muro$_muro', children: [
        if (dentro.isEmpty)
          const EmptyNote(icono: Icons.hourglass_empty, texto: 'Aún no hay ningún nombre. El primero será el de alguien que hoy pelea.')
        else
          // Con décadas de mundo pasan de cien.
          ColumnaPorPartes(key: ValueKey('muro$_muro'), alAbrir: 6, children: [
            for (final (i, e) in dentro.indexed)
              i == 0
                  ? _eterno(e, c)
                  : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [const Divider(height: 20, color: AppColors.border), _eterno(e, c)]),
          ]),
      ]),
      if (lista.isNotEmpty)
        PanelCard(etiqueta: 'Esperando', icono: Icons.hourglass_top, extra: '${lista.length}', children: [
          for (final (i, e) in lista.take(12).indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            _nombre(e.quien, traducir('Lo dejó en ${e.fin}'),
                cara: 34,
                color: AppColors.silver,
                fin: e.votos.isEmpty
                    ? null
                    : Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text('${e.ultimoVoto}', style: AppTheme.stat(size: 17, color: e.ultimoVoto >= 40 ? AppColors.gold : AppColors.silver)),
                        Tx('de cada 100', style: AppTheme.body(size: 10.5, color: AppColors.muted)),
                      ])),
          ],
        ]),
    ];
  }

  String _cuantos(int n) => n == 0 ? 'Nadie todavía' : n == 1 ? 'Un nombre' : '$n nombres';

  Widget _eterno(Eterno e, Color c) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _nombre(e.quien, [traducir('Desde ${e.ano}'), traducir(e.intentos == 1 ? 'a la primera' : 'al intento ${e.intentos}')].join('  ·  '),
            color: c,
            cara: 48,
            fin: Text('${e.porcentaje}', style: AppTheme.stat(size: 20, color: c))),
        const SizedBox(height: 6),
        Text(e.razones.map((r) => traducir(razonDe(r))).join('  ·  '), style: AppTheme.body(size: 12, color: AppColors.silver)),
        if (e.presenta.isNotEmpty && e.presenta != 'Nadie' && e.presenta != 'Un vídeo')
          Tx('Le presentó ${e.presenta}.', style: AppTheme.body(size: 12, color: AppColors.muted)),
      ]);

  // ── Épocas ────────────────────────────────────────────────────────────────

  List<Widget> _eras() {
    final eras = m.erasDelMundo;
    final epocas = [for (final e in m.epocas) if (e.nombres.isNotEmpty) e];
    if (eras.isEmpty && epocas.isEmpty) {
      return const [OctaCard(child: EmptyNote(icono: Icons.timeline, texto: 'Hace falta que pase el tiempo. Una época no se reconoce hasta que se acaba.'))];
    }
    return [
      for (final e in epocas)
        PanelCard(etiqueta: '${e.desde}-${e.hasta}', icono: Icons.timeline, acento: AppColors.gold, children: [
          if (e.comoSeGanaba.isNotEmpty) ...[
            Tx(e.comoSeGanaba, style: AppTheme.display(size: 16)),
            const SizedBox(height: 10),
          ],
          for (final (i, n) in e.nombres.take(4).indexed) ...[
            if (i > 0) const SizedBox(height: 8),
            _nombre(n.$1, '${duracionDe(n.$2)} ${traducir('de campeón')}', cara: 34, color: AppColors.silver),
          ],
          if (e.cayeron.isNotEmpty) ...[
            const SizedBox(height: 10),
            Tx('Cerraron: ${e.cayeron.map(m.siglasDeOrg).toSet().join(', ')}.', style: AppTheme.body(size: 12, color: AppColors.muted)),
          ],
        ]),
      if (eras.isNotEmpty) AppTheme.sectionHeader('De quién fue cada cinturón'),
      for (final e in eras.take(30))
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: ShapeDecoration(color: AppColors.card, shape: CorteBorder(cut: 9, side: const BorderSide(color: AppColors.border))),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 4, height: 36, color: PromoSkin.of(e.org).primary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(m.contarEra(e), style: AppTheme.body(size: 13, color: AppColors.text)),
                const SizedBox(height: 2),
                Text('${e.desde ~/ 12}-${e.hasta == 0 ? traducir('hoy') : e.hasta ~/ 12}${e.defensas > 0 ? '  ·  ${traducir(e.defensas == 1 ? '1 defensa' : '${e.defensas} defensas')}' : ''}',
                    style: AppTheme.body(size: 12, color: AppColors.muted)),
              ]),
            ),
          ]),
        ),
    ];
  }

  // ── Escuelas ──────────────────────────────────────────────────────────────

  List<Widget> _escuelas() {
    final l = [...m.linajes.lazos]..sort((a, b) => b.titulos.length != a.titulos.length ? b.titulos.length.compareTo(a.titulos.length) : b.desde.compareTo(a.desde));
    if (l.isEmpty) {
      return const [OctaCard(child: EmptyNote(icono: Icons.account_tree, texto: 'Cuando alguien gane un cinturón, aquí quedará quién le enseñó.'))];
    }
    final Map<int, List<Lazo>> por = {};
    for (final x in l) {
      (por[x.maestro] ??= []).add(x);
    }
    final maestros = por.keys.toList()
      ..sort((a, b) => a == m.tuId ? -1 : b == m.tuId ? 1 : m.linajes.haciaAbajo(b).length.compareTo(m.linajes.haciaAbajo(a).length));
    final tuyos = m.linajes.haciaArriba(m.tuId);
    return [
      if (tuyos.isNotEmpty)
        PanelCard(etiqueta: 'De dónde vienes', icono: Icons.north, acento: AppColors.gold, children: [
          for (final (i, z) in tuyos.indexed) ...[
            if (i > 0) const Icon(Icons.keyboard_arrow_up, size: 18, color: AppColors.muted),
            _nombre(z.maestro, z.donde, cara: 36),
          ],
        ]),
      for (final id in maestros.take(20))
        PanelCard(etiqueta: 'La escuela de ${m.nombreDeId(id)}', icono: Icons.account_tree, acento: id == m.tuId ? AppColors.gold : null, children: [
          for (final (i, z) in por[id]!.take(8).indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(padding: EdgeInsets.only(top: 12, right: 6), child: Icon(Icons.subdirectory_arrow_right, size: 16, color: AppColors.muted)),
              Expanded(
                child: _nombre(
                    z.alumno,
                    [
                      if (z.donde.isNotEmpty) z.donde,
                      for (final t in z.titulos.take(3)) '${m.siglasDeOrg(t.split('|').first)} ${t.split('|').last}',
                      if (por.containsKey(z.alumno)) traducir('ahora enseña'),
                    ].join('  ·  '),
                    cara: 34,
                    color: AppColors.silver),
              ),
            ]),
          ],
        ]),
    ];
  }

  // ── La hemeroteca ─────────────────────────────────────────────────────────

  List<Widget> _cronica() {
    final Map<int, List<String>> por = {};
    for (final h in m.archivo.hechos) {
      final String s = m.cronicaDe(h);
      if (s.isNotEmpty) (por[h.ano] ??= []).add(s);
    }
    final anos = por.keys.toList()..sort((a, b) => b.compareTo(a));
    final halla = [for (final h in m.laHistoria.hallazgos) if (m.seSabeQuien(h)) h];
    if (anos.isEmpty && halla.isEmpty) {
      return const [OctaCard(child: EmptyNote(icono: Icons.newspaper, texto: 'Las primeras portadas se están escribiendo ahora.'))];
    }
    final int? ano = por.containsKey(_ano) ? _ano : anos.firstOrNull;
    return [
      if (halla.isNotEmpty)
        PanelCard(etiqueta: 'Tirando del hilo', icono: Icons.search, acento: AppColors.gold, foto: Escena.historia, fotoClave: 'hilo', children: [
          for (final (i, h) in halla.take(6).indexed) ...[
            if (i > 0) const Divider(height: 18, color: AppColors.border),
            Tx(m.contarHallazgo(h), style: AppTheme.body(size: 13, color: AppColors.text)),
            Text(fechaDe(h.cuando), style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ],
        ]),
      if (ano != null) ...[
        SizedBox(
          height: 46,
          child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.only(bottom: 10), children: [
            for (final a in anos)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChipCinta('$a', elegida: a == ano, onTap: () => setState(() => _ano = a)),
              ),
          ]),
        ),
        PanelCard(etiqueta: '$ano', icono: Icons.newspaper, extra: '${por[ano]!.length}', children: [
          for (final (i, s) in por[ano]!.take(40).indexed)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(margin: const EdgeInsets.only(top: 6, right: 9), width: 6, height: 6, color: AppColors.gold),
                Expanded(child: Tx(s, style: AppTheme.body(size: 13, color: AppColors.text))),
              ]),
            ),
        ]),
      ],
    ];
  }

  // ── Qué fue de cada uno ───────────────────────────────────────────────────

  List<Widget> _queFue() {
    final l = m.losQuePasaron;
    if (l.isEmpty) {
      return const [OctaCard(child: EmptyNote(icono: Icons.groups, texto: 'Aquí estarán los que se crucen contigo. Dales tiempo.'))];
    }
    final fuera = [for (final q in l) if (!q.pelea) q], dentro = [for (final q in l) if (q.pelea) q];
    Widget grupo(String que, IconData icono, List<QueFue> suyos, {Color? color, Escena? foto}) =>
        PanelCard(etiqueta: que, icono: icono, acento: color, foto: foto, fotoClave: que, extra: '${suyos.length}', children: [
          for (final (i, q) in suyos.indexed) ...[
            if (i > 0) const Divider(height: 20, color: AppColors.border),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              CaraDePersona(m.nombreDeId(q.id), tam: 40, color: color ?? AppColors.silver, peleador: true),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(m.nombreDeId(q.id), style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Tx(q.que, style: AppTheme.body(size: 13, color: AppColors.text)),
                  if (q.contigo.isNotEmpty) Tx(q.contigo, style: AppTheme.body(size: 12, color: AppColors.muted)),
                ]),
              ),
            ]),
          ],
        ]);
    return [
      if (fuera.isNotEmpty) grupo('Los que ya no pelean', Icons.chair_alt, fuera, color: AppColors.gold, foto: Escena.historia),
      if (dentro.isNotEmpty) grupo('Los que siguen', Icons.sports_mma, dentro),
    ];
  }

  // ── Cara a cara ───────────────────────────────────────────────────────────

  List<Widget> _comparar() {
    final Map<int, int> peso = {};
    for (final r in m.reinadosDelMundo) {
      peso[r.quien] = (peso[r.quien] ?? 0) + r.meses(m.mesDeHoy) + r.defensas * 6;
    }
    final l = ([for (final id in peso.keys) if (id != m.tuId && m.nombreDeId(id).isNotEmpty) id]..sort((a, b) => peso[b]!.compareTo(peso[a]!))).take(60).toList();
    if (m.currentFighter.history.isNotEmpty || peso.containsKey(m.tuId)) l.insert(0, m.tuId);
    if (l.length < 2) {
      return const [OctaCard(child: EmptyNote(icono: Icons.compare_arrows, texto: 'Todavía no hay dos carreras que poner una al lado de la otra.'))];
    }
    if (!l.contains(_a)) _a = l[0];
    if (!l.contains(_b) || _b == _a) _b = l.firstWhere((x) => x != _a);
    final Comparacion x = m.comparar(_a, _b);
    Widget elige(String clave, int v, int otro, void Function(int) pon) => SelectorDeOpcion<int>(
          key: Key(clave),
          etiqueta: 'Quién',
          icono: Icons.person,
          valor: v,
          opciones: [for (final id in l) if (id != otro) id],
          titulo: m.nombreDeId,
          alElegir: (id) => setState(() => pon(id)),
        );
    return [
      elige('compararA', _a, _b, (id) => _a = id),
      const SizedBox(height: 8),
      elige('compararB', _b, _a, (id) => _b = id),
      const SizedBox(height: 12),
      PanelCard(etiqueta: 'Lo que está escrito', icono: Icons.compare_arrows, children: [
        Row(children: [
          Expanded(child: Center(child: CaraDePersona(m.nombreDeId(_a), tam: 74, color: AppColors.gold, peleador: true))),
          Expanded(child: Center(child: CaraDePersona(m.nombreDeId(_b), tam: 74, color: AppColors.silver, peleador: true))),
        ]),
        const SizedBox(height: 12),
        for (final (que, a, b) in x.filas)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Row(children: [
              SizedBox(width: 84, child: Text(a, style: AppTheme.stat(size: 16, color: AppColors.gold))),
              Expanded(child: Tx(que, textAlign: TextAlign.center, style: AppTheme.body(size: 12, color: AppColors.muted))),
              SizedBox(width: 84, child: Text(b, textAlign: TextAlign.right, style: AppTheme.stat(size: 16, color: AppColors.silver))),
            ]),
          ),
      ]),
      PanelCard(etiqueta: 'Antes de discutirlo', icono: Icons.forum, children: [
        for (final c in x.contexto)
          Padding(padding: const EdgeInsets.only(bottom: 6), child: Tx(c, style: AppTheme.body(size: 13, color: AppColors.text))),
        const SizedBox(height: 4),
        Tx('Quién fue mejor no lo dice nadie. Para eso están los viajes largos en coche.', style: AppTheme.body(size: 12, color: AppColors.muted)),
      ]),
    ];
  }
}
