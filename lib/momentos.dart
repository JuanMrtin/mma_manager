// Los momentos clave de una pelea, contados asalto a asalto a partir del
// resumen que deja el motor (las caídas, los intentos de sumisión, el asalto
// que uno se llevó por paliza) y de cómo acabó. Es lo que verías en el
// resumen de la televisión.
//
// Sin interfaz (test/tanda10_test.dart).
import 'judges.dart';

/// Lo que pasó, para el resumen animado (lib/widgets/resumen_animado.dart).
/// `intercambio`: los dos pegan y ninguno se lo lleva (solo en directo, en la
/// pelea).
/// Qué se ve en el vídeo de un momento. Los cuatro últimos solo salen en la
/// pelea en directo (diciembre de 2026): rodillazos en el clinch, un derribo
/// defendido, una guerra de patadas bajas y una reversión en el suelo.
enum TipoDeMomento { caida, sumision, paliza, derribos, ko, sumisionFinal, decision, intercambio, clinch, sprawl, patadas, reversion }

class MomentoClave {
  final int asalto;
  final String texto;

  /// 1 bueno para ti, -1 malo, 0 neutro.
  final int tono;

  final TipoDeMomento tipo;

  const MomentoClave(this.asalto, this.texto, this.tono, {this.tipo = TipoDeMomento.paliza});
}

/// Cómo acabó, por el texto del final: KO o TKO, sumisión, o a los puntos.
TipoDeMomento tipoDelFinal(String comoAcabo) {
  final String c = comoAcabo.toLowerCase();
  if (c.contains('sumisi')) return TipoDeMomento.sumisionFinal;
  if (c.startsWith('ko') || c.startsWith('tko') || c.contains(' ko') || c.contains('toalla') || c.contains('cortes')) {
    return TipoDeMomento.ko;
  }
  return TipoDeMomento.decision;
}

/// Los momentos de la pelea desde tu lado (A). Como mucho [maximo].
List<MomentoClave> momentosClave(
  List<ResumenAsalto> asaltos, {
  required String rival,
  required String comoAcabo,
  required int asaltoFinal,
  required bool ganaste,
  int maximo = 5,
}) {
  final List<MomentoClave> m = [];
  for (final r in asaltos) {
    if (r.a.caidas > 0) {
      m.add(MomentoClave(r.numero, r.a.caidas == 1 ? 'Tumbas a $rival.' : 'Tumbas a $rival ${r.a.caidas} veces.', 1,
          tipo: TipoDeMomento.caida));
    }
    if (r.b.caidas > 0) {
      m.add(MomentoClave(r.numero, r.b.caidas == 1 ? 'Te mandan a la lona.' : 'Vas a la lona ${r.b.caidas} veces.', -1,
          tipo: TipoDeMomento.caida));
    }
    if (r.a.sumisiones > 0) {
      m.add(MomentoClave(r.numero, 'Buscas la sumisión y casi la tienes.', 1, tipo: TipoDeMomento.sumision));
    }
    if (r.b.sumisiones > 0) {
      m.add(MomentoClave(r.numero, 'Te atrapa en una sumisión; sales como puedes.', -1, tipo: TipoDeMomento.sumision));
    }
    final int dif = r.a.golpes - r.b.golpes;
    if (dif >= 12) m.add(MomentoClave(r.numero, 'Asalto tuyo de principio a fin: ${r.a.golpes} golpes limpios contra ${r.b.golpes}.', 1));
    if (dif <= -12) m.add(MomentoClave(r.numero, 'Asalto suyo: te conecta ${r.b.golpes} golpes limpios contra ${r.a.golpes}.', -1));
    if (r.a.derribos >= 3) {
      m.add(MomentoClave(r.numero, 'Le derribas ${r.a.derribos} veces: la pelea es tuya en el suelo.', 1,
          tipo: TipoDeMomento.derribos));
    }
    if (r.b.derribos >= 3) m.add(MomentoClave(r.numero, 'Te derriba ${r.b.derribos} veces.', -1, tipo: TipoDeMomento.derribos));
  }
  // Lo de en medio se recorta; el final se queda siempre.
  final List<MomentoClave> elegidos = m.length > maximo - 1 ? m.sublist(m.length - (maximo - 1)) : m;
  return [
    ...elegidos,
    MomentoClave(asaltoFinal, comoAcabo.endsWith('.') ? comoAcabo : '$comoAcabo.', ganaste ? 1 : -1,
        tipo: tipoDelFinal(comoAcabo)),
  ];
}
