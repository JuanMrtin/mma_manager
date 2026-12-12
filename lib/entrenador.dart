// La carrera de entrenador. Al colgar los guantes no se acaba todo: puedes
// quedarte en el gimnasio y llevar a otro. El pupilo pasa a ser el peleador
// de la partida (entrena, firma, pelea, negocia: todo el juego vale igual), y
// encima está lo que pone el entrenador:
//
//  · Su especialidad. Lo que mejor hacías es lo que mejor enseñas: un
//    pegador sube el golpeo de su pupilo más deprisa que un luchador, y al
//    revés. La experiencia como entrenador suma.
//  · La esquina. Vas tú: cuanto más sabías de pelear y más peleas llevas de
//    entrenador, mejor curas, mejor lees y mejor recuperas al tuyo.
//  · La confianza. Sube con las victorias y cae con las derrotas y el
//    sobreentrenamiento. Si se hunde, el pupilo se plantea irse.
//  · El establo. Tus compañeros de gimnasio son tu equipo: mejoran contigo y
//    sus cinturones cuentan como tuyos.
//  · El legado. Pupilos, victorias, campeones y premios de entrenador del año.
//
// Sin interfaz (test/entrenador_test.dart).
import 'dart:math';

import 'fighter.dart';
import 'firma.dart';
import 'shop.dart' show Cornerman;
import 'world_sim.dart' show nivelDe;

/// Lo que un entrenador aprende con los años. Cada nivel da un punto para
/// elegir uno; son las habilidades pasivas del entrenador.
enum MetodoEntrenador {
  lecturaDeRivales,
  gestionDelPeso,
  preparacionFisica,
  psicologia,
  esquinaDeElite,
  disciplina,
  ojeador,
  motivador,
}

String nombreDelMetodo(MetodoEntrenador m) => switch (m) {
      MetodoEntrenador.lecturaDeRivales => 'Lectura de rivales',
      MetodoEntrenador.gestionDelPeso => 'Gestión del peso',
      MetodoEntrenador.preparacionFisica => 'Preparación física',
      MetodoEntrenador.psicologia => 'Psicología',
      MetodoEntrenador.esquinaDeElite => 'Esquina de élite',
      MetodoEntrenador.disciplina => 'Disciplina',
      MetodoEntrenador.ojeador => 'Ojeador',
      MetodoEntrenador.motivador => 'Motivador',
    };

String descripcionDelMetodo(MetodoEntrenador m) => switch (m) {
      MetodoEntrenador.lecturaDeRivales => 'El plan de pelea rinde la mitad más.',
      MetodoEntrenador.gestionDelPeso => 'La dieta del campamento se cumple mejor y el corte cuesta menos.',
      MetodoEntrenador.preparacionFisica => 'Se recupera antes la fatiga y hay menos lesiones entrenando.',
      MetodoEntrenador.psicologia => 'Las dudas se van el doble de rápido y las derrotas duelen menos en la confianza.',
      MetodoEntrenador.esquinaDeElite => 'Entre asaltos curas y recuperas mucho más.',
      MetodoEntrenador.disciplina => 'El pupilo hace más caso a lo que le dices en la pelea.',
      MetodoEntrenador.ojeador => 'Te llegan mejores promesas y cabe más gente en tu establo.',
      MetodoEntrenador.motivador => 'Las victorias suben más la confianza y la moral.',
    };

/// El carácter de un pupilo, por su disciplina y su carisma.
String caracterDe(Fighter f) {
  if (f.discipline < 50) return 'Rebelde';
  if (f.discipline >= 75) return 'Disciplinado';
  if (f.charisma >= 80) return 'Showman';
  return 'Trabajador';
}

/// Lo que dice el carácter, para la ficha.
String explicacionDelCaracter(String c) => switch (c) {
      'Rebelde' => 'Hace menos caso y su confianza sube y baja más que la de nadie.',
      'Disciplinado' => 'Hace caso y su confianza es estable.',
      'Showman' => 'Le gusta el foco: más seguidores, y le cuesta callarse en el cara a cara.',
      _ => 'Trabaja y no da problemas.',
    };

/// Experiencia que hace falta para cada nivel (el 1 es el de partida).
const List<int> kNivelesDeEntrenador = [0, 4, 10, 18, 28, 40, 55, 75];

/// Un pupilo que ya no está contigo.
class RegistroPupilo {
  final String nombre;
  final int desde;
  final int hasta;
  final int victorias;
  final int derrotas;
  final int titulos;

  /// Por qué acabó: "se retiró", "se fue", "le dejaste ir".
  final String fin;

  const RegistroPupilo({
    required this.nombre,
    required this.desde,
    required this.hasta,
    required this.victorias,
    required this.derrotas,
    required this.titulos,
    required this.fin,
  });

  Map<String, dynamic> toJson() =>
      {'n': nombre, 'd': desde, 'h': hasta, 'v': victorias, 'l': derrotas, 't': titulos, 'f': fin};

  static RegistroPupilo fromJson(Map raw) => RegistroPupilo(
        nombre: raw['n'] as String? ?? '',
        desde: (raw['d'] as num?)?.toInt() ?? 0,
        hasta: (raw['h'] as num?)?.toInt() ?? 0,
        victorias: (raw['v'] as num?)?.toInt() ?? 0,
        derrotas: (raw['l'] as num?)?.toInt() ?? 0,
        titulos: (raw['t'] as num?)?.toInt() ?? 0,
        fin: raw['f'] as String? ?? '',
      );
}

class CarreraDeEntrenador {
  /// Quién eres: el peleador que fuiste, con sus números.
  final String nombre;
  final String apodo;
  int edad;
  final int golpeo, lucha, sumisiones, cardio, carisma;

  /// La visión de pelea: crece con lo que aprendes de otros (leyendas).
  int vision;

  /// Su récord y sus cinturones como peleador, para la ficha.
  final String recordComoPeleador;
  final int titulosComoPeleador;

  final int anoInicio;

  /// Peleas de tus pupilos mientras los entrenabas.
  int victorias = 0;
  int derrotas = 0;

  /// Quién ganó un cinturón contigo (pupilos y gente de tu establo).
  final Set<String> campeones;

  /// Años en que fuiste entrenador del año.
  final List<int> premios;

  /// Los pupilos de antes.
  final List<RegistroPupilo> historial;

  /// El pupilo de ahora y desde cuándo.
  String pupilo;
  int pupiloDesde;

  /// Récord del pupilo cuando llegó, para contar solo lo que hizo contigo.
  int victoriasAlLlegar;
  int derrotasAlLlegar;

  /// Títulos del pupilo cuando llegó.
  int titulosAlLlegar;

  /// La confianza del pupilo en ti, de 0 a 100.
  int confianza;

  /// El pupilo se ha ido o se ha retirado: toca elegir otro.
  bool sinPupilo;

  /// Los métodos que has aprendido.
  final Set<MetodoEntrenador> metodos;

  /// El último nivel que se anunció, para avisar al subir.
  int nivelAnunciado;

  /// Has colgado la pizarra por la edad: ya no entrenas a nadie.
  bool retirado;

  /// Lo que te paga de más un gimnasio que te ha fichado.
  int sueldoExtra;

  /// Objetivos de temporada de tus pupilos cumplidos (lib/objetivos.dart).
  int objetivosCumplidos;

  /// Peleas de la gente de tu establo mientras entrenaba contigo.
  int victoriasDelEstablo;
  int derrotasDelEstablo;

  /// Tu escuela: pupilos que se retiraron contigo y ahora entrenan a otros.
  final List<String> escuela;

  /// Seminarios dados: un poco de oficio cada tres.
  int seminarios;

  /// Su golpe de firma de cuando peleaba (lib/firma.dart): sus pupilos la
  /// aprenden antes. Null si no la tuvo.
  String? firma;

  CarreraDeEntrenador({
    required this.nombre,
    required this.apodo,
    required this.edad,
    required this.golpeo,
    required this.lucha,
    required this.sumisiones,
    required this.cardio,
    required this.vision,
    required this.carisma,
    required this.recordComoPeleador,
    required this.titulosComoPeleador,
    required this.anoInicio,
    this.victorias = 0,
    this.derrotas = 0,
    Set<String>? campeones,
    List<int>? premios,
    List<RegistroPupilo>? historial,
    this.pupilo = '',
    this.pupiloDesde = 0,
    this.victoriasAlLlegar = 0,
    this.derrotasAlLlegar = 0,
    this.titulosAlLlegar = 0,
    this.confianza = 60,
    this.sinPupilo = false,
    Set<MetodoEntrenador>? metodos,
    this.nivelAnunciado = 1,
    this.retirado = false,
    this.sueldoExtra = 0,
    this.objetivosCumplidos = 0,
    this.victoriasDelEstablo = 0,
    this.derrotasDelEstablo = 0,
    List<String>? escuela,
    this.seminarios = 0,
    this.firma,
  })  : metodos = metodos ?? {},
        escuela = escuela ?? [],
        campeones = campeones ?? {},
        premios = premios ?? [],
        historial = historial ?? [];

  /// El peleador que fuiste, convertido en entrenador.
  factory CarreraDeEntrenador.desde(Fighter f, int ano) => CarreraDeEntrenador(
        nombre: f.name,
        apodo: f.nickname,
        edad: f.age,
        golpeo: f.striking,
        lucha: max(f.grappling, f.takedownDefense),
        sumisiones: f.submissions,
        cardio: f.cardio,
        vision: f.fightIq,
        carisma: f.charisma,
        recordComoPeleador: '${f.wins}-${f.losses}-${f.draws}',
        titulosComoPeleador: f.titleWins,
        anoInicio: ano,
        firma: firmaDe(f)?.name,
      );

  /// Peleas dirigidas: lo que da oficio.
  int get peleasDirigidas => victorias + derrotas;

  /// La experiencia: peleas dirigidas, campeones, premios, pupilos, objetivos
  /// cumplidos y las victorias de tu establo (una de cada dos).
  int get experiencia =>
      peleasDirigidas +
      campeones.length * 6 +
      premios.length * 4 +
      historial.length * 2 +
      objetivosCumplidos * 2 +
      victoriasDelEstablo ~/ 2 +
      escuela.length * 3 +
      seminarios ~/ 3;

  /// El nivel, de 1 a 8.
  int get nivel {
    int n = 1;
    for (int i = 1; i < kNivelesDeEntrenador.length; i++) {
      if (experiencia >= kNivelesDeEntrenador[i]) n = i + 1;
    }
    return n;
  }

  /// La experiencia que falta para el siguiente nivel, o null en el máximo.
  int? get faltaParaSubir => nivel >= kNivelesDeEntrenador.length ? null : kNivelesDeEntrenador[nivel] - experiencia;

  /// Métodos por elegir.
  int get puntosLibres => max(0, nivel - 1 - metodos.length);

  bool tiene(MetodoEntrenador m) => metodos.contains(m);

  /// Cómo se te conoce.
  String get rango => nivel >= 7
      ? 'Maestro'
      : nivel >= 5
          ? 'Entrenador jefe'
          : nivel >= 3
              ? 'Entrenador'
              : 'Ayudante';

  /// Cuánta gente cabe en tu establo.
  int get capacidadDelEstablo => (2 + nivel ~/ 2 + (tiene(MetodoEntrenador.ojeador) ? 2 : 0)).clamp(2, 8);

  /// Lo que el pupilo hace caso en la pelea, de 0,35 a 1: la confianza, su
  /// disciplina y tu método.
  double obediencia(Fighter pupilo) => (0.55 +
          confianza / 250 +
          (pupilo.discipline - 60) / 200 +
          (tiene(MetodoEntrenador.disciplina) ? 0.15 : 0) -
          (caracterDe(pupilo) == 'Rebelde' ? 0.08 : 0))
      .clamp(0.35, 1.0);

  /// Lo que sabes de enseñar, de 0 a 1: viene con las peleas dirigidas y con
  /// los campeones que has hecho.
  double get oficio => ((peleasDirigidas / 40) + campeones.length * 0.1).clamp(0.0, 1.0);

  /// Lo que mejor hacías, que es lo que mejor enseñas.
  String get especialidad {
    final Map<String, int> m = {'Golpeo': golpeo, 'Lucha': lucha, 'Sumisiones': sumisiones, 'Preparación física': cardio};
    return (m.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
  }

  /// Lo que sabe de cada categoría de habilidades (`kSubSkillsByCategory`).
  int _saber(String categoria) => switch (categoria) {
        'striking' => golpeo,
        'grappling' => lucha,
        'submissions' => sumisiones,
        _ => ((lucha + vision) / 2).round(),
      };

  /// Cuánto más rinde entrenar [clave] contigo: de ×1 (no sabes de eso) a
  /// ×1,35 (eras de los mejores) más hasta un 10% de oficio.
  double bonusPara(String? clave) {
    double base = 1.0;
    if (clave != null) {
      for (final e in kSubSkillsByCategory.entries) {
        if (e.value.contains(clave)) {
          base += ((_saber(e.key) - 60) / 100).clamp(0.0, 0.35);
          break;
        }
      }
    } else {
      base += ((vision - 60) / 200).clamp(0.0, 0.15);
    }
    return base + oficio * 0.10;
  }

  /// Tú en la esquina: curas y recuperas según lo que sabías de pelear y lo
  /// que has dirigido.
  Cornerman get esquina {
    final int extra = tiene(MetodoEntrenador.esquinaDeElite) ? 6 : 0;
    final int cura = (6 + (vision - 60) * 0.3 + oficio * 12 + extra).round().clamp(4, 34);
    final int aire = (6 + (cardio - 60) * 0.3 + oficio * 15 + extra).round().clamp(4, 38);
    return Cornerman('$nombre (tú)', 'Tu entrenador en la esquina.', 0, cura, aire);
  }

  /// La confianza tras una pelea del pupilo.
  void trasPelea({required bool gano, required bool empate, required bool ko, required bool titulo}) {
    if (empate) return;
    if (gano) {
      victorias++;
      final double k = tiene(MetodoEntrenador.motivador) ? 1.5 : 1.0;
      confianza = (confianza + ((titulo ? 12 : 6) * k).round()).clamp(0, 100);
    } else {
      derrotas++;
      final double k = tiene(MetodoEntrenador.psicologia) ? 0.7 : 1.0;
      confianza = (confianza - ((ko ? 12 : 8) * k).round()).clamp(0, 100);
    }
  }

  Map<String, dynamic> toJson() => {
        'nombre': nombre, 'apodo': apodo, 'edad': edad, 'golpeo': golpeo, 'lucha': lucha,
        'sumisiones': sumisiones, 'cardio': cardio, 'vision': vision, 'carisma': carisma,
        'record': recordComoPeleador, 'titulosPeleador': titulosComoPeleador, 'inicio': anoInicio,
        'v': victorias, 'l': derrotas, 'campeones': campeones.toList(), 'premios': premios,
        'historial': [for (final h in historial) h.toJson()], 'pupilo': pupilo, 'pupiloDesde': pupiloDesde,
        'vAlLlegar': victoriasAlLlegar, 'lAlLlegar': derrotasAlLlegar, 'tAlLlegar': titulosAlLlegar,
        'confianza': confianza, 'sinPupilo': sinPupilo,
        'metodos': [for (final m in metodos) m.index], 'nivelAnunciado': nivelAnunciado,
        'retirado': retirado, 'sueldoExtra': sueldoExtra,
        'obj': objetivosCumplidos, 'vEst': victoriasDelEstablo, 'lEst': derrotasDelEstablo,
        'escuela': escuela, 'seminarios': seminarios,
        if (firma != null) 'firma': firma,
      };

  static CarreraDeEntrenador? fromJson(Object? raw) {
    if (raw is! Map) return null;
    int i(String k, [int d = 0]) => (raw[k] as num?)?.toInt() ?? d;
    return CarreraDeEntrenador(
      nombre: raw['nombre'] as String? ?? '',
      apodo: raw['apodo'] as String? ?? '',
      edad: i('edad', 40),
      golpeo: i('golpeo', 60),
      lucha: i('lucha', 60),
      sumisiones: i('sumisiones', 60),
      cardio: i('cardio', 60),
      vision: i('vision', 60),
      carisma: i('carisma', 60),
      recordComoPeleador: raw['record'] as String? ?? '',
      titulosComoPeleador: i('titulosPeleador'),
      anoInicio: i('inicio', 2026),
      victorias: i('v'),
      derrotas: i('l'),
      campeones: {for (final c in (raw['campeones'] as List? ?? const [])) '$c'},
      premios: [for (final p in (raw['premios'] as List? ?? const [])) (p as num).toInt()],
      historial: [
        for (final h in (raw['historial'] as List? ?? const []))
          if (h is Map) RegistroPupilo.fromJson(h),
      ],
      pupilo: raw['pupilo'] as String? ?? '',
      pupiloDesde: i('pupiloDesde'),
      victoriasAlLlegar: i('vAlLlegar'),
      derrotasAlLlegar: i('lAlLlegar'),
      titulosAlLlegar: i('tAlLlegar'),
      confianza: i('confianza', 60),
      sinPupilo: raw['sinPupilo'] == true,
      metodos: {
        for (final x in (raw['metodos'] as List? ?? const []))
          if (x is num && x >= 0 && x < MetodoEntrenador.values.length) MetodoEntrenador.values[x.toInt()],
      },
      nivelAnunciado: i('nivelAnunciado', 1),
      retirado: raw['retirado'] == true,
      sueldoExtra: i('sueldoExtra'),
      objetivosCumplidos: i('obj'),
      victoriasDelEstablo: i('vEst'),
      derrotasDelEstablo: i('lEst'),
      escuela: [for (final x in (raw['escuela'] as List? ?? const [])) '$x'],
      firma: raw['firma'] as String?,
      seminarios: i('seminarios'),
    );
  }
}

/// Promesas que podrían venir a entrenar contigo: jóvenes, con pocas peleas
/// profesionales y con techo. Primero las de tu país, luego las demás.
List<Fighter> candidatosAPupilo(List<Fighter> mundo, {required String Function(Fighter) paisDe,
    required String miPais, required Random rng, int cuantos = 5, int nivel = 1, bool ojeador = false,
    Set<String> fuera = const {}}) {
  final List<Fighter> jovenes = [
    for (final f in mundo)
      if (f.age >= 18 && f.age <= 24 && f.wins + f.losses + f.draws >= 1 && f.wins + f.losses + f.draws <= 8 &&
          f.rank != 0 && !fuera.contains(f.name))
        f,
  ]..sort((a, b) => b.potentialCap.compareTo(a.potentialCap));
  // A un entrenador con nombre le buscan las mejores promesas; a uno nuevo,
  // las que quedan. El ojeador las encuentra antes que nadie.
  final int salto = ((8 - nivel) * 15 - (ojeador ? 40 : 0)).clamp(0, 120);
  if (jovenes.length > salto + cuantos * 4) jovenes.removeRange(0, salto);
  final List<Fighter> mios = [for (final f in jovenes.take(200)) if (paisDe(f) == miPais) f]..shuffle(rng);
  final List<Fighter> otros = [for (final f in jovenes.take(120)) if (paisDe(f) != miPais) f]..shuffle(rng);
  // Ordenados por lo que se ve (su nivel de hoy), no por su techo: el techo
  // no se sabe (lib/techo.dart).
  return [...mios.take(cuantos - 2), ...otros.take(cuantos)].take(cuantos).toList()
    ..sort((a, b) => b.mediaGeneral.compareTo(a.mediaGeneral));
}

/// Cómo mejora un compañero del establo en un año contigo: puntos de stats.
int mejoraDelEstablo(CarreraDeEntrenador e, Fighter f, Random rng) {
  final double margen = (e.oficio * 2 + ((max(e.golpeo, e.lucha) - 70) / 15)).clamp(0.0, 3.0);
  return nivelDe(f) >= 85 ? 0 : (margen + rng.nextDouble()).floor();
}

// ========================================================================
// --- LA CARRERA DE ENTRENADOR LIBRE ---
// ========================================================================
// Desbloqueada la primera vez que alguien se hace entrenador al acabar su
// carrera (AppPrefs.modoEntrenador), se puede empezar de entrenador desde
// cero: quién fuiste y qué enseñas mejor.

/// Lo que fuiste antes de entrenar.
enum PasadoDeEntrenador { campeon, veterano, regional, estudioso }

String nombreDelPasado(PasadoDeEntrenador p) => switch (p) {
      PasadoDeEntrenador.campeon => 'Ex campeón',
      PasadoDeEntrenador.veterano => 'Veterano de la élite',
      PasadoDeEntrenador.regional => 'Peleador regional',
      PasadoDeEntrenador.estudioso => 'Nunca peleaste',
    };

String descripcionDelPasado(PasadoDeEntrenador p) => switch (p) {
      PasadoDeEntrenador.campeon =>
        'Dos cinturones y un nombre: los pupilos se fían antes de ti y sabes mucho de todo.',
      PasadoDeEntrenador.veterano => 'Años en las grandes sin llegar al título. Oficio de sobra.',
      PasadoDeEntrenador.regional => 'Peleaste en ligas pequeñas. Empiezas desde abajo, como tus pupilos.',
      PasadoDeEntrenador.estudioso =>
        'No subiste a la jaula, pero lo has visto todo en vídeo: tu lectura de la pelea es la mejor.',
    };

/// Lo que enseñas mejor: la clave de `especialidad` sube diez puntos.
const Map<String, String> kEspecialidadesDeEntrenador = {
  'golpeo': 'Golpeo',
  'lucha': 'Lucha',
  'sumisiones': 'Sumisiones',
  'cardio': 'Preparación física',
};

/// Un entrenador que empieza de cero, sin carrera de peleador jugada.
CarreraDeEntrenador entrenadorLibre({
  required String nombre,
  String apodo = '',
  required int edad,
  required PasadoDeEntrenador pasado,
  required String especialidad,
  required int ano,
}) {
  final (int base, String record, int titulos, int carisma) = switch (pasado) {
    PasadoDeEntrenador.campeon => (84, '24-4-0', 2, 78),
    PasadoDeEntrenador.veterano => (77, '17-8-0', 0, 68),
    PasadoDeEntrenador.regional => (69, '9-6-0', 0, 60),
    PasadoDeEntrenador.estudioso => (58, '0-0-0', 0, 64),
  };
  int de(String clave) => (base + (especialidad == clave ? 10 : 0)).clamp(40, 95);
  return CarreraDeEntrenador(
    nombre: nombre,
    apodo: apodo,
    edad: edad,
    golpeo: de('golpeo'),
    lucha: de('lucha'),
    sumisiones: de('sumisiones'),
    cardio: de('cardio'),
    vision: pasado == PasadoDeEntrenador.estudioso ? 90 : (base + 2).clamp(40, 95),
    carisma: carisma,
    recordComoPeleador: record,
    titulosComoPeleador: titulos,
    anoInicio: ano,
    sinPupilo: true,
  );
}

/// "Golpeo", "Lucha"... lo que mejor enseña [e].
String nombreDeEspecialidadDe(CarreraDeEntrenador e) => e.especialidad;

/// La confianza con la que llega un pupilo nuevo: más si fuiste campeón o
/// tienes carisma.
int confianzaInicialCon(CarreraDeEntrenador e) =>
    (55 + e.titulosComoPeleador * 4 + (e.carisma - 60) ~/ 4 + e.campeones.length * 2).clamp(50, 75);
