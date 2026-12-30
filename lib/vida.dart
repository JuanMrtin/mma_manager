// La vida fuera de la jaula: alguien con quien compartirla, la casa, la boda,
// un hijo, y lo que cuesta mantener todo eso con una vida de campamentos.
// Avanza por etapas, siempre con una decisión del jugador, y se nota en la
// moral, en el dinero y en algún momento clave (el hijo que nace la semana
// de la pelea).
//
// Los nombres de las parejas son inventados.
//
// Sin interfaz (test/tanda9_test.dart).
import 'dart:math';

enum EstadoSentimental { soltero, saliendo, pareja, casado }

String nombreDelEstado(EstadoSentimental e) => switch (e) {
      EstadoSentimental.soltero => 'Sin pareja',
      EstadoSentimental.saliendo => 'Conociéndoos',
      EstadoSentimental.pareja => 'Vivís juntos',
      EstadoSentimental.casado => 'Casados',
    };

/// Con qué papeles os casasteis (lib/separacion.dart).
enum Regimen { gananciales, separacion }

/// Con quién vive un hijo cuando os separáis.
enum Custodia { compartida, conSuMadre }

/// Lo que se fía de ti alguien a quien no le has dado motivos para lo contrario.
const int kConfianzaDeSiempre = 60;

class Vida {
  EstadoSentimental estado;
  String pareja;
  int hijos;

  /// Meses en la etapa actual.
  int meses;

  /// Meses que faltan para que nazca un hijo (0 si no viene ninguno).
  int bebeEnCamino;

  /// Lo que pesa la carrera en casa, de 0 a 100: campamentos, viajes, cansancio.
  int tension;

  /// El año en que nació cada hijo, en orden. En las partidas de antes no se
  /// apuntaba: se supone que nacieron el año en que se cargan.
  List<int> nacimientos;

  /// Los hijos que ya han cumplido 18 y han decidido si pelean.
  int hijosMayores;

  Regimen regimen;

  /// Lo que tenías el día de la boda. Null en quien se casó antes de apuntarlo.
  int? alCasarse;

  /// Lo que se fía de ti, de 0 a 100. Aparte de la tensión: la tensión baja en
  /// una semana tranquila; esto se gana despacio y se pierde de golpe.
  int confianza;

  /// Los hijos que ya tenías cuando empezasteis: si os separáis, no son suyos.
  int hijosDeAntes;

  /// Con separación de bienes, el mes desde el que lleva la casa sin sueldo (0:
  /// tiene lo suyo) y lo que ya se le debía por ello cuando volvió a trabajar.
  int enCasaDesde;
  int porLaCasa;

  /// Lo que ya era suyo cuando firmasteis la separación de bienes estando casados.
  int deElla;

  /// La última pareja con la que lo dejaste.
  String ex;

  /// Los hijos que no viven contigo toda la semana, por su puesto en
  /// [nacimientos]; lo que pagas por ellos al mes y el mes en que se revisó.
  Map<int, Custodia> custodia;
  int manutencion;
  int revisada;

  /// El último mes en que tuviste cada gesto con tu pareja (lib/tu_gente.dart).
  Map<String, int> gestos;

  Vida({
    this.estado = EstadoSentimental.soltero,
    this.pareja = '',
    this.hijos = 0,
    this.meses = 0,
    this.bebeEnCamino = 0,
    this.tension = 0,
    List<int>? nacimientos,
    this.hijosMayores = 0,
    this.regimen = Regimen.gananciales,
    this.alCasarse,
    this.deElla = 0,
    this.confianza = kConfianzaDeSiempre,
    this.hijosDeAntes = 0,
    this.enCasaDesde = 0,
    this.porLaCasa = 0,
    this.ex = '',
    Map<int, Custodia>? custodia,
    this.manutencion = 0,
    this.revisada = 0,
    Map<String, int>? gestos,
  })  : nacimientos = nacimientos ?? [],
        custodia = custodia ?? {},
        gestos = gestos ?? {};

  bool get conPareja => estado != EstadoSentimental.soltero;

  Map<String, dynamic> toJson() => {
        'e': estado.index, 'p': pareja, 'h': hijos, 'm': meses, 'b': bebeEnCamino, 't': tension, 'n': nacimientos, 'hm': hijosMayores,
        if (regimen != Regimen.gananciales) 'r': regimen.index,
        'ac': ?alCasarse,
        if (deElla > 0) 'de': deElla,
        if (confianza != kConfianzaDeSiempre) 'cf': confianza,
        if (hijosDeAntes > 0) 'ha': hijosDeAntes,
        if (enCasaDesde > 0) 'cd': enCasaDesde,
        if (porLaCasa > 0) 'pc': porLaCasa,
        if (ex.isNotEmpty) 'x': ex,
        if (custodia.isNotEmpty) 'cu': {for (final e in custodia.entries) '${e.key}': e.value.index},
        if (manutencion > 0) 'mt': manutencion,
        if (revisada > 0) 'mr': revisada,
        if (gestos.isNotEmpty) 'ge': gestos,
      };

  static Vida fromJson(Object? raw) {
    if (raw is! Map) return Vida();
    int i(String k) => (raw[k] as num?)?.toInt() ?? 0;
    final int e = i('e').clamp(0, EstadoSentimental.values.length - 1);
    return Vida(
      estado: EstadoSentimental.values[e],
      pareja: _parejaDeAntes(raw['p'] as String? ?? ''),
      hijos: i('h'),
      meses: i('m'),
      bebeEnCamino: i('b'),
      tension: i('t'),
      nacimientos: [for (final x in (raw['n'] as List? ?? const [])) (x as num).toInt()],
      hijosMayores: i('hm'),
      regimen: Regimen.values[i('r').clamp(0, Regimen.values.length - 1)],
      alCasarse: (raw['ac'] as num?)?.toInt(),
      deElla: i('de'),
      confianza: ((raw['cf'] as num?)?.toInt() ?? kConfianzaDeSiempre).clamp(0, 100),
      hijosDeAntes: i('ha'),
      enCasaDesde: i('cd'),
      porLaCasa: i('pc'),
      ex: raw['x'] as String? ?? '',
      custodia: {
        for (final e in (raw['cu'] as Map? ?? const {}).entries)
          if (int.tryParse('${e.key}') case final int n) n: Custodia.values[(e.value as num).toInt().clamp(0, Custodia.values.length - 1)],
      },
      manutencion: i('mt'),
      revisada: i('mr'),
      gestos: {for (final e in (raw['ge'] as Map? ?? const {}).entries) '${e.key}': (e.value as num).toInt()},
    );
  }
}

// Aviso del jugador: "no entiendo, pone que vivo junto con Javier? Solo con
// mujeres: solo puedes echarte novia". La pareja es siempre una novia.
const List<String> _nombres = [
  'Laura', 'Marta', 'Elena', 'Sara', 'Nerea', 'Lucía', 'Carla', 'Irene', 'Andrea', 'Noelia',
  'Paula', 'Cristina', 'Alba', 'Claudia', 'Raquel', 'Natalia', 'Silvia', 'Beatriz',
];

/// Los nombres de chico que salían antes como pareja: en las partidas
/// guardadas con uno de ellos, la pareja pasa a ser una novia.
const Map<String, String> _deAntes = {
  'Daniel': 'Paula', 'Javier': 'Cristina', 'Álvaro': 'Alba', 'Marcos': 'Claudia',
  'Rubén': 'Raquel', 'Adrián': 'Natalia', 'Iván': 'Silvia', 'Sergio': 'Beatriz',
};

String _parejaDeAntes(String nombre) => _deAntes[nombre] ?? nombre;

/// Nombres para un hijo que se hace peleador.
const List<String> kNombresDeHijo = [
  'Hugo', 'Leo', 'Mateo', 'Martín', 'Lucas', 'Álex', 'Bruno', 'Marco', 'Izan', 'Gael', 'Nico', 'Dani', 'Thiago', 'Enzo',
];

/// Lo que heredan los hijos que pelean: más techo cuanto mejor fuiste tú.
/// [nivelDelPadre] es tu nivel en tu mejor momento (o el de ahora).
int techoDelHijo(double nivelDelPadre, Random r) => (78 + (nivelDelPadre - 70) * 0.4 + r.nextInt(10)).round().clamp(78, 96);

/// Un nombre para la pareja: siempre una novia.
String nombreDePareja(Random r) => _nombres[r.nextInt(_nombres.length)];

/// Meses mínimos en cada etapa antes de que pase lo siguiente.
int mesesParaSeguir(EstadoSentimental e, {int hijos = 0}) => switch (e) {
      EstadoSentimental.soltero => 4,
      EstadoSentimental.saliendo => 6,
      EstadoSentimental.pareja => 12,
      EstadoSentimental.casado => hijos == 0 ? 9 : hijos * 24,
    };

/// De cien, lo que hay de que este mes llegue la siguiente etapa: cuanto más
/// lleváis esperando, más. Con un 6 % fijo, en doce años de carrera nadie se
/// casaba ni tenía hijos (medido con tool/sim/historias_sim_test.dart).
int ganasDeSeguir(int mesesDeMas) => (10 + mesesDeMas * 4).clamp(10, 45);

/// De cien, lo que hay de que este mes te digan que no te ven.
const int kGanasDeHablar = 12;

/// Lo que cuesta la boda: una celebración a la medida de lo que tienes.
int costeDeLaBoda(int dinero) => ((dinero * 0.04).clamp(4000, 40000) / 100).round() * 100;

/// Lo que sube la tensión en casa un mes: más si estás en campamento o
/// reventado de cansancio.
int tensionDelMes({required bool enCampamento, required double fatiga}) =>
    (enCampamento ? 6 : -4) + (fatiga >= 60 ? 4 : 0);

/// Lo mismo en un oficio, según las tardes que se te van en tus negocios: con
/// uno solo se llega a cenar; con tres, no.
int tensionDelOficio(int tardes) => tardes * 3 - 7;

/// Lo que cambia la confianza en un mes, según cómo esté la casa.
int confianzaDelMes({required int tension, required int confianza, required int mes}) =>
    tension >= 70 ? -2 : (tension < 35 && confianza < 85 && mes.isEven ? 1 : 0);

/// Lo que la confianza le hace a la tensión cada mes: sin ella, todo pesa más.
int tensionPorConfianza(int confianza) => confianza < 35 ? 2 : (confianza >= 80 ? -1 : 0);

/// Lo que te escribe tu pareja tras una pelea.
String mensajeDePareja(Random r, {required bool gano, required bool ko, required int hijos}) {
  final List<String> l = gano
      ? [
          '¡Lo has hecho! Te esperamos en casa${hijos > 0 ? ': los niños no se han dormido' : ''}.',
          'Qué nervios he pasado. Qué orgullo verte así.',
          'Ahora sí: unos días para nosotros, ¿vale?',
        ]
      : ko
          ? ['¿Cómo estás? Dime algo, por favor. Voy para allá.', 'Lo importante es que estés bien. Lo demás, da igual.']
          : ['Para mí has ganado igual. Ven a casa.', 'Mañana será otro día. Te queremos${hijos > 0 ? ' los ${hijos + 1}' : ''}.'];
  return l[r.nextInt(l.length)];
}
