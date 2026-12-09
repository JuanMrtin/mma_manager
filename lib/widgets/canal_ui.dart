// Las piezas de los canales de vídeo que se ven fuera de la app Tubo también:
// el avatar de un canal (la foto de MMARC en Tubo, en las redes y en la
// prensa) y la miniatura de un vídeo. Nada se anima: se pintan una vez y,
// con su RepaintBoundary, no se repintan al desplazar la lista.
import 'package:flutter/material.dart';

import '../phone/estilo_apps.dart';
import '../theme/app_theme.dart';
import '../videos.dart';
import 'tx.dart';

/// La foto de MMARC, recortada en círculo. [tam] en puntos.
class FotoDeMmarc extends StatelessWidget {
  final double tam;
  const FotoDeMmarc({super.key, this.tam = 40});

  @override
  Widget build(BuildContext context) {
    final int px = (tam * MediaQuery.devicePixelRatioOf(context)).ceil();
    return ClipOval(
      child: Image.asset(kFotoMmarc,
          width: tam, height: tam, fit: BoxFit.cover, cacheWidth: px, filterQuality: FilterQuality.medium,
          errorBuilder: (_, _, _) => _Iniciales('MMARC', const Color(kColorMmarc), tam)),
    );
  }
}

const int kColorMmarc = 0xFFE10600;

/// El avatar de un canal: la foto de MMARC, y las iniciales en su color para
/// los demás.
class AvatarDeCanal extends StatelessWidget {
  final Canal canal;
  final double tam;
  const AvatarDeCanal(this.canal, {super.key, this.tam = 36});

  @override
  Widget build(BuildContext context) {
    if (canal.esMmarc) return FotoDeMmarc(tam: tam);
    return _Iniciales(canal.nombre, Color(canal.color), tam);
  }
}

class _Iniciales extends StatelessWidget {
  final String nombre;
  final Color color;
  final double tam;
  const _Iniciales(this.nombre, this.color, this.tam);

  @override
  Widget build(BuildContext context) {
    final List<String> palabras = nombre.split(' ').where((w) => w.length > 2 || w == nombre).toList();
    final String ini = palabras.take(2).map((w) => w[0]).join().toUpperCase();
    return Container(
      width: tam,
      height: tam,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, Color.lerp(color, Colors.black, 0.55)!],
        ),
      ),
      alignment: Alignment.center,
      child: Text(ini,
          style: AppTheme.body(size: tam * 0.38, color: Colors.white, weight: FontWeight.w900, height: 1)
              .copyWith(letterSpacing: -0.5)),
    );
  }
}

/// Las iniciales del protagonista de un vídeo ("Ilia Topuria" → "IT").
String inicialesDe(String nombre) {
  final List<String> p = nombre.split(' ').where((w) => w.isNotEmpty && w[0].toUpperCase() != w[0].toLowerCase()).toList();
  if (p.isEmpty) return '';
  return (p.length == 1 ? p.first[0] : '${p.first[0]}${p.last[0]}').toUpperCase();
}

IconData _iconoDeTipo(String tipo) => switch (tipo) {
      'reaccion' => Icons.sentiment_very_satisfied,
      'polemica' => Icons.gavel,
      'previa' => Icons.compare_arrows,
      'ranking' => Icons.format_list_numbered,
      'lista' => Icons.format_list_numbered,
      'historia' => Icons.history_edu,
      'tecnica' => Icons.sports_martial_arts,
      'noticias' => Icons.campaign,
      'directo' => Icons.sensors,
      'perfil' => Icons.person,
      _ => Icons.sports_mma,
    };

/// La miniatura de un vídeo, 16:9: el color del canal, el texto grande que
/// pone el creador y la duración. Las de MMARC llevan su cabecera de fondo,
/// como sus miniaturas rojas.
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
    final Color color = Color(c.color);
    final bool mmarc = c.esMmarc;
    final String ini = inicialesDe(v.protagonista);
    // Dos colores para el texto, como las miniaturas de verdad.
    final Color tinta = mmarc ? Colors.white : (v.semilla.isEven ? Colors.white : const Color(0xFFFFE14D));
    return RepaintBoundary(
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radio),
          child: LayoutBuilder(builder: (context, caja) {
            final double w = caja.maxWidth;
            return Stack(fit: StackFit.expand, children: [
              if (mmarc)
                Image.asset(kCabeceraMmarc,
                    fit: BoxFit.cover,
                    // La cabecera es muy ancha: cada vídeo enseña otra parte.
                    alignment: Alignment(-1 + (v.semilla % 5) * 0.5, 0),
                    cacheWidth: (w * 3 * MediaQuery.devicePixelRatioOf(context)).clamp(200, 1330).round(),
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (_, _, _) => const ColoredBox(color: Color(kColorMmarc)))
              else
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(-1 + (v.semilla % 3) * 0.5, -1),
                      end: Alignment.bottomRight,
                      colors: [
                        Color.lerp(color, Colors.black, 0.15)!,
                        Color.lerp(color, Colors.black, 0.72)!,
                        const Color(0xFF0B0B0B),
                      ],
                      stops: const [0, 0.55, 1],
                    ),
                  ),
                ),
              if (mmarc)
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerRight,
                      end: Alignment.centerLeft,
                      colors: [Color(0x00000000), Color(0xCC000000)],
                    ),
                  ),
                ),
              if (!mmarc && ini.isNotEmpty)
                Align(
                  alignment: const Alignment(0.92, 0.2),
                  child: Text(ini,
                      style: AppTheme.display(size: w * 0.36, color: Colors.white.withValues(alpha: 0.16), spacing: -2)),
                ),
              if (!mmarc && ini.isEmpty)
                Align(
                  alignment: const Alignment(0.85, 0),
                  child: Icon(_iconoDeTipo(v.tipo), size: w * 0.3, color: Colors.white.withValues(alpha: 0.14)),
                ),
              // El texto de la miniatura.
              Positioned(
                left: w * 0.05,
                right: w * (mmarc ? 0.3 : 0.25),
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
