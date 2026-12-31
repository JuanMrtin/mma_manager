// El luchador de una escena (cinemáticas y portada): en la jaula, el de siempre
// (resumen_animado.dart); en otro deporte o de calle, vestido como toca, con el
// dibujo 2D (dibujo_2d/).
import 'package:flutter/material.dart';

import '../aspecto.dart';
import '../dibujo_2d/escena.dart' show cargarTexturasDe2D, dibujarVestidoDeCine;
import '../disciplinas.dart' show Deporte;
import 'resumen_animado.dart';

/// Las texturas que hagan falta, antes de dibujar.
Future<void> cargarTexturasDeEscena({bool vestidos = false}) async {
  await cargarTexturasDeCine();
  if (vestidos) await cargarTexturasDe2D();
}

/// [camiseta] y [pantalon]: quien no pelea (el entrenador, el dueño del
/// gimnasio), de calle. [azul]: la segunda esquina de su deporte.
LuchadorDeCine luchadorDeEscena(String nombre, Color color, PoseDeCine pose,
    {required double alto,
    double fase = 0,
    AspectoElegido? aspecto,
    Deporte? deporte,
    bool azul = false,
    Color? camiseta,
    Color? pantalon,
    bool capucha = false}) {
  if (deporte == null && camiseta == null) {
    return dibujarLuchadorDeCine(nombre, color, pose, alto: alto, fase: fase, aspecto: aspecto, capucha: capucha);
  }
  final d = dibujarVestidoDeCine(nombre, color, pose.index,
      alto: alto, fase: fase, aspecto: aspecto, deporte: deporte, azul: azul, camiseta: camiseta, pantalon: pantalon);
  return LuchadorDeCine(d.imagen, d.pies, d.manoD, d.manoT, d.pecho, d.u);
}
