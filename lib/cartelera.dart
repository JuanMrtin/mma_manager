// La cartelera: cada pelea va en una noche con nombre (UFA 312) y en un sitio
// del cartel. El estelar es el combate que vende la noche (y va a cinco
// asaltos, ver `Manager.asaltosDe`); luego el coestelar, el cartel principal y
// los preliminares. Cuanto más arriba, más se mueve el tirón.
//
// Sin interfaz (test/tanda8_test.dart).

enum PosicionEnCartel { estelar, coestelar, principal, preliminares }

String nombreDePosicion(PosicionEnCartel p) => switch (p) {
      PosicionEnCartel.estelar => 'Estelar',
      PosicionEnCartel.coestelar => 'Coestelar',
      PosicionEnCartel.principal => 'Cartel principal',
      PosicionEnCartel.preliminares => 'Preliminares',
    };

/// Dónde va la pelea: [cincoAsaltos] (título, superpelea o dos del top 5) es
/// el estelar; después mandan el puesto y el tirón.
///
/// [numeradaDeLasGrandes]: una noche con número de la UFA (las de pago). Aviso
/// del jugador: "soy coestelar de una UFC numerada, ya no de una Fight Night,
/// siendo unranked; eso es imposible, aunque sea buenísimo y 23-0". En esas
/// noches el coestelar es del top 10 (o de un top 15 con muchísimo tirón) y
/// quien no tiene ranking, como mucho, abre el cartel principal.
PosicionEnCartel posicionEnCartel({
  required bool cincoAsaltos,
  required int rango,
  required int tiron,
  bool numeradaDeLasGrandes = false,
}) {
  if (cincoAsaltos) return PosicionEnCartel.estelar;
  if (numeradaDeLasGrandes) {
    final bool clasificado = rango >= 1 && rango <= 15;
    if ((rango >= 1 && rango <= 10) || (clasificado && tiron >= 85)) return PosicionEnCartel.coestelar;
    if (clasificado || tiron >= 65) return PosicionEnCartel.principal;
    return PosicionEnCartel.preliminares;
  }
  if ((rango >= 1 && rango <= 10) || tiron >= 65) return PosicionEnCartel.coestelar;
  if ((rango >= 1 && rango <= 15) || tiron >= 45) return PosicionEnCartel.principal;
  return PosicionEnCartel.preliminares;
}

/// Lo que se multiplica el cambio de tirón según el sitio en el cartel.
double tironPorPosicion(PosicionEnCartel p) => switch (p) {
      PosicionEnCartel.estelar => 1.4,
      PosicionEnCartel.coestelar => 1.15,
      PosicionEnCartel.principal => 1.0,
      PosicionEnCartel.preliminares => 0.6,
    };

/// Si la noche de esa fecha lleva número. En las grandes (prestigio 90 o más)
/// solo una de cada tres: las de pago, unas trece al año, como la UFC. Las
/// demás son Fight Night. En las otras promotoras todas van numeradas.
/// Siempre lo mismo para la misma fecha.
bool esNocheNumerada({required int prestigio, required int ano, required int mes, required int semana}) {
  if (prestigio < 90) return true;
  return ((ano * 12 + mes) * 16 + semana) % 3 == 0;
}

/// El número de la noche: las promotoras grandes llevan cientos; cada mes
/// hay unas cuantas. Siempre el mismo para la misma fecha.
int numeroDeEvento({required int prestigio, required int ano, required int mes, required int semana}) {
  final int base = prestigio >= 90 ? 300 : prestigio >= 60 ? 120 : prestigio >= 30 ? 60 : 20;
  final int porAno = prestigio >= 90 ? 13 : prestigio >= 60 ? 18 : 10;
  return base + (ano - 2026) * porAno + ((mes - 1) * porAno / 12).floor() + (semana % 15) ~/ 6;
}
