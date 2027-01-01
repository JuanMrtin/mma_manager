// Las piezas de la pantalla de pelea, para todas las disciplinas: la jaula
// (FightScreen, lib/main.dart) y los tapices y tatamis (lib/tatami_screen.dart)
// se ven igual porque se pintan con lo mismo.
import 'package:flutter/material.dart';

import '../esquina.dart';
import '../fighter.dart' show apellidoDe;
import '../sfx_service.dart';
import '../theme/app_theme.dart';
import '../theme/marca.dart';
import 'anim.dart';
import 'kit.dart';
import 'tx.dart';

/// Barra de vida: se vacía desde fuera hacia el centro, como en un juego de
/// lucha. Cada peleador tiene la suya pegada a la línea central.
class BarraDeDuelo extends StatelessWidget {
  final double valor, alto;
  final Color color;
  final bool tuyo;

  const BarraDeDuelo(this.valor, this.color, {super.key, required this.alto, required this.tuyo});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: alto,
        child: DecoratedBox(
          decoration: ShapeDecoration(color: const Color(0xFF33232A), shape: CintaBorder(caida: alto * 0.5)),
          child: AnimatedFractionallySizedBox(
            duration: AppMotion.of(context, AppMotion.medium),
            curve: AppMotion.enter,
            alignment: tuyo ? Alignment.centerRight : Alignment.centerLeft,
            widthFactor: valor.clamp(0.0, 1.0),
            heightFactor: 1,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: CintaBorder(caida: alto * 0.5),
                gradient: LinearGradient(
                  begin: tuyo ? Alignment.centerRight : Alignment.centerLeft,
                  end: tuyo ? Alignment.centerLeft : Alignment.centerRight,
                  colors: [Color.alphaBlend(Colors.black.withValues(alpha: 0.25), color), color],
                ),
              ),
            ),
          ),
        ),
      );
}

/// Una barra pequeña con su rótulo (cuerpo, piernas, cardio).
class BarraMenorDeDuelo extends StatelessWidget {
  final String etiqueta;
  final double valor;
  final Color color;
  final bool tuyo;

  const BarraMenorDeDuelo(this.etiqueta, this.valor, this.color, this.tuyo, {super.key});

  @override
  Widget build(BuildContext context) {
    final Widget texto = SizedBox(
      width: 50,
      child: Tx(etiqueta,
          textAlign: tuyo ? TextAlign.left : TextAlign.right, maxLines: 1, style: AppTheme.label(size: 8)),
    );
    final Widget barra = Expanded(
      child: BarraDeDuelo(valor, valor < 0.25 ? AppColors.danger : color.withValues(alpha: 0.75), alto: 4, tuyo: tuyo),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(children: tuyo ? [texto, barra] : [barra, texto]),
    );
  }
}

/// Bloque de color con el nombre: el marcador de Draft to Glory.
class BloqueDeNombre extends StatelessWidget {
  final String nombre;
  final Color color;
  final bool tuyo, sangra;

  const BloqueDeNombre(this.nombre, this.color, {super.key, required this.tuyo, this.sangra = false});

  @override
  Widget build(BuildContext context) {
    final Color fondo = Color.alphaBlend(Colors.black.withValues(alpha: 0.30), color);
    final Color tinta = fondo.computeLuminance() > 0.45 ? AppColors.bg : Colors.white;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: tuyo ? Alignment.centerLeft : Alignment.centerRight,
          end: tuyo ? Alignment.centerRight : Alignment.centerLeft,
          colors: [fondo, Color.alphaBlend(Colors.black.withValues(alpha: 0.35), fondo)],
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: tuyo ? Alignment.centerLeft : Alignment.centerRight,
      child: Row(
        mainAxisAlignment: tuyo ? MainAxisAlignment.start : MainAxisAlignment.end,
        children: [
          if (sangra && !tuyo) ...[
            Icon(Icons.bloodtype, color: tinta, size: 14),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Tx(apellidoDe(nombre),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: tuyo ? TextAlign.left : TextAlign.right,
                style: AppTheme.display(size: 19, color: tinta).copyWith(height: 1.05)),
          ),
          if (sangra && tuyo) ...[
            const SizedBox(width: 5),
            Icon(Icons.bloodtype, color: tinta, size: 14),
          ],
        ],
      ),
    );
  }
}

/// El marcador sobre el metal y el reloj debajo, sobre negro.
class TanteoCentral extends StatelessWidget {
  final String marcador, reloj;
  final bool acabada;

  const TanteoCentral({super.key, required this.marcador, required this.reloj, required this.acabada});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 100,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                gradient: Marca.metal,
                border: Border.symmetric(vertical: BorderSide(color: Marca.tinta, width: 3)),
              ),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Tx(marcador, style: AppTheme.display(size: 32, color: Marca.tinta)),
              ),
            ),
          ),
          Container(
            height: 26,
            color: AppColors.bg,
            alignment: Alignment.center,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: acabada ? AppColors.muted : AppColors.gold,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Tx(reloj, style: AppTheme.stat(size: 16)),
            ]),
          ),
        ]),
      );
}

/// Quién lleva la iniciativa (de -1 a 1): la barra crece hacia su lado.
class TiraDeIniciativa extends StatelessWidget {
  final double momento;
  const TiraDeIniciativa(this.momento, {super.key});

  @override
  Widget build(BuildContext context) {
    final double m = momento.clamp(-1.0, 1.0);
    return Row(children: [
      Expanded(child: BarraDeDuelo(m > 0 ? m : 0, AppTheme.skin.ink, alto: 3, tuyo: true)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Tx('INICIATIVA', style: AppTheme.label(size: 8)),
      ),
      Expanded(child: BarraDeDuelo(m < 0 ? -m : 0, AppTheme.rival, alto: 3, tuyo: false)),
    ]);
  }
}

/// La franja de arriba: cerrar, el asalto y cómo están.
class FranjaDeRetransmision extends StatelessWidget {
  final VoidCallback alCerrar;
  final String titulo, estado;
  final String? de;
  final Color estadoColor;

  const FranjaDeRetransmision(
      {super.key, required this.alCerrar, required this.titulo, this.de, this.estado = '', required this.estadoColor});

  @override
  Widget build(BuildContext context) => Container(
        color: AppColors.surface,
        padding: const EdgeInsets.fromLTRB(4, 2, 14, 2),
        child: Row(children: [
          Pressable(
            onTap: alCerrar,
            child: const Padding(
              padding: EdgeInsets.all(10),
              child: Icon(Icons.close, color: AppColors.muted, size: 20),
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 170),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(children: [
                Tx(titulo, style: AppTheme.display(size: 19)),
                if (de != null) ...[
                  const SizedBox(width: 5),
                  Tx(de!, style: AppTheme.body(size: 12.5, color: AppColors.muted)),
                ],
              ]),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: estado.isEmpty
                  ? const SizedBox.shrink()
                  : FittedBox(fit: BoxFit.scaleDown, child: TagChip(estado, color: estadoColor)),
            ),
          ),
        ]),
      );
}

class SeparadorDeAsalto extends StatelessWidget {
  final String texto;
  const SeparadorDeAsalto(this.texto, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 10),
        child: Row(children: [
          const SlashMark(color: AppColors.gold),
          const SizedBox(width: 8),
          Tx(texto, style: AppTheme.display(size: 13, color: AppColors.gold)),
          const SizedBox(width: 10),
          Expanded(child: Container(height: 1, color: AppColors.border)),
        ]),
      );
}

/// Un botón de la fila de tácticas.
class BotonDeTactica extends StatelessWidget {
  final IconData icono;
  final String etiqueta;
  final bool elegida;
  final VoidCallback onTap;

  /// Cuánto te va a salir, de 0 a 1 (`FightEngine.mandoDelPlan`): una raya
  /// corta y roja si te cuesta, larga y verde si eres mucho mejor en eso.
  final double? mando;

  const BotonDeTactica(
      {super.key, required this.icono, required this.etiqueta, required this.elegida, required this.onTap, this.mando});

  @override
  Widget build(BuildContext context) {
    final skin = AppTheme.skin;
    return Expanded(
      child: Pressable(
        sonido: Sfx.select,
        onTap: () {
          Haptics.seleccion();
          onTap();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
          decoration: ShapeDecoration(
            gradient: elegida ? AppTheme.relieve(skin.primary, 48, canto: 3) : null,
            color: elegida ? null : AppColors.card,
            shape: CintaBorder(
                caida: 8, side: BorderSide(color: elegida ? AppColors.gold : AppColors.border, width: elegida ? 1.5 : 1)),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icono, color: elegida ? skin.onPrimary : AppColors.muted, size: 17),
            const SizedBox(height: 3),
            Tx(etiqueta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.display(size: 10.5, color: elegida ? skin.onPrimary : AppColors.muted)),
            const SizedBox(height: 3),
            Container(
              height: 3,
              width: 8 + 30 * (mando ?? 0).clamp(0.0, 1.0),
              color: switch (mando) {
                null => Colors.transparent,
                >= 0.62 => AppColors.success,
                >= 0.4 => AppColors.gold,
                _ => AppColors.danger,
              },
            ),
          ]),
        ),
      ),
    );
  }
}

/// Un consejo de la esquina, en el descanso.
class BotonDeConsejo extends StatelessWidget {
  final ConsejoDeEsquina consejo;
  final IconData icono;
  final bool sugerido;
  final VoidCallback onTap;

  const BotonDeConsejo(this.consejo, {super.key, required this.icono, required this.sugerido, required this.onTap});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Pressable(
          sonido: Sfx.select,
          onTap: () {
            Haptics.seleccion();
            onTap();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 7),
            decoration: ShapeDecoration(
              color: AppColors.card,
              shape: CorteBorder(
                cut: AppCut.small,
                side: BorderSide(color: sugerido ? AppColors.gold : AppColors.border),
              ),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(icono, color: sugerido ? AppColors.gold : AppColors.muted, size: 17),
              const SizedBox(height: 3),
              Tx(nombreDelConsejo(consejo).toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.display(size: 10.5, color: sugerido ? AppColors.gold : AppColors.text)),
            ]),
          ),
        ),
      );
}

/// Los mandos de la pelea: un solo botón para que corra (y pararla) y, al
/// lado, lo rápido que va.
class BotonDeVelocidad extends StatelessWidget {
  /// 1 normal, 2 el doble.
  final int velocidad;
  final VoidCallback onTap;
  const BotonDeVelocidad({super.key, required this.velocidad, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final skin = AppTheme.skin;
    final bool rapida = velocidad > 1;
    final Color color = rapida ? skin.onPrimary : AppColors.muted;
    return Pressable(
      sonido: Sfx.select,
      onTap: onTap,
      child: Container(
        width: 60,
        height: 58,
        decoration: ShapeDecoration(
          color: rapida ? skin.primary : AppColors.card,
          shape: CorteBorder(
            cut: AppCut.button,
            side: rapida ? BorderSide.none : const BorderSide(color: AppColors.border),
          ),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(rapida ? Icons.fast_forward : Icons.play_arrow, color: color, size: 18),
          Tx('x$velocidad', style: AppTheme.display(size: 13, color: color)),
        ]),
      ),
    );
  }
}

/// Rótulo de retransmisión de lo que acaba de pasar. Nunca bloquea un toque.
class RotuloDeRetransmision extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String? detalle;
  final Color color;

  /// Cambia con cada rótulo, para que cada uno entre de nuevo.
  final Object clave;

  /// En 2D va arriba del dibujo (dentro de su Stack): abajo taparía la frase y
  /// los botones.
  final bool arriba;

  const RotuloDeRetransmision(
      {super.key, required this.icono, required this.titulo, this.detalle, required this.color, required this.clave, this.arriba = false});

  @override
  Widget build(BuildContext context) => Positioned(
        left: 12,
        right: 12,
        top: arriba ? 8 : null,
        bottom: arriba ? null : 148,
        child: IgnorePointer(
          child: SafeArea(
            top: false,
            bottom: !arriba,
            child: RepaintBoundary(
              child: TweenAnimationBuilder<double>(
                key: ValueKey(clave),
                tween: Tween(begin: 0, end: 1),
                duration: AppMotion.of(context, AppMotion.quick),
                curve: AppMotion.enter,
                builder: (_, v, hijo) => Opacity(
                  opacity: v,
                  child: Transform.translate(offset: Offset(0, (1 - v) * 14), child: hijo),
                ),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 9, 14, 9),
                  decoration: ShapeDecoration(
                    color: AppColors.cardHigh,
                    shape: CorteBorder(cut: AppCut.button, side: BorderSide(color: color, width: 1.5)),
                  ),
                  child: Row(children: [
                    Icon(icono, color: color, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                        Tx(titulo, style: AppTheme.display(size: 20, color: color)),
                        if (detalle != null) Tx(detalle!, style: AppTheme.body(size: 12, color: AppColors.silver)),
                      ]),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      );
}

/// El fogonazo: los bordes de la pantalla se encienden del color y se apagan.
class FogonazoDeRetransmision extends StatelessWidget {
  final Animation<double> animacion;
  final Color Function() color;
  const FogonazoDeRetransmision({super.key, required this.animacion, required this.color});

  @override
  Widget build(BuildContext context) => Positioned.fill(
        child: IgnorePointer(
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: animacion,
              builder: (_, _) {
                final double v = animacion.value;
                if (v == 0 || v == 1) return const SizedBox.shrink();
                // Sube rápido y se apaga despacio.
                final double a = (v < 0.12 ? v / 0.12 : (1 - v) / 0.88) * 0.42;
                final Color c = color();
                return DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      radius: 1.05,
                      colors: [c.withValues(alpha: 0), c.withValues(alpha: a * 0.35), c.withValues(alpha: a)],
                      stops: const [0.45, 0.75, 1.0],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
}

/// El telón del final: cómo ha acabado, enorme, y quién gana.
class TelonDeFinal extends StatelessWidget {
  final String texto, detalle;

  /// null: aún no se dice (a las tarjetas).
  final String? ganador;
  final Color color;
  final Widget boton;

  const TelonDeFinal(
      {super.key, required this.texto, required this.color, this.ganador, required this.detalle, required this.boton});

  @override
  Widget build(BuildContext context) => Positioned.fill(
        child: FondoMarca(
          foco: const Alignment(0, -0.2),
          noche: true,
          piel: color,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: AppMotion.of(context, AppMotion.medium),
                curve: AppMotion.enter,
                // Sube de golpe. Sin escalar ni transparentar: el titular se
                // volvería a dibujar a cada tamaño.
                builder: (_, v, hijo) => Transform.translate(offset: Offset(0, 90 * (1 - v)), child: hijo),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: TituloMarca(texto, size: texto.length <= 3 ? 120 : 54, color: color, maxLines: 1),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (ganador != null) ...[
                      Tx(ganador!, textAlign: TextAlign.center, style: AppTheme.display(size: 28)),
                      const SizedBox(height: 4),
                    ],
                    Tx(detalle, textAlign: TextAlign.center, style: AppTheme.body(size: 14, color: AppColors.silver)),
                    const SizedBox(height: 28),
                    boton,
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
