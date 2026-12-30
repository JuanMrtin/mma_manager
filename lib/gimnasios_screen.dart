// Los gimnasios del mundo, en pantalla: la lista y la ficha de cada uno, con
// quién lo lleva, cómo va de dinero, quién entrena allí, sus campeones, lo que
// le ha pasado y los años que pasaste tú. Aquí solo se pinta: lo que ocurre
// está en lib/gimnasios_de_la_partida.dart.
import 'package:flutter/material.dart';

import 'archivo.dart';
import 'consecuencias.dart';
import 'fighter.dart';
import 'fuera_de_casa.dart';
import 'gimnasios_de_la_partida.dart';
import 'gimnasios_del_mundo.dart';
import 'gym.dart';
import 'manager.dart';
import 'memoria.dart';
import 'sfx_service.dart';
import 'tecnico.dart';
import 'theme/app_theme.dart';
import 'traduccion/traducir.dart';
import 'widgets/aviso_movil.dart';
import 'widgets/imagenes_apps.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';
import 'world_sim.dart';
import 'widgets/por_partes.dart';

/// Cómo está hoy, en una palabra, y su color.
(String, Color) estadoDelGimnasio(GimnasioVivo g) => !g.abierto
    ? ('Cerrado', AppColors.muted)
    : g.enApuros
        ? ('En apuros', AppColors.danger)
        : g.enDecadencia
            ? ('En declive', AppColors.warning)
            : g.enAuge
                ? ('En auge', AppColors.success)
                : ('Estable', AppColors.silver);

/// La ciudad ya va debajo.
String _sinCiudad(String nombre) => nombre.split(' (').first;

const List<Escena> _fotos = [Escena.entreno, Escena.suelo, Escena.guardia, Escena.golpe];

Escena _fotoDe(GimnasioVivo g) => switch (g.especialidad) {
      GymSpecialty.striking => Escena.golpe,
      GymSpecialty.wrestling || GymSpecialty.bjj || GymSpecialty.grappling => Escena.suelo,
      _ => _fotos[g.clave.length % _fotos.length],
    };

class GimnasiosScreen extends StatefulWidget {
  final Manager manager;
  const GimnasiosScreen({super.key, required this.manager});

  @override
  State<GimnasiosScreen> createState() => _GimnasiosScreenState();
}

class _GimnasiosScreenState extends State<GimnasiosScreen> {
  String _zona = '';

  @override
  Widget build(BuildContext context) {
    final m = widget.manager;
    final List<GimnasioVivo> todos = m.gimnasiosDelMundo.casas.values.toList()..sort((a, b) => b.hoy.compareTo(a.hoy));
    final List<String> zonas = {for (final g in todos) g.region}.toList()..sort();
    final bool cerrados = _zona == 'cerrados';
    final List<GimnasioVivo> l = [
      for (final g in todos)
        if (cerrados ? !g.abierto : g.abierto && (_zona.isEmpty || g.region == _zona)) g,
    ];
    Widget chip(String clave, String texto) => Padding(
          padding: const EdgeInsets.only(right: 6),
          child: ChipCinta(texto, key: Key('zona_$clave'), elegida: _zona == clave, onTap: () => setState(() => _zona = clave)),
        );
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, right: 14),
            child: Row(children: [
              IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back, color: AppColors.text),
                tooltip: traducir('Volver'),
              ),
              const Expanded(
                child: CabeceraConFoto('Gimnasios',
                    subtitulo: 'Quién entrena dónde', foto: Escena.entreno, clave: 'gimnasios', baja: true),
              ),
            ]),
          ),
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(14, 8, 8, 6),
              children: [
                chip('', 'Todos'),
                for (final z in zonas) chip(z, z),
                if (todos.any((g) => !g.abierto)) chip('cerrados', 'Cerrados'),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              key: Key('lista_$_zona'),
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
              itemCount: l.length,
              itemBuilder: (_, i) => _fila(l[i]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _fila(GimnasioVivo g) {
    final m = widget.manager;
    final (String estado, Color color) = estadoDelGimnasio(g);
    final bool tuyo = m.tuCasa?.clave == g.clave;
    final List<Fighter> gente = m.genteDe(g);
    final Tecnico? t = m.entrenadorDeLaCasa(g);
    return OctaCard(
      key: Key('gim_${g.clave}'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
      border: tuyo ? AppTheme.skin.primary : null,
      onTap: () async {
        await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FichaDeGimnasio(manager: m, clave: g.clave)));
        if (mounted) setState(() {});
      },
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(_sinCiudad(g.nombre).toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 15.5)),
              const SizedBox(height: 2),
              Tx('${traducir(g.ciudad)}  ·  ${g.fundado}',
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            ]),
          ),
          const SizedBox(width: 8),
          TagChip(tuyo ? 'Entrenas aquí' : estado, color: tuyo ? AppTheme.skin.ink : color),
        ]),
        const SizedBox(height: 9),
        MiniMeter(label: 'Prestigio', valor: '${g.hoy.round()}', fraccion: g.hoy / 100, color: color),
        const SizedBox(height: 7),
        Tx(
          [
            if (t != null) t.nombre,
            if (g.abierto) '${gente.length} ${traducir(gente.length == 1 ? 'peleador' : 'peleadores')}',
            if (g.campeones.isNotEmpty) '${g.campeones.length} ${traducir(g.campeones.length == 1 ? 'cinturón' : 'cinturones')}',
          ].join('  ·  '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTheme.body(size: 12, color: AppColors.silver),
        ),
      ]),
    );
  }
}

/// Un gimnasio, entero.
class FichaDeGimnasio extends StatefulWidget {
  final Manager manager;
  final String clave;
  const FichaDeGimnasio({super.key, required this.manager, required this.clave});

  @override
  State<FichaDeGimnasio> createState() => _FichaDeGimnasioState();
}

class _FichaDeGimnasioState extends State<FichaDeGimnasio> {
  bool _toda = false;

  Manager get m => widget.manager;

  @override
  Widget build(BuildContext context) {
    final GimnasioVivo g = m.gimnasiosDelMundo.casas[widget.clave]!;
    final Tecnico? t = m.entrenadorDeLaCasa(g);
    final (String estado, Color color) = estadoDelGimnasio(g);
    final List<Fighter> gente = m.genteDe(g);
    final List<(Hecho, String)> historia = m.historiaDe(g);
    final List<(int, int)> tuyos = m.tusAnosEn(g.clave);
    final bool aqui = m.tuCasa?.clave == g.clave;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.only(bottom: 20), children: [
              _cabecera(g),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                child: ColumnaPorPartes(alAbrir: 5, children: [
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    TagChip(estado, color: color),
                    TagChip(loQueSeEnsena(g.especialidad)),
                    TagChip(nombreDeFilosofia(g.filosofia)),
                  ]),
                  const SizedBox(height: 10),
                  Tx(queEsLaFilosofia(g.filosofia),
                      style: AppTheme.body(size: 13.5, color: AppColors.silver, height: 1.4).copyWith(fontStyle: FontStyle.italic)),
                  const SizedBox(height: 14),
                  PanelCard(etiqueta: 'Prestigio', icono: Icons.star_half, children: [
                    MiniMeter(label: 'Hoy', valor: '${g.hoy.round()}', fraccion: g.hoy / 100, color: color),
                    const SizedBox(height: 9),
                    MiniMeter(
                        label: 'En toda su historia', valor: '${g.siempre.round()}', fraccion: g.siempre / 100, color: AppColors.gold),
                    const SizedBox(height: 10),
                    Tx(_enUnaLinea(g), style: AppTheme.body(size: 12.5, color: AppColors.muted, height: 1.35)),
                  ]),
                  PanelCard(etiqueta: 'La casa', icono: Icons.home_work_outlined, children: [
                    _dato('Dinero', comoVaDeDinero(g), color: g.enApuros ? AppColors.danger : null),
                    _dato('Dueño', nombreDelDuenoDe(g)),
                    _dato('Lo abrió', '${g.fundador}, ${g.fundado}', literal: true),
                    if (g.abierto) _dato('Técnicos', '${g.tecnicos}', literal: true),
                    if (g.sedes > 0) _dato('Otras sedes', '${g.sedes}', literal: true),
                  ]),
                  if (g.abierto) _entrenador(g, t),
                  if (gente.isNotEmpty) _gente(g, gente),
                  if (g.campeones.isNotEmpty) _campeones(g),
                  if (tuyos.isNotEmpty)
                    PanelCard(
                      key: const Key('tusAnosAqui'),
                      etiqueta: 'Tú, aquí',
                      icono: Icons.person_pin_circle_outlined,
                      acento: AppTheme.skin.ink,
                      children: [
                        for (final (int desde, int hasta) in tuyos)
                          Tx(hasta == 0 ? 'Desde $desde, y sigues' : (desde == hasta ? 'Unos meses de $desde' : 'De $desde a $hasta'),
                              style: AppTheme.body(size: 13)),
                      ],
                    ),
                  if (historia.isNotEmpty) _historia(historia),
                ]),
              ),
            ]),
          ),
          if (_abajo(g, aqui) case final Widget w) Padding(padding: const EdgeInsets.fromLTRB(14, 6, 14, 12), child: w),
        ]),
      ),
    );
  }

  Widget _cabecera(GimnasioVivo g) => SizedBox(
        height: 172,
        child: Stack(fit: StackFit.expand, children: [
          FotoDeEscena(_fotoDe(g), g.clave.hashCode, color: g.abierto ? null : Colors.grey, alignment: const Alignment(0, -0.2)),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x66000000), Color(0x22000000), Color(0xE6000000), AppColors.bg],
                stops: [0, 0.35, 0.86, 1],
              ),
            ),
          ),
          Positioned(
            left: 4,
            top: 4,
            child: IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back, color: AppColors.text),
              tooltip: traducir('Volver'),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 8,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(_sinCiudad(g.nombre).toUpperCase(), maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 23)),
              Tx(
                  g.abierto
                      ? '${traducir(g.ciudad)}  ·  ${traducir('Desde ${g.fundado}')}'
                      : '${traducir(g.ciudad)}  ·  ${g.fundado}-${g.cerrado ~/ 12}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(size: 12.5, color: AppColors.silver)),
            ]),
          ),
        ]),
      );

  /// Lo que se ve al comparar lo que es con lo que fue.
  String _enUnaLinea(GimnasioVivo g) => !g.abierto
      ? 'Ya no existe. Lo que se ganó allí, sí.'
      : g.enDecadencia
          ? 'Vive de lo que fue. La gente aún viene a ver las fotos de la pared.'
          : g.hoy >= 70
              ? 'De los que se citan cuando se habla de los mejores.'
              : g.hoy > g.siempre + 4
                  ? 'Nunca les había ido tan bien.'
                  : g.siempre >= 55
                      ? 'Tiene nombre, y lo mantiene.'
                      : 'Se conoce en la zona. Fuera, poco.';

  Widget _dato(String que, String valor, {Color? color, bool literal = false}) {
    final TextStyle estilo = AppTheme.body(size: 13, color: color ?? AppColors.text, weight: FontWeight.w600);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 92, child: Tx(que, style: AppTheme.body(size: 12.5, color: AppColors.muted))),
        Expanded(child: literal ? Text(valor, style: estilo) : Tx(valor, style: estilo)),
      ]),
    );
  }

  Widget _entrenador(GimnasioVivo g, Tecnico? t) => PanelCard(
        etiqueta: 'Quien entrena',
        icono: Icons.sports,
        children: t == null
            ? [Tx('Buscan a alguien. Mientras, cada uno se apaña.', style: AppTheme.body(size: 13, color: AppColors.muted))]
            : [
                Row(children: [
                  CaraDePersona(t.nombre, tam: 48, color: AppTheme.skin.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t.nombre, style: AppTheme.body(size: 14.5, weight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Tx('${m.year - t.nacio} ${traducir('años')}', style: AppTheme.body(size: 12, color: AppColors.muted)),
                    ]),
                  ),
                ]),
                const SizedBox(height: 9),
                Tx(quienFue(t), style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.35)),
                const SizedBox(height: 5),
                Tx(comoEnsena(t), style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.35)),
              ],
      );

  Widget _gente(GimnasioVivo g, List<Fighter> gente) {
    final int ver = _toda ? gente.length : 7;
    return PanelCard(etiqueta: 'Entrenan allí', icono: Icons.groups, extra: '${gente.length}', children: [
      for (final f in gente.take(ver))
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(f.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 13, weight: m.companeros.contains(f.name) ? FontWeight.w800 : FontWeight.w600)),
                if (m.companeros.contains(f.name))
                  Tx('Entrena contigo', style: AppTheme.body(size: 11, color: AppTheme.skin.ink)),
              ]),
            ),
            const SizedBox(width: 8),
            Tx(_queEs(f), style: AppTheme.body(size: 11.5, color: f.rank == 0 ? AppColors.gold : AppColors.muted)),
          ]),
        ),
      if (gente.length > 7) ...[
        const SizedBox(height: 6),
        GhostButton(
          key: const Key('verATodos'),
          label: _toda ? 'VER MENOS' : 'VER A TODOS',
          height: 40,
          onPressed: () => setState(() => _toda = !_toda),
        ),
      ],
    ]);
  }

  String _queEs(Fighter f) {
    final String? acr = ligaDeEtiqueta(f.leagueTag);
    final String liga = m.siglasDeLaLiga(acr);
    return f.rank == 0
        ? '${traducir('Campeón')} $liga'
        : f.rank <= 15
            ? '#${f.rank} $liga'
            : '$liga ${f.wins}-${f.losses}';
  }

  Widget _campeones(GimnasioVivo g) => PanelCard(
        key: const Key('campeonesDelGimnasio'),
        etiqueta: 'Campeones de la casa',
        icono: Icons.emoji_events,
        acento: AppColors.gold,
        extra: '${g.campeones.length}',
        children: [
          for (final (int id, int cuando, String org) in g.campeones.reversed.take(8))
            if (m.nombreDeId(id) case final String n when n.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(children: [
                  Expanded(child: Tx(n, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 13, weight: FontWeight.w600))),
                  const SizedBox(width: 8),
                  Text('${m.siglasDeLaLiga(org)}, ${cuando ~/ 12}', style: AppTheme.body(size: 11.5, color: AppColors.gold)),
                ]),
              ),
        ],
      );

  Widget _historia(List<(Hecho, String)> l) => PanelCard(
        key: const Key('historiaDelGimnasio'),
        etiqueta: 'Lo que ha pasado',
        icono: Icons.history,
        children: [
          for (final (Hecho h, String t) in l.take(14))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(width: 44, child: Text('${h.ano}', style: AppTheme.stat(size: 13, color: AppColors.muted))),
                Expanded(child: Tx(t, style: AppTheme.body(size: 12.5, height: 1.3))),
              ]),
            ),
        ],
      );

  /// Entrenar allí, o por qué no se puede.
  Widget? _abajo(GimnasioVivo g, bool aqui) {
    if (!g.abierto || m.isRetired || m.playerGym != null || m.entrenador != null || m.mesesLejos > 0) return null;
    final Gym? gym = m.gymPorClave(g.clave);
    if (gym == null || aqui) return null;
    Widget no(String porque) => Tx(porque, textAlign: TextAlign.center, style: AppTheme.body(size: 12.5, color: AppColors.muted));
    if (m.teVetan(gym)) return no('No te dejan entrar.');
    if (m.quedaLejos(gym)) return no('Queda a horas de tu casa.');
    if (m.currentFighter.reputation < gym.minReputation) return no('Aún no te abren la puerta: les falta oír hablar de ti.');
    final int cuota = m.cuotaDe(gym);
    final String? noTeMudas = m.porQueNoPuedesIr(gym);
    if (noTeMudas != null) return no(noTeMudas);
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (m.teMudasPor(gym))
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: no('Te mudarás a ${m.baseDelGimnasio(gym)!.ciudad}. Mudanza: ${fmtDinero(m.costeDeIrA(gym))}'),
        ),
      CtaButton(
        key: const Key('entrenarAqui'),
        label: 'ENTRENAR AQUÍ',
        icon: Icons.fitness_center,
        height: 52,
        onPressed: () {
          sfx(Sfx.confirm);
          String dicho = '';
          setState(() => dicho = m.entrenarEn(gym));
          avisar(context, dicho);
        },
      ),
      const SizedBox(height: 5),
      Tx(cuota > 0 ? '${fmtDinero(cuota)}/mes' : 'Sin cuota',
          textAlign: TextAlign.center, style: AppTheme.body(size: 12, color: AppColors.muted)),
    ]);
  }
}
