// Hablar con quien organiza y firmar en otro deporte: la misma pieza en la app
// Deportes y, si vives de ello, en el Inicio (con su cartel, como una oferta de
// la jaula). Lo que pasa, en lib/deportes_de_la_partida.dart.
import 'package:flutter/material.dart';

import '../carrera_deportes.dart';
import '../casa_screen.dart' show hablarConTuCasa, lineasDeLaCasa;
import '../casas.dart';
import '../deportes_de_la_partida.dart';
import '../deportes_screen.dart' show iconoDeDeporte;
import '../deportistas.dart';
import '../disciplinas.dart';
import '../manager.dart';
import '../permisos.dart';
import '../random_events.dart' show enDolares;
import '../theme/app_theme.dart';
import '../traduccion/traducir.dart';
import '../tu_casa.dart';
import 'imagenes_apps.dart';
import 'kit.dart';
import 'tx.dart';

typedef HacerEnDeporte = void Function(String Function() que, IconData icono);
typedef PreguntarEnDeporte = Future<void> Function(String titulo, String texto, String si, String Function() que, {bool peligro});

Future<bool> seguroDelDeporte(BuildContext context, String titulo, String texto, String si, {bool peligro = false}) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Tx(titulo),
        content: SingleChildScrollView(child: Tx(texto)),
        actions: [
          BotonesDeDialogo(
              claveSi: const Key('siDelDeporte'), si: si, peligro: peligro, alSi: () => Navigator.of(ctx).pop(true), no: 'AHORA NO', alNo: () => Navigator.of(ctx).pop(false)),
        ],
      ),
    ) ??
    false;

/// Apuntarse, si se entra pagando, o elegir quién habla por ti.
Future<void> hablarConEllos(BuildContext context, Manager m, OrgDeporte o, HacerEnDeporte alHacer, {void Function(Solicitud)? alHaber}) async {
  if (m.loLlevaTuCasa(o)) return hablarConTuCasa(context, m, o, alHacer);
  Via? v = Via.tu;
  if (o.criterio != Acceso.abierta) {
    final String? quien = m.contactoEn(o.deporte);
    v = await showDialog<Via>(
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
  }
  if (v == null || !context.mounted) return;
  alHacer(() {
    final s = m.buscarEn(o, v!);
    alHaber?.call(s);
    return s.propuesta != null
        ? 'Hay sitio. Mira las condiciones antes de firmar.'
        : s.estado == EstadoDeSolicitud.rechazada
            ? s.dicen
            : 'Enviado. Contestarán cuando contesten.';
  }, Icons.forum);
}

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

/// Una conversación abierta: lo que dicen, la propuesta y qué contestas.
class ConversacionDeporte extends StatelessWidget {
  final Manager m;
  final Solicitud s;
  final HacerEnDeporte alHacer;
  final PreguntarEnDeporte alPreguntar;

  /// En Inicio: el combate, con su cartel, y se acepta o se rechaza ahí mismo.
  final bool enInicio;
  const ConversacionDeporte({super.key, required this.m, required this.s, required this.alHacer, required this.alPreguntar, this.enInicio = false});

  @override
  Widget build(BuildContext context) {
    final o = orgDeDeporte(s.org)!;
    final x = disciplina(o.deporte);
    final p = s.propuesta;
    final bool torneo = !o.porVeladas && (p == null || p.rivalId == 0);
    final Atleta? a = p == null ? null : m.mundoDeDeportes.porId(p.rivalId);
    final bool cartel = enInicio && p != null && !torneo && a != null;
    final Widget dejarlo = GhostButton(
        key: Key('dejar_${o.clave}'),
        label: enInicio && p != null ? 'Rechazar' : 'Dejarlo estar',
        icon: Icons.close,
        onPressed: () => alHacer(() {
              m.dejarDeHablar(s);
              return 'Les dices que no. Lo entienden.';
            }, Icons.close));
    final String mientras = p != null && p.tipo.esDeCambio
        ? p.tipo.texto
        : m.scheduledFight != null
            ? 'Tendrás dos fechas: si sales tocado de la primera, la segunda se cae.'
            : 'Hasta entonces no puedes pelear en la jaula.';
    final Widget? firmar = p == null || m.trabaParaFirmar(s) != null
        ? null
        : CtaButton(
            key: Key('firmar_${o.clave}'),
            label: enInicio ? (torneo ? 'Apuntarte' : 'Aceptar') : 'Firmar',
            icon: Icons.edit,
            onPressed: () => enInicio
                ? alHacer(() => m.firmarPropuesta(s), Icons.edit)
                : alPreguntar(
                    '¿Firmas con ${o.nombre}?',
                    torneo
                        ? 'Es un torneo de un día, dentro de ${p.dentroDe * 2} días. $mientras'
                        : 'Contra ${p.rival}, dentro de ${p.dentroDe * 2} días. $mientras Si pierdes, no cuenta en tu récord de MMA, pero lo ve todo el mundo.',
                    'FIRMAR',
                    () => m.firmarPropuesta(s)));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (cartel)
        FightPoster(
          tu: m.comoTePresentas(o.deporte),
          rival: m.comoRival(a),
          cabecera: '${traducir('Oferta de combate')}  ·  ${o.nombre}',
          pie: '${fmtDinero(p.bolsa)}  ·  ${traducir('Dentro de ${p.dentroDe * 2} días')}',
          trailing: p.titulo ? const TagChip('Por el título', color: AppColors.gold, icono: Icons.workspace_premium) : null,
        ),
      PanelCard(
          key: Key('hablas_${o.clave}'),
          etiqueta: o.nombre,
          icono: iconoDeDeporte(o.deporte),
          extra: o.escalon,
          acento: p != null ? AppColors.gold : null,
          foto: p != null && !cartel ? Escena.firma : null,
          fotoClave: o.clave,
          children: [
            Tx('${x.nombre}  ·  ${enInicio && p != null ? (torneo ? 'Tienes sitio en el cuadro' : 'Te quieren en el cartel') : s.estado.titulo}',
                style: AppTheme.body(size: 13.5, weight: FontWeight.w700)),
            if (s.dicen.isNotEmpty) _nota(s.dicen, arriba: 3),
            if (p != null) ..._condiciones(p, o, x, a, torneo, cartel),
            if (p == null && s.estado == EstadoDeSolicitud.enviada && enInicio) _nota('Has escrito. Contestarán cuando contesten.', arriba: 2),
            if (s.estado == EstadoDeSolicitud.prueba) ...[
              const SizedBox(height: 10),
              CtaButton(key: Key('prueba_${o.clave}'), label: 'Ir a la prueba', icon: Icons.directions_run, onPressed: () => alHacer(() => m.hacerLaPrueba(s), Icons.directions_run)),
            ],
            const SizedBox(height: 10),
            if (enInicio && firmar != null)
              Row(children: [Expanded(child: dejarlo), const SizedBox(width: 10), Expanded(child: firmar)])
            else ...[
              if (firmar != null) ...[firmar, const SizedBox(height: 8)],
              dejarlo,
            ],
            if (p != null && firmar != null && m.loQueDiceLaFederacion(o) != null) ...[
              _nota('La federación de judo no te da permiso: ${m.loQueDiceLaFederacion(o)}', color: AppColors.warning),
              const SizedBox(height: 6),
              GhostButton(
                  key: Key('irIgual_${o.clave}'),
                  label: 'Ir sin su permiso',
                  icon: Icons.report,
                  onPressed: () => alPreguntar('¿Ir sin permiso?', 'Se van a enterar. Te suspenden en judo una buena temporada, y si había unos Juegos en medio, también los pierdes.', 'IR IGUAL',
                      () => m.firmarPropuesta(s, aunqueSea: true),
                      peligro: true)),
            ],
          ]),
    ]);
  }

  List<Widget> _condiciones(PropuestaDeporte p, OrgDeporte o, Disciplina x, Atleta? a, bool torneo, bool cartel) {
    final q = m.loQueQueda(o, p.bolsa);
    final String? traba = m.trabaParaFirmar(s);
    final piden = m.loQuePuedesPedir(s);
    return [
      if (p.titulo && a != null)
        if (m.tambienEnJuego(o, x.categoriaPara(m.currentFighter.weightClass), a.id) case final List<OrgDeporte> l when l.isNotEmpty)
          _nota('También en juego: ${l.map((y) => y.nombre).join(', ')}.', color: AppColors.gold),
      const SizedBox(height: 8),
      if (cartel && a != null) ...[
        if (x.ring != null) TaleOfTheTape(tu: m.comoTePresentas(o.deporte), rival: m.comoRival(a), compacta: true, dePie: true),
        const SizedBox(height: 6),
        _nota('Para ti: ${traducir(m.comoTeQueda(o)).toLowerCase()}.', arriba: 0, color: AppColors.muted),
      ] else if (!torneo && p.rival.isNotEmpty)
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
      if (p.titulo && !torneo && !cartel)
        const Padding(padding: EdgeInsets.only(top: 6), child: Align(alignment: Alignment.centerLeft, child: TagChip('POR EL CINTURÓN', color: AppColors.gold, icono: Icons.workspace_premium))),
      const SizedBox(height: 6),
      _dato('Fecha', 'Dentro de ${p.dentroDe * 2} días'),
      if (torneo) ...[
        _dato('Dónde', m.sedeDe(o, dentroDe: p.dentroDe).nombre),
        _dato('Tu categoría', x.nombreDeCategoria(x.categoriaPara(m.currentFighter.weightClass))),
        _dato('El oro paga', enDolares(o.paga)),
        if (o.inscripcion > 0) _dato('La inscripción', m.pagaElClub(o) ? 'La paga tu club' : enDolares(o.inscripcion)),
      ] else ...[
        if (x.ring != null) _dato('Se pelea a', '${o.asaltos(titulo: p.titulo)} asaltos'),
        if (o.sinJueces) _nota('Aquí no hay jueces: si los dos acabáis de pie, es empate.', arriba: 2),
        _dato('La bolsa', enDolares(p.bolsa)),
        if (q.promotora > 0) _dato('Se queda tu promotora', enDolares(q.promotora), color: AppColors.warning),
        if (q.representante > 0) _dato('Se queda tu representante', enDolares(q.representante)),
        _dato('Te queda', enDolares(q.neto), color: AppColors.gold),
        if (p.prima > 0) _dato('Si ganas, además', enDolares(p.prima)),
        _dato('Firmas', p.combates == 1 ? 'Uno y ya' : '${p.combates} combates'),
        if (p.tipo != TipoDeContrato.serie) ...[
          _dato('Qué contrato es', p.tipo.titulo),
          _nota(p.tipo.texto, arriba: 2, color: AppColors.muted),
        ],
        if (p.exclusiva) _nota('En exclusiva: mientras dure, este deporte solo con ellos.', arriba: 2, color: AppColors.warning),
      ],
      if (m.scheduledFight != null && m.cabeOtraFecha(o) && !p.tipo.esDeCambio) ...[
        const SizedBox(height: 10),
        Tx('¿Caben las dos?', style: AppTheme.label(size: 12, color: AppColors.muted)),
        lineasDeLaCasa(m.analizarLasFechas(o, p.dentroDe)),
      ],
      if (piden.isNotEmpty) ...[
        const SizedBox(height: 8),
        Tx('Pedir', style: AppTheme.label(size: 12, color: AppColors.muted)),
        const SizedBox(height: 4),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final x in piden) ChipCinta(x.titulo, key: Key('pide_${o.clave}_${x.name}'), elegida: false, onTap: () => alHacer(() => m.pedir(s, x), Icons.forum)),
        ]),
      ],
      if (traba != null) _nota(traba, arriba: 10, color: AppColors.warning),
    ];
  }
}
