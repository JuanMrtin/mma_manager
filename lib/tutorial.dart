// El tutorial guiado, traído de BeStar Football (`tour_controller.dart`): el
// estado y el guion. Recorre las pantallas de verdad una a una, enfocando cada
// elemento y esperando a que el jugador toque donde se le indica.
//
// - `Tutorial` es un ChangeNotifier propio. `HomeScreen` lo engancha a su
//   partida (`adjuntar`) y el tutorial avanza solo cuando cambia el estado.
// - `TutorialCapa` (lib/widgets/tutorial_ui.dart) lo pinta por encima de TODA
//   la app, también de la pantalla de combate y del móvil.
// - Las anclas (`TutorialAncla`, en el mismo archivo) marcan qué enfocar.
//
// El recorrido principal (inicio y menús) sale una sola vez, en la primera
// carrera. Lo que todavía no ha pasado se explica en vivo, la primera vez que
// pasa, en pases sueltos: el suceso, el campamento, y el pesaje con la pelea.
import 'dart:async';

import 'package:flutter/foundation.dart';

import 'app_prefs.dart';
import 'manager.dart';

enum FaseTutorial { inicio, menus, evento, campamento, pesaje, pelea, fin }

/// Cómo se pasa de un paso al siguiente.
enum AvanceTutorial {
  /// Botón "Siguiente" en la tarjeta (paso puramente explicativo).
  siguiente,

  /// El jugador tiene que tocar lo enfocado o hacer la acción: el avance lo
  /// confirma `avanzaSi`.
  accion,
}

typedef CondicionTutorial = bool Function(Manager m, Tutorial t);

/// Las anclas: qué widget se enfoca.
class AnclaTutorial {
  static const oferta = 'oferta';
  static const tuEstado = 'tuEstado';
  static const avanzar = 'avanzar';
  static const semana = 'semana';
  static const objetivos = 'objetivos';

  static const habilidades = 'habilidades';
  static const equipo = 'equipo';
  static const peso = 'peso';

  static const ficha = 'ficha';
  static const atributos = 'atributos';
  static const entrenador = 'entrenador';
  static const peleadores = 'peleadores';
  static const capitulos = 'capitulos';

  static const ligas = 'ligas';
  static const ranking = 'ranking';

  static const movil = 'movil';
  static const movilApps = 'movilApps';
  static const movilAjustes = 'movilAjustes';
  static const movilGuardar = 'movilGuardar';

  static const suceso = 'suceso';
  static const cartel = 'cartel';
  static const detalles = 'detalles';

  static const irAlPesaje = 'irAlPesaje';
  static const metodoDePeso = 'metodoDePeso';
  static const aPelear = 'aPelear';

  static const comparativa = 'comparativa';
  static const campana = 'campana';
  static const esquina = 'esquina';
  static const marcador = 'marcador';
  static const relato = 'relato';
  static const tacticas = 'tacticas';
  static const mandos = 'mandos';
  static const resultado = 'resultado';
}

class PasoTutorial {
  final String id;
  final FaseTutorial fase;

  /// Pestaña a la que llevar antes de mostrar el paso (0 Inicio, 1 Peleador o
  /// Establo, 2 Gimnasio, 3 Ranking).
  final int? pestana;

  /// Qué enfocar. null: tarjeta centrada.
  final String? ancla;

  final String titulo;
  final String cuerpo;

  /// Lo mismo, dicho a quien entrena y no pelea.
  final String? cuerpoEntrenador;

  final AvanceTutorial avance;

  /// El "toca aquí" de los pasos de acción.
  final String? indicacion;

  /// Confirma el avance en los pasos de acción.
  final CondicionTutorial? avanzaSi;

  /// Si devuelve false, el paso se salta.
  final CondicionTutorial? visibleSi;

  /// Cuenta en el total ("3 / 15") aunque todavía no se vea: lo de dentro del
  /// móvil y de la jaula.
  final bool cuentaSiempre;

  const PasoTutorial({
    required this.id,
    required this.fase,
    required this.titulo,
    required this.cuerpo,
    this.cuerpoEntrenador,
    this.pestana,
    this.ancla,
    this.avance = AvanceTutorial.siguiente,
    this.indicacion,
    this.avanzaSi,
    this.visibleSi,
    this.cuentaSiempre = false,
  });
}

class Tutorial extends ChangeNotifier {
  Tutorial._();

  static final Tutorial instancia = Tutorial._();

  /// La pestaña que se ve, y la que pide el paso (la atiende `HomeScreen`).
  final ValueNotifier<int> pestanaActual = ValueNotifier(0);
  final ValueNotifier<int?> pestanaPedida = ValueNotifier(null);

  Manager? _m;
  Listenable? _revision;
  bool Function()? _inicioALaVista;

  bool _activo = false;

  /// Los pasos de este pase que ya se han enseñado: cuentan siempre, aunque lo
  /// que los hacía visibles ya no esté (la oferta, una vez firmada). Sin esto,
  /// al firmar el contador pasaba de "2 / 16" a "2 / 15".
  final Set<int> _mostrados = {};
  bool get activo => _activo;

  int _indice = 0;

  FaseTutorial _fase = FaseTutorial.fin;
  FaseTutorial get fase => _fase;

  /// La fase con la que empezó este pase.
  FaseTutorial _desde = FaseTutorial.fin;

  /// El día en que empezó el pase: al avanzar, cambia.
  int _semana = 0;
  bool get haPasadoElDia => (_m?.currentAbsWeek ?? _semana) != _semana;

  /// El móvil está en la mano (lo dice `HomeScreen`).
  bool movilAbierto = false;

  /// Por dónde va la noche: 'pesaje', 'cartel', 'vestuario', 'asalto',
  /// 'descanso', 'acabada', 'fuera' (ya has salido de la jaula) o 'asentada'
  /// (leído el resultado).
  String momento = '';
  bool vioDescanso = false;
  bool pasoUnMinuto = false;

  bool get enLaJaula => const {'vestuario', 'asalto', 'descanso', 'acabada'}.contains(momento);
  bool get peleaAcabada => const {'acabada', 'fuera', 'asentada'}.contains(momento);

  // ── Enganche a la partida ──────────────────────────────────────────────

  void adjuntar(Manager m, Listenable revision, {required bool Function() inicioALaVista}) {
    _revision?.removeListener(_alCambiarElJuego);
    if (_activo && !identical(_m, m)) _cerrar();
    _m = m;
    _revision = revision..addListener(_alCambiarElJuego);
    _inicioALaVista = inicioALaVista;
  }

  /// La partida se va (se borra, se retira, se sale al menú): el tutorial
  /// también. Si otra pantalla de la misma partida ya se ha enganchado, nada.
  void soltar(Listenable revision) {
    if (!identical(_revision, revision)) return;
    _revision?.removeListener(_alCambiarElJuego);
    _revision = null;
    _m = null;
    _inicioALaVista = null;
    movilAbierto = false;
    if (_activo) _cerrar();
  }

  /// El Inicio es lo que se ve, sin nada por encima.
  bool get inicioALaVista => _inicioALaVista?.call() ?? false;

  bool _pendiente = false;

  /// El cambio puede llegar en mitad de un `build`: se mira después.
  void _alCambiarElJuego() {
    if (!_activo || _pendiente) return;
    _pendiente = true;
    scheduleMicrotask(() {
      _pendiente = false;
      if (_activo) _quizaAvanzar();
    });
  }

  void _quizaAvanzar() {
    final PasoTutorial? p = paso;
    if (p == null || _m == null || p.avance == AvanceTutorial.siguiente) return;
    if (p.avanzaSi?.call(_m!, this) ?? false) siguiente();
  }

  /// Lo que ve la pantalla de combate o el pesaje.
  void informar(String nuevo, {bool minuto = false}) {
    if (!_activo || (_fase != FaseTutorial.pesaje && _fase != FaseTutorial.pelea)) return;
    if (momento == nuevo && (!minuto || pasoUnMinuto)) return;
    if (nuevo == 'descanso') vioDescanso = true;
    if (minuto) pasoUnMinuto = true;
    momento = nuevo;
    _alCambiarElJuego();
  }

  void informarMovil(bool abierto) {
    movilAbierto = abierto;
    _alCambiarElJuego();
  }

  /// Se ha vuelto del cartel sin pelear: este pase queda para cuando se pelee.
  void dejarParaLuego() {
    if (!_activo || (_fase != FaseTutorial.pesaje && _fase != FaseTutorial.pelea)) return;
    AppPrefs.setPaseVisto(FaseTutorial.pesaje.name, false);
    _cerrar();
  }

  // ── El paso ────────────────────────────────────────────────────────────

  PasoTutorial? get paso => _activo && _indice >= 0 && _indice < kGuionDelTutorial.length ? kGuionDelTutorial[_indice] : null;

  /// El texto del paso, para quien pelea o para quien entrena.
  String cuerpoDe(PasoTutorial p) => (_m?.entrenando ?? false) ? (p.cuerpoEntrenador ?? p.cuerpo) : p.cuerpo;

  /// Los bloques que van seguidos: lo demás son pases sueltos.
  static const List<Set<FaseTutorial>> _bloques = [
    {FaseTutorial.inicio, FaseTutorial.menus},
    {FaseTutorial.pesaje, FaseTutorial.pelea},
  ];

  bool _mismoBloque(FaseTutorial f) => f == _desde || _bloques.any((b) => b.contains(_desde) && b.contains(f));

  bool _visible(PasoTutorial p) => _m == null || (p.visibleSi?.call(_m!, this) ?? true);

  /// Paso actual y total de los de este pase ("3 / 15"). Lo que va a pasar
  /// dentro del móvil o de la jaula también cuenta, aunque aún no se vea.
  (int, int) get progreso {
    int total = 0, actual = 0;
    for (int i = 0; i < kGuionDelTutorial.length; i++) {
      final PasoTutorial p = kGuionDelTutorial[i];
      if (!_mismoBloque(p.fase) || p.fase.index < _desde.index) continue;
      if (i < _indice) {
        if (!_mostrados.contains(i)) continue;
      } else if (i > _indice && !p.cuentaSiempre && !_visible(p)) {
        continue;
      }
      total++;
      if (i <= _indice) actual = total;
    }
    return (actual, total);
  }

  // ── Control ────────────────────────────────────────────────────────────

  void empezar(FaseTutorial desde) {
    final Manager? m = _m;
    if (m == null) return;
    AppPrefs.setTutorialVisto(true);
    _activo = true;
    _fase = desde;
    _desde = desde;
    _semana = m.currentAbsWeek;
    momento = '';
    vioDescanso = false;
    pasoUnMinuto = false;
    _indice = kGuionDelTutorial.indexWhere((p) => p.fase == desde);
    _mostrados.clear();
    _aPasoEstable();
    if (_activo) notifyListeners();
  }

  /// Los pases sueltos, que se explican en vivo.
  static const List<FaseTutorial> kPases = [FaseTutorial.evento, FaseTutorial.campamento, FaseTutorial.pesaje];

  /// Un pase suelto, la primera vez que pasa lo que explica. Solo si el
  /// recorrido principal ya se vio y no hay otro en marcha.
  bool quizaPase(FaseTutorial f) {
    if (_activo || !AppPrefs.tutorialVisto || AppPrefs.paseVisto(f.name)) return false;
    AppPrefs.setPaseVisto(f.name, true);
    empezar(f);
    return true;
  }

  /// Desde Ajustes, cuando se quiera. Si la carrera está por estrenar, entero;
  /// si ya está en marcha, los menús. Lo que se explica en vivo vuelve a salir.
  void repetir() {
    final Manager? m = _m;
    if (m == null) return;
    for (final f in kPases) {
      AppPrefs.setPaseVisto(f.name, false);
    }
    empezar(porEstrenar(m) ? FaseTutorial.inicio : FaseTutorial.menus);
  }

  static bool porEstrenar(Manager m) => m.trainingSessions == 0 && m.scheduledFight == null;

  void siguiente() {
    if (!_activo) return;
    _indice++;
    _aPasoEstable();
    if (_activo) notifyListeners();
  }

  /// Salta lo que no se ve y lo que ya está hecho, y cierra al acabar el bloque.
  void _aPasoEstable() {
    final Manager? m = _m;
    while (_indice >= 0 && _indice < kGuionDelTutorial.length) {
      final PasoTutorial p = kGuionDelTutorial[_indice];
      if (!_mismoBloque(p.fase)) break;
      final bool hecho = m != null && p.avance == AvanceTutorial.accion && (p.avanzaSi?.call(m, this) ?? false);
      if (_visible(p) && !hecho) {
        _fase = p.fase;
        _mostrados.add(_indice);
        return;
      }
      _indice++;
    }
    _cerrar();
  }

  /// "Saltar tutorial": se acaba todo, también lo que se explicaría en vivo.
  void saltar() {
    for (final f in kPases) {
      AppPrefs.setPaseVisto(f.name, true);
    }
    _cerrar();
  }

  void _cerrar() {
    _activo = false;
    _fase = FaseTutorial.fin;
    // Puede llegar al desmontar la pantalla: se avisa después.
    scheduleMicrotask(notifyListeners);
  }
}

// ═══════════════ GUION ═══════════════

final List<PasoTutorial> kGuionDelTutorial = [
  // ── EL PRIMER DÍA ──────────────────────────────────────────────────────
  const PasoTutorial(
    id: 'bienvenida',
    fase: FaseTutorial.inicio,
    pestana: 0,
    titulo: 'Bienvenido a BeStar MMA',
    cuerpo: 'Te voy a enseñar el juego pantalla por pantalla: tu primer día, el gimnasio, el ranking y el móvil. '
        'Puedes tocar "Saltar tutorial" cuando quieras.',
  ),
  PasoTutorial(
    id: 'oferta',
    fase: FaseTutorial.inicio,
    pestana: 0,
    ancla: AnclaTutorial.oferta,
    titulo: 'Tu primera oferta',
    cuerpo: 'Las ofertas llegan aquí, a Inicio. Para pelear hay que firmar: esta es la puerta de tu carrera.',
    cuerpoEntrenador: 'Las ofertas para tu pupilo llegan aquí, a Inicio. Sin contrato no pelea: léela y decide por él.',
    avance: AvanceTutorial.accion,
    indicacion: 'Firma la oferta o recházala',
    visibleSi: (m, t) => m.currentLeagueOffer != null,
    avanzaSi: (m, t) => m.currentLeagueOffer == null,
  ),
  const PasoTutorial(
    id: 'tuEstado',
    fase: FaseTutorial.inicio,
    pestana: 0,
    ancla: AnclaTutorial.tuEstado,
    titulo: 'De un vistazo',
    cuerpo: 'La fatiga sube al entrenar: pasado de vueltas rindes peor y te lesionas. La moral sube ganando y baja '
        'perdiendo. Descansar quita fatiga.',
    cuerpoEntrenador: 'Este eres tú: tu rango, tu nivel y las peleas que has dirigido. Subes de nivel con los '
        'resultados de tus peleadores.',
  ),
  PasoTutorial(
    id: 'elegir',
    fase: FaseTutorial.inicio,
    pestana: 2,
    ancla: AnclaTutorial.habilidades,
    titulo: 'Elige qué entrenar',
    cuerpo: 'Cada fila es una habilidad con su nivel. Toca una o dos: son las que trabajarás hasta que las cambies.',
    avance: AvanceTutorial.accion,
    indicacion: 'Toca una habilidad',
    visibleSi: (m, t) => !m.entrenando && m.scheduledFight == null && m.injuredWeeks == 0,
    avanzaSi: (m, t) => m.selectedTrainSkills.isNotEmpty,
  ),
  PasoTutorial(
    id: 'semana',
    fase: FaseTutorial.inicio,
    pestana: 0,
    ancla: AnclaTutorial.semana,
    titulo: 'La semana del gimnasio',
    cuerpo: 'Todos tus peleadores, con lo que trabaja cada uno. Toca lo que pone para cambiarlo; el que esté '
        'sobrecargado, que descanse.',
    visibleSi: (m, t) => m.entrenando,
  ),
  PasoTutorial(
    id: 'avanzar',
    fase: FaseTutorial.inicio,
    pestana: 0,
    ancla: AnclaTutorial.avanzar,
    titulo: 'Avanza el tiempo',
    cuerpo: 'Este es el botón del juego: cada avance son dos días. Se entrena, pasan cosas y llegan las peleas.',
    avance: AvanceTutorial.accion,
    indicacion: 'Pulsa AVANZAR 2 DÍAS',
    // De baja, o con la pelea encima, hoy no se entrena.
    visibleSi: (m, t) => (m.entrenando || m.injuredWeeks == 0) && (m.scheduledFight == null || m.weeksUntilFight() > 0),
    avanzaSi: (m, t) => t.haPasadoElDia,
  ),

  // ── LOS MENÚS ──────────────────────────────────────────────────────────
  PasoTutorial(
    id: 'objetivos',
    fase: FaseTutorial.menus,
    pestana: 0,
    ancla: AnclaTutorial.objetivos,
    titulo: 'Inicio: los objetivos',
    cuerpo: 'Cada año hay objetivos. Cumplirlos paga; fallarlos pesa en la moral. Toca la tira para verlos en la Agenda.',
    visibleSi: (m, t) => m.objetivos.isNotEmpty,
  ),
  PasoTutorial(
    id: 'ficha',
    fase: FaseTutorial.menus,
    pestana: 1,
    ancla: AnclaTutorial.ficha,
    titulo: 'Pestaña Peleador',
    cuerpo: 'Quién eres: tu ficha, tu récord y, más abajo, tu legado, tu historia y las estadísticas de tus peleas.',
    visibleSi: (m, t) => !m.entrenando,
  ),
  PasoTutorial(
    id: 'atributos',
    fase: FaseTutorial.menus,
    pestana: 1,
    ancla: AnclaTutorial.atributos,
    titulo: 'Tus atributos',
    cuerpo: 'Suben con las habilidades que entrenas. La marca blanca es tu techo: los golpes recibidos lo bajan para siempre.',
    visibleSi: (m, t) => !m.entrenando,
  ),
  PasoTutorial(
    id: 'establo',
    fase: FaseTutorial.menus,
    pestana: 1,
    ancla: AnclaTutorial.entrenador,
    titulo: 'Pestaña Establo',
    cuerpo: 'Tú como entrenador: tu nivel, tu especialidad y lo que te falta para subir.',
    visibleSi: (m, t) => m.entrenando,
  ),
  PasoTutorial(
    id: 'peleadores',
    fase: FaseTutorial.menus,
    pestana: 1,
    ancla: AnclaTutorial.peleadores,
    titulo: 'Tus peleadores',
    cuerpo: 'Tu pupilo principal y, debajo, todos los demás con su próxima pelea. Toca a uno para abrir su ficha.',
    visibleSi: (m, t) => m.entrenando,
  ),
  PasoTutorial(
    id: 'capitulos',
    fase: FaseTutorial.menus,
    pestana: 1,
    ancla: AnclaTutorial.capitulos,
    titulo: 'Tu gimnasio, por capítulos',
    cuerpo: 'El vestuario y el cuerpo técnico; fichar y ojear; y tu carrera, con los métodos que aprendes. Toca un '
        'capítulo para abrirlo.',
    visibleSi: (m, t) => m.entrenando,
  ),
  const PasoTutorial(
    id: 'gimnasio',
    fase: FaseTutorial.menus,
    pestana: 2,
    ancla: AnclaTutorial.equipo,
    titulo: 'Pestaña Gimnasio',
    cuerpo: 'Además de qué entrenar, aquí eliges gimnasio y equipo. Un gimnasio mejor hace subir más deprisa, pero se '
        'paga cada mes.',
  ),
  const PasoTutorial(
    id: 'peso',
    fase: FaseTutorial.menus,
    pestana: 2,
    ancla: AnclaTutorial.peso,
    titulo: 'El peso',
    cuerpo: 'Tu cuerpo, tu categoría y, más abajo, la dieta. Llegar muy por encima del límite se paga en el pesaje.',
    cuerpoEntrenador: 'El cuerpo de tu pupilo, su categoría y, más abajo, la dieta. Llegar muy por encima del límite se '
        'paga en el pesaje.',
  ),
  const PasoTutorial(
    id: 'ligas',
    fase: FaseTutorial.menus,
    pestana: 3,
    ancla: AnclaTutorial.ligas,
    titulo: 'Pestaña Ranking',
    cuerpo: 'Todas las promotoras, de la más grande a la más pequeña. Toca una para ver tu división en ella.',
    cuerpoEntrenador: 'Todas las promotoras, de la más grande a la más pequeña. Toca una para ver la división de tu pupilo en ella.',
  ),
  const PasoTutorial(
    id: 'ranking',
    fase: FaseTutorial.menus,
    pestana: 3,
    ancla: AnclaTutorial.ranking,
    titulo: 'El camino al cinturón',
    cuerpo: 'Ganar sube puestos y perder los baja. Arriba y viniendo de ganar, te ofrecen al campeón. Debajo está la '
        'división entera: toca a cualquiera para ver su ficha.',
  ),
  PasoTutorial(
    id: 'movil',
    fase: FaseTutorial.menus,
    ancla: AnclaTutorial.movil,
    titulo: 'El móvil',
    cuerpo: 'Todo lo que no es pelear ni entrenar está en el móvil. El globo rojo avisa de lo que está pendiente.',
    avance: AvanceTutorial.accion,
    indicacion: 'Toca el botón del móvil',
    avanzaSi: (m, t) => t.movilAbierto,
  ),
  PasoTutorial(
    id: 'movilApps',
    fase: FaseTutorial.menus,
    cuentaSiempre: true,
    ancla: AnclaTutorial.movilApps,
    titulo: 'Las apps',
    cuerpo: 'Mensajes, prensa, marcas, banco, agente, clínica, agenda y más. Si no caben, desliza de lado. Si quieres '
        'el detalle de algo, la app Guía lo explica todo.',
    visibleSi: (m, t) => t.movilAbierto,
  ),
  PasoTutorial(
    id: 'movilGuardar',
    fase: FaseTutorial.menus,
    cuentaSiempre: true,
    ancla: AnclaTutorial.movilGuardar,
    titulo: 'Guarda el móvil',
    cuerpo: 'La flecha de abajo lo guarda desde cualquier app. La de la izquierda vuelve atrás.',
    avance: AvanceTutorial.accion,
    indicacion: 'Toca la flecha para guardarlo',
    avanzaSi: (m, t) => !t.movilAbierto,
  ),
  // Los ajustes ya no están en el móvil: el engranaje de la barra de arriba.
  PasoTutorial(
    id: 'movilAjustes',
    fase: FaseTutorial.menus,
    cuentaSiempre: true,
    ancla: AnclaTutorial.movilAjustes,
    titulo: 'La tienda y los ajustes',
    cuerpo: 'Arriba, en cualquier pestaña: la bolsa abre la tienda y el engranaje, los ajustes (idioma, sonido, nombres '
        'y borrar la partida). En los ajustes está también el botón para volver a lanzar este tutorial.',
    visibleSi: (m, t) => !t.movilAbierto,
  ),
  const PasoTutorial(
    id: 'menusFin',
    fase: FaseTutorial.menus,
    pestana: 0,
    titulo: 'Ya sabes moverte',
    cuerpo: 'Sigue entrenando y avanzando: las peleas llegan. El primer suceso, el campamento, el pesaje y la pelea te '
        'los explico en cuanto aparezcan. ¡A por ello!',
  ),

  // ── EL SUCESO (la primera vez, en vivo) ────────────────────────────────
  const PasoTutorial(
    id: 'suceso',
    fase: FaseTutorial.evento,
    pestana: 0,
    ancla: AnclaTutorial.suceso,
    titulo: 'Pasan cosas',
    cuerpo: 'Entre día y día surgen sucesos que piden una decisión. Cada opción tiene consecuencias de verdad: dinero, '
        'moral, fatiga, fama. Al elegir se te dice qué ha pasado.',
  ),

  // ── EL CAMPAMENTO (la primera vez, en vivo) ────────────────────────────
  const PasoTutorial(
    id: 'campCartel',
    fase: FaseTutorial.campamento,
    pestana: 0,
    ancla: AnclaTutorial.cartel,
    titulo: 'La pelea tiene fecha',
    cuerpo: 'Empieza el campamento. El cartel dice contra quién, dónde y cuánto falta.',
  ),
  const PasoTutorial(
    id: 'campDetalles',
    fase: FaseTutorial.campamento,
    pestana: 0,
    ancla: AnclaTutorial.detalles,
    titulo: 'Cómo llegas',
    cuerpo: 'Aquí se ve cómo llegarías hoy. Ábrelo para irte de campamento fuera, leer a los expertos o elegir un plan '
        'de pelea.',
    cuerpoEntrenador: 'Aquí se ve cómo llegaría hoy tu pupilo. Ábrelo para irte de campamento fuera, leer a los expertos '
        'o elegir un plan de pelea.',
  ),
  PasoTutorial(
    id: 'campAvanzar',
    fase: FaseTutorial.campamento,
    pestana: 0,
    ancla: AnclaTutorial.avanzar,
    titulo: 'Día a día hasta la pelea',
    cuerpo: 'Se avanza igual que siempre. También puedes encadenar los días hasta la pelea: se para si algo pide una '
        'decisión. Afloja al final para llegar fresco.',
    avance: AvanceTutorial.accion,
    indicacion: 'Avanza cuando quieras',
    avanzaSi: (m, t) => t.haPasadoElDia || m.scheduledFight == null,
  ),

  // ── EL PESAJE (la primera vez, en vivo) ────────────────────────────────
  PasoTutorial(
    id: 'irAlPesaje',
    fase: FaseTutorial.pesaje,
    pestana: 0,
    ancla: AnclaTutorial.irAlPesaje,
    titulo: 'El día de la pelea',
    cuerpo: 'Antes de pelear hay que dar el peso en la báscula oficial.',
    avance: AvanceTutorial.accion,
    indicacion: 'Pulsa IR AL PESAJE OFICIAL',
    avanzaSi: (m, t) => t.momento == 'pesaje' || m.pesaje != null || m.scheduledFight == null,
  ),
  PasoTutorial(
    id: 'metodoDePeso',
    fase: FaseTutorial.pesaje,
    ancla: AnclaTutorial.metodoDePeso,
    titulo: 'Cómo das el peso',
    cuerpo: 'Cada método dice cuántas veces sale bien y lo que te cuesta en la jaula. Si ya estás en el peso, sube sin más.',
    cuerpoEntrenador: 'Cada método dice cuántas veces sale bien y lo que le cuesta a tu pupilo en la jaula. Si ya está en '
        'el peso, que suba sin más.',
    avance: AvanceTutorial.accion,
    indicacion: 'Elige cómo dar el peso y sube a la báscula',
    avanzaSi: (m, t) => m.pesaje != null || m.scheduledFight == null,
  ),
  PasoTutorial(
    id: 'aPelear',
    fase: FaseTutorial.pesaje,
    pestana: 0,
    ancla: AnclaTutorial.aPelear,
    titulo: 'A la jaula',
    cuerpo: 'Pesaje hecho. Desde aquí se entra en la jaula.',
    avance: AvanceTutorial.accion,
    indicacion: 'Pulsa ¡A PELEAR!',
    avanzaSi: (m, t) => t.momento == 'cartel' || t.enLaJaula || t.peleaAcabada || m.scheduledFight == null,
  ),

  // ── LA PELEA (la primera vez, en vivo) ─────────────────────────────────
  PasoTutorial(
    id: 'comparativa',
    fase: FaseTutorial.pelea,
    cuentaSiempre: true,
    ancla: AnclaTutorial.comparativa,
    titulo: 'El cartel',
    cuerpo: 'Compara lo tuyo con lo suyo antes de empezar. Todavía puedes volver atrás.',
    cuerpoEntrenador: 'Compara a tu pupilo con su rival antes de empezar. Todavía puedes volver atrás.',
    visibleSi: (m, t) => t.momento == 'cartel',
  ),
  PasoTutorial(
    id: 'campana',
    fase: FaseTutorial.pelea,
    cuentaSiempre: true,
    ancla: AnclaTutorial.campana,
    titulo: 'La campana',
    cuerpo: 'Cuando suene ya no hay vuelta atrás: salir de la jaula cuenta como derrota.',
    avance: AvanceTutorial.accion,
    indicacion: 'Pulsa QUE SUENE LA CAMPANA',
    visibleSi: (m, t) => t.momento == 'cartel',
    avanzaSi: (m, t) => t.enLaJaula || t.peleaAcabada,
  ),
  PasoTutorial(
    id: 'vestuario',
    fase: FaseTutorial.pelea,
    cuentaSiempre: true,
    ancla: AnclaTutorial.esquina,
    titulo: 'El vestuario',
    cuerpo: 'Antes de salir y entre asaltos decides qué hacer. Lo que sugiere tu esquina va marcado en dorado.',
    cuerpoEntrenador: 'Antes de salir y entre asaltos le dices qué hacer. Lo recomendado va marcado en dorado; no siempre '
        'te hará caso.',
    avance: AvanceTutorial.accion,
    indicacion: 'Elige una de las cuatro',
    visibleSi: (m, t) => t.enLaJaula,
    avanzaSi: (m, t) => t.momento != 'vestuario',
  ),
  PasoTutorial(
    id: 'marcador',
    fase: FaseTutorial.pelea,
    cuentaSiempre: true,
    ancla: AnclaTutorial.marcador,
    titulo: 'El marcador',
    cuerpo: 'Lo que le queda a cada uno de cabeza, cuerpo, piernas y cardio, y quién lleva la iniciativa.',
    visibleSi: (m, t) => t.enLaJaula,
  ),
  PasoTutorial(
    id: 'relato',
    fase: FaseTutorial.pelea,
    cuentaSiempre: true,
    ancla: AnclaTutorial.relato,
    titulo: 'El relato',
    cuerpo: 'La pelea contada minuto a minuto, con lo más reciente arriba.',
    visibleSi: (m, t) => t.enLaJaula,
  ),
  PasoTutorial(
    id: 'tacticas',
    fase: FaseTutorial.pelea,
    cuentaSiempre: true,
    ancla: AnclaTutorial.tacticas,
    titulo: 'La táctica',
    cuerpo: 'Equilibrio, presión, derribo o distancia. Puedes cambiarla en cualquier minuto según cómo vaya la pelea.',
    visibleSi: (m, t) => t.enLaJaula,
  ),
  PasoTutorial(
    id: 'minuto',
    fase: FaseTutorial.pelea,
    cuentaSiempre: true,
    ancla: AnclaTutorial.mandos,
    titulo: 'Los mandos',
    cuerpo: 'La pelea te espera: avanza minuto a minuto, o pon AUTO para que corra sola.',
    avance: AvanceTutorial.accion,
    indicacion: 'Pulsa SIGUIENTE MINUTO',
    visibleSi: (m, t) => t.enLaJaula,
    avanzaSi: (m, t) => t.pasoUnMinuto || t.peleaAcabada,
  ),
  PasoTutorial(
    id: 'descanso',
    fase: FaseTutorial.pelea,
    cuentaSiempre: true,
    titulo: 'El descanso',
    cuerpo: 'Entre asaltos, un minuto en el taburete: tu esquina te lee el asalto y vuelves a elegir.',
    cuerpoEntrenador: 'Entre asaltos, un minuto con tu pupilo en el taburete: vuelves a elegir qué le dices.',
    avance: AvanceTutorial.accion,
    indicacion: 'Llega al descanso y elige',
    visibleSi: (m, t) => t.enLaJaula,
    avanzaSi: (m, t) => (t.vioDescanso && t.momento != 'descanso') || t.peleaAcabada,
  ),
  PasoTutorial(
    id: 'final',
    fase: FaseTutorial.pelea,
    cuentaSiempre: true,
    titulo: 'Hasta el final',
    cuerpo: 'Puede acabar en cualquier momento. Si llega al límite, deciden los jueces.',
    avance: AvanceTutorial.accion,
    indicacion: 'Termina la pelea',
    visibleSi: (m, t) => t.enLaJaula,
    avanzaSi: (m, t) => t.peleaAcabada,
  ),
  PasoTutorial(
    id: 'resultado',
    fase: FaseTutorial.pelea,
    cuentaSiempre: true,
    ancla: AnclaTutorial.resultado,
    titulo: 'Se acabó',
    cuerpo: 'Ahora, el resultado: las tarjetas, la nota de la actuación y lo que te llevas.',
    avance: AvanceTutorial.accion,
    indicacion: 'Pulsa VER EL RESULTADO',
    visibleSi: (m, t) => t.momento == 'acabada',
    avanzaSi: (m, t) => t.momento == 'fuera' || t.momento == 'asentada',
  ),
  PasoTutorial(
    id: 'peleaFin',
    fase: FaseTutorial.pelea,
    cuentaSiempre: true,
    pestana: 0,
    titulo: 'Tutorial completado',
    cuerpo: 'Ya conoces lo básico. A partir de aquí la carrera es tuya. Puedes repetir este tutorial desde Ajustes, en el '
        'engranaje de arriba.',
    visibleSi: (m, t) => t.peleaAcabada,
  ),
];
