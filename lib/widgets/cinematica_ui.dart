// Las escenas de los momentos grandes (lib/cinematicas.dart): salir a la
// jaula, ganar o defender un cinturón, el oro, el debut, firmar, retirarte,
// abrir tu gimnasio, casarte y tener un hijo.
//
// Para que vayan fluidas: el fondo es una foto, cada luchador y cada cinturón
// se dibujan una vez como imagen (luego solo se mueven), y el confeti, los
// focos y los destellos van en una sola malla por capa. Un solo reloj. Se
// saltan tocando, y con las animaciones quitadas no salen.
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../app_prefs.dart';
import '../cinematicas.dart';
import '../sfx_service.dart';
import '../theme/app_theme.dart';
import '../theme/marca.dart';
import '../vitrina.dart' show Ambito, TipoDePieza;
import 'cinturon_ui.dart' show dibujarPiezaDeCine;
import 'imagenes_apps.dart';
import 'kit.dart';
import 'portada_ui.dart';
import 'resumen_animado.dart';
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
  TipoDeCine.salida: 4.8,
  TipoDeCine.campeon: 5.6,
  TipoDeCine.interino: 5.6,
  TipoDeCine.retenido: 4.6,
  TipoDeCine.oro: 5.0,
  TipoDeCine.debut: 4.4,
  TipoDeCine.fichaje: 4.4,
  TipoDeCine.retirada: 5.4,
  TipoDeCine.gimnasio: 4.6,
  TipoDeCine.boda: 4.6,
  TipoDeCine.hijo: 4.6,
  TipoDeCine.portada: 1.1,
};

/// El segundo en que cae el golpe (título, sonido y sacudida).
const Map<TipoDeCine, double> _kGolpe = {
  TipoDeCine.salida: 2.7,
  TipoDeCine.campeon: 1.6,
  TipoDeCine.interino: 1.6,
  TipoDeCine.retenido: 0.9,
  TipoDeCine.oro: 1.5,
  TipoDeCine.debut: 2.3,
  TipoDeCine.fichaje: 2.3,
  TipoDeCine.retirada: 1.4,
  TipoDeCine.gimnasio: 2.1,
  TipoDeCine.boda: 1.6,
  TipoDeCine.hijo: 1.4,
  TipoDeCine.portada: 1.1,
};

String _antetitulo(Cine c) => switch (c.tipo) {
      TipoDeCine.salida => c.porTitulo ? 'PELEA POR EL TÍTULO' : 'ESTA NOCHE',
      TipoDeCine.campeon => 'NUEVO CAMPEÓN',
      TipoDeCine.retenido => 'Y SIGUE SIENDO CAMPEÓN',
      TipoDeCine.interino => 'CAMPEÓN INTERINO',
      TipoDeCine.oro => 'MEDALLA DE ORO',
      TipoDeCine.debut => 'DEBUT PROFESIONAL',
      TipoDeCine.fichaje => 'NUEVO CONTRATO',
      TipoDeCine.retirada => 'HASTA SIEMPRE',
      TipoDeCine.gimnasio => 'ABRE SUS PUERTAS',
      TipoDeCine.boda => 'SÍ, QUIERO',
      TipoDeCine.hijo => 'ERES PADRE',
      TipoDeCine.portada => 'EN PORTADA',
    };

class CinematicaScreen extends StatefulWidget {
  const CinematicaScreen(this.cine, {super.key});
  final Cine cine;

  @override
  State<CinematicaScreen> createState() => _CinematicaScreenState();
}

class _CinematicaScreenState extends State<CinematicaScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _reloj = AnimationController(
      vsync: this, duration: Duration(milliseconds: (_dura * 1000).round()));

  Cine get c => widget.cine;
  double get _dura => _kDura[c.tipo]!;
  double get _golpe => _kGolpe[c.tipo]!;
  double get _t => _reloj.value * _dura;

  ui.Image? _fondo;
  LuchadorDeCine? _quieto, _otro;
  final List<LuchadorDeCine> _pasos = [];
  ui.Image? _pieza;
  bool _listo = false, _preparando = false;
  bool _sonoGolpe = false, _sonoInicio = false, _saliendo = false;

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

  Future<void> _preparar() async {
    final Size pantalla = MediaQuery.sizeOf(context);
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    final double alto = min(pantalla.height * 0.46 * dpr, 620);
    final Color esquina = AppTheme.skin.primary;
    // La boda y el hijo van sobre una luz cálida, sin foto.
    if (c.tipo != TipoDeCine.boda && c.tipo != TipoDeCine.hijo) {
      try {
        final (Escena escena, Object clave) = switch (c.tipo) {
          TipoDeCine.debut || TipoDeCine.fichaje => (Escena.firma, c.nombre),
          TipoDeCine.retirada => (Escena.historia, c.nombre),
          TipoDeCine.gimnasio => (Escena.entreno, c.nombre),
          _ => (Escena.pabellon, c.deporte ?? c.detalle),
        };
        final data = await rootBundle.load(rutaDeEscena(escena, clave));
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List(), targetWidth: 896);
        _fondo = (await codec.getNextFrame()).image;
        codec.dispose();
      } catch (_) {
        // Sin foto, el fondo de tinta basta.
      }
    }
    await cargarTexturasDeCine();
    if (!mounted) return;
    LuchadorDeCine dibuja(PoseDeCine p, {double fase = 0}) =>
        dibujarLuchadorDeCine(c.nombre, esquina, p, alto: alto, fase: fase);
    // De uno en uno, para que la pantalla no se quede pillada.
    switch (c.tipo) {
      case TipoDeCine.salida || TipoDeCine.retirada:
        for (int i = 0; i < 10; i++) {
          _pasos.add(dibuja(PoseDeCine.andar, fase: i / 10));
          await Future<void>.delayed(Duration.zero);
          if (!mounted) return;
        }
        if (c.tipo == TipoDeCine.salida) _quieto = dibuja(PoseDeCine.guardia);
      case TipoDeCine.campeon || TipoDeCine.interino:
        _quieto = dibuja(PoseDeCine.guardia);
        _otro = dibuja(PoseDeCine.victoria);
      case TipoDeCine.retenido:
        _quieto = dibuja(PoseDeCine.victoria);
      case TipoDeCine.oro:
        _quieto = dibuja(PoseDeCine.espera);
        _otro = dibuja(PoseDeCine.victoria);
      case TipoDeCine.debut || TipoDeCine.fichaje || TipoDeCine.gimnasio:
        _quieto = dibuja(PoseDeCine.espera);
      case TipoDeCine.boda || TipoDeCine.hijo || TipoDeCine.portada:
        break;
    }
    if (c.tipo == TipoDeCine.campeon || c.tipo == TipoDeCine.retenido || c.tipo == TipoDeCine.interino) {
      _pieza = dibujarPiezaDeCine(
        tipo: TipoDePieza.cinturon,
        ambito: c.tipo == TipoDeCine.interino ? Ambito.interino : Ambito.mundial,
        ancho: alto * 0.95,
        org: c.org,
        siglas: c.siglas,
        peso: c.peso,
      );
    } else if (c.tipo == TipoDeCine.oro) {
      _pieza = dibujarPiezaDeCine(tipo: TipoDePieza.medalla, ambito: Ambito.mundial, ancho: alto * 0.3);
    }
    if (!mounted) return;
    setState(() => _listo = true);
    _reloj.forward();
  }

  void _suena() {
    if (!_sonoInicio && _reloj.value > 0) {
      _sonoInicio = true;
      if (c.tipo == TipoDeCine.salida || esCineDeTitulo(c.tipo)) sfx(Sfx.crowd);
    }
    if (!_sonoGolpe && _t >= _golpe) {
      _sonoGolpe = true;
      sfx(switch (c.tipo) {
        TipoDeCine.salida => Sfx.bell,
        TipoDeCine.boda || TipoDeCine.hijo || TipoDeCine.retirada => Sfx.success,
        _ => Sfx.impact,
      });
      if (c.tipo == TipoDeCine.retirada || c.tipo == TipoDeCine.boda || c.tipo == TipoDeCine.hijo) {
        Haptics.seleccion();
      } else {
        Haptics.confirma();
      }
    }
  }

  void _salir() {
    if (_saliendo || !mounted) return;
    _saliendo = true;
    Navigator.of(context, rootNavigator: true).pop();
  }

  void _toca() {
    // La salida a la jaula se salta entera; las demás van primero al final.
    if (c.tipo == TipoDeCine.salida || !_listo || _reloj.value >= 0.98) {
      _salir();
    } else {
      _reloj.value = 1;
    }
  }

  @override
  void dispose() {
    _reloj.dispose();
    _fondo?.dispose();
    _quieto?.dispose();
    _otro?.dispose();
    for (final p in _pasos) {
      p.dispose();
    }
    _pieza?.dispose();
    super.dispose();
  }

  /// Un rótulo que entra de golpe en [desde].
  Widget _golpeado(double desde, Widget child, {double grande = 2.2}) => AnimatedBuilder(
        animation: _reloj,
        child: RepaintBoundary(child: child),
        builder: (_, hijo) {
          final double k = ((_t - desde) / 0.34).clamp(0.0, 1.0);
          return Visibility(
            visible: k > 0,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: Transform.scale(scale: grande + (1 - grande) * Curves.easeOutBack.transform(k), child: hijo),
          );
        },
      );

  Widget _sombraDeLetra(Widget child) => DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(colors: [Color(0xB3120508), Color(0x00120508)], radius: 0.75),
        ),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), child: child),
      );

  List<Widget> _rotulos(Size s) {
    final double base = _golpe;
    final bool salida = c.tipo == TipoDeCine.salida;
    return [
      Positioned(
        left: 16,
        right: 16,
        top: s.height * 0.07,
        child: Column(children: [
          _golpeado(base, _sombraDeLetra(TituloMarca(_antetitulo(c), size: 30, color: Marca.oro, maxLines: 2))),
          if (salida && c.apodo.isNotEmpty)
            _golpeado(base + 0.3, Tx('«${c.apodo}»', textAlign: TextAlign.center, style: AppTheme.label(color: Colors.white70))),
        ]),
      ),
      Positioned(
        left: 16,
        right: 16,
        bottom: s.height * 0.035,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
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
          if (c.rival.isNotEmpty)
            _golpeado(
                base + 0.75,
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Tx('contra ${c.rival}', textAlign: TextAlign.center, style: AppTheme.display(size: 22)),
                ),
                grande: 1.5),
          if (c.record.isNotEmpty)
            _golpeado(base + 0.9, Tx(c.record, textAlign: TextAlign.center, style: AppTheme.stat(size: 18, color: Marca.oro)), grande: 1.3),
          if (!salida) ...[
            const SizedBox(height: 14),
            _golpeado(
                min(_dura - 0.9, base + 1.4),
                CtaButton(key: const Key('seguirCine'), label: 'Continuar', siguiente: true, onPressed: _salir),
                grande: 1.15),
          ],
        ]),
      ),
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
              : AnimatedBuilder(
                  animation: _reloj,
                  child: Stack(fit: StackFit.expand, children: [
                    RepaintBoundary(child: CustomPaint(painter: _Pintor(this))),
                    ..._rotulos(s),
                  ]),
                  // La sacudida del golpe: solo mueve, no repinta.
                  builder: (_, hijo) {
                    final double k = _t - _golpe;
                    final bool tiembla = k > 0 && k < 0.35 && c.tipo != TipoDeCine.retirada && c.tipo != TipoDeCine.boda && c.tipo != TipoDeCine.hijo;
                    final double a = tiembla ? (1 - k / 0.35) * 7 : 0;
                    return Transform.translate(offset: Offset(a * sin(k * 90), a * cos(k * 71)), child: hijo);
                  },
                ),
        ),
      ),
    );
  }
}

/// Todo lo que se mueve, en un solo lienzo.
class _Pintor extends CustomPainter {
  _Pintor(this.e) : super(repaint: e._reloj);
  final _CinematicaScreenState e;

  static const int _nPapel = 150, _nMotas = 40;
  static final Float32List _xy = Float32List((_nPapel + _nMotas) * 12);
  static final Int32List _col = Int32List((_nPapel + _nMotas) * 6);
  static const List<int> _colores = [0xFFF2C14E, 0xFFFFFFFF, 0xFFE8622C, 0xFFB3202A, 0xFFFFE9A8];

  Size? _para;
  ui.Shader? _velo, _suelo, _calido;
  TextPainter? _nombreDelRotulo;

  static double _azar(int i, int k) {
    final double v = sin(i * 127.1 + k * 311.7) * 43758.5453;
    return v - v.floorToDouble();
  }

  static double _suave(double a, double b, double t) {
    final double k = ((t - a) / (b - a)).clamp(0.0, 1.0);
    return k * k * (3 - 2 * k);
  }

  @override
  void paint(Canvas canvas, Size s) {
    final Cine c = e.c;
    final double t = e._t, w = s.width, h = s.height;
    final double golpe = e._golpe;
    if (_para != s) {
      _para = s;
      _velo = ui.Gradient.linear(Offset.zero, Offset(0, h),
          const [Color(0xE6120508), Color(0x59120508), Color(0x8C120508), Color(0xF2120508)], const [0, 0.34, 0.66, 1]);
      _suelo = ui.Gradient.radial(Offset.zero, 1, const [Color(0x99FFD27A), Color(0x00FFD27A)]);
      _calido = ui.Gradient.radial(Offset(w * 0.5, h * 0.42), h * 0.55,
          const [Color(0xFFB0573E), Color(0xFF5A1F2C), Color(0xFF1B080C)], const [0, 0.45, 1]);
      _nombreDelRotulo = null;
    }

    if (c.tipo == TipoDeCine.boda || c.tipo == TipoDeCine.hijo) {
      canvas.drawRect(Offset.zero & s, Paint()..shader = _calido);
    } else {
      _pintaFondo(canvas, s, t / e._dura);
      canvas.drawRect(Offset.zero & s, Paint()..shader = _velo);
    }
    _focos(canvas, s, t, c);

    final double piso = h * 0.76;
    final double alto = h * 0.40;
    // La luz del suelo.
    canvas.save();
    canvas.translate(w * 0.5, piso);
    canvas.scale(w * 0.55, h * 0.045);
    canvas.drawCircle(Offset.zero, 1, Paint()..shader = _suelo);
    canvas.restore();

    switch (c.tipo) {
      case TipoDeCine.salida:
        _salida(canvas, s, t, piso, alto);
      case TipoDeCine.campeon || TipoDeCine.interino || TipoDeCine.retenido:
        _cinturonArriba(canvas, s, t, piso, alto);
      case TipoDeCine.oro:
        _oro(canvas, s, t, piso, alto);
      case TipoDeCine.debut || TipoDeCine.fichaje:
        _firma(canvas, s, t, piso, alto);
      case TipoDeCine.retirada:
        _retirada(canvas, s, t, piso, alto);
      case TipoDeCine.gimnasio:
        _gimnasio(canvas, s, t, piso, alto);
      case TipoDeCine.boda:
        _anillos(canvas, s, t);
      case TipoDeCine.hijo:
        _guantitos(canvas, s, t);
      case TipoDeCine.portada:
        break;
    }

    _particulas(canvas, s, t, c);

    // El fogonazo del golpe y la entrada desde negro.
    final double k = t - golpe;
    if (k > 0 && k < 0.3 && c.tipo != TipoDeCine.retirada) {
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

  /// La foto, acercándose despacio.
  void _pintaFondo(Canvas canvas, Size s, double p) {
    final ui.Image? im = e._fondo;
    if (im == null) return;
    final double iw = im.width.toDouble(), ih = im.height.toDouble();
    final double escala = max(s.width / iw, s.height / ih) * (1.04 + 0.12 * p);
    final double sw = s.width / escala, sh = s.height / escala;
    canvas.drawImageRect(im, Rect.fromLTWH((iw - sw) / 2, (ih - sh) / 2, sw, sh), Offset.zero & s,
        Paint()..filterQuality = FilterQuality.low);
  }

  /// Tres focos que barren desde arriba.
  void _focos(Canvas canvas, Size s, double t, Cine c) {
    final double fuerza = _suave(0.1, 0.9, t);
    final int luz = ((c.tipo == TipoDeCine.boda || c.tipo == TipoDeCine.hijo ? 0x2A : 0x3C) * fuerza).round() << 24;
    final List<double> xy = [];
    final List<int> col = [];
    for (int i = 0; i < 3; i++) {
      final double ox = s.width * (0.08 + 0.42 * i);
      final double bx = s.width * (0.5 + 0.36 * sin(t * (0.7 + 0.13 * i) + i * 2.1));
      final double wb = s.width * 0.13;
      xy.addAll([ox, -10, bx - wb, s.height * 0.8, bx + wb, s.height * 0.8]);
      col.addAll([luz | 0xFFE3A0, 0x00FFE3A0, 0x00FFE3A0]);
    }
    final ui.Vertices v = ui.Vertices.raw(ui.VertexMode.triangles, Float32List.fromList(xy), colors: Int32List.fromList(col));
    canvas.drawVertices(v, BlendMode.dst, Paint());
    v.dispose();
  }

  /// El luchador [l], con los pies en [pies] y [alto] de estatura.
  void _pon(Canvas canvas, LuchadorDeCine? l, Offset pies, double alto, {double luz = 1, bool espejo = false}) {
    if (l == null) return;
    final double k = alto / l.u;
    final Paint p = Paint()..filterQuality = FilterQuality.medium;
    if (luz < 1) {
      final int g = (40 + 215 * luz.clamp(0.0, 1.0)).round();
      p.colorFilter = ColorFilter.mode(Color.fromARGB(255, g, g, g), BlendMode.modulate);
    }
    canvas.save();
    canvas.translate(pies.dx, pies.dy);
    if (espejo) canvas.scale(-1, 1);
    canvas.drawImageRect(
      l.imagen,
      Rect.fromLTWH(0, 0, l.imagen.width.toDouble(), l.imagen.height.toDouble()),
      Rect.fromLTWH(-l.pies.dx * k, -l.pies.dy * k, l.imagen.width * k, l.imagen.height * k),
      p,
    );
    canvas.restore();
  }

  /// Dónde cae en la pantalla un punto de la imagen de [l].
  Offset _enPantalla(LuchadorDeCine l, Offset punto, Offset pies, double alto) => pies + (punto - l.pies) * (alto / l.u);

  void _salida(Canvas canvas, Size s, double t, double piso, double alto) {
    // La pasarela: dos filas de luces que van hacia el fondo y corren.
    final Paint luz = Paint();
    for (int i = 0; i < 9; i++) {
      final double z = ((i + t * 1.6) % 9) / 9;
      final double y = piso + (s.height * 0.085) * z - s.height * 0.015;
      final double r = 2 + 4 * z;
      // Se apagan antes de llegar a los textos.
      final double brillo = z < 0.7 ? z / 0.7 : (1 - z) / 0.3;
      luz.color = const Color(0xFFF2C14E).withValues(alpha: brillo.clamp(0.0, 1.0));
      canvas.drawCircle(Offset(s.width * (0.24 - 0.2 * z), y), r, luz);
      canvas.drawCircle(Offset(s.width * (0.76 + 0.2 * z), y), r, luz);
    }
    // Entra andando desde la izquierda y se planta en guardia.
    final double llega = _suave(0.2, 2.6, t);
    final double x = -s.width * 0.25 + s.width * 0.75 * llega;
    final double crece = 0.86 + 0.14 * llega + 0.05 * _suave(2.7, 4.8, t);
    final Offset pies = Offset(x, piso);
    if (t < 2.6) {
      final int i = (t * 14).floor() % max(1, e._pasos.length);
      _pon(canvas, e._pasos.isEmpty ? null : e._pasos[i], pies, alto * crece, luz: llega);
    } else {
      _pon(canvas, e._quieto, pies, alto * crece * (1 + 0.012 * sin(t * 7)));
    }
  }

  void _cinturonArriba(Canvas canvas, Size s, double t, double piso, double alto) {
    final bool defensa = e.c.tipo == TipoDeCine.retenido;
    final double golpe = e._golpe;
    final Offset pies = Offset(s.width * 0.5, piso);
    final double zoom = 1 + 0.08 * _suave(golpe, e._dura, t);
    final bool arriba = defensa || t >= golpe - 0.55;
    final LuchadorDeCine? l = defensa ? e._quieto : (arriba ? e._otro : e._quieto);
    // Un saltito al levantar los brazos.
    final double salto = defensa ? 0 : sin(((t - (golpe - 0.55)) / 0.45).clamp(0.0, 1.0) * pi) * alto * 0.05;
    _pon(canvas, l, pies - Offset(0, salto), alto * zoom, luz: defensa ? _suave(0.2, golpe, t) : 1);
    final ui.Image? cinto = e._pieza;
    final LuchadorDeCine? manos = defensa ? e._quieto : e._otro;
    if (cinto == null || manos == null) return;
    final Offset entre = _enPantalla(manos, Offset.lerp(manos.manoD, manos.manoT, 0.5)!, pies - Offset(0, salto), alto * zoom);
    final double ancho = alto * zoom * 0.72, largo = ancho * cinto.height / cinto.width;
    // Cae del cielo a sus manos.
    final double cae = defensa ? 1 : _suave(0.5, golpe, t);
    // Sujeto por abajo, para que no tape la cara.
    final double sitio = entre.dy - largo * 0.34;
    final double y = -largo + (sitio + largo) * cae * cae;
    final double gira = defensa ? 0.03 * sin(t * 4) : (1 - cae) * 0.5;
    canvas.save();
    canvas.translate(entre.dx, defensa ? sitio + 3 * sin(t * 5) : y);
    canvas.rotate(gira);
    final Rect dst = Rect.fromCenter(center: Offset.zero, width: ancho, height: largo);
    canvas.drawImageRect(cinto, Rect.fromLTWH(0, 0, cinto.width.toDouble(), cinto.height.toDouble()), dst,
        Paint()..filterQuality = FilterQuality.medium);
    canvas.restore();
    // Un destello que recorre la placa.
    final double k = ((t - golpe - 0.4) % 1.7) / 0.5;
    if (t > golpe + 0.4 && k >= 0 && k < 1) {
      _estrella(canvas, Offset(entre.dx - ancho * 0.18 + ancho * 0.36 * k, sitio - largo * 0.12), alto * 0.09 * sin(k * pi));
    }
  }

  void _oro(Canvas canvas, Size s, double t, double piso, double alto) {
    final Offset pies = Offset(s.width * 0.5, piso);
    // El podio, que sube.
    final double sube = Curves.easeOutBack.transform(_suave(0.2, 1.1, t));
    final double podio = s.height * 0.07 * sube;
    final Paint bloque = Paint()..color = const Color(0xFF3A141B);
    final Paint filo = Paint()..color = Marca.oro;
    final Rect centro = Rect.fromLTWH(s.width * 0.32, piso - podio, s.width * 0.36, podio);
    canvas.drawRect(centro, bloque);
    canvas.drawRect(Rect.fromLTWH(centro.left, centro.top, centro.width, 3), filo);
    for (final double x in [0.04, 0.68]) {
      final Rect r = Rect.fromLTWH(s.width * x, piso - podio * 0.6, s.width * 0.28, podio * 0.6);
      canvas.drawRect(r, bloque);
      canvas.drawRect(Rect.fromLTWH(r.left, r.top, r.width, 2), Paint()..color = const Color(0x80FFFFFF));
    }
    final bool arriba = t >= e._golpe + 0.6;
    final LuchadorDeCine? l = arriba ? e._otro : e._quieto;
    final Offset p = pies - Offset(0, podio);
    _pon(canvas, l, p, alto * 0.92);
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
    canvas.drawImageRect(medalla, Rect.fromLTWH(0, 0, medalla.width.toDouble(), medalla.height.toDouble()),
        Rect.fromCenter(center: m, width: lado, height: lado), Paint()..filterQuality = FilterQuality.medium);
  }

  void _firma(Canvas canvas, Size s, double t, double piso, double alto) {
    _pon(canvas, e._quieto, Offset(s.width * 0.22, piso), alto * 0.92, luz: _suave(0.2, 1.2, t));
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
      for (final ui.PathMetric m in firma.computeMetrics()) {
        canvas.drawPath(m.extractPath(0, m.length * f), tinta);
      }
    }
    canvas.restore();
  }

  void _retirada(Canvas canvas, Size s, double t, double piso, double alto) {
    // Se va andando hacia la luz de la puerta.
    final double va = _suave(0.6, e._dura, t);
    final Offset puerta = Offset(s.width * 0.8, piso - alto * 0.35);
    canvas.save();
    canvas.translate(puerta.dx, puerta.dy);
    canvas.scale(s.width * 0.34, alto * 0.8);
    canvas.drawCircle(Offset.zero, 1, Paint()..shader = _suelo);
    canvas.restore();
    final double x = s.width * (0.24 + 0.5 * va);
    final double k = 1 - 0.34 * va;
    if (e._pasos.isNotEmpty) {
      _pon(canvas, e._pasos[(t * 9).floor() % e._pasos.length], Offset(x, piso - alto * 0.1 * va), alto * k,
          luz: 1 - 0.75 * va);
    }
    // Los guantes, que suelta y se quedan en la lona.
    final double cae = _suave(0.7, 1.35, t);
    if (cae <= 0) return;
    final double arriba = (1 - cae * cae) * alto * 0.42;
    _guante(canvas, Offset(s.width * 0.3, piso - 6 - arriba), alto * 0.09, -0.3 - (1 - cae) * 1.4, false);
    _guante(canvas, Offset(s.width * 0.41, piso - 4 - arriba * 0.8), alto * 0.09, 0.5 + (1 - cae) * 1.1, true);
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

  void _gimnasio(Canvas canvas, Size s, double t, double piso, double alto) {
    final double w = s.width;
    final Rect fachada = Rect.fromLTRB(w * 0.07, piso - alto * 1.25, w * 0.93, piso);
    canvas.drawRect(fachada, Paint()..color = const Color(0xF22A1418));
    canvas.drawRect(Rect.fromLTWH(fachada.left, fachada.top, fachada.width, 4), Paint()..color = Marca.oro);
    // El rótulo, que se enciende a trompicones.
    final bool luce = t > 1.9 || (t > 1.2 && sin(t * 47) > 0.2);
    final Rect rotulo = Rect.fromLTRB(w * 0.17, fachada.top + alto * 0.08, w * 0.83, fachada.top + alto * 0.24);
    canvas.drawRect(rotulo, Paint()..color = luce ? Marca.fuego : const Color(0xFF4A2A22));
    canvas.drawRect(rotulo.deflate(4), Paint()..color = luce ? Marca.oro : const Color(0xFF5A3A22));
    final TextPainter nombre = _nombreDelRotulo ??= TextPainter(
      text: TextSpan(text: e.c.detalle.toUpperCase(), style: AppTheme.display(size: rotulo.height * 0.5, color: Marca.tinta)),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: rotulo.width * 2);
    if (luce) {
      final double k = min(1.0, (rotulo.width - 16) / max(1.0, nombre.width));
      canvas.save();
      canvas.translate(rotulo.center.dx, rotulo.center.dy);
      canvas.scale(k);
      nombre.paint(canvas, Offset(-nombre.width / 2, -nombre.height / 2));
      canvas.restore();
    }
    // Dos ventanas a los lados de la puerta.
    final Paint ventana = Paint()..color = luce ? const Color(0xFFFFC866) : const Color(0xFF3A2026);
    for (final double x in [0.095, 0.835]) {
      for (int i = 0; i < 3; i++) {
        canvas.drawRect(Rect.fromLTWH(w * x, fachada.top + alto * (0.42 + 0.24 * i), w * 0.07, alto * 0.14), ventana);
      }
    }
    // La puerta y el cierre metálico que sube.
    final Rect puerta = Rect.fromLTRB(w * 0.19, fachada.top + alto * 0.34, w * 0.81, piso);
    canvas.drawRect(puerta, Paint()..color = const Color(0xFFFFC866));
    canvas.save();
    canvas.clipRect(puerta);
    _pon(canvas, e._quieto, Offset(w * 0.5, piso), puerta.height * 0.92);
    final double sube = Curves.easeInOutCubic.transform(_suave(0.7, e._golpe, t));
    final double borde = puerta.bottom - puerta.height * sube;
    canvas.drawRect(Rect.fromLTRB(puerta.left, puerta.top, puerta.right, borde), Paint()..color = const Color(0xFF6A6F78));
    final Paint junta = Paint()..color = const Color(0xFF454A52);
    for (double y = borde - 4; y > puerta.top; y -= puerta.height * 0.09) {
      canvas.drawRect(Rect.fromLTWH(puerta.left, y, puerta.width, 3), junta);
    }
    canvas.restore();
    canvas.drawRect(puerta.inflate(3), Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..color = const Color(0xFF120508));
  }

  void _anillos(Canvas canvas, Size s, double t) {
    final double r = s.width * 0.17;
    final double junta = Curves.easeOutBack.transform(_suave(0.4, e._golpe, t));
    final Offset centro = Offset(s.width * 0.5, s.height * 0.44 + 6 * sin(t * 2.4));
    for (final int lado in [-1, 1]) {
      final Offset o = centro + Offset(lado * (r * 0.62 + (1 - junta) * s.width * 0.5), lado * r * 0.12);
      final Paint oro = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.17
        ..color = const Color(0xFFE2AE3A);
      canvas.drawCircle(o, r, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.24
        ..color = const Color(0xFF7A4E0C));
      canvas.drawCircle(o, r, oro);
      canvas.drawArc(Rect.fromCircle(center: o, radius: r), -2.4 + 0.3 * sin(t * 1.7), 1.0, false,
          oro..color = const Color(0xFFFFF1B8));
    }
    final double k = t - e._golpe;
    if (k > 0) _estrella(canvas, centro + Offset(0, -r * 0.82), r * 0.55 * (k < 0.5 ? sin(k * pi) : 0.25 + 0.1 * sin(t * 6)));
  }

  void _guantitos(Canvas canvas, Size s, double t) {
    // Dos guantes pequeños colgados, meciéndose.
    final Offset clavo = Offset(s.width * 0.5, s.height * 0.22);
    final double baja = Curves.easeOutBack.transform(_suave(0.2, e._golpe, t));
    final double largo = s.height * 0.2 * baja;
    final Paint cordon = Paint()
      ..color = const Color(0xFFF6EFE0)
      ..strokeWidth = 2.5;
    for (final int lado in [-1, 1]) {
      final double a = 0.24 * sin(t * 3 + lado) * exp(-max(0, t - 1) * 0.35) + lado * 0.2;
      final Offset fin = clavo + Offset(sin(a), cos(a)) * (largo * (lado < 0 ? 1.0 : 0.82));
      canvas.drawLine(clavo, fin, cordon);
      _guante(canvas, fin + Offset(0, s.width * 0.08), s.width * 0.1, pi / 2 - a * 0.6, lado > 0);
    }
    canvas.drawCircle(clavo, 6, Paint()..color = Marca.oro);
  }

  void _estrella(Canvas canvas, Offset p, double r) {
    if (r <= 0.5) return;
    final double f = r * 0.14;
    final Path estrella = Path()
      ..moveTo(p.dx, p.dy - r)
      ..lineTo(p.dx + f, p.dy - f)
      ..lineTo(p.dx + r, p.dy)
      ..lineTo(p.dx + f, p.dy + f)
      ..lineTo(p.dx, p.dy + r)
      ..lineTo(p.dx - f, p.dy + f)
      ..lineTo(p.dx - r, p.dy)
      ..lineTo(p.dx - f, p.dy - f)
      ..close();
    canvas.drawPath(estrella, Paint()..color = const Color(0xF2FFF6D8));
  }

  /// El confeti del que gana, las brasas de la salida, los pétalos de la boda y
  /// las motas de la despedida: todo en una sola malla.
  void _particulas(Canvas canvas, Size s, double t, Cine c) {
    int n = 0;
    void cuad(double x, double y, double ax, double ay, double bx, double by, int color) {
      final int i = n * 12;
      _xy[i] = x - ax; _xy[i + 1] = y - ay;
      _xy[i + 2] = x + bx; _xy[i + 3] = y + by;
      _xy[i + 4] = x + ax; _xy[i + 5] = y + ay;
      _xy[i + 6] = x - ax; _xy[i + 7] = y - ay;
      _xy[i + 8] = x + ax; _xy[i + 9] = y + ay;
      _xy[i + 10] = x - bx; _xy[i + 11] = y - by;
      _col.fillRange(n * 6, n * 6 + 6, color);
      n++;
    }

    final bool papel = esCineDeTitulo(c.tipo) || c.tipo == TipoDeCine.boda || c.tipo == TipoDeCine.gimnasio;
    final double desde = t - e._golpe;
    if (papel && desde > 0) {
      final bool boda = c.tipo == TipoDeCine.boda;
      final int cuantos = c.tipo == TipoDeCine.gimnasio || boda ? 80 : _nPapel;
      final double frena = 1 - exp(-desde * 2.2);
      for (int i = 0; i < cuantos; i++) {
        double x, y;
        if (i.isEven && !boda) {
          // Los que revientan desde el centro.
          final double a = -pi / 2 + (_azar(i, 1) - 0.5) * 2.6;
          final double v = s.width * (0.5 + _azar(i, 2) * 1.1) / 2.2;
          x = s.width * 0.5 + cos(a) * v * frena;
          y = s.height * 0.36 + sin(a) * v * frena + s.height * (0.08 + 0.1 * _azar(i, 3)) * (desde - frena / 2.2);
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
        final int color = boda
            ? (i % 3 == 0 ? 0xFFF7C9D4 : 0xFFFFFFFF)
            : _colores[i % _colores.length];
        cuad(x, y, cos(giro) * tam, sin(giro) * tam, -sin(giro) * tam * 0.55 * cara, cos(giro) * tam * 0.55 * cara, color);
      }
    }
    // Motas que suben: brasas en la salida, polvo de luz en lo demás.
    final bool brasas = c.tipo == TipoDeCine.salida || c.tipo == TipoDeCine.retirada || c.tipo == TipoDeCine.hijo;
    if (brasas) {
      for (int i = 0; i < _nMotas; i++) {
        final double p = (t * (0.07 + 0.12 * _azar(i, 2)) + _azar(i, 3)) % 1;
        final double x = s.width * _azar(i, 1) + sin(t * 1.6 + i) * 14;
        final double y = s.height * (0.9 - 0.75 * p);
        final double r = (1.4 + 2.6 * _azar(i, 4)) * sin(p * pi);
        final int alfa = (220 * sin(p * pi)).round() << 24;
        cuad(x, y, r, 0, 0, r, alfa | (c.tipo == TipoDeCine.salida ? 0xFFA53D : 0xFFE9B0));
      }
    }
    if (n > 0) {
      final ui.Vertices v = ui.Vertices.raw(ui.VertexMode.triangles, Float32List.sublistView(_xy, 0, n * 12),
          colors: Int32List.sublistView(_col, 0, n * 6));
      canvas.drawVertices(v, BlendMode.dst, Paint());
      v.dispose();
    }
    // Los flashes de los fotógrafos.
    if (esCineDeTitulo(c.tipo) || c.tipo == TipoDeCine.salida) {
      for (int i = 0; i < 6; i++) {
        final double cada = 0.7 + _azar(i, 7);
        final double p = (t + _azar(i, 8) * cada) % cada;
        if (p < 0.16) {
          final int vez = ((t + _azar(i, 8) * cada) / cada).floor();
          _estrella(canvas, Offset(s.width * _azar(i + vez * 11, 9), s.height * (0.2 + 0.28 * _azar(i + vez * 7, 10))),
              14 * sin(p / 0.16 * pi));
        }
      }
    }
  }

  @override
  bool shouldRepaint(_Pintor o) => o.e != e;
}
