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
// Al empezar la primera carrera solo sale lo justo para jugar (firmar, elegir
// qué entrenar y avanzar). Lo demás se explica cuando se ve por primera vez, en
// pases sueltos: cada pestaña y el móvil al abrirlos, y la oferta de pelea, el
// suceso, el campamento, el pesaje con la pelea... al llegar. Repetido desde
// Ajustes con la carrera en marcha, las pestañas y el móvil van seguidos.
import 'dart:async';

import 'package:flutter/foundation.dart';

import 'app_prefs.dart';
import 'disciplinas.dart';
import 'guia.dart' show kDeCadaDeporte;
import 'manager.dart';
import 'vivir_del_deporte.dart';

enum FaseTutorial {
  inicio, menus, tuFicha, gimnasio, ranking, movil, ofertaPelea, sinContrato, suspendido, negociar, evento, campamento, pesaje, pelea, lesion, rojo, separados, titulo, promotora, agencia, mesa, deporte, fin
}

/// Los pases de los oficios fuera de la jaula (`DespuesScreen`): cada uno sale
/// la primera vez que se abre su oficio, se haya visto o no el de peleador.
const Set<FaseTutorial> kPasesDeOficio = {FaseTutorial.promotora, FaseTutorial.agencia, FaseTutorial.mesa};

/// Lo que se recorre seguido al repetir el tutorial: las pestañas y el móvil.
const Set<FaseTutorial> kRecorrido = {
  FaseTutorial.menus, FaseTutorial.tuFicha, FaseTutorial.gimnasio, FaseTutorial.ranking, FaseTutorial.movil,
};

/// Cómo se pasa de un paso al siguiente.
enum AvanceTutorial {
  /// Botón "Siguiente" en la tarjeta (paso puramente explicativo).
  siguiente,

  /// El jugador tiene que tocar lo enfocado o hacer la acción: el avance lo
  /// confirma `avanzaSi`.
  accion,
}

typedef CondicionTutorial = bool Function(Manager m, Tutorial t);

/// El pase de la primera pestaña para quien entrena.
const String kPaseDelEstablo = 'tuFicha.establo';

/// Las anclas: qué widget se enfoca.
class AnclaTutorial {
  static const oferta = 'oferta';
  static const ofertaPelea = 'ofertaPelea';
  static const ofertaDatos = 'ofertaDatos';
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
  static const tuDeporte = 'tuDeporte';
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

  // Fuera de la jaula (lib/despues_screen.dart).
  static const avisosOficio = 'avisosOficio';
  static const paginasOficio = 'paginasOficio';
  static const subpaginas = 'subpaginas';
  static const loSiguiente = 'loSiguiente';
  static const ayudaOficio = 'ayudaOficio';
  static const promoCartel = 'promoCartel';
  static const promoSemana = 'promoSemana';
  static const promoFichajes = 'promoFichajes';
  static const promoPlantilla = 'promoPlantilla';
  static const promoCategorias = 'promoCategorias';
  static const promoDinero = 'promoDinero';
  static const agClientes = 'agClientes';
  static const agRepresentables = 'agRepresentables';
  static const agComision = 'agComision';
  static const mesaEstelar = 'mesaEstelar';
  static const mesaCredibilidad = 'mesaCredibilidad';
}

class PasoTutorial {
  final String id;
  final FaseTutorial fase;

  /// Pestaña a la que llevar antes de mostrar el paso (0 Inicio, 1 Peleador o
  /// Establo, 2 Gimnasio, 3 Ranking).
  final int? pestana;

  /// Fuera de la jaula: la página del oficio (0 Hoy...) y, si la tiene, su
  /// subpágina (Cartel, Promoción...).
  final int? pagina;
  final int subpagina;

  /// Qué enfocar. null: tarjeta centrada.
  final String? ancla;

  final String titulo;
  final String cuerpo;

  /// Lo mismo, dicho a quien entrena y no pelea.
  final String? cuerpoEntrenador;

  /// Lo mismo, según la partida: el deporte del que vives.
  final String Function(Manager m)? cuerpoSegun;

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

  /// Lo mismo, solo si se cumple: lo que es de quien vive de otro deporte.
  final CondicionTutorial? cuentaSi;

  const PasoTutorial({
    required this.id,
    required this.fase,
    required this.titulo,
    required this.cuerpo,
    this.cuerpoEntrenador,
    this.cuerpoSegun,
    this.pestana,
    this.pagina,
    this.subpagina = 0,
    this.ancla,
    this.avance = AvanceTutorial.siguiente,
    this.indicacion,
    this.avanzaSi,
    this.visibleSi,
    this.cuentaSiempre = false,
    this.cuentaSi,
  });
}

class Tutorial extends ChangeNotifier {
  Tutorial._();

  static final Tutorial instancia = Tutorial._();

  /// La pestaña que se ve, y la que pide el paso (la atiende `HomeScreen`).
  final ValueNotifier<int> pestanaActual = ValueNotifier(0);
  final ValueNotifier<int?> pestanaPedida = ValueNotifier(null);

  /// Lo mismo fuera de la jaula: la página y subpágina del oficio que se ve
  /// (la apunta `DespuesScreen` al pintarse) y la que pide el paso.
  (int, int) paginaDelOficio = (0, 0);
  final ValueNotifier<(int, int)?> paginaPedida = ValueNotifier(null);

  /// Las pantallas enganchadas, la de encima al final: los negocios abiertos
  /// desde el gimnasio se enganchan encima y, al cerrarse, vuelve el gimnasio.
  final List<(Manager, Listenable, bool Function())> _enganches = [];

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
    _enganches
      ..removeWhere((e) => identical(e.$2, revision))
      ..add((m, revision, inicioALaVista));
    _enganchar(m, revision, inicioALaVista);
  }

  void _enganchar(Manager m, Listenable revision, bool Function() inicioALaVista) {
    _revision?.removeListener(_alCambiarElJuego);
    if (_activo && !identical(_m, m)) _cerrar();
    _m = m;
    _revision = revision..addListener(_alCambiarElJuego);
    _inicioALaVista = inicioALaVista;
  }

  /// La partida se va (se borra, se retira, se sale al menú): el tutorial
  /// también. Si otra pantalla de la misma partida ya se ha enganchado, nada.
  /// Si debajo queda otra pantalla enganchada (el gimnasio bajo los negocios),
  /// vuelve a ser ella.
  void soltar(Listenable revision) {
    final bool eraLaDeArriba = identical(_revision, revision);
    _enganches.removeWhere((e) => identical(e.$2, revision));
    if (!eraLaDeArriba) return;
    _revision?.removeListener(_alCambiarElJuego);
    _revision = null;
    _m = null;
    _inicioALaVista = null;
    movilAbierto = false;
    if (_activo) _cerrar();
    if (_enganches.isNotEmpty) {
      final (Manager m, Listenable r, bool Function() v) = _enganches.last;
      _enganchar(m, r, v);
    }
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
  String cuerpoDe(PasoTutorial p) => _m != null && p.cuerpoSegun != null ? p.cuerpoSegun!(_m!) : (_m?.entrenando ?? false) ? (p.cuerpoEntrenador ?? p.cuerpo) : p.cuerpo;

  /// Los bloques que van seguidos: lo demás son pases sueltos.
  bool _mismoBloque(FaseTutorial f) =>
      f == _desde ||
      _desde == FaseTutorial.menus && kRecorrido.contains(f) ||
      _desde == FaseTutorial.pesaje && f == FaseTutorial.pelea;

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
      } else if (i > _indice && !p.cuentaSiempre && !(_m != null && (p.cuentaSi?.call(_m!, this) ?? false)) && !_visible(p)) {
        continue;
      }
      total++;
      if (i <= _indice) actual = total;
    }
    return (actual, total);
  }

  // ── Control ────────────────────────────────────────────────────────────

  void _marcarElRecorrido(bool visto) {
    for (final f in kRecorrido) {
      AppPrefs.setPaseVisto(f.name, visto);
    }
    AppPrefs.setPaseVisto(kPaseDelEstablo, visto);
  }

  void empezar(FaseTutorial desde) {
    final Manager? m = _m;
    if (m == null) return;
    // Visto el de peleador: los pases de oficio no cuentan, que una carrera de
    // peleador posterior aún tiene que enseñar el suyo.
    if (!kPasesDeOficio.contains(desde)) AppPrefs.setTutorialVisto(true);
    // El recorrido seguido ya las explica: no se repiten al abrirlas.
    if (desde == FaseTutorial.menus) _marcarElRecorrido(true);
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
  static const List<FaseTutorial> kPases = [
    FaseTutorial.tuFicha, FaseTutorial.gimnasio, FaseTutorial.ranking, FaseTutorial.movil,
    FaseTutorial.ofertaPelea, FaseTutorial.sinContrato, FaseTutorial.suspendido, FaseTutorial.negociar,
    FaseTutorial.evento, FaseTutorial.campamento, FaseTutorial.pesaje, FaseTutorial.lesion, FaseTutorial.rojo,
    FaseTutorial.separados, FaseTutorial.titulo,
  ];

  /// Un pase suelto, la primera vez que pasa lo que explica. Solo si el
  /// recorrido principal ya se vio y no hay otro en marcha.
  bool quizaPase(FaseTutorial f) {
    if (_activo || !AppPrefs.tutorialVisto || AppPrefs.paseVisto(f.name)) return false;
    AppPrefs.setPaseVisto(f.name, true);
    empezar(f);
    return true;
  }

  /// La pestaña que se acaba de abrir (1 a 3), la primera vez. La primera es
  /// otra para quien entrena (el establo): se explica aparte.
  bool quizaPestana(int i) {
    final FaseTutorial? f = const {1: FaseTutorial.tuFicha, 2: FaseTutorial.gimnasio, 3: FaseTutorial.ranking}[i];
    if (f == null || _activo || _m == null || !AppPrefs.tutorialVisto) return false;
    final String clave = f == FaseTutorial.tuFicha && _m!.entrenando ? kPaseDelEstablo : f.name;
    if (AppPrefs.paseVisto(clave)) return false;
    AppPrefs.setPaseVisto(clave, true);
    empezar(f);
    return true;
  }

  /// El de tu deporte: al empezar a vivir de él, una vez por cada uno.
  bool quizaPaseDeDeporte() {
    final Deporte? d = _m?.deportePrincipal;
    if (_activo || d == null || !_m!.viveDeOtroDeporte || !AppPrefs.tutorialVisto || AppPrefs.paseVisto('deporte.${d.name}')) return false;
    empezar(FaseTutorial.deporte);
    return true;
  }

  /// El pase de un oficio, la primera vez que se abre (no hace falta haber
  /// visto el de peleador: se puede empezar de promotor).
  bool quizaPaseDeOficio(FaseTutorial f) {
    if (_activo || _m == null || AppPrefs.paseVisto(f.name)) return false;
    AppPrefs.setPaseVisto(f.name, true);
    empezar(f);
    return true;
  }

  /// Repetir el pase de un oficio (desde "Cómo funciona").
  void repetirOficio(FaseTutorial f) {
    if (_m == null) return;
    if (_activo) _cerrar();
    AppPrefs.setPaseVisto(f.name, true);
    empezar(f);
  }

  /// Se cambia de oficio a mitad del pase: se deja para la próxima vez.
  void aplazarOficio() {
    if (!_activo || !kPasesDeOficio.contains(_fase)) return;
    AppPrefs.setPaseVisto(_fase.name, false);
    _cerrar();
  }

  /// Desde Ajustes, cuando se quiera. Si la carrera está por estrenar, entero;
  /// si ya está en marcha, los menús. Lo que se explica en vivo vuelve a salir.
  void repetir() {
    final Manager? m = _m;
    if (m == null) return;
    for (final f in kPases) {
      AppPrefs.setPaseVisto(f.name, false);
    }
    AppPrefs.setPaseVisto(kPaseDelEstablo, false);
    if (m.deportePrincipal case final Deporte d) AppPrefs.setPaseVisto('deporte.${d.name}', false);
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
        if (p.cuerpoSegun != null) {
          if (m?.deportePrincipal case final Deporte d) AppPrefs.setPaseVisto('deporte.${d.name}', true);
        }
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
    AppPrefs.setPaseVisto(kPaseDelEstablo, true);
    for (final d in Deporte.values) {
      AppPrefs.setPaseVisto('deporte.${d.name}', true);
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

bool _enLaJaula(Manager m, Tutorial t) => !m.viveDeOtroDeporte;
bool _enOtroDeporte(Manager m, Tutorial t) => m.viveDeOtroDeporte;

/// Tu deporte: cómo se gana, dónde se compite y qué lo hace distinto. Dentro del
/// primer recorrido si empiezas en él, o suelto si te pasas más tarde.
List<PasoTutorial> _deTuDeporte(FaseTutorial f) => [
      PasoTutorial(
        id: '${f.name}Vives',
        fase: f,
        pestana: 0,
        ancla: AnclaTutorial.tuDeporte,
        titulo: 'Vives de esto',
        cuerpo: 'Aquí tienes lo siguiente que te conviene en tu deporte. Ve a por ello o espera: también llaman.',
        cuerpoSegun: (m) => 'Aquí tienes lo siguiente que te conviene en tu deporte. Ve a por ello o espera: también llaman.\n${disciplina(m.deportePrincipal!).reglas}',
        visibleSi: (m, t) => m.viveDeOtroDeporte,
      ),
      PasoTutorial(
        id: '${f.name}Distinto',
        fase: f,
        pestana: 0,
        titulo: 'Lo que lo hace distinto',
        cuerpo: 'Cada deporte tiene su manera de ganar, de subir y de cobrar.',
        cuerpoSegun: (m) => kDeCadaDeporte[m.deportePrincipal!]!.take(2).join('\n'),
        visibleSi: (m, t) => m.viveDeOtroDeporte,
      ),
      PasoTutorial(
        id: '${f.name}Donde',
        fase: f,
        pestana: 0,
        ancla: AnclaTutorial.tuDeporte,
        titulo: 'Dónde se compite',
        cuerpo: 'Se empieza por lo de casa y se sube ganando. Entra a verlo.',
        avance: AvanceTutorial.accion,
        indicacion: 'Toca DÓNDE COMPETIR',
        visibleSi: (m, t) => m.viveDeOtroDeporte && m.universo.oferta == null,
        avanzaSi: (m, t) => t.movilAbierto,
      ),
      PasoTutorial(
        id: '${f.name}App',
        fase: f,
        cuentaSi: (m, t) => m.viveDeOtroDeporte,
        titulo: 'De abajo arriba',
        cuerpo: 'Toca una organización para ver qué pide, qué paga y qué te falta para entrar. Lo que ya puedes hacer lleva su botón.',
        visibleSi: (m, t) => t.movilAbierto && m.viveDeOtroDeporte,
      ),
      PasoTutorial(
        id: '${f.name}Guarda',
        fase: f,
        cuentaSi: (m, t) => m.viveDeOtroDeporte,
        ancla: AnclaTutorial.movilGuardar,
        titulo: 'Y a entrenar',
        cuerpo: 'Guarda el móvil cuando lo hayas mirado. En la app Guía tienes tu deporte entero: reglas, puntos y el paso a la jaula.',
        avance: AvanceTutorial.accion,
        indicacion: 'Toca la flecha para guardarlo',
        visibleSi: (m, t) => m.viveDeOtroDeporte,
        avanzaSi: (m, t) => !t.movilAbierto,
      ),
    ];

final List<PasoTutorial> kGuionDelTutorial = [
  // ── EL PRIMER DÍA ──────────────────────────────────────────────────────
  const PasoTutorial(
    id: 'bienvenida',
    fase: FaseTutorial.inicio,
    pestana: 0,
    titulo: 'Bienvenido a BeStar MMA',
    cuerpo: 'Entrenas, avanzas los días y llegan las peleas: eso es el juego. Te enseño lo justo para empezar; lo demás, '
        'la primera vez que lo veas.',
    cuerpoEntrenador: 'Tus peleadores entrenan, avanzas los días y llegan sus peleas: eso es el juego. Te enseño lo justo '
        'para empezar; lo demás, la primera vez que lo veas.',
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
  ..._deTuDeporte(FaseTutorial.inicio),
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

  const PasoTutorial(
    id: 'inicioFin',
    fase: FaseTutorial.inicio,
    pestana: 0,
    titulo: 'Con esto ya puedes jugar',
    cuerpo: 'Sigue avanzando los días. Cuando abras una pestaña o el móvil por primera vez, te cuento para qué sirve. Si '
        'no sabes qué hacer, mira en Inicio.',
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
    fase: FaseTutorial.tuFicha,
    pestana: 1,
    ancla: AnclaTutorial.ficha,
    titulo: 'Pestaña Peleador',
    cuerpo: 'Quién eres: tu ficha, tu récord y, más abajo, tu legado, tu historia y las estadísticas de tus peleas.',
    visibleSi: (m, t) => !m.entrenando,
  ),
  PasoTutorial(
    id: 'atributos',
    fase: FaseTutorial.tuFicha,
    pestana: 1,
    ancla: AnclaTutorial.atributos,
    titulo: 'Tu desarrollo',
    cuerpo: 'Tus atributos, cómo cambian mes a mes y hasta dónde puedes llegar. Suben con lo que entrenas; cada nocaut '
        'que recibes te quita barbilla para siempre.',
    visibleSi: (m, t) => !m.entrenando,
  ),
  PasoTutorial(
    id: 'establo',
    fase: FaseTutorial.tuFicha,
    pestana: 1,
    ancla: AnclaTutorial.entrenador,
    titulo: 'Pestaña Establo',
    cuerpo: 'Tú como entrenador: tu nivel, tu especialidad y lo que te falta para subir.',
    visibleSi: (m, t) => m.entrenando,
  ),
  PasoTutorial(
    id: 'peleadores',
    fase: FaseTutorial.tuFicha,
    pestana: 1,
    ancla: AnclaTutorial.peleadores,
    titulo: 'Tus peleadores',
    cuerpo: 'Tu pupilo principal y, debajo, todos los demás con su próxima pelea. Toca a uno para abrir su ficha.',
    visibleSi: (m, t) => m.entrenando,
  ),
  PasoTutorial(
    id: 'capitulos',
    fase: FaseTutorial.tuFicha,
    pestana: 1,
    ancla: AnclaTutorial.capitulos,
    titulo: 'Fichar y tu carrera',
    cuerpo: 'Fichar y ojear promesas, y tu carrera, con los métodos que aprendes. Toca un capítulo para abrirlo.',
    visibleSi: (m, t) => m.entrenando,
  ),
  const PasoTutorial(
    id: 'gimnasio',
    fase: FaseTutorial.gimnasio,
    pestana: 2,
    ancla: AnclaTutorial.equipo,
    titulo: 'Pestaña Gimnasio',
    cuerpo: 'Además de qué entrenar, aquí eliges gimnasio y equipo. Un gimnasio mejor hace subir más deprisa, pero se '
        'paga cada mes.',
    cuerpoEntrenador: 'Dónde entrena tu establo, el vestuario, el cuerpo técnico y las normas. Todo lo de aquí cuenta '
        'para todos tus peleadores; un gimnasio mejor les hace subir más deprisa, pero se paga cada mes.',
  ),
  // Entrenando, el peso de cada pupilo va en su ficha.
  PasoTutorial(
    id: 'peso',
    fase: FaseTutorial.gimnasio,
    pestana: 2,
    ancla: AnclaTutorial.peso,
    titulo: 'El peso',
    cuerpo: 'Tu cuerpo, tu categoría y, más abajo, la dieta. Llegar muy por encima del límite se paga en el pesaje.',
    visibleSi: (m, t) => !m.entrenando,
  ),
  const PasoTutorial(
    id: 'ligas',
    fase: FaseTutorial.ranking,
    pestana: 3,
    ancla: AnclaTutorial.ligas,
    visibleSi: _enLaJaula,
    titulo: 'Pestaña Ranking',
    cuerpo: 'Todas las promotoras, de la más grande a la más pequeña. Toca una para ver tu división en ella.',
    cuerpoEntrenador: 'Todas las promotoras, de la más grande a la más pequeña. Toca una para ver la división de tu pupilo en ella.',
  ),
  const PasoTutorial(
    id: 'ranking',
    fase: FaseTutorial.ranking,
    pestana: 3,
    ancla: AnclaTutorial.ranking,
    visibleSi: _enLaJaula,
    titulo: 'El camino al cinturón',
    cuerpo: 'Ganar sube puestos y perder los baja. Arriba y viniendo de ganar, te ofrecen al campeón. Debajo está la '
        'división entera: toca a cualquiera para ver su ficha.',
  ),
  const PasoTutorial(
    id: 'rankingDeTuDeporte',
    fase: FaseTutorial.ranking,
    pestana: 3,
    visibleSi: _enOtroDeporte,
    titulo: 'Pestaña Ranking',
    cuerpo: 'Los mejores de tu deporte, organización a organización. Ganar sube puestos y perder los baja.',
  ),
  PasoTutorial(
    id: 'movil',
    fase: FaseTutorial.movil,
    ancla: AnclaTutorial.movil,
    titulo: 'El móvil',
    cuerpo: 'Todo lo que no es pelear ni entrenar está en el móvil. El globo rojo avisa de lo que está pendiente.',
    avance: AvanceTutorial.accion,
    indicacion: 'Toca el botón del móvil',
    avanzaSi: (m, t) => t.movilAbierto,
  ),
  PasoTutorial(
    id: 'movilApps',
    fase: FaseTutorial.movil,
    cuentaSiempre: true,
    ancla: AnclaTutorial.movilApps,
    titulo: 'Las apps',
    cuerpo: 'Van por grupos: desliza de lado para verlos. No hace falta mirarlas todas; cada una te dice para qué sirve, '
        'y la app Guía lo explica todo.',
    visibleSi: (m, t) => t.movilAbierto,
  ),
  PasoTutorial(
    id: 'movilGuardar',
    fase: FaseTutorial.movil,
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
    fase: FaseTutorial.movil,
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
    cuerpo: 'Sigue entrenando y avanzando: las peleas llegan. Lo que pase por primera vez te lo explico en cuanto '
        'aparezca. ¡A por ello!',
  ),

  // ── LA PRIMERA VEZ QUE LLEGA ALGO ──────────────────────────────────────
  const PasoTutorial(
    id: 'ofertaPelea',
    fase: FaseTutorial.ofertaPelea,
    pestana: 0,
    ancla: AnclaTutorial.ofertaPelea,
    titulo: 'Te ofrecen una pelea',
    cuerpo: 'Contra quién, cuánto se cobra y qué día. Al aceptar empieza el campamento, que es la preparación.',
  ),
  const PasoTutorial(
    id: 'ofertaDatos',
    fase: FaseTutorial.ofertaPelea,
    pestana: 0,
    ancla: AnclaTutorial.ofertaDatos,
    titulo: '¿Te conviene?',
    cuerpo: 'Aquí se comparan los dos, y abajo pone quién es favorito. Ganar a alguien mejor colocado te sube más. De '
        'amateur hay que aceptar; de profesional puedes rechazar hasta tres.',
    cuerpoEntrenador: 'Aquí se comparan los dos, y abajo pone quién es favorito. Ganar a alguien mejor colocado le sube '
        'más. De amateur hay que aceptar; de profesional se pueden rechazar hasta tres.',
  ),
  const PasoTutorial(
    id: 'sinContrato',
    fase: FaseTutorial.sinContrato,
    pestana: 0,
    titulo: 'Te has quedado sin contrato',
    cuerpo: 'Sin promotora no hay peleas. Sigue entrenando y avanza días: llegarán ofertas. Cuanto mejor sea tu récord, '
        'mejores promotoras llaman.',
  ),
  const PasoTutorial(
    id: 'suspendido',
    fase: FaseTutorial.suspendido,
    pestana: 0,
    titulo: 'Los médicos te paran',
    cuerpo: 'Después de una pelea dura no te dejan pelear durante un tiempo, para que te recuperes. Avanza días y se pasa '
        'solo.',
  ),
  const PasoTutorial(
    id: 'negociar',
    fase: FaseTutorial.negociar,
    titulo: 'La mesa de negociación',
    cuerpo: 'Sube o baja lo que quieras de su oferta. Antes de proponer, arriba ves qué probabilidad hay de cerrar. Si '
        'pides demasiado, se pueden levantar.',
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
    cuerpo: 'Aquí se ve cómo llegarías hoy. Ábrelo: el centro de prepelea tiene al rival, tu plan de pelea, el '
        'campamento y la noche, con los expertos.',
    cuerpoEntrenador: 'Aquí se ve cómo llegaría hoy tu pupilo. Ábrelo: el centro de prepelea tiene al rival, el plan de '
        'pelea, el campamento y la noche, con los expertos.',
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

  // ── LO QUE SE TUERCE O CAMBIA (la primera vez, en vivo) ────────────────
  const PasoTutorial(
    id: 'lesion',
    fase: FaseTutorial.lesion,
    pestana: 0,
    ancla: AnclaTutorial.avanzar,
    titulo: 'Estás de baja',
    cuerpo: 'Avanza días y se cura sola. Mientras, no puedes entrenar. En el móvil, la Clínica te dice qué tienes '
        'y qué acorta la baja.',
  ),
  const PasoTutorial(
    id: 'rojo',
    fase: FaseTutorial.rojo,
    pestana: 0,
    titulo: 'Estás en números rojos',
    cuerpo: 'Cada mes se pagan el gimnasio, tu gente y la vida. En el móvil, el Banco dice en qué se va. Una pelea o una '
        'marca lo arreglan; bajar de gimnasio o de equipo, también.',
  ),
  const PasoTutorial(
    id: 'separados',
    fase: FaseTutorial.separados,
    pestana: 0,
    titulo: 'Lo que se firma al separarse',
    cuerpo: 'Si hay hijos, cada mes sale la manutención según lo que ganas, y ves a tus hijos según la custodia. Lo que se '
        'llevó cada uno depende de si había gananciales o separación de bienes. Lo tienes en la app Mi vida.',
  ),
  const PasoTutorial(
    id: 'titulo',
    fase: FaseTutorial.titulo,
    pestana: 0,
    ancla: AnclaTutorial.cartel,
    titulo: 'Esta es por el cinturón',
    cuerpo: 'Son cinco asaltos: el fondo pesa más que nunca. Si ganas, eres campeón, cobras más y te tocará defenderlo.',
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
    cuerpo: 'Cuando suene ya no hay vuelta atrás: irte a mitad cuenta como derrota.',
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
    cuerpo: 'Equilibrio, presión, derribo o distancia. Cámbiala en cualquier minuto; debajo pone qué hace la elegida.',
    visibleSi: (m, t) => t.enLaJaula,
  ),
  PasoTutorial(
    id: 'minuto',
    fase: FaseTutorial.pelea,
    cuentaSiempre: true,
    ancla: AnclaTutorial.mandos,
    titulo: 'Los mandos',
    cuerpo: 'Pulsa AVANZAR y la pelea corre hasta el descanso; vuelve a pulsar para pararla. Con x2 va más rápida.',
    avance: AvanceTutorial.accion,
    indicacion: 'Pulsa AVANZAR',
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

  // ── FUERA DE LA JAULA: LA PROMOTORA ────────────────────────────────────
  const PasoTutorial(
    id: 'promoHola',
    fase: FaseTutorial.promotora,
    pagina: 0,
    titulo: 'Tu promotora',
    cuerpo: 'Montas eventos, fichas peleadores y haces crecer la empresa. Te enseño dónde está cada cosa: son cinco '
        'pasos.',
  ),
  const PasoTutorial(
    id: 'promoAvisos',
    fase: FaseTutorial.promotora,
    pagina: 0,
    ancla: AnclaTutorial.avisosOficio,
    titulo: 'Lo que pide atención',
    cuerpo: 'En Hoy sale lo urgente y lo que espera una respuesta: la tele, las marcas, las renovaciones. Si no hay '
        'nada, una línea verde.',
  ),
  PasoTutorial(
    id: 'promoCategorias',
    fase: FaseTutorial.promotora,
    pagina: 2,
    ancla: AnclaTutorial.promoCategorias,
    titulo: 'Abre tus categorías',
    cuerpo: 'Cada peso que abres es una categoría de tu promotora. Abre una y ficha en ella: para montar una pelea hacen '
        'falta dos peleadores listos del mismo peso.',
    visibleSi: (m, t) => m.pesosDeLaPromotora.isEmpty,
  ),
  PasoTutorial(
    id: 'promoFichar',
    fase: FaseTutorial.promotora,
    pagina: 2,
    subpagina: 1,
    visibleSi: (m, t) => m.pesosDeLaPromotora.isNotEmpty,
    ancla: AnclaTutorial.promoFichajes,
    titulo: 'Ficha peleadores',
    cuerpo: 'Para montar una pelea necesitas dos peleadores listos del mismo peso. Al lado de cada uno ves por cuánto '
        'firma; arriba eliges el peso.',
  ),
  const PasoTutorial(
    id: 'promoCartel',
    fase: FaseTutorial.promotora,
    pagina: 1,
    ancla: AnclaTutorial.promoCartel,
    titulo: 'Monta el cartel',
    cuerpo: 'Añade peleas (o deja que tu matchmaker lo proponga), elige ciudad, recinto y fecha, y programa el evento. '
        'En Promoción, arriba, lo vendes.',
  ),
  const PasoTutorial(
    id: 'promoDinero',
    fase: FaseTutorial.promotora,
    pagina: 3,
    ancla: AnclaTutorial.promoDinero,
    titulo: 'La caja',
    cuerpo: 'Es de la empresa: de ella salen las bolsas, el recinto y los sueldos. Si cierras un mes con más de 20K en '
        'rojo, quiebras.',
  ),
  const PasoTutorial(
    id: 'promoSiguiente',
    fase: FaseTutorial.promotora,
    ancla: AnclaTutorial.loSiguiente,
    titulo: 'Siempre sabrás qué toca',
    cuerpo: 'Abajo, el siguiente paso: tócalo y te lleva a él. Pasar el mes avanza el tiempo hasta tu evento. El '
        'interrogante de arriba lo explica todo y repite este tutorial.',
  ),

  // ── FUERA DE LA JAULA: LA AGENCIA ──────────────────────────────────────
  const PasoTutorial(
    id: 'agHola',
    fase: FaseTutorial.agencia,
    pagina: 0,
    titulo: 'Tu agencia',
    cuerpo: 'Representas peleadores: les buscas peleas, negocias sus bolsas y cobras tu comisión. Son cinco pasos.',
  ),
  const PasoTutorial(
    id: 'agAvisos',
    fase: FaseTutorial.agencia,
    pagina: 0,
    ancla: AnclaTutorial.avisosOficio,
    titulo: 'Las ofertas llegan a Hoy',
    cuerpo: 'Aceptar, pedir más (puede subir la bolsa o que la retiren) o decir que no. Aquí también sale quién está '
        'descontento.',
  ),
  const PasoTutorial(
    id: 'agFichar',
    fase: FaseTutorial.agencia,
    pagina: 2,
    ancla: AnclaTutorial.agRepresentables,
    titulo: 'A quién representar',
    cuerpo: 'Promesas ojeadas y peleadores sin agente. Con una prima firman seguro. En Viajes, arriba, ojeas más.',
  ),
  const PasoTutorial(
    id: 'agClientes',
    fase: FaseTutorial.agencia,
    pagina: 1,
    ancla: AnclaTutorial.agClientes,
    titulo: 'Tus clientes',
    cuerpo: 'Cada uno con su valor y lo contento que está contigo. Tócalo para buscarle pelea, patrocinios o una '
        'promotora mayor.',
  ),
  const PasoTutorial(
    id: 'agComision',
    fase: FaseTutorial.agencia,
    pagina: 3,
    ancla: AnclaTutorial.agComision,
    titulo: 'Tu comisión',
    cuerpo: 'Con menos comisión firman más; con más, ganas más por cada uno.',
  ),
  const PasoTutorial(
    id: 'agSiguiente',
    fase: FaseTutorial.agencia,
    ancla: AnclaTutorial.loSiguiente,
    titulo: 'Siempre sabrás qué toca',
    cuerpo: 'Abajo, el siguiente paso: tócalo y te lleva a él. Pasar el mes avanza el tiempo y tus clientes pelean. '
        'El interrogante de arriba lo explica todo y repite este tutorial.',
  ),

  // ── FUERA DE LA JAULA: LA MESA ─────────────────────────────────────────
  const PasoTutorial(
    id: 'mesaHola',
    fase: FaseTutorial.mesa,
    titulo: 'La mesa de comentaristas',
    cuerpo: 'Cada mes narras la estelar de tu cadena. Lo que aciertes y lo que falles decide tu carrera aquí.',
  ),
  PasoTutorial(
    id: 'mesaEstelar',
    fase: FaseTutorial.mesa,
    ancla: AnclaTutorial.mesaEstelar,
    titulo: 'Quién gana y cómo',
    cuerpo: 'Elige ganador y final, y narra. Mojarte en directo duplica lo que ganas o pierdes de credibilidad.',
    visibleSi: (m, t) => !(m.segundaVida?.mesa?.narradaEsteMes ?? true),
  ),
  const PasoTutorial(
    id: 'mesaCredibilidad',
    fase: FaseTutorial.mesa,
    ancla: AnclaTutorial.mesaCredibilidad,
    titulo: 'Tu credibilidad',
    cuerpo: 'Con ella te renuevan o te ficha una cadena mayor. Fallar con el gran favorito la hunde.',
  ),
  const PasoTutorial(
    id: 'mesaSiguiente',
    fase: FaseTutorial.mesa,
    ancla: AnclaTutorial.loSiguiente,
    titulo: 'Y a por el siguiente',
    cuerpo: 'Abajo, lo que toca. Pasar el mes trae la siguiente estelar.',
  ),

  // ── TU DEPORTE (al empezar a vivir de él) ──────────────────────────────
  ..._deTuDeporte(FaseTutorial.deporte),
];
