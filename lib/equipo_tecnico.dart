// Tu equipo técnico tiene carácter. Los que contratas —el entrenador del
// gimnasio, los de tu academia, tu esquina— no son números: cada uno tiene su
// forma de ser y una lealtad que sube con las victorias y con cómo los tratas,
// y baja con las derrotas y cuando no llega el dinero. Piden subidas, chocan
// entre ellos y otros gimnasios intentan llevárselos. Un equipo unido entrena
// mejor; uno con desgana, peor.
//
// En modo entrenador son tus ayudantes: el que se va mal puede llevarse a
// alguien del establo. Sin interfaz (test/equipo_tecnico_test.dart).

import 'oferta_al_tecnico.dart';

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

/// Lo que cobra la esquina por una pelea, en meses de sueldo de los demás.
const int kMesesPorPelea = 3;

class EstadoDelMiembro {
  int lealtad;

  /// Lo que le pagas de más al mes por las subidas.
  int subida;

  /// Meses contigo.
  int meses;

  // ── Lo que hace falta para saber por qué se iría (lib/oferta_al_tecnico.dart)

  /// Lo que se lleva de tu bolsa, en %.
  int porcentaje;

  /// Lo que habéis acordado y sigue en pie (el mando, menos horas, los viajes).
  final Set<Gesto> acuerdos;

  /// El mes de cada queja que aún recuerda.
  final Map<Queja, int> quejas;

  /// Cada cambio de sueldo: el mes y lo que le pones desde entonces.
  final List<(int, int)> sueldos;

  /// Lo que le has prometido.
  final List<Promesa> promesas;

  /// El mes en que lo reconociste en público, en que hablasteis, en que le
  /// diste días libres y en que le hicieron la última oferta (-1: nunca).
  int reconocido, hablado, libre, oferta;

  /// Lo que te contó la última vez que hablasteis: su motivo, o nada.
  Motivo? sabes;

  EstadoDelMiembro({
    this.lealtad = 70,
    this.subida = 0,
    this.meses = 0,
    this.porcentaje = 0,
    Set<Gesto>? acuerdos,
    Map<Queja, int>? quejas,
    List<(int, int)>? sueldos,
    List<Promesa>? promesas,
    this.reconocido = -1,
    this.hablado = -1,
    this.libre = -1,
    this.oferta = -1,
    this.sabes,
  })  : acuerdos = acuerdos ?? {},
        quejas = quejas ?? {},
        sueldos = sueldos ?? [],
        promesas = promesas ?? [];

  Map<String, dynamic> toJson() => {
        'l': lealtad,
        's': subida,
        'm': meses,
        if (porcentaje > 0) 'p': porcentaje,
        if (acuerdos.isNotEmpty) 'a': [for (final g in Gesto.values) if (acuerdos.contains(g)) g.name],
        if (quejas.isNotEmpty) 'q': {for (final e in quejas.entries) e.key.name: e.value},
        if (sueldos.isNotEmpty) 'h': [for (final (a, b) in sueldos) [a, b]],
        if (promesas.isNotEmpty) 'pr': [for (final x in promesas) x.toRow()],
        if (reconocido >= 0 || hablado >= 0 || libre >= 0 || oferta >= 0) 'c': [reconocido, hablado, libre, oferta],
        if (sabes != null) 'k': sabes!.name,
      };

  static EstadoDelMiembro fromJson(Map raw) {
    int c(int i) => raw['c'] is List && (raw['c'] as List).length > i ? ((raw['c'] as List)[i] as num).toInt() : -1;
    return EstadoDelMiembro(
      lealtad: (raw['l'] as num?)?.toInt() ?? 70,
      subida: (raw['s'] as num?)?.toInt() ?? 0,
      meses: (raw['m'] as num?)?.toInt() ?? 0,
      porcentaje: (raw['p'] as num?)?.toInt() ?? 0,
      acuerdos: {
        if (raw['a'] is List)
          for (final g in Gesto.values)
            if ((raw['a'] as List).contains(g.name)) g,
      },
      quejas: {
        if (raw['q'] is Map)
          for (final q in Queja.values)
            if ((raw['q'] as Map)[q.name] case final num x) q: x.toInt(),
      },
      sueldos: [
        if (raw['h'] is List)
          for (final x in raw['h'] as List)
            if (x is List && x.length == 2) ((x[0] as num).toInt(), (x[1] as num).toInt()),
      ],
      promesas: [
        if (raw['pr'] is List)
          for (final x in raw['pr'] as List)
            if (Promesa.fromRow(x) case final Promesa p) p,
      ],
      reconocido: c(0),
      hablado: c(1),
      libre: c(2),
      oferta: c(3),
      sabes: Motivo.values.where((m) => m.name == raw['k']).firstOrNull,
    );
  }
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
