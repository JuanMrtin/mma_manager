// El torneo de un día, en pantalla. Se ve como la jaula (lib/main.dart): el
// cara a cara, el marcador, el relato, el descanso, las tácticas y el telón,
// pintados con las mismas piezas (lib/widgets/retransmision.dart). Encima del
// relato, el combate en 2D. Aquí solo se pinta y se elige: el combate está en
// lib/tatami.dart y el torneo, en lib/deportes_de_la_partida.dart.
// (test/deportes_pantalla_test.dart)
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'cinematicas.dart';
import 'widgets/cinematica_ui.dart';

import 'fight_engine.dart' show FightEngine, Tactic;
import 'deportes_de_la_partida.dart';
import 'deportistas.dart';
import 'dibujo_2d/escena.dart' show Combate2D, SaltaElTramo, prepararEscenaDeTapiz, sinAireDe;
import 'app_prefs.dart';
import 'azar.dart';
import 'cartas.dart';
import 'cuerpo_de_la_partida.dart';
import 'main.dart' show FightScreen;
import 'widgets/momento_tapiz.dart';
import 'widgets/noche_de_deporte.dart';
import 'disciplinas.dart';
import 'recintos.dart';
import 'esquina.dart';
import 'fighter.dart';
import 'manager.dart';
import 'sfx_service.dart';
import 'tatami.dart';
import 'theme/app_theme.dart';
import 'theme/marca.dart';
import 'traduccion/traducir.dart';
import 'vestuario.dart';
import 'voz_de_deporte.dart';
import 'widgets/anim.dart';
import 'widgets/imagenes_apps.dart';
import 'widgets/kit.dart';
import 'widgets/pospelea_tatami.dart';
import 'widgets/retransmision.dart';
import 'widgets/tx.dart';

class TatamiScreen extends StatefulWidget {
  final Manager manager;

  /// Ya jugado (la app se cerró a medias): solo se cuenta cómo acabó.
  final CuadroDeTorneo? jugado;

  /// Con lo que sales del vestuario (lib/vestuario.dart).
  final SalidaDelVestuario? salida;

  /// El primer combate ha empezado: desde aquí no se repite.
  final VoidCallback? alEmpezar;

  /// El torneo está apuntado en la partida.
  final Future<void> Function(CuadroDeTorneo c)? alCerrar;

  /// Los mejores momentos a pantalla completa antes de contarlos.
  final bool momentosEnVideo;

  /// Guardar tras cobrar o contestar algo en la pospelea.
  final VoidCallback? guardar;

  const TatamiScreen({super.key, required this.manager, this.jugado, this.salida, this.alEmpezar, this.alCerrar, this.guardar, this.momentosEnVideo = false});

  @override
  State<TatamiScreen> createState() => _TatamiScreenState();
}

/// Lo que enseña el marcador. Mientras el dibujo cuenta un tramo, se ve el de
/// antes: si no, los puntos y el final se sabrían antes de verlos.
class _Foto {
  final int puntosA, puntosB, periodosA, periodosB, totalA, totalB, marcadosA, marcadosB, faltasA, faltasB;
  final int periodo, reloj, cerrados;
  final double gasA, gasB;
  final bool oro, acabado, hayArriba, arribaTu;

  _Foto(CombateDeTapiz c)
      : puntosA = c.a.puntos,
        puntosB = c.b.puntos,
        periodosA = c.a.periodos,
        periodosB = c.b.periodos,
        totalA = c.a.total,
        totalB = c.b.total,
        marcadosA = c.a.marcados,
        marcadosB = c.b.marcados,
        faltasA = c.a.faltas,
        faltasB = c.b.faltas,
        periodo = c.periodo,
        reloj = c.reloj,
        cerrados = c.cerrados.length,
        gasA = c.a.gas,
        gasB = c.b.gas,
        oro = c.oro,
        acabado = c.acabado,
        hayArriba = c.arriba != null,
        arribaTu = identical(c.arriba, c.a);

  /// Lo de antes del tramo, con los contadores y la postura de la última línea
  /// que ya se ha visto.
  _Foto.vista(_Foto f, CuentasDelLance n, int? suelo)
      : puntosA = n.puntosA,
        puntosB = n.puntosB,
        periodosA = f.periodosA,
        periodosB = f.periodosB,
        totalA = n.totalA,
        totalB = n.totalB,
        marcadosA = n.marcadosA,
        marcadosB = n.marcadosB,
        faltasA = n.faltasA,
        faltasB = n.faltasB,
        periodo = f.periodo,
        reloj = f.reloj,
        cerrados = f.cerrados,
        gasA = f.gasA,
        gasB = f.gasB,
        oro = f.oro,
        acabado = f.acabado,
        hayArriba = suelo == null ? f.hayArriba : suelo != 0,
        arribaTu = suelo == null ? f.arribaTu : suelo > 0;
}

class _TatamiScreenState extends State<TatamiScreen> with TickerProviderStateMixin {
  Manager get m => widget.manager;
  late final CuadroDeTorneo _c = widget.jugado ?? m.cuadroDeHoy();
  late final Disciplina _x = disciplina(_c.org.deporte);
  late final Recinto _donde = Recinto.deOrg(_c.org);

  /// Lo que se llamaba la noche, antes de cerrarla.
  late final String _categoria = _x.nombreDeCategoria(_c.cat);
  CombateDeTapiz? _ahora;
  CierreDeDeporte? _cierre;

  /// Las líneas del relato que ya se han visto en el dibujo.
  int _vistas = 0;
  _Foto? _antes;
  PlanDeTapiz _plan = PlanDeTapiz.atacar;
  bool _consejoPendiente = false;

  /// Lo que se dice en las esquinas, detrás de la línea del relato que toque.
  final List<(int, String, Color)> _charla = [];
  final Random _rng = nuevoAzar();
  final ScrollController _lista = ScrollController();
  GlobalKey _dibujo = GlobalKey();

  int _autoModo = 0;
  Timer? _autoTimer;
  static const List<int> _autoMs = [0, 650, 220];

  late final AnimationController _temblor = AnimationController(vsync: this, duration: AppMotion.slow);
  late final AnimationController _fogonazo = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  Color _colorFogonazo = AppColors.danger;
  (IconData, String, String?, Color)? _rotulo;
  int _rotulos = 0;
  Timer? _rotuloTimer;

  @override
  void initState() {
    super.initState();
    _c;
    _categoria;
    if (widget.jugado != null) {
      _cierre = m.cerrarElTorneo(_c);
    } else {
      // Con el cara a cara ya quieto, se prepara el dibujo del combate.
      _calor = Timer(const Duration(milliseconds: 500), () {
        if (mounted) prepararEscenaDeTapiz(_x.deporte, _escena(context), _donde);
      });
    }
  }

  Timer? _calor;

  /// La pelea entera en 2D (Ajustes): el dibujo grande, sin relato ni vídeos
  /// aparte.
  late final bool _en2D = AppPrefs.peleaEn2D;

  /// «Solo texto» en Ajustes: ni dibujo ni vídeos.
  late final bool _soloTexto = !_en2D && AppPrefs.soloTexto;

  /// Lo que mide el dibujo: cede sitio en las pantallas bajas para que los
  /// botones quepan siempre enteros.
  static double _altoDelDibujo(double hueco) => (hueco - 470).clamp(150.0, 330.0);

  Size _escena(BuildContext context) {
    final Size s = MediaQuery.sizeOf(context);
    final double hueco = s.height - MediaQuery.paddingOf(context).vertical;
    return Size(s.width, _en2D ? (hueco - 458).clamp(120.0, 520.0) : _altoDelDibujo(hueco));
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _rotuloTimer?.cancel();
    _calor?.cancel();
    _temblor.dispose();
    _fogonazo.dispose();
    _lista.dispose();
    super.dispose();
  }

  /// Lo que dice su deporte de esto (lib/voz_de_deporte.dart).
  String _suyo(String clave, [String si = '']) => VozDeDeporte.fija(_x.deporte, clave) ?? si;

  /// Los que se agarran y los que se pegan.
  late final IconData _icono = _x.tapiz!.haySuelo ? Icons.sports_kabaddi : Icons.sports_martial_arts;

  /// El dibujo aún está contando el último tramo.
  bool get _enMarcha => _ahora != null && _vistas < _ahora!.relato.length;

  _Foto get _mk {
    final CombateDeTapiz c = _ahora!;
    final _Foto? antes = _antes;
    if (!_enMarcha || antes == null) return _Foto(c);
    if (_vistas <= _desdeElTramo) return antes;
    final Lance visto = c.relato[_vistas - 1];
    return visto.cuentas == null ? antes : _Foto.vista(antes, visto.cuentas!, visto.suelo);
  }

  /// Cuántas líneas había al empezar el tramo que se está viendo.
  int _desdeElTramo = 0;

  /// Ya hay un combate subiendo al ring: un toque de más no abre otro.
  bool _subiendo = false;

  /// Los torneos de golpeo (kRingDeTorneo): el combate es el de la jaula, con su
  /// pantalla, su motor y su dibujo, y las reglas de su deporte. Al volver, se
  /// apunta en el cuadro.
  Future<void> _pelearEnLaJaula(ReglasDeRing r) async {
    if (_subiendo) return;
    _subiendo = true;
    final int antes = _c.hechos.length;
    final CombateDeTapiz c = m.siguienteCombate(_c);
    final (Fighter yo, Fighter rival) = m.paraElRing(_c);
    final Object? fin = await Navigator.of(context).push<Object?>(MaterialPageRoute<Object?>(
      builder: (_) => FightScreen(
        playerFighter: yo,
        opponentFighter: rival,
        momentosEnVideo: widget.momentosEnVideo,
        cornerman: m.esquinaDeLaPelea,
        referee: m.assignedReferee,
        estilo: m.estilo,
        pais: m.paisDelJugador,
        cartel: '${_c.nombre}  ·  ${_c.ronda(antes)}',
        asaltos: r.asaltos,
        minutosPorAsalto: r.minutos,
        guantes: r.guantes,
        boxeo: true,
        kick: r.patadas,
        deporte: _x.deporte,
        sinEmpate: true,
        recinto: _donde,
        lugar: m.scheduledFight?.sede?.ciudad,
        pesos: m.pesaje == null ? null : (tu: m.pesaje!.jaula, rival: m.pesaje!.rivalJaula),
        localia: m.localiaDeLaPelea,
        // Cada combate del día se lleva algo del anterior.
        castigoFormaA: antes == 0 ? m.castigoDelVestuario : 0.04 * antes,
        nerviosA: antes == 0 ? m.nerviosDeTuNoche : 0,
        factorLesiones: m.opciones.factorLesiones,
        obediencia: m.obedienciaDelPupilo,
        entrenador: m.entrenando ? m.entrenador!.nombre : null,
        salida: antes == 0 ? widget.salida : null,
        conSalida: antes == 0,
        alSonarCampana: () {
          if (antes == 0) widget.alEmpezar?.call();
        },
      ),
    ));
    _subiendo = false;
    if (!mounted || fin is! FightEngine || !fin.isFinished) return;
    m.apuntarLoDeLaJaula(c, fin, yo, rival);
    m.dejarCicatrices(fin, yo, rival);
    if (fin.insististeAlMedico && fin.wonBy(yo)) m.secretoConseguido('medico');
    _ahora = c;
    await _seguir();
  }

  bool _salidaVista = false;

  void _salir() {
    if (kRingDeTorneo[_x.deporte] case final ReglasDeRing r) {
      _pelearEnLaJaula(r);
      return;
    }
    // El primer combate del día, con la salida al tapiz.
    if (_c.hechos.isEmpty && !_salidaVista && hayCinematicas(context)) {
      _salidaVista = true;
      final Fighter yo = m.currentFighter;
      verCine(
              context,
              Cine(
                  tipo: TipoDeCine.salida,
                  nombre: yo.name,
                  apodo: yo.nickname,
                  detalle: _c.nombre,
                  deporte: _x.deporte,
                  bandera: m.estilo.bandera ? m.paisDelJugador : '',
                  efecto: m.estilo.efecto))
          .then((_) {
        if (mounted) _salir();
      });
      return;
    }
    if (_c.hechos.isEmpty) widget.alEmpezar?.call();
    sfx(Sfx.bell);
    Haptics.confirma();
    final c = m.siguienteCombate(_c)..empezar();
    setState(() {
      _vistas = 0;
      _antes = null;
      _asaltosConMomento.clear();
      _charla.clear();
      _dibujo = GlobalKey();
      _ahora = c;
      _plan = PlanDeTapiz.atacar;
      _consejoPendiente = true;
      _hablaElRival(c);
      if (widget.salida case final SalidaDelVestuario s when _c.hechos.isEmpty) {
        _plan = switch (s.tactica) { Tactic.keepDistance => PlanDeTapiz.esperar, _ => PlanDeTapiz.atacar };
        _darConsejo(s.consejo);
      }
    });
  }

  int _aFavor(CombateDeTapiz c) {
    int s = 0;
    for (final (a, b) in c.cerrados) {
      s += (a - b).sign;
    }
    return s;
  }

  ConsejoDeEsquina _sugerido(CombateDeTapiz c, {bool rival = false}) => consejoRecomendado(
      asaltosAFavor: rival ? -_aFavor(c) : _aFavor(c),
      aguante: rival ? c.b.gas : c.a.gas,
      quedan: c.r.periodos - c.periodo + 1);

  /// Lo último que ha dicho el otro rincón: el tuyo no lo repite.
  String? _fraseDelRival;

  void _hablaElRival(CombateDeTapiz c) {
    final suyo = _sugerido(c, rival: true);
    c.aconsejar(c.b, suyo);
    final String frase = fraseDelConsejo(suyo, _rng, deporte: _x.deporte, aFavor: c.cerrados.isEmpty ? null : -_aFavor(c));
    _fraseDelRival = frase;
    _charla.add((c.relato.length, '${traducir('Rincón rival')}: "${traducir(frase)}"', AppColors.muted));
  }

  void _darConsejo(ConsejoDeEsquina consejo) {
    final c = _ahora!;
    if (!_consejoPendiente || c.acabado) return;
    c.aconsejar(c.a, consejo);
    final String frase = fraseDelConsejo(consejo, _rng, deporte: _x.deporte, aFavor: c.cerrados.isEmpty ? null : _aFavor(c), distintaDe: _fraseDelRival);
    _consejoPendiente = false;
    _charla.add((c.relato.length, '${traducir('Tu esquina')}: «${traducir(frase)}»', AppTheme.skin.ink));
  }

  /// «Siguiente»: con el dibujo en marcha, lo salta; si no, otro tramo.
  void _siguiente() {
    final c = _ahora;
    if (c == null) return;
    if (_enMarcha) {
      (_dibujo.currentState as SaltaElTramo?)?.saltar();
      return;
    }
    if (c.acabado) return;
    if (_consejoPendiente) _darConsejo(_sugerido(c));
    final int periodo = c.periodo;
    final int contados = c.relato.length;
    setState(() {
      _antes = _Foto(c);
      _desdeElTramo = c.relato.length;
      if (_plan == PlanDeTapiz.guardar && !_puedeGuardar(c)) _plan = PlanDeTapiz.atacar;
      c.tramo(_plan, c.planDe(c.b));
      if (!c.acabado && c.periodo != periodo) {
        _consejoPendiente = true;
        _hablaElRival(c);
      }
    });
    _verSiHayMomento(c, contados);
  }

  /// Como en la jaula: la jugada grande se ve primero y se cuenta al cerrarla.
  Future<void> _verSiHayMomento(CombateDeTapiz c, int desde) async {
    if (_en2D || _soloTexto || !widget.momentosEnVideo || !FightScreen.videosDeMomentos || MediaQuery.disableAnimationsOf(context)) return;
    final Lance? l = momentoDe(c.relato.skip(desde), _asaltosConMomento);
    if (l == null) return;
    _asaltosConMomento.add(l.periodo);
    _enVideo = true;
    await verElMomento(context, deporte: _x.deporte, lance: l, yo: c.a.nombre, rival: c.b.nombre, escena: _escena(context), recinto: _donde);
    _enVideo = false;
    if (mounted) (_dibujo.currentState as SaltaElTramo?)?.saltar();
  }

  final Set<int> _asaltosConMomento = {};
  bool _enVideo = false;

  bool _puedeGuardar(CombateDeTapiz c) => c.r.jueces || identical(c.delante, c.a);

  void _programarAuto() {
    _autoTimer?.cancel();
    _autoTimer = null;
    if (_autoModo == 0) return;
    _autoTimer = Timer.periodic(Duration(milliseconds: _autoMs[_autoModo]), (_) {
      // El automático espera a que el dibujo acabe.
      if (!mounted || _enVideo || _ahora == null || _enMarcha) return;
      // Se para al acabar y en cada descanso: ahí decides qué hacer.
      if (_ahora!.acabado || _consejoPendiente) {
        _pararAuto();
      } else {
        _siguiente();
      }
    });
  }

  int get _velocidad => FightScreen.velocidadElegida;

  /// El botón: el combate corre hasta el descanso, o se para.
  void _avanzar() {
    if (!FightScreen.correSola) {
      _siguiente();
      return;
    }
    if (_autoModo != 0) {
      _pararAuto();
      return;
    }
    // Darle a avanzar es salir ya: sin elegir nada, vale lo que sugiere tu esquina.
    if (_consejoPendiente && _ahora != null) _darConsejo(_sugerido(_ahora!));
    setState(() => _autoModo = _velocidad);
    _programarAuto();
    // Sin esperar al primer tic: se ve salir nada más tocar.
    if (!_enVideo && !_enMarcha) _siguiente();
  }

  void _cambiarVelocidad() {
    setState(() {
      FightScreen.velocidadElegida = _velocidad == 1 ? 2 : 1;
      if (_autoModo != 0) _autoModo = _velocidad;
    });
    _programarAuto();
  }

  void _pararAuto() {
    setState(() => _autoModo = 0);
    _programarAuto();
  }

  /// Lo que se acaba de ver en el dibujo: rótulo, fogonazo, temblor y grada.
  void _alVer(int n) {
    final c = _ahora;
    if (c == null) return;
    final int desde = _vistas;
    setState(() {
      _vistas = n;
      for (int i = desde; i < min(n, c.relato.length); i++) {
        final Lance l = c.relato[i];
        final Color color = l.lado > 0 ? AppTheme.skin.ink : (l.lado < 0 ? AppTheme.rival : AppColors.gold);
        if (l.tipo == TipoDeLance.marca) {
          _ponerRotulo(Icons.add_circle, l.tecnica.isEmpty ? 'PUNTOS' : l.tecnica.toUpperCase(), l.nota.isEmpty ? null : l.nota, color);
          _encender(color);
        } else if (l.tipo == TipoDeLance.falta) {
          _ponerRotulo(Icons.gavel, 'FALTA', null, AppColors.warning);
          _encender(AppColors.warning);
        }
      }
    });
    if (c.acabado && n >= c.relato.length && desde < n) {
      _rotulo = null;
      _pararAuto();
      _encender(identical(c.ganador, c.a) ? AppColors.gold : AppColors.danger);
      if (!MediaQuery.disableAnimationsOf(context)) _temblor.forward(from: 0);
      identical(c.ganador, c.a) ? Haptics.exito() : Haptics.hito();
      sfx(Sfx.bellEnd);
    }
    _alPrincipio();
  }

  void _ponerRotulo(IconData icono, String titulo, String? detalle, Color color) {
    _rotuloTimer?.cancel();
    _rotulo = (icono, titulo, detalle, color);
    _rotulos++;
    _rotuloTimer = Timer(const Duration(milliseconds: 1700), () {
      if (mounted) setState(() => _rotulo = null);
    });
  }

  void _encender(Color color) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _colorFogonazo = color;
    _fogonazo.forward(from: 0);
  }

  void _alPrincipio() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _lista.hasClients) {
          _lista.animateTo(0, duration: AppMotion.of(context, AppMotion.medium) + const Duration(milliseconds: 1), curve: AppMotion.enter);
        }
      });

  /// Cerrar a medias es abandonar, como tirar la toalla en la jaula.
  Future<void> _alCerrarPantalla() async {
    final c = _ahora;
    if (c == null) return;
    if (c.acabado) {
      (_dibujo.currentState as SaltaElTramo?)?.saltar();
      return;
    }
    _pararAuto();
    final bool? dejarlo = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Tx('¿ABANDONAR?', style: AppTheme.display(size: 22)),
        content: Tx('Paras el combate. Cuenta como derrota en tu récord.', style: AppTheme.body(size: 14, height: 1.45)),
        actions: [
          BotonesDeDialogo(
            no: 'Seguir peleando',
            alNo: () => Navigator.of(ctx).pop(false),
            claveNo: const Key('seguirPeleando'),
            si: 'Abandonar',
            peligro: true,
            alSi: () => Navigator.of(ctx).pop(true),
            claveSi: const Key('abandonarElCombate'),
          ),
        ],
      ),
    );
    if (dejarlo != true || !mounted || c.acabado) return;
    setState(() {
      _antes = _Foto(c);
      _desdeElTramo = c.relato.length;
      _consejoPendiente = false;
      c.abandonar();
    });
  }

  NocheDeDeporte? _extras;

  Future<void> _seguir() async {
    final c = _ahora!;
    _c.hechos.add(c);
    if (!_c.acabado) {
      setState(() => _ahora = null);
      return;
    }
    final int dinero = m.money, seguidores = m.currentFighter.socialMediaFollowers;
    final cartasDeAntes = NocheDeDeporte.foto(m);
    final bool titulo = m.scheduledFight?.tituloDeporte ?? false;
    final bool eraSuyo = titulo && m.tusCinturonesEn(_x.deporte).any((y) => y.clave == m.orgDeLaNoche?.clave);
    final r = m.cerrarElTorneo(_c);
    if (r.bien) sfx(Sfx.success);
    final bool gano = _c.suelta ? identical(c.ganador, c.a) : _c.puesto == 1;
    final bool antes = c.forma == FormaDeGanar.final_;
    m.cartasDeLaNocheDeDeporte(_x.deporte, c.b.nombre, gano: gano, titulo: titulo, defendio: eraSuyo && gano, antesDelFinal: antes);
    _extras = NocheDeDeporte(m,
        gano: gano,
        cobrado: m.money - dinero,
        seguidores: m.currentFighter.socialMediaFollowers - seguidores,
        antesDelFinal: antes,
        cartas: NocheDeDeporte.nuevas(m, cartasDeAntes),
        enElRing: false,
        guardar: widget.guardar);
    setState(() {
      _ahora = null;
      _cierre = r;
    });
    await widget.alCerrar?.call(_c);
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: _cierre != null || (_c.hechos.isEmpty && _ahora == null),
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _alCerrarPantalla();
        },
        child: AnimatedBuilder(
          animation: _temblor,
          builder: (_, hijo) {
            final double v = _temblor.value;
            final double dx = v == 0 || v == 1 ? 0 : sin(v * pi * 6) * 7 * (1 - v);
            return Transform.translate(offset: Offset(dx, 0), child: hijo);
          },
          child: RepaintBoundary(
            child: Scaffold(
              backgroundColor: AppColors.bg,
              body: _cierre != null
                  ? SafeArea(child: _final(_cierre!))
                  : _ahora != null
                      ? _combate(_ahora!)
                      : _caraACara(),
            ),
          ),
        ),
      );

  // ── EL CARA A CARA ────────────────────────────────────────────────────────

  Widget _conBoton(List<Widget> hijos, Widget boton) => Column(children: [
        Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(14, 10, 14, 16), children: hijos)),
        Padding(padding: const EdgeInsets.fromLTRB(14, 6, 14, 12), child: boton),
      ]);

  Widget _cabecera(String debajo) => CabeceraConFoto(_c.nombre, subtitulo: debajo, foto: Escena.golpe, clave: _c.org.deporte, baja: true);

  /// Las rondas, con lo que ya ha pasado.
  Widget _cuadro() => PanelCard(etiqueta: _c.suelta ? 'El combate' : 'Tu lado del cuadro', icono: _c.suelta ? Icons.sports_martial_arts : Icons.account_tree, children: [
        for (int i = 0; i < _c.rivales.length; i++) ...[
          if (i > 0) const Divider(height: 14, color: AppColors.border),
          Row(children: [
            SizedBox(width: 78, child: Tx(_c.ronda(i), style: AppTheme.label(size: 12, color: i == _c.hechos.length ? AppColors.gold : AppColors.muted))),
            Expanded(
              child: i > _c.hechos.length || (i == _c.hechos.length && _c.acabado)
                  ? Tx('Por decidir', style: AppTheme.body(size: 13, color: AppColors.muted))
                  : Text(_c.rivales[i].nombre, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 13.5, weight: FontWeight.w700)),
            ),
            if (i < _c.hechos.length) ...[
              const SizedBox(width: 8),
              Flexible(
                child: Tx(_c.hechos[i].resumen,
                    maxLines: 2, textAlign: TextAlign.end, style: AppTheme.body(size: 12, color: AppColors.silver)),
              ),
              const SizedBox(width: 6),
              Icon(_c.gano(_c.hechos[i]) ? Icons.check : Icons.close, size: 17, color: _c.gano(_c.hechos[i]) ? AppColors.success : AppColors.danger),
            ],
          ]),
        ],
      ]);

  Widget _caraACara() {
    final int i = _c.hechos.length;
    final Atleta a = _c.rivales[i];
    final Fighter tu = m.comoTePresentas(_x.deporte);
    final Fighter rival = m.comoRival(a);
    return FondoMarca(
      foco: const Alignment(0, -0.25),
      noche: true,
      child: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 8), children: [
              if (_c.hechos.isEmpty)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Pressable(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Padding(padding: EdgeInsets.all(10), child: Icon(Icons.arrow_back, color: Colors.white, size: 22)),
                  ),
                ),
              const FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: TituloMarca('CARA A CARA', size: 46, color: AppColors.gold, maxLines: 1),
                ),
              ),
              const SizedBox(height: 14),
              FightPoster(tu: tu, rival: rival, cabecera: '${traducir(_c.nombre)}  ·  ${traducir(_categoria)}  ·  ${traducir(_c.ronda(i))}', grande: 29),
              const SizedBox(height: 10),
              OctaCard(
                key: const Key('siguienteDelCuadro'),
                padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
                margin: EdgeInsets.zero,
                color: Colors.black.withValues(alpha: 0.55),
                border: AppColors.gold.withValues(alpha: 0.45),
                child: Column(children: [
                  DuelRow('NIVEL', tu.striking, rival.striking, maximo: 100),
                  DuelRow('FONDO', tu.cardio, rival.cardio, maximo: 100),
                  DuelRow('VICTORIAS', tu.wins, rival.wins),
                  DuelRow('DERROTAS', tu.losses, rival.losses),
                  const SizedBox(height: 6),
                  Text(traducir(a.pais), style: AppTheme.body(size: 12.5, color: AppColors.silver)),
                  const SizedBox(height: 4),
                  Tx(_c.org.porVeladas ? 'Un rival y una noche. Mañana no hay otra ronda.' : i == 0 ? 'Báscula hecha a las siete, sin agua que sacar. Quien pierde se va a casa.' : _suyo('pausa'),
                      textAlign: TextAlign.center, style: AppTheme.body(size: 12.5, color: AppColors.silver)),
                ]),
              ),
              const SizedBox(height: 10),
              _cuadro(),
              PanelCard(etiqueta: 'Cómo se gana', icono: Icons.menu_book, children: [Tx(_c.org.reglas, style: AppTheme.body(size: 13, height: 1.35))]),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: CtaButton(
              key: const Key('salirAlTapiz'),
              label: _suyo('salir'),
              icon: _icono,
              color: AppColors.oroLogo,
              onColor: Marca.tinta,
              onPressed: _salir,
            ),
          ),
        ]),
      ),
    );
  }

  // ── EL COMBATE ────────────────────────────────────────────────────────────

  Widget _lado(CombateDeTapiz c, double gas, int faltas, Color color, bool tuyo) => Column(
        crossAxisAlignment: tuyo ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          Tx('CARDIO', style: AppTheme.label(size: 8)),
          const SizedBox(height: 3),
          BarraDeDuelo(gas / 100, gas < 32 ? AppColors.danger : color, alto: 11, tuyo: tuyo),
          const SizedBox(height: 3),
          Tx(gas > 75 ? 'Fresco' : gas > 55 ? 'Bien' : gas > 32 ? 'Respira fuerte' : 'Sin aire', style: AppTheme.body(size: 11, color: AppColors.muted)),
          if (faltas > 0) Tx('$faltas ${traducir(_suyo(faltas == 1 ? 'f1' : 'f2'))}', style: AppTheme.body(size: 11, color: AppColors.warning)),
        ],
      );

  Widget _cifras(CombateDeTapiz c, _Foto f) {
    Widget celda(String etiqueta, int a, int b) => Expanded(
          child: Column(children: [
            Tx(etiqueta, maxLines: 1, style: AppTheme.label(size: 8)),
            const SizedBox(height: 1),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text('$a', style: AppTheme.stat(size: 15, color: AppTheme.skin.ink)),
                Text(' - ', style: AppTheme.body(size: 11, color: AppColors.muted)),
                Text('$b', style: AppTheme.stat(size: 15, color: AppTheme.rival)),
              ]),
            ),
          ]),
        );
    return Row(children: [
      if (!c.r.jueces) celda('PUNTOS', f.totalA, f.totalB),
      celda('ACCIONES', f.marcadosA, f.marcadosB),
      celda('FALTAS', f.faltasA, f.faltasB),
      if (c.r.porPeriodos) celda(c.r.cincoJueces ? 'JUECES' : 'ASALTOS', f.periodosA, f.periodosB),
    ]);
  }

  Widget _marcador(CombateDeTapiz c, _Foto f) {
    final int queda = c.r.segundos - f.reloj;
    final double transcurrido = (((f.periodo - 1) * c.r.segundos + f.reloj) / (c.r.periodos * c.r.segundos)).clamp(0.0, 1.0);
    final int total = f.marcadosA + f.marcadosB;
    return Column(children: [
      SizedBox(
        height: 72,
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(child: BloqueDeNombre(c.a.nombre, AppTheme.skin.primary, tuyo: true)),
          TanteoCentral(
            marcador: c.r.cincoJueces ? '${f.periodosA} - ${f.periodosB}' : c.r.jueces ? 'VS' : '${f.puntosA} - ${f.puntosB}',
            reloj: f.acabado ? 'FINAL' : f.oro ? '--:--' : '${queda ~/ 60}:${(queda % 60).toString().padLeft(2, '0')}',
            acabada: f.acabado,
          ),
          Expanded(child: BloqueDeNombre(c.b.nombre, AppTheme.rival, tuyo: false)),
        ]),
      ),
      SizedBox(
        width: double.infinity,
        height: 4,
        child: ColoredBox(
          color: AppColors.borderStrong,
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: f.acabado ? 1 : transcurrido,
            child: const ColoredBox(color: AppColors.gold),
          ),
        ),
      ),
      Container(
        color: AppColors.card,
        padding: const EdgeInsets.fromLTRB(12, 7, 12, 7),
        child: Column(children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: _lado(c, f.gasA, f.faltasA, AppTheme.skin.ink, true)),
            const SizedBox(width: 16),
            Expanded(child: _lado(c, f.gasB, f.faltasB, AppTheme.rival, false)),
          ]),
          // En 2D, en los móviles bajos el sitio es para el dibujo (como en MMA).
          if (!_en2D || MediaQuery.sizeOf(context).height >= 780) ...[
            const SizedBox(height: 6),
            TiraDeIniciativa(total == 0 ? 0 : (f.marcadosA - f.marcadosB) / total),
            const SizedBox(height: 5),
            _cifras(c, f),
          ],
        ]),
      ),
    ]);
  }

  /// Cómo lee tu esquina cada asalto cerrado.
  Widget _tiraEsquina(CombateDeTapiz c, int cerrados) => Container(
        color: AppColors.surface,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            Tx('TU ESQUINA', style: AppTheme.label(size: 9)),
            const SizedBox(width: 10),
            for (final (i, (a, b)) in c.cerrados.take(cerrados).indexed)
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Tx('R${i + 1} ${traducir(a == b ? 'Apretado' : a > b ? 'Tuyo' : 'Suyo')}',
                    style: AppTheme.body(size: 11, color: a == b ? AppColors.muted : a > b ? AppTheme.skin.ink : AppTheme.rival)),
              ),
          ]),
        ),
      );

  /// Una línea del relato, con la misma forma que en la jaula: lo gordo, en su
  /// tarjeta teñida del color de quien lo hace.
  Widget _lance(CombateDeTapiz c, Lance l, {required bool reciente}) {
    final bool gordo = l.tipo == TipoDeLance.marca || l.tipo == TipoDeLance.final_ || l.tipo == TipoDeLance.falta;
    final Color lado = l.lado > 0 ? AppTheme.skin.ink : (l.lado < 0 ? AppTheme.rival : AppColors.muted);
    final Color color = l.tipo == TipoDeLance.falta ? AppColors.warning : (l.tipo == TipoDeLance.reloj ? AppColors.gold : lado);
    final int queda = l.oro ? l.segundo : c.r.segundos - l.segundo;
    final Widget fila = Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(
        width: 36,
        child: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text('${l.oro ? '+' : ''}${queda ~/ 60}:${(queda % 60).toString().padLeft(2, '0')}',
              style: AppTheme.stat(size: 10.5, color: gordo ? color : AppColors.muted)),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 1, right: 8),
        child: Icon(
            switch (l.tipo) {
              TipoDeLance.marca => Icons.add_circle,
              TipoDeLance.final_ => Icons.emoji_events,
              TipoDeLance.falta => Icons.gavel,
              TipoDeLance.reloj => Icons.timer,
              TipoDeLance.tanteo => _icono,
              TipoDeLance.ambiente => Icons.campaign_outlined,
            },
            size: reciente ? 15 : 13,
            color: color),
      ),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Tx(l.texto,
              style: AppTheme.body(
                  size: reciente ? 14 : 12.5,
                  weight: gordo ? FontWeight.w700 : FontWeight.w400,
                  color: reciente ? AppColors.text : AppColors.muted,
                  height: 1.38)),
          if (l.nota.isNotEmpty) Tx(l.nota, style: AppTheme.stat(size: gordo ? 16 : 14, color: color)),
        ]),
      ),
    ]);
    if (!gordo) return Padding(padding: const EdgeInsets.fromLTRB(2, 3, 2, 3), child: fila);
    return Container(
      margin: const EdgeInsets.only(top: 2, bottom: 6),
      padding: const EdgeInsets.fromLTRB(8, 7, 10, 7),
      decoration: ShapeDecoration(
        color: color.withValues(alpha: reciente ? 0.16 : 0.08),
        shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: color.withValues(alpha: reciente ? 0.6 : 0.3), width: reciente ? 1.5 : 1)),
      ),
      child: fila,
    );
  }

  /// El relato, lo último arriba, con sus asaltos y lo que dicen las esquinas.
  Widget _narracion(CombateDeTapiz c) {
    final List<Widget> l = [];
    int periodo = 0;
    for (int i = 0; i <= _vistas && i <= c.relato.length; i++) {
      for (final (donde, texto, color) in _charla) {
        if (donde == i) {
          l.add(Padding(
            padding: const EdgeInsets.fromLTRB(2, 4, 2, 6),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(padding: const EdgeInsets.only(top: 2, right: 9), child: Icon(Icons.record_voice_over, size: 14, color: color)),
              Expanded(child: Text(texto, style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.42))),
            ]),
          ));
        }
      }
      if (i == _vistas || i == c.relato.length) break;
      final Lance x = c.relato[i];
      if (x.periodo != periodo) {
        periodo = x.periodo;
        if (c.r.periodos > 1) l.add(SeparadorDeAsalto('ASALTO $periodo'));
      }
      l.add(_lance(c, x, reciente: i >= _vistas - 3));
    }
    return ListView.builder(
      controller: _lista,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      itemCount: l.length,
      itemBuilder: (_, i) => l[l.length - 1 - i],
    );
  }

  Widget _mandos(CombateDeTapiz c) {
    final bool acabada = c.acabado && !_enMarcha;
    final bool descanso = !c.acabado && !_enMarcha && _consejoPendiente;
    final ConsejoDeEsquina sugerido = _sugerido(c);
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (descanso) ...[
          Tx(c.cerrados.isEmpty && c.periodo == 1 ? 'VESTUARIO · ¿CÓMO SALES?' : 'DESCANSO · ¿QUÉ HACES ESTE ASALTO?',
              style: AppTheme.label(size: 9.5, color: AppColors.gold)),
          const SizedBox(height: 6),
          Row(children: [
            for (final (i, (k, icono)) in const [
              (ConsejoDeEsquina.respira, Icons.air),
              (ConsejoDeEsquina.presion, Icons.local_fire_department),
              (ConsejoDeEsquina.cuidado, Icons.shield_outlined),
              (ConsejoDeEsquina.ajuste, Icons.psychology_outlined),
            ].indexed) ...[
              if (i > 0) const SizedBox(width: 6),
              BotonDeConsejo(k, key: Key('consejo_${k.name}'), icono: icono, sugerido: k == sugerido, onTap: () => setState(() => _darConsejo(k))),
            ],
          ]),
          const SizedBox(height: 8),
        ],
        // Hasta que no se ha visto el final, los mandos siguen: quitarlos lo destripa.
        if (!acabada) ...[
          Row(children: [
            for (final (i, p) in PlanDeTapiz.values.where((p) => p != PlanDeTapiz.guardar || _puedeGuardar(c)).indexed) ...[
              if (i > 0) const SizedBox(width: 6),
              BotonDeTactica(
                key: Key('plan_${p.name}'),
                icono: switch (p) { PlanDeTapiz.atacar => Icons.bolt, PlanDeTapiz.esperar => Icons.visibility, PlanDeTapiz.guardar => Icons.lock },
                etiqueta: switch (p) { PlanDeTapiz.atacar => 'ATACAR', PlanDeTapiz.esperar => 'ESPERAR', PlanDeTapiz.guardar => 'GUARDAR' },
                elegida: _plan == p,
                onTap: () => setState(() => _plan = p),
              ),
            ],
          ]),
          if (!descanso) ...[
            const SizedBox(height: 5),
            Tx(_suyo('plan.${_plan.name}', _plan.texto),
                key: const Key('queHaceLaTactica'), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 11, color: AppColors.muted)),
          ],
          const SizedBox(height: 8),
        ],
        Row(children: [
          Expanded(
            child: CtaButton(
              key: const Key('siguienteTramo'),
              label: _autoModo != 0 ? 'Pausa' : 'Avanzar',
              icon: _autoModo != 0 ? Icons.pause : Icons.play_arrow,
              sonido: Sfx.tick,
              onPressed: acabada ? null : _avanzar,
            ),
          ),
          if (!acabada) ...[const SizedBox(width: 8), BotonDeVelocidad(velocidad: _velocidad, onTap: _cambiarVelocidad)],
        ]),
      ]),
    );
  }

  Widget _telon(CombateDeTapiz c) {
    final bool tuya = identical(c.ganador, c.a);
    final String como = c.forma == FormaDeGanar.final_ ? c.tecnica : c.forma.nombre;
    return TelonDeFinal(
      texto: traducir(como).toUpperCase(),
      color: tuya ? AppColors.gold : AppColors.danger,
      ganador: c.ganador!.nombre.toUpperCase(),
      detalle: tuya ? 'Ganas tú: ${c.resumen}' : _c.suelta ? 'Gana ${c.b.nombre}: ${c.resumen}' : 'Pasa ${c.b.nombre}: ${c.resumen}',
      boton: CtaButton(
          key: const Key('seguirElTorneo'),
          label: tuya && _c.hechos.length + 1 < _c.rivales.length ? 'Continuar' : 'Ver el resultado',
          siguiente: true,
          onPressed: _seguir),
    );
  }

  Widget _combate(CombateDeTapiz c) {
    final _Foto f = _mk;
    final String estado = !c.haySuelo || f.acabado ? '' : !f.hayArriba ? 'De pie' : f.arribaTu ? 'En el suelo, encima' : 'En el suelo, debajo';
    return Stack(children: [
      SafeArea(
        child: LayoutBuilder(builder: (context, hueco) {
          final double alto = _altoDelDibujo(hueco.maxHeight);
          return Column(children: [
            RepaintBoundary(
              child: Column(children: [
                FranjaDeRetransmision(
                  alCerrar: _alCerrarPantalla,
                  titulo: f.acabado ? 'COMBATE TERMINADO' : f.oro ? c.nombreDelOro.toUpperCase() : c.r.periodos > 1 ? 'ASALTO ${f.periodo}' : _c.ronda(_c.hechos.length).toUpperCase(),
                  de: f.acabado || f.oro || c.r.periodos <= 1 ? null : 'de ${c.r.periodos}',
                  estado: estado,
                  estadoColor: !f.hayArriba ? AppColors.gold : f.arribaTu ? AppColors.success : AppColors.danger,
                ),
                _marcador(c, f),
                if (f.cerrados > 0 && !c.r.jueces) _tiraEsquina(c, f.cerrados),
              ]),
            ),
            if (_en2D) ...[
              Expanded(child: Stack(fit: StackFit.expand, children: [_dibujoDelCombate(c), if (_rotulo case final r?) _vistaRotulo(r, arriba: true)])),
              _pieDel2D(c),
            ] else ...[
              if (_soloTexto)
                _SoloTexto(key: _dibujo, total: c.relato.length, vistas: _vistas, velocidad: _velocidad, alVer: _alVer)
              else
                SizedBox(height: alto, width: double.infinity, child: _dibujoDelCombate(c)),
              Expanded(child: RepaintBoundary(child: _narracion(c))),
            ],
            RepaintBoundary(child: _mandos(c)),
          ]);
        }),
      ),
      FogonazoDeRetransmision(animacion: _fogonazo, color: () => _colorFogonazo),
      if (_rotulo case final r? when !_en2D) _vistaRotulo(r),
      if (c.acabado && !_enMarcha) _telon(c),
    ]);
  }

  Widget _vistaRotulo((IconData, String, String?, Color) r, {bool arriba = false}) =>
      RotuloDeRetransmision(icono: r.$1, titulo: r.$2, detalle: r.$3, color: r.$4, clave: _rotulos, arriba: arriba);

  Widget _dibujoDelCombate(CombateDeTapiz c) => Combate2D(
        key: _dibujo,
        deporte: _x.deporte,
        lances: List.of(c.relato),
        yo: c.a.nombre,
        rival: c.b.nombre,
        velocidad: _velocidad == 2 ? 2.2 : 1,
        alVer: _alVer,
        lleno: true,
        recinto: _donde,
        cansancio: [sinAireDe(c.a.gas), sinAireDe(c.b.gas)],
      );

  /// Debajo del dibujo, en 2D, lo último que se ha visto o dicho.
  Widget _pieDel2D(CombateDeTapiz c) {
    String texto = '';
    Color color = AppColors.silver;
    bool gordo = false;
    final int n = min(_vistas, c.relato.length);
    if (_charla.isNotEmpty && _charla.last.$1 >= n) {
      texto = _charla.last.$2;
    } else if (n > 0) {
      final Lance l = c.relato[n - 1];
      gordo = l.tipo == TipoDeLance.marca || l.tipo == TipoDeLance.final_ || l.tipo == TipoDeLance.falta;
      texto = l.nota.isEmpty ? traducir(l.texto) : '${traducir(l.texto)}  ${traducir(l.nota)}';
      if (gordo) color = l.lado > 0 ? AppTheme.skin.ink : (l.lado < 0 ? AppTheme.rival : AppColors.gold);
    }
    // Encima, lo anterior en pequeño: se sigue lo que ha pasado y lo que pasa.
    final bool conCharla = _charla.isNotEmpty && _charla.last.$1 >= n;
    final int i = conCharla ? n - 1 : n - 2;
    final String antes = i >= 0 && i < c.relato.length ? traducir(c.relato[i].texto) : '';
    return SizedBox(
      height: MediaQuery.sizeOf(context).height >= 780 ? 84 : 66,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(antes,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTheme.body(size: 11, color: AppColors.muted, height: 1.3)),
          const SizedBox(height: 3),
          Text(texto,
              key: const Key('pieDel2D'),
              maxLines: MediaQuery.sizeOf(context).height >= 780 ? 3 : 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTheme.body(size: 13.5, color: color, weight: gordo ? FontWeight.w700 : FontWeight.w500, height: 1.25)),
        ]),
      ),
    );
  }

  // ── CÓMO HA QUEDADO ───────────────────────────────────────────────────────

  /// Volver a ver las jugadas grandes del día.
  List<Widget> _momentos() => [
        for (final (i, c) in _c.hechos.indexed)
          for (final (n, l) in momentosDe(c).indexed)
            FilaLinea(
              key: Key('momento_${i}_$n'),
              titulo: l.tecnica,
              detalle: '${traducir(_c.ronda(i))}  ·  ${l.lado < 0 ? c.b.nombre : c.a.nombre}',
              icono: Icons.play_circle_outline,
              onTap: () => verElMomento(context, deporte: _x.deporte, lance: l, yo: c.a.nombre, rival: c.b.nombre, escena: _escena(context), recinto: _donde),
            ),
      ];

  Widget _final(CierreDeDeporte r) => _conBoton([
        _cabecera('${_x.nombre}  ·  $_categoria'),
        const SizedBox(height: 14),
        PospeleaDeTatami(
          combates: _c.hechos,
          rondas: [for (int i = 0; i < _c.hechos.length; i++) _c.ronda(i)],
          resumen: [
            if (r.bien)
              Icon(_c.suelta ? Icons.emoji_events : Icons.workspace_premium,
                  size: 70, color: switch (_c.suelta ? 1 : _c.puesto) { 1 => AppColors.gold, 2 => AppColors.silver, _ => const Color(0xFFC98B5A) }),
            Tx(r.titulo, key: const Key('comoQueda'), textAlign: TextAlign.center, style: AppTheme.display(size: 34, color: r.bien ? AppColors.gold : AppColors.text)),
            const SizedBox(height: 6),
            if (widget.jugado != null)
              Tx(_c.suelta ? 'Cerraste la app a mitad del combate: se decidió sin ti.' : 'Cerraste la app con el torneo en marcha: se decidió sin ti.', textAlign: TextAlign.center, style: AppTheme.body(size: 12.5, color: AppColors.warning)),
            OctaCard(child: Tx(r.texto, style: AppTheme.body(size: 14, height: 1.4))),
            const SizedBox(height: 10),
            if (_extras case final NocheDeDeporte x) ...x.extras(),
            ..._momentos(),
            _cuadro(),
          ],
        ),
      ], CtaButton(key: const Key('salirDelTorneo'), label: 'Continuar', siguiente: true, onPressed: () => Navigator.of(context).pop()));
}

/// Sin dibujo, las líneas van saliendo solas, una detrás de otra.
class _SoloTexto extends StatefulWidget {
  const _SoloTexto({super.key, required this.total, required this.vistas, required this.velocidad, required this.alVer});

  final int total, vistas, velocidad;
  final ValueChanged<int> alVer;

  @override
  State<_SoloTexto> createState() => _SoloTextoState();
}

class _SoloTextoState extends State<_SoloTexto> implements SaltaElTramo {
  Timer? _toca;

  @override
  void initState() {
    super.initState();
    _seguir();
  }

  @override
  void didUpdateWidget(_SoloTexto antes) {
    super.didUpdateWidget(antes);
    _seguir();
  }

  void _seguir() {
    if (_toca != null || widget.vistas >= widget.total) return;
    _toca = Timer(Duration(milliseconds: 900 ~/ widget.velocidad), () {
      _toca = null;
      if (mounted) widget.alVer(widget.vistas + 1);
    });
  }

  @override
  void saltar() {
    _toca?.cancel();
    _toca = null;
    if (widget.vistas < widget.total) widget.alVer(widget.total);
  }

  @override
  void dispose() {
    _toca?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
