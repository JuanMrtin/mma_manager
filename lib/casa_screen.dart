// Tu promotora y sus otras disciplinas, en pantalla: lo que tienes firmado con
// ella, tus fechas, lo que le has pedido y cada modalidad que organiza, con la
// mesa para hablarlo. Lo que pasa, en lib/tu_casa.dart.
import 'package:flutter/material.dart';

import 'casas.dart';
import 'deportes_de_la_partida.dart';
import 'deportes_screen.dart' show iconoDeDeporte;
import 'disciplinas.dart';
import 'league.dart';
import 'manager.dart';
import 'memoria.dart';
import 'random_events.dart' show enDolares;
import 'realismo_config.dart';
import 'theme/app_theme.dart';
import 'traduccion/traducir.dart';
import 'tu_casa.dart';
import 'tu_gente.dart';
import 'vitrina_screen.dart' show CabeceraDeHistoria;
import 'vivir_del_deporte.dart';
import 'widgets/aviso_movil.dart';
import 'widgets/imagenes_apps.dart';
import 'widgets/kit.dart';
import 'widgets/ofertas_de_deporte.dart';
import 'widgets/tx.dart';

IconData iconoDeLoQuePides(PideALaCasa q) => switch (q) {
      PideALaCasa.perfil => Icons.person_search,
      PideALaCasa.especial => Icons.looks_one,
      PideALaCasa.dos => Icons.join_full,
      PideALaCasa.aparte => Icons.note_add,
      PideALaCasa.cambio => Icons.swap_horiz,
    };

/// La fila que lleva aquí, si tu promotora organiza algo más.
Widget filaDeTuCasa(BuildContext context, Manager m, {VoidCallback? alVolver}) {
  final CasaDeDeportes? c = m.laCasa;
  if (c == null || m.modoDeDeportes == Modo.apagado) return const SizedBox.shrink();
  final int papeles = m.losDeportes.abiertas.where((s) => s.pide != null && s.propuesta != null).length;
  return FilaLinea(
    key: const Key('verTuCasa'),
    titulo: 'Hablar con ${m.nombreDeLaCasa(c)}',
    detalle: papeles > 0 ? 'Hay un papel encima de la mesa' : 'Sus otras disciplinas y lo que puedes pedir',
    icono: Icons.forum,
    margin: const EdgeInsets.only(bottom: 10),
    onTap: () async {
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CasaScreen(manager: m)));
      alVolver?.call();
    },
  );
}

/// Lo que hay que saber de una segunda fecha, o lo que mira la casa: una línea
/// por motivo, con hacia dónde empuja.
Widget lineasDeLaCasa(List<({String que, String hay, int va})> l) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final x in l)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(x.va > 0 ? Icons.arrow_upward : x.va < 0 ? Icons.arrow_downward : Icons.remove, size: 17, color: x.va > 0 ? AppColors.success : x.va < 0 ? AppColors.warning : AppColors.muted),
            const SizedBox(width: 8),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(x.que, style: AppTheme.body(size: 13.5, weight: FontWeight.w700)),
                Tx(x.hay, style: AppTheme.body(size: 13, color: AppColors.silver, height: 1.3)),
              ]),
            ),
          ]),
        ),
    ]);

/// La mesa: lo que van a mirar y lo que les pides.
Future<void> hablarConTuCasa(BuildContext context, Manager m, OrgDeporte o, HacerEnDeporte alHacer) async {
  final PideALaCasa? q = await showDialog<PideALaCasa>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Tx('Hablar de ${o.nombre}'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(shrinkWrap: true, children: [
          Tx('Lo que van a mirar', style: AppTheme.label(size: 12, color: AppColors.muted)),
          const SizedBox(height: 4),
          lineasDeLaCasa(m.loQueMiraLaCasa(o)),
          const SizedBox(height: 12),
          Tx('Qué les pides', style: AppTheme.label(size: 12, color: AppColors.muted)),
          const SizedBox(height: 6),
          for (final q in m.loQueSePuedePedir(o))
            () {
              final String? traba = m.trabaParaPedir(o, q);
              return FilaLinea(
                key: Key('casa_${q.name}'),
                titulo: q.titulo,
                detalle: traba ?? q.texto,
                icono: iconoDeLoQuePides(q),
                onTap: traba != null ? null : () => Navigator.of(ctx).pop(q),
              );
            }(),
        ]),
      ),
      actions: [GhostButton(label: 'Ahora no', onPressed: () => Navigator.of(ctx).pop())],
    ),
  );
  if (q == null || !context.mounted) return;
  alHacer(() {
    m.pedirALaCasa(o, q);
    return 'Se lo has dicho. Lo hablan entre ellos y te contestan en unos días.';
  }, Icons.forum);
}

class CasaScreen extends StatefulWidget {
  final Manager manager;
  const CasaScreen({super.key, required this.manager});

  @override
  State<CasaScreen> createState() => _CasaScreenState();
}

class _CasaScreenState extends State<CasaScreen> {
  Manager get m => widget.manager;

  @override
  void initState() {
    super.initState();
    m.abrirLosDeportes();
  }

  void _haz(String Function() que, IconData icono) {
    late String r;
    setState(() => r = que());
    if (r.isNotEmpty) avisar(context, r, app: m.laCasa == null ? 'Deportes' : m.nombreDeLaCasa(m.laCasa!), icono: icono, color: AppColors.gold);
  }

  Future<void> _seguro(String titulo, String texto, String si, String Function() que, {bool peligro = false}) async {
    if (await seguroDelDeporte(context, titulo, texto, si, peligro: peligro) && mounted) _haz(que, Icons.edit);
  }

  Widget _nota(String s, {double arriba = 6, Color color = AppColors.silver}) =>
      Padding(padding: EdgeInsets.only(top: arriba), child: Tx(s, style: AppTheme.body(size: 13, color: color, height: 1.35)));

  Widget _dato(String que, String valor, {Color color = AppColors.text}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 5, child: Tx(que, style: AppTheme.body(size: 13, color: AppColors.muted))),
          Expanded(flex: 6, child: Tx(valor, textAlign: TextAlign.end, style: AppTheme.body(size: 13, color: color, weight: FontWeight.w600))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final CasaDeDeportes? c = m.laCasa;
    final hablando = [for (final s in m.losDeportes.abiertas) if (s.pide != null) s];
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(children: [
          CabeceraDeHistoria(c == null ? 'Tu promotora' : m.nombreDeLaCasa(c), 'Una casa, varias disciplinas', Escena.firma, c?.clave ?? 'casa'),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(14, 6, 14, 24), children: [
              if (c == null)
                const OctaCard(child: EmptyNote(icono: Icons.work_off, texto: 'Ahora no tienes contrato con una promotora que organice más de una disciplina.'))
              else ...[
                _papeles(c),
                if (m.scheduledFight != null) _fechas(),
                for (final s in hablando) ConversacionDeporte(m: m, s: s, alHacer: _haz, alPreguntar: _seguro),
                for (final o in m.lasOtrasDeTuCasa) _disciplina(c, o),
                if (m.laJaulaDeTuCasa case final League l when m.loQueTeGuardan == null) _laJaula(l),
              ],
            ]),
          ),
        ]),
      ),
    );
  }

  /// Lo firmado con ellos, cada cosa con sus condiciones.
  Widget _papeles(CasaDeDeportes c) {
    final p = m.loQueTeGuardan;
    final suyos = [for (final f in m.deportesTocados) if (f.contrato != null && (c.orgs.contains(f.contrato!.org) || c.aliadas.contains(f.contrato!.org))) f];
    return PanelCard(key: const Key('tusPapeles'), etiqueta: 'Lo que tienes firmado', icono: Icons.description, children: [
      if (m.enLaJaulaDeTuCasa) ...[
        Tx('MMA', style: AppTheme.display(size: 17)),
        _dato('Te quedan', m.fightsLeftOnContract == 1 ? '1 pelea' : '${m.fightsLeftOnContract} peleas'),
        _dato('La bolsa', enDolares(m.currentContractPurse)),
      ],
      for (final (i, f) in suyos.indexed) ...[
        if (i > 0 || m.enLaJaulaDeTuCasa) const Divider(height: 18, color: AppColors.border),
        Tx(disciplina(f.deporte).nombre, style: AppTheme.display(size: 17)),
        _dato('Qué contrato es', f.contrato!.tipo.titulo),
        _dato('Combates que quedan', '${f.contrato!.quedan}'),
        _dato('Cada uno', enDolares(f.contrato!.bolsa)),
        _nota(f.contrato!.tipo.texto, arriba: 2, color: AppColors.muted),
      ],
      if (p != null) ...[
        const Divider(height: 18, color: AppColors.border),
        Tx('MMA, en pausa', style: AppTheme.display(size: 17)),
        _dato('Te guardan', p.peleas == 1 ? '1 pelea' : '${p.peleas} peleas'),
        _dato('Durante', _meses(kMesesEnPausa - (m.mesDeHoy - p.desde))),
        const SizedBox(height: 8),
        if (m.trabaParaCambiarte case final String t)
          _nota(t, arriba: 0, color: AppColors.muted)
        else
          GhostButton(
            key: const Key('volverALaJaula'),
            label: 'Volver a la jaula',
            icon: Icons.undo,
            onPressed: () => _seguro('¿Volver a la jaula?', 'Se acaba lo que tienes firmado aquí y retomas las peleas que dejaste en pausa. El puesto hay que ganarlo otra vez.', 'VOLVER', m.volverALaJaulaDeTuCasa),
          ),
      ],
    ]);
  }

  String _meses(int n) => n <= 1 ? 'Un mes más' : '$n meses más';

  Widget _fechas() {
    final sf = m.scheduledFight!, otra = m.segundaFecha;
    String que(ScheduledFight s) => s.boxeo ? orgDeDeporte(s.orgDeporte)?.nombre ?? 'Otro deporte' : 'MMA';
    Widget fecha(ScheduledFight s) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(que(s), style: AppTheme.body(size: 14, weight: FontWeight.w700)),
                if (!s.boxeo || s.atleta > 0) Tx('Contra ${s.opponent.name}', style: AppTheme.body(size: 12.5, color: AppColors.muted)),
              ]),
            ),
            const SizedBox(width: 8),
            Tx('En ${m.faltanPara(s) * 2} días', style: AppTheme.body(size: 13, color: AppColors.gold, weight: FontWeight.w700)),
          ]),
        );
    return PanelCard(key: const Key('tusFechas'), etiqueta: 'Tus fechas', icono: Icons.event, acento: AppColors.gold, children: [
      fecha(sf),
      if (otra != null) ...[
        const Divider(height: 14, color: AppColors.border),
        fecha(otra),
        _nota('Si sales tocado de la primera, la segunda se cae.', color: AppColors.muted),
      ],
    ]);
  }

  Widget _disciplina(CasaDeDeportes c, OrgDeporte o) {
    final x = disciplina(o.deporte);
    final f = m.losDeportes.siHay(m.idDe(m.currentFighter), o.deporte);
    final trono = m.mundoDeDeportes.trono(o.clave, x.categoriaPara(m.currentFighter.weightClass));
    final ultima = [for (final s in m.losDeportes.solicitudes) if (s.org == o.clave && s.pide != null && !s.estado.abierta && s.dice != null) s].firstOrNull;
    final bool hablando = m.losDeportes.abiertas.any((s) => s.org == o.clave);
    final String? traba = m.trabaDeSiempre(o);
    return PanelCard(
      key: Key('casa_${o.clave}'),
      etiqueta: o.nombre,
      icono: iconoDeDeporte(o.deporte),
      extra: c.aliadas.contains(o.clave) ? 'Aliada' : null,
      foto: Escena.golpe,
      fotoClave: o.deporte,
      children: [
        Tx(x.nombre, style: AppTheme.display(size: 18)),
        const SizedBox(height: 4),
        if (f != null && f.total > 0) _dato('Tu récord en esto', f.record),
        _dato('Para ti', m.comoTeQueda(o)),
        if (trono != null) _dato('Manda', m.nombreDeId(trono.id), color: AppColors.gold),
        _dato('En tu peso', m.sitioEn(o).texto),
        _dato('Paga, más o menos', '${enDolares(o.paga)} por combate'),
        if (c.aliadas.contains(o.clave)) _nota('Es una aliada: se prestan gente para una noche. Un contrato, aquí no.', color: AppColors.muted),
        if (ultima != null) ...[
          const Divider(height: 18, color: AppColors.border),
          Tx('${traducir(ultima.pide!.titulo)}: ${traducir(ultima.dice!.titulo).toLowerCase()}', style: AppTheme.body(size: 13, weight: FontWeight.w700)),
          _nota(ultima.dicen, arriba: 2, color: AppColors.muted),
        ],
        const SizedBox(height: 10),
        if (hablando)
          _nota('Ya estáis hablando de esto.', arriba: 0, color: AppColors.muted)
        else if (traba != null)
          _nota(traba, arriba: 0, color: AppColors.muted)
        else
          CtaButton(key: Key('hablarCasa_${o.clave}'), label: 'Hablarlo', icon: Icons.forum, onPressed: () => hablarConTuCasa(context, m, o, _haz)),
      ],
    );
  }

  Widget _laJaula(League l) => PanelCard(key: const Key('laJaulaDeTuCasa'), etiqueta: l.siglas, icono: Icons.sports_mma, foto: Escena.pabellon, fotoClave: l.acronym, children: [
        Tx('MMA', style: AppTheme.display(size: 18)),
        _nota('La jaula de la misma casa. Aquí ya te conocen, y eso abre la puerta; lo demás hay que saber hacerlo.', arriba: 2),
        const SizedBox(height: 10),
        if (m.universo.oferta != null)
          _nota('Ya tienes una oferta encima de la mesa.', arriba: 0, color: AppColors.gold)
        else
          CtaButton(key: const Key('pedirLaJaula'), label: 'Pedir una oportunidad', icon: Icons.sports_mma, onPressed: () => _haz(m.pedirLaJaulaDeTuCasa, Icons.sports_mma)),
      ]);
}
