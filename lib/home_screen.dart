import 'dart:math';
import 'package:flutter/material.dart';
import 'manager.dart';
import 'fighter.dart';
import 'gym.dart';
import 'league.dart';
import 'agent.dart';
import 'shop.dart';
import 'main.dart';
import 'fight_engine.dart';
import 'judges.dart';
import 'fighter_database.dart';
import 'peso.dart';
import 'save_game.dart';
import 'widgets/mma_fighter_card.dart';
import 'retirement_screen.dart';
import 'name_overrides.dart';
import 'premios.dart';
import 'rueda_prensa.dart';
import 'app_lang.dart';
import 'phone/phone_hub_screen.dart';
import 'sfx_service.dart';
import 'theme/app_theme.dart';
import 'theme/promo_skin.dart';
import 'widgets/anim.dart';
import 'widgets/aviso_movil.dart';
import 'widgets/confetti_overlay.dart';
import 'widgets/gala_screen.dart';
import 'widgets/glow_bar.dart';
import 'widgets/grafica_evolucion.dart';
import 'widgets/grafica_peso.dart';
import 'widgets/kit.dart';
import 'widgets/minijuegos.dart';
import 'widgets/rueda_prensa_screen.dart';
import 'widgets/tarjeta_oficial.dart';

part 'home/marco.dart';
part 'home/tab_inicio.dart';
part 'home/tab_peleador.dart';
part 'home/tab_gym.dart';
part 'home/tab_ranking.dart';
part 'home/tarjetas.dart';
part 'home/resultado.dart';
part 'home/movil.dart';
IconData facilityIconData(String iconName) {
  switch (iconName) {
    case 'sports_mma':        return Icons.sports_mma;
    case 'crop_square':       return Icons.crop_square;
    case 'fitness_center':    return Icons.fitness_center;
    case 'self_improvement':  return Icons.self_improvement;
    case 'hexagon':           return Icons.hexagon;
    case 'accessibility_new': return Icons.accessibility_new;
    case 'directions_run':    return Icons.directions_run;
    case 'sports_gymnastics': return Icons.sports_gymnastics;
    case 'stadium':           return Icons.stadium;
    case 'ac_unit':           return Icons.ac_unit;
    case 'local_hospital':    return Icons.local_hospital;
    case 'severe_cold':       return Icons.severe_cold;
    case 'hot_tub':           return Icons.hot_tub;
    case 'videocam':          return Icons.videocam;
    case 'science':           return Icons.science;
    case 'landscape':         return Icons.landscape;
    default:                  return Icons.build;
  }
}

class HomeScreen extends StatefulWidget {
  final Manager manager;
  final bool showInterstitialOnStart;

  const HomeScreen({
    super.key,
    required this.manager,
    this.showInterstitialOnStart = false,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {

  int _selectedIndex = 0;

  /// Con la pantalla de pelea abierta el peleador lleva los bonus de estilo
  /// puestos: ahí no se guarda.
  bool _enPelea = false;

  /// Cada cambio de estado se avisa aquí: las apps del móvil viven en otra ruta
  /// y necesitan repintarse con las mismas acciones que la pantalla principal.
  final ValueNotifier<int> _revision = ValueNotifier(0);

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _revision.value++;
  }

  /// `setState` para las extensiones de `home/`.
  void _recarga(VoidCallback fn) => setState(fn);

  /// La interfaz viste los colores de la promotora del jugador.
  void _actualizarPiel() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) PromoSkin.setLeague(widget.manager.ligaDelJugador?.acronym);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _revision.dispose();
    super.dispose();
  }

  /// Al salir de la app se guarda todo, también el mundo, que normalmente se
  /// escribe solo de vez en cuando.
  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (_enPelea) return;
    if (estado == AppLifecycleState.paused || estado == AppLifecycleState.detached) {
      widget.manager.pedirGuardadoDelMundo();
      _autoSave();
    }
  }

  /// La última noticia vista en la app Prensa, para el globo de pendientes.
  String? _ultimaNoticiaLeida;

  /// La última noticia que ya pudo bajar como aviso.
  late String? _ultimoAviso = widget.manager.socialNewsFeed.firstOrNull;

  // --- NUEVO SISTEMA DE ENTRENAMIENTO ---
  // Hasta 2 sub-habilidades seleccionadas para entrenar en la semana normal
  Set<String> get _selectedSubSkills => widget.manager.selectedTrainSkills;

  // Estado del training camp semana a semana
  String _campAction = 'train'; // 'train' | 'sparring' | 'rest'
  Set<String> get _campTrainSubSkills => widget.manager.campTrainSkills;
  SparringPartner? _campSparringPartner;

  // Modificadores de estilo aplicados temporalmente durante el combate
  final Map<String, int> _savedStyleStats = {};

  void _applyStyleBoosts(Fighter f) {
    _savedStyleStats.clear();
    f.fightingStyle.fightModifiers.forEach((key, delta) {
      switch (key) {
        case 'striking':        _savedStyleStats['striking'] = f.striking;               f.striking        = (f.striking + delta).clamp(1, 99); break;
        case 'grappling':       _savedStyleStats['grappling'] = f.grappling;             f.grappling       = (f.grappling + delta).clamp(1, 99); break;
        case 'submissions':     _savedStyleStats['submissions'] = f.submissions;         f.submissions     = (f.submissions + delta).clamp(1, 99); break;
        case 'takedownDefense': _savedStyleStats['takedownDefense'] = f.takedownDefense; f.takedownDefense = (f.takedownDefense + delta).clamp(1, 99); break;
        case 'power':           _savedStyleStats['power'] = f.power;                     f.power           = (f.power + delta).clamp(1, 99); break;
        case 'cardio':          _savedStyleStats['cardio'] = f.cardio;                   f.cardio          = (f.cardio + delta).clamp(1, 99); break;
        case 'chin':            _savedStyleStats['chin'] = f.chin;                       f.chin            = (f.chin + delta).clamp(1, 99); break;
        case 'fightIq':         _savedStyleStats['fightIq'] = f.fightIq;                 f.fightIq         = (f.fightIq + delta).clamp(1, 99); break;
      }
    });
  }

  void _revertStyleBoosts(Fighter f) {
    _savedStyleStats.forEach((key, val) {
      switch (key) {
        case 'striking':        f.striking        = val; break;
        case 'grappling':       f.grappling       = val; break;
        case 'submissions':     f.submissions     = val; break;
        case 'takedownDefense': f.takedownDefense = val; break;
        case 'power':           f.power           = val; break;
        case 'cardio':          f.cardio          = val; break;
        case 'chin':            f.chin            = val; break;
        case 'fightIq':         f.fightIq         = val; break;
      }
    });
    _savedStyleStats.clear();
  }

  bool _showMoneyAdCard = false;
  String _moneyAdMsg = '';

  // Ranking tab: liga seleccionada
  League? _selectedRankLeague;

  // Social tab: menciones descartadas en esta sesión (no borran el feed, solo ocultan el panel)
  final Set<SocialPost> _dismissedMentions = {}; // índice de mención activa en el panel

  @override
  void initState() {
    super.initState();

    // Red de seguridad para partidas guardadas sin gimnasio: las nuevas ya lo
    // reciben en el constructor de Manager. Antes esto asignaba
    // availableGyms.last = XTREME COUTURE ($7.000/mes, minReputation 90), que
    // arruinaba al jugador en dos meses sin que hubiera hecho nada.
    // Si tienes gimnasio propio, currentGym es null a propósito (save_game lo
    // anula al cargar). No asignar aquí uno de alquiler: advanceWeek() cobra
    // currentGym Y playerGym, así que pagarías las dos cuotas.
    if (widget.manager.currentGym == null && widget.manager.playerGym == null) {
      widget.manager.currentGym = starterGym;
    }

    // Garantizar que campTrainSkills tiene al menos una selección por defecto
    if (widget.manager.campTrainSkills.isEmpty) {
      widget.manager.campTrainSkills.add(kJab);
    }

    // Renombrados del jugador: se aplican a la base recién generada, antes de
    // que el Manager la reparta por ligas. A partir de aquí el resto del
    // juego lee los nombres como siempre y no sabe que esto existe.
    if (widget.manager.tieneMundo) {
      // Partida cargada: el mundo ya viene con sus años vividos. Lo que la
      // partida recuerda por nombre se renombra con él. Primero los nombres
      // reales, por si la partida es de antes de volver a ellos.
      widget.manager.ponerNombresReales();
      // Una partida de cuando el mínimo por división era 18 se amplía.
      widget.manager.rellenarPlantillas();
      widget.manager.renombrarPeleadores(
          NameOverrides.aplicarAPeleadores(widget.manager.mundo));
    } else {
      final List<Fighter> base = generateDatabase();
      NameOverrides.aplicarAPeleadores(base);
      widget.manager.initGlobalFighters(base);
      widget.manager.rellenarPlantillas();
      widget.manager.ponerMundoAlDia();
    }

    // Inicializar sub-habilidades del peleador del jugador
    widget.manager.currentFighter.initSubSkills();
    _actualizarPiel();

    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _revisarPeleaInterrumpida());

    // Guardar nada mas arrancar la carrera. Sin esto, un jugador que crea el
    // peleador y cierra la app antes de su primera accion pierde la partida
    // entera: el autoguardado solo corria al entrenar, pelear o retirarse.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _autoSave();
    });

    if (widget.showInterstitialOnStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) AdService.showInterstitialIfNeeded(context);
      });
    }

    // Si la partida se carga con un evento u oferta pendiente, sacarlo como
    // popup nada más entrar en vez de dejarlo escondido en el scroll.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showNotifPopups();
    });
  }

  /// Guarda automáticamente el estado del juego.
  Future<void> _autoSave() async {
    await SaveGame.save(widget.manager);
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    sfx(Sfx.select);
    Haptics.seleccion();
  }

  void _marcarMencionesVistas() {
    final f = widget.manager.currentFighter;
    _dismissedMentions.addAll(widget.manager.socialFeed
        .where((p) => !p.isPlayer && p.content.contains(f.name)));
  }

  // ==========================================================================
  // --- LESIÓN CANCELA PELEA AUTOMÁTICAMENTE ---
  // ==========================================================================
  void _checkInjuryCancelsFight() {
    final m = widget.manager;
    if (m.scheduledFight != null && m.injuredWeeks > 0) {
      int weeksLeft = m.weeksUntilFight();
      if (m.injuredWeeks >= weeksLeft && weeksLeft > 0) {
        m.scheduledFight = null;
        if (mounted) {        }
      }
    }
  }

  // ==========================================================================
  // --- SISTEMA DE PESAJE ANTES DEL COMBATE ---
  // ==========================================================================
  void _showWeighInDialog() {
    final m = widget.manager;
    final bool enElPeso = m.pesoNatural <= m.limiteDeLaPelea + m.toleranciaDeLaPelea;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        void elegir(int metodo) {
          Navigator.of(ctx).pop();
          _executeWeighIn(metodo);
        }

        return AlertDialog(
          scrollable: true,
          title: Text(t('officialScale').toUpperCase(), style: AppTheme.display(size: 22)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(_textoDelCorte(), style: AppTheme.body(size: 13, height: 1.45)),
              const SizedBox(height: 14),
              // Las cifras de cada método salen del corte real: lo que pesas,
              // lo que pesa tu rival y lo que te costaría.
              if (enElPeso)
                _opcionPesaje(Icons.monitor_weight, 'Subir a la báscula', 'Ya estás en el peso.',
                    AppColors.success, () => elegir(0))
              else ...[
                _opcionPesaje(Icons.water_drop, 'Carga de agua', _textoDeOpcion(0), AppColors.chalk, () => elegir(0)),
                _opcionPesaje(Icons.hot_tub, 'Sauna y baños', _textoDeOpcion(1), AppColors.warning, () => elegir(1)),
                _opcionPesaje(Icons.money_off, 'No cortar', _textoDeOpcion(2), AppColors.danger, () => elegir(2)),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _opcionPesaje(IconData icono, String titulo, String detalle, Color color, VoidCallback alElegir) {
    return OctaCard(
      color: AppColors.cardHigh,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      onTap: alElegir,
      child: Row(children: [
        Icon(icono, color: color, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(titulo.toUpperCase(), style: AppTheme.display(size: 14, color: color)),
            const SizedBox(height: 2),
            Text(detalle, style: AppTheme.body(size: 12, color: AppColors.silver)),
          ]),
        ),
      ]),
    );
  }

  /// Lo que cuesta cada método, con las cifras de este pesaje.
  String _textoDeOpcion(int metodo) {
    final m = widget.manager;
    final PlanDePesaje plan = m.planDeCorte(metodo);
    final String rival = m.scheduledFight?.opponent.name.split(' ').last ?? 'él';
    final String jaula = 'En la jaula: tú ${kg(plan.jaula)}; $rival, ${kg(plan.rivalJaula)}.';
    if (metodo == 2) {
      return 'Te pesas con ${kg(m.pesoNatural)}, ${kg(m.pesoNatural - plan.limite)} por encima. Multa del 30% '
          'de tu bolsa para él${plan.titulo ? (m.currentFighter.rank == 0 ? ', pierdes el cinturón en la báscula' : ', no puedes ganar el cinturón') : ''}, '
          'y puede negarse a pelear. $jaula';
    }
    final String como = metodo == 0
        ? 'Una semana bebiendo mucho y quitando la sal; el último día, casi nada. '
        : 'A lo bruto, sudando el último día: sacas más, pero te rehidratas peor. ';
    final String coste = plan.cardio + plan.barbilla == 0
        ? 'Llegas entero. '
        : '−${plan.cardio} cardio y −${plan.barbilla} barbilla. ';
    final String hospital = plan.hospital > 0 ? ' Riesgo de hospital: ${plan.hospital}%.' : '';
    return '${como}Das el peso el ${plan.prob}% de las veces. $coste$jaula$hospital';
  }

  /// Lo que pesas, el límite y el agua que te toca sacar.
  String _textoDelCorte() {
    final m = widget.manager;
    final PlanDePesaje plan = m.planDeCorte(0);
    final bool pactado = (m.scheduledFight?.kilosPactados ?? 0) > 0;
    final String limite = (pactado
            ? 'La pelea es a peso pactado: ${kg(plan.limite)}'
            : 'El límite de ${nombrePeso(m.pesoDeLaPelea).toLowerCase()} es ${kg(plan.limite)}') +
        (plan.titulo ? ', sin margen: es por el título.' : ', con medio kilo de margen.');
    final String base = 'Semana de pelea. Pesas ${kg(m.pesoNatural)}. $limite';
    if (m.pesoNatural <= plan.limite + plan.tolerancia) return '$base Ya estás en el peso.';
    final String riesgo = switch (plan.grado) {
      Corte.ninguno || Corte.normal => 'Lo normal en el MMA.',
      Corte.duro => 'Duro: lo notarás en la pelea y puedes quedarte corto.',
      Corte.peligroso => 'Peligroso: hay quien acaba en el hospital.',
      Corte.imposible => 'Casi imposible: lo más probable es fallar o acabar en el hospital.',
    };
    return '$base Te toca sacar ${kg(plan.aSacar)} de agua estos días, un ${pct1(plan.pct)}. $riesgo';
  }

  void _executeWeighIn(int metodo) {
    String resultado = '';
    setState(() => resultado = widget.manager.attemptWeightCut(metodo));
    _mostrarPesaje(resultado);
  }

  /// El resultado del pesaje y, si queda algo por decidir, la decisión: volver
  /// a la sauna o aceptar la multa, y pelear o no contra un rival que no ha
  /// dado el peso.
  void _mostrarPesaje(String texto) {
    final m = widget.manager;
    final Pesaje? p = m.pesaje;
    final DecisionDePeso pendiente = p?.pendiente ?? DecisionDePeso.ninguna;
    void decidir(BuildContext ctx, String Function() accion) {
      Navigator.of(ctx).pop();
      String siguiente = '';
      _recarga(() => siguiente = accion());
      _mostrarPesaje(siguiente);
    }

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text('Pesaje oficial'.toUpperCase(), style: AppTheme.display(size: 20)),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (p != null) ...[
            Text(kg(p.bascula), style: AppTheme.stat(size: 38, color: p.diste ? AppColors.success : AppColors.danger)),
            Text('En la báscula. Límite: ${kg(p.limite)}', style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            const SizedBox(height: 12),
          ],
          Text(texto, style: AppTheme.body(size: 13.5, height: 1.45)),
        ]),
        actions: switch (pendiente) {
          DecisionDePeso.reintentar => [
              TextButton(onPressed: () => decidir(ctx, m.aceptarMulta), child: const Text('Aceptar la multa')),
              TextButton(onPressed: () => decidir(ctx, m.reintentarPeso), child: const Text('Volver a la sauna')),
            ],
          DecisionDePeso.rivalFuera => [
              TextButton(onPressed: () => decidir(ctx, () => m.decidirRivalFuera(false)), child: const Text('No pelear')),
              TextButton(onPressed: () => decidir(ctx, () => m.decidirRivalFuera(true)), child: const Text('Pelear igualmente')),
            ],
          _ => [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Entendido'))],
        },
      ),
    );
  }

  // ==========================================================================
  // --- LANZAMIENTO DEL COMBATE Y RESULTADOS ---
  // ==========================================================================
  bool _esPorTitulo(Fighter rival) =>
      widget.manager.isProfessional &&
      widget.manager.scheduledFight?.isKotsFight != true &&
      widget.manager.esPeleaPorTitulo(rival);

  void _launchFight() {
    final m = widget.manager;
    if (m.scheduledFight == null) return;

    final Fighter player = m.currentFighter;
    final Fighter opponent = m.scheduledFight!.opponent;
    final int asaltos = m.asaltosDe(opponent);
    final String cartel = m.scheduledFight!.isKotsFight
        ? t('kotsTournament')
        : !m.isProfessional
            ? 'Pelea amateur'
            : _esPorTitulo(opponent)
                ? 'Pelea por el título, a $asaltos asaltos'
                : asaltos == 5
                    ? 'Combate estelar, a 5 asaltos'
                    : (m.currentLeague?.name ?? 'Esta noche');

    _applyStyleBoosts(player); // Activa bonus de estilo durante el combate
    _enPelea = true;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FightScreen(
          playerFighter: player,
          opponentFighter: opponent,
          cornerman: m.currentCorner,
          referee: m.assignedReferee,
          cartel: cartel,
          asaltos: asaltos,
          pesos: m.pesaje == null ? null : (tu: m.pesaje!.jaula, rival: m.pesaje!.rivalJaula),
          alSonarCampana: () => SaveGame.marcarPelea(true),
          alTerminar: (e) => SaveGame.guardarDesenlace(e.desenlace(player)),
        ),
      ),
    ).then((resultEngine) async {
      _revertStyleBoosts(player); // Revierte los bonus de estilo después del combate
      _enPelea = false;
      if (!mounted) return;
      if (resultEngine is FightEngine && resultEngine.isFinished) {
        await _asentarPelea(resultEngine, player, opponent);
      }
    });
  }

  /// La app se cerró con una pelea en marcha. El combate no se repite: se
  /// disputa sin el jugador, con la misma IA que usa el rival.
  Future<void> _revisarPeleaInterrumpida() async {
    if (!await SaveGame.hayPeleaInterrumpida() || !mounted) return;
    final m = widget.manager;
    final ScheduledFight? pelea = m.scheduledFight;
    if (pelea == null) {
      await SaveGame.marcarPelea(false);
      return;
    }

    final Fighter yo = m.currentFighter;
    final Fighter rival = pelea.opponent;

    // Si llegó a terminar, cuenta como acabó: no se vuelve a disputar.
    final desenlace = await SaveGame.desenlaceGuardado();
    if (!mounted) return;
    if (desenlace != null) {
      await _asentarPelea(FightEngine()..aplicarDesenlace(desenlace, yo, rival), yo, rival);
      return;
    }

    _applyStyleBoosts(yo);
    yo.resetFightStatus();
    rival.resetFightStatus();
    final engine = FightEngine()..maxRounds = m.asaltosDe(rival);
    while (!engine.isFinished) {
      engine.playNextMinute(
        yo, engine.decidirTactica(yo, rival, esLadoA: true),
        rival, engine.decidirTactica(rival, yo, esLadoA: false),
        cornerA: m.currentCorner,
        referee: m.assignedReferee,
      );
    }
    _revertStyleBoosts(yo);

    await _asentarPelea(
      engine,
      yo,
      rival,
      nota: 'Cerraste la app con la pelea en marcha: el combate se decidió sin ti.',
    );
  }

  /// Anota en la carrera una pelea terminada y enseña el resultado.
  Future<void> _asentarPelea(FightEngine resultEngine, Fighter player, Fighter opponent, {String? nota}) async {
      final m = widget.manager;
      final bool isKots = m.scheduledFight!.isKotsFight;
      final bool isAmateur = !m.isProfessional;
      // Hay que mirarlo aquí: al resolver la pelea los rangos ya se han movido.
      final bool porTitulo = _esPorTitulo(opponent);
      final bool eraCampeon = porTitulo && player.rank == 0;

      final List<String> avisos = [];
      final int dineroAntes = m.money;
      final int rangoAntes = player.rank;
      final int rangoRival = opponent.rank;
      final bool eraRival = m.rivals.contains(opponent.name);
      final String bono = isKots || isAmateur ? '' : resultEngine.bonoDeLaNoche(player);
      int dineroBono = 0;

      setState(() {
        int originalContractSize = m.contractSize;
        int basePurse = m.scheduledFight!.basePurse;

        int agentFee = (basePurse * m.currentAgent.feePercentage) ~/ 100;
        int weightPenalty = (basePurse * m.activePursePenalty) ~/ 100;
        int finalPurse = basePurse - agentFee - weightPenalty;

        final bool playerWonResult = resultEngine.wonBy(player);
        final bool isDrawResult = resultEngine.isDraw;
        String recordResult = resultEngine.winMethod == 'NC'
            ? 'NC'
            : (isDrawResult ? 'D' : (playerWonResult ? 'W' : 'L'));

        if (isKots) {
          // ── PELEA KOTS: sin impacto en récord oficial — solo mejoras físicas ──
          // OJO: resolveKotsFight() programa la GRAN FINAL si ganas la
          // semifinal. Antes se hacía `scheduledFight = null` justo después,
          // lo que borraba esa final recién creada y el torneo se quedaba
          // colgado para siempre en la semifinal. Solo se limpia si el
          // torneo ha terminado de verdad.
          m.resolveKotsFight(playerWonResult, resultEngine.winMethod);
          if (!m.isInKots) {
            m.scheduledFight = null;
          }
          m.checkAchievements();
          m.advanceWeek();
        } else if (isAmateur) {
          // ── PELEA AMATEUR: NO toca wins/losses del récord profesional ──
          m.resolveAmateurFight(
            playerWonResult,
            FightRecord(
              opponentName: opponent.name,
              result: recordResult,
              method: resultEngine.winMethod,
              round: resultEngine.asaltoFinal,
              leagueName: m.currentLeague?.name ?? 'Amateur',
              detalle: resultEngine.resumenOficial,
            ),
          );
          m.scheduledFight = null;
          m.advanceWeek();
        } else {
          // ── PELEA PROFESIONAL ──
          // Toda la lógica (dinero, récord, ranking, moral, historial,
          // prensa, contrato) vive en `Manager.resolveProfessionalFight`.
          // Estaba aquí dentro, y eso dejaba lo más importante del juego sin
          // un solo test y hacía imposible simular una carrera sin pintar
          // pantalla. Aquí ya solo quedan los avisos, que sí son de UI.
          final ajuste = m.resolveProfessionalFight(
            opponent: opponent,
            playerWon: playerWonResult,
            isDraw: isDrawResult,
            winMethod: resultEngine.winMethod,
            round: resultEngine.asaltoFinal,
            finalPurse: finalPurse,
            originalContractSize: originalContractSize,
            detalle: resultEngine.resumenOficial,
            decisionPolemica: resultEngine.decisionPolemica,
            bono: bono,
          );
          dineroBono = ajuste.dineroBono;

          if (ajuste.perkUnlocked) avisos.add(t('perkUnlocked'));
          final aviso = ajuste.breakthroughNotice;
          if (aviso != null) avisos.add(aviso);
        }
      });
      await _autoSave();
      await SaveGame.marcarPelea(false);
      if (!mounted) return;

      final bool esCampeon = player.rank == 0;
      final _Cinturon cinturon = !porTitulo
          ? _Cinturon.nada
          : (eraCampeon
              ? (esCampeon ? _Cinturon.retenido : _Cinturon.perdido)
              : (esCampeon ? _Cinturon.ganado : _Cinturon.nada));

      // Si se leen las tarjetas, suena al leer el veredicto.
      if (resultEngine.wonBy(player) && !resultEngine.seLeenTarjetas) {
        sfx(Sfx.success);
        Haptics.exito();
      }
      await _mostrarResultado(
        resultEngine,
        player,
        opponent,
        cinturon: cinturon,
        cobrado: m.money - dineroAntes,
        rangoAntes: isKots || isAmateur ? null : rangoAntes,
        nota: nota,
        bono: bono,
        dineroBono: dineroBono,
        registro: isAmateur
            ? '${m.amateurHistory.where((r) => r.result == 'W').length}-'
                '${m.amateurHistory.where((r) => r.result == 'L').length}'
            : '${player.wins}-${player.losses}-${player.draws}',
      );
      if (!mounted) return;

      if (!isKots && !isAmateur) {
        final SituacionPrensa? situacion = situacionTrasPelea(
          polemica: resultEngine.decisionPolemica,
          gano: resultEngine.wonBy(player),
          empate: resultEngine.isDraw,
          ganoTitulo: cinturon == _Cinturon.ganado,
          perdioTitulo: cinturon == _Cinturon.perdido,
          esRival: eraRival,
          finalizo: isFinishMethod(resultEngine.winMethod),
          rangoRival: rangoRival,
        );
        if (situacion != null) await _ruedaDePrensa(situacion, opponent);
        if (!mounted) return;
      }

      for (final String aviso in avisos) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(aviso), duration: const Duration(seconds: 5)));
      }

      // AD: intersticial tras victoria (probabilidad la decide AdService)
      if (resultEngine.wonBy(player)) {
        await AdService.showInterstitialIfNeeded(context);
      }
      if (mounted) await _abrirGala();
  }

  Future<void> _ruedaDePrensa(SituacionPrensa situacion, Fighter rival) async {
    final m = widget.manager;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => RuedaPrensaScreen(
        pregunta: preguntaPara(situacion, Random()),
        nombreRival: rival.name,
        alResponder: (r) => m.responderPrensa(r, rival),
      ),
    ));
    if (!mounted) return;
    setState(() {});
    await _autoSave();
  }

  /// La gala salta en cuanto se cierra el año: los premios ya están anotados.
  Future<void> _abrirGala() async {
    final m = widget.manager;
    final GalaAnual? gala = m.galaPendiente;
    if (gala == null) return;
    m.galaPendiente = null;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => GalaScreen(gala: gala),
    ));
    if (!mounted) return;
    setState(() {});
    await _autoSave();
  }

  /// Si la última noticia va de ti, baja el aviso del móvil.
  void _avisarNoticia() {
    final m = widget.manager;
    if (m.socialNewsFeed.isEmpty) return;
    final String ultima = m.socialNewsFeed.first;
    if (ultima == _ultimoAviso) return;
    _ultimoAviso = ultima;
    if (!ultima.contains(m.currentFighter.name)) return;
    mostrarAvisoMovil(
      context,
      app: 'Prensa',
      icono: Icons.newspaper,
      color: AppColors.chalk,
      texto: ultima,
      alTocar: () => _abrirMovil(app: 'prensa'),
    );
  }

  // ==========================================================================
  // --- ACCIONES SEMANALES ---
  // ==========================================================================

  void _doSubSkillTraining() {
    if (_selectedSubSkills.isEmpty) { return; }
    // Si no se puede, se dice por qué: antes el botón no hacía nada.
    final String? motivo = widget.manager.motivoParaNoEntrenar(_selectedSubSkills.toList());
    if (motivo != null) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(motivo), duration: const Duration(seconds: 3)));
      return;
    }
    setState(() {
      widget.manager.trainSubSkills(_selectedSubSkills.toList());
      _checkInjuryCancelsFight();
    });
    _postActionChecks();
  }

  /// Una sesión jugada: el minijuego decide su calidad (de ×0,7 a ×1,3).
  /// Aviso del jugador: "minijuegos para entrenar igual que en Draft to Glory".
  Future<void> _jugarSesion({required bool camp}) async {
    final m = widget.manager;
    final List<String> skills = (camp ? _campTrainSubSkills : _selectedSubSkills).toList();
    if (skills.isEmpty) return;
    final String? motivo = camp ? null : m.motivoParaNoEntrenar(skills);
    if (motivo != null) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(motivo), duration: const Duration(seconds: 3)));
      return;
    }
    final double? precision = await jugarSesion(context, minijuegoPara(skills),
        entrenando: skills.map((k) => kSubSkillNames[k] ?? k).join(' + '));
    if (precision == null || !mounted) return;
    final double calidad = calidadDeSesion(precision);
    setState(() {
      if (camp) {
        m.conductCampWeekTrainingMulti(skills, calidad: calidad);
      } else {
        m.trainSubSkills(skills, calidad: calidad);
      }
      _checkInjuryCancelsFight();
    });
    _postActionChecks();
  }

  void _executeCampWeek() {
    bool didAct = false;
    setState(() {
      if (_campAction == 'train') {
        widget.manager.conductCampWeekTrainingMulti(_campTrainSubSkills.toList());
        didAct = true;
      } else if (_campAction == 'sparring' && _campSparringPartner != null) {
        widget.manager.conductCampWeekSparring(_campSparringPartner!);
        didAct = true;
      } else if (_campAction == 'rest') {
        widget.manager.conductCampWeekRest();
        didAct = true;
      }
      if (didAct) _checkInjuryCancelsFight();
    });
    if (!didAct) return;
    _postActionChecks();
  }

  /// Encadena semanas de camp hasta que haya algo que decidir de verdad.
  ///
  /// Un camp dura 22-35 avances (`_calculateCampWeeks`), y eso son 22-35
  /// pulsaciones idénticas del mismo botón por pelea: el tiempo de juego es
  /// realista, pero repetir el gesto no aporta nada. Esto lo salta sin
  /// regalar nada —cada vuelta ejecuta la MISMA acción de camp elegida, con
  /// sus mismas ganancias y su misma fatiga— y **se para en cuanto aparece
  /// una decisión**: un evento, una oferta, una lesión, o la fatiga alta,
  /// que es justo cuando el jugador querría cambiar a descansar.
  void _skipCampWeeks() {
    final m = widget.manager;
    if (_campAction == 'train' && _campTrainSubSkills.isEmpty) return;

    setState(() {
      // El tope de 40 es una red de seguridad: el camp más largo son 35.
      for (int i = 0; i < 40; i++) {
        if (m.isRetired) break;
        if (m.weeksUntilFight() <= 0) break;
        if (m.pendingEvent != null) break;
        if (m.currentOffer != null || m.currentLeagueOffer != null) break;
        if (m.pendingSponsorOffer != null) break;
        if (m.pendingAgentOffer != null || m.pendingAgentRenewalOffer != null) break;
        if (m.injuredWeeks > 0) break;
        if (m.fatigue >= 50) break; // toca decidir si se descansa

        if (_campAction == 'sparring' && _campSparringPartner != null) {
          m.conductCampWeekSparring(_campSparringPartner!);
        } else if (_campAction == 'rest') {
          m.conductCampWeekRest();
        } else {
          m.conductCampWeekTrainingMulti(_campTrainSubSkills.toList());
        }
        _checkInjuryCancelsFight();
        if (m.scheduledFight == null) break; // la pelea se canceló
      }
    });
    _postActionChecks();
  }

  // El resultado de entrenar no se muestra: el jugador no lo quiere ni
  // como notificación ni como línea fija.

  void _restFatigue() {
    setState(() {
      widget.manager.restFighter();
      _checkInjuryCancelsFight();
    });
    _postActionChecks();
  }

  void _restInjury() {
    setState(() {
      widget.manager.descansarLesionado();
    });
    _postActionChecks();
  }

  void _buyItem(ShopItem item) {
    if (widget.manager.money >= item.price) {
      setState(() {
        widget.manager.apuntar('Tienda', -item.price);
        item.applyEffect(widget.manager.currentFighter);      });
    } else {    }
  }

  // ==========================================================================
  // --- HELPERS DE UI ---
  // ==========================================================================





  Widget _buildContractStat(String label, String value) {
    return Column(children: [
      Text(value,
          style: const TextStyle(
              color: MmaColors.textPrimary, fontWeight: FontWeight.w900, fontSize: 16.0)),
      const SizedBox(height: 2.0),
      Text(label,
          style: const TextStyle(color: MmaColors.textMuted, fontSize: 10.0)),
    ]);
  }

  Widget _campTabButton(String label, String action, IconData icon) {
    bool selected = _campAction == action;
    final Color bgColor = action == 'sparring'
        ? MmaColors.bgCard
        : action == 'rest'
            ? MmaColors.bgCard
            : MmaColors.bgCard;
    final Color borderColor = action == 'sparring'
        ? MmaColors.bloodRed
        : action == 'rest'
            ? MmaColors.cyberCyan
            : MmaColors.bloodRed;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() { _campAction = action; }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          decoration: ShapeDecoration(color: selected ? bgColor.withValues(alpha: 0.9) : MmaColors.bgCard, shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: selected ? borderColor : MmaColors.borderDark, width: selected ? 2.0 : 1.0))),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: selected ? MmaColors.textPrimary : MmaColors.textMuted, size: 18.0),
            const SizedBox(height: 4.0),
            Text(label, style: TextStyle(
              color: selected ? MmaColors.textPrimary : MmaColors.textMuted,
              fontSize: 10.0,
              fontWeight: selected ? FontWeight.w900 : FontWeight.normal,
              letterSpacing: 0.5)),
          ]),
        ),
      ),
    );
  }




  // ==========================================================================
  // ══════════════════════════════════════════════════════════════════════
  // TUTORIAL / GUÍA DEL JUEGO
  // ══════════════════════════════════════════════════════════════════════
  // ── Notificaciones ocasionales de anuncio ───────────────────────────────
  // Aparece raramente (~5% de los avances) cuando el dinero es bajo
  void _maybeShowAdNotification() {
    final rng = Random();
    // Salia demasiado. Baja del 5% al 1% por avance y solo con el saldo
    // realmente bajo, no con 50.000 en la cuenta.
    if (rng.nextInt(100) >= 1) return;
    if (widget.manager.money > 8000) return;
    if (!widget.manager.quedanAnuncios) return;
    if (_showMoneyAdCard) return; // Ya hay una activa
    final msgs = [
      'Tu saldo está bajo. Un vídeo de 5 segundos te da monedas extra.',
      '¿Necesitas más efectivo? Hay una forma rápida de conseguirlo.',
      'Consigue monedas extra viendo un breve anuncio.',
      'Dinero escaso. Un anuncio puede cambiar tu situación.',
    ];
    setState(() {
      _showMoneyAdCard = true;
      _moneyAdMsg = msgs[rng.nextInt(msgs.length)];
    });
  }

  // ── Límite de deuda: si < -5000 fuerza ver un anuncio ─────────────────
  // ── Chequeos post-acción: deuda y notificaciones ─────────────────────
  void _postActionChecks() {
    _autoSave();
    _actualizarPiel();
    // Usar addPostFrameCallback para mostrar diálogos DESPUÉS del rebuild
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // El fin de carrera manda sobre cualquier otra notificación: si el
      // peleador se ha retirado esta semana no tiene sentido ofrecerle
      // patrocinios ni rescates de deuda.
      if (widget.manager.isRetired) {
        _goToRetirement();
        return;
      }
      if (widget.manager.money <= -5000) {
        _showDebtRescueDialog();
      } else if (widget.manager.galaPendiente != null) {
        _abrirGala();
      } else {
        _maybeShowAdNotification();
        _showNotifPopups();
        _avisarNoticia();
      }
    });
  }

  // ==========================================================================
  // --- RESOLUCIÓN DE EVENTOS ---
  //
  // Antes la UI llamaba directamente a `ev.onOptionA(manager)` y hacía un
  // setState. Como los handlers no devolvían nada, el jugador elegía y no veía
  // absolutamente nada: si el efecto era +2 de disciplina, parecía que el
  // botón estaba roto. Ahora el manager devuelve el texto de lo que ha pasado
  // y se enseña en un diálogo antes de seguir.
  // ==========================================================================

  /// Resultado pendiente de leer. Se enseña como tarjeta dentro del
  /// Dashboard, igual que el evento: aquí no hay diálogos.
  String _resultadoTexto = '';
  String _resultadoTitulo = '';

  void _resolveEvent({required bool optionA}) {
    final m = widget.manager;
    final String titulo = m.pendingEvent?.title ?? '';
    final String resultado = m.resolveEvent(optionA: optionA);
    if (!mounted) return;
    setState(() {
      _resultadoTitulo = titulo;
      _resultadoTexto = resultado;
    });
    _postActionChecks();
  }

  /// Tarjeta con lo que ha pasado tras decidir. Mismo chasis que el evento.
  Widget _buildOutcomeCard() {
    if (_resultadoTexto.isEmpty) return const SizedBox.shrink();
    return _decisionCard(
      etiqueta: 'RESULTADO',
      icono: Icons.check_circle_outline,
      titulo: _resultadoTitulo.isEmpty ? 'Lo que ha pasado' : _resultadoTitulo,
      descripcion: _resultadoTexto,
      opcionA: 'ENTENDIDO',
      onA: () => setState(() {
        _resultadoTexto = '';
        _resultadoTitulo = '';
      }),
    );
  }

  // ==========================================================================
  // --- FIN DE CARRERA ---
  // ==========================================================================

  bool _retirementShown = false;

  /// Lleva a la pantalla de legado. El flag evita que un segundo
  /// `_postActionChecks` (autoguardado, rebuild) apile dos veces la pantalla.
  void _goToRetirement() {
    if (_retirementShown || !mounted) return;
    _retirementShown = true;
    final resumen = widget.manager.buildCareerSummary();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => RetirementScreen(resumen: resumen)),
      (route) => false,
    );
  }

  /// Bloque de fin de carrera al pie del PERFIL: el aviso de que el cuerpo
  /// empieza a pasar factura y el botón de colgar los guantes. Solo aparece
  /// cuando ya eres profesional; un amateur no tiene nada que retirar.
  Widget _buildEndOfCareerBlock() {
    final m = widget.manager;
    if (!m.isProfessional || m.isRetired) return const SizedBox.shrink();
    final aviso = m.retirementWarning;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (aviso != null)
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(13),
          decoration: ShapeDecoration(color: MmaColors.bloodRed.withValues(alpha: 0.07), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: MmaColors.bloodRed.withValues(alpha: 0.35), width: 1))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.hourglass_bottom,
                color: MmaColors.bloodRed, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t('clockRunning'),
                        style: TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, 
                            color: MmaColors.bloodRed,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0)),
                    const SizedBox(height: 4),
                    Text(aviso,
                        style: const TextStyle(
                            color: MmaColors.textSecondary,
                            fontSize: 12,
                            height: 1.35)),
                  ]),
            ),
          ]),
        ),
      SizedBox(
        height: 50,
        child: GhostButton(label: t('hangGloves'), icon: Icons.flag_outlined, onPressed: _confirmRetire),
      ),
    ]);
  }

  /// Retirada voluntaria: colgar los guantes cuando el jugador quiera.
  Future<void> _confirmRetire() async {
    final m = widget.manager;
    // Misma forma que cualquier otra decisión del juego, con el acento en rojo
    // porque no tiene vuelta atrás.
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: MmaColors.bgVoid.withValues(alpha: 0.94),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        // Arriba, no en el centro: es donde el jugador ya está mirando.
        alignment: Alignment.topCenter,
        insetPadding: const EdgeInsets.fromLTRB(14, 18, 14, 40),
        child: SingleChildScrollView(
          child: _decisionCard(
            etiqueta: 'RETIRADA',
            icono: Icons.flag_outlined,
            acento: MmaColors.bloodRed,
            titulo: '¿Colgar los guantes?',
            descripcion:
                'Te retirarías a los ${m.currentFighter.age} años con un '
                'récord de ${m.currentFighter.wins}-${m.currentFighter.losses}.'
                '\n\nEsto termina la carrera. No hay vuelta atrás.',
            opcionA: 'RETIRARME',
            opcionB: 'SEGUIR PELEANDO',
            onA: () => Navigator.pop(ctx, true),
            onB: () => Navigator.pop(ctx, false),
          ),
        ),
      ),
    );
    if (ok != true || !mounted) return;
    m.retire('Te retiras en tus propios términos, sin que nadie te empuje.',
        voluntaria: true);
    await _autoSave();
    if (!mounted) return;
    _goToRetirement();
  }

  // ==========================================================================
  // --- NOTIFICACIONES COMO POPUP CENTRADO ---
  // Antes eran tarjetas dentro del scroll del Dashboard: si estabas abajo
  // tenías que deslizar hacia arriba para verlas. Ahora salen centradas sobre
  // la pantalla, igual que el diálogo de deuda. La tarjeta inline se mantiene
  // detrás como respaldo: ambas dependen de la misma condición, así que
  // desaparecen a la vez y ninguna notificación queda inaccesible.
  // ==========================================================================


  /// Ya no queda nada que enseñar en popup.
  ///
  /// Los eventos se resuelven en su tarjeta dentro del Dashboard, y las
  /// ofertas de pelea, de liga, de representante y la tarjeta opcional de
  /// dinero siempre fueron inline. El único diálogo que sobrevive es el
  /// rescate de deuda, que es bloqueante por definición y va aparte.
  Future<void> _showNotifPopups() async {
    if (mounted) setState(() {});
  }

  // ==========================================================================
  // --- INFORME DE OJEADORES ---
  // El talento de la carrera está sorteado y oculto. No se enseña el número:
  // se va revelando a medida que el peleador acumula sesiones de trabajo, que
  // es cuando en la vida real un gimnasio empieza a saber lo que tiene entre
  // manos. Antes de eso el informe es honestamente vago.
  // ==========================================================================
  Widget _buildScoutingCard() {
    final m = widget.manager;
    final f = m.currentFighter;
    final int sesiones = m.trainingSessions;
    const int kVago = 20;   // por debajo: nadie se moja
    const int kClaro = 55;  // por encima: veredicto firme

    final bool revelado = sesiones >= kVago;
    final bool firme = sesiones >= kClaro;

    final Color accent = !revelado
        ? MmaColors.textMuted
        : f.talent >= 72
            ? MmaColors.electricYellow
            : f.talent >= 42
                ? MmaColors.cyberCyan
                : AppColors.warning;

    final String veredicto = !revelado
        ? 'EVALUANDO'
        : firme
            ? f.talentGrade
            : '${f.talentGrade} (provisional)';

    final String texto = !revelado
        ? 'Llevas $sesiones ${sesiones == 1 ? "sesión" : "sesiones"} de trabajo. '
            'Aún es pronto para que nadie se moje sobre tu techo. '
            'Entrena ${kVago - sesiones} más y los entrenadores empezarán a opinar.'
        : firme
            ? 'Tras $sesiones sesiones, en el gimnasio lo tienen claro: tu '
                'capacidad de asimilar trabajo es ${f.talentGrade.toLowerCase()}. '
                'Cada carrera reparte una mano distinta, y esta es la tuya.'
            : 'Con $sesiones sesiones ya se intuye algo, pero es pronto para '
                'firmarlo. Sigue trabajando y el informe se cerrará.';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: ShapeDecoration(color: MmaColors.bgCard, shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: accent.withValues(alpha: 0.45), width: 1.5))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: MmaColors.bgSurface,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(2), topRight: Radius.circular(2)),
            border: Border(bottom: BorderSide(color: MmaColors.borderDark)),
          ),
          child: Row(children: [
            Icon(Icons.auto_awesome, color: accent, size: 15),
            const SizedBox(width: 8),
            const Text('POTENCIAL', style: TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, 
                color: MmaColors.textSecondary, fontSize: 10,
                fontWeight: FontWeight.w900, letterSpacing: 1.0)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: ShapeDecoration(color: accent.withValues(alpha: 0.12), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: accent.withValues(alpha: 0.5)))),
              child: Text(veredicto, style: TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, 
                  color: accent, fontSize: 10, fontWeight: FontWeight.w900,
                  letterSpacing: 1.0)),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(texto, style: const TextStyle(
                color: MmaColors.textSecondary, fontSize: 12, height: 1.45)),
            if (firme) ...[
              const SizedBox(height: 10),
              Row(children: [
                Icon(Icons.trending_up, color: accent, size: 13),
                const SizedBox(width: 7),
                Expanded(child: Text(
                  'Techo natural en torno a ${f.potentialCap}. Pasado ese punto '
                  'cada mejora cuesta cinco veces más trabajo.',
                  style: const TextStyle(
                      color: MmaColors.textMuted, fontSize: 11, height: 1.35),
                )),
              ]),
            ],
          ]),
        ),
      ]),
    );
  }

  // La crónica "ESTOS DÍAS" se ha quitado del Dashboard a petición del
  // jugador: ocupaba alto y empujaba el botón de descansar fuera de pantalla.
  // Los momentos siguen ocurriendo y siguen moviendo fatiga, moral y stats
  // (Manager.recentMoments los guarda); simplemente ya no se listan aquí.



  /// Tarjeta del evento aleatorio pendiente. Se usa inline en el Dashboard y
  /// dentro del popup centrado.
  Widget _buildPendingEventCard() {
    final ev = widget.manager.pendingEvent;
    if (ev == null) return const SizedBox.shrink();
    // Hay eventos que no son una elección: el de campeón mundial amateur, por
    // ejemplo, trae las dos opciones con el MISMO texto y salían dos botones
    // idénticos uno encima de otro. Cuando ambas coinciden se pinta uno solo.
    final bool esUnica = ev.optionA == ev.optionB;
    return _decisionCard(
      etiqueta: 'EVENTO',
      icono: Icons.campaign,
      titulo: ev.title,
      descripcion: ev.description,
      opcionA: ev.optionA,
      opcionB: esUnica ? null : ev.optionB,
      onA: () => _resolveEvent(optionA: true),
      onB: esUnica ? null : () => _resolveEvent(optionA: false),
    );
  }

  // ── Diálogo de rescate bloqueante — no se puede cerrar sin ver el ad ──
  void _showDebtRescueDialog() {
    if (!mounted) return;
    // Lo justo para volver a positivo. Antes daba 10.000-50.000 según la
    // reputación y endeudarse salía a cuenta.
    final int reward = widget.manager.rescateDeDeuda;
    final String rewardLabel = '+${fmtDinero(reward)}';
    final String saldo = fmtDinero(widget.manager.money + reward);
    // Misma forma que el resto de decisiones, pero sin segunda opcion y sin
    // salida: aqui no hay eleccion que tomar, la carrera esta bloqueada hasta
    // que entre dinero.
    showDialog(
      context: context,
      barrierDismissible: false, // NO se puede cerrar tocando fuera
      barrierColor: MmaColors.bgVoid.withValues(alpha: 0.94),
      builder: (ctx) => PopScope(
        canPop: false, // Bloquear boton atras
        child: Dialog(
          backgroundColor: Colors.transparent,
          alignment: Alignment.topCenter,
          insetPadding: const EdgeInsets.fromLTRB(14, 18, 14, 40),
          child: SingleChildScrollView(
            child: _decisionCard(
              etiqueta: t('criticalDebt'),
              icono: Icons.warning_amber_rounded,
              acento: MmaColors.bloodRed,
              titulo: 'Sin fondos',
              descripcion:
                  'Has alcanzado el límite de deuda. Necesitas fondos de '
                  'emergencia para continuar tu carrera.\n\n'
                  'Un anuncio salda la deuda y te deja $saldo para seguir.',
              opcionA: 'VER ANUNCIO — RECIBIR $rewardLabel',
              onA: () async {
                await AdService.showRewarded(
                  context,
                  title: t('financialRescue'),
                  description:
                      'Tu carrera está en riesgo. Este anuncio te saca de la deuda.',
                  rewardLabel: rewardLabel,
                  imprescindible: true,
                  onRewarded: () => setState(() {
                    widget.manager.apuntar('Anuncios', reward);
                  }),
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
            ),
          ),
        ),
      ),
    );
  }




  // --- BUILD PRINCIPAL ---
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: AppTheme.stageGradient()),
        child: SafeArea(
          bottom: false,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _barraSuperior(),
            Expanded(
              child: IndexedStack(
                index: _selectedIndex,
                children: [_tabInicio(), _tabPeleador(), _tabGym(), _tabRanking()],
              ),
            ),
          ]),
        ),
      ),
      bottomNavigationBar: _barraNavegacion(),
    );
  }

  // ==========================================================================
  // --- WIDGETS DE APOYO PARA EL BUILD ---
  // ==========================================================================

  // REDES SOCIALES: panel de respuestas predefinidas a menciones
  // ============================================================
  // SOCIAL TAB
  // ============================================================

  Widget _buildSocialTab() {
    final m = widget.manager;
    final f = m.currentFighter;
    final String playerHandle = '@${f.name.replaceAll(' ', '').toLowerCase()}';
    // Se listan las últimas menciones, estén marcadas como vistas o no: al
    // entrar en el tab se marcan todas, y si se filtrara por no vistas la
    // pantalla se quedaría en blanco justo al abrirla.
    final pendingMentions = m.socialFeed
        .where((p) => !p.isPlayer && p.content.contains(f.name))
        .toList();
    // El feed general excluye lo que ya sale en HABLAN DE TI: si no, el mismo
    // post aparecía dos veces seguidas en la misma pantalla.
    final mostradasArriba = pendingMentions.take(4).toSet();
    final otrosPosts =
        m.socialFeed.where((p) => !mostradasArriba.contains(p)).toList();

    final bool hasFight = m.scheduledFight != null;
    final bool alreadyTrashTalked = f.trashTalkPending;
    final bool alreadyRespectful = f.wasRespectfulPending;

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      children: [
        // ── PERFIL ───────────────────────────────────────────
        OctaCard(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            FighterMark(f.name, color: AppTheme.skin.ink, size: 50),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(f.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 15, color: AppColors.text, weight: FontWeight.w700)),
                Text(playerHandle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 12, color: AppColors.muted)),
              ]),
            ),
            const SizedBox(width: 8),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(f.followerString, style: AppTheme.stat(size: 20, color: AppColors.cornerBlue)),
              Text('seguidores', style: AppTheme.body(size: 11, color: AppColors.muted)),
            ]),
          ]),
        ),

        // ── ACCIONES PRE-PELEA (solo si hay rival programado) ────
        if (hasFight) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: ShapeDecoration(color: MmaColors.bgCard, shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: MmaColors.borderDark))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.sports_mma, color: MmaColors.bloodRed, size: 13),
                const SizedBox(width: 6),
                Text('vs ${m.scheduledFight!.opponent.name}',
                    style: const TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, color: MmaColors.bloodRed, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: _socialActionButton(
                  label: alreadyTrashTalked ? 'TRASH TALK ✓' : 'TRASH TALK',
                  icon: Icons.whatshot,
                  color: MmaColors.bloodRed,
                  enabled: !alreadyTrashTalked && !alreadyRespectful,
                  // `doTrashTalk` ya publica el mensaje en el feed, que está
                  // justo debajo: el snackbar solo repetía lo mismo tapándolo.
                  onTap: () => setState(() => m.doTrashTalk()),
                )),
                const SizedBox(width: 8),
                Expanded(child: _socialActionButton(
                  label: alreadyRespectful ? 'RESPETAR ✓' : 'RESPETAR',
                  icon: Icons.handshake_outlined,
                  color: MmaColors.cyberCyan,
                  enabled: !alreadyTrashTalked && !alreadyRespectful,
                  onTap: () => setState(() => m.beRespectful()),
                )),
              ]),
              if (alreadyTrashTalked || alreadyRespectful)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    alreadyTrashTalked ? 'Has retado al rival. Los medios te observan.' : 'Has mostrado respeto. La clase suma puntos.',
                    style: const TextStyle(color: MmaColors.textMuted, fontSize: 10, fontStyle: FontStyle.italic),
                  ),
                ),
            ]),
          ),
        ],

        // Aquí iba el bloque de PUBLICAR con cuatro frases hechas. Fuera: el
        // jugador no quiere poder publicar ni responder nada. Las redes son
        // una ventana a lo que se dice de él, no una herramienta más.

        // ── LO QUE DICEN DE TI ────────────────────────────────
        // Antes esto era un carrusel con botones para responder o ignorar
        // cada mención. Ahora solo se leen: el jugador no interactúa.
        if (pendingMentions.isNotEmpty) ...[
          AppTheme.sectionHeader(t('theyTalk')),
          ...pendingMentions.take(4).map(_buildFeedPostCard),
          const SizedBox(height: 4),
        ],

        // ── FEED ─────────────────────────────────────────────
        AppTheme.sectionHeader(
          'Actualidad',
          trailing: Text('${otrosPosts.length} posts', style: AppTheme.body(size: 11, color: AppColors.muted)),
        ),

        if (otrosPosts.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Center(child: Text(t('noFeed'),
                style: const TextStyle(color: MmaColors.textMuted, fontStyle: FontStyle.italic, fontSize: 12))),
          )
        else
          ...otrosPosts.map(_buildFeedPostCard),
      ],
    );
  }

  Widget _socialActionButton({
    required String label, required IconData icon,
    required Color color, required bool enabled, required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: ShapeDecoration(color: enabled ? color.withValues(alpha: 0.12) : MmaColors.bgSurface, shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: enabled ? color.withValues(alpha: 0.5) : MmaColors.borderDark, width: 1.5))),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: enabled ? color : MmaColors.textMuted, size: 13),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, 
              color: enabled ? color : MmaColors.textMuted,
              fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
        ]),
      ),
    );
  }

  Widget _buildFeedPostCard(SocialPost post) {
    final Color accent = post.isHighlight
        ? AppColors.gold
        : post.isPlayer
            ? MmaColors.cyberCyan
            : MmaColors.textMuted;
    final String ini = post.author.isNotEmpty ? post.author[0].toUpperCase() : '?';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: ShapeDecoration(color: post.isHighlight
            ? AppColors.gold.withValues(alpha: 0.06)
            : post.isPlayer
                ? MmaColors.cyberCyan.withValues(alpha: 0.04)
                : MmaColors.bgCard, shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: accent.withValues(alpha: post.isPlayer || post.isHighlight ? 0.30 : 0.12), width: post.isPlayer || post.isHighlight ? 1.5 : 1.0))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
          child: Row(children: [
            Container(
              width: 30, height: 30,
              alignment: Alignment.center,
              decoration: ShapeDecoration(color: accent.withValues(alpha: 0.12), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: accent.withValues(alpha: 0.3)))),
              child: Text(ini, style: TextStyle(color: accent, fontWeight: FontWeight.w900, fontSize: 13)),
            ),
            const SizedBox(width: 8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(post.author, style: TextStyle(
                  color: post.isPlayer ? MmaColors.cyberCyan : MmaColors.textPrimary,
                  fontWeight: FontWeight.w800, fontSize: 12)),
              Text(post.handle, style: const TextStyle(color: MmaColors.textMuted, fontSize: 10)),
            ])),
            Text(post.timeLabel, style: const TextStyle(color: MmaColors.textMuted, fontSize: 10)),
            if (post.isHighlight) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: ShapeDecoration(color: AppColors.gold.withValues(alpha: 0.12), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: AppColors.gold.withValues(alpha: 0.35)))),
                child: const Text('VIRAL', style: TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, color: AppColors.gold, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
              ),
            ],
            if (post.isPlayer) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: ShapeDecoration(color: MmaColors.cyberCyan.withValues(alpha: 0.10), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: MmaColors.cyberCyan.withValues(alpha: 0.3)))),
                child: const Text('TÚ', style: TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, color: MmaColors.cyberCyan, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
              ),
            ],
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Text(post.content,
              style: const TextStyle(color: MmaColors.textPrimary, fontSize: 12.5, height: 1.45)),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: MmaColors.borderDark.withValues(alpha: 0.4), width: 0.5)),
          ),
          child: Row(children: [
            Icon(Icons.favorite_outline, color: post.isHighlight ? MmaColors.bloodRed : MmaColors.textMuted, size: 12),
            const SizedBox(width: 4),
            Text('${post.likes}', style: TextStyle(
                color: post.isHighlight ? MmaColors.bloodRed : MmaColors.textMuted, fontSize: 10, fontWeight: FontWeight.w700)),
            const SizedBox(width: 12),
            const Icon(Icons.repeat, color: MmaColors.textMuted, size: 12),
            const SizedBox(width: 4),
            Text('${post.retweets}', style: const TextStyle(color: MmaColors.textMuted, fontSize: 10)),
          ]),
        ),
      ]),
    );
  }



  // ==========================================================================
  // --- FICHA DEL RIVAL ---
  // ==========================================================================
  void _showRivalInfoDialog(Fighter rival) {
    // Determinar estilo de lucha dominante
    String fightingStyle;
    int maxStat = [rival.striking, rival.grappling, rival.submissions].reduce((a, b) => a > b ? a : b);
    if (maxStat == rival.striking && rival.striking > rival.grappling + 10) {
      fightingStyle = 'Striker — Busca el KO de pie';
    } else if (maxStat == rival.grappling && rival.grappling > rival.striking + 10) {
      fightingStyle = 'Grappler — Domina en el suelo';
    } else if (rival.submissions > 75 && rival.submissions >= rival.striking) {
      fightingStyle = 'Especialista en Sumisiones — BJJ';
    } else {
      fightingStyle = 'Completo — Peligroso en todas las areas';
    }

    // Tendencia KO vs SUB
    String finishTendency = '';
    if (rival.kos > rival.subs * 2) {
      finishTendency = 'Finalizador por KO';
    } else if (rival.subs > rival.kos * 2) finishTendency = 'Finalizador por Sumision';
    else if (rival.kos + rival.subs > 0) finishTendency = 'Finalizador mixto';
    else finishTendency = 'Tiende a la decision';

    // Racha actual
    String streakInfo;
    if (rival.winStreak >= 3) {
      streakInfo = 'Racha ganadora: ${rival.winStreak} victorias seguidas';
    } else if (rival.winStreak == 0 && rival.losses > 0) streakInfo = 'Viene de una derrota reciente';
    else streakInfo = 'En forma (${rival.winStreak} victorias seguidas)';

    final List<FightRecord> peleas = (widget.manager.delMundo(rival.name) ?? rival).history;

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                FighterMark(rival.name, color: AppTheme.rival, size: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(rival.name.toUpperCase(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.display(size: 20)),
                    // 70 peleadores de la base no tienen apodo: sin esto
                    // les sale un par de comillas vacías bajo el nombre.
                    if (rival.nickname.trim().isNotEmpty)
                      Text('"${rival.nickname}"', style: AppTheme.body(size: 12.5, color: AppColors.muted)),
                  ]),
                ),
                const SizedBox(width: 8),
                TagChip(rival.rankString, color: AppTheme.rival),
              ]),
              const SizedBox(height: 14),
              _rivalInfoRow(Icons.sports_mma, 'Récord', rival.recordString),
              _rivalInfoRow(Icons.cake, 'Edad', '${rival.age} años, ${nombrePeso(rival.weightClass).toLowerCase()}'),
              _rivalInfoRow(Icons.trending_up, 'Forma', streakInfo),
              _rivalInfoRow(Icons.style, 'Estilo', fightingStyle),
              _rivalInfoRow(Icons.flash_on, 'Tendencia', finishTendency),
              const SizedBox(height: 10),
              AppTheme.sectionHeader(t('mainAttributes'), color: AppTheme.rival),
              StatLine('Golpeo', rival.striking),
              StatLine('Lucha', rival.grappling),
              StatLine('Sumisiones', rival.submissions),
              StatLine('Defensa derribo', rival.takedownDefense),
              StatLine('Poder de KO', rival.power),
              StatLine('Cardio', rival.cardio),
              StatLine('Barbilla', rival.chin),
              if (peleas.isNotEmpty) ...[
                const SizedBox(height: 10),
                AppTheme.sectionHeader('Últimas peleas', color: AppTheme.rival),
                for (int i = 0; i < peleas.length && i < 5; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  _filaPelea(peleas[i]),
                ],
              ],
              const SizedBox(height: 12),
              OctaCard(
                color: AppColors.gold.withValues(alpha: 0.08),
                border: AppColors.gold.withValues(alpha: 0.3),
                margin: EdgeInsets.zero,
                padding: const EdgeInsets.all(12),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.lightbulb_outline, color: AppColors.gold, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_getRivalTacticalAdvice(rival, widget.manager.currentFighter),
                        style: AppTheme.body(size: 12.5, color: AppColors.gold, height: 1.4)),
                  ),
                ]),
              ),
              const SizedBox(height: 14),
              GhostButton(label: 'Cerrar', onPressed: () => Navigator.of(ctx).pop()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rivalInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, color: AppColors.muted, size: 14),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 72,
          child: Text(label, style: AppTheme.body(size: 12.5, color: AppColors.muted)),
        ),
        Expanded(
          child: Text(value, style: AppTheme.body(size: 12.5, color: AppColors.text, weight: FontWeight.w500)),
        ),
      ]),
    );
  }

  String _getRivalTacticalAdvice(Fighter rival, Fighter player) {
    if (rival.grappling > rival.striking + 15 && player.takedownDefense > 75) {
      return 'Consejo: Tu defensa de derribos es buena. Mantente de pie y usa tu striking.';
    } else if (rival.grappling > rival.striking + 15) {
      return 'PELIGRO: Es un grappler nato. Evita el clinch y el suelo a toda costa.';
    } else if (rival.striking > rival.grappling + 15 && player.grappling > 70) {
      return 'Consejo: Lleva la pelea al suelo. Tu grappling supera su defensa de derribos.';
    } else if (rival.striking > rival.grappling + 15) {
      return 'PELIGRO: Striker peligroso. No te quedes parado, muevete y no te cambies.';
    } else if (rival.chin < 65) {
      return 'Punto debil detectado: Tiene la barbilla floja. Busca el KO con golpes de poder.';
    } else if (rival.cardio < 65) {
      return 'Punto debil detectado: Se cansa. Lleva la pelea a rondas tardia y presiona fuerte en el R3.';
    } else {
      return 'Rival completo. No hay puntos debiles claros. Pelea inteligente y ejecuta tu plan A.';
    }
  }













  // =========================================================================
  // --- SECCIÓN PATROCINADORES ---
  // =========================================================================
  Widget _buildMultiSponsorSection() {
    final m = widget.manager;
    final newOffer = m.pendingSponsorOffer;
    final totalIncome = m.totalSponsorIncome;

    return _buildBusinessSection(
      title: 'PATROCINADORES',
      sectionIcon: Icons.attach_money,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // Ingresos totales
        if (m.activeSponsors.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: ShapeDecoration(color: AppColors.gold.withValues(alpha: 0.08), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: AppColors.gold.withValues(alpha: 0.25)))),
            child: Row(children: [
              const Icon(Icons.payments, color: AppColors.gold, size: 16),
              const SizedBox(width: 8),
              Text(
 'Ingresos: \$$totalIncome/mes  |  ${m.activeSponsors.length}/${Manager.maxSponsorSlots} slots',
                style: const TextStyle(color: AppColors.gold,
                    fontWeight: FontWeight.bold, fontSize: 13)),
            ]),
          ),

        // Los 3 slots
        for (int si = 0; si < Manager.maxSponsorSlots; si++) ...[
          if (si < m.activeSponsors.length)
            _buildSponsorSlot(m, si)
          else
            Container(
              margin: const EdgeInsets.only(bottom: 8, top: 2),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
              decoration: ShapeDecoration(color: Colors.white.withValues(alpha: 0.02), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: Colors.white.withValues(alpha: 0.06)))),
              child: Row(children: [
                const Icon(Icons.add_circle_outline, color: MmaColors.textMuted, size: 15),
                const SizedBox(width: 8),
                Flexible(
                  child: Text('Slot ${si + 1} libre — las marcas te contactarán',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: MmaColors.textMuted,
                          fontStyle: FontStyle.italic, fontSize: 12)),
                ),
              ]),
            ),
        ],

        // Oferta nueva pendiente
        if (newOffer != null) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: ShapeDecoration(color: AppColors.gold.withValues(alpha: 0.08), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: AppColors.gold.withValues(alpha: 0.35)))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.star, color: AppColors.gold, size: 14),
                const SizedBox(width: 6),
                Expanded(child: Text('NUEVA OFERTA: ${newOffer.sponsor.name}',
                    style: const TextStyle(color: MmaColors.textPrimary,
                        fontWeight: FontWeight.w900, fontSize: 13))),
              ]),
              const SizedBox(height: 4),
              Text(newOffer.pitch, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11)),
              const SizedBox(height: 4),
              Text('+\$${newOffer.sponsor.monthlyIncome}/mes base',
                  style: const TextStyle(color: AppColors.gold,
                      fontWeight: FontWeight.bold, fontSize: 12)),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: GhostButton(label: 'RECHAZAR', onPressed: () => setState(() => m.declineSponsorOffer()))),
                const SizedBox(width: 10),
                Expanded(child: CtaButton(label: m.activeSponsors.length >= Manager.maxSponsorSlots ? 'SLOTS LLENOS' : 'FIRMAR', onPressed: m.activeSponsors.length >= Manager.maxSponsorSlots
                      ? null
                      : () => setState(() => m.acceptSponsorOffer()))),
              ]),
            ]),
          ),
        ],
      ]),
    );
  }

  Widget _buildSponsorSlot(Manager m, int idx) {
    final contract = m.activeSponsors[idx];
    final renewal = m.pendingRenewalOffers
        .where((o) => o.sponsor.name == contract.sponsor.name)
        .firstOrNull;
    return Container(
      margin: const EdgeInsets.only(bottom: 8, top: 2),
      padding: const EdgeInsets.all(12),
      decoration: ShapeDecoration(color: MmaColors.bgVoid, shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: contract.isExpiring
                ? AppColors.gold.withValues(alpha: 0.5)
                : MmaColors.borderDark))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.handshake, color: AppColors.gold, size: 15),
          const SizedBox(width: 6),
          Expanded(child: Text(contract.sponsor.name,
              style: const TextStyle(color: MmaColors.textPrimary,
                  fontWeight: FontWeight.w900, fontSize: 13))),
          Text('\$${widget.manager.contractActualIncome(contract)}/mes',
              style: const TextStyle(color: AppColors.gold,
                  fontSize: 12, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 4),
        Text('Quedan ${contract.monthsRemaining} mes(es)  ·  ${contract.durationLabel}',
            style: TextStyle(
                color: contract.isExpiring ? AppColors.gold : MmaColors.textMuted,
                fontSize: 11)),
        if (renewal != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: ShapeDecoration(color: AppColors.gold.withValues(alpha: 0.08), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: AppColors.gold.withValues(alpha: 0.3)))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('renewalOffer'),
                  style: TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, color: AppColors.gold,
                      fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
              const SizedBox(height: 4),
              Text(renewal.pitch,
                  style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: GhostButton(label: t('dontRenew'), onPressed: () => setState(() {
                    m.pendingRenewalOffers
                        .removeWhere((o) => o.sponsor.name == contract.sponsor.name);
                  }))),
                const SizedBox(width: 8),
                Expanded(child: CtaButton(label: 'RENOVAR', onPressed: () => setState(() => m.renewSponsorContractAt(idx)))),
              ]),
            ]),
          ),
        ] else ...[
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              icon: const Icon(Icons.cancel_outlined, color: MmaColors.bloodRed, size: 13),
              label: Text(t('terminate'),
                  style: TextStyle(color: MmaColors.bloodRed, fontSize: 11)),
              style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
              onPressed: () => setState(() => m.dropSponsorContract(idx)),
            ),
          ),
        ],
      ]),
    );
  }



  // =========================================================================
  // --- SECCIÓN REPRESENTANTE ---
  // =========================================================================
  Widget _buildAgentSection() {
    final m = widget.manager;
    final contract = m.agentContract;
    final offer = m.pendingAgentOffer;
    final agent = m.currentAgent;

    return _buildBusinessSection(
      title: 'REPRESENTANTE',
      sectionIcon: Icons.person_pin_outlined,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        if (contract != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: ShapeDecoration(color: MmaColors.bgCard, shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: contract.isExpiring
                  ? AppColors.gold.withValues(alpha:0.5) : MmaColors.cyberCyan.withValues(alpha:0.2)))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.business_center, color: MmaColors.cyberCyan, size: 15),
                const SizedBox(width: 8),
                Expanded(child: Text(agent.name, style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900, fontSize: 13))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: MmaColors.cyberCyan.withValues(alpha:0.15), borderRadius: BorderRadius.circular(2)),
                  child: Text(agent.tier.toUpperCase(), style: const TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, color: MmaColors.cyberCyan, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
                ),
              ]),
              const SizedBox(height: 6),
              Text(agent.description, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11, height: 1.4)),
              const SizedBox(height: 8),
              Row(children: [
                _buildContractStat('Comisión', '${agent.feePercentage}%'),
                const SizedBox(width: 12),
                _buildContractStat('Rep bonus', '+${agent.reputationBonus}'),
                const SizedBox(width: 12),
                _buildContractStat('Quedan', '${contract.monthsRemaining} mes'),
              ]),
              if (contract.isExpiring)
                Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text('️ Contrato a punto de expirar', style: TextStyle(color: AppColors.gold, fontSize: 11)),
                ),
            ]),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              icon: const Icon(Icons.person_remove, color: MmaColors.bloodRed, size: 13),
              label: Text(t('terminate'), style: TextStyle(color: MmaColors.bloodRed, fontSize: 11)),
              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
              onPressed: () => setState(() {
                final msg = m.fireAgent();
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: MmaColors.bgCard,
          shape: CorteBorder(cut: AppCut.button, side: const BorderSide(color: MmaColors.bloodRed, width: 1)),
          content: Text(msg, style: const TextStyle(color: MmaColors.bloodRed, fontWeight: FontWeight.w700))));
              }),
            ),
          ),
        ] else ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: ShapeDecoration(color: Colors.white.withValues(alpha:0.03), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: MmaColors.borderDark))),
            child: Row(children: [
              Icon(Icons.person_off, color: MmaColors.textMuted, size: 16),
              SizedBox(width: 8),
              Expanded(child: Text(t('noManager'), style: TextStyle(color: MmaColors.textMuted, fontSize: 12, fontStyle: FontStyle.italic))),
            ]),
          ),
        ],

        if (offer != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: ShapeDecoration(color: MmaColors.bgSurface, shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: MmaColors.bloodRed.withValues(alpha:0.35)))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.person_add, color: MmaColors.bloodRed, size: 14),
                const SizedBox(width: 6),
                Expanded(child: Text('OFERTA: ${offer.agent.name}', style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900, fontSize: 13))),
              ]),
              const SizedBox(height: 4),
              Text(offer.pitch, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11, fontStyle: FontStyle.italic)),
              const SizedBox(height: 6),
              Text('${offer.agent.feePercentage}% comisión  ·  +${offer.agent.reputationBonus} rep  ·  ${offer.proposedMonths} meses',
                  style: const TextStyle(color: MmaColors.bloodRed, fontSize: 11, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: GhostButton(label: 'RECHAZAR', onPressed: () => setState(() { m.declineAgentOffer(); }))),
                const SizedBox(width: 10),
                Expanded(child: CtaButton(label: 'ACEPTAR', onPressed: contract != null ? null : () => setState(() {
                    final msg = m.acceptAgentOffer();
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: MmaColors.bgCard,
          shape: CorteBorder(cut: AppCut.button, side: const BorderSide(color: MmaColors.cyberCyan, width: 1)),
          content: Text(msg, style: const TextStyle(color: MmaColors.cyberCyan, fontWeight: FontWeight.w700))));
                  }))),
              ]),
            ]),
          ),
        ],
      ]),
    );
  }

  Widget _buildGymDropdown() {
    const Color bgColor = AppColors.surface;
    final rep = widget.manager.currentFighter.reputation;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 4.0),
      decoration: ShapeDecoration(color: bgColor, shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: MmaColors.textMuted, width: 1.0))),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Gym>(
          isExpanded: true,
          value: () {
            final filtered = availableGyms.where((g) => rep >= g.minReputation).toList();
            final cur = widget.manager.currentGym;
            if (cur != null && filtered.contains(cur)) return cur;
            return filtered.isNotEmpty ? filtered.first : availableGyms.first;
          }(),
          dropdownColor: bgColor,
          icon: Icon(Icons.arrow_drop_down, color: MmaColors.bloodRed),
          items: availableGyms.where((g) => rep >= g.minReputation).map((Gym gym) =>
            DropdownMenuItem<Gym>(
              value: gym,
              child: Text('${gym.name}  —  \$${gym.monthlyCost}/mes',
                  style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13.0)),
            )
          ).toList(),
          onChanged: (Gym? newGym) => setState(() => widget.manager.currentGym = newGym),
        ),
      ),
    );
  }

  Widget _buildPlayerGymBadge(PlayerGym gym) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [AppColors.gold.withValues(alpha:0.12), AppColors.warning.withValues(alpha:0.06)]),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: AppColors.gold.withValues(alpha:0.4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.home_work, color: AppColors.gold, size: 16),
          const SizedBox(width: 8),
          Expanded(child: Text(gym.name, style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w900, fontSize: 14))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: AppColors.gold.withValues(alpha:0.2), borderRadius: BorderRadius.circular(2)),
            child: Text('NIV ${gym.level}', style: const TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, color: AppColors.gold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
          ),
        ]),
        const SizedBox(height: 4),
        Text(gym.levelLabel, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11), overflow: TextOverflow.ellipsis, maxLines: 1),
        const SizedBox(height: 6),
        Row(children: [
          _buildContractStat('Calidad', '${gym.effectiveQualityMultiplier}x'),
          const SizedBox(width: 10),
          _buildContractStat('Coaches', '${gym.coaches.length}'),
          const SizedBox(width: 10),
          _buildContractStat('Equipos', '${gym.facilities.length}'),
          const SizedBox(width: 10),
          _buildContractStat('/mes', '\$${gym.totalMonthlyCost}'),
        ]),
      ]),
    );
  }

  // =========================================================================
  // --- GYM PROPIO: BOTÓN DE ENTRADA + BOTTOM SHEET ---
  // =========================================================================

  Widget _buildOwnGymEntryButton() {
    final m = widget.manager;
    final gym = m.playerGym;
    final hasGym = gym != null;
    return GestureDetector(
      onTap: () => _showOwnGymSheet(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: ShapeDecoration(color: hasGym ? AppColors.gold.withValues(alpha:0.07) : Colors.white.withValues(alpha:0.03), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: hasGym ? AppColors.gold.withValues(alpha:0.35) : MmaColors.borderDark))),
        child: Row(children: [
          Icon(Icons.home_work, color: hasGym ? AppColors.gold : MmaColors.textMuted, size: 18),
          const SizedBox(width: 10),
          Expanded(child: hasGym
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(gym.name, style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w900, fontSize: 13)),
                Text('NIV ${gym.level}  ·  \$${gym.totalMonthlyCost}/mes  ·  ${gym.coaches.length} coach  ·  ${gym.facilities.length} equipos',
                    style: const TextStyle(color: MmaColors.textMuted, fontSize: 10)),
              ])
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t('myOwnGym'), style: TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, color: MmaColors.textSecondary, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 0.8)),
                Text('Construye tu propia academia. Necesitas \$1,000,000.', style: TextStyle(color: MmaColors.textMuted, fontSize: 10)),
              ]),
          ),
          Icon(Icons.chevron_right, color: hasGym ? AppColors.gold : MmaColors.textMuted, size: 18),
        ]),
      ),
    );
  }

  void _showOwnGymSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: MmaColors.bgVoid,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(2))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          expand: false,
          builder: (_, sc) => SingleChildScrollView(
            controller: sc,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: _buildOwnGymSection(
              MmaColors.bgCard, MmaColors.bgVoid,
              onChanged: () { setSheetState((){}); setState((){}); },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOwnGymSection(Color cardColor, Color bgColor, {VoidCallback? onChanged}) {
    final m = widget.manager;
    final gym = m.playerGym;

    if (gym == null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: ShapeDecoration(color: AppColors.gold.withValues(alpha:0.04), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: AppColors.gold.withValues(alpha:0.2)))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.home_work, color: AppColors.gold, size: 16),
            SizedBox(width: 8),
            Text(t('myOwnGym'), style: TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, color: AppColors.gold, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
          ]),
          const SizedBox(height: 8),
          const Text('Construye tu propio centro de entrenamiento. Contrata entrenadores, instala equipamiento de élite y crea las mejores condiciones posibles.',
              style: TextStyle(color: MmaColors.textSecondary, fontSize: 12, height: 1.5)),
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.attach_money, color: AppColors.gold, size: 14),
            const SizedBox(width: 4),
            Text('Inversión inicial: \$${Manager.playerGymBuildCost}', style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 13)),
          ]),
          const SizedBox(height: 4),
          Text('Tu dinero actual: \$${m.money}', style: TextStyle(color: m.money >= Manager.playerGymBuildCost ? MmaColors.cyberCyan : MmaColors.bloodRed, fontSize: 12)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: CtaButton(label: t('buildGym'), icon: Icons.construction, onPressed: m.money >= Manager.playerGymBuildCost ? () => _showBuildGymDialog(m, onChanged: onChanged) : null),
          ),
        ]),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Icon(Icons.home_work, color: AppColors.gold, size: 16),
        const SizedBox(width: 8),
        Text(gym.name, style: const TextStyle(color: AppColors.gold, fontSize: 14, fontWeight: FontWeight.w900)),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(color: AppColors.gold.withValues(alpha:0.15), borderRadius: BorderRadius.circular(2)),
          child: Text('NIV ${gym.level}', style: const TextStyle(color: AppColors.gold, fontSize: 10, fontWeight: FontWeight.w900)),
        ),
      ]),
      const SizedBox(height: 2),
      Text(gym.levelLabel, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11), overflow: TextOverflow.ellipsis, maxLines: 1),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.all(10),
        decoration: ShapeDecoration(color: Colors.white.withValues(alpha:0.03), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: MmaColors.borderDark))),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _buildGymStat('Calidad', '${gym.effectiveQualityMultiplier}x', Icons.star, AppColors.gold),
          _buildGymStat('Coaches', '${gym.coaches.length}', Icons.people, MmaColors.bloodRed),
          _buildGymStat('Equipos', '${gym.facilities.length}', Icons.fitness_center, MmaColors.cyberCyan),
          _buildGymStat('/mes', '\$${gym.totalMonthlyCost}', Icons.payments, AppColors.warning),
        ]),
      ),
      const SizedBox(height: 12),
      if (!gym.isMaxLevel)
        Builder(builder: (ctx) {
          final fullCost = gym.upgradeCost ?? 0;
          final discCost = (fullCost * 0.80).toInt(); // 20% descuento
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(children: [
              // Botón normal — precio completo
              CtaButton(label: 'MEJORAR GYM — \$$fullCost', icon: Icons.upgrade, onPressed: m.money >= fullCost ? () => setState(() {
                  final msg = m.upgradePlayerGym();
                  onChanged?.call();
                  ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: const Color(0xFF1E1608),
                    shape: CorteBorder(cut: AppCut.button, side: const BorderSide(color: AppColors.gold, width: 1)),
                    content: Text(msg, style: const TextStyle(
                        color: AppColors.gold, fontWeight: FontWeight.w700))));
                }) : null),
              const SizedBox(height: 6),
              // AD: 20% de descuento
              GestureDetector(
                onTap: () async {
                  await AdService.showRewarded(
                    ctx,
                    title: t('gymDiscount20'),
                    description:
                        'Ve un anuncio y mejora tu gimnasio por \$$discCost en vez de \$$fullCost.',
                    rewardLabel: '-20% — solo \$$discCost',
                    onRewarded: () {
                      if (m.money < discCost) {
                        ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: MmaColors.bgCard,
                          shape: CorteBorder(cut: AppCut.button, side: const BorderSide(color: MmaColors.bloodRed, width: 1)),
                          content: Text(t('notEnoughEvenDiscount'),
                              style: TextStyle(color: MmaColors.bloodRed, fontWeight: FontWeight.w700))));
                        return;
                      }
                      setState(() {
                        m.apuntar('Negocios', -discCost); // Paga el precio descontado
                        m.playerGym!.level++; // Sube nivel directamente
                        onChanged?.call();
                      });
                      ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: MmaColors.bgCard,
                        shape: CorteBorder(cut: AppCut.button, side: const BorderSide(color: MmaColors.cyberCyan, width: 1)),
                        content: Text('Gym mejorado con 20% de descuento (\$$discCost)',
                            style: const TextStyle(color: MmaColors.cyberCyan, fontWeight: FontWeight.w700))));
                    },
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: ShapeDecoration(color: MmaColors.bgSurface, shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: MmaColors.bloodRed.withValues(alpha: 0.35)))),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.play_circle_outline, color: MmaColors.bloodRed, size: 13),
                    SizedBox(width: 6),
                    Text(t('watchAd20'),
                        style: TextStyle(color: MmaColors.bloodRed, fontSize: 11,
                            fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                  ]),
                ),
              ),
            ]),
          );
        }),
      Row(children: [
        const Text('ENTRENADORES', style: TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, color: MmaColors.textMuted, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
        const Spacer(),
        TextButton.icon(
          icon: const Icon(Icons.add, color: MmaColors.bloodRed, size: 14),
          label: Text(t('hire'), style: TextStyle(color: MmaColors.bloodRed, fontSize: 11)),
          style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2)),
          onPressed: () => _showHireCoachDialog(m, onChanged: onChanged),
        ),
      ]),
      const SizedBox(height: 6),
      if (gym.coaches.isEmpty)
        Text(t('noCoaches'), style: TextStyle(color: MmaColors.textMuted, fontSize: 11, fontStyle: FontStyle.italic))
      else
        ...gym.coaches.map((coach) => Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: ShapeDecoration(color: Colors.blue.withValues(alpha:0.06), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: MmaColors.bloodRed.withValues(alpha:0.2)))),
          child: Row(children: [
            const Icon(Icons.person, color: MmaColors.bloodRed, size: 14),
            const SizedBox(width: 8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(coach.name, style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 12)),
              Text('${coach.role}  ·  ${coach.qualityStars}  ·  \$${coach.monthlySalary}/mes', style: const TextStyle(color: MmaColors.textMuted, fontSize: 10)),
            ])),
            IconButton(
              icon: const Icon(Icons.person_remove, color: MmaColors.bloodRed, size: 16),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () => setState(() { m.fireCoach(coach.name); onChanged?.call(); }),
            ),
          ]),
        )),
      const SizedBox(height: 12),
      Row(children: [
        const Text('INSTALACIONES', style: TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, color: MmaColors.textMuted, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
        const Spacer(),
        TextButton.icon(
          icon: const Icon(Icons.add, color: MmaColors.cyberCyan, size: 14),
          label: Text(t('install'), style: TextStyle(color: MmaColors.cyberCyan, fontSize: 11)),
          style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2)),
          onPressed: () => _showInstallFacilityDialog(m, onChanged: onChanged),
        ),
      ]),
      const SizedBox(height: 6),
      if (gym.facilities.isEmpty)
        Text(t('noGear'), style: TextStyle(color: MmaColors.textMuted, fontSize: 11, fontStyle: FontStyle.italic))
      else
        Wrap(spacing: 6, runSpacing: 6, children: gym.facilities.map((f) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: ShapeDecoration(color: MmaColors.cyberCyan.withValues(alpha:0.06), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: MmaColors.cyberCyan.withValues(alpha:0.2)))),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(facilityIconData(f.icon), color: MmaColors.cyberCyan, size: 12),
            const SizedBox(width: 4),
            Text(f.name, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11)),
          ]),
        )).toList()),
    ]);
  }

  Widget _buildGymStat(String label, String value, IconData icon, Color color) {
    return Column(children: [
      Icon(icon, color: color, size: 14),
      const SizedBox(height: 2),
      Text(value, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w900)),
      Text(label, style: const TextStyle(color: MmaColors.textMuted, fontSize: 9)),
    ]);
  }

  void _showBuildGymDialog(Manager m, {VoidCallback? onChanged}) {
    final ctrl = TextEditingController(text: '${m.currentFighter.name} MMA Academy');
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text(t('buildMyGym'), style: TextStyle(color: MmaColors.electricYellow, fontWeight: FontWeight.w900)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(t('gymNameAsk'), style: TextStyle(color: MmaColors.textSecondary, fontSize: 13)),
        const SizedBox(height: 12),
        TextField(
          controller: ctrl,
          style: const TextStyle(color: MmaColors.textPrimary),
          decoration: InputDecoration(filled: true, fillColor: MmaColors.bgCard,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(2), borderSide: const BorderSide(color: MmaColors.textMuted)),
              hintText: t('gymNameLabel'), hintStyle: const TextStyle(color: MmaColors.textMuted)),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCELAR', style: TextStyle(color: MmaColors.textMuted))),
        CtaButton(label: 'CONSTRUIR', onPressed: () {
            Navigator.pop(ctx);
            setState(() {
              final msg = m.buildPlayerGym(ctrl.text.trim().isEmpty ? '${m.currentFighter.name} Academy' : ctrl.text.trim());
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF1E1608),
          shape: CorteBorder(cut: AppCut.button, side: const BorderSide(color: AppColors.gold, width: 1)),
          content: Text(msg, style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700))));
            });
            onChanged?.call();
          }),
      ],
    ));
  }

  void _showHireCoachDialog(Manager m, {VoidCallback? onChanged}) {
    final rep = m.currentFighter.reputation;
    final eligible = availableCoaches.where((c) =>
        rep >= c.minReputation && (m.playerGym?.coaches.every((e) => e.name != c.name) ?? true)).toList();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text(t('hireCoach'), style: TextStyle(color: MmaColors.bloodRed, fontWeight: FontWeight.w900)),
      content: SizedBox(width: double.maxFinite,
        child: eligible.isEmpty
            ? Text(t('noCoachesLevel'), style: TextStyle(color: MmaColors.textSecondary))
            : ListView.builder(shrinkWrap: true, itemCount: eligible.length, itemBuilder: (_, i) {
                final c = eligible[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: ShapeDecoration(color: MmaColors.bgCard, shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: MmaColors.borderDark))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(c.name, style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900, fontSize: 13))),
                      Text(c.qualityStars, style: const TextStyle(color: AppColors.gold, fontSize: 12)),
                    ]),
                    Text('${c.role}  ·  \$${c.monthlySalary}/mes', style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11)),
                    Text(c.description, style: const TextStyle(color: MmaColors.textMuted, fontSize: 11, height: 1.3)),
                    const SizedBox(height: 6),
                    SizedBox(width: double.infinity, child: CtaButton(label: 'CONTRATAR', onPressed: () { Navigator.pop(ctx); setState(() { final msg = m.hireCoach(c); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: MmaColors.bloodRed)); }); onChanged?.call(); })),
                  ]),
                );
              }),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CERRAR', style: TextStyle(color: MmaColors.textMuted)))],
    ));
  }

  void _showInstallFacilityDialog(Manager m, {VoidCallback? onChanged}) {
    final installed = m.playerGym?.facilities.map((f) => f.name).toSet() ?? <String>{};
    final available = availableFacilities.where((f) => !installed.contains(f.name)).toList();
    final cats = ['striking','grappling','fitness','recovery','tech'];
    int catIdx = 0;
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx2, setSt) {
      final filtered = available.where((f) => f.category == cats[catIdx]).toList();
      return AlertDialog(
        title: Text(t('installGear'), style: TextStyle(color: MmaColors.cyberCyan, fontWeight: FontWeight.w900)),
        content: SizedBox(width: double.maxFinite, child: Column(mainAxisSize: MainAxisSize.min, children: [
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: List.generate(cats.length, (i) =>
            GestureDetector(onTap: () => setSt(() => catIdx = i), child: Container(
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: ShapeDecoration(color: catIdx==i ? MmaColors.cyberCyan.withValues(alpha:0.15) : Colors.transparent, shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: catIdx==i ? MmaColors.cyberCyan : MmaColors.textMuted))),
              child: Text(cats[i], style: TextStyle(color: catIdx==i ? MmaColors.cyberCyan : MmaColors.textMuted, fontSize: 11, fontWeight: FontWeight.w700)),
            ))
          ))),
          const SizedBox(height: 12),
          ConstrainedBox(constraints: const BoxConstraints(maxHeight: 300), child: filtered.isEmpty
              ? Text(t('allInstalled'), style: TextStyle(color: MmaColors.textMuted))
              : ListView.builder(shrinkWrap: true, itemCount: filtered.length, itemBuilder: (_, i) {
                  final f = filtered[i];
                  final canAfford = m.money >= f.cost;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: ShapeDecoration(color: MmaColors.bgCard, shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: MmaColors.borderDark))),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Icon(facilityIconData(f.icon), color: MmaColors.cyberCyan, size: 14),
                        const SizedBox(width: 6),
                        Text(f.name, style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900, fontSize: 13)),
                      ]),
                      Text(f.description, style: const TextStyle(color: MmaColors.textMuted, fontSize: 11, height: 1.3)),
                      Text('\$${f.cost}  ·  Mant: \$${f.monthlyMaintenance}/mes', style: TextStyle(color: canAfford ? AppColors.gold : MmaColors.bloodRed, fontSize: 11, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      SizedBox(width: double.infinity, child: CtaButton(label: canAfford ? 'INSTALAR' : 'FONDOS INSUFICIENTES', onPressed: canAfford ? () { Navigator.pop(ctx); setState(() { final msg = m.installFacility(f); ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: MmaColors.bgCard,
          shape: CorteBorder(cut: AppCut.button, side: const BorderSide(color: MmaColors.cyberCyan, width: 1)),
          content: Text(msg, style: const TextStyle(color: MmaColors.cyberCyan, fontWeight: FontWeight.w700)))); }); onChanged?.call(); } : null)),
                    ]),
                  );
                })),
        ])),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CERRAR', style: TextStyle(color: MmaColors.textMuted)))],
      );
    }));
  }

  // ── AGENT SECTION ─────────────────────────────────────────────────────────

}

// ═══════════════════════════════════════════════════════════════════════════
// WIDGET: TUTORIAL / GUÍA DEL JUEGO
// ═══════════════════════════════════════════════════════════════════════════
class _TutorialSheet extends StatefulWidget {
  const _TutorialSheet();
  @override
  State<_TutorialSheet> createState() => _TutorialSheetState();
}

class _TutorialSheetState extends State<_TutorialSheet> {
  int _section = 0;

  static const List<Map<String, dynamic>> _sections = [
    {
      'icon': Icons.sports_mma,
      'title': 'VISIÓN GENERAL',
      'items': [
        ('Objetivo', 'Empieza en el IMAF World Amateur Championship (torneo de 3 peleas). Gana las 3 y serás Campeón Mundial Amateur. Luego escala por la AFL, la WOW y más hasta la UFA.'),
        ('Tiempo', 'Cada avance son 2 dias. Entrena, descansa, acepta peleas y gestiona contratos. Un mes tiene 30 dias — planifica bien.'),
        ('Dinero', 'Necesitas dinero para el gimnasio, el rincón, los sparrings y eventos de compra. Tu bolsa de pelea es tu principal ingreso.'),
        ('Reputación', 'Sube ganando peleas. Cuanta más rep, mejores ligas te ofrecen contrato.'),
      ],
    },
    {
      'icon': Icons.campaign,
      'title': 'DECISIONES',
      'items': [
        ('Pasan cosas entre día y día', 'Un rival te provoca, un promotor turbio te ofrece dinero, un compañero te pide un favor. Salen en Inicio y hay que elegir.'),
        ('Todo tiene consecuencia', 'Ninguna opción es de relleno: cada una mueve dinero, moral, fatiga, reputación, stats o seguidores. Al elegir se te dice exactamente qué ha pasado.'),
        ('No hay opción correcta', 'Ganar dinero suele costar disciplina o respeto; hacer lo decente suele costar tiempo o bolsa. Elige el peleador que quieres ser.'),
        ('Lo que no interrumpe', 'Además pasan cosas pequeñas que se aplican solas: una buena sesión, una lesión tonta, una factura. No hay que hacer nada con ellas.'),
      ],
    },
    {
      'icon': Icons.emoji_events,
      'title': 'EL CINTURÓN',
      'items': [
        ('Se escala peleando', 'Entras sin clasificar. Cada victoria te sube puestos; cada derrota te baja. Las ligas de entrada (AFL) no reparten título.'),
        ('La oportunidad llega arriba', 'Metido en el top 3 y viniendo de ganar, la promotora empieza a ofrecerte al campeón.'),
        ('Defender cuenta', 'Ganar el cinturón es media historia. Cada defensa pesa en tu legado mucho más que una victoria normal.'),
      ],
    },
    {
      'icon': Icons.smartphone,
      'title': 'EL MÓVIL',
      'items': [
        ('Tu carrera, en el bolsillo', 'Noticias, redes, patrocinios, banco, contrato, agente, esquina, negocios, clínica, agenda y logros viven en el móvil. El botón central de la barra lo abre.'),
        ('Globos rojos', 'Un globo en un icono avisa de que hay algo pendiente en esa app.'),
        ('El mundo no te espera', 'Los veteranos se retiran, llegan promesas nuevas y la gente sube y baja de liga. Prensa te cuenta el balance de cada año.'),
      ],
    },
    {
      'icon': Icons.flag_outlined,
      'title': 'EL FINAL',
      'items': [
        ('Las carreras terminan', 'Por edad, por daño acumulado tras varios nocauts, o porque encadenas derrotas y dejan de llamarte. Cada carrera acaba a su manera.'),
        ('El cuerpo que te toca', 'Unos aguantan hasta los 37 y otros se rompen a los 33. Se sortea al empezar y no se ve: se nota.'),
        ('Colgar los guantes', 'También puedes retirarte tú, desde la pestaña Peleador, cuando creas que es el momento.'),
        ('Queda constancia', 'Al retirarte ves tu legado, y esa carrera pasa a tu salón de la fama: sobrevive aunque empieces una partida nueva.'),
      ],
    },
    {
      'icon': Icons.fitness_center,
      'title': 'ENTRENAMIENTO',
      'items': [
        ('Subhabilidades', 'Entrenas subhabilidades concretas: Jab, Cruzado, Derribos, etc. Estas dan valor a las stats principales (Striking, Grappling...).'),
        ('Entrenas la disciplina entera', 'Al trabajar una habilidad, sus hermanas de categoría también suben, a la mitad de ritmo. Una tarde de boxeo no mejora solo el jab.'),
        ('Cardio', 'El Cardio sube con cualquier entrenamiento, y respeta el techo de tu carrera como todo lo demás.'),
        ('Barbilla', 'La Barbilla mejora entrenando Striking y con sparring de contacto. Aguantar golpes endurece la mandíbula.'),
        ('Poder de KO', 'El Poder sube entrenando Striking o Grappling explosivo. Viene del físico general.'),
        ('Fight IQ — la clave de todo', 'Sale de Movimiento, Trabajo de Guardia, Def. Sumisión y Def. Clinch. Y no es un stat más: cuanta más visión de pelea tienes, MÁS RÁPIDO aprendes todo lo demás. Invertir pronto en ella acelera el resto de la carrera.'),
        ('Gimnasio', 'El gimnasio multiplica la velocidad de mejora. El Gimnasio Local es lento. El American Elite Team es el más rápido pero carísimo.'),
        ('La fatiga se paga', 'Entrenar reventado rinde mucho menos: al 50% de fatiga pierdes casi el 40% de lo que sacarías fresco. Descansar a tiempo es parte de entrenar bien.'),
        ('Tu techo', 'Cada carrera nace con un talento y un límite distintos. Un prospecto irrepetible puede llegar a la UFA con 22 años; otro peleador no llegará nunca por mucho que entrene. Se descubre jugando.'),
      ],
    },
    {
      'icon': Icons.groups,
      'title': 'SPARRING PARTNERS',
      'items': [
        ('Qué son', 'Sparrings de pago que vienen a tu camp y suben varias subhabilidades a la vez. Solo disponibles cuando tienes una pelea programada.'),
        ('Calidad', 'Nivel 1-2: mejoran lo básico y son baratos. Nivel 3-4: mejoran varias skills de golpe. Nivel 5 (Campeón Mundial): el mejor boost posible.'),
        ('Especialización', 'Cada sparring tiene especialidad: Striking, Grappling, BJJ o MMA Completo. Elige según tu siguiente rival.'),
        ('Bonus oculto', 'El sparring también sube Cardio, Barbilla y Fight IQ automáticamente por el contacto real. Más que el entrenamiento técnico solo.'),
        ('Riesgo', 'Los sparrings intensos pueden causar lesiones, especialmente si tu fatiga es alta. Descansa antes de sparrings duros.'),
      ],
    },
    {
      'icon': Icons.person_pin,
      'title': 'REPRESENTANTE',
      'items': [
        ('Sin agente', 'Negocias tú. Sin comisión pero sin ventajas. Las ligas mediocres tardan más en llamarte.'),
        ('Mánager Regional', '10% comisión. +15 reputación bonus. Abre puertas en ligas de nivel medio más rápido.'),
        ('Agencia Internacional', '15% comisión. +35 reputación bonus. Imprescindible para dar el salto a Europa y Asia (Rizen, ONI, KSV).'),
        ('Súper Agente', '25% comisión. +60 reputación bonus. Las puertas de la UFA se abren solas. Solo para cuando ya estés en élite.'),
        ('Consejo', 'El bonus de reputación del agente se suma a tu rep al calcular si una liga te hace oferta. Con buen agente, llegas antes a ligas altas.'),
      ],
    },
    {
      'icon': Icons.local_fire_department,
      'title': 'PELEAS Y TÁCTICA',
      'items': [
        ('Iniciativa', 'Quien tiene más Fight IQ + Striking + Cardio controla el ritmo. Es el factor más importante para dominar intercambios.'),
        ('Táctica: Distancia', 'Puntea y muévete. Reduce el daño recibido pero haces menos daño. Ideal si eres el peleador más técnico.'),
        ('Táctica: Presionar', 'Golpeas más duro pero consumes más cardio. Úsalo si tienes ventaja física clara.'),
        ('Táctica: Derribar', 'Llevas la pelea al suelo. Útil si tu grappling supera al rival. Mal si tiene mejor Def. Derribo.'),
        ('Fatiga', 'Con fatiga alta vas peor al ring. Descansa entre peleas. El Cardio alto reduce el impacto de la fatiga en combate.'),
        ('Esquina', 'Una buena esquina cura más entre asaltos y recupera cardio. La Esquina Legendaria puede marcar la diferencia en los asaltos finales.'),
        ('Tirar la toalla', 'Una pelea empezada no se puede abandonar gratis: si sales, tu esquina tira la toalla y cuenta como derrota por TKO.'),
      ],
    },
    {
      'icon': Icons.leaderboard,
      'title': 'LIGAS Y PROGRESIÓN',
      'items': [
        ('Escalera', 'IMAF → AFL → WOW/AKL → Selva/Shoto/DEPTH/Road → Furia/Hexa/Legado → Oktagen/M-2/Cage Warlords/KSV → ACL/Rizen/ONI/PFC → UFA.'),
        ('Rankings', 'Ganar te da ranking en tu liga. Empieza Sin Ranking (NR), sube al top 15 y eventualmente lucha por el cinturón.'),
        ('Contratos', 'Cada contrato tiene N peleas. Al acabarlo, la liga puede renovar (o no) según tu desempeño.'),
        ('DWC', 'La Dan Whitmore Contender Series es tu pasaporte a la UFA. Una sola oportunidad en toda la carrera. Ganar = contrato automático.'),
        ('Paciencia', 'No saltes demasiado rápido. Un récord sólido de 8-0 en una liga media pesa más que un 2-0 en una liga alta.'),
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    final section = _sections[_section];
    final items = section['items'] as List;
    final bool ultima = _section == _sections.length - 1;
    final Color tinta = AppTheme.skin.ink;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SizedBox(
        height: 54,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
          itemCount: _sections.length,
          itemBuilder: (_, i) {
            final bool sel = i == _section;
            return Padding(
              padding: const EdgeInsets.only(right: 7),
              child: Pressable(
                sonido: Sfx.select,
                onTap: () => setState(() => _section = i),
                child: Container(
                  width: 44,
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
                    color: sel ? tinta.withValues(alpha: 0.14) : AppColors.card,
                    shape: CorteBorder(cut: AppCut.chip,
                      side: BorderSide(color: sel ? tinta : AppColors.border),
                    ),
                  ),
                  child: Icon(_sections[i]['icon'] as IconData,
                      color: sel ? tinta : AppColors.muted, size: 19),
                ),
              ),
            );
          },
        ),
      ),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
          children: [
            Text((section['title'] as String), style: AppTheme.display(size: 24)),
            const SizedBox(height: 10),
            for (final item in items.cast<(String, String)>())
              OctaCard(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(13),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(item.$1, style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(item.$2, style: AppTheme.body(size: 13, height: 1.5)),
                ]),
              ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 18),
        child: Row(children: [
          if (_section > 0) ...[
            Expanded(child: GhostButton(label: t('prev'), onPressed: () => setState(() => _section--))),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: CtaButton(
              label: ultima ? 'Entendido' : 'Siguiente',
              siguiente: !ultima,
              onPressed: ultima ? () => Navigator.pop(context) : () => setState(() => _section++),
            ),
          ),
        ]),
      ),
    ]);
  }
}
