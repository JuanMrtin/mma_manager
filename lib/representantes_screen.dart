// Los representantes, en pantalla: quién hay, cómo trabaja cada uno, a quién
// lleva y si se sentaría contigo; y la mesa, donde se habla de porcentajes, de
// meses y de lo que te promete. Aquí solo se pinta: las reglas están en
// lib/representantes.dart y lib/representantes_de_la_partida.dart.
import 'package:flutter/material.dart';

import 'archivo.dart';
import 'fighter.dart';
import 'gimnasios_de_la_partida.dart';
import 'manager.dart';
import 'random_events.dart' show enDolares;
import 'representantes.dart';
import 'representantes_de_la_partida.dart';
import 'sfx_service.dart';
import 'theme/app_theme.dart';
import 'traduccion/traducir.dart';
import 'widgets/desplazar.dart';
import 'widgets/imagenes_apps.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';
import 'world_sim.dart';
import 'widgets/por_partes.dart';

Color colorDelInteres(Interes i) => switch (i) {
      Interes.no => AppColors.muted,
      Interes.escucha => AppColors.silver,
      Interes.leGustas => AppColors.gold,
      Interes.teQuiere => AppColors.success,
    };

Widget _dato(String que, String valor, {Color? color, bool literal = false}) {
  final TextStyle estilo = AppTheme.body(size: 13, color: color ?? AppColors.text, weight: FontWeight.w600);
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 104, child: Tx(que, style: AppTheme.body(size: 12.5, color: AppColors.muted))),
      Expanded(child: literal ? Text(valor, style: estilo) : Tx(valor, style: estilo)),
    ]),
  );
}

Widget _volver(BuildContext context) => IconButton(
      onPressed: () => Navigator.of(context).maybePop(),
      icon: const Icon(Icons.arrow_back, color: AppColors.text),
      tooltip: traducir('Volver'),
    );

class RepresentantesScreen extends StatefulWidget {
  final Manager manager;
  const RepresentantesScreen({super.key, required this.manager});

  @override
  State<RepresentantesScreen> createState() => _RepresentantesScreenState();
}

class _RepresentantesScreenState extends State<RepresentantesScreen> {
  String _ver = '';

  @override
  Widget build(BuildContext context) {
    final m = widget.manager;
    final bool peleas = !m.isRetired && !m.entrenando && m.isProfessional;
    final List<(Oficina, Interes)> todas = [
      for (final o in m.representantesDelMundo.oficinas.values)
        (o, peleas && o.abierta ? interesDe(m.loQueInteresasA(o).$1) : Interes.no),
    ]..sort((a, b) => b.$1.fama.compareTo(a.$1.fama));
    final l = [
      for (final x in todas)
        if (_ver == 'cerradas' ? !x.$1.abierta : x.$1.abierta && (_ver.isEmpty || x.$2 != Interes.no)) x,
    ];
    Widget chip(String clave, String texto) => Padding(
          padding: const EdgeInsets.only(right: 6),
          child: ChipCinta(texto, key: Key('ver_$clave'), elegida: _ver == clave, onTap: () => setState(() => _ver = clave)),
        );
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, right: 14),
            child: Row(children: [
              _volver(context),
              const Expanded(
                child: CabeceraConFoto('Representantes',
                    subtitulo: 'Quién lleva a quién', foto: Escena.firma, clave: 'representantes', baja: true),
              ),
            ]),
          ),
          SizedBox(
            height: 38,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 14), children: [
              chip('', 'Todos'),
              if (peleas) chip('escuchan', 'Te escuchan'),
              if (todas.any((x) => !x.$1.abierta)) chip('cerradas', 'Cerrados'),
            ]),
          ),
          Expanded(
            child: PistaDeMas(
              child: ListaPorPartes(padding: const EdgeInsets.fromLTRB(14, 10, 14, 24), children: [
                if (l.isEmpty) const EmptyNote(icono: Icons.phone_disabled, texto: 'Hoy no te cogería el teléfono ninguno. Gana y vuelve a mirar.'),
                for (final (Oficina o, Interes i) in l) _tarjeta(o, peleas ? i : null),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _tarjeta(Oficina o, Interes? i) {
    final m = widget.manager;
    final bool tuyo = m.agentContract?.agent.clave == o.clave;
    final Color color = tuyo ? AppTheme.skin.ink : i == null ? AppColors.silver : colorDelInteres(i);
    return OctaCard(
      key: Key('ofi_${o.clave}'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      border: tuyo ? AppTheme.skin.primary : null,
      onTap: () async {
        await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FichaDeRepresentante(manager: m, clave: o.clave)));
        if (mounted) setState(() {});
      },
      child: Row(children: [
        CaraDePersona(o.lleva, tam: 46, color: AppColors.gold),
        const SizedBox(width: 11),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(o.nombre.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 15)),
            const SizedBox(height: 2),
            Tx(
                [
                  if (o.lleva != o.nombre) o.lleva,
                  o.abierta ? '${o.clientes.length} ${traducir(o.clientes.length == 1 ? 'cliente' : 'clientes')}' : '${o.desde}-${o.cerrada ~/ 12}',
                ].join('  ·  '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            const SizedBox(height: 7),
            if (tuyo) TagChip('Es el tuyo', color: color) else if (!o.abierta) const TagChip('Cerrado', color: AppColors.muted) else if (i != null) TagChip(textoDelInteres(i), color: color),
          ]),
        ),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${o.comision}%', style: AppTheme.stat(size: 18)),
          Tx('Comisión'.toUpperCase(), style: AppTheme.label(size: 8.5)),
        ]),
      ]),
    );
  }
}

/// Uno, entero.
class FichaDeRepresentante extends StatefulWidget {
  final Manager manager;
  final String clave;
  const FichaDeRepresentante({super.key, required this.manager, required this.clave});

  @override
  State<FichaDeRepresentante> createState() => _FichaDeRepresentanteState();
}

class _FichaDeRepresentanteState extends State<FichaDeRepresentante> {
  bool _todos = false;
  Manager get m => widget.manager;

  @override
  Widget build(BuildContext context) {
    final Oficina o = m.representantesDelMundo.oficinas[widget.clave]!;
    final List<Fighter> suyos = m.clientesDe(o);
    final bool tuyo = m.agentContract?.agent.clave == o.clave;
    final bool peleas = !m.isRetired && !m.entrenando;
    final (int v, List<String> porque) = o.abierta && peleas && !tuyo ? m.loQueInteresasA(o) : (0, const <String>[]);
    final List<(Hecho, String)> historia = m.historiaDeLaOficina(o);
    final ConTuAgente? vuestro = tuyo ? m.conTuAgente : m.representantes.antes[o.clave];
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(14, 6, 14, 20), children: [
              Align(alignment: Alignment.centerLeft, child: _volver(context)),
              Row(children: [
                CaraDePersona(o.lleva, tam: 78, color: AppColors.gold),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tx(o.nombre.toUpperCase(), maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 21)),
                    const SizedBox(height: 3),
                    Tx('${o.lleva}  ·  ${m.year - o.nacio} ${traducir('años')}',
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 12.5, color: AppColors.silver)),
                  ]),
                ),
              ]),
              const SizedBox(height: 12),
              Wrap(spacing: 6, runSpacing: 6, children: [
                TagChip(comoSeLeConoce(o.caracter), color: AppColors.gold),
                TagChip(nombreDelMercado(o.mercado)),
                TagChip(o.sola ? 'Va por su cuenta' : 'Agencia'),
              ]),
              const SizedBox(height: 10),
              Tx(comoTrabaja(o.caracter),
                  style: AppTheme.body(size: 13.5, color: AppColors.silver, height: 1.4).copyWith(fontStyle: FontStyle.italic)),
              const SizedBox(height: 14),
              PanelCard(etiqueta: 'La oficina', icono: Icons.business_center, children: [
                MiniMeter(label: 'Nombre', valor: '${o.fama}', fraccion: o.fama / 100, color: AppColors.gold),
                const SizedBox(height: 8),
                _dato('Comisión', '${o.comision}%', literal: true),
                _dato('Lleva a', suyos.isEmpty ? 'Nadie, de momento' : '${suyos.length} ${suyos.length == 1 ? 'peleador' : 'peleadores'}',
                    color: o.clientes.length > o.plazas ? AppColors.warning : null),
                _dato('Desde', '${o.desde}', literal: true),
              ]),
              if (vuestro != null) _loVuestro(o, vuestro, tuyo),
              if (o.abierta && peleas && !tuyo && m.isProfessional)
                PanelCard(
                  key: const Key('loQueLeInteresas'),
                  etiqueta: 'Cómo te ve',
                  icono: Icons.hearing,
                  acento: colorDelInteres(interesDe(v)),
                  children: [
                    Tx(textoDelInteres(interesDe(v)),
                        style: AppTheme.body(size: 14.5, weight: FontWeight.w700, color: colorDelInteres(interesDe(v)))),
                    for (final x in porque)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Tx(x, style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.3)),
                      ),
                  ],
                ),
              if (suyos.isNotEmpty) _clientes(suyos),
              if (historia.isNotEmpty)
                PanelCard(
                  key: const Key('historiaDeLaOficina'),
                  etiqueta: 'Lo que ha pasado',
                  icono: Icons.history,
                  children: [
                    for (final (Hecho h, String t) in historia.take(12))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          SizedBox(width: 44, child: Text('${h.ano}', style: AppTheme.stat(size: 13, color: AppColors.muted))),
                          Expanded(child: Tx(t, style: AppTheme.body(size: 12.5, height: 1.3))),
                        ]),
                      ),
                  ],
                ),
            ]),
          ),
          if (_abajo(o, tuyo, peleas) case final Widget w) Padding(padding: const EdgeInsets.fromLTRB(14, 6, 14, 12), child: w),
        ]),
      ),
    );
  }

  Widget _loVuestro(Oficina o, ConTuAgente c, bool ahora) => PanelCard(
        key: const Key('loVuestro'),
        etiqueta: ahora ? 'Lo vuestro' : 'Lo que fue lo vuestro',
        icono: Icons.handshake,
        acento: AppTheme.skin.ink,
        children: [
          Tx(m.resumenDe(c), style: AppTheme.body(size: 13)),
          const SizedBox(height: 4),
          Tx(textoDeLaConfianza(c.confianza), style: AppTheme.body(size: 12.5, color: AppColors.silver)),
          if (c.cumplidas + c.falladas > 0) ...[
            const SizedBox(height: 6),
            _dato('Promesas', '${c.cumplidas} de ${c.cumplidas + c.falladas} cumplidas'),
          ],
          _dato('Se ha llevado', fmtDinero(c.cobrado), literal: true),
          if (c.traido > 0) _dato('Ha sacado de más', fmtDinero(c.traido), literal: true),
        ],
      );

  Widget _clientes(List<Fighter> l) => PanelCard(etiqueta: 'A quién lleva', icono: Icons.groups, extra: '${l.length}', children: [
        for (final f in l.take(_todos ? l.length : 6))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              Expanded(
                child: Tx(f.name,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 13, weight: FontWeight.w600)),
              ),
              const SizedBox(width: 8),
              Tx(_queEs(f), style: AppTheme.body(size: 11.5, color: f.rank == 0 ? AppColors.gold : AppColors.muted)),
            ]),
          ),
        if (l.length > 6) ...[
          const SizedBox(height: 6),
          GhostButton(
            key: const Key('verClientes'),
            label: _todos ? 'VER MENOS' : 'VER A TODOS',
            height: 40,
            onPressed: () => setState(() => _todos = !_todos),
          ),
        ],
      ]);

  String _queEs(Fighter f) {
    final String liga = m.siglasDeLaLiga(ligaDeEtiqueta(f.leagueTag));
    return f.rank == 0
        ? '${traducir('Campeón')} $liga'
        : f.rank <= 15
            ? '#${f.rank} $liga'
            : '$liga ${f.wins}-${f.losses}';
  }

  Widget? _abajo(Oficina o, bool tuyo, bool peleas) {
    if (!peleas || tuyo || !o.abierta) return null;
    final String? no = m.porQueNoLeLlamas(o);
    if (no != null) return Tx(no, textAlign: TextAlign.center, style: AppTheme.body(size: 12.5, color: AppColors.muted));
    final int multa = m.multaDelAgente;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      CtaButton(
        key: const Key('sentarteCon'),
        label: 'Sentarte a hablar',
        icon: Icons.local_cafe,
        onPressed: () async {
          final MesaDeAgente? mesa = m.sentarteCon(o);
          if (mesa == null) return;
          await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => MesaConElAgente(manager: m, mesa: mesa)));
          if (mounted) setState(() {});
        },
      ),
      if (m.agentContract != null) ...[
        const SizedBox(height: 6),
        Tx(
            multa > 0
                ? 'Si firmas, dejas a ${m.currentAgent.name}. Irte te cuesta ${enDolares(multa)}.'
                : 'Si firmas, dejas a ${m.currentAgent.name}.',
            textAlign: TextAlign.center,
            style: AppTheme.body(size: 11.5, color: AppColors.muted)),
      ],
    ]);
  }
}

/// La charla: lo que pide, lo que le pides y lo que te dice.
class MesaConElAgente extends StatefulWidget {
  final Manager manager;
  final MesaDeAgente mesa;
  const MesaConElAgente({super.key, required this.manager, required this.mesa});

  @override
  State<MesaConElAgente> createState() => _MesaConElAgenteState();
}

class _MesaConElAgenteState extends State<MesaConElAgente> {
  late TratoDeAgente _tuyo = widget.mesa.pide.copia();
  bool _cerrada = false;
  String _final = '';

  MesaDeAgente get mesa => widget.mesa;
  Oficina get o => mesa.oficina;

  void _cierra() {
    if (_cerrada) return;
    _cerrada = true;
    _final = widget.manager.cerrarLaMesaCon(mesa);
  }

  void _propon(TratoDeAgente t) => setState(() {
        mesa.proponer(t);
        _tuyo = mesa.pide.copia();
        if (mesa.estado != EstadoDeLaMesa.abierta) _cierra();
      });

  String _enUnaLinea(TratoDeAgente t) => [
        '${t.comision}%',
        '${t.meses} ${traducir('meses')}',
        if (t.alcance == Alcance.peleasYMarcas) traducir('y las marcas'),
        if (t.multa) traducir('irse antes se paga'),
        if (t.promesa != PromesaDeAgente.ninguna) traducir(nombreDeLaPromesa(t.promesa)),
      ].join('  ·  ');

  @override
  Widget build(BuildContext context) {
    final bool abierta = mesa.estado == EstadoDeLaMesa.abierta;
    return PopScope(
      // Levantarse sin firmar también cuenta: no te coge el teléfono en meses.
      onPopInvokedWithResult: (_, _) => _cierra(),
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          child: Column(children: [
            Expanded(
              child: ListView(padding: const EdgeInsets.fromLTRB(14, 6, 14, 16), children: [
                Align(alignment: Alignment.centerLeft, child: _volver(context)),
                const CabeceraConFoto('Dos cafés y un papel', foto: Escena.firma, clave: 'mesaDeAgente', baja: true),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  CaraDePersona(o.lleva, tam: 54, color: AppColors.gold),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(o.lleva, style: AppTheme.body(size: 15, weight: FontWeight.w700)),
                      const SizedBox(height: 3),
                      Tx(
                        mesa.dicho.isEmpty ? '«Esto es lo que hay. Dime tú.»' : mesa.dicho.last,
                        key: const Key('loQueDiceElAgente'),
                        style: AppTheme.body(size: 13.5, color: AppColors.silver, height: 1.35).copyWith(fontStyle: FontStyle.italic),
                      ),
                    ]),
                  ),
                ]),
                const SizedBox(height: 14),
                PanelCard(
                  etiqueta: mesa.estado == EstadoDeLaMesa.firmada ? 'Lo firmado' : 'Lo que pide',
                  icono: Icons.description,
                  acento: AppColors.gold,
                  children: [Tx(_enUnaLinea(mesa.pide), style: AppTheme.body(size: 14, weight: FontWeight.w700, height: 1.35))],
                ),
                if (abierta) _loTuyo() else Tx(_final, key: const Key('finalDeLaMesa'), textAlign: TextAlign.center, style: AppTheme.body(size: 14, weight: FontWeight.w600)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
              child: abierta
                  ? Row(children: [
                      Expanded(
                        child: GhostButton(
                          key: const Key('aceptarLoQuePide'),
                          label: 'Aceptar lo suyo',
                          height: 54,
                          onPressed: () {
                            Haptics.confirma();
                            setState(() {
                              mesa.estado = EstadoDeLaMesa.firmada;
                              _cierra();
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CtaButton(
                          key: const Key('proponerAlAgente'),
                          label: 'Proponer',
                          height: 54,
                          onPressed: () => _propon(_tuyo.copia()),
                        ),
                      ),
                    ])
                  : CtaButton(key: const Key('levantarte'), label: 'Levantarte', onPressed: () => Navigator.of(context).maybePop()),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _fila(String que, Widget control) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Expanded(child: Tx(que, style: AppTheme.body(size: 13.5))),
          const SizedBox(width: 10),
          control,
        ]),
      );

  Widget _loTuyo() => PanelCard(
        etiqueta: 'Lo que le propones',
        icono: Icons.edit_note,
        acento: AppTheme.skin.ink,
        extra: mesa.quedan == 1 ? 'Última' : '${mesa.quedan} vueltas',
        children: [
          _fila(
            'Comisión',
            Contador(
              valor: '${_tuyo.comision}%',
              claveMenos: const Key('menosComision'),
              claveMas: const Key('masComision'),
              alMenos: _tuyo.comision > mesa.comisionMinima ? () => setState(() => _tuyo.comision--) : null,
              alMas: _tuyo.comision < mesa.comisionMaxima ? () => setState(() => _tuyo.comision++) : null,
            ),
          ),
          _fila(
            'Meses',
            Contador(
              valor: '${_tuyo.meses}',
              claveMenos: const Key('menosMeses'),
              claveMas: const Key('masMeses'),
              alMenos: _tuyo.meses > 6 ? () => setState(() => _tuyo.meses -= 6) : null,
              alMas: _tuyo.meses < 36 ? () => setState(() => _tuyo.meses += 6) : null,
            ),
          ),
          _fila(
            'Que lleve también las marcas',
            Interruptor(
              key: const Key('lasMarcas'),
              value: _tuyo.alcance == Alcance.peleasYMarcas,
              onChanged: (x) => setState(() => _tuyo.alcance = x ? Alcance.peleasYMarcas : Alcance.peleas),
            ),
          ),
          _fila(
            'Pagar si te vas antes',
            Interruptor(key: const Key('laMulta'), value: _tuyo.multa, onChanged: (x) => setState(() => _tuyo.multa = x)),
          ),
          const SizedBox(height: 8),
          Tx('Que te prometa'.toUpperCase(), style: AppTheme.label(size: 10)),
          const SizedBox(height: 7),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final p in PromesaDeAgente.values)
              ChipCinta(nombreDeLaPromesa(p),
                  key: Key('promesa_${p.name}'), elegida: _tuyo.promesa == p, onTap: () => setState(() => _tuyo.promesa = p)),
          ]),
        ],
      );
}
