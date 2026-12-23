// Las piezas del álbum de la carrera: cada momento (lib/hitos.dart) como una
// foto con su pie. La foto es una escena (imagenes_apps.dart) que le toca al
// momento por su tipo y su título: siempre la misma para el mismo momento.
import 'package:flutter/material.dart';

import '../hitos.dart';
import '../theme/app_theme.dart';
import 'imagenes_apps.dart';
import 'tx.dart';

IconData iconoDeHito(TipoHito t) => switch (t) {
      TipoHito.debut => Icons.flag,
      TipoHito.victoria => Icons.check_circle,
      TipoHito.finalizacion => Icons.flash_on,
      TipoHito.titulo => Icons.emoji_events,
      TipoHito.defensa => Icons.shield,
      TipoHito.record => Icons.menu_book,
      TipoHito.actuacion => Icons.star,
      TipoHito.temporada => Icons.flag_circle,
      TipoHito.entrenador => Icons.sports,
      TipoHito.pupilo => Icons.person_add_alt_1,
      TipoHito.retirada => Icons.waving_hand,
      TipoHito.otro => Icons.circle,
      TipoHito.vida => Icons.favorite,
    };

Color colorDeHito(TipoHito t) => switch (t) {
      TipoHito.titulo || TipoHito.defensa || TipoHito.record => AppColors.gold,
      TipoHito.actuacion || TipoHito.temporada => AppColors.success,
      _ => AppColors.chalk,
    };

/// La escena de la foto de cada tipo de momento.
Escena escenaDeHito(TipoHito t) => switch (t) {
      TipoHito.debut => Escena.pabellon,
      TipoHito.victoria => Escena.celebra,
      TipoHito.finalizacion => Escena.golpe,
      TipoHito.titulo || TipoHito.defensa => Escena.celebra,
      TipoHito.record || TipoHito.retirada => Escena.historia,
      TipoHito.actuacion => Escena.golpe,
      TipoHito.temporada => Escena.prensa,
      TipoHito.entrenador || TipoHito.pupilo => Escena.entreno,
      TipoHito.vida => Escena.historia,
      TipoHito.otro => Escena.guardia,
    };

/// Los momentos que van a lo grande, a todo el ancho.
bool esMomentoGrande(TipoHito t) =>
    t == TipoHito.titulo || t == TipoHito.record || t == TipoHito.retirada || t == TipoHito.debut;

/// Un momento del álbum: la foto con el velo de su color, el icono y la fecha
/// encima, y el pie con lo que pasó.
class FotoDelAlbum extends StatelessWidget {
  final Hito hito;
  final bool grande;
  final VoidCallback? onTap;

  const FotoDelAlbum(this.hito, {super.key, this.grande = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final Color c = colorDeHito(hito.tipo);
    final double alto = grande ? 150 : 104;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpace.sm),
        decoration: ShapeDecoration(
          color: AppColors.card,
          shape: CorteBorder(cut: AppCut.card, side: BorderSide(color: c.withValues(alpha: grande ? 0.7 : 0.35), width: grande ? 1.4 : 1)),
          // Dura, sin difuminar: hay una lista de fotos y se desliza.
          shadows: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), offset: const Offset(0, 3))],
        ),
        child: ClipPath(
          clipper: ShapeBorderClipper(shape: CorteBorder(cut: AppCut.card)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              height: alto,
              child: Stack(fit: StackFit.expand, children: [
                FotoDeEscena(escenaDeHito(hito.tipo), '${hito.ano}-${hito.mes}-${hito.titulo}', color: c),
                // Abajo, oscuro: que el pie de la foto se lea.
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00000000), Color(0xB3000000)],
                      stops: [0.45, 1],
                    ),
                  ),
                ),
                Positioned(
                  left: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: ShapeDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      shape: OctagonBorder(side: BorderSide(color: c.withValues(alpha: 0.8))),
                    ),
                    child: Icon(iconoDeHito(hito.tipo), size: grande ? 18 : 14, color: c),
                  ),
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    color: Colors.black.withValues(alpha: 0.55),
                    child: Tx('${hito.mes}/${hito.ano}', style: AppTheme.label(size: 8.5, color: AppColors.text)),
                  ),
                ),
                if (grande)
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 10,
                    child: Tx(hito.titulo.toUpperCase(),
                        maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 18, color: AppColors.text)),
                  ),
              ]),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(10, grande ? 8 : 7, 10, grande ? 10 : 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (!grande)
                  Tx(hito.titulo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(size: 12.5, color: AppColors.text, weight: FontWeight.w700, height: 1.25)),
                if (hito.detalle.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: grande ? 0 : 2),
                    child: Tx(hito.detalle,
                        maxLines: grande ? 3 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(size: 11.5, color: AppColors.muted, height: 1.3)),
                  ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
