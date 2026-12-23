// Después de pelear: lo que te llevas y lo que no. Haber sido campeón abre
// puertas; dentro, cada oficio pide otra cosa. Aquí, las reglas de los cuatro
// (entrenador, mesa, promotora, agencia); lo que ocurre, en
// lib/oficios_de_la_partida.dart. (test/oficios_test.dart)
import 'despues.dart';

enum Camino { entrenador, mesa, promotora, agencia }

/// Quien te abre una puerta, y por qué.
class Contacto {
  final String nombre, porque;

  /// La persona, si pelea (para empezar con ella).
  final int? persona;

  /// La promotora, si es una casa.
  final String org;

  /// En qué camino ayuda.
  final Set<Camino> sirve;
  const Contacto(this.nombre, this.porque, this.sirve, {this.persona, this.org = ''});
}

/// Lo que se te da, de 0 a 100. No se enseña nunca: se intuye y se nota.
///
/// Lo que eras pesa la mitad; la otra mitad no se sabe hasta que te pones.
int aptitudDe(Camino c, {required int vision, required int carisma, required int disciplina, required double suerte}) {
  double de(int v) => ((v - 45) * 1.9).clamp(0, 100).toDouble();
  final double tuya = switch (c) {
    Camino.entrenador => de(vision) * 0.6 + de(disciplina) * 0.4,
    Camino.mesa => de(carisma) * 0.75 + de(vision) * 0.25,
    Camino.promotora => de(disciplina) * 0.55 + de(carisma) * 0.45,
    Camino.agencia => de(carisma) * 0.55 + de(disciplina) * 0.45,
  };
  return (tuya * 0.5 + suerte * 50).round().clamp(0, 100);
}

/// Lo que dicen los que te conocen. Una pista, no una nota.
String loQueVenEnTi(Camino c, int aptitud) {
  final int n = aptitud >= 66 ? 3 : aptitud >= 48 ? 2 : aptitud >= 32 ? 1 : 0;
  return switch (c) {
    Camino.entrenador => const [
        'Cuando explicas algo, acabas haciéndolo tú.',
        'Corriges bien. Esperar te cuesta más.',
        'Los jóvenes se quedan a escucharte después de ducharse.',
        'Ves el fallo antes de que pase, y sabes decirlo.',
      ][n],
    Camino.mesa => const [
        'Delante de una cámara, contestas con la cabeza.',
        'Cuando te olvidas de la cámara, se te entiende todo.',
        'Cuentas una pelea y la gente deja el tenedor.',
        'Hay quien quita el sonido a los otros y te pone a ti.',
      ][n],
    Camino.promotora => const [
        'Nunca has leído un contrato entero.',
        'Preguntas cuánto cuesta. Ya es algo.',
        'En los eventos mirabas las gradas, no la jaula.',
        'Sabías cuánta gente había antes que el de la taquilla.',
      ][n],
    Camino.agencia => const [
        'Dices que sí para acabar antes.',
        'Negocias mejor lo de los demás que lo tuyo.',
        'La gente te cuenta cosas. Y tú las guardas.',
        'Has salido amigo de personas a las que les dijiste que no.',
      ][n],
  };
}

/// Meses de oficio que hacen falta para que se note que has aprendido, y lo más
/// que se aprende.
const int kMesesPorPunto = 3, kLoQueSeAprende = 34;

int oficioDeHoy(int aptitud, int meses) => (aptitud + (meses ~/ kMesesPorPunto).clamp(0, kLoQueSeAprende)).clamp(0, 100);

/// Los escalones de cada camino: cómo te llaman, según las metas cumplidas.
const Map<Camino, List<(int, String)>> kEscalones = {
  Camino.entrenador: [(0, 'Quien sujeta las manoplas'), (2, 'El de la esquina'), (4, 'Entrenador de verdad'), (6, 'Una escuela'), (8, 'El maestro')],
  Camino.mesa: [(0, 'La voz nueva'), (2, 'Fijo en la mesa'), (4, 'El que lo explica'), (6, 'La voz de las grandes noches'), (8, 'La voz de una época')],
  Camino.promotora: [(0, 'Un local alquilado'), (3, 'Una promotora de barrio'), (6, 'Una casa con nombre'), (10, 'Una de las grandes'), (14, 'La que mira hacia abajo')],
  Camino.agencia: [(0, 'Un teléfono y una mesa'), (2, 'Una agencia pequeña'), (4, 'Un nombre en el oficio'), (7, 'La puerta de las grandes'), (9, 'Quien mueve el mercado')],
};

(String, int?) escalonDe(Camino c, int metas) {
  final l = kEscalones[c]!;
  int i = 0;
  while (i + 1 < l.length && metas >= l[i + 1].$1) {
    i++;
  }
  return (l[i].$2, i + 1 < l.length ? l[i + 1].$1 - metas : null);
}

// ── TRABAJAR PARA OTRO ──────────────────────────────────────────────────────

/// Entrar en una agencia en vez de abrir la tuya: sueldo, mesa y nombre ajenos,
/// y la mitad larga de cada comisión para la casa.
const int kSueldoEnLaAgencia = 1900;
const int kParteDeLaCasa = 60;
const int kParteDeSocio = 30;

/// Meses sin un solo cliente que aguanta la casa.
const int kMesesSinClientes = 14;

/// Si un cliente se va contigo cuando dejas la casa.
bool seVaContigo(int satisfaccion, int meses, int aptitud) => satisfaccion + (meses ~/ 3).clamp(0, 12) + aptitud ~/ 10 >= 72;

/// Lo que cuesta quedarse con el nombre de una promotora que ha cerrado.
int precioDelRescate(int prestigio) => 25000 + prestigio * prestigio * 45;

/// Lo que se hereda de lo que dejó a deber.
int deudaDelRescate(int prestigio) => 10000 + prestigio * prestigio * 30;

/// Marca de que tres de cada diez de tu promotora son de otro.
const String kConSocio = 'conSocio';

// ── EL ESTADO ───────────────────────────────────────────────────────────────

class LosOficios {
  /// Meses en cada camino.
  final Map<Camino, int> meses;

  /// Lo que eras cuando colgaste los guantes: visión, carisma y disciplina.
  List<int> eras;
  int semilla;

  /// La agencia para la que trabajas (su clave), desde cuándo, qué parte se
  /// queda y lo que ya se ha repartido con ella.
  String casa;
  int casaDesde, parte, repartido, sinClientes;

  /// Lo que solo pasa una vez, y cuándo decidiste algo por última vez.
  final Set<String> hechas;
  int ultima;

  /// Y en cada camino: que las decisiones de un oficio den para años.
  final Map<Camino, int> ultimaDe;

  /// La promotora que rescataste.
  String rescatada;

  LosOficios({
    Map<Camino, int>? meses,
    List<int>? eras,
    this.semilla = 0,
    this.casa = '',
    this.casaDesde = 0,
    this.parte = kParteDeLaCasa,
    this.repartido = 0,
    this.sinClientes = 0,
    Set<String>? hechas,
    this.ultima = 0,
    Map<Camino, int>? ultimaDe,
    this.rescatada = '',
  })  : meses = meses ?? {},
        eras = eras ?? [],
        hechas = hechas ?? {},
        ultimaDe = ultimaDe ?? {};

  bool get vacio => semilla == 0;

  Map<String, dynamic> toJson() => {
        'm': {for (final e in meses.entries) e.key.name: e.value},
        'e': eras,
        's': semilla,
        if (casa.isNotEmpty) 'c': [casa, casaDesde, parte, repartido, sinClientes],
        'h': hechas.toList(),
        'u': ultima,
        'd': {for (final e in ultimaDe.entries) e.key.name: e.value},
        if (rescatada.isNotEmpty) 'r': rescatada,
      };

  static LosOficios fromJson(Object? raw) {
    if (raw is! Map) return LosOficios();
    int n(Object? v, [int d = 0]) => v is num ? v.toInt() : d;
    final List<dynamic> c = raw['c'] is List && (raw['c'] as List).length >= 5 ? raw['c'] as List : const ['', 0, kParteDeLaCasa, 0, 0];
    return LosOficios(
      meses: {
        if (raw['m'] is Map)
          for (final k in Camino.values)
            if ((raw['m'] as Map)[k.name] != null) k: n((raw['m'] as Map)[k.name]),
      },
      eras: [for (final x in (raw['e'] as List? ?? const [])) n(x)],
      semilla: n(raw['s']),
      casa: '${c[0]}',
      casaDesde: n(c[1]),
      parte: n(c[2], kParteDeLaCasa),
      repartido: n(c[3]),
      sinClientes: n(c[4]),
      hechas: {for (final x in (raw['h'] as List? ?? const [])) '$x'},
      ultima: n(raw['u']),
      ultimaDe: {
        if (raw['d'] is Map)
          for (final k in Camino.values)
            if ((raw['d'] as Map)[k.name] != null) k: n((raw['d'] as Map)[k.name]),
      },
      rescatada: '${raw['r'] ?? ''}',
    );
  }
}

/// Con qué credibilidad te sientas en la mesa por primera vez.
MesaDeComentarista mesaDeEntrada(MesaDeComentarista m, {required int aptitud, required int saldo}) => m
  ..credibilidad = (40 + aptitud * 0.2).round()
  ..relacion = (56 + saldo ~/ 5).clamp(30, 85);
