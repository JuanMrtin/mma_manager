// Volver a una promotora en la que ya estuviste. Sin UI: lo usa `Manager` al
// firmar y al enseñar la oferta.
//
// Aviso del jugador: "si te vas como campeón vuelves a la UFC como lo que te
// fuiste, no que llegas siendo malo fueras como fueras". Como en la realidad:
// quien deja el cinturón sin perderlo vuelve a pelear por él (St-Pierre a los
// cuatro años, Jones a los tres); quien se fue clasificado vuelve cerca de donde
// estaba, y lo que haya perdido fuera y los años se le cuentan.

import 'dart:math';

/// Cómo te fuiste: tu puesto (0, campeón; 99, sin ranking), en qué peso y lo
/// que cobrabas.
class ComoTeFuiste {
  final int puesto;
  final String peso;
  final int mes;
  final int bolsa;
  const ComoTeFuiste(this.puesto, this.peso, this.mes, this.bolsa);

  bool get campeon => puesto == 0;

  List<Object> toRow() => [puesto, peso, mes, bolsa];

  static ComoTeFuiste? fromRow(Object? r) =>
      r is List && r.length >= 4 && r[0] is num && r[1] is String && r[2] is num && r[3] is num
          ? ComoTeFuiste((r[0] as num).toInt(), r[1] as String, (r[2] as num).toInt(), (r[3] as num).toInt())
          : null;
}

/// Dónde te ponen al volver.
class SitioAlVolver {
  /// De 1 a 15, o 99 si has caído del ranking.
  final int puesto;

  /// Tu primera pelea es por el cinturón que dejaste.
  final bool porElCinturon;
  final bool eraCampeon;
  const SitioAlVolver(this.puesto, {this.porElCinturon = false, this.eraCampeon = false});
}

/// El sitio de quien vuelve. [derrotas] y [victorias] son las de fuera, y [nivel] y
/// [nivelTop15], tu nivel y el de los puestos 6 a 15 de hoy.
SitioAlVolver sitioDeQuienVuelve({
  required int puesto,
  required int mesesFuera,
  required int derrotas,
  int victorias = 0,
  required bool mismoPeso,
  required double nivel,
  required double nivelTop15,
}) {
  if (puesto > 15) return const SitioAlVolver(99);
  final bool campeon = puesto == 0;
  final int anos = mesesFuera ~/ 12;
  // Un campeón tiene más crédito: se le esperan tres años. Y quien ha seguido
  // ganando fuera no se ha oxidado: cada victoria le quita un puesto de castigo.
  final int porAnos = max(0, max(0, anos - (campeon ? 3 : 1)) * 2 - victorias);
  final bool enForma = nivelTop15 <= 0 || nivel >= nivelTop15 - 4;
  int n = max(1, puesto) + derrotas * 3 + porAnos + (mismoPeso ? 0 : 2) + (enForma ? 0 : 5);
  // Haber sido campeón no se borra: siempre dentro del ranking, y cerca de
  // arriba mientras sea reciente.
  if (campeon) n = min(n, derrotas <= 2 && anos <= 4 ? 8 : 13);
  if (n > 15) return const SitioAlVolver(99);
  return SitioAlVolver(n, porElCinturon: campeon && mismoPeso && derrotas == 0 && anos <= 4 && enForma, eraCampeon: campeon);
}
