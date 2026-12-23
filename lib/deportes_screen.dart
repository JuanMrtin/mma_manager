// Los otros deportes, en pantalla: lo que llevas en cada uno, dónde competir y
// qué piden, lo que estás hablando, quién manda y todo lo que has peleado junto.
// Aquí solo se pinta: lo que ocurre está en lib/deportes_de_la_partida.dart.
// (test/deportes_pantalla_test.dart)
//
// Con cifra, lo que tiene cifra: bolsas, récords y requisitos. Cómo se te da o
// si te queda grande se dice con palabras.
import 'package:flutter/material.dart';

import 'carrera_deportes.dart';
import 'deportes_de_la_partida.dart';
import 'deportistas.dart';
import 'disciplinas.dart';
import 'fighter.dart' show FightRecord;
import 'manager.dart';
import 'memoria.dart';
import 'random_events.dart' show enDolares;
import 'realismo_config.dart';
import 'theme/app_theme.dart';
import 'traduccion/traducir.dart';
import 'vitrina_screen.dart' show CabeceraDeHistoria, fechaDe, duracionDe;
import 'widgets/aviso_movil.dart';
import 'widgets/imagenes_apps.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';

enum PaginaDeDeportes {
  tuya('Lo tuyo'),
  donde('Dónde competir'),
  hablando('Conversaciones'),
  mandan('Quién manda'),
  todo('Todo lo peleado');

  const PaginaDeDeportes(this.titulo);
  final String titulo;
}

IconData iconoDeDeporte(Deporte d) => switch (d) {
      Deporte.boxeo || Deporte.sinGuantes => Icons.sports_mma,
      Deporte.kickboxing || Deporte.muayThai || Deporte.sanda || Deporte.karate || Deporte.taekwondo => Icons.sports_martial_arts,
      _ => Icons.sports_kabaddi,
    };

Escena _fotoDe(Deporte d) => disciplina(d).formato == Formato.torneo && d != Deporte.karate && d != Deporte.taekwondo ? Escena.suelo : Escena.golpe;

class DeportesScreen extends StatefulWidget {
  final Manager manager;
  final PaginaDeDeportes? pagina;
  final Deporte? deporte;
  final VoidCallback? alCambiar;
  const DeportesScreen({super.key, required this.manager, this.pagina, this.deporte, this.alCambiar});

  @override
  State<DeportesScreen> createState() => _DeportesScreenState();
}

class _DeportesScreenState extends State<DeportesScreen> {
  Manager get m => widget.manager;
  late PaginaDeDeportes _p;
  late Deporte _d;
  late int _cat;
  String _org = '';

  /// Peleas tú o pelea quien entrenas: sin eso, solo se mira.
  bool get _compite => !m.isRetired || m.entrenando;

  @override
  void initState() {
    super.initState();
    m.abrirLosDeportes();
    _d = widget.deporte ?? m.deportesTocados.firstOrNull?.deporte ?? Deporte.boxeo;
    _p = widget.pagina ??
        (!_compite
            ? PaginaDeDeportes.mandan
            : m.losDeportes.abiertas.any((s) => s.propuesta != null || s.estado == EstadoDeSolicitud.prueba)
                ? PaginaDeDeportes.hablando
                : PaginaDeDeportes.tuya);
    _alDeporte(_d);
  }

  void _alDeporte(Deporte d) {
    _d = d;
    _cat = disciplina(d).categoriaPara(m.currentFighter.weightClass);
    _org = orgsDe(d).last.clave;
  }

  void _haz(String Function() que, IconData icono) {
    late String r;
    setState(() => r = que());
    widget.alCambiar?.call();
    if (r.isNotEmpty) avisar(context, r, app: 'Deportes', icono: icono, color: AppColors.gold);
  }

  Future<void> _seguro(String titulo, String texto, String si, String Function() que, {bool peligro = false}) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Tx(titulo),
        content: SingleChildScrollView(child: Tx(texto)),
        actions: [
          BotonesDeDialogo(
              claveSi: const Key('siDelDeporte'), si: si, peligro: peligro, alSi: () => Navigator.of(ctx).pop(true), no: 'AHORA NO', alNo: () => Navigator.of(ctx).pop(false)),
        ],
      ),
    );
    if (ok == true && mounted) _haz(que, Icons.edit);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          child: Column(children: [
            const CabeceraDeHistoria('Otros deportes', 'Fuera de la jaula también se pelea', Escena.golpe, 'deportes'),
            SizedBox(
              height: 50,
              child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(14, 8, 8, 6), children: [
                for (final p in PaginaDeDeportes.values)
                  if (_compite || p.index >= PaginaDeDeportes.mandan.index)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChipCinta(p.titulo, key: Key('deportes_${p.name}'), elegida: _p == p, onTap: () => setState(() => _p = p)),
                    ),
              ]),
            ),
            Expanded(
              child: ListView(
                key: PageStorageKey('$_p'),
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
                children: switch (_p) {
                  PaginaDeDeportes.tuya => _tuya(),
                  PaginaDeDeportes.donde => _donde(),
                  PaginaDeDeportes.hablando => _hablando(),
                  PaginaDeDeportes.mandan => _mandan(),
                  PaginaDeDeportes.todo => _todo(),
                },
              ),
            ),
          ]),
        ),
      );

  Widget _nota(String s, {double arriba = 6, Color color = AppColors.silver}) => Padding(
        padding: EdgeInsets.only(top: arriba),
        child: Tx(s, style: AppTheme.body(size: 13, color: color, height: 1.35)),
      );

  Widget _dato(String que, String valor, {Color color = AppColors.text}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 5, child: Tx(que, style: AppTheme.body(size: 13, color: AppColors.muted))),
          Expanded(flex: 6, child: Tx(valor, textAlign: TextAlign.end, style: AppTheme.body(size: 13, color: color, weight: FontWeight.w600))),
        ]),
      );

  Widget _eligeDeporte({List<Deporte>? de}) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: SelectorDeOpcion<Deporte>(
          key: const Key('eligeDeporte'),
          etiqueta: 'Deporte',
          icono: iconoDeDeporte(_d),
          valor: _d,
          opciones: de ?? Deporte.values,
          titulo: (d) => disciplina(d).nombre,
          detalle: (d) => m.comoSeTeVe(d),
          alElegir: (d) => setState(() => _alDeporte(d)),
        ),
      );

  // ── LO TUYO ───────────────────────────────────────────────────────────────

  List<Widget> _tuya() {
    final l = m.deportesTocados;
    final sf = m.scheduledFight;
    final OrgDeporte? noche = m.orgDeLaNoche;
    final int coste = m.costeDeLosMaestros();
    final bool puede = m.modoDeDeportes != Modo.apagado;
    return [
      if (sf != null && noche != null)
        PanelCard(etiqueta: 'Lo próximo', icono: Icons.event, acento: AppColors.gold, children: [
          Tx(m.nombreDeLaNoche, style: AppTheme.display(size: 19)),
          _nota(m.esDiaDeTorneo ? m.reglasDeLaNoche : '${m.reglasDeLaNoche}\nContra ${sf.opponent.name}', arriba: 2),
          _nota(m.weeksUntilFight() <= 0 ? 'Es hoy.' : 'Faltan ${m.weeksUntilFight() * 2} días.', arriba: 2, color: AppColors.gold),
        ]),
      if (l.isEmpty)
        const OctaCard(
          child: EmptyNote(icono: Icons.sports_martial_arts, texto: 'Todavía no has salido de la jaula. Elige un deporte y dale una tarde a la semana, o pregunta directamente dónde competir.'),
        ),
      for (final f in l) _ficha(f, puede),
      if (coste > 0) _nota('Entre todos los maestros, ${enDolares(coste)} al mes.', color: AppColors.muted),
      if (puede && l.length < Deporte.values.length)
        PanelCard(etiqueta: 'Empezar con otro', icono: Icons.add, children: [
          _nota('Cada tarde que le das a esto se la quitas a la jaula. Se aprende despacio y casi nada de lo que aprendas te sirve allí.', arriba: 0),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final d in Deporte.values)
              if (!l.any((f) => f.deporte == d))
                ChipCinta(disciplina(d).nombre, key: Key('empezar_${d.name}'), elegida: false, icono: iconoDeDeporte(d), onTap: () => _empezar(d)),
          ]),
        ]),
    ];
  }

  void _empezar(Deporte d) {
    final x = disciplina(d);
    _seguro(x.nombre, '${x.reglas}\n\n${x.equipo}\n\nLo que enseña: ${x.ensena.join(', ')}.', 'UNA TARDE A LA SEMANA', () {
      m.dedicarA(d, 1);
      _alDeporte(d);
      return 'Primer día. Te ponen con los que empezaron el mes pasado.';
    });
  }

  Widget _ficha(FichaDeporte f, bool puede) {
    final d = f.deporte;
    final x = disciplina(d);
    final c = f.contrato;
    final medallas = [for (final t in f.titulos.reversed) t];
    return PanelCard(
        key: Key('ficha_${d.name}'),
        etiqueta: x.nombre,
        icono: iconoDeDeporte(d),
        acento: f.campeon ? AppColors.gold : null,
        extra: f.total > 0 ? f.record : null,
        foto: _fotoDe(d),
        fotoClave: 'dep${d.name}${m.idDe(m.currentFighter)}',
        children: [
          Tx(m.comoSeTeVe(d), style: AppTheme.display(size: 18)),
          _nota(m.loQueDiceElMaestro(d), arriba: 2),
          for (final t in medallas.take(4))
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(children: [
                Icon(Icons.workspace_premium, size: 18, color: switch (t.puesto) { 2 => AppColors.silver, 3 => const Color(0xFFC98B5A), _ => AppColors.gold }),
                const SizedBox(width: 6),
                Expanded(child: Tx(_tituloEnUnaLinea(t), style: AppTheme.body(size: 13))),
              ]),
            ),
          if (c != null) ...[
            const Divider(height: 18, color: AppColors.border),
            _dato('Contrato', orgDeDeporte(c.org)?.nombre ?? ''),
            _dato('Combates que quedan', '${c.quedan}'),
            _dato('Cada uno', '${enDolares(c.bolsa)}${c.prima > 0 ? ' + ${enDolares(c.prima)} si ganas' : ''}'),
            if (c.exclusiva) _nota('En exclusiva: en este deporte no puedes competir para otros.', arriba: 2, color: AppColors.warning),
            const SizedBox(height: 6),
            GhostButton(
              key: Key('romper_${d.name}'),
              label: 'Romper el contrato',
              icon: Icons.content_cut,
              onPressed: () => _seguro('¿Romperlo a medias?', 'Pagas una parte de lo que quedaba por pelear, y se enteran todos los demás.', 'ROMPERLO', () => m.romperElContrato(d), peligro: true),
            ),
          ],
          if (puede) ...[
            const SizedBox(height: 10),
            SelectorDeOpcion<int>(
              key: Key('dedicas_${d.name}'),
              etiqueta: 'Cuánto le das',
              icono: Icons.schedule,
              valor: f.dedicas,
              opciones: const [0, 1, 2, 3],
              titulo: (i) => kDedicaciones[i],
              detalle: (i) => const ['Se olvida poco a poco.', 'La jaula casi no lo nota.', 'En la jaula mejoras más despacio.', 'La jaula se queda con las sobras.'][i],
              alElegir: (i) => setState(() {
                m.dedicarA(d, i);
                widget.alCambiar?.call();
              }),
            ),
            const SizedBox(height: 8),
            SelectorDeOpcion<int>(
              key: Key('maestro_${d.name}'),
              etiqueta: 'Quién te enseña',
              icono: Icons.school,
              valor: f.maestro,
              opciones: const [0, 1, 2],
              titulo: (i) => kMaestros[i],
              detalle: (i) => i == 0 ? 'Gratis' : '${enDolares(kPrecioDelMaestro[i])} por tarde, al mes',
              alElegir: (i) => setState(() {
                m.elegirMaestro(d, i);
                widget.alCambiar?.call();
              }),
            ),
          ],
          const SizedBox(height: 8),
          FilaLinea(
            key: Key('donde_${d.name}'),
            titulo: 'Dónde competir',
            icono: Icons.travel_explore,
            onTap: () => setState(() {
              _alDeporte(d);
              _p = PaginaDeDeportes.donde;
            }),
          ),
        ]);
  }

  String _tituloEnUnaLinea(TituloDeporte t) {
    final String donde = t.juegos ? kLosJuegos : orgDeDeporte(t.org)?.nombre ?? '';
    if (t.torneo) return '${const ['', 'Oro', 'Plata', 'Bronce'][t.puesto.clamp(0, 3)]}  ·  $donde  ·  ${fechaDe(t.desde)}';
    return t.hasta == 0
        ? 'Campeón de $donde desde ${fechaDe(t.desde)}  ·  ${t.defensas == 1 ? '1 defensa' : '${t.defensas} defensas'}'
        : 'Fue campeón de $donde  ·  ${duracionDe(t.hasta - t.desde)}';
  }

  // ── DÓNDE COMPETIR ────────────────────────────────────────────────────────

  List<Widget> _donde() {
    final x = disciplina(_d);
    return [
      _eligeDeporte(),
      PanelCard(etiqueta: 'Las reglas', icono: Icons.menu_book, foto: _fotoDe(_d), fotoClave: 'reglas${_d.name}', children: [
        Tx(x.reglas, style: AppTheme.body(size: 13.5, height: 1.35)),
        _nota(x.equipo),
        const SizedBox(height: 6),
        _dato('Tu categoría', x.nombreDeCategoria(x.categoriaPara(m.currentFighter.weightClass))),
        _dato('Se empieza a bajar', 'A los ${x.declive} años'),
        if (x.olimpico) _nota('Cada cuatro años, el mundial son Los Juegos.', color: AppColors.gold),
      ]),
      for (final o in orgsDe(_d).reversed) _organizacion(o),
    ];
  }

  String _cuando(OrgDeporte o) {
    if (o.meses.isEmpty) return 'Todo el año';
    const meses = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];
    return o.meses.map((i) => traducir(meses[i - 1])).join(', ');
  }

  Widget _organizacion(OrgDeporte o) {
    final String? traba = m.trabaPara(o);
    final int cat = disciplina(o.deporte).categoriaPara(m.currentFighter.weightClass);
    final trono = m.mundoDeDeportes.trono(o.clave, cat);
    final bool torneo = disciplina(o.deporte).formato == Formato.torneo;
    final requisitos = m.loQuePide(o);
    return PanelCard(
        key: Key('org_${o.clave}'),
        etiqueta: o.nombre,
        icono: o.nivel == NivelDeOrg.mundial ? Icons.public : Icons.stadium,
        acento: o.nivel == NivelDeOrg.mundial ? AppColors.gold : null,
        extra: kNombreDeNivel[o.nivel],
        children: [
          _dato('Dónde', o.ciudad.isEmpty ? 'Cerca de casa' : o.ciudad),
          _dato('Cuándo', _cuando(o)),
          _dato(torneo ? 'El oro paga' : 'Paga, más o menos', '${enDolares(o.paga)}${torneo ? '' : ' por combate'}'),
          if (trono != null) _dato('Manda', m.nombreDeId(trono.id), color: AppColors.gold),
          _dato('Para ti', m.comoTeQueda(o)),
          if (requisitos.isNotEmpty) const Divider(height: 16, color: AppColors.border),
          for (final r in requisitos)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(r.tienes ? Icons.check : Icons.remove, size: 17, color: r.tienes ? AppColors.success : AppColors.warning),
                const SizedBox(width: 6),
                Expanded(child: Tx(r.que, style: AppTheme.body(size: 13, color: r.tienes ? AppColors.silver : AppColors.text))),
              ]),
            ),
          const SizedBox(height: 10),
          if (traba != null)
            _nota(traba, arriba: 0, color: AppColors.muted)
          else
            CtaButton(
                key: Key('hablar_${o.clave}'),
                label: o.criterio == Acceso.abierta ? 'Apuntarte' : 'Hablar con ellos',
                icon: o.criterio == Acceso.abierta ? Icons.edit : Icons.forum,
                onPressed: () => o.criterio == Acceso.abierta ? _busca(o, Via.tu) : _como(o)),
        ]);
  }

  void _busca(OrgDeporte o, Via v) => _haz(() {
        final s = m.buscarEn(o, v);
        if (s.propuesta != null) _p = PaginaDeDeportes.hablando;
        return s.propuesta != null
            ? 'Hay sitio. Mira las condiciones antes de firmar.'
            : s.estado == EstadoDeSolicitud.rechazada
                ? s.dicen
                : 'Enviado. Contestarán cuando contesten.';
      }, Icons.forum);

  Future<void> _como(OrgDeporte o) async {
    final String? quien = m.contactoEn(o.deporte);
    final Via? v = await showDialog<Via>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Tx('Llegar a ${o.nombre}'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(shrinkWrap: true, children: [
            for (final v in const [Via.tu, Via.contacto, Via.representante])
              FilaLinea(
                key: Key('via_${v.name}'),
                titulo: v == Via.contacto && quien != null ? quien : v.titulo,
                detalle: v == Via.contacto && quien == null
                    ? 'No conoces a nadie de allí.'
                    : v == Via.representante && !m.tienesRepresentante
                        ? 'No tienes representante.'
                        : v.texto,
                icono: switch (v) { Via.tu => Icons.mail, Via.contacto => Icons.handshake, _ => Icons.business_center },
                onTap: (v == Via.contacto && quien == null) || (v == Via.representante && !m.tienesRepresentante) ? null : () => Navigator.of(ctx).pop(v),
              ),
          ]),
        ),
      ),
    );
    if (v != null && mounted) _busca(o, v);
  }

  // ── CONVERSACIONES ────────────────────────────────────────────────────────

  List<Widget> _hablando() {
    final abiertas = m.losDeportes.abiertas;
    final conPapel = [for (final s in abiertas) if (s.propuesta != null) s];
    final cerradas = [for (final s in m.losDeportes.solicitudes) if (!s.estado.abierta) s];
    return [
      if (abiertas.isEmpty)
        const OctaCard(child: EmptyNote(icono: Icons.forum_outlined, texto: 'No estás hablando con nadie. En «Dónde competir» está lo que hay.')),
      if (conPapel.length > 1) _comparar(conPapel),
      for (final s in abiertas) _conversacion(s),
      if (cerradas.isNotEmpty)
        PanelCard(etiqueta: 'Las de antes', icono: Icons.history, children: [
          for (final s in cerradas.take(8))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(orgDeDeporte(s.org)?.nombre ?? '', style: AppTheme.body(size: 13.5, weight: FontWeight.w700)),
                Tx(s.dicen.isEmpty ? s.estado.titulo : s.dicen, style: AppTheme.body(size: 12.5, color: AppColors.muted)),
              ]),
            ),
        ]),
    ];
  }

  Widget _comparar(List<Solicitud> l) => PanelCard(key: const Key('compararDeportes'), etiqueta: 'Una al lado de la otra', icono: Icons.compare_arrows, children: [
        for (final (i, s) in l.indexed) ...[
          if (i > 0) const Divider(height: 14, color: AppColors.border),
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(orgDeDeporte(s.org)!.nombre, style: AppTheme.body(size: 13.5, weight: FontWeight.w700)),
                Tx('${disciplina(orgDeDeporte(s.org)!.deporte).nombre}  ·  en ${s.propuesta!.dentroDe * 2} días  ·  ${s.propuesta!.combates == 1 ? '1 combate' : '${s.propuesta!.combates} combates'}',
                    style: AppTheme.body(size: 12.5, color: AppColors.muted)),
              ]),
            ),
            const SizedBox(width: 8),
            Text(fmtDinero(m.loQueQueda(orgDeDeporte(s.org)!.deporte, s.propuesta!.bolsa).neto), style: AppTheme.stat(size: 18, color: AppColors.gold)),
          ]),
        ],
        _nota('Lo que te quedaría a ti. Solo hay una fecha: si firmas una, las demás esperan.', color: AppColors.muted),
      ]);

  Widget _conversacion(Solicitud s) {
    final o = orgDeDeporte(s.org)!;
    final x = disciplina(o.deporte);
    final p = s.propuesta;
    final bool torneo = x.formato == Formato.torneo;
    return PanelCard(
        key: Key('hablas_${o.clave}'),
        etiqueta: o.nombre,
        icono: iconoDeDeporte(o.deporte),
        extra: kNombreDeNivel[o.nivel],
        acento: p != null ? AppColors.gold : null,
        foto: p != null ? Escena.firma : null,
        fotoClave: o.clave,
        children: [
          Tx('${x.nombre}  ·  ${s.estado.titulo}', style: AppTheme.body(size: 13.5, weight: FontWeight.w700)),
          if (s.dicen.isNotEmpty) _nota(s.dicen, arriba: 3),
          if (p != null) ..._propuesta(s, p, o, torneo),
          if (s.estado == EstadoDeSolicitud.prueba) ...[
            const SizedBox(height: 10),
            CtaButton(key: Key('prueba_${o.clave}'), label: 'Ir a la prueba', icon: Icons.directions_run, onPressed: () => _haz(() => m.hacerLaPrueba(s), Icons.directions_run)),
          ],
          const SizedBox(height: 8),
          GhostButton(
              key: Key('dejar_${o.clave}'),
              label: 'Dejarlo estar',
              icon: Icons.close,
              onPressed: () => _haz(() {
                    m.dejarDeHablar(s);
                    return 'Les dices que no. Lo entienden.';
                  }, Icons.close)),
        ]);
  }

  List<Widget> _propuesta(Solicitud s, PropuestaDeporte p, OrgDeporte o, bool torneo) {
    final q = m.loQueQueda(o.deporte, p.bolsa);
    final String? traba = m.trabaParaFirmar(s);
    final Atleta? a = m.mundoDeDeportes.porId(p.rivalId);
    final piden = m.loQuePuedesPedir(s);
    return [
      const SizedBox(height: 8),
      if (!torneo && p.rival.isNotEmpty)
        Row(children: [
          CaraDePersona(p.rival, tam: 48, color: AppTheme.rival, peleador: true),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.rival, style: AppTheme.display(size: 17)),
              if (a != null) Text('${traducir(a.pais)}  ·  ${a.record}', style: AppTheme.body(size: 12.5, color: AppColors.silver)),
            ]),
          ),
        ]),
      if (p.titulo && !torneo)
        const Padding(padding: EdgeInsets.only(top: 6), child: Align(alignment: Alignment.centerLeft, child: TagChip('POR EL CINTURÓN', color: AppColors.gold, icono: Icons.workspace_premium))),
      const SizedBox(height: 6),
      _dato('Fecha', 'Dentro de ${p.dentroDe * 2} días'),
      if (torneo) ...[
        _dato('El oro paga', enDolares(o.paga)),
        if (o.inscripcion > 0) _dato('La inscripción', enDolares(o.inscripcion)),
      ] else ...[
        _dato('La bolsa', enDolares(p.bolsa)),
        if (q.promotora > 0) _dato('Se queda tu promotora', enDolares(q.promotora), color: AppColors.warning),
        if (q.representante > 0) _dato('Se queda tu representante', enDolares(q.representante)),
        _dato('Te queda', enDolares(q.neto), color: AppColors.gold),
        if (p.prima > 0) _dato('Si ganas, además', enDolares(p.prima)),
        _dato('Firmas', p.combates == 1 ? 'Uno y ya' : '${p.combates} combates'),
        if (p.exclusiva) _nota('En exclusiva: mientras dure, este deporte solo con ellos.', arriba: 2, color: AppColors.warning),
      ],
      if (piden.isNotEmpty) ...[
        const SizedBox(height: 8),
        Tx('Pedir', style: AppTheme.label(size: 12, color: AppColors.muted)),
        const SizedBox(height: 4),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final x in piden)
            ChipCinta(x.titulo, key: Key('pide_${o.clave}_${x.name}'), elegida: false, onTap: () => _haz(() => m.pedir(s, x), Icons.forum)),
        ]),
      ],
      const SizedBox(height: 10),
      if (traba != null)
        _nota(traba, arriba: 0, color: AppColors.warning)
      else
        CtaButton(
            key: Key('firmar_${o.clave}'),
            label: 'Firmar',
            icon: Icons.edit,
            onPressed: () => _seguro(
                '¿Firmas con ${o.nombre}?',
                torneo
                    ? 'Es un torneo de un día, dentro de ${p.dentroDe * 2} días. Hasta entonces no puedes pelear en la jaula.'
                    : 'Contra ${p.rival}, dentro de ${p.dentroDe * 2} días. Hasta entonces no puedes pelear en la jaula. Si pierdes, no cuenta en tu récord de MMA, pero lo ve todo el mundo.',
                'FIRMAR',
                () => m.firmarPropuesta(s))),
    ];
  }

  // ── QUIÉN MANDA ───────────────────────────────────────────────────────────

  List<Widget> _mandan() {
    final x = disciplina(_d);
    final o = orgDeDeporte(_org)!;
    final w = m.mundoDeDeportes;
    final t = w.trono(_org, _cat);
    final l = w.ranking(_org, _cat);
    final linaje = w.linaje[MundoDeDeportes.clave(_org, _cat)] ?? const <ExCampeon>[];
    final sucesos = [for (final s in w.sucesos.reversed) if (s.deporte == _d) s];
    final int yo = m.idDe(m.currentFighter);
    return [
      _eligeDeporte(),
      SelectorDeOpcion<String>(
        key: const Key('eligeOrg'),
        etiqueta: 'Organización',
        icono: Icons.stadium,
        valor: _org,
        opciones: [for (final o in orgsDe(_d).reversed) o.clave],
        titulo: (c) => orgDeDeporte(c)!.nombre,
        detalle: (c) => kNombreDeNivel[orgDeDeporte(c)!.nivel]!,
        alElegir: (c) => setState(() => _org = c),
      ),
      const SizedBox(height: 8),
      SelectorDeOpcion<int>(
        key: const Key('eligeCat'),
        etiqueta: 'Categoría',
        icono: Icons.monitor_weight,
        valor: _cat,
        opciones: [for (int i = 0; i < x.kilos.length; i++) i],
        titulo: x.nombreDeCategoria,
        alElegir: (c) => setState(() => _cat = c),
      ),
      const SizedBox(height: 10),
      PanelCard(etiqueta: o.nombre, icono: Icons.leaderboard, acento: AppColors.gold, extra: x.nombreDeCategoria(_cat), children: [
        if (t != null)
          Row(children: [
            CaraDePersona(m.nombreDeId(t.id), tam: 48, color: AppColors.gold, peleador: true),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(m.nombreDeId(t.id), style: AppTheme.display(size: 18, color: t.id == yo ? AppColors.gold : AppColors.text)),
                Tx('${x.formato == Formato.torneo ? 'Último oro:' : 'Campeón desde'} ${fechaDe(t.desde)}${t.defensas > 0 ? '  ·  ${t.defensas == 1 ? '1 defensa' : '${t.defensas} defensas'}' : ''}',
                    style: AppTheme.body(size: 12.5, color: AppColors.silver)),
              ]),
            ),
          ])
        else
          _nota('Vacante. Alguien se lo va a pelear.', arriba: 0),
        const Divider(height: 18, color: AppColors.border),
        for (final (i, a) in l.where((a) => a.id != t?.id).indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              SizedBox(width: 26, child: Text('${i + 1}', style: AppTheme.stat(size: 16, color: AppColors.muted))),
              Expanded(child: Text(a.nombre, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 13.5, color: a.id == yo ? AppColors.gold : AppColors.text, weight: FontWeight.w600))),
              Text('${traducir(a.pais)}  ${a.record}', style: AppTheme.body(size: 12, color: AppColors.muted)),
            ]),
          ),
      ]),
      if (linaje.isNotEmpty)
        PanelCard(etiqueta: 'Los de antes', icono: Icons.history, children: [
          for (final c in linaje.reversed.take(8)) _dato(c.nombre, '${fechaDe(c.desde)}  ·  ${duracionDe(c.hasta - c.desde)}'),
        ]),
      if (sucesos.isNotEmpty)
        PanelCard(etiqueta: 'Lo que ha pasado', icono: Icons.newspaper, children: [
          for (final s in sucesos.take(8))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(width: 72, child: Text(fechaDe(s.cuando), style: AppTheme.body(size: 12, color: AppColors.muted))),
                Expanded(child: Tx(_loQuePaso(s), style: AppTheme.body(size: 13))),
              ]),
            ),
        ]),
    ];
  }

  String _loQuePaso(SucesoDeDeporte s) {
    final String org = orgDeDeporte(s.org)?.nombre ?? '';
    return switch (s.que) {
      QuePaso.campeon => s.otro.isEmpty ? '${s.nombre} gana en $org.' : '${s.nombre} gana a ${s.otro} en $org.',
      QuePaso.defiende => '${s.nombre} defiende lo suyo en $org.',
      QuePaso.loDeja => '${s.nombre} lo deja.',
      QuePaso.aLaJaula => '${s.nombre} se pasa a la jaula.',
      QuePaso.alRing => '${s.nombre} llega desde la jaula.',
      QuePaso.noDefiende => 'A ${s.nombre} le quitan el cinturón por no defenderlo.',
      QuePaso.juegos => '${s.nombre}, oro en Los Juegos.',
    };
  }

  // ── TODO LO PELEADO ───────────────────────────────────────────────────────

  List<Widget> _todo() {
    final f = m.currentFighter;
    final l = <(int, String, Object)>[
      for (final h in f.history) (h.ano > 0 ? h.ano * 12 + h.mes - 1 : 0, 'MMA', h),
      for (final x in m.losDeportes.tocados(m.idDe(f)))
        for (final c in x.combates) (c.cuando, disciplina(x.deporte).nombre, c),
    ];
    // Por fecha; en el mismo mes, como se guardaron.
    final orden = l.indexed.toList()..sort((a, b) => a.$2.$1 != b.$2.$1 ? b.$2.$1.compareTo(a.$2.$1) : a.$1.compareTo(b.$1));
    if (orden.isEmpty) return const [OctaCard(child: EmptyNote(icono: Icons.timeline, texto: 'Todavía no hay nada que contar.'))];
    final otros = m.losDeportes.tocados(m.idDe(f)).where((x) => x.total > 0).toList();
    return [
      PanelCard(etiqueta: 'Cada cosa por su lado', icono: Icons.scoreboard, children: [
        _dato('MMA', '${f.wins}-${f.losses}${f.draws > 0 ? '-${f.draws}' : ''}'),
        for (final x in otros) _dato(disciplina(x.deporte).nombre, x.record),
      ]),
      PanelCard(key: const Key('cronologiaDeDeportes'), etiqueta: 'De lo último a lo primero', icono: Icons.timeline, children: [
        for (final (i, (_, (cuando, que, c))) in orden.take(80).indexed) ...[
          if (i > 0) const Divider(height: 12, color: AppColors.border),
          _linea(cuando, que, c),
        ],
      ]),
    ];
  }

  Widget _linea(int cuando, String que, Object c) {
    final (String r, String rival, String como, bool grande, Color color) = switch (c) {
      FightRecord h => (h.result, h.opponentName, h.method, h.porTitulo, h.result == 'W' ? AppColors.success : h.result == 'L' ? AppColors.danger : AppColors.muted),
      CombateDeporte x => (switch (x.salio) { Salio.gana => 'W', Salio.pierde => 'L', Salio.empata => 'D', Salio.nulo => 'NC' }, x.rival,
          [if (x.ronda.isNotEmpty) traducir(x.ronda), traducir(x.como)].join('  ·  '), x.titulo, x.salio == Salio.gana ? AppColors.success : x.salio == Salio.pierde ? AppColors.danger : AppColors.muted),
      _ => ('', '', '', false, AppColors.muted),
    };
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 26, child: Text(traducir(switch (r) { 'W' => 'V', 'L' => 'D', 'D' => 'E', _ => 'SR' }), style: AppTheme.stat(size: 16, color: color))),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(rival, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 13.5, weight: FontWeight.w700, color: grande ? AppColors.gold : AppColors.text)),
          Tx(como, style: AppTheme.body(size: 12, color: AppColors.muted)),
        ]),
      ),
      const SizedBox(width: 8),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Tx(que, style: AppTheme.body(size: 12, color: que == 'MMA' ? AppColors.silver : AppColors.gold)),
        Text(fechaDe(cuando), style: AppTheme.body(size: 12, color: AppColors.muted)),
      ]),
    ]);
  }
}
