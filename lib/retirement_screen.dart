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
import 'main.dart';
import 'save_game.dart';
import 'widgets/mma_fighter_card.dart';
import 'app_lang.dart';

class RetirementScreen extends StatefulWidget {
  final CareerSummary resumen;
  const RetirementScreen({super.key, required this.resumen});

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
        ? MmaColors.electricYellow
        : r.legacyScore >= 100
            ? MmaColors.cyberCyan
            : MmaColors.textSecondary;

    return Scaffold(
      backgroundColor: MmaColors.bgVoid,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 24, 18, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _cabecera(r, acento),
              const SizedBox(height: 18),
              _motivo(r),
              const SizedBox(height: 18),
              _recordGrande(r, acento),
              const SizedBox(height: 14),
              _rejilla(r),
              const SizedBox(height: 14),
              if (r.titulos > 0) ...[
                _titulos(r),
                const SizedBox(height: 14),
              ],
              if (r.mejorVictoria != null) ...[
                _mejorVictoria(r),
                const SizedBox(height: 14),
              ],
              _ligas(r),
              const SizedBox(height: 14),
              _legado(r, acento),
              if (_anteriores.isNotEmpty) ...[
                const SizedBox(height: 14),
                _salonDeLaFama(),
              ],
              const SizedBox(height: 26),
              _botones(context),
            ],
          ),
        ),
      ),
    );
  }

  // ── Bloques ───────────────────────────────────────────────────────────

  Widget _cabecera(CareerSummary r, Color acento) {
    return Column(children: [
      Text(t('careerEnd'),
          textAlign: TextAlign.center,
          style: TextStyle(
              color: acento,
              fontSize: 13,
              fontWeight: FontWeight.w900,
              letterSpacing: 4)),
      const SizedBox(height: 10),
      Text(r.nombre.toUpperCase(),
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: MmaColors.textPrimary,
              fontSize: 27,
              fontWeight: FontWeight.w900,
              height: 1.1)),
      if (r.apodo.isNotEmpty) ...[
        const SizedBox(height: 4),
        Text('"${r.apodo}"',
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: MmaColors.textSecondary,
                fontSize: 15,
                fontStyle: FontStyle.italic)),
      ],
      const SizedBox(height: 8),
      Text(
          '${r.edadRetiro} años  ·  ${r.anosCarrera} '
          '${r.anosCarrera == 1 ? "año" : "años"} de carrera',
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: MmaColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1)),
    ]);
  }

  Widget _motivo(CareerSummary r) {
    if (r.motivo.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MmaColors.bgSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: MmaColors.bloodRedDark, width: 1),
      ),
      child: Text(r.motivo,
          style: const TextStyle(
              color: MmaColors.textSecondary, fontSize: 13, height: 1.45)),
    );
  }

  Widget _recordGrande(CareerSummary r, Color acento) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: MmaColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: acento.withValues(alpha: 0.45), width: 1.5),
      ),
      child: Column(children: [
        Text(t('proRecord'),
            style: TextStyle(
                color: MmaColors.textMuted,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.5)),
        const SizedBox(height: 8),
        Text(r.record,
            style: TextStyle(
                color: acento,
                fontSize: 42,
                fontWeight: FontWeight.w900,
                height: 1)),
        const SizedBox(height: 8),
        Text('${r.kos} KO/TKO  ·  ${r.subs} sumisiones  ·  '
            '${r.tasaFinalizacion}% de finalización',
            style: const TextStyle(
                color: MmaColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w700)),
        if (r.amateur.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text('Amateur: ${r.amateur}',
              style: const TextStyle(
                  color: MmaColors.textMuted, fontSize: 11)),
        ],
      ]),
    );
  }

  Widget _rejilla(CareerSummary r) {
    final items = <List<String>>[
      ['PELEAS', '${r.peleasTotales}'],
      ['LOGROS', '${r.logros}'],
      ['LIGAS', '${r.ligas.length}'],
      ['SALDO', '\$${r.dineroFinal}'],
    ];
    return Row(
      children: items
          .map((it) => Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: MmaColors.bgSurface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: MmaColors.borderDark, width: 1),
                  ),
                  child: Column(children: [
                    Text(it[1],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: MmaColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w900)),
                    const SizedBox(height: 3),
                    Text(it[0],
                        style: const TextStyle(
                            color: MmaColors.textMuted,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1)),
                  ]),
                ),
              ))
          .toList(),
    );
  }

  Widget _titulos(CareerSummary r) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MmaColors.electricYellow.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border:
            Border.all(color: MmaColors.electricYellow.withValues(alpha: 0.5)),
      ),
      child: Row(children: [
        const Icon(Icons.emoji_events,
            color: MmaColors.electricYellow, size: 26),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
                '${r.titulos} ${r.titulos == 1 ? "TÍTULO MUNDIAL" : "TÍTULOS MUNDIALES"}',
                style: const TextStyle(
                    color: MmaColors.electricYellow,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1)),
            const SizedBox(height: 3),
            Text(
                r.defensas == 0
                    ? 'Sin defensas del cinturón'
                    : '${r.defensas} ${r.defensas == 1 ? "defensa" : "defensas"} del cinturón',
                style: const TextStyle(
                    color: MmaColors.textSecondary, fontSize: 12)),
          ]),
        ),
      ]),
    );
  }

  Widget _mejorVictoria(CareerSummary r) {
    final v = r.mejorVictoria!;
    return _panel(
      'LA VICTORIA QUE TE DEFINIÓ',
      '${v.opponentName} — ${v.method} (asalto ${v.round})'
          '${v.leagueName.isEmpty ? "" : "\n${v.leagueName}"}',
    );
  }

  Widget _ligas(CareerSummary r) {
    return _panel(
      'DONDE PELEASTE',
      r.ligas.isEmpty ? 'Ninguna liga registrada' : r.ligas.join('  ·  '),
    );
  }

  Widget _panel(String titulo, String cuerpo) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MmaColors.bgSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: MmaColors.borderDark, width: 1),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(titulo,
            style: const TextStyle(
                color: MmaColors.textMuted,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 2)),
        const SizedBox(height: 7),
        Text(cuerpo,
            style: const TextStyle(
                color: MmaColors.textPrimary, fontSize: 13, height: 1.4)),
      ]),
    );
  }

  Widget _legado(CareerSummary r, Color acento) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MmaColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: acento.withValues(alpha: 0.45), width: 1.5),
      ),
      child: Column(children: [
        const Text('LEGADO',
            style: TextStyle(
                color: MmaColors.textMuted,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 3)),
        const SizedBox(height: 8),
        Text(r.legacyRank,
            style: TextStyle(
                color: acento,
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: 2)),
        const SizedBox(height: 4),
        Text('${r.legacyScore} puntos de legado',
            style: const TextStyle(
                color: MmaColors.textSecondary, fontSize: 12)),
        const SizedBox(height: 12),
        Text(r.veredicto,
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: MmaColors.textPrimary,
                fontSize: 14,
                fontStyle: FontStyle.italic,
                height: 1.4)),
      ]),
    );
  }

  /// Las carreras anteriores. Retirarse deja poso: los cinturones y el legado
  /// de cada peleador sobreviven a la partida, aunque el guardado se borre.
  Widget _salonDeLaFama() {
    final int titulos =
        _anteriores.fold(0, (a, c) => a + c.titulos) + resumenTitulos;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MmaColors.bgSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: MmaColors.borderDark, width: 1),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.auto_stories,
              color: MmaColors.textMuted, size: 13),
          const SizedBox(width: 7),
          Text(t('pastCareers'),
              style: TextStyle(
                  color: MmaColors.textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2)),
          const Spacer(),
          Text('$titulos ${titulos == 1 ? "título" : "títulos"} en total',
              style: const TextStyle(
                  color: MmaColors.electricYellow,
                  fontSize: 10,
                  fontWeight: FontWeight.w900)),
        ]),
        const SizedBox(height: 9),
        ..._anteriores.take(5).map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(children: [
                Expanded(
                  child: Text(
                      c.apodo.isEmpty
                          ? c.nombre
                          : '${c.nombre}  "${c.apodo}"',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: MmaColors.textSecondary, fontSize: 12)),
                ),
                const SizedBox(width: 8),
                Text(c.record,
                    style: const TextStyle(
                        color: MmaColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w800)),
                if (c.titulos > 0) ...[
                  const SizedBox(width: 6),
                  Text('· ${c.titulos}🏆',
                      style: const TextStyle(
                          color: MmaColors.electricYellow, fontSize: 11)),
                ],
                const SizedBox(width: 8),
                SizedBox(
                  width: 84,
                  child: Text(c.legacyRank,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: MmaColors.textMuted,
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8)),
                ),
              ]),
            )),
        if (_anteriores.length > 5)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text('y ${_anteriores.length - 5} más',
                style: const TextStyle(
                    color: MmaColors.textMuted,
                    fontSize: 10,
                    fontStyle: FontStyle.italic)),
          ),
      ]),
    );
  }

  int get resumenTitulos => widget.resumen.titulos;

  Widget _botones(BuildContext context) {
    return Column(children: [
      SizedBox(
        height: 52,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: MmaColors.bloodRed,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: const BorderSide(color: MmaColors.bloodRedDark)),
          ),
          onPressed: () async {
            // La partida retirada se borra: si no, al volver al menú el botón
            // de continuar cargaría una carrera que ya no puede avanzar.
            await SaveGame.delete();
            if (!context.mounted) return;
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const CharacterCreationScreen()),
              (route) => false,
            );
          },
          child: Text(t('newCareer'),
              style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  letterSpacing: 1)),
        ),
      ),
      const SizedBox(height: 10),
      SizedBox(
        height: 46,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: MmaColors.textSecondary,
            side: const BorderSide(color: MmaColors.borderDark),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: const BorderSide(color: MmaColors.borderDark)),
          ),
          onPressed: () async {
            await SaveGame.delete();
            if (!context.mounted) return;
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const MainMenuScreen()),
              (route) => false,
            );
          },
          child: Text(t('backToMenu'),
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
        ),
      ),
    ]);
  }
}
