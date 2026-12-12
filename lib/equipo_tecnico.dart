// Tu equipo técnico tiene carácter. Los que contratas —el entrenador del
// gimnasio, los de tu academia, tu esquina— no son números: cada uno tiene su
// forma de ser y una lealtad que sube con las victorias y con cómo los tratas,
// y baja con las derrotas y cuando no llega el dinero. Piden subidas, chocan
// entre ellos y otros gimnasios intentan llevárselos. Un equipo unido entrena
// mejor; uno con desgana, peor.
//
// En modo entrenador son tus ayudantes: el que se va mal puede llevarse a
// alguien del establo. Sin interfaz (test/equipo_tecnico_test.dart).

enum CaracterDelMiembro { leal, ambicioso, conflictivo, tranquilo }

String nombreDelCaracter(CaracterDelMiembro c) => switch (c) {
      CaracterDelMiembro.leal => 'Leal',
      CaracterDelMiembro.ambicioso => 'Ambicioso',
      CaracterDelMiembro.conflictivo => 'Conflictivo',
      CaracterDelMiembro.tranquilo => 'Tranquilo',
    };

/// El carácter de cada uno sale de su nombre: siempre el mismo para la misma
/// persona.
CaracterDelMiembro caracterDelMiembro(String nombre) {
  final int h = nombre.codeUnits.fold(11, (a, c) => (a * 37 + c) & 0x7fffffff);
  return CaracterDelMiembro.values[h % CaracterDelMiembro.values.length];
}

class EstadoDelMiembro {
  int lealtad;

  /// Lo que le pagas de más al mes por las subidas.
  int subida;

  /// Meses contigo.
  int meses;

  EstadoDelMiembro({this.lealtad = 70, this.subida = 0, this.meses = 0});

  Map<String, dynamic> toJson() => {'l': lealtad, 's': subida, 'm': meses};

  static EstadoDelMiembro fromJson(Map raw) => EstadoDelMiembro(
        lealtad: (raw['l'] as num?)?.toInt() ?? 70,
        subida: (raw['s'] as num?)?.toInt() ?? 0,
        meses: (raw['m'] as num?)?.toInt() ?? 0,
      );
}

/// La lealtad con la que llega cada uno según su carácter.
int lealtadInicial(CaracterDelMiembro c) => switch (c) {
      CaracterDelMiembro.leal => 82,
      CaracterDelMiembro.tranquilo => 74,
      CaracterDelMiembro.ambicioso => 66,
      CaracterDelMiembro.conflictivo => 60,
    };

/// Cómo está el equipo: con desgana entrena peor; unido, mejor.
double factorDelEquipo(Iterable<int> lealtades) {
  if (lealtades.isEmpty) return 1.0;
  final double media = lealtades.fold(0, (a, b) => a + b) / lealtades.length;
  if (media < 40) return 0.94;
  if (media >= 80) return 1.04;
  return 1.0;
}

/// Por debajo de esto, en cuanto le tocan la puerta, se va.
const int kLealtadParaIrse = 30;

/// Cómo está, en palabras.
String estadoDeLealtad(int l) => l >= 80
    ? 'Contigo a muerte'
    : l >= 60
        ? 'A gusto'
        : l >= 40
            ? 'Con dudas'
            : 'Con un pie fuera';
