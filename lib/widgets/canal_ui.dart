// Las piezas de los canales de vídeo que se ven fuera de la app Tubo también:
// el avatar de un canal (la foto de MMARC en Tubo, en las redes y en la
// prensa; el logo de los demás), su cabecera y la miniatura de un vídeo.
//
// Los logos, las cabeceras, los pabellones de fondo, los peleadores y las caras
// de los creadores y de quien comenta son imágenes pintadas por
// `tool/imagenes/generar.py` (`imagenes_apps.dart`); si falta alguna, se pinta
// en vector como antes. Lo que no sale de ahí son los creadores reales
// (lib/creadores.dart): su foto (`FotoDeCreador`, 384 px; MMARC con
// `FotoDeMmarc`) y su cabecera, de sus perfiles y con su permiso. Ninguna se
// enseña a más de `kLadoMaximoFotoMmarc`: nada la estira.
// Nada se anima: se pinta una vez y, con su RepaintBoundary, no se repinta al
// desplazar la lista.
import 'dart:math';

import 'package:flutter/material.dart';

import '../phone/estilo_apps.dart';
import '../creadores.dart';
import '../theme/app_theme.dart';
import '../videos.dart';
import 'imagenes_apps.dart';
import 'tx.dart';

/// Lo más grande que se enseña la foto de un creador (puntos): son de 384 px,
/// así que hasta aquí se ven nítidas en cualquier pantalla.
const double kLadoMaximoFotoMmarc = 128;

/// La foto de MMARC, recortada en círculo. [tam] en puntos.
class FotoDeMmarc extends StatelessWidget {
  final double tam;

  /// Con un aro de su rojo alrededor (en las miniaturas y portadas).
  final bool aro;
  const FotoDeMmarc({super.key, this.tam = 40, this.aro = false});

  @override
  Widget build(BuildContext context) {
    final double lado = min(tam, kLadoMaximoFotoMmarc);
    final int px = (lado * MediaQuery.devicePixelRatioOf(context)).ceil();
    final Widget foto = ClipOval(
      child: Image.asset(kFotoMmarc,
          width: lado,
          height: lado,
          fit: BoxFit.cover,
          alignment: const Alignment(0, -0.2),
          cacheWidth: px,
          filterQuality: FilterQuality.medium,
          errorBuilder: (_, _, _) => _Emblema(_kEmblemaMmarc, lado)),
    );
    if (!aro) return foto;
    return Container(
      padding: EdgeInsets.all(lado * 0.045),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [Color(0xFFFF4A2E), Color(kColorMmarc), Color(0xFF7A0400)]),
        boxShadow: [BoxShadow(color: Color(0x99000000), blurRadius: 10, offset: Offset(0, 3))],
      ),
      child: foto,
    );
  }
}

const int kColorMmarc = 0xFFE10600;

// ── EL LOGO DE CADA CANAL ──────────────────────────────────────────────────

/// Cómo se ve un canal: su icono, la trama de sus miniaturas y cabecera, y la
/// letra de su logo si no lleva icono.
class _Marca {
  final IconData icono;
  final _Trama trama;
  const _Marca(this.icono, this.trama);
}

enum _Trama { red, rayas, rejilla, rayos, puntos, barras }

const _Marca _kEmblemaMmarc = _Marca(Icons.play_arrow_rounded, _Trama.rayas);

const Map<String, _Marca> _kMarcas = {
  kIdMmarc: _kEmblemaMmarc,
  'sala': _Marca(Icons.analytics_outlined, _Trama.rejilla),
  'rincon': _Marca(Icons.newspaper, _Trama.rayas),
  'grada': _Marca(Icons.stadium, _Trama.rayos),
  'reja': _Marca(Icons.fence, _Trama.red),
  'datos': _Marca(Icons.bar_chart_rounded, _Trama.barras),
  'diez': _Marca(Icons.timer_outlined, _Trama.rayas),
  'lab': _Marca(Icons.science_outlined, _Trama.puntos),
  'kiko': _Marca(Icons.mic_rounded, _Trama.rayos),
  'historias': _Marca(Icons.auto_stories_outlined, _Trama.puntos),
  'tecnica': _Marca(Icons.sports_martial_arts, _Trama.red),
};

_Marca _marcaDe(Canal c) => _kMarcas[c.id] ?? const _Marca(Icons.sports_mma, _Trama.red);

/// La foto de un creador real (lib/creadores.dart), recortada en círculo; con
/// [aro], uno de su color alrededor. Si falta el archivo, su inicial.
class FotoDeCreador extends StatelessWidget {
  final Creador creador;
  final double tam;
  final bool aro;
  const FotoDeCreador(this.creador, {super.key, this.tam = 40, this.aro = false});

  @override
  Widget build(BuildContext context) {
    if (creador.id == kCreadorMmarc) return FotoDeMmarc(tam: tam, aro: aro);
    final double lado = min(tam, kLadoMaximoFotoMmarc);
    final int px = (lado * MediaQuery.devicePixelRatioOf(context)).ceil();
    final Color color = Color(creador.color);
    final Widget foto = ClipOval(
      child: Image.asset(creador.foto,
          width: lado,
          height: lado,
          fit: BoxFit.cover,
          cacheWidth: px,
          filterQuality: FilterQuality.medium,
          errorBuilder: (_, _, _) => CaraDePersona(creador.nombreX, tam: lado, color: color)),
    );
    if (!aro) return foto;
    return Container(
      padding: EdgeInsets.all(lado * 0.045),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
            colors: [Color.lerp(color, Colors.white, 0.3)!, color, Color.lerp(color, Colors.black, 0.5)!]),
        boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 10, offset: Offset(0, 3))],
      ),
      child: foto,
    );
  }
}

/// El avatar de un canal: la foto de su creador si es real, y el logo de los
/// demás.
class AvatarDeCanal extends StatelessWidget {
  final Canal canal;
  final double tam;
  const AvatarDeCanal(this.canal, {super.key, this.tam = 36});

  @override
  Widget build(BuildContext context) {
    if (canal.esMmarc) return FotoDeMmarc(tam: tam);
    final Creador? creador = canal.real ? creadorDelCanal(canal.id) : null;
    if (creador != null) return FotoDeCreador(creador, tam: tam);
    if (kCanalesDePersona.contains(canal.id)) return CaraDePersona(canal.nombre, tam: tam, color: Color(canal.color), ruta: 'assets/imagenes/persona_${canal.id}.webp');
    return SizedBox(
      width: tam,
      height: tam,
      child: imagenDeApp(context, 'assets/imagenes/canal_${canal.id}.webp',
          ancho: tam, alto: tam, siFalta: _Emblema(_marcaDe(canal), tam, color: Color(canal.color))),
    );
  }
}

/// Los canales que son una persona y salen con su cara (el que reacciona en
/// directo); los demás son una marca y llevan su logo.
const Set<String> kCanalesDePersona = {'kiko'};

/// El peleador de una miniatura o de una cabecera: el protagonista, o uno
/// que sale de [semilla] si el vídeo no habla de nadie.
String peleadorDeLaImagen(String protagonista, int semilla) =>
    protagonista.isNotEmpty ? protagonista : '#${semilla % 997}';

/// La foto de la miniatura de un vídeo, según de qué va.
Escena escenaDelVideo(Video v) => switch (v.tipo) {
      'previa' => Escena.careo,
      'historia' => Escena.historia,
      'noticias' => Escena.prensa,
      'tecnica' => v.semilla.isEven ? Escena.suelo : Escena.entreno,
      'analisis' => v.semilla % 3 == 0 ? Escena.suelo : Escena.golpe,
      'reaccion' || 'polemica' || 'directo' => v.semilla.isEven ? Escena.golpe : Escena.celebra,
      _ => v.semilla % 3 == 0 ? Escena.celebra : Escena.guardia,
    };

/// El logo de un canal: su color en degradado, un aro fino y su icono.
class _Emblema extends StatelessWidget {
  final _Marca marca;
  final double tam;
  final Color color;
  const _Emblema(this.marca, this.tam, {this.color = const Color(kColorMmarc)});

  @override
  Widget build(BuildContext context) {
    final Color claro = Color.lerp(color, Colors.white, 0.18)!;
    final Color oscuro = Color.lerp(color, Colors.black, 0.62)!;
    // Sobre un color claro (amarillo, verde), el icono va oscuro.
    final bool fondoClaro = color.computeLuminance() > 0.45;
    return SizedBox(
      width: tam,
      height: tam,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: const Alignment(-0.35, -0.45),
            radius: 1.05,
            colors: [claro, color, oscuro],
            stops: const [0, 0.45, 1],
          ),
        ),
        child: Stack(alignment: Alignment.center, children: [
          // El aro de dentro, como el canto de una moneda.
          Container(
            width: tam * 0.84,
            height: tam * 0.84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                  color: (fondoClaro ? Colors.black : Colors.white).withValues(alpha: 0.22), width: max(1, tam * 0.025)),
            ),
          ),
          Icon(marca.icono, size: tam * 0.5, color: fondoClaro ? const Color(0xFF1A1206) : Colors.white),
        ]),
      ),
    );
  }
}

// ── LA TRAMA DE CADA CANAL ─────────────────────────────────────────────────

/// El dibujo de fondo de las miniaturas y la cabecera de un canal: la red de
/// la jaula, rayas, una rejilla, rayos, puntos o barras. Se pinta una vez.
class _PintaTrama extends CustomPainter {
  final _Trama trama;
  final Color color;
  final int semilla;
  const _PintaTrama(this.trama, this.color, this.semilla);

  @override
  void paint(Canvas canvas, Size s) {
    final Paint p = Paint()
      ..color = color
      ..strokeWidth = max(1, s.shortestSide / 120)
      ..style = PaintingStyle.stroke;
    switch (trama) {
      case _Trama.red:
        final double paso = s.shortestSide / 7;
        for (double x = -s.height; x < s.width + s.height; x += paso) {
          canvas.drawLine(Offset(x, 0), Offset(x + s.height, s.height), p);
          canvas.drawLine(Offset(x + s.height, 0), Offset(x, s.height), p);
        }
      case _Trama.rayas:
        p
          ..style = PaintingStyle.fill
          ..color = color;
        final double ancho = s.width / 14;
        for (double x = -s.height; x < s.width; x += ancho * 2.4) {
          canvas.drawPath(
              Path()
                ..moveTo(x, s.height)
                ..lineTo(x + ancho, s.height)
                ..lineTo(x + ancho + s.height * 0.6, 0)
                ..lineTo(x + s.height * 0.6, 0)
                ..close(),
              p);
        }
      case _Trama.rejilla:
        final double paso = s.shortestSide / 6;
        for (double x = paso / 2; x < s.width; x += paso) {
          canvas.drawLine(Offset(x, 0), Offset(x, s.height), p);
        }
        for (double y = paso / 2; y < s.height; y += paso) {
          canvas.drawLine(Offset(0, y), Offset(s.width, y), p);
        }
        // La flecha que sube, como en una gráfica.
        final Random r = Random(semilla);
        final Path l = Path()..moveTo(0, s.height * 0.85);
        for (int i = 1; i <= 6; i++) {
          l.lineTo(s.width * i / 6, s.height * (0.85 - i * 0.11 + (r.nextDouble() - 0.5) * 0.12));
        }
        canvas.drawPath(l, p..strokeWidth = max(2, s.shortestSide / 45));
      case _Trama.rayos:
        p
          ..style = PaintingStyle.fill
          ..color = color;
        final Offset centro = Offset(s.width * 0.78, s.height * 0.45);
        const int n = 18;
        final double radio = s.longestSide * 1.2;
        for (int i = 0; i < n; i += 2) {
          final double a0 = i * 2 * pi / n, a1 = (i + 1) * 2 * pi / n;
          canvas.drawPath(
              Path()
                ..moveTo(centro.dx, centro.dy)
                ..lineTo(centro.dx + cos(a0) * radio, centro.dy + sin(a0) * radio)
                ..lineTo(centro.dx + cos(a1) * radio, centro.dy + sin(a1) * radio)
                ..close(),
              p);
        }
      case _Trama.puntos:
        p
          ..style = PaintingStyle.fill
          ..color = color;
        final double paso = s.shortestSide / 9;
        for (double y = paso / 2; y < s.height; y += paso) {
          for (double x = paso / 2; x < s.width; x += paso) {
            // Más grandes hacia la derecha: semitono.
            canvas.drawCircle(Offset(x, y), paso * 0.08 + paso * 0.22 * (x / s.width), p);
          }
        }
      case _Trama.barras:
        p
          ..style = PaintingStyle.fill
          ..color = color;
        final Random r = Random(semilla);
        const int n = 9;
        final double ancho = s.width / (n * 1.5);
        for (int i = 0; i < n; i++) {
          final double alto = s.height * (0.18 + 0.12 * i / n + r.nextDouble() * 0.45);
          canvas.drawRect(Rect.fromLTWH(i * ancho * 1.5 + ancho * 0.25, s.height - alto, ancho, alto), p);
        }
    }
  }

  @override
  bool shouldRepaint(covariant _PintaTrama old) => old.trama != trama || old.color != color || old.semilla != semilla;
}

/// El fondo de un canal: su color en degradado, su trama y una luz.
class _FondoDeCanal extends StatelessWidget {
  final Canal canal;
  final int semilla;
  const _FondoDeCanal(this.canal, this.semilla);

  @override
  Widget build(BuildContext context) {
    final Color color = canal.esMmarc ? const Color(kColorMmarc) : Color(canal.color);
    return Stack(fit: StackFit.expand, children: [
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(-1 + (semilla % 3) * 0.5, -1),
            end: Alignment.bottomRight,
            colors: canal.esMmarc
                ? const [Color(0xFFB00500), Color(0xFF4A0200), Color(0xFF0E0303)]
                : [
                    // Un color claro (amarillo, dorado) se apaga más, para
                    // que el texto se lea encima.
                    Color.lerp(color, Colors.black, color.computeLuminance() > 0.45 ? 0.38 : 0.12)!,
                    Color.lerp(color, Colors.black, 0.7)!,
                    const Color(0xFF0B0B0B),
                  ],
            stops: const [0, 0.55, 1],
          ),
        ),
      ),
      CustomPaint(painter: _PintaTrama(_marcaDe(canal).trama, Colors.white.withValues(alpha: 0.07), semilla)),
      // La luz de arriba a la derecha, como un foco.
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.7, -0.8),
            radius: 0.9,
            colors: [Color.lerp(color, Colors.white, 0.35)!.withValues(alpha: 0.35), Colors.transparent],
          ),
        ),
      ),
    ]);
  }
}

// ── LA CABECERA DE UN CANAL ────────────────────────────────────────────────

/// La cabecera de la página de un canal. La de MMARC es la suya (1330 px de
/// ancho, más que la pantalla); la de los demás, su fondo con el logo y el
/// nombre.
class CabeceraDeCanal extends StatelessWidget {
  final Canal canal;
  const CabeceraDeCanal(this.canal, {super.key});

  @override
  Widget build(BuildContext context) {
    final Canal c = canal;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: 1330 / 209,
        child: LayoutBuilder(builder: (context, caja) {
          final double h = caja.maxHeight;
          final String? suya = c.esMmarc ? kCabeceraMmarc : (c.real ? creadorDelCanal(c.id)?.cabecera : null);
          if (suya != null) {
            return Image.asset(suya,
                fit: BoxFit.cover,
                cacheWidth: (caja.maxWidth * MediaQuery.devicePixelRatioOf(context)).round().clamp(200, 1500),
                filterQuality: FilterQuality.medium,
                errorBuilder: (_, _, _) => _FondoDeCanal(c, 0));
          }
          // La de los demás, pintada (tool/imagenes); si falta, en vector.
          return imagenDeApp(context, 'assets/imagenes/cabecera_${c.id}.webp',
              ancho: caja.maxWidth,
              alto: h,
              siFalta: Stack(fit: StackFit.expand, children: [
                _FondoDeCanal(c, c.nombre.length),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: h * 0.35),
                  child: Row(children: [
                    _Emblema(_marcaDe(c), h * 0.62, color: Color(c.color)),
                    SizedBox(width: h * 0.2),
                    Expanded(
                      child: Text(c.nombre.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.fade,
                          softWrap: false,
                          style: AppTheme.display(size: h * 0.3, color: Colors.white, spacing: 1.5)),
                    ),
                  ]),
                ),
              ]));
        }),
      ),
    );
  }
}

// ── LA MINIATURA DE UN VÍDEO ───────────────────────────────────────────────

/// La miniatura de un vídeo, 16:9: el fondo de su canal, el texto grande que
/// pone el creador y la duración. Las de MMARC, en su rojo, con su cara
/// pequeña en un aro (nunca estirada) y su nombre de fondo.
class Miniatura extends StatelessWidget {
  final Video video;

  /// Lo visto (0 a 1): la barra roja de abajo.
  final double visto;
  final double radio;

  /// Grande (en la página del vídeo): texto más grande y sin la duración.
  final bool grande;
  const Miniatura(this.video, {super.key, this.visto = 0, this.radio = 12, this.grande = false});

  @override
  Widget build(BuildContext context) {
    final Video v = video;
    final Canal c = canalDe(v.canal);
    final bool mmarc = c.esMmarc;
    final bool presentador = kCanalesDePersona.contains(c.id);
    final Creador? creador = c.real && !mmarc ? creadorDelCanal(c.id) : null;
    // Dos colores para el texto, como las miniaturas de verdad.
    // Sobre un canal amarillo o dorado, siempre blanco.
    final bool claro = Color(c.color).computeLuminance() > 0.45;
    final Color tinta = mmarc || claro || v.semilla.isEven ? Colors.white : const Color(0xFFFFE14D);
    return RepaintBoundary(
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radio),
          child: LayoutBuilder(builder: (context, caja) {
            final double w = caja.maxWidth, h = caja.maxHeight;
            final double cara = min(h * 0.4, kLadoMaximoFotoMmarc);
            final bool caraAcara = v.tipo == 'previa';
            return Stack(fit: StackFit.expand, children: [
              FotoDeEscena(escenaDelVideo(v), v.protagonista.isEmpty ? v.semilla : '${v.protagonista}·${v.tipo}',
                  color: mmarc ? const Color(kColorMmarc) : Color(c.color), espejo: v.semilla.isOdd),
              if (mmarc)
                // Su nombre de fondo, enorme y apenas visible.
                Positioned(
                  left: -w * 0.02,
                  top: -h * 0.12,
                  child: Text('MMARC',
                      style: AppTheme.display(size: h * 0.62, color: Colors.white.withValues(alpha: 0.07), spacing: -1)),
                ),
              // El suelo, en sombra: el peleador se funde por abajo.
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withValues(alpha: 0.5)],
                    stops: const [0.6, 1],
                  ),
                ),
              ),
              // Una sombra bajo el texto, para que se lea encima del luchador.
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Colors.black.withValues(alpha: 0.55), Colors.transparent],
                    stops: const [0.3, 0.7],
                  ),
                ),
              ),
              // La cara de quien hace el vídeo, arriba a la izquierda: MMARC
              // (su foto, como mucho a 64) o el que reacciona.
              if (mmarc)
                Positioned(left: w * 0.045, top: w * 0.04, child: FotoDeMmarc(tam: cara, aro: true))
              else if (creador != null)
                Positioned(left: w * 0.045, top: w * 0.04, child: FotoDeCreador(creador, tam: cara, aro: true))
              else if (presentador)
                Positioned(
                  left: w * 0.045,
                  top: w * 0.04,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: max(1.5, cara * 0.05)),
                      boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 6)],
                    ),
                    child: CaraDePersona(c.nombre, tam: cara, color: Color(c.color), ruta: 'assets/imagenes/persona_${c.id}.webp'),
                  ),
                ),
              // El texto de la miniatura.
              Positioned(
                left: w * 0.05,
                right: w * (caraAcara ? 0.5 : 0.42),
                bottom: w * 0.1,
                child: Tx(v.miniatura,
                    maxLines: 2,
                    overflow: TextOverflow.clip,
                    style: AppTheme.display(size: w * (grande ? 0.085 : 0.09), color: tinta, spacing: 0.2, weight: FontWeight.w700)
                        .copyWith(height: 1.0, shadows: const [
                      Shadow(color: Color(0xE6000000), blurRadius: 0, offset: Offset(2, 2)),
                      Shadow(color: Color(0x99000000), blurRadius: 8),
                    ])),
              ),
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
            ]);
          }),
        ),
      ),
    );
  }
}

// ── LA PORTADA DE SU COLUMNA ───────────────────────────────────────────────

/// La foto de una columna de MMARC en la prensa: su rojo, la red de la jaula,
/// su nombre de fondo y su cara pequeña con su firma. Sin estirar nada.
class PortadaDeMmarc extends StatelessWidget {
  final double alto;

  /// El peleador del que habla, a la derecha.
  final String? peleador;
  const PortadaDeMmarc({super.key, required this.alto, this.peleador});

  @override
  Widget build(BuildContext context) {
    final double cara = min(alto * 0.34, kLadoMaximoFotoMmarc);
    return LayoutBuilder(builder: (context, caja) {
      final double w = caja.maxWidth;
      return Stack(fit: StackFit.expand, children: [
        if (peleador case final String p)
          FotoDeEscena(Escena.guardia, p, color: const Color(kColorMmarc), espejo: true)
        else
          const FotoDeEscena(Escena.pabellon, 2, color: Color(kColorMmarc)),
        // Oscuro abajo, donde va su firma.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black.withValues(alpha: 0.6)],
              stops: const [0.4, 1],
            ),
          ),
        ),
        Positioned(
          right: -w * 0.03,
          top: alto * 0.04,
          child: Text('MMARC',
              style: AppTheme.display(size: alto * 0.42, color: Colors.white.withValues(alpha: 0.09), spacing: -1)),
        ),
        Positioned(
          left: alto * 0.1,
          bottom: alto * 0.1,
          child: Row(children: [
            FotoDeMmarc(tam: cara, aro: true),
            SizedBox(width: cara * 0.25),
            Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text('MMARC', style: AppTheme.display(size: max(14, cara * 0.36), color: Colors.white, spacing: 1)),
              Tx('OPINIÓN',
                  style: AppTheme.label(size: max(9, cara * 0.17), color: Colors.white.withValues(alpha: 0.75))),
            ]),
          ]),
        ),
      ]);
    });
  }
}

/// El logo de Tubo: un círculo con su degradado y el triángulo de reproducir,
/// y el nombre al lado. Propio: ni la forma ni el color de otra app.
class LogoTubo extends StatelessWidget {
  final double alto;
  const LogoTubo({super.key, this.alto = 24});

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: alto,
          height: alto,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFF8A3D), VideoColors.marca, VideoColors.marcaOscuro],
            ),
          ),
          alignment: const Alignment(0.18, 0),
          child: Icon(Icons.play_arrow_rounded, size: alto * 0.78, color: Colors.white),
        ),
        SizedBox(width: alto * 0.22),
        Tx('Tubo',
            style: AppTheme.body(size: alto * 0.92, color: VideoColors.texto, weight: FontWeight.w900, height: 1)
                .copyWith(letterSpacing: -1.1)),
      ]);
}
