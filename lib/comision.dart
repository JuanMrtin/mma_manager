// La comisión atlética: lo que pasa después de cada pelea y fuera de ellas.
//
//  · Suspensiones médicas. En MMA real nadie vuelve a pelear dos semanas
//    después de que le duerman: la comisión aparta 30, 45, 60 o 90 días según
//    cómo acabó la noche, y tras un KO brutal o dos seguidos la suspensión es
//    "hasta alta médica", que solo se acorta con pruebas neurológicas.
//  · Antidopaje. Controles por sorpresa en casa, control tras cada pelea en las
//    ligas que lo pagan, positivos que llegan semanas después, suplementos
//    contaminados que dan positivo sin culpa y la tentación de doparse.
//
// Aquí solo hay datos y reglas, sin interfaz ni `Manager`: se prueban solos
// (test/comision_test.dart). El `Manager` aplica lo que se decide aquí.
import 'dart:math';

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

// ============================================================================
// ANTIDOPAJE
// ============================================================================

/// Lo que sale de un control.
enum ResultadoControl { limpio, positivo, contaminado }

/// Un control cuyo resultado aún no ha llegado: el laboratorio tarda.
class ControlAntidopaje {
  /// Avances que faltan para el resultado.
  int avances;
  final ResultadoControl resultado;

  /// Rival de la pelea tras la que se hizo; vacío si fue por sorpresa en casa.
  final String rival;

  /// Si la pelea se ganó: un positivo la deja sin resultado.
  final bool trasVictoria;

  /// La bolsa de esa pelea, para la multa.
  final int bolsa;

  ControlAntidopaje({
    required this.avances,
    required this.resultado,
    this.rival = '',
    this.trasVictoria = false,
    this.bolsa = 0,
  });

  bool get trasPelea => rival.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'avances': avances,
        'resultado': resultado.index,
        'rival': rival,
        'trasVictoria': trasVictoria,
        'bolsa': bolsa,
      };

  static ControlAntidopaje? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final int r = (raw['resultado'] as num?)?.toInt() ?? 0;
    return ControlAntidopaje(
      avances: (raw['avances'] as num?)?.toInt() ?? 0,
      resultado: ResultadoControl.values[r.clamp(0, ResultadoControl.values.length - 1)],
      rival: raw['rival'] as String? ?? '',
      trasVictoria: raw['trasVictoria'] == true,
      bolsa: (raw['bolsa'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Lo que dura un ciclo, en avances (de dos días): seis semanas.
const int kAvancesDeCiclo = 21;

/// Lo que sigue siendo detectable después del ciclo, en avances.
const int kAvancesDeRastro = 30;

/// Cuánto más rinde el entrenamiento con el ciclo en marcha.
const double kMejoraConCiclo = 1.35;

/// Probabilidad (0-1) de un control por sorpresa en un avance, según la liga.
/// La UFA tiene su propia agencia y aparece cada dos o tres meses; las grandes
/// lo hacen de vez en cuando; en las regionales casi nunca va nadie a casa.
double probControlSorpresa(String acronimo, int prestigio) {
  if (acronimo == 'UFA') return 0.03;
  if (prestigio >= 48) return 0.012;
  if (prestigio >= 25) return 0.004;
  return 0.0;
}

/// Si la liga hace control después de cada pelea.
bool controlTrasPelea(String acronimo, int prestigio) => acronimo == 'UFA' || prestigio >= 25;

/// El resultado de un control a quien lleva [ciclo] avances de ciclo y
/// [rastro] de rastro. Sin nada en el cuerpo, solo un suplemento contaminado
/// puede dar positivo; más fácil si te patrocina una marca de suplementos.
ResultadoControl hacerControl({
  required int ciclo,
  required int rastro,
  required bool suplementos,
  required Random rng,
}) {
  if (ciclo > 0) return rng.nextDouble() < 0.85 ? ResultadoControl.positivo : ResultadoControl.limpio;
  if (rastro > 0) {
    // Cuanto más lejos del ciclo, menos queda en la orina.
    final double p = 0.25 + 0.5 * (rastro / kAvancesDeRastro).clamp(0.0, 1.0);
    return rng.nextDouble() < p ? ResultadoControl.positivo : ResultadoControl.limpio;
  }
  final double contaminado = suplementos ? 0.015 : 0.004;
  return rng.nextDouble() < contaminado ? ResultadoControl.contaminado : ResultadoControl.limpio;
}

/// Si una marca vende suplementos, por el nombre y la descripción.
bool esMarcaDeSuplementos(String nombre, String descripcion) {
  final String t = '$nombre $descripcion'.toLowerCase();
  return t.contains('suplement') || t.contains('nutrition') || t.contains('protein') ||
      t.contains('proteín') || t.contains('whey') || t.contains('labs');
}

/// La sanción, en días, por un positivo. [colabora]: aceptarla sin pelear,
/// que rebaja una cuarta parte. [reincidente]: segundo positivo, el doble.
int diasDeSancion({required bool contaminado, required bool reincidente, bool colabora = false}) {
  int dias = contaminado ? 180 : 365;
  if (reincidente) dias *= 2;
  if (colabora) dias = (dias * 0.75).round();
  return dias;
}

/// Probabilidad (0-100) de ganar el recurso: un lote contaminado se demuestra;
/// un ciclo, casi nunca.
int probRecurso({required bool contaminado}) => contaminado ? 70 : 10;

/// Lo que queda de sanción si se gana el recurso.
int diasTrasRecurso({required bool contaminado, required int dias}) =>
    contaminado ? 60 : (dias * 0.5).round();

/// Lo que cuesta el abogado.
int costeDelAbogado(int bolsaDeReferencia) =>
    ((bolsaDeReferencia * 0.6).clamp(1500, 40000) / 50).round() * 50;

/// Lo que cuestan las pruebas neurológicas que dan el alta.
int costeDeLasPruebas(int prestigio) => prestigio >= 48 ? 2500 : (prestigio >= 20 ? 1200 : 600);
