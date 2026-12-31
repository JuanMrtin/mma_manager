// Las escenas de los momentos grandes (lib/cinematicas.dart): salir a la jaula
// y el cara a cara, ganar o defender un cinturón, el segundo peso, el oro, el
// debut, firmar, retirarte, volver, abrir tu gimnasio, tu pupilo, tu hijo, el
// más rico, casarte y ser padre.
//
// Para que vayan fluidas: el fondo se prepara una sola vez (foto, desenfoque y
// sombra ya puestos), cada luchador y cada cinturón se dibujan una vez como
// imagen (luego solo se mueven), los rayos y los focos son una malla que solo
// se gira, el confeti, las chispas y los fuegos van en una única malla y los
// rótulos se escalan sin reconstruirse. Un solo reloj. Se saltan tocando, y con
// las animaciones quitadas no salen.
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../app_prefs.dart';
import '../aspecto.dart';
import '../cinematicas.dart';
import '../imagen.dart' show EfectoDeSalida;
import '../sfx_service.dart';
import '../theme/app_theme.dart';
import '../theme/marca.dart';
import '../vitrina.dart' show Ambito, TipoDePieza;
import 'cinturon_ui.dart' show dibujarPiezaDeCine;
import 'figura_de_cine.dart';
import 'imagenes_apps.dart';
import 'kit.dart';
import 'portada_ui.dart';
import 'resumen_animado.dart';
import 'salida_ui.dart';
import 'tx.dart';

/// Si ahora mismo se pueden ver: con las cinemáticas o las animaciones
/// quitadas, o con «reducir movimiento» en el móvil, no.
bool hayCinematicas(BuildContext context) =>
    AppPrefs.cinematicas &&
    AppPrefs.animaciones &&
    !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);

/// Una escena a pantalla completa; termina al tocar «Continuar» (la salida a la
/// jaula, sola).
Future<void> verCine(BuildContext context, Cine cine) async {
  if (!hayCinematicas(context)) return;
  await Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(
      builder: (_) => cine.portada != null ? PortadaScreen(cine.portada!) : CinematicaScreen(cine)));
}

/// Las que estén esperando, una detrás de otra. Si no se pueden ver, se tiran:
/// no tiene gracia que salgan semanas después.
Future<void> verCinesPendientes(BuildContext context, List<Cine> cola) async {
  while (cola.isNotEmpty) {
    if (!context.mounted) return;
    if (!hayCinematicas(context)) {
      cola.clear();
      return;
    }
    await verCine(context, cola.removeAt(0));
  }
}

const Map<TipoDeCine, double> _kDura = {
  TipoDeCine.salida: 6.8,
  TipoDeCine.campeon: 6.0,
  TipoDeCine.interino: 6.0,
  TipoDeCine.doble: 6.4,
  TipoDeCine.retenido: 4.8,
  TipoDeCine.oro: 5.4,
  TipoDeCine.debut: 4.4,
  TipoDeCine.fichaje: 4.4,
  TipoDeCine.retirada: 5.6,
  TipoDeCine.regreso: 5.2,
  TipoDeCine.gimnasio: 4.8,
  TipoDeCine.pupilo: 5.4,
  TipoDeCine.heredero: 5.0,
  TipoDeCine.rico: 5.0,
  TipoDeCine.boda: 4.6,
  TipoDeCine.hijo: 4.6,
  TipoDeCine.portada: 1.1,
  TipoDeCine.salon: 5.4,
};

/// El segundo en que cae el golpe (título, sonido y sacudida).
const Map<TipoDeCine, double> _kGolpe = {
  TipoDeCine.salida: 2.5,
  TipoDeCine.campeon: 2.0,
  TipoDeCine.interino: 2.0,
  TipoDeCine.doble: 2.4,
  TipoDeCine.retenido: 1.0,
  TipoDeCine.oro: 1.6,
  TipoDeCine.debut: 2.3,
  TipoDeCine.fichaje: 2.3,
  TipoDeCine.retirada: 1.4,
  TipoDeCine.regreso: 2.4,
  TipoDeCine.gimnasio: 2.1,
  TipoDeCine.pupilo: 1.8,
  TipoDeCine.heredero: 2.0,
  TipoDeCine.rico: 1.3,
  TipoDeCine.boda: 1.6,
  TipoDeCine.hijo: 1.4,
  TipoDeCine.portada: 1.1,
  TipoDeCine.salon: 1.7,
};

/// En la salida a la jaula, cuándo entra el cara a cara.
const double _kCaraACara = 4.1;

/// Lo que sigue moviéndose la escena mientras no se toca «Continuar».
const double _kCola = 7;

String _antetitulo(Cine c) => switch (c.tipo) {
      TipoDeCine.salida => c.porTitulo ? 'PELEA POR EL TÍTULO' : 'ESTA NOCHE',
      TipoDeCine.campeon => 'NUEVO CAMPEÓN',
      TipoDeCine.doble => 'DOBLE CAMPEÓN',
      TipoDeCine.retenido => 'Y SIGUE SIENDO CAMPEÓN',
      TipoDeCine.interino => 'CAMPEÓN INTERINO',
      TipoDeCine.oro => 'MEDALLA DE ORO',
      TipoDeCine.debut => 'DEBUT PROFESIONAL',
      TipoDeCine.fichaje => 'NUEVO CONTRATO',
      TipoDeCine.retirada => 'HASTA SIEMPRE',
      TipoDeCine.regreso => 'EL REGRESO',
      TipoDeCine.gimnasio => 'ABRE SUS PUERTAS',
      TipoDeCine.pupilo => 'TU PUPILO, CAMPEÓN',
      TipoDeCine.heredero => 'SIGUE TUS PASOS',
      TipoDeCine.rico => 'EL MÁS RICO DEL MMA',
      TipoDeCine.boda => 'SÍ, QUIERO',
      TipoDeCine.hijo => 'ERES PADRE',
      TipoDeCine.portada => 'EN PORTADA',
      TipoDeCine.salon => 'SALÓN DE LA FAMA',
    };

bool _esSuave(TipoDeCine t) =>
    t == TipoDeCine.retirada || t == TipoDeCine.boda || t == TipoDeCine.hijo || t == TipoDeCine.heredero;

/// Entra de golpe en [desde]: antes no se ve (escala cero, no se pinta), luego
/// cae desde [grande] hasta su tamaño. Sin reconstruir nada.
class _Golpe extends Animatable<double> {
  _Golpe(this.desde, this.hasta, this.grande);
  final double desde, hasta, grande;

  @override
  double transform(double t) {
    if (t < desde) return 0;
    final double k = ((t - desde) / max(0.0001, hasta - desde)).clamp(0.0, 1.0);
    return grande + (1 - grande) * Curves.easeOutBack.transform(k);
  }
}

/// Se apaga entre [desde] y [hasta].
class _Apaga extends Animatable<double> {
  _Apaga(this.desde, this.hasta);
  final double desde, hasta;

  @override
  double transform(double t) => 1 - ((t - desde) / max(0.0001, hasta - desde)).clamp(0.0, 1.0);
}

class CinematicaScreen extends StatefulWidget {
  const CinematicaScreen(this.cine, {super.key});
  final Cine cine;

  @override
  State<CinematicaScreen> createState() => _CinematicaScreenState();
}

class _CinematicaScreenState extends State<CinematicaScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _reloj =
      AnimationController(vsync: this, duration: Duration(milliseconds: (_total * 1000).round()));

  Cine get c => widget.cine;
  bool get _hayCaraACara => c.tipo == TipoDeCine.salida && c.rival.isNotEmpty;
  double get _dura => c.tipo == TipoDeCine.salida && c.rival.isEmpty ? 4.8 : _kDura[c.tipo]!;
  double get _total => c.tipo == TipoDeCine.salida ? _dura : _dura + _kCola;
  double get _golpe => _kGolpe[c.tipo]!;
  double get _t => _reloj.value * _total;

  ui.Image? _fondo;
  ui.Image? _nube;
  LuchadorDeCine? _quieto, _otro, _rival;
  final List<LuchadorDeCine> _pasos = [];

  /// Los de la salida: tú con los brazos en alto y quien te acompaña (con tu
  /// bandera, si la sacas), andando y parado.
  LuchadorDeCine? _arriba, _rinconQuieto;
  final List<LuchadorDeCine> _rincon = [];
  ui.Image? _pieza, _pieza2;
  ui.Vertices? _rayos, _haz;
  Size? _mallaPara;
  final List<TextPainter> _letras = [];
  bool _listo = false, _preparando = false;
  bool _sonoGolpe = false, _sonoInicio = false, _sonoCara = false, _saliendo = false;

  @override
  void initState() {
    super.initState();
    _reloj.addListener(_suena);
    _reloj.addStatusListener((s) {
      if (s == AnimationStatus.completed && c.tipo == TipoDeCine.salida) {
        Future<void>.delayed(const Duration(milliseconds: 250), _salir);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_preparando) {
      _preparando = true;
      _preparar();
    }
  }

  Future<ui.Image?> _foto(Escena escena, Object clave, int ancho) async {
    try {
      final data = await rootBundle.load(rutaDeEscena(escena, clave));
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List(), targetWidth: ancho);
      final ui.Image im = (await codec.getNextFrame()).image;
      codec.dispose();
      return im;
    } catch (_) {
      // Sin foto, el fondo pintado basta.
      return null;
    }
  }

  /// Una mancha de luz redonda, para el humo y los destellos.
  static ui.Image _mancha() {
    final ui.PictureRecorder rec = ui.PictureRecorder();
    final Canvas cv = Canvas(rec);
    cv.drawCircle(
        const Offset(48, 48),
        48,
        Paint()
          ..shader = ui.Gradient.radial(const Offset(48, 48), 48,
              const [Color(0xFFFFFFFF), Color(0x80FFFFFF), Color(0x00FFFFFF)], const [0, 0.5, 1]));
    final ui.Picture p = rec.endRecording();
    final ui.Image im = p.toImageSync(96, 96);
    p.dispose();
    return im;
  }

  Future<void> _preparar() async {
    final Size pantalla = MediaQuery.sizeOf(context);
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    final double alto = min(pantalla.height * 0.46 * dpr, 620.0);
    final Color esquina = AppTheme.skin.primary;
    final Color delRival = AppTheme.rival;

    final (Escena, Object)? escena = switch (c.tipo) {
      TipoDeCine.salida || TipoDeCine.boda || TipoDeCine.hijo || TipoDeCine.gimnasio || TipoDeCine.rico || TipoDeCine.salon => null,
      TipoDeCine.debut || TipoDeCine.fichaje => (Escena.firma, c.nombre),
      TipoDeCine.retirada => (Escena.historia, c.nombre),
      TipoDeCine.heredero => (Escena.entreno, c.nombre),
      _ => (Escena.pabellon, c.deporte ?? c.detalle),
    };
    final ui.Image? foto = escena == null ? null : await _foto(escena.$1, escena.$2, 360);
    if (!mounted) {
      foto?.dispose();
      return;
    }
    // La salida tiene su propio decorado, pintado a mano y nítido.
    _fondo = c.tipo == TipoDeCine.salida
        ? Decorado.hornear(pantalla, min(dpr, 2.2), esquina)
        : _Fondo.hornear(c.tipo, foto, pantalla, min(pantalla.width * dpr, 420.0));
    foto?.dispose();
    _nube = _mancha();

    // Quien no pelea va de calle: firmando, abriendo su gimnasio, de traje el
    // más rico, y el entrenador o el padre al lado del suyo.
    final (Color?, Color?) deCalle = switch (c.tipo) {
      TipoDeCine.debut || TipoDeCine.fichaje => (const Color(0xFFE6E1D8), const Color(0xFF262B3A)),
      TipoDeCine.gimnasio => (Color.lerp(esquina, const Color(0xFF15110F), 0.35), const Color(0xFF23222A)),
      TipoDeCine.rico => (const Color(0xFF1B1A24), const Color(0xFF17161F)),
      _ => (null, null),
    };
    final bool conOtro = c.tipo == TipoDeCine.pupilo || c.tipo == TipoDeCine.heredero;
    await cargarTexturasDeEscena(
        vestidos: c.tipo == TipoDeCine.salida || c.deporte != null || deCalle.$1 != null || conOtro);
    if (!mounted) return;
    LuchadorDeCine dibuja(String nombre, Color color, PoseDeCine p,
            {double fase = 0, double? mide, bool azul = false, Color? camiseta, Color? pantalon, bool capucha = false}) =>
        luchadorDeEscena(nombre, color, p,
            alto: mide ?? alto,
            fase: fase,
            deporte: c.deporte,
            azul: azul,
            camiseta: camiseta ?? deCalle.$1,
            pantalon: pantalon ?? deCalle.$2,
            capucha: capucha);
    // De uno en uno, para que la pantalla no se quede pillada.
    switch (c.tipo) {
      case TipoDeCine.salida || TipoDeCine.retirada || TipoDeCine.regreso:
        for (int i = 0; i < 10; i++) {
          _pasos.add(dibuja(c.nombre, esquina, PoseDeCine.andar, fase: i / 10, capucha: c.capucha && c.tipo == TipoDeCine.salida));
          await Future<void>.delayed(Duration.zero);
          if (!mounted) return;
        }
        if (c.tipo != TipoDeCine.retirada) {
          _quieto = dibuja(c.nombre, esquina, PoseDeCine.guardia, mide: min(pantalla.height * 0.52 * dpr, 760.0));
        }
        if (c.tipo == TipoDeCine.salida) {
          _arriba = dibuja(c.nombre, esquina, PoseDeCine.victoria);
          // Alguien de tu equipo, un paso por detrás.
          final bool bandera = c.bandera.isNotEmpty;
          LuchadorDeCine delEquipo(PoseDeCine p, [double fase = 0]) => dibuja('${c.nombre} · rincón', esquina, p,
              fase: fase,
              mide: alto * 0.82,
              camiseta: Color.lerp(esquina, const Color(0xFF15110F), 0.22),
              pantalon: const Color(0xFF1C1B22));
          for (int i = 0; i < 8; i++) {
            _rincon.add(delEquipo(bandera ? PoseDeCine.portador : PoseDeCine.andar, i / 8));
            await Future<void>.delayed(Duration.zero);
            if (!mounted) return;
          }
          _rinconQuieto = delEquipo(bandera ? PoseDeCine.plantado : PoseDeCine.espera);
        }
        if (_hayCaraACara) {
          await Future<void>.delayed(Duration.zero);
          if (!mounted) return;
          _rival =
              dibuja(c.rival, delRival, PoseDeCine.guardia, mide: min(pantalla.height * 0.52 * dpr, 760.0), azul: true);
        }
      case TipoDeCine.campeon || TipoDeCine.interino || TipoDeCine.doble || TipoDeCine.retenido:
        _otro = dibuja(c.nombre, esquina, PoseDeCine.victoria);
      case TipoDeCine.oro:
        _quieto = dibuja(c.nombre, esquina, PoseDeCine.espera);
        _otro = dibuja(c.nombre, esquina, PoseDeCine.victoria);
      case TipoDeCine.debut || TipoDeCine.fichaje || TipoDeCine.gimnasio || TipoDeCine.rico:
        _quieto = dibuja(c.nombre, esquina, PoseDeCine.espera);
      case TipoDeCine.salon:
        // La estatua, con los guantes en alto como se le recuerda.
        _quieto = dibuja(c.nombre, esquina, PoseDeCine.guardia);
      case TipoDeCine.pupilo:
        _otro = dibuja(c.nombre, esquina, PoseDeCine.victoria);
        _quieto = dibuja(c.junto, delRival, PoseDeCine.espera,
            camiseta: const Color(0xFF2A3350), pantalon: const Color(0xFF1D2233));
      case TipoDeCine.heredero:
        _otro = dibuja(c.nombre, esquina, PoseDeCine.guardia);
        _quieto = dibuja(c.junto, delRival, PoseDeCine.espera,
            camiseta: const Color(0xFF3A3F4A), pantalon: const Color(0xFF23222A));
      case TipoDeCine.boda || TipoDeCine.hijo || TipoDeCine.portada:
        break;
    }
    switch (c.tipo) {
      case TipoDeCine.campeon || TipoDeCine.retenido || TipoDeCine.interino || TipoDeCine.doble || TipoDeCine.pupilo:
        _pieza = dibujarPiezaDeCine(
          tipo: TipoDePieza.cinturon,
          ambito: c.tipo == TipoDeCine.interino ? Ambito.interino : Ambito.mundial,
          // A lo ancho, que en el primer plano llena la pantalla.
          ancho: min(pantalla.width * 0.92 * dpr, 900.0),
          org: c.org,
          siglas: c.siglas,
          peso: c.peso,
        );
        if (c.antes != null) {
          await Future<void>.delayed(Duration.zero);
          if (!mounted) return;
          _pieza2 = dibujarPiezaDeCine(
            tipo: TipoDePieza.cinturon,
            ambito: Ambito.mundial,
            ancho: min(pantalla.width * 0.6 * dpr, 600.0),
            org: c.antes!.org,
            siglas: c.antes!.siglas,
            peso: c.antes!.peso,
          );
        }
      case TipoDeCine.oro:
        _pieza = dibujarPiezaDeCine(tipo: TipoDePieza.medalla, ambito: Ambito.mundial, ancho: alto * 0.3);
      default:
        break;
    }
    if (!mounted) return;
    setState(() => _listo = true);
    _reloj.forward();
  }

  void _suena() {
    if (!_sonoInicio && _reloj.value > 0) {
      _sonoInicio = true;
      if (c.tipo == TipoDeCine.salida ||
          c.tipo == TipoDeCine.regreso ||
          c.tipo == TipoDeCine.salon ||
          esCineDeTitulo(c.tipo) ||
          c.tipo == TipoDeCine.pupilo) {
        sfx(Sfx.crowd);
      }
    }
    if (!_sonoGolpe && _t >= _golpe) {
      _sonoGolpe = true;
      sfx(switch (c.tipo) {
        TipoDeCine.salida => Sfx.bell,
        TipoDeCine.boda || TipoDeCine.hijo || TipoDeCine.retirada || TipoDeCine.heredero || TipoDeCine.salon => Sfx.success,
        _ => Sfx.impact,
      });
      if (_esSuave(c.tipo)) {
        Haptics.seleccion();
      } else {
        Haptics.confirma();
      }
    }
    if (_hayCaraACara && !_sonoCara && _t >= _kCaraACara + 0.45) {
      _sonoCara = true;
      sfx(Sfx.impact);
      Haptics.confirma();
    }
  }

  void _salir() {
    if (_saliendo || !mounted) return;
    _saliendo = true;
    Navigator.of(context, rootNavigator: true).pop();
  }

  void _toca() {
    // La salida a la jaula se salta entera; las demás van primero al final.
    if (c.tipo == TipoDeCine.salida || !_listo || _t >= _dura - 0.15) {
      _salir();
    } else {
      _reloj.value = (_dura - 0.1) / _total;
      _reloj.forward();
    }
  }

  @override
  void dispose() {
    _reloj.dispose();
    _fondo?.dispose();
    _nube?.dispose();
    _quieto?.dispose();
    _otro?.dispose();
    _rival?.dispose();
    for (final p in _pasos) {
      p.dispose();
    }
    _arriba?.dispose();
    _rinconQuieto?.dispose();
    for (final p in _rincon) {
      p.dispose();
    }
    _pieza?.dispose();
    _pieza2?.dispose();
    _rayos?.dispose();
    _haz?.dispose();
    for (final t in _letras) {
      t.dispose();
    }
    super.dispose();
  }

  /// Un rótulo que entra de golpe en el segundo [desde].
  Widget _golpeado(double desde, Widget child, {double grande = 2.2}) => ScaleTransition(
        scale: _reloj.drive(_Golpe(desde / _total, (desde + 0.34) / _total, grande)),
        child: RepaintBoundary(child: child),
      );

  Widget _sombraDeLetra(Widget child) => DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(colors: [Color(0xB3120508), Color(0x00120508)], radius: 0.75),
        ),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), child: child),
      );

  /// El nombre y el récord de una esquina del cara a cara.
  Widget _esquinaDelCara(double desde, String nombre, String apodo, String record, Color color) => _golpeado(
        desde,
        _sombraDeLetra(Column(mainAxisSize: MainAxisSize.min, children: [
          TituloMarca(nombre, size: 24, literal: true, maxLines: 2),
          if (apodo.isNotEmpty)
            Tx('«$apodo»', textAlign: TextAlign.center, maxLines: 1, style: AppTheme.label(size: 12, color: Colors.white70)),
          if (record.isNotEmpty) Tx(record, textAlign: TextAlign.center, style: AppTheme.stat(size: 18, color: color)),
        ])),
        grande: 1.6,
      );

  List<Widget> _rotulos(Size s) {
    final double base = _golpe;
    final bool salida = c.tipo == TipoDeCine.salida;
    final bool cara = _hayCaraACara;
    // Los rótulos de abajo de la salida se apagan cuando entra el cara a cara.
    Widget abajo = Column(mainAxisSize: MainAxisSize.min, children: [
      _golpeado(base + 0.35, _sombraDeLetra(TituloMarca(c.nombre, size: 38, literal: true, maxLines: 2)), grande: 1.7),
      // El nombre del gimnasio ya va en su rótulo.
      if (c.detalle.isNotEmpty && c.tipo != TipoDeCine.gimnasio)
        _golpeado(
            base + 0.65,
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Tx(c.detalle, textAlign: TextAlign.center, style: AppTheme.body(size: 16, color: Colors.white)),
            ),
            grande: 1.3),
      if (c.rival.isNotEmpty && !salida)
        _golpeado(
            base + 0.75,
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Tx('contra ${c.rival}', textAlign: TextAlign.center, style: AppTheme.display(size: 22)),
            ),
            grande: 1.5),
      if (c.record.isNotEmpty)
        _golpeado(base + 0.9, Tx(c.record, textAlign: TextAlign.center, style: AppTheme.stat(size: 18, color: Marca.oro)),
            grande: 1.3),
      if (c.tipo == TipoDeCine.pupilo || c.tipo == TipoDeCine.heredero)
        _golpeado(
            base + 0.9,
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Tx('Con ${c.junto}', textAlign: TextAlign.center, style: AppTheme.label(color: Colors.white)),
            ),
            grande: 1.3),
      if (!salida) ...[
        const SizedBox(height: 14),
        _golpeado(min(_dura - 0.9, base + 1.4),
            CtaButton(key: const Key('seguirCine'), label: 'Continuar', siguiente: true, onPressed: _salir),
            grande: 1.15),
      ],
    ]);
    if (cara) {
      abajo = FadeTransition(opacity: _reloj.drive(_Apaga((_kCaraACara - 0.25) / _total, _kCaraACara / _total)), child: abajo);
    }
    return [
      Positioned(
        left: 16,
        right: 16,
        top: s.height * 0.065,
        child: Column(children: [
          _golpeado(base, _sombraDeLetra(TituloMarca(_antetitulo(c), size: 30, color: Marca.oro, maxLines: 2)),
              // Cuanto más largo, menos grande entra: que no se corte.
              grande: (22 / _antetitulo(c).length).clamp(1.15, 2.2)),
          if (salida && c.apodo.isNotEmpty && !cara)
            _golpeado(base + 0.3, Tx('«${c.apodo}»', textAlign: TextAlign.center, style: AppTheme.label(color: Colors.white70))),
        ]),
      ),
      Positioned(left: 16, right: 16, bottom: s.height * 0.035, child: abajo),
      if (cara) ...[
        Positioned(
          left: 0,
          right: 0,
          top: s.height * 0.43,
          child: Center(
              child: _golpeado(_kCaraACara + 0.45, const TituloMarca('VS', size: 86, color: Marca.oro, literal: true), grande: 4)),
        ),
        Positioned(
          left: 6,
          width: s.width * 0.48,
          bottom: s.height * 0.045,
          child: _esquinaDelCara(_kCaraACara + 0.55, c.nombre, c.apodo, c.record, AppTheme.skin.ink),
        ),
        Positioned(
          right: 6,
          width: s.width * 0.48,
          bottom: s.height * 0.045,
          child: _esquinaDelCara(_kCaraACara + 0.75, c.rival, c.apodoRival, c.recordRival, AppTheme.rival),
        ),
        if (c.detalle.isNotEmpty)
          Positioned(
            left: 16,
            right: 16,
            top: s.height * 0.155,
            child: _golpeado(
                _kCaraACara + 0.95,
                Center(
                  child: DecoratedBox(
                    decoration: const BoxDecoration(color: Color(0xD9120508)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      child: Tx(c.detalle,
                          textAlign: TextAlign.center, maxLines: 2, style: AppTheme.body(size: 15, color: Colors.white)),
                    ),
                  ),
                ),
                grande: 1.3),
          ),
      ],
      if (c.tipo == TipoDeCine.debut || c.tipo == TipoDeCine.fichaje)
        Positioned(
          right: s.width * 0.06,
          top: s.height * 0.5,
          child: _golpeado(
            base,
            Transform.rotate(
              angle: -0.22,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(border: Border.all(color: Marca.brasa, width: 3)),
                child: Tx('FIRMADO', style: AppTheme.display(size: 28, color: Marca.brasa)),
              ),
            ),
            grande: 3,
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final Size s = MediaQuery.sizeOf(context);
    return Scaffold(
      backgroundColor: Marca.tinta,
      body: Semantics(
        label: '${_antetitulo(c)}. ${c.nombre}',
        child: GestureDetector(
          key: const Key('cinematica'),
          behavior: HitTestBehavior.opaque,
          onTap: _toca,
          child: !_listo
              ? const SizedBox.expand()
              : Stack(fit: StackFit.expand, children: [
                  RepaintBoundary(child: CustomPaint(painter: _Pintor(this))),
                  ..._rotulos(s),
                ]),
        ),
      ),
    );
  }
}

/// El fondo de cada escena, pintado una sola vez: la foto (o el decorado) con su
/// sombra ya puesta. En cada fotograma es un solo recorte.
class _Fondo {
  static double _azar(int i, int k) => _Pintor._azar(i, k);

  static ui.Image hornear(TipoDeCine tipo, ui.Image? foto, Size pantalla, double ancho) {
    final int w = max(2, ancho.round());
    final int h = max(2, (ancho * pantalla.height / max(1.0, pantalla.width)).round());
    final Size s = Size(w.toDouble(), h.toDouble());
    final ui.PictureRecorder rec = ui.PictureRecorder();
    final Canvas c = Canvas(rec, Offset.zero & s);
    switch (tipo) {
      case TipoDeCine.boda || TipoDeCine.hijo:
        _calido(c, s);
        if (tipo == TipoDeCine.boda) _arco(c, s);
      case TipoDeCine.gimnasio:
        _calle(c, s);
      case TipoDeCine.rico || TipoDeCine.salon:
        _camara(c, s);
      default:
        c.drawRect(Offset.zero & s, Paint()..color = Marca.tinta);
        if (foto != null) {
          final double iw = foto.width.toDouble(), ih = foto.height.toDouble();
          final double k = max(s.width / iw, s.height / ih);
          final double sw = s.width / k, sh = s.height / k;
          final Paint p = Paint()..filterQuality = FilterQuality.medium;
          if (tipo != TipoDeCine.salida) {
            p.imageFilter = ui.ImageFilter.blur(sigmaX: s.width / 90, sigmaY: s.width / 90, tileMode: TileMode.clamp);
          }
          // Lo que ya pasó, en sepia.
          if (tipo == TipoDeCine.retirada) {
            p.colorFilter = const ColorFilter.matrix(<double>[
              0.36, 0.55, 0.12, 0, 0, //
              0.30, 0.50, 0.10, 0, 0, //
              0.22, 0.38, 0.09, 0, 0, //
              0, 0, 0, 1, 0,
            ]);
          }
          c.drawImageRect(foto, Rect.fromLTWH((iw - sw) / 2, (ih - sh) / 2, sw, sh), Offset.zero & s, p);
        }
        c.drawRect(
            Offset.zero & s,
            Paint()
              ..shader = ui.Gradient.linear(
                  Offset.zero,
                  Offset(0, s.height),
                  const [Color(0xE6120508), Color(0x73120508), Color(0x99120508), Color(0xF5120508)],
                  const [0, 0.34, 0.66, 1]));
    }
    final ui.Picture p = rec.endRecording();
    final ui.Image im = p.toImageSync(w, h);
    p.dispose();
    return im;
  }

  static void _calido(Canvas c, Size s) {
    c.drawRect(
        Offset.zero & s,
        Paint()
          ..shader = ui.Gradient.radial(Offset(s.width * 0.5, s.height * 0.42), s.height * 0.55,
              const [Color(0xFFB0573E), Color(0xFF5A1F2C), Color(0xFF1B080C)], const [0, 0.45, 1]));
    // Luces desenfocadas.
    for (int i = 0; i < 34; i++) {
      final double r = s.width * (0.02 + 0.06 * _azar(i, 21));
      final Offset o = Offset(s.width * _azar(i, 22), s.height * _azar(i, 23));
      c.drawCircle(
          o,
          r,
          Paint()
            ..shader = ui.Gradient.radial(o, r, const [Color(0x40FFD9A0), Color(0x00FFD9A0)]));
    }
  }

  /// El arco de flores de la boda.
  static void _arco(Canvas c, Size s) {
    final double cx = s.width * 0.5, cy = s.height * 0.46, r = s.width * 0.43;
    final double piso = s.height * 0.76;
    final Paint palo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s.width * 0.02
      ..color = const Color(0xFF4A2A1E);
    final Path marco = Path()
      ..moveTo(cx - r, piso)
      ..lineTo(cx - r, cy)
      ..arcTo(Rect.fromCircle(center: Offset(cx, cy), radius: r), pi, pi, false)
      ..lineTo(cx + r, piso);
    c.drawPath(marco, palo);
    final double largoLado = piso - cy;
    final double largoArco = pi * r;
    final double total = 2 * largoLado + largoArco;
    const List<Color> petalos = [Color(0xFFFFFFFF), Color(0xFFF7C9D4), Color(0xFFE88BA0), Color(0xFFFFE9C8)];
    for (int i = 0; i < 130; i++) {
      final double d = total * i / 130;
      Offset o;
      if (d < largoLado) {
        o = Offset(cx - r, piso - d);
      } else if (d < largoLado + largoArco) {
        final double a = pi + (d - largoLado) / r;
        o = Offset(cx + cos(a) * r, cy + sin(a) * r);
      } else {
        o = Offset(cx + r, cy + (d - largoLado - largoArco));
      }
      o += Offset((_azar(i, 31) - 0.5) * s.width * 0.045, (_azar(i, 32) - 0.5) * s.width * 0.045);
      final double tam = s.width * (0.008 + 0.014 * _azar(i, 33));
      if (i % 3 == 0) {
        c.drawOval(Rect.fromCenter(center: o, width: tam * 2.6, height: tam * 1.2), Paint()..color = const Color(0xFF3F6B45));
      } else {
        final Paint flor = Paint()..color = petalos[i % petalos.length];
        for (int k = 0; k < 5; k++) {
          final double a = k * 2 * pi / 5 + i;
          c.drawCircle(o + Offset(cos(a), sin(a)) * tam * 0.7, tam * 0.62, flor);
        }
        c.drawCircle(o, tam * 0.4, Paint()..color = Marca.oro);
      }
    }
  }

  /// La calle de noche con el local de tu gimnasio (lo que no se mueve).
  static void _calle(Canvas c, Size s) {
    final double w = s.width, h = s.height;
    final double piso = h * 0.76, alto = h * 0.40;
    c.drawRect(
        Offset.zero & s,
        Paint()
          ..shader = ui.Gradient.linear(Offset.zero, Offset(0, piso),
              const [Color(0xFF0A0B1F), Color(0xFF2A1A36), Color(0xFF6A2E2E)], const [0, 0.6, 1]));
    for (int i = 0; i < 70; i++) {
      c.drawCircle(Offset(w * _azar(i, 41), h * 0.4 * _azar(i, 42)), w * 0.0018 + w * 0.002 * _azar(i, 43),
          Paint()..color = Colors.white.withValues(alpha: 0.3 + 0.5 * _azar(i, 44)));
    }
    // La ciudad al fondo.
    for (int i = 0; i < 9; i++) {
      final double bw = w / 8, x = bw * i - bw * 0.4;
      final double bh = h * (0.10 + 0.20 * _azar(i, 45));
      c.drawRect(Rect.fromLTWH(x, piso - alto * 0.5 - bh, bw * 0.94, bh + alto * 0.5), Paint()..color = const Color(0xFF1A1124));
      for (int k = 0; k < 8; k++) {
        if (_azar(i * 9 + k, 46) > 0.55) {
          c.drawRect(Rect.fromLTWH(x + bw * (0.18 + 0.4 * (k % 2)), piso - alto * 0.5 - bh + h * 0.022 * (k ~/ 2 + 1), bw * 0.18, h * 0.01),
              Paint()..color = const Color(0x99FFD27A));
        }
      }
    }
    final Rect fachada = Rect.fromLTRB(w * 0.07, piso - alto * 1.25, w * 0.93, piso);
    c.drawRect(fachada.shift(const Offset(10, 6)), Paint()..color = const Color(0x80000000));
    c.drawRect(fachada, Paint()..color = const Color(0xFF5A2420));
    // Los ladrillos.
    final Paint junta = Paint()..color = const Color(0x59120508);
    final double lh = alto * 0.045, lw = w * 0.09;
    int fila = 0;
    for (double y = fachada.top; y < fachada.bottom; y += lh, fila++) {
      c.drawRect(Rect.fromLTWH(fachada.left, y, fachada.width, max(1.0, lh * 0.12)), junta);
      for (double x = fachada.left + (fila.isOdd ? lw / 2 : 0); x < fachada.right; x += lw) {
        c.drawRect(Rect.fromLTWH(x, y, max(1.0, lw * 0.05), lh), junta);
      }
    }
    c.drawRect(Rect.fromLTWH(fachada.left - w * 0.02, fachada.top - alto * 0.05, fachada.width + w * 0.04, alto * 0.06),
        Paint()..color = const Color(0xFF2A1416));
    c.drawRect(Rect.fromLTWH(fachada.left, fachada.top, fachada.width, max(2.0, w * 0.008)), Paint()..color = Marca.oro);
    // La acera.
    c.drawRect(Rect.fromLTRB(0, piso, w, h), Paint()..color = const Color(0xFF1C1618));
    final Paint baldosa = Paint()..color = const Color(0x33FFFFFF);
    for (int i = 0; i < 5; i++) {
      c.drawRect(Rect.fromLTWH(0, piso + (h - piso) * i * i / 25, w, 1.2), baldosa);
    }
    c.drawRect(Rect.fromLTWH(0, h * 0.82, w, h * 0.18),
        Paint()..shader = ui.Gradient.linear(Offset(0, h * 0.82), Offset(0, h), const [Color(0x00120508), Color(0xF2120508)]));
    c.drawRect(Rect.fromLTWH(0, 0, w, h * 0.18),
        Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, h * 0.18), const [Color(0xCC120508), Color(0x00120508)]));
  }

  /// La cámara acorazada del más rico.
  static void _camara(Canvas c, Size s) {
    c.drawRect(
        Offset.zero & s,
        Paint()
          ..shader = ui.Gradient.radial(Offset(s.width * 0.5, s.height * 0.45), s.height * 0.6,
              const [Color(0xFF6E5210), Color(0xFF2B1E0A), Color(0xFF0E0A08)], const [0, 0.5, 1]));
    final Offset o = Offset(s.width * 0.5, s.height * 0.45);
    final Paint aro = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s.width * 0.02
      ..color = const Color(0x40FFC21F);
    for (final double r in [0.30, 0.46, 0.62]) {
      c.drawCircle(o, s.width * r, aro);
    }
    for (int i = 0; i < 16; i++) {
      final double a = i * 2 * pi / 16;
      c.drawCircle(o + Offset(cos(a), sin(a)) * s.width * 0.54, s.width * 0.018, Paint()..color = const Color(0x55FFC21F));
    }
  }
}

/// Todo lo que se mueve, en un solo lienzo.
class _Pintor extends CustomPainter {
  _Pintor(this.e) : super(repaint: e._reloj);
  final _CinematicaScreenState e;

  static const int _max = 620;
  static final Float32List _xy = Float32List(_max * 12);
  static final Int32List _col = Int32List(_max * 6);
  static int _n = 0;
  static const int _nNubes = 14;
  static final Float32List _rst = Float32List(_nNubes * 4);
  static final Float32List _rec = Float32List(_nNubes * 4);
  static final Int32List _tintes = Int32List(_nNubes);
  static const List<int> _colores = [0xFFF2C14E, 0xFFFFFFFF, 0xFFE8622C, 0xFFB3202A, 0xFFFFE9A8];

  /// Una estrella y un corazón de tamaño uno: se colocan y se escalan.
  /// La luna del móvil del hijo, de radio uno: recortarla en cada fotograma sale caro.
  static final Path _lunaUna = Path.combine(
      ui.PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 1)),
      Path()..addOval(Rect.fromCircle(center: const Offset(0.5, -0.3), radius: 0.86)));
  static final Path _estrellaUno = Path()
    ..moveTo(0, -1)
    ..lineTo(0.14, -0.14)
    ..lineTo(1, 0)
    ..lineTo(0.14, 0.14)
    ..lineTo(0, 1)
    ..lineTo(-0.14, 0.14)
    ..lineTo(-1, 0)
    ..lineTo(-0.14, -0.14)
    ..close();
  static final Path _corazonUno = Path()
    ..moveTo(0, 0.85)
    ..cubicTo(-1.3, -0.1, -0.75, -1.05, 0, -0.4)
    ..cubicTo(0.75, -1.05, 1.3, -0.1, 0, 0.85)
    ..close();

  static double _azar(int i, int k) {
    final double v = sin(i * 127.1 + k * 311.7) * 43758.5453;
    return v - v.floorToDouble();
  }

  static double _suave(double a, double b, double t) {
    final double k = ((t - a) / (b - a)).clamp(0.0, 1.0);
    return k * k * (3 - 2 * k);
  }

  /// Los rayos y el haz de un foco: una malla por tamaño, que solo se gira.
  void _mallas(Size s) {
    if (e._mallaPara == s) return;
    e._mallaPara = s;
    e._rayos?.dispose();
    e._haz?.dispose();
    const int n = 16;
    final Float32List xy = Float32List(n * 6);
    final Int32List col = Int32List(n * 3);
    final double r = s.height * 0.62;
    for (int i = 0; i < n; i++) {
      final double a = i * 2 * pi / n;
      xy[i * 6 + 2] = cos(a - 0.09) * r;
      xy[i * 6 + 3] = sin(a - 0.09) * r;
      xy[i * 6 + 4] = cos(a + 0.09) * r;
      xy[i * 6 + 5] = sin(a + 0.09) * r;
      col[i * 3] = 0x8CFFE3A0;
      col[i * 3 + 1] = 0x00FFE3A0;
      col[i * 3 + 2] = 0x00FFE3A0;
    }
    e._rayos = ui.Vertices.raw(ui.VertexMode.triangles, xy, colors: col);
    final double largo = s.height * 0.82, ancho = s.width * 0.13;
    e._haz = ui.Vertices.raw(
      ui.VertexMode.triangles,
      Float32List.fromList([0, 0, -ancho, largo, ancho, largo]),
      colors: Int32List.fromList([0xFFFFE3A0, 0x00FFE3A0, 0x00FFE3A0]),
    );
  }

  @override
  void paint(Canvas canvas, Size s) {
    final Cine c = e.c;
    final double t = e._t, w = s.width, h = s.height;
    final double golpe = e._golpe;
    _mallas(s);
    _n = 0;

    final double piso = h * 0.76;
    final double alto = h * 0.40;
    final double k = t - golpe;

    canvas.save();
    // La sacudida del golpe.
    if (k > 0 && k < 0.35 && !_esSuave(c.tipo)) {
      final double a = (1 - k / 0.35) * 6;
      canvas.translate(a * sin(k * 90), a * cos(k * 71));
    }
    if (c.tipo == TipoDeCine.salida) {
      _pintaDecorado(canvas, s, t);
    } else {
      _pintaFondo(canvas, s, c.tipo == TipoDeCine.gimnasio ? 0.0 : (t / e._dura).clamp(0.0, 1.0));
    }
    if (c.tipo != TipoDeCine.gimnasio && c.tipo != TipoDeCine.boda) _focos(canvas, s, t, c);

    // La luz del suelo.
    if (c.tipo != TipoDeCine.gimnasio && c.tipo != TipoDeCine.salida) {
      _brillo(canvas, Offset(w * 0.5, piso), w * 0.62, h * 0.05, 0xFFFFD27A, 0.6);
    }

    switch (c.tipo) {
      case TipoDeCine.salida:
        _salida(canvas, s, t, piso, alto);
      case TipoDeCine.campeon || TipoDeCine.interino || TipoDeCine.doble || TipoDeCine.retenido:
        _cinturonArriba(canvas, s, t, piso, alto);
      case TipoDeCine.oro:
        _oro(canvas, s, t, piso, alto);
      case TipoDeCine.debut || TipoDeCine.fichaje:
        _firma(canvas, s, t, piso, alto);
      case TipoDeCine.retirada:
        _retirada(canvas, s, t, piso, alto);
      case TipoDeCine.regreso:
        _regreso(canvas, s, t, piso, alto);
      case TipoDeCine.gimnasio:
        _gimnasio(canvas, s, t, piso, alto);
      case TipoDeCine.pupilo:
        _pupilo(canvas, s, t, piso, alto);
      case TipoDeCine.heredero:
        _heredero(canvas, s, t, piso, alto);
      case TipoDeCine.rico:
        _rico(canvas, s, t, piso, alto);
      case TipoDeCine.salon:
        _estatua(canvas, s, t, piso, alto);
      case TipoDeCine.boda:
        _anillos(canvas, s, t);
      case TipoDeCine.hijo:
        _movil(canvas, s, t);
      case TipoDeCine.portada:
        break;
    }

    // La onda del golpe.
    if ((esCineDeTitulo(c.tipo) || c.tipo == TipoDeCine.pupilo || c.tipo == TipoDeCine.regreso || c.tipo == TipoDeCine.salon) &&
        k > 0 &&
        k < 0.7) {
      final double q = k / 0.7;
      canvas.drawCircle(
          Offset(w * 0.5, h * 0.42),
          Curves.easeOutCubic.transform(q) * h * 0.6,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 14 * (1 - q) + 1
            ..color = const Color(0xFFFFE9A8).withValues(alpha: 0.7 * (1 - q)));
    }

    _particulas(canvas, s, t, c);
    canvas.restore();

    // El fogonazo del golpe y la entrada desde negro.
    if (k > 0 && k < 0.3 && !_esSuave(c.tipo)) {
      canvas.drawRect(Offset.zero & s, Paint()..color = Colors.white.withValues(alpha: 0.55 * (1 - k / 0.3)));
    }
    final double negro = 1 - _suave(0, 0.5, t);
    if (negro > 0) canvas.drawRect(Offset.zero & s, Paint()..color = Marca.tinta.withValues(alpha: negro));
    // Las bandas de cine.
    final double banda = h * 0.028 * _suave(0, 0.6, t);
    final Paint tinta = Paint()..color = Colors.black;
    canvas.drawRect(Rect.fromLTWH(0, 0, w, banda), tinta);
    canvas.drawRect(Rect.fromLTWH(0, h - banda, w, banda), tinta);
  }

  /// El fondo ya preparado, acercándose despacio.
  void _pintaFondo(Canvas canvas, Size s, double p) {
    final ui.Image? im = e._fondo;
    if (im == null) {
      canvas.drawRect(Offset.zero & s, Paint()..color = Marca.tinta);
      return;
    }
    final double zoom = e.c.tipo == TipoDeCine.gimnasio ? 1.0 : 1.04 + 0.1 * p;
    final double iw = im.width.toDouble(), ih = im.height.toDouble();
    final double sw = iw / zoom, sh = ih / zoom;
    canvas.drawImageRect(im, Rect.fromLTWH((iw - sw) / 2, (ih - sh) / 2, sw, sh), Offset.zero & s,
        Paint()..filterQuality = FilterQuality.low);
  }

  /// Cuánto se ha movido la cámara por el decorado de la salida.
  static double _paneo(Size s, double t) => s.width * (Decorado.ancho - 1) * _suave(0.2, 2.9, t);

  /// El trozo del decorado de la salida que ve la cámara.
  void _pintaDecorado(Canvas canvas, Size s, double t) {
    final ui.Image? im = e._fondo;
    if (im == null) {
      canvas.drawRect(Offset.zero & s, Paint()..color = Marca.tinta);
      return;
    }
    final double iw = im.width.toDouble(), ih = im.height.toDouble();
    final double x = _paneo(s, t) / (s.width * Decorado.ancho) * iw;
    canvas.drawImageRect(im, Rect.fromLTWH(x, 0, iw / Decorado.ancho, ih), Offset.zero & s, Paint()..filterQuality = FilterQuality.low);
  }

  /// Tres focos que barren desde arriba.
  void _focos(Canvas canvas, Size s, double t, Cine c) {
    final ui.Vertices? haz = e._haz;
    if (haz == null) return;
    final double fuerza = _suave(0.1, 0.9, t) * (c.tipo == TipoDeCine.hijo ? 0.6 : 1);
    final Paint p = Paint()..color = Colors.white.withValues(alpha: 0.24 * fuerza);
    for (int i = 0; i < 3; i++) {
      final double ox = s.width * (0.08 + 0.42 * i);
      final double bx = s.width * (0.5 + 0.36 * sin(t * (0.7 + 0.13 * i) + i * 2.1));
      canvas.save();
      canvas.translate(ox, -10);
      canvas.rotate(-atan2(bx - ox, s.height * 0.8));
      canvas.drawVertices(haz, BlendMode.modulate, p);
      canvas.restore();
    }
  }

  /// Los rayos que giran detrás de lo que se celebra.
  void _sol(Canvas canvas, Offset centro, double t, double fuerza) {
    final ui.Vertices? rayos = e._rayos;
    if (rayos == null || fuerza <= 0) return;
    canvas.save();
    canvas.translate(centro.dx, centro.dy);
    canvas.rotate(t * 0.16);
    canvas.drawVertices(rayos, BlendMode.modulate, Paint()..color = Colors.white.withValues(alpha: 0.55 * fuerza));
    canvas.restore();
  }

  /// Una mancha de luz (o de sombra) ovalada.
  void _brillo(Canvas canvas, Offset p, double ancho, double alto, int color, double fuerza, [BlendMode mezcla = BlendMode.srcOver]) {
    final ui.Image? m = e._nube;
    if (m == null || fuerza <= 0) return;
    canvas.drawImageRect(
      m,
      const Rect.fromLTWH(0, 0, 96, 96),
      Rect.fromCenter(center: p, width: ancho * 2, height: alto * 2),
      Paint()
        ..blendMode = mezcla
        ..filterQuality = FilterQuality.low
        ..colorFilter = ColorFilter.mode(Color(color).withValues(alpha: fuerza.clamp(0.0, 1.0)), BlendMode.srcIn),
    );
  }

  /// El luchador [l], con los pies en [pies] y [alto] de estatura. [luz] lo
  /// oscurece; [contra] le pone un contorno de contraluz.
  void _pon(Canvas canvas, LuchadorDeCine? l, Offset pies, double alto,
      {double luz = 1, bool espejo = false, Color? contra, double sombra = 1, ColorFilter? tinte}) {
    if (l == null || luz < 0) return;
    final double k = alto / l.u;
    if (sombra > 0) _brillo(canvas, pies, alto * 0.24, alto * 0.035, 0xFF000000, 0.7 * sombra);
    final Rect src = Rect.fromLTWH(0, 0, l.imagen.width.toDouble(), l.imagen.height.toDouble());
    final Rect dst = Rect.fromLTWH(-l.pies.dx * k, -l.pies.dy * k, l.imagen.width * k, l.imagen.height * k);
    canvas.save();
    canvas.translate(pies.dx, pies.dy);
    // Respiran: nadie se queda como una foto. Desde los pies, y cada uno a su aire.
    canvas.scale(espejo ? -1 : 1, tinte != null ? 1 : 1 + 0.007 * sin(e._t * 2.7 + (espejo ? 1.9 : 0)));
    if (contra != null) {
      final Paint borde = Paint()
        ..filterQuality = FilterQuality.low
        ..colorFilter = ColorFilter.mode(contra, BlendMode.srcIn);
      final double d = max(2.0, alto * 0.011);
      canvas.drawImageRect(l.imagen, src, dst.shift(Offset(-d, -d * 0.6)), borde);
      canvas.drawImageRect(l.imagen, src, dst.shift(Offset(d, -d * 0.6)), borde);
    }
    final Paint p = Paint()..filterQuality = FilterQuality.medium;
    if (tinte != null) p.colorFilter = tinte;
    if (luz < 1) {
      final int g = (30 + 225 * luz.clamp(0.0, 1.0)).round();
      p.colorFilter = ColorFilter.mode(Color.fromARGB(255, g, g, g), BlendMode.modulate);
    }
    canvas.drawImageRect(l.imagen, src, dst, p);
    canvas.restore();
  }

  /// Dónde cae en la pantalla un punto de la imagen de [l].
  Offset _enPantalla(LuchadorDeCine l, Offset punto, Offset pies, double alto) => pies + (punto - l.pies) * (alto / l.u);

  /// Una imagen centrada en [centro], a [ancho], girada [giro].
  void _pieza(Canvas canvas, ui.Image im, Offset centro, double ancho, {double giro = 0, double opacidad = 1}) {
    if (opacidad <= 0) return;
    final double largo = ancho * im.height / im.width;
    canvas.save();
    canvas.translate(centro.dx, centro.dy);
    canvas.rotate(giro);
    canvas.drawImageRect(
        im,
        Rect.fromLTWH(0, 0, im.width.toDouble(), im.height.toDouble()),
        Rect.fromCenter(center: Offset.zero, width: ancho, height: largo),
        Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Color.fromRGBO(0, 0, 0, opacidad.clamp(0.0, 1.0)));
    canvas.restore();
  }

  /// Un reflejo que cruza el metal: tres franjas de la propia imagen, aclaradas.
  void _barrido(Canvas canvas, ui.Image im, Offset centro, double ancho, double p, {double giro = 0}) {
    if (p <= 0 || p >= 1) return;
    final double largo = ancho * im.height / im.width;
    canvas.save();
    canvas.translate(centro.dx, centro.dy);
    canvas.rotate(giro);
    for (int i = 0; i < 3; i++) {
      final double f = p * 1.2 - 0.1 + (i - 1) * 0.05;
      if (f < 0 || f > 0.95) continue;
      canvas.drawImageRect(
        im,
        Rect.fromLTWH(im.width * f, 0, im.width * 0.05, im.height.toDouble()),
        Rect.fromLTWH(-ancho / 2 + ancho * f, -largo / 2, ancho * 0.05, largo),
        Paint()
          ..filterQuality = FilterQuality.low
          ..colorFilter = ColorFilter.mode(Color.fromARGB(i == 1 ? 190 : 100, 255, 250, 226), BlendMode.srcATop),
      );
    }
    canvas.restore();
  }

  void _estrella(Canvas canvas, Offset p, double r, [Color color = const Color(0xF2FFF6D8)]) {
    if (r <= 0.5) return;
    canvas.save();
    canvas.translate(p.dx, p.dy);
    canvas.scale(r);
    canvas.drawPath(_estrellaUno, Paint()..color = color);
    canvas.restore();
  }

  /// Humo que rueda por la pasarela: una sola llamada.
  void _humo(Canvas canvas, Size s, double t, double y, double fuerza) {
    final ui.Image? m = e._nube;
    if (m == null || fuerza <= 0) return;
    for (int i = 0; i < _nNubes; i++) {
      final bool izq = i.isEven;
      final double p = (t * (0.05 + 0.08 * _azar(i, 51)) + _azar(i, 52)) % 1;
      final double cx = izq ? s.width * (-0.15 + 0.7 * p) : s.width * (1.15 - 0.7 * p);
      final double cy = y + s.height * 0.05 * (_azar(i, 53) - 0.5) - s.height * 0.05 * p;
      final double lado = s.width * (0.35 + 0.35 * _azar(i, 54)) * (0.6 + 0.8 * p);
      final double sc = lado / 96;
      _rst[i * 4] = sc;
      _rst[i * 4 + 1] = 0;
      _rst[i * 4 + 2] = cx - lado / 2;
      _rst[i * 4 + 3] = cy - lado / 2;
      _rec[i * 4] = 0;
      _rec[i * 4 + 1] = 0;
      _rec[i * 4 + 2] = 96;
      _rec[i * 4 + 3] = 96;
      final int a = (60 * sin(p * pi) * fuerza).round().clamp(0, 255);
      _tintes[i] = (a << 24) | 0x00E8E0F0;
    }
    canvas.drawRawAtlas(m, _rst, _rec, _tintes, BlendMode.modulate, null, Paint()..filterQuality = FilterQuality.low);
  }

  void _salida(Canvas canvas, Size s, double t, double piso, double alto) {
    final double w = s.width, h = s.height;
    final double cara = e._hayCaraACara ? _suave(_kCaraACara, _kCaraACara + 0.45, t) : 0;
    if (cara < 1) {
      final double llega = _suave(0.2, 2.5, t);
      final double radio = alto * Decorado.radio;
      final Offset puerta = Offset(w * Decorado.puerta - _paneo(s, t), piso - radio * 0.924);
      // Los rayos de detrás de la puerta, mientras sales por ella.
      _sol(canvas, puerta, t, 0.55 * _suave(0.1, 0.7, t) * (1 - 0.75 * _suave(2.0, 3.0, t)));
      // El neón late.
      canvas.drawPath(
          Decorado.octogono(puerta, radio * 1.055),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = radio * 0.05
            ..color = Colors.white.withValues(alpha: 0.10 + 0.16 * max(0.0, sin(t * 5.5))));
      _lucesDeLaPasarela(canvas, s, t, piso);
      _efectoDeSalida(canvas, s, t, piso, alto);

      // Sales por la puerta, a contraluz, y te plantas.
      final double a = alto * (0.84 + 0.16 * llega + 0.05 * _suave(2.6, _kCaraACara, t));
      final Offset pies = Offset(w * (Decorado.puerta + 0.34 * llega), piso);
      final bool andando = t < 2.5;
      final double fase = llega * 1.8;
      _acompanante(canvas, s, t, pies, a, andando, fase);
      if (andando) {
        final int i = (fase * 10).floor() % max(1, e._pasos.length);
        _pon(canvas, e._pasos.isEmpty ? null : e._pasos[i], pies, a,
            luz: 0.12 + 0.88 * _suave(0.9, 2.3, t), contra: const Color(0xCCFFC866));
      } else {
        // Los brazos arriba: el pabellón es tuyo.
        _pon(canvas, e._arriba, pies, a * (1 + 0.014 * sin(t * 9)), contra: const Color(0xB3FFC866));
      }
      if (e.c.efecto == EfectoDeSalida.niebla) _humo(canvas, s, t * 1.3 + 11, piso + h * 0.045, 0.75);
      if (e.c.camiseta >= 0 && e.c.publico > 0) _tuGente(canvas, s, t);
    }
    if (cara > 0) _caraACara(canvas, s, t, cara);
  }

  /// Quien va contigo. Si sacas la bandera, la lleva estirada entre las manos.
  void _acompanante(Canvas canvas, Size s, double t, Offset tuyos, double a, bool andando, double fase) {
    if (e._rincon.isEmpty) return;
    final bool bandera = e.c.bandera.isNotEmpty;
    final LuchadorDeCine? l =
        andando ? e._rincon[(fase * 8 + 3).floor() % e._rincon.length] : e._rinconQuieto;
    if (l == null) return;
    final double alto = a * 0.92;
    final Offset pies = tuyos + Offset(-a * (bandera ? 0.62 : 0.46), -s.height * 0.006);
    _pon(canvas, l, pies, alto, luz: 0.25 + 0.65 * _suave(0.9, 2.3, t), contra: const Color(0x80FFC866));
    if (!bandera) return;
    final Offset una = _enPantalla(l, l.manoD, pies, alto), otra = _enPantalla(l, l.manoT, pies, alto);
    // Las esquinas, en mitad de cada puño: se ve que la agarra.
    final bool alReves = una.dx > otra.dx;
    pintarBanderaEnManos(canvas, e.c.bandera, alReves ? otra : una, alReves ? una : otra, t, alfa: _suave(0.3, 0.9, t));
  }

  /// Las luces que corren por los dos bordes de la pasarela.
  void _lucesDeLaPasarela(Canvas canvas, Size s, double t, double piso) {
    final double w = s.width, h = s.height;
    final Paint luz = Paint();
    for (final (double y, double r, double v) in [(piso - h * 0.016, w * 0.006, 0.42), (piso + h * 0.030, w * 0.010, 0.62)]) {
      for (int i = 0; i < 8; i++) {
        final double x = ((i * w * 0.16 - t * w * v) % (w * 1.28)) - w * 0.14;
        luz.color = const Color(0x55FFC21F);
        canvas.drawCircle(Offset(x, y), r * 2.3, luz);
        luz.color = const Color(0xFFFFF3C4);
        canvas.drawCircle(Offset(x, y), r, luz);
      }
    }
  }

  /// Lo que has pedido para las luces: niebla, láser o llamaradas. Lo de
  /// siempre son dos chorros de humo al plantarte.
  void _efectoDeSalida(Canvas canvas, Size s, double t, double piso, double alto) {
    final double w = s.width, h = s.height;
    switch (e.c.efecto) {
      case EfectoDeSalida.deSiempre:
        _humo(canvas, s, t, piso - alto * 0.05, 0.55 * _suave(0.1, 0.8, t));
        final double k = t - e._golpe + 0.1;
        if (k <= 0 || k > 1.4) return;
        for (final double x in [w * 0.06, w * 0.94]) {
          for (int i = 0; i < 8; i++) {
            final double q = i / 7;
            final double sube = Curves.easeOutCubic.transform((k * 2.2 - q * 0.5).clamp(0.0, 1.0));
            if (sube <= 0) continue;
            final Offset o = Offset(x + sin(i * 2.3 + k * 4) * w * 0.02 * q, piso - alto * 1.05 * q * sube);
            _brillo(canvas, o, w * (0.04 + 0.07 * q) * sube, w * (0.04 + 0.07 * q) * sube, 0xFFEDEAF6, 0.75 * (1 - k / 1.4));
          }
        }
      case EfectoDeSalida.niebla:
        _humo(canvas, s, t + 7, piso - alto * 0.06, 1);
        _humo(canvas, s, t * 1.4 + 3, piso - alto * 0.22, 0.8);
        _brillo(canvas, Offset(w * 0.5, piso - alto * 0.05), w * 0.8, alto * 0.22, 0xFF9FB4FF, 0.28);
      case EfectoDeSalida.laser:
        final Paint rayo = Paint()
          ..blendMode = BlendMode.plus
          ..strokeCap = StrokeCap.round;
        final double entra = _suave(0.2, 0.8, t);
        for (int i = 0; i < 10; i++) {
          final bool izq = i.isEven;
          final Offset de = Offset(w * (izq ? 0.02 + 0.10 * (i ~/ 2) : 0.98 - 0.10 * (i ~/ 2)), h * 0.215);
          final double giro = pi * (0.34 + 0.18 * sin(t * (1.6 + 0.17 * i) + i * 1.3));
          final Offset hasta = de + Offset((izq ? 1 : -1) * cos(giro), sin(giro)) * h * 0.9;
          final Color tono = i % 3 == 0 ? const Color(0xFF38E0FF) : (i % 3 == 1 ? const Color(0xFFFF3DB4) : const Color(0xFF7CFF6B));
          canvas.drawLine(de, hasta, rayo
            ..color = tono.withValues(alpha: 0.20 * entra)
            ..strokeWidth = 10);
          canvas.drawLine(de, hasta, rayo
            ..color = tono.withValues(alpha: 0.85 * entra)
            ..strokeWidth = 1.8);
          _brillo(canvas, de, w * 0.035, w * 0.035, tono.toARGB32(), 0.9 * entra, BlendMode.plus);
        }
      case EfectoDeSalida.fuego:
        for (int i = 0; i < 2; i++) {
          final double x = w * (i == 0 ? 0.08 : 0.92);
          // Siempre encendidas, con un golpe de gas cada poco.
          final double gas = max(0.0, sin(t * 3.4 + i * 0.7));
          _llamarada(canvas, s, t, x, piso - h * 0.016, alto * (0.55 + 0.65 * gas), _suave(0.2, 0.7, t), 1, i);
        }
        _brillo(canvas, Offset(w * 0.5, piso), w * 0.75, h * 0.06, 0xFFFF7A1E, 0.45, BlendMode.plus);
    }
  }

  /// Un chorro de fuego desde [base], sumando luz.
  void _llamarada(Canvas canvas, Size s, double t, double x, double base, double alto, double fuerza, double sube, int cual) {
    // El quemador del que sale.
    canvas.drawRect(Rect.fromCenter(center: Offset(x, base), width: s.width * 0.085, height: s.height * 0.014),
        Paint()..color = const Color(0xFF26222E));
    if (fuerza <= 0.02) return;
    final double w = s.width;
    for (int k = 0; k < 11; k++) {
      final double q = k / 10;
      final Offset o = Offset(x + sin(t * 13 + k * 1.9 + cual * 2) * w * 0.022 * q, base - alto * q * sube);
      final double r = w * (0.075 - 0.038 * q) * (1 + 0.18 * sin(t * 21 + k * 2.7));
      final int tono = q < 0.22 ? 0xFFFFF0B0 : (q < 0.55 ? 0xFFFF9A24 : 0xFFD8381A);
      _brillo(canvas, o, r, r * 1.5, tono, 0.85 * fuerza * (1 - q * 0.45), BlendMode.plus);
    }
  }

  /// Los tuyos en las primeras filas, con tu camiseta: cuanta más gente te
  /// sigue, más se ven.
  void _tuGente(Canvas canvas, Size s, double t) {
    final double w = s.width, h = s.height;
    final Color tela = Color.lerp(kColoresDeRopa[e.c.camiseta.clamp(0, kColoresDeRopa.length - 1)], Marca.tinta, 0.40)!;
    final int n = (e.c.publico * 12).round().clamp(0, 12);
    if (n == 0) return;
    final double r = w * 0.021;
    final Paint relleno = Paint();
    final Paint linea = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.2
      ..strokeJoin = StrokeJoin.round
      ..color = Marca.tinta;
    final Paint manga = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    // Medio torso de frente, con hombros y cuello, medido en cabezas.
    final Path torso = Path()
      ..moveTo(-1.75 * r, 4.4 * r)
      ..lineTo(-1.6 * r, 2.2 * r)
      ..quadraticBezierTo(-1.45 * r, 1.35 * r, -0.5 * r, 1.0 * r)
      ..quadraticBezierTo(0, 1.55 * r, 0.5 * r, 1.0 * r)
      ..quadraticBezierTo(1.45 * r, 1.35 * r, 1.6 * r, 2.2 * r)
      ..lineTo(1.75 * r, 4.4 * r)
      ..close();
    final Path sombra = Path()
      ..moveTo(0.3 * r, 1.4 * r)
      ..quadraticBezierTo(1.45 * r, 1.35 * r, 1.6 * r, 2.2 * r)
      ..lineTo(1.75 * r, 4.4 * r)
      ..lineTo(0.6 * r, 4.4 * r)
      ..close();
    final Path emblema = Path()
      ..moveTo(0, 2.0 * r)
      ..lineTo(0.5 * r, 2.55 * r)
      ..lineTo(0, 3.1 * r)
      ..lineTo(-0.5 * r, 2.55 * r)
      ..close();
    final Color marca = tela.computeLuminance() > 0.4 ? Marca.tinta : const Color(0xFFF4F2EC);
    // De la fila del fondo a la de delante.
    for (int fila = 0; fila < 3; fila++) {
      for (int i = fila * 2; i < n * 2; i += 6) {
        for (final int j in [i, i + 1]) {
          if (j >= n * 2) continue;
          final bool izq = j.isEven;
          final int k = j ~/ 2;
          final double col = (k ~/ 3).toDouble();
          final double borde = 0.02 + col * 0.068 + (fila.isOdd ? 0.034 : 0) + 0.012 * _azar(k, izq ? 71 : 72);
          final double x = w * (izq ? borde : 1 - borde);
          final double y = h * (0.79 + 0.048 * fila) + sin(t * 6 + j * 1.7) * r * 0.25;
          final Color piel = Color.lerp(kColoresDePiel[(k * 3 + (izq ? 0 : 1)) % kColoresDePiel.length], Marca.tinta, 0.34)!;
          canvas.save();
          canvas.translate(x, y);
          canvas.scale(1 + 0.1 * fila);
          // Uno de cada tres, con los brazos en alto.
          if ((k + (izq ? 0 : 1)) % 3 == 0) {
            final double va = sin(t * 7 + j) * r * 0.3;
            for (final double lado in const [-1.0, 1.0]) {
              final Offset hombro = Offset(lado * 1.25 * r, 1.9 * r), codo = Offset(lado * 2.1 * r + va, 0.5 * r);
              final Offset mano = Offset(lado * 1.8 * r + va * 2, -1.2 * r);
              canvas.drawLine(codo, mano, manga..strokeWidth = r * 0.95..color = Marca.tinta);
              canvas.drawLine(codo, mano, manga..strokeWidth = r * 0.6..color = piel);
              canvas.drawLine(hombro, codo, manga..strokeWidth = r * 1.15..color = Marca.tinta);
              canvas.drawLine(hombro, codo, manga..strokeWidth = r * 0.8..color = tela);
            }
          }
          canvas.drawPath(torso, relleno..color = tela);
          canvas.drawPath(sombra, relleno..color = const Color(0x3D000000));
          canvas.drawPath(emblema, relleno..color = marca);
          canvas.drawPath(torso, linea);
          canvas.drawCircle(Offset.zero, r, relleno..color = piel);
          canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: r), pi * 0.92, pi * 1.16, false,
              relleno..color = k % 4 == 0 ? const Color(0xFF6B4A2A) : const Color(0xFF1E1712));
          canvas.drawCircle(Offset.zero, r, linea);
          canvas.restore();
        }
      }
    }
  }

  /// Los dos, frente a frente, cada uno en su mitad.
  void _caraACara(Canvas canvas, Size s, double t, double entra) {
    final double w = s.width, h = s.height;
    final double arriba = h * 0.14, abajo = h * 0.86;
    final double q = Curves.easeOutCubic.transform(entra);
    canvas.drawRect(Offset.zero & s, Paint()..color = Marca.tinta.withValues(alpha: 0.85 * entra));
    final double alto = h * 0.50;
    for (final int lado in [-1, 1]) {
      final bool izq = lado < 0;
      final Color color = izq ? AppTheme.skin.primary : AppTheme.rival;
      final Path panel = Path()
        ..moveTo(izq ? 0 : w * 0.62, arriba)
        ..lineTo(izq ? w * 0.62 : w, arriba)
        ..lineTo(izq ? w * 0.38 : w, abajo)
        ..lineTo(izq ? 0 : w * 0.38, abajo)
        ..close();
      canvas.save();
      canvas.translate(lado * w * 0.62 * (1 - q), 0);
      canvas.clipPath(panel);
      canvas.drawRect(
          Rect.fromLTRB(0, arriba, w, abajo),
          Paint()
            ..shader = ui.Gradient.linear(Offset(izq ? 0 : w, arriba), Offset(w * 0.5, abajo),
                [color, Color.lerp(color, Marca.tinta, 0.82)!]));
      // Tu bandera, colgada detrás de ti.
      if (izq && e.c.bandera.isNotEmpty) {
        pintarBanderaEnManos(
            canvas, e.c.bandera, Offset(-w * 0.05, arriba + h * 0.015), Offset(w * 0.64, arriba + h * 0.015), t,
            alfa: 0.42, borde: false);
      }
      // Rayas de velocidad.
      final Paint raya = Paint()..color = const Color(0x1FFFFFFF);
      for (int i = 0; i < 9; i++) {
        final double p = (t * (0.5 + 0.6 * _azar(i + lado * 7, 61)) + _azar(i, 62)) % 1;
        final double y = arriba + (abajo - arriba) * _azar(i * 3 + lado, 63);
        final double x = izq ? -w * 0.3 + w * 0.9 * p : w * 1.3 - w * 0.9 * p;
        canvas.drawRect(Rect.fromLTWH(x, y, w * 0.22, 2), raya);
      }
      final Offset pies = Offset(w * (izq ? 0.24 : 0.76), h * 0.84);
      _pon(canvas, izq ? e._quieto : e._rival, pies, alto * (1 + 0.04 * _suave(_kCaraACara + 0.4, e._dura, t)),
          espejo: !izq, contra: const Color(0xB3FFFFFF), sombra: 0);
      canvas.restore();
    }
    // El corte dorado.
    final Offset a = Offset(w * 0.62, arriba), b = Offset(w * 0.38, abajo);
    final double largo = Curves.easeOutCubic.transform(_suave(_kCaraACara + 0.2, _kCaraACara + 0.55, t));
    if (largo > 0) {
      canvas.drawLine(
          a,
          Offset.lerp(a, b, largo)!,
          Paint()
            ..strokeWidth = 7
            ..color = Marca.oro);
    }
    final double k = t - (_kCaraACara + 0.45);
    if (k > 0 && k < 0.3) {
      canvas.drawRect(Offset.zero & s, Paint()..color = Colors.white.withValues(alpha: 0.5 * (1 - k / 0.3)));
    }
    if (k > 0 && k < 1.6) {
      // Las chispas del choque.
      for (int i = 0; i < 46; i++) {
        final double ang = _azar(i, 64) * 2 * pi;
        final double v = w * (0.25 + 0.7 * _azar(i, 65));
        final double r = v * (1 - exp(-k * 3)) / 1.6;
        final Offset o = Offset(w * 0.5 + cos(ang) * r, h * 0.49 + sin(ang) * r + k * k * h * 0.03);
        _chispa(o, ang, 16 * (1 - k / 1.6), 2.4, i.isEven ? 0xFFFFE9A8 : 0xFFFF8A3D);
      }
    }
  }

  void _cinturonArriba(Canvas canvas, Size s, double t, double piso, double alto) {
    final TipoDeCine tipo = e.c.tipo;
    final bool defensa = tipo == TipoDeCine.retenido;
    final double golpe = e._golpe;
    final double w = s.width, h = s.height;
    final ui.Image? cinto = e._pieza;
    final LuchadorDeCine? l = e._otro;
    // Primero el cinturón, grande; luego baja a tus manos.
    final double baja = defensa ? 1 : _suave(golpe - 0.75, golpe, t);
    final double aparece = defensa ? _suave(0.1, golpe, t) : _suave(golpe - 0.9, golpe - 0.1, t);
    final double zoom = 1 + 0.08 * _suave(golpe, e._dura, t);
    final Offset pies = Offset(w * 0.5, piso);
    final Offset heroe = Offset(w * 0.5, h * 0.44);
    final Offset centroDelSol = Offset.lerp(heroe, Offset(w * 0.5, piso - alto * zoom * 0.8), baja)!;
    _sol(canvas, centroDelSol, t, _suave(0.2, 1.2, t));
    _brillo(canvas, centroDelSol, w * 0.7, w * 0.6, 0xFFFFC866, 0.28 * _suave(0.1, 1.0, t));
    if (l == null) return;
    if (aparece > 0) {
      final double salto = defensa ? 0 : sin(((t - golpe + 0.1) / 0.5).clamp(0.0, 1.0) * pi) * alto * 0.04;
      _pon(canvas, l, pies - Offset(0, salto), alto * zoom,
          luz: aparece, contra: Color.fromRGBO(255, 200, 102, 0.75 * aparece), sombra: aparece);
    }
    if (cinto == null) return;
    final Offset entre = _enPantalla(l, Offset.lerp(l.manoD, l.manoT, 0.5)!, pies, alto * zoom);
    final double anchoEnMano = alto * zoom * 0.72;
    final double largoEnMano = anchoEnMano * cinto.height / cinto.width;
    // Sujeto por abajo, para que no tape la cara.
    final Offset enMano = Offset(entre.dx, entre.dy - largoEnMano * 0.34 + 3 * sin(t * 5) * (t > golpe ? 1 : 0));
    final ui.Image? otro = e._pieza2;
    if (tipo == TipoDeCine.doble && otro != null) {
      // Como los dobles campeones de verdad: el que ya tenías, a la cintura, y
      // el nuevo, arriba.
      final double llega = Curves.easeOutCubic.transform(_suave(0.9, golpe - 0.3, t));
      final Offset cintura = _enPantalla(l, Offset.lerp(l.pecho, l.pies, 0.25)!, pies, alto * zoom);
      final double enCintura = anchoEnMano * 0.6;
      final Offset viejo = Offset.lerp(Offset.lerp(Offset(-w * 0.4, h * 0.52), Offset(w * 0.26, h * 0.52), llega)!, cintura, baja)!;
      final double anchoViejo = w * 0.5 + (enCintura - w * 0.5) * baja;
      if (llega > 0) {
        _pieza(canvas, otro, viejo, anchoViejo, giro: -0.16 * llega * (1 - baja), opacidad: _suave(0.9, 1.2, t));
        _barrido(canvas, otro, viejo, anchoViejo, ((t - golpe - 0.9) % 2.4) / 0.8, giro: 0);
      }
      final double anchoHeroe = w * 0.86 * (1.3 - 0.3 * Curves.easeOutCubic.transform(_suave(0, 0.8, t)));
      final double ancho = anchoHeroe + (anchoEnMano - anchoHeroe) * baja;
      final Offset centro = Offset.lerp(heroe, enMano, baja)!;
      _pieza(canvas, cinto, centro, ancho, giro: -0.07 * (1 - _suave(0, 1.1, t)), opacidad: _suave(0.05, 0.4, t));
      _barrido(canvas, cinto, centro, ancho, t < 1.3 ? (t - 0.35) / 0.8 : ((t - golpe - 0.3) % 2.4) / 0.8, giro: 0);
    } else {
      final double anchoHeroe = w * 0.9 * (1.32 - 0.32 * Curves.easeOutCubic.transform(_suave(0, 0.8, t)));
      final double ancho = defensa ? anchoEnMano : anchoHeroe + (anchoEnMano - anchoHeroe) * baja;
      final Offset centro = defensa ? enMano : Offset.lerp(heroe, enMano, baja)!;
      final double giro = defensa ? 0.03 * sin(t * 4) : -0.07 * (1 - _suave(0, 1.1, t));
      _pieza(canvas, cinto, centro, ancho, giro: giro, opacidad: defensa ? 1 : _suave(0.05, 0.4, t));
      final double p = !defensa && t < 1.3 ? (t - 0.45) / 0.75 : ((t - golpe - 0.45) % 2.2) / 0.75;
      _barrido(canvas, cinto, centro, ancho, p, giro: giro);
      // Un destello en la placa.
      final double q = ((t - golpe - 0.4) % 1.7) / 0.5;
      if (t > golpe + 0.4 && q >= 0 && q < 1) {
        _estrella(canvas, Offset(entre.dx - anchoEnMano * 0.18 + anchoEnMano * 0.36 * q, enMano.dy - largoEnMano * 0.14),
            alto * 0.09 * sin(q * pi));
      }
    }
  }

  TextPainter _letra(int i, String texto, double tam, Color color) {
    if (i < e._letras.length) return e._letras[i];
    final TextPainter p = TextPainter(
      text: TextSpan(text: texto, style: AppTheme.display(size: tam, color: color)),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout();
    e._letras.add(p);
    return p;
  }

  void _oro(Canvas canvas, Size s, double t, double piso, double alto) {
    final Offset pies = Offset(s.width * 0.5, piso);
    // El podio, que sube.
    final double sube = Curves.easeOutBack.transform(_suave(0.2, 1.1, t));
    final double podio = s.height * 0.07 * sube;
    _sol(canvas, Offset(s.width * 0.5, piso - podio - alto * 0.55), t, _suave(e._golpe - 0.3, e._golpe + 0.6, t));
    final Paint bloque = Paint()..color = const Color(0xFF4A1A22);
    final Paint filo = Paint()..color = Marca.oro;
    final Rect centro = Rect.fromLTWH(s.width * 0.32, piso - podio, s.width * 0.36, podio);
    canvas.drawRect(centro, bloque);
    canvas.drawRect(Rect.fromLTWH(centro.left, centro.top, centro.width, 3), filo);
    for (int i = 0; i < 2; i++) {
      final Rect r = Rect.fromLTWH(s.width * (i == 0 ? 0.04 : 0.68), piso - podio * 0.6, s.width * 0.28, podio * 0.6);
      canvas.drawRect(r, bloque);
      canvas.drawRect(Rect.fromLTWH(r.left, r.top, r.width, 2), Paint()..color = const Color(0x80FFFFFF));
    }
    if (podio > 24) {
      for (int i = 0; i < 3; i++) {
        final TextPainter n = _letra(i, const ['1', '2', '3'][i], s.height * 0.034, const Color(0xFFFFE9A8));
        final double x = s.width * const [0.5, 0.18, 0.82][i];
        final double y = piso - podio * (i == 0 ? 0.5 : 0.3);
        n.paint(canvas, Offset(x - n.width / 2, y - n.height / 2));
      }
    }
    final bool arriba = t >= e._golpe + 0.6;
    final LuchadorDeCine? l = arriba ? e._otro : e._quieto;
    final Offset p = pies - Offset(0, podio);
    _pon(canvas, l, p, alto * 0.92, contra: const Color(0x99FFC866));
    final ui.Image? medalla = e._pieza;
    if (medalla == null || l == null) return;
    final double cae = _suave(0.7, e._golpe, t);
    if (cae <= 0) return;
    final Offset pecho = _enPantalla(l, l.pecho, p, alto * 0.92);
    final double lado = alto * 0.2;
    final Offset fin = pecho + Offset(0, lado * 0.25);
    final Offset m = Offset(fin.dx, fin.dy - (1 - cae) * s.height * 0.35);
    final Paint cinta = Paint()
      ..color = const Color(0xFFB3202A)
      ..strokeWidth = lado * 0.13
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(pecho + Offset(-lado * 0.22, -lado * 0.62 - (1 - cae) * s.height * 0.35), m, cinta);
    canvas.drawLine(pecho + Offset(lado * 0.3, -lado * 0.62 - (1 - cae) * s.height * 0.35), m, cinta);
    _pieza(canvas, medalla, m, lado);
    _barrido(canvas, medalla, m, lado, ((t - e._golpe - 0.3) % 1.9) / 0.7);
  }

  void _firma(Canvas canvas, Size s, double t, double piso, double alto) {
    _pon(canvas, e._quieto, Offset(s.width * 0.22, piso), alto * 0.92,
        luz: _suave(0.2, 1.2, t), contra: const Color(0x80FFC866));
    // El contrato, que sube a la mesa y se firma solo.
    final double sube = Curves.easeOutCubic.transform(_suave(0.3, 1.2, t));
    final double an = s.width * 0.54, la = an * 1.3;
    final Offset o = Offset(s.width * 0.42, s.height * 0.3 + (1 - sube) * s.height * 0.7);
    canvas.save();
    canvas.translate(o.dx + an / 2, o.dy + la / 2);
    canvas.rotate(0.06);
    canvas.translate(-an / 2, -la / 2);
    final double corte = an * 0.09;
    final Path hoja = Path()
      ..moveTo(0, 0)
      ..lineTo(an - corte, 0)
      ..lineTo(an, corte)
      ..lineTo(an, la)
      ..lineTo(corte, la)
      ..lineTo(0, la - corte)
      ..close();
    canvas.drawPath(hoja.shift(const Offset(8, 10)), Paint()..color = const Color(0x80000000));
    canvas.drawPath(hoja, Paint()..color = const Color(0xFFF6EFE0));
    final Paint renglon = Paint()..color = const Color(0x66301418);
    canvas.drawRect(Rect.fromLTWH(an * 0.12, la * 0.08, an * 0.5, la * 0.035), Paint()..color = const Color(0xFF301418));
    if (e.c.siglas.isNotEmpty) {
      final TextPainter org = _letra(0, e.c.siglas, an * 0.11, Marca.sangre);
      org.paint(canvas, Offset(an * 0.88 - org.width, la * 0.055));
    }
    for (int i = 0; i < 9; i++) {
      canvas.drawRect(Rect.fromLTWH(an * 0.12, la * (0.18 + 0.055 * i), an * (0.76 - 0.2 * _azar(i, 3)), la * 0.014), renglon);
    }
    canvas.drawRect(Rect.fromLTWH(an * 0.12, la * 0.84, an * 0.55, 1.5), renglon);
    final double f = _suave(1.3, e._golpe - 0.1, t);
    if (f > 0) {
      final Path firma = Path()..moveTo(an * 0.14, la * 0.82);
      for (int i = 0; i < 7; i++) {
        final double x = an * (0.14 + 0.07 * i);
        firma.cubicTo(x + an * 0.03, la * (0.74 + 0.05 * _azar(i, 1)), x - an * 0.02, la * (0.86 + 0.02 * _azar(i, 2)),
            x + an * 0.07, la * 0.82);
      }
      final Paint tinta = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = an * 0.012
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF1C2A6B);
      Offset? punta;
      for (final ui.PathMetric m in firma.computeMetrics()) {
        canvas.drawPath(m.extractPath(0, m.length * f), tinta);
        punta = m.getTangentForOffset(m.length * f)?.position ?? punta;
      }
      // La pluma que va escribiendo, y se levanta al acabar.
      if (punta != null) {
        final double fuera = _suave(e._golpe - 0.1, e._golpe + 0.5, t);
        final Offset p = punta + Offset(an * 0.4 * fuera, -la * 0.2 * fuera);
        final double largo = an * 0.42;
        canvas.save();
        canvas.translate(p.dx, p.dy);
        canvas.rotate(-0.95 + 0.04 * sin(t * 30) * (1 - fuera));
        final Path pluma = Path()
          ..moveTo(0, 0)
          ..lineTo(largo * 0.14, -largo * 0.045)
          ..lineTo(largo, -largo * 0.055)
          ..lineTo(largo, largo * 0.055)
          ..lineTo(largo * 0.14, largo * 0.045)
          ..close();
        canvas.drawPath(pluma, Paint()..color = const Color(0xFF17121A));
        canvas.drawRect(Rect.fromLTWH(largo * 0.14, -largo * 0.05, largo * 0.06, largo * 0.1), Paint()..color = Marca.oro);
        canvas.drawRect(Rect.fromLTWH(largo * 0.74, -largo * 0.056, largo * 0.04, largo * 0.112), Paint()..color = Marca.oro);
        canvas.restore();
      }
    }
    canvas.restore();
  }

  void _retirada(Canvas canvas, Size s, double t, double piso, double alto) {
    // Se va andando hacia la luz de la puerta.
    final double va = _suave(0.6, e._dura, t);
    final Offset puerta = Offset(s.width * 0.8, piso - alto * 0.45);
    _sol(canvas, puerta, t * 0.4, 0.55 * _suave(0.3, 1.6, t));
    _brillo(canvas, puerta, s.width * 0.42, alto * 0.85, 0xFFFFE9B0, 0.7);
    final double x = s.width * (0.24 + 0.5 * va);
    final double k = 1 - 0.34 * va;
    if (e._pasos.isNotEmpty) {
      // La sombra larga que deja hacia atrás.
      _brillo(canvas, Offset(x - alto * 0.4 * va, piso - alto * 0.08 * va), alto * (0.2 + 0.45 * va), alto * 0.03, 0xFF000000, 0.55);
      _pon(canvas, e._pasos[(t * 9).floor() % e._pasos.length], Offset(x, piso - alto * 0.1 * va), alto * k,
          luz: 1 - 0.8 * va, contra: const Color(0x99FFE9B0), sombra: 0);
    }
    // Los guantes, que suelta y se quedan en la lona.
    final double cae = _suave(0.7, 1.35, t);
    if (cae <= 0) return;
    final double arriba = (1 - cae * cae) * alto * 0.42;
    _guante(canvas, Offset(s.width * 0.3, piso - 6 - arriba), alto * 0.09, -0.3 - (1 - cae) * 1.4, false);
    _guante(canvas, Offset(s.width * 0.41, piso - 4 - arriba * 0.8), alto * 0.09, 0.5 + (1 - cae) * 1.1, true);
  }

  void _regreso(Canvas canvas, Size s, double t, double piso, double alto) {
    final double w = s.width;
    final Offset puerta = Offset(w * 0.82, piso - alto * 0.45);
    _brillo(canvas, puerta, w * 0.4, alto * 0.85, 0xFFFF8A3D, 0.55);
    _humo(canvas, s, t, piso - alto * 0.2, _suave(0.2, 1.0, t));
    final double viene = _suave(0.3, e._golpe - 0.1, t);
    final double x = w * (0.95 - 0.45 * viene);
    // Los guantes que dejaste, esperando donde los dejaste.
    final double coge = _suave(e._golpe - 0.5, e._golpe - 0.1, t);
    if (coge < 1) {
      final Offset a = Offset(w * 0.44, piso - 5), b = Offset(w * 0.55, piso - 3);
      final Offset manos = Offset(w * 0.5, piso - alto * 0.6);
      _guante(canvas, Offset.lerp(a, manos, coge)!, alto * 0.09 * (1 - 0.5 * coge), -0.3, false);
      _guante(canvas, Offset.lerp(b, manos, coge)!, alto * 0.09 * (1 - 0.5 * coge), 0.5, true);
    }
    if (t < e._golpe) {
      if (e._pasos.isNotEmpty) {
        _pon(canvas, e._pasos[(t * 11).floor() % e._pasos.length], Offset(x, piso), alto * (0.85 + 0.15 * viene),
            luz: 0.1 + 0.6 * viene, espejo: true, contra: const Color(0xCCFF8A3D));
      }
    } else {
      _sol(canvas, Offset(w * 0.5, piso - alto * 0.6), t, _suave(e._golpe, e._golpe + 0.5, t));
      _pon(canvas, e._quieto, Offset(w * 0.5, piso), alto * (1 + 0.1 * _suave(e._golpe, e._dura, t)) * (1 + 0.012 * sin(t * 7)),
          contra: const Color(0xB3FFC866));
    }
  }

  /// Un guante de MMA, visto de lado.
  void _guante(Canvas canvas, Offset p, double r, double giro, bool espejo) {
    canvas.save();
    canvas.translate(p.dx, p.dy);
    canvas.rotate(giro);
    if (espejo) canvas.scale(-1, 1);
    final Paint cuero = Paint()..color = const Color(0xFF9E1B24);
    final Paint tinta = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.13
      ..color = Marca.tinta;
    final Path mano = Path()
      ..addOval(Rect.fromCircle(center: Offset(r * 0.25, 0), radius: r * 0.78))
      ..addOval(Rect.fromCircle(center: Offset(r * 0.05, r * 0.58), radius: r * 0.34));
    canvas.drawPath(mano, tinta);
    canvas.drawPath(mano, cuero);
    canvas.drawRect(Rect.fromLTWH(-r * 1.02, -r * 0.52, r * 0.62, r * 1.04), Paint()..color = const Color(0xFF1C1214));
    canvas.drawRect(Rect.fromLTWH(-r * 0.86, -r * 0.52, r * 0.16, r * 1.04), Paint()..color = Marca.oro);
    canvas.drawCircle(Offset(r * 0.45, -r * 0.3), r * 0.16, Paint()..color = const Color(0x55FFFFFF));
    canvas.restore();
  }

  /// El local de tu gimnasio: la fachada ya está en el fondo; aquí, el rótulo,
  /// la puerta, lo de dentro y la cinta.
  void _gimnasio(Canvas canvas, Size s, double t, double piso, double alto) {
    final double w = s.width;
    final double arriba = piso - alto * 1.25;
    // El rótulo, que se enciende a trompicones.
    final bool luce = t > 1.9 || (t > 1.2 && sin(t * 47) > 0.2);
    final Rect rotulo = Rect.fromLTRB(w * 0.15, arriba + alto * 0.07, w * 0.85, arriba + alto * 0.25);
    if (luce) _brillo(canvas, rotulo.center, w * 0.55, alto * 0.24, 0xFFFF6A2B, 0.55);
    canvas.drawRect(rotulo, Paint()..color = luce ? Marca.fuego : const Color(0xFF4A2A22));
    canvas.drawRect(rotulo.deflate(4), Paint()..color = luce ? Marca.oro : const Color(0xFF5A3A22));
    final TextPainter nombre = _letra(0, e.c.detalle.toUpperCase(), rotulo.height * 0.5, Marca.tinta);
    if (luce) {
      final double k = min(1.0, (rotulo.width - 16) / max(1.0, nombre.width));
      canvas.save();
      canvas.translate(rotulo.center.dx, rotulo.center.dy);
      canvas.scale(k);
      nombre.paint(canvas, Offset(-nombre.width / 2, -nombre.height / 2));
      canvas.restore();
    }
    // Dos ventanas a los lados de la puerta.
    final Paint ventana = Paint()..color = luce ? const Color(0xFFFFC866) : const Color(0xFF2A1418);
    for (final double x in [0.095, 0.835]) {
      for (int i = 0; i < 3; i++) {
        canvas.drawRect(Rect.fromLTWH(w * x, arriba + alto * (0.42 + 0.24 * i), w * 0.07, alto * 0.14), ventana);
      }
    }
    // La puerta, lo de dentro y el cierre metálico que sube.
    final Rect puerta = Rect.fromLTRB(w * 0.19, arriba + alto * 0.34, w * 0.81, piso);
    canvas.drawRect(puerta, Paint()..color = const Color(0xFFFFC866));
    canvas.save();
    canvas.clipRect(puerta);
    _brillo(canvas, Offset(puerta.center.dx, puerta.top), puerta.width * 0.6, puerta.height * 0.5, 0xFFFFFFFF, 0.55);
    // El saco, meciéndose.
    final double a = 0.09 * sin(t * 2.6);
    canvas.save();
    canvas.translate(puerta.left + puerta.width * 0.8, puerta.top);
    canvas.rotate(a);
    canvas.drawRect(Rect.fromLTWH(-1.5, 0, 3, puerta.height * 0.2), Paint()..color = const Color(0xFF301418));
    canvas.drawRect(Rect.fromLTWH(-puerta.width * 0.09, puerta.height * 0.2, puerta.width * 0.18, puerta.height * 0.46),
        Paint()..color = const Color(0xFF7A1620));
    canvas.drawRect(Rect.fromLTWH(-puerta.width * 0.09, puerta.height * 0.3, puerta.width * 0.18, puerta.height * 0.04),
        Paint()..color = const Color(0xFFF6EFE0));
    canvas.restore();
    canvas.drawRect(Rect.fromLTWH(puerta.left, piso - puerta.height * 0.07, puerta.width, puerta.height * 0.07),
        Paint()..color = const Color(0xFF3A4A8A));
    _pon(canvas, e._quieto, Offset(w * 0.45, piso - 2), puerta.height * 0.9);
    final double sube = Curves.easeInOutCubic.transform(_suave(0.7, e._golpe, t));
    final double borde = puerta.bottom - puerta.height * sube;
    canvas.drawRect(Rect.fromLTRB(puerta.left, puerta.top, puerta.right, borde), Paint()..color = const Color(0xFF6A6F78));
    final Paint junta = Paint()..color = const Color(0xFF454A52);
    for (double y = borde - 4; y > puerta.top; y -= puerta.height * 0.09) {
      canvas.drawRect(Rect.fromLTWH(puerta.left, y, puerta.width, 3), junta);
    }
    canvas.restore();
    canvas.drawRect(
        puerta.inflate(3),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..color = const Color(0xFF120508));
    // La luz que sale a la acera.
    _brillo(canvas, Offset(w * 0.5, piso + 8), w * 0.5, alto * 0.09, 0xFFFFC866, 0.75 * sube);
    // La cinta de inauguración, que se corta con el golpe.
    final double y = piso - puerta.height * 0.3;
    final double cae = _suave(e._golpe, e._golpe + 0.6, t);
    final Paint cinta = Paint()..color = Marca.fuego;
    for (final int lado in [-1, 1]) {
      canvas.save();
      canvas.translate(lado < 0 ? puerta.left : puerta.right, y);
      canvas.rotate(-lado * cae * 1.35);
      canvas.drawRect(Rect.fromLTWH(lado < 0 ? 0 : -puerta.width / 2, -w * 0.012, puerta.width / 2, w * 0.024), cinta);
      canvas.restore();
    }
    if (t < e._golpe) _estrella(canvas, Offset(w * 0.5, y), w * 0.03 * (1 + 0.3 * sin(t * 9)));
  }

  void _pupilo(Canvas canvas, Size s, double t, double piso, double alto) {
    final double w = s.width;
    final double golpe = e._golpe;
    final double zoom = 1 + 0.07 * _suave(golpe, e._dura, t);
    final Offset pies = Offset(w * 0.6, piso);
    _sol(canvas, Offset(w * 0.6, piso - alto * 0.75), t, _suave(0.2, 1.3, t));
    // Tú, mirando desde un lado.
    _pon(canvas, e._quieto, Offset(w * (-0.1 + 0.32 * Curves.easeOutCubic.transform(_suave(0.4, 1.4, t))), piso + 4), alto * 0.86,
        luz: 0.75, contra: const Color(0x66FFC866));
    final LuchadorDeCine? l = e._otro;
    if (l == null) return;
    _pon(canvas, l, pies, alto * zoom, luz: _suave(0.3, golpe, t), contra: const Color(0xB3FFC866));
    final ui.Image? cinto = e._pieza;
    if (cinto == null) return;
    final Offset entre = _enPantalla(l, Offset.lerp(l.manoD, l.manoT, 0.5)!, pies, alto * zoom);
    final double ancho = alto * zoom * 0.66;
    final double largo = ancho * cinto.height / cinto.width;
    final double cae = _suave(0.6, golpe, t);
    final Offset centro = Offset(entre.dx, -largo + (entre.dy - largo * 0.34 + largo) * cae * cae + 3 * sin(t * 5));
    _pieza(canvas, cinto, centro, ancho, giro: (1 - cae) * 0.5);
    _barrido(canvas, cinto, centro, ancho, ((t - golpe - 0.3) % 2.2) / 0.75);
  }

  void _heredero(Canvas canvas, Size s, double t, double piso, double alto) {
    final double w = s.width;
    final double golpe = e._golpe;
    final double viene = Curves.easeOutCubic.transform(_suave(0.8, golpe, t));
    _brillo(canvas, Offset(w * 0.68, piso - alto * 0.55), w * 0.45, alto * 0.8, 0xFFFFC866, 0.4 * viene);
    _sol(canvas, Offset(w * 0.68, piso - alto * 0.55), t, 0.8 * _suave(golpe, golpe + 0.8, t));
    // Tú, y delante lo que le pasas.
    _pon(canvas, e._quieto, Offset(w * 0.24, piso), alto * 0.94, luz: 1 - 0.4 * viene, contra: const Color(0x66FFC866));
    _pon(canvas, e._otro, Offset(w * (1.25 - 0.55 * viene), piso + 6),
        alto * 0.82 * (1 + 0.012 * sin(t * 7)), espejo: false, luz: viene, contra: const Color(0xCCFFC866));
    final double pasa = Curves.easeInOutCubic.transform(_suave(0.5, golpe, t));
    if (pasa > 0 && pasa < 1) {
      final Offset a = Offset(w * 0.3, piso - alto * 0.55), b = Offset(w * 0.68, piso - alto * 0.5);
      final Offset p = Offset.lerp(a, b, pasa)! - Offset(0, sin(pasa * pi) * alto * 0.4);
      _brillo(canvas, p, alto * 0.16, alto * 0.16, 0xFFFFE9A8, 0.7);
      _guante(canvas, p, alto * 0.07, pasa * 2 * pi, false);
    }
    if (t > golpe) {
      final double k = t - golpe;
      _estrella(canvas, Offset(w * 0.68, piso - alto * 1.02), alto * 0.1 * (k < 0.6 ? sin(k / 0.6 * pi) : 0));
    }
  }

  /// Lo que hace de oro una figura: la luz de la foto, en dorados.
  static const ColorFilter _oroDeEstatua = ColorFilter.matrix(<double>[
    0.45, 0.89, 0.17, 0, 45, //
    0.34, 0.67, 0.13, 0, 25, //
    0.12, 0.24, 0.05, 0, 0, //
    0, 0, 0, 1, 0,
  ]);

  /// Tu estatua en el salón de la fama: sube el pedestal, cae la figura de oro y
  /// una luz la recorre.
  void _estatua(Canvas canvas, Size s, double t, double piso, double alto) {
    final double w = s.width, h = s.height;
    final double golpe = e._golpe;
    final double sube = Curves.easeOutCubic.transform(_suave(0.1, golpe - 0.6, t));
    final double base = piso + h * 0.012;
    final double tapa = base - h * 0.1 * sube;
    _sol(canvas, Offset(w * 0.5, tapa - alto * 0.55), t, _suave(golpe - 0.3, golpe + 0.9, t));
    final double cae = Curves.easeInCubic.transform(_suave(golpe - 0.55, golpe, t));
    if (t > golpe - 0.55) {
      _pon(canvas, e._quieto, Offset(w * 0.5, tapa - (1 - cae) * h * 0.55), alto * 0.9,
          tinte: _oroDeEstatua, contra: const Color(0x99FFE9A8), sombra: cae);
    }
    // El pedestal, con su canto y su placa.
    canvas.drawRect(Rect.fromLTRB(w * 0.24, tapa, w * 0.76, base), Paint()..color = const Color(0xFF3A2410));
    canvas.drawRect(Rect.fromLTRB(w * 0.24, tapa, w * 0.3, base), Paint()..color = const Color(0xFF54361A));
    canvas.drawRect(Rect.fromLTRB(w * 0.21, tapa - h * 0.007, w * 0.79, tapa + h * 0.007), Paint()..color = Marca.oro);
    canvas.drawRect(Rect.fromLTRB(w * 0.21, base - h * 0.004, w * 0.79, base + h * 0.01), Paint()..color = const Color(0xFFB8860B));
    final double grabado = _suave(golpe + 0.2, golpe + 0.8, t);
    if (sube > 0.95) {
      final Rect placa = Rect.fromCenter(center: Offset(w * 0.5, (tapa + base) / 2), width: w * 0.3, height: h * 0.044);
      canvas.drawRect(placa, Paint()..color = const Color(0xFFE2AE3A));
      for (int i = 0; i < 3; i++) {
        _estrella(canvas, Offset(w * (0.42 + 0.08 * i), placa.center.dy),
            h * 0.012 * _suave(golpe + 0.2 + i * 0.15, golpe + 0.5 + i * 0.15, t), const Color(0xFF5A3A08));
      }
    }
    // La luz que la recorre y los destellos.
    if (grabado > 0) {
      final double q = ((t - golpe - 0.3) % 2.0) / 0.9;
      if (q >= 0 && q < 1) {
        _brillo(canvas, Offset(w * 0.5 + w * 0.1 * (q - 0.5), tapa - alto * 0.9 * (1 - q)), alto * 0.3, alto * 0.07,
            0xFFFFF6D8, 0.55 * sin(q * pi));
      }
      for (int i = 0; i < 3; i++) {
        final double p = ((t + i * 0.53) % 1.6) / 0.5;
        if (p < 1) {
          _estrella(canvas, Offset(w * (0.34 + 0.32 * _azar(i, 91)), tapa - alto * (0.15 + 0.7 * _azar(i, 92))),
              h * 0.018 * sin(p * pi), const Color(0xFFFFF6D8));
        }
      }
    }
  }

  void _rico(Canvas canvas, Size s, double t, double piso, double alto) {
    final double w = s.width;
    final double golpe = e._golpe;
    _sol(canvas, Offset(w * 0.5, piso - alto * 0.75), t, _suave(0.3, 1.4, t));
    // Las pilas de monedas, que crecen a los lados.
    final Paint oro = Paint()..color = const Color(0xFFE2AE3A);
    final Paint canto = Paint()..color = const Color(0xFF8A5E12);
    const List<double> xs = [0.08, 0.2, 0.32, 0.68, 0.8, 0.92];
    const List<int> cuantas = [7, 12, 8, 9, 14, 6];
    for (int i = 0; i < xs.length; i++) {
      final int n = (cuantas[i] * _suave(0.2 + i * 0.1, golpe + 0.6 + i * 0.1, t)).floor();
      for (int k = 0; k < n; k++) {
        final Offset o = Offset(w * xs[i] + (k.isEven ? 1.5 : -1.5), piso + 6 - k * s.height * 0.011);
        final Rect r = Rect.fromCenter(center: o, width: w * 0.1, height: s.height * 0.016);
        canvas.drawOval(r.shift(Offset(0, s.height * 0.005)), canto);
        canvas.drawOval(r, oro);
      }
    }
    final Offset pies = Offset(w * 0.5, piso);
    final double zoom = 1 + 0.06 * _suave(golpe, e._dura, t);
    _pon(canvas, e._quieto, pies, alto * zoom, luz: _suave(0.2, 1.0, t), contra: const Color(0xCCFFC21F));
    // La corona, que cae sobre la cabeza.
    final double cae = _suave(0.5, golpe, t);
    final double an = alto * 0.2;
    final double destino = piso - alto * zoom * 1.0;
    final Offset o = Offset(w * 0.5, -an + (destino + an) * cae * cae + (t > golpe ? 2 * sin(t * 4) : 0));
    canvas.save();
    canvas.translate(o.dx, o.dy);
    canvas.rotate((1 - cae) * -0.6);
    final Path corona = Path()
      ..moveTo(-an / 2, an * 0.2)
      ..lineTo(-an * 0.56, -an * 0.32)
      ..lineTo(-an * 0.26, -an * 0.06)
      ..lineTo(0, -an * 0.46)
      ..lineTo(an * 0.26, -an * 0.06)
      ..lineTo(an * 0.56, -an * 0.32)
      ..lineTo(an / 2, an * 0.2)
      ..close();
    canvas.drawPath(corona, Paint()..color = Marca.oro);
    canvas.drawRect(Rect.fromLTWH(-an / 2, an * 0.2, an, an * 0.13), Paint()..color = Marca.oroHondo);
    for (int i = -1; i <= 1; i++) {
      canvas.drawCircle(Offset(i * an * 0.24, an * 0.06), an * 0.055, Paint()..color = i == 0 ? Marca.fuego : const Color(0xFF3D7BD9));
    }
    canvas.restore();
    if (t > golpe) _estrella(canvas, o + Offset(an * 0.3, -an * 0.3), an * 0.35 * (0.5 + 0.5 * sin(t * 5)).abs());
  }

  void _anillos(Canvas canvas, Size s, double t) {
    final double r = s.width * 0.17;
    final double junta = Curves.easeOutBack.transform(_suave(0.4, e._golpe, t));
    final Offset centro = Offset(s.width * 0.5, s.height * 0.44 + 6 * sin(t * 2.4));
    _sol(canvas, centro, t * 0.5, 0.6 * _suave(e._golpe - 0.3, e._golpe + 0.8, t));
    _brillo(canvas, centro, r * 2.6, r * 2.2, 0xFFFFE3A0, 0.35 * junta.clamp(0.0, 1.0));
    for (final int lado in [-1, 1]) {
      final Offset o = centro + Offset(lado * (r * 0.62 + (1 - junta) * s.width * 0.5), lado * r * 0.12);
      final Paint oro = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.17
        ..color = const Color(0xFFE2AE3A);
      canvas.drawCircle(
          o,
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * 0.24
            ..color = const Color(0xFF7A4E0C));
      canvas.drawCircle(o, r, oro);
      canvas.drawArc(Rect.fromCircle(center: o, radius: r), -2.4 + 0.3 * sin(t * 1.7), 1.0, false,
          oro..color = const Color(0xFFFFF1B8));
      // El reflejo que corre por el aro.
      final double a = t * 1.6 * lado;
      _estrella(canvas, o + Offset(cos(a), sin(a)) * r, r * 0.16 * _suave(e._golpe, e._golpe + 0.5, t));
    }
    final double k = t - e._golpe;
    if (k > 0) _estrella(canvas, centro + Offset(0, -r * 0.82), r * 0.55 * (k < 0.5 ? sin(k * pi) : 0.25 + 0.1 * sin(t * 6)));
    // Corazones que suben.
    if (k > 0) {
      for (int i = 0; i < 12; i++) {
        final double p = ((k * (0.16 + 0.1 * _azar(i, 71))) + _azar(i, 72)) % 1;
        final double x = s.width * (0.12 + 0.76 * _azar(i, 73)) + sin(t * 1.4 + i) * 12;
        final double y = s.height * (0.78 - 0.55 * p);
        canvas.save();
        canvas.translate(x, y);
        canvas.scale(s.width * (0.012 + 0.018 * _azar(i, 74)));
        canvas.drawPath(
            _corazonUno,
            Paint()
              ..color = (i.isEven ? const Color(0xFFE8486A) : const Color(0xFFF7C9D4))
                  .withValues(alpha: 0.85 * sin(p * pi) * _suave(0, 0.6, k)));
        canvas.restore();
      }
    }
  }

  /// El móvil de la cuna: gira despacio con dos guantes pequeños, una estrella,
  /// una luna y un corazón.
  void _movil(Canvas canvas, Size s, double t) {
    final Offset clavo = Offset(s.width * 0.5, s.height * 0.2);
    final double baja = Curves.easeOutBack.transform(_suave(0.2, e._golpe, t));
    final double barra = s.width * 0.32 * baja;
    final Paint cordon = Paint()
      ..color = const Color(0xFFF6EFE0)
      ..strokeWidth = 2.2;
    final double centroY = clavo.dy + s.height * 0.07 * baja;
    canvas.drawLine(Offset(clavo.dx, 0), Offset(clavo.dx, centroY), cordon);
    _brillo(canvas, Offset(clavo.dx, centroY + s.height * 0.12), s.width * 0.5, s.height * 0.2, 0xFFFFE3A0, 0.3);
    const int n = 5;
    final double giro = t * 0.75;
    // Primero lo que queda detrás.
    final List<int> orden = [0, 1, 2, 3, 4]..sort((a, b) => sin(giro + a * 2 * pi / n).compareTo(sin(giro + b * 2 * pi / n)));
    for (final int i in orden) {
      final double a = giro + i * 2 * pi / n;
      final double fondo = sin(a);
      final double esc = 0.82 + 0.18 * fondo;
      final Offset arriba = Offset(clavo.dx + cos(a) * barra, centroY + fondo * s.height * 0.018);
      final double largo = s.height * (0.09 + 0.035 * (i % 3)) * baja;
      final double vaiven = 0.08 * sin(t * 2.2 + i);
      final Offset fin = arriba + Offset(sin(vaiven), cos(vaiven)) * largo;
      canvas.drawLine(Offset(clavo.dx, centroY), arriba, cordon);
      canvas.drawLine(arriba, fin, cordon);
      final double r = s.width * 0.065 * esc;
      final Offset o = fin + Offset(0, r);
      switch (i) {
        case 0 || 3:
          _guante(canvas, o, r, pi / 2 - vaiven, i == 3);
        case 1:
          _estrella(canvas, o, r * 1.35, Marca.oro);
        case 2:
          canvas.save();
          canvas.translate(o.dx, o.dy);
          canvas.scale(r);
          canvas.drawPath(_lunaUna, Paint()..color = const Color(0xFFFFF3C4));
          canvas.restore();
        default:
          canvas.save();
          canvas.translate(o.dx, o.dy);
          canvas.scale(r);
          canvas.drawPath(_corazonUno, Paint()..color = const Color(0xFFE8486A));
          canvas.restore();
      }
    }
    canvas.drawCircle(Offset(clavo.dx, centroY), 6, Paint()..color = Marca.oro);
  }

  // ── Las partículas, todas en una malla ──

  void _cuad(double x, double y, double ax, double ay, double bx, double by, int color) {
    if (_n >= _max) return;
    final int i = _n * 12;
    _xy[i] = x - ax;
    _xy[i + 1] = y - ay;
    _xy[i + 2] = x + bx;
    _xy[i + 3] = y + by;
    _xy[i + 4] = x + ax;
    _xy[i + 5] = y + ay;
    _xy[i + 6] = x - ax;
    _xy[i + 7] = y - ay;
    _xy[i + 8] = x + ax;
    _xy[i + 9] = y + ay;
    _xy[i + 10] = x - bx;
    _xy[i + 11] = y - by;
    _col.fillRange(_n * 6, _n * 6 + 6, color);
    _n++;
  }

  /// Una chispa: un rombo estirado en la dirección en la que va.
  void _chispa(Offset p, double angulo, double largo, double ancho, int color) {
    final double cx = cos(angulo), cy = sin(angulo);
    _cuad(p.dx, p.dy, cx * largo / 2, cy * largo / 2, -cy * ancho, cx * ancho, color);
  }

  /// Fuegos artificiales: cada [cada] segundos revienta uno arriba.
  void _fuegos(Size s, double desde) {
    const List<double> cuando = [0.15, 0.75, 1.45, 2.4, 3.4, 4.6, 5.8, 7.0];
    for (int b = 0; b < cuando.length; b++) {
      final double a = desde - cuando[b];
      if (a <= 0 || a >= 1.2) continue;
      final Offset centro = Offset(s.width * (0.16 + 0.68 * _azar(b, 81)), s.height * (0.14 + 0.2 * _azar(b, 82)));
      final int color = _colores[b % _colores.length];
      final double r = s.width * (0.22 + 0.14 * _azar(b, 83)) * (1 - exp(-a * 3.4));
      final int alfa = (255 * (1 - a / 1.2)).round().clamp(0, 255);
      for (int i = 0; i < 34; i++) {
        final double ang = i * 2 * pi / 34 + _azar(b * 40 + i, 84) * 0.2;
        final double lejos = r * (i.isEven ? 1.0 : 0.66);
        final Offset p = centro + Offset(cos(ang) * lejos, sin(ang) * lejos + a * a * s.height * 0.045);
        _chispa(p, ang, 14 * (1 - a / 1.2) + 2, 1.8, (alfa << 24) | (color & 0x00FFFFFF));
      }
    }
  }

  /// Dos surtidores de fuego a los lados de la pasarela.
  void _pirotecnia(Size s, double desde, double piso) {
    if (desde <= 0 || desde > 1.9) return;
    for (int i = 0; i < 90; i++) {
      final double nace = _azar(i, 91) * 1.1;
      final double a = desde - nace;
      if (a <= 0 || a > 0.7) continue;
      final double vx = (_azar(i, 92) - 0.5) * s.width * 0.22;
      final double vy = -s.height * (0.55 + 0.3 * _azar(i, 93));
      final double g = s.height * 0.9;
      final double x = s.width * (i.isEven ? 0.07 : 0.93) + vx * a;
      final double y = piso + s.height * 0.05 + vy * a + g * a * a / 2;
      final double ang = atan2(vy + g * a, vx);
      final int alfa = (255 * (1 - a / 0.7)).round().clamp(0, 255);
      _chispa(Offset(x, y), ang, 18 * (1 - a) + 3, 2.2, (alfa << 24) | (i % 3 == 0 ? 0x00FFF3A6 : 0x00FF8A2B));
    }
  }

  /// El confeti del que gana, las brasas de la salida, los pétalos de la boda,
  /// los billetes y las motas de la despedida: todo en una sola malla.
  void _particulas(Canvas canvas, Size s, double t, Cine c) {
    final double desde = t - e._golpe;
    final bool celebra = esCineDeTitulo(c.tipo) || c.tipo == TipoDeCine.pupilo || c.tipo == TipoDeCine.salon;
    final bool papel = celebra || c.tipo == TipoDeCine.boda || c.tipo == TipoDeCine.gimnasio;
    if (papel && desde > 0) {
      final bool boda = c.tipo == TipoDeCine.boda;
      final int cuantos = c.tipo == TipoDeCine.gimnasio || boda ? 80 : 150;
      final double frena = 1 - exp(-desde * 2.2);
      for (int i = 0; i < cuantos; i++) {
        double x, y;
        if (i.isEven && !boda) {
          // Los que revientan desde el centro.
          final double a = -pi / 2 + (_azar(i, 1) - 0.5) * 2.6;
          final double v = s.width * (0.5 + _azar(i, 2) * 1.1) / 2.2;
          x = s.width * 0.5 + cos(a) * v * frena;
          y = s.height * 0.36 + sin(a) * v * frena + s.height * (0.08 + 0.1 * _azar(i, 3)) * (desde - frena / 2.2);
          if (y > s.height + 20) continue;
        } else {
          // Los que caen del techo, sin parar.
          x = s.width * _azar(i, 1);
          y = ((desde * s.height * (0.12 + 0.14 * _azar(i, 3)) + s.height * _azar(i, 2)) % (s.height * 1.15)) - s.height * 0.1;
        }
        x += sin(t * (2 + 2 * _azar(i, 4)) + i) * 9;
        final double giro = t * (3 + 5 * _azar(i, 5)) + i;
        final double tam = (boda ? 6.0 : 4.5) + 3 * _azar(i, 6);
        // Girando sobre sí mismo, se ve más o menos ancho.
        final double cara = cos(giro * 1.3).abs() * 0.8 + 0.2;
        final int color = boda ? (i % 3 == 0 ? 0xFFF7C9D4 : 0xFFFFFFFF) : _colores[i % _colores.length];
        _cuad(x, y, cos(giro) * tam, sin(giro) * tam, -sin(giro) * tam * 0.55 * cara, cos(giro) * tam * 0.55 * cara, color);
      }
    }
    // La lluvia de billetes.
    if (c.tipo == TipoDeCine.rico && desde > -0.6) {
      for (int i = 0; i < 70; i++) {
        final double y = (((desde + 0.6) * s.height * (0.14 + 0.12 * _azar(i, 3)) - s.height * _azar(i, 2)));
        if (y < -30) continue;
        final double yy = y % (s.height * 1.1) - s.height * 0.05;
        final double x = s.width * _azar(i, 1) + sin(t * (1.4 + _azar(i, 4)) + i) * 18;
        final double giro = sin(t * (1.2 + _azar(i, 5)) + i) * 0.9;
        final double cara = 0.25 + 0.75 * cos(t * (2 + 2 * _azar(i, 6)) + i).abs();
        final double a = s.width * 0.032, b = s.width * 0.016 * cara;
        final double cg = cos(giro), sg = sin(giro);
        // Cuatro esquinas de un rectángulo, en dos triángulos.
        _billete(x, yy, cg * a, sg * a, -sg * b, cg * b, i % 4 == 0 ? 0xFF9ED29A : 0xFF4E9E5C);
        _billete(x, yy, cg * a * 0.3, sg * a * 0.3, -sg * b * 0.55, cg * b * 0.55, 0xFFDFF0C8);
      }
    }
    if (celebra || c.tipo == TipoDeCine.oro) _fuegos(s, desde);
    if (c.tipo == TipoDeCine.salida && !(e._hayCaraACara && t > _kCaraACara)) _pirotecnia(s, desde, s.height * 0.76);
    // Motas que suben: brasas en la salida, polvo de luz en lo demás.
    final bool brasas = c.tipo == TipoDeCine.salida ||
        c.tipo == TipoDeCine.retirada ||
        c.tipo == TipoDeCine.regreso ||
        c.tipo == TipoDeCine.heredero ||
        c.tipo == TipoDeCine.hijo;
    if (brasas) {
      final bool naranja = c.tipo == TipoDeCine.salida || c.tipo == TipoDeCine.regreso;
      for (int i = 0; i < 40; i++) {
        final double p = (t * (0.07 + 0.12 * _azar(i, 2)) + _azar(i, 3)) % 1;
        final double x = s.width * _azar(i, 1) + sin(t * 1.6 + i) * 14;
        final double y = s.height * (0.9 - 0.75 * p);
        final double r = (1.4 + 2.6 * _azar(i, 4)) * sin(p * pi);
        final int alfa = (220 * sin(p * pi)).round().clamp(0, 255) << 24;
        _cuad(x, y, r, 0, 0, r, alfa | (naranja ? 0x00FFA53D : 0x00FFE9B0));
      }
    }
    if (_n > 0) {
      final ui.Vertices v = ui.Vertices.raw(ui.VertexMode.triangles, Float32List.sublistView(_xy, 0, _n * 12),
          colors: Int32List.sublistView(_col, 0, _n * 6));
      canvas.drawVertices(v, BlendMode.dst, Paint());
      v.dispose();
    }
    // Los flashes de los fotógrafos.
    if (celebra || c.tipo == TipoDeCine.salida || c.tipo == TipoDeCine.debut || c.tipo == TipoDeCine.fichaje || c.tipo == TipoDeCine.oro) {
      for (int i = 0; i < 6; i++) {
        final double cada = 0.7 + _azar(i, 7);
        final double p = (t + _azar(i, 8) * cada) % cada;
        if (p < 0.16) {
          final int vez = ((t + _azar(i, 8) * cada) / cada).floor();
          final Offset o = Offset(s.width * _azar(i + vez * 11, 9), s.height * (0.2 + 0.28 * _azar(i + vez * 7, 10)));
          final double f = sin(p / 0.16 * pi);
          _brillo(canvas, o, 26 * f, 26 * f, 0xFFFFFFFF, 0.6 * f);
          _estrella(canvas, o, 14 * f);
        }
      }
    }
  }

  /// Un rectángulo lleno (un billete), en la malla.
  void _billete(double x, double y, double ax, double ay, double bx, double by, int color) {
    if (_n >= _max) return;
    final int i = _n * 12;
    _xy[i] = x - ax - bx;
    _xy[i + 1] = y - ay - by;
    _xy[i + 2] = x + ax - bx;
    _xy[i + 3] = y + ay - by;
    _xy[i + 4] = x + ax + bx;
    _xy[i + 5] = y + ay + by;
    _xy[i + 6] = x - ax - bx;
    _xy[i + 7] = y - ay - by;
    _xy[i + 8] = x + ax + bx;
    _xy[i + 9] = y + ay + by;
    _xy[i + 10] = x - ax + bx;
    _xy[i + 11] = y - ay + by;
    _col.fillRange(_n * 6, _n * 6 + 6, color);
    _n++;
  }

  @override
  bool shouldRepaint(_Pintor o) => o.e != e;
}
