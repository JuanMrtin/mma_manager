// El campamento fuera de casa: irse a entrenar donde mejor se enseña lo que
// necesitas. Tailandia para el golpeo, Daguestán para la lucha, Brasil para
// el jiu-jitsu, la altura para el cardio. Se entrena mejor lo de allí, pero
// cuesta dinero, el viaje cansa y en casa se te echa de menos.
//
// Se elige una vez por pelea, con tiempo (diez días o más), y vale hasta la
// pelea.
//
// Sin interfaz (test/tanda10_test.dart).

enum DestinoDeCampamento { tailandia, daguestan, brasil, altura }

String nombreDelDestino(DestinoDeCampamento d) => switch (d) {
      DestinoDeCampamento.tailandia => 'Tailandia',
      DestinoDeCampamento.daguestan => 'Daguestán',
      DestinoDeCampamento.brasil => 'Brasil',
      DestinoDeCampamento.altura => 'Campamento en altura',
    };

String descripcionDelDestino(DestinoDeCampamento d) => switch (d) {
      DestinoDeCampamento.tailandia => 'Muay thai dos veces al día. Golpeo, patadas y clinch de pie.',
      DestinoDeCampamento.daguestan => 'Lucha en la montaña con los mejores luchadores del mundo.',
      DestinoDeCampamento.brasil => 'Jiu-jitsu en la cuna del jiu-jitsu: guardia, llaves y estrangulaciones.',
      DestinoDeCampamento.altura => 'Dos mil metros de altitud: el cardio sube como en ningún otro sitio.',
    };

/// La categoría de sub-habilidades que se entrena mejor allí (`kSubSkillsByCategory`),
/// o null en la altura, que es cardio.
String? categoriaDelDestino(DestinoDeCampamento d) => switch (d) {
      DestinoDeCampamento.tailandia => 'striking',
      DestinoDeCampamento.daguestan => 'grappling',
      DestinoDeCampamento.brasil => 'submissions',
      DestinoDeCampamento.altura => null,
    };

/// Lo que rinde de más entrenar allí lo suyo.
const double kMejoraFuera = 1.4;

/// Lo que se multiplica la mejora del cardio en la altura.
const double kCardioEnAltura = 1.6;

/// Lo que cuesta: el viaje, el alojamiento y el gimnasio de allí.
int costeDelDestino(DestinoDeCampamento d) => switch (d) {
      DestinoDeCampamento.tailandia => 4000,
      DestinoDeCampamento.daguestan => 3500,
      DestinoDeCampamento.brasil => 4500,
      DestinoDeCampamento.altura => 3000,
    };

/// La fatiga del viaje al llegar.
const double kFatigaDelViaje = 8;

/// Lo que sube la tensión en casa por irte un mes fuera.
const int kTensionPorIrseFuera = 15;
