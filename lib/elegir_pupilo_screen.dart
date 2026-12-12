// Elegir pupilo: la puerta de la carrera de entrenador. Se llega al retirarte
// (desde el legado) o al acabar la etapa con un pupilo. Enseña quién eres como
// entrenador, a quién has entrenado, y las promesas que quieren venir contigo.
// También es donde se cuelga la pizarra.
import 'package:flutter/material.dart';

import 'app_prefs.dart';
import 'career_legacy.dart';
import 'entrenador.dart';
import 'fighter.dart';
import 'home_screen.dart';
import 'main.dart';
import 'despues_screen.dart';
import 'manager.dart';
import 'nacionalidad.dart';
import 'save_game.dart';
import 'sfx_service.dart';
import 'theme/app_theme.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';

class ElegirPupiloScreen extends StatefulWidget {
  final Manager manager;
  const ElegirPupiloScreen({super.key, required this.manager});

  @override
  State<ElegirPupiloScreen> createState() => _ElegirPupiloScreenState();
}

class _ElegirPupiloScreenState extends State<ElegirPupiloScreen> {
  late final List<Fighter> _candidatos = widget.manager.candidatosAPupiloAhora();

  Manager get m => widget.manager;

  /// Quién serías como entrenador, antes de serlo: lo que saldría de ti.
  CarreraDeEntrenador get _tu => m.entrenador ?? CarreraDeEntrenador.desde(m.currentFighter, m.year);

  Future<void> _elegir(Fighter p) async {
    final bool? si = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Tx(p.name.toUpperCase(), style: AppTheme.display(size: 20)),
        content: SizedBox(
          width: 320,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx(
              '${p.age} años, ${p.wins}-${p.losses}-${p.draws}, ${nombrePeso(p.weightClass).toLowerCase()}. '
              'Desde hoy le llevas tú: sus entrenamientos, sus contratos y su esquina.\n\n'
              '${m.techoDe(p).exacto ? 'Su techo es ${m.techoDe(p).texto}.' : 'Su techo, a ojo: entre ${m.techoDe(p).min} y ${m.techoDe(p).max}. Trabajando con él lo irás afinando.'}',
              style: AppTheme.body(size: 13.5),
            ),
            const SizedBox(height: 16),
            CtaButton(label: 'Entrenarle', icon: Icons.sports_mma, onPressed: () => Navigator.of(ctx).pop(true)),
            const SizedBox(height: 8),
            GhostButton(label: 'Mirar otros', onPressed: () => Navigator.of(ctx).pop(false)),
          ]),
        ),
      ),
    );
    if (si != true || !mounted) return;
    m.empezarComoEntrenador(p);
    await SaveGame.save(m);
    // La primera vez que alguien se hace entrenador se abre el modo libre.
    final bool nuevo = await AppPrefs.desbloquearModoEntrenador();
    if (nuevo && mounted) await _logroModoEntrenador();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
        context, MaterialPageRoute(builder: (_) => HomeScreen(manager: m)), (route) => false);
  }

  /// El aviso del logro: el modo entrenador queda abierto para siempre.
  Future<void> _logroModoEntrenador() {
    sfx(Sfx.success);
    Haptics.hito();
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: OctaCard(
          key: const Key('logroModoEntrenador'),
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          border: AppColors.gold,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              const Icon(Icons.emoji_events, color: AppColors.gold, size: 34),
              const SizedBox(width: 12),
              Expanded(
                child: Tx('LOGRO CONSEGUIDO', style: AppTheme.label(size: 11, color: AppColors.gold)),
              ),
            ]),
            const SizedBox(height: 12),
            Tx('NUEVO MODO: ENTRENADOR', style: AppTheme.display(size: 24)),
            const SizedBox(height: 8),
            Tx(
              'Desde ahora, en Nueva partida puedes empezar directamente una carrera de entrenador: eliges '
              'quién fuiste, qué enseñas mejor y a tu primer pupilo.',
              style: AppTheme.body(size: 13.5, color: AppColors.text, height: 1.4),
            ),
            const SizedBox(height: 18),
            CtaButton(label: 'Entendido', onPressed: () => Navigator.of(ctx).pop()),
          ]),
        ),
      ),
    );
  }

  /// Cuelgas la pizarra: la carrera de entrenador entra en el salón de la fama.
  Future<void> _colgarLaPizarra() async {
    final CarreraDeEntrenador? e = m.entrenador;
    if (e != null) {
      await CareerLegacy.registrar(CareerSummary.deEntrenador(e));
    }
    // Con la mesa, la promotora o la agencia en marcha, la partida sigue
    // fuera del gimnasio.
    if (e != null && (m.segundaVida?.algoEnMarcha ?? false)) {
      e.retirado = true;
      await SaveGame.save(m);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
          context, MaterialPageRoute(builder: (_) => DespuesScreen(manager: m)), (route) => false);
      return;
    }
    await SaveGame.delete();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
        context, MaterialPageRoute(builder: (_) => const MainMenuScreen()), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final CarreraDeEntrenador e = _tu;
    final bool yaEntrena = m.entrenador != null;
    // Recién creado en el modo libre: aún no ha entrenado a nadie.
    final bool fresco = yaEntrena && e.historial.isEmpty && e.pupilo.isEmpty;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        automaticallyImplyLeading: false,
        title: Tx(fresco ? 'TU PRIMER PUPILO' : (yaEntrena ? 'NUEVO PUPILO' : 'SER ENTRENADOR'),
            style: AppTheme.display(size: 18)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
          children: [
            OctaCard(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Tx(e.nombre.toUpperCase(), style: AppTheme.display(size: 20)),
                const SizedBox(height: 2),
                Tx('Especialidad: ${e.especialidad.toLowerCase()}  ·  ${e.edad} años',
                    style: AppTheme.body(size: 12, color: AppColors.muted)),
                const SizedBox(height: 8),
                if (fresco && e.recordComoPeleador != '0-0-0')
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Tx(
                        'Como peleador: ${e.recordComoPeleador}'
                        '${e.titulosComoPeleador > 0 ? ', ${e.titulosComoPeleador} cinturones' : ''}',
                        style: AppTheme.body(size: 12, color: AppColors.silver)),
                  ),
                Tx(
                  fresco
                      ? 'Elige a quién vas a llevar. Entrenará más deprisa en tu especialidad, irás en su '
                          'esquina y su carrera hará la tuya. Los pupilos se fían más de quien tiene nombre.'
                      : yaEntrena
                      ? 'Como entrenador: ${e.victorias}-${e.derrotas} en peleas dirigidas, ${e.campeones.length} '
                          'campeón${e.campeones.length == 1 ? '' : 'es'}, ${e.historial.length} '
                          'pupilo${e.historial.length == 1 ? '' : 's'}${e.premios.isEmpty ? '' : ', ${e.premios.length} '
                              'premio${e.premios.length == 1 ? '' : 's'} de entrenador del año'}.'
                      : 'Lo que mejor hacías es lo que mejor enseñarás. Tu pupilo entrenará más deprisa en tu '
                          'especialidad, irás en su esquina y, si le va bien, crecerá tu nombre como entrenador.',
                  style: AppTheme.body(size: 12.5, color: AppColors.text),
                ),
              ]),
            ),
            if (e.historial.isNotEmpty) ...[
              AppTheme.sectionHeader('Tus pupilos'),
              OctaCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Column(children: [
                  for (final h in e.historial.reversed)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(children: [
                        Expanded(
                          child: Tx(h.nombre,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
                        ),
                        Tx('${h.victorias}-${h.derrotas}${h.titulos > 0 ? '  ·  ${h.titulos} título' : ''}  ·  '
                            '${h.desde}-${h.hasta}',
                            style: AppTheme.body(size: 11.5, color: h.titulos > 0 ? AppColors.gold : AppColors.muted)),
                      ]),
                    ),
                ]),
              ),
            ],
            if (e.retirado) ...[
              const SizedBox(height: 12),
              Tx('A los ${e.edad} años ya no entrenas a nadie: toca colgar la pizarra.',
                  style: AppTheme.body(size: 13, color: AppColors.warning)),
            ] else ...[
            AppTheme.sectionHeader('Quieren entrenar contigo'),
            if (_candidatos.isEmpty)
              const OctaCard(child: EmptyNote(icono: Icons.person_search, texto: 'Ahora mismo no hay promesas libres.'))
            else
              for (final p in _candidatos) _filaCandidato(p),
            ],
            const SizedBox(height: 16),
            if (fresco)
              GhostButton(
                label: 'Volver al menú',
                onPressed: () => Navigator.pushAndRemoveUntil(
                    context, MaterialPageRoute(builder: (_) => const MainMenuScreen()), (route) => false),
              )
            else if (yaEntrena) ...[
              // La vida fuera del gimnasio (lib/despues.dart): la mesa, tu
              // promotora y tu agencia, sin dejar de entrenar.
              if (m.segundaVida == null)
                ...botonesDeSegundaVida(context, m)
              else ...[
                GhostButton(
                  label: 'Fuera del gimnasio',
                  icon: Icons.business_center,
                  onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => DespuesScreen(manager: m)), (route) => false),
                ),
                const SizedBox(height: 12),
              ],
              GhostButton(label: 'Colgar la pizarra', icon: Icons.flag, onPressed: _colgarLaPizarra),
            ]
            else
              GhostButton(label: 'Volver', onPressed: () => Navigator.of(context).pop()),
          ],
        ),
      ),
    );
  }

  Widget _filaCandidato(Fighter p) {
    return OctaCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      onTap: () => _elegir(p),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(p.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w700)),
            if (m.esTuHijo(p.name))
              Tx('TU HIJO · LLEVA TU APELLIDO', style: AppTheme.label(size: 9, color: AppColors.gold))
            else if (p.name == m.ahijado)
              Tx('TU AHIJADO · YA SE FÍA DE TI', style: AppTheme.label(size: 9, color: AppColors.gold)),
            Tx('${codigoDePais(m.paisDe(p))}  ·  ${p.age} años  ·  ${nombrePeso(p.weightClass)}  ·  '
                '${p.wins}-${p.losses}-${p.draws}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ]),
        ),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Tx('${p.mediaGeneral}', style: AppTheme.stat(size: 16, color: AppColors.chalk)),
          Tx('techo ${m.techoDe(p).texto}', style: AppTheme.label(size: 9, color: AppColors.gold)),
        ]),
      ]),
    );
  }
}
