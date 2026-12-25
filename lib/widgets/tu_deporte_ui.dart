// De qué vives y a dónde puedes ir: la tarjeta de tu deporte en Inicio, el panel
// de la app Deportes, lo que te deja tu contrato de la jaula y la mesa cuando te
// llama otro sitio. Aquí solo se pinta: lo que pasa, en lib/vivir_del_deporte.dart,
// lib/permisos.dart y lib/cambio_de_deporte.dart (test/universo_pantalla_test.dart).
import 'package:flutter/material.dart';

import '../cambio_de_deporte.dart';
import '../carrera_deportes.dart';
import '../deportes_de_la_partida.dart';
import '../deportes_screen.dart' show iconoDeDeporte;
import '../disciplinas.dart';
import '../familias.dart';
import '../fighter.dart' show kSubSkillNames;
import '../manager.dart';
import '../permisos.dart';
import '../random_events.dart' show enDolares;
import '../theme/app_theme.dart';
import '../transferencias.dart';
import '../traduccion/traducir.dart';
import '../universo.dart';
import '../vivir_del_deporte.dart';
import '../memoria.dart';
import 'anim.dart';
import 'aviso_movil.dart';
import 'imagenes_apps.dart';
import 'kit.dart';
import 'tx.dart';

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

String _lista(List<String> claves) => [for (final k in claves) traducir(kSubSkillNames[k] ?? k)].join(', ');

const List<String> kPrepararLaJaula = ['Nada', 'Una tarde a la semana', 'Media semana', 'Casi todo'];

/// En Inicio, sin fecha firmada: a quién esperas y a dónde ir ahora.
class TarjetaDeTuDeporte extends StatelessWidget {
  final Manager m;

  /// Apuntarte o hablar con ellos, sin salir de Inicio.
  final void Function(OrgDeporte) alIr;
  final VoidCallback alAbrir, alCambiar;
  const TarjetaDeTuDeporte({super.key, required this.m, required this.alIr, required this.alAbrir, required this.alCambiar});

  @override
  Widget build(BuildContext context) {
    final Deporte d = m.deportePrincipal!;
    final x = disciplina(d);
    final p = m.siguientePasoEn(d);
    final esperas = [for (final s in m.losDeportes.abiertas) if (s.propuesta == null && s.estado == EstadoDeSolicitud.enviada) orgDeDeporte(s.org)!.nombre];
    // Si lo que toca aún no se puede, lo mejor que haya mientras.
    final int falta = p == null ? 0 : m.cuantoFaltaPara(p.org);
    final otros = m.dondePuedesHoy(d).where((o) => o != p?.org);
    final OrgDeporte? ir = p != null && p.ya && falta <= kPronto
        ? p.org
        : otros.where((o) => m.cuantoFaltaPara(o) <= kPronto).firstOrNull ?? (p != null && p.ya ? p.org : otros.firstOrNull);
    final bool mientras = ir != null && ir != p?.org;
    return PanelCard(
      key: const Key('tuDeporte'),
      etiqueta: 'Lo siguiente',
      icono: iconoDeDeporte(d),
      extra: x.nombre,
      foto: Escena.golpe,
      fotoClave: d,
      fotoAlto: 46,
      children: [
        if (p != null) ...[
          Tx(mientras ? ir.nombre : p.org.nombre, style: AppTheme.display(size: 18)),
          if (mientras) ...[
            _nota('Mientras tanto, aquí te cogen.', arriba: 2, color: AppColors.gold),
            _nota('Tu meta: ${p.org.nombre}.', arriba: 2),
          ],
          if (!p.ya || !mientras) _nota(p.que, arriba: 2, color: p.ya ? AppColors.gold : AppColors.silver),
        ],
        if (falta > 0 && p!.ya) _nota(mientras ? 'Es dentro de ${falta * 2} días.' : 'El próximo es dentro de ${falta * 2} días.', arriba: 2),
        for (final e in esperas) _nota('Esperas respuesta de $e.', arriba: 2),
        _nota(m.fichaDe(d).contrato != null ? 'Con contrato, la fecha la ponen ellos.' : 'Si no buscas, según pasen los días te llamará alguien.', arriba: 4, color: AppColors.muted),
        const SizedBox(height: 10),
        if (ir != null) ...[
          CtaButton(
            key: const Key('irALoSiguiente'),
            label: ir.criterio == Acceso.abierta ? 'Apuntarte' : 'Hablar con ellos',
            icon: ir.criterio == Acceso.abierta ? Icons.edit : Icons.forum,
            onPressed: () => alIr(ir),
          ),
          const SizedBox(height: 8),
        ],
        Row(children: [
          Expanded(child: GhostButton(key: const Key('dondeCompetir'), label: 'Dónde competir', icon: Icons.travel_explore, onPressed: alAbrir)),
          const SizedBox(width: 8),
          Expanded(child: GhostButton(key: const Key('cambiarDeDeporte'), label: 'Cambiar', icon: Icons.swap_horiz, onPressed: alCambiar)),
        ]),
      ],
    );
  }
}

/// Todos los cinturones y títulos de un deporte en un peso, de lo más alto a lo
/// de casa, y quién los tiene.
class CinturonesDelDeporte extends StatelessWidget {
  final Manager m;
  final Deporte d;
  final int cat;
  final String elegida;
  final void Function(OrgDeporte) alTocar;
  const CinturonesDelDeporte({super.key, required this.m, required this.d, required this.cat, required this.alTocar, this.elegida = ''});

  @override
  Widget build(BuildContext context) {
    final x = disciplina(d);
    final int yo = m.idDe(m.currentFighter);
    final orgs = [for (final n in NivelDeOrg.values.reversed) for (final o in orgsDe(d)) if (o.nivel == n) o];
    final porEscalon = <String, List<OrgDeporte>>{};
    for (final o in orgs) {
      (porEscalon[o.escalon] ??= []).add(o);
    }
    Widget fila(OrgDeporte o) {
      final t = m.mundoDeDeportes.trono(o.clave, cat);
      final bool tuyo = t?.id == yo;
      return Pressable(
        key: Key('cinturon_${o.clave}'),
        scale: 0.99,
        onTap: () => alTocar(o),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
          color: o.clave == elegida ? AppColors.gold.withValues(alpha: 0.10) : Colors.transparent,
          child: Row(children: [
            Icon(!o.porVeladas ? Icons.workspace_premium : Icons.emoji_events, size: 18, color: tuyo ? AppColors.gold : o.nivel == NivelDeOrg.mundial ? AppColors.silver : AppColors.muted),
            const SizedBox(width: 8),
            Expanded(flex: 6, child: Tx(o.nombre, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 13, weight: FontWeight.w600))),
            const SizedBox(width: 8),
            Expanded(
              flex: 5,
              child: t == null
                  ? Tx('Vacante', textAlign: TextAlign.end, style: AppTheme.body(size: 12.5, color: AppColors.muted))
                  : Text(tuyo ? traducir('Tú') : m.nombreDeId(t.id), textAlign: TextAlign.end, maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(size: 12.5, color: tuyo ? AppColors.gold : AppColors.silver, weight: tuyo ? FontWeight.w700 : FontWeight.w500)),
            ),
          ]),
        ),
      );
    }

    return PanelCard(
      key: const Key('cinturonesDelDeporte'),
      etiqueta: x.formato == Formato.torneo ? 'Títulos y medallas' : 'Los cinturones',
      icono: Icons.emoji_events,
      acento: AppColors.gold,
      extra: x.nombreDeCategoria(cat),
      children: [
        for (final e in porEscalon.entries) ...[
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 2),
            child: Tx(e.key, style: AppTheme.label(size: 12, color: AppColors.gold)),
          ),
          for (final o in e.value) fila(o),
        ],
      ],
    );
  }
}

/// En la app Deportes: de qué vives y la jaula si ya te ha hecho una oferta.
class PanelDeQueVives extends StatelessWidget {
  final Manager m;
  final void Function(String Function() que, IconData icono) alHacer;
  final Future<void> Function(String titulo, String texto, String si, String Function() que, {bool peligro}) alPreguntar;
  final VoidCallback alCambiar;

  /// Ver dónde se compite en otra modalidad de lo tuyo.
  final void Function(Deporte) alCompetir;
  const PanelDeQueVives({super.key, required this.m, required this.alHacer, required this.alPreguntar, required this.alCambiar, required this.alCompetir});

  @override
  Widget build(BuildContext context) {
    final Deporte d = m.deportePrincipal!;
    final x = disciplina(d);
    final p = m.siguientePasoEn(d);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      PanelCard(key: const Key('deQueVives'), etiqueta: 'Vives de esto', icono: Icons.home_work, acento: AppColors.gold, children: [
        Tx(x.nombre, style: AppTheme.display(size: 19)),
        _nota(m.comoSeViveDe(d), arriba: 2),
        if (p != null) ...[
          const Divider(height: 18, color: AppColors.border),
          _dato('El siguiente paso', p.org.nombre, color: AppColors.gold),
          _nota(p.que, arriba: 0),
        ],
      ]),
      if (m.universo.oferta != null) MesaDelCambio(m: m, alHacer: alHacer, alPreguntar: alPreguntar),
      if (m.tusOtrasModalidades.isNotEmpty) ModalidadesDeTuDeporte(m: m, alHacer: alHacer, alPreguntar: alPreguntar, alCompetir: alCompetir),
    ]);
  }
}

/// La jaula, como un deporte más de la lista: cómo te ven desde allí y por qué
/// puerta se entra; si hoy no puedes, por qué.
class TarjetaDeLaJaula extends StatelessWidget {
  final Manager m;
  final Future<void> Function(String titulo, String texto, String si, String Function() que, {bool peligro}) alPreguntar;
  final VoidCallback alCambiar;
  const TarjetaDeLaJaula({super.key, required this.m, required this.alPreguntar, required this.alCambiar});

  @override
  Widget build(BuildContext context) {
    final Deporte d = m.deportePrincipal!;
    final x = disciplina(d);
    final String? traba = m.trabaParaDejarTuDeporte;
    final puertas = m.puertasDeLaJaula;
    return PanelCard(key: const Key('laJaulaDesdeFuera'), etiqueta: 'La jaula', icono: Icons.sports_mma, foto: Escena.guardia, fotoClave: 'desdeFuera', children: [
          Tx(m.comoTeVenDesdeLaJaula, style: AppTheme.body(size: 13.5, weight: FontWeight.w600)),
          _nota(m.comoVasEnLaJaula()),
          const SizedBox(height: 6),
          _dato('Lo que ya traes', _lista(loQueSirve(d, kLoQueCuentaEnLaJaula))),
          _dato('Lo que te falta', _lista(loQueFalta(d, kLoQueCuentaEnLaJaula)), color: AppColors.warning),
          const SizedBox(height: 8),
          SelectorDeOpcion<int>(
            key: const Key('prepararLaJaula'),
            etiqueta: 'Prepararte para ella',
            icono: Icons.schedule,
            valor: m.universo.jaulaDedicas,
            opciones: const [0, 1, 2, 3],
            titulo: (i) => kPrepararLaJaula[i],
            detalle: (i) => const [
              'Todo para lo tuyo. Lo que no usas se oxida.',
              'Lo tuyo casi no lo nota.',
              'Lo tuyo va más despacio.',
              'Lo tuyo se queda con las sobras.',
            ][i],
            alElegir: (i) {
              m.prepararLaJaula(i);
              alCambiar();
            },
          ),
          const SizedBox(height: 10),
          if (traba != null)
            _nota(traba, arriba: 0, color: AppColors.muted)
          else if (puertas.isEmpty)
            _nota('Para que te abran una puerta tienes que saber algo más, o haber ganado algo más.', arriba: 0, color: AppColors.muted)
          else
            for (final q in puertas)
              FilaLinea(
                key: Key('puerta_${q.liga.acronym}'),
                titulo: q.liga.name,
                detalle: q.amateur ? q.porque : '${traducir(q.porque)} ${traducir('${q.peleas} peleas a ${enDolares(q.bolsa)}.')}',
                icono: Icons.login,
                onTap: () => alPreguntar('¿Pasarte a la jaula?', 'Dejas de vivir de ${x.nombre.toLowerCase()}. Tu historial se queda, y podrás volver.\nLos primeros meses se te va a notar de dónde vienes.', 'PASARME',
                    () => m.entrarPor(q)),
              ),
        ]);
  }
}

/// Las demás modalidades de tu academia: competir también ahí o pasarte, sin
/// empezar de cero (lib/familias.dart).
class ModalidadesDeTuDeporte extends StatelessWidget {
  final Manager m;
  final void Function(String Function() que, IconData icono) alHacer;
  final Future<void> Function(String titulo, String texto, String si, String Function() que, {bool peligro}) alPreguntar;
  final void Function(Deporte) alCompetir;
  const ModalidadesDeTuDeporte({super.key, required this.m, required this.alHacer, required this.alPreguntar, required this.alCompetir});

  @override
  Widget build(BuildContext context) => PanelCard(key: const Key('modalidadesDeTuDeporte'), etiqueta: 'En tu misma academia', icono: Icons.groups, children: [
        _nota('Se entrena con la misma gente y a la misma hora. Puedes competir en todas a la vez.', arriba: 0),
        for (final d in m.tusOtrasModalidades) ...[
          const Divider(height: 18, color: AppColors.border),
          Tx(modalidadDe(d).nombre, style: AppTheme.display(size: 16)),
          _nota(modalidadDe(d).que, arriba: 2),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: GhostButton(
                key: Key('tambien_${d.name}'),
                label: 'Competir',
                icon: Icons.travel_explore,
                height: 42,
                onPressed: () {
                  if (m.fichaDe(d).hecho < llegadaALaHermana(m.deportePrincipal!, d, m.fichaDe(m.deportePrincipal!).hecho)) alHacer(() => m.competirTambienEn(d), Icons.groups);
                  alCompetir(d);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GhostButton(
                key: Key('pasarte_${d.name}'),
                label: 'Que sea lo tuyo',
                icon: Icons.swap_horiz,
                height: 42,
                onPressed: m.trabaParaVivirDe(d) != null
                    ? null
                    : () => alPreguntar('¿Que lo tuyo sea ${disciplina(d).nombre.toLowerCase()}?', 'Las ofertas que lleguen solas serán de esto. En lo de ahora puedes seguir compitiendo, y se puede volver.', 'ES LO MÍO', () => m.vivirDe(d)),
              ),
            ),
          ]),
          if (m.trabaParaVivirDe(d) case final String t) _nota(t, color: AppColors.muted),
        ],
      ]);
}

/// La oferta de la jaula, punto por punto.
class MesaDelCambio extends StatelessWidget {
  final Manager m;
  final void Function(String Function() que, IconData icono) alHacer;
  final Future<void> Function(String titulo, String texto, String si, String Function() que, {bool peligro}) alPreguntar;
  const MesaDelCambio({super.key, required this.m, required this.alHacer, required this.alPreguntar});

  @override
  Widget build(BuildContext context) {
    final o = m.universo.oferta!;
    final l = m.ligaPorClave(o.liga);
    if (l == null) return const SizedBox.shrink();
    final e = exclusividadDe(l);
    final String? traba = m.trabaParaDejarTuDeporte;
    final piden = m.loQuePuedesPedirAlCambiar;
    return PanelCard(key: const Key('mesaDelCambio'), etiqueta: 'Te quieren en la jaula', icono: Icons.edit_document, acento: AppColors.gold, foto: Escena.firma, fotoClave: 'cambio', children: [
      Tx(l.name, style: AppTheme.display(size: 19)),
      const SizedBox(height: 6),
      _dato('Peleas', '${o.peleas}'),
      _dato('Cada una', enDolares(o.bolsa), color: AppColors.gold),
      if (o.prima > 0) _dato('Por firmar', enDolares(o.prima), color: AppColors.gold),
      _dato('El contrato', e.titulo),
      _nota(e.texto, arriba: 0, color: AppColors.muted),
      for (final c in o.concedido)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(children: [
            const Icon(Icons.check, size: 17, color: AppColors.success),
            const SizedBox(width: 6),
            Expanded(child: Tx(c.titulo, style: AppTheme.body(size: 13))),
          ]),
        ),
      _nota('Tienes ${(o.hasta - m.currentAbsWeek).clamp(0, 99) * 2} días para contestar.', color: AppColors.muted),
      if (piden.isNotEmpty) ...[
        const SizedBox(height: 8),
        Tx('Pedir', style: AppTheme.label(size: 12, color: AppColors.muted)),
        const SizedBox(height: 4),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final p in piden) ChipCinta(p.titulo, key: Key('cambio_${p.name}'), elegida: false, onTap: () => alHacer(() => m.pedirAlCambiar(p), Icons.forum)),
        ]),
      ],
      const SizedBox(height: 10),
      if (traba != null)
        _nota(traba, arriba: 0, color: AppColors.warning)
      else
        CtaButton(
          key: const Key('firmarElCambio'),
          label: 'Firmar',
          icon: Icons.edit,
          onPressed: () => alPreguntar('¿Firmas con ${l.name}?', 'Dejas de vivir de lo tuyo y pasas a la jaula. Se puede volver, pero no será el mismo día.', 'FIRMAR', m.aceptarElCambio),
        ),
      const SizedBox(height: 8),
      GhostButton(
          key: const Key('rechazarElCambio'),
          label: 'Decir que no',
          icon: Icons.close,
          onPressed: () => alHacer(() {
                m.universo.oferta = null;
                return 'Les das las gracias. «Si cambias de idea, no sé si estaremos».';
              }, Icons.close)),
    ]);
  }
}

/// Lo que tu contrato de la jaula deja hacer fuera, y lo que costaría cambiarlo.
class PanelDelContrato extends StatelessWidget {
  final Manager m;
  final Future<void> Function(String titulo, String texto, String si, String Function() que, {bool peligro}) alPreguntar;
  const PanelDelContrato({super.key, required this.m, required this.alPreguntar});

  @override
  Widget build(BuildContext context) {
    final e = m.tuExclusividad!;
    final l = m.currentLeague!;
    return PanelCard(key: const Key('tuContrato'), etiqueta: 'Lo que te deja tu contrato', icono: Icons.gavel, extra: l.siglas, children: [
      Tx(e.titulo, style: AppTheme.display(size: 17)),
      _nota(e.texto, arriba: 2),
      const SizedBox(height: 6),
      for (final g in Grupo.values)
        () {
          final bool falta = haceFaltaPermiso(e, g);
          final bool tienes = m.universo.permisos.any((p) => p.liga == l.acronym && p.org.isEmpty && p.grupo == g);
          final cuesta = m.loQueCuestaLaLibertad(g);
          return FilaLinea(
            key: Key('grupo_${g.name}'),
            titulo: g.titulo,
            detalle: !falta || tienes ? 'Cosa tuya' : cuesta == null ? 'Solo con permiso, y esto no se negocia' : 'Con permiso, cada vez',
            icono: !falta || tienes ? Icons.lock_open : Icons.lock,
            onTap: cuesta == null
                ? null
                : () => alPreguntar(
                    'Cambiar el contrato',
                    '${g.texto}\n\nPedirías que esto fuera cosa tuya mientras dure el contrato. A cambio ofreces cobrar ${enDolares(cuesta.menosBolsa)} menos por pelea${cuesta.otraPelea ? ' y deberles una más' : ''}.',
                    'PONERLO SOBRE LA MESA',
                    () => m.negociarLibertad(g)),
          );
        }(),
      if (m.scheduledFight == null)
        FilaLinea(
          key: const Key('comprarLaSalida'),
          titulo: 'Comprar tu salida',
          detalle: 'Cuesta ${enDolares(m.loQueCuestaIrte)}',
          icono: Icons.exit_to_app,
          onTap: () => alPreguntar('¿Irte de ${l.name}?', 'Pagas ${enDolares(m.loQueCuestaIrte)} y quedas libre hoy mismo. Pierdes tu puesto, y el cinturón si lo tienes. En medio año no te cogen el teléfono.', 'PAGAR E IRME', m.comprarTuSalida, peligro: true),
        ),
    ]);
  }
}

/// Los porqués, antes de pedir permiso.
Future<bool> hablarDelPermiso(BuildContext context, Manager m, OrgDeporte o) async {
  final a = m.analizarPermiso(o);
  final bool ya = m.acabasDePreguntar(o);
  final bool? si = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Tx('El permiso para ${o.nombre}'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(shrinkWrap: true, children: [
          for (final l in a.lineas)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(l.va > 0 ? Icons.arrow_upward : l.va < 0 ? Icons.arrow_downward : Icons.remove,
                    size: 17, color: l.va > 0 ? AppColors.success : l.va < 0 ? AppColors.warning : AppColors.muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tx(l.que, style: AppTheme.body(size: 13.5, weight: FontWeight.w700)),
                    Tx(l.hay, style: AppTheme.body(size: 13, color: AppColors.silver, height: 1.3)),
                  ]),
                ),
              ]),
            ),
          const SizedBox(height: 6),
          Tx(ya ? 'Ya se lo preguntaste hace poco. No van a cambiar de idea por insistir.' : a.veredicto.titulo, style: AppTheme.body(size: 13.5, color: AppColors.gold, weight: FontWeight.w700)),
        ]),
      ),
      actions: [
        BotonesDeDialogo(
            claveSi: const Key('pedirElPermiso'),
            si: ya ? 'ENTENDIDO' : 'PEDIRLO',
            alSi: () => Navigator.of(ctx).pop(!ya),
            no: 'AHORA NO',
            alNo: () => Navigator.of(ctx).pop(false)),
      ],
    ),
  );
  if (si != true || !context.mounted) return false;
  avisar(context, m.pedirPermiso(o), app: m.currentLeague?.siglas ?? 'Deportes', icono: Icons.gavel, color: AppColors.gold);
  return true;
}
