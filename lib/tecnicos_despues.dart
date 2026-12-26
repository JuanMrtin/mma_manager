// Lo que hay antes y después de una marcha: el día a día con quien te entrena
// (de ahí sale que luego duela) y lo que vuelve a pasar entre vosotros cuando
// ya no trabajáis juntos. Cada cosa, una vez por persona, y solo si encaja con
// cómo acabasteis. (lib/tecnicos_de_la_partida.dart decide cuándo.)
import 'dart:math';

import 'archivo.dart';
import 'fighter.dart';
import 'manager.dart';
import 'memoria.dart';
import 'oferta_al_tecnico.dart';
import 'tecnico.dart';
import 'tecnicos_de_la_partida.dart';
import 'vivir_del_deporte.dart';
import 'voz_de_deporte.dart';
import 'deportes_de_la_partida.dart';

/// Meses entre dos cosas con la misma persona que se fue, y entre dos escenas
/// del día a día.
const int kMesesEntreEcos = 7;
const int kMesesEntreEscenas = 5;

typedef Eco = (String clave, void Function() pasa);

extension LoQueQueda on Manager {
  int get _mes => year * 12 + min<int>(month, 12) - 1;

  void _animo(int x) => currentFighter.morale = (currentFighter.morale + x).clamp(0, 100);

  // ── EL DÍA A DÍA ──────────────────────────────────────────────────────────

  /// Una escena con quien te entrena, si toca.
  void quizaUnaEscena(Random r) {
    final Tecnico? t = entrenadorPrincipal;
    if (t == null || pendingEvent != null || acabaDePasarAlgo || _mes - tecnicos.ultimaEscena < kMesesEntreEscenas) return;
    if (r.nextInt(100) >= 16) return;
    final List<(String, RandomEvent)> l = [
      for (final x in escenasDelDia(t))
        if (!tecnicos.escenas.contains(x.$1)) x,
    ];
    if (l.isEmpty) return;
    final (String clave, RandomEvent e) = l[r.nextInt(l.length)];
    tecnicos
      ..escenas.add(clave)
      ..ultimaEscena = _mes;
    pendingEvent = e;
  }

  /// Las que encajan hoy con [t].
  List<(String, RandomEvent)> escenasDelDia(Tecnico t) {
    final String n = t.nombre;
    final int meses = estadoDe(n).meses, lealtad = estadoDe(n).lealtad;
    RandomEvent ev(String titulo, String texto, String a, String b, (int, String) siA, (int, String) siB,
            {void Function(Manager)? conA, void Function(Manager)? conB}) =>
        RandomEvent(titulo, texto, a, b, (m) {
          m.cambiarLealtad(n, siA.$1);
          conA?.call(m);
          return siA.$2;
        }, (m) {
          m.cambiarLealtad(n, siB.$1);
          conB?.call(m);
          return siB.$2;
        });
    final bool conPelea = scheduledFight != null;
    final FightRecord? ultima = currentFighter.history.firstOrNull;
    final bool perdiste = ultima != null && ultima.result == 'L' && _mes - (ultima.ano * 12 + ultima.mes - 1) <= 3;
    final int racha = currentFighter.history.takeWhile((h) => h.result == 'W').length;
    void cansa(Manager m, double x) => m.fatigue = (m.fatigue + x).clamp(0.0, 100.0);
    return [
      (
        'cumple',
        ev('El cumpleaños de $n', 'Nadie en el gimnasio lo sabe. Tú lo has visto en un papel.', 'Montarle una cena',
            'Felicitar y a entrenar', (7, 'No sabe dónde meterse. Se queda hasta el final, recogiendo sillas.'),
            (2, '«¿Cómo lo sabes?» Y no dice nada más en todo el día.'), conA: (m) => m.apuntar('Equipo', -200))
      ),
      (
        'coche',
        ev('Duerme en el coche', 'Lo descubres por casualidad: la noche de antes, $n ha dormido en el coche para no pagar hotel.',
            'Pagarle el hotel', 'Hacer como que no lo has visto', (8, 'Te dice que no hacía falta. Se le quiebra un poco la voz.'),
            (-3, 'Al día siguiente le duele la espalda. No te dice por qué.'), conA: (m) => m.apuntar('Equipo', -300))
      ),
      (
        'manoplas',
        ev('Las manoplas viejas', '$n te regala las manoplas con las que empezó. Están rotas por tres sitios.', 'Colgarlas en la pared',
            'Usarlas hoy mismo', (5, 'Las mira cada vez que pasa. Cree que no te das cuenta.'), (6, 'Se acaban de romper a los diez minutos. Os reís los dos.'))
      ),
      (
        'tarde',
        ev('Llega tarde tres días', '$n nunca llega tarde. Hoy ha sido el tercer día.', 'Preguntarle si está bien', 'Decirle que no puede ser',
            (4, 'Te dice que sí. Luego te dice que no. Entrenáis más despacio ese día.'), (-6, 'Asiente. Al día siguiente llega una hora antes, y no te saluda.'))
      ),
      (
        'prohibe',
        ev('No quiere que entrenes hoy', '$n te ve la cara y te manda a casa. Tú te encuentras bien.', 'Hacerle caso', 'Entrenar igual',
            (5, 'Duermes once horas. Tenía razón.'), (-4, 'Entrenas igual. No te corrige nada en toda la sesión.'),
            conA: (m) => m.fatigue = max(0.0, m.fatigue - 12), conB: (m) => cansa(m, 6))
      ),
      (
        'video',
        ev('Tres horas de vídeo', '$n quiere que veas todas tus derrotas seguidas. Todas.', 'Verlas a su lado', 'Decirle que otro día',
            (5, 'En la última, para la imagen y no dice nada. Tú lo ves también.'), (-3, 'Apaga la pantalla. «Otro día», repite.'),
            conA: (m) => m.currentFighter.dudas = max(0, m.currentFighter.dudas - 5))
      ),
      (
        'mama',
        ev('Llaman a $n en pleno entrenamiento', 'Es su madre. Es la cuarta vez hoy.', 'Parar hasta que vuelva', 'Seguir sin esperar',
            (5, 'Vuelve a los veinte minutos. «Quería saber si había comido», dice.'), (-3, 'Cuando vuelve, ya has acabado.'))
      ),
      if (!viveDeOtroDeporte || conGuantes(deportePrincipal!))
      (
        'reto',
        ev('El reto de $n', 'Dice que si le tocas la cara tres veces en un asalto, limpia el gimnasio un mes.', 'Aceptar el reto',
            'Decirle que no quieres hacerle daño', (4, 'Le tocas dos. A la tercera te barre. Limpias tú.'), (3, 'Se ríe tanto que tiene que sentarse.'),
            conA: (m) => cansa(m, 4))
      ),
      (
        'discute',
        ev('No está de acuerdo', '$n para el entrenamiento: «Eso que haces te va a costar una pelea.»', 'Cambiarlo', 'Decirle que a ti te funciona',
            (5, 'Tardas dos semanas en quitarte la costumbre. Merece la pena.'), (-5, '«Como quieras.» Es lo peor que te puede decir.'))
      ),
      (
        'foto',
        ev('La foto', 'Os piden una foto a los dos en la calle. Era para ti, pero $n se ha puesto a tu lado.', 'Pasarle el brazo por el hombro',
            'Decir que tenéis prisa', (4, 'La lleva de fondo de pantalla. Lo descubres meses después.'), (-4, 'Camina todo el rato dos pasos por delante.'))
      ),
      if (meses >= 10)
        (
          'libreta',
          ev('La libreta', '$n se ha dejado la libreta abierta. Hay una página con tu nombre.', 'Cerrarla sin leer', 'Leerla',
              (3, 'Cuando vuelve, mira la libreta y luego a ti. «Gracias», dice.'),
              (-2, '«Si algún día se lo cree, no hay quien le gane.» La cierras deprisa.'), conB: (m) => m._animo(8))
        ),
      if (lealtad >= 55 && meses >= 14)
        (
          'familia',
          ev('Te invita a su casa', '$n quiere que cenes con los suyos el domingo. No invita a nadie.', 'Ir', 'Decir que tienes que descansar',
              (9, 'Hay una foto tuya en la nevera, sujeta con un imán.'), (-4, '«Claro, claro. Descansa.»'), conA: (m) => m._animo(4))
        ),
      if (t.lleva == LoQueLleva.deudas)
        (
          'prestamo',
          ev('$n necesita un favor', 'Tiene que pagar algo el lunes y no llega. Le cuesta decirte la cantidad: \$2K.', 'Dárselo',
              'Decirle que ahora no puedes', (12, 'Lo apunta en un papel, con la fecha. Quiere devolvértelo.'), (-5, '«Olvida que te lo he dicho.»'),
              conA: (m) => m.apuntar('Equipo', -2000))
        ),
      if (t.lleva == LoQueLleva.hijos)
        (
          'hijos',
          ev('El fin de semana de $n', 'Le tocan sus hijos y tú querías entrenar el sábado.', 'Que los traiga al gimnasio', 'Pedirle que cambie el fin de semana',
              (8, 'Acaban los dos con tus guantes puestos, haciendo de campeones. $n los graba.'), (-8, 'Lo cambia. Pasa el sábado mirando el móvil.'))
        ),
      if (t.pasado == Pasado.muchasDerrotas)
        (
          'suVideo',
          ev('Una pelea vieja de $n', 'Alguien ha puesto en el gimnasio un vídeo de cuando peleaba. Pierde en cuarenta segundos.', 'Quitarlo',
              'Verlo hasta el final', (4, 'Entra cuando la pantalla ya está negra. Lo sabe igual.'),
              (5, 'Se sienta a tu lado. «Ahí aprendí todo lo que te enseño», dice.'))
        ),
      if (t.pasado == Pasado.campeon)
        (
          'cinturon',
          ev('El cinturón de $n', 'Lo saca de una bolsa de supermercado. Te deja tenerlo un minuto.', 'Ponértelo', 'Devolvérselo sin ponértelo',
              (-2, '«Pesa, ¿eh?» Se ríe, pero lo guarda deprisa.'), (6, '«Eso es. El tuyo te lo pones tú.»'), conB: (m) => m._animo(4))
        ),
      if (conPelea)
      (
        'alba',
        ev('Las cinco de la mañana', '$n está en tu puerta, con dos cafés y el cronómetro.', 'Salir a correr', 'Volver a la cama',
            (5, 'Corréis sin hablar. Al volver ya es de día.'), (-4, 'Oyes arrancar el coche. Se ha llevado los dos cafés.'),
            conA: (m) { cansa(m, 3); m._animo(3); })
      ),
      if (perdiste)
      (
        'silencio',
        ev('La noche después', 'Has perdido. $n viene con la cena y no habla de la pelea.', 'Hablar tú de la pelea', 'Cenar en silencio',
            (4, 'Hablas una hora. Escucha sin interrumpir.'), (5, 'Al irse te da una palmada en el hombro. Basta con eso.'),
            conA: (m) => m.currentFighter.dudas = max(0, m.currentFighter.dudas - 4),
            conB: (m) => m._animo(4))
      ),
      if (racha >= 3)
      (
        'humos',
        ev('Te baja los humos', '«Te miras demasiado en los espejos», dice $n delante de todos.', 'Reírte', 'Contestarle',
            (4, 'Se ríe todo el gimnasio. Tú también, que es lo que quería.'), (-5, 'Se hace un silencio raro. Seguís entrenando.'))
      ),
      (
        'musica',
        ev('La música', '$n ha cambiado la lista del gimnasio. Suena algo de hace cuarenta años.', 'Dejarla', 'Quitarla',
            (3, 'A la tercera canción te descubres moviendo los pies.'), (-2, '«No sabes lo que te pierdes», dice.'))
      ),
      (
        'mote',
        ev('El mote', '$n te ha puesto un mote. Ya lo usa todo el gimnasio.', 'Aceptarlo', 'Decir que no te gusta',
            (4, 'Acaba escrito en tu taquilla.'), (-2, 'No lo vuelve a decir. El resto del gimnasio, sí.'))
      ),
      (
        'prensa',
        ev('Preguntan por ti', 'Un periodista le pregunta a $n por tu punto débil. Te lo cuenta al momento.', 'Decirle que se invente algo', 'Decirle que no conteste',
            (4, '«La paciencia», responde. Es mentira, y sale en todas partes.'), (2, 'Cuelga sin despedirse. Le ha encantado.'))
      ),
      if (conPelea)
      (
        'galletas',
        ev('La caja de galletas', '$n ha encontrado una caja de galletas en tu bolsa.', 'Confesar', 'Decir que no es tuya',
            (3, 'Se come una delante de ti. Luego tira el resto.'), (-3, '«Ya», dice. Al día siguiente hay una báscula en la puerta.'))
      ),
      (
        'codo',
        ev('El ojo morado', 'Se te escapa un codo y le das a $n en la cara. Se sienta en el suelo.', 'Ir a por hielo', 'Decir que fue sin querer',
            (5, '«Bien dado», dice con la bolsa de hielo puesta.'), (1, '«Ya lo sé. Repítelo, pero en el saco.»'))
      ),
      if (meses >= 24)
      (
        'primerDia',
        ev('La hoja del primer día', '$n ha encontrado lo que apuntó de ti el primer día: «No aguanta dos minutos.»', 'Enmarcarla', 'Romperla',
            (6, 'La cuelga al lado de la puerta, para quien llegue nuevo.'), (2, '«Mejor», dice. «Ya no es verdad.»'))
      ),
      (
        'joven',
        ev('Alguien en la puerta', 'Tiene quince años, quiere entrenar y no puede pagar. $n te mira.', 'Pagarle el primer mes', 'Decir que no es cosa tuya',
            (6, 'Desde entonces, es quien abre el gimnasio cada mañana.'), (-4, '$n lo paga de su bolsillo. Te enteras después.'),
            conA: (m) => m.apuntar('Equipo', -80))
      ),
      if (meses >= 6)
      (
        'vuelo',
        ev('Perdéis el vuelo', '$n se ha equivocado de día con los billetes. Nueve horas en un aeropuerto.', 'Tomártelo con humor', 'Enfadarte',
            (6, 'Acabáis haciendo sombra en la puerta de embarque. Os aplauden.'), (-5, 'No habla en las nueve horas. Tú tampoco.'))
      ),
      if (t.habla == FormaDeHablar.seca)
      (
        'bien',
        ev('Un cumplido', '$n dice «bien». En todo este tiempo no lo había dicho nunca.', 'Decírselo', 'Hacer como si nada',
            (3, '«No te acostumbres.»'), (4, 'Por dentro, das una vuelta de honor con los brazos en alto.'),
            conB: (m) => m._animo(4))
      ),
      if (t.habla == FormaDeHablar.ironica)
      (
        'chiste',
        ev('El chiste', '$n lleva una semana contando el mismo chiste. Hoy te toca a ti.', 'Reírte', 'Decirle el final antes',
            (4, 'Sabe que finges. Se va a contárselo a otra persona.'), (3, 'Tarda un segundo. Luego se ríe más que con el chiste.'))
      ),
      if (!conPelea)
      (
        'mar',
        ev('Hoy no se entrena', '$n echa el cierre a mediodía. «Nos vamos al mar.»', 'Ir con todos', 'Quedarte a entrenar',
            (6, 'Nadie habla de peleas hasta la vuelta.'), (-3, 'Entrenas a solas, con la mitad de las luces.'),
            conA: (m) => m.fatigue = max(0.0, m.fatigue - 8),
            conB: (m) => cansa(m, 3))
      ),
      if (t.pasado == Pasado.olimpismo)
      (
        'juegos',
        ev('La acreditación', 'De la cartera de $n cae una acreditación de unos Juegos, doblada en cuatro.', 'Preguntarle por aquello', 'Devolvérsela sin decir nada',
            (5, '«Cuarto puesto», dice. Y te cuenta los últimos diez segundos, uno a uno.'), (4, 'Te da las gracias con la cabeza. La vuelve a doblar igual.'))
      ),
      if (t.pasado == Pasado.instituto)
      (
        'profe',
        ev('Veinte antiguos alumnos', 'Entran en el gimnasio y llaman «profe» a $n.', 'Entrenar con ellos', 'Dejarles a solas',
            (6, 'Ninguno aguanta un asalto. Se ríen todos.'), (4, 'Se quedan hasta la noche. Se oyen las risas desde la calle.'))
      ),
      if (t.lleva == LoQueLleva.padres)
      (
        'visita',
        ev('Vienen sus padres', 'Han viajado ocho horas para ver dónde trabaja $n.', 'Enseñarles tú el gimnasio', 'Saludar y seguir',
            (9, 'Su madre te pregunta si $n come bien. Le dices que sí.'), (0, 'Se sientan en un banco y aplauden cuando acabas.'))
      ),
      if (money >= 60000)
      (
        'averia',
        ev('El coche de $n', 'Se le ha muerto el coche. Viene al gimnasio en autobús, hora y media.', 'Comprarle uno usado por \$6K', 'Pasar a buscarle',
            (9, 'Le pone tu nombre al coche. No es un halago: se cala.'), (7, 'Cuarenta minutos de ida y cuarenta de vuelta. Habláis más que en un año.'),
            conA: (m) => m.apuntar('Equipo', -6000),
            conB: (m) => cansa(m, 3))
      ),
      if (perdiste && ultima.method.contains('KO'))
      (
        'flojo',
        ev('Pega más flojo', 'Desde el nocaut, $n te pega con las manoplas como si fueras de cristal.', 'Pedirle que pegue de verdad', 'Dejarle a su ritmo',
            (4, 'Te da una. Te mira. Los dos seguís de pie.'), (5, 'Tarda tres semanas. Nadie comenta nada.'),
            conA: (m) => m.currentFighter.dudas = max(0, m.currentFighter.dudas - 3))
      ),
      if (conPelea && !esDiaDeTorneo)
      (
        'imita',
        ev('Se hace pasar por tu rival', '$n ha copiado hasta la forma de andar de tu próximo rival.', 'Seguirle el juego', 'Pedirle que pare',
            (5, 'Te insulta con su acento. Le sale fatal, y ayuda.'), (-1, '«Pues así va a entrar», dice. Y se quita la gorra.'),
            conA: (m) => m._animo(3))
      ),
    ];
  }

  // ── CUANDO YA NO ESTÁ ─────────────────────────────────────────────────────

  /// Cada mes: algo vuelve a pasar con alguien que se fue. Uno como mucho.
  void mesDeLosEcos(Random r) {
    if (pendingEvent != null || acabaDePasarAlgo || _mes - tecnicos.ultimoEco < 4) return;
    for (final SitioNuevo s in [...tecnicos.fuera]..shuffle(r)) {
      if (_mes - max(s.ultimoEco, s.desde) < (s.ultimoEco == 0 ? 2 : kMesesEntreEcos) || r.nextInt(100) >= 9) continue;
      final List<Eco> l = ecosDe(s);
      if (l.isEmpty) continue;
      final (String clave, void Function() pasa) = l[r.nextInt(l.length)];
      s
        ..ecos.add(clave)
        ..ultimoEco = _mes;
      tecnicos.ultimoEco = _mes;
      pasa();
      return;
    }
  }

  /// Lo que puede pasar hoy con [s].
  List<Eco> ecosDe(SitioNuevo s) {
    final String n = s.nombre;
    final int id = idPorNombre(n);
    final int hace = _mes - s.desde;
    final bool bien = s.fin == Final.seVaBien;
    final bool conAlguien = s.peleador > 0;
    final FightRecord? ultima = currentFighter.history.where((h) => h.ano > 0).firstOrNull;
    final bool reciente = ultima != null && _mes - (ultima.ano * 12 + ultima.mes - 1) <= 2;
    final bool gano = ultima?.result == 'W';

    void suceso(String titulo, String texto, String a, String b, String Function(Manager) siA, String Function(Manager) siB) =>
        pendingEvent = RandomEvent(titulo, texto, a, b, siA, siB);

    return [
      for (final Eco e in <Eco>[
        if (reciente && gano && bien) ('ganas', () => mensajeDe(n, 'He visto la pelea de pie, en mi salón. He despertado a los vecinos.')),
        if (reciente && !gano && bien) ('pierdes', () => mensajeDe(n, 'No leas nada esta noche. Mañana te llamo.')),
        if (reciente && !gano && !bien && s.fin != Final.leEchas)
          ('pulla', () => noticia('$n: «Lo de $tuNombreDeSiempre se veía venir»')),
        if (reciente && ultima.result == 'L' && ultima.method.contains('KO'))
          (
            'caes',
            () => mensajeDe(n, bien
                ? 'Dime solo que estás bien. No hace falta que contestes nada más.'
                : 'Sé que no nos hablamos. Pero dime que estás bien.')
          ),
        if (!bien && hace >= 10)
          (
            'perdon',
            () => suceso(
                '$n te espera fuera',
                'Lleva media hora en la acera de enfrente del gimnasio.\n${s.fin == Final.leEchas ? '«Me echaste sin mirarme. Vengo a que me mires.»' : '«No supe irme. Vengo a pedirte perdón.»'}',
                'Bajar a hablar',
                'No bajar',
                (m) {
                  m.recordar(TipoDeHecho.respeto, quien: [m.tuId, id], importancia: 3);
                  m._animo(6);
                  return 'Habláis de pie, veinte minutos. Os dais la mano. No volvéis a ser lo que erais, pero pesa menos.';
                },
                (m) {
                  m.recordar(TipoDeHecho.desplante, quien: [m.tuId, id], importancia: 2);
                  return 'Cuando sales, ya no está. Ha dejado un café en el escalón. Está frío.';
                })
          ),
        if (s.destino == Destino.suLocal)
          (
            'inauguracion',
            () => suceso(
                '${s.sitio} abre sus puertas',
                '$n te ha mandado una invitación escrita a mano.\nHay una foto tuya en la entrada.',
                'Ir a la inauguración',
                'Mandar flores',
                (m) {
                  m.recordar(TipoDeHecho.respeto, quien: [m.tuId, id], importancia: 3);
                  m._animo(6);
                  m.noticia('$tuNombreDeSiempre, en la inauguración de ${s.sitio}');
                  return 'Hay más gente fuera que dentro. $n te presenta a todo el mundo como si fueras de la familia.';
                },
                (m) => 'Las pone al lado de la caja. Te manda una foto.')
          ),
        if (s.destino == Destino.suLocal && hace >= 14)
          (
            'rescate',
            () => suceso(
                'El gimnasio de $n se hunde',
                'Tres meses sin pagar el alquiler. No te lo pide: te lo cuenta otra persona.\nCon \$8K aguantaría el invierno.',
                'Pagar el alquiler',
                'No meterte',
                (m) {
                  m.apuntar('Equipo', -8000);
                  m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, id], importancia: 4);
                  return '$n no te da las gracias. Te manda la llave del gimnasio en un sobre.';
                },
                (m) {
                  m.noticia('Cierra ${s.sitio}, el gimnasio de $n');
                  return 'Dos meses después pasas por delante. Es una tienda de móviles.';
                })
          ),
        if (hace >= 8)
          (
            'entrevista',
            () {
              noticia(bien
                  ? '$n: «Lo mejor que he hecho en mi vida lo hice con $tuNombreDeSiempre»'
                  : '$n: «De $tuNombreDeSiempre prefiero no hablar»');
              _animo(bien ? 4 : -4);
            }
          ),
        if (hace >= 30)
          (
            'libro',
            () {
              noticia('$n publica sus memorias, con un capítulo dedicado a $tuNombreDeSiempre');
              mensajeDe(n, bien ? 'El capítulo siete es el tuyo. Me costó más que los otros juntos.' : 'Sales en el libro. He intentado contarlo como fue.');
            }
          ),
        if (scheduledFight != null && weeksUntilFight() > 10 && exTecnicoDe(scheduledFight!.opponent) == null && s.principal)
          (
            'consejo',
            () {
              final String rival = scheduledFight!.opponent.name;
              suceso(
                  'Una llamada de $n',
                  '«Me ha tocado ver a $rival mucho tiempo. ¿Quieres que te cuente una cosa?»\n${bien ? 'Suena como cuando estaba en tu esquina.' : 'No sabes si te quiere ayudar o te quiere enredar.'}',
                  'Escucharle',
                  'Darle las gracias y colgar',
                  (m) {
                    // Quien acabó mal, a veces, se cobra lo suyo.
                    final bool util = bien || m.azarDeHistorias.nextInt(100) < 55;
                    m.currentFighter.dudas = (m.currentFighter.dudas + (util ? -7 : 6)).clamp(0, 100);
                    return util
                        ? 'Te habla de un pie que se mueve antes de cada golpe. Lo buscas en el vídeo. Ahí está.'
                        : 'Lo pruebas una semana y no encaja nada. O se equivoca, o no quería ayudarte.';
                  },
                  (m) => 'Hay un silencio. «Haces bien», dice. Y cuelga.');
            }
          ),
        if (conAlguien && hace >= 6)
          ('aviso', () => mensajeDe(n, bien
              ? 'Algún día nos va a tocar en esquinas distintas. Ese día no me saludes hasta el final.'
              : 'Dile a quien te entrena ahora que me sé tu libreta de memoria.')),
        if (hace >= 4 && hace <= 14 && conAlguien && s.principal)
          ('despedido', () {
            final String con = nombreDeId(s.peleador);
            s.peleador = 0;
            noticia('$con y $n rompen tras unos meses juntos');
            if (bien) mensajeDe(n, 'No ha salido bien. No digas «te lo dije». Dilo mañana.');
          }),
        if (hace >= 9)
          ('cruce', () => momento(bien
              ? 'Te cruzas con $n en un aeropuerto. Tomáis un café de pie y casi pierdes el avión.'
              : 'Te cruzas con $n en un aeropuerto. Los dos miráis los paneles de salidas.')),
        if (hace >= 20 && s.destino == Destino.dejarlo)
          (
            'homenaje',
            () => suceso(
                'El homenaje a $n',
                'El barrio le pone su nombre a la sala donde empezó.\nHan preguntado si puedes decir unas palabras.',
                'Hablar tú',
                'Ir y sentarte atrás',
                (m) {
                  m.recordar(TipoDeHecho.respeto, quien: [m.tuId, id], importancia: 3);
                  m._animo(7);
                  return 'Se te olvida lo que llevabas escrito. Dices otra cosa, y es mejor.';
                },
                (m) => 'Te ve desde el escenario. Señala tu fila. Todo el mundo se gira.')
          ),
        if (s.destino == Destino.viajar) ('postal', () => mensajeDe(n, 'Te prometí una postal. Aquí aprenden a caer antes que a pegar. Te gustaría.')),
        if (s.destino == Destino.television)
          ('antena', () => momento('$n comenta una pelea en directo y dice tu nombre tres veces. Dos eran para bien.')),
        if (s.destino == Destino.seleccion)
          (
            'seleccion',
            () => suceso(
                '$n te pide un favor',
                'Quiere que pases una tarde con la selección.\n«No tienes que hacer nada. Solo que te vean entrenar.»',
                'Ir',
                'Ahora no puedes',
                (m) {
                  m.fatigue = (m.fatigue + 4).clamp(0.0, 100.0);
                  m._animo(5);
                  m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, id], importancia: 2);
                  return 'Veinte críos en silencio mirando cómo te vendas las manos.';
                },
                (m) => '«Otra vez será.» Y suena a que no habrá otra.')
          ),
        if (s.motivo == Motivo.pupilo && hace >= 12)
          ('debut', () => mensajeDe(n, 'Hoy ha debutado. Antes de salir me ha preguntado qué harías tú. Le he dicho la verdad: bajar la izquierda.')),
        if (s.motivo == Motivo.amor && hace >= 12) ('boda', () => mensajeDe(n, 'Nos casamos en mayo. Tienes sitio en la mesa de la familia. No es negociable.')),
        if (s.motivo == Motivo.salud && hace >= 5) ('alta', () => mensajeDe(n, 'Me han dado el alta. He salido andando y he pensado en ti. Será la costumbre.')),
      ])
        if (!s.ecos.contains(e.$1)) e,
    ];
  }
}
