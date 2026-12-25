// ============================================================================
// EL SALÓN DE LA FAMA — tus carreras terminadas, con todo su detalle
//
// La lista de las carreras (con lo que suman entre todas, y por ligas) y la
// ficha de cada una. La ficha son secciones plegables (`SeccionesDeCarrera`)
// que también usa la pantalla de la retirada: por ligas, cinturones, la jaula,
// cómo ganaste y perdiste, rivales, premios, dinero, cómo acabaste, tu historia
// y todas las peleas. Los datos salen de lib/salon_de_la_fama.dart.
// ============================================================================
import 'dart:math';

import 'package:flutter/material.dart';

import 'career_legacy.dart';
import 'estadisticas.dart' show textoPct;
import 'fighter.dart';
import 'hitos.dart';
import 'salon_de_la_fama.dart';
import 'theme/app_theme.dart';
import 'theme/marca.dart';
import 'traduccion/traducir.dart';
import 'widgets/anim.dart';
import 'widgets/glow_bar.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';

/// Abre el salón de la fama.
Future<void> abrirSalonDeLaFama(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SalonDeLaFamaScreen()));

Color colorDelLegado(int titulos, int legado) =>
    titulos > 0 ? AppColors.gold : (legado >= 100 ? AppTheme.skin.ink : AppColors.chalk);

String _fecha(int mes, int ano) => ano <= 0 ? '' : (mes > 0 ? '$mes/$ano' : '$ano');

String _duracion(int segundos) {
  final int h = segundos ~/ 3600, m = (segundos % 3600) ~/ 60, s = segundos % 60;
  if (h > 0) return '${h}h ${m.toString().padLeft(2, '0')}m';
  return '$m:${s.toString().padLeft(2, '0')}';
}

// ============================================================================
// LA LISTA
// ============================================================================

class SalonDeLaFamaScreen extends StatefulWidget {
  const SalonDeLaFamaScreen({super.key});

  @override
  State<SalonDeLaFamaScreen> createState() => _SalonDeLaFamaScreenState();
}

class _SalonDeLaFamaScreenState extends State<SalonDeLaFamaScreen> {
  List<CareerRecord>? _carreras;

  /// true: por legado; false: de la más reciente a la primera.
  bool _porLegado = true;

  @override
  void initState() {
    super.initState();
    CareerLegacy.cargar().then((c) {
      if (mounted) setState(() => _carreras = c);
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<CareerRecord>? c = _carreras;
    return Scaffold(
      backgroundColor: AppColors.bg,
      extendBodyBehindAppBar: true,
      appBar: barraSobreCabecera(),
      body: c == null
          ? const SizedBox.shrink()
          : c.isEmpty
              ? ListView(padding: EdgeInsets.zero, children: [
                  _cabecera(),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: EmptyNote(
                      icono: Icons.emoji_events,
                      texto: 'Aún no hay nadie. Cuando un peleador tuyo cuelgue los guantes, entrará aquí con '
                          'toda su carrera: cada liga, cada cinturón y cada pelea.',
                    ),
                  ),
                ])
              : ListView(
                  key: const Key('salonDeLaFama'),
                  padding: const EdgeInsets.only(bottom: 28),
                  children: [
                    _cabecera(),
                    Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    _totales(c),
                    _ligasDeTodos(c),
                    const SizedBox(height: 6),
                    _orden(),
                    const SizedBox(height: 8),
                    for (final (i, r) in _ordenadas(c).indexed) _TarjetaDeCarrera(r, puesto: _porLegado ? i + 1 : null),
                    ]),
                    ),
                  ],
                ),
    );
  }

  /// El rótulo, sobre el fuego de oro: aquí solo entra quien se ha retirado.
  Widget _cabecera() {
    return FondoMarca(
      foco: const Alignment(0, 0.3),
      noche: true,
      piel: AppColors.gold,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + kToolbarHeight - 14, 16, 20),
        child: Column(children: [
          const Icon(Icons.emoji_events, color: AppColors.gold, size: 34),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: TituloMarca('Salón de la fama'.toUpperCase(), size: 40, color: AppColors.gold, maxLines: 1),
            ),
          ),
          const SizedBox(height: 10),
          const CintaMarca('Las carreras que ya terminaron', size: 12, color: AppColors.gold),
        ]),
      ),
    );
  }

  List<CareerRecord> _ordenadas(List<CareerRecord> c) {
    if (!_porLegado) return c;
    return [...c]..sort((a, b) {
        final int t = b.titulos.compareTo(a.titulos);
        return t != 0 ? t : b.legacyScore.compareTo(a.legacyScore);
      });
  }

  /// Cómo se ordena la lista: el elegido, lleno; el otro, para tocar. (Antes
  /// el elegido era un botón apagado y parecía el que no se podía usar.)
  Widget _orden() {
    return Row(children: [
      Tx('Ordenar', style: AppTheme.label(size: 10, color: AppColors.muted)),
      const SizedBox(width: 10),
      ChipCinta('Por legado',
          key: const Key('ordenLegado'),
          icono: Icons.emoji_events,
          elegida: _porLegado,
          onTap: () => setState(() => _porLegado = true)),
      const SizedBox(width: 8),
      ChipCinta('Las últimas',
          key: const Key('ordenUltimas'),
          icono: Icons.schedule,
          elegida: !_porLegado,
          onTap: () => setState(() => _porLegado = false)),
    ]);
  }

  /// Lo que suman todas tus carreras.
  Widget _totales(List<CareerRecord> c) {
    final List<CareerRecord> peleadores = c.where((x) => !x.esEntrenador).toList();
    final int titulos = c.fold(0, (a, x) => a + x.titulos);
    final int defensas = c.fold(0, (a, x) => a + x.defensas);
    final int peleas = peleadores.fold(0, (a, x) => a + x.peleas);
    final int ganadas = peleadores.fold(0, (a, x) => a + x.ganadas);
    final int kos = peleadores.fold(0, (a, x) => a + x.kos);
    final int subs = peleadores.fold(0, (a, x) => a + x.subs);
    final CareerRecord mejor = c.reduce((a, b) => a.legacyScore >= b.legacyScore ? a : b);
    Widget celda(String valor, String etiqueta, {Color? color}) => Expanded(
          child: Column(children: [
            Tx(valor, maxLines: 1, style: AppTheme.stat(size: 21, color: color)),
            const SizedBox(height: 2),
            Tx(etiqueta, textAlign: TextAlign.center, style: AppTheme.label(size: 8.5)),
          ]),
        );
    return OctaCard(
      cut: AppCut.hero,
      color: AppColors.gold.withValues(alpha: 0.08),
      border: AppColors.gold.withValues(alpha: 0.45),
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          celda('${c.length}', 'CARRERAS'),
          celda('$titulos', 'TÍTULOS', color: titulos > 0 ? AppColors.gold : null),
          celda('$defensas', 'DEFENSAS'),
          celda('$peleas', 'PELEAS'),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          celda('$ganadas', 'VICTORIAS', color: AppColors.success),
          celda('$kos', 'KO/TKO'),
          celda('$subs', 'SUMISIONES'),
          celda(peleas == 0 ? '—' : '${(ganadas * 100 / peleas).round()}%', 'GANADAS'),
        ]),
        const SizedBox(height: 12),
        Tx('Tu mejor carrera: ${mejor.nombre}, ${mejor.record}, ${traducir(mejor.legacyRank).toLowerCase()} con '
            '${mejor.legacyScore} puntos de legado.',
            textAlign: TextAlign.center,
            style: AppTheme.body(size: 12, color: AppColors.silver)),
      ]),
    );
  }

  /// El récord de todas tus carreras juntas en cada liga.
  Widget _ligasDeTodos(List<CareerRecord> c) {
    final Map<String, List<PeleaDeCarrera>> por = {};
    for (final x in c) {
      for (final p in x.detalle?.peleas ?? const <PeleaDeCarrera>[]) {
        por.putIfAbsent(p.liga.isEmpty ? 'Sin liga' : p.liga, () => []).add(p);
      }
    }
    if (por.isEmpty) return const SizedBox.shrink();
    final List<LigaDeCarrera> ligas = [for (final e in por.entries) LigaDeCarrera(e.key, e.value)]
      ..sort((a, b) {
        final int p = b.prestigio.compareTo(a.prestigio);
        return p != 0 ? p : b.peleas.length.compareTo(a.peleas.length);
      });
    return SeccionPlegable(
      id: 'salon-ligas-de-todos',
      titulo: 'Por ligas',
      icono: Icons.public,
      resumen: '${ligas.length} ${ligas.length == 1 ? 'liga' : 'ligas'}  ·  más peleas en ${ligas.reduce((a, b) => a.peleas.length >= b.peleas.length ? a : b).nombre}',
      cifra: '${ligas.length}',
      children: [for (final l in ligas) _FilaDeLiga(l, plegable: false)],
    );
  }
}

/// Una carrera en la lista: se toca para ver la ficha.
class _TarjetaDeCarrera extends StatelessWidget {
  final CareerRecord c;
  final int? puesto;
  const _TarjetaDeCarrera(this.c, {this.puesto});

  @override
  Widget build(BuildContext context) {
    final Color acento = colorDelLegado(c.titulos, c.legacyScore);
    final DetalleDeCarrera? d = c.detalle;
    final List<String> linea = [
      if (d != null && d.anoDebut > 0) '${d.anoDebut}–${d.anoRetiro}',
      if (c.edadRetiro > 0) 'retirado a los ${c.edadRetiro}',
      if (c.ligaFinal.isNotEmpty && c.ligaFinal != '—') c.ligaFinal,
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Pressable(
        scale: 0.985,
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => CarreraDelSalonScreen(c))),
        child: Container(
          decoration: AppTheme.panel(
            gradient: LinearGradient(colors: [acento.withValues(alpha: 0.14), AppColors.card], stops: const [0, 0.6]),
            border: acento.withValues(alpha: 0.45),
          ),
          padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
          child: Row(children: [
            if (puesto != null) ...[
              SizedBox(
                width: 30,
                child: Tx('#$puesto', style: AppTheme.stat(size: 16, color: puesto! <= 3 ? AppColors.gold : AppColors.muted)),
              ),
              const SizedBox(width: 4),
            ],
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(c.nombre.toUpperCase(),
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 17)),
                if (c.apodo.isNotEmpty)
                  Tx('"${c.apodo}"',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(size: 11.5, color: AppColors.silver)),
                const SizedBox(height: 3),
                Tx(linea.join('  ·  '),
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 11, color: AppColors.muted)),
                const SizedBox(height: 5),
                Row(children: [
                  TagChip(c.legacyRank, color: acento),
                  if (c.titulos > 0) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.emoji_events, color: AppColors.gold, size: 15),
                    const SizedBox(width: 2),
                    Tx('${c.titulos}', style: AppTheme.stat(size: 14, color: AppColors.gold)),
                  ],
                  if (c.defensas > 0) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.shield, color: AppColors.silver, size: 14),
                    const SizedBox(width: 2),
                    Tx('${c.defensas}', style: AppTheme.stat(size: 14, color: AppColors.silver)),
                  ],
                ]),
              ]),
            ),
            const SizedBox(width: 8),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Tx(c.record, style: AppTheme.stat(size: 24, color: acento)),
              Tx('${c.legacyScore} pts', style: AppTheme.body(size: 11, color: AppColors.muted)),
            ]),
            const SizedBox(width: 2),
            const Icon(Icons.chevron_right, color: AppColors.muted, size: 20),
          ]),
        ),
      ),
    );
  }
}

// ============================================================================
// LA FICHA DE UNA CARRERA DEL SALÓN
// ============================================================================

class CarreraDelSalonScreen extends StatelessWidget {
  final CareerRecord c;
  const CarreraDelSalonScreen(this.c, {super.key});

  @override
  Widget build(BuildContext context) {
    final Color acento = colorDelLegado(c.titulos, c.legacyScore);
    final DetalleDeCarrera? d = c.detalle;
    return Scaffold(
      backgroundColor: AppColors.bg,
      extendBodyBehindAppBar: true,
      appBar: barraSobreCabecera(),
      body: ListView(
        key: const Key('fichaDelSalon'),
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          CabeceraDeCarrera(
            nombre: c.nombre,
            apodo: c.apodo,
            acento: acento,
            campeon: c.titulos > 0,
            arriba: MediaQuery.paddingOf(context).top + kToolbarHeight - 12,
            linea: c.anosCarrera > 0 || c.edadRetiro > 0
                ? 'Se retiró a los ${c.edadRetiro} años, tras ${c.anosCarrera} ${c.anosCarrera == 1 ? "año" : "años"} de carrera'
                : '',
          ),
          const SizedBox(height: 14),
          Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (c.motivo.isNotEmpty)
            OctaCard(child: Tx(c.motivo, style: AppTheme.body(size: 13, height: 1.45, color: AppColors.silver))),
          RecordGrande(
            record: c.record,
            acento: acento,
            etiqueta: c.deporte.isEmpty ? 'RÉCORD PROFESIONAL' : 'RÉCORD EN COMPETICIÓN',
            linea: c.deporte.isNotEmpty
                ? '${c.kos} antes del final, ${c.victorias == 0 ? 0 : (c.kos * 100 / c.victorias).round()} % de finalización'
                : c.victorias + c.derrotas > 0
                ? '${c.kos} KO/TKO, ${c.subs} sumisiones, '
                    '${c.victorias == 0 ? 0 : ((c.kos + c.subs) * 100 / c.victorias).round()} % de finalización'
                : '',
            amateur: c.amateur,
          ),
          if (c.titulos > 0) TitulosMundiales(c.titulos, c.defensas),
          LegadoDeCarrera(rango: c.legacyRank, puntos: c.legacyScore, veredicto: c.veredicto, acento: acento),
          if (d != null)
            SeccionesDeCarrera(d, id: 'salon-${c.nombre}-${c.record}')
          else if (c.deporte.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Tx(
                c.esEntrenador
                    ? 'De las carreras de entrenador se guarda el récord de las peleas que dirigiste y los campeones que hiciste.'
                    : 'Esta carrera terminó antes de que el salón guardara el detalle: solo queda lo básico.',
                style: AppTheme.body(size: 12, color: AppColors.muted),
              ),
            ),
          ]),
          ),
        ],
      ),
    );
  }
}

// ── Piezas comunes con la pantalla de la retirada ─────────────────────────

/// La cabecera de una carrera, como un cartel: el fuego del color de su
/// legado (oro si fue campeón), el apellido con contorno y la cinta encima.
/// Ocupa todo el ancho; [arriba] deja sitio a la barra de estado o a la de la app.
class CabeceraDeCarrera extends StatelessWidget {
  final String nombre, apodo, linea, etiqueta;
  final Color acento;
  final bool campeon;
  final double arriba;
  const CabeceraDeCarrera(
      {super.key,
      required this.nombre,
      required this.apodo,
      required this.acento,
      this.linea = '',
      this.etiqueta = '',
      this.campeon = false,
      this.arriba = 0});

  @override
  Widget build(BuildContext context) {
    final List<String> partes = nombre.trim().split(RegExp(r'\s+'));
    final String nombrePila = partes.length > 1 ? partes.sublist(0, partes.length - 1).join(' ') : '';
    final Color color = campeon ? AppColors.gold : acento;
    return FondoMarca(
      foco: const Alignment(0, 0.2),
      noche: true,
      piel: color,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, arriba + 20, 16, 22),
        child: Column(children: [
          if (etiqueta.isNotEmpty) ...[
            CintaMarca(etiqueta, size: 13, color: color),
            const SizedBox(height: 16),
          ],
          if (nombrePila.isNotEmpty)
            Tx(nombrePila.toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.display(size: 20, color: AppColors.silver, weight: FontWeight.w500)),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: TituloMarca(partes.last.toUpperCase(),
                  size: 58, color: campeon ? AppColors.gold : Colors.white, maxLines: 1),
            ),
          ),
          if (apodo.isNotEmpty)
            Tx('"$apodo"', textAlign: TextAlign.center, style: AppTheme.body(size: 15, color: AppColors.chalk)),
          if (linea.isNotEmpty) ...[
            const SizedBox(height: 8),
            Tx(linea, textAlign: TextAlign.center, style: AppTheme.body(size: 13, color: AppColors.silver)),
          ],
        ]),
      ),
    );
  }
}

class RecordGrande extends StatelessWidget {
  final String record, linea, amateur;
  final Color acento;
  final String etiqueta;
  const RecordGrande(
      {super.key, required this.record, required this.acento, this.linea = '', this.amateur = '', this.etiqueta = 'RÉCORD PROFESIONAL'});

  @override
  Widget build(BuildContext context) {
    return OctaCard(
      cut: AppCut.hero,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
      child: Column(children: [
        Tx(etiqueta, style: AppTheme.label(size: 10)),
        const SizedBox(height: 8),
        Tx(record, style: AppTheme.stat(size: 68, color: acento)),
        if (linea.isNotEmpty) ...[
          const SizedBox(height: 10),
          Tx(linea, textAlign: TextAlign.center, style: AppTheme.body(size: 13, color: AppColors.silver)),
        ],
        if (amateur.isNotEmpty && amateur != '0-0') ...[
          const SizedBox(height: 4),
          Tx('Amateur: $amateur', style: AppTheme.body(size: 12, color: AppColors.muted)),
        ],
      ]),
    );
  }
}

class TitulosMundiales extends StatelessWidget {
  final int titulos, defensas;
  const TitulosMundiales(this.titulos, this.defensas, {super.key});

  @override
  Widget build(BuildContext context) {
    return OctaCard(
      color: AppColors.gold.withValues(alpha: 0.1),
      border: AppColors.gold.withValues(alpha: 0.5),
      child: Row(children: [
        const Icon(Icons.emoji_events, color: AppColors.gold, size: 28),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx('$titulos ${titulos == 1 ? "TÍTULO MUNDIAL" : "TÍTULOS MUNDIALES"}',
                style: AppTheme.display(size: 18, color: AppColors.gold)),
            const SizedBox(height: 2),
            Tx(defensas == 0 ? 'Sin defensas del cinturón' : '$defensas ${defensas == 1 ? "defensa" : "defensas"} del cinturón',
                style: AppTheme.body(size: 12.5, color: AppColors.silver)),
          ]),
        ),
      ]),
    );
  }
}

class LegadoDeCarrera extends StatelessWidget {
  final String rango, veredicto;
  final int puntos;
  final Color acento;
  const LegadoDeCarrera(
      {super.key, required this.rango, required this.puntos, required this.veredicto, required this.acento});

  @override
  Widget build(BuildContext context) {
    return OctaCard(
      padding: const EdgeInsets.all(16),
      border: acento.withValues(alpha: 0.45),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Tx('LEGADO', textAlign: TextAlign.center, style: AppTheme.label(size: 10)),
        const SizedBox(height: 6),
        Tx(rango, textAlign: TextAlign.center, style: AppTheme.display(size: 34, color: acento)),
        const SizedBox(height: 2),
        Tx('$puntos puntos de legado', textAlign: TextAlign.center, style: AppTheme.body(size: 12.5, color: AppColors.muted)),
        if (veredicto.isNotEmpty) ...[
          const SizedBox(height: 10),
          Tx(veredicto,
              textAlign: TextAlign.center, style: AppTheme.body(size: 14.5, color: AppColors.text, height: 1.45)),
        ],
      ]),
    );
  }
}

// ============================================================================
// LAS SECCIONES PLEGABLES
// ============================================================================

/// Todo el detalle de una carrera, en secciones que se abren.
class SeccionesDeCarrera extends StatelessWidget {
  final DetalleDeCarrera d;

  /// Único por carrera: las secciones recuerdan si estaban abiertas.
  final String id;
  const SeccionesDeCarrera(this.d, {super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final List<LigaDeCarrera> ligas = d.ligas;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (ligas.isNotEmpty)
        SeccionPlegable(
          id: '$id-ligas',
          titulo: 'Por ligas',
          icono: Icons.public,
          abiertaAlEmpezar: true,
          resumen: ligas.length == 1
              ? 'Toda la carrera en ${ligas.first.nombre}'
              : '${ligas.length} ligas  ·  la más alta, ${ligas.first.nombre} (${ligas.first.record})',
          cifra: '${ligas.length}',
          children: [for (final l in ligas) _FilaDeLiga(l)],
        ),
      if (d.reinados.isNotEmpty) _cinturones(),
      _laJaula(),
      _comoGanasteYPerdiste(),
      if (d.cruces.isNotEmpty) _rivales(),
      if (d.premios.isNotEmpty) _premios(),
      if (d.dinero.isNotEmpty) _dinero(),
      _asiAcabaste(),
      if (d.historia.isNotEmpty) _historia(),
      if (d.peleas.isNotEmpty)
        SeccionPlegable(
          id: '$id-peleas',
          titulo: 'Todas las peleas',
          icono: Icons.list_alt,
          resumen: d.peleas.length >= kPeleasGuardadas
              ? 'Las ${d.peleas.length} últimas, de la última a la primera'
              : '${d.peleas.length} peleas, de la última a la primera',
          cifra: '${d.peleas.length}',
          children: [
            for (final (i, p) in d.peleas.indexed) ...[
              if (i > 0) const Divider(height: 1),
              FilaDePelea(p),
            ],
          ],
        ),
    ]);
  }

  Widget _cinturones() {
    final int defensas = d.reinados.fold(0, (a, r) => a + r.defensas);
    final int meses = d.reinados.fold(0, (a, r) => a + r.meses);
    return SeccionPlegable(
      id: '$id-cinturones',
      titulo: 'Cinturones',
      icono: Icons.emoji_events,
      aviso: true,
      resumen: '${d.reinados.length} ${d.reinados.length == 1 ? 'reinado' : 'reinados'}  ·  $defensas '
          '${defensas == 1 ? 'defensa' : 'defensas'}  ·  $meses meses de campeón',
      cifra: '${d.reinados.length}',
      children: [
        for (final r in d.reinados)
          _Bloque(
            color: AppColors.gold,
            children: [
              Row(children: [
                const Icon(Icons.emoji_events, color: AppColors.gold, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Tx('${r.liga}  ·  ${nombrePeso(r.peso)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.display(size: 15, color: AppColors.gold)),
                ),
                if (r.alRetirarte) const TagChip('Se retiró campeón', color: AppColors.gold),
              ]),
              const SizedBox(height: 6),
              Tx('Del ${_fecha(r.desdeMes, r.desdeAno)} al ${_fecha(r.hastaMes, r.hastaAno)}  ·  ${r.meses} meses',
                  style: AppTheme.body(size: 12, color: AppColors.silver)),
              Tx(r.defensas == 0 ? 'Sin defensas' : '${r.defensas} ${r.defensas == 1 ? 'defensa' : 'defensas'} del título',
                  style: AppTheme.body(size: 12, color: AppColors.silver)),
            ],
          ),
      ],
    );
  }

  Widget _laJaula() {
    final int? precision = d.precision;
    final PeleaDeCarrera? mejor = d.mejorActuacion;
    final PeleaDeCarrera? rapido = d.finalMasRapido;
    return SeccionPlegable(
      id: '$id-jaula',
      titulo: 'En la jaula',
      icono: Icons.sports_mma,
      resumen: [
        'Racha más larga: ${d.rachaMasLarga}',
        if (precision != null) 'precisión ${textoPct(precision)}',
        if (d.notaMedia > 0) 'nota media ${d.notaMedia.toStringAsFixed(1)}',
      ].join('  ·  '),
      children: [
        _Bloque(children: [
          _Dato('Racha de victorias más larga', '${d.rachaMasLarga}'),
          _Dato('Peleas por un título', '${d.peleasDeTitulo}'),
          _Dato('Bonos de la noche', '${d.bonos}'),
          _Dato('Finales en el primer asalto', '${d.victoriasEnElPrimero}'),
          if (d.segundosEnLaJaula > 0) _Dato('Tiempo en la jaula', _duracion(d.segundosEnLaJaula)),
          if (d.notaMedia > 0) _Dato('Nota media de tus actuaciones', d.notaMedia.toStringAsFixed(1)),
          if (mejor != null)
            _Dato('Tu mejor actuación', '${mejor.nota.toStringAsFixed(1)} contra ${mejor.rival}'),
          if (rapido != null)
            _Dato('El final más rápido', '${_duracion(rapido.segundos)} contra ${rapido.rival}'),
        ]),
        if (d.peleasConEstadisticas > 0)
          _Bloque(
            titulo: 'Las estadísticas oficiales de ${d.peleasConEstadisticas} peleas',
            children: [
              _Dato('Golpes conectados', '${d.golpes} de ${d.golpesLanzados}  (${textoPct(d.precision)})'),
              _Dato('Golpes recibidos', '${d.golpesRecibidos}'),
              _Dato('Diferencia de golpes', '${d.golpes - d.golpesRecibidos >= 0 ? '+' : ''}${d.golpes - d.golpesRecibidos}'),
              _Dato('Derribos', '${d.derribos} de ${d.derribosIntentados}  (${textoPct(d.exitoEnDerribos)})'),
              _Dato('Derribos que te hicieron', '${d.derribosRecibidos}'),
              _Dato('Caídas que diste', '${d.caidas}'),
              _Dato('Caídas que sufriste', '${d.caidasRecibidas}'),
              _Dato('Intentos de sumisión', '${d.sumisionesIntentadas}'),
              _Dato('Tiempo de control', _duracion(d.controlSeg)),
              _Dato('Golpes por pelea', (d.golpes / d.peleasConEstadisticas).toStringAsFixed(1)),
            ],
          ),
      ],
    );
  }

  Widget _comoGanasteYPerdiste() {
    final int g = d.victoriasPorKo + d.victoriasPorSumision + d.victoriasPorDecision;
    final int p = d.derrotasPorKo + d.derrotasPorSumision + d.derrotasPorDecision;
    return SeccionPlegable(
      id: '$id-metodos',
      titulo: 'Cómo ganaste y perdiste',
      icono: Icons.pie_chart,
      resumen: '$g victorias  ·  $p derrotas',
      children: [
        _Bloque(titulo: 'Victorias', children: [
          _Barra('KO/TKO', d.victoriasPorKo, g, AppColors.success),
          _Barra('Sumisión', d.victoriasPorSumision, g, AppColors.success),
          _Barra('Decisión', d.victoriasPorDecision, g, AppColors.success),
        ]),
        _Bloque(titulo: 'Derrotas', children: [
          _Barra('KO/TKO', d.derrotasPorKo, p, AppColors.danger),
          _Barra('Sumisión', d.derrotasPorSumision, p, AppColors.danger),
          _Barra('Decisión', d.derrotasPorDecision, p, AppColors.danger),
        ]),
      ],
    );
  }

  Widget _rivales() {
    final List<Cruce> c = d.cruces;
    return SeccionPlegable(
      id: '$id-rivales',
      titulo: 'Rivales',
      icono: Icons.people,
      resumen: 'Con ${c.length == 1 ? 'uno' : c.length} peleaste más de una vez  ·  ${c.first.rival}, ${c.first.peleas} veces',
      cifra: '${c.length}',
      children: [
        _Bloque(children: [
          for (final x in c.take(12))
            _Dato(x.rival, '${x.record}  ·  ${x.peleas} ${x.peleas == 1 ? 'pelea' : 'peleas'}',
                color: x.victorias > x.derrotas
                    ? AppColors.success
                    : (x.derrotas > x.victorias ? AppColors.danger : AppColors.silver)),
        ]),
      ],
    );
  }

  Widget _premios() {
    final List<(int, String)> l = [...d.premios]..sort((a, b) => a.$1.compareTo(b.$1));
    return SeccionPlegable(
      id: '$id-premios',
      titulo: 'Premios',
      icono: Icons.military_tech,
      resumen: '${l.length} ${l.length == 1 ? 'premio' : 'premios'} de la gala anual',
      cifra: '${l.length}',
      children: [
        _Bloque(children: [
          for (final p in l)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                SizedBox(width: 48, child: Tx('${p.$1}', style: AppTheme.stat(size: 14, color: AppColors.gold))),
                Expanded(child: Tx(p.$2, style: AppTheme.body(size: 12.5, color: AppColors.text))),
              ]),
            ),
        ]),
      ],
    );
  }

  Widget _dinero() {
    final List<MapEntry<String, int>> l = d.dinero.entries.where((e) => e.value != 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final int maximo = l.fold(1, (a, e) => max(a, e.value.abs()));
    return SeccionPlegable(
      id: '$id-dinero',
      titulo: 'El dinero',
      icono: Icons.account_balance,
      resumen: 'Ganaste ${fmtDinero(d.dineroGanado)} y gastaste ${fmtDinero(-d.dineroGastado)}',
      children: [
        _Bloque(
          titulo: d.dineroDesde > d.anoDebut && d.dineroDesde > 0 ? 'Las cuentas desde ${d.dineroDesde}' : null,
          children: [
            for (final e in l)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    Expanded(child: Tx(e.key, style: AppTheme.body(size: 12.5, color: AppColors.silver))),
                    Tx('${e.value > 0 ? '+' : ''}${fmtDinero(e.value)}',
                        style: AppTheme.stat(size: 14, color: e.value > 0 ? AppColors.success : AppColors.danger)),
                  ]),
                  const SizedBox(height: 3),
                  GlowBar(
                      value: e.value.abs() / maximo,
                      color: e.value > 0 ? AppColors.success : AppColors.danger,
                      height: 4),
                ]),
              ),
          ],
        ),
      ],
    );
  }

  Widget _asiAcabaste() {
    return SeccionPlegable(
      id: '$id-final',
      titulo: 'Así acabaste',
      icono: Icons.person,
      resumen: [
        if (d.peso.isNotEmpty) nombrePeso(d.peso),
        if (d.estilo.isNotEmpty) d.estilo,
        '${cifraCorta(d.seguidores)} seguidores',
      ].join('  ·  '),
      children: [
        _Bloque(children: [
          if (d.anoDebut > 0) _Dato('Debut', d.edadDebut > 0 ? '${d.anoDebut}, con ${d.edadDebut} años' : '${d.anoDebut}'),
          if (d.peso.isNotEmpty) _Dato('Categoría', nombrePeso(d.peso)),
          if (d.estilo.isNotEmpty) _Dato('Estilo', d.estilo),
          _Dato('Seguidores', cifraCorta(d.seguidores)),
          _Dato('Mejor puesto libra por libra', d.mejorP4P >= 99 ? 'Nunca entró' : '#${d.mejorP4P}'),
        ]),
        if (d.atributos.isNotEmpty)
          _Bloque(titulo: 'Sus atributos al retirarse', children: [
            for (final e in d.atributos.entries) StatLine(e.key, e.value),
          ]),
      ],
    );
  }

  Widget _historia() {
    return SeccionPlegable(
      id: '$id-historia',
      titulo: 'Su historia',
      icono: Icons.timeline,
      resumen: '${d.historia.length} momentos, del debut a la retirada',
      cifra: '${d.historia.length}',
      children: [
        _Bloque(children: [
          for (final h in d.historia)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(_iconoHito(h.tipo), size: 16, color: _colorHito(h.tipo)),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tx(h.titulo, style: AppTheme.body(size: 12.5, color: AppColors.text, weight: FontWeight.w600)),
                    if (h.detalle.isNotEmpty)
                      Tx(h.detalle, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
                  ]),
                ),
                const SizedBox(width: 6),
                Tx(_fecha(h.mes, h.ano), style: AppTheme.body(size: 11, color: AppColors.muted)),
              ]),
            ),
        ]),
      ],
    );
  }
}

IconData _iconoHito(TipoHito t) => switch (t) {
      TipoHito.debut => Icons.flag,
      TipoHito.victoria => Icons.check_circle,
      TipoHito.finalizacion => Icons.flash_on,
      TipoHito.titulo => Icons.emoji_events,
      TipoHito.defensa => Icons.shield,
      TipoHito.record => Icons.menu_book,
      TipoHito.actuacion => Icons.star,
      TipoHito.temporada => Icons.flag_circle,
      TipoHito.entrenador => Icons.sports,
      TipoHito.pupilo => Icons.person_add_alt_1,
      TipoHito.retirada => Icons.waving_hand,
      TipoHito.otro => Icons.circle,
      TipoHito.vida => Icons.favorite,
    };

Color _colorHito(TipoHito t) => switch (t) {
      TipoHito.titulo || TipoHito.defensa || TipoHito.record => AppColors.gold,
      TipoHito.actuacion || TipoHito.temporada => AppColors.success,
      _ => AppColors.chalk,
    };

/// Una liga de la carrera: las cifras y, al tocarla, sus peleas.
class _FilaDeLiga extends StatefulWidget {
  final LigaDeCarrera l;

  /// false: solo las cifras (en el resumen de todas las carreras).
  final bool plegable;
  const _FilaDeLiga(this.l, {this.plegable = true});

  @override
  State<_FilaDeLiga> createState() => _FilaDeLigaState();
}

class _FilaDeLigaState extends State<_FilaDeLiga> {
  bool _abierta = false;

  @override
  Widget build(BuildContext context) {
    final LigaDeCarrera l = widget.l;
    final Color c = l.titulosGanados > 0 ? AppColors.gold : (l.porcentaje >= 60 ? AppColors.success : AppColors.chalk);
    final String anos = l.desde == 0 ? '' : (l.desde == l.hasta ? '${l.desde}' : '${l.desde}–${l.hasta}');
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: AppTheme.panel(border: c.withValues(alpha: _abierta ? 0.6 : 0.3)),
        padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Pressable(
            scale: 0.99,
            onTap: widget.plegable ? () => setState(() => _abierta = !_abierta) : null,
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Tx(l.nombre,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 15, color: c)),
                  Tx(
                    [
                      '${l.peleas.length} ${l.peleas.length == 1 ? 'pelea' : 'peleas'}',
                      if (anos.isNotEmpty) anos,
                      '${l.porcentaje}% ganadas',
                    ].join('  ·  '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 11, color: AppColors.muted),
                  ),
                ]),
              ),
              Tx(l.record, style: AppTheme.stat(size: 20, color: c)),
              if (widget.plegable) ...[
                const SizedBox(width: 2),
                AnimatedRotation(
                  turns: _abierta ? 0.5 : 0,
                  duration: AppMotion.of(context, AppMotion.quick),
                  child: const Icon(Icons.expand_more, color: AppColors.muted, size: 20),
                ),
              ],
            ]),
          ),
          const SizedBox(height: 6),
          Row(children: [
            _Mini('${l.kos}', 'KO/TKO'),
            _Mini('${l.sumisiones}', 'SUMISIÓN'),
            _Mini('${l.decisiones}', 'DECISIÓN'),
            _Mini('${l.peleasDeTitulo}', 'TÍTULO', color: l.peleasDeTitulo > 0 ? AppColors.gold : null),
            _Mini('${l.bonos}', 'BONOS'),
          ]),
          if (l.titulosGanados > 0 || l.notaMedia > 0) ...[
            const SizedBox(height: 6),
            Tx(
              [
                if (l.titulosGanados > 0)
                  '${l.titulosGanados} ${l.titulosGanados == 1 ? 'pelea por el título ganada' : 'peleas por el título ganadas'}',
                if (l.notaMedia > 0) 'nota media ${l.notaMedia.toStringAsFixed(1)}',
              ].join('  ·  '),
              style: AppTheme.body(size: 11.5, color: AppColors.silver),
            ),
          ],
          if (_abierta) ...[
            const SizedBox(height: 6),
            const Divider(height: 1),
            for (final (i, p) in l.peleas.indexed) ...[
              if (i > 0) const Divider(height: 1),
              FilaDePelea(p, conLiga: false),
            ],
          ],
        ]),
      ),
    );
  }
}

/// Una pelea de la carrera.
class FilaDePelea extends StatelessWidget {
  final PeleaDeCarrera p;
  final bool conLiga;
  const FilaDePelea(this.p, {super.key, this.conLiga = true});

  @override
  Widget build(BuildContext context) {
    final String cuando = _fecha(p.mes, p.ano);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        ResultMark(p.resultado, size: 28),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(
                child: Tx(p.rival,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
              ),
              if (p.porTitulo) ...[
                const SizedBox(width: 5),
                const Icon(Icons.emoji_events, color: AppColors.gold, size: 14),
              ],
              if (p.bono.isNotEmpty) ...[
                const SizedBox(width: 4),
                const Icon(Icons.star, color: AppColors.gold, size: 14),
              ],
            ]),
            Tx(
              // Las siglas: el nombre entero se comía la fecha.
              [if (conLiga && p.liga.isNotEmpty) ligaPorNombre(p.liga)?.siglas ?? p.liga, if (cuando.isNotEmpty) cuando]
                  .join('  ·  '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.body(size: 10.5, color: AppColors.muted),
            ),
          ]),
        ),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: Tx(p.comoAcabo,
                textAlign: TextAlign.right,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 11, color: AppColors.silver, weight: FontWeight.w500)),
          ),
          Tx(p.bono.isNotEmpty ? p.bono : 'Asalto ${p.asalto}${p.nota > 0 ? '  ·  nota ${p.nota.toStringAsFixed(1)}' : ''}',
              style: AppTheme.body(size: 10, color: p.bono.isNotEmpty ? AppColors.gold : AppColors.muted)),
        ]),
      ]),
    );
  }
}

// ── Piezas pequeñas ────────────────────────────────────────────────────────

class _Bloque extends StatelessWidget {
  final String? titulo;
  final Color? color;
  final List<Widget> children;
  const _Bloque({this.titulo, this.color, required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: AppTheme.panel(border: (color ?? AppColors.chalk).withValues(alpha: 0.25)),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (titulo != null) ...[
            Tx(titulo!, style: AppTheme.body(size: 11.5, color: AppColors.muted, weight: FontWeight.w600)),
            const SizedBox(height: 4),
          ],
          ...children,
        ]),
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  final String etiqueta, valor;
  final Color? color;
  const _Dato(this.etiqueta, this.valor, {this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Tx(etiqueta, style: AppTheme.body(size: 12.5, color: AppColors.silver))),
        const SizedBox(width: 10),
        // Pegado a la derecha y con tope: una cifra corta no se queda en medio.
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 170),
          child: Tx(valor,
              textAlign: TextAlign.right,
              style: AppTheme.body(size: 12.5, color: color ?? AppColors.text, weight: FontWeight.w700)),
        ),
      ]),
    );
  }
}

class _Barra extends StatelessWidget {
  final String etiqueta;
  final int n, total;
  final Color color;
  const _Barra(this.etiqueta, this.n, this.total, this.color);

  @override
  Widget build(BuildContext context) {
    final int pct = total == 0 ? 0 : (n * 100 / total).round();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        SizedBox(width: 84, child: Tx(etiqueta, style: AppTheme.body(size: 12, color: AppColors.silver))),
        Expanded(child: GlowBar(value: total == 0 ? 0 : n / total, color: color, height: 7)),
        const SizedBox(width: 10),
        SizedBox(
          width: 64,
          child: Tx('$n  ($pct%)', textAlign: TextAlign.right, style: AppTheme.stat(size: 13, color: AppColors.text)),
        ),
      ]),
    );
  }
}

class _Mini extends StatelessWidget {
  final String valor, etiqueta;
  final Color? color;
  const _Mini(this.valor, this.etiqueta, {this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(children: [
        Tx(valor, style: AppTheme.stat(size: 15, color: color ?? AppColors.text)),
        Tx(etiqueta, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.label(size: 7.5)),
      ]),
    );
  }
}
