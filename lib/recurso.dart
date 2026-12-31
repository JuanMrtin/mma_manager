// Recurrir a la comisión una decisión que casi todo el mundo vio al revés. La
// comisión repasa la pelea (`revisarLasImagenes`, lib/judges.dart): sin suerte.
// Si el robo fue claro, queda en "sin resultado"; si fue discutible, te dan la
// revancha; si no, la derrota se queda. Aquí los datos; lo aplica el Manager
// (sección "RECURRIR UNA DECISIÓN"). (test/recurso_test.dart)

/// Lo que cobra el abogado: una décima de la bolsa, entre estos dos.
const int kAbogadoMinimo = 500;
const int kAbogadoMaximo = 20000;

int costeDelRecurso(int bolsa) => (bolsa ~/ 10).clamp(kAbogadoMinimo, kAbogadoMaximo);

class Recurso {
  final String rival, liga;

  /// La fecha de la pelea (año y mes, como en el historial).
  final int ano, mes;

  /// Por el título, y el puesto que tenías antes de pelear.
  final bool titulo;
  final int puestoAntes;
  final int coste;

  /// Mes en que la comisión contesta (`cuandoEs`); 0 si aún no has decidido.
  int resuelve;

  /// Mes en que se te pasa el plazo para presentarlo.
  final int plazo;

  /// Lo que se ve en las imágenes: 2, sin resultado; 1, revancha; 0, se queda.
  final int imagenes;

  Recurso({
    required this.rival,
    required this.liga,
    required this.ano,
    required this.mes,
    required this.titulo,
    required this.puestoAntes,
    required this.coste,
    required this.plazo,
    this.resuelve = 0,
    this.imagenes = 0,
  });

  Map<String, dynamic> toJson() => {
        'r': rival,
        'l': liga,
        'a': ano,
        'm': mes,
        if (titulo) 't': 1,
        'p': puestoAntes,
        'c': coste,
        'z': plazo,
        if (resuelve > 0) 'x': resuelve,
        if (imagenes > 0) 'v': imagenes,
      };

  static Recurso? fromJson(Object? d) {
    if (d is! Map) return null;
    final r = d['r'], l = d['l'], a = d['a'], m = d['m'];
    if (r is! String || l is! String || a is! num || m is! num) return null;
    int n(String k) => (d[k] as num?)?.toInt() ?? 0;
    return Recurso(
        rival: r,
        liga: l,
        ano: a.toInt(),
        mes: m.toInt(),
        titulo: d['t'] == 1,
        puestoAntes: n('p'),
        coste: n('c'),
        plazo: n('z'),
        resuelve: n('x'),
        imagenes: n('v'));
  }
}
