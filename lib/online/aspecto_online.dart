/// El aspecto de cada peleador del online: sale de su nombre, así que es el
/// mismo en su ficha, en el cartel y dentro de la jaula.
library;

import '../aspecto.dart';

AspectoElegido aspectoDe(String nombre) {
  int h = 7;
  for (final int c in nombre.trim().toLowerCase().codeUnits) {
    h = (h * 31 + c) & 0x3fffffff;
  }
  return AspectoElegido(
    piel: h % kColoresDePiel.length,
    pelo: (h ~/ 11) % 4,
    peinado: (h ~/ 7) % kNombresDePeinado.length,
    barba: (h ~/ 53) % kNombresDeBarba.length,
  );
}
