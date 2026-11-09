// Enganches globales de sonido, de Draft to Glory: un "tic" al pulsar cualquier
// botón de Material y un soplo al abrir una pantalla nueva.
import 'package:flutter/material.dart';

import '../sfx_service.dart';

/// Envuelve el splash de Material para soltar el "tic" cuando un botón recibe
/// el toque. Es el único punto por el que pasan todos los InkWell y botones de
/// la app, así no hay que tocar cada pantalla.
class SfxSplashFactory extends InteractiveInkFeatureFactory {
  const SfxSplashFactory();

  @override
  InteractiveInkFeature create({
    required MaterialInkController controller,
    required RenderBox referenceBox,
    required Offset position,
    required Color color,
    required TextDirection textDirection,
    bool containedInkWell = false,
    RectCallback? rectCallback,
    BorderRadius? borderRadius,
    ShapeBorder? customBorder,
    double? radius,
    VoidCallback? onRemoved,
  }) {
    sfx(Sfx.tap);
    return InkRipple.splashFactory.create(
      controller: controller,
      referenceBox: referenceBox,
      position: position,
      color: color,
      textDirection: textDirection,
      containedInkWell: containedInkWell,
      rectCallback: rectCallback,
      borderRadius: borderRadius,
      customBorder: customBorder,
      radius: radius,
      onRemoved: onRemoved,
    );
  }
}

/// Suena un soplo al empujar una pantalla (no diálogos ni hojas).
class SfxNavigatorObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute && previousRoute != null) sfx(Sfx.whoosh);
  }
}
