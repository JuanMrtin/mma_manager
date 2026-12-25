/// Quién es cada peleador del online: el retrato que eligió (o uno fijo según
/// su nombre) y, dentro de la jaula, un dibujo que se le parece.
library;

import '../aspecto.dart';

/// Cuántos retratos hay para elegir (assets/imagenes/online_N.webp).
const int kRetratos = 7;

/// El retrato de cada nombre, según va llegando del servidor.
final Map<String, int> retratoElegido = {};

void apuntarRetrato(String nombre, int? retrato) {
  if (retrato != null) retratoElegido[nombre] = retrato % kRetratos;
}

int retratoDe(String nombre) {
  final int? elegido = retratoElegido[nombre];
  if (elegido != null) return elegido;
  int h = 7;
  for (final int c in nombre.trim().toLowerCase().codeUnits) {
    h = (h * 31 + c) & 0x3fffffff;
  }
  return h % kRetratos;
}

/// En el orden de los retratos: piel, color de pelo, peinado y barba.
const List<AspectoElegido> _aspectos = [
  AspectoElegido(piel: 0, pelo: 4, peinado: 1, barba: 1),
  AspectoElegido(piel: 4, pelo: 0, peinado: 0, barba: 2),
  AspectoElegido(piel: 1, pelo: 0, peinado: 1, barba: 0),
  AspectoElegido(piel: 3, pelo: 0, peinado: 0, barba: 1),
  AspectoElegido(piel: 2, pelo: 0, peinado: 1, barba: 3),
  AspectoElegido(piel: 2, pelo: 0, peinado: 2, barba: 3),
  AspectoElegido(piel: 3, pelo: 0, peinado: 0, barba: 0),
];

AspectoElegido aspectoDe(String nombre) => _aspectos[retratoDe(nombre)];
