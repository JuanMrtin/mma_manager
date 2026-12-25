// Lo que deja la noche en el ring o en el tapiz, igual que en la jaula: la bolsa
// y el final viral con anuncio, las cartas y la entrevista.
import 'package:flutter/material.dart';

import '../anuncios.dart';
import '../cartas.dart';
import '../cartas_screen.dart' show CartasGanadas;
import '../fighter.dart' show cifraCorta;
import '../manager.dart';
import '../sfx_service.dart';
import '../traduccion/traducir.dart';
import 'extras_de_la_noche.dart';

class NocheDeDeporte {
  NocheDeDeporte(this.m,
      {required this.gano,
      required this.cobrado,
      required this.seguidores,
      required this.antesDelFinal,
      required this.cartas,
      required this.enElRing,
      this.guardar});

  final Manager m;
  final bool gano, antesDelFinal, enElRing;
  final int cobrado, seguidores;
  final List<Carta> cartas;
  final VoidCallback? guardar;
  final EstadoDeLaNoche estado = EstadoDeLaNoche();

  /// Las cartas que hay, para saber luego cuáles son nuevas.
  static Set<(Carta, int)> foto(Manager m) => {for (final c in m.cartas.todas) (c, c.veces)};
  static List<Carta> nuevas(Manager m, Set<(Carta, int)> antes) =>
      [for (final c in m.cartas.todas) if (!antes.contains((c, c.veces))) c];

  List<Widget> extras() => [
        if (cobrado > 0 && bonusDeLaNoche(cobrado, ganaste: gano) > 0)
          BonusDeLaNoche(
              cantidad: bonusDeLaNoche(cobrado, ganaste: gano),
              ganaste: gano,
              estado: estado,
              alCobrar: (int n) {
                m.apuntar('Anuncios', n);
                guardar?.call();
              }),
        if (gano && antesDelFinal && seguidores > 0)
          FinalViral(
              key: const Key('finalViral'),
              estado: estado,
              alCobrar: () {
                final int n = m.hacerViralElFinal(seguidores);
                guardar?.call();
                sfx(Sfx.success);
                return '${traducir('El final da la vuelta a las redes')}: +${cifraCorta(n)} ${traducir('seguidores')}';
              }),
        if (cartas.isNotEmpty) CartasGanadas(manager: m, cartas: cartas),
        if (gano)
          EntrevistaDeLaNoche(
              rival: null,
              estado: estado,
              rotulo: enElRing ? 'LA ENTREVISTA EN EL RING' : 'LA ENTREVISTA A PIE DE TAPIZ',
              responder: (o) {
                final String t = m.responderEntrevista(o, enElRing: enElRing, enElTapiz: !enElRing);
                guardar?.call();
                return t;
              }),
      ];
}
