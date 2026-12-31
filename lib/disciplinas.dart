// Los otros deportes de combate: qué es cada uno, con qué reglas, en qué
// categorías y quién lo organiza. Es un registro: un deporte nuevo entra aquí,
// con sus reglas y sus organizaciones, y el resto del juego lo coge solo.
//
//   · Los de pie (boxeo, sin guantes, kickboxing, muay thai) se pelean con el
//     motor de la jaula puesto en sus reglas (lib/fight_engine.dart).
//   · Los de tapiz y tatami, con el suyo (lib/tatami.dart), que lee de aquí
//     cuánto vale cada cosa.
//   · Nada cuenta en el récord de MMA. Cada deporte lleva el suyo.
//
// Las organizaciones siguen a las de verdad en lo que son y en cómo funcionan,
// con el nombre retocado (como las promotoras de MMA). Un organismo reconoce
// campeones, una promotora monta noches y te firma, una federación selecciona.
// Sin interfaz
// (test/tatami_test.dart y test/deportes_partida_test.dart). La partida, en lib/deportes_de_la_partida.dart.
import 'dart:math';

import 'fighter.dart';
import 'peso.dart' show limiteKg;
export 'continentes.dart';

enum Deporte {
  boxeo, sinGuantes, kickboxing, muayThai, sanda, jiujitsu, sinGi, libre, greco, judo, sambo, combatSambo, karate, taekwondo,
  // Los de diciembre de 2026, al final: el puesto se usa para la suerte de cada uno.
  boxeoAmateur, muayAmateur, fullContact, lethwei, universitaria, soloSumision, combateDeSuelo,
  // La pelea en la calle, con las reglas de la jaula y sin ella.
  callejera;

  static Deporte? de(Object? nombre) => values.where((d) => d.name == nombre).firstOrNull;
}

/// El nombre corto, para la barra de arriba.
String rotuloDeDeporte(Deporte d) => switch (d) {
      Deporte.sinGuantes => 'SIN GUANTES',
      Deporte.jiujitsu => 'JIU-JITSU',
      Deporte.libre => 'LUCHA LIBRE',
      Deporte.greco => 'GRECO',
      Deporte.boxeoAmateur => 'BOXEO',
      Deporte.muayAmateur => 'MUAY THAI',
      Deporte.universitaria => 'LUCHA',
      Deporte.soloSumision => 'SUMISIÓN',
      Deporte.combateDeSuelo => 'COMBAT JJ',
      Deporte.combatSambo => 'COMBAT S.',
      Deporte.callejera => 'CALLE',
      _ => disciplina(d).nombre.toUpperCase(),
    };

/// Un deporte se pelea en un ring, una noche y contra uno; o en un tapiz, en un
/// torneo de un día.
enum Formato { velada, torneo }

/// Lo que puede pasar en el tapiz y lo que vale.
class Accion {
  /// Cómo se cuenta: "un barrido", "una patada a la cabeza".
  final String que;
  final int puntos;

  /// Cuánto se ve, frente a las demás.
  final int veces;

  /// Se acaba el combate.
  final bool acaba;

  /// Solo desde el suelo, o solo de pie; null, da igual.
  final bool? enElSuelo;

  /// Deja el combate en el suelo, con quien la hace encima.
  final bool alSuelo;

  const Accion(this.que, this.puntos, this.veces, {this.acaba = false, this.enElSuelo, this.alSuelo = false});
}

/// Cómo se deshace un empate.
enum Desempate { oro, ultimoEnMarcar, primeroEnMarcar, arbitro, prorroga }

class ReglasDeTapiz {
  final List<Accion> acciones;

  /// Los periodos y lo que dura cada uno, en segundos.
  final int periodos, segundos;

  /// Con esta diferencia se acaba. 0, no la hay.
  final int superioridad;

  /// Cada periodo cuenta por separado y gana quien se lleva más.
  final bool porPeriodos;

  /// Esa diferencia en un asalto acaba el combate entero, no solo el asalto.
  final bool acabaElCombate;

  /// Dos de estas puntuaciones cierran el combate (los dos waza-ari del judo).
  final int dosDe;
  final Desempate desempate;

  /// A cuántas amonestaciones estás fuera. 0, no descalifican.
  final int faltas;

  /// Lo que se lleva el otro por la primera, la segunda... La última vale para
  /// las que vengan después. Vacío, no dan puntos.
  final List<int> porFalta;

  /// A cuántas en un mismo asalto se pierde ese asalto. 0, no se pierde.
  final int faltasPorAsalto;

  /// Sin puntos a la vista: se hacen todos los asaltos y, si nadie se rinde,
  /// deciden los jueces.
  final bool jueces;

  /// Cinco jueces dan diez puntos al que gana cada asalto y nueve (u ocho, si
  /// fue una paliza) al otro. Se hacen todos los asaltos.
  final bool cincoJueces;

  /// Si se pelea también en el suelo.
  bool get haySuelo => acciones.any((c) => c.alSuelo || c.enElSuelo == true);

  const ReglasDeTapiz({
    required this.acciones,
    this.periodos = 1,
    required this.segundos,
    this.superioridad = 0,
    this.porPeriodos = false,
    this.dosDe = 0,
    required this.desempate,
    this.faltas = 0,
    this.porFalta = const [],
    this.faltasPorAsalto = 0,
    this.acabaElCombate = false,
    this.jueces = false,
    this.cincoJueces = false,
  });
}

/// Cómo se pone el motor de la jaula para un deporte de pie.
class ReglasDeRing {
  final int asaltos, minutos;

  /// Lo que pega un golpe con esos guantes, frente a los de MMA.
  final double guantes;
  final bool patadas;

  /// Vale derribar y seguir en el suelo: se pelea como en la jaula.
  final bool suelo;
  const ReglasDeRing({required this.asaltos, required this.minutos, required this.guantes, required this.patadas, this.suelo = false});
}

/// Los torneos de golpeo: el cuadro y el récord son los de siempre, pero cada
/// combate se pelea como en la jaula (motor, pantalla y dibujo), con sus reglas.
/// Los de agarre y los de puntos se siguen en su tapiz, contados.
const Map<Deporte, ReglasDeRing> kRingDeTorneo = {
  Deporte.boxeoAmateur: ReglasDeRing(asaltos: 3, minutos: 3, guantes: 0.4, patadas: false),
  Deporte.muayAmateur: ReglasDeRing(asaltos: 3, minutos: 3, guantes: 0.45, patadas: true),
  Deporte.fullContact: ReglasDeRing(asaltos: 3, minutos: 2, guantes: 0.45, patadas: true),
  Deporte.sanda: ReglasDeRing(asaltos: 3, minutos: 2, guantes: 0.45, patadas: true),
};

class Disciplina {
  final Deporte deporte;
  final String nombre;
  final Formato formato;

  /// Cómo se gana, en una o dos frases.
  final String reglas;

  /// Lo que llevas puesto.
  final String equipo;

  /// Los límites de peso en kilos; el último, 0 si no tiene límite.
  final List<double> kilos;
  final ReglasDeRing? ring;
  final ReglasDeTapiz? tapiz;

  /// Lo que cuenta de un peleador de MMA, y cuánto (suman 1).
  final Map<String, double> cuenta;

  /// Cuánto de eso vale el primer día, sin haberlo entrenado.
  final double traslado;

  /// Lo que se aprende practicándolo que luego sirve en la jaula.
  final List<String> ensena;

  /// De dónde salen los buenos.
  final List<String> paises;

  /// La edad a la que se empieza a bajar.
  final int declive;

  /// Va a los Juegos cada cuatro años.
  final bool olimpico;

  const Disciplina({
    required this.deporte,
    required this.nombre,
    required this.formato,
    required this.reglas,
    required this.equipo,
    required this.kilos,
    this.ring,
    this.tapiz,
    required this.cuenta,
    required this.traslado,
    required this.ensena,
    required this.paises,
    this.declive = 32,
    this.olimpico = false,
  });

  /// La categoría de quien pelea en [peso] en MMA: la primera en la que cabe.
  int categoriaPara(String peso) {
    final double kg = limiteKg(peso);
    for (int i = 0; i < kilos.length - 1; i++) {
      if (kg <= kilos[i] + 2.2) return i;
    }
    return kilos.length - 1;
  }

  String nombreDeCategoria(int i) {
    final int k = i.clamp(0, kilos.length - 1);
    String n(double x) => x == x.roundToDouble() ? '${x.round()}' : x.toStringAsFixed(1).replaceAll('.', ',');
    return k == kilos.length - 1 && kilos[k] == 0 ? '+${n(kilos[k - 1])} kg' : '${n(kilos[k])} kg';
  }

  /// La base con la que llega alguien de MMA, antes de saber nada del deporte.
  double baseDe(Fighter f) {
    double t = 0;
    for (final e in cuenta.entries) {
      // Entender lo tuyo no pide entender lo de los demás.
      t += (e.key == 'fightIq' ? max(f.fightIq.toDouble(), _loSuyo(f)) : _atributo(f, e.key)) * e.value;
    }
    return t;
  }
}

extension on Disciplina {
  double _loSuyo(Fighter f) {
    double t = 0, p = 0;
    for (final e in cuenta.entries) {
      if (!f.subSkills.containsKey(e.key)) continue;
      t += f.subSkills[e.key]! * e.value;
      p += e.value;
    }
    return p == 0 ? 0 : t / p - 3;
  }
}

double _atributo(Fighter f, String k) => switch (k) {
      'striking' => f.striking,
      'grappling' => f.grappling,
      'submissions' => f.submissions,
      'takedownDefense' => f.takedownDefense,
      'power' => f.power,
      'cardio' => f.cardio,
      'chin' => f.chin,
      'fightIq' => f.fightIq,
      _ => f.subSkills[k] ?? f.striking,
    }
        .toDouble();

const List<double> _kgBoxeo = [55.3, 59, 63.5, 66.7, 72.6, 79.4, 90.7, 0];
// Cada uno, los suyos (en libras: 125, 135, 145, 155, 165, 185 y 205).
const List<double> _kgSinGuantes = [56.7, 61.2, 65.8, 70.3, 74.8, 83.9, 93, 0];
// De los dieciocho del muay thai, que van como los del boxeo.
const List<double> _kgMuayThai = [57.2, 61.2, 66.7, 69.9, 72.6, 79.4, 86.2, 0];
const List<double> _kgLethwei = [57, 60, 63.5, 67, 71, 75, 81, 0];

const Map<Deporte, Disciplina> kDisciplinas = {
  Deporte.boxeo: Disciplina(
    deporte: Deporte.boxeo, nombre: 'Boxeo', formato: Formato.velada, kilos: _kgBoxeo,
    reglas: 'Solo puños, de la cintura para arriba. Quien cae tiene hasta diez. Se empieza a cuatro asaltos y se llega a doce en los grandes títulos.',
    equipo: 'Guantes de ocho o diez onzas y zapatillas.',
    ring: ReglasDeRing(asaltos: 12, minutos: 3, guantes: 0.5, patadas: false),
    cuenta: {kJab: 0.20, kCruzado: 0.18, kGancho: 0.18, kMovimiento: 0.18, 'cardio': 0.10, 'chin': 0.06, 'fightIq': 0.10},
    traslado: 0.80, ensena: [kJab, kCruzado, kGancho, kMovimiento], declive: 34,
    paises: ['EE.UU.', 'México', 'Reino Unido', 'Japón', 'Cuba', 'Ucrania', 'Filipinas', 'Puerto Rico'],
  ),
  Deporte.sinGuantes: Disciplina(
    deporte: Deporte.sinGuantes, nombre: 'Boxeo sin guantes', formato: Formato.velada, kilos: _kgSinGuantes,
    reglas: 'Boxeo con las manos vendadas y nada más. Asaltos de dos minutos. Los cortes deciden más que los jueces.',
    equipo: 'Vendas hasta el nudillo.',
    ring: ReglasDeRing(asaltos: 5, minutos: 2, guantes: 1.25, patadas: false),
    cuenta: {kCruzado: 0.22, kGancho: 0.22, kJab: 0.10, kMovimiento: 0.10, 'chin': 0.18, 'power': 0.12, 'fightIq': 0.06},
    traslado: 0.90, ensena: [kCruzado, kGancho], declive: 36,
    paises: ['EE.UU.', 'Reino Unido', 'Polonia', 'México', 'Brasil', 'Cuba'],
  ),
  Deporte.kickboxing: Disciplina(
    deporte: Deporte.kickboxing, nombre: 'Kickboxing', formato: Formato.velada, kilos: [55, 60, 65, 70, 77, 85, 95, 0],
    reglas: 'Puños, patadas y una rodilla por agarre. Sin codos, sin derribos. Tres asaltos, o cinco si hay un cinturón: no hay tiempo de estudiar.',
    equipo: 'Guantes de ocho o diez onzas, descalzo.',
    ring: ReglasDeRing(asaltos: 3, minutos: 3, guantes: 0.6, patadas: true),
    cuenta: {kPatadas: 0.26, kCruzado: 0.16, kGancho: 0.14, kJab: 0.10, kMovimiento: 0.12, 'cardio': 0.08, 'chin': 0.06, 'fightIq': 0.08},
    traslado: 0.87, ensena: [kPatadas, kCruzado, kMovimiento], declive: 34,
    paises: ['Países Bajos', 'Marruecos', 'Japón', 'Tailandia', 'Rumanía', 'Turquía', 'Surinam', 'China'],
  ),
  Deporte.muayThai: Disciplina(
    deporte: Deporte.muayThai, nombre: 'Muay thai', formato: Formato.velada, kilos: _kgMuayThai,
    reglas: 'Puños, codos, rodillas y patadas, y el agarre vale. Puntúa más lo que desequilibra. El tercer asalto y el cuarto pesan más que los demás.',
    equipo: 'Guantes, vendas y el mongkol de tu gimnasio antes de empezar.',
    ring: ReglasDeRing(asaltos: 5, minutos: 3, guantes: 0.6, patadas: true),
    cuenta: {kPatadas: 0.28, kClinch: 0.18, kDefClinch: 0.10, kGancho: 0.10, kCruzado: 0.10, 'cardio': 0.10, 'chin': 0.08, 'fightIq': 0.06},
    traslado: 0.84, ensena: [kPatadas, kClinch, kDefClinch], declive: 32,
    paises: ['Tailandia', 'Tailandia', 'Tailandia', 'Reino Unido', 'Francia', 'Marruecos', 'España', 'Brasil'],
  ),
  Deporte.sanda: Disciplina(
    deporte: Deporte.sanda, nombre: 'Sanda', formato: Formato.torneo, kilos: [60, 65, 70, 75, 80, 85, 90, 0],
    reglas: 'Puños, patadas y proyecciones. En el suelo no se pelea. Sacar al otro de la plataforma vale dos. Al mejor de tres asaltos; con doce de ventaja en uno se acaba.',
    equipo: 'Guantes, casco y peto en los torneos.',
    tapiz: ReglasDeTapiz(
      periodos: 3, segundos: 120, porPeriodos: true, superioridad: 12, acabaElCombate: true, desempate: Desempate.arbitro, faltas: 6, porFalta: [1],
      acciones: [
        Accion('una patada al cuerpo', 2, 26), Accion('una patada baja', 1, 20), Accion('un puño limpio', 1, 24),
        Accion('una proyección agarrando la pierna', 2, 18), Accion('una patada a la cabeza', 2, 7),
        Accion('un empujón que saca al otro de la plataforma', 2, 5), Accion('una patada lateral que lo tumba', 2, 3, acaba: true),
      ],
    ),
    cuenta: {kPatadas: 0.26, kDerribo: 0.18, kSprawl: 0.14, kCruzado: 0.12, kClinch: 0.12, 'cardio': 0.10, 'fightIq': 0.08},
    traslado: 0.84, ensena: [kPatadas, kDerribo, kSprawl], declive: 30,
    paises: ['China', 'China', 'China', 'Vietnam', 'Irán', 'Rusia', 'Turquía'],
  ),
  Deporte.jiujitsu: Disciplina(
    deporte: Deporte.jiujitsu, nombre: 'Jiu-jitsu con kimono', formato: Formato.torneo, kilos: [64, 70, 76, 82.3, 88.3, 94.3, 100.5, 0],
    reglas: 'Sin golpes. Pasar la guardia vale tres; la montada y la espalda, cuatro. Una sumisión lo acaba todo.',
    equipo: 'Kimono y el cinturón que te hayas ganado.',
    tapiz: ReglasDeTapiz(
      segundos: 600, desempate: Desempate.arbitro, faltas: 4, porFalta: [0, 0, 2],
      acciones: [
        Accion('un derribo', 2, 16, enElSuelo: false, alSuelo: true), Accion('un tirón a guardia y un raspado', 2, 14, enElSuelo: false, alSuelo: true),
        Accion('un pase de guardia', 3, 20, enElSuelo: true), Accion('un raspado', 2, 20, enElSuelo: true, alSuelo: true),
        Accion('la montada', 4, 9, enElSuelo: true), Accion('la espalda con los ganchos', 4, 10, enElSuelo: true),
        Accion('la rodilla en el vientre', 2, 10, enElSuelo: true), Accion('una estrangulación con la solapa', 0, 6, acaba: true, enElSuelo: true),
        Accion('una llave de brazo', 0, 5, acaba: true, enElSuelo: true),
      ],
    ),
    cuenta: {kGuardWork: 0.22, kControlSuelo: 0.18, kEstrang: 0.16, kLlaves: 0.14, kDefSub: 0.14, kDerribo: 0.06, 'fightIq': 0.10},
    traslado: 0.76, ensena: [kGuardWork, kEstrang, kDefSub], declive: 34,
    paises: ['Brasil', 'Brasil', 'Brasil', 'EE.UU.', 'Polonia', 'Noruega', 'Emiratos'],
  ),
  Deporte.sinGi: Disciplina(
    deporte: Deporte.sinGi, nombre: 'Grappling', formato: Formato.torneo, kilos: [66, 77, 88, 99, 0],
    reglas: 'Sin kimono y sin golpes. La primera mitad no hay puntos: solo vale rendir al otro. Después puntúan el control y la espalda.',
    equipo: 'Licra y pantalón corto.',
    tapiz: ReglasDeTapiz(
      segundos: 600, desempate: Desempate.arbitro,
      acciones: [
        Accion('un derribo', 2, 20, enElSuelo: false, alSuelo: true), Accion('un derribo pasando la guardia', 4, 5, enElSuelo: false, alSuelo: true),
        Accion('un pase de guardia', 3, 18, enElSuelo: true), Accion('un raspado', 2, 18, enElSuelo: true, alSuelo: true),
        Accion('la espalda con los ganchos', 3, 14, enElSuelo: true), Accion('la montada', 2, 8, enElSuelo: true),
        Accion('una estrangulación por la espalda', 0, 7, acaba: true, enElSuelo: true), Accion('una llave de talón', 0, 7, acaba: true, enElSuelo: true),
        Accion('una guillotina', 0, 3, acaba: true),
      ],
    ),
    cuenta: {kControlSuelo: 0.20, kGuardWork: 0.14, kEstrang: 0.18, kLlaves: 0.16, kDefSub: 0.14, kDerribo: 0.10, 'fightIq': 0.08},
    traslado: 0.90, ensena: [kControlSuelo, kLlaves, kEstrang], declive: 35,
    paises: ['Brasil', 'EE.UU.', 'EE.UU.', 'Brasil', 'Australia', 'Reino Unido', 'Polonia', 'Canadá'],
  ),
  Deporte.libre: Disciplina(
    deporte: Deporte.libre, nombre: 'Lucha libre olímpica', formato: Formato.torneo, kilos: [57, 61, 65, 70, 74, 86, 97, 125],
    reglas: 'Gana quien pone la espalda del otro en el tapiz. Si no, a los puntos: con diez de ventaja se acaba. Las piernas valen.',
    equipo: 'Malla y botas.',
    tapiz: ReglasDeTapiz(
      periodos: 2, segundos: 180, superioridad: 10, desempate: Desempate.ultimoEnMarcar, porFalta: [0, 1],
      acciones: [
        Accion('un derribo a una pierna', 2, 26, enElSuelo: false, alSuelo: true), Accion('un derribo a dos piernas', 2, 18, enElSuelo: false, alSuelo: true),
        Accion('un paso atrás que lo saca del círculo', 1, 18), Accion('un volteo', 2, 22, enElSuelo: true),
        Accion('una cadena de volteos', 4, 7, enElSuelo: true), Accion('una proyección de cuatro', 4, 5, enElSuelo: false, alSuelo: true),
        Accion('la espalda pegada al tapiz', 0, 4, acaba: true, enElSuelo: true),
      ],
    ),
    cuenta: {kDerribo: 0.34, kSprawl: 0.24, kControlSuelo: 0.16, 'cardio': 0.12, 'power': 0.06, 'fightIq': 0.08},
    traslado: 0.74, ensena: [kDerribo, kSprawl, kControlSuelo], declive: 30, olimpico: true,
    paises: ['EE.UU.', 'Irán', 'Rusia', 'Japón', 'Georgia', 'Azerbaiyán', 'India', 'Uzbekistán'],
  ),
  Deporte.greco: Disciplina(
    deporte: Deporte.greco, nombre: 'Lucha grecorromana', formato: Formato.torneo, kilos: [60, 63, 67, 72, 77, 87, 97, 130],
    reglas: 'Lucha de cintura para arriba: las piernas no se tocan. Con ocho de ventaja se acaba. Quien no ataca, al suelo.',
    equipo: 'Malla y botas.',
    tapiz: ReglasDeTapiz(
      periodos: 2, segundos: 180, superioridad: 8, desempate: Desempate.ultimoEnMarcar,
      acciones: [
        Accion('un derribo con agarre al cuerpo', 2, 22, enElSuelo: false, alSuelo: true), Accion('un empujón que lo saca del círculo', 1, 24),
        Accion('un punto por pasividad del otro', 1, 16), Accion('un volteo desde el suelo', 2, 24, enElSuelo: true),
        Accion('un suplex', 4, 8, enElSuelo: false, alSuelo: true), Accion('un suplex de los de cinco', 5, 2, enElSuelo: false, alSuelo: true),
        Accion('la espalda pegada al tapiz', 0, 4, acaba: true, enElSuelo: true),
      ],
    ),
    cuenta: {kClinch: 0.32, kDefClinch: 0.24, kDerribo: 0.10, kControlSuelo: 0.12, 'power': 0.12, 'cardio': 0.10},
    traslado: 0.66, ensena: [kClinch, kDefClinch], declive: 31, olimpico: true,
    paises: ['Irán', 'Armenia', 'Turquía', 'Kirguistán', 'Cuba', 'Hungría', 'Japón', 'Azerbaiyán'],
  ),
  Deporte.judo: Disciplina(
    deporte: Deporte.judo, nombre: 'Judo', formato: Formato.torneo, kilos: [60, 66, 73, 81, 90, 100, 0],
    reglas: 'Un ippon lo acaba: la espalda contra el suelo, veinte segundos de inmovilización o una rendición. Dos waza-ari valen lo mismo. El yuko suma, pero cien yukos no hacen un waza-ari.',
    equipo: 'Judogi blanco o azul.',
    tapiz: ReglasDeTapiz(
      segundos: 240, dosDe: 10, desempate: Desempate.oro, faltas: 3,
      acciones: [
        Accion('un uchi-mata', 10, 18, enElSuelo: false, alSuelo: true), Accion('un seoi-nage', 10, 18, enElSuelo: false, alSuelo: true),
        Accion('un osoto-gari', 10, 12, enElSuelo: false, alSuelo: true), Accion('un barrido que lo sienta', 1, 20, enElSuelo: false, alSuelo: true),
        Accion('un seoi-nage perfecto', 0, 7, acaba: true, enElSuelo: false), Accion('un uchi-mata de libro', 0, 7, acaba: true, enElSuelo: false),
        Accion('una inmovilización de veinte segundos', 0, 12, acaba: true, enElSuelo: true), Accion('una inmovilización de diez segundos', 10, 10, enElSuelo: true),
        Accion('una inmovilización de cinco segundos', 1, 12, enElSuelo: true), Accion('una llave de brazo', 0, 6, acaba: true, enElSuelo: true),
      ],
    ),
    cuenta: {kClinch: 0.28, kDefClinch: 0.20, kDerribo: 0.16, kControlSuelo: 0.12, 'cardio': 0.10, 'fightIq': 0.14},
    traslado: 0.64, ensena: [kClinch, kDefClinch, kDerribo], declive: 30, olimpico: true,
    paises: ['Japón', 'Francia', 'Georgia', 'Corea del Sur', 'Uzbekistán', 'Azerbaiyán', 'Brasil', 'España'],
  ),
  Deporte.sambo: Disciplina(
    deporte: Deporte.sambo, nombre: 'Sambo', formato: Formato.torneo, kilos: [58, 64, 71, 79, 88, 98, 0],
    reglas: 'Proyecciones, inmovilizaciones y llaves de pierna. Estrangular está prohibido. Con ocho de ventaja se acaba.',
    equipo: 'Chaqueta con hombreras, pantalón corto y botas.',
    tapiz: ReglasDeTapiz(
      segundos: 300, superioridad: 8, desempate: Desempate.ultimoEnMarcar, faltas: 4, porFalta: [0, 1, 1],
      acciones: [
        Accion('una proyección que lo deja de lado', 2, 24, enElSuelo: false, alSuelo: true), Accion('una proyección sobre la espalda', 4, 10, enElSuelo: false, alSuelo: true),
        Accion('un desequilibrio', 1, 24, enElSuelo: false, alSuelo: true), Accion('una inmovilización de veinte segundos', 4, 14, enElSuelo: true),
        Accion('una inmovilización corta', 2, 16, enElSuelo: true), Accion('una llave de pierna', 0, 8, acaba: true, enElSuelo: true),
        Accion('una proyección perfecta, sin caer con él', 0, 4, acaba: true, enElSuelo: false),
      ],
    ),
    cuenta: {kDerribo: 0.22, kClinch: 0.18, kSprawl: 0.14, kControlSuelo: 0.16, kLlaves: 0.16, 'cardio': 0.08, 'fightIq': 0.06},
    traslado: 0.78, ensena: [kDerribo, kLlaves, kControlSuelo], declive: 31,
    paises: ['Rusia', 'Rusia', 'Georgia', 'Bielorrusia', 'Kazajistán', 'Uzbekistán', 'Bulgaria', 'Mongolia'],
  ),
  Deporte.combatSambo: Disciplina(
    deporte: Deporte.combatSambo, nombre: 'Combat sambo', formato: Formato.torneo, kilos: [58, 64, 71, 79, 88, 98, 0],
    reglas: 'Sambo con golpes: puños, codos, rodillas y patadas, y además se puede estrangular. Con ocho de ventaja se acaba.',
    equipo: 'Chaqueta, casco, guantes abiertos y espinilleras.',
    tapiz: ReglasDeTapiz(
      segundos: 300, superioridad: 8, desempate: Desempate.ultimoEnMarcar, faltas: 4, porFalta: [0, 1, 1],
      acciones: [
        Accion('una proyección sobre la espalda', 4, 9, enElSuelo: false, alSuelo: true), Accion('un derribo', 2, 24, enElSuelo: false, alSuelo: true),
        Accion('un golpe que lo tumba', 4, 9, enElSuelo: false), Accion('una combinación limpia', 1, 24, enElSuelo: false),
        Accion('una inmovilización', 2, 16, enElSuelo: true), Accion('golpes desde arriba', 2, 14, enElSuelo: true),
        Accion('un golpe del que no se levanta', 0, 5, acaba: true, enElSuelo: false), Accion('una llave de pierna', 0, 5, acaba: true, enElSuelo: true),
        Accion('una estrangulación', 0, 6, acaba: true, enElSuelo: true),
      ],
    ),
    cuenta: {kDerribo: 0.20, kSprawl: 0.14, kControlSuelo: 0.14, 'striking': 0.22, 'submissions': 0.12, 'power': 0.08, 'chin': 0.05, 'fightIq': 0.05},
    traslado: 0.93, ensena: [kDerribo, kCruzado, kControlSuelo], declive: 32,
    paises: ['Rusia', 'Rusia', 'Kazajistán', 'Kirguistán', 'Georgia', 'Bulgaria', 'Uzbekistán', 'Francia'],
  ),
  Deporte.karate: Disciplina(
    deporte: Deporte.karate, nombre: 'Karate', formato: Formato.torneo, kilos: [60, 67, 75, 84, 0],
    reglas: 'Entrar, marcar y salir. Puño, uno; patada al cuerpo, dos; a la cabeza o derribo con remate, tres. Con ocho de ventaja se acaba. Pegar de verdad está penado.',
    equipo: 'Karategi, guantillas y espinilleras.',
    tapiz: ReglasDeTapiz(
      segundos: 180, superioridad: 8, desempate: Desempate.primeroEnMarcar, faltas: 5,
      acciones: [
        Accion('un puño que nadie ve salir', 1, 52), Accion('un puño a la contra', 1, 26), Accion('una patada al cuerpo', 2, 12),
        Accion('una patada a la cabeza', 3, 6), Accion('un barrido con remate', 3, 4),
      ],
    ),
    cuenta: {kMovimiento: 0.32, kPatadas: 0.22, kCruzado: 0.14, kJab: 0.12, 'fightIq': 0.14, 'cardio': 0.06},
    traslado: 0.72, ensena: [kMovimiento, kPatadas], declive: 31,
    paises: ['Japón', 'Turquía', 'Irán', 'Francia', 'Italia', 'Egipto', 'España', 'Azerbaiyán'],
  ),
  Deporte.taekwondo: Disciplina(
    deporte: Deporte.taekwondo, nombre: 'Taekwondo', formato: Formato.torneo, kilos: [58, 68, 80, 0],
    reglas: 'Patadas al peto y al casco, y los sensores mandan. Al mejor de tres asaltos. Con quince de ventaja, asalto cerrado.',
    equipo: 'Peto y casco electrónicos.',
    tapiz: ReglasDeTapiz(
      periodos: 3, segundos: 120, porPeriodos: true, superioridad: 15, desempate: Desempate.arbitro, porFalta: [1], faltasPorAsalto: 5,
      acciones: [
        Accion('una patada al peto', 2, 48), Accion('una patada a la cabeza', 3, 20), Accion('un puño al peto', 1, 14),
        Accion('una patada en giro al peto', 4, 12), Accion('una patada en giro a la cabeza', 6, 6),
      ],
    ),
    cuenta: {kPatadas: 0.48, kMovimiento: 0.26, 'cardio': 0.10, 'fightIq': 0.16},
    traslado: 0.64, ensena: [kPatadas, kMovimiento], declive: 28, olimpico: true,
    paises: ['Corea del Sur', 'Irán', 'España', 'Reino Unido', 'Uzbekistán', 'Turquía', 'Túnez', 'Italia'],
  ),
  Deporte.boxeoAmateur: Disciplina(
    deporte: Deporte.boxeoAmateur, nombre: 'Boxeo amateur', formato: Formato.torneo, kilos: [55, 60, 65, 70, 80, 90, 0],
    reglas: 'Tres asaltos de tres minutos. Cinco jueces dan 10 puntos al que gana cada asalto y 9 al otro. Gana quien convence a más jueces. No se cobra por pelear.',
    equipo: 'Guantes de diez onzas y camiseta. Los hombres, sin casco.',
    tapiz: ReglasDeTapiz(
      periodos: 3, segundos: 180, porPeriodos: true, cincoJueces: true, desempate: Desempate.arbitro, faltas: 3,
      acciones: [
        Accion('un jab que marca el ritmo', 1, 34), Accion('un directo limpio', 1, 28), Accion('una combinación de tres', 2, 18),
        Accion('un gancho al cuerpo', 1, 14), Accion('un golpe que obliga a contar', 3, 4), Accion('un golpe del que no se levanta', 0, 1, acaba: true),
      ],
    ),
    cuenta: {kJab: 0.24, kCruzado: 0.18, kGancho: 0.12, kMovimiento: 0.22, 'cardio': 0.12, 'fightIq': 0.12},
    traslado: 0.80, ensena: [kJab, kCruzado, kMovimiento], declive: 30, olimpico: true,
    paises: ['Uzbekistán', 'Cuba', 'Kazajistán', 'EE.UU.', 'Francia', 'Reino Unido', 'Irlanda', 'España'],
  ),
  Deporte.muayAmateur: Disciplina(
    deporte: Deporte.muayAmateur, nombre: 'Muay thai amateur', formato: Formato.torneo, kilos: [54, 60, 67, 75, 86, 0],
    reglas: 'Tres asaltos con protecciones. Todas las armas del muay thai, varios combates en una semana y la bandera en la espalda.',
    equipo: 'Casco, peto, coderas y espinilleras del color de tu esquina.',
    tapiz: ReglasDeTapiz(
      periodos: 3, segundos: 180, porPeriodos: true, desempate: Desempate.arbitro, faltas: 3, porFalta: [1],
      acciones: [
        Accion('una patada al costado', 2, 30), Accion('una rodilla en el agarre', 2, 22), Accion('un puño limpio', 1, 24),
        Accion('un barrido que lo tumba', 2, 12), Accion('un codo', 1, 8), Accion('una patada a la cabeza', 3, 5), Accion('una rodilla que lo dobla', 0, 2, acaba: true),
      ],
    ),
    cuenta: {kPatadas: 0.30, kClinch: 0.22, kDefClinch: 0.12, kCruzado: 0.12, 'cardio': 0.14, 'fightIq': 0.10},
    traslado: 0.84, ensena: [kPatadas, kClinch], declive: 29,
    paises: ['Tailandia', 'Tailandia', 'Ucrania', 'Turquía', 'Kazajistán', 'España', 'Suecia', 'Malasia'],
  ),
  Deporte.fullContact: Disciplina(
    deporte: Deporte.fullContact, nombre: 'Full contact', formato: Formato.torneo, kilos: [57, 63.5, 71, 81, 91, 0],
    reglas: 'Puños y patadas por encima de la cintura, a pleno contacto. Hay que tirar seis patadas por asalto como poco, o te quitan puntos.',
    equipo: 'Pantalón largo, botines, guantes y casco.',
    tapiz: ReglasDeTapiz(
      periodos: 3, segundos: 120, porPeriodos: true, desempate: Desempate.arbitro, faltas: 4, porFalta: [0, 1, 1],
      acciones: [
        Accion('una patada lateral al cuerpo', 2, 26), Accion('un puño limpio', 1, 34), Accion('una combinación de manos', 1, 18),
        Accion('una patada a la cabeza', 3, 8), Accion('una patada en giro', 3, 5), Accion('un golpe que obliga a contar', 3, 3), Accion('un golpe del que no se levanta', 0, 1, acaba: true),
      ],
    ),
    cuenta: {kPatadas: 0.26, kJab: 0.14, kCruzado: 0.18, kMovimiento: 0.20, 'cardio': 0.12, 'fightIq': 0.10},
    traslado: 0.84, ensena: [kPatadas, kMovimiento, kCruzado], declive: 31,
    paises: ['Italia', 'Rusia', 'Turquía', 'Croacia', 'Hungría', 'Francia', 'España', 'Kirguistán'],
  ),
  Deporte.lethwei: Disciplina(
    deporte: Deporte.lethwei, nombre: 'Lethwei', formato: Formato.velada, kilos: _kgLethwei,
    reglas: 'Boxeo birmano: puños, codos, rodillas, patadas y también la cabeza, sin guantes. Cinco asaltos de tres minutos. En la tradición no hay jueces: si nadie cae, es empate.',
    equipo: 'Gasa y esparadrapo en las manos. Nada más.',
    ring: ReglasDeRing(asaltos: 5, minutos: 3, guantes: 1.2, patadas: true),
    cuenta: {kPatadas: 0.18, kClinch: 0.20, kCruzado: 0.14, kGancho: 0.12, 'chin': 0.16, 'power': 0.10, 'cardio': 0.10},
    traslado: 0.82, ensena: [kClinch, kPatadas, kGancho], declive: 33,
    paises: ['Birmania', 'Birmania', 'Birmania', 'Birmania', 'Tailandia', 'Canadá', 'Japón', 'Polonia'],
  ),
  Deporte.universitaria: Disciplina(
    deporte: Deporte.universitaria, nombre: 'Lucha universitaria', formato: Formato.torneo, kilos: [56.7, 60.3, 64, 67.6, 74.8, 83.5, 89.4, 129.3],
    reglas: 'La lucha de las universidades de EE.UU. Se premia controlar al otro abajo y escaparse. Tres minutos y dos periodos de dos. Con quince de ventaja se acaba.',
    equipo: 'Malla con el escudo de la facultad, botas y protector de orejas.',
    tapiz: ReglasDeTapiz(
      periodos: 3, segundos: 140, superioridad: 15, desempate: Desempate.oro, faltas: 5, porFalta: [0, 1, 1, 2],
      acciones: [
        Accion('un derribo', 3, 26, enElSuelo: false, alSuelo: true), Accion('una escapada', 1, 26, enElSuelo: true), Accion('una inversión', 2, 10, enElSuelo: true),
        Accion('un control casi con la espalda en el tapiz', 3, 10, enElSuelo: true), Accion('un minuto de más encima', 1, 12, enElSuelo: true),
        Accion('la espalda pegada al tapiz', 0, 5, acaba: true, enElSuelo: true),
      ],
    ),
    cuenta: {kDerribo: 0.30, kControlSuelo: 0.24, kSprawl: 0.22, 'cardio': 0.14, 'fightIq': 0.10},
    traslado: 0.76, ensena: [kDerribo, kSprawl, kControlSuelo], declive: 25,
    paises: ['EE.UU.', 'EE.UU.', 'EE.UU.', 'EE.UU.', 'EE.UU.', 'Canadá'],
  ),
  Deporte.soloSumision: Disciplina(
    deporte: Deporte.soloSumision, nombre: 'Solo sumisión', formato: Formato.torneo, kilos: [66, 77, 88, 99, 0],
    reglas: 'Sin golpes y sin puntos: o rindes al otro, o decide un juez quién lo buscó más. Aquí no se gana aguantando.',
    equipo: 'Licra y pantalón corto. En algunos, kimono.',
    tapiz: ReglasDeTapiz(
      segundos: 900, desempate: Desempate.arbitro,
      acciones: [
        Accion('un derribo que no puntúa', 0, 14, enElSuelo: false, alSuelo: true), Accion('una entrada a las piernas', 0, 24, enElSuelo: false, alSuelo: true),
        Accion('un pase de guardia', 0, 20, enElSuelo: true), Accion('la espalda con los ganchos', 0, 16, enElSuelo: true),
        Accion('una llave de talón', 0, 9, acaba: true, enElSuelo: true), Accion('una estrangulación por la espalda', 0, 9, acaba: true, enElSuelo: true),
        Accion('una llave de brazo', 0, 5, acaba: true, enElSuelo: true), Accion('una guillotina', 0, 3, acaba: true),
      ],
    ),
    cuenta: {kLlaves: 0.26, kEstrang: 0.24, kDefSub: 0.20, kGuardWork: 0.12, kControlSuelo: 0.10, 'fightIq': 0.08},
    traslado: 0.90, ensena: [kLlaves, kEstrang, kDefSub], declive: 35,
    paises: ['EE.UU.', 'Brasil', 'EE.UU.', 'Brasil', 'Reino Unido', 'Australia', 'Canadá', 'Irlanda'],
  ),
  Deporte.combateDeSuelo: Disciplina(
    deporte: Deporte.combateDeSuelo, nombre: 'Combat jiu-jitsu', formato: Formato.torneo, kilos: [66, 77, 88, 0],
    reglas: 'Grappling con la mano abierta: en el suelo se puede pegar con la palma. De pie, no. No hay puntos: o lo acabas, o prórroga con la espalda cogida. Es lo más cerca de la jaula sin entrar en ella.',
    equipo: 'Licra, pantalón corto y protector bucal.',
    tapiz: ReglasDeTapiz(
      segundos: 600, desempate: Desempate.prorroga,
      acciones: [
        Accion('un derribo', 0, 20, enElSuelo: false, alSuelo: true), Accion('palmas desde arriba', 0, 26, enElSuelo: true), Accion('un pase de guardia', 0, 14, enElSuelo: true),
        Accion('la espalda con los ganchos', 0, 12, enElSuelo: true), Accion('palmas que obligan a parar', 0, 5, acaba: true, enElSuelo: true),
        Accion('una llave de talón', 0, 6, acaba: true, enElSuelo: true), Accion('una estrangulación', 0, 8, acaba: true, enElSuelo: true),
      ],
    ),
    cuenta: {kControlSuelo: 0.22, kEstrang: 0.18, kLlaves: 0.16, kDefSub: 0.16, kGuardWork: 0.10, 'chin': 0.08, 'fightIq': 0.10},
    traslado: 0.92, ensena: [kControlSuelo, kEstrang, kDefSub], declive: 34,
    paises: ['EE.UU.', 'EE.UU.', 'Brasil', 'México', 'Canadá', 'Reino Unido'],
  ),
  Deporte.callejera: Disciplina(
    deporte: Deporte.callejera, nombre: 'Pelea callejera', formato: Formato.velada, kilos: _kgSinGuantes,
    reglas: 'En la calle, sin jaula y sin guantes. Valen puños, patadas, derribos y suelo. Tres asaltos de tres minutos; quien no puede seguir o se rinde, pierde.',
    equipo: 'Vendas en las manos y pantalón corto.',
    ring: ReglasDeRing(asaltos: 3, minutos: 3, guantes: 1.2, patadas: true, suelo: true),
    cuenta: {kCruzado: 0.14, kGancho: 0.12, kDerribo: 0.10, kControlSuelo: 0.07, kDefSub: 0.05, 'power': 0.18, 'chin': 0.16, 'cardio': 0.10, 'fightIq': 0.08},
    traslado: 0.92, ensena: [kCruzado, kGancho, kDerribo], declive: 32,
    paises: ['Suecia', 'Polonia', 'España', 'Reino Unido', 'EE.UU.', 'Rusia', 'Países Bajos', 'México'],
  ),
};

Disciplina disciplina(Deporte d) => kDisciplinas[d]!;

// ── QUIÉN ORGANIZA ──────────────────────────────────────────────────────────

/// Lo que es: no todo lo que da un cinturón es lo mismo.
enum TipoDeOrg {
  /// Monta las noches y te firma.
  promotora('Promotora', 'Monta las noches, te firma y te paga.'),

  /// Reconoce campeones y lleva un ranking; no monta noches ni te ficha.
  organismo('Organismo', 'Lleva un ranking y reconoce campeones. Las noches las montan otros.'),

  /// Un estadio con su público y su propio cinturón.
  estadio('Estadio', 'Un sitio con su público, sus apuros y su propio cinturón.'),

  /// Selecciona, pone las normas y organiza los campeonatos.
  federacion('Federación', 'Pone las normas y organiza los campeonatos. A los grandes no te apuntas: te llevan.'),

  /// Pruebas repartidas por el año que dan puntos.
  circuito('Circuito', 'Varias pruebas al año que dan puntos.'),

  /// Un torneo o un club que abre la puerta a cualquiera.
  abierto('Torneo abierto', 'Te apuntas, pagas y compites.'),

  /// Las universidades: sin beca no hay sitio.
  universidad('Universidad', 'Compites por tu facultad mientras estudias.');

  const TipoDeOrg(this.titulo, this.texto);
  final String titulo, texto;
}

/// Lo que busca cada casa. Cambia a quién llama, qué paga y con quién te cruza.
enum Caracter {
  espectaculo('Busca espectáculo'),
  tecnica('Busca a los mejores'),
  cantera('Busca gente joven'),
  estrellas('Ficha nombres'),
  tradicion('Manda la tradición');

  const Caracter(this.titulo);
  final String titulo;
}

enum NivelDeOrg { local, regional, nacional, internacional, mundial }

const Map<NivelDeOrg, String> kNombreDeNivel = {
  NivelDeOrg.local: 'Local', NivelDeOrg.regional: 'Regional', NivelDeOrg.nacional: 'Nacional',
  NivelDeOrg.internacional: 'Internacional', NivelDeOrg.mundial: 'Mundial',
};

/// Lo que mira cada una antes de llamarte.
enum Acceso {
  /// Abierta: pagas la inscripción y entras.
  abierta,

  /// Lo que hayas hecho en este deporte.
  deportiva,

  /// La gente que arrastras. El deporte, después.
  taquilla,

  /// La federación escoge: hay que venir de ganar el escalón de abajo.
  seleccion,
}

/// Quién se juega lo que reparte cada una.
enum DeQuien {
  /// Tiene su plantilla.
  suya,

  /// Los de tu país, compitan donde compitan.
  pais,

  /// Los de tu continente.
  continente,

  /// Los mejores del mundo.
  mundo,
}

class OrgDeporte {
  final String clave;
  final Deporte deporte;
  final String nombre;
  final NivelDeOrg nivel;
  final Acceso criterio;
  final String ciudad, pais;
  final int huso;

  /// Lo que paga a uno de su nivel medio: por combate en las veladas, por el oro
  /// en los torneos.
  final int paga;

  /// Los meses en que hay algo. En las veladas, todos.
  final List<int> meses;

  /// Cada cuántos años; si es cada dos, en los pares o en los impares.
  final int cada;
  final bool enPares;
  final TipoDeOrg tipo;
  final Caracter caracter;
  final DeQuien deQuien;

  const OrgDeporte(this.clave, this.deporte, this.nombre, this.nivel, this.criterio, this.ciudad, this.pais, this.huso, this.paga,
      {this.meses = const [], this.cada = 1, this.enPares = true, this.tipo = TipoDeOrg.promotora, this.caracter = Caracter.tecnica, this.deQuien = DeQuien.suya});

  /// El avance del mes en que cae (de dos días): a mitad, casi siempre.
  int get alDia => switch (clave) { 'un.conferencia' => 3, 'un.nacional' => 11, _ => 8 };

  bool seCelebraEn(int ano) => cada == 1 || ano.isEven == enPares;

  /// Los meses que tienes para defender lo suyo. Casi todos los organismos del
  /// boxeo dan nueve; el europeo, seis; el más antiguo, un año.
  int get plazoDeDefensa => tipo != TipoDeOrg.organismo
      ? 12
      : switch (clave) { 'bx.consejo' => 12, 'bx.continental' || 'mt.wbk' || 'mt.continental' => 6, _ => deporte == Deporte.boxeo ? 9 : 12 };

  /// Pasado el plazo, los que te dejan de más antes de quitártelo.
  int get mesesSinDefender => plazoDeDefensa + 3;

  /// A cuántos asaltos se pelea: el boxeo, según lo que haya en juego; lo demás,
  /// los suyos.
  int asaltos({bool titulo = false}) {
    final int suyos = disciplina(deporte).ring?.asaltos ?? 3;
    return switch (deporte) {
      Deporte.boxeo => titulo
          ? (nivel.index >= NivelDeOrg.internacional.index ? 12 : 10)
          : switch (nivel) { NivelDeOrg.local => 4, NivelDeOrg.regional => 6, NivelDeOrg.nacional => 8, _ => 10 },
      // En Japón, el cinturón también va a tres.
      Deporte.kickboxing => titulo && nivel != NivelDeOrg.local && clave != 'kb.kaminari' ? 5 : 3,
      // En la tele y en los barrios, a tres; en los estadios, a cinco.
      Deporte.muayThai => titulo || !const {'mt.ocho', 'mt.loto', 'mt.furia'}.contains(clave) ? suyos : 3,
      _ => suyos,
    };
  }

  /// Un rival y una noche, y el cinturón se defiende. Casi todo el tapiz va por
  /// torneos; estas, no.
  bool get porVeladas => disciplina(deporte).formato == Formato.velada || _sueltas.contains(clave);

  /// Lo de cerca de casa: se anuncia con poco y se pelea pronto.
  bool get deBarrio => nivel.index <= NivelDeOrg.regional.index;

  /// Las reglas de aquí, si no son las de siempre de su deporte.
  ReglasDeTapiz? get tapizPropio => switch (clave) {
        'gr.ufa' => ReglasDeTapiz(periodos: 3, segundos: 300, porPeriodos: true, jueces: true, desempate: Desempate.arbitro, acciones: disciplina(deporte).tapiz!.acciones),
        'gr.oni' => ReglasDeTapiz(segundos: 600, jueces: true, desempate: Desempate.arbitro, acciones: disciplina(deporte).tapiz!.acciones),
        _ => null,
      };

  /// Cómo se gana aquí.
  String get reglas => switch (clave) {
        'gr.ufa' => 'Tres asaltos de cinco minutos, sin puntos. Gana quien rinde al otro; si no, los jueces, asalto por asalto. Premian más buscar la sumisión que controlar.',
        'gr.oni' => 'Un solo asalto de diez minutos, sin puntos. Gana quien rinde al otro; si no, los jueces miran quién ha estado más cerca de hacerlo.',
        _ => disciplina(deporte).reglas,
      };

  /// En Birmania, a la manera de siempre no hay jueces: de pie los dos, empate.
  bool get sinJueces => deporte == Deporte.lethwei && clave != 'lw.mundial' && clave != 'lw.federacion';

  /// Sin gente propia: se lo disputan los de las demás.
  bool get comparte => deQuien != DeQuien.suya;

  /// Solo entran los del continente de cada uno.
  bool get continental => deQuien == DeQuien.continente || (nivel == NivelDeOrg.internacional && criterio == Acceso.seleccion);

  /// El mundial de la federación de un deporte olímpico: el que en año de Juegos
  /// son Los Juegos. Las copas del mundo y los másters siguen siendo lo suyo.
  bool get esElOlimpico => nivel == NivelDeOrg.mundial && criterio == Acceso.seleccion && disciplina(deporte).olimpico;

  /// Nacional, continental, mundial... como se dice.
  String get escalon => continental ? 'Continental' : kNombreDeNivel[nivel]!;

  /// Quién se lo juega; vacío, los de la casa.
  String get paraQuien => switch (deQuien) {
        DeQuien.suya => continental ? 'Los de tu continente' : '',
        DeQuien.pais => 'Los de tu país',
        DeQuien.continente => 'Los de tu continente',
        DeQuien.mundo => 'Los mejores, vengan de donde vengan',
      };

  /// Lo organiza una federación: no hay contrato, hay licencia.
  bool get federativa => tipo == TipoDeOrg.federacion || (tipo == TipoDeOrg.circuito && criterio != Acceso.taquilla);

  /// Sale gente de tu país: es la tuya.
  bool get deCasa => ciudad.isEmpty;

  /// El nivel medio de quien compite ahí.
  int get liston => switch (nivel) {
        NivelDeOrg.local => 46,
        NivelDeOrg.regional => 55,
        NivelDeOrg.nacional => 66,
        NivelDeOrg.internacional => 79,
        NivelDeOrg.mundial => 88,
      };

  /// Cuántos por categoría.
  int get plazas => comparte ? 8 : tipo == TipoDeOrg.organismo && nivel == NivelDeOrg.mundial && deporte == Deporte.boxeo ? 6 : switch (nivel) {
        NivelDeOrg.local => 3,
        NivelDeOrg.regional => 4,
        NivelDeOrg.nacional => 5,
        NivelDeOrg.internacional => 6,
        NivelDeOrg.mundial => 8,
      };

  int get inscripcion => criterio != Acceso.abierta && criterio != Acceso.seleccion
      ? 0
      : switch (nivel) { NivelDeOrg.local => 60, NivelDeOrg.regional => 90, NivelDeOrg.nacional => 150, _ => 0 };
}

const _l = NivelDeOrg.local, _r = NivelDeOrg.regional, _n = NivelDeOrg.nacional, _i = NivelDeOrg.internacional, _m = NivelDeOrg.mundial;
const List<int> _todoElAno = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];

/// Las que van a un combate en deportes que, por lo demás, van por torneo.
const Set<String> _sueltas = {'gr.ufa', 'gr.oni', 'gr.estrellas', 'gr.pulso', 'lb.tapiz', 'ba.velada', 'ma.velada', 'fc.velada', 'sd.velada', 'bj.velada', 'gr.velada'};

const _dep = Acceso.deportiva, _abi = Acceso.abierta, _taq = Acceso.taquilla, _sel = Acceso.seleccion;

/// Las de casa no llevan ciudad: son de donde seas tú.
const List<OrgDeporte> kOrgsDeDeporte = [
  // Boxeo
  OrgDeporte('bx.barrio', Deporte.boxeo, 'Guantes de Barrio', _l, _abi, '', '', 0, 700, tipo: TipoDeOrg.abierto),
  OrgDeporte('bx.plata', Deporte.boxeo, 'WBK Silver', _n, _dep, '', '', 0, 6000, caracter: Caracter.cantera),
  OrgDeporte('bx.meridiano', Deporte.boxeo, 'Matchrun Boxing', _i, _dep, 'Londres', 'Reino Unido', 0, 60000, caracter: Caracter.estrellas),
  OrgDeporte('bx.nopal', Deporte.boxeo, 'Golden Boyz Promotions', _i, _dep, 'Los Ángeles', 'EE.UU.', -8, 45000, caracter: Caracter.cantera),
  OrgDeporte('bx.consejo', Deporte.boxeo, 'Consejo Mundial WBK', _m, _dep, 'Ciudad de México', 'México', -6, 900000, tipo: TipoDeOrg.organismo, caracter: Caracter.tradicion),
  OrgDeporte('bx.gigantes', Deporte.boxeo, 'Riyad Fight Season', _m, _taq, 'Riad', 'Arabia Saudí', 3, 1800000, caracter: Caracter.espectaculo),
  // Sin guantes
  OrgDeporte('sg.nudillo', Deporte.sinGuantes, 'Nudillo Viejo', _r, _abi, '', '', 0, 1200, tipo: TipoDeOrg.abierto),
  OrgDeporte('sg.hierro', Deporte.sinGuantes, 'BKR Bareknuckle', _i, _dep, 'Newcastle', 'Reino Unido', 0, 14000, caracter: Caracter.tradicion),
  OrgDeporte('sg.escuela', Deporte.sinGuantes, 'Bare Knuckle Fighting Champions', _m, _taq, 'Filadelfia', 'EE.UU.', -5, 80000, caracter: Caracter.espectaculo),
  // Kickboxing
  OrgDeporte('kb.limpio', Deporte.kickboxing, 'Golpe Limpio', _l, _abi, '', '', 0, 500, tipo: TipoDeOrg.abierto),
  OrgDeporte('kb.pabellones', Deporte.kickboxing, 'Liga de los Pabellones', _n, _dep, '', '', 0, 3500, caracter: Caracter.cantera),
  OrgDeporte('kb.kaminari', Deporte.kickboxing, 'K-2 World', _i, _dep, 'Tokio', 'Japón', 9, 30000, caracter: Caracter.tradicion),
  OrgDeporte('kb.dique', Deporte.kickboxing, 'Enfurion', _i, _dep, 'Róterdam', 'Países Bajos', 1, 24000, caracter: Caracter.cantera),
  OrgDeporte('kb.vertigo', Deporte.kickboxing, 'GLORYA Kickboxing', _m, _dep, 'Ámsterdam', 'Países Bajos', 1, 180000),
  // Muay thai
  OrgDeporte('mt.ocho', Deporte.muayThai, 'Ocho Armas', _l, _abi, '', '', 0, 400, tipo: TipoDeOrg.abierto),
  OrgDeporte('mt.templo', Deporte.muayThai, 'Copa del Templo', _n, _dep, '', '', 0, 2500, caracter: Caracter.cantera),
  OrgDeporte('mt.rio', Deporte.muayThai, 'Estadio Rajadamnok', _i, _dep, 'Bangkok', 'Tailandia', 7, 9000, tipo: TipoDeOrg.estadio, caracter: Caracter.tradicion),
  OrgDeporte('mt.loto', Deporte.muayThai, 'ONI Muay Thai', _m, _dep, 'Bangkok', 'Tailandia', 7, 90000, caracter: Caracter.espectaculo),
  // Sanda
  OrgDeporte('sd.plataforma', Deporte.sanda, 'Copa de la Plataforma', _n, _abi, '', '', 0, 900, meses: [3, 9], tipo: TipoDeOrg.federacion),
  OrgDeporte('sd.muralla', Deporte.sanda, 'Wu Lan Feng', _i, _dep, 'Zhengzhou', 'China', 8, 9000, meses: [5, 10], caracter: Caracter.espectaculo),
  OrgDeporte('sd.rios', Deporte.sanda, 'Mundial IWUK de Sanda', _m, _sel, 'Cantón', 'China', 8, 30000, meses: [9], cada: 2, enPares: false, tipo: TipoDeOrg.federacion),
  // Jiu-jitsu
  OrgDeporte('jj.open', Deporte.jiujitsu, 'Open de Jiu-Jitsu', _l, _abi, '', '', 0, 300, meses: [2, 4, 6, 9, 11], tipo: TipoDeOrg.abierto),
  OrgDeporte('jj.nacional', Deporte.jiujitsu, 'Nacional de Jiu-Jitsu', _n, _abi, '', '', 0, 1500, meses: [3, 10], tipo: TipoDeOrg.federacion),
  OrgDeporte('jj.kimono', Deporte.jiujitsu, 'Europeo IBJJK', _i, _dep, 'Lisboa', 'Portugal', 0, 9000, meses: [1], tipo: TipoDeOrg.federacion),
  OrgDeporte('jj.mundial', Deporte.jiujitsu, 'Mundial IBJJK', _m, _sel, 'Long Beach', 'EE.UU.', -8, 40000, meses: [5], tipo: TipoDeOrg.federacion, caracter: Caracter.tradicion),
  // Grappling
  OrgDeporte('gr.open', Deporte.sinGi, 'Grappling Factories', _l, _abi, '', '', 0, 400, meses: [1, 3, 5, 8, 10], tipo: TipoDeOrg.abierto),
  OrgDeporte('gr.nacional', Deporte.sinGi, 'Clasificatorio Nacional ADKC', _n, _abi, '', '', 0, 2500, meses: [4, 11], tipo: TipoDeOrg.circuito),
  OrgDeporte('gr.pulso', Deporte.sinGi, 'Who\'s Number Uno', _i, _taq, 'Austin', 'EE.UU.', -6, 30000, meses: [2, 5, 9, 12], caracter: Caracter.espectaculo),
  OrgDeporte('gr.mundial', Deporte.sinGi, 'Mundial ADKC', _m, _sel, 'Las Vegas', 'EE.UU.', -8, 60000, meses: [9], cada: 2, tipo: TipoDeOrg.circuito),
  // Lucha libre
  OrgDeporte('lb.comarca', Deporte.libre, 'Torneo de las Comarcas', _l, _abi, '', '', 0, 150, meses: [2, 5, 10], tipo: TipoDeOrg.abierto),
  OrgDeporte('lb.nacional', Deporte.libre, 'Nacional de Lucha Libre', _n, _abi, '', '', 0, 900, meses: [3, 12], tipo: TipoDeOrg.federacion),
  OrgDeporte('lb.continental', Deporte.libre, 'Continental UWV de Lucha Libre', _i, _sel, 'Budapest', 'Hungría', 1, 6000, meses: [4], tipo: TipoDeOrg.federacion),
  OrgDeporte('lb.tapiz', Deporte.libre, 'Real Americana Freestyle', _i, _taq, 'Cleveland', 'EE.UU.', -5, 40000, meses: [2, 6, 11], caracter: Caracter.espectaculo),
  OrgDeporte('lb.mundial', Deporte.libre, 'Mundial UWV de Lucha Libre', _m, _sel, 'Belgrado', 'Serbia', 1, 35000, meses: [9], tipo: TipoDeOrg.federacion),
  // Grecorromana
  OrgDeporte('gc.nacional', Deporte.greco, 'Nacional de Grecorromana', _n, _abi, '', '', 0, 700, meses: [3, 12], tipo: TipoDeOrg.federacion),
  OrgDeporte('gc.continental', Deporte.greco, 'Continental UWV de Grecorromana', _i, _sel, 'Bakú', 'Azerbaiyán', 4, 5000, meses: [4], tipo: TipoDeOrg.federacion),
  OrgDeporte('gc.mundial', Deporte.greco, 'Mundial UWV de Grecorromana', _m, _sel, 'Belgrado', 'Serbia', 1, 30000, meses: [9], tipo: TipoDeOrg.federacion),
  // Judo
  OrgDeporte('jd.ciudad', Deporte.judo, 'Copa de la Ciudad', _l, _abi, '', '', 0, 100, meses: [2, 6, 11], tipo: TipoDeOrg.abierto),
  OrgDeporte('jd.nacional', Deporte.judo, 'Nacional de Judo', _n, _abi, '', '', 0, 900, meses: [3, 12], tipo: TipoDeOrg.federacion),
  OrgDeporte('jd.circuito', Deporte.judo, 'Grand Slam IJK', _i, _dep, 'París', 'Francia', 1, 6000, meses: [2, 5, 10, 12], tipo: TipoDeOrg.circuito),
  OrgDeporte('jd.mundial', Deporte.judo, 'Mundial IJK de Judo', _m, _sel, 'Tokio', 'Japón', 9, 30000, meses: [6], tipo: TipoDeOrg.federacion),
  // Sambo
  OrgDeporte('sb.nacional', Deporte.sambo, 'Nacional de Sambo', _n, _abi, '', '', 0, 600, meses: [2, 10], tipo: TipoDeOrg.federacion),
  OrgDeporte('sb.volga', Deporte.sambo, 'Memorial Kharlamov', _i, _dep, 'Moscú', 'Rusia', 3, 6000, meses: [3], tipo: TipoDeOrg.circuito, caracter: Caracter.tradicion),
  OrgDeporte('sb.mundial', Deporte.sambo, 'Mundial FIAZ de Sambo', _m, _sel, 'Taskent', 'Uzbekistán', 5, 20000, meses: [11], tipo: TipoDeOrg.federacion),
  // Combat sambo
  OrgDeporte('cs.nacional', Deporte.combatSambo, 'Nacional de Combat Sambo', _n, _abi, '', '', 0, 700, meses: [2, 10], tipo: TipoDeOrg.federacion),
  OrgDeporte('cs.caucaso', Deporte.combatSambo, 'Copa FIAZ del Cáucaso', _i, _dep, 'Tiflis', 'Georgia', 4, 8000, meses: [3], tipo: TipoDeOrg.circuito),
  OrgDeporte('cs.mundial', Deporte.combatSambo, 'Mundial FIAZ de Combat Sambo', _m, _sel, 'Taskent', 'Uzbekistán', 5, 25000, meses: [11], tipo: TipoDeOrg.federacion),
  // Karate
  OrgDeporte('kr.ciudad', Deporte.karate, 'Trofeo de los Dojos', _l, _abi, '', '', 0, 100, meses: [2, 6, 10], tipo: TipoDeOrg.abierto),
  OrgDeporte('kr.nacional', Deporte.karate, 'Nacional de Karate', _n, _abi, '', '', 0, 800, meses: [4, 12], tipo: TipoDeOrg.federacion),
  OrgDeporte('kr.circuito', Deporte.karate, 'Karate Uno Premier', _i, _dep, 'Estambul', 'Turquía', 3, 6000, meses: [1, 3, 6], tipo: TipoDeOrg.circuito),
  OrgDeporte('kr.mundial', Deporte.karate, 'Mundial WKV de Karate', _m, _sel, 'El Cairo', 'Egipto', 2, 22000, meses: [11], cada: 2, enPares: false, tipo: TipoDeOrg.federacion),
  // Taekwondo
  OrgDeporte('tk.ciudad', Deporte.taekwondo, 'Trofeo de Primavera', _l, _abi, '', '', 0, 100, meses: [3, 10], tipo: TipoDeOrg.abierto),
  OrgDeporte('tk.nacional', Deporte.taekwondo, 'Nacional de Taekwondo', _n, _abi, '', '', 0, 800, meses: [2, 12], tipo: TipoDeOrg.federacion),
  OrgDeporte('tk.circuito', Deporte.taekwondo, 'Grand Prix WTK', _i, _dep, 'Roma', 'Italia', 1, 6000, meses: [6, 9, 11], tipo: TipoDeOrg.circuito),
  OrgDeporte('tk.mundial', Deporte.taekwondo, 'Mundial WTK de Taekwondo', _m, _sel, 'Seúl', 'Corea del Sur', 9, 25000, meses: [5], cada: 2, enPares: false, tipo: TipoDeOrg.federacion),

  // ── Las de diciembre de 2026. Lo nuevo, siempre al final: el puesto se guarda. ──
  // Boxeo: los otros tres organismos y quien monta las noches
  OrgDeporte('bx.asociacion', Deporte.boxeo, 'Asociación Mundial WBE', _m, _dep, 'Panamá', 'Panamá', -5, 700000, tipo: TipoDeOrg.organismo, caracter: Caracter.tradicion),
  OrgDeporte('bx.federacion', Deporte.boxeo, 'Federación Internacional IBV', _m, _dep, 'Nueva Jersey', 'EE.UU.', -5, 650000, tipo: TipoDeOrg.organismo),
  OrgDeporte('bx.organizacion', Deporte.boxeo, 'Organización Mundial WBQ', _m, _dep, 'San Juan', 'Puerto Rico', -4, 650000, tipo: TipoDeOrg.organismo),
  OrgDeporte('bx.cima', Deporte.boxeo, 'Top Rink', _i, _dep, 'Las Vegas', 'EE.UU.', -8, 70000),
  OrgDeporte('bx.reina', Deporte.boxeo, 'Queensberg Promotions', _i, _dep, 'Londres', 'Reino Unido', 0, 50000, caracter: Caracter.cantera),
  // Kickboxing
  OrgDeporte('kb.alba', Deporte.kickboxing, 'RISER', _i, _dep, 'Tokio', 'Japón', 9, 20000, caracter: Caracter.cantera),
  OrgDeporte('kb.cordillera', Deporte.kickboxing, 'Kunlan Fight', _i, _dep, 'Pekín', 'China', 8, 22000, caracter: Caracter.espectaculo),
  OrgDeporte('kb.oni', Deporte.kickboxing, 'ONI Kickboxing', _m, _dep, 'Singapur', 'Singapur', 8, 120000, caracter: Caracter.estrellas),
  // Muay thai
  OrgDeporte('mt.lumpini', Deporte.muayThai, 'Estadio Lumpinok', _i, _dep, 'Bangkok', 'Tailandia', 7, 9500, tipo: TipoDeOrg.estadio, caracter: Caracter.tradicion),
  OrgDeporte('mt.furia', Deporte.muayThai, 'Thai Fury', _i, _taq, 'Bangkok', 'Tailandia', 7, 14000, caracter: Caracter.espectaculo),
  OrgDeporte('mt.consejo', Deporte.muayThai, 'Consejo Mundial WMK', _m, _dep, 'Bangkok', 'Tailandia', 7, 40000, tipo: TipoDeOrg.organismo, caracter: Caracter.tradicion),
  // Jiu-jitsu, grappling y judo
  OrgDeporte('jj.abudabi', Deporte.jiujitsu, 'Abu Dabi AJK Pro', _i, _dep, 'Abu Dabi', 'Emiratos', 4, 16000, meses: [3, 8], tipo: TipoDeOrg.circuito, caracter: Caracter.estrellas),
  OrgDeporte('jd.premio', Deporte.judo, 'Grand Prix IJK', _i, _abi, 'Zagreb', 'Croacia', 1, 3000, meses: [1, 3, 9], tipo: TipoDeOrg.circuito, caracter: Caracter.cantera),
  OrgDeporte('jd.continental', Deporte.judo, 'Continental EJK de Judo', _i, _sel, 'Montpellier', 'Francia', 1, 5000, meses: [4], tipo: TipoDeOrg.federacion),
  OrgDeporte('lb.serie', Deporte.libre, 'UWV Ranking Series', _i, _dep, 'Zagreb', 'Croacia', 1, 5000, meses: [1, 2, 6], tipo: TipoDeOrg.circuito),
  OrgDeporte('gc.serie', Deporte.greco, 'UWV Greco Series', _i, _dep, 'Zagreb', 'Croacia', 1, 4000, meses: [1, 2, 6], tipo: TipoDeOrg.circuito),
  OrgDeporte('kr.continental', Deporte.karate, 'Continental EKV de Karate', _i, _sel, 'Guadalajara', 'España', 1, 4000, meses: [5], tipo: TipoDeOrg.federacion),
  OrgDeporte('tk.continental', Deporte.taekwondo, 'Continental ETK de Taekwondo', _i, _sel, 'Múnich', 'Alemania', 1, 4500, meses: [4], tipo: TipoDeOrg.federacion),
  // Boxeo amateur
  OrgDeporte('ba.oro', Deporte.boxeoAmateur, 'Guantes de Oro', _l, _abi, '', '', 0, 80, meses: [2, 5, 10], tipo: TipoDeOrg.abierto),
  OrgDeporte('ba.nacional', Deporte.boxeoAmateur, 'Nacional de Boxeo', _n, _abi, '', '', 0, 500, meses: [3, 11], tipo: TipoDeOrg.federacion),
  OrgDeporte('ba.copa', Deporte.boxeoAmateur, 'Copa World Boxeo', _i, _dep, 'Astaná', 'Kazajistán', 5, 6000, meses: [2, 4, 6], tipo: TipoDeOrg.circuito),
  OrgDeporte('ba.continental', Deporte.boxeoAmateur, 'Continental de Boxeo', _i, _sel, 'Belgrado', 'Serbia', 1, 5000, meses: [9], cada: 2, tipo: TipoDeOrg.federacion),
  OrgDeporte('ba.mundial', Deporte.boxeoAmateur, 'Mundial World Boxeo', _m, _sel, 'Liverpool', 'Reino Unido', 0, 30000, meses: [9], cada: 2, enPares: false, tipo: TipoDeOrg.federacion),
  // Muay thai amateur
  OrgDeporte('ma.nacional', Deporte.muayAmateur, 'Nacional de Muay Thai', _n, _abi, '', '', 0, 400, meses: [2, 10], tipo: TipoDeOrg.federacion),
  OrgDeporte('ma.continental', Deporte.muayAmateur, 'Continental IFMO', _i, _sel, 'Antalya', 'Turquía', 3, 3000, meses: [10], tipo: TipoDeOrg.federacion),
  OrgDeporte('ma.mundial', Deporte.muayAmateur, 'Mundial IFMO', _m, _sel, 'Bangkok', 'Tailandia', 7, 12000, meses: [6], tipo: TipoDeOrg.federacion),
  // Full contact
  OrgDeporte('fc.ciudad', Deporte.fullContact, 'Copa de los Botines', _l, _abi, '', '', 0, 80, meses: [3, 6, 11], tipo: TipoDeOrg.abierto),
  OrgDeporte('fc.nacional', Deporte.fullContact, 'Nacional de Full Contact', _n, _abi, '', '', 0, 400, meses: [4, 12], tipo: TipoDeOrg.federacion),
  OrgDeporte('fc.copa', Deporte.fullContact, 'Copa WAKU', _i, _dep, 'Budapest', 'Hungría', 1, 3000, meses: [5], tipo: TipoDeOrg.circuito),
  OrgDeporte('fc.mundial', Deporte.fullContact, 'Mundial WAKU', _m, _sel, 'Lisboa', 'Portugal', 0, 10000, meses: [11], cada: 2, enPares: false, tipo: TipoDeOrg.federacion),
  // Lethwei
  OrgDeporte('lw.nueve', Deporte.lethwei, 'Nueve Armas', _r, _abi, '', '', 0, 500, tipo: TipoDeOrg.abierto),
  OrgDeporte('lw.estadio', Deporte.lethwei, 'Estadio Thein Phyo', _i, _dep, 'Rangún', 'Birmania', 6, 4000, tipo: TipoDeOrg.estadio, caracter: Caracter.tradicion),
  OrgDeporte('lw.mundial', Deporte.lethwei, 'World Lethwei Champions', _m, _dep, 'Rangún', 'Birmania', 6, 25000, caracter: Caracter.espectaculo),
  // Lucha universitaria
  OrgDeporte('un.dual', Deporte.universitaria, 'Liga de Facultades', _r, _abi, 'Iowa City', 'EE.UU.', -6, 0, meses: [1, 2, 11, 12], tipo: TipoDeOrg.universidad, caracter: Caracter.cantera),
  OrgDeporte('un.conferencia', Deporte.universitaria, 'Torneo de Conferencia', _n, _abi, 'State College', 'EE.UU.', -5, 0, meses: [3], tipo: TipoDeOrg.universidad),
  OrgDeporte('un.nacional', Deporte.universitaria, 'Campeonato NCAV', _m, _sel, 'Tulsa', 'EE.UU.', -6, 0, meses: [3], tipo: TipoDeOrg.universidad, caracter: Caracter.tradicion),
  // Solo sumisión
  OrgDeporte('ss.open', Deporte.soloSumision, 'Open sin Puntos', _l, _abi, '', '', 0, 300, meses: [2, 6, 10], tipo: TipoDeOrg.abierto),
  OrgDeporte('ss.polar', Deporte.soloSumision, 'Polar Grappling', _i, _dep, 'Londres', 'Reino Unido', 0, 15000, meses: [3, 7, 11]),
  OrgDeporte('ss.sotano', Deporte.soloSumision, 'Submission Undertown', _i, _taq, 'Portland', 'EE.UU.', -8, 20000, meses: [1, 5, 9], caracter: Caracter.espectaculo),
  OrgDeporte('ss.invitacional', Deporte.soloSumision, 'EBJ Invitational', _m, _dep, 'Los Ángeles', 'EE.UU.', -8, 50000, meses: [8], caracter: Caracter.estrellas),
  // Combat jiu-jitsu
  OrgDeporte('cj.open', Deporte.combateDeSuelo, 'Open de Mano Abierta', _r, _abi, '', '', 0, 500, meses: [4, 9], tipo: TipoDeOrg.abierto),
  OrgDeporte('cj.garaje', Deporte.combateDeSuelo, 'Suelo y Palma', _n, _dep, 'San Diego', 'EE.UU.', -8, 3000, meses: [1, 6, 11], caracter: Caracter.cantera),
  OrgDeporte('cj.mundial', Deporte.combateDeSuelo, 'Mundial CJK', _m, _dep, 'Los Ángeles', 'EE.UU.', -8, 25000, meses: [3, 10], caracter: Caracter.espectaculo),
  // ── Los cinturones y campeonatos que se disputan entre los de todas las casas
  // (DeQuien): no tienen gente suya, la ponen las demás. Siempre al final. ──
  // Boxeo
  OrgDeporte('bx.nacional', Deporte.boxeo, 'Título Nacional de Boxeo', _n, _dep, '', '', 0, 9000, tipo: TipoDeOrg.organismo, deQuien: DeQuien.pais, caracter: Caracter.tradicion),
  OrgDeporte('bx.continental', Deporte.boxeo, 'Título Continental de Boxeo', _i, _dep, 'Bruselas', 'Bélgica', 1, 50000, tipo: TipoDeOrg.organismo, deQuien: DeQuien.continente, caracter: Caracter.tradicion),
  OrgDeporte('bx.internacional', Deporte.boxeo, 'Título Internacional WBK', _i, _dep, 'Ciudad de México', 'México', -6, 65000, tipo: TipoDeOrg.organismo, deQuien: DeQuien.mundo),
  OrgDeporte('bx.ibq', Deporte.boxeo, 'Organización Internacional IBQ', _m, _dep, 'Miami', 'EE.UU.', -5, 350000, tipo: TipoDeOrg.organismo, deQuien: DeQuien.mundo),
  OrgDeporte('bx.lona', Deporte.boxeo, 'Cinturón The Rink', _m, _dep, 'Nueva York', 'EE.UU.', -5, 1000000, tipo: TipoDeOrg.organismo, deQuien: DeQuien.mundo, caracter: Caracter.tradicion),
  // Sin guantes
  OrgDeporte('sg.nacional', Deporte.sinGuantes, 'Título Nacional sin Guantes', _n, _dep, '', '', 0, 4000, tipo: TipoDeOrg.organismo, deQuien: DeQuien.pais),
  OrgDeporte('sg.continental', Deporte.sinGuantes, 'Título Continental BKR', _i, _dep, 'Londres', 'Reino Unido', 0, 16000, tipo: TipoDeOrg.organismo, deQuien: DeQuien.continente),
  OrgDeporte('sg.mundial', Deporte.sinGuantes, 'Mundial WBKB sin Guantes', _m, _dep, 'Filadelfia', 'EE.UU.', -5, 55000, tipo: TipoDeOrg.organismo, deQuien: DeQuien.mundo, caracter: Caracter.tradicion),
  // Kickboxing
  OrgDeporte('kb.nacional', Deporte.kickboxing, 'Título Nacional de Kickboxing', _n, _dep, '', '', 0, 4500, tipo: TipoDeOrg.organismo, deQuien: DeQuien.pais),
  OrgDeporte('kb.continental', Deporte.kickboxing, 'Título Continental ISKB', _i, _dep, 'París', 'Francia', 1, 22000, tipo: TipoDeOrg.organismo, deQuien: DeQuien.continente),
  OrgDeporte('kb.iskb', Deporte.kickboxing, 'Mundial ISKB', _m, _dep, 'Orlando', 'EE.UU.', -5, 60000, tipo: TipoDeOrg.organismo, deQuien: DeQuien.mundo, caracter: Caracter.tradicion),
  OrgDeporte('kb.wkm', Deporte.kickboxing, 'Mundial WKM', _m, _dep, 'Bruselas', 'Bélgica', 1, 50000, tipo: TipoDeOrg.organismo, deQuien: DeQuien.mundo),
  // Muay thai
  OrgDeporte('mt.nacional', Deporte.muayThai, 'Título Nacional de Muay Thai', _n, _dep, '', '', 0, 3500, tipo: TipoDeOrg.organismo, deQuien: DeQuien.pais),
  OrgDeporte('mt.continental', Deporte.muayThai, 'Título Continental WMK', _i, _dep, 'Milán', 'Italia', 1, 14000, tipo: TipoDeOrg.organismo, deQuien: DeQuien.continente),
  OrgDeporte('mt.wbk', Deporte.muayThai, 'Mundial WBK de Muay Thai', _m, _dep, 'Bangkok', 'Tailandia', 7, 45000, tipo: TipoDeOrg.organismo, deQuien: DeQuien.mundo, caracter: Caracter.tradicion),
  OrgDeporte('mt.canal', Deporte.muayThai, 'Estadio Canal 8', _i, _dep, 'Bangkok', 'Tailandia', 7, 8000, tipo: TipoDeOrg.estadio, deQuien: DeQuien.mundo, caracter: Caracter.espectaculo),
  // Lethwei
  OrgDeporte('lw.nacional', Deporte.lethwei, 'Título Nacional de Lethwei', _n, _dep, '', '', 0, 1500, tipo: TipoDeOrg.organismo, deQuien: DeQuien.pais),
  OrgDeporte('lw.dorado', Deporte.lethwei, 'Cinturón Dorado', _i, _dep, 'Rangún', 'Birmania', 6, 5000, tipo: TipoDeOrg.organismo, deQuien: DeQuien.mundo, caracter: Caracter.tradicion),
  OrgDeporte('lw.federacion', Deporte.lethwei, 'Mundial WLB de Lethwei', _m, _dep, 'Mandalay', 'Birmania', 6, 20000, tipo: TipoDeOrg.organismo, deQuien: DeQuien.mundo),
  // Sanda
  OrgDeporte('sd.dragon', Deporte.sanda, 'Trofeo del Dragón', _l, _abi, '', '', 0, 200, meses: [2, 6, 10], tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('sd.continental', Deporte.sanda, 'Continental IWUK de Sanda', _i, _sel, 'Moscú', 'Rusia', 3, 5000, meses: [5], tipo: TipoDeOrg.federacion, deQuien: DeQuien.continente),
  OrgDeporte('sd.copa', Deporte.sanda, 'Copa del Mundo de Sanda', _m, _dep, 'Hangzhou', 'China', 8, 18000, meses: [5], tipo: TipoDeOrg.circuito, deQuien: DeQuien.mundo),
  // Jiu-jitsu
  OrgDeporte('jj.pan', Deporte.jiujitsu, 'Panamericano IBJJK', _i, _dep, 'Orlando', 'EE.UU.', -5, 9000, meses: [3], tipo: TipoDeOrg.federacion, deQuien: DeQuien.mundo),
  OrgDeporte('jj.brasil', Deporte.jiujitsu, 'Brasileño CBJK', _i, _dep, 'Barueri', 'Brasil', -3, 7000, meses: [4], tipo: TipoDeOrg.federacion, deQuien: DeQuien.mundo, caracter: Caracter.tradicion),
  OrgDeporte('jj.slam', Deporte.jiujitsu, 'Grand Slam AJK', _i, _dep, 'Río de Janeiro', 'Brasil', -3, 10000, meses: [2, 9], tipo: TipoDeOrg.circuito, deQuien: DeQuien.mundo),
  OrgDeporte('jj.mundialpro', Deporte.jiujitsu, 'Mundial Profesional AJK', _m, _dep, 'Abu Dabi', 'Emiratos', 4, 35000, meses: [11], tipo: TipoDeOrg.circuito, deQuien: DeQuien.mundo, caracter: Caracter.estrellas),
  // Grappling
  OrgDeporte('gr.nacionalfed', Deporte.sinGi, 'Nacional de Grappling', _n, _abi, '', '', 0, 900, meses: [2, 6], tipo: TipoDeOrg.federacion, deQuien: DeQuien.pais),
  OrgDeporte('gr.continental', Deporte.sinGi, 'Clasificatorio Continental ADKC', _i, _sel, 'Varsovia', 'Polonia', 1, 9000, meses: [3, 10], tipo: TipoDeOrg.circuito, deQuien: DeQuien.continente),
  OrgDeporte('gr.sinkimono', Deporte.sinGi, 'Mundial IBJJK sin Kimono', _m, _dep, 'Las Vegas', 'EE.UU.', -8, 25000, meses: [12], tipo: TipoDeOrg.federacion, deQuien: DeQuien.mundo),
  OrgDeporte('gr.lucha', Deporte.sinGi, 'Mundial UWV de Grappling', _m, _dep, 'Novi Sad', 'Serbia', 1, 15000, meses: [10], tipo: TipoDeOrg.federacion, deQuien: DeQuien.mundo),
  OrgDeporte('gr.millon', Deporte.sinGi, 'CJY Invitational', _m, _taq, 'Las Vegas', 'EE.UU.', -8, 200000, meses: [7], deQuien: DeQuien.mundo, caracter: Caracter.espectaculo),
  // Lucha libre
  OrgDeporte('lb.memorial', Deporte.libre, 'Memorial Yarigan', _i, _dep, 'Krasnoyarsk', 'Rusia', 7, 6000, meses: [1], tipo: TipoDeOrg.circuito, deQuien: DeQuien.mundo, caracter: Caracter.tradicion),
  OrgDeporte('lb.copa', Deporte.libre, 'Copa del Mundo UWV de Lucha Libre', _m, _dep, 'Teherán', 'Irán', 3, 15000, meses: [12], tipo: TipoDeOrg.circuito, deQuien: DeQuien.mundo),
  // Grecorromana
  OrgDeporte('gc.clubes', Deporte.greco, 'Torneo de los Clubes', _l, _abi, '', '', 0, 120, meses: [2, 5, 10], tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('gc.memorial', Deporte.greco, 'Memorial Polyan', _i, _dep, 'Budapest', 'Hungría', 1, 5000, meses: [7], tipo: TipoDeOrg.circuito, deQuien: DeQuien.mundo, caracter: Caracter.tradicion),
  OrgDeporte('gc.copa', Deporte.greco, 'Copa del Mundo UWV de Grecorromana', _m, _dep, 'Bakú', 'Azerbaiyán', 4, 13000, meses: [11], tipo: TipoDeOrg.circuito, deQuien: DeQuien.mundo),
  // Judo
  OrgDeporte('jd.copa', Deporte.judo, 'Copa Continental EJK', _i, _abi, 'Praga', 'Chequia', 1, 1500, meses: [3, 7, 11], tipo: TipoDeOrg.circuito, deQuien: DeQuien.continente, caracter: Caracter.cantera),
  OrgDeporte('jd.maestros', Deporte.judo, 'Masters IJK', _m, _dep, 'Doha', 'Catar', 3, 15000, meses: [8], tipo: TipoDeOrg.circuito, deQuien: DeQuien.mundo, caracter: Caracter.estrellas),
  // Sambo
  OrgDeporte('sb.clubes', Deporte.sambo, 'Copa de los Clubes de Sambo', _l, _abi, '', '', 0, 100, meses: [3, 6, 12], tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('sb.continental', Deporte.sambo, 'Continental FIAZ de Sambo', _i, _sel, 'Limasol', 'Chipre', 2, 5000, meses: [4], tipo: TipoDeOrg.federacion, deQuien: DeQuien.continente),
  OrgDeporte('sb.copa', Deporte.sambo, 'Copa del Mundo FIAZ de Sambo', _m, _dep, 'Biskek', 'Kirguistán', 6, 9000, meses: [9], tipo: TipoDeOrg.circuito, deQuien: DeQuien.mundo),
  // Combat sambo
  OrgDeporte('cs.clubes', Deporte.combatSambo, 'Copa de los Clubes de Combat Sambo', _l, _abi, '', '', 0, 100, meses: [3, 6, 12], tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('cs.continental', Deporte.combatSambo, 'Continental FIAZ de Combat Sambo', _i, _sel, 'Limasol', 'Chipre', 2, 6000, meses: [4], tipo: TipoDeOrg.federacion, deQuien: DeQuien.continente),
  OrgDeporte('cs.copa', Deporte.combatSambo, 'Copa del Mundo FIAZ de Combat Sambo', _m, _dep, 'Biskek', 'Kirguistán', 6, 11000, meses: [9], tipo: TipoDeOrg.circuito, deQuien: DeQuien.mundo),
  // Karate
  OrgDeporte('kr.serie', Deporte.karate, 'Karate Serie A', _i, _abi, 'Salzburgo', 'Austria', 1, 1500, meses: [3, 7, 10], tipo: TipoDeOrg.circuito, deQuien: DeQuien.mundo, caracter: Caracter.cantera),
  OrgDeporte('kr.copa', Deporte.karate, 'Copa del Mundo WKV', _m, _dep, 'Tokio', 'Japón', 9, 10000, meses: [11], cada: 2, tipo: TipoDeOrg.circuito, deQuien: DeQuien.mundo),
  // Taekwondo
  OrgDeporte('tk.open', Deporte.taekwondo, 'Open Internacional WTK', _i, _abi, 'Ámsterdam', 'Países Bajos', 1, 1500, meses: [1, 3, 8, 11], tipo: TipoDeOrg.circuito, deQuien: DeQuien.mundo, caracter: Caracter.cantera),
  OrgDeporte('tk.slam', Deporte.taekwondo, 'Grand Slam WTK', _m, _dep, 'Wuxi', 'China', 8, 20000, meses: [12], tipo: TipoDeOrg.circuito, deQuien: DeQuien.mundo, caracter: Caracter.estrellas),
  // Boxeo amateur
  OrgDeporte('ba.balcanes', Deporte.boxeoAmateur, 'Torneo de los Balcanes', _i, _abi, 'Sofía', 'Bulgaria', 2, 1500, meses: [2, 8], tipo: TipoDeOrg.circuito, deQuien: DeQuien.mundo, caracter: Caracter.tradicion),
  OrgDeporte('ba.final', Deporte.boxeoAmateur, 'Final de la Copa World Boxeo', _m, _dep, 'Nueva Delhi', 'India', 5, 12000, meses: [12], tipo: TipoDeOrg.circuito, deQuien: DeQuien.mundo),
  // Muay thai amateur
  OrgDeporte('ma.clubes', Deporte.muayAmateur, 'Interclubes de Muay Thai', _l, _abi, '', '', 0, 60, meses: [3, 6, 11], tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('ma.copa', Deporte.muayAmateur, 'Copa del Mundo IFMO', _m, _dep, 'Kuala Lumpur', 'Malasia', 8, 7000, meses: [12], tipo: TipoDeOrg.circuito, deQuien: DeQuien.mundo),
  // Full contact
  OrgDeporte('fc.continental', Deporte.fullContact, 'Continental WAKU', _i, _sel, 'Atenas', 'Grecia', 2, 3000, meses: [11], cada: 2, tipo: TipoDeOrg.federacion, deQuien: DeQuien.continente),
  OrgDeporte('fc.open', Deporte.fullContact, 'Copa del Mundo WAKU', _m, _dep, 'Rímini', 'Italia', 1, 6000, meses: [6], tipo: TipoDeOrg.circuito, deQuien: DeQuien.mundo),
  // Lucha universitaria
  OrgDeporte('un.midlans', Deporte.universitaria, 'Torneo de Midlans', _r, _abi, 'Chicago', 'EE.UU.', -6, 0, meses: [12], tipo: TipoDeOrg.universidad, deQuien: DeQuien.mundo, caracter: Caracter.tradicion),
  // Solo sumisión
  OrgDeporte('ss.nacional', Deporte.soloSumision, 'Nacional sin Puntos', _n, _abi, '', '', 0, 900, meses: [4, 11], tipo: TipoDeOrg.federacion, deQuien: DeQuien.pais),
  OrgDeporte('ss.continental', Deporte.soloSumision, 'Continental sin Puntos', _i, _sel, 'Dublín', 'Irlanda', 0, 5000, meses: [6], tipo: TipoDeOrg.federacion, deQuien: DeQuien.continente),
  OrgDeporte('ss.mundial', Deporte.soloSumision, 'Mundial sin Puntos', _m, _sel, 'Austin', 'EE.UU.', -6, 25000, meses: [12], tipo: TipoDeOrg.federacion, deQuien: DeQuien.mundo),
  // Combat jiu-jitsu
  OrgDeporte('cj.nacional', Deporte.combateDeSuelo, 'Nacional de Combat Jiu-Jitsu', _n, _abi, '', '', 0, 700, meses: [5, 12], tipo: TipoDeOrg.federacion, deQuien: DeQuien.pais),
  OrgDeporte('cj.continental', Deporte.combateDeSuelo, 'Continental CJK', _i, _sel, 'Cancún', 'México', -5, 6000, meses: [8], tipo: TipoDeOrg.federacion, deQuien: DeQuien.continente),

  // Las que han crecido en los últimos años
  OrgDeporte('gr.ufa', Deporte.sinGi, 'UFA BJJ', _m, _dep, 'Las Vegas', 'EE.UU.', -8, 90000, meses: [1, 3, 4, 6, 8, 10, 12], caracter: Caracter.estrellas),
  OrgDeporte('gr.oni', Deporte.sinGi, 'ONI Grappling', _m, _dep, 'Singapur', 'Singapur', 8, 80000, meses: [2, 5, 7, 11], caracter: Caracter.espectaculo),
  OrgDeporte('gr.estrellas', Deporte.sinGi, 'BJJ Starz', _i, _taq, 'São Paulo', 'Brasil', -3, 25000, meses: [2, 4, 6, 9, 11], caracter: Caracter.espectaculo),
  OrgDeporte('bx.zufa', Deporte.boxeo, 'Zufa Boxing', _i, _taq, 'Las Vegas', 'EE.UU.', -8, 80000, caracter: Caracter.espectaculo),
  OrgDeporte('bx.reyes', Deporte.boxeo, 'Premier Boxing Champs', _i, _dep, 'Las Vegas', 'EE.UU.', -8, 90000, caracter: Caracter.estrellas),
  OrgDeporte('kb.krash', Deporte.kickboxing, 'Krash', _n, _dep, 'Tokio', 'Japón', 9, 8000, caracter: Caracter.cantera),
  OrgDeporte('sg.trueno', Deporte.sinGuantes, 'Gromada', _i, _taq, 'Varsovia', 'Polonia', 1, 13000, caracter: Caracter.espectaculo),
  OrgDeporte('sg.patio', Deporte.sinGuantes, 'Top Dogs', _i, _dep, 'Moscú', 'Rusia', 3, 12000, caracter: Caracter.espectaculo),
  // Para no parar de competir: un abierto cada mes y, donde se hace de verdad,
  // veladas de un combate suelto.
  OrgDeporte('sd.comarcal', Deporte.sanda, 'Open Comarcal de Sanda', _l, _abi, '', '', 0, 60, meses: _todoElAno, tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('bj.comarcal', Deporte.jiujitsu, 'Open Comarcal de Jiu-jitsu', _l, _abi, '', '', 0, 60, meses: _todoElAno, tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('gr.comarcal', Deporte.sinGi, 'Open Comarcal de Grappling', _l, _abi, '', '', 0, 60, meses: _todoElAno, tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('lb.comarcal', Deporte.libre, 'Open Comarcal de Lucha Libre', _l, _abi, '', '', 0, 60, meses: _todoElAno, tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('gc.comarcal', Deporte.greco, 'Open Comarcal de Grecorromana', _l, _abi, '', '', 0, 60, meses: _todoElAno, tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('ju.comarcal', Deporte.judo, 'Open Comarcal de Judo', _l, _abi, '', '', 0, 60, meses: _todoElAno, tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('sb.comarcal', Deporte.sambo, 'Open Comarcal de Sambo', _l, _abi, '', '', 0, 60, meses: _todoElAno, tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('cs.comarcal', Deporte.combatSambo, 'Open Comarcal de Combat Sambo', _l, _abi, '', '', 0, 60, meses: _todoElAno, tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('ka.comarcal', Deporte.karate, 'Open Comarcal de Kárate', _l, _abi, '', '', 0, 60, meses: _todoElAno, tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('tk.comarcal', Deporte.taekwondo, 'Open Comarcal de Taekwondo', _l, _abi, '', '', 0, 60, meses: _todoElAno, tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('ba.comarcal', Deporte.boxeoAmateur, 'Open Comarcal de Boxeo', _l, _abi, '', '', 0, 60, meses: _todoElAno, tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('ma.comarcal', Deporte.muayAmateur, 'Open Comarcal de Muay Thai', _l, _abi, '', '', 0, 60, meses: _todoElAno, tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('fc.comarcal', Deporte.fullContact, 'Open Comarcal de Full Contact', _l, _abi, '', '', 0, 60, meses: _todoElAno, tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('ss.comarcal', Deporte.soloSumision, 'Open Comarcal de Sumisión', _l, _abi, '', '', 0, 60, meses: _todoElAno, tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('cd.comarcal', Deporte.combateDeSuelo, 'Open Comarcal de Combate de Suelo', _l, _abi, '', '', 0, 60, meses: _todoElAno, tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('ba.velada', Deporte.boxeoAmateur, 'Veladas de Clubes de Boxeo', _l, _abi, '', '', 0, 80, tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('ma.velada', Deporte.muayAmateur, 'Veladas de Clubes de Muay Thai', _l, _abi, '', '', 0, 80, tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('fc.velada', Deporte.fullContact, 'Veladas de Clubes de Full Contact', _l, _abi, '', '', 0, 80, tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('sd.velada', Deporte.sanda, 'Veladas de Clubes de Sanda', _l, _abi, '', '', 0, 80, tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('bj.velada', Deporte.jiujitsu, 'Superpeleas de Academias', _l, _abi, '', '', 0, 80, tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('gr.velada', Deporte.sinGi, 'Superpeleas sin Kimono', _l, _abi, '', '', 0, 80, tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  // Pelea callejera
  OrgDeporte('cl.barrio', Deporte.callejera, 'Quedadas de Barrio', _l, _abi, '', '', 0, 100, tipo: TipoDeOrg.abierto, deQuien: DeQuien.pais),
  OrgDeporte('cl.nave', Deporte.callejera, 'La Nave', _r, _abi, '', '', 0, 700, tipo: TipoDeOrg.abierto, caracter: Caracter.espectaculo),
  OrgDeporte('cl.kots', Deporte.callejera, 'K.O.T.S.', _i, _dep, 'Gotemburgo', 'Suecia', 1, 9000, caracter: Caracter.espectaculo),
  OrgDeporte('cl.nacional', Deporte.callejera, 'Cinturón Callejero Nacional', _n, _dep, '', '', 0, 2500, tipo: TipoDeOrg.organismo, deQuien: DeQuien.pais),
  OrgDeporte('cl.continental', Deporte.callejera, 'Continental sin Jaula', _i, _dep, 'Varsovia', 'Polonia', 1, 8000, tipo: TipoDeOrg.organismo, deQuien: DeQuien.continente),
  OrgDeporte('cl.mundial', Deporte.callejera, 'Mundial de la Calle', _m, _dep, 'Gotemburgo', 'Suecia', 1, 30000, tipo: TipoDeOrg.organismo, deQuien: DeQuien.mundo, caracter: Caracter.tradicion),
];

final Map<String, OrgDeporte> _porClave = {for (final o in kOrgsDeDeporte) o.clave: o};
OrgDeporte? orgDeDeporte(String clave) => _porClave[clave];
List<OrgDeporte> orgsDe(Deporte d) => [for (final o in kOrgsDeDeporte) if (o.deporte == d) o];

/// Las de abajo: un podio en cualquiera de ellas sirve para que te seleccionen.
/// La primera, la de la federación.
List<OrgDeporte> escalonesDeAbajo(OrgDeporte o) {
  final l = [for (final x in orgsDe(o.deporte)) if (x.nivel.index < o.nivel.index && x.criterio != Acceso.taquilla) x];
  if (l.isEmpty) return l;
  final int arriba = l.map((x) => x.nivel.index).reduce((a, b) => a > b ? a : b);
  l.removeWhere((x) => x.nivel.index < arriba);
  return [for (final x in l) if (x.tipo == TipoDeOrg.federacion) x, for (final x in l) if (x.tipo != TipoDeOrg.federacion) x];
}

/// La de abajo: de donde hay que venir para que te seleccionen.
OrgDeporte? escalonDeAbajo(OrgDeporte o) => escalonesDeAbajo(o).firstOrNull;

/// Los Juegos: cada cuatro años, en verano, y solo en los olímpicos.
const String kLosJuegos = 'Los Juegos';
const int kMesDeLosJuegos = 7;
bool hayJuegos(int ano) => ano >= 2028 && ano % 4 == 0;

/// Cómo se llama cada habilidad en cada deporte: un judoca no «derriba»,
/// proyecta, y en el tatami nadie habla de clinch.
const Map<String, String> _deAgarre = {kClinch: 'Agarre', kDefClinch: 'Def. agarre'};
const Map<Deporte, Map<String, String>> _nombresPorDeporte = {
  Deporte.judo: {kClinch: 'Agarre', kDefClinch: 'Def. agarre', kDerribo: 'Proyecciones', kSprawl: 'Def. proyecciones'},
  Deporte.sambo: _deAgarre,
  Deporte.libre: _deAgarre,
  Deporte.greco: _deAgarre,
  Deporte.universitaria: _deAgarre,
  Deporte.jiujitsu: _deAgarre,
  Deporte.sinGi: _deAgarre,
  Deporte.soloSumision: _deAgarre,
  Deporte.combateDeSuelo: _deAgarre,
  Deporte.karate: {kClinch: 'Agarre', kDefClinch: 'Def. agarre', kDerribo: 'Barridos', kSprawl: 'Def. barridos'},
  Deporte.taekwondo: {kClinch: 'Agarre', kDefClinch: 'Def. agarre'},
};

/// El nombre de la habilidad [k] para quien vive de [d] (null, la jaula).
String nombreDeHabilidadEn(String k, Deporte? d) => _nombresPorDeporte[d]?[k] ?? kSubSkillNames[k] ?? k;
