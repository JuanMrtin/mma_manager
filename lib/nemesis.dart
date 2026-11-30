// Las rivalidades con memoria. No todos los rivales son iguales: con algunos la
// cosa se va calentando pelea a pelea, rueda de prensa a rueda de prensa, en
// redes y en los encontronazos de los eventos. Cuanto más calor, más vende la
// pelea y más guerra es: se pega más, se acaba más y los dos salen a por
// todas. Si no pasa nada, se enfría poco a poco. El rival con más calor es tu
// némesis.
//
// En modo entrenador, la rivalidad es entre gimnasios: tu escuela contra la de
// un entrenador al que te cruzas una y otra vez. Sin interfaz
// (test/nemesis_test.dart).

/// Lo que calienta una rivalidad cada cosa.
const int kCalorPorPelea = 15;
const int kCalorPorFinal = 10;
const int kCalorPorPolemica = 12;
const int kCalorPorTitulo = 10;
const int kCalorPorRuedaDePrensa = 8;
const int kCalorPorEncontronazo = 10;

/// Desde aquí, es tu némesis.
const int kCalorDeNemesis = 50;

/// Cómo se llama el calor, en palabras.
String nombreDelCalor(int c) => c >= 80
    ? 'Odio declarado'
    : c >= kCalorDeNemesis
        ? 'Némesis'
        : c >= 30
            ? 'Rivalidad'
            : c > 0
                ? 'Cuentas pendientes'
                : 'Sin historia';

/// Lo que se suma a la bolsa por el calor, en tanto por ciento (hasta 30).
int bonusDeBolsaPorCalor(int calor) => (calor * 0.3).round().clamp(0, 30);

/// La intensidad de la pelea (0 a 1) que da el calor: a partir de 30.
double intensidadPorCalor(int calor) => ((calor - 30) / 70).clamp(0.0, 1.0);

/// Lo que se enfría al mes sin nada que la avive.
const int kEnfriamientoMensual = 2;
