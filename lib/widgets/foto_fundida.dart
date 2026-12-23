// Una foto que se va desvaneciendo hacia uno o varios lados hasta dejar ver lo
// que hay debajo (la tarjeta, el fondo de la pantalla), sin costura.
//
// Va en una malla: la foto es la textura y cada vértice lleva ya lo opaca que
// es ahí. Antes era un `ShaderMask` (dos, uno dentro de otro, en la cabecera de
// casi todas las pantallas): cada uno pinta aparte y se mezcla después, en cada
// fotograma, y al deslizar en un móvil modesto se notaba.
import 'dart:typed_data' show Float64List;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Un lado hacia el que se desvanece. [lleno]: dónde (0-1, desde [hacia]) la
/// foto ya se ve entera.
typedef Desvanecido = ({Alignment hacia, double lleno});

class FotoFundida extends StatefulWidget {
  /// El archivo de la foto.
  final String ruta;
  final List<Desvanecido> lados;
  final Alignment alignment;

  /// Un velo del color de quien la publica, de la esquina de abajo a la
  /// izquierda a la contraria (el de `FotoDeEscena`).
  final Color? velo;
  const FotoFundida(this.ruta, {super.key, required this.lados, this.alignment = Alignment.center, this.velo});

  @override
  State<FotoFundida> createState() => _FotoFundidaState();
}

class _FotoFundidaState extends State<FotoFundida> {
  ImageStream? _llega;
  ImageInfo? _foto;
  int _ancho = 0;
  late final ImageStreamListener _oye = ImageStreamListener((info, enseguida) {
    void pon() {
      _foto?.dispose();
      _foto = info;
    }

    enseguida ? pon() : setState(pon);
  }, onError: (_, _) {});

  void _pide(int ancho) {
    if (ancho == _ancho) return;
    _ancho = ancho;
    final ImageStream nueva = ResizeImage(AssetImage(widget.ruta), width: ancho).resolve(createLocalImageConfiguration(context));
    if (nueva.key == _llega?.key) return;
    _llega?.removeListener(_oye);
    _llega = nueva..addListener(_oye);
  }

  @override
  void didUpdateWidget(FotoFundida old) {
    super.didUpdateWidget(old);
    if (old.ruta != widget.ruta) _ancho = 0;
  }

  @override
  void dispose() {
    _llega?.removeListener(_oye);
    _foto?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(builder: (context, caja) {
      if (caja.maxWidth.isFinite && caja.maxWidth > 0) _pide((caja.maxWidth * dpr).round().clamp(32, 1600));
      return CustomPaint(
        size: Size.infinite,
        painter: _Pintor(_foto?.image, widget.lados, widget.alignment, widget.velo),
      );
    });
  }
}

class _Pintor extends CustomPainter {
  final ui.Image? foto;
  final List<Desvanecido> lados;
  final Alignment alignment;
  final Color? velo;
  const _Pintor(this.foto, this.lados, this.alignment, this.velo);

  /// Lo opaca que es en (x, y), de 0 a 1: de nada a un tercio y de ahí a entera.
  double _opaca(double x, double y) {
    double a = 1;
    for (final (:hacia, :lleno) in lados) {
      final double dx = -hacia.x, dy = -hacia.y;
      // Dónde cae el punto en la línea que va de [hacia] al lado contrario.
      final double t = (((x * 2 - 1) - hacia.x) * dx + ((y * 2 - 1) - hacia.y) * dy) / (2 * (dx * dx + dy * dy));
      final double medio = lleno * 0.47;
      a *= t <= 0
          ? 0
          : t < medio
              ? 0.35 * t / medio
              : t < lleno
                  ? 0.35 + 0.65 * (t - medio) / (lleno - medio)
                  : 1;
    }
    return a;
  }

  /// El velo en (x, y): del 42 % en su esquina a nada a siete décimos.
  double _velo(double x, double y, Size s) {
    // La línea va de (0, alto) a (ancho, 0), en puntos: como un LinearGradient.
    final double px = x * s.width, py = (y - 1) * s.height;
    final double t = (px * s.width - py * s.height) / (s.width * s.width + s.height * s.height);
    return 0.42 * (1 - (t / 0.7).clamp(0.0, 1.0));
  }

  /// Los cortes de la malla en un eje: parejos, y donde cambia la rampa.
  List<double> _cortes(bool enX) => ({
        for (int i = 0; i <= 12; i++) i / 12,
        for (final (:hacia, :lleno) in lados)
          if ((enX ? hacia.x : hacia.y) != 0)
            for (final double t in [lleno * 0.47, lleno]) (enX ? hacia.x : hacia.y) < 0 ? t : 1 - t,
      }.toList()
        ..sort());

  @override
  void paint(Canvas canvas, Size s) {
    final ui.Image? f = foto;
    if (f == null || s.isEmpty) return;
    final List<double> xs = _cortes(true), ys = _cortes(false);
    final Color? v = velo;
    final List<Offset> puntos = [];
    final List<Color> deLaFoto = [], delVelo = [];
    for (final double y in ys) {
      for (final double x in xs) {
        puntos.add(Offset(x * s.width, y * s.height));
        final double m = _opaca(x, y);
        final double a = v == null ? 0 : m * _velo(x, y, s);
        // Con la foto así de opaca y el velo encima, el resultado es el mismo
        // que velar la foto y desvanecer las dos juntas.
        deLaFoto.add(Colors.white.withValues(alpha: a >= 1 ? 0 : (m - a) / (1 - a)));
        if (v != null) delVelo.add(v.withValues(alpha: a));
      }
    }
    final int n = xs.length;
    final List<int> indices = [
      for (int j = 0; j < ys.length - 1; j++)
        for (int i = 0; i < n - 1; i++) ...[
          j * n + i, j * n + i + 1, j * n + i + n, //
          j * n + i + 1, j * n + i + n + 1, j * n + i + n,
        ],
    ];
    // La foto llena la caja sin deformarse (BoxFit.cover).
    final Size suyo = Size(f.width.toDouble(), f.height.toDouble());
    final double e = (s.width / suyo.width) > (s.height / suyo.height) ? s.width / suyo.width : s.height / suyo.height;
    final Offset en = alignment.alongOffset(Offset(s.width - suyo.width * e, s.height - suyo.height * e));
    canvas.drawVertices(
      ui.Vertices(VertexMode.triangles, puntos, colors: deLaFoto, indices: indices),
      BlendMode.modulate,
      Paint()
        ..shader = ui.ImageShader(
          f,
          TileMode.clamp,
          TileMode.clamp,
          Float64List.fromList([e, 0, 0, 0, 0, e, 0, 0, 0, 0, 1, 0, en.dx, en.dy, 0, 1]),
          filterQuality: FilterQuality.medium,
        ),
    );
    if (v == null) return;
    canvas.drawVertices(
      ui.Vertices(VertexMode.triangles, puntos, colors: delVelo, indices: indices),
      BlendMode.modulate,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _Pintor o) =>
      !identical(o.foto, foto) || o.velo != velo || o.alignment != alignment || o.lados.toString() != lados.toString();
}
