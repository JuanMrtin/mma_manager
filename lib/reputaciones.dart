// Cómo te ven. No hay una reputación: el vestuario puede quererte y las marcas
// no fiarse de ti. Cada una sale de cosas que han pasado de verdad, y se dice
// de cuáles. Ninguna asegura nada: inclinan un poco lo que te ofrecen.
//
// Sin interfaz (test/cercanos_test.dart). Los datos los pone Manager
// (lib/tu_gente.dart).
enum Mirada {
  deportiva('Como deportista'), profesional('Como profesional'), comercial('Para las marcas'), aficion('La afición'),
  entrenadores('Los entrenadores'), representantes('Los representantes'), promotores('Las promotoras'),
  medios('La prensa'), gimnasio('Tu gimnasio'), historia('La historia');

  const Mirada(this.titulo);
  final String titulo;
}

/// Lo más que mueven tus gestos una de ellas.
const int kTopeDeGestos = 25;

/// Una mirada: la cifra (0-100, no se enseña) y por qué.
class Vista {
  final Mirada mirada;
  final int valor;
  final List<String> porque;
  const Vista(this.mirada, this.valor, this.porque);

  String get enPalabras => mirada == Mirada.historia && valor < 38
      ? 'Está por escribir'
      : valor >= 85
      ? 'De lo mejor que hay'
      : valor >= 68
          ? 'Muy bien visto'
          : valor >= 52
              ? 'Bien visto'
              : valor >= 38
                  ? 'Ni fu ni fa'
                  : valor >= 22
                      ? 'Con dudas'
                      : 'Mal visto';
}

/// Lo que queda de ti al retirarte: el cinturón y el cariño van por separado. Se
/// puede ser campeón y acabar sin nadie, y no serlo nunca y que te quieran todos.
String comoTeRecuerdan({required bool campeon, required int carino}) => switch ((campeon, carino)) {
      (true, >= 58) => 'Te admiran por lo que ganaste y te quieren por cómo lo hiciste.',
      (true, < 44) => 'Llegaste arriba, y por el camino se quedó mucha gente.',
      (true, _) => 'De lo que ganaste se acuerdan todos. De ti, los de siempre.',
      (false, >= 58) => 'Nunca tuviste el cinturón. Cuando entras en un gimnasio, se para el entrenamiento.',
      (false, < 42) => 'No llegó el cinturón, y casi nadie preguntó por ti.',
      _ => 'Sin cinturón y con la cabeza alta. No es poco.',
    };

/// Cuánto inclinan tus gestos lo que te ofrecen: de -8 % a +8 %. Lo demás (los
/// seguidores, el puesto, la promotora) ya cuenta en cada oferta: aquí no se
/// cobra dos veces.
double empujon(int gestos) => 1 + gestos.clamp(-kTopeDeGestos, kTopeDeGestos) / kTopeDeGestos * 0.08;

/// Lo que se dice de ti frente a lo que eres (§7.2).
enum Fama { infravalorado, justo, inflado }

Fama famaFrenteANivel({required int ruido, required int nivel}) => ruido - nivel >= 22
    ? Fama.inflado
    : nivel - ruido >= 22
        ? Fama.infravalorado
        : Fama.justo;
