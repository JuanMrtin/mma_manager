// La app Mi vida: los tuyos, a qué dedicas el mes y cómo te ven. Los datos y
// las reglas, en lib/tu_gente.dart. También la decisión que llega cuando solo
// llevas tus negocios ([ensenarDecision]). (test/mi_vida_pantalla_test.dart)
import 'dart:math';

import 'package:flutter/material.dart';

import 'archivo.dart';
import 'caracter.dart' show Meta;
import 'cercanos.dart';
import 'cercanos_nombres.dart';
import 'en_casa.dart';
import 'historias_escenas.dart' show kLoQuePersigues;
import 'fuera_de_casa.dart';
import 'manager.dart';
import 'memoria.dart';
import 'reputaciones.dart';
import 'sfx_service.dart';
import 'theme/app_theme.dart';
import 'traduccion/traducir.dart';
import 'separacion.dart';
import 'tu_gente.dart';
import 'tu_tiempo.dart';
import 'widgets/anim.dart';
import 'vida.dart' show EstadoSentimental, Vida;
import 'widgets/aviso_movil.dart';
import 'vivir_del_deporte.dart';
import 'widgets/glow_bar.dart';
import 'widgets/desplazar.dart';
import 'widgets/imagenes_apps.dart';
import 'widgets/decision_ui.dart';
import 'widgets/en_casa_ui.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';
import 'realismo_de_la_partida.dart';
import 'widgets/por_partes.dart';

enum PaginaMiVida { gente, tiempo, miradas }

/// Los retratos que le pegan a los tuyos según de dónde seas: por zona
/// (lib/cercanos_nombres.dart), los mayores y los de tu edad.
const Map<String, ({List<int> madres, List<int> padres, List<int> ellas, List<int> ellos})> _retratos = {
  'es': (madres: [7, 3, 6], padres: [9, 5, 1], ellas: [1, 5, 2], ellos: [2, 6, 0, 8]),
  'la': (madres: [6, 7, 3], padres: [1, 9, 5], ellas: [2, 5, 1], ellos: [6, 2, 8, 0]),
  'br': (madres: [3, 6, 7], padres: [5, 1, 9], ellas: [0, 2, 5], ellos: [7, 6, 2, 8]),
  'en': (madres: [1, 5, 7], padres: [4, 8, 0], ellas: [5, 0, 1], ellos: [7, 6, 0, 8]),
  'eu': (madres: [5, 1, 7], padres: [4, 0, 8], ellas: [1, 5, 2], ellos: [0, 8, 2, 6]),
  'as': (madres: [], padres: [], ellas: [4], ellos: [3]),
};

/// El retrato de uno de los tuyos, siempre el mismo y sin repetir cara en casa.
/// Null si no hay ninguno que le pegue (tus hijos).
String? retratoDe(Cercano c, Manager m) {
  bool mujer(Cercano x) => x.papel == Papel.madre || x.papel == Papel.hermana || x.papel == Papel.pareja;
  bool mayor(Cercano x) => x.papel.padres || x.papel == Papel.mentor;
  if (c.papel == Papel.hijo) return null;
  final r = _retratos[zonaDe(m.paisDelJugador)]!;
  final List<int> cuales = mujer(c) ? (mayor(c) ? r.madres : r.ellas) : (mayor(c) ? r.padres : r.ellos);
  final int puesto = m.casa.todos
      .where((x) => x.papel != Papel.hijo && mujer(x) == mujer(c) && mayor(x) == mayor(c))
      .toList()
      .indexOf(c);
  if (puesto < 0 || puesto >= cuales.length) return null;
  return 'assets/imagenes/persona_${mujer(c) ? 'm' : 'h'}_${cuales[puesto]}.webp';
}

Color _colorDe(Cercano c) => !c.esta
    ? AppColors.faint
    : c.cerca >= 60
        ? AppColors.success
        : c.cerca >= 40
            ? AppColors.gold
            : AppColors.danger;

const Map<Tarde, (IconData, Color)> _deTarde = {
  Tarde.familia: (Icons.home, Color(0xFFFF7BAC)),
  Tarde.amigos: (Icons.groups, Color(0xFF4FD1C5)),
  Tarde.medios: (Icons.videocam, Color(0xFFFFB347)),
  Tarde.estudio: (Icons.menu_book, Color(0xFF6C8CFF)),
  Tarde.descanso: (Icons.weekend, Color(0xFF9BD66A)),
};

class MiVida extends StatefulWidget {
  final Manager manager;
  final VoidCallback alCambiar;
  final PaginaMiVida pagina;
  const MiVida({super.key, required this.manager, required this.alCambiar, this.pagina = PaginaMiVida.gente});

  @override
  State<MiVida> createState() => _MiVidaState();
}

class _MiVidaState extends State<MiVida> {
  late PaginaMiVida _pagina = widget.pagina;

  /// Lo último que habéis hecho, y con quién.
  String _tarde = '', _con = '';

  Manager get m => widget.manager;

  @override
  void initState() {
    super.initState();
    m.asegurarLosTuyos();
  }

  void _cambia(VoidCallback f) {
    setState(f);
    widget.alCambiar();
  }

  @override
  Widget build(BuildContext context) {
    Widget una(PaginaMiVida p, String texto) => Expanded(
          child: ChipCinta(texto,
              key: Key('miVida_${p.name}'), elegida: _pagina == p, onTap: () => setState(() => _pagina = p)),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        color: AppColors.surface,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Row(children: [
          una(PaginaMiVida.gente, 'Tu gente'),
          if (m.conAgenda) ...[
            const SizedBox(width: 6),
            una(PaginaMiVida.tiempo, 'Tu tiempo'),
          ],
          const SizedBox(width: 6),
          una(PaginaMiVida.miradas, 'Tu imagen'),
        ]),
      ),
      Expanded(
        child: ListaPorPartes(
          clave: PageStorageKey<PaginaMiVida>(_pagina),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 30),
          children: switch (_pagina) {
            PaginaMiVida.gente => _gente(),
            PaginaMiVida.tiempo => _tiempo(),
            PaginaMiVida.miradas => _miradas(),
          },
        ),
      ),
    ]);
  }

  Widget _texto(String t, {Color? color, double tam = 13}) =>
      Tx(t, style: AppTheme.body(size: tam, color: color ?? AppColors.silver));

  // ── LOS TUYOS ─────────────────────────────────────────────────────────────

  List<Widget> _gente() {
    final List<Cercano> estan = m.casa.estan.toList()
      ..sort((a, b) => a.papel == Papel.pareja ? -1 : (b.papel == Papel.pareja ? 1 : a.papel.index - b.papel.index));
    final List<Cercano> faltan = m.casa.todos.where((c) => c.murio > 0).toList();
    final int sueltas = m.tardesSueltas;
    return [
      _texto(m.fuera != null
          ? 'Estás en las montañas: verás a los tuyos cuando vuelvas.'
          : sueltas >= kTardesPorVisita
          ? 'Te quedan $sueltas tardes sueltas este mes. Una visita se lleva $kTardesPorVisita.'
          : 'Este mes no te quedan tardes para ir a ver a nadie.'),
      for (final l in m.loFirmadoEnCasa) ...[const SizedBox(height: 4), _texto(l, color: AppColors.gold)],
      if (m.vida.conPareja) ...[const SizedBox(height: 10), MedidoresDeCasa(m.vida)],
      const SizedBox(height: 10),
      for (final c in estan) _ficha(c),
      const SizedBox(height: 10),
      _enCasa(),
      if (m.peleasTu) ...[const SizedBox(height: 12), _lasVacaciones()],
      if (faltan.isNotEmpty) ...[
        const SizedBox(height: 6),
        AppTheme.sectionHeader('LOS QUE FALTAN'),
        const SizedBox(height: 8),
        for (final c in faltan) _ficha(c),
      ],
    ];
  }

  // ── EN CASA ───────────────────────────────────────────────────────────────

  String _delPerro = '', _delViaje = '';

  Widget _enCasa() {
    final Perro? p = m.perro;
    return PanelCard(
      etiqueta: 'En casa',
      icono: Icons.pets,
      children: [
        if (p == null) ...[
          _texto('Un perro anima la casa: se nota en la moral, y se hace mayor contigo.'),
          const SizedBox(height: 8),
          Row(children: [
            for (int i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  key: Key('perro_$i'),
                  behavior: HitTestBehavior.opaque,
                  onTap: m.money < kCosteDelPerro
                      ? null
                      : () => _cambia(() {
                            _delPerro = m.adoptarPerro(i);
                            sfx(Sfx.success);
                          }),
                  child: Column(children: [
                    DibujoDePerro(color: i, tam: 60),
                    Tx(kNombresDePerro[i], style: AppTheme.body(size: 12.5)),
                  ]),
                ),
              ),
            ],
          ]),
          const SizedBox(height: 6),
          _texto('Traerlo cuesta ${fmtDinero(kCosteDelPerro)}. Toca el que quieras.', color: AppColors.muted, tam: 12),
        ] else ...[
          Row(children: [
            DibujoDePerro(color: p.color, tam: 72),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.nombre, style: AppTheme.display(size: 18)),
                _texto(p.anos(m.mesDeHoy) == 0 ? 'Todavía es un cachorro.' : '${p.anos(m.mesDeHoy)} años a tu lado.'),
              ]),
            ),
          ]),
          const SizedBox(height: 8),
          GhostButton(
            key: const Key('pasearPerro'),
            label: m.puedesPasearlo ? 'Sacarlo a pasear' : 'Ya habéis paseado este mes',
            icon: Icons.directions_walk,
            height: 42,
            onPressed: !m.puedesPasearlo
                ? null
                : () => _cambia(() {
                      _delPerro = m.pasearPerro();
                      sfx(Sfx.success);
                    }),
          ),
        ],
        if (_delPerro.isNotEmpty) ...[
          const SizedBox(height: 6),
          AlAparecer(child: _linea(Icons.pets, _delPerro, color: AppColors.gold)),
        ],
      ],
    );
  }

  Widget _lasVacaciones() {
    final String? motivo = m.porQueNoHayVacaciones;
    return PanelCard(
      etiqueta: 'Vacaciones',
      icono: Icons.beach_access,
      children: [
        _texto(motivo ?? 'Unos días fuera: vuelves entero y con la cabeza limpia, y algo oxidado.'),
        const SizedBox(height: 8),
        for (final v in Vacaciones.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GhostButton(
              key: Key('vacaciones_${v.name}'),
              label: '${traducir(kVacaciones[v]!.nombre)} · ${kVacaciones[v]!.avances * 2} ${traducir('días')} · ${fmtDinero(kVacaciones[v]!.coste)}',
              icon: Icons.flight_takeoff,
              height: 42,
              onPressed: motivo != null || m.money < kVacaciones[v]!.coste
                  ? null
                  : () => _cambia(() {
                        _delViaje = m.irseDeVacaciones(v);
                        sfx(Sfx.success);
                      }),
            ),
          ),
        if (_delViaje.isNotEmpty) AlAparecer(child: _linea(Icons.wb_sunny, _delViaje, color: AppColors.gold)),
      ],
    );
  }

  Widget _cara(Cercano c, {double tam = 52}) {
    final String? r = retratoDe(c, m);
    final Widget cara = r == null
        ? Container(
            width: tam,
            height: tam,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: _colorDe(c).withValues(alpha: 0.18)),
            child: Icon(c.papel == Papel.hijo ? Icons.child_care : Icons.person, size: tam * 0.55, color: _colorDe(c)),
          )
        : CaraDePersona(c.nombre, tam: tam, color: _colorDe(c), ruta: r);
    return c.esta ? cara : Opacity(opacity: 0.45, child: cara);
  }

  Widget _ficha(Cercano c) {
    final String salud = c.esta ? comoEstaDeSalud(c) : '';
    final List<String> sabes = c.esta ? m.loQueSabesDe(c) : const [];
    final List<Hecho> juntos = m.archivo.entre(m.tuId, m.idDeCercano(c));
    final String ultimo = [
      for (final h in juntos.reversed)
        if (m.contarlo(h, m.idDeCercano(c)) case final String s when s.isNotEmpty) '$s · ${h.ano}',
    ].firstOrNull ?? '';
    final bool puede = m.puedesVerA(c);
    final String papel = traducir(c.papel.texto);
    return OctaCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            _cara(c),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(c.nombre, style: AppTheme.display(size: 17)),
                Text('${papel[0].toUpperCase()}${papel.substring(1)}', style: AppTheme.body(size: 12.5, color: AppColors.silver)),
                Tx(
                    c.murio > 0
                        ? '${c.nacio} – ${c.murio ~/ 12}'
                        : '${traducir('${c.edad(m.year)} años')}${c.papel == Papel.hijo && c.edad(m.year) < 6 ? '' : ' · ${traducir(c.oficio.texto)}'}',
                    style: AppTheme.body(size: 12, color: AppColors.muted)),
              ]),
            ),
          ]),
          if (c.esta) ...[
            const SizedBox(height: 10),
            GlowDeCercania(c.cerca, color: _colorDe(c)),
            const SizedBox(height: 6),
            Tx(comoEstais(c), style: AppTheme.body(size: 13, color: _colorDe(c))),
          ],
          if (salud.isNotEmpty) _linea(Icons.monitor_heart, salud, color: AppColors.warning),
          for (final s in sabes) _linea(Icons.psychology, s),
          if (ultimo.isNotEmpty) _linea(Icons.history, ultimo),
          if (_con == c.clave && _tarde.isNotEmpty)
            AlAparecer(child: _linea(Icons.local_cafe, _tarde, color: AppColors.gold)),
          if (c.esta && c.papel == Papel.pareja && m.vida.conPareja) ..._conTuPareja(c),
          if (c.esta && c.papel != Papel.pareja && _con != c.clave) ...[
            const SizedBox(height: 10),
            GhostButton(
              key: Key('verA_${c.clave}'),
              label: c.visita == m.mesDeHoy ? 'Ya os habéis visto este mes' : 'Pasar una tarde',
              icon: Icons.local_cafe,
              height: 42,
              onPressed: !puede
                  ? null
                  : () => _cambia(() {
                        _con = c.clave;
                        _tarde = m.verA(c);
                        sfx(Sfx.success);
                      }),
            ),
          ],
        ]),
    );
  }

  /// Lo que puedes hacer por tu pareja, y dejarlo.
  List<Widget> _conTuPareja(Cercano c) => [
        const SizedBox(height: 10),
        for (final g in m.gestosConTuPareja) ...[
          GhostButton(
            key: Key('gesto_${g.name}'),
            label: g.precio > 0 ? '${traducir(g.titulo)} · ${fmtDinero(g.precio)}' : g.titulo,
            icon: _iconoDelGesto(g),
            height: 42,
            onPressed: m.porQueNoElGesto(g) != null
                ? null
                : () => _cambia(() {
                      _con = c.clave;
                      _tarde = m.gestoConTuPareja(g);
                      sfx(Sfx.success);
                    }),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 3, 4, 8),
            child: _texto(m.porQueNoElGesto(g) ?? g.texto, tam: 11.5, color: AppColors.muted),
          ),
        ],
        GhostButton(
          key: const Key('dejarlo'),
          label: 'Dejarlo',
          icon: Icons.heart_broken,
          height: 42,
          color: AppColors.danger,
          onPressed: _preguntarSiLoDejas,
        ),
      ];

  IconData _iconoDelGesto(GestoDePareja g) => switch (g) {
        GestoDePareja.cena => Icons.restaurant,
        GestoDePareja.hablar => Icons.forum,
        GestoDePareja.finDeSemana => Icons.phonelink_off,
        GestoDePareja.verte => Icons.visibility,
        GestoDePareja.detalle => Icons.card_giftcard,
      };

  Future<void> _preguntarSiLoDejas() async {
    final bool casados = m.vida.estado == EstadoSentimental.casado;
    final bool? si = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Tx('Dejarlo con ${m.vida.pareja}', style: AppTheme.display(size: 18)),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _texto(casados
              ? 'Estáis casados: habrá reparto de lo que toque y, si hay hijos, habrá que decidir con quién viven.'
              : (m.vida.hijos > 0 ? 'Habrá que decidir con quién viven los hijos.' : 'Cada uno seguirá su camino. No se puede deshacer.')),
          const SizedBox(height: 14),
          BotonesDeDialogo(
            si: 'Dejarlo',
            no: 'Seguir juntos',
            peligro: true,
            claveSi: const Key('siDejarlo'),
            alSi: () => Navigator.pop(ctx, true),
            alNo: () => Navigator.pop(ctx, false),
          ),
        ]),
      ),
    );
    if (si != true || !mounted) return;
    String dicho = '';
    _cambia(() {
      dicho = m.dejarATuPareja();
      _con = '';
      _tarde = '';
    });
    avisar(context, dicho);
  }

  Widget _linea(IconData i, String t, {Color? color}) => Padding(
        padding: const EdgeInsets.only(top: 7),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(i, size: 15, color: color ?? AppColors.muted),
          const SizedBox(width: 8),
          Expanded(child: _texto(t, color: color, tam: 12.5)),
        ]),
      );

  // ── TU TIEMPO ─────────────────────────────────────────────────────────────

  List<Widget> _tiempo() {
    final Reparto x = m.casa.reparto;
    final Cogidas cog = m.tardesCogidas;
    final Map<Tarde, int> plan = x.repartido(cog.libres);
    final int puestas = plan.values.fold(0, (a, b) => a + b);
    final int pedidas = Tarde.values.fold(0, (a, t) => a + x.pedidas(t));
    final bool tuyo = x.lleva == QuienLoLleva.tu;
    final bool recorte = tuyo && pedidas > Reparto.tope(cog.libres);
    return [
      PanelCard(
        etiqueta: 'Tus tardes del mes',
        icono: Icons.calendar_month,
        extra: '$kTardesAlMes',
        children: [
          _barraDelMes(cog, plan),
          const SizedBox(height: 10),
          for (final (int n, String t) in [
            (cog.campamento, 'El campamento'),
            (cog.marcas, 'Lo firmado con tus marcas'),
            (cog.hijos, 'Tus hijos'),
            (cog.negocios, 'Tus negocios'),
            (cog.deportes, 'Otros deportes'),
          ])
            if (n > 0) _cogida(t, n),
          if (m.fuera != null) _linea(Icons.terrain, 'Estás en las montañas: tus tardes vuelven a contar cuando vuelvas.'),
          _texto('Libres: ${cog.libres}. Repartidas: $puestas. Sueltas: ${m.tardesSueltas}.', color: AppColors.text),
          if (recorte) _linea(Icons.content_cut, 'No caben todas: este mes se recorta de donde más hay.', color: AppColors.warning),
        ],
      ),
      const SizedBox(height: 12),
      SelectorDeOpcion<QuienLoLleva>(
        key: const Key('quienLoLleva'),
        etiqueta: 'QUIÉN LO LLEVA',
        icono: Icons.person,
        valor: x.lleva,
        opciones: QuienLoLleva.values,
        titulo: (q) => q.titulo,
        detalle: (q) => q.texto,
        alElegir: (q) => _cambia(() => x.lleva = q),
      ),
      const SizedBox(height: 12),
      for (final t in Tarde.values)
        OctaCard(
            padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
            child: Row(children: [
              Icon(_deTarde[t]!.$1, color: _deTarde[t]!.$2, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Tx(t.titulo, style: AppTheme.display(size: 14.5)),
                  _texto(t.texto, tam: 12, color: AppColors.muted),
                ]),
              ),
              const SizedBox(width: 8),
              if (tuyo)
                Contador(
                  valor: '${plan[t]}',
                  claveMenos: Key('menos_${t.name}'),
                  claveMas: Key('mas_${t.name}'),
                  alMenos: plan[t] == 0 ? null : () => _cambia(() => x.menos(t, cog.libres)),
                  alMas: plan[t]! >= min(9, Reparto.tope(cog.libres)) ? null : () => _cambia(() => x.mas(t, cog.libres)),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text('${plan[t]}', style: AppTheme.stat(size: 20)),
                ),
            ]),
        ),
    ];
  }

  Widget _cogida(String t, int n) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(children: [
          const Icon(Icons.lock_clock, size: 14, color: AppColors.muted),
          const SizedBox(width: 8),
          Expanded(child: _texto(t, tam: 12.5)),
          Text('$n', style: AppTheme.stat(size: 13, color: AppColors.muted)),
        ]),
      );

  Widget _barraDelMes(Cogidas cog, Map<Tarde, int> plan) {
    final List<Color> l = [
      for (int i = 0; i < cog.total; i++) AppColors.faint,
      for (final t in Tarde.values)
        for (int i = 0; i < plan[t]!; i++) _deTarde[t]!.$2,
    ];
    return Row(children: [
      for (int i = 0; i < kTardesAlMes; i++)
        Expanded(
          child: Container(
            height: 22,
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            decoration: ShapeDecoration(
              color: i < l.length ? l[i] : Colors.transparent,
              shape: const CintaBorder(side: BorderSide(color: AppColors.border)),
            ),
          ),
        ),
    ]);
  }

  // ── CÓMO TE VEN ───────────────────────────────────────────────────────────

  List<Widget> _miradas() {
    final EtapaDeVida e = m.etapa;
    final eres = comoEres(m.casa.manera);
    final Meta? meta = m.casa.meta;
    return [
      PanelCard(
        etiqueta: 'En qué punto estás',
        icono: Icons.timeline,
        children: [
          Tx(e.titulo, style: AppTheme.display(size: 17)),
          const SizedBox(height: 4),
          _texto(e.texto),
          if (meta != null) _linea(Icons.flag, '${traducir('Lo que persigues')}: ${traducir(kLoQuePersigues[meta] ?? '')}', color: AppColors.gold),
          if (m.peleasTu)
            _linea(
                Icons.campaign,
                switch (m.famaDeHoy) {
                  Fama.inflado => m.viveDeOtroDeporte
                      ? 'Se habla de ti más de lo que has demostrado compitiendo.'
                      : 'Se habla de ti más de lo que has demostrado en la jaula.',
                  Fama.infravalorado => 'Eres mejor de lo que se dice de ti.',
                  Fama.justo => 'Lo que se dice de ti se parece a lo que eres.',
                }),
        ],
      ),
      const SizedBox(height: 12),
      PanelCard(
        etiqueta: 'Cómo eres',
        icono: Icons.fingerprint,
        children: eres.isEmpty
            ? [_texto('Aún no has tenido que elegir nada difícil. Esto lo escriben tus decisiones.')]
            : [for (final (_, String t) in eres) _linea(Icons.chevron_right, t, color: AppColors.text)],
      ),
      const SizedBox(height: 12),
      PanelCard(
        etiqueta: 'Según quién mire',
        icono: Icons.visibility,
        children: [
          for (final v in m.comoTeVen)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  Expanded(child: Tx(v.mirada.titulo, style: AppTheme.display(size: 14))),
                  Tx(v.enPalabras, style: AppTheme.body(size: 12.5, color: _colorDeVista(v))),
                ]),
                const SizedBox(height: 6),
                GlowDeCercania(v.valor, color: _colorDeVista(v)),
                if (v.porque.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  _texto(v.porque.map(traducir).join(' · '), tam: 11.5, color: AppColors.muted),
                ],
              ]),
            ),
        ],
      ),
    ];
  }

  Color _colorDeVista(Vista x) => x.mirada == Mirada.historia && x.valor < 38 ? AppColors.muted : _colorDeValor(x.valor);

  Color _colorDeValor(int v) => v >= 68
      ? AppColors.success
      : v >= 52
          ? AppColors.gold
          : v >= 38
              ? AppColors.silver
              : AppColors.danger;
}

/// Una barra fina, sin cifra: lo que se enseña es la palabra de al lado.
class GlowDeCercania extends StatelessWidget {
  final int valor;
  final Color color;
  const GlowDeCercania(this.valor, {super.key, required this.color});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: ClipPath(
          clipper: const ShapeBorderClipper(shape: CintaBorder()),
          child: Container(
            height: 7,
            color: AppColors.border,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(widthFactor: (valor / 100).clamp(0.03, 1), child: Container(color: color)),
          ),
        ),
      );
}

/// Cómo estáis tu pareja y tú: la tensión y lo que se fía de ti.
class MedidoresDeCasa extends StatelessWidget {
  final Vida v;
  const MedidoresDeCasa(this.v, {super.key});

  Widget _fila(String que, int cuanto, Color color) => Row(children: [
        SizedBox(width: 104, child: Tx(que, style: AppTheme.label(size: 9.5))),
        const SizedBox(width: 10),
        Expanded(child: GlowBar(value: cuanto / 100, color: color, height: 5)),
        const SizedBox(width: 8),
        SizedBox(width: 24, child: Tx('$cuanto', textAlign: TextAlign.end, style: AppTheme.stat(size: 13, color: color))),
      ]);

  @override
  Widget build(BuildContext context) => Column(key: const Key('confianzaEnCasa'), children: [
        _fila('Tensión en casa', v.tension, v.tension >= 70 ? AppColors.danger : (v.tension >= 40 ? AppColors.warning : AppColors.success)),
        const SizedBox(height: 6),
        _fila('Confianza', v.confianza, v.confianza < kSinFiarse ? AppColors.danger : (v.confianza < 55 ? AppColors.warning : AppColors.success)),
      ]);
}

/// Una decisión cuando no hay pestaña de Inicio (con solo tus negocios): sale
/// encima, y después lo que ha pasado. No se cierra sin contestar.
Future<void> ensenarDecision(BuildContext context, Manager m) async {
  final RandomEvent? ev = m.pendingEvent;
  if (ev == null) return;
  Future<int?> hoja(String etiqueta, String titulo, String texto, List<String> opciones) => showDialog<int>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => PopScope(
          canPop: false,
          child: Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            shape: const RoundedRectangleBorder(),
            insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 30),
            child: EntranceFade(
              child: SingleChildScrollView(
                child: TarjetaDeDecision(
                  etiqueta: etiqueta,
                  icono: Icons.campaign,
                  titulo: titulo,
                  texto: texto,
                  consejo: opciones.length > 1 && m.consejoDeHoy.isNotEmpty ? LineaDeConsejo(m.consejoDeHoy) : null,
                  pregunta: opciones.length > 1,
                  // Todos los botones iguales: ninguna es la buena.
                  opciones: [
                    if (opciones.length == 1)
                      CtaButton(label: opciones.first, onPressed: () => Navigator.of(ctx).pop(0))
                    else
                      for (final (i, o) in opciones.indexed) ...[
                        if (i > 0) const SizedBox(height: 10),
                        BotonDeOpcion(texto: o, indice: i, color: AppColors.gold, onPressed: () => Navigator.of(ctx).pop(i)),
                      ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
  final List<int> orden = ev.orden;
  final int? cual = await hoja('EVENTO', ev.title, ev.description, [for (final i in orden) ev.opcion(i)]);
  if (cual == null) return;
  final String que = m.decidir(orden[cual]);
  if (que.isEmpty || !context.mounted) return;
  await hoja('RESULTADO', ev.title, que, const ['ENTENDIDO']);
}
