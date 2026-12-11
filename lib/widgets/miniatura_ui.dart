// La miniatura de un vídeo de Tubo, como las de una app de vídeos de verdad
// (el jugador, diciembre de 2026: "que sean más parecidas a las de YouTube").
// Lo que las hace reconocibles: la cara del peleador enorme y recortada sobre
// un brillo de color, letras gordas con contorno negro y una palabra en una
// caja de color, la flecha y el círculo rojos, el «VS» partido en diagonal de
// las previas, el «TOP» gigante de las listas, la franja de última hora y la
// foto en blanco y negro de las historias. Todo con colores más vivos que la
// foto de partida (`_kViveza`).
//
// Cada vídeo elige su molde por su tipo (`_moldeDe`) y su semilla, así que el
// mismo vídeo se ve siempre igual. Se pinta una vez: va dentro de un
// RepaintBoundary y nada se anima.
import 'dart:math';

import 'package:flutter/material.dart';

import '../creadores.dart';
import '../phone/estilo_apps.dart';
import '../theme/app_theme.dart';
import '../traduccion/traducir.dart';
import '../videos.dart';
import 'canal_ui.dart';
import 'imagenes_apps.dart';
import 'tx.dart';

/// Cómo se compone cada miniatura.
enum _Molde {
  /// La cara del peleador a la derecha y las letras a la izquierda.
  cara,

  /// Los dos peleadores enfrentados, partidos en diagonal, con el «VS».
  vs,

  /// El «TOP» gigante y un podio de tres caras.
  top,

  /// La foto con el círculo y la flecha rojos: mira aquí.
  tecnica,

  /// La franja roja de última hora sobre la cara.
  noticia,

  /// En blanco y negro, como una foto de archivo.
  historia,
}

_Molde _moldeDe(Video v) => switch (v.tipo) {
      'previa' => v.rival.isNotEmpty ? _Molde.vs : _Molde.cara,
      'directo' => v.rival.isNotEmpty ? _Molde.vs : _Molde.noticia,
      'lista' || 'ranking' => _Molde.top,
      'tecnica' => _Molde.tecnica,
      'noticias' => _Molde.noticia,
      'historia' => _Molde.historia,
      // Algunas reacciones y polémicas de una pelea, también con los dos.
      'reaccion' || 'polemica' || 'analisis' when v.rival.isNotEmpty && v.semilla % 4 == 0 => _Molde.vs,
      _ => _Molde.cara,
    };

/// Color y contraste de miniatura: saturación ×1,4, contraste ×1,2 y algo
/// más de luz. Las fotos de partida son oscuras y apagadas.
final List<double> _kViveza = _matriz(saturacion: 1.4, contraste: 1.2, luz: 14);

/// En blanco y negro con un punto cálido, para las historias.
final List<double> _kArchivo = _matriz(saturacion: 0, contraste: 1.25, luz: 6, calido: 18);

List<double> _matriz({required double saturacion, required double contraste, double luz = 0, double calido = 0}) {
  const double lr = 0.2126, lg = 0.7152, lb = 0.0722;
  final double s = saturacion, c = contraste;
  final double sr = (1 - s) * lr, sg = (1 - s) * lg, sb = (1 - s) * lb;
  final double t = (1 - c) * 128 + luz;
  return [
    c * (sr + s), c * sg, c * sb, 0, t + calido,
    c * sr, c * (sg + s), c * sb, 0, t + calido * 0.45,
    c * sr, c * sg, c * (sb + s), 0, t - calido * 0.4,
    0, 0, 0, 1, 0,
  ];
}

const Color _kAmarillo = Color(0xFFFFD400);
const Color _kRojo = Color(0xFFE8121B);
const Color _kAzul = Color(0xFF1E6BFF);

/// La miniatura de un vídeo, 16:9.
class Miniatura extends StatelessWidget {
  final Video video;

  /// Lo visto (0 a 1): la barra roja de abajo.
  final double visto;
  final double radio;

  /// Grande (en la página del vídeo): sin la duración.
  final bool grande;
  const Miniatura(this.video, {super.key, this.visto = 0, this.radio = 12, this.grande = false});

  @override
  Widget build(BuildContext context) {
    // El texto se parte en palabras para resaltar una: se traduce aquí, y se
    // repinta al cambiar de idioma.
    context.dependOnInheritedWidgetOfExactType<IdiomaScope>();
    final Video v = video;
    final Canal c = canalDe(v.canal);
    final Color acento = c.esMmarc ? const Color(kColorMmarc) : Color(c.color);
    final String texto = traducir(v.miniatura).toUpperCase();
    final _Molde molde = _moldeDe(v);
    return RepaintBoundary(
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radio),
          child: LayoutBuilder(builder: (context, caja) {
            final double w = caja.maxWidth, h = caja.maxHeight;
            final List<Widget> capas = switch (molde) {
              _Molde.vs => _vs(context, v, c, texto, w, h),
              _Molde.top => _top(context, v, c, acento, texto, w, h),
              _ => _cara(context, v, c, acento, texto, molde, w, h),
            };
            return Stack(fit: StackFit.expand, clipBehavior: Clip.hardEdge, children: [
              ...capas,
              ..._marcasDeLaApp(v, w, h),
            ]);
          }),
        ),
      ),
    );
  }

  // ── Los moldes ─────────────────────────────────────────────────────────

  /// La cara del peleador a la derecha, las letras a la izquierda. También la
  /// técnica (círculo y flecha en vez de cara), la noticia (franja roja) y la
  /// historia (en blanco y negro).
  List<Widget> _cara(BuildContext context, Video v, Canal c, Color acento, String texto, _Molde molde, double w, double h) {
    final bool gris = molde == _Molde.historia;
    final bool conCara = molde != _Molde.tecnica;
    final String quien = peleadorDeLaImagen(v.protagonista, v.semilla);
    final Color brillo = gris ? Colors.white : Color.lerp(acento, Colors.white, 0.15)!;
    final bool flecha = molde == _Molde.cara && v.semilla % 3 == 0;
    final double ancho = w * (conCara ? 0.54 : 0.6);
    return [
      _Foto(
        FotoDeEscena(escenaDelVideo(v), v.protagonista.isEmpty ? v.semilla : '${v.protagonista}·${v.tipo}',
            color: gris ? null : acento, espejo: v.semilla.isOdd),
        gris: gris,
      ),
      if (c.esMmarc)
        // Su nombre de fondo, enorme y apenas visible.
        Positioned(
          left: -w * 0.02,
          top: -h * 0.12,
          child: Text('MMARC', style: AppTheme.display(size: h * 0.62, color: Colors.white.withValues(alpha: 0.08), spacing: -1)),
        ),
      // Oscuro a la izquierda, para que las letras se lean.
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Colors.black.withValues(alpha: 0.72), Colors.black.withValues(alpha: 0)], stops: const [0.25, 0.68]),
        ),
      ),
      if (conCara)
        Positioned(
          right: w * 0.01,
          top: h * 0.02,
          bottom: 0,
          width: h * 0.98,
          child: _CaraRecortada(quien, brillo: brillo, gris: gris, espejo: v.semilla % 5 == 1),
        ),
      if (molde == _Molde.tecnica) Positioned.fill(child: CustomPaint(painter: _Circulo(Offset(w * 0.69, h * 0.46), w * 0.14, h * 0.25, w))),
      if (flecha || molde == _Molde.tecnica)
        Positioned.fill(
          child: CustomPaint(
            painter: molde == _Molde.tecnica
                ? _Flecha(Offset(w * 0.4, h * 0.2), Offset(w * 0.54, h * 0.36), w)
                : _Flecha(Offset(w * 0.46, h * 0.18), Offset(w * 0.6, h * 0.36), w),
          ),
        ),
      if (molde == _Molde.historia)
        // El borde quemado de una foto vieja.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(radius: 0.95, colors: [Colors.transparent, Colors.black.withValues(alpha: 0.55)], stops: const [0.6, 1]),
          ),
        ),
      Positioned(left: w * 0.035, top: w * 0.035, child: _Firma(c, tam: h * 0.3)),
      if (molde == _Molde.noticia)
        Positioned(left: 0, bottom: h * 0.13, width: w * 0.62, child: _Franja(texto, alto: h * 0.25))
      else
        Positioned(
          left: w * 0.045,
          bottom: h * 0.09,
          width: ancho,
          child: _Rotulo(texto, ancho: ancho, base: w * 0.105, semilla: v.semilla, acento: acento, maxLineas: 2),
        ),
    ];
  }

  /// Los dos, partidos en diagonal: rojo contra azul y el «VS» en medio.
  List<Widget> _vs(BuildContext context, Video v, Canal c, String texto, double w, double h) {
    final String a = peleadorDeLaImagen(v.protagonista, v.semilla);
    final String b = v.rival.isEmpty ? '#${v.semilla % 991}' : v.rival;
    final bool sinTexto = texto == 'VS' || texto.isEmpty;
    return [
      const ColoredBox(color: Color(0xFF0B0B10)),
      ClipPath(clipper: const _Mitad(izquierda: true), child: _Lado(a, color: _kRojo, espejo: false)),
      ClipPath(clipper: const _Mitad(izquierda: false), child: _Lado(b, color: _kAzul, espejo: true)),
      Positioned.fill(child: CustomPaint(painter: _Corte(w))),
      Align(
        alignment: const Alignment(0.0, -0.12),
        child: Transform.rotate(angle: -0.08, child: _Contorno('VS', tam: h * 0.42, color: _kAmarillo)),
      ),
      Positioned(left: w * 0.035, top: w * 0.035, child: _Firma(c, tam: h * 0.28)),
      if (!sinTexto)
        Positioned(
          left: w * 0.06,
          right: w * 0.24,
          bottom: h * 0.07,
          child: Center(child: _Caja(texto, tam: min(h * 0.15, w * 0.8 / max(4, texto.length) / 0.55), fondo: Colors.white, tinta: Colors.black)),
        ),
    ];
  }

  /// El «TOP» gigante a la izquierda y el podio de tres caras a la derecha.
  List<Widget> _top(BuildContext context, Video v, Canal c, Color acento, String texto, double w, double h) {
    final RegExpMatch? m = RegExp(r'^TOP\s*(\d+)$').firstMatch(texto);
    final String n1 = peleadorDeLaImagen(v.protagonista, v.semilla);
    final String n2 = '#${(v.semilla ~/ 7) % 983}', n3 = '#${(v.semilla ~/ 13) % 977}';
    return [
      _Foto(FotoDeEscena(escenaDelVideo(v), v.semilla, color: acento, espejo: v.semilla.isOdd)),
      ColoredBox(color: Colors.black.withValues(alpha: 0.45)),
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.45, 0.1),
            radius: 0.8,
            colors: [acento.withValues(alpha: 0.55), acento.withValues(alpha: 0)],
          ),
        ),
      ),
      // El podio: el segundo y el tercero detrás, el primero delante.
      Positioned(right: w * 0.3, bottom: 0, width: h * 0.62, height: h * 0.72, child: _CaraRecortada(n2, brillo: const Color(0xFFCFD8DC))),
      Positioned(right: -w * 0.02, bottom: 0, width: h * 0.62, height: h * 0.72, child: _CaraRecortada(n3, brillo: const Color(0xFFD08A4E), espejo: true)),
      Positioned(right: w * 0.1, bottom: 0, width: h * 0.9, height: h * 0.98, child: _CaraRecortada(n1, brillo: _kAmarillo)),
      // Los puestos, al lado de cada cabeza y no encima.
      Positioned(right: w * 0.37, top: h * 0.08, child: _Puesto(1, tam: h * 0.2)),
      Positioned(right: w * 0.5, top: h * 0.4, child: _Puesto(2, tam: h * 0.16)),
      Positioned(right: w * 0.02, top: h * 0.3, child: _Puesto(3, tam: h * 0.16)),
      Positioned(left: w * 0.035, top: w * 0.035, child: _Firma(c, tam: h * 0.22)),
      Positioned(
        left: w * 0.045,
        bottom: h * 0.07,
        width: w * 0.42,
        child: m != null
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                _Contorno('TOP', tam: h * 0.17, color: Colors.white),
                _Contorno(m.group(1)!, tam: h * 0.44, color: _kAmarillo),
              ])
            : _Rotulo(texto, ancho: w * 0.42, base: w * 0.11, semilla: v.semilla, acento: acento, maxLineas: 3),
      ),
    ];
  }

  /// La duración, el «EN DIRECTO» y la barra de lo visto.
  List<Widget> _marcasDeLaApp(Video v, double w, double h) => [
        if (v.directo)
          Positioned(
            right: 6,
            bottom: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(color: VideoColors.marcaOscuro, borderRadius: BorderRadius.circular(4)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.sensors, size: 12, color: Colors.white),
                const SizedBox(width: 3),
                Tx('EN DIRECTO', style: AppTheme.body(size: 10.5, color: Colors.white, weight: FontWeight.w700, height: 1.2)),
              ]),
            ),
          )
        else if (!grande)
          Positioned(
            right: 6,
            bottom: visto > 0 ? 9 : 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(color: const Color(0xCC000000), borderRadius: BorderRadius.circular(4)),
              child: Text(duracionDeVideo(v.segundos),
                  style: AppTheme.body(size: 11.5, color: Colors.white, weight: FontWeight.w600, height: 1.3)),
            ),
          ),
        if (visto > 0)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 3.5,
            child: ColoredBox(
              color: const Color(0x66FFFFFF),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: visto.clamp(0.0, 1.0),
                child: const ColoredBox(color: VideoColors.marca),
              ),
            ),
          ),
      ];
}

// ── LAS PIEZAS ─────────────────────────────────────────────────────────────

/// Una foto con el color de miniatura (o de archivo, en gris).
class _Foto extends StatelessWidget {
  final Widget child;
  final bool gris;
  const _Foto(this.child, {this.gris = false});

  @override
  Widget build(BuildContext context) => ColorFiltered(colorFilter: ColorFilter.matrix(gris ? _kArchivo : _kViveza), child: child);
}

/// La cara de un peleador como recortada: se funde por los bordes sobre un
/// brillo de color, como el recorte de una miniatura de verdad.
class _CaraRecortada extends StatelessWidget {
  final String nombre;
  final Color brillo;
  final bool gris;
  final bool espejo;
  const _CaraRecortada(this.nombre, {required this.brillo, this.gris = false, this.espejo = false});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, caja) {
      final Widget foto = imagenDeApp(context, rutaDeCaraDePeleador(nombre),
          ancho: caja.maxWidth, alto: caja.maxHeight, alignment: Alignment.topCenter);
      return Stack(fit: StackFit.expand, children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.15),
              radius: 0.62,
              colors: [brillo.withValues(alpha: 0.7), brillo.withValues(alpha: 0)],
            ),
          ),
        ),
        ShaderMask(
          blendMode: BlendMode.dstIn,
          // Opaca en el centro y nada en los bordes: no se ve el cuadrado de
          // la foto.
          shaderCallback: (r) => RadialGradient(
            center: const Alignment(0, -0.12),
            radius: 0.5 * r.width / r.shortestSide,
            colors: const [Colors.white, Colors.white, Colors.transparent],
            stops: const [0, 0.62, 1],
          ).createShader(r),
          child: _Foto(espejo ? Transform.flip(flipX: true, child: foto) : foto, gris: gris),
        ),
      ]);
    });
  }
}

/// Medio «VS»: la cara de uno, con su color por encima.
class _Lado extends StatelessWidget {
  final String nombre;
  final Color color;
  final bool espejo;
  const _Lado(this.nombre, {required this.color, required this.espejo});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, caja) {
      final Widget foto = imagenDeApp(context, rutaDeCaraDePeleador(nombre),
          ancho: caja.maxWidth * 0.62, alto: caja.maxHeight, alignment: Alignment.topCenter);
      return Stack(fit: StackFit.expand, children: [
        ColoredBox(color: Color.lerp(color, Colors.black, 0.55)!),
        Align(
          alignment: espejo ? const Alignment(0.9, 1) : const Alignment(-0.9, 1),
          child: SizedBox(
            width: caja.maxWidth * 0.62,
            height: caja.maxHeight,
            child: _Foto(espejo ? Transform.flip(flipX: true, child: foto) : foto),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: espejo ? Alignment.centerRight : Alignment.centerLeft,
              end: espejo ? Alignment.centerLeft : Alignment.centerRight,
              colors: [color.withValues(alpha: 0.05), color.withValues(alpha: 0.55)],
            ),
          ),
        ),
      ]);
    });
  }
}

/// Las dos mitades del «VS», separadas por una diagonal.
class _Mitad extends CustomClipper<Path> {
  final bool izquierda;
  const _Mitad({required this.izquierda});

  @override
  Path getClip(Size s) {
    final double arriba = s.width * 0.56, abajo = s.width * 0.44;
    return izquierda
        ? (Path()
          ..moveTo(0, 0)
          ..lineTo(arriba, 0)
          ..lineTo(abajo, s.height)
          ..lineTo(0, s.height)
          ..close())
        : (Path()
          ..moveTo(arriba, 0)
          ..lineTo(s.width, 0)
          ..lineTo(s.width, s.height)
          ..lineTo(abajo, s.height)
          ..close());
  }

  @override
  bool shouldReclip(_Mitad old) => old.izquierda != izquierda;
}

/// La línea blanca del corte del «VS».
class _Corte extends CustomPainter {
  final double w;
  const _Corte(this.w);

  @override
  void paint(Canvas canvas, Size s) {
    final Offset a = Offset(s.width * 0.56, 0), b = Offset(s.width * 0.44, s.height);
    canvas.drawLine(a, b, Paint()
      ..color = _kAmarillo.withValues(alpha: 0.5)
      ..strokeWidth = w * 0.03
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.012));
    canvas.drawLine(a, b, Paint()
      ..color = Colors.white
      ..strokeWidth = max(1.5, w * 0.008));
  }

  @override
  bool shouldRepaint(_Corte old) => old.w != w;
}

/// Las letras gordas con contorno negro y sombra.
class _Contorno extends StatelessWidget {
  final String texto;
  final double tam;
  final Color color;
  const _Contorno(this.texto, {required this.tam, required this.color});

  @override
  Widget build(BuildContext context) {
    final TextStyle base = AppTheme.display(size: tam, color: color, weight: FontWeight.w700, spacing: 0.2).copyWith(height: 1.0);
    final TextStyle borde = TextStyle(
      fontFamily: base.fontFamily,
      fontSize: base.fontSize,
      fontWeight: base.fontWeight,
      fontStyle: base.fontStyle,
      letterSpacing: base.letterSpacing,
      height: 1.0,
      foreground: Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(2.0, tam * 0.17)
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.black,
    );
    return Stack(children: [
      Text(texto, style: borde, softWrap: false),
      Text(texto,
          softWrap: false,
          style: base.copyWith(shadows: [Shadow(color: Colors.black.withValues(alpha: 0.8), offset: Offset(tam * 0.05, tam * 0.07))])),
    ]);
  }
}

/// Una palabra en su caja de color, un poco torcida.
class _Caja extends StatelessWidget {
  final String texto;
  final double tam;
  final Color fondo;
  final Color tinta;
  const _Caja(this.texto, {required this.tam, required this.fondo, required this.tinta});

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: -0.035,
        child: Container(
          padding: EdgeInsets.fromLTRB(tam * 0.18, tam * 0.04, tam * 0.2, tam * 0.06),
          decoration: BoxDecoration(
            color: fondo,
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.7), offset: Offset(tam * 0.06, tam * 0.08))],
          ),
          child: Text(texto,
              softWrap: false, style: AppTheme.display(size: tam, color: tinta, weight: FontWeight.w700, spacing: 0.2).copyWith(height: 1.0)),
        ),
      );
}

/// El texto de la miniatura: palabras con contorno y la última en su caja.
/// El tamaño sale de lo que cabe en [ancho] en [maxLineas] líneas.
class _Rotulo extends StatelessWidget {
  final String texto;
  final double ancho;
  final double base;
  final int semilla;
  final Color acento;
  final int maxLineas;
  const _Rotulo(this.texto, {required this.ancho, required this.base, required this.semilla, required this.acento, this.maxLineas = 2});

  @override
  Widget build(BuildContext context) {
    final List<String> palabras = texto.split(' ').where((p) => p.isNotEmpty).toList();
    if (palabras.isEmpty) return const SizedBox.shrink();
    // Oswald en mayúsculas: cada letra, algo más de media altura de ancho.
    const double porLetra = 0.56;
    final int larga = palabras.fold(0, (a, p) => max(a, p.length));
    final int total = palabras.join(' ').length;
    final double cabe = min(ancho / (larga * porLetra + 0.6), ancho * maxLineas / (total * porLetra + 1.5 * maxLineas));
    final double tam = min(base, cabe);
    final bool resaltar = palabras.length > 1;
    final Color tinta = semilla.isEven ? Colors.white : _kAmarillo;
    final (Color fondo, Color letra) = switch (semilla % 3) {
      0 => (_kAmarillo, Colors.black),
      1 => (_kRojo, Colors.white),
      _ => (acento.computeLuminance() > 0.45 ? acento : Colors.white, Colors.black),
    };
    return Wrap(
      spacing: tam * 0.2,
      runSpacing: tam * 0.12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (int i = 0; i < palabras.length; i++)
          if (resaltar && i == palabras.length - 1)
            _Caja(palabras[i], tam: tam * 0.92, fondo: fondo, tinta: letra)
          else
            _Contorno(palabras[i], tam: tam, color: tinta),
      ],
    );
  }
}

/// La franja roja de última hora.
class _Franja extends StatelessWidget {
  final String texto;
  final double alto;
  const _Franja(this.texto, {required this.alto});

  @override
  Widget build(BuildContext context) => Container(
        height: alto,
        padding: EdgeInsets.only(left: alto * 0.4, right: alto * 0.3),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFB00010), _kRojo]),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.6), blurRadius: alto * 0.3)],
          border: Border(bottom: BorderSide(color: _kAmarillo, width: max(1.5, alto * 0.07))),
        ),
        alignment: Alignment.centerLeft,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(texto,
              softWrap: false, style: AppTheme.display(size: alto * 0.62, color: Colors.white, weight: FontWeight.w700).copyWith(height: 1.0)),
        ),
      );
}

/// El puesto en el podio: un círculo de oro, plata o bronce con su número.
class _Puesto extends StatelessWidget {
  final int n;
  final double tam;
  const _Puesto(this.n, {required this.tam});

  @override
  Widget build(BuildContext context) {
    final Color c = switch (n) { 1 => _kAmarillo, 2 => const Color(0xFFCFD8DC), _ => const Color(0xFFD08A4E) };
    return Container(
      width: tam,
      height: tam,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c,
        border: Border.all(color: Colors.black, width: max(1.2, tam * 0.08)),
        boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 4)],
      ),
      child: Text('$n', style: AppTheme.display(size: tam * 0.62, color: Colors.black, weight: FontWeight.w700).copyWith(height: 1.0)),
    );
  }
}

/// La cara de quien hace el vídeo, en una esquina: el creador real con su
/// foto, el presentador con la suya y nada en los canales que son una marca.
class _Firma extends StatelessWidget {
  final Canal canal;
  final double tam;
  const _Firma(this.canal, {required this.tam});

  @override
  Widget build(BuildContext context) {
    final Canal c = canal;
    if (c.esMmarc) return FotoDeMmarc(tam: tam, aro: true);
    final Creador? creador = c.real ? creadorDelCanal(c.id) : null;
    if (creador != null) return FotoDeCreador(creador, tam: tam, aro: true);
    if (!kCanalesDePersona.contains(c.id)) return const SizedBox.shrink();
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: max(1.5, tam * 0.05)),
        boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 6)],
      ),
      child: CaraDePersona(c.nombre, tam: tam, color: Color(c.color), ruta: 'assets/imagenes/persona_${c.id}.webp'),
    );
  }
}

/// La flecha roja de las miniaturas, curva, con su borde blanco.
class _Flecha extends CustomPainter {
  final Offset desde, hasta;
  final double w;
  const _Flecha(this.desde, this.hasta, this.w);

  @override
  void paint(Canvas canvas, Size s) {
    final double g = max(3, w * 0.022);
    final Offset d = hasta - desde;
    // El punto de control, a un lado: la flecha se curva.
    final Offset control = desde + d / 2 + Offset(-d.dy, d.dx) * 0.35;
    final Path cuerpo = Path()
      ..moveTo(desde.dx, desde.dy)
      ..quadraticBezierTo(control.dx, control.dy, hasta.dx, hasta.dy);
    final Offset dir = hasta - control;
    final double ang = atan2(dir.dy, dir.dx);
    final double punta = g * 2.6;
    Path cabeza(double extra) {
      final double p = punta + extra;
      return Path()
        ..moveTo(hasta.dx + cos(ang) * p * 0.55, hasta.dy + sin(ang) * p * 0.55)
        ..lineTo(hasta.dx + cos(ang + 2.45) * p, hasta.dy + sin(ang + 2.45) * p)
        ..lineTo(hasta.dx + cos(ang - 2.45) * p, hasta.dy + sin(ang - 2.45) * p)
        ..close();
    }

    final Paint blanco = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = g * 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(cuerpo, blanco);
    canvas.drawPath(cabeza(g * 0.7), Paint()..color = Colors.white);
    canvas.drawPath(cuerpo, Paint()
      ..color = _kRojo
      ..style = PaintingStyle.stroke
      ..strokeWidth = g
      ..strokeCap = StrokeCap.round);
    canvas.drawPath(cabeza(0), Paint()..color = _kRojo);
  }

  @override
  bool shouldRepaint(_Flecha old) => old.desde != desde || old.hasta != hasta || old.w != w;
}

/// El círculo rojo de «mira aquí», con su borde blanco.
class _Circulo extends CustomPainter {
  final Offset centro;
  final double rx, ry, w;
  const _Circulo(this.centro, this.rx, this.ry, this.w);

  @override
  void paint(Canvas canvas, Size s) {
    final Rect r = Rect.fromCenter(center: centro, width: rx * 2, height: ry * 2);
    final double g = max(2.5, w * 0.016);
    canvas.drawOval(r, Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = g * 1.8);
    canvas.drawOval(r, Paint()
      ..color = _kRojo
      ..style = PaintingStyle.stroke
      ..strokeWidth = g);
  }

  @override
  bool shouldRepaint(_Circulo old) => old.centro != centro || old.rx != rx || old.ry != ry;
}
