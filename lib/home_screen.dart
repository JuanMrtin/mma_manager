import 'dart:math';
import 'package:flutter/material.dart';
import 'manager.dart';
import 'mesa_negociacion.dart';
import 'negociacion.dart';
import 'fighter.dart';
import 'base.dart';
import 'clausulas.dart';
import 'equipo_tecnico.dart';
import 'escenario.dart';
import 'estudio.dart';
import 'firma.dart';
import 'nemesis.dart';
import 'grappling.dart';
import 'gym.dart';
import 'league.dart';
import 'agent.dart';
import 'shop.dart';
import 'main.dart';
import 'fight_engine.dart';
import 'huevos.dart';
import 'judges.dart';
import 'fighter_database.dart';
import 'peso.dart';
import 'save_game.dart';
import 'widgets/mma_fighter_card.dart';
import 'retirement_screen.dart';
import 'despues_screen.dart';
import 'noche.dart';
import 'noche_screen.dart';
import 'despues.dart';
import 'name_overrides.dart';
import 'premios.dart';
import 'objetivos.dart';
import 'deberes.dart';
import 'llegada.dart';
import 'records.dart';
import 'actuacion.dart';
import 'widgets/informe_rival.dart';
import 'hitos.dart';
import 'cartelera.dart';
import 'entrevista.dart';
import 'vida.dart';
import 'campamento.dart';
import 'pronostico.dart';
import 'momentos.dart';
import 'entrenadores_rivales.dart';
import 'rueda_prensa.dart';
import 'app_lang.dart';
import 'phone/phone_hub_screen.dart';
import 'sfx_service.dart';
import 'app_prefs.dart';
import 'theme/app_theme.dart';
import 'theme/marca.dart';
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
import 'widgets/prensa_ui.dart';
import 'prensa.dart';
import 'mente.dart';
import 'lesion_pelea.dart';
import 'estadisticas.dart';
import 'grand_prix.dart';
import 'reality.dart';
import 'boxeo.dart';
import 'elegir_pupilo_screen.dart';
import 'career_legacy.dart';
import 'entrenador.dart';
import 'nacional.dart';
import 'reglas.dart';
import 'plan_de_pelea.dart';
import 'favoritos.dart';
import 'nacionalidad.dart';
import 'sede.dart';
import 'medios.dart';
import 'establo.dart';
import 'entrenador_pro.dart';
import 'widgets/selector_de_rol.dart';
import 'phone/apps_de_oficio.dart';
import 'phone/app_mensajes.dart';
import 'phone/app_prensa.dart';
import 'phone/apps_utiles.dart';
import 'phone/estilo_apps.dart';
import 'world_sim.dart' show puedePelear;
import 'widgets/rueda_prensa_screen.dart';
import 'widgets/tarjeta_oficial.dart';
import 'traduccion/traducir.dart';
import 'anuncios.dart';
import 'compras.dart';
import 'tienda_screen.dart';
import 'tutorial.dart';
import 'widgets/tutorial_ui.dart';
import 'widgets/tx.dart';

part 'home/marco.dart';
part 'home/tab_inicio.dart';
part 'home/tab_peleador.dart';
part 'home/tab_establo.dart';
part 'home/inicio_entrenador.dart';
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

  const HomeScreen({
    super.key,
    required this.manager,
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
    WidgetsBinding.instance.addPostFrameCallback((_) => _quizaPaseDelTutorial());
  }

  // ── El tutorial guiado (lib/tutorial.dart) ──

  /// Se puede repetir la última derrota (lib/tienda_screen.dart).
  bool _haySegunda = false;

  /// Asentando la pelea: el Inicio está debajo, pero no es lo que toca ver.
  bool _asentando = false;

  bool get _inicioALaVista => mounted && !_enPelea && !_asentando && (ModalRoute.of(context)?.isCurrent ?? true);

  void _alCambiarElTutorial() {
    if (!mounted) return;
    super.setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) => _quizaPaseDelTutorial());
  }

  void _alPedirPestana() {
    final int? i = Tutorial.instancia.pestanaPedida.value;
    if (i == null || !mounted) return;
    Tutorial.instancia.pestanaPedida.value = null;
    if (i != _selectedIndex) _onItemTapped(i);
  }

  /// El tutorial sale solo en la primera carrera, cuando el Inicio es ya lo que
  /// se ve (no mientras la creación sigue por encima).
  void _quizaTutorial([int intento = 0]) {
    if (!mounted || intento > 40 || Tutorial.instancia.activo || !widget.manager.carreraNueva) return;
    if (!_inicioALaVista) {
      Future.delayed(const Duration(milliseconds: 200), () => _quizaTutorial(intento + 1));
      return;
    }
    widget.manager.carreraNueva = false;
    if (!AppPrefs.tutorialVisto) Tutorial.instancia.empezar(FaseTutorial.inicio);
  }

  /// Lo que se explica en vivo, la primera vez que pasa: el suceso, el
  /// campamento, y el pesaje con la pelea.
  void _quizaPaseDelTutorial() {
    if (!mounted || Tutorial.instancia.activo || !AppPrefs.tutorialVisto) return;
    if (_selectedIndex != 0 || !_inicioALaVista) return;
    final m = widget.manager;
    if (m.pendingEvent != null) {
      Tutorial.instancia.quizaPase(FaseTutorial.evento);
      return;
    }
    final s = m.scheduledFight;
    if (s == null || _resultadoTexto.isNotEmpty || m.clausulaPendiente) return;
    if (m.weeksUntilFight() > 0) {
      Tutorial.instancia.quizaPase(FaseTutorial.campamento);
    } else if (!s.boxeo && m.algoDeHoy == AlgoDeHoy.peleaPropia) {
      Tutorial.instancia.quizaPase(FaseTutorial.pesaje);
    }
  }

  /// Desde Ajustes, dentro del móvil: se guarda el móvil y empieza.
  void _repetirTutorial() {
    Navigator.of(context, rootNavigator: true).popUntil((r) => r == ModalRoute.of(context) || r.isFirst);
    Tutorial.instancia.repetir();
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
    Tutorial.instancia
      ..removeListener(_alCambiarElTutorial)
      ..soltar(_revision);
    Tutorial.instancia.pestanaPedida.removeListener(_alPedirPestana);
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

  /// La última noticia que ya pudo bajar como aviso.
  late String? _ultimoAviso = widget.manager.socialNewsFeed.firstOrNull;

  // --- NUEVO SISTEMA DE ENTRENAMIENTO ---
  // Hasta 2 sub-habilidades seleccionadas para entrenar en la semana normal
  Set<String> get _selectedSubSkills => widget.manager.selectedTrainSkills;

  // Estado del training camp semana a semana
  String _campAction = 'train'; // 'train' | 'sparring' | 'rest'

  /// Los detalles de la pelea en el campamento (llegada, campamento fuera,
  /// expertos, plan, rivalidad, la noche), plegados por defecto.
  bool _detallesDelCamp = false;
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

    // Entrenando, el principal tiene siempre su plan de la semana.
    widget.manager.asegurarPlanDelPrincipal();

    // Garantizar que campTrainSkills tiene al menos una selección por defecto
    if (widget.manager.campTrainSkills.isEmpty) {
      widget.manager.campTrainSkills.add(kJab);
    }

    // Renombrados del jugador: se aplican a la base recién generada, antes de
    // que el Manager la reparta por ligas. A partir de aquí el resto del
    // juego lee los nombres como siempre y no sabe que esto existe.
    if (widget.manager.tieneMundo) {
      // Partida cargada: el mundo ya viene con sus años vividos. Lo que la
      // partida recuerda por nombre se renombra con él.
      // Lo que se añadió a la base después de empezar la partida (altas y
      // mudanzas, lib/novedades_base.dart), una sola vez.
      widget.manager.aplicarNovedadesDeLaBase();
      // Una partida de cuando el mínimo por división era 18 se amplía.
      widget.manager.rellenarPlantillas();
      widget.manager.renombrarPeleadores(
          NameOverrides.aplicarAPeleadores(widget.manager.mundo));
    } else {
      // La base ya sale con los nombres que se ven (editor y paquetes).
      final List<Fighter> base = generateDatabase();
      // El peleador del jugador no está dos veces en el mundo: si ha elegido
      // uno que ya existe (o se ha puesto su nombre), sale de la base.
      base.removeWhere((f) => f.name == widget.manager.currentFighter.name);
      widget.manager.initGlobalFighters(base);
      widget.manager.marcarNovedadesAlDia();
      widget.manager.rellenarPlantillas();
      widget.manager.ponerMundoAlDia();
      // Si es uno que ya existía, conserva su número en el ranking.
      widget.manager.respetarPuestoDelJugador();
    }

    // Quien ya entrena (también en partidas de antes) tiene el modo abierto.
    if (widget.manager.entrenador != null) AppPrefs.desbloquearModoEntrenador();
    // La primera vez que se entra entrenando, la guía del entrenador se abre
    // sola. Si es la primera carrera sale el tutorial guiado, que ya es para
    // entrenadores, y la guía queda en el móvil.
    final bool conTutorial = widget.manager.carreraNueva && !AppPrefs.tutorialVisto;
    if (widget.manager.entrenando && !widget.manager.guiaEntrenadorVista) {
      widget.manager.guiaEntrenadorVista = true;
      if (!conTutorial) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _abrirMovil(app: 'guia');
        });
      }
    }
    Tutorial.instancia
      ..adjuntar(widget.manager, _revision, inicioALaVista: () => _inicioALaVista)
      ..addListener(_alCambiarElTutorial);
    Tutorial.instancia.pestanaPedida.addListener(_alPedirPestana);
    Tutorial.instancia.pestanaActual.value = _selectedIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _quizaTutorial();
      _quizaPaseDelTutorial();
    });

    // Inicializar sub-habilidades del peleador del jugador
    widget.manager.currentFighter.initSubSkills();
    _actualizarPiel();

    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _revisarPeleaInterrumpida());
    SaveGame.haySegundaOportunidad().then((hay) {
      if (mounted && hay) setState(() => _haySegunda = true);
    });

    // Guardar nada mas arrancar la carrera. Sin esto, un jugador que crea el
    // peleador y cierra la app antes de su primera accion pierde la partida
    // entera: el autoguardado solo corria al entrenar, pelear o retirarse.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _autoSave();
    });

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
    Tutorial.instancia.pestanaActual.value = index;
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
    if (_paraEnElMomentoClave(antesDeTuPelea: true)) return;
    final m = widget.manager;
    Tutorial.instancia.informar('pesaje');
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
          title: Tx(t('officialScale').toUpperCase(), style: AppTheme.display(size: 22)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Tx(_textoDelCorte(), style: AppTheme.body(size: 13, height: 1.45)),
              const SizedBox(height: 14),
              // Las cifras de cada método salen del corte real: lo que pesas,
              // lo que pesa tu rival y lo que te costaría.
              TutorialAncla(
                AnclaTutorial.metodoDePeso,
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (enElPeso)
                    _opcionPesaje(Icons.monitor_weight, 'Subir a la báscula', 'Ya estás en el peso.',
                        AppColors.success, () => elegir(0))
                  else ...[
                    _opcionPesaje(Icons.water_drop, 'Carga de agua', _textoDeOpcion(0), AppColors.chalk, () => elegir(0)),
                    _opcionPesaje(Icons.hot_tub, 'Sauna y baños', _textoDeOpcion(1), AppColors.warning, () => elegir(1)),
                    _opcionPesaje(Icons.money_off, 'No cortar', _textoDeOpcion(2), AppColors.danger, () => elegir(2)),
                  ],
                ]),
              ),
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
            Tx(titulo.toUpperCase(), style: AppTheme.display(size: 14, color: color)),
            const SizedBox(height: 2),
            Tx(detalle, style: AppTheme.body(size: 12, color: AppColors.silver)),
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
    final String coste = plan.cardio + plan.barbilla + plan.potencia == 0
        ? 'Llegas entero. '
        : '−${plan.cardio} cardio, −${plan.barbilla} barbilla'
            '${plan.potencia > 0 ? ' y −${plan.potencia} potencia' : ''}. ';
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
        title: Tx('Pesaje oficial'.toUpperCase(), style: AppTheme.display(size: 20)),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (p != null) ...[
            Tx(kg(p.bascula), style: AppTheme.stat(size: 38, color: p.diste ? AppColors.success : AppColors.danger)),
            Tx('En la báscula. Límite: ${kg(p.limite)}', style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            const SizedBox(height: 12),
          ],
          Tx(texto, style: AppTheme.body(size: 13.5, height: 1.45)),
        ]),
        actions: switch (pendiente) {
          DecisionDePeso.reintentar => [
              TextButton(onPressed: () => decidir(ctx, m.aceptarMulta), child: const Tx('Aceptar la multa')),
              TextButton(onPressed: () => decidir(ctx, m.reintentarPeso), child: const Tx('Volver a la sauna')),
            ],
          DecisionDePeso.rivalFuera => [
              TextButton(onPressed: () => decidir(ctx, () => m.decidirRivalFuera(false)), child: const Tx('No pelear')),
              TextButton(onPressed: () => decidir(ctx, () => m.decidirRivalFuera(true)), child: const Tx('Pelear igualmente')),
            ],
          _ => [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Tx('Entendido'))],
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
    if (_paraEnElMomentoClave(antesDeTuPelea: true)) return;
    if (m.scheduledFight!.boxeo) {
      _nocheDeBoxeo();
      return;
    }

    final Fighter player = m.currentFighter;
    final Fighter opponent = m.scheduledFight!.opponent;
    final int asaltos = m.asaltosDe(opponent);
    final String cartel = m.scheduledFight!.isKotsFight
        ? t('kotsTournament')
        : !m.isProfessional
            ? 'Pelea amateur'
            : m.scheduledFight!.reality
                ? '$kNombreReality: ${m.reality?.nombreFase ?? 'pelea'}'
            : m.scheduledFight!.nacional
                ? '${m.nacional?.nombre ?? 'Campeonato nacional'}: ${m.nacional?.nombreFase ?? 'pelea'}'
            : m.scheduledFight!.superpelea
                ? 'Superpelea: campeón de ${m.scheduledFight!.rivalLiga} contra campeón'
            : _esPorTitulo(opponent)
                ? 'Pelea por el título, a $asaltos asaltos'
                : asaltos == 5
                    ? '${m.eventoDeLaPelea}  ·  Combate estelar, a 5 asaltos'
                    : '${m.eventoDeLaPelea}  ·  ${nombreDePosicion(m.posicionDe(opponent))}';

    SaveGame.recordarAntesDeLaPelea(m); // por si hace falta una segunda oportunidad
    _applyStyleBoosts(player); // Activa bonus de estilo durante el combate
    m.prepararRival(); // sus dudas, si le noquearon hace poco
    _enPelea = true;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FightScreen(
          playerFighter: player,
          opponentFighter: opponent,
          cornerman: m.esquinaDeLaPelea,
          referee: m.assignedReferee,
          cartel: cartel,
          asaltos: asaltos,
          pesos: m.pesaje == null ? null : (tu: m.pesaje!.jaula, rival: m.pesaje!.rivalJaula),
          alSonarCampana: () => SaveGame.marcarPelea(true),
          alTerminar: (e) => SaveGame.guardarDesenlace(e.desenlace(player)),
          lugar: m.scheduledFight!.isKotsFight ? null : m.scheduledFight!.sede?.ciudad,
          localia: m.localiaDeLaPelea,
          castigoFormaA: m.castigoFormaJugador,
          castigoFormaB: m.castigoFormaRival,
          reglas: m.reglasDeLaPelea,
          obediencia: m.obedienciaDelPupilo,
          entrenador: m.entrenando ? m.entrenador!.nombre : null,
          entrenadorRival: m.isProfessional ? m.entrenadorDelRival(opponent).nombre : null,
          nerviosA: m.nerviosDeTuNoche,
          nerviosB: m.nerviosDelRival,
          factorLesiones: m.opciones.factorLesiones,
          intensidad: m.intensidadDeLaPelea,
        ),
      ),
    ).then((resultEngine) async {
      _revertStyleBoosts(player); // Revierte los bonus de estilo después del combate
      _enPelea = false;
      if (!mounted) return;
      if (resultEngine is FightEngine && resultEngine.isFinished) {
        Tutorial.instancia.informar('fuera');
        _asentando = true;
        final bool perdida = !resultEngine.wonBy(player) && !resultEngine.isDraw && resultEngine.winMethod != 'NC';
        await SaveGame.cerrarLaPelea(perdida: perdida);
        if (!mounted) return;
        _haySegunda = perdida && await SaveGame.haySegundaOportunidad();
        if (!mounted) return;
        await _asentarPelea(resultEngine, player, opponent);
        _asentando = false;
        Tutorial.instancia.informar('asentada');
        if (mounted) _recarga(() {});
      } else {
        Tutorial.instancia.dejarParaLuego();
      }
    });
  }

  /// La noche de boxeo: se pelea en la pantalla de combate, con el mismo motor
  /// y reglas de boxeo (aviso del jugador: "que se simule igual que la de MMA
  /// pero con reglas de boxeo"). Después se apunta y se cuenta.
  Future<void> _nocheDeBoxeo() async {
    final m = widget.manager;
    final Fighter yo = m.currentFighter;
    final Fighter rival = m.scheduledFight!.opponent;
    final String noche = m.nocheDeBoxeo;
    m.prepararseParaElBoxeo();
    _enPelea = true;
    final Object? fin = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FightScreen(
          playerFighter: yo,
          opponentFighter: rival,
          cornerman: m.esquinaDeLaPelea,
          referee: m.assignedReferee,
          cartel: '$noche  ·  Boxeo, a 12 asaltos',
          asaltos: 12,
          alSonarCampana: () => SaveGame.marcarPelea(true),
          lugar: m.scheduledFight!.sede?.ciudad,
          obediencia: m.obedienciaDelPupilo,
          entrenador: m.entrenando ? m.entrenador!.nombre : null,
          nerviosA: m.nerviosDeTuNoche,
          factorLesiones: m.opciones.factorLesiones,
          boxeo: true,
        ),
      ),
    );
    _enPelea = false;
    if (!mounted || fin is! FightEngine || !fin.isFinished) return;
    await _cerrarNocheDeBoxeo(m.resultadoDelBoxeo(fin), rival, noche);
  }

  /// Apunta la noche de boxeo y enseña el resultado.
  Future<void> _cerrarNocheDeBoxeo(ResultadoBoxeo r, Fighter rival, String noche, {String? nota}) async {
    final m = widget.manager;
    late String aviso;
    setState(() => aviso = m.resolverBoxeo(r));
    await SaveGame.marcarPelea(false);
    await _autoSave();
    if (!mounted) return;
    if (r.gano) {
      sfx(Sfx.success);
      Haptics.exito();
    }
    await Navigator.of(context).push(MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => PantallaBoxeo(
          resultado: r, rival: rival, yo: m.currentFighter, aviso: nota == null ? aviso : '$nota $aviso', noche: noche),
    ));
    if (mounted) setState(() {});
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

    // La noche de boxeo se resuelve sola, con el mismo motor.
    if (pelea.boxeo) {
      final String noche = m.nocheDeBoxeo;
      await _cerrarNocheDeBoxeo(m.pelearBoxeo(), rival, noche,
          nota: 'Cerraste la app con la pelea en marcha: el combate se decidió sin ti.');
      return;
    }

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
    m.prepararRival();
    final engine = FightEngine()
      ..maxRounds = m.asaltosDe(rival)
      ..localia = m.localiaDeLaPelea
      ..castigoFormaA = m.castigoFormaJugador
      ..castigoFormaB = m.castigoFormaRival
      ..reglas = m.reglasDeLaPelea
      ..nerviosA = m.nerviosDeTuNoche
      ..nerviosB = m.nerviosDelRival
      ..factorLesiones = m.opciones.factorLesiones
      ..intensidad = m.intensidadDeLaPelea;
    while (!engine.isFinished) {
      engine.playNextMinute(
        yo, engine.decidirTactica(yo, rival, esLadoA: true),
        rival, engine.decidirTactica(rival, yo, esLadoA: false),
        cornerA: m.esquinaDeLaPelea,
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
      final bool isReality = m.scheduledFight!.reality;
      final bool isNacional = m.scheduledFight!.nacional;
      final bool isAmateur = !m.isProfessional;
      // Hay que mirarlo aquí: al resolver la pelea los rangos ya se han movido.
      final bool porTitulo = _esPorTitulo(opponent);
      final bool eraCampeon = porTitulo && player.rank == 0;

      final List<String> avisos = [];
      m.pausasVividas++;
      final int dineroAntes = m.money;
      final int rangoAntes = player.rank;
      final int rangoRival = opponent.rank;
      final bool eraRival = m.rivals.contains(opponent.name);
      final int bolsaBase = m.scheduledFight!.basePurse;
      final PosicionEnCartel posicion = m.posicionDe(opponent);
      // El tamaño de la noche y los nervios, antes de que cambie el puesto.
      final TamanoDeNoche tamano = m.tamanoDeLaNoche;
      final double nervios = m.nerviosDeTuNoche;
      final int expertosConmigo = m.pronosticosContra(opponent).where((p) => p.conmigo).length;
      final bool exhibicion = isReality && !(m.reality?.esLaFinal ?? false);
      final String bono = isKots || isAmateur || isReality || isNacional ? '' : resultEngine.bonoDeLaNoche(player);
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
        } else if (isNacional) {
          // ── EL CAMPEONATO NACIONAL: oficial, pero fuera del contrato ──
          final String texto = m.resolverPeleaNacional(
            gano: playerWonResult && !isDrawResult,
            empate: isDrawResult,
            metodo: resultEngine.winMethod,
            asalto: resultEngine.asaltoFinal,
            rival: opponent,
            estadisticas: resultEngine.estadisticasDe(player),
            segundos: resultEngine.segundosDePelea,
          );
          if (texto.isNotEmpty) avisos.add(texto);
        } else if (isReality) {
          // ── EL REALITY: exhibiciones en la casa; la final, oficial ──
          final String texto = m.resolverPeleaDelReality(
            gano: playerWonResult && !isDrawResult,
            metodo: resultEngine.winMethod,
            asalto: resultEngine.asaltoFinal,
            rival: opponent,
            estadisticas: resultEngine.estadisticasDe(player),
            segundos: resultEngine.segundosDePelea,
          );
          if (texto.isNotEmpty) avisos.add(texto);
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
              stats: resultEngine.estadisticasDe(player),
              segundos: resultEngine.segundosDePelea,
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
            segundoFinal: resultEngine.segundoFinal,
            sobreLaBocina: resultEngine.sobreLaBocina,
            golpesDados: resultEngine.strikesA,
            golpesRecibidos: resultEngine.strikesB,
            segundosDePelea: resultEngine.segundosDePelea,
            estadisticas: resultEngine.asaltos.isEmpty && resultEngine.sigStrikesA == 0 &&
                    resultEngine.sigStrikesB == 0
                ? null // pelea recuperada de un cierre: no hay números de la jaula
                : resultEngine.estadisticasDe(player),
          );
          dineroBono = ajuste.dineroBono;
          final String? fiscal = m.impuestosDeLaBase(finalPurse);
          if (fiscal != null) avisos.add(fiscal);

          if (ajuste.perkUnlocked) avisos.add(t('perkUnlocked'));
          final String? delEntrenador = m.avisoDelEntrenador;
          if (delEntrenador != null) avisos.add(delEntrenador);
          m.avisoDelEntrenador = null;
          final String? suspension = ajuste.suspension;
          if (suspension != null && suspension.isNotEmpty) avisos.add(suspension);
          final aviso = ajuste.breakthroughNotice;
          if (aviso != null) avisos.add(aviso);
        }
      });
      // La lesión de la pelea, si la hubo: la baja empieza ahora.
      final lesion = resultEngine.lesionDe(player);
      if (lesion != null) {
        final String aviso = m.lesionarseEnLaPelea(lesion);
        avisos.insert(0, aviso);
        setState(() {});
      }
      // Con qué acabó: el golpe de firma (lib/firma.dart). Cuenta en las peleas
      // de verdad, no en las exhibiciones del reality ni en el underground.
      if (!isKots && !exhibicion) {
        final String? firma = m.apuntarFinal(resultEngine.armaDe(player));
        if (firma != null) avisos.add(firma);
        // Una noche más de rodaje (lib/escenario.dart).
        final String? noche = m.apuntarNoche(
            tamano: tamano, nervios: nervios, gano: resultEngine.wonBy(player) && !resultEngine.isDraw);
        if (noche != null) avisos.add(noche);
      }
      // La rivalidad se calienta (lib/nemesis.dart).
      if (!isKots && !isAmateur && !exhibicion && resultEngine.winMethod != 'NC') {
        final String? nemesis = m.calentarTrasLaPelea(
          rival: opponent,
          finalizacion: isFinishMethod(resultEngine.winMethod),
          polemica: resultEngine.decisionPolemica,
          titulo: porTitulo,
        );
        if (nemesis != null) avisos.add(nemesis);
      }
      // La letra pequeña de las marcas: primas, rebajas y la que se va.
      if (!isKots && !isAmateur && !exhibicion) {
        final bool gano = resultEngine.wonBy(player) && !resultEngine.isDraw;
        final String? marcas = m.primasDeMarcas(
            gano: gano, finalizo: gano && isFinishMethod(resultEngine.winMethod), empate: resultEngine.isDraw);
        if (marcas != null) avisos.add(marcas);
      }
      // Lo que deja la pelea para el gimnasio, y los objetivos del año.
      if (!isKots) {
        final String resultado = resultEngine.winMethod == 'NC'
            ? 'NC'
            : (resultEngine.isDraw ? 'D' : (resultEngine.wonBy(player) ? 'W' : 'L'));
        final bool sinNumeros =
            resultEngine.asaltos.isEmpty && resultEngine.sigStrikesA == 0 && resultEngine.sigStrikesB == 0;
        final String? deberes = m.ponerDeberes(
            resultado: resultado,
            metodo: resultEngine.winMethod,
            stats: sinNumeros ? null : resultEngine.estadisticasDe(player));
        if (deberes != null) avisos.add(deberes);
      }
      // La nota de la actuación y el tirón con el público (lib/actuacion.dart).
      ({NotaDeActuacion nota, int tironAntes, int taquilla})? calificacion;
      if (!isKots) {
        calificacion = m.calificarPelea(
          resultado: resultEngine.winMethod == 'NC'
              ? 'NC'
              : (resultEngine.isDraw ? 'D' : (resultEngine.wonBy(player) ? 'W' : 'L')),
          metodo: resultEngine.winMethod,
          asalto: resultEngine.asaltoFinal,
          maxAsaltos: resultEngine.maxRounds,
          rival: opponent.name,
          stats: resultEngine.asaltos.isEmpty && resultEngine.sigStrikesA == 0 && resultEngine.sigStrikesB == 0
              ? null
              : resultEngine.estadisticasDe(player),
          tituloGanado: porTitulo && !eraCampeon && player.rank == 0,
          cuentaParaTiron: !isAmateur && !exhibicion,
          bolsa: bolsaBase,
          posicion: posicion,
          expertosConmigo: isAmateur || exhibicion ? null : expertosConmigo,
        );
      }
      m.revisarObjetivos();
      avisos.addAll(m.avisosDeTemporada);
      m.avisosDeTemporada.clear();
      final lesionRival = resultEngine.lesionDe(opponent);
      if (lesionRival != null) {
        m.addSocialNews('${opponent.name} sale de la pelea con ${nombreDeLaLesion(lesionRival.zona)}.');
      }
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
        alCobrarElBonus: isKots || isAmateur || exhibicion
            ? null
            : (int n) {
                m.apuntar('Anuncios', n);
                _autoSave();
              },
        rangoAntes: isKots || isAmateur || isReality || isNacional ? null : rangoAntes,
        nota: nota,
        bono: bono,
        dineroBono: dineroBono,
        actuacion: calificacion?.nota,
        // El micrófono, si has ganado una pelea que cuenta.
        entrevista: resultEngine.wonBy(player) && !isKots && !isAmateur && !exhibicion
            ? (
                rival: m.rivalParaPedir()?.name,
                responder: (OpcionEntrevista o) {
                  final String texto = m.responderEntrevista(o);
                  _autoSave();
                  return texto;
                },
              )
            : null,
        tironAntes: calificacion == null || isAmateur || exhibicion ? null : calificacion.tironAntes,
        tironAhora: m.tiron,
        taquilla: calificacion?.taquilla ?? 0,
        registro: isAmateur
            ? '${m.amateurHistory.where((r) => r.result == 'W').length}-'
                '${m.amateurHistory.where((r) => r.result == 'L').length}'
            : '${player.wins}-${player.losses}-${player.draws}',
      );
      if (!mounted) return;

      if (!isKots && !isAmateur && !isReality && !isNacional) {
        final SituacionPrensa? situacion = situacionTrasPelea(
          polemica: resultEngine.decisionPolemica,
          gano: resultEngine.wonBy(player),
          empate: resultEngine.isDraw,
          ganoTitulo: cinturon == _Cinturon.ganado,
          perdioTitulo: cinturon == _Cinturon.perdido,
          esRival: eraRival,
          finalizo: isFinishMethod(resultEngine.winMethod),
          rangoRival: rangoRival,
          retuvoTitulo: cinturon == _Cinturon.retenido,
          eresCampeon: player.rank == 0,
        );
        if (situacion != null) await _ruedaDePrensa(situacion, opponent);
        if (!mounted) return;
      }

      for (final String aviso in avisos) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Tx(aviso), duration: const Duration(seconds: 5)));
      }

      // Uno a pantalla completa tras ganar; tras perder no, y en las primeras
      // peleas de la carrera tampoco.
      if (resultEngine.wonBy(player) && m.pausasVividas > kPausasSinAnuncios) {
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
  /// Objetivos cumplidos y deberes hechos: se cuentan como aviso del móvil.
  bool _avisarTemporada() {
    final m = widget.manager;
    // Con el tutorial delante no bajan avisos: se guardan para después.
    if (Tutorial.instancia.activo) return false;
    if (m.avisosDeTemporada.isEmpty) return false;
    final String texto = m.avisosDeTemporada.join('\n');
    m.avisosDeTemporada.clear();
    mostrarAvisoMovil(
      context,
      app: 'Agenda',
      icono: Icons.flag,
      color: AppColors.gold,
      texto: texto,
      alTocar: () => _abrirMovil(app: 'agenda'),
    );
    return true;
  }

  void _avisarNoticia() {
    final m = widget.manager;
    if (m.socialNewsFeed.isEmpty || Tutorial.instancia.activo) return;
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
    if (_paraEnElMomentoClave()) return;
    if (_selectedSubSkills.isEmpty) { return; }
    // Si no se puede, se dice por qué: antes el botón no hacía nada.
    final String? motivo = widget.manager.motivoParaNoEntrenar(_selectedSubSkills.toList());
    if (motivo != null) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Tx(motivo), duration: const Duration(seconds: 3)));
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
    if (skills.isEmpty || _paraEnElMomentoClave()) return;
    final String? motivo = camp ? null : m.motivoParaNoEntrenar(skills);
    if (motivo != null) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Tx(motivo), duration: const Duration(seconds: 3)));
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
    if (_paraEnElMomentoClave()) return;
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
    if (_paraEnElMomentoClave()) return;

    setState(() {
      // El tope de 40 es una red de seguridad: el camp más largo son 35.
      for (int i = 0; i < 40; i++) {
        if (m.isRetired) break;
        if (m.weeksUntilFight() <= 0) break;
        // Lo que no se salta: una pelea de los tuyos, la noche de tu evento.
        if (m.algoDeHoy != null) break;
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
    if (_paraEnElMomentoClave()) return;
    setState(() {
      widget.manager.restFighter();
      _checkInjuryCancelsFight();
    });
    _postActionChecks();
  }

  void _restInjury() {
    if (_paraEnElMomentoClave()) return;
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
      Tx(value,
          style: const TextStyle(
              color: MmaColors.textPrimary, fontWeight: FontWeight.w900, fontSize: 16.0)),
      const SizedBox(height: 2.0),
      Tx(label,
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
            Tx(label, style: TextStyle(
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
        if (!_avisarTemporada()) _avisarNoticia();
        _llevarAlMomentoClave();
      }
    });
  }

  // ── Lo que no se salta ──
  //
  // Aviso del jugador: "puede que al avanzar alguno de nuestros peleadores
  // pelee; eso no se puede saltar: que te lleve a la pantalla de la esquina.
  // Igual si hay velada mía". Antes, el avance siguiente lo resolvía solo
  // (tu ayudante a la esquina, la noche sin ti) aunque no lo hubieras visto.

  /// El día y el momento al que ya se te llevó solo, para no insistir.
  String _momentoLlevado = '';

  /// Antes de pasar el día: si hoy hay algo que no se salta, te lleva a ello
  /// y no avanza. Antes de tu pelea solo cuentan la noche y los tuyos.
  bool _paraEnElMomentoClave({bool antesDeTuPelea = false}) {
    final m = widget.manager;
    final AlgoDeHoy? mc = m.algoDeHoy;
    if (mc == null || m.pendingEvent != null) return false;
    if (mc == AlgoDeHoy.peleaPropia) {
      if (antesDeTuPelea) return false;
      if (_selectedIndex != 0) _onItemTapped(0);
      _avisarArriba(m.entrenando
          ? 'Hoy pelea ${m.currentFighter.name}: primero, el pesaje.'
          : 'Hoy peleas: primero, el pesaje.');
      return true;
    }
    _abrirMomentoClave(mc);
    return true;
  }

  /// Después de avanzar: si el día nuevo trae algo que no se salta, te lleva.
  void _llevarAlMomentoClave() {
    final m = widget.manager;
    final AlgoDeHoy? mc = m.algoDeHoy;
    if (mc == null || mc == AlgoDeHoy.peleaPropia || m.pendingEvent != null) return;
    // Con un resultado o una cláusula por leer, primero eso: el freno de los
    // botones de avanzar lleva luego al momento.
    if (_resultadoTexto.isNotEmpty || m.clausulaPendiente) return;
    final String marca = '${m.currentAbsWeek}-${mc.name}';
    if (marca == _momentoLlevado) return;
    _momentoLlevado = marca;
    _abrirMomentoClave(mc);
  }

  void _abrirMomentoClave(AlgoDeHoy mc) {
    if (mc == AlgoDeHoy.nocheDelEvento) {
      _vivirLaNocheDesdeElGimnasio();
    } else if (mc == AlgoDeHoy.peleaDelEstablo) {
      if (_selectedIndex != 0) _onItemTapped(0);
      _decidirLasEsquinasDeHoy();
    }
  }

  void _avisarArriba(String texto) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Tx(texto), duration: const Duration(seconds: 3)));
  }

  /// La noche de tu evento, pelea a pelea, desde el gimnasio.
  Future<void> _vivirLaNocheDesdeElGimnasio() async {
    final m = widget.manager;
    final NocheDelEvento? antes = m.ultimaNoche;
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => NocheScreen(manager: m)));
    await _autoSave();
    if (!mounted) return;
    setState(() {});
    if (!identical(antes, m.ultimaNoche) && ++m.pausasVividas > kPausasSinAnuncios) {
      await AdService.showInterstitialIfNeeded(context, probabilidad: kAnuncioTrasTuEvento);
    }
  }

  /// Las peleas de los tuyos que son hoy: a qué esquina vas. Se cierra sola
  /// cuando ya no queda ninguna por decidir.
  Future<void> _decidirLasEsquinasDeHoy() async {
    final m = widget.manager;
    if (m.peleasDelEstabloHoy.isEmpty) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.8),
          child: ListView(
            key: const Key('esquinasDeHoy'),
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            children: [
              Tx('Hoy pelean los tuyos', style: AppTheme.display(size: 21)),
              Tx('Antes de seguir, decide quién va a cada esquina.',
                  style: AppTheme.body(size: 12.5, color: AppColors.silver)),
              const SizedBox(height: 10),
              for (final p in m.peleasDelEstabloHoy) ...[
                OctaCard(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  border: (p.titulo ? AppColors.gold : AppColors.danger).withValues(alpha: 0.5),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Tx('${p.peleador} vs ${p.rival}',
                        style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w700)),
                    Tx('${_siglasDeLiga(p.liga)} · ${p.titulo ? traducir('Por el título') : traducir('a tres asaltos')}',
                        style: AppTheme.body(size: 12, color: AppColors.silver)),
                    if (!m.puedesIrALaEsquina(p))
                      Tx('Tu pupilo principal pelea hoy: a esta esquina va tu ayudante.',
                          style: AppTheme.body(size: 11.5, color: AppColors.muted)),
                    const SizedBox(height: 8),
                    Row(children: [
                      if (m.puedesIrALaEsquina(p)) ...[
                        Expanded(
                          child: CtaButton(
                            key: Key('hojaEsquina-${p.peleador}'),
                            label: 'Ir a su esquina',
                            height: 40,
                            onPressed: () {
                              Navigator.of(ctx).pop();
                              _irALaEsquinaDelEstablo(p).then((_) {
                                if (mounted) _decidirLasEsquinasDeHoy();
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: GhostButton(
                          key: Key('hojaAyudante-${p.peleador}'),
                          label: 'Que vaya tu ayudante',
                          height: 40,
                          onPressed: () async {
                            Navigator.of(ctx).pop();
                            final String r = m.resolverPeleaDelEstablo(p);
                            await _autoSave();
                            if (!mounted) return;
                            _recarga(() => _avisar(r));
                            _decidirLasEsquinasDeHoy();
                          },
                        ),
                      ),
                    ]),
                  ]),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ),
    );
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

  // Huevo de Pascua: los toques al octógono de la ficha (ver `_tocarEmblema`).
  int _toquesEmblema = 0;
  DateTime _ultimoToqueEmblema = DateTime(2000);

  /// Siete toques seguidos al octógono de la ficha abren el vestuario, una app
  /// escondida del móvil que desde entonces se queda.
  void _tocarEmblema() {
    final DateTime ahora = DateTime.now();
    if (ahora.difference(_ultimoToqueEmblema) > const Duration(milliseconds: 1500)) _toquesEmblema = 0;
    _ultimoToqueEmblema = ahora;
    _toquesEmblema++;
    Haptics.seleccion();
    if (_toquesEmblema < 7) return;
    _toquesEmblema = 0;
    sfx(Sfx.success);
    Haptics.exito();
    setState(() => widget.manager.encontrarVestuario());
    _abrirMovil(app: 'vestuario');
  }
  String _resultadoTitulo = '';

  void _resolveEvent({required bool optionA}) {
    final m = widget.manager;
    final String titulo = m.pendingEvent?.title ?? '';
    // El montaje de entrenamiento (huevos.dart) arranca con su música.
    if (optionA && m.pendingEvent?.epico == true) {
      sfx(Sfx.levelUp);
      Haptics.hito();
    }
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
      onA: () {
        setState(() {
          _resultadoTexto = '';
          _resultadoTitulo = '';
        });
        // Leído el resultado, lo que no se salta de hoy (la esquina de los
        // tuyos, la noche de tu evento).
        _llevarAlMomentoClave();
      },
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
    // Entrenando, la retirada del pupilo cierra una etapa: toca elegir otro.
    if (widget.manager.entrenador != null) {
      // El pupilo que se retira entra en el salón de la fama, como cualquiera.
      final hist = widget.manager.entrenador!.historial;
      if (hist.isNotEmpty && hist.last.fin == 'se retiró') {
        CareerLegacy.registrar(widget.manager.buildCareerSummary());
      }
      SaveGame.save(widget.manager);
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => ElegirPupiloScreen(manager: widget.manager)),
        (route) => false,
      );
      return;
    }
    final resumen = widget.manager.buildCareerSummary();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => RetirementScreen(resumen: resumen, manager: widget.manager)),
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
                    Tx(t('clockRunning'),
                        style: TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, 
                            color: MmaColors.bloodRed,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0)),
                    const SizedBox(height: 4),
                    Tx(aviso,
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
            const Tx('POTENCIAL', style: TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, 
                color: MmaColors.textSecondary, fontSize: 10,
                fontWeight: FontWeight.w900, letterSpacing: 1.0)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: ShapeDecoration(color: accent.withValues(alpha: 0.12), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: accent.withValues(alpha: 0.5)))),
              child: Tx(veredicto, style: TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, 
                  color: accent, fontSize: 10, fontWeight: FontWeight.w900,
                  letterSpacing: 1.0)),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(texto, style: const TextStyle(
                color: MmaColors.textSecondary, fontSize: 12, height: 1.45)),
            if (firme) ...[
              const SizedBox(height: 10),
              Row(children: [
                Icon(Icons.trending_up, color: accent, size: 13),
                const SizedBox(width: 7),
                Expanded(child: Tx(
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
                  '${traducir(Compras.vip ? 'Se salda la deuda y te quedan $saldo para seguir.' : 'Un anuncio salda la deuda y te deja $saldo para seguir.')}',
              opcionA: Compras.vip ? 'Recibir $rewardLabel' : 'VER ANUNCIO — RECIBIR $rewardLabel',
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
                // Entrenando, la segunda pestaña es tu establo, no la ficha de
                // un peleador: tú eres el entrenador.
                children: [
                  _tabInicio(),
                  widget.manager.entrenando ? _tabEstablo() : _tabPeleador(),
                  _tabGym(),
                  _tabRanking(),
                ],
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

  /// Las redes, como una red social de verdad: tu perfil con su cabecera, lo
  /// que dicen de ti y lo que se cuenta, en publicaciones sin cajas, con
  /// verificado, respuestas, reposts, me gusta y visualizaciones. Aviso del
  /// jugador: "que las apps se parezcan a las que imitan".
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
    final Color piel = AppTheme.skin.ink;

    Widget cabecera(String texto, {String? extra}) => Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: SocialColors.divisor))),
          child: Row(children: [
            Expanded(
              child: Tx(texto,
                  style: AppTheme.body(size: 17, color: SocialColors.texto, weight: FontWeight.w800)
                      .copyWith(fontStyle: FontStyle.normal)),
            ),
            if (extra != null) Text(extra, style: AppTheme.body(size: 12, color: SocialColors.secundario)),
          ]),
        );

    return ColoredBox(
      key: const Key('appRedes'),
      color: SocialColors.fondo,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // ── PERFIL ───────────────────────────────────────────
          SizedBox(
            height: 150,
            child: Stack(clipBehavior: Clip.none, children: [
              Container(
                height: 96,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [piel.withValues(alpha: 0.85), AppTheme.skin.primary.withValues(alpha: 0.35)]),
                ),
              ),
              Positioned(
                left: 14,
                top: 60,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(color: SocialColors.fondo, shape: BoxShape.circle),
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: piel.withValues(alpha: 0.25)),
                    alignment: Alignment.center,
                    child: Text(
                        f.name.split(' ').where((w) => w.isNotEmpty).take(2).map((w) => w[0]).join().toUpperCase(),
                        style: AppTheme.display(size: 28, color: piel)),
                  ),
                ),
              ),
              Positioned(
                right: 14,
                top: 106,
                child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(f.followerString,
                      style: AppTheme.body(size: 17, color: SocialColors.texto, weight: FontWeight.w800)),
                  Tx('seguidores', style: AppTheme.body(size: 11.5, color: SocialColors.secundario)),
                ]),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(
                  child: Tx(f.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(size: 18, color: SocialColors.texto, weight: FontWeight.w800)
                          .copyWith(fontStyle: FontStyle.normal)),
                ),
                if (f.socialMediaFollowers >= 100000) ...[
                  const SizedBox(width: 4),
                  const Icon(Icons.verified, size: 18, color: SocialColors.azul),
                ],
              ]),
              Text(playerHandle, style: AppTheme.body(size: 13, color: SocialColors.secundario)),
            ]),
          ),

          // ── ACCIONES PRE-PELEA (solo si hay rival programado) ────
          if (hasFight)
            Container(
              margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              decoration: BoxDecoration(color: SocialColors.tarjeta, borderRadius: BorderRadius.circular(14)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.sports_mma, color: SocialColors.rosa, size: 15),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Tx('vs ${m.scheduledFight!.opponent.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(size: 13.5, color: SocialColors.texto, weight: FontWeight.w700)),
                  ),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: _socialActionButton(
                    label: alreadyTrashTalked ? 'TRASH TALK ✓' : 'TRASH TALK',
                    icon: Icons.whatshot,
                    color: SocialColors.rosa,
                    enabled: !alreadyTrashTalked && !alreadyRespectful,
                    // `doTrashTalk` ya publica el mensaje en el feed, que está
                    // justo debajo: el snackbar solo repetía lo mismo tapándolo.
                    onTap: () => setState(() => m.doTrashTalk()),
                  )),
                  const SizedBox(width: 8),
                  Expanded(child: _socialActionButton(
                    label: alreadyRespectful ? 'RESPETAR ✓' : 'RESPETAR',
                    icon: Icons.handshake_outlined,
                    color: SocialColors.azul,
                    enabled: !alreadyTrashTalked && !alreadyRespectful,
                    onTap: () => setState(() => m.beRespectful()),
                  )),
                ]),
                if (alreadyTrashTalked || alreadyRespectful)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Tx(
                      alreadyTrashTalked ? 'Has retado al rival. Los medios te observan.' : 'Has mostrado respeto. La clase suma puntos.',
                      style: AppTheme.body(size: 12, color: SocialColors.secundario),
                    ),
                  ),
              ]),
            ),

          // Aquí iba el bloque de PUBLICAR con cuatro frases hechas. Fuera: el
          // jugador no quiere poder publicar ni responder nada. Las redes son
          // una ventana a lo que se dice de él, no una herramienta más.

          // ── LO QUE DICEN DE TI ────────────────────────────────
          if (pendingMentions.isNotEmpty) ...[
            cabecera(t('theyTalk')),
            ...pendingMentions.take(4).map(_buildFeedPostCard),
          ],

          // ── FEED ─────────────────────────────────────────────
          cabecera('Actualidad', extra: '${otrosPosts.length} posts'),
          if (otrosPosts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(child: Tx(t('noFeed'), style: AppTheme.body(size: 13, color: SocialColors.secundario))),
            )
          else
            ...otrosPosts.map(_buildFeedPostCard),
        ],
      ),
    );
  }

  Widget _socialActionButton({
    required String label, required IconData icon,
    required Color color, required bool enabled, required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: enabled ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: enabled ? color : SocialColors.divisor),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: enabled ? Colors.white : SocialColors.secundario, size: 15),
          const SizedBox(width: 6),
          Flexible(
            child: Tx(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 12.5, color: enabled ? Colors.white : SocialColors.secundario, weight: FontWeight.w800)
                    .copyWith(fontStyle: FontStyle.normal)),
          ),
        ]),
      ),
    );
  }

  /// Una publicación: avatar, nombre (con verificado si es una cuenta grande),
  /// usuario y hora, el texto y la fila de respuestas, reposts, me gusta y
  /// visualizaciones. Las cifras salen de los me gusta, no del azar.
  Widget _buildFeedPostCard(SocialPost post) {
    final String ini = post.author.isNotEmpty ? post.author[0].toUpperCase() : '?';
    final Color c = post.isPlayer ? AppTheme.skin.ink : ChatColors.deNombre(post.author);
    final bool verificado = post.isPlayer
        ? widget.manager.currentFighter.socialMediaFollowers >= 100000
        : (post.likes >= 400 || post.handle.startsWith('@') && kMedios.any((x) => x.handle == post.handle));
    String cifra(int n) => n >= 1000000
        ? '${(n / 1000000).toStringAsFixed(1)}M'
        : n >= 1000
            ? '${(n / 1000).toStringAsFixed(1)}K'
            : '$n';
    Widget accion(IconData i, int n, {Color color = SocialColors.secundario}) => Expanded(
          child: Row(children: [
            Icon(i, size: 16, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(cifra(n),
                  maxLines: 1, overflow: TextOverflow.clip, style: AppTheme.body(size: 12, color: color)),
            ),
          ]),
        );
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: SocialColors.divisor))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (post.isHighlight)
          Padding(
            padding: const EdgeInsets.only(left: 30, bottom: 4),
            child: Row(children: [
              const Icon(Icons.trending_up, size: 13, color: SocialColors.secundario),
              const SizedBox(width: 6),
              Tx('Viral', style: AppTheme.body(size: 12, color: SocialColors.secundario, weight: FontWeight.w700)),
            ]),
          ),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(shape: BoxShape.circle, color: c.withValues(alpha: 0.22)),
            alignment: Alignment.center,
            child: Text(ini, style: AppTheme.body(size: 16, color: c, weight: FontWeight.w800).copyWith(fontStyle: FontStyle.normal)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(
                  child: Tx(post.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(size: 14, color: SocialColors.texto, weight: FontWeight.w800)
                          .copyWith(fontStyle: FontStyle.normal)),
                ),
                if (verificado) ...[
                  const SizedBox(width: 3),
                  const Icon(Icons.verified, size: 15, color: SocialColors.azul),
                ],
                const SizedBox(width: 4),
                Flexible(
                  child: Text(post.handle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(size: 13, color: SocialColors.secundario)),
                ),
                Text(' · ${traducir(post.timeLabel)}', style: AppTheme.body(size: 13, color: SocialColors.secundario)),
              ]),
              const SizedBox(height: 2),
              Tx(post.content, style: AppTheme.body(size: 14.5, color: SocialColors.texto, height: 1.35)),
              const SizedBox(height: 8),
              Row(children: [
                accion(Icons.chat_bubble_outline, post.likes ~/ 14 + post.retweets ~/ 3),
                accion(Icons.repeat, post.retweets, color: post.isHighlight ? SocialColors.verde : SocialColors.secundario),
                accion(post.isHighlight ? Icons.favorite : Icons.favorite_border, post.likes,
                    color: post.isHighlight ? SocialColors.rosa : SocialColors.secundario),
                accion(Icons.bar_chart, post.likes * 38 + post.retweets * 120),
              ]),
            ]),
          ),
        ]),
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
                    Tx(rival.name.toUpperCase(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.display(size: 20)),
                    // 70 peleadores de la base no tienen apodo: sin esto
                    // les sale un par de comillas vacías bajo el nombre.
                    if (rival.nickname.trim().isNotEmpty)
                      Tx('"${rival.nickname}"', style: AppTheme.body(size: 12.5, color: AppColors.muted)),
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
                    child: Tx(_getRivalTacticalAdvice(rival, widget.manager.currentFighter),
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
          child: Tx(label, style: AppTheme.body(size: 12.5, color: AppColors.muted)),
        ),
        Expanded(
          child: Tx(value, style: AppTheme.body(size: 12.5, color: AppColors.text, weight: FontWeight.w500)),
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

    // Lo que miran las marcas, arriba: seguidores, tirón y prensa.
    Widget dato(String valor, String texto, IconData icono) => Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
            decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(10)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(icono, size: 15, color: AppColors.gold),
              const SizedBox(height: 4),
              Text(valor, style: AppTheme.stat(size: 16, color: AppColors.text)),
              Tx(texto, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 10.5, color: AppColors.muted)),
            ]),
          ),
        );
    return _buildBusinessSection(
      title: 'PATROCINADORES',
      sectionIcon: Icons.attach_money,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Tx('Tu valor para las marcas', style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w800)),
        const SizedBox(height: 6),
        Row(children: [
          dato(m.currentFighter.followerString, 'seguidores', Icons.groups),
          const SizedBox(width: 6),
          dato('${m.tiron}', 'tirón', Icons.local_fire_department),
          const SizedBox(width: 6),
          dato('${m.pressRating}', 'prensa', Icons.newspaper),
        ]),
        const SizedBox(height: 12),

        // Ingresos totales
        if (m.activeSponsors.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: ShapeDecoration(color: AppColors.gold.withValues(alpha: 0.08), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: AppColors.gold.withValues(alpha: 0.25)))),
            child: Row(children: [
              const Icon(Icons.payments, color: AppColors.gold, size: 16),
              const SizedBox(width: 8),
              Tx(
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
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: ShapeDecoration(color: Colors.white.withValues(alpha: 0.02), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: Colors.white.withValues(alpha: 0.08)))),
              child: Row(children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                  ),
                  child: const Icon(Icons.add, color: MmaColors.textMuted, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tx('Hueco ${si + 1} libre', style: AppTheme.body(size: 13, color: AppColors.chalk, weight: FontWeight.w700)),
                    Tx('Las marcas llegan con victorias, seguidores y tirón.',
                        style: AppTheme.body(size: 11.5, color: AppColors.muted)),
                  ]),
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
                Expanded(child: Tx('NUEVA OFERTA: ${newOffer.sponsor.name}',
                    style: const TextStyle(color: MmaColors.textPrimary,
                        fontWeight: FontWeight.w900, fontSize: 13))),
              ]),
              const SizedBox(height: 4),
              Tx(newOffer.pitch, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11)),
              const SizedBox(height: 4),
              Tx('+\$${newOffer.sponsor.monthlyIncome}/mes base',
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
          // El logo de la marca: sus iniciales en su color.
          Container(
            width: 38,
            height: 38,
            margin: const EdgeInsets.only(right: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              gradient: LinearGradient(colors: [
                HSLColor.fromAHSL(1, (contract.sponsor.name.hashCode.abs() % 360).toDouble(), 0.6, 0.45).toColor(),
                HSLColor.fromAHSL(1, (contract.sponsor.name.hashCode.abs() % 360).toDouble(), 0.6, 0.25).toColor(),
              ]),
            ),
            child: Text(
                contract.sponsor.name.split(' ').where((w) => w.isNotEmpty).take(2).map((w) => w[0]).join().toUpperCase(),
                style: AppTheme.display(size: 16, color: Colors.white)),
          ),
          Expanded(child: Tx(contract.sponsor.name,
              style: const TextStyle(color: MmaColors.textPrimary,
                  fontWeight: FontWeight.w900, fontSize: 13))),
          Tx('\$${widget.manager.contractActualIncome(contract)}/mes',
              style: const TextStyle(color: AppColors.gold,
                  fontSize: 12, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 4),
        Tx('Quedan ${contract.monthsRemaining} mes(es)  ·  ${contract.durationLabel}',
            style: TextStyle(
                color: contract.isExpiring ? AppColors.gold : MmaColors.textMuted,
                fontSize: 11)),
        // La letra pequeña (lib/clausulas.dart).
        for (final c in contract.clausulas)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(
                  tonoDeClausula(c.tipo) > 0
                      ? Icons.add_circle_outline
                      : (tonoDeClausula(c.tipo) < 0 ? Icons.error_outline : Icons.schedule),
                  size: 13,
                  color: tonoDeClausula(c.tipo) > 0
                      ? AppColors.success
                      : (tonoDeClausula(c.tipo) < 0 ? AppColors.warning : AppColors.muted)),
              const SizedBox(width: 6),
              Expanded(
                child: Tx(textoDeClausula(c, contract.categoria),
                    style: AppTheme.body(size: 11, color: AppColors.chalk)),
              ),
            ]),
          ),
        if (renewal != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: ShapeDecoration(color: AppColors.gold.withValues(alpha: 0.08), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: AppColors.gold.withValues(alpha: 0.3)))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(t('renewalOffer'),
                  style: TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, color: AppColors.gold,
                      fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
              const SizedBox(height: 4),
              Tx(renewal.pitch,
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
              label: Tx(t('terminate'),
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
                Expanded(child: Tx(agent.name, style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900, fontSize: 13))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: MmaColors.cyberCyan.withValues(alpha:0.15), borderRadius: BorderRadius.circular(2)),
                  child: Tx(agent.tier.toUpperCase(), style: const TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, color: MmaColors.cyberCyan, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
                ),
              ]),
              const SizedBox(height: 6),
              Tx(agent.description, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11, height: 1.4)),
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
                  child: Tx('️ Contrato a punto de expirar', style: TextStyle(color: AppColors.gold, fontSize: 11)),
                ),
            ]),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              icon: const Icon(Icons.person_remove, color: MmaColors.bloodRed, size: 13),
              label: Tx(t('terminate'), style: TextStyle(color: MmaColors.bloodRed, fontSize: 11)),
              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
              onPressed: () => setState(() {
                final msg = m.fireAgent();
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: MmaColors.bgCard,
          shape: CorteBorder(cut: AppCut.button, side: const BorderSide(color: MmaColors.bloodRed, width: 1)),
          content: Tx(msg, style: const TextStyle(color: MmaColors.bloodRed, fontWeight: FontWeight.w700))));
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
              Expanded(child: Tx(t('noManager'), style: TextStyle(color: MmaColors.textMuted, fontSize: 12, fontStyle: FontStyle.italic))),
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
                Expanded(child: Tx('OFERTA: ${offer.agent.name}', style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900, fontSize: 13))),
              ]),
              const SizedBox(height: 4),
              Tx(offer.pitch, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11, fontStyle: FontStyle.italic)),
              const SizedBox(height: 6),
              Tx('${offer.agent.feePercentage}% comisión  ·  +${offer.agent.reputationBonus} rep  ·  ${offer.proposedMonths} meses',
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
          content: Tx(msg, style: const TextStyle(color: MmaColors.cyberCyan, fontWeight: FontWeight.w700))));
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
              child: Tx('${gym.name}  —  \$${gym.monthlyCost}/mes',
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
          Expanded(child: Tx(gym.name, style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w900, fontSize: 14))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: AppColors.gold.withValues(alpha:0.2), borderRadius: BorderRadius.circular(2)),
            child: Tx('NIV ${gym.level}', style: const TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, color: AppColors.gold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
          ),
        ]),
        const SizedBox(height: 4),
        Tx(gym.levelLabel, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11), overflow: TextOverflow.ellipsis, maxLines: 1),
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
                Tx(gym.name, style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w900, fontSize: 13)),
                Tx('NIV ${gym.level}  ·  \$${gym.totalMonthlyCost}/mes  ·  ${gym.coaches.length} coach  ·  ${gym.facilities.length} equipos',
                    style: const TextStyle(color: MmaColors.textMuted, fontSize: 10)),
              ])
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(t('myOwnGym'), style: TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, color: MmaColors.textSecondary, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 0.8)),
                Tx('Construye tu propia academia. Necesitas \$1,000,000.', style: TextStyle(color: MmaColors.textMuted, fontSize: 10)),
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
            Tx(t('myOwnGym'), style: TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, color: AppColors.gold, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
          ]),
          const SizedBox(height: 8),
          const Tx('Construye tu propio centro de entrenamiento. Contrata entrenadores, instala equipamiento de élite y crea las mejores condiciones posibles.',
              style: TextStyle(color: MmaColors.textSecondary, fontSize: 12, height: 1.5)),
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.attach_money, color: AppColors.gold, size: 14),
            const SizedBox(width: 4),
            Tx('Inversión inicial: \$${Manager.playerGymBuildCost}', style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 13)),
          ]),
          const SizedBox(height: 4),
          Tx('Tu dinero actual: \$${m.money}', style: TextStyle(color: m.money >= Manager.playerGymBuildCost ? MmaColors.cyberCyan : MmaColors.bloodRed, fontSize: 12)),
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
        Tx(gym.name, style: const TextStyle(color: AppColors.gold, fontSize: 14, fontWeight: FontWeight.w900)),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(color: AppColors.gold.withValues(alpha:0.15), borderRadius: BorderRadius.circular(2)),
          child: Tx('NIV ${gym.level}', style: const TextStyle(color: AppColors.gold, fontSize: 10, fontWeight: FontWeight.w900)),
        ),
      ]),
      const SizedBox(height: 2),
      Tx(gym.levelLabel, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11), overflow: TextOverflow.ellipsis, maxLines: 1),
      // Huevo de Pascua: el lema de la pared.
      if (esCobraKai(gym.name))
        Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Tx('«$kLemaCobraKai»',
              style: AppTheme.display(size: 13, color: AppColors.danger, spacing: 1)),
        ),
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
                    content: Tx(msg, style: const TextStyle(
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
                          content: Tx(t('notEnoughEvenDiscount'),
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
                        content: Tx('Gym mejorado con 20% de descuento (\$$discCost)',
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
                    Tx(Compras.vip ? '20% de descuento' : t('watchAd20'),
                        style: TextStyle(color: MmaColors.bloodRed, fontSize: 11,
                            fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                  ]),
                ),
              ),
            ]),
          );
        }),
      Row(children: [
        const Tx('ENTRENADORES', style: TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, color: MmaColors.textMuted, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
        const Spacer(),
        TextButton.icon(
          icon: const Icon(Icons.add, color: MmaColors.bloodRed, size: 14),
          label: Tx(t('hire'), style: TextStyle(color: MmaColors.bloodRed, fontSize: 11)),
          style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2)),
          onPressed: () => _showHireCoachDialog(m, onChanged: onChanged),
        ),
      ]),
      const SizedBox(height: 6),
      if (gym.coaches.isEmpty)
        Tx(t('noCoaches'), style: TextStyle(color: MmaColors.textMuted, fontSize: 11, fontStyle: FontStyle.italic))
      else
        ...gym.coaches.map((coach) => Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: ShapeDecoration(color: Colors.blue.withValues(alpha:0.06), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: MmaColors.bloodRed.withValues(alpha:0.2)))),
          child: Row(children: [
            const Icon(Icons.person, color: MmaColors.bloodRed, size: 14),
            const SizedBox(width: 8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(coach.name, style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 12)),
              Tx('${coach.role}  ·  ${coach.qualityStars}  ·  \$${coach.monthlySalary}/mes', style: const TextStyle(color: MmaColors.textMuted, fontSize: 10)),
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
        const Tx('INSTALACIONES', style: TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, color: MmaColors.textMuted, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
        const Spacer(),
        TextButton.icon(
          icon: const Icon(Icons.add, color: MmaColors.cyberCyan, size: 14),
          label: Tx(t('install'), style: TextStyle(color: MmaColors.cyberCyan, fontSize: 11)),
          style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2)),
          onPressed: () => _showInstallFacilityDialog(m, onChanged: onChanged),
        ),
      ]),
      const SizedBox(height: 6),
      if (gym.facilities.isEmpty)
        Tx(t('noGear'), style: TextStyle(color: MmaColors.textMuted, fontSize: 11, fontStyle: FontStyle.italic))
      else
        Wrap(spacing: 6, runSpacing: 6, children: gym.facilities.map((f) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: ShapeDecoration(color: MmaColors.cyberCyan.withValues(alpha:0.06), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: MmaColors.cyberCyan.withValues(alpha:0.2)))),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(facilityIconData(f.icon), color: MmaColors.cyberCyan, size: 12),
            const SizedBox(width: 4),
            Tx(f.name, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11)),
          ]),
        )).toList()),
    ]);
  }

  Widget _buildGymStat(String label, String value, IconData icon, Color color) {
    return Column(children: [
      Icon(icon, color: color, size: 14),
      const SizedBox(height: 2),
      Tx(value, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w900)),
      Tx(label, style: const TextStyle(color: MmaColors.textMuted, fontSize: 9)),
    ]);
  }

  void _showBuildGymDialog(Manager m, {VoidCallback? onChanged}) {
    final ctrl = TextEditingController(text: '${m.currentFighter.name} MMA Academy');
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Tx(t('buildMyGym'), style: TextStyle(color: MmaColors.electricYellow, fontWeight: FontWeight.w900)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Tx(t('gymNameAsk'), style: TextStyle(color: MmaColors.textSecondary, fontSize: 13)),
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
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Tx('CANCELAR', style: TextStyle(color: MmaColors.textMuted))),
        CtaButton(label: 'CONSTRUIR', onPressed: () {
            Navigator.pop(ctx);
            setState(() {
              final msg = m.buildPlayerGym(ctrl.text.trim().isEmpty ? '${m.currentFighter.name} Academy' : ctrl.text.trim());
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF1E1608),
          shape: CorteBorder(cut: AppCut.button, side: const BorderSide(color: AppColors.gold, width: 1)),
          content: Tx(msg, style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700))));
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
      title: Tx(t('hireCoach'), style: TextStyle(color: MmaColors.bloodRed, fontWeight: FontWeight.w900)),
      content: SizedBox(width: double.maxFinite,
        child: eligible.isEmpty
            ? Tx(t('noCoachesLevel'), style: TextStyle(color: MmaColors.textSecondary))
            : ListView.builder(shrinkWrap: true, itemCount: eligible.length, itemBuilder: (_, i) {
                final c = eligible[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: ShapeDecoration(color: MmaColors.bgCard, shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: MmaColors.borderDark))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Tx(c.name, style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900, fontSize: 13))),
                      Tx(c.qualityStars, style: const TextStyle(color: AppColors.gold, fontSize: 12)),
                    ]),
                    Tx('${c.role}  ·  \$${c.monthlySalary}/mes', style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11)),
                    Tx(c.description, style: const TextStyle(color: MmaColors.textMuted, fontSize: 11, height: 1.3)),
                    const SizedBox(height: 6),
                    SizedBox(width: double.infinity, child: CtaButton(label: 'CONTRATAR', onPressed: () { Navigator.pop(ctx); setState(() { final msg = m.hireCoach(c); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Tx(msg), backgroundColor: MmaColors.bloodRed)); }); onChanged?.call(); })),
                  ]),
                );
              }),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Tx('CERRAR', style: TextStyle(color: MmaColors.textMuted)))],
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
        title: Tx(t('installGear'), style: TextStyle(color: MmaColors.cyberCyan, fontWeight: FontWeight.w900)),
        content: SizedBox(width: double.maxFinite, child: Column(mainAxisSize: MainAxisSize.min, children: [
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: List.generate(cats.length, (i) =>
            GestureDetector(onTap: () => setSt(() => catIdx = i), child: Container(
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: ShapeDecoration(color: catIdx==i ? MmaColors.cyberCyan.withValues(alpha:0.15) : Colors.transparent, shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: catIdx==i ? MmaColors.cyberCyan : MmaColors.textMuted))),
              child: Tx(cats[i], style: TextStyle(color: catIdx==i ? MmaColors.cyberCyan : MmaColors.textMuted, fontSize: 11, fontWeight: FontWeight.w700)),
            ))
          ))),
          const SizedBox(height: 12),
          ConstrainedBox(constraints: const BoxConstraints(maxHeight: 300), child: filtered.isEmpty
              ? Tx(t('allInstalled'), style: TextStyle(color: MmaColors.textMuted))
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
                        Tx(f.name, style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900, fontSize: 13)),
                      ]),
                      Tx(f.description, style: const TextStyle(color: MmaColors.textMuted, fontSize: 11, height: 1.3)),
                      Tx('\$${f.cost}  ·  Mant: \$${f.monthlyMaintenance}/mes', style: TextStyle(color: canAfford ? AppColors.gold : MmaColors.bloodRed, fontSize: 11, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      SizedBox(width: double.infinity, child: CtaButton(label: canAfford ? 'INSTALAR' : 'FONDOS INSUFICIENTES', onPressed: canAfford ? () { Navigator.pop(ctx); setState(() { final msg = m.installFacility(f); ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: MmaColors.bgCard,
          shape: CorteBorder(cut: AppCut.button, side: const BorderSide(color: MmaColors.cyberCyan, width: 1)),
          content: Tx(msg, style: const TextStyle(color: MmaColors.cyberCyan, fontWeight: FontWeight.w700)))); }); onChanged?.call(); } : null)),
                    ]),
                  );
                })),
        ])),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Tx('CERRAR', style: TextStyle(color: MmaColors.textMuted)))],
      );
    }));
  }

  // ── AGENT SECTION ─────────────────────────────────────────────────────────

}

// ═══════════════════════════════════════════════════════════════════════════
// WIDGET: TUTORIAL / GUÍA DEL JUEGO
// ═══════════════════════════════════════════════════════════════════════════
class _TutorialSheet extends StatefulWidget {
  /// Entrenando, la guía empieza por lo del entrenador.
  final bool entrenador;

  const _TutorialSheet({this.entrenador = false});
  @override
  State<_TutorialSheet> createState() => _TutorialSheetState();
}

class _TutorialSheetState extends State<_TutorialSheet> {
  int _section = 0;

  /// La guía de quien pelea.
  static const List<Map<String, dynamic>> _sections = [
    {
      'icon': Icons.sports_mma,
      'title': 'VISIÓN GENERAL',
      'items': [
        ('Objetivo', 'Empieza en el IMAF World Amateur Championship (torneo de 3 peleas). Gana las 3 y serás Campeón Mundial Amateur. Luego escala por la AFL, la WOW y más hasta la UFA.'),
        ('Tiempo', 'Cada avance son 2 días. Entrena, descansa, acepta peleas y gestiona contratos. Un mes tiene 30 días: planifica bien.'),
        ('Dinero', 'Necesitas dinero para el gimnasio, la esquina, los sparrings y los campamentos. La bolsa de cada pelea es tu principal ingreso; con tirón con el público, también la taquilla.'),
        ('Reputación', 'Sube ganando peleas. Cuanta más reputación, mejores ligas te ofrecen contrato.'),
        ('Cuatro maneras de jugar', 'Peleador, entrenador, promotor o mánager: los cuatro desde Nueva partida. Y al retirarte puedes seguir como entrenador, comentarista, promotor y mánager, todo a la vez.'),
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
      'icon': Icons.stadium,
      'title': 'LA NOCHE DE LA PELEA',
      'items': [
        ('La cartelera', 'Cada noche tiene nombre y cada pelea su sitio: estelar, coestelar, cartel principal o preliminares. Cuanto más arriba, más se mueve tu tirón con el público, para bien y para mal.'),
        ('El informe del rival', 'Toca el cartel para ver cómo gana, cómo ha perdido, su forma, quién lleva su esquina y el choque de estilos con el tuyo. Los expertos de los medios dicen quién creen que gana.'),
        ('Cómo llegas', 'El cansancio del día de la pelea cuenta: fresco sales mejor y pasado de vueltas, bastante peor. Afloja los últimos días.'),
        ('El vestuario y el descanso', 'Antes de la campana y entre asaltos eliges qué hacer: respirar, ir a por él, no arriesgar o el ajuste de tu esquina. Tu esquina te sugiere uno.'),
        ('La nota', 'Cada actuación lleva nota del 1 al 10: ataque, defensa, control y cómo acabó. Las notas altas suben tu tirón y pueden darte el premio al peleador del mes.'),
        ('La entrevista', 'Tras ganar, el micrófono es tuyo: dar las gracias, pedir a un rival por su nombre o calentar al público.'),
        ('La noche después', 'Celebrarlo o descansar; si pierdes, ver el vídeo o desconectar. También cuenta.'),
      ],
    },
    {
      'icon': Icons.emoji_events,
      'title': 'EL CINTURÓN',
      'items': [
        ('Se escala peleando', 'Entras sin clasificar. Cada victoria te sube puestos; cada derrota te baja. Las ligas de entrada (AFL) no reparten título.'),
        ('La oportunidad llega arriba', 'Metido en el top 3 y viniendo de ganar, la promotora empieza a ofrecerte al campeón.'),
        ('Defender cuenta', 'Ganar el cinturón es media historia. Cada defensa pesa en tu legado mucho más que una victoria normal.'),
        ('Los récords', 'Cada promotora tiene su libro de récords (más victorias, KO, sumisiones). Batir uno es noticia y da reputación. Lo ves en Ranking.'),
      ],
    },
    {
      'icon': Icons.flag,
      'title': 'TU TEMPORADA',
      'items': [
        ('Objetivos del año', 'Cada año tu equipo se marca tres objetivos según dónde estás. Cumplirlos paga; fallarlos al cerrar el año pesa en la moral. Los ves en Inicio y en la Agenda.'),
        ('Deberes', 'Tras cada pelea, la esquina te dice qué falló. Entrenar esas habilidades rinde más unas semanas; con cuatro sesiones, la lección se queda.'),
        ('Campamento fuera', 'Con una pelea firmada puedes irte a prepararla a Tailandia, Daguestán, Brasil o la altura. Se entrena mejor lo de allí, pero cuesta y cansa.'),
        ('Tu historia', 'Tu carrera queda en una línea del tiempo en la ficha: el debut, el primer KO, los cinturones, los récords.'),
        ('Mensajes', 'Tu madre, tu entrenador, tu agente o el rival te escriben según lo que pasa. Los tienes en el móvil.'),
      ],
    },
    {
      'icon': Icons.favorite,
      'title': 'FUERA DE LA JAULA',
      'items': [
        ('Tu vida', 'Conocer a alguien, irse a vivir juntos, la boda, los hijos. Cada paso es una decisión, y una vida de campamentos pesa en casa: vigila la tensión en la ficha.'),
        ('Apadrinar', 'Con galones puedes apadrinar a un chaval de tu gimnasio. Mejora contigo y, el día que te retires, querrá que le entrenes.'),
        ('Leyendas de visita', 'A veces un campeón retirado pasa por tu gimnasio y ofrece una semana de su especialidad, pagando.'),
        ('Galas benéficas', 'Te pueden invitar a una exhibición benéfica: público y moral, a cambio de algo de cansancio.'),
      ],
    },
    {
      'icon': Icons.explore,
      'title': 'TU CARRERA, A FONDO',
      'items': [
        ('Tu golpe de firma', 'Acaba tres peleas con la misma arma (un cruzado, una patada alta, un mataleón) y será tu firma: la buscas más y hace más daño. Los rivales la conocen: sale en su informe.'),
        ('Te estudian', 'Si siempre ganas igual, los rivales lo preparan y llegas algo peor. Un plan de pelea que no esperan te da ventaja. Lo ves en la ficha y al elegir el plan.'),
        ('Las grandes noches', 'Estelares, títulos y estadios llenos pesan: sin rodaje, los nervios gastan aire y precisión en los primeros asaltos. Cada noche grande que pasas te curte; un psicólogo ayuda.'),
        ('La letra pequeña', 'Los patrocinios traen cláusulas: primas por ganar o acabar la pelea, rebajas si pierdes, exclusividad, publicaciones, actos y una cláusula moral. Léelas antes de firmar.'),
        ('Torneos de grappling', 'Si tu suelo lo vale, te invitarán (o podrás apuntarte) a torneos de jiu-jitsu y grappling: medallas, nombre y algo de cansancio.'),
        ('Tu base', 'Desde Gimnasio puedes mudarte a Las Vegas, Phuket, Majachkala, Río, Dubái, Madrid o Londres: cambian los impuestos, el coste de vida y lo que mejor se entrena allí. Tras un año, aquel público te siente suyo.'),
        ('Tu equipo técnico', 'Tu entrenador y tu esquina tienen carácter y lealtad: piden subidas, chocan entre ellos y otros gimnasios intentan llevárselos. Unidos entrenan mejor. Lo ves en la app Esquina.'),
        ('Rivalidades', 'Las peleas duras, las ruedas de prensa y los encontronazos calientan una rivalidad. Con calor la pelea vende más y es una guerra; el de más calor es tu némesis. Si no pasa nada, se enfría.'),
        ('Un mundo que se mueve', 'Con el mercado vivo (opciones avanzadas al crear la partida), las promotoras quiebran, se compran, se fusionan y se roban peleadores. Lo ves en Ranking.'),
        ('Tu partida, a tu manera', 'En las opciones avanzadas eliges también cuántas lesiones y eventos hay, si la economía es generosa, si hay tentaciones y si la carrera dura unos años más.'),
      ],
    },
    {
      'icon': Icons.smartphone,
      'title': 'EL MÓVIL',
      'items': [
        ('Tu carrera, en el bolsillo', 'Mensajes, noticias, redes, patrocinios, banco, contrato, agente, esquina, negocios, clínica, agenda y logros viven en el móvil. El botón central de la barra lo abre.'),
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
        ('Después de la jaula', 'Al retirarte puedes entrenar, sentarte en la mesa de comentaristas, montar tu propia promotora y ser mánager de otros, todo a la vez. O esperar a que alguien te llame para volver.'),
        ('Tu promotora', 'Es una empresa con su caja: de ella salen bolsas, recinto, producción, oficina, tu equipo y tu sueldo. Montas tú los carteles o contratas a un matchmaker que los propone u organiza solo. Tu establo y tus representados pueden pelear en ella.'),
        ('Mánager y ojeador', 'Representas a peleadores y te llevas una comisión de cada bolsa. Viajas a ojear promesas y les buscas promotoras mejores; si no pelean en ocho meses, se van.'),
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
        ('Fight IQ: la clave de todo', 'Sale de Movimiento, Trabajo de Guardia, Def. Sumisión y Def. Clinch. Y no es un stat más: cuanta más visión de pelea tienes, más rápido aprendes todo lo demás.'),
        ('Gimnasio', 'El gimnasio multiplica la velocidad de mejora. El Gimnasio Local es lento. El American Elite Team es el más rápido pero carísimo.'),
        ('La fatiga se paga', 'Entrenar reventado rinde mucho menos: al 50% de fatiga pierdes casi el 40% de lo que sacarías fresco. Y llegar cansado a la pelea, también se paga.'),
        ('Tu techo', 'Cada carrera nace con un talento y un límite distintos. Se descubre jugando, en el informe de los ojeadores.'),
      ],
    },
    {
      'icon': Icons.groups,
      'title': 'SPARRING PARTNERS',
      'items': [
        ('Qué son', 'Sparrings de pago que vienen a tu camp y suben varias subhabilidades a la vez. Solo disponibles cuando tienes una pelea programada.'),
        ('Calidad', 'Nivel 1-2: mejoran lo básico y son baratos. Nivel 3-4: mejoran varias skills de golpe. Nivel 5 (Campeón Mundial): el mejor boost posible.'),
        ('Especialización', 'Cada sparring tiene especialidad: Striking, Grappling, BJJ o MMA Completo. Elige según tu siguiente rival.'),
        ('Tus compañeros', 'La gente de tu gimnasio hace de sparring gratis. Si te ofrecen pelear con uno, puedes decir que no sin castigo.'),
        ('Riesgo', 'Los sparrings intensos pueden causar lesiones, especialmente si tu fatiga es alta. Descansa antes de sparrings duros.'),
      ],
    },
    {
      'icon': Icons.person_pin,
      'title': 'REPRESENTANTE',
      'items': [
        ('Sin agente', 'Negocias tú. Sin comisión pero sin ventajas. Las ligas mediocres tardan más en llamarte.'),
        ('Mánager Regional', '10% comisión. +15 reputación bonus. Abre puertas en ligas de nivel medio más rápido.'),
        ('Agencia Internacional', '15% comisión. +35 reputación bonus. Imprescindible para dar el salto a Europa y Asia.'),
        ('Súper Agente', '25% comisión. +60 reputación bonus. Las puertas de la UFA se abren solas. Solo para cuando ya estés en élite.'),
        ('Consejo', 'El bonus de reputación del agente se suma a tu reputación al calcular si una liga te hace oferta. Con buen agente, llegas antes a ligas altas.'),
      ],
    },
    {
      'icon': Icons.local_fire_department,
      'title': 'PELEAS Y TÁCTICA',
      'items': [
        ('Iniciativa', 'Quien tiene más Fight IQ, Striking y Cardio controla el ritmo. Es el factor más importante para dominar intercambios.'),
        ('Táctica: Distancia', 'Puntea y muévete. Reduce el daño recibido pero haces menos daño. Ideal si eres el peleador más técnico.'),
        ('Táctica: Presionar', 'Golpeas más duro pero consumes más cardio. Úsalo si tienes ventaja física clara.'),
        ('Táctica: Derribar', 'Llevas la pelea al suelo. Útil si tu grappling supera al rival. Mal si tiene mejor defensa de derribo.'),
        ('El plan de pelea', 'En el campamento eliges un plan contra el rival. Si ataca su punto débil y tienes con qué, llegas mejor; necesita días de trabajo.'),
        ('Esquina', 'Una buena esquina cura más entre asaltos, recupera cardio y hace que sus consejos rindan más.'),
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

  /// La guía de quien entrena: va delante de la general cuando eres entrenador.
  static const List<Map<String, dynamic>> _seccionesEntrenador = [
    {
      'icon': Icons.sports,
      'title': 'ERES EL ENTRENADOR',
      'items': [
        ('Tu papel', 'Ya no peleas tú: peleas a través de tu pupilo. Decides su entrenamiento, sus contratos y su campamento, y vas en su esquina.'),
        ('Lo que mejor enseñas', 'Tu especialidad (golpeo, lucha, sumisiones o preparación física) hace que tu pupilo la entrene más deprisa.'),
        ('En la pelea', 'Le dices qué hacer, en el vestuario y entre asaltos. Pero no siempre te hace caso: depende de cuánto se fíe de ti y de su disciplina.'),
        ('Tu sueldo', 'El gimnasio te paga cada mes, más cuantos más campeones haces. Puedes cobrar también dando seminarios.'),
      ],
    },
    {
      'icon': Icons.person,
      'title': 'TU PUPILO',
      'items': [
        ('La confianza', 'Sube con las victorias y los objetivos cumplidos; baja con las derrotas y el sobreentrenamiento. Por debajo de 30, buscará otro entrenador.'),
        ('Su carácter', 'Rebelde, disciplinado, showman o trabajador. Cada uno te hace caso a su manera y te pide cosas distintas.'),
        ('Lo que pide', 'Grabar el campamento, pelear ya, entrenar a su manera, planificar el año. Decir que sí o que no mueve su confianza.'),
        ('Su techo', 'No se ve exacto: es un rango que se estrecha cada mes que trabajáis juntos. Elegir pupilo es un riesgo.'),
        ('Si se va', 'Puedes dejarle ir o puede irse a otro gimnasio. No desaparece: sigue su carrera en el mundo.'),
      ],
    },
    {
      'icon': Icons.trending_up,
      'title': 'CRECER COMO ENTRENADOR',
      'items': [
        ('Experiencia', 'Suma con cada pelea dirigida, cada campeón, cada premio, cada pupilo, los objetivos cumplidos, las victorias de tu establo y los seminarios.'),
        ('Niveles y rangos', 'Ocho niveles: de ayudante a maestro. Cada nivel te da un método nuevo que aprender en la app Equipo.'),
        ('Los métodos', 'Lectura de rivales, gestión del peso, preparación física, psicología, esquina de élite, disciplina, ojeador y motivador. Elige los que encajan con tu manera de entrenar.'),
        ('Tu pasado', 'Si empezaste desde cero, quien fuiste cuenta: un ex campeón genera confianza antes y quien nunca peleó lee mejor las peleas.'),
      ],
    },
    {
      'icon': Icons.groups,
      'title': 'TU ESTABLO',
      'items': [
        ('Más gente', 'Además del pupilo puedes fichar promesas para tu establo, con cupo según tu nivel. Entrenan contigo, hacen de sparring y sus cinturones cuentan como tuyos.'),
        ('Tu esquina en sus peleas', 'Cuando la gente de tu establo pelea en el mundo, nota tu esquina; y te escribe después.'),
        ('El ojeo', 'Cada cuatro meses puedes viajar a ver torneos amateur y volver con las promesas que mejor pintan. Pintar no es ser.'),
        ('Tu escuela', 'Un pupilo que se retira contigo puede acabar entrenando a otros. Es parte de tu legado.'),
      ],
    },
    {
      'icon': Icons.compare_arrows,
      'title': 'TU NOMBRE',
      'items': [
        ('Duelos', 'Cada pelea de tu pupilo es un duelo contra el entrenador de enfrente. Llevas la cuenta en la app Equipo; ganar a uno de élite es noticia.'),
        ('Seminarios', 'Una vez al mes puedes dar un seminario: cobras según tu nombre y ganas oficio, pero tu pupilo entrena solo ese fin de semana.'),
        ('Premios', 'El entrenador del año sale de los campeones y las victorias. Hay logros propios de entrenador.'),
        ('Rivalidad entre gimnasios', 'Cruzarte una y otra vez con el mismo entrenador calienta la rivalidad entre las dos escuelas: esas peleas venden más y son más duras.'),
      ],
    },
    {
      'icon': Icons.flag_outlined,
      'title': 'EL FINAL DEL ENTRENADOR',
      'items': [
        ('La edad', 'Desde los 72 se empieza a hablar de tu relevo y a los 76 cuelgas la pizarra.'),
        ('Colgar la pizarra', 'También puedes dejarlo tú. Tu carrera de entrenador entra en el salón de la fama, con tus pupilos y tus campeones.'),
        ('Fuera del gimnasio', 'Mientras entrenas también puedes comentar, tener tu promotora y ser mánager: se llega desde Inicio y cada oficio sigue su curso con los meses. Al colgar la pizarra, la partida sigue con ellos.'),
      ],
    },
  ];

  List<Map<String, dynamic>> get _todas =>
      widget.entrenador ? [..._seccionesEntrenador, ..._sections] : _sections;

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> secciones = _todas;
    final section = secciones[_section.clamp(0, secciones.length - 1)];
    final items = section['items'] as List;
    final bool ultima = _section >= secciones.length - 1;
    final Color tinta = AppTheme.skin.ink;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SizedBox(
        height: 54,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
          itemCount: secciones.length,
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
                  child: Icon(secciones[i]['icon'] as IconData,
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
            Tx((section['title'] as String), style: AppTheme.display(size: 24)),
            const SizedBox(height: 10),
            for (final item in items.cast<(String, String)>())
              OctaCard(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(13),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Tx(item.$1, style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Tx(item.$2, style: AppTheme.body(size: 13, height: 1.5)),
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

/// La noche de boxeo contada: el cartel, los asaltos uno a uno y el veredicto.
class PantallaBoxeo extends StatelessWidget {
  final ResultadoBoxeo resultado;
  final Fighter rival;
  final Fighter yo;
  final String aviso;

  /// La noche: "UFA Boxing 6" o "Noche de boxeo".
  final String noche;

  const PantallaBoxeo(
      {required this.resultado, required this.rival, required this.yo, required this.aviso, this.noche = 'Noche de boxeo'});

  @override
  Widget build(BuildContext context) {
    final r = resultado;
    final Color color = r.empate ? AppColors.gold : (r.gano ? AppColors.success : AppColors.danger);
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: Tx('NOCHE DE BOXEO', style: AppTheme.display(size: 18)),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 20),
          children: [
            FightPoster(tu: yo, rival: rival, cabecera: '$noche  ·  12 asaltos  ·  Las Vegas'),
            const SizedBox(height: 12),
            OctaCard(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              border: color.withValues(alpha: 0.6),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Tx(r.empate ? 'EMPATE' : (r.gano ? 'VICTORIA' : 'DERROTA'),
                    style: AppTheme.display(size: 28, color: color)),
                Tx(r.antesDelLimite ? '${r.metodo}, asalto ${r.asalto}' : r.metodo,
                    style: AppTheme.body(size: 13, color: AppColors.text)),
                if (!r.antesDelLimite)
                  Tx('Tarjetas: ${r.tarjetas.map((t) => '${t.$1}-${t.$2}').join(', ')}',
                      style: AppTheme.body(size: 12, color: AppColors.muted)),
                const SizedBox(height: 8),
                Tx(aviso, style: AppTheme.body(size: 12.5, color: AppColors.chalk)),
              ]),
            ),
            const SizedBox(height: 12),
            for (final linea in r.asaltos)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Tx(linea, style: AppTheme.body(size: 12.5, color: AppColors.text)),
              ),
            const SizedBox(height: 16),
            CtaButton(label: 'Continuar', siguiente: true, onPressed: () => Navigator.of(context).pop()),
          ],
        ),
      ),
    );
  }
}

