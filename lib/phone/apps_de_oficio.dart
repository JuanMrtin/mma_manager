// Las apps del móvil de cada oficio. Aviso del jugador: "el móvil cambiará para
// cada modo, o si eres varias cosas a la vez pues tendrás más apps". Cada rol
// trae las suyas: el peleador, Imagen; el entrenador, Vídeo y Tu negocio; el
// agente, Contactos; el promotor, Despacho; y fuera de la jaula, el Diario y
// las Cuentas. Las usan el móvil del gimnasio (`home/movil.dart`) y el de los
// negocios (`despues_screen.dart`).
import '../representantes_de_la_partida.dart';
import '../representantes_screen.dart';
import '../widgets/aviso_movil.dart';
import 'package:flutter/material.dart';

import '../despues.dart';
import '../entrenador_pro.dart';
import '../establo.dart';
import '../fighter.dart';
import '../imagen.dart';
import '../league.dart';
import '../manager.dart';
import '../realismo.dart';
import '../theme/app_theme.dart';
import '../traduccion/traducir.dart';
import '../widgets/kit.dart';
import '../widgets/selector_de_rol.dart';
import '../widgets/tx.dart';
import '../agencia_pro.dart' show valorDeMercado;
import '../world_sim.dart' show ligaDeEtiqueta;
import '../widgets/por_partes.dart';
import 'cambio_de_imagen.dart';

part 'apps_realismo.dart';

/// Lo común a las apps: una lista con márgenes y un aviso abajo al actuar.
abstract class _AppDeOficio extends StatefulWidget {
  final Manager manager;

  /// Se llama tras cada acción (guardar, repintar lo de fuera).
  final VoidCallback? alCambiar;

  const _AppDeOficio({super.key, required this.manager, this.alCambiar});
}

abstract class _EstadoDeApp<T extends _AppDeOficio> extends State<T> {
  Manager get m => widget.manager;

  void hecho(String texto) {
    setState(() {});
    widget.alCambiar?.call();
    if (texto.isEmpty) return;
    avisar(context, texto);
  }

  Widget pagina(List<Widget> hijos, {Key? key}) => ListaPorPartes(
        clave: key,
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 30),
        children: hijos,
      );

  /// Una cosa que se puede hacer: su nombre, en qué consiste y, a la derecha,
  /// el botón. Cada una en su caja, para que se vea dónde empieza y dónde acaba.
  Widget linea(String titulo, String detalle, {Widget? trailing}) => Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.fromLTRB(11, 9, 9, 9),
        decoration: ShapeDecoration(
          color: AppColors.surface,
          shape: const CorteBorder(cut: 8, side: BorderSide(color: AppColors.border)),
        ),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(titulo, style: AppTheme.body(size: 13.5, color: AppColors.text, weight: FontWeight.w700, height: 1.25)),
              const SizedBox(height: 2),
              Tx(detalle, style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.35)),
            ]),
          ),
          if (trailing != null) ...[const SizedBox(width: 10), trailing],
        ]),
      );

  Widget boton(String texto, VoidCallback? accion, {Key? key, Color? color, double ancho = 104}) => SizedBox(
        width: ancho,
        child: GhostButton(key: key, label: texto, height: 40, color: color ?? AppColors.gold, onPressed: accion),
      );
}

// ── PELEADOR: IMAGEN ───────────────────────────────────────────────────────

class AppImagen extends _AppDeOficio {
  const AppImagen({super.key, required super.manager, super.alCambiar});
  @override
  State<AppImagen> createState() => _AppImagenState();
}

class _AppImagenState extends _EstadoDeApp<AppImagen> {
  @override
  Widget build(BuildContext context) {
    final f = m.currentFighter;
    return pagina(key: const Key('appImagen'), [
      PanelCard(
        etiqueta: 'Tu canción de entrada',
        icono: Icons.music_note,
        children: [
          for (final c in CancionDeEntrada.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: FilaLinea(
                key: Key('cancion-${c.name}'),
                titulo: m.cancionDeEntrada == c ? '${nombreDeLaCancion(c)} · ${traducir('ahora')}' : nombreDeLaCancion(c),
                detalle: descripcionDeLaCancion(c),
                icono: m.cancionDeEntrada == c ? Icons.check_circle : Icons.music_note,
                color: m.cancionDeEntrada == c ? AppColors.success : null,
                margin: EdgeInsets.zero,
                onTap: () => hecho(() {
                  m.ponerCancion(c);
                  return '';
                }()),
              ),
            ),
        ],
      ),
      PanelCard(
        etiqueta: 'Tu aspecto',
        icono: Icons.content_cut,
        children: [
          linea('Peinado, barba y tatuajes', 'Así se te ve al competir. En las redes se nota.',
              trailing: boton('Cambiar', () async {
                await Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => CambioDeImagenScreen(manager: m, alCambiar: widget.alCambiar)));
                if (mounted) setState(() {});
              }, key: const Key('cambiarImagen'))),
        ],
      ),
      PanelCard(
        etiqueta: 'Fuera del gimnasio',
        icono: Icons.people,
        children: [
          linea('Encuentro con aficionados', 'Una tarde de fotos y firmas: seguidores y tirón. Cansa un poco.',
              trailing: boton('Hacerlo', () => hecho(m.encuentroConFans()), key: const Key('encuentro'))),
          linea(
              'Aparición pagada',
              '${traducir('Una firma o un evento de marca')}: ${fmtDinero(pagoPorAparicion(seguidores: f.socialMediaFollowers, tiron: m.tiron))}.',
              trailing: boton('Hacerlo', () => hecho(m.aparicionPagada()), key: const Key('aparicion'))),
          const SizedBox(height: 4),
          Tx('En las dos últimas semanas antes de una pelea, el campamento es sagrado.',
              style: AppTheme.body(size: 11, color: AppColors.muted)),
        ],
      ),
      PanelCard(
        etiqueta: 'Cabeza',
        icono: Icons.self_improvement,
        children: [
          linea('Desconectar de las redes', 'Hasta la pelea: menos nervios, pero no ganas seguidores.',
              trailing: Interruptor(
                key: const Key('desconexion'),
                value: m.desconectadoDeRedes,
                onChanged: (x) => hecho(m.desconectarDeRedes(x)),
              )),
        ],
      ),
      ...panelesDelPeleador(),
    ]);
  }
}

// ── ENTRENADOR: VÍDEO ──────────────────────────────────────────────────────

class AppVideo extends _AppDeOficio {
  const AppVideo({super.key, required super.manager, super.alCambiar});
  @override
  State<AppVideo> createState() => _AppVideoState();
}

class _AppVideoState extends _EstadoDeApp<AppVideo> {
  @override
  Widget build(BuildContext context) {
    final List<PeleaDelEstablo> peleas = [...m.agendaDelEstablo];
    return pagina(key: const Key('appVideo'), [
      Tx('El analista de vídeo estudia al rival de cada uno: en la jaula suma lectura de pelea. '
          '${fmtDinero(kCosteDelEstudio)} por rival.',
          style: AppTheme.body(size: 12, color: AppColors.muted)),
      const SizedBox(height: 10),
      if (peleas.isEmpty)
        Tx('Nadie del establo tiene fecha ahora mismo.', style: AppTheme.body(size: 12.5, color: AppColors.muted)),
      for (final p in peleas)
        Builder(builder: (_) {
          final Fighter? rival = m.delMundo(p.rival);
          final bool estudiado = m.rivalesEstudiados.contains(p.peleador);
          return PanelCard(
            key: Key('video-${p.peleador}'),
            etiqueta: p.peleador,
            extra: '${m.diasHasta(p)} ${traducir('días')}',
            icono: Icons.ondemand_video,
            acento: estudiado ? AppColors.success : null,
            children: [
              Tx('${traducir('vs')} ${p.rival}',
                  style: AppTheme.body(size: 13.5, color: AppColors.text, weight: FontWeight.w700)),
              if (rival != null)
                Tx('${rival.wins}-${rival.losses} · ${_perfil(rival)}', style: AppTheme.body(size: 12, color: AppColors.silver)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: Tx(estudiado ? 'Estudiado: lo sabe todo de él.' : 'Sin estudiar.',
                      style: AppTheme.body(size: 12, color: estudiado ? AppColors.success : AppColors.muted)),
                ),
                if (!estudiado)
                  boton('Estudiar', () => hecho(m.estudiarRival(p.peleador)),
                      key: Key('estudiar-${p.peleador}'), color: AppColors.gold),
              ]),
            ],
          );
        }),
    ]);
  }

  String _perfil(Fighter f) {
    final int ko = f.wins == 0 ? 0 : (f.kos * 100 / f.wins).round();
    final int sub = f.wins == 0 ? 0 : (f.subs * 100 / f.wins).round();
    final String estilo = f.striking >= f.grappling + 8
        ? traducir('pegador')
        : (f.grappling >= f.striking + 8 ? traducir('luchador') : traducir('completo'));
    return '$estilo · ${traducir('gana por KO el')} $ko% · ${traducir('por sumisión el')} $sub%';
  }
}

// ── ENTRENADOR: TU NEGOCIO ─────────────────────────────────────────────────

class AppTuGimnasio extends _AppDeOficio {
  const AppTuGimnasio({super.key, required super.manager, super.alCambiar});
  @override
  State<AppTuGimnasio> createState() => _AppTuGimnasioState();
}

class _AppTuGimnasioState extends _EstadoDeApp<AppTuGimnasio> {
  @override
  Widget build(BuildContext context) {
    final List<Fighter> conPelea = [
      if (m.scheduledFight != null && m.weeksUntilFight() * 2 <= 28) m.currentFighter,
      for (final p in m.agendaDelEstablo)
        if (m.diasHasta(p) <= 28)
          if (m.delMundo(p.peleador) case final Fighter f) f,
    ];
    return pagina(key: const Key('appTuGimnasio'), [
      ...panelesDelEntrenador(),
      PanelCard(
        etiqueta: 'Clases para socios',
        icono: Icons.groups,
        children: [
          linea('Clases abiertas',
              '${m.sociosAhora} ${traducir('socios')} · ${fmtDinero(m.sociosAhora * kCuotaDeSocio)}/${traducir('mes')}. ${traducir('Quita algo de tiempo al establo (un 5%).')}',
              trailing: Interruptor(
                key: const Key('clasesAbiertas'),
                value: m.clasesAbiertas,
                onChanged: (x) => hecho(() {
                  m.cambiarClases(x);
                  return '';
                }()),
              )),
        ],
      ),
      PanelCard(
        etiqueta: 'Pruebas de acceso',
        icono: Icons.how_to_reg,
        children: [
          linea('Abrir pruebas', '${traducir('Vienen chavales de tu zona a probar')}: ${fmtDinero(kCosteDeLasPruebas)}.',
              trailing: boton('Abrir', () => hecho(m.hacerPruebasDeAcceso()), key: const Key('pruebasDeAcceso'))),
          for (final n in m.candidatosDePrueba)
            if (m.delMundo(n) case final Fighter f)
              linea(f.name, '${f.age} ${traducir('años')} · ${f.wins}-${f.losses} · ${traducir('techo')} ${m.techoDe(f).texto}',
                  trailing: m.esCompanero(f.name)
                      ? const Icon(Icons.check, color: AppColors.success)
                      : boton('Fichar', () => hecho(m.ficharParaElEstablo(f)), color: AppColors.gold)),
        ],
      ),
      PanelCard(
        etiqueta: 'Tu formación',
        icono: Icons.school,
        children: [
          for (final c in CursoDeEntrenador.values)
            linea('${nombreDelCurso(c)} · ${fmtDinero(costeDelCurso(c))}', descripcionDelCurso(c),
                trailing: m.cursos.contains(c)
                    ? const Icon(Icons.workspace_premium, color: AppColors.gold)
                    : boton('Hacer', () => hecho(m.hacerCurso(c)), key: Key('curso-${c.name}'))),
        ],
      ),
      PanelCard(
        etiqueta: 'Entrenamiento abierto',
        icono: Icons.videocam,
        children: [
          Tx('Cámaras y aficionados en las semanas antes de una pelea: seguidores y ánimo.',
              style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          if (conPelea.isEmpty)
            Tx('Nadie pelea en las próximas cuatro semanas.', style: AppTheme.body(size: 12, color: AppColors.muted)),
          for (final f in conPelea)
            linea(f.name, m.entrenamientosAbiertos.contains(f.name) ? traducir('Hecho') : traducir('Pendiente'),
                trailing: m.entrenamientosAbiertos.contains(f.name)
                    ? const Icon(Icons.check, color: AppColors.success)
                    : boton('Abrir', () => hecho(m.entrenamientoAbierto(f.name)))),
        ],
      ),
    ]);
  }
}

// ── AGENTE: CONTACTOS ──────────────────────────────────────────────────────

class AppContactos extends _AppDeOficio {
  const AppContactos({super.key, required super.manager, super.alCambiar});
  @override
  State<AppContactos> createState() => _AppContactosState();
}

class _AppContactosState extends _EstadoDeApp<AppContactos> {
  String _siglas(String acr) => availableLeagues.where((l) => l.acronym == acr).firstOrNull?.siglas ?? acr;

  @override
  Widget build(BuildContext context) {
    final Agencia? a = m.segundaVida?.agencia;
    if (a == null) return pagina([Tx('Sin agencia.', style: AppTheme.body(size: 12.5))]);
    final List<Fighter> clientes = [for (final n in a.representados.keys) if (m.delMundo(n) case final Fighter f) f];
    final Set<String> ligas = {for (final f in clientes) if (ligaDeEtiqueta(f.leagueTag) case final String l) l};
    return pagina(key: const Key('appContactos'), [
      ...panelesDelAgente(a),
      if (m.exhibiciones.isNotEmpty)
        PanelCard(
          etiqueta: 'Exhibiciones',
          icono: Icons.sports_kabaddi,
          acento: AppColors.gold,
          children: [
            for (final e in [...m.exhibiciones])
              linea('${e.cliente} · ${fmtDinero(e.bolsa)}', 'Grappling, una noche aparte: dinero sin tocar su récord.',
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    boton('Sí', () => hecho(m.aceptarExhibicion(e)), ancho: 56, color: AppColors.gold),
                    const SizedBox(width: 4),
                    boton('No', () => hecho(() {
                          m.rechazarExhibicion(e);
                          return '';
                        }()), ancho: 56),
                  ])),
          ],
        ),
      for (final e in m.pujas.entries)
        PanelCard(
          key: Key('pujas-${e.key}'),
          etiqueta: '${traducir('Pujan por')} ${e.key}',
          icono: Icons.gavel,
          acento: AppColors.gold,
          children: [
            for (final (i, p) in e.value.indexed)
              linea('${_siglas(p.liga)} · ${traducir('prima')} ${fmtDinero(p.prima)}', 'Cambia de promotora y empieza sin ranking.',
                  trailing: boton('Elegir', () => hecho(m.aceptarPuja(e.key, i)), color: AppColors.gold)),
            boton('Que se quede', () => hecho(() {
                  m.rechazarPujas(e.key);
                  return '';
                }()), ancho: 140),
          ],
        ),
      PanelCard(
        etiqueta: 'Cenas con los matchmakers',
        icono: Icons.restaurant,
        children: [
          Tx('${fmtDinero(kCosteDeLaCena)}: la relación con la promotora sube.',
              style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          if (ligas.isEmpty) Tx('Sin clientes, sin promotoras a las que invitar.', style: AppTheme.body(size: 12)),
          for (final l in ligas)
            linea(_siglas(l), '${traducir('Relación')}: ${m.relacionCon(l)}',
                trailing: boton('Invitar', () => hecho(m.cenaConElMatchmaker(l)), key: Key('cena-$l'))),
        ],
      ),
      PanelCard(
        etiqueta: 'Tus clientes',
        icono: Icons.person_search,
        children: [
          for (final f in clientes) ...[
            Tx(f.name, style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
            Row(children: [
              Expanded(
                child: Tx('${traducir('Community manager')}: ${fmtDinero(kSueldoDelCommunity)}/${traducir('mes')}',
                    style: AppTheme.body(size: 11.5, color: AppColors.muted)),
              ),
              Interruptor(
                value: m.communityManagers.contains(f.name),
                onChanged: (x) => hecho(m.cambiarCommunity(f.name, x)),
              ),
            ]),
            Align(
              alignment: Alignment.centerLeft,
              child: boton('Agencia libre', () => hecho(m.abrirAgenciaLibre(f.name)), ancho: 150),
            ),
            const SizedBox(height: 8),
          ],
          if (clientes.isEmpty) Tx('Aún no representas a nadie.', style: AppTheme.body(size: 12)),
        ],
      ),
      PanelCard(
        etiqueta: 'Asesor fiscal',
        icono: Icons.calculate,
        children: [
          linea('Asesor fiscal', '${fmtDinero(kSueldoDelAsesorFiscal)}/${traducir('mes')}: a tus clientes les queda más dinero y lo notan.',
              trailing: Interruptor(
                key: const Key('asesorFiscal'),
                value: m.asesorFiscal,
                onChanged: (x) => hecho(() {
                  m.cambiarAsesorFiscal(x);
                  return '';
                }()),
              )),
        ],
      ),
    ]);
  }
}

// ── PROMOTOR: DESPACHO ─────────────────────────────────────────────────────

class AppDespacho extends _AppDeOficio {
  const AppDespacho({super.key, required super.manager, super.alCambiar});
  @override
  State<AppDespacho> createState() => _AppDespachoState();
}

class _AppDespachoState extends _EstadoDeApp<AppDespacho> {
  @override
  Widget build(BuildContext context) {
    final Promotora? p = m.segundaVida?.promotora;
    if (p == null) return pagina([Tx('Sin promotora.', style: AppTheme.body(size: 12.5))]);
    return pagina(key: const Key('appDespacho'), [
      ...panelesDelPromotor(p),
      if (m.rivalDelMes != null)
        PanelCard(
          etiqueta: 'Guerra de promotoras',
          icono: Icons.warning_amber,
          acento: AppColors.danger,
          children: [
            Tx('${traducir('La')} ${m.rivalDelMes} ${traducir('monta evento en')} ${m.paisDelRival} ${traducir('el mes que viene: si haces el tuyo allí, te quita un 15% del público.')}',
                style: AppTheme.body(size: 12.5, color: AppColors.text)),
            const SizedBox(height: 8),
            m.contraprogramado
                ? Tx('Contraprogramado: la noche será tuya.', style: AppTheme.body(size: 12, color: AppColors.success))
                : boton('Contraprogramar (${fmtDinero(kCosteDeContraprogramar)})', () => hecho(m.contraprogramar()),
                    key: const Key('contraprogramar'), ancho: 240, color: AppColors.gold),
          ],
        ),
      PanelCard(
        etiqueta: 'Patrocinador principal',
        icono: Icons.loyalty,
        children: [
          linea('Que ponga nombre al próximo evento',
              p.prestigio >= kPrestigioParaPatrocinadorPrincipal
                  ? '${fmtDinero(pagoDelPatrocinadorPrincipal(p.prestigio))} ${traducir('por la noche')}.'
                  : '${traducir('Pide')} $kPrestigioParaPatrocinadorPrincipal ${traducir('de prestigio')}.',
              trailing: Interruptor(
                key: const Key('patrocinadorPrincipal'),
                value: m.patrocinadorPrincipal,
                onChanged: p.prestigio < kPrestigioParaPatrocinadorPrincipal
                    ? null
                    : (x) => hecho(() {
                          m.buscarPatrocinadorPrincipal(x);
                          return '';
                        }()),
              )),
        ],
      ),
      PanelCard(
        etiqueta: 'Derechos internacionales',
        icono: Icons.public,
        children: [
          linea(
              m.derechosHasta >= mesAbsoluto(m.year, m.month) ? 'Vendidos' : 'Vender por un año',
              '${fmtDinero(derechosPorEvento(p.prestigio))} ${traducir('más por evento. Piden')} $kPrestigioParaDerechos ${traducir('de prestigio y tele en casa.')}',
              trailing: m.derechosHasta >= mesAbsoluto(m.year, m.month)
                  ? const Icon(Icons.check, color: AppColors.success)
                  : boton('Vender', () => hecho(m.venderDerechosInternacionales()), key: const Key('derechos'))),
        ],
      ),
      PanelCard(
        etiqueta: 'Centro de alto rendimiento',
        icono: Icons.fitness_center,
        children: [
          linea(m.centroDeAltoRendimiento ? 'Abierto' : 'Construirlo',
              '${fmtDinero(kCosteDelCentro)} ${traducir('y')} ${fmtDinero(kMantenimientoDelCentro)}/${traducir('mes')}: ${traducir('tu plantilla mejora y se recupera antes.')}',
              trailing: m.centroDeAltoRendimiento
                  ? const Icon(Icons.check, color: AppColors.success)
                  : boton('Construir', () => hecho(m.construirCentro()), key: const Key('centro'))),
        ],
      ),
      PanelCard(
        etiqueta: 'Gala anual',
        icono: Icons.emoji_events,
        children: [
          linea('Premios del año, en diciembre', '${fmtDinero(kCosteDeLaGala)}: aficionados, prestigio y una plantilla contenta.',
              trailing: boton('Celebrar', () => hecho(m.celebrarGalaAnual()), key: const Key('gala'))),
        ],
      ),
    ]);
  }
}

// ── FUERA DE LA JAULA: DIARIO Y CUENTAS ────────────────────────────────────

class AppDiario extends _AppDeOficio {
  const AppDiario({super.key, required super.manager, super.alCambiar});
  @override
  State<AppDiario> createState() => _AppDiarioState();
}

class _AppDiarioState extends _EstadoDeApp<AppDiario> {
  @override
  Widget build(BuildContext context) {
    final List<String> diario = m.segundaVida?.diario ?? const [];
    return pagina(key: const Key('appDiario'), [
      PanelCard(
        etiqueta: 'Lo último',
        icono: Icons.history,
        children: [
          if (diario.isEmpty) Tx('Nada aún.', style: AppTheme.body(size: 12.5, color: AppColors.muted)),
          for (final l in diario.reversed.take(30))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Tx(l, style: AppTheme.body(size: 12.5, color: AppColors.text)),
            ),
        ],
      ),
      PanelCard(
        etiqueta: 'Noticias',
        icono: Icons.newspaper,
        children: [
          for (final n in m.socialNewsFeed.take(20))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Tx(n, style: AppTheme.body(size: 12, color: AppColors.silver)),
            ),
        ],
      ),
    ]);
  }
}

class AppCuentas extends _AppDeOficio {
  const AppCuentas({super.key, required super.manager, super.alCambiar});
  @override
  State<AppCuentas> createState() => _AppCuentasState();
}

class _AppCuentasState extends _EstadoDeApp<AppCuentas> {
  Widget _resumen(String titulo, IconData icono, Map<String, int> cuentas) {
    final List<MapEntry<String, int>> l = cuentas.entries.toList()..sort((a, b) => a.value.compareTo(b.value));
    final int total = cuentas.values.fold(0, (a, x) => a + x);
    return PanelCard(
      etiqueta: titulo,
      icono: icono,
      extra: fmtDinero(total),
      children: [
        if (l.isEmpty)
          Tx('Sin movimientos este año.', style: AppTheme.body(size: 13, color: AppColors.muted))
        else ...[
          // Lo que entra y lo que sale, con una barra que compara cada concepto.
          Row(children: [
            Expanded(child: _total('Entra', cuentas.values.where((v) => v > 0), AppColors.success)),
            const SizedBox(width: 8),
            Expanded(child: _total('Sale', cuentas.values.where((v) => v < 0), AppColors.danger)),
          ]),
          const SizedBox(height: 10),
          for (final e in l)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  Expanded(child: Tx(e.key, style: AppTheme.body(size: 13.5, color: AppColors.text))),
                  Tx(fmtDinero(e.value),
                      style: AppTheme.stat(size: 16, color: e.value >= 0 ? AppColors.success : AppColors.danger)),
                ]),
                const SizedBox(height: 3),
                Container(
                  height: 5,
                  color: AppColors.surface,
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: e.value.abs() / l.fold<int>(1, (a, x) => x.value.abs() > a ? x.value.abs() : a),
                    heightFactor: 1,
                    child: ColoredBox(color: e.value >= 0 ? AppColors.success : AppColors.danger),
                  ),
                ),
              ]),
            ),
        ],
      ],
    );
  }

  Widget _total(String rotulo, Iterable<int> cifras, Color color) => Container(
        padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
        decoration: ShapeDecoration(
          color: color.withValues(alpha: 0.1),
          shape: CorteBorder(cut: 8, side: BorderSide(color: color.withValues(alpha: 0.4))),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Tx(rotulo.toUpperCase(), style: AppTheme.label(size: 10)),
          Tx(fmtDinero(cifras.fold(0, (a, x) => a + x)), maxLines: 1, style: AppTheme.stat(size: 17, color: color)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final SegundaVida? v = m.segundaVida;
    return pagina(key: const Key('appCuentas'), [
      OctaCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Row(children: [
          const Icon(Icons.account_balance_wallet, color: AppColors.gold),
          const SizedBox(width: 10),
          Expanded(child: Tx('Tu dinero', style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700))),
          Tx(fmtDinero(m.money), style: AppTheme.stat(size: 18, color: m.money >= 0 ? AppColors.success : AppColors.danger)),
        ]),
      ),
      const SizedBox(height: 10),
      if (v?.promotora?.activa ?? false)
        _resumen('Promotora · ${m.year}', Icons.stadium, v!.promotora!.resumenDelAno(m.year)),
      if (v?.agencia?.activa ?? false) _resumen('Agencia · ${m.year}', Icons.handshake, v!.agencia!.resumenDelAno(m.year)),
      _resumen('Tú · ${m.year}', Icons.person, m.cuentasDelAno),
    ]);
  }
}

// ── EL ACCESO A OTRO OFICIO ────────────────────────────────────────────────

/// Una app que lleva a otro de tus oficios: cómo va y un botón para ir.
class AppAccesoAlRol extends StatelessWidget {
  final Manager manager;
  final Rol rol;
  final VoidCallback abrir;
  const AppAccesoAlRol({super.key, required this.manager, required this.rol, required this.abrir});

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 30),
        children: [
          OctaCard(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Icon(iconoDelRol(rol), color: AppTheme.skin.ink, size: 26),
                const SizedBox(width: 10),
                Expanded(child: Tx(nombreDelRol(rol).toUpperCase(), style: AppTheme.display(size: 20))),
              ]),
              const SizedBox(height: 6),
              Tx(estadoDelRol(manager, rol), style: AppTheme.body(size: 13, color: AppColors.silver)),
              const SizedBox(height: 12),
              CtaButton(key: Key('ir-${rol.name}'), label: 'Ir', icon: Icons.arrow_forward, onPressed: abrir),
            ]),
          ),
        ],
      );
}
