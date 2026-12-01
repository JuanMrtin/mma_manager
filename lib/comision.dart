// La comisión atlética: lo que pasa después de cada pelea y fuera de ellas.
//
//  · Suspensiones médicas. En MMA real nadie vuelve a pelear dos semanas
//    después de que le duerman: la comisión aparta 30, 45, 60 o 90 días según
//    cómo acabó la noche, y tras un KO brutal o dos seguidos la suspensión es
//    "hasta alta médica", que solo se acorta con pruebas neurológicas.
//
// Aquí solo hay datos y reglas, sin interfaz ni `Manager`: se prueban solos
// (test/comision_test.dart). El `Manager` aplica lo que se decide aquí.
import 'fighter.dart' show isKoMethod;

// ============================================================================
// SUSPENSIONES MÉDICAS
// ============================================================================

/// Lo que dicta la comisión tras una pelea.
class Suspension {
  /// Días sin pelear.
  final int dias;

  /// "Hasta alta médica": los días son los de sin pruebas. Con pruebas
  /// neurológicas limpias se queda en [diasConAlta].
  final bool hastaAlta;

  /// Por qué: "KO", "TKO", "corte", "sumisión" o "daño acumulado".
  final String motivo;

  const Suspension(this.dias, this.motivo, {this.hastaAlta = false});

  /// Avances (de dos días) que dura.
  int get avances => (dias / 2).ceil();
}

/// Lo que dura una suspensión "hasta alta médica" sin hacer las pruebas.
const int kDiasSinAlta = 180;

/// Lo que se queda si las pruebas salen limpias.
const int kDiasConAlta = 60;

/// La suspensión de quien acaba de pelear. null si solo le toca la de siete
/// días que se pone a todo el mundo, que no cambia nada en el juego.
///
/// [saludCabeza] es lo que le quedaba de cabeza al terminar (0-100): una
/// decisión en la que te abrieron la cara también aparta. [koReciente], si ya
/// le habían noqueado en el último año: el segundo KO seguido es "hasta alta".
Suspension? suspensionTrasPelea({
  required bool perdio,
  required String metodo,
  required double saludCabeza,
  bool koReciente = false,
}) {
  final String m = metodo.toUpperCase();
  // Parada por lesión: la baja de la lesión ya le aparta.
  if (perdio && m.contains('LESIÓN')) return null;
  if (perdio && m.contains('CORTES')) return const Suspension(30, 'corte');
  if (perdio && m.contains('TOALLA')) return const Suspension(30, 'TKO');
  if (perdio && isKoMethod(metodo)) {
    // Un KO de verdad: dormido. Brutal si apenas le quedaba cabeza.
    if (koReciente || saludCabeza < 12) {
      return const Suspension(kDiasSinAlta, 'KO', hastaAlta: true);
    }
    return Suspension(saludCabeza < 30 ? 90 : 60, 'KO');
  }
  if (perdio && m.contains('SUB')) {
    return Suspension(saludCabeza < 40 ? 30 : 14, 'sumisión');
  }
  // Lo demás (decisiones, y quien gana) solo aparta si te han dado mucho.
  if (saludCabeza < 20) return const Suspension(45, 'daño acumulado');
  if (saludCabeza < 40) return const Suspension(30, 'daño acumulado');
  if (saludCabeza < 60) return const Suspension(14, 'daño acumulado');
  return null;
}

/// Probabilidad (0-100) de que las pruebas neurológicas encuentren algo y la
/// suspensión se quede entera.
const int kPruebasConHallazgo = 8;

/// Lo que cuestan las pruebas neurológicas que dan el alta.
int costeDeLasPruebas(int prestigio) => prestigio >= 48 ? 2500 : (prestigio >= 20 ? 1200 : 600);
