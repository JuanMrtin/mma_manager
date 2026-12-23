// Las piezas de la marca: el fuego, la jaula de oro y el puño del icono, y el
// titular con contorno de las capturas de la tienda. Son para los momentos
// grandes (el inicio, el resultado, una cabecera): el resto del juego va sereno.
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'dart:ui' show PointMode, VertexMode, Vertices;

import 'package:flutter/material.dart';

import '../traduccion/traducir.dart';
import '../widgets/tx.dart';
import 'app_theme.dart';

class Marca {
  /// La tinta de los contornos.
  static const tinta = Color(0xFF111113);
  static const brasa = Color(0xFFFF6A2B);
  static const fuego = Color(0xFFF0142F);
  static const sangre = Color(0xFF7A0016);
  static const oroClaro = Color(0xFFFFF3A6);
  static const oro = Color(0xFFFFC21F);
  static const oroHondo = Color(0xFFD97700);

  static const LinearGradient metal = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [oroClaro, oro, oroHondo],
    stops: [0, 0.45, 1],
  );

  static Path octogono(Offset c, double r) {
    final p = Path();
    for (int i = 0; i < 8; i++) {
      final double a = (22.5 + 45 * i) * math.pi / 180;
      final o = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    return p..close();
  }

  /// Los rayos que salen de [c].
  static void rayos(Canvas canvas, Offset c, double r, Color color, {int cuantos = 22}) {
    final paint = Paint()..color = color;
    final double paso = 2 * math.pi / cuantos;
    // Todos en un trazado: una sola pasada de la GPU.
    final Path p = Path();
    for (int i = 0; i < cuantos; i++) {
      final double a = paso * i - math.pi / 2, b = a + paso / 2;
      p
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + r * math.cos(a), c.dy + r * math.sin(a))
        ..lineTo(c.dx + r * math.cos(b), c.dy + r * math.sin(b))
        ..close();
    }
    canvas.drawPath(p, paint);
  }

  /// La malla de la jaula.
  static void malla(Canvas canvas, Size s, Color color, {double paso = 34}) {
    final List<Offset> puntos = [
      for (double d = -s.height; d < s.width + s.height; d += paso) ...[
        Offset(d, 0),
        Offset(d + s.height, s.height),
        Offset(d, 0),
        Offset(d - s.height, s.height),
      ],
    ];
    canvas.drawPoints(
      PointMode.lines,
      puntos,
      Paint()
        ..color = color
        ..strokeWidth = 1.2,
    );
  }
}

/// La foto de detrás de todos los fondos de marca: el pabellón con la jaula
/// y los focos. Fija, para que el juego sea siempre el mismo sitio.
const AssetImage kFotoDelFondo = AssetImage('assets/imagenes/escena_pabellon_2.webp');

/// El fondo grande: el pabellón en penumbra, teñido con el fuego del icono,
/// con sus rayos y su malla. [foco], de dónde salen los rayos (0-1). [foto],
/// otra foto en vez del pabellón (la de la noche que se cuenta).
class FondoMarca extends StatelessWidget {
  final Widget? child;
  final Alignment foco;
  final ImageProvider? foto;

  /// El color de la piel en vez del fuego: más oscuro, para una cabecera.
  final Color? piel;

  /// La noche: el pabellón en blanco y negro, a oscuras, con un foco de oro
  /// sobre la jaula y ascuas en el aire. Con [piel], el halo y el filo de abajo
  /// van de ese color (el de la promotora, el de quien gana).
  final bool noche;
  const FondoMarca({super.key, this.child, this.foco = const Alignment(0, -0.35), this.piel, this.foto, this.noche = false});

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: Stack(fit: StackFit.passthrough, children: [
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, caja) => _FondoGuardado((
                caja: caja.biggest,
                dpr: math.min(2, MediaQuery.devicePixelRatioOf(context)),
                foto: foto ?? kFotoDelFondo,
                foco: foco,
                piel: piel,
                noche: noche,
              )),
            ),
          ),
          child ?? const SizedBox.expand(),
        ]),
      );
}

/// Todo lo que decide cómo es un fondo: dos iguales son la misma imagen.
typedef _ComoEs = ({Size caja, double dpr, ImageProvider foto, Alignment foco, Color? piel, bool noche});

/// El fondo, pintado una vez y guardado como imagen: son la foto, cinco
/// degradados y más de cien ascuas, y el móvil lo tiene detrás en todas las
/// apps. Se pinta en vivo mientras llega la foto y entra la pantalla; después,
/// la imagen. Los dos últimos se quedan para la próxima vez.
class _FondoGuardado extends StatefulWidget {
  final _ComoEs como;
  const _FondoGuardado(this.como);

  @override
  State<_FondoGuardado> createState() => _FondoGuardadoState();
}

class _FondoGuardadoState extends State<_FondoGuardado> {
  static final Map<_ComoEs, ui.Image> _hechos = {};

  /// Blanco y negro con un punto más de contraste.
  static const ColorFilter _grises = ColorFilter.matrix([
    0.26, 0.86, 0.09, 0, -14, //
    0.26, 0.86, 0.09, 0, -14, //
    0.26, 0.86, 0.09, 0, -14, //
    0, 0, 0, 1, 0,
  ]);

  ui.Image? _hecho;
  _ComoEs? _guardando;
  ImageStream? _llega;
  ImageInfo? _foto;
  Animation<double>? _entra;
  late final ImageStreamListener _oye = ImageStreamListener((info, _) {
    _foto?.dispose();
    _foto = info;
    _guarda();
  }, onError: (_, _) {});

  CustomPainter get _pintor => widget.como.noche ? _NochePainter(widget.como.foco, widget.como.piel) : _FondoPainter(widget.como.foco, widget.como.piel);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Animation<double>? a = ModalRoute.of(context)?.animation;
    if (!identical(a, _entra)) {
      _entra?.removeStatusListener(_alEntrar);
      _entra = a?..addStatusListener(_alEntrar);
    }
    if (_hecho == null && _llega == null) _busca();
  }

  @override
  void didUpdateWidget(_FondoGuardado old) {
    super.didUpdateWidget(old);
    if (old.como == widget.como) return;
    _hecho?.dispose();
    _hecho = null;
    _busca();
  }

  void _busca() {
    _hecho = _hechos[widget.como]?.clone();
    if (_hecho != null) return;
    final ImageStream s = widget.como.foto.resolve(createLocalImageConfiguration(context));
    if (s.key == _llega?.key) {
      _guarda();
      return;
    }
    _llega?.removeListener(_oye);
    _llega = s..addListener(_oye);
  }

  void _alEntrar(AnimationStatus s) {
    if (s == AnimationStatus.completed) _guarda();
  }

  /// Con la foto en la mano y la pantalla ya quieta: a mitad de la animación
  /// sería un tirón.
  Future<void> _guarda() async {
    final ui.Image? f = _foto?.image;
    final _ComoEs c = widget.como;
    if (!mounted || f == null || _guardando == c || _hecho != null || c.caja.isEmpty || !(_entra?.isCompleted ?? true)) return;
    _guardando = c;
    final ui.PictureRecorder r = ui.PictureRecorder();
    final Canvas lienzo = Canvas(r)..scale(c.dpr);
    paintImage(
      canvas: lienzo,
      rect: Offset.zero & c.caja,
      image: f,
      fit: BoxFit.cover,
      alignment: const Alignment(0, -0.2),
      filterQuality: FilterQuality.medium,
      colorFilter: c.noche ? _grises : null,
    );
    _pintor.paint(lienzo, c.caja);
    final ui.Picture dibujo = r.endRecording();
    final ui.Image hecho;
    try {
      hecho = await dibujo.toImage((c.caja.width * c.dpr).round(), (c.caja.height * c.dpr).round());
    } catch (_) {
      return; // Se queda pintándolo en vivo.
    } finally {
      dibujo.dispose();
    }
    _hechos.remove(c)?.dispose();
    _hechos[c] = hecho;
    if (_hechos.length > 2) _hechos.remove(_hechos.keys.first)?.dispose();
    if (mounted && widget.como == c && _hecho == null) setState(() => _hecho = hecho.clone());
  }

  @override
  void dispose() {
    _entra?.removeStatusListener(_alEntrar);
    _llega?.removeListener(_oye);
    _foto?.dispose();
    _hecho?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ui.Image? h = _hecho;
    if (h != null) return RawImage(image: h, fit: BoxFit.fill, filterQuality: FilterQuality.low);
    // El gris se pone al dibujar la foto: un ColorFiltered es una capa de
    // pantalla entera en cada fotograma.
    return DecoratedBox(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: widget.como.foto,
          fit: BoxFit.cover,
          alignment: const Alignment(0, -0.2),
          filterQuality: FilterQuality.medium,
          colorFilter: widget.como.noche ? _grises : null,
          onError: (_, _) {},
        ),
      ),
      child: CustomPaint(painter: _pintor, size: Size.infinite),
    );
  }
}

/// La noche: penumbra, el foco de oro que cae sobre la jaula, el filo de las
/// esquinas a negro y las ascuas que suben. Quieto: nada se pinta dos veces.
class _NochePainter extends CustomPainter {
  final Alignment foco;
  final Color? tinte;
  const _NochePainter(this.foco, this.tinte);

  @override
  void paint(Canvas canvas, Size s) {
    final Rect r = Offset.zero & s;
    final Offset c = foco.withinRect(r);
    canvas.save();
    canvas.clipRect(r);
    // Penumbra en todo.
    canvas.drawRect(r, Paint()..color = Colors.black.withValues(alpha: 0.38));
    // El cono del foco, de arriba a la jaula.
    final double arriba = math.max(0, c.dy - s.height * 0.08);
    _cono(canvas, s, arriba, s.height * 0.78);
    // Donde nace la luz, un halo de oro.
    canvas.drawRect(
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [(tinte ?? Marca.oro).withValues(alpha: tinte == null ? 0.20 : 0.30), (tinte ?? Marca.oro).withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: c, radius: s.width * 0.75)),
    );
    // Las esquinas, a negro.
    canvas.drawRect(
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.2),
          radius: 1.05,
          colors: [Colors.black.withValues(alpha: 0), Colors.black.withValues(alpha: 0.78)],
          stops: const [0.45, 1],
        ).createShader(r),
    );
    // Abajo se apaga del todo: ahí van los botones. Con un filo de brasa.
    canvas.drawRect(
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.5),
            Colors.black.withValues(alpha: 0),
            AppColors.bg.withValues(alpha: 0.78),
            AppColors.bg.withValues(alpha: 0.97),
          ],
          stops: const [0, 0.2, 0.66, 1],
        ).createShader(r),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, s.height * 0.86, s.width, s.height * 0.14),
      Paint()
        ..shader = RadialGradient(
          center: Alignment.bottomCenter,
          radius: 1.4,
          colors: [(tinte ?? Marca.sangre).withValues(alpha: tinte == null ? 0.42 : 0.30), (tinte ?? Marca.sangre).withValues(alpha: 0)],
        ).createShader(Rect.fromLTWH(0, s.height * 0.86, s.width, s.height * 0.14)),
    );
    // Las ascuas: siempre las mismas (semilla fija), más abajo que arriba.
    final math.Random azar = math.Random(7);
    // El brillo, en dos discos: 44 desenfoques por fotograma son un tirón.
    final Paint brillo = Paint();
    final Paint punto = Paint();
    for (int i = 0; i < 44; i++) {
      final double x = azar.nextDouble() * s.width;
      final double y = s.height * (0.18 + 0.82 * math.sqrt(azar.nextDouble()));
      final double rad = 0.7 + azar.nextDouble() * 1.7;
      final double fuerza = 0.25 + azar.nextDouble() * 0.6;
      final Color color = Color.lerp(Marca.oro, Marca.brasa, azar.nextDouble())!;
      canvas.drawCircle(Offset(x, y), rad * 3.8, brillo..color = color.withValues(alpha: fuerza * 0.09));
      canvas.drawCircle(Offset(x, y), rad * 2.4, brillo..color = color.withValues(alpha: fuerza * 0.17));
      canvas.drawCircle(Offset(x, y), rad, punto..color = Color.lerp(color, Colors.white, 0.4)!.withValues(alpha: fuerza));
    }
    canvas.restore();
  }

  /// El cono de luz con los bordes suaves, en una malla de colores: lo mismo
  /// que un desenfoque de 18, sin desenfocar nada.
  static void _cono(Canvas canvas, Size s, double y0, double y1) {
    const Color luz = Color(0xFFFFE2A0);
    const double suave = 26;
    final double alto = y1 - y0;
    if (alto <= suave * 2) return;
    final List<Offset> puntos = [];
    final List<Color> colores = [];
    final List<double> filas = [y0 - suave, y0 + suave, y0 + alto * 0.35, y0 + alto * 0.7, y1];
    for (final (int i, double y) in filas.indexed) {
      final double t = ((y - y0) / alto).clamp(0.0, 1.0);
      final double medio = s.width * (0.08 + 0.40 * t);
      final double a = i == 0 ? 0 : 0.16 * (1 - t);
      // Donde es más estrecho que el borde, el centro; si no, se cruzaría.
      final double centro = math.max(0, medio - suave);
      for (final (double x, double k) in [(-medio - suave, 0.0), (-medio, 0.5), (-centro, 1.0), (centro, 1.0), (medio, 0.5), (medio + suave, 0.0)]) {
        puntos.add(Offset(s.width / 2 + x, y));
        colores.add(luz.withValues(alpha: a * k));
      }
    }
    final List<int> indices = [
      for (int f = 0; f < filas.length - 1; f++)
        for (int c = 0; c < 5; c++) ...[
          f * 6 + c, f * 6 + c + 1, f * 6 + c + 6, //
          f * 6 + c + 1, f * 6 + c + 7, f * 6 + c + 6,
        ],
    ];
    canvas.drawVertices(
      Vertices(VertexMode.triangles, puntos, colors: colores, indices: indices),
      BlendMode.modulate,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _NochePainter o) => o.foco != foco || o.tinte != tinte;
}

class _FondoPainter extends CustomPainter {
  final Alignment foco;
  final Color? piel;
  const _FondoPainter(this.foco, this.piel);

  @override
  void paint(Canvas canvas, Size s) {
    final Rect r = Offset.zero & s;
    final Offset c = foco.withinRect(r);
    final double radio = math.max(s.width, s.height);
    final Color? p = piel;
    canvas.save();
    canvas.clipRect(r);
    if (p == null) {
      canvas.drawRect(
        r,
        Paint()
          // Translúcido: debajo se ve el pabellón, encendido de fuego.
          ..shader = RadialGradient(
            colors: [
              Marca.brasa.withValues(alpha: 0.42),
              Marca.fuego.withValues(alpha: 0.48),
              Color.alphaBlend(Colors.black.withValues(alpha: 0.45), Marca.sangre).withValues(alpha: 0.72),
            ],
            stops: const [0, 0.42, 1],
          ).createShader(Rect.fromCircle(center: c, radius: radio * 0.85)),
      );
      Marca.rayos(canvas, c, radio * 1.6, const Color(0xFFFFB02E).withValues(alpha: 0.07));
      Marca.malla(canvas, s, Colors.white.withValues(alpha: 0.035));
      // Abajo se apaga: ahí van los botones.
      canvas.drawRect(
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.bg.withValues(alpha: 0.35),
              AppColors.bg.withValues(alpha: 0),
              AppColors.bg.withValues(alpha: 0.72),
              AppColors.bg.withValues(alpha: 0.96),
            ],
            stops: const [0, 0.22, 0.68, 1],
          ).createShader(r),
      );
    } else {
      canvas.drawRect(
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.alphaBlend(p.withValues(alpha: 0.34), AppColors.bg).withValues(alpha: 0.55),
              Color.alphaBlend(p.withValues(alpha: 0.12), AppColors.bg).withValues(alpha: 0.86),
            ],
          ).createShader(r),
      );
      Marca.rayos(canvas, c, radio * 1.6, Colors.white.withValues(alpha: 0.02));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FondoPainter o) => o.foco != foco || o.piel != piel;
}

/// El emblema: recortado de su dibujo por tool/icon/build_marca.py, con el
/// octógono de vértice a vértice de lado a lado.
const AssetImage _emblema = AssetImage('assets/marca/emblema.webp');

/// Deja el emblema decodificado antes del primer fotograma: si no, parpadea entre
/// la pantalla nativa y el inicio. Nunca frena el arranque.
Future<void> precargarMarca() async {
  // La foto del fondo y el logo del nombre, a la vez y sin esperarlos: llegan
  // antes que el inicio.
  for (final ImageProvider i in [kFotoDelFondo, _logoDelNombre]) {
    i.resolve(ImageConfiguration.empty).addListener(ImageStreamListener((_, _) {}, onError: (_, _) {}));
  }
  final hecho = Completer<void>();
  final ImageStream stream = _emblema.resolve(ImageConfiguration.empty);
  final oyente = ImageStreamListener((_, _) {
    if (!hecho.isCompleted) hecho.complete();
  }, onError: (_, _) {
    if (!hecho.isCompleted) hecho.complete();
  });
  stream.addListener(oyente);
  await hecho.future.timeout(const Duration(milliseconds: 700), onTimeout: () {});
  stream.removeListener(oyente);
}

const AssetImage _logoDelNombre = AssetImage('assets/marca/logo_nombre.webp');

/// El nombre del juego escrito como logo (BeStar en plata, MMA en oro, en su
/// marco): donde salga el nombre. El logo principal sigue siendo el puño.
class LogoDelNombre extends StatelessWidget {
  final double ancho;
  const LogoDelNombre({super.key, this.ancho = 320});

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        label: 'BeStar MMA',
        child: ExcludeSemantics(
          child: Image(
            image: _logoDelNombre,
            width: ancho,
            // El dibujo mide 1049 x 355.
            height: ancho * 355 / 1049,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      );
}

/// El emblema: el puño con guantilla en la jaula de oro. Con una sombra plana
/// debajo: la borrosa cuesta en cada fotograma y no es del estilo.
class Emblema extends StatelessWidget {
  final double lado;
  const Emblema({super.key, this.lado = 240});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SizedBox.square(
          dimension: lado,
          child: Stack(alignment: Alignment.center, children: [
            Positioned.fill(child: CustomPaint(painter: const _SombraDelEmblema())),
            Image(
              image: _emblema,
              width: lado,
              height: lado,
              filterQuality: FilterQuality.medium,
              gaplessPlayback: true,
            ),
          ]),
        ),
      );
}

class _SombraDelEmblema extends CustomPainter {
  const _SombraDelEmblema();

  @override
  void paint(Canvas canvas, Size s) {
    final Offset c = s.center(Offset.zero);
    final double r = s.shortestSide / 2;
    canvas.drawPath(Marca.octogono(c.translate(0, r * 0.055), r * 0.98), Paint()..color = const Color(0x59000000));
  }

  @override
  bool shouldRepaint(covariant _SombraDelEmblema o) => false;
}

/// Titular con el contorno de tinta de las capturas. Para los grandes: por
/// debajo de 24 el contorno empasta.
class TituloMarca extends StatelessWidget {
  final String texto;
  final double size;
  final Color color;
  final TextAlign align;
  final int? maxLines;
  final double spacing;
  /// Texto que no se traduce: un nombre que escribe el jugador.
  final bool literal;
  const TituloMarca(this.texto,
      {super.key,
      this.size = 40,
      this.color = Colors.white,
      this.align = TextAlign.center,
      this.maxLines,
      this.spacing = 0.4,
      this.literal = false});

  @override
  Widget build(BuildContext context) {
    context.dependOnInheritedWidgetOfExactType<IdiomaScope>();
    final TextStyle base = AppTheme.display(size: size, spacing: spacing);
    return Stack(children: [
      // El contorno, debajo: es dibujo, no un segundo texto.
      ExcludeSemantics(
        child: RichText(
          textAlign: align,
          maxLines: maxLines,
          textScaler: MediaQuery.textScalerOf(context),
          text: TextSpan(
            text: literal ? texto : traducir(texto),
            // Sobre el estilo heredado, para que caiga justo debajo del texto.
            style: DefaultTextStyle.of(context).style.merge(base).copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = (size * 0.15).clamp(3, 14)
                ..strokeJoin = StrokeJoin.round
                ..color = Marca.tinta,
            ),
          ),
        ),
      ),
      if (literal)
        Text(texto, textAlign: align, maxLines: maxLines, style: base.copyWith(color: color))
      else
        Tx(texto, textAlign: align, maxLines: maxLines, style: base.copyWith(color: color)),
    ]);
  }
}

/// La cinta de debajo del titular: tinta, inclinada y con los cantos del color.
class CintaMarca extends StatelessWidget {
  final String texto;
  final Color color;
  final double size;
  const CintaMarca(this.texto, {super.key, this.color = Marca.oro, this.size = 14});

  @override
  Widget build(BuildContext context) => Transform(
        transform: Matrix4.skewX(-0.18),
        alignment: Alignment.center,
        child: Container(
          decoration: BoxDecoration(
            color: Marca.tinta,
            border: Border(left: BorderSide(color: color, width: 5), right: BorderSide(color: color, width: 5)),
          ),
          padding: EdgeInsets.symmetric(horizontal: size * 0.95, vertical: size * 0.38),
          child: Transform(
            transform: Matrix4.skewX(0.18),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Tx(texto, maxLines: 1, style: AppTheme.display(size: size, spacing: 0.6)),
            ),
          ),
        ),
      );
}
