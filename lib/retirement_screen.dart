// ============================================================================
// PANTALLA DE RETIRADA — EL LEGADO
//
// Hasta ahora la carrera no terminaba nunca: el peleador envejecía y perdía
// stats indefinidamente sin que la partida cerrase. Esta pantalla es el punto
// final: muestra lo que ha sido la carrera y deja empezar otra.
//
// Recibe un `CareerSummary` inmutable, no el Manager: cuando se llega aquí el
// Manager ya no debe avanzar, y depender de él invitaba a que un autoguardado
// tardío cambiara los números bajo los pies del jugador.
// ============================================================================
import 'package:flutter/material.dart';
import 'career_legacy.dart';
import 'manager.dart';
import 'home_screen.dart';
import 'elegir_pupilo_screen.dart';
import 'main.dart';
import 'despues_screen.dart';
import 'save_game.dart';
import 'app_lang.dart';
import 'theme/app_theme.dart';
import 'widgets/anim.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';

class RetirementScreen extends StatefulWidget {
  final CareerSummary resumen;

  /// La carrera, para poder esperar una llamada y volver. null en las
  /// pantallas que solo enseñan el legado.
  final Manager? manager;
  const RetirementScreen({super.key, required this.resumen, this.manager});

  @override
  State<RetirementScreen> createState() => _RetirementScreenState();
}

class _RetirementScreenState extends State<RetirementScreen> {
  List<CareerRecord> _anteriores = const [];

  @override
  void initState() {
    super.initState();
    _registrar();
  }

  /// La carrera entra en el salón de la fama al llegar aquí, no antes: es el
  /// único punto por el que pasan todas las retiradas, voluntarias y forzadas.
  Future<void> _registrar() async {
    final previas = await CareerLegacy.cargar();
    await CareerLegacy.registrar(widget.resumen);
    if (mounted) setState(() => _anteriores = previas);
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.resumen;
    final Color acento = r.titulos > 0
        ? AppColors.gold
        : r.legacyScore >= 100
            ? AppTheme.skin.ink
            : AppColors.chalk;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: EntranceFade(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _cabecera(r, acento),
                const SizedBox(height: 16),
                if (r.seVaCampeon) _despedidaDeCampeon(r) else _motivo(r),
                _recordGrande(r, acento),
                _rejilla(r),
                if (r.titulos > 0) _titulos(r),
                if (r.mejorVictoria != null) _mejorVictoria(r),
                _ligas(r),
                _legado(r, acento),
                if (_anteriores.isNotEmpty) _salonDeLaFama(),
                const SizedBox(height: 12),
                _botones(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Bloques ───────────────────────────────────────────────────────────

  Widget _cabecera(CareerSummary r, Color acento) {
    final List<String> partes = r.nombre.trim().split(RegExp(r'\s+'));
    final String nombre = partes.length > 1 ? partes.sublist(0, partes.length - 1).join(' ') : '';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Tx(t('careerEnd'), style: AppTheme.label(size: 11, color: acento)),
      const SizedBox(height: 10),
      if (nombre.isNotEmpty)
        Tx(nombre.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.display(size: 22, color: AppColors.silver, weight: FontWeight.w500)),
      Tx(partes.last.toUpperCase(),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTheme.display(size: 52, spacing: 0.3).copyWith(height: 1.05)),
      if (r.apodo.isNotEmpty) ...[
        const SizedBox(height: 2),
        Tx('"${r.apodo}"', style: AppTheme.body(size: 15, color: AppColors.silver)),
      ],
      const SizedBox(height: 6),
      Tx(
          'Se retira a los ${r.edadRetiro} años, tras ${r.anosCarrera} '
          '${r.anosCarrera == 1 ? "año" : "años"} de carrera',
          style: AppTheme.body(size: 13, color: AppColors.muted)),
    ]);
  }

  Widget _motivo(CareerSummary r) {
    if (r.motivo.isEmpty) return const SizedBox.shrink();
    return OctaCard(
      border: AppColors.danger.withValues(alpha: 0.4),
      child: Tx(r.motivo, style: AppTheme.body(size: 13.5, height: 1.45)),
    );
  }

  /// Huevo de Pascua (huevos.dart): retirarse campeón pasados los 40. Ocupa
  /// el sitio del motivo, que aquí sobra.
  Widget _despedidaDeCampeon(CareerSummary r) {
    return OctaCard(
      key: const Key('despedidaDeCampeon'),
      cut: AppCut.hero,
      color: AppColors.gold.withValues(alpha: 0.12),
      border: AppColors.gold.withValues(alpha: 0.7),
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Icon(Icons.emoji_events, color: AppColors.gold, size: 34),
        const SizedBox(height: 8),
        Tx('SE VA CON EL CINTURÓN PUESTO',
            textAlign: TextAlign.center, style: AppTheme.display(size: 22, color: AppColors.gold)),
        const SizedBox(height: 8),
        Tx(
            'A los ${r.edadRetiro} años y campeón${r.ligaDelAdios.isEmpty ? '' : ' de ${r.ligaDelAdios}'}. '
            'Casi nadie se va así: a los demás los retira una derrota. Tú dejas los guantes en el centro '
            'de la jaula, con el cinturón al lado, y te vas sin mirar atrás.',
            textAlign: TextAlign.center,
            style: AppTheme.body(size: 13.5, color: AppColors.text, height: 1.45)),
      ]),
    );
  }

  Widget _recordGrande(CareerSummary r, Color acento) {
    return OctaCard(
      cut: AppCut.hero,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
      child: Column(children: [
        Tx(t('proRecord'), style: AppTheme.label(size: 10)),
        const SizedBox(height: 8),
        Tx(r.record, style: AppTheme.stat(size: 68, color: acento)),
        const SizedBox(height: 10),
        Tx('${r.kos} KO/TKO, ${r.subs} sumisiones, ${r.tasaFinalizacion} % de finalización',
            textAlign: TextAlign.center,
            style: AppTheme.body(size: 13, color: AppColors.silver)),
        if (r.amateur.isNotEmpty) ...[
          const SizedBox(height: 4),
          Tx('Amateur: ${r.amateur}', style: AppTheme.body(size: 12, color: AppColors.muted)),
        ],
      ]),
    );
  }

  Widget _rejilla(CareerSummary r) {
    Widget celda(String valor, String etiqueta) {
      return Expanded(
        child: Column(children: [
          Tx(valor, maxLines: 1, style: AppTheme.stat(size: 20)),
          const SizedBox(height: 3),
          Tx(etiqueta, style: AppTheme.label(size: 8.5)),
        ]),
      );
    }

    return OctaCard(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      child: Row(children: [
        celda('${r.peleasTotales}', 'PELEAS'),
        celda('${r.logros}', 'LOGROS'),
        celda('${r.ligas.length}', 'LIGAS'),
        celda(fmtDinero(r.dineroFinal), 'SALDO'),
      ]),
    );
  }

  Widget _titulos(CareerSummary r) {
    return OctaCard(
      color: AppColors.gold.withValues(alpha: 0.1),
      border: AppColors.gold.withValues(alpha: 0.5),
      child: Row(children: [
        const Icon(Icons.emoji_events, color: AppColors.gold, size: 28),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(
                '${r.titulos} ${r.titulos == 1 ? "TÍTULO MUNDIAL" : "TÍTULOS MUNDIALES"}',
                style: AppTheme.display(size: 18, color: AppColors.gold)),
            const SizedBox(height: 2),
            Tx(
                r.defensas == 0
                    ? 'Sin defensas del cinturón'
                    : '${r.defensas} ${r.defensas == 1 ? "defensa" : "defensas"} del cinturón',
                style: AppTheme.body(size: 12.5, color: AppColors.silver)),
          ]),
        ),
      ]),
    );
  }

  Widget _mejorVictoria(CareerSummary r) {
    final v = r.mejorVictoria!;
    return _panel(
      'LA VICTORIA QUE TE DEFINIÓ',
      '${v.opponentName}, ${v.method} en el asalto ${v.round}'
          '${v.leagueName.isEmpty ? "" : "\n${v.leagueName}"}',
    );
  }

  Widget _ligas(CareerSummary r) {
    return _panel(
      'DONDE PELEASTE',
      r.ligas.isEmpty ? 'Ninguna liga registrada' : r.ligas.join(', '),
    );
  }

  Widget _panel(String titulo, String cuerpo) {
    return OctaCard(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Tx(titulo, style: AppTheme.label(size: 10)),
        const SizedBox(height: 6),
        Tx(cuerpo, style: AppTheme.body(size: 14, color: AppColors.text, height: 1.4)),
      ]),
    );
  }

  Widget _legado(CareerSummary r, Color acento) {
    return OctaCard(
      padding: const EdgeInsets.all(16),
      border: acento.withValues(alpha: 0.45),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Tx('LEGADO', textAlign: TextAlign.center, style: AppTheme.label(size: 10)),
        const SizedBox(height: 6),
        Tx(r.legacyRank, textAlign: TextAlign.center, style: AppTheme.display(size: 34, color: acento)),
        const SizedBox(height: 2),
        Tx('${r.legacyScore} puntos de legado',
            textAlign: TextAlign.center,
            style: AppTheme.body(size: 12.5, color: AppColors.muted)),
        const SizedBox(height: 10),
        Tx(r.veredicto,
            textAlign: TextAlign.center,
            style: AppTheme.body(size: 14.5, color: AppColors.text, height: 1.45)),
      ]),
    );
  }

  /// Las carreras anteriores. Retirarse deja poso: los cinturones y el legado
  /// de cada peleador sobreviven a la partida, aunque el guardado se borre.
  Widget _salonDeLaFama() {
    final int titulos =
        _anteriores.fold(0, (a, c) => a + c.titulos) + resumenTitulos;
    return OctaCard(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.auto_stories, color: AppColors.muted, size: 14),
          const SizedBox(width: 7),
          Expanded(child: Tx(t('pastCareers'), style: AppTheme.label(size: 10))),
          Tx('$titulos ${titulos == 1 ? "título" : "títulos"} en total',
              style: AppTheme.body(size: 11.5, color: AppColors.gold, weight: FontWeight.w500)),
        ]),
        const SizedBox(height: 9),
        ..._anteriores.take(5).map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(children: [
                Expanded(
                  child: Tx(
                      c.apodo.isEmpty
                          ? c.nombre
                          : '${c.nombre}  "${c.apodo}"',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(size: 12.5)),
                ),
                const SizedBox(width: 8),
                Tx(c.record, style: AppTheme.stat(size: 14)),
                if (c.titulos > 0) ...[
                  const SizedBox(width: 7),
                  const Icon(Icons.emoji_events, color: AppColors.gold, size: 13),
                  const SizedBox(width: 2),
                  Tx('${c.titulos}', style: AppTheme.stat(size: 13, color: AppColors.gold)),
                ],
                const SizedBox(width: 8),
                SizedBox(
                  width: 84,
                  child: Tx(c.legacyRank,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.display(size: 11, color: AppColors.muted)),
                ),
              ]),
            )),
        if (_anteriores.length > 5)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Tx('y ${_anteriores.length - 5} más',
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ),
      ]),
    );
  }

  int get resumenTitulos => widget.resumen.titulos;

  // La partida retirada se borra: si no, al volver al menú el botón de
  // continuar cargaría una carrera que ya no puede avanzar.
  Future<void> _cerrarCarrera(BuildContext context, Widget destino) async {
    await SaveGame.delete();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => destino),
      (route) => false,
    );
  }

  /// Lo que pasó la última vez que esperaste una llamada.
  String _llamada = '';

  /// Pasan uno o dos años y quizá llaman. Si llaman y vuelves, la carrera
  /// sigue donde estaba.
  Future<void> _esperarLlamada(BuildContext context) async {
    final Manager m = widget.manager!;
    final oferta = m.esperarLaVuelta();
    await SaveGame.save(m);
    if (!context.mounted) return;
    if (oferta == null) {
      setState(() => _llamada = 'Pasa el tiempo y nadie llama. Tienes ${m.currentFighter.age} años.');
      return;
    }
    final bool? volver = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Tx('LA LLAMADA', style: AppTheme.display(size: 22)),
        content: SizedBox(
          width: 320,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx(
              '${oferta.league.name} quiere que vuelvas: ${oferta.fights} peleas a ${fmtDinero(oferta.purse)} cada una. '
              'Tienes ${m.currentFighter.age} años y llevas tiempo sin pelear: el cuerpo no es el de antes.',
              style: AppTheme.body(size: 13.5),
            ),
            const SizedBox(height: 16),
            CtaButton(label: 'Volver', icon: Icons.sports_mma, onPressed: () => Navigator.of(ctx).pop(true)),
            const SizedBox(height: 8),
            GhostButton(label: 'Quedarme retirado', onPressed: () => Navigator.of(ctx).pop(false)),
          ]),
        ),
      ),
    );
    if (!context.mounted) return;
    if (volver != true) {
      setState(() => _llamada = 'Dices que no. ${oferta.league.name} lo entiende.');
      return;
    }
    m.volverDeLaRetirada(oferta);
    await CareerLegacy.quitarUltima(widget.resumen.nombre);
    await SaveGame.save(m);
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => HomeScreen(manager: m)),
      (route) => false,
    );
  }

  Widget _botones(BuildContext context) {
    // La vida después de la jaula (lib/despues.dart).
    final Manager? m = widget.manager;
    final String? noVuelves = m?.motivoParaNoVolver;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (m != null && m.isProfessional) ...[
        CtaButton(
          label: 'Ser entrenador',
          icon: Icons.sports,
          onPressed: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => ElegirPupiloScreen(manager: m))),
        ),
        const SizedBox(height: 6),
        Tx('Quédate en el gimnasio y lleva a una promesa: lo que mejor hacías es lo que mejor enseñarás.',
            style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        const SizedBox(height: 12),
        ...botonesDeSegundaVida(context, m),
        GhostButton(
          label: 'Esperar una llamada',
          icon: Icons.phone_in_talk,
          color: noVuelves == null ? AppColors.gold : null,
          onPressed: noVuelves == null ? () => _esperarLlamada(context) : null,
        ),
        const SizedBox(height: 6),
        Tx(_llamada.isNotEmpty ? _llamada : (noVuelves ?? 'Pasarán uno o dos años. Si tu nombre aún vende, llamarán.'),
            style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        const SizedBox(height: 12),
      ],
      CtaButton(
        label: t('newCareer'),
        icon: Icons.sports_mma,
        onPressed: () => _cerrarCarrera(context, const CharacterCreationScreen()),
      ),
      const SizedBox(height: 10),
      GhostButton(
        label: t('backToMenu'),
        onPressed: () => _cerrarCarrera(context, const MainMenuScreen()),
      ),
    ]);
  }
}
