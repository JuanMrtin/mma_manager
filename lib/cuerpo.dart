// Cuidar el cuerpo: en lo que se gasta el dinero un peleador que ya lo tiene.
//
// Aviso del jugador: "al final, cuando ya tienes bolsas muy grandes, el dinero
// no sirve para nada y lo tienes ahí acumulando". Medido con carreras
// simuladas (tool/sim/): un campeón de la UFA juntaba de 10 a 24 millones y
// gastaba menos de 100.000 al año. Lo que acaba la carrera de un peleador rico
// no es el dinero: es la edad y el daño. Así que el dinero compra años.
//
// Dos cosas, las dos con tiempo:
//  · El servicio médico, un sueldo al mes. No rinde el primer mes: el equipo
//    tiene que conocerte, y lo que hace se nota con la continuidad
//    ([kMesesParaConocerte]). Frena el declive de la edad y amortigua lo que
//    deja cada nocaut.
//  · Los tratamientos: semanas sin entrenar (y sin pelea firmada) para
//    recuperar algo de lo perdido. Cada vez rinden igual pero cuestan más, y
//    hay un tope por carrera: el cuerpo no se reconstruye sin fin.
//
// Sustituye a la vieja lista de la clínica ("+2 de barbilla por 15.000",
// "+5 de cardio por 3.000"), que se podía comprar sin límite: con dinero
// sobrante la edad y los nocauts dejaban de existir.
//
// Sin interfaz (test/cuerpo_test.dart). En `Manager`, sección "CUIDAR EL
// CUERPO"; la pantalla, en la app Clínica del móvil.
import 'fighter.dart';

enum ServicioMedico { ninguno, fisio, equipoMedico, altoRendimiento }

String nombreDelServicio(ServicioMedico s) => switch (s) {
      ServicioMedico.ninguno => 'Sin servicio médico',
      ServicioMedico.fisio => 'Fisio de confianza',
      ServicioMedico.equipoMedico => 'Equipo médico propio',
      ServicioMedico.altoRendimiento => 'Centro de alto rendimiento',
    };

String descripcionDelServicio(ServicioMedico s) => switch (s) {
      ServicioMedico.ninguno => 'Te curas en la mutua y con lo que sepa tu entrenador.',
      ServicioMedico.fisio => 'Un fisioterapeuta que te conoce: descargas después de cada sesión y revisiones.',
      ServicioMedico.equipoMedico =>
        'Médico deportivo, fisio y preparador de prevención: cuello, articulaciones y pruebas cada mes.',
      ServicioMedico.altoRendimiento =>
        'Lo de las estrellas: tu propio centro, con médicos, fisios, nutrición y seguimiento diario.',
    };

/// Lo que cuesta al mes.
int costeDelServicio(ServicioMedico s) => switch (s) {
      ServicioMedico.ninguno => 0,
      ServicioMedico.fisio => 1500,
      ServicioMedico.equipoMedico => 6000,
      ServicioMedico.altoRendimiento => 20000,
    };

/// Meses con el mismo servicio para que rinda entero.
const int kMesesParaConocerte = 6;

/// Cuánto rinde el servicio después de [meses] contigo (0-1).
double continuidad(int meses) => (meses / kMesesParaConocerte).clamp(0.0, 1.0);

/// La parte del declive de la edad que se ahorra, con el servicio a pleno
/// rendimiento.
double frenoDelDeclive(ServicioMedico s) => switch (s) {
      ServicioMedico.ninguno => 0,
      ServicioMedico.fisio => 0.15,
      ServicioMedico.equipoMedico => 0.3,
      ServicioMedico.altoRendimiento => 0.45,
    };

/// Los puntos que se ahorra cada nocaut (o sumisión con lesión), a pleno
/// rendimiento.
int alivioDelDano(ServicioMedico s) => switch (s) {
      ServicioMedico.ninguno => 0,
      ServicioMedico.fisio => 0,
      ServicioMedico.equipoMedico => 1,
      ServicioMedico.altoRendimiento => 2,
    };

/// Al cambiar de servicio se pierde la mitad de lo construido: el equipo
/// nuevo no te conoce, aunque el historial médico viaje contigo.
int mesesTrasCambiar(int meses) => meses ~/ 2;

// ── Los tratamientos ───────────────────────────────────────────────────────

enum Tratamiento { cuello, fisico, imagen }

String nombreDelTratamiento(Tratamiento t) => switch (t) {
      Tratamiento.cuello => 'Rehabilitación de cuello y mandíbula',
      Tratamiento.fisico => 'Reconstrucción física',
      Tratamiento.imagen => 'Campaña de imagen',
    };

String descripcionDelTratamiento(Tratamiento t) => switch (t) {
      Tratamiento.cuello =>
        'Fortalecimiento del cuello, revisiones neurológicas y descanso pautado. Recupera +3 de barbilla máxima.',
      Tratamiento.fisico =>
        'Un bloque largo de fuerza y resistencia con especialistas. Recupera +2 de cardio y de pegada máximos.',
      Tratamiento.imagen => 'Agencia, fotos y entrevistas en los grandes medios. +6 de carisma.',
    };

/// Lo que cuesta la primera vez.
int precioBaseDelTratamiento(Tratamiento t) => switch (t) {
      Tratamiento.cuello => 120000,
      Tratamiento.fisico => 150000,
      Tratamiento.imagen => 25000,
    };

/// Veces que se puede hacer en toda la carrera; null, sin tope. (El
/// psicólogo no está aquí: tiene sus sesiones en la misma app.)
int? topeDelTratamiento(Tratamiento t) => switch (t) {
      Tratamiento.cuello => 2,
      Tratamiento.fisico => 2,
      Tratamiento.imagen => 4,
    };

/// Avances (de dos días) sin poder entrenar ni pelear.
int bajaDelTratamiento(Tratamiento t) => switch (t) {
      Tratamiento.cuello => 12,
      Tratamiento.fisico => 15,
      Tratamiento.imagen => 0,
    };

/// Cada vez cuesta más: el cuerpo responde peor y los mejores cobran más a
/// quien vuelve.
int precioDelTratamiento(Tratamiento t, int vecesHecho) {
  double p = precioBaseDelTratamiento(t).toDouble();
  if (topeDelTratamiento(t) != null) {
    for (int i = 0; i < vecesHecho; i++) {
      p *= 1.8;
    }
  }
  return (p / 500).round() * 500;
}

/// Aplica lo que da el tratamiento al peleador.
void aplicarTratamiento(Tratamiento t, Fighter f) {
  switch (t) {
    case Tratamiento.cuello:
      f.maxChin = (f.maxChin + 3).clamp(1, 100);
      f.chin = (f.chin + 3).clamp(1, f.maxChin);
    case Tratamiento.fisico:
      f.maxCardio = (f.maxCardio + 2).clamp(1, 100);
      f.cardio = (f.cardio + 2).clamp(1, f.maxCardio);
      f.maxPower = (f.maxPower + 2).clamp(1, 100);
      f.power = (f.power + 2).clamp(1, f.maxPower);
    case Tratamiento.imagen:
      f.charisma = (f.charisma + 6).clamp(1, 100);
  }
}
