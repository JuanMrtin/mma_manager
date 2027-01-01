import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderSliverFixedExtentBoxAdaptor;
import 'de_sparring.dart';
import 'widgets/extras_de_la_noche.dart';
import 'widgets/noche_de_deporte.dart';
import 'mi_vida_screen.dart';
import 'realismo_de_la_partida.dart';
import 'arbitros.dart';
import 'cartas.dart';
import 'cartas_screen.dart';
import 'tu_gente.dart';
import 'vestuario.dart';
import 'vestuario_screen.dart';
import 'ultima_pelea.dart';
import 'ultima_pelea_screen.dart';
import 'random_events.dart' show enDolares;
import 'azar.dart';
import 'consecuencias.dart';
import 'bolsillo_screen.dart';
import 'inversiones_screen.dart';
import 'widgets/academia_ui.dart';
import 'widgets/decision_ui.dart';
import 'economia.dart';
import 'economia_de_la_partida.dart';
import 'metas_de_negocio.dart';
import 'oficios.dart';
import 'oficios_screen.dart';
import 'manager.dart';
import 'tarjeta_de_peleador.dart';
import 'recuerdos_de_carrera.dart';
import 'salon_de_la_fama.dart' show ligaPorNombre;
import 'widgets/recuerdos_ui.dart';
import 'widgets/buscar_peleador_ui.dart';
import 'realismo.dart' show estaturaDe, envergaduraDe, guardiaDe;
import 'widgets/tarjeta_peleador_ui.dart';
import 'techo_vivo.dart';
import 'titulos.dart';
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
import 'fuera_de_casa.dart';
import 'gym.dart';
import 'league.dart';
import 'agent.dart';
import 'agenda.dart';
import 'ayuda.dart';
import 'separacion.dart';
import 'shop.dart';
import 'main.dart';
import 'fight_engine.dart';
import 'huevos.dart';
import 'judges.dart';
import 'fighter_database.dart';
import 'pesaje_screen.dart';
import 'peso.dart';
import 'save_game.dart';
import 'widgets/pestana_quieta.dart';
import 'widgets/mma_fighter_card.dart';
import 'retirement_screen.dart';
import 'patrimonio.dart';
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
import 'cinematicas.dart';
import 'widgets/cinematica_ui.dart';
import 'entrevista.dart';
import 'vida.dart';
import 'campamento.dart';
import 'pronostico.dart';
import 'momentos.dart';
import 'widgets/resumen_animado.dart';
import 'entrenadores_rivales.dart';
import 'rueda_prensa.dart';
import 'app_lang.dart';
import 'phone/perfil_redes.dart';
import 'phone/phone_hub_screen.dart';
import 'sfx_service.dart';
import 'app_prefs.dart';
import 'theme/app_theme.dart';
import 'theme/marca.dart';
import 'theme/promo_skin.dart';
import 'theme/sin_tiron.dart';
import 'widgets/anim.dart';
import 'historias_escenas.dart' show EscenasDeLaCarrera;
import 'widgets/aviso_movil.dart';
import 'widgets/ayuda_ui.dart';
import 'widgets/confetti_overlay.dart';
import 'widgets/desplazar.dart';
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
import 'pospelea.dart';
import 'widgets/pospelea_ui.dart';
import 'widgets/prepelea_ui.dart';
import 'archivo.dart';
import 'cicatrices.dart';
import 'cuerpo_de_la_partida.dart';
import 'memoria.dart';
import 'metas_de_la_gente.dart';
import 'representantes.dart';
import 'representantes_de_la_partida.dart';
import 'representantes_screen.dart';
import 'widgets/desarrollo_ui.dart';
import 'widgets/tu_gimnasio_ui.dart';
import 'desarrollo.dart';
import 'tecnicos_de_la_partida.dart';
import 'tecnico_screen.dart';
import 'realismo_config.dart';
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
import 'realismo.dart';
import 'sede.dart';
import 'medios.dart';
import 'establo.dart';
import 'entrenador_pro.dart';
import 'widgets/selector_de_rol.dart';
import 'phone/apps_de_oficio.dart';
import 'phone/app_buzon.dart';
import 'phone/app_estilo.dart';
import 'phone/app_mensajes.dart';
import 'phone/app_prensa.dart';
import 'phone/app_tubo.dart';
import 'widgets/canal_ui.dart';
import 'rehabilitacion.dart';
import 'widgets/imagenes_apps.dart';
import 'phone/apps_utiles.dart';
import 'phone/estilo_apps.dart';
import 'world_sim.dart' show puedePelear, CombateDeContender, nivelDe;
import 'widgets/rueda_prensa_screen.dart';
import 'widgets/tarjeta_oficial.dart';
import 'traduccion/traducir.dart';
import 'anuncios.dart';
import 'compras.dart';
import 'cuerpo.dart';
import 'campamento_de_elite.dart';
import 'tienda_screen.dart';
import 'tutorial.dart';
import 'widgets/tutorial_ui.dart';
import 'widgets/pestanas_ui.dart';
import 'widgets/buscador_ui.dart';
import 'widgets/tx.dart';
import 'widgets/por_partes.dart';
import 'gimnasios_de_la_partida.dart';
import 'gimnasios_screen.dart';
import 'guia.dart';
import 'guia_screen.dart';
import 'promotoras_de_la_partida.dart';
import 'casa_screen.dart' show CasaScreen, filaDeTuCasa;
import 'tu_casa.dart';
import 'promotoras_screen.dart';
import 'aficion_de_la_partida.dart';
import 'aficion_screen.dart';
import 'realismo_config.dart' show Modo;
import 'gimnasios_del_mundo.dart';
import 'opiniones.dart';
import 'vitrina_screen.dart';
import 'carrera_deportes.dart';
import 'deportes_de_la_partida.dart';
import 'deportes_screen.dart';
import 'deportistas.dart' show Atleta;
import 'vivir_del_deporte.dart';
import 'widgets/tu_deporte_ui.dart';
import 'widgets/ofertas_de_deporte.dart';
import 'disciplinas.dart';
import 'recintos.dart';
import 'logros_de_deporte.dart';
import 'honores.dart';
import 'tatami_screen.dart';

part 'home/marco.dart';
part 'home/tab_inicio.dart';
part 'home/tab_peleador.dart';
part 'home/tab_establo.dart';
part 'home/inicio_entrenador.dart';
part 'home/tab_gym.dart';
part 'home/tab_ranking.dart';
part 'home/buscar_peleador.dart';
part 'home/tu_deporte.dart';
part 'home/tarjetas.dart';
part 'home/resultado.dart';
part 'home/prepelea.dart';
part 'home/carrera.dart';
part 'home/desarrollo.dart';
part 'home/tu_gimnasio.dart';
part 'home/gimnasio_entrenador.dart';
part 'home/movil.dart';
part 'home/app_patrimonio.dart';
part 'home/app_dinero.dart';
part 'home/app_buscar.dart';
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

/// Lo que le falta a un mundo guardado al abrirlo. Lo llama la carga, mientras se
/// espera, y no la primera imagen del Inicio, que salía tarde.
void ponerAlDiaElMundo(Manager m) {
  m
    // Lo que se añadió a la base después de empezar la partida (altas y
    // mudanzas, lib/novedades_base.dart), una sola vez.
    ..aplicarNovedadesDeLaBase()
    // Una partida de cuando el mínimo por división era 18 se amplía.
    ..rellenarPlantillas()
    // Lo que la partida recuerda por nombre se renombra con él.
    ..renombrarPeleadores(NameOverrides.aplicarAPeleadores(m.mundo));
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

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver, GuardaAlCerrar {

  int _selectedIndex = 0;

  /// Con la pantalla de pelea abierta el peleador lleva los bonus de estilo
  /// puestos: ahí no se guarda.
  bool _enPelea = false;

  /// Cada cambio de estado se avisa aquí: las apps del móvil viven en otra ruta
  /// y necesitan repintarse con las mismas acciones que la pantalla principal.
  final ValueNotifier<int> _revision = ValueNotifier(0);

  /// Las veces que solo se ha cambiado de pestaña. [_revision] menos esto es
  /// lo que ha cambiado de verdad: si no ha cambiado nada, la pestaña que
  /// vuelve a verse no se rehace (PestanaQuieta).
  int _soloPestana = 0;

  /// Las veces que se ha vuelto a la carrera desde otra pantalla (el móvil, la
  /// tienda, un diálogo): lo de encima puede haber tocado la partida sin pasar
  /// por aquí, y la pestaña que se ve se rehace al volver.
  int _vueltas = 0;
  bool _arriba = true;
  /// Y el color de la promotora, que cambia justo después de firmar.
  int get _datos => Object.hash(_revision.value - _soloPestana + _vueltas, AppTheme.skin.primary);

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

  bool get _inicioALaVista => mounted && !_desactivada && !_enPelea && !_asentando && (ModalRoute.of(context)?.isCurrent ?? true);

  // Entre que sale del árbol y se destruye ya no se puede mirar la ruta.
  bool _desactivada = false;

  @override
  void deactivate() {
    _desactivada = true;
    super.deactivate();
  }

  @override
  void activate() {
    super.activate();
    _desactivada = false;
  }

  bool _explicando = false;

  void _alCambiarElTutorial() {
    if (!mounted) return;
    super.setState(() {
      // Al empezar un pase, la pestaña se rehace entera: lo que enfoca puede
      // estar más abajo de lo que se ve.
      if (Tutorial.instancia.activo != _explicando) {
        _explicando = Tutorial.instancia.activo;
        _vueltas++;
      }
    });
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
    if (!_inicioALaVista) return;
    final m = widget.manager;
    // Cada pestaña, la primera vez que se abre.
    if (_selectedIndex != 0) {
      Tutorial.instancia.quizaPestana(_selectedIndex);
      return;
    }
    if (m.pendingEvent != null) {
      Tutorial.instancia.quizaPase(FaseTutorial.evento);
      return;
    }
    if (m.viveDeOtroDeporte && Tutorial.instancia.quizaPaseDeDeporte()) return;
    // Lo que se tuerce o cambia por primera vez, si no hay otra cosa delante.
    if (_resultadoTexto.isEmpty && !m.isRetired) {
      for (final (fase, toca) in [
        (FaseTutorial.lesion, !m.entrenando && m.injuredWeeks > 0),
        (FaseTutorial.rojo, m.money < 0),
        (FaseTutorial.separados, !m.entrenando && m.loFirmadoEnCasa.isNotEmpty),
        (FaseTutorial.ofertaPelea, m.currentOffer != null && !m.clausulaPendiente),
        (FaseTutorial.suspendido, !m.entrenando && m.suspendido && m.injuredWeeks <= 0 && m.scheduledFight == null),
        (FaseTutorial.sinContrato, !m.entrenando && !m.viveDeOtroDeporte && m.currentFighter.history.isNotEmpty &&
            m.fightsLeftOnContract <= 0 && m.currentLeagueOffer == null && m.scheduledFight == null && !m.suspendido),
      ]) {
        if (toca && Tutorial.instancia.quizaPase(fase)) return;
      }
    }
    final s = m.scheduledFight;
    if (s == null || _resultadoTexto.isNotEmpty || m.clausulaPendiente) return;
    if (m.weeksUntilFight() > 0) {
      if (Tutorial.instancia.quizaPase(FaseTutorial.campamento)) return;
      if (!m.entrenando && !s.boxeo && m.isProfessional && m.esPeleaPorTitulo(s.opponent)) Tutorial.instancia.quizaPase(FaseTutorial.titulo);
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

  /// Lo elegido para entrenar en el gimnasio. Marcar una casilla rehacía la
  /// pantalla entera (barras, pestaña y todo); ahora solo lo que lo enseña: la
  /// lista, su contador y la barra de abajo. El resto se entera por [_revision]
  /// (el tutorial, el móvil y el Inicio cuando vuelva a verse).
  final ValueNotifier<int> _seleccion = ValueNotifier(0);

  void _cambiarSeleccion(VoidCallback fn) {
    fn();
    _seleccion.value++;
    _revision.value++;
  }

  /// La interfaz viste los colores de la promotora del jugador.
  void _actualizarPiel() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) PromoSkin.setLeague(widget.manager.ligaDelJugador?.acronym);
    });
  }

  @override
  void dispose() {
    _guardadoWeb?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    Tutorial.instancia
      ..removeListener(_alCambiarElTutorial)
      ..soltar(_revision);
    Tutorial.instancia.pestanaPedida.removeListener(_alPedirPestana);
    _revision.dispose();
    _seleccion.dispose();
    for (final c in _desliza) {
      c.dispose();
    }
    super.dispose();
  }

  /// Al salir de la app se guarda todo, también el mundo, que normalmente se
  /// escribe solo de vez en cuando.
  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (_enPelea) return;
    if (estado == AppLifecycleState.paused ||
        estado == AppLifecycleState.detached ||
        (kIsWeb && estado == AppLifecycleState.hidden)) {
      widget.manager.pedirGuardadoDelMundo();
      _autoSave();
    }
  }

  /// La última noticia que ya pudo bajar como aviso.
  late String? _ultimoAviso = widget.manager.socialNewsFeed.firstOrNull;

  // --- NUEVO SISTEMA DE ENTRENAMIENTO ---
  // Hasta 2 sub-habilidades seleccionadas para entrenar en la semana normal
  // Con el entrenamiento en manos de tu entrenador, lo que él ponga.
  Set<String> get _selectedSubSkills =>
      widget.manager.entrenaTuEntrenador ? widget.manager.loQueTocaEntrenar().toSet() : widget.manager.selectedTrainSkills;

  // Estado del training camp semana a semana
  String _campAction = 'train'; // 'train' | 'sparring' | 'rest'

  /// El rival cuyo estudio completo se ha abierto con un anuncio: queda abierto
  /// hasta la pelea (home/prepelea.dart).
  String? _fichaDelRivalVista;
  Set<String> get _campTrainSubSkills =>
      widget.manager.entrenaTuEntrenador ? widget.manager.loQueTocaEntrenar(cuantas: 3).toSet() : widget.manager.campTrainSkills;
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

  // Viviendo de otro deporte: qué organización se mira, o la jaula.
  String _orgDelRanking = '';
  bool _rankingDeMma = false;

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
      widget.manager.currentGym =
          widget.manager.estaCerrado(starterGym) ? widget.manager.gimnasiosAbiertos.first : starterGym;
    }

    // Entrenando, el principal tiene siempre su plan de la semana.
    widget.manager.asegurarPlanDelPrincipal();

    // Garantizar que campTrainSkills tiene al menos una selección por defecto
    if (widget.manager.campTrainSkills.isEmpty) {
      // La primera que se hace en lo tuyo: a un luchador, nada de jab.
      widget.manager.campTrainSkills.add(widget.manager.seEntrena(kJab) ? kJab : widget.manager.loQueTocaEntrenar(cuantas: 1).first);
    }

    // Renombrados del jugador: se aplican a la base recién generada, antes de
    // que el Manager la reparta por ligas. A partir de aquí el resto del
    // juego lee los nombres como siempre y no sabe que esto existe.
    if (widget.manager.tieneMundo) {
      // Partida cargada: el mundo ya viene con sus años vividos. Si se acaba de
      // cargar desde el menú, esto ya está hecho.
      if (!widget.manager.mundoRecienPuestoAlDia) ponerAlDiaElMundo(widget.manager);
      widget.manager.mundoRecienPuestoAlDia = false;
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
      // Quien empieza en otro deporte: ya hay mundo donde ponerle.
      if (widget.manager.deporteInicial case final d?) {
        widget.manager
          ..deporteInicial = null
          ..empezarEn(d);
      }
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
          // Lo suyo, en una hoja; la guía entera queda en el móvil.
          if (mounted) {
            Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const Scaffold(backgroundColor: AppColors.bg, body: SafeArea(child: _TutorialSheet(entrenador: true)))));
          }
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
  Future<void> _autoSave({bool conCalma = false}) async {
    _guardadoWeb?.cancel();
    await SaveGame.save(widget.manager, conCalma: conCalma);
  }

  bool _guardadoEnCola = false;
  Timer? _guardadoWeb;

  /// El guardado de cada acción, justo después de pintar su respuesta. Antes
  /// iba delante: pasar la partida a texto retrasaba el fotograma, y cada
  /// botón tardaba en responder. Varias acciones en el mismo fotograma se
  /// guardan una vez.
  void _guardarTrasPintar() {
    if (_guardadoEnCola) return;
    _guardadoEnCola = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _guardadoEnCola = false;
      // Aunque la pantalla ya no esté: la partida sigue siendo la misma.
      // En el navegador todo va en un hilo: se espera a que dejes de tocar, y
      // varias acciones seguidas se guardan una vez.
      if (kIsWeb) {
        _guardadoWeb?.cancel();
        _guardadoWeb = Timer(const Duration(milliseconds: 450), () {
          if (mounted) _autoSave(conCalma: true);
        });
      } else {
        _autoSave(conCalma: true);
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  /// Lo que se desliza de cada pestaña.
  final List<ScrollController> _desliza = List.generate(4, (_) => ScrollController());

  /// Tu fila en el ranking.
  final GlobalKey _miFila = GlobalKey();
  final GlobalKey _listaRanking = GlobalKey();

  /// Lo que hay que decidir en el Inicio, para notar cuándo cambia.
  String? _porDecidir;

  /// Lo que para la partida hasta que lo leas o lo decidas.
  bool get _paradoEnInicio {
    final m = widget.manager;
    return m.pendingEvent != null ||
        _resultadoTexto.isNotEmpty ||
        m.clausulaPendiente ||
        (m.scheduledFight != null && m.weeksUntilFight() <= 0);
  }

  /// Si acaba de llegar algo que decidir (o se acaba de resolver), el Inicio se
  /// pone arriba, que es donde sale. Si para la partida y estás en otra pestaña,
  /// te lleva.
  void _llevarALoQueToca() {
    final m = widget.manager;
    final String ahora = [
      m.pendingEvent?.title,
      _resultadoTexto,
      m.clausulaPendiente,
      identityHashCode(m.currentLeagueOffer),
      m.currentOffer?.opponent.name,
      identityHashCode(m.pendingAgentOffer),
      identityHashCode(m.pendingAgentRenewalOffer),
      m.scheduledFight?.opponent.name,
      m.scheduledFight != null && m.weeksUntilFight() <= 0,
    ].join('|');
    final String? antes = _porDecidir;
    _porDecidir = ahora;
    if (antes == null || antes == ahora || Tutorial.instancia.activo) return;
    final bool cambia = _selectedIndex != 0 && _paradoEnInicio;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (cambia && _selectedIndex != 0) {
        _soloPestana++;
        setState(() => _selectedIndex = 0);
        Tutorial.instancia.pestanaActual.value = 0;
      }
      alPrincipio(_desliza[0], context);
    });
  }

  void _onItemTapped(int index) {
    // La que ya está puesta: al principio de la página.
    if (index == _selectedIndex) alPrincipio(_desliza[index], context);
    _soloPestana++;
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
        final String rival = m.scheduledFight!.opponent.name;
        m.scheduledFight = null;
        // Se caía sin decir nada: la pelea desaparecía de la pantalla.
        if (mounted) avisar(context, 'La pelea contra $rival se cae: la lesión no te deja llegar.');
      }
    }
  }

  // ==========================================================================
  // --- SISTEMA DE PESAJE ANTES DEL COMBATE ---
  // ==========================================================================
  /// A la báscula: elegir cómo dar el peso y ver qué marca.
  void _showWeighInDialog() {
    if (_paraEnElMomentoClave(antesDeTuPelea: true)) return;
    Tutorial.instancia.informar('pesaje');
    _abrirPesaje();
  }

  /// [soloResultado]: ya te has pesado y quedaba algo por decidir.
  Future<void> _abrirPesaje({bool soloResultado = false}) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => PesajeScreen(
        manager: widget.manager,
        soloResultado: soloResultado,
        hacer: (accion) {
          String r = '';
          _recarga(() => r = accion());
          return r;
        },
      ),
    ));
    if (mounted) _recarga(() {});
  }

  // ==========================================================================
  // --- LANZAMIENTO DEL COMBATE Y RESULTADOS ---
  // ==========================================================================
  bool _esPorTitulo(Fighter rival) =>
      widget.manager.isProfessional &&
      widget.manager.scheduledFight?.isKotsFight != true &&
      widget.manager.esPeleaPorTitulo(rival);

  /// Si toca pasar antes por el vestuario, lo abre y dice que sí. Al salir, la
  /// pelea lo sustituye: así no hay dos transiciones seguidas.
  bool _porElVestuario(SalidaDelVestuario? salida, void Function(SalidaDelVestuario) pelea) {
    if (salida != null || !AppPrefs.vestuario || Tutorial.instancia.activo || !widget.manager.hayVestuario) return false;
    Navigator.push(
        context, MaterialPageRoute<void>(builder: (_) => VestuarioScreen(manager: widget.manager, alSalir: pelea)));
    return true;
  }

  Future<Object?> _irALaPelea(Route<Object?> ruta, {required bool desdeElVestuario}) => desdeElVestuario
      ? Navigator.pushReplacement<Object?, void>(context, ruta)
      : Navigator.push<Object?>(context, ruta);

  void _launchFight([SalidaDelVestuario? salida]) {
    final m = widget.manager;
    if (m.scheduledFight == null) return;
    if (_paraEnElMomentoClave(antesDeTuPelea: true)) return;
    if (m.esNocheDeTapiz) {
      if (m.scheduledFight!.atleta > 0 && _porElVestuario(salida, _launchFight)) return;
      _diaDeTorneo(salida: salida);
      return;
    }
    if (_porElVestuario(salida, _launchFight)) return;
    if (m.scheduledFight!.boxeo) {
      _nocheDeBoxeo(salida);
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
            : m.esLaUltimaNoche
                ? 'La última pelea de ${player.name}'
            : m.unificacionContra(opponent) != null
                ? (m.unificacionContra(opponent) == kInterino
                    ? 'Unificación: campeón contra campeón interino, a $asaltos asaltos'
                    : 'Unificación: campeón contra campeón, a $asaltos asaltos')
            : m.scheduledFight!.pueblo
                ? 'Por el Cinturón del Pueblo, a $asaltos asaltos'
            : m.scheduledFight!.entrenadores && !_esPorTitulo(opponent)
                ? 'Los dos entrenadores de La Casa, a $asaltos asaltos'
            : m.scheduledFight!.interino
                ? 'Por el cinturón interino, a $asaltos asaltos'
            : m.scheduledFight!.eliminatoria
                ? 'Eliminatoria por el título, a $asaltos asaltos'
            : _esPorTitulo(opponent)
                ? 'Pelea por el título, a $asaltos asaltos'
                : asaltos == 5
                    ? '${m.eventoDeLaPelea}  ·  Combate estelar, a 5 asaltos'
                    : '${m.eventoDeLaPelea}  ·  ${nombreDePosicion(m.posicionDe(opponent))}';

    SaveGame.recordarAntesDeLaPelea(m); // por si hace falta una segunda oportunidad
    _applyStyleBoosts(player); // Activa bonus de estilo durante el combate
    m.prepararRival(); // sus dudas, si le noquearon hace poco
    _enPelea = true;

    _irALaPelea(
      MaterialPageRoute(
        builder: (context) => FightScreen(
          playerFighter: player,
          momentosEnVideo: true,
          opponentFighter: opponent,
          cornerman: m.esquinaDeLaPelea,
          referee: m.assignedReferee,
          estilo: m.estilo,
          pais: m.paisDelJugador,
          cartel: cartel,
          asaltos: asaltos,
          porTitulo: _esPorTitulo(opponent) || m.scheduledFight!.interino,
          sinEmpate: m.scheduledFight!.reality,
          pesos: m.pesaje == null ? null : (tu: m.pesaje!.jaula, rival: m.pesaje!.rivalJaula),
          alSonarCampana: () {
            SaveGame.tomarLaFotoYa();
            SaveGame.marcarPelea(true);
          },
          alTerminar: (e) => SaveGame.guardarDesenlace(e.desenlace(player)),
          lugar: m.scheduledFight!.isKotsFight ? null : m.scheduledFight!.sede?.ciudad,
          recinto: m.scheduledFight!.isKotsFight
              ? Recinto.calle
              : m.scheduledFight!.nacional || m.scheduledFight!.reality || !m.isProfessional
                  ? const Recinto(TipoDeArena.pabellon)
                  : Recinto.deLiga(m.currentLeague),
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
          vigilaA: m.loQueTeVigila,
          salida: salida,
          plan: m.planActual,
          trabajoDelPlan: m.trabajoDelPlanActual,
        ),
      ),
      desdeElVestuario: salida != null,
    ).then((resultEngine) async {
      _revertStyleBoosts(player); // Revierte los bonus de estilo después del combate
      _enPelea = false;
      if (!mounted) return;
      if (resultEngine is FightEngine && resultEngine.isFinished) {
        Tutorial.instancia.informar('fuera');
        _asentando = true;
        final bool perdida = !resultEngine.wonBy(player) && !resultEngine.isDraw && resultEngine.winMethod != 'NC';
        _haySegunda = await SaveGame.cerrarLaPelea(perdida: perdida);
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
  Future<void> _nocheDeBoxeo([SalidaDelVestuario? salida]) async {
    final m = widget.manager;
    // Una velada de otro deporte lleva sus reglas; las llamadas de siempre, las
    // suyas.
    final Deporte? otro = m.deporteDeLaNoche;
    final ReglasDeRing? reglas = otro == null ? null : disciplina(otro).ring;
    // En la calle: las reglas de la jaula, sin jaula.
    final bool calle = reglas?.suelo ?? false;
    final Fighter yo = m.currentFighter;
    final Fighter rival = m.scheduledFight!.opponent;
    final String noche = m.nocheDeBoxeo;
    SaveGame.recordarAntesDeLaPelea(m); // aquí también vale la segunda oportunidad
    otro == null ? m.prepararseParaElBoxeo() : m.prepararseParaElDeporte();
    _enPelea = true;
    final Object? fin = await _irALaPelea(
      MaterialPageRoute(
        builder: (context) => FightScreen(
          playerFighter: yo,
          momentosEnVideo: true,
          opponentFighter: rival,
          cornerman: m.esquinaDeLaPelea,
          referee: m.assignedReferee,
          estilo: m.estilo,
          pais: m.paisDelJugador,
          cartel: otro != null
              ? '$noche  ·  ${m.reglasDeLaNoche}'
              : m.scheduledFight!.kick ? '$noche  ·  Kickboxing, a 3 asaltos' : '$noche  ·  Boxeo, a 12 asaltos',
          asaltos: otro != null ? m.asaltosDeLaNoche : (m.scheduledFight!.kick ? 3 : 12),
          sinJueces: m.orgDeLaNoche?.sinJueces ?? false,
          porTitulo: m.scheduledFight!.tituloDeporte,
          recinto: calle ? Recinto.calle : Recinto.deOrg(m.orgDeLaNoche),
          minutosPorAsalto: reglas?.minutos,
          guantes: reglas?.guantes,
          alSonarCampana: () {
            SaveGame.tomarLaFotoYa();
            SaveGame.marcarPelea(true);
          },
          lugar: m.scheduledFight!.sede?.ciudad,
          obediencia: m.obedienciaDelPupilo,
          entrenador: m.entrenando ? m.entrenador!.nombre : null,
          nerviosA: m.nerviosDeTuNoche,
          factorLesiones: m.opciones.factorLesiones,
          boxeo: !calle,
          deporte: calle ? null : otro ?? (m.scheduledFight!.kick ? Deporte.kickboxing : Deporte.boxeo),
          kick: !calle && m.scheduledFight!.kick,
          pesos: m.pesaje == null ? null : (tu: m.pesaje!.jaula, rival: m.pesaje!.rivalJaula),
          localia: m.localiaDeLaPelea,
          castigoFormaA: m.castigoDelVestuario,
          salida: salida,
          plan: m.planActual,
          trabajoDelPlan: m.trabajoDelPlanActual,
        ),
      ),
      desdeElVestuario: salida != null,
    );
    _enPelea = false;
    if (!mounted || fin is! FightEngine || !fin.isFinished) return;
    final List<String> marcas = m.dejarCicatrices(fin, yo, rival);
    if (fin.insististeAlMedico && fin.wonBy(yo)) m.secretoConseguido('medico');
    await _cerrarNocheDeBoxeo(m.resultadoDelBoxeo(fin), rival, noche, pelea: fin, nota: marcas.isEmpty ? null : marcas.map(traducir).join(' '));
  }

  /// Un torneo de un día: el cuadro y cada combate, en su pantalla. [jugado], si
  /// la app se cerró a medias.
  Future<void> _diaDeTorneo({CuadroDeTorneo? jugado, SalidaDelVestuario? salida}) async {
    _enPelea = true;
    // En un torneo, la derrota es la ronda en la que caes.
    if (jugado == null) {
      SaveGame.recordarAntesDeLaPelea(widget.manager);
    } else {
      _haySegunda = await SaveGame.cerrarLaPelea(perdida: jugado.caiste);
      if (!mounted) return;
    }
    // El día que se ha contado, para saber al cerrarlo si se ganó.
    CuadroDeTorneo? contado = jugado;
    await _irALaPelea(MaterialPageRoute<void>(
      builder: (_) => TatamiScreen(
        manager: widget.manager,
        jugado: jugado,
        salida: salida,
        alEmpezar: () {
          SaveGame.tomarLaFotoYa();
          SaveGame.marcarPelea(true);
        },
        guardar: _autoSave,
        momentosEnVideo: true,
        alCerrar: (c) async {
          contado = c;
          widget.manager.pausasVividas++;
          _haySegunda = await SaveGame.cerrarLaPelea(perdida: c.caiste);
          await SaveGame.marcarPelea(false);
          await _autoSave();
        },
      ),
    ), desdeElVestuario: salida != null);
    _enPelea = false;
    if (jugado != null) {
      widget.manager.pausasVividas++;
      await SaveGame.marcarPelea(false);
      await _autoSave();
    }
    if (!mounted) return;
    _recarga(() {});
    // Oro, o la superpelea ganada.
    if (pideAnuncioTrasPelear(gano: contado?.puesto == 1, pausas: widget.manager.pausasVividas)) {
      await AdService.showInterstitialIfNeeded(context);
      if (!mounted) return;
    }
    _postActionChecks();
  }

  /// La app de los otros deportes (también se abre desde la ficha).
  Future<void> _abrirDeportes({PaginaDeDeportes? pagina}) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => DeportesScreen(manager: widget.manager, pagina: pagina, alCambiar: () => _recarga(() {})),
    ));
    if (mounted) _recarga(() {});
  }

  /// Apunta la noche de boxeo y enseña el resultado.
  Future<void> _cerrarNocheDeBoxeo(ResultadoBoxeo r, Fighter rival, String noche, {String? nota, FightEngine? pelea}) async {
    final m = widget.manager;
    final bool kick = m.scheduledFight?.kick ?? false;
    final Deporte? otro = m.deporteDeLaNoche;
    final String donde = m.scheduledFight?.sede?.ciudad ?? '';
    final String reglas = m.reglasDeLaNoche;
    late String aviso;
    _haySegunda = await SaveGame.cerrarLaPelea(perdida: !r.gano && !r.empate);
    if (!mounted) return;
    final Deporte delRing = otro ?? (kick ? Deporte.kickboxing : Deporte.boxeo);
    final bool titulo = m.scheduledFight?.tituloDeporte ?? false;
    final bool eraSuyo = titulo && (m.orgDeLaNoche == null ? false : m.tusCinturonesEn(delRing).any((y) => y.clave == m.orgDeLaNoche!.clave));
    final int dinero = m.money, seguidores = m.currentFighter.socialMediaFollowers;
    final cartasDeAntes = NocheDeDeporte.foto(m);
    setState(() => aviso = m.resolverBoxeo(r));
    m.cartasDeLaNocheDeDeporte(delRing, rival.name,
        gano: r.gano, titulo: titulo, defendio: eraSuyo && r.gano, antesDelFinal: r.antesDelLimite);
    final extras = NocheDeDeporte(m,
        gano: r.gano,
        cobrado: m.money - dinero,
        seguidores: m.currentFighter.socialMediaFollowers - seguidores,
        antesDelFinal: r.antesDelLimite,
        cartas: NocheDeDeporte.nuevas(m, cartasDeAntes),
        enElRing: true,
        guardar: _autoSave);
    m.pausasVividas++;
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
          resultado: r,
          extras: extras,
          pelea: pelea,
          rival: rival,
          yo: m.currentFighter,
          aviso: nota == null ? aviso : '$nota $aviso',
          noche: noche,
          kick: kick,
          deporte: otro == null ? '' : disciplina(otro).nombre,
          pie: otro == null ? '' : [reglas, if (donde.isNotEmpty) donde].join('  ·  ')),
    ));
    if (!mounted) return;
    setState(() {});
    // Como en la jaula: al cerrar el resultado, no encima.
    if (pideAnuncioTrasPelear(gano: r.gano, pausas: m.pausasVividas)) {
      await AdService.showInterstitialIfNeeded(context);
    }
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
    if (m.esNocheDeTapiz) {
      await _diaDeTorneo(jugado: m.jugarElTorneoSolo());
      return;
    }
    if (pelea.boxeo) {
      final String noche = m.nocheDeBoxeo;
      await _cerrarNocheDeBoxeo(m.pelearBoxeo(), rival, noche,
          nota: 'Cerraste la app con la pelea en marcha: el combate se decidió sin ti.');
      return;
    }

    // Si llegó a terminar, cuenta como acabó: no se vuelve a disputar.
    final desenlace = await SaveGame.desenlaceGuardado();
    if (!mounted) return;
    // La derrota también se puede repetir: lo de antes se guardó con la campana.
    Future<void> cerrar(FightEngine e) async =>
        _haySegunda = await SaveGame.cerrarLaPelea(perdida: !e.wonBy(yo) && !e.isDraw && e.winMethod != 'NC');
    if (desenlace != null) {
      final e = FightEngine()..aplicarDesenlace(desenlace, yo, rival);
      await cerrar(e);
      if (!mounted) return;
      await _asentarPelea(e, yo, rival);
      if (mounted) _recarga(() {});
      return;
    }

    _applyStyleBoosts(yo);
    yo.resetFightStatus();
    rival.resetFightStatus();
    m.prepararRival();
    final engine = FightEngine()
      ..maxRounds = m.asaltosDe(rival)
      ..sinEmpate = m.scheduledFight!.reality
      ..localia = m.localiaDeLaPelea
      ..castigoFormaA = m.castigoFormaJugador
      ..castigoFormaB = m.castigoFormaRival
      ..reglas = m.reglasDeLaPelea
      ..nerviosA = m.nerviosDeTuNoche
      ..nerviosB = m.nerviosDelRival
      ..factorLesiones = m.opciones.factorLesiones
      ..intensidad = m.intensidadDeLaPelea
      ..vigilaA = m.loQueTeVigila
      ..ponerSenales(yo, rival);
    while (!engine.isFinished) {
      engine.playNextMinute(
        yo, engine.decidirTactica(yo, rival, esLadoA: true),
        rival, engine.decidirTactica(rival, yo, esLadoA: false),
        cornerA: m.esquinaDeLaPelea,
        referee: m.assignedReferee,
      );
    }
    _revertStyleBoosts(yo);

    await cerrar(engine);
    if (!mounted) return;
    await _asentarPelea(
      engine,
      yo,
      rival,
      nota: 'Cerraste la app con la pelea en marcha: el combate se decidió sin ti.',
    );
    if (mounted) _recarga(() {});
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
      final bool porElInterino = m.scheduledFight!.interino;
      final bool eraInterino = porElInterino && m.eresCampeonInterino;
      final bool porElPueblo = m.scheduledFight!.pueblo;
      final bool eraDelPueblo = porElPueblo && m.tienesElCinturonDelPueblo;

      final List<String> avisos = [];
      m.pausasVividas++;
      avisos.addAll(m.dejarCicatrices(resultEngine, player, opponent));
      if (resultEngine.insististeAlMedico && resultEngine.wonBy(player)) m.secretoConseguido('medico');
      final String? delArbitro =
          m.apuntarAlArbitro(resultEngine, gano: resultEngine.wonBy(player) && !resultEngine.isDraw);
      if (delArbitro != null) avisos.add(delArbitro);
      final int dineroAntes = m.money;
      final int seguidoresAntes = player.socialMediaFollowers;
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

      // Con la versión de medida, cuánto se tarda en apuntar la pelea.
      final Stopwatch? relojAsentar =
          const bool.fromEnvironment('MEDIR_FOTOGRAMAS') ? (Stopwatch()..start()) : null;
      setState(() {
        int originalContractSize = m.contractSize;
        int basePurse = m.scheduledFight!.basePurse;

        int agentFee = m.cobraTuAgente(basePurse, gano: resultEngine.wonBy(player));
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
            revisionDelRobo: revisarLasImagenes(resultEngine.asaltos),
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
      // Lo que hiciste al ver al rival lesionado.
      if (!isKots && !exhibicion && resultEngine.anteLaLesion != 0) {
        avisos.add(m.trasVerleLesionado(opponent,
            aprovechaste: resultEngine.anteLaLesion == 1, gano: resultEngine.wonBy(player) && !resultEngine.isDraw));
      }
      // La letra pequeña de las marcas: primas, rebajas y la que se va.
      if (!isKots && !isAmateur && !exhibicion) {
        final bool gano = resultEngine.wonBy(player) && !resultEngine.isDraw;
        final String? marcas = m.primasDeMarcas(
            gano: gano, finalizo: gano && isFinishMethod(resultEngine.winMethod), empate: resultEngine.isDraw);
        if (marcas != null) avisos.add(marcas);
        if (!resultEngine.isDraw && resultEngine.winMethod != 'NC') m.trasPelearContraSuPeleador(opponent, gano: gano);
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
      // Las cartas de esta noche (lib/cartas.dart).
      final List<Carta> cartasNuevas = isKots || isAmateur || exhibicion || resultEngine.winMethod == 'NC'
          ? const []
          : m.cartasDeLaPelea(resultEngine, opponent,
              gano: resultEngine.wonBy(player) && !resultEngine.isDraw,
              rangoRival: rangoRival,
              titulo: porTitulo,
              ganoElCinturon: porTitulo && !eraCampeon && player.rank == 0,
              defendio: porTitulo && eraCampeon && player.rank == 0,
              bono: bono);
      m.revisarObjetivos();
      avisos.addAll(m.avisosDeTemporada);
      m.avisosDeTemporada.clear();
      final lesionRival = resultEngine.lesionDe(opponent);
      if (lesionRival != null) {
        m.addSocialNews('${opponent.name} sale de la pelea con ${nombreDeLaLesion(lesionRival.zona)}.');
      }
      if (relojAsentar != null) debugPrint('mma_MEDIDA asentar: ${relojAsentar.elapsedMilliseconds} ms');
      await _autoSave();
      await SaveGame.marcarPelea(false);
      if (!mounted) return;

      final bool esCampeon = player.rank == 0;
      final bool ahoraInterino = player.cinturonPorUnificar == kInterino;
      final bool ahoraDelPueblo = porElPueblo && m.tienesElCinturonDelPueblo;
      final _Cinturon cinturon = porElPueblo
          ? (ahoraDelPueblo
              ? (eraDelPueblo ? _Cinturon.puebloRetenido : _Cinturon.puebloGanado)
              : (eraDelPueblo ? _Cinturon.puebloPerdido : _Cinturon.nada))
          : porElInterino
          ? (ahoraInterino
              ? (eraInterino ? _Cinturon.interinoRetenido : _Cinturon.interinoGanado)
              : (eraInterino ? _Cinturon.interinoPerdido : _Cinturon.nada))
          : !porTitulo
          ? _Cinturon.nada
          : (eraCampeon
              ? (esCampeon ? _Cinturon.retenido : _Cinturon.perdido)
              : (esCampeon ? _Cinturon.ganado : _Cinturon.nada));

      // Si se leen las tarjetas, suena al leer el veredicto.
      if (resultEngine.wonBy(player) && !resultEngine.seLeenTarjetas) {
        sfx(Sfx.success);
        Haptics.exito();
      }
      // Las noches de cinturón tienen su escena: la del interino y la del
      // pueblo no dejan hito y se apuntan aquí.
      switch (cinturon) {
        case _Cinturon.ganado || _Cinturon.puebloGanado:
          m.cine(TipoDeCine.campeon, detalle: cinturon == _Cinturon.puebloGanado ? 'El cinturón del pueblo' : '');
        case _Cinturon.interinoGanado:
          m.cine(TipoDeCine.interino, detalle: m.currentLeague?.name ?? '', manda: true);
          m.ponerEnPortada('Campeón interino de ${m.currentLeague?.name ?? ''}', interino: true);
        case _Cinturon.retenido || _Cinturon.interinoRetenido || _Cinturon.puebloRetenido:
          m.cine(TipoDeCine.retenido);
        default:
          break;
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
        alViralizar: isKots || isAmateur || exhibicion
            ? null
            : (int ganados) {
                final int n = m.hacerViralElFinal(ganados);
                _autoSave();
                return n;
              },
        seguidoresGanados: player.socialMediaFollowers - seguidoresAntes,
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
        cartas: cartasNuevas,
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
        avisar(context, aviso);
      }

      // Uno a pantalla completa tras ganar; tras perder no, y en las primeras
      // peleas de la carrera tampoco.
      if (pideAnuncioTrasPelear(gano: resultEngine.wonBy(player), pausas: m.pausasVividas)) {
        await AdService.showInterstitialIfNeeded(context);
      }
      if (mounted) await _abrirGala();
  }

  Future<void> _ruedaDePrensa(SituacionPrensa situacion, Fighter rival) async {
    final m = widget.manager;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => RuedaPrensaScreen(
        pregunta: preguntaPara(situacion, nuevoAzar()),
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
      builder: (_) => GalaScreen(
        gala: gala,
        recompensa: gala.ganados == 0
            ? null
            : RecompensaUnaVez(
                key: const Key('galaDoble'),
                titulo: 'Premio doble',
                descripcion: 'Los patrocinadores de la gala doblan lo que te llevas esta noche.',
                premio: '+${fmtDinero(gala.ganados * gala.dineroPorPremio)}',
                alCobrar: () {
                  final int n = m.cobrarLaGalaDoble(gala);
                  sfx(Sfx.coin);
                  _autoSave();
                  return '${traducir('Premio doble')}: +${fmtDinero(n)}';
                },
              ),
      ),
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
    // Al buzón, sin aviso: bajaba uno en cada paso (el jugador: "que no salgan
    // tantos").
    m.alBuzon('Prensa', ultima, tipo: 'prensa');
    if (mounted) setState(() {});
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
      avisar(context, motivo);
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
      avisar(context, motivo);
      return;
    }
    final double? precision = await jugarSesion(context, minijuegoPara(skills),
        entrenando: skills.map(widget.manager.nombreDeHabilidad).join(' + '));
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
        if (m.elEquipoTeEspera) break;
        if (m.currentOffer != null || m.currentLeagueOffer != null) break;
        if (m.pendingSponsorOffer != null) break;
        if (m.pendingAgentOffer != null || m.pendingAgentRenewalOffer != null) break;
        if (m.injuredWeeks > 0) break;
        if (m.viajePorDecidir) break; // cuándo viajas a la pelea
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

  /// Pasa la baja o la suspensión de una vez, descansando, hasta el alta. Se
  /// para si llega algo que decidir.
  void _saltarHastaElAlta() {
    final m = widget.manager;
    if (_paraEnElMomentoClave()) return;
    final int antes = m.currentAbsWeek;
    final bool parado = m.injuredWeeks <= 0 && m.parado != null;
    setState(() {
      for (int i = 0; i < 400; i++) {
        if (m.injuredWeeks <= 0 && !m.suspendido && m.parado == null) break;
        if (m.isRetired || m.algoDeHoy != null || m.pendingEvent != null || m.galaPendiente != null) break;
        if (m.elEquipoTeEspera) break;
        if (m.currentOffer != null || m.currentLeagueOffer != null || m.pendingSponsorOffer != null) break;
        if (m.pendingAgentOffer != null || m.pendingAgentRenewalOffer != null || m.clausulaPendiente) break;
        if (m.money <= -5000) break;
        m.descansarLesionado();
      }
    });
    final int dias = (m.currentAbsWeek - antes) * 2;
    if (dias > 0) {
      _avisarArriba(m.injuredWeeks <= 0 && !m.suspendido && m.parado == null
          ? (parado ? 'Vuelves a entrenar tras $dias días.' : 'Alta médica tras $dias días.')
          : 'Pasan $dias días y hay algo que mirar.');
    }
    _postActionChecks();
  }

  void _restInjury() {
    if (_paraEnElMomentoClave()) return;
    setState(() {
      widget.manager.descansarLesionado();
    });
    _postActionChecks();
  }


  // ==========================================================================
  // --- HELPERS DE UI ---
  // ==========================================================================





  Widget _campTabButton(String label, String action, IconData icon) {
    bool selected = _campAction == action;
    return Expanded(
      child: MarcaAlApoyar(child: GestureDetector(
        onTap: () => setState(() { _campAction = action; }),
        child: AnimatedContainer(
          duration: AppMotion.of(context, AppMotion.quick),
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          decoration: ShapeDecoration(
              // Degradado en los dos estados: con color en uno, la animación
              // mezcla ambos y la decoración no lo admite.
              gradient: selected ? AppTheme.relieve(AppTheme.skin.primary, 60) : const LinearGradient(colors: [AppColors.card, AppColors.card]),
              shape: CintaBorder(caida: 9, side: BorderSide(color: selected ? AppColors.gold : AppColors.border, width: selected ? 1.5 : 1.0))),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: selected ? AppTheme.skin.onPrimary : AppColors.muted, size: 18.0),
            const SizedBox(height: 4.0),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Tx(label,
                    maxLines: 1,
                    style: AppTheme.display(
                        size: 12.5, spacing: 0.4, color: selected ? AppTheme.skin.onPrimary : AppColors.muted)),
              ),
            ),
          ]),
        ),
      )),
    );
  }




  // ==========================================================================
  // ══════════════════════════════════════════════════════════════════════
  // TUTORIAL / GUÍA DEL JUEGO
  // ══════════════════════════════════════════════════════════════════════
  // ── Notificaciones ocasionales de anuncio ───────────────────────────────
  // Aparece raramente (~5% de los avances) cuando el dinero es bajo
  void _maybeShowAdNotification() {
    final rng = nuevoAzar();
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
    // Pasada una noche, la otra que tenías firmada es la próxima.
    widget.manager.pasaLaSegundaFecha();
    _guardarTrasPintar();
    _actualizarPiel();
    // Usar addPostFrameCallback para mostrar diálogos DESPUÉS del rebuild
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      // Primero, la escena de lo que acaba de pasar (boda, hijo, contrato...).
      if (widget.manager.cinesPendientes.isNotEmpty) {
        if (hayCinematicas(context)) {
          await verCinesPendientes(context, widget.manager.cinesPendientes);
          if (!mounted) return;
        } else {
          widget.manager.cinesPendientes.clear();
        }
      }
      // El fin de carrera manda sobre cualquier otra notificación: si el
      // peleador se ha retirado esta semana no tiene sentido ofrecerle
      // patrocinios ni rescates de deuda.
      if (widget.manager.isRetired) {
        _goToRetirement();
        return;
      }
      if (widget.manager.decidesSiEraLaUltima) {
        _decidirSiEraLaUltima();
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

  bool _decidiendoLaUltima = false;

  /// La última pelea ha terminado: en la jaula se decide (lib/ultima_pelea.dart).
  Future<void> _decidirSiEraLaUltima() async {
    if (_decidiendoLaUltima || !mounted) return;
    _decidiendoLaUltima = true;
    await Navigator.of(context).push(MaterialPageRoute<void>(
        fullscreenDialog: true, builder: (_) => DespuesDeLaUltimaScreen(manager: widget.manager)));
    _decidiendoLaUltima = false;
    if (!mounted) return;
    setState(() {});
    _postActionChecks();
  }

  Future<void> _anunciarLaUltima() async {
    final bool? hecho = await Navigator.of(context)
        .push(MaterialPageRoute<bool>(builder: (_) => AnunciarLaUltimaScreen(manager: widget.manager)));
    if (hecho != true || !mounted) return;
    setState(() {});
    _onItemTapped(0);
    _postActionChecks();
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

  void _avisarArriba(String texto) => avisar(context, texto);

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

  void _resolveEvent(int opcion) {
    final m = widget.manager;
    final String titulo = m.pendingEvent?.title ?? '';
    // El montaje de entrenamiento (huevos.dart) arranca con su música.
    if (opcion == 0 && m.pendingEvent?.epico == true) {
      sfx(Sfx.levelUp);
      Haptics.hito();
    }
    final String resultado = m.decidir(opcion);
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

  /// Adónde ir al abrir una app desde el buscador: su pestaña y la de dentro.
  String? _destinoEn, _destinoSub;

  /// Lo pide la app al abrirse y se gasta: la siguiente vez abre como siempre.
  (String?, String?) _tomarDestino() {
    final (String?, String?) d = (_destinoEn, _destinoSub);
    if (_destinoEn != null || _destinoSub != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _destinoEn = _destinoSub = null);
    }
    return d;
  }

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
          padding: const EdgeInsets.all(12),
          decoration: AppTheme.panel(
            color: Color.alphaBlend(AppColors.danger.withValues(alpha: 0.08), AppColors.card),
            border: AppColors.danger.withValues(alpha: 0.45),
            cut: AppCut.chip,
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                color: AppColors.danger.withValues(alpha: 0.14),
                shape: OctagonBorder(cut: 10, side: BorderSide(color: AppColors.danger.withValues(alpha: 0.6), width: 1.3)),
              ),
              child: const Icon(Icons.hourglass_bottom, color: AppColors.danger, size: 17),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(t('clockRunning'), style: AppTheme.display(size: 13.5, color: AppColors.danger, spacing: 0.6)),
                const SizedBox(height: 3),
                Tx(aviso, style: AppTheme.body(size: 12, color: AppColors.silver, height: 1.4)),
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
    final bool cabeUna = m.porQueNoHayUltimaPelea == null;
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: MmaColors.bgVoid.withValues(alpha: 0.94),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        // Arriba, no en el centro: es donde el jugador ya está mirando.
        alignment: Alignment.topCenter,
        insetPadding: const EdgeInsets.fromLTRB(14, 18, 14, 40),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _decisionCard(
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
          if (cabeUna)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: FilaLinea(
                key: const Key('unaUltimaPelea'),
                titulo: 'Anunciar una última pelea',
                detalle: 'Eliges rival, ciudad y quién va contigo',
                icono: Icons.campaign,
                color: AppColors.gold,
                onTap: () {
                  Navigator.pop(ctx, false);
                  _anunciarLaUltima();
                },
              ),
            ),
          ]),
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
  // El techo no se sortea: sale de las primeras peleas, de lo que se entrena y
  // de cómo se cuida uno (lib/techo_vivo.dart). Hasta que se sabe, se enseña
  // cuánto falta. Lo que cuenta no se enseña: es secreto.
  // ==========================================================================
  Widget _buildScoutingCard() {
    final m = widget.manager;
    final f = m.currentFighter;
    final bool sabido = m.techoConocido;

    final Color accent = !sabido
        ? AppColors.gold
        : f.talent >= 72
            ? AppColors.gold
            : f.talent >= 42
                ? AppColors.success
                : AppColors.warning;

    Widget marcha(String que, int llevas, int hacen) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(child: Tx(que, style: AppTheme.body(size: 11.5, color: AppColors.silver))),
              Text('${min(llevas, hacen)}/$hacen', style: AppTheme.stat(size: 12, color: AppColors.chalk)),
            ]),
            const SizedBox(height: 4),
            GlowBar(value: (llevas / hacen).clamp(0.0, 1.0), color: AppColors.gold, height: 6),
          ]),
        );

    return PanelCard(
      etiqueta: 'Informe',
      icono: Icons.auto_awesome,
      acento: accent,
      margin: const EdgeInsets.only(bottom: 12),
      trailing: TagChip(sabido ? f.talentGrade : 'Por ver', color: sabido ? accent : AppColors.muted),
      children: [
        Tx(
            sabido
                ? 'Techo natural en torno a ${f.potentialCap}. Las grandes noches y los años de trabajo todavía pueden moverlo.'
                : 'Tu techo no se sortea: sale de tus primeras peleas, de lo que entrenas y de cómo te cuidas.',
            style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.45)),
        if (!sabido) ...[
          marcha('Peleas, de cualquier deporte', m.peleasParaTuTecho, kPeleasParaElTecho),
          marcha('Sesiones de trabajo', m.trainingSessions, kSesionesParaElTecho),
        ],
      ],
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
    final List<int> orden = ev.orden;
    final bool esUnica = orden.length == 1;
    return _decisionCard(
      etiqueta: 'EVENTO',
      icono: Icons.campaign,
      titulo: ev.title,
      descripcion: ev.description,
      consejo: widget.manager.consejoDeHoy,
      // Los botones, iguales y sin orden fijo: ninguna es la buena.
      iguales: !esUnica,
      opcionA: ev.opcion(orden[0]),
      opcionB: esUnica ? null : ev.opcion(orden[1]),
      onA: () => _resolveEvent(orden[0]),
      onB: esUnica ? null : () => _resolveEvent(orden[1]),
      opcionC: orden.length > 2 ? ev.opcion(orden[2]) : null,
      onC: orden.length > 2 ? () => _resolveEvent(orden[2]) : null,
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
    // Depende de si la carrera es la pantalla de arriba: al volver, se rehace.
    final bool arriba = ModalRoute.of(context)?.isCurrent ?? true;
    if (arriba && !_arriba) _vueltas++;
    _arriba = arriba;
    _llevarALoQueToca();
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
                // Solo se rehace la pestaña que se ve (PestanaQuieta).
                children: [
                  PestanaQuieta(visible: _selectedIndex == 0, version: _datos, calentarTras: const Duration(milliseconds: 1500), builder: (_) => PistaDeMas(child: _tabInicio())),
                  PestanaQuieta(
                      visible: _selectedIndex == 1,
                      version: _datos,
                      calentarTras: const Duration(milliseconds: 1200),
                      builder: (_) => PistaDeMas(child: widget.manager.entrenando ? _tabEstablo() : _tabPeleador())),
                  PestanaQuieta(visible: _selectedIndex == 2, version: _datos, calentarTras: const Duration(milliseconds: 1800), builder: (_) => _tabGym()),
                  PestanaQuieta(visible: _selectedIndex == 3, version: _datos, calentarTras: const Duration(milliseconds: 2400), builder: (_) => PistaDeMas(child: _tabRanking())),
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
    final String playerHandle = m.tuArroba;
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
              // La cabecera: tú, con los brazos en alto.
              SizedBox(
                height: 96,
                width: double.infinity,
                child: FotoDeEscena(Escena.celebra, f.name, color: piel, alignment: const Alignment(0, -0.3)),
              ),
              Positioned(
                left: 14,
                top: 60,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(color: SocialColors.fondo, shape: BoxShape.circle),
                  // Tus iniciales, como en el ranking y en la ficha.
                  child: _Iniciales(f.name, color: piel, tam: 72),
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

          if (m.modoDeAficion != Modo.apagado && m.mundo.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: FilaLinea(
                key: const Key('verAficion'),
                titulo: 'La afición',
                detalle: 'Quién te sigue, las peñas y lo que se dice',
                icono: Icons.flag,
                margin: EdgeInsets.zero,
                onTap: () async {
                  await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => AficionScreen(manager: m)));
                  if (mounted) setState(() {});
                },
              ),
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
    return MarcaAlApoyar(activo: enabled, forma: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), child: GestureDetector(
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
    ));
  }

  /// Una publicación: avatar, nombre (con verificado si es una cuenta grande),
  /// usuario y hora, el texto y la fila de respuestas, reposts, me gusta y
  /// visualizaciones. Las cifras salen de los me gusta, no del azar.
  Widget _buildFeedPostCard(SocialPost post) {
    final String ini = post.author.isNotEmpty ? post.author[0].toUpperCase() : '?';
    // Los creadores reales (lib/creadores.dart), con su foto, su nombre y su
    // @ de X; también en lo guardado con las cuentas inventadas de antes.
    final Creador? creador = post.isPlayer ? null : creadorDeCuenta(post.author, post.handle);
    final String autor = creador?.nombreX ?? post.author;
    final String arroba = creador?.handleX ?? post.handle;
    final Medio? medio = creador != null ? null : kMedios.where((x) => x.handle == post.handle).firstOrNull;
    final bool cuentaOficial = !post.isPlayer &&
        (post.handle.endsWith('official') ||
            post.handle.endsWith('_oficial') ||
            post.handle == kPodcast.handle);
    final Color c = post.isPlayer ? AppTheme.skin.ink : ChatColors.deNombre(post.author);
    // A una persona real no se le pone una insignia que no tiene.
    final bool verificado = post.isPlayer
        ? widget.manager.currentFighter.socialMediaFollowers >= 100000
        : creador == null && post.likes >= 400;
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
          if (creador != null)
            // Su foto lleva a su perfil en Redes (y de ahí, a su canal).
            Builder(
              builder: (ctx) => Pressable(
                scale: 0.94,
                sonido: Sfx.select,
                onTap: () => abrirPerfilEnRedes(ctx, widget.manager, creador, alCambiar: () => _revision.value++),
                child: FotoDeCreador(creador, tam: 40),
              ),
            )
          else if (medio != null)
            LogoDeMedio(medio.id, tam: 40)
          else if (cuentaOficial)
            // Una promotora o una agencia: su escudo, no una cara.
            Container(
              width: 40,
              height: 40,
              decoration: ShapeDecoration(
                shape: const OctagonBorder(cut: 11),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color.lerp(c, Colors.white, 0.1)!, Color.lerp(c, Colors.black, 0.5)!],
                ),
              ),
              alignment: Alignment.center,
              child: Text(ini,
                  style: AppTheme.display(size: 17, color: c.computeLuminance() > 0.5 ? const Color(0xFF1A1206) : Colors.white)),
            )
          else if (post.isPlayer)
            _Iniciales(post.author, color: c, tam: 40)
          else
            CaraDePersona(post.author, tam: 40, color: c),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                // El nombre manda sobre la @: como en las redes de verdad.
                Flexible(
                  flex: 3,
                  child: Tx(autor,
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
                  flex: 1,
                  child: Text(arroba,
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
                FighterMark(rival.name, color: AppTheme.rival, size: 56),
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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: ShapeDecoration(color: AppColors.gold.withValues(alpha: 0.08), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: AppColors.gold.withValues(alpha: 0.3)))),
            // Lo que entra al mes y cuántos huecos están ocupados, cada cifra con su nombre.
            child: Row(children: [
              const Icon(Icons.payments, color: AppColors.gold, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Tx('Ingresos al mes'.toUpperCase(), style: AppTheme.label(size: 8.5)),
                  Text(fmtDinero(totalIncome), style: AppTheme.stat(size: 18, color: AppColors.gold)),
                ]),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Tx('Huecos'.toUpperCase(), style: AppTheme.label(size: 8.5)),
                Text('${m.activeSponsors.length}/${m.huecosDeMarca}', style: AppTheme.stat(size: 18, color: AppColors.text)),
              ]),
            ]),
          ),

        // Los contratos firmados.
        for (int si = 0; si < m.activeSponsors.length; si++) _buildSponsorSlot(m, si),
        // Los huecos libres, juntos en una fila: cuántos quedan se ve de un vistazo.
        if (!m.marcasLlenas)
          Container(
            key: const Key('huecosDeMarca'),
            margin: const EdgeInsets.only(bottom: 8, top: 2),
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
            decoration: AppTheme.panel(color: AppColors.surface, cut: AppCut.chip),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                for (int si = m.activeSponsors.length; si < m.huecosDeMarca; si++) ...[
                  if (si > m.activeSponsors.length) const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 54,
                      alignment: Alignment.center,
                      decoration: ShapeDecoration(
                        shape: CorteBorder(
                            cut: AppCut.chip, side: BorderSide(color: AppColors.gold.withValues(alpha: 0.28), width: 1.2)),
                      ),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.add, color: AppColors.gold.withValues(alpha: 0.7), size: 18),
                        const SizedBox(height: 2),
                        Tx('Hueco ${si + 1}', style: AppTheme.label(size: 9, color: AppColors.muted)),
                      ]),
                    ),
                  ),
                ],
              ]),
              const SizedBox(height: 8),
              Tx('Las marcas llegan con victorias, seguidores y tirón.',
                  textAlign: TextAlign.center, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            ]),
          ),

        if (m.precioDelHueco case final int precio) ...[
          Tx('Lo que firmas se cumple hasta el final. Para tener más marcas a la vez, abre otro hueco.',
              textAlign: TextAlign.center, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          const SizedBox(height: 6),
          GhostButton(
            key: const Key('abrirHueco'),
            label: 'Abrir otro hueco · ${fmtDinero(precio)}',
            icon: Icons.add_business,
            height: 40,
            color: AppColors.gold,
            onPressed: m.money < precio
                ? null
                : () {
                    final String dicho = m.comprarHuecoDeMarca();
                    _recarga(() {});
                    avisar(context, dicho);
                  },
          ),
          const SizedBox(height: 8),
        ] else
          Tx('Lo que firmas se cumple hasta el final.',
              textAlign: TextAlign.center, style: AppTheme.body(size: 11.5, color: AppColors.muted)),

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
                Expanded(child: CtaButton(label: m.marcasLlenas ? 'SLOTS LLENOS' : 'FIRMAR', onPressed: m.marcasLlenas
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
      decoration: AppTheme.panel(
        color: AppColors.surface,
        border: contract.isExpiring ? AppColors.gold.withValues(alpha: 0.5) : AppColors.border,
        cut: AppCut.chip,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          // El logo de la marca: sus iniciales en su color.
          Container(
            width: 38,
            height: 38,
            margin: const EdgeInsets.only(right: 10),
            alignment: Alignment.center,
            // Sin esquinas redondeadas: el corte de la casa.
            decoration: ShapeDecoration(
              shape: const CorteBorder(cut: 9),
              gradient: LinearGradient(colors: [
                HSLColor.fromAHSL(1, (contract.sponsor.name.hashCode.abs() % 360).toDouble(), 0.6, 0.45).toColor(),
                HSLColor.fromAHSL(1, (contract.sponsor.name.hashCode.abs() % 360).toDouble(), 0.6, 0.25).toColor(),
              ]),
            ),
            child: Text(
                contract.sponsor.name.split(' ').where((w) => w.isNotEmpty).take(2).map((w) => w[0]).join().toUpperCase(),
                style: AppTheme.display(size: 16, color: Colors.white)),
          ),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(contract.sponsor.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(size: 13.5, color: AppColors.text, weight: FontWeight.w800)),
              Tx('Quedan ${contract.monthsRemaining} mes(es)  ·  ${contract.durationLabel}',
                  style: AppTheme.body(size: 11, color: contract.isExpiring ? AppColors.gold : AppColors.muted)),
            ]),
          ),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(fmtDinero(widget.manager.contractActualIncome(contract)), style: AppTheme.stat(size: 16, color: AppColors.gold)),
            Tx('Al mes'.toUpperCase(), style: AppTheme.label(size: 8)),
          ]),
        ]),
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
              Tx(t('renewalOffer'), style: AppTheme.display(size: 13, color: AppColors.gold, spacing: 0.6)),
              const SizedBox(height: 4),
              Tx(renewal.pitch, style: AppTheme.body(size: 11.5, color: AppColors.silver, height: 1.4)),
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
        ],
      ]),
    );
  }



  // =========================================================================
  // --- SECCIÓN REPRESENTANTE ---
  // =========================================================================
  /// El caso que te hace, lo que te prometió y en qué le pides que trabaje.
  Widget _loTuyoConElAgente(ConTuAgente c) {
    final m = widget.manager;
    final int multa = m.multaDelAgente;
    Widget linea(IconData icono, String texto, {Color color = AppColors.silver}) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icono, size: 15, color: color),
            const SizedBox(width: 8),
            Expanded(child: Tx(texto, style: AppTheme.body(size: 12.5, color: color, height: 1.3))),
          ]),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      linea(Icons.phone_in_talk, textoDeLaAtencion(m.tuAtencion)),
      linea(Icons.handshake, textoDeLaConfianza(c.confianza)),
      linea(Icons.receipt_long, m.resumenDe(c)),
      if (c.traido > 0) linea(Icons.trending_up, 'Ha sacado ${enDolares(c.traido)} más de lo que te ofrecían.', color: AppColors.success),
      if (c.alcance == Alcance.peleasYMarcas) linea(Icons.workspace_premium, 'También lleva tus marcas, y cobra de ellas.'),
      if (c.promesa != PromesaDeAgente.ninguna)
        linea(Icons.flag, 'Te prometió: ${traducir(nombreDeLaPromesa(c.promesa)).toLowerCase()}. Hasta ${c.promesaHasta ~/ 12}.',
            color: AppColors.gold),
      if (multa > 0) linea(Icons.gavel, 'Irte antes de tiempo te cuesta ${enDolares(multa)}.', color: AppColors.warning),
      const SizedBox(height: 12),
      Tx('En qué trabaja'.toUpperCase(), style: AppTheme.label(size: 9.5)),
      const SizedBox(height: 6),
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final e in Encargo.values)
          ChipCinta(nombreDelEncargo(e), key: Key('encargo_${e.name}'), elegida: c.encargo == e, onTap: () {
            final String? no = m.porQueNoLeEncargas(e);
            if (no != null) {
              if (c.encargo != e) avisar(context, no, color: AppColors.warning);
              return;
            }
            setState(() => m.encargarle(e));
            _autoSave();
          }),
      ]),
      if (m.puedesPedirleRebaja) ...[
        const SizedBox(height: 10),
        GhostButton(
          key: const Key('pedirRebaja'),
          label: 'Pedirle que cobre menos',
          height: 40,
          onPressed: () {
            final String que = m.pedirleRebaja();
            setState(() {});
            avisar(context, que);
            _autoSave();
          },
        ),
      ],
    ]);
  }

  Widget _buildAgentSection() {
    final m = widget.manager;
    final contract = m.agentContract;
    final offer = m.pendingAgentOffer;
    final agent = m.currentAgent;
    // Un dato del contrato: la cifra arriba, en la letra de los números.
    Widget dato(String valor, String etiqueta, {Color? color}) => Expanded(
          child: Column(children: [
            Tx(valor, maxLines: 1, style: AppTheme.stat(size: 17, color: color ?? AppColors.text)),
            const SizedBox(height: 2),
            Tx(etiqueta.toUpperCase(), maxLines: 1, style: AppTheme.label(size: 8.5)),
          ]),
        );
    Widget emblema(IconData icono, Color color) => Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: color.withValues(alpha: 0.12),
            shape: OctagonBorder(cut: 12, side: BorderSide(color: color.withValues(alpha: 0.55), width: 1.4)),
          ),
          child: Icon(icono, color: color, size: 19),
        );

    return _buildBusinessSection(
      title: 'REPRESENTANTE',
      sectionIcon: Icons.person_pin_outlined,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (m.conRepresentantes && m.isProfessional) ...[
          GhostButton(
            key: const Key('verRepresentantes'),
            label: 'Ver representantes',
            icon: Icons.contacts,
            height: 42,
            onPressed: () async {
              await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => RepresentantesScreen(manager: m)));
              if (!mounted) return;
              setState(() {});
              _autoSave();
            },
          ),
          const SizedBox(height: 12),
        ],
        if (contract != null) ...[
          Row(children: [
            emblema(Icons.business_center, AppColors.gold),
            const SizedBox(width: 11),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(agent.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 17)),
                const SizedBox(height: 3),
                TagChip(agent.tier == 'local' ? 'De tu zona' : agent.tier, color: AppColors.gold),
              ]),
            ),
          ]),
          const SizedBox(height: 8),
          Tx(agent.description, style: AppTheme.body(size: 12, color: AppColors.silver, height: 1.4)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 9),
            decoration: AppTheme.panel(color: AppColors.surface, cut: AppCut.chip),
            child: Row(children: [
              dato('${agent.feePercentage}%', 'Comisión'),
              dato('+${agent.reputationBonus}', 'Tirón', color: AppColors.success),
              dato(contract.monthsRemaining == 1 ? '1 mes' : '${contract.monthsRemaining} meses', 'Quedan',
                  color: contract.isExpiring ? AppColors.gold : null),
            ]),
          ),
          if (m.conRepresentantes && m.conTuAgente != null) _loTuyoConElAgente(m.conTuAgente!),
          if (contract.isExpiring) ...[
            const SizedBox(height: 8),
            Row(children: [
              const Icon(Icons.schedule, size: 14, color: AppColors.gold),
              const SizedBox(width: 6),
              Expanded(
                child: Tx('El contrato está a punto de acabar.',
                    style: AppTheme.body(size: 12, color: AppColors.gold, weight: FontWeight.w600)),
              ),
            ]),
          ],
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: SizedBox(
              width: 150,
              child: GhostButton(
                label: t('terminate'),
                icon: Icons.person_remove,
                height: 36,
                color: AppColors.danger,
                onPressed: () => setState(() {
                  final msg = m.fireAgent();
                  avisar(context, msg, color: AppColors.danger);
                  _autoSave();
                }),
              ),
            ),
          ),
        ] else if (offer == null)
          const EmptyNote(
            icono: Icons.person_off,
            texto: 'Sin representante: llevas tu carrera tú solo. Los agentes llaman cuando tu nombre tira: ganando y con público.',
          ),
        if (offer != null) ...[
          if (contract != null) const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: AppTheme.panel(
              color: Color.alphaBlend(AppColors.gold.withValues(alpha: 0.07), AppColors.surface),
              border: AppColors.gold.withValues(alpha: 0.45),
              cut: AppCut.chip,
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                emblema(Icons.person_add, AppColors.gold),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tx('Te quiere representar'.toUpperCase(), style: AppTheme.label(size: 9.5, color: AppColors.gold)),
                    Tx(offer.agent.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 16)),
                  ]),
                ),
              ]),
              const SizedBox(height: 8),
              Tx(offer.pitch, style: AppTheme.body(size: 12, color: AppColors.silver, height: 1.4).copyWith(fontStyle: FontStyle.italic)),
              const SizedBox(height: 10),
              Row(children: [
                dato('${offer.agent.feePercentage}%', 'Comisión'),
                dato('+${offer.agent.reputationBonus}', 'Tirón', color: AppColors.success),
                dato('${offer.proposedMonths}', 'Meses'),
              ]),
              if (contract != null) ...[
                const SizedBox(height: 8),
                Tx('Para firmar, antes tienes que romper con el que tienes.',
                    style: AppTheme.body(size: 11.5, color: AppColors.muted)),
              ],
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: GhostButton(label: 'RECHAZAR', onPressed: () => setState(() { m.declineAgentOffer(); }))),
                const SizedBox(width: 10),
                Expanded(child: CtaButton(label: 'ACEPTAR', onPressed: contract != null ? null : () => setState(() {
                    final msg = m.acceptAgentOffer();
                    avisar(context, msg);
                  }))),
              ]),
            ]),
          ),
        ],
      ]),
    );
  }

  Widget _buildGymDropdown() {
    final m = widget.manager;
    // En las montañas no eliges gimnasio: estás allí.
    if (m.mesesLejos > 0) {
      return OctaCard(
        key: const Key('entrenasLejos'),
        child: Row(children: [
          Icon(Icons.terrain, color: AppTheme.skin.ink, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(kEscuelaDeLasMontanas.name, style: AppTheme.body(size: 14, weight: FontWeight.w700)),
              const SizedBox(height: 2),
              Tx(m.mesesLejos == 1 ? 'Vuelves en un mes' : 'Vuelves en ${m.mesesLejos} meses',
                  style: AppTheme.body(size: 12, color: AppColors.muted)),
            ]),
          ),
        ]),
      );
    }
    final List<Gym> abiertos = m.gimnasiosAbiertos;
    final List<Gym> cerrados = [for (final g in m.todosLosGimnasios) if (!m.sePuedeEntrenarEn(g)) g];
    final Gym? cur = widget.manager.currentGym;
    final Gym valor = cur != null && abiertos.contains(cur)
        ? cur
        : (abiertos.isNotEmpty ? abiertos.first : availableGyms.first);
    final selector = SelectorDeOpcion<Gym>(
      key: const Key('selectorGimnasio'),
      etiqueta: 'Gimnasio',
      icono: Icons.fitness_center,
      valor: valor,
      opciones: abiertos.isEmpty ? [valor] : abiertos,
      titulo: (g) => g.name,
      detalle: (g) => m.porQueNoPuedesIr(g) ??
          (m.teMudasPor(g)
              ? 'Te mudarás a ${m.baseDelGimnasio(g)!.ciudad}. Mudanza: ${fmtDinero(m.costeDeIrA(g))}'
              : g.description),
      precio: (g) => m.cuotaDe(g) > 0 ? '${fmtDinero(m.cuotaDe(g))}/mes' : 'Sin cuota',
      alElegir: (g) {
        final bool cambiaDeCiudad = m.teMudasPor(g);
        String dicho = '';
        setState(() => dicho = m.entrenarEn(g));
        if (cambiaDeCiudad) avisar(context, dicho);
      },
    );
    // Los que ya no: primero los que tienen que ver contigo.
    final List<Gym> contigo = [
      for (final g in cerrados)
        if (!m.estaCerrado(g) || m.tusAnosEn(g.clave).isNotEmpty) g,
    ];
    if (cerrados.isEmpty) return selector;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      selector,
      for (final g in cerrados.length <= 4 ? cerrados : contigo.take(5))
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(children: [
            Icon(m.estaCerrado(g) ? Icons.lock : Icons.block, size: 14, color: AppColors.muted),
            const SizedBox(width: 7),
            Expanded(
              child: Tx(m.estaCerrado(g)
                      ? '${g.name}: cerró para siempre'
                      : m.teVetan(g)
                          ? '${g.name}: no te dejan entrar'
                          : '${g.name}: queda a horas de tu casa',
                  style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            ),
          ]),
        ),
    ]);
  }

  /// Tu academia, cuando ya la tienes: en oro, con lo que tiene dentro.
  Widget _buildPlayerGymBadge(PlayerGym gym) {
    Widget dato(String valor, String etiqueta) => Expanded(
          child: Column(children: [
            Tx(valor, maxLines: 1, style: AppTheme.stat(size: 16)),
            const SizedBox(height: 2),
            Tx(etiqueta, maxLines: 1, style: AppTheme.label(size: 8.5)),
          ]),
        );
    return OctaCard(
      key: const Key('tuAcademia'),
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      color: Color.alphaBlend(AppColors.gold.withValues(alpha: 0.07), AppColors.card),
      border: AppColors.gold.withValues(alpha: 0.5),
      onTap: _abrirTuGimnasio,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Icon(Icons.home_work, color: AppColors.gold, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Tx(gym.name.toUpperCase(),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 16, color: AppColors.gold)),
          ),
          TagChip('Nivel ${gym.level}', color: AppColors.gold),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, color: AppColors.gold, size: 20),
        ]),
        const SizedBox(height: 3),
        Tx(gym.levelLabel,
            maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        const SizedBox(height: 10),
        Row(children: [
          dato('${gym.effectiveQualityMultiplier}x', 'CALIDAD'),
          dato('${gym.coaches.length}', 'COACHES'),
          dato('${gym.facilities.length}', 'EQUIPOS'),
          dato(fmtDinero(widget.manager.costeDeTuGimnasio), 'AL MES'),
        ]),
        // Lo que atrae: cuánto y qué sparring da.
        if (widget.manager.entrenador == null) ...[
          const SizedBox(height: 10),
          Row(children: [
            Tx('ATRACTIVO', style: AppTheme.label(size: 8.5)),
            const SizedBox(width: 8),
            Expanded(
              child: GlowBar(value: widget.manager.atractivoDeTuGimnasio / 100, color: AppColors.gold, height: 6),
            ),
            const SizedBox(width: 8),
            Tx('${widget.manager.atractivoDeTuGimnasio}', style: AppTheme.stat(size: 13, color: AppColors.gold)),
            const SizedBox(width: 8),
            for (int i = 0; i < widget.manager.tironDeTuGimnasio.techoDeSparring; i++)
              const Icon(Icons.star, color: AppColors.gold, size: 12),
          ]),
        ],
      ]),
    );
  }

  // =========================================================================
  // --- GYM PROPIO: BOTÓN DE ENTRADA + BOTTOM SHEET ---
  // =========================================================================

  Widget _buildOwnGymEntryButton() {
    final m = widget.manager;
    final gym = m.playerGym;
    if (gym != null) return const SizedBox.shrink();
    return FilaLinea(
      key: const Key('tuAcademia'),
      titulo: t('myOwnGym'),
      detalle: 'Construye tu propia academia. Necesitas \$1,000,000.',
      icono: Icons.home_work,
      onTap: _abrirTuGimnasio,
    );
  }

  /// La calidad de un entrenador: cinco estrellas, las suyas en oro.
  Widget _estrellasDeCoach(int calidad) => Semantics(
        label: '$calidad/5',
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (int i = 0; i < 5; i++)
            Icon(i < calidad ? Icons.star : Icons.star_border,
                size: 12, color: i < calidad ? AppColors.gold : AppColors.faint),
        ]),
      );

  /// El rótulo de cada bloque de la academia, con su botón a la derecha.
  Widget _rotuloAcademia(String texto, {String? boton, IconData? icono, VoidCallback? alPulsar}) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Row(children: [
        Container(width: 4, height: 14, color: AppColors.gold),
        const SizedBox(width: 8),
        Expanded(child: Tx(texto.toUpperCase(), style: AppTheme.display(size: 14, color: AppColors.text))),
        if (boton != null)
          SizedBox(
            width: 132,
            child: GhostButton(
                key: Key('academia-$texto'), label: boton, icon: icono, height: 34, color: AppColors.gold, onPressed: alPulsar),
          ),
      ]),
    );
  }

  /// Sin gimnasio: lo que cuesta y el botón de construirlo.
  Widget _construirTuGimnasio() {
    final m = widget.manager;
    const int cuesta = Manager.playerGymBuildCost;
    final bool llega = m.money >= cuesta;
    final bool entrenando = m.entrenador != null;
    return TarjetaConPortada(
      key: const Key('construirTuGimnasio'),
      portada: PortadaDeTarjeta(
        etiqueta: 'Tu próximo paso',
        icono: Icons.home_work,
        titulo: t('myOwnGym'),
        foto: Escena.entreno,
        clave: m.currentFighter.name,
        aire: 72,
      ),
      children: [
        Tx('Construye tu propio centro de entrenamiento. Contrata entrenadores, instala equipamiento de élite y crea las mejores condiciones posibles.',
            style: AppTheme.body(size: 15, color: AppColors.text, height: 1.5)),
        const SizedBox(height: 16),
        const VentajaDeAcademia(
          icono: Icons.sports_kabaddi,
          titulo: 'Tus técnicos',
          detalle: 'Cada uno mejora lo suyo. Cuanta más reputación tengas, mejores vienen.',
        ),
        const VentajaDeAcademia(
          icono: Icons.fitness_center,
          titulo: 'Tu equipamiento',
          detalle: 'Instalas lo que te falte y subes el local de nivel.',
        ),
        if (entrenando)
          const VentajaDeAcademia(
            icono: Icons.groups,
            titulo: 'La casa de tu establo',
            detalle: 'Tu establo entrena aquí.',
          )
        else
          const VentajaDeAcademia(
            icono: Icons.groups,
            titulo: 'Gente que viene a ti',
            detalle: 'Compañeros y sparring sin pagar: cuanto mejor el local y mejor tú, más y mejores.',
          ),
        const SizedBox(height: 4),
        BarraDeAhorro(
          llevas: m.money,
          cuesta: cuesta,
          textoLlevas: fmtDinero(m.money),
          textoCuesta: fmtDinero(cuesta),
          pie: llega
              ? 'Ya puedes construirlo. Mantenerlo cuesta desde ${fmtDinero(2000)} al mes.'
              : 'Te faltan ${fmtDinero(cuesta - m.money)}. Mantenerlo cuesta desde ${fmtDinero(2000)} al mes.',
        ),
        const SizedBox(height: 14),
        CtaButton(label: t('buildGym'), icon: Icons.construction, onPressed: llega ? () => _showBuildGymDialog(m) : null),
      ],
    );
  }

  /// La cabecera de tu gimnasio: el nombre en oro, el nivel en el octógono.
  Widget _cabeceraDeTuGimnasio(PlayerGym gym) {
    Widget dato(String valor, String etiqueta) => Expanded(
          child: Column(children: [
            Text(valor, maxLines: 1, style: AppTheme.stat(size: 17, color: AppColors.text)),
            const SizedBox(height: 2),
            Tx(etiqueta.toUpperCase(), maxLines: 1, style: AppTheme.label(size: 8.5)),
          ]),
        );

    return Container(
      decoration: AppTheme.panel(
        color: Color.alphaBlend(AppColors.gold.withValues(alpha: 0.07), AppColors.card),
        border: AppColors.gold.withValues(alpha: 0.45),
      ),
      // Tu local, con una foto del entreno a la derecha que se funde con la tarjeta.
      child: FotoEnTarjeta(
        foto: Escena.entreno,
        clave: gym.name,
        ancho: 0.55,
        child: Padding(
      padding: const EdgeInsets.fromLTRB(11, 11, 11, 11),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              gradient: Marca.metal,
              shape: OctagonBorder(cut: 14, side: const BorderSide(color: Marca.tinta, width: 1.6)),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('${gym.level}', style: AppTheme.stat(size: 18, color: Marca.tinta)),
              Tx('Nivel'.toUpperCase(), style: AppTheme.label(size: 7, color: Marca.tinta)),
            ]),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(gym.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 17, color: AppColors.gold)),
              Tx(gym.levelLabel, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(size: 11.5, color: AppColors.silver)),
              // Huevo de Pascua: el lema de la pared.
              if (esCobraKai(gym.name))
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Tx('«$kLemaCobraKai»',
                      style: AppTheme.display(size: 13, color: AppColors.danger, spacing: 1)),
                ),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: AppTheme.panel(color: AppColors.surface, cut: AppCut.chip),
          child: Row(children: [
            dato('${gym.effectiveQualityMultiplier}x', 'Calidad'),
            dato('${gym.coaches.length}', 'Coaches'),
            dato('${gym.facilities.length}', 'Equipos'),
            dato(fmtDinero(widget.manager.costeDeTuGimnasio), 'Al mes'),
          ]),
        ),
      ]),
      ),
      ),
    );
  }

  /// Subir de nivel el local (y el descuento del anuncio).
  List<Widget> _mejorarTuGimnasio(PlayerGym gym) {
    final m = widget.manager;
    return [
      if (!gym.isMaxLevel)
        Builder(builder: (ctx) {
          final fullCost = gym.upgradeCost ?? 0;
          final discCost = (fullCost * 0.80).toInt(); // 20% descuento
          final PlayerGym siguiente = PlayerGym(name: gym.name, level: gym.level + 1);
          return TarjetaConPortada(
            key: const Key('mejoraDeTuGimnasio'),
            portada: PortadaDeTarjeta(
              etiqueta: 'Siguiente nivel',
              icono: Icons.upgrade,
              titulo: siguiente.levelLabel,
              foto: Escena.pabellon,
              clave: '${gym.name} ${siguiente.level}',
              aire: 24,
            ),
            children: [
              // Lo que da subir: nueve puntos de atractivo por nivel.
              if (m.entrenador == null)
                VentajaDeAcademia(
                  icono: Icons.trending_up,
                  titulo: 'Más atractivo',
                  detalle: 'Nivel ${siguiente.level}: +9 de atractivo. Más gente, y mejor, querrá entrenar aquí.',
                ),
              VentajaDeAcademia(
                icono: Icons.receipt_long,
                titulo: 'Más gasto fijo',
                detalle: 'El local costará ${fmtDinero(2000 * gym.level)} más al mes.',
              ),
            // Botón normal — precio completo
            CtaButton(label: 'MEJORAR GYM — ${fmtDinero(fullCost)}', icon: Icons.upgrade, onPressed: m.money >= fullCost ? () => setState(() {
                final msg = m.upgradePlayerGym();
                                avisar(ctx, msg, color: AppColors.gold);
              }) : null),
            const SizedBox(height: 8),
            // AD: 20% de descuento
            GhostButton(
              label: Compras.vip ? '20% de descuento' : t('watchAd20'),
              icon: Icons.play_circle_outline,
              height: 40,
              color: AppColors.gold,
              onPressed: () async {
                await AdService.showRewarded(
                  ctx,
                  title: t('gymDiscount20'),
                  description:
                      'Ve un anuncio y mejora tu gimnasio por ${fmtDinero(discCost)} en vez de ${fmtDinero(fullCost)}.',
                  rewardLabel: '-20% — solo ${fmtDinero(discCost)}',
                  onRewarded: () {
                    if (m.money < discCost) {
                      avisar(ctx, t('notEnoughEvenDiscount'), color: AppColors.danger);
                      return;
                    }
                    late final String msg;
                    setState(() {
                      msg = m.upgradePlayerGym(precio: discCost);
                                          });
                    avisar(ctx, msg, color: AppColors.gold);
                  },
                );
              },
            ),
          ]);
        }),
    ];
  }

  /// El cuerpo técnico.
  List<Widget> _entrenadoresDeTuGimnasio(PlayerGym gym) {
    final m = widget.manager;
    return [
      _rotuloAcademia('Entrenadores', boton: t('hire'), icono: Icons.person_add,
          alPulsar: () => _showHireCoachDialog(m)),
      if (gym.coaches.isEmpty)
        EmptyNote(icono: Icons.sports_kabaddi, texto: t('noCoaches'))
      else
        for (final coach in gym.coaches)
          FichaDeAcademia(
            icono: Icons.sports_kabaddi,
            tuyo: true,
            titulo: coach.name,
            junto: _puestoDeCoach(coach),
            detalle: coach.description,
            precio: traducir(m.textoDeLaPaga(coach.name)),
            boton: GhostButton(
              key: Key('despedir-${coach.name}'),
              label: 'Despedir',
              height: 40,
              color: AppColors.danger,
              onPressed: () => setState(() { m.fireCoach(coach.name); }),
            ),
          ),
    ];
  }

  /// Lo instalado.
  List<Widget> _instalacionesDeTuGimnasio(PlayerGym gym) {
    final m = widget.manager;
    return [
      _rotuloAcademia('Instalaciones', boton: t('install'), icono: Icons.add,
          alPulsar: () => _showInstallFacilityDialog(m)),
      if (gym.facilities.isEmpty)
        EmptyNote(icono: Icons.fitness_center, texto: t('noGear'))
      else
        for (final f in gym.facilities)
          FichaDeAcademia(
            icono: facilityIconData(f.icon),
            tuyo: true,
            titulo: f.name,
            detalle: f.description,
            precio: '${fmtDinero(f.monthlyMaintenance)}/${traducir('mes')}',
            notaDelPrecio: 'mantenimiento',
          ),
    ];
  }

  /// El puesto y las estrellas de un técnico, debajo de su nombre.
  Widget _puestoDeCoach(Coach c) => Row(children: [
        Flexible(
          child: Tx(c.role, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: AppTheme.body(size: 12, color: AppColors.silver)),
        ),
        const SizedBox(width: 6),
        _estrellasDeCoach(c.quality),
      ]);

  /// Una fila de lo que se puede añadir a la academia: emblema, nombre,
  /// detalle, precio y su botón.
  Widget _filaParaLaAcademia({
    required IconData icono,
    required String titulo,
    Widget? junto,
    required String detalle,
    required String precio,
    String? notaDelPrecio,
    required String boton,
    required VoidCallback? alPulsar,
  }) =>
      FichaDeAcademia(
        icono: icono,
        titulo: titulo,
        junto: junto,
        detalle: detalle,
        precio: precio,
        notaDelPrecio: notaDelPrecio,
        llega: alPulsar != null,
        boton: GhostButton(label: boton, height: 40, color: alPulsar != null ? AppColors.gold : null, onPressed: alPulsar),
      );

  void _showBuildGymDialog(Manager m, {VoidCallback? onChanged}) {
    final String nombre = m.currentFighter.name;
    final String apellido = nombre.split(' ').last;
    final ctrl = TextEditingController(text: '$nombre MMA Academy');
    showDialog(context: context, builder: (ctx) => Dialog(
      key: const Key('dialogoDeConstruir'),
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      backgroundColor: Colors.transparent,
      child: SingleChildScrollView(
        child: TarjetaConPortada(
          margin: EdgeInsets.zero,
          portada: PortadaDeTarjeta(
            etiqueta: 'Obra nueva',
            icono: Icons.construction,
            titulo: t('buildMyGym'),
            foto: Escena.entreno,
            clave: nombre,
          ),
          children: [
            Tx(t('gymNameAsk'), style: AppTheme.body(size: 14.5, color: AppColors.text)),
            const SizedBox(height: 10),
            TextField(
              controller: ctrl,
              style: AppTheme.body(size: 16, color: AppColors.text, weight: FontWeight.w700),
              decoration: InputDecoration(hintText: t('gymNameLabel')),
            ),
            const SizedBox(height: 10),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final (int i, String idea) in [
                '$apellido Team',
                '$apellido Fight Club',
                '$nombre MMA Academy',
              ].indexed)
                ChipCinta(idea, key: Key('nombreDeGimnasio_$i'), elegida: false, onTap: () => ctrl.text = idea),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: Tx('Pagas', style: AppTheme.body(size: 14, color: AppColors.silver))),
              Tx(fmtDinero(Manager.playerGymBuildCost), style: AppTheme.stat(size: 19, color: AppColors.gold)),
            ]),
            Row(children: [
              Expanded(child: Tx('Te quedan', style: AppTheme.body(size: 14, color: AppColors.silver))),
              Tx(fmtDinero(m.money - Manager.playerGymBuildCost), style: AppTheme.stat(size: 19, color: AppColors.text)),
            ]),
            const SizedBox(height: 16),
            BotonesDeDialogo(
              no: 'CANCELAR',
              alNo: () => Navigator.pop(ctx),
              si: 'CONSTRUIR',
              alSi: () {
                Navigator.pop(ctx);
                setState(() {
                  final msg = m.buildPlayerGym(ctrl.text.trim().isEmpty ? '$nombre Academy' : ctrl.text.trim());
                  avisar(context, msg, color: AppColors.gold);
                });
                onChanged?.call();
              },
            ),
          ],
        ),
      ),
    ));
  }

  void _showHireCoachDialog(Manager m, {VoidCallback? onChanged}) {
    final rep = m.currentFighter.reputation;
    final eligible = availableCoaches.where((c) =>
        rep >= c.minReputation && !m.noVolveria(c.name) && (m.playerGym?.coaches.every((e) => e.name != c.name) ?? true)).toList();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      contentPadding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      title: Tx(t('hireCoach'), style: AppTheme.display(size: 20, color: AppColors.gold)),
      content: SizedBox(width: double.maxFinite,
        child: eligible.isEmpty
            ? EmptyNote(icono: Icons.sports_kabaddi, texto: t('noCoachesLevel'))
            : ListView.builder(shrinkWrap: true, itemCount: eligible.length, itemBuilder: (_, i) {
                final c = eligible[i];
                return _filaParaLaAcademia(
                  icono: Icons.person,
                  titulo: c.name,
                  junto: Row(children: [
                    Flexible(
                      child: Tx(c.role, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: AppTheme.body(size: 11, color: AppColors.silver)),
                    ),
                    const SizedBox(width: 6),
                    _estrellasDeCoach(c.quality),
                  ]),
                  detalle: c.description,
                  precio: traducir(m.textoDeLaPaga(c.name)),
                  boton: 'CONTRATAR',
                  alPulsar: () {
                    Navigator.pop(ctx);
                    setState(() { final msg = m.hireCoach(c); avisar(context, msg); });
                    onChanged?.call();
                  },
                );
              }),
      ),
      actions: [GhostButton(label: 'CERRAR', height: 44, onPressed: () => Navigator.pop(ctx))],
    ));
  }

  void _showInstallFacilityDialog(Manager m, {VoidCallback? onChanged}) {
    final installed = m.playerGym?.facilities.map((f) => f.name).toSet() ?? <String>{};
    final available = availableFacilities.where((f) => !installed.contains(f.name)).toList();
    // La clave interna de cada categoría y cómo se le llama en pantalla.
    const cats = ['striking', 'grappling', 'fitness', 'recovery', 'tech'];
    const nombres = {
      'striking': 'Golpeo',
      'grappling': 'Lucha',
      'fitness': 'Físico',
      'recovery': 'Recuperación',
      'tech': 'Tecnología',
    };
    int catIdx = 0;
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx2, setSt) {
      final filtered = available.where((f) => f.category == cats[catIdx]).toList();
      return AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        contentPadding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
        title: Tx(t('installGear'), style: AppTheme.display(size: 20, color: AppColors.gold)),
        content: SizedBox(width: double.maxFinite, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (int i = 0; i < cats.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                ChipCinta(
                  nombres[cats[i]]!,
                  key: Key('categoria-${cats[i]}'),
                  elegida: catIdx == i,
                  cifra: '${available.where((f) => f.category == cats[i]).length}',
                  onTap: () => setSt(() => catIdx = i),
                ),
              ],
            ]),
          ),
          const SizedBox(height: 12),
          ConstrainedBox(constraints: const BoxConstraints(maxHeight: 420), child: filtered.isEmpty
              ? EmptyNote(icono: Icons.check_circle_outline, texto: t('allInstalled'))
              : ListView.builder(shrinkWrap: true, itemCount: filtered.length, itemBuilder: (_, i) {
                  final f = filtered[i];
                  final canAfford = m.money >= f.cost;
                  return _filaParaLaAcademia(
                    icono: facilityIconData(f.icon),
                    titulo: f.name,
                    detalle: f.description,
                    precio: fmtDinero(f.cost),
                    notaDelPrecio: '${traducir('mant.')} ${fmtDinero(f.monthlyMaintenance)}/${traducir('mes')}',
                    boton: canAfford ? 'INSTALAR' : 'SIN FONDOS',
                    alPulsar: canAfford
                        ? () {
                            Navigator.pop(ctx);
                            setState(() { final msg = m.installFacility(f); avisar(context, msg); });
                            onChanged?.call();
                          }
                        : null,
                  );
                })),
        ])),
        actions: [GhostButton(label: 'CERRAR', height: 44, onPressed: () => Navigator.pop(ctx))],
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
        ('Tu equipo técnico', 'Tu entrenador y tu esquina tienen carácter y lealtad: piden subidas, chocan entre ellos y otros gimnasios intentan llevárselos. Unidos entrenan mejor. Lo ves en la app Mi equipo.'),
        ('Rivalidades', 'Las peleas duras, las ruedas de prensa y los encontronazos calientan una rivalidad. Con calor la pelea vende más y es una guerra; el de más calor es tu némesis. Si no pasa nada, se enfría.'),
        ('Un mundo que se mueve', 'Con el mercado vivo (opciones avanzadas al crear la partida), las promotoras quiebran, se compran, se fusionan y se roban peleadores. Lo ves en Ranking.'),
        ('Tu partida, a tu manera', 'En las opciones avanzadas eliges también cuántas lesiones y eventos hay, si la economía es generosa, si hay tentaciones y si la carrera dura unos años más.'),
        ('Cuánto quieres llevar tú', 'En Ajustes, en Realismo, eliges uno de los cuatro perfiles o cada cosa por separado: apagarla, que se lleve sola, con consejo o llevarla tú a fondo. Se cambia cuando quieras y no se borra nada. Ningún perfil da ventaja.'),
        ('Lo que quiere tu gente', 'Quien entrena contigo quiere algo: un cinturón, dinero, un gimnasio mayor. Algunos lo dicen y otros se lo callan. Cuanta más confianza, más sabes, y tarde o temprano hacen algo por ello.'),
      ],
    },
    {
      'icon': Icons.smartphone,
      'title': 'EL MÓVIL',
      'items': [
        ('Tu carrera, en el bolsillo', 'Mensajes, noticias, redes, patrocinios, dinero, contrato, tu equipo, clínica, agenda y logros viven en el móvil. El botón central de la barra lo abre. Si no encuentras algo, búscalo en Buscar.'),
        ('Globos rojos', 'Un globo en un icono avisa de que hay algo pendiente en esa app.'),
        ('El mundo no te espera', 'Los veteranos se retiran, llegan promesas nuevas y la gente sube y baja de liga. Prensa te cuenta el balance de cada año.'),
      ],
    },
    {
      'icon': Icons.flag_outlined,
      'title': 'EL FINAL',
      'items': [
        ('Las carreras terminan', 'Por edad, por daño acumulado tras varios nocauts, o porque encadenas derrotas y dejan de llamarte. Cada carrera acaba a su manera.'),
        ('Cómo aguanta tu cuerpo', 'Unos aguantan hasta los 37 y otros se rompen a los 33. Depende de cómo te cuidas: entrenar reventado y las lesiones se pagan.'),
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
        ('Tu techo', 'No se sortea: sale de tus primeras peleas, de lo que entrenas y de cómo te cuidas. Se ve en el informe de los ojeadores.'),
      ],
    },
    {
      'icon': Icons.groups,
      'title': 'SPARRING PARTNERS',
      'items': [
        ('Qué son', 'Sparrings de pago que vienen a tu campamento y suben varias subhabilidades a la vez. Solo disponibles cuando tienes una pelea programada.'),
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
        ('Rankings', 'Ganar te da ranking en tu liga. Empiezas sin ranking, subes al top 15 y acabas peleando por el cinturón.'),
        ('Contratos', 'Cada contrato tiene N peleas. Al acabarlo, la liga puede renovar (o no) según tu desempeño.'),
        ('DWC', 'La Dan Whitmore Contender Series es tu pasaporte a la UFA. No tiene plantilla: llama a los prospectos que vienen ganando, a ti también. Ganar = contrato automático; si pierdes, otra racha te puede dar otra oportunidad.'),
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
          // Cada apartado, desde arriba.
          key: ValueKey('guia-$_section'),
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
        // En el móvil, por encima de su barra de navegación.
        padding: EdgeInsets.fromLTRB(14, 6, 14, 12 + MediaQuery.paddingOf(context).bottom),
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
class PantallaBoxeo extends StatefulWidget {
  final ResultadoBoxeo resultado;
  final Fighter rival;
  final Fighter yo;
  final String aviso;

  /// La noche: "UFA Boxing 6" o "Noche de boxeo".
  final String noche;

  /// Una noche de kickboxing (lib/kickboxing.dart), no de boxeo.
  final bool kick;

  /// Otro deporte de ring y sus reglas (lib/disciplinas.dart). Vacíos, las
  /// noches de siempre.
  final String deporte, pie;

  /// El combate, si se ha visto en esta partida: de él salen los datos.
  final FightEngine? pelea;

  /// La bolsa con anuncio, las cartas y la entrevista, como en la jaula.
  final NocheDeDeporte? extras;

  const PantallaBoxeo(
      {this.pelea,
      this.extras,
      required this.resultado,
      required this.rival,
      required this.yo,
      required this.aviso,
      this.noche = 'Noche de boxeo',
      this.kick = false,
      this.deporte = '',
      this.pie = ''});

  @override
  State<PantallaBoxeo> createState() => _PantallaBoxeoState();
}

class _PantallaBoxeoState extends State<PantallaBoxeo> {
  /// Resumen, Datos o Asaltos, como el centro de pospelea de la jaula.
  int _p = 0;

  Widget _pestana(int i, String texto, IconData icono) => Expanded(
        child: ChipCinta(texto, key: Key('boxeo_$i'), icono: icono, elegida: _p == i, onTap: () => setState(() => _p = i)),
      );

  List<Widget> _datos(FightEngine e) {
    final s = e.estadisticasDe(widget.yo);
    final (dados, recibidos) = e.zonasDe(widget.yo);
    return [
      OctaCard(
        key: const Key('datosDeRing'),
        child: Column(children: [
          DuelRow('LIMPIOS', s.golpes, s.golpesRival),
          DuelRow('LANZADOS', s.golpesLanzados, s.golpesLanzadosRival),
          DuelRow('CAÍDAS', s.caidas, s.caidasRival),
        ]),
      ),
      const SizedBox(height: 10),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: SiluetaDeGolpes(titulo: 'LOS QUE DISTE', zonas: dados, color: AppTheme.skin.ink)),
        const SizedBox(width: 8),
        Expanded(child: SiluetaDeGolpes(titulo: 'LOS QUE RECIBISTE', zonas: recibidos, color: AppTheme.rival)),
      ]),
    ];
  }

  /// El titular sobre la noche, como en el resultado de la jaula.
  Widget _cabecera(String titular, bool gano, bool nulo, String comoAcabo) {
    Widget nombre(String n, TextAlign a) => Expanded(
          child: Tx(apellidoDe(n).toUpperCase(),
              textAlign: a, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 15, color: AppColors.text)),
        );
    return SizedBox(
      width: double.infinity,
      child: FondoMarca(
        foco: const Alignment(0, 0.1),
        noche: true,
        foto: AssetImage(rutaDeEscena(gano ? Escena.celebra : Escena.golpe, widget.pelea?.deporte ?? widget.rival.name)),
        piel: gano ? AppTheme.skin.primary : (nulo ? AppColors.silver : AppColors.faint),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(children: [
            Tx(widget.deporte.isNotEmpty ? widget.deporte.toUpperCase() : widget.kick ? 'NOCHE DE KICKBOXING' : 'NOCHE DE BOXEO',
                textAlign: TextAlign.center, style: AppTheme.label(size: 10, color: AppColors.silver)),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: TituloMarca(titular, size: 50, color: gano ? AppColors.gold : (nulo ? AppColors.chalk : AppColors.cornerRed), maxLines: 1),
              ),
            ),
            const SizedBox(height: 4),
            CintaMarca(comoAcabo, size: 14, color: gano ? AppColors.gold : AppColors.silver),
            const SizedBox(height: 8),
            Row(children: [
              Container(width: 4, height: 16, color: AppTheme.skin.ink),
              const SizedBox(width: 6),
              nombre(widget.yo.name, TextAlign.left),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Tx('contra', style: AppTheme.body(size: 12, color: AppColors.silver)),
              ),
              nombre(widget.rival.name, TextAlign.right),
              const SizedBox(width: 6),
              Container(width: 4, height: 16, color: AppTheme.rival),
            ]),
          ]),
        ),
      ),
    );
  }

  /// Lo bueno y lo malo, con las mismas cuentas que en la jaula.
  AnalisisDePelea _analisis(FightEngine e) {
    final (dados, recibidos) = e.zonasDe(widget.yo);
    final r = widget.resultado;
    return analizarPelea(
      s: e.estadisticasDe(widget.yo),
      asaltos: [for (final a in [...e.asaltos, ?e.asaltoSinTerminar]) (yo: a.a, rival: a.b)],
      gane: r.gano,
      perdi: !r.gano && !r.empate,
      antesDelLimite: r.antesDelLimite,
      asaltoFinal: r.asalto,
      zonas: dados,
      zonasRecibidas: recibidos,
      cortesSuyos: e.cutsB.length,
      cortesMios: e.cutsA.length,
      puntosQuitados: e.puntosQuitadosA,
      avisos: e.faltas.where((f) => f.deA && f.castigo == CastigoFalta.aviso).length,
    );
  }

  List<Widget> _asaltos(ResultadoBoxeo r, FightEngine? e) => [
        if (e != null)
          for (final a in [...e.asaltos, ?e.asaltoSinTerminar])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OctaCard(
                padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Tx('ASALTO ${a.numero}', style: AppTheme.display(size: 13)),
                  const SizedBox(height: 6),
                  DuelRow('LIMPIOS', a.a.golpes, a.b.golpes),
                  if (a.a.caidas + a.b.caidas > 0) DuelRow('CAÍDAS', a.a.caidas, a.b.caidas),
                ]),
              ),
            ),
        for (final linea in r.asaltos)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Tx(linea, style: AppTheme.body(size: 12.5, color: AppColors.text)),
          ),
        if (!r.antesDelLimite)
          Tx('Tarjetas: ${r.tarjetas.map((t) => '${t.$1}-${t.$2}').join(', ')}', style: AppTheme.body(size: 12, color: AppColors.muted)),
      ];

  @override
  Widget build(BuildContext context) {
    final ResultadoBoxeo r = widget.resultado;
    final FightEngine? pelea = widget.pelea;
    final String pie = widget.pie;
    final String cartel = pie.isNotEmpty
        ? '${widget.noche}  ·  $pie'
        : widget.kick
            ? '${widget.noche}  ·  3 asaltos  ·  Ámsterdam'
            : '${widget.noche}  ·  12 asaltos  ·  Las Vegas';
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _cabecera(r.empate ? 'EMPATE' : (r.gano ? 'VICTORIA' : 'DERROTA'), r.gano, r.empate,
              r.antesDelLimite ? '${r.metodo}, asalto ${r.asalto}' : r.metodo),
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Row(children: [
              _pestana(0, 'Resumen', Icons.summarize_outlined),
              if (pelea != null) ...[const SizedBox(width: 6), _pestana(1, 'Datos', Icons.bar_chart)],
              const SizedBox(width: 6),
              _pestana(2, 'Asaltos', Icons.timer_outlined),
            ]),
          ),
          Expanded(
            child: ListView(
              key: PageStorageKey<int>(_p),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              children: [
                if (_p == 0) ...[
                  Tx(widget.aviso, style: AppTheme.body(size: 13, color: AppColors.chalk, height: 1.4)),
                  if (!r.antesDelLimite) ...[
                    const SizedBox(height: 6),
                    Tx('Tarjetas: ${r.tarjetas.map((t) => '${t.$1}-${t.$2}').join(', ')}', style: AppTheme.body(size: 12, color: AppColors.muted)),
                  ],
                  if (pelea != null) ...[
                    const SizedBox(height: AppSpace.sm),
                    AppTheme.sectionHeader('Lo que dejó la pelea'),
                    TarjetaDePuntos(_analisis(pelea), key: const Key('positivosNegativos')),
                  ],
                  if (widget.extras case final NocheDeDeporte x) ...x.extras(),
                  const SizedBox(height: 10),
                  Tx(cartel, textAlign: TextAlign.center, style: AppTheme.label(size: 10, color: AppColors.muted)),
                ] else if (_p == 1 && pelea != null)
                  ..._datos(pelea)
                else
                  ..._asaltos(r, pelea),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
            child: CtaButton(label: 'Continuar', siguiente: true, onPressed: () => Navigator.of(context).pop()),
          ),
        ]),
      ),
    );
  }
}

