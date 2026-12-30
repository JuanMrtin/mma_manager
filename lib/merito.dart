// El cartel con el que llega un peleador a una promotora nueva. Sin UI: lo usa
// `Manager` al firmar y al elegir rival.
//
// Aviso del jugador: "si llego siendo campeón de otra compañía muy fuerte,
// tengo mucha media o lo merezco, al llegar a la UFA puedo pelear directamente
// con un top 15 [...] cada carrera es un mundo, hazlo realista". Y: "cuando
// entre en una liga como WOW que no me ponga con dos unrankeds; depende de cómo
// sea, que incluso me pongan con un 10 o un 7 del ranking [...] en la UFC es
// más difícil, pero si vengo de campeón de la PFL tengo que entrar bien".
//
// Como en la realidad: un campeón de Bellator o de la PFL debuta en la UFC
// contra un top 15 (Chandler, Álvarez, Mousasi), un invicto con cinturón de
// Cage Warriors o KSW entra contra la parte baja del ranking, y el novato con
// mucho talento sale del montón antes que los demás. Lo que se gana no es un
// puesto (en la UFC se entra sin ranking) sino saltarse a los rivales flojos:
// [MeritoDeLlegada.credito] cuenta como victorias ya hechas en la escalera de
// rivales de quien no tiene ranking.

/// Puntos que da un cinturón según el prestigio de la promotora que lo dio.
int puntosPorCinturon(int prestigio) {
  if (prestigio >= 80) return 6; // PFC, ONI, Rizen
  if (prestigio >= 60) return 3; // Cage Warlords, KSV, ACL
  if (prestigio >= 40) return 2;
  if (prestigio >= 20) return 1;
  return 0;
}

/// Lo que vale un peleador al llegar a una promotora.
class MeritoDeLlegada {
  /// La suma de todo: cinturones, récord y nivel.
  final int puntos;

  /// Victorias que la promotora te da por hechas al elegir tus rivales.
  final int credito;

  /// Por qué: "campeón de Cage Warlords", "invicto (21-0)"... para la noticia.
  final List<String> motivos;

  const MeritoDeLlegada(this.puntos, this.credito, this.motivos);

  static const MeritoDeLlegada ninguno = MeritoDeLlegada(0, 0, []);
}

/// Cuánto cartel trae quien llega a una promotora de [prestigioDestino].
///
/// [cinturones] son las promotoras (nombre y prestigio) en las que ganó una
/// pelea por el título, sin contar la de destino. [nivelTop5] y [nivelTop15]
/// son la media de nivel de los puestos 1-5 y 6-15 de su división allí. El
/// techo ([techo]) es un valor oculto: lo ven los ojeadores de la promotora,
/// no el jugador, y solo pesa en los jóvenes.
MeritoDeLlegada meritoDeLlegada({
  required int prestigioDestino,
  required bool esLaUfa,
  required Map<String, int> cinturones,
  required int victorias,
  required int derrotas,
  required double nivel,
  required double nivelTop5,
  required double nivelTop15,
  required int edad,
  required int techo,
  int puntosDeFuera = 0,
  String? tituloDeFuera,
}) {
  final motivos = <String>[];
  int puntos = puntosDeFuera;
  // Lo ganado en otro deporte también se anuncia.
  if (tituloDeFuera != null) motivos.add(tituloDeFuera);

  // Cinturones: cuenta el mejor, y uno más si hay más de uno con algo de nombre.
  String? mejor;
  int deCinturones = 0;
  cinturones.forEach((nombre, prestigio) {
    final int p = puntosPorCinturon(prestigio);
    if (mejor == null || p > deCinturones) {
      mejor = nombre;
      deCinturones = p;
    }
  });
  if (mejor != null) motivos.add('campeón de $mejor');
  if (cinturones.values.where((p) => p >= 10).length >= 2) {
    deCinturones += 1;
    motivos.add('${cinturones.length} cinturones');
  }
  puntos += deCinturones;

  // El récord: el invicto largo es lo que más vende.
  if (derrotas == 0 && victorias >= 18) {
    puntos += 2;
    motivos.add('invicto ($victorias-0)');
  } else if (derrotas == 0 && victorias >= 10) {
    puntos += 1;
    motivos.add('invicto ($victorias-0)');
  } else if (victorias >= 12 && victorias >= derrotas * 6) {
    puntos += 1;
    motivos.add('$victorias-$derrotas');
  }

  // El nivel y el techo, juntos dos puntos como mucho: sin cinturones ni
  // récord, el talento te salta los dos primeros escalones, no más.
  int talento = 0;
  if (nivelTop5 > 0 && nivel >= nivelTop5) {
    talento = 2;
    motivos.add('nivel de los mejores');
  } else if (nivelTop15 > 0 && nivel >= nivelTop15) {
    talento = 1;
    motivos.add('nivel de ranking');
  }
  if (talento < 2 && edad <= 25 && nivelTop5 > 0 && techo >= nivelTop5 + 5) {
    talento++;
    motivos.add('mucho futuro');
  }
  puntos += talento;

  // A más nivel la promotora, más cuesta.
  final int credito;
  if (esLaUfa) {
    // Hasta cinco (rivales del 10 al 15); seis, del 7 al 15, solo con un
    // cinturón de las grandes.
    credito = (puntos - 2).clamp(0, deCinturones >= 6 || puntosDeFuera >= 7 ? 6 : 5);
  } else if (prestigioDestino >= 80) {
    credito = (puntos - 2).clamp(0, 3);
  } else if (prestigioDestino >= 40) {
    credito = (puntos - 1).clamp(0, 3);
  } else {
    credito = puntos.clamp(0, 3);
  }
  return MeritoDeLlegada(puntos, credito, motivos);
}
