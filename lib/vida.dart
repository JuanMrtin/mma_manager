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

  Vida({
    this.estado = EstadoSentimental.soltero,
    this.pareja = '',
    this.hijos = 0,
    this.meses = 0,
    this.bebeEnCamino = 0,
    this.tension = 0,
    List<int>? nacimientos,
    this.hijosMayores = 0,
  }) : nacimientos = nacimientos ?? [];

  bool get conPareja => estado != EstadoSentimental.soltero;

  Map<String, dynamic> toJson() =>
      {'e': estado.index, 'p': pareja, 'h': hijos, 'm': meses, 'b': bebeEnCamino, 't': tension, 'n': nacimientos, 'hm': hijosMayores};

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
int mesesParaSeguir(EstadoSentimental e) => switch (e) {
      EstadoSentimental.soltero => 4,
      EstadoSentimental.saliendo => 6,
      EstadoSentimental.pareja => 12,
      EstadoSentimental.casado => 9,
    };

/// Lo que cuesta la boda: una celebración a la medida de lo que tienes.
int costeDeLaBoda(int dinero) => ((dinero * 0.04).clamp(4000, 40000) / 100).round() * 100;

/// Lo que sube la tensión en casa un mes: más si estás en campamento o
/// reventado de cansancio.
int tensionDelMes({required bool enCampamento, required double fatiga}) =>
    (enCampamento ? 6 : -4) + (fatiga >= 60 ? 4 : 0);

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
