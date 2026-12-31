// La guía del juego: un capítulo por sistema, uno por deporte, los atributos, los
// contratos, cómo se puntúa, los premios y el glosario. Sin interfaz: se pinta en
// lib/guia_screen.dart y se lee desde el menú, en el móvil y en los negocios.
//
// En la partida, los capítulos se te abren cuando te hacen falta: al cambiar de
// deporte, al firmar con quien no te deja competir fuera, al llamarte tu país. Lo
// demás también se puede leer; va detrás. (test/guia_test.dart)
import 'deportes_de_la_partida.dart';
import 'disciplinas.dart';
import 'fighter.dart';
import 'fuera_de_casa.dart';
import 'honores.dart';
import 'manager.dart';
import 'permisos.dart';

import 'tu_casa.dart';
import 'peso.dart';
import 'random_events.dart' show enDolares;
import 'seleccion.dart';
import 'vivir_del_deporte.dart';

enum ParteDeGuia {
  empezar('Tu peleador'), entrenar('Entrenar y cuidarte'), pelear('Antes y durante la pelea'), carrera('Tu carrera'), fuera('Lejos del gimnasio'), deportes('Otros deportes y tu país'), queda('Lo que queda'), oficios('Otros oficios');

  const ParteDeGuia(this.titulo);
  final String titulo;
}

class Pregunta {
  final String que;
  final List<String> opciones;
  final int buena;
  final String porque;
  const Pregunta(this.que, this.opciones, this.buena, this.porque);
}

class Capitulo {
  final String id, titulo;
  final ParteDeGuia parte;

  /// Qué es, cómo funciona, qué decides y lo que puede traer.
  final String que;
  final List<String> como, decides, trae;

  /// Con qué otros capítulos va.
  final List<String> toca;

  /// Dónde está en el juego.
  final String donde;
  final Pregunta? pregunta;

  /// Cuándo te hace falta. Sin él, desde el primer día.
  final bool Function(Manager m)? cuando;

  /// Cómo vas tú en esto, hoy.
  final String? Function(Manager m)? tuyo;

  const Capitulo(this.id, this.titulo, this.parte,
      {required this.que, required this.como, required this.decides, required this.trae, this.toca = const [], this.donde = '', this.pregunta, this.cuando, this.tuyo});
}

String _dias(int avances) => '${avances * 2}';
bool _pro(Manager m) => m.isProfessional || (m.viveDeOtroDeporte && disciplina(m.deportePrincipal!).formato == Formato.velada);

final List<Capitulo> kCapitulos = [
  // ── TU PELEADOR ───────────────────────────────────────────────────────────
  Capitulo('creacion', 'Crear a tu deportista', ParteDeGuia.empezar,
      que: 'Quién eres el primer día: nombre, país, edad, peso, cuerpo y de qué deporte vienes.',
      como: [
        'El deporte del que vienes decide en qué eres bueno al empezar. No decide en qué lo serás al final.',
        'El país pone los compañeros de selección, los torneos de casa y el himno.',
        'La estatura y la envergadura pesan en las distancias: quien es largo pega desde más lejos y le cuesta más que no le entren.',
        'Puedes empezar en la jaula o vivir de otro deporte y pasarte a ella cuando quieras. O no pasarte nunca.',
      ],
      decides: ['Edad: empezar joven da más años para aprender; empezar mayor, más cuerpo desde el principio.', 'Peso: bajar mucho cansa en cada pesaje; no bajar nada te deja más pequeño que los demás.'],
      trae: ['Todo lo que elijas se puede cambiar con los años menos la edad, la estatura y de dónde vienes.'],
      toca: ['atributos', 'potencial', 'pesos'],
      donde: 'Menú principal, Nueva partida',
      pregunta: Pregunta('Vienes del judo. ¿Qué significa?', ['Que solo podrás pelear en el suelo', 'Que empiezas mejor en derribos y peor de pie', 'Que tu techo es más bajo'], 1, 'De dónde vienes es tu salida, no tu meta. Lo demás se entrena.')),
  Capitulo('atributos', 'Atributos y habilidades', ParteDeGuia.empezar,
      que: 'Catorce habilidades concretas y, encima, los atributos que salen de ellas.',
      como: [
        'Los números van de 1 a 99. Hasta 60 se aprende deprisa; por encima de 80 cada punto cuesta meses.',
        'Tu golpeo sale del jab, el cruzado, los ganchos, las patadas y el movimiento. Tu lucha, de los derribos, el clinch y el control. Tus sumisiones, de la guardia, las estrangulaciones y las llaves.',
        'El cardio, el poder y la barbilla son del cuerpo. La barbilla no se entrena mucho y se gasta con los nocauts.',
        'Al trabajar una habilidad, las de su familia suben también, más despacio.',
      ],
      decides: ['Cerrar tus agujeros o afilar lo que ya haces bien. Un agujero grande se nota antes que una virtud más.'],
      trae: ['Lo que dejas de practicar se oxida poco a poco, y vuelve antes que la primera vez.'],
      toca: ['entrenamiento', 'potencial', 'estilos'],
      donde: 'Pestaña Peleador, Tu desarrollo',
      tuyo: (m) => 'Golpeo ${m.currentFighter.striking}, lucha ${m.currentFighter.grappling}, sumisiones ${m.currentFighter.submissions}, defensa de derribo ${m.currentFighter.takedownDefense}.',
      pregunta: Pregunta('¿De dónde sale tu número de golpeo?', ['Se entrena directamente', 'De tus peleas ganadas', 'De tus habilidades de pie'], 2, 'Entrenas el jab o la patada, y el golpeo sube con ellas.')),
  Capitulo('potencial', 'Potencial y techo', ParteDeGuia.empezar,
      que: 'Hasta dónde puedes llegar. Nadie lo sabe seguro, tampoco tú.',
      como: [
        'Tu techo no se sortea: lo marca lo que haces. Cerca de él se aprende mucho más despacio.',
        'El informe de los ojeadores lo estima. De los demás solo ves un rango, que se estrecha al conocerles mejor.',
        'El techo se mueve: un nocaut en el primer asalto pasados los treinta o tres derrotas seguidas lo bajan, y algunas decisiones lo suben o lo bajan.',
        'Al principio no se sabe: se va viendo con tus primeras ocho peleas, en el deporte que sea, y ochenta sesiones de trabajo. Cómo se calcula exactamente no lo sabe nadie.',
        'Después, una noche grande (un cinturón, ganar a alguien mejor, una actuación de época) puede subirlo. Un año serio de trabajo también. Un año sin entrenar o entrenando reventado, lo baja.',
      ],
      decides: ['Cuándo cambiar de gimnasio o de maestro si te has estancado.', 'Cuánto castigo aceptas en los entrenamientos y en las peleas.'],
      trae: ['Llegar tarde a tu techo es peor que tener un techo bajo: los años no esperan.'],
      toca: ['atributos', 'entrenadores', 'salud'],
      donde: 'Pestaña Peleador, Tu desarrollo, Potencial',
      pregunta: Pregunta('Llevas meses sin mejorar. ¿Qué puede pasar?', ['Que estés cerca de tu techo, o cansado, o en un gimnasio que se te ha quedado pequeño', 'Que el juego esté roto', 'Que haya que pelear más'], 0, 'Mira primero la fatiga, luego el gimnasio y al final el informe del techo.')),

  // ── ENTRENAR Y CUIDARTE ───────────────────────────────────────────────────
  Capitulo('entrenamiento', 'Entrenar', ParteDeGuia.entrenar,
      que: 'Cada avance son dos días y una sesión. Tú eliges qué trabajas.',
      como: [
        'Marca una o dos habilidades en Gimnasio: se trabajan en cada avance hasta que las cambies.',
        'Cada sesión puede dejar un punto o no dejar nada. Suma el gimnasio, el entrenador, lo fresco que estés y lo inteligente que seas.',
        'Con pelea firmada empieza el campamento: se aprende más deprisa y se cansa uno más.',
        'Tras cada pelea tu esquina te deja deberes. Entrenar eso rinde más durante unas semanas.',
      ],
      decides: ['Una cosa a fondo o dos a medias.', 'Descansar a tiempo. Un día parado vale más que tres sesiones reventado.'],
      trae: ['Entrenar siempre lo mismo te hace bueno y previsible: los rivales lo estudian.'],
      toca: ['fatiga', 'gimnasios', 'sparring'],
      donde: 'Pestaña Gimnasio, y el botón de avanzar en Inicio',
      pregunta: Pregunta('Estás al 60 % de fatiga. ¿Qué rinde más?', ['Entrenar el doble', 'Descansar', 'Cambiar de habilidad'], 1, 'Con esa fatiga una sesión deja mucho menos y las lesiones están cerca.')),
  Capitulo('fatiga', 'Fatiga y recuperación', ParteDeGuia.entrenar,
      que: 'Lo cansado que llevas el cuerpo, de 0 a 100.',
      como: [
        'Sube con cada sesión, más con el sparring, el corte de peso, los viajes y las noches malas.',
        'Baja descansando. También ayudan tu casa, el fisio y el servicio médico.',
        'Cuanta más llevas, menos aprendes, más te lesionas y peor sales a pelear.',
      ],
      decides: ['Cuándo aflojar antes de una pelea. Los últimos días no te hacen mejor, solo te cansan.'],
      trae: ['Llegar fresco es una ventaja. Llegar pasado de vueltas se nota desde el primer asalto.'],
      toca: ['entrenamiento', 'lesiones', 'preparacion'],
      donde: 'Pestaña Inicio, arriba',
      tuyo: (m) => m.fatigue >= 60 ? 'Llevas un ${m.fatigue.round()} %. Toca parar.' : m.fatigue >= 35 ? 'Llevas un ${m.fatigue.round()} %. Se puede entrenar, con cuidado.' : 'Llevas un ${m.fatigue.round()} %. Estás fresco.',
      pregunta: Pregunta('Quedan cuatro días para pelear. ¿Qué haces?', ['Sparring a tope', 'Descansar', 'Empezar una habilidad nueva'], 1, 'Lo que no sepas hoy no lo vas a aprender en cuatro días. Lo cansado sí se te quita.')),
  Capitulo('lesiones', 'Lesiones', ParteDeGuia.entrenar,
      que: 'Lo que te para: entrenando, peleando o por no parar a tiempo.',
      como: [
        'De baja no se entrena ni se pelea. Las leves son días; una rodilla son meses.',
        'Algunas dejan secuela: vuelve de vez en cuando y resta mientras molesta.',
        'Tras un nocaut la comisión te suspende un tiempo aunque te encuentres bien.',
        'Ojo con esconderla: se puede pelear lesionado, y se paga.',
      ],
      decides: ['Operarte o ir tirando.', 'Volver cuando dice el médico o cuando dices tú.', 'Contarlo o callártelo antes de una pelea.'],
      trae: ['Volver antes de tiempo te hace rendir peor y multiplica las recaídas.'],
      toca: ['fatiga', 'salud', 'sparring'],
      donde: 'Móvil, Clínica',
      tuyo: (m) => m.injuredWeeks > 0 ? 'Estás de baja: te quedan ${_dias(m.injuredWeeks)} días.' : m.currentFighter.chronicInjuries.isNotEmpty ? 'Arrastras una secuela. Mírala en la clínica.' : 'Estás sano.'),
  Capitulo('gimnasios', 'Gimnasios', ParteDeGuia.entrenar,
      que: 'Dónde entrenas, con quién y cuánto cuesta al mes.',
      como: [
        'Uno mejor te hace aprender más deprisa y tiene mejores compañeros.',
        'Son sitios con dueño, cuentas y gente: se llenan, se vacían, cambian de manos y alguno cierra.',
        'Tienen sus puertas: hay que tener cierto nombre para entrar en los mejores.',
        'Con dinero puedes montar el tuyo. Lo bueno que sea atrae a más gente y mejor.',
      ],
      decides: ['Quedarte con los de siempre o irte donde se aprende más.', 'Pagar un gimnasio grande antes de poder permitírtelo.'],
      trae: ['Cambiar de gimnasio deja atrás compañeros, y a veces a alguien enfadado.'],
      toca: ['entrenadores', 'companeros', 'economia'],
      donde: 'Pestaña Gimnasio',
      tuyo: (m) => m.currentGym == null ? null : 'Entrenas en ${m.currentGym!.name}.'),
  Capitulo('entrenadores', 'Entrenadores', ParteDeGuia.entrenar,
      que: 'Quien te enseña. Una persona, con su manera de hablar y sus planes.',
      como: [
        'Cada uno enseña mejor unas cosas y peor otras. Con él aprendes antes lo suyo.',
        'La esquina de la noche de la pelea es otro puesto y cobra por pelea. Los demás cobran al mes.',
        'Otros gimnasios intentan llevárselo. Subirle el sueldo ayuda, y a veces se va igual.',
        'También se hacen mayores y se retiran.',
      ],
      decides: ['Qué contestarle cuando te cuenta que tiene otra oferta.', 'Hacerle caso o no cuando te dice que pares.'],
      trae: ['Un entrenador que se va se lleva lo que te enseñaba y, a veces, a un compañero.'],
      toca: ['gimnasios', 'preparacion', 'relaciones'],
      donde: 'Móvil, Mi equipo; y pestaña Gimnasio',
      pregunta: Pregunta('Tu entrenador tiene otra oferta y le subes el sueldo. ¿Se queda?', ['Siempre', 'Puede ser: depende de por qué se quería ir', 'Nunca'], 1, 'Si se iba por dinero, el dinero ayuda. Si se iba por otra cosa, menos.')),
  Capitulo('companeros', 'Compañeros', ParteDeGuia.entrenar,
      que: 'Los que entrenan contigo cada día.',
      como: [
        'Hacen de sparring gratis. Cuanto mejores son, más aprendes.',
        'Quieren cosas: un cinturón, dinero, un gimnasio mayor. Con confianza te las cuentan.',
        'Se van, se lesionan, se retiran o te piden favores.',
        'Alguno puede acabar siendo tu rival. Se puede decir que no a pelear con uno.',
      ],
      decides: ['Ayudarles o ir a lo tuyo.', 'Aceptar o no una pelea contra uno de ellos.'],
      trae: ['Lo que haces por ellos se recuerda. Lo que no haces, también.'],
      toca: ['sparring', 'relaciones', 'rivalidades'],
      donde: 'Pestaña Gimnasio, Tus compañeros',
      tuyo: (m) => m.companeros.isEmpty ? null : 'Entrenas con ${m.companeros.length}.'),
  Capitulo('sparring', 'Sparring', ParteDeGuia.entrenar,
      que: 'Pelear sin que cuente. Es lo que más enseña y lo que más rompe.',
      como: [
        'Con pelea firmada puedes pagar sparrings que imitan a tu rival. Suben varias cosas a la vez.',
        'Los compañeros lo hacen gratis, según el gimnasio.',
        'Con mucha fatiga, el riesgo de lesión se dispara.',
        'Te pueden llamar a ti para hacer de sparring de otro: aprendes de él, y esos días no entrenas lo tuyo.',
      ],
      decides: ['Ir a tope o con cabeza.', 'Gastar en un sparring caro o en el resto del campamento.'],
      trae: ['Los golpes del gimnasio también cuentan para la barbilla.'],
      toca: ['fatiga', 'lesiones', 'companeros'],
      donde: 'Pestaña Gimnasio, con pelea firmada'),
  Capitulo('peso', 'Nutrición y corte de peso', ParteDeGuia.entrenar,
      que: 'Lo que pesas entre peleas, y lo que haces para dar el peso el día antes.',
      como: [
        'La dieta mueve tu peso natural poco a poco. El corte quita agua en dos días.',
        'Cuanto más cortas, más grande entras en la jaula y peor llegas. Pasado un punto, solo pierdes.',
        'Sin título en juego suele haber un margen de una libra. Por el cinturón, ninguno.',
        'Alguna organización pesa por hidratación: allí no vale quitarse agua.',
        'Cortar mal deja desgaste: a la larga cada corte cuesta más, y el médico acaba recomendando subir de categoría.',
      ],
      decides: ['El método el día del pesaje: cada uno dice cuántas veces sale bien y lo que te deja.', 'Cambiar de categoría si cada pesaje es un suplicio.'],
      trae: ['No dar el peso cuesta parte de la bolsa, el título en juego y tu nombre con esa organización. Repetirlo, mucho más.'],
      toca: ['pesos', 'preparacion', 'fatiga'],
      donde: 'Peleador, Tu desarrollo, Cuerpo; y el día de la pelea',
      tuyo: (m) => m.entrenando ? null : 'Hoy pesas ${kg(m.pesoNatural)} y compites en ${m.currentFighter.weightClass}.',
      pregunta: Pregunta('Peleas por el título y das medio kilo de más. ¿Qué pasa?', ['Nada, hay margen', 'No puedes ganar el cinturón', 'Te bajan de categoría'], 1, 'En las peleas por el título no hay margen.')),
  Capitulo('salud', 'Salud y desgaste', ParteDeGuia.entrenar,
      que: 'Lo que el cuerpo va apuntando aunque hoy no duela.',
      como: [
        'Cada nocaut te quita barbilla, y ya no vuelve.',
        'A partir de cierta edad se pierde algo cada año. En los deportes de velocidad, antes; en el suelo, más tarde.',
        'El servicio médico frena las dos cosas si se paga todos los meses, no un mes suelto.',
        'Los tratamientos ayudan, te dejan unos días de baja y cada vez cuestan más.',
      ],
      decides: ['Parar un combate perdido o seguir de pie.', 'Gastar en cuidarte cuando todavía no te hace falta.'],
      trae: ['Muchas carreras no acaban por edad: acaban porque la comisión ya no da licencia.'],
      toca: ['lesiones', 'retirada', 'potencial'],
      donde: 'Móvil, Clínica'),
  Capitulo('cicatrices', 'Lo que cuenta tu cuerpo', ParteDeGuia.entrenar,
      que: 'Las marcas que te van dejando las peleas, con quién te las hizo y qué noche.',
      como: [
        'Una ceja cosida se vuelve a abrir antes. Una nariz rota quita aire en los asaltos largos.',
        'La mano, el pie o la rodilla que se rompió se rompe más fácil la segunda vez.',
        'Se ven en tu cara, y también en la de tus rivales.',
        'Quien pelea contigo las ve y va a por ellas. Tú puedes hacer lo mismo.',
      ],
      decides: ['Operarte la ceja o la nariz: cuesta dinero y días de baja.'],
      trae: ['Hay peleas que se paran por un corte de hace cinco años.'],
      toca: ['salud', 'lesiones'],
      donde: 'Peleador, Tu desarrollo, Cuerpo; se operan en Móvil, Clínica',
      tuyo: (m) => switch (m.currentFighter.cicatrices?.length ?? 0) { 0 => null, 1 => 'Tienes una marca.', final n => 'Tienes $n marcas.' }),

  // ── ANTES Y DURANTE LA PELEA ──────────────────────────────────────────────
  Capitulo('preparacion', 'Preparar un combate', ParteDeGuia.pelear,
      que: 'Las semanas entre la firma y la campana.',
      como: [
        'El centro de prepelea tiene todo: el rival, tu plan y la noche.',
        'El informe dice cómo gana, cómo pierde y cómo choca con lo tuyo.',
        'En la jaula puedes traer un sparring que pelee como él: cuesta y cansa, pero te sorprende menos.',
        'Puedes poner dinero en el campamento o irte fuera a prepararlo.',
        'El día antes se pesa y se mira al otro a la cara.',
        'Si se filtra un vídeo de tu sparring, el rival estudia ese plan. Cambias de táctica o lo dejas como señuelo.',
      ],
      decides: ['El plan: necesita días de trabajo para que cuente.', 'Cuánto gastar. Sale de tu bolsa.', 'Cuándo aflojar.'],
      trae: ['Llegar bien preparado, fresco y en tu peso puede dar la vuelta a una diferencia pequeña de nivel.'],
      toca: ['estrategia', 'peso', 'fatiga'],
      donde: 'Toca el cartel de la pelea en Inicio',
      tuyo: (m) => m.scheduledFight == null || m.scheduledFight!.boxeo ? null : 'Peleas con ${m.scheduledFight!.opponent.name} dentro de ${_dias(m.weeksUntilFight())} días.'),
  Capitulo('vestuario', 'El vestuario y el árbitro', ParteDeGuia.pelear,
      que: 'La última hora antes de salir, y quién va a estar dentro con vosotros.',
      como: [
        'Tu equipo te cuenta lo que ha visto del rival y te dice cómo saldría. Cuanto mejores son tu entrenador, tu esquina y el campamento, más ven y menos se equivocan.',
        'Casi todas las noches pasa algo en el vestuario, y lo que haces se nota al sonar la campana.',
        'Cada árbitro tiene su manera: uno para pronto, otro deja seguir, otro levanta del suelo y otro no perdona una falta.',
        'Se acuerda de ti: de los puntos que te quitó y de si pediste que no te tocara.',
      ],
      decides: ['Salir como dice tu equipo o a tu manera.', 'Lo primero que quieres oír de tu esquina.', 'Pedir otro árbitro o callarte.'],
      trae: ['Con un equipo flojo, el consejo puede estar equivocado.'],
      toca: ['preparacion', 'estrategia', 'entrenadores'],
      donde: 'Justo antes de pelear. Se quita en Ajustes, Vestuario'),
  Capitulo('ver_peleas', 'Cómo ver las peleas', ParteDeGuia.pelear,
      que: 'Verlas enteras dibujadas en 2D, que es lo normal, o seguirlas por texto.',
      como: [
        'En 2D se ve todo, de la campana al final, en todos los deportes.',
        'Con texto y momentos, lo gordo se ve en vídeo y el resto se cuenta.',
        'Con solo texto no sale ningún dibujo ni vídeo.',
        'En automático la pelea va sola; el botón de siguiente salta lo que se esté dibujando.',
        'Cambiarlo no toca el resultado: se pelea igual.',
      ],
      decides: ['Ver cada golpe o ir más deprisa.'],
      trae: ['En 2D las peleas duran más.'],
      toca: ['estrategia', 'puntuar'],
      donde: 'Ajustes, Cómo ver las peleas'),
  Capitulo('estrategia', 'Estrategia', ParteDeGuia.pelear,
      que: 'El plan antes, las órdenes durante y el minuto entre asaltos.',
      como: [
        'Hay cuatro planes: llevarle al suelo, hacerle correr, ir a por su barbilla o buscar la sumisión.',
        'Un plan que ataca su punto débil con tu punto fuerte ayuda. Uno que no te va, estorba.',
        'En cada tramo eliges cómo pelear: a distancia, presionando, al derribo, al clinch o a lo loco.',
        'Entre asaltos, la esquina propone un ajuste. Puedes hacerle caso o no.',
      ],
      decides: ['Guardar gasolina o ir a por él.', 'Arriesgar en el último asalto si vas por detrás.', 'Tirar la toalla a tiempo.'],
      trae: ['Si siempre ganas igual, el siguiente lo habrá preparado.'],
      toca: ['estilos', 'preparacion', 'puntuar'],
      donde: 'Centro de prepelea, y durante la pelea',
      pregunta: Pregunta('Tu rival no sabe parar un derribo y tú luchas bien. ¿Qué plan?', ['A por su barbilla', 'Llevarle al suelo', 'Hacerle correr'], 1, 'Lo mejor es donde se cruzan lo que tú haces bien y lo que él hace mal.')),
  Capitulo('estilos', 'Estilos de combate', ParteDeGuia.pelear,
      que: 'De qué manera ganas, y contra quién te cuesta.',
      como: [
        'Quien pega bien quiere estar de pie. Quien lucha bien decide si se está de pie o no.',
        'Un buen luchador manda sobre un pegador que no sabe parar derribos. Si sabe pararlos, manda el pegador.',
        'Quien es bueno con las sumisiones no teme estar abajo. Quien controla desde arriba le obliga a trabajar.',
        'Acabar varias veces de la misma forma te da un golpe de firma: hace más daño, y todos lo conocen.',
      ],
      decides: ['Contra quién aceptas pelear. Un rival peor con un estilo que te va mal puede ser peor idea.'],
      trae: ['Con los años se puede cambiar de estilo. Cuesta un tiempo malo y puede dar unos años más.'],
      toca: ['estrategia', 'atributos', 'transiciones'],
      donde: 'Peleador, Tu desarrollo; y el informe del rival'),
  Capitulo('puntuar', 'Cómo se gana', ParteDeGuia.pelear,
      que: 'Las maneras de acabar una pelea y lo que miran los jueces si no se acaba.',
      como: [
        'Se acaba por nocaut, por parada del árbitro o del médico, por sumisión o por descalificación.',
        'Si llega al final, tres jueces puntúan cada asalto: diez para quien lo gana y nueve o menos para el otro.',
        'Cuenta primero el daño, después la presión y al final quién mandó en la jaula.',
        'Los jueces son personas: a dos les puede gustar una pelea distinta.',
        'Con un corte feo el árbitro para y el médico mira: puedes insistir en que ves bien, o dejar que lo limpie a riesgo de que lo pare.',
        'Una lesión grave de una pelea se rehabilita en tres fases: con paciencia o apretando para volver antes, y eso se paga.',
      ],
      decides: ['Asegurar un asalto o buscar el final.', 'Dejar algo para los últimos segundos, que se recuerdan.'],
      trae: [
        'Una decisión dividida pesa menos que una parada, y a veces trae revancha.',
        'Un robo se puede recurrir a la comisión: repasa los asaltos y, si está claro, queda en "sin resultado"; si es discutible, hay revancha.',
      ],
      toca: ['estrategia', 'ranking'],
      donde: 'Durante la pelea y en el resultado',
      pregunta: Pregunta('Ganas dos asaltos 10-9 y pierdes uno 10-8. ¿Cómo queda la tarjeta?', ['Ganas 28-27', 'Empate a 28', 'Pierdes 27-28'], 1, 'Diez, diez y ocho son 28. Nueve, nueve y diez, también 28.')),

  // ── TU CARRERA ────────────────────────────────────────────────────────────
  Capitulo('amateur', 'Competir como amateur', ParteDeGuia.carrera,
      que: 'Los primeros combates, sin sueldo, para aprender y que te vean.',
      como: [
        'En la jaula se empieza por el mundial amateur, un torneo de tres peleas.',
        'En los demás deportes, por los torneos del club, el regional y el nacional.',
        'Se compite más a menudo y con menos castigo. Perder aquí duele y no te cierra puertas.',
        'El récord de amateur va aparte del profesional.',
      ],
      decides: ['Cuánto quedarte. Más combates dan oficio; demasiados quitan años.'],
      trae: ['Quien llega a profesional con rodaje pasa menos nervios en las noches grandes.'],
      toca: ['debut', 'seleccion', 'juegos'],
      donde: 'Pestaña Inicio; y móvil, Deportes'),
  Capitulo('debut', 'El debut profesional', ParteDeGuia.carrera,
      que: 'La primera pelea en la que se cobra y que se queda para siempre en tu récord.',
      como: [
        'Hace falta una oferta de una organización pequeña. Llegan al destacar como amateur.',
        'La bolsa es corta: parte por pelear y parte por ganar.',
        'Desde ese día cada resultado cuenta para el ranking, para las ofertas y para tu nombre.',
        'Con menos de 18 no se puede ser profesional.',
      ],
      decides: ['Firmar con la primera que llega o esperar a otra mejor.', 'Llevar o no representante desde el principio.'],
      trae: ['Tres derrotas seguidas al empezar pueden dejarte sin contrato.'],
      toca: ['contratos', 'amateur', 'organizaciones'],
      donde: 'Pestaña Inicio',
      cuando: (m) => _pro(m) || m.currentFighter.age >= 17),
  Capitulo('contratos', 'Contratos', ParteDeGuia.carrera,
      que: 'Cuántas peleas debes, lo que cobras por cada una y lo que no puedes hacer mientras tanto.',
      como: [
        'La bolsa se cobra por pelear. El bonus, solo si ganas.',
        'Puede haber prima de firma, subida por cada victoria, parte de la taquilla y, muy arriba, puntos de la televisión de pago.',
        'Los más grandes son exclusivos: no puedes competir en nada más sin su permiso por escrito. Otros solo te atan en lo que lleva golpes.',
        'Si acabas el contrato siendo campeón, muchos se alargan solos.',
      ],
      decides: ['Pocas peleas para renegociar pronto, o muchas para estar tranquilo.', 'Cobrar más o guardar libertad.'],
      trae: ['Romper un contrato cuesta dinero o meses parado. Y en los despachos lo recuerdan.'],
      toca: ['negociar', 'permisos', 'organizaciones'],
      donde: 'Móvil, Promotora',
      cuando: _pro,
      tuyo: (m) => m.currentLeague == null || !m.isProfessional ? null : 'Con ${m.currentLeague!.name} te quedan ${m.fightsLeftOnContract} peleas, a ${enDolares(m.currentContractPurse)}.',
      pregunta: Pregunta('Tu contrato es «12.000 y 12.000». Pierdes. ¿Qué cobras?', ['24.000', '12.000', 'Nada'], 1, 'La primera cifra es por pelear; la segunda, solo si ganas.')),
  Capitulo('negociar', 'Negociar', ParteDeGuia.carrera,
      que: 'La mesa donde se decide todo lo anterior.',
      como: [
        'Tu fuerza sale de tu racha, tu público, tu puesto y de si hay alguien más llamando.',
        'Cada cosa que pides gasta paciencia. Si se acaba, se levantan.',
        'Un representante sabe hasta dónde se puede llegar, y se lleva su parte.',
        'Lo que se avisa antes de proponer es lo que pasa al proponer.',
      ],
      decides: ['Qué quieres de verdad: dinero, pocas peleas, libertad o seguridad.', 'Levantarte tú primero.'],
      trae: ['Firmar deprisa cuando nadie más llama sale barato para ellos.'],
      toca: ['contratos', 'economia', 'representante'],
      donde: 'Al llegar una oferta, y en Móvil, Promotora',
      cuando: _pro),
  Capitulo('representante', 'El representante', ParteDeGuia.carrera,
      que: 'Quien habla por ti y se lleva un porcentaje.',
      como: [
        'Abre puertas antes, negocia mejor y se ocupa de papeles y marcas.',
        'Lleva a más gente. Si tiene a tu próximo rival, tiene un problema, y tú también.',
        'Promete cosas. Se apunta lo que promete y se ve lo que cumple.',
      ],
      decides: ['Llevar uno grande que casi no te llama o uno pequeño que vive de ti.', 'Ir solo y quedarte con todo.'],
      trae: ['Cambiar de representante a mitad de contrato puede costar dinero y una mala relación.'],
      toca: ['negociar', 'patrocinios'],
      donde: 'Móvil, Mi equipo, Representante',
      cuando: _pro),
  Capitulo('organizaciones', 'Organizaciones', ParteDeGuia.carrera,
      que: 'Quien monta las noches y te paga.',
      como: [
        'Van por escalones. Desde las de barrio se llega a las nacionales y, con resultados, a las grandes.',
        'Cada una tiene dueño, dinero y manera de hacer las cosas. Alguna cierra, se vende o se junta con otra.',
        'Recuerdan: si diste el peso, si salvaste una noche, si te fuiste mal.',
        'Algunas tienen reglas propias: ring en vez de jaula, rodillazos en el suelo o pesaje por hidratación.',
      ],
      decides: ['Ser cabeza de cartel en una mediana o uno más en una grande.'],
      trae: ['Subir demasiado pronto suele acabar en dos derrotas y un despido.'],
      toca: ['contratos', 'ranking', 'campeonatos'],
      donde: 'Pestaña Ranking; y móvil, Promotora',
      cuando: _pro),
  Capitulo('ranking', 'Rankings', ParteDeGuia.carrera,
      que: 'La cola para el cinturón.',
      como: [
        'Se entra sin puesto. Ganando se sube; ganando a los de arriba, más.',
        'Cada organización tiene el suyo por peso, y hay una lista de los mejores sin mirar el peso.',
        'Estar parado mucho tiempo hace bajar.',
        'En los deportes de federación, los puntos salen de los torneos y caducan.',
        'Puedes buscar a cualquiera por su nombre y comparar a dos: récord, físico y puesto.',
      ],
      decides: ['Pelear con alguien por debajo de ti: poco que ganar y mucho que perder.', 'Esperar una pelea grande o seguir en marcha.'],
      trae: ['Con tres o cuatro victorias buenas y buen puesto se empieza a hablar del título.'],
      toca: ['campeonatos', 'organizaciones'],
      donde: 'Pestaña Ranking',
      cuando: _pro,
      tuyo: (m) => !m.isProfessional || m.currentLeague == null
          ? null
          : m.currentFighter.rank == 0
              ? 'Eres el campeón.'
              : m.currentFighter.rank > 15
                  ? 'Todavía no estás clasificado.'
                  : 'Vas el ${m.currentFighter.rank} de tu categoría.'),
  Capitulo('campeonatos', 'Campeonatos', ParteDeGuia.carrera,
      que: 'Las peleas por el cinturón, y lo que viene después.',
      como: [
        'Van a más asaltos y sin margen en la báscula.',
        'Un cinturón vacante se disputa entre los dos mejores que estén libres.',
        'El interino se pone en juego cuando el campeón no puede defender. No es lo mismo, y el público lo sabe.',
        'Cuando el campeón vuelve, campeón e interino se pelean el único cinturón. Si no vuelve, lo hereda el interino.',
        'A veces la promotora anuncia una eliminatoria: el que gane pelea por el título en su siguiente combate.',
        'Con dos cinturones de dos pesos tienes un año para defender el otro; si no, hay que soltarlo.',
        'Si tu promotora la absorben siendo campeón, tu cinturón se unifica con el de la nueva.',
        'En la UFA existe además el Cinturón del Pueblo: se lo juegan los dos golpeadores más seguidos de un peso, fuera del ranking.',
        'Defenderlo pesa en tu legado más que ganarlo una vez.',
      ],
      decides: ['Defender contra el que toca o contra el que más vende.', 'Subir de peso a por un segundo cinturón.', 'Dejarlo libre.'],
      trae: ['Ser campeón cambia lo que cobras, quién te llama y quién te busca.'],
      toca: ['ranking', 'legado', 'pesos'],
      donde: 'Pestaña Ranking; y móvil, Trofeos',
      cuando: _pro,
      pregunta: Pregunta('¿Qué es un campeón interino?', ['El que gana cuando el campeón no puede defender', 'El campeón de una liga pequeña', 'El mejor sin mirar el peso'], 0, 'Cuando el campeón vuelve, lo normal es que se enfrenten.')),
  Capitulo('pesos', 'Categorías de peso', ParteDeGuia.carrera,
      que: 'Los límites entre los que se compite.',
      como: [
        'Cada deporte tiene los suyos. Los de boxeo no son los de judo ni los de la jaula.',
        'Se compite por debajo del peso con el que se camina. Casi todos bajan algo.',
        'Al subir te enfrentas a gente más grande y más fuerte, y llegas mejor alimentado.',
        'Al bajar eres tú el grande, si llegas vivo a la báscula.',
      ],
      decides: ['Cambiar de peso cuando el corte te vacía, cuando hay un hueco arriba o cuando ya no te quedan rivales.'],
      trae: ['Cambiar de peso es empezar otra vez en el ranking. Un campeón que se va deja el cinturón.'],
      toca: ['peso', 'campeonatos'],
      donde: 'Peleador, Tu desarrollo, Cuerpo'),
  Capitulo('especiales', 'Eventos especiales', ParteDeGuia.carrera,
      que: 'Lo que se sale del calendario: torneos con premio, programas de televisión, superpeleas y reyes por una noche.',
      como: [
        'Un Gran Premio son varias rondas con dinero al final. No se puede fallar el peso en ninguna.',
        'Un programa de televisión encierra a varios aspirantes y le da un contrato al que gana.',
        'Una superpelea junta a dos nombres que normalmente no se cruzan.',
        'A las estrellas de la UFA a veces les toca entrenar un equipo en su reality y, al acabar, pelear con el otro entrenador.',
        'Las sustituciones llegan a pocos días: pagan bien porque nadie más ha dicho que sí.',
      ],
      decides: ['Entrar o seguir tu camino.', 'Aceptar una sustitución sin campamento.'],
      trae: ['Salen pocas veces y solo si tu situación da para ello.'],
      toca: ['campeonatos', 'prensa', 'transiciones'],
      donde: 'Pestaña Inicio, cuando aparecen',
      cuando: _pro),

  Capitulo('recuerdos', 'Tus recuerdos', ParteDeGuia.carrera,
      que: 'Lo que guardas de tus peleas: la tarjeta, los carteles y los mapas.',
      como: [
        'La tarjeta junta tu cara, tu récord y tu cinturón en una imagen que puedes enviar a quien quieras.',
        'Cada pelea deja su cartel, con el rival, cómo acabó, dónde fue y cuándo.',
        'El mapa marca las ciudades donde has peleado y cómo te fue en cada una.',
        'Las siluetas cuentan dónde pegas y dónde te pegan en la jaula: cabeza, cuerpo y piernas.',
      ],
      decides: ['Enviar tu tarjeta o guardarla para ti.', 'Mirar dónde te pegan para cambiar cómo te cubres.'],
      trae: ['No dan ni quitan nada: son para mirar atrás.'],
      toca: ['especiales', 'ranking'],
      donde: 'Peleador · Tu carrera'),

  // ── LEJOS DEL GIMNASIO ────────────────────────────────────────────────────
  Capitulo('relaciones', 'La gente que tienes cerca', ParteDeGuia.fuera,
      que: 'Familia, pareja, amigos y mentores. Personas con su edad, su trabajo y su carácter.',
      como: [
        'Lo cerca que estáis sube si les das tiempo y baja si no.',
        'El campamento, las marcas y los negocios se comen tardes. Las que quedan las repartes tú.',
        'Llaman cuando les pasa algo, y no suele ser en buen momento.',
        'Lo que decides te va cambiando a ti también.',
      ],
      decides: ['Qué hacer con las tardes libres del mes.', 'Estar en el hospital o en la báscula.'],
      trae: ['Quien se siente solo se aleja. Quien se siente cuidado aparece el día que te hace falta.'],
      toca: ['vida', 'companeros', 'legado'],
      donde: 'Móvil, Mi vida'),
  Capitulo('rivalidades', 'Rivalidades', ParteDeGuia.fuera,
      que: 'Lo que queda pendiente entre dos.',
      como: [
        'Se calientan con peleas duras, declaraciones y encontronazos. Sin nada nuevo, se enfrían.',
        'Con calor, la pelea vende más y es más dura.',
        'El de más calor es tu némesis.',
      ],
      decides: ['Contestar a una provocación o dejarla pasar.', 'Pedir la revancha.'],
      trae: ['Una rivalidad puede llenar un estadio. También puede hacerte pelear enfadado.'],
      toca: ['prensa', 'campeonatos'],
      donde: 'Pestaña Peleador',
      cuando: _pro),
  Capitulo('prensa', 'Prensa y popularidad', ParteDeGuia.fuera,
      que: 'Cuánta gente te conoce y qué piensa de ti. No es lo mismo que ser bueno.',
      como: [
        'Los seguidores suben con victorias, finales vistosos, polémicas y televisión.',
        'En Tubo puedes abrir tu canal: cuatro vídeos al mes. Se ven más tras ganar o en campamento, y menos si repites; dan suscriptores y algo de dinero.',
        'La afición de verdad es otra cosa: se queda cuando pierdes.',
        'En la rueda de prensa y en la entrevista decides qué imagen das.',
        'Lo que quedas por Mensajes pasa de verdad: la entrevista sale en Prensa y el sparring o el viaje te quitan días de entreno.',
        'Hay campeones a los que nadie para por la calle y famosos que nunca han ganado nada.',
        'En Marcas, Estilo, eliges peinado, barba y tatuajes, tu pantalón, cómo sales a la jaula y cómo celebras.',
        'Allí también puedes sacar tu camiseta: se vende según tus seguidores y se ve en la grada.',
      ],
      decides: ['Vender la pelea o respetar al rival.', 'Aceptar una entrevista incómoda.'],
      trae: ['Más público, mejor bolsa y mejores marcas. Y más gente esperando que falles.'],
      toca: ['patrocinios', 'premios', 'rivalidades'],
      donde: 'Móvil, Redes y Prensa',
      tuyo: (m) => '${cifraCorta(m.currentFighter.socialMediaFollowers)} seguidores.'),
  Capitulo('patrocinios', 'Patrocinios', ParteDeGuia.fuera,
      que: 'Marcas que pagan por ir contigo.',
      como: [
        'Pagan al mes o por pelea. Miran tus seguidores y tu conducta.',
        'Traen letra pequeña: exclusividad, publicaciones, actos, primas y rebajas.',
        'Las organizaciones grandes visten a todos igual: allí tu marca no sale en la jaula.',
        'Lo que firmas dura hasta el final. Hay tres huecos y puedes pagar por abrir hasta tres más.',
      ],
      decides: ['Pocas marcas buenas o muchas pequeñas.', 'Cuánto tiempo les das.'],
      trae: ['Incumplir una cláusula quita dinero y cierra la puerta de esa marca.'],
      toca: ['prensa', 'economia'],
      donde: 'Móvil, Marcas',
      cuando: _pro),
  Capitulo('economia', 'Dinero', ParteDeGuia.fuera,
      que: 'Lo que entra, lo que sale y lo que debes.',
      como: [
        'Entra por bolsas, marcas, redes y negocios. Sale en gimnasio, equipo, campamentos, impuestos y casa.',
        'De cada bolsa se va una parte antes de que la veas: representante, impuestos y esquina.',
        'Se vive a la altura de lo que se gana, y bajar de vida cuesta más que subir.',
        'Con números rojos llegan los préstamos y los plazos.',
        'En el móvil, Dinero · Invertir, puedes poner dinero en negocios o comprar parte de una promotora. Siguen siendo tuyas cuando dejes de pelear.',
        'La parte de una promotora vale más y rinde más si gana puestos en popularidad; si los pierde, vale menos y rinde menos.',
      ],
      decides: ['Invertir en tu cuerpo, en tu equipo o en tu casa.', 'Cuánto guardar para cuando no haya peleas.'],
      trae: ['Una lesión larga sin ahorros obliga a aceptar peleas que no tocaban.'],
      toca: ['contratos', 'patrocinios', 'retirada'],
      donde: 'Móvil, Dinero',
      tuyo: (m) => 'Tienes ${enDolares(m.money)}.',
      pregunta: Pregunta('Firmas una bolsa de 20.000. ¿Cuánto llega a tu cuenta?', ['20.000', 'Bastante menos', 'Más, por la taquilla'], 1, 'Antes cobran el representante, la esquina y Hacienda.')),
  Capitulo('vida', 'Las decisiones', ParteDeGuia.fuera,
      que: 'Lo que pasa entre pelea y pelea y te toca resolver a ti.',
      como: [
        'Salen según tu situación: tu edad, tu dinero, tu gente, tu récord, lo que decidiste antes.',
        'El juego no te dice lo que vas a ganar o perder. Lo que dice la frase, pasa.',
        'Muchas vuelven meses o años después.',
        'Las grandes salen una sola vez en toda la carrera.',
      ],
      decides: ['Casi nunca hay una buena evidente. Elige quién quieres ser.'],
      trae: ['Pueden cambiar tu techo, tu ritmo, tu gimnasio, tu dinero o quién te coge el teléfono.'],
      toca: ['relaciones', 'legado', 'realismo'],
      donde: 'Pestaña Inicio'),
  Capitulo('pareja', 'Pareja, separación e hijos', ParteDeGuia.fuera,
      que: 'Con qué papeles te casas, qué se reparte si se acaba y lo que se paga por los hijos.',
      como: [
        'En gananciales, si os separáis se lleva la mitad de lo ganado desde la boda. Lo de antes es tuyo.',
        'Con separación de bienes, cada uno se queda con lo suyo. Se puede firmar ya casados: lo de antes de firmar se reparte igual.',
        'Conocer a alguien, vivir juntos, la boda y los hijos llegan con el tiempo, vivas de pelear, de entrenar o de tus negocios. El primer hijo llega sin avisar; los demás, los decides tú.',
        'Pedir la separación de bienes dice algo de ti. Hay a quien le parece normal, quien firma dolida y quien no se casa así.',
        'La confianza va aparte de la tensión: se gana despacio y se pierde de golpe. Con poca, todo pesa más y una separación acaba en abogados.',
        'En Mi vida puedes hacer cosas por tu pareja: cuestan tardes y a veces dinero, y bajan la tensión o suben la confianza.',
        'En casa puede haber un perro: anima la moral y se hace mayor contigo. Sin pelea firmada puedes irte de vacaciones: vuelves entero y algo oxidado.',
        'También puedes dejarlo tú. Si estáis casados o hay hijos, se reparte y se decide igual que si lo deja ella.',
        'Si con separación de bienes dejó su trabajo por la casa, un juez puede reconocérselo.',
        'Si no hay dinero en mano, se vende la casa. Lo que falte se paga a plazos, en unos tres años.',
        'La manutención sale cada mes: un 14 % de lo que ganas por un hijo, un 21 % por dos y un 26 % por tres o más. Con custodia compartida, la mitad.',
        'Hay un mínimo y un máximo por hijo. Se revisa cada enero, y antes si tus ingresos se hunden. Se acaba cuando cumple los dieciocho.',
      ],
      decides: ['Qué se firma el día de la boda.', 'Con quién viven los hijos.'],
      trae: ['Quien no aparece por casa acaba sin ella. Y lo que decidas sobre los hijos, lo recuerdan de mayores.'],
      toca: ['relaciones', 'economia', 'vida'],
      donde: 'Pestaña Peleador, y móvil, Mi vida'),
  Capitulo('gestion', 'Llevar tu vida profesional', ParteDeGuia.fuera,
      que: 'Fechas, papeles, impuestos, viajes y un equipo que también es una empresa.',
      como: [
        'La Agenda junta todo lo que tiene fecha: peleas, contratos, pagos, plazos y exámenes médicos.',
        'El Buzón guarda lo que ha pasado y no pedía respuesta.',
        'Cada persona de tu equipo cobra algo distinto y puede pedir más.',
        'Dónde vives cambia los impuestos, el coste de la vida y tu público.',
      ],
      decides: ['Qué llevas tú y qué dejas en manos de tu representante.', 'Mudarte.'],
      trae: ['Lo que se te pasa cuesta: una multa, una licencia caducada, una marca enfadada.'],
      toca: ['economia', 'realismo', 'representante'],
      donde: 'Móvil, Agenda y Buzón'),
  Capitulo('realismo', 'Cuánto quieres llevar tú', ParteDeGuia.fuera,
      que: 'Cada sistema se puede apagar, dejar en automático, simplificar o llevar a fondo.',
      como: [
        'Hay cuatro perfiles y también puedes tocarlos uno a uno.',
        'En automático, se decide como lo harías tú y se te cuenta en el buzón.',
        'Apagar algo no borra lo que ya había.',
      ],
      decides: ['Cuánto tiempo quieres dedicar a lo que no es pelear.'],
      trae: ['Ningún perfil da ventaja. Solo cambia cuánto decides.'],
      toca: ['vida', 'gestion'],
      donde: 'Ajustes, Realismo'),

  // ── OTROS DEPORTES ────────────────────────────────────────────────────────
  Capitulo('compaginar', 'Hacer dos cosas a la vez', ParteDeGuia.deportes,
      que: 'Vivir de un deporte y dedicarle horas a otro.',
      como: [
        'Cada deporte tiene su récord, su nivel y su experiencia. Ninguno toca el de los demás.',
        'Eliges cuánto le das: una tarde, media semana o casi todo. Lo que le das a uno se lo quitas al otro.',
        'No se puede tener dos combates en las mismas semanas.',
        'Si tu contrato es exclusivo, antes hay que pedir permiso.',
      ],
      decides: ['Ser muy bueno en uno o bastante bueno en dos.', 'Con qué maestro aprendes el segundo.'],
      trae: ['Algunas cosas pasan de un deporte a otro. Otras estorban: quien viene del boxeo planta el pie que le van a patear.'],
      toca: ['transiciones', 'permisos'],
      donde: 'Móvil, Deportes',
      cuando: (m) => m.deportesTocados.isNotEmpty || m.viveDeOtroDeporte),
  Capitulo('modalidades', 'Modalidades del mismo deporte', ParteDeGuia.deportes,
      que: 'Hay deportes que son varios: jiu-jitsu con kimono o sin él, lucha libre o grecorromana, boxeo profesional o amateur.',
      como: [
        'Al empezar eliges primero el deporte y luego la modalidad por la que entras.',
        'Las demás no se cierran: puedes apuntarte a una u otra, y tener fecha en dos a la vez si caben.',
        'Cada una lleva su récord, su ranking y sus títulos.',
      ],
      decides: ['En cuál te centras.', 'Cuándo compensa hacer dos.'],
      trae: ['Lo que entrenas para una sirve en la otra, menos lo que cambia el reglamento.'],
      toca: ['compaginar', 'transiciones', 'edad'],
      donde: 'Móvil, Deportes',
      cuando: (m) => m.deportesDeTuGuia.isNotEmpty),
  Capitulo('transiciones', 'Pasar de un deporte a otro', ParteDeGuia.deportes,
      que: 'Dejar de vivir de uno y empezar a vivir de otro.',
      como: [
        'Lo que sirve sale de las reglas: un luchador llega a la jaula sabiendo decidir dónde se pelea; un boxeador, no.',
        'Se empieza por encima de cero y por debajo de lo que eras. Los primeros meses se nota.',
        'Te llaman si has ganado algo, si te ven aptitudes o si arrastras gente. Cada una de esas puertas paga distinto.',
        'Con un título grande (campeón del mundo u olímpico) no llegas como uno nuevo: se te abren las casas grandes, cobras más, los rivales son más duros y se anuncia. Dura hasta que tu récord allí hable por ti.',
        'Se puede volver. Lo que ya supiste vuelve antes que la primera vez.',
      ],
      decides: ['Irte de campeón, o cuando ya no te queda nada allí.', 'Prepararte antes de saltar.', 'Empezar por abajo o aceptar un contrato grande sin estar listo.'],
      trae: ['Tu historial no se borra. Tu sitio en el ranking, sí.'],
      toca: ['compaginar', 'permisos', 'edad'],
      donde: 'Móvil, Deportes',
      cuando: (m) => m.viveDeOtroDeporte || m.universo.oferta != null || m.universo.etapas.length > 1 || m.deportesTocados.isNotEmpty,
      pregunta: Pregunta('Un campeón de boxeo debuta en la jaula. ¿Qué le falta casi siempre?', ['Pegada', 'Parar derribos', 'Distancia'], 1, 'Quien decide si se pelea de pie es quien sabe luchar.')),
  Capitulo('permisos', 'Pedir permiso', ParteDeGuia.deportes,
      que: 'Lo que hace falta para competir fuera cuando tienes contrato.',
      como: [
        'Con un contrato exclusivo, todo lo de fuera se pide por escrito. Con uno a medias, solo lo que lleva golpes.',
        'Miran seis cosas: el riesgo, tus fechas, lo que vales para ellos, para quién competirías, lo que les das y cómo os lleváis.',
        'Pueden decir que sí, que no o que sí a cambio de algo: parte de la bolsa, una fecha límite, un seguro.',
        'Te dicen el motivo. Preguntar dos veces el mismo mes no cambia nada.',
      ],
      decides: ['Pedirlo, negociarlo en el contrato siguiente o competir sin papel.'],
      trae: ['Competir sin permiso puede acabar en multa, en meses parado o en la calle.'],
      toca: ['contratos', 'compaginar'],
      donde: 'Móvil, Deportes, al tocar una organización',
      cuando: (m) => m.isProfessional && m.currentLeague != null && exclusividadDe(m.currentLeague!) != Exclusividad.abierta,
      tuyo: (m) => !m.isProfessional || m.currentLeague == null ? null : 'Tu contrato: ${exclusividadDe(m.currentLeague!).titulo.toLowerCase()}.',
      pregunta: Pregunta('Eres campeón y quieres un torneo de grappling en marzo. Peleas en abril. ¿Qué dirán?', ['Que sí, es solo grappling', 'Casi seguro que no', 'No tienen nada que decir'], 1, 'Una lesión en marzo les deja sin estelar en abril.')),
  Capitulo('casa', 'Tu promotora y sus otras disciplinas', ParteDeGuia.deportes,
      que: 'Algunas promotoras organizan más de un deporte. Si peleas para una, lo de dentro se habla, no se pide por escrito.',
      como: [
        'Puedes pedirles que te estudien, una noche suelta, las dos cosas a la vez, un contrato aparte o cambiarte del todo.',
        'Miran tu nivel ahí, lo que has hecho en eso, cómo vienes, lo que vendes, si hay sitio en tu peso, cuánto te necesitan donde estás, los años y vuestro trato.',
        'Pueden decir que sí, ofrecerte menos dinero o una prueba, mandarte a ganar algo fuera o pedirte que esperes. Lo que te prometen, lo cumplen.',
        'Con un contrato que cubre las dos cosas puedes tener dos fechas firmadas. Se pelea primero la que llega antes; si sales tocado, la otra se cae.',
        'Si te cambias, tu contrato de la jaula queda en pausa dos años. Tus peleas te esperan; tu puesto, no.',
        'Lo que ganas en una disciplina lo ven en la otra. Con dos cinturones de la misma casa, sube tu bolsa en las dos.',
      ],
      decides: ['Probar una noche o cambiarte de golpe.', 'Dos deportes a la vez, o llegar fresco a uno.'],
      trae: ['Muchas noches en medio año se pagan: más cansancio, menos nivel en las dos y alguna lesión.'],
      toca: ['permisos', 'contratos', 'compaginar'],
      donde: 'Móvil, Promotora, «Hablar con» tu promotora',
      cuando: (m) => m.laCasa != null,
      tuyo: (m) => m.laCasa == null ? null : '${m.nombreDeLaCasa(m.laCasa!)} también organiza: ${m.lasOtrasDeTuCasa.map((o) => o.nombre).join(', ')}.',
      pregunta: Pregunta('Peleas en la jaula en tres semanas y te ofrecen una noche de grappling en diez días. ¿Qué pasa?', ['No caben', 'Caben, pero llegas justo a la segunda', 'Caben sin problema'], 1, 'Sin golpes se recupera en diez días, pero el campamento de la segunda se queda a medias.')),
  Capitulo('seleccion', 'La selección', ParteDeGuia.deportes,
      que: 'Competir con tu país en los deportes que tienen federación.',
      como: [
        'A un continental o a un mundial van dos por país y peso. Hay que estar entre los dos primeros.',
        'Cuentan los podios, el ranking y ganar a los que quieren tu sitio. La fama no cuenta.',
        'Se cobra poco. Hay becas, y a veces tardan.',
        'Decir que no a una convocatoria cuesta un año sin que te llamen.',
      ],
      decides: ['Ir con tu país o a un torneo que paga más.', 'Pasarte a profesional y dejar la plaza.'],
      trae: ['Una medalla con tu país pesa en tu legado y en los honores más que muchas victorias.'],
      toca: ['juegos', 'premios'],
      donde: 'Móvil, Deportes, Tu país',
      cuando: (m) => m.deportesTocados.any((f) => m.haySeleccion(f.deporte)) || (m.deportePrincipal != null && m.haySeleccion(m.deportePrincipal!)),
      tuyo: (m) {
        final d = m.deportePrincipal;
        return d == null || !m.haySeleccion(d) ? null : 'En tu peso vas el ${m.puestoEnTuPais(d)} de tu país.';
      }),
  Capitulo('juegos', 'Los Juegos', ParteDeGuia.deportes,
      que: 'Cada cuatro años, en verano. Uno por país y peso.',
      como: [
        'Solo están la lucha libre, la grecorromana, el judo, el taekwondo y el boxeo amateur.',
        'La plaza llega por el mundial del año anterior, por el ranking, por el continental o, a última hora, por el preolímpico.',
        'La plaza es del país: si hay alguien mejor que tú en tu peso, puede ir él.',
        'Quien firma como profesional pierde la suya.',
      ],
      decides: ['Esperar cuatro años o irte a cobrar.', 'Bajar de peso porque en el tuyo hay un campeón.'],
      trae: ['Una medalla abre contratos y honores que no se abren de otra manera. Dura un verano y se recuerda siempre.'],
      toca: ['seleccion', 'premios', 'transiciones'],
      donde: 'Móvil, Deportes, Tu país',
      cuando: (m) => m.deportePrincipal != null && disciplina(m.deportePrincipal!).olimpico,
      tuyo: (m) => 'Los próximos son en ${proximosJuegos(m.year, m.month)}.',
      pregunta: Pregunta('Eres el mejor del mundo de tu peso, y tu compañero el segundo. ¿Vais los dos?', ['Sí', 'No: uno por país', 'Solo si hay hueco'], 1, 'A un mundial podrían ir dos. A Los Juegos, uno.')),
  Capitulo('edad', 'La edad en cada deporte', ParteDeGuia.deportes,
      que: 'No todos los deportes envejecen igual.',
      como: [
        'Donde manda la velocidad se baja antes. Donde manda la técnica o la pegada, más tarde.',
        'Lo primero que se va es el movimiento. Lo último, saber pelear.',
        'La experiencia tapa parte: se sale antes, no más deprisa.',
      ],
      decides: ['Seguir igual, cambiar de estilo o cambiar de deporte.'],
      trae: ['Hay veteranos que encuentran en el suelo diez años que ya no tenían de pie.'],
      toca: ['salud', 'transiciones', 'retirada'],
      donde: 'Pestaña Peleador, Tu desarrollo',
      cuando: (m) => m.currentFighter.age >= 30,
      tuyo: (m) => 'Tienes ${m.currentFighter.age} años.'),

  // ── LO QUE QUEDA ──────────────────────────────────────────────────────────
  Capitulo('premios', 'Premios y reconocimientos', ParteDeGuia.queda,
      que: 'Lo que te dan otros: tu deporte, la prensa, tu país y la gente.',
      como: [
        'Los del deporte salen de lo que has hecho ese año, comparado con los demás.',
        'Los de la prensa los votan periodistas, y no siempre coinciden.',
        'Los de tu país llegan pocas veces: miran años de carrera, lo ganado, cómo te has portado y lo que has hecho por otros.',
        'Ningún título los garantiza. Se quedan para siempre en tu vitrina.',
      ],
      decides: ['Ir a recogerlo, qué decir en el discurso, a quién dedicárselo o rechazarlo.'],
      trae: ['Un premio no te hace pelear mejor. Cambia cómo se te recuerda.'],
      toca: ['legado', 'salon', 'prensa'],
      donde: 'Móvil, Trofeos, Vitrina, Honores',
      cuando: (m) => _pro(m),
      tuyo: (m) => m.universo.honores.isEmpty ? 'Hoy: ${m.comoTeConocen}.' : 'Tienes ${m.universo.honores.length} reconocimientos.',
      pregunta: Pregunta('Ganas un mundial. ¿Te condecora tu país?', ['Siempre', 'Puede ser, si hay más detrás', 'Solo si lo pides'], 1, 'Miran toda la carrera, no una noche.')),
  Capitulo('retirada', 'La retirada', ParteDeGuia.queda,
      que: 'El final de una carrera, que casi nunca se elige del todo.',
      como: [
        'Puedes colgar los guantes cuando quieras. También puede pasar que ya no te den licencia o que nadie llame.',
        'Después puedes entrenar, comentar, montar una promotora, llevar a otros o hacer varias cosas a la vez.',
        'A veces alguien llama para que vuelvas.',
      ],
      decides: ['Irte arriba o apurar una más.', 'Qué hacer al día siguiente.'],
      trae: ['Lo que aprendiste no sirve igual en cada oficio. Haber sido campeón abre la puerta; no enseña.'],
      toca: ['legado', 'salud', 'oficios'],
      donde: 'Peleador, Tu desarrollo, Potencial',
      cuando: (m) => m.currentFighter.age >= 32),
  Capitulo('ultima', 'La última pelea', ParteDeGuia.queda,
      que: 'Anunciar que lo dejas y elegir cómo.',
      como: [
        'Eliges rival, ciudad y quién va contigo. La pelea llega tres meses después.',
        'En esos meses vuelve gente, y no siempre a lo que esperas.',
        'Puede torcerse: hay noches que se caen y no se sabe si habrá otra.',
        'Al acabar te preguntan si de verdad era la última.',
      ],
      decides: ['Dejar las guantillas en la lona, hacer una más o decir que no te retiras.'],
      trae: ['Irse cumpliendo la palabra y volver a la semana no se recuerdan igual.'],
      toca: ['retirada', 'legado'],
      donde: 'Pestaña Peleador, Retirarte',
      cuando: (m) => m.currentFighter.age >= 32 && _pro(m)),
  Capitulo('cartas', 'Las cartas', ParteDeGuia.queda,
      que: 'Tu carrera en cromos, y los de este año.',
      como: [
        'Ganas una tuya en las noches que importan: el debut, el primer nocaut, un cinturón, una defensa, una revancha.',
        'Si le ganas a uno de los grandes, te quedas también la suya.',
        'Cada enero llega la de tu año: dice cómo te fue.',
        'Una vez al mes, David te guarda un sobre gratis en su directo. En su tienda compras la carta que ves.',
        'Tres repetidas se cambian por una más rara, y las colecciones completas tienen premio.',
      ],
      decides: ['En cuál gastarte el dinero.'],
      trae: ['No te hacen pelear mejor.'],
      toca: ['legado', 'economia'],
      donde: 'Móvil, Trofeos, Cartas',
      tuyo: (m) => m.cartas.todas.isEmpty ? null : 'Tienes ${m.cartas.todas.length} cartas distintas.'),
  Capitulo('legado', 'Legado', ParteDeGuia.queda,
      que: 'Lo que se dirá de ti. Se mide aparte del nivel, de la fama y del dinero.',
      como: [
        'Suman los títulos, las defensas, a quién ganaste, los años y lo que hiciste por los demás.',
        'También a quién enseñaste: los campeones que salgan de ti cuentan como tu escuela.',
        'Restan los fallos de peso, las sanciones y las feas maneras.',
      ],
      decides: ['Contra quién peleas cuando ya no te hace falta.', 'A quién ayudas.'],
      trae: ['Hay leyendas sin dinero y millonarios que nadie recordará.'],
      toca: ['salon', 'premios', 'retirada'],
      donde: 'Móvil, Trofeos, Vitrina, Legado',
      cuando: _pro,
      tuyo: (m) => 'Hoy: ${m.comoTeConocen}.'),
  Capitulo('salon', 'Salones de la fama', ParteDeGuia.queda,
      que: 'El muro donde se quedan los nombres.',
      como: [
        'Cada organización grande tiene el suyo, y cada deporte también.',
        'Se entra por votación. Cada votante mira una cosa distinta, y hay quien tarda años.',
        'Puedes elegir quién te presenta.',
        'Aparte está tu salón, en el menú: ahí van todas tus carreras terminadas.',
        'En «Los más grandes», desde Deportes o desde La historia, están el ranking de siempre y el salón de la fama de verdad de cada deporte, y el puesto en el que te deja tu carrera.',
      ],
      decides: ['Quién te presenta y qué cuentas esa noche.'],
      trae: ['Es para siempre, aunque empieces otra partida.'],
      toca: ['legado', 'premios'],
      donde: 'Móvil, Trofeos; y el trofeo del menú',
      cuando: _pro),

  // ── OTROS OFICIOS ─────────────────────────────────────────────────────────
  Capitulo('oficios', 'Trabajar fuera de la jaula', ParteDeGuia.oficios,
      que: 'Entrenador, promotor, mánager o comentarista. Se puede empezar así o llegar al retirarte.',
      como: [
        'Entrenando peleas a través de otros: decides su trabajo y vas en su esquina, y no siempre te hacen caso.',
        'La promotora es una empresa con su caja. Las bolsas, el recinto y tu sueldo salen de ahí.',
        'La agencia vive de un porcentaje: si a los tuyos les va bien, a ti también.',
        'En la mesa de comentaristas ganas credibilidad acertando y mojándote.',
      ],
      decides: ['Hacer una cosa o varias a la vez.', 'Traer contigo a la gente que conociste peleando.'],
      trae: ['Un joven al que ayudas hoy puede ser campeón dentro de seis años y decir tu nombre.'],
      toca: ['legado', 'economia', 'retirada'],
      donde: 'Nueva partida, o al retirarte',
      cuando: (m) => m.entrenando || m.isRetired || (m.segundaVida?.algoEnMarcha ?? false)),
];

Capitulo? capituloDe(String id) => kCapitulos.where((c) => c.id == id).firstOrNull;

// ── CADA DEPORTE ────────────────────────────────────────────────────────────

/// Lo que hay que saber de cada uno y no sale de sus reglas.
const Map<Deporte, List<String>> kDeCadaDeporte = {
  Deporte.boxeo: ['Hay cuatro organismos y cada uno tiene su cinturón. Quien junta los cuatro es el campeón indiscutido.', 'Un cinturón se defiende: nueve meses de plazo en casi todos, seis en el europeo. Si no, queda vacante.', 'El récord manda: una derrota pronto se arrastra años. Por eso los promotores eligen con cuidado a los primeros rivales.', 'Se empieza a cuatro o seis asaltos y se sube hasta doce en los títulos.', 'Quien tiene contrato con un promotor pelea cuando él encuentra fecha.'],
  Deporte.boxeoAmateur: ['Tres asaltos de tres minutos, siempre los tres. Cinco jueces dan 10 puntos al que gana cada asalto y 9 al otro (8 si le pasa por encima). Gana quien convence a más jueces.', 'Es el que va a Los Juegos. Se compite en torneos: varios combates en pocos días.', 'Aquí se ganan los pies y la distancia. El castigo es menor y el ritmo, mucho mayor.', 'Cada combate del cuadro se pelea como en la jaula, con su pantalla y su dibujo.', 'Pasar a profesional es cambiar de oficio: menos combates, más largos y con guantes más pequeños.'],
  Deporte.sinGuantes: ['La mano se rompe antes que la cara del otro: hay que elegir dónde se pega.', 'Los cortes paran combates. Quien sangra fácil lo pasa mal.', 'Paga bien pronto, y las organizaciones de MMA no suelen dejar ir a los suyos.'],
  Deporte.kickboxing: ['A tres asaltos, y a cinco cuando hay un cinturón.', 'Con tres asaltos, perder el primero obliga a ganar los otros dos.', 'No hay codos ni derribos, y el agarre se corta enseguida: se vive del intercambio.', 'Las patadas a la pierna deciden más peleas que las altas.'],
  Deporte.muayThai: ['Los dos primeros asaltos se tantean. El tercero y el cuarto deciden.', 'En los estadios de allí puntúan mucho la patada al cuerpo y el rodillazo; el puño, menos.', 'En los estadios, cinco asaltos. En las veladas de la tele, tres.', 'El clinch es media pelea: quien domina el agarre pone las rodillas.', 'Se pelea muy a menudo. Hay chavales con cien combates.'],
  Deporte.muayAmateur: ['Tres asaltos, con protecciones según la edad y el nivel.', 'Tiene federación, mundiales y selección. No está en Los Juegos.', 'Cada combate del cuadro se pelea como en la jaula, con su pantalla y su dibujo.', 'Es la escuela natural hacia los estadios profesionales.'],
  Deporte.fullContact: ['Patadas de cintura para arriba y puños. Nada a las piernas.', 'Obliga a tener buen juego de pies y mucho fondo.', 'Cada combate del cuadro se pelea como en la jaula, con su pantalla y su dibujo.', 'Quien viene de aquí sufre con las patadas bajas al pasar al kickboxing.'],
  Deporte.callejera: ['Se pelea en la calle, sobre el asfalto y con la gente alrededor: ni jaula, ni guantes.', 'Vale casi todo lo de la jaula: puños, patadas, derribos y suelo.', 'Son tres asaltos cortos. Quien no puede seguir o se rinde, pierde.', 'Se empieza en las quedadas de barrio y lo más grande es el Mundial de la Calle. K.O.T.S. es donde te ven.'],
  Deporte.lethwei: ['Se pelea con vendas y se puede usar la cabeza.', 'En las reglas de siempre no hay puntos: si los dos acaban de pie, es empate.', 'Quien cae tiene un tiempo para recuperarse y seguir, una vez por combate.', 'Es el más duro de todos. Muy pocos contratos permiten probarlo.'],
  Deporte.sanda: ['Se puntúa golpear, derribar y sacar al otro de la plataforma.', 'Tras un derribo se vuelve a empezar de pie: no hay suelo.', 'Cada combate del cuadro se pelea como en la jaula, con su pantalla y su dibujo.', 'Enseña a coger la patada del otro y tirarlo, que en la jaula vale mucho.'],
  Deporte.jiujitsu: ['Con kimono. Hay agarres por todas partes y todo es más lento y más técnico.', 'Derribo, dos puntos; pasar la guardia, tres; montada o espalda, cuatro. La sumisión acaba el combate.', 'Se sube de cinturón con años, no con torneos. Se puede ganar en un color y empezar de cero en el siguiente.', 'Se paga la inscripción. El dinero está fuera: seminarios, academia y superpeleas.'],
  Deporte.sinGi: ['Sin kimono no hay de dónde agarrar: más rápido y más parecido a la jaula.', 'En los torneos más grandes la primera parte va sin puntos: se busca la sumisión.', 'Las llaves de pierna cuentan mucho más que con kimono.', 'Hay superpeleas: un rival, una bolsa y sin medalla.', 'La UFA BJJ va por veladas: un rival, tres asaltos de cinco minutos, jueces y un cinturón que se defiende.'],
  Deporte.soloSumision: ['No hay puntos. Se gana cuando el otro se rinde.', 'Si nadie se rinde se decide según las reglas de esa noche.', 'Es donde mejor pagan a los especialistas del suelo.'],
  Deporte.combateDeSuelo: ['Jiu-jitsu con golpes de mano abierta en el suelo.', 'Quien juega a guardia abierta descubre que le pegan.', 'Si en diez minutos no se acaba, prórroga: por turnos, uno empieza con la espalda del otro cogida. Gana quien antes se suelta.', 'Es el paso más corto entre el jiu-jitsu y la jaula.'],
  Deporte.libre: ['Se puede atacar a las piernas. Dos partes de tres minutos.', 'Con diez puntos de ventaja se acaba.', 'Empatados, gana quien hizo la acción de más valor o quien puntuó el último.', 'Es de donde salen más campeones de la jaula.'],
  Deporte.greco: ['De cintura para arriba: ni tocar las piernas ni usarlas para derribar.', 'Se gana con agarres, giros y proyecciones de gran valor.', 'En la jaula da un clinch enorme. Lo que falta es defender las piernas.'],
  Deporte.universitaria: ['Un curso, una temporada y puestos en el equipo que se ganan peleando con tus compañeros.', 'Cuenta el tiempo que controlas al otro desde arriba.', 'Dura lo que duran los estudios. Después toca elegir: lucha olímpica, la jaula o un trabajo.'],
  Deporte.judo: ['Un ippon acaba el combate. Dos waza-ari valen lo mismo. El yuko es lo que menos vale: caer de lado o cinco segundos en el suelo.', 'Si nadie marca hay técnica de oro: el primero que puntúa gana, sin límite de tiempo.', 'Tres amonestaciones y estás fuera. La pasividad se castiga.', 'Mientras estés en su ranking, tu federación tiene algo que decir si quieres competir en otro deporte de combate.'],
  Deporte.sambo: ['Se proyecta con chaqueta, y en el suelo valen las llaves de brazo y de pierna.', 'No se puede estrangular: es lo que más cuesta al pasarse al jiu-jitsu.', 'Un derribo perfecto, quedándote de pie, acaba el combate.'],
  Deporte.combatSambo: ['Golpes, derribos y sumisiones, con chaqueta y casco. Es lo más parecido a la jaula.', 'Se compite en torneos de un día.', 'Quien viene de aquí tarda muy poco en adaptarse.'],
  Deporte.karate: ['Se puntúa el control: tocar sin hacer daño.', 'Si acaban empatados, gana quien marcó primero.', 'Enseña a entrar y salir. En la jaula hay que aprender a quedarse.', 'No está en Los Juegos ahora mismo.'],
  Deporte.taekwondo: ['Los sensores del peto y del casco dan los puntos.', 'Se gana al mejor de tres asaltos. Con quince puntos de ventaja, el asalto se cierra.', 'Cada falta le da un punto al otro. Con cinco en un asalto, lo pierdes.', 'Es de los que antes envejecen: la patada rápida se va pronto.', 'A la jaula se llega con piernas y sin manos.'],
};

/// Cómo se puntúa en cada uno, en una línea por acción.
List<(String, String)> comoSePuntuaEn(Deporte d) {
  final t = disciplina(d).tapiz;
  // Donde deciden los jueces no hay tabla: miran el asalto entero.
  if (t == null || const {Deporte.boxeoAmateur, Deporte.muayAmateur, Deporte.fullContact}.contains(d)) return const [];
  final l = [...t.acciones]..sort((a, b) => a.acaba == b.acaba ? b.puntos.compareTo(a.puntos) : a.acaba ? -1 : 1);
  return [for (final a in l) ('${a.que[0].toUpperCase()}${a.que.substring(1)}', d == Deporte.judo ? (a.acaba ? 'Ippon' : a.puntos >= 10 ? 'Waza-ari' : 'Yuko') : a.acaba ? 'Se acaba' : a.puntos == 1 ? '1 punto' : '${a.puntos} puntos')];
}

/// El camino, de abajo arriba.
String queAbre(Acceso a) => switch (a) {
      Acceso.abierta => 'Se paga la inscripción y se entra',
      Acceso.deportiva => 'Te llaman por lo que has ganado',
      Acceso.taquilla => 'Te llaman por la gente que llevas',
      Acceso.seleccion => 'Te lleva tu federación',
    };

// ── LO DEMÁS DE LA ENCICLOPEDIA ─────────────────────────────────────────────

const List<(String, String)> kLosAtributos = [
  ('Jab', 'La mano de delante. Mide, molesta y abre todo lo demás. Quien lo tiene bueno decide a qué distancia se pelea.'),
  ('Cruzado', 'La mano de atrás, recta. La que más nocauts da.'),
  ('Ganchos', 'Golpes por fuera y de abajo arriba. Mandan en corto y castigan el cuerpo.'),
  ('Patadas', 'Pierna, cuerpo y cabeza. Las bajas quitan movilidad; las altas acaban peleas. Falladas, cansan y abren el derribo.'),
  ('Movimiento', 'Pies y cintura. Recibir menos, salir por el lado bueno y no quedarse en la reja.'),
  ('Derribos', 'Llevar la pelea al suelo. Es lo que más decide dónde se pelea.'),
  ('Clinch', 'El agarre de pie: rodillas, codos, empujar contra la reja y derribar desde ahí.'),
  ('Control Suelo', 'Quedarse encima y que el otro no se levante. Gana asaltos.'),
  ('Juego de Guardia', 'Pelear desde abajo: frenar los golpes, dar la vuelta y amenazar.'),
  ('Estrangulaciones', 'Mataleón, guillotina, triángulo. Acaban aunque el otro no quiera rendirse.'),
  ('Llaves', 'Brazo, hombro, rodilla y tobillo. Se sueltan mejor si el otro tiene sudor y calma.'),
  ('Def. Sumision', 'Ver venir la llave antes de que esté puesta, y saber salir.'),
  ('Sprawl', 'Echar la cadera atrás y no dejarse derribar. Es lo primero que necesita quien quiere pelear de pie.'),
  ('Def. Clinch', 'Que no te claven contra la reja ni te cuelguen del cuello.'),
  ('Poder', 'Lo que hace daño de un golpe. Se entrena algo y se conserva hasta tarde.'),
  ('Cardio', 'Lo que dura todo lo demás. Sube con cualquier entrenamiento.'),
  ('Barbilla', 'Lo que aguantas. Baja con cada nocaut y casi no vuelve.'),
  ('Inteligencia de pelea', 'Leer lo que pasa y corregir. También hace que se aprenda antes. Es lo que sube cuando lo demás baja.'),
  ('Disciplina', 'Cumplir el plan, dar el peso y no faltar.'),
  ('Carisma', 'Lo que se nota al coger el micrófono. No pega más fuerte, y vende entradas.'),
  ('Moral', 'Cómo andas por dentro. Ganar la sube; la vida la baja.'),
];

const List<(String, String)> kLosContratos = [
  ('Exclusivo', 'Solo compites para ellos, en cualquier deporte. Lo de fuera, con permiso por escrito.'),
  ('Exclusivo a medias', 'Lo que no lleva golpes, a tu aire. Para lo demás, permiso.'),
  ('No exclusivo', 'Cumples tus fechas y lo demás es cosa tuya.'),
  ('De una pelea', 'Una noche, una bolsa y cada uno a su casa. Es lo normal en las superpeleas y en las sustituciones.'),
  ('Por varias peleas', 'Entre tres y ocho. Da seguridad, y a mitad vales más de lo que cobras.'),
  ('Licencia de federación', 'No es un contrato: te deja competir y te pone bajo sus normas. No paga, y algunas dan beca.'),
  ('Cláusula de campeón', 'Si acabas con el cinturón, el contrato sigue.'),
  ('Negociación exclusiva', 'Al terminar, unas semanas en las que solo puedes hablar con ellos.'),
  ('Cesión', 'Tu organización te presta para una noche a cambio de parte de la bolsa.'),
  ('Contrato de marca', 'Con quien te patrocina: lo que publicas, lo que vistes y lo que no puedes decir.'),
];

const List<(String, String)> kLosTorneos = [
  ('Velada', 'Una noche, varias peleas y cada uno con la suya. Boxeo, kickboxing, muay thai y la jaula.'),
  ('Torneo de un día', 'Un cuadro. Se pesa por la mañana y se compite hasta perder o ganar. Judo, lucha, jiu-jitsu, karate, taekwondo y sambo.'),
  ('Gran Premio', 'Varias rondas en distintos meses y un premio al final.'),
  ('Liga', 'Fechas fijas, puntos y una final con los mejores.'),
  ('Superpelea', 'Dos nombres y una bolsa, fuera del ranking.'),
  ('Serie de aspirantes', 'Una noche con un contrato grande en juego.'),
  ('Nacional, continental y mundial', 'Los escalones de la federación. Desde el nacional se entra en la lista de tu país.'),
];

const List<(String, String)> kComoSePuntuan = [
  ('Diez puntos por asalto', 'La jaula, el boxeo, el kickboxing y el muay thai. Diez para quien gana el asalto y nueve para el otro; ocho si fue una paliza o hubo caída.'),
  ('La pelea entera', 'Alguna organización no suma asaltos: mira la pelea completa, y el final pesa más.'),
  ('Puntos por acción', 'Lucha, sambo, karate, taekwondo y jiu-jitsu. Cada cosa tiene su valor y con mucha ventaja se acaba.'),
  ('Ippon', 'Judo: una acción perfecta y se acabó.'),
  ('Solo sumisión', 'Nadie suma nada. O se rinde uno, o se desempata.'),
  ('Cuentas del árbitro', 'Boxeo y kickboxing: quien cae tiene hasta diez para levantarse. En la jaula no hay cuenta.'),
];

const List<(String, String)> kLosPremios = [
  ('Bono de la noche', 'La mejor pelea y las mejores actuaciones de una velada. Se cobra al momento.'),
  ('Peleador del mes y del año', 'Compara lo que ha hecho cada uno en ese tiempo, en todas las organizaciones.'),
  ('Mejor pelea, mejor final y promesa', 'Los premios de fin de año.'),
  ('Premios de la prensa', 'Los votan medios distintos, y a veces ganan distintos.'),
  ('Deportista del año de tu país', 'Compites con gente de todos los deportes. Hace falta un año enorme.'),
  ('Condecoraciones', 'Las da el Estado, pocas veces y mirando la carrera entera y la conducta.'),
  ('Homenajes', 'Un pabellón, una calle, un torneo con tu nombre. Llegan cuando ya casi no los esperas.'),
  ('Salón de la fama', 'Por votación, y para siempre.'),
];

const List<(String, String)> kLosConsejos = [
  ('Los dos primeros años', 'Gana experiencia y no dinero. El gimnasio que puedes pagar sin ahogarte es mejor que el que no.'),
  ('Tapa el agujero más grande', 'Un rival bueno no mira tu virtud: mira lo que no sabes hacer.'),
  ('No aceptes todo', 'Una pelea mal elegida cuesta más que tres meses parado.'),
  ('Descansa antes de que duela', 'Con más de la mitad de fatiga estás pagando por no aprender.'),
  ('Lee el contrato entero', 'Lo que no puedes hacer importa tanto como lo que cobras.'),
  ('Guarda tres meses de gastos', 'Las lesiones no avisan y los alquileres tampoco.'),
  ('Aprende otro deporte por lo que te falta', 'Si te tumban, lucha. Si te pegan, boxeo. Si te ahogas en el suelo, jiu-jitsu.'),
  ('Prepara el salto antes de darlo', 'Dedica un año a lo que te falta y luego cambia. Al revés sale caro.'),
  ('Cuida a la gente cuando no la necesitas', 'Es cuando cuenta.'),
  ('Vete tú', 'Las mejores retiradas son las que se eligen con una pelea de más en el cuerpo, no con tres.'),
];

const List<(String, String)> kElGlosario = [
  ('Abandono', 'Rendirse, de palabra o dando con la mano.'), ('Asalto', 'Cada uno de los tramos de una pelea.'), ('Bolsa', 'Lo que cobras por pelear.'), ('Cadenas de golpes', 'Tres o más golpes seguidos con un sentido.'),
  ('Campamento', 'Las semanas de preparación antes de una pelea.'), ('Cartel', 'La lista de peleas de una noche. La de arriba es la estelar.'), ('Cierre de distancia', 'Entrar sin que te cojan.'), ('Clinch', 'Agarrados de pie.'),
  ('Comisión atlética', 'Quien da las licencias, pone a los jueces y suspende por motivos médicos.'), ('Contra', 'Pegar justo cuando el otro ha tirado.'), ('Corte de peso', 'Perder agua para dar el peso, y recuperarla después.'),
  ('Decisión unánime, dividida y mayoritaria', 'Los tres jueces igual; dos a uno; o dos y un empate.'), ('Doble pierna', 'El derribo más común: agarrar las dos piernas y empujar.'), ('Esquina', 'Quien te atiende entre asaltos.'),
  ('Finta', 'Un amago para que el otro reaccione.'), ('Gi y no-gi', 'Con kimono y sin él.'), ('Técnica de oro', 'En judo, la prórroga en la que gana el primero que puntúa.'), ('Ground and pound', 'Pegar desde arriba en el suelo.'),
  ('Guardia', 'De pie, qué pie llevas delante. En el suelo, tener al otro entre las piernas.'), ('Guillotina', 'Estrangulación por delante, con el brazo bajo el cuello.'), ('Interino', 'Campeón mientras el de verdad no puede defender.'),
  ('Ippon', 'La técnica perfecta del judo. Acaba el combate.'), ('Jaula', 'El octógono. Sirve para empujar al otro y para levantarse.'), ('Kimura', 'Llave al hombro.'), ('Libra por libra', 'Quién es el mejor si todos pesaran lo mismo.'),
  ('Mataleón', 'Estrangulación desde la espalda. La que más peleas acaba.'), ('Montada', 'Sentado encima. La mejor posición para pegar.'), ('Nocaut técnico', 'El árbitro para la pelea porque el otro ya no se defiende.'),
  ('Palanca', 'Cualquier llave que fuerza una articulación.'), ('Pasar la guardia', 'Superar las piernas del que está abajo.'), ('Peso pactado', 'Un límite que no es de ninguna categoría, acordado entre los dos.'), ('Preliminares', 'Las primeras peleas de la noche.'),
  ('Preolímpico', 'La última puerta para ir a Los Juegos.'), ('Prospecto', 'Un joven del que se espera mucho.'), ('Puntos de la televisión', 'Un porcentaje de cada emisión vendida. Solo para las estrellas.'), ('Repesca', 'Una segunda vida en un torneo para quien pierde contra un finalista.'),
  ('Reja', 'La pared de la jaula. Contra ella se defiende peor.'), ('Shido', 'Amonestación en judo. Con tres, fuera.'), ('Southpaw', 'Zurdo, con el pie derecho delante.'), ('Sprawl', 'Echar la cadera atrás para que no te derriben.'),
  ('Sumisión', 'Ganar porque el otro se rinde.'), ('Suspensión médica', 'El tiempo mínimo sin pelear después de un golpe fuerte.'), ('Título vacante', 'Cinturón sin dueño.'), ('Triángulo', 'Estrangulación con las piernas.'),
  ('Unificar', 'Juntar en una sola pelea los cinturones de varios organismos.'), ('Waza-ari', 'Media técnica en judo. Dos valen un ippon.'), ('Yuko', 'Lo que casi llega a waza-ari. Solo cuenta si hay empate en lo demás.'),
];

// ── EN TU PARTIDA ───────────────────────────────────────────────────────────

extension GuiaDeLaPartida on Manager {
  /// Los deportes que hoy tienen que ver contigo.
  List<Deporte> get deportesDeTuGuia => {?deportePrincipal, for (final f in deportesTocados) f.deporte}.toList();

  /// Lo que hoy te hace falta: los capítulos y tus deportes ("d.judo").
  Set<String> get tuGuia => {
        for (final d in deportesDeTuGuia) 'd.${d.name}',
        for (final c in kCapitulos) if (c.cuando?.call(this) ?? true) c.id,
      };

  /// Abre lo que toca. La primera vez, sin avisar; después, un mensaje por mes.
  List<String> abrirTuGuia() {
    final bool primera = universo.abiertos.isEmpty;
    final nuevos = [for (final id in tuGuia) if (!universo.abiertos.contains(id)) id];
    universo.abiertos.addAll(nuevos);
    return primera ? const [] : nuevos;
  }

  /// Al pasar el mes, y al cambiar de deporte.
  void mesDeLaGuia() {
    if (estasFuera) return;
    final l = abrirTuGuia();
    if (l.isEmpty) return;
    final String que = tituloDeGuia(l.first);
    alBuzon('Guía', l.length == 1 ? 'Capítulo nuevo: $que.' : 'Capítulo nuevo: $que. Y ${l.length - 1} más.', tipo: 'aviso');
  }

  /// Se acaban de abrir y no se han leído, sin contar lo del primer día.
  Set<String> get guiaPorLeer => {for (final id in universo.abiertos) if (!universo.leidos.contains(id) && (id.startsWith('d.') || capituloDe(id)?.cuando != null)) id};
}

String tituloDeGuia(String id) => id.startsWith('d.') ? disciplina(Deporte.values.byName(id.substring(2))).nombre : capituloDe(id)?.titulo ?? id;
