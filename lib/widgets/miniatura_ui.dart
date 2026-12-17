// La miniatura de un vídeo de Tubo, como las de una app de vídeos de verdad
// (el jugador, diciembre de 2026: "que sean más parecidas a las de YouTube").
// Lo que las hace reconocibles: la cara del peleador enorme y recortada sobre
// un brillo de color, letras gordas con contorno negro y una palabra en una
// caja de color, la flecha roja, el «VS» partido en diagonal de
// las previas, el «TOP» gigante de las listas, la franja de última hora y la
// foto en blanco y negro de las historias. Todo con colores más vivos que la
// foto de partida (`_kViveza`).
//
// Cada vídeo elige su molde por su tipo (`_moldeDe`) y su semilla, así que el
// mismo vídeo se ve siempre igual. Para que Tubo vaya fluido al deslizar, nada
// de filtros, desenfoques ni capas al pintar: el color de miniatura y el brillo
// de cada peleador vienen ya hechos en sus imágenes (tool/imagenes/recortes.py),
// el de la foto de fondo se aplica al dibujarla y las sombras son duras.
// Medido (versión de medida de Windows, diciembre de 2026): guardarlas como
// imagen con toImageSync costaba más que pintarlas así, no volver a eso.
import 'dart:math';

import 'package:flutter/material.dart';

import '../creadores.dart';
import '../phone/estilo_apps.dart';
import '../theme/app_theme.dart';
import '../traduccion/traducir.dart';
import '../videos.dart';
import 'canal_ui.dart';
import 'imagenes_apps.dart';
import 'recortes_datos.dart';
import 'tx.dart';

/// Cómo se compone cada miniatura.
enum _Molde {
  /// La cara del peleador a la derecha y las letras a la izquierda.
  cara,

  /// Los dos peleadores enfrentados, partidos en diagonal, con el «VS».
  vs,

  /// El «TOP» gigante y un podio de tres caras.
  top,

  /// La técnica: como la cara, con más sitio para las letras.
  tecnica,

  /// La franja roja de última hora sobre la cara.
  noticia,

  /// En blanco y negro, como una foto de archivo.
  historia,

  /// Quien hace el vídeo, con su cara grande abajo, reaccionando al peleador
  /// (los creadores reales, diciembre de 2026: más variedad de miniaturas).
  creador,

  /// El peleador dentro de una carta coleccionable, torcida a la derecha: la
  /// de A Sobre Limpio, que abre sobres de cartas (diciembre de 2026).
  carta,
}

/// El canal de las cartas (lib/creadores.dart).
const String _kCanalDeCartas = 'asobrelimpio';

/// Si el vídeo es de un creador real con foto, que no sea MMARC (su cara no
/// se agranda: `kLadoMaximoFotoMmarc`).
bool _deCreador(Video v) {
  final Canal c = canalDe(v.canal);
  return c.real && !c.esMmarc && creadorDelCanal(c.id) != null;
}

_Molde _moldeDe(Video v) => switch (v.tipo) {
      // Las de A Sobre Limpio, casi siempre con la carta del peleador.
      'reaccion' || 'perfil' || 'previa' || 'historia' || 'directo' || 'analisis'
          when v.canal == _kCanalDeCartas && v.semilla % 5 != 1 =>
        _Molde.carta,
      // Una de cada cinco opiniones de un creador real, con su cara.
      'reaccion' || 'polemica' || 'analisis' || 'perfil' || 'noticias' when v.semilla % 5 == 2 && _deCreador(v) =>
        _Molde.creador,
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
              _Molde.creador => _creador(context, v, c, acento, texto, w, h),
              _Molde.carta => _carta(context, v, c, acento, texto, w, h),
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

  /// El peleador a la derecha, recortado con su contorno blanco, y las letras
  /// a la izquierda. También la técnica, la noticia (franja roja) y la
  /// historia (en blanco y negro).
  List<Widget> _cara(BuildContext context, Video v, Canal c, Color acento, String texto, _Molde molde, double w, double h) {
    final bool gris = molde == _Molde.historia;
    final Color brillo = gris ? Colors.white : Color.lerp(acento, Colors.white, 0.2)!;
    final bool espejo = v.semilla % 5 == 1;
    final _Pose? pose = _Pose.de(peleadorDeLaImagen(v.protagonista, v.semilla), alto: h * 1.04, w: w, h: h, espejo: espejo,
        derecha: w * 0.03, arriba: h * 0.05);
    // La flecha, en algunas: de las letras a la cara.
    final bool flecha = pose != null && molde == _Molde.cara && v.semilla % 3 == 0;
    // Nada de círculos en la cara (el jugador, diciembre de 2026: no pegan).
    final double ancho = w * (molde == _Molde.tecnica ? 0.56 : 0.54);
    // Algunas, con las letras arriba y la firma abajo.
    final bool arriba = molde == _Molde.cara && !flecha && v.semilla % 7 == 3;
    return [
      _Escena(escenaDelVideo(v), v.protagonista.isEmpty ? v.semilla : '${v.protagonista}·${v.tipo}',
          color: gris ? null : acento, espejo: v.semilla.isOdd, gris: gris),
      // El fondo, apagado: lo que manda es el peleador.
      ColoredBox(color: Colors.black.withValues(alpha: 0.3)),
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
      if (pose != null) ...[
        _Halo(pose, color: brillo),
        Positioned.fromRect(rect: pose.caja, child: _Figura(pose, brillo: brillo, gris: gris)),
      ],
      if (flecha)
        Positioned.fill(
          child: CustomPaint(
            painter: _Flecha(
              Offset(pose.cabeza.dx - w * 0.22, max(h * 0.1, pose.cabeza.dy - h * 0.16)),
              Offset(pose.cabeza.dx - pose.radioCabeza * 1.35, pose.cabeza.dy),
              w,
            ),
          ),
        ),
      if (molde == _Molde.historia)
        // El borde quemado de una foto vieja.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(radius: 0.95, colors: [Colors.transparent, Colors.black.withValues(alpha: 0.55)], stops: const [0.6, 1]),
          ),
        ),
      if (arriba)
        Positioned(left: w * 0.035, bottom: w * 0.035, child: _Firma(c, tam: h * 0.3))
      else
        Positioned(left: w * 0.035, top: w * 0.035, child: _Firma(c, tam: h * 0.3)),
      if (molde == _Molde.noticia)
        Positioned(left: 0, bottom: h * 0.13, width: w * 0.62, child: _Franja(texto, alto: h * 0.25))
      else
        Positioned(
          left: w * 0.045,
          top: arriba ? h * 0.08 : null,
          bottom: arriba ? null : h * 0.09,
          width: ancho,
          child: _Rotulo(texto, ancho: ancho, base: w * 0.105, semilla: v.semilla, acento: acento, maxLineas: 2),
        ),
    ];
  }

  /// La cara de quien hace el vídeo, grande abajo a la izquierda con el aro
  /// de su color, mirando al peleador de la derecha; las letras, arriba.
  List<Widget> _creador(BuildContext context, Video v, Canal c, Color acento, String texto, double w, double h) {
    final Creador? quien = creadorDelCanal(c.id);
    final Color brillo = Color.lerp(acento, Colors.white, 0.2)!;
    final _Pose? pose = _Pose.de(peleadorDeLaImagen(v.protagonista, v.semilla), alto: h * 1.04, w: w, h: h, espejo: v.semilla % 3 == 1,
        derecha: w * 0.01, arriba: h * 0.05);
    final double cara = min(h * 0.62, kLadoMaximoFotoMmarc);
    final double ancho = w * 0.58;
    return [
      _Escena(escenaDelVideo(v), v.protagonista.isEmpty ? v.semilla : '${v.protagonista}·${v.tipo}', color: acento, espejo: v.semilla.isOdd),
      ColoredBox(color: Colors.black.withValues(alpha: 0.34)),
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Colors.black.withValues(alpha: 0.7), Colors.black.withValues(alpha: 0)], stops: const [0.2, 0.7]),
        ),
      ),
      if (pose != null) ...[
        _Halo(pose, color: brillo),
        Positioned.fromRect(rect: pose.caja, child: _Figura(pose, brillo: brillo)),
      ],
      if (quien != null)
        Positioned(
          left: w * 0.04,
          bottom: -cara * 0.06,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              // Sombra dura, como las de las miniaturas.
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.75), offset: Offset(cara * 0.04, cara * 0.05))],
            ),
            child: FotoDeCreador(quien, tam: cara, aro: true),
          ),
        ),
      Positioned(
        left: w * 0.045,
        top: h * 0.07,
        width: ancho,
        child: _Rotulo(texto, ancho: ancho, base: w * 0.095, semilla: v.semilla, acento: acento, maxLineas: 2),
      ),
    ];
  }

  /// La carta del peleador, torcida a la derecha, con su marco, su placa con
  /// el nombre y un brillo en diagonal; las letras a la izquierda y abajo la
  /// cara de quien abre los sobres.
  List<Widget> _carta(BuildContext context, Video v, Canal c, Color acento, String texto, double w, double h) {
    final Creador? quien = creadorDelCanal(c.id);
    final String nombre = peleadorDeLaImagen(v.protagonista, v.semilla);
    final double ch = h * 0.84, cw = ch * 0.72;
    final double marco = cw * 0.045;
    final double iw = cw - 2 * marco, ih = ch - 2 * marco;
    final Color oscuro = Color.lerp(acento, Colors.black, 0.6)!;
    final Color brillo = Color.lerp(acento, Colors.white, 0.35)!;
    final _Pose? pose = _Pose.de(nombre, alto: ih * 0.9, w: iw, h: ih, espejo: v.semilla % 3 == 1, centroX: iw / 2, arriba: ih * 0.07);
    final String placa = v.protagonista.isEmpty ? '' : v.protagonista.toUpperCase();
    final double cara = min(h * 0.4, kLadoMaximoFotoMmarc);
    final double ancho = w * 0.5;
    final Widget carta = SizedBox(
      width: cw,
      height: ch,
      child: Container(
        padding: EdgeInsets.all(marco),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.black, width: max(1.0, cw * 0.012)),
          borderRadius: BorderRadius.circular(cw * 0.05),
          // Sombra dura, como las de las miniaturas.
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.8), offset: Offset(cw * 0.05, cw * 0.06))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(cw * 0.025),
          child: Stack(clipBehavior: Clip.hardEdge, children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(center: const Alignment(0, -0.25), radius: 0.95, colors: [brillo, acento, oscuro], stops: const [0, 0.45, 1]),
                ),
              ),
            ),
            // Las franjas del fondo de la carta.
            Positioned.fill(child: CustomPaint(painter: _FranjasDeCarta(Colors.white.withValues(alpha: 0.12)))),
            if (pose != null) ...[
              _Halo(pose, color: Colors.white),
              Positioned.fromRect(rect: pose.caja, child: _Figura(pose, brillo: Colors.white)),
            ],
            // El brillo de las cartas buenas: una franja clara en diagonal.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.white.withValues(alpha: 0), Colors.white.withValues(alpha: 0.32), Colors.white.withValues(alpha: 0)],
                    stops: const [0.3, 0.42, 0.54],
                  ),
                ),
              ),
            ),
            if (placa.isNotEmpty)
              Positioned(
                left: iw * 0.06,
                right: iw * 0.06,
                bottom: ih * 0.05,
                height: ih * 0.13,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: Colors.black, border: Border.all(color: acento, width: max(1.0, iw * 0.015))),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: iw * 0.04),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(placa,
                          softWrap: false,
                          style: AppTheme.display(size: ih * 0.085, color: Colors.white, weight: FontWeight.w700, spacing: 0.3).copyWith(height: 1.0)),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
    return [
      _Escena(escenaDelVideo(v), v.protagonista.isEmpty ? v.semilla : '${v.protagonista}·carta', color: acento, espejo: v.semilla.isOdd),
      ColoredBox(color: Colors.black.withValues(alpha: 0.45)),
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.55, 0),
            radius: 0.75,
            colors: [acento.withValues(alpha: 0.75), acento.withValues(alpha: 0)],
          ),
        ),
      ),
      Positioned(
        right: w * 0.08,
        top: (h - ch) / 2,
        child: Transform.rotate(angle: v.semilla.isEven ? 0.07 : -0.05, child: carta),
      ),
      if (quien != null)
        Positioned(
          left: w * 0.04,
          bottom: -cara * 0.06,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.75), offset: Offset(cara * 0.04, cara * 0.05))],
            ),
            child: FotoDeCreador(quien, tam: cara, aro: true),
          ),
        ),
      Positioned(
        left: w * 0.045,
        top: h * 0.07,
        width: ancho,
        child: _Rotulo(texto, ancho: ancho, base: w * 0.09, semilla: v.semilla, acento: acento, maxLineas: 2),
      ),
    ];
  }

  /// Los dos, partidos en diagonal: rojo contra azul y el «VS» en medio.
  List<Widget> _vs(BuildContext context, Video v, Canal c, String texto, double w, double h) {
    final String a = peleadorDeLaImagen(v.protagonista, v.semilla);
    // Que no salgan dos iguales: si al rival le toca el mismo recorte, otro.
    String b = v.rival.isEmpty ? '#${v.semilla % 991}' : v.rival;
    for (int i = 1; i < 6 && recorteDePeleador(b) == recorteDePeleador(a); i++) {
      b = '$b·$i';
    }
    final bool sinTexto = texto == 'VS' || texto.isEmpty;
    final _Pose? pa = _Pose.de(a, alto: h * 1.02, w: w, h: h, espejo: false, centroX: w * 0.25, arriba: h * 0.06);
    final _Pose? pb = _Pose.de(b, alto: h * 1.02, w: w, h: h, espejo: true, centroX: w * 0.75, arriba: h * 0.06);
    return [
      const ColoredBox(color: Color(0xFF0B0B10)),
      ClipPath(clipper: const _Mitad(izquierda: true), child: _Lado(pa, color: _kRojo, izquierda: true)),
      ClipPath(clipper: const _Mitad(izquierda: false), child: _Lado(pb, color: _kAzul, izquierda: false)),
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

  /// El «TOP» gigante a la izquierda y el podio de tres a la derecha, cada uno
  /// con su puesto junto a la cabeza.
  List<Widget> _top(BuildContext context, Video v, Canal c, Color acento, String texto, double w, double h) {
    final RegExpMatch? m = RegExp(r'^TOP\s*(\d+)$').firstMatch(texto);
    final List<String> nombres = [peleadorDeLaImagen(v.protagonista, v.semilla)];
    // Tres distintos.
    for (int i = 0; nombres.length < 3 && i < 40; i++) {
      final String n = '#${(v.semilla ~/ 7 + i * 31) % 983}';
      if (!nombres.any((x) => recorteDePeleador(x) == recorteDePeleador(n))) nombres.add(n);
    }
    while (nombres.length < 3) {
      nombres.add('#${nombres.length}');
    }
    const Color plata = Color(0xFFCFD8DC), bronce = Color(0xFFD08A4E);
    final _Pose? p2 = _Pose.de(nombres[1], alto: h * 0.7, w: w, h: h, espejo: false, centroX: w * 0.53, arriba: h * 0.32);
    final _Pose? p3 = _Pose.de(nombres[2], alto: h * 0.7, w: w, h: h, espejo: true, centroX: w * 0.91, arriba: h * 0.32);
    final _Pose? p1 = _Pose.de(nombres[0], alto: h * 0.96, w: w, h: h, espejo: v.semilla.isOdd, centroX: w * 0.72, arriba: h * 0.08);
    final double t1 = h * 0.2, t2 = h * 0.16;
    return [
      _Escena(escenaDelVideo(v), v.semilla, color: acento, espejo: v.semilla.isOdd),
      ColoredBox(color: Colors.black.withValues(alpha: 0.5)),
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.45, 0.1),
            radius: 0.8,
            colors: [acento.withValues(alpha: 0.55), acento.withValues(alpha: 0)],
          ),
        ),
      ),
      // El segundo y el tercero detrás, el primero delante; el puesto, en el
      // hombro de fuera de cada uno.
      for (final (_Pose? p, Color col, int n, double t) in [(p2, plata, 2, t2), (p3, bronce, 3, t2), (p1, _kAmarillo, 1, t1)])
        if (p != null) ...[
          Positioned.fromRect(rect: p.caja, child: _Figura(p, brillo: col)),
          Positioned(
            left: (n == 3 ? p.cabeza.dx + p.radioCabeza * 0.9 : p.cabeza.dx - p.radioCabeza * 0.9 - t).clamp(0.0, w - t),
            top: p.cabeza.dy + p.radioCabeza * 0.7,
            child: _Puesto(n, tam: t),
          ),
        ],
      Positioned(left: w * 0.035, top: w * 0.035, child: _Firma(c, tam: h * 0.22)),
      Positioned(
        left: w * 0.045,
        bottom: h * 0.07,
        width: w * 0.36,
        child: m != null
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                _Contorno('TOP', tam: h * 0.17, color: Colors.white),
                _Contorno(m.group(1)!, tam: h * 0.44, color: _kAmarillo),
              ])
            : _Rotulo(texto, ancho: w * 0.36, base: w * 0.1, semilla: v.semilla, acento: acento, maxLineas: 3),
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

/// La foto de fondo con el color de miniatura (o de archivo, en gris) y el
/// velo del color del canal. El color se pone al dibujar la foto (en su
/// pintura), no con una capa aparte: no cuesta nada al deslizar.
class _Escena extends StatelessWidget {
  final Escena escena;
  final Object clave;
  final Color? color;
  final bool espejo;
  final bool gris;
  const _Escena(this.escena, this.clave, {this.color, this.espejo = false, this.gris = false});

  @override
  Widget build(BuildContext context) {
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(builder: (context, caja) {
      final int ancho = (caja.maxWidth * dpr).round().clamp(32, 1600);
      final Widget foto = DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFF15151A),
          image: DecorationImage(
            image: ResizeImage(AssetImage(rutaDeEscena(escena, clave)), width: ancho),
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
            colorFilter: ColorFilter.matrix(gris ? _kArchivo : _kViveza),
          ),
        ),
      );
      return Stack(fit: StackFit.expand, children: [
        espejo ? Transform.flip(flipX: true, child: foto) : foto,
        if (color case final Color c)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                colors: [c.withValues(alpha: 0.42), c.withValues(alpha: 0.0)],
                stops: const [0, 0.7],
              ),
            ),
          ),
      ]);
    });
  }
}

/// Dónde va un peleador recortado en la miniatura: su caja y su cabeza.
class _Pose {
  /// El recorte (assets/imagenes/recorte_N.webp).
  final int n;
  final Rect caja;
  final bool espejo;

  /// El centro de la cara y su radio aproximado, en la miniatura.
  final Offset cabeza;
  final double radioCabeza;
  const _Pose(this.n, this.caja, this.espejo, this.cabeza, this.radioCabeza);

  /// El recorte de [nombre] con el peleador de [alto] de alto, pegado a la
  /// derecha (a [derecha] del borde) o centrado en [centroX]. La caja es algo
  /// mayor: la imagen lleva aire para el brillo (`kMargenRecorte`). Null si no
  /// hay recortes.
  static _Pose? de(String nombre,
      {required double alto, required double w, required double h, required bool espejo, double? derecha, double? centroX, required double arriba}) {
    final int n = recorteDePeleador(nombre);
    if (n < 0) return null;
    final (double prop, double cx, double cy) = kRecortes[n];
    final double margen = alto * kMargenRecorte;
    final double altoTotal = alto + margen;
    final double anchoTotal = altoTotal * prop;
    final double anchoPeleador = anchoTotal - 2 * margen;
    final double izquierda = centroX != null ? centroX - anchoPeleador / 2 : w - (derecha ?? 0) - anchoPeleador;
    final Rect caja = Rect.fromLTWH(izquierda - margen, arriba - margen, anchoTotal, altoTotal);
    final double fx = espejo ? 1 - cx : cx;
    return _Pose(n, caja, espejo, Offset(caja.left + fx * anchoTotal, caja.top + cy * altoTotal), alto * 0.085);
  }
}

/// El peleador recortado, con el contorno blanco que ya trae la imagen.
class _Figura extends StatelessWidget {
  final _Pose pose;
  final Color brillo;
  final bool gris;
  const _Figura(this.pose, {required this.brillo, this.gris = false});

  @override
  Widget build(BuildContext context) {
    // Las dos imágenes vienen hechas (tool/imagenes/recortes.py): el peleador
    // con su color de miniatura y su brillo ya difuminado, que solo se tiñe.
    // Nada de filtros ni desenfoques al pintar.
    final double w = pose.caja.width, h = pose.caja.height;
    final Widget luz = imagenDeApp(context, 'assets/imagenes/brillo_${pose.n}.webp',
        ancho: w / 2, alto: h, fit: BoxFit.fill, color: brillo.withValues(alpha: 0.9), modo: BlendMode.srcIn);
    // En gris, con una matriz al dibujarla (respeta lo transparente; el modo
    // de mezcla «saturation» pintaba una caja gris alrededor).
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    final Widget img = gris
        ? DecoratedBox(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: ResizeImage(AssetImage('assets/imagenes/recorte_${pose.n}.webp'), width: (w * dpr).round().clamp(32, 1600)),
                fit: BoxFit.fill,
                filterQuality: FilterQuality.medium,
                colorFilter: ColorFilter.matrix(_kArchivo),
              ),
            ),
          )
        : imagenDeApp(context, 'assets/imagenes/recorte_${pose.n}.webp', ancho: w, alto: h, fit: BoxFit.fill);
    final Widget figura = Stack(fit: StackFit.expand, children: [
      SizedBox(width: w, height: h, child: luz),
      img,
    ]);
    return pose.espejo ? Transform.flip(flipX: true, child: figura) : figura;
  }
}

/// La luz de color detrás de la cabeza del peleador.
class _Halo extends StatelessWidget {
  final _Pose pose;
  final Color color;
  const _Halo(this.pose, {required this.color});

  @override
  Widget build(BuildContext context) {
    final double r = pose.caja.height * 0.55;
    return Positioned(
      left: pose.cabeza.dx - r,
      top: pose.cabeza.dy - r * 0.8,
      width: r * 2,
      height: r * 2,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(colors: [color.withValues(alpha: 0.55), color.withValues(alpha: 0)]),
        ),
      ),
    );
  }
}

/// Medio «VS»: el color de su esquina, su luz y el peleador recortado.
class _Lado extends StatelessWidget {
  final _Pose? pose;
  final Color color;
  final bool izquierda;
  const _Lado(this.pose, {required this.color, required this.izquierda});

  @override
  Widget build(BuildContext context) {
    final _Pose? p = pose;
    return Stack(fit: StackFit.expand, children: [
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: izquierda ? Alignment.centerLeft : Alignment.centerRight,
            end: izquierda ? Alignment.centerRight : Alignment.centerLeft,
            colors: [Color.lerp(color, Colors.black, 0.25)!, Color.lerp(color, Colors.black, 0.75)!],
          ),
        ),
      ),
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(izquierda ? -0.5 : 0.5, -0.3),
            radius: 0.7,
            colors: [Colors.white.withValues(alpha: 0.35), Colors.white.withValues(alpha: 0)],
          ),
        ),
      ),
      if (p != null) Positioned.fromRect(rect: p.caja, child: _Figura(p, brillo: Color.lerp(color, Colors.white, 0.35)!)),
    ]);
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
      ..strokeWidth = w * 0.03);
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
          // Sombra sin desenfoque: dura, como las de las miniaturas.
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.55), offset: Offset(0, alto * 0.1))],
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
        boxShadow: [BoxShadow(color: const Color(0x99000000), offset: Offset(tam * 0.04, tam * 0.06))],
      ),
      child: Text('$n', style: AppTheme.display(size: tam * 0.62, color: Colors.black, weight: FontWeight.w700).copyWith(height: 1.0)),
    );
  }
}

/// La cara de quien hace el vídeo, en una esquina: MMARC o el creador real,
/// con su foto.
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
    return const SizedBox.shrink();
  }
}

/// Las franjas en diagonal del fondo de una carta.
class _FranjasDeCarta extends CustomPainter {
  final Color color;
  const _FranjasDeCarta(this.color);

  @override
  void paint(Canvas canvas, Size s) {
    final Paint p = Paint()..color = color;
    final double paso = s.width * 0.16;
    for (double x = -s.height; x < s.width; x += paso) {
      canvas.drawPath(
          Path()
            ..moveTo(x, s.height)
            ..lineTo(x + paso * 0.45, s.height)
            ..lineTo(x + paso * 0.45 + s.height, 0)
            ..lineTo(x + s.height, 0)
            ..close(),
          p);
    }
  }

  @override
  bool shouldRepaint(_FranjasDeCarta old) => old.color != color;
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
