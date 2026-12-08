// Lo que te gastas en preparar cada pelea.
//
// Un campeón de verdad se gasta en el campamento entre el 10 y el 30% de su
// bolsa: sparrings de fuera que imitan al rival, preparador físico, analista
// de vídeo, fisio y cocinero. Es lo que separa preparar una pelea de entrenar.
// Aquí, con cada pelea firmada, se elige el presupuesto. Se paga al elegir y
// sale de la bolsa de esa pelea, así que escala solo: abajo es poco dinero y
// arriba, mucho.
//
// No rinde de golpe: los sparrings tienen que venir y el trabajo se hace en
// los días que quedan ([kAvancesParaElCampamento]). Elegido la víspera apenas
// cuenta, como el plan de pelea (lib/plan_de_pelea.dart).
//
// Sin interfaz (test/campamento_de_elite_test.dart). En `Manager`, sección
// "EL PRESUPUESTO DEL CAMPAMENTO"; la línea, en la tarjeta de la pelea.

enum NivelDeCampamento { casa, profesional, elite, total }

String nombreDelNivel(NivelDeCampamento n) => switch (n) {
      NivelDeCampamento.casa => 'Con lo de casa',
      NivelDeCampamento.profesional => 'Campamento profesional',
      NivelDeCampamento.elite => 'Campamento de élite',
      NivelDeCampamento.total => 'Sin reparar en gastos',
    };

String descripcionDelNivel(NivelDeCampamento n) => switch (n) {
      NivelDeCampamento.casa => 'Tu gimnasio y tus compañeros. No cuesta nada.',
      NivelDeCampamento.profesional => 'Dos sparrings de fuera que pelean como tu rival y un preparador físico.',
      NivelDeCampamento.elite => 'Sparrings a medida, analista de vídeo, fisio diario y cocinero en el campamento.',
      NivelDeCampamento.total =>
        'Los mejores sparrings del mundo, un equipo de análisis, recuperación de primer nivel y todo lo que pidas.',
    };

/// La parte de la bolsa que cuesta, y el mínimo.
double parteDeLaBolsa(NivelDeCampamento n) => switch (n) {
      NivelDeCampamento.casa => 0,
      NivelDeCampamento.profesional => 0.10,
      NivelDeCampamento.elite => 0.20,
      NivelDeCampamento.total => 0.35,
    };

int minimoDelNivel(NivelDeCampamento n) => switch (n) {
      NivelDeCampamento.casa => 0,
      NivelDeCampamento.profesional => 250,
      NivelDeCampamento.elite => 800,
      NivelDeCampamento.total => 2500,
    };

/// Lo que cuesta para una pelea con esa bolsa.
int costeDelNivel(NivelDeCampamento n, int bolsa) {
  if (n == NivelDeCampamento.casa) return 0;
  final double c = bolsa * parteDeLaBolsa(n);
  final int m = minimoDelNivel(n);
  return ((c < m ? m : c) / 50).round() * 50;
}

/// Avances de campamento para que rinda entero.
const int kAvancesParaElCampamento = 6;

/// Lo que da a la forma de la noche, entero.
double formaDelNivel(NivelDeCampamento n) => switch (n) {
      NivelDeCampamento.casa => 0,
      NivelDeCampamento.profesional => 0.02,
      NivelDeCampamento.elite => 0.035,
      NivelDeCampamento.total => 0.05,
    };

/// La parte del estudio del rival (lib/estudio.dart) que se quita el
/// analista: deja de verse lo previsible porque se trabaja.
double frenoDelEstudio(NivelDeCampamento n) => switch (n) {
      NivelDeCampamento.casa || NivelDeCampamento.profesional => 0,
      NivelDeCampamento.elite => 0.5,
      NivelDeCampamento.total => 1.0,
    };

/// La parte del cansancio de llegar (lib/llegada.dart) que se quita la
/// recuperación del campamento.
double frenoDeLaLlegada(NivelDeCampamento n) => switch (n) {
      NivelDeCampamento.casa || NivelDeCampamento.profesional => 0,
      NivelDeCampamento.elite => 0.25,
      NivelDeCampamento.total => 0.5,
    };

/// Lo que se ha hecho del campamento tras [avances] (0-1).
double trabajoDelCampamento(int avances) => (avances / kAvancesParaElCampamento).clamp(0.0, 1.0);

/// Lo que da cada nivel, en palabras.
String efectoDelNivelEnTexto(NivelDeCampamento n) => switch (n) {
      NivelDeCampamento.casa => 'Nada de más.',
      NivelDeCampamento.profesional => '+2% de forma la noche de la pelea.',
      NivelDeCampamento.elite =>
        '+3,5% de forma; el analista te quita la mitad de lo que te tienen estudiado y llegas algo más fresco.',
      NivelDeCampamento.total =>
        '+5% de forma; no te pillan nada de lo que tenían estudiado y llegas mucho más fresco.',
    };
