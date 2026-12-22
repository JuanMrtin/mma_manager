// Ir de sparring con otro (una historia de lib/historias_escenas.dart, o el
// antiguo rival que te propone entrenar): unos días en los que no entrenas lo
// tuyo. Cada sesión, a tope o con cabeza: se aprende más o te expones menos.
//
// Aquí, las cuentas. Cómo se aplican, en Manager, sección "DE SPARRING"; los
// botones, en el Inicio (`_panelDeSparring`). Sin interfaz
// (test/de_sparring_test.dart).
import 'fighter.dart';

/// Cómo te tomas una sesión.
enum Ritmo {
  aTope(riesgo: 5, mejora: 1.5, fatiga: 11),
  conCabeza(riesgo: 1.2, mejora: 0.7, fatiga: 5);

  const Ritmo({required this.riesgo, required this.mejora, required this.fatiga});

  /// Riesgo de lesión de la sesión, en %, antes de la fatiga y lo que arrastres.
  /// Entrenando en tu gimnasio es un 0,7.
  final double riesgo;

  /// Lo que se aprende, respecto a un día entrenando eso mismo.
  final double mejora;
  final double fatiga;
}

class DiasDeSparring {
  /// El número de con quién (lib/persona.dart).
  final int quien;

  /// Sesiones en total y las que quedan. Cada una son dos días.
  final int total;
  int quedan;

  /// Lo que te pagan por sesión. 0: es entre amigos.
  final int pago;
  int cobrado;

  /// Puntos ganados en cada habilidad.
  final Map<String, int> mejoras;

  /// Lo que pasó en la última sesión.
  String ultima;

  DiasDeSparring(this.quien, this.total,
      {int? quedan, this.pago = 0, this.cobrado = 0, Map<String, int>? mejoras, this.ultima = ''})
      : quedan = quedan ?? total,
        mejoras = mejoras ?? {};

  Map<String, dynamic> toJson() => {
        'quien': quien, 'total': total, 'quedan': quedan, 'pago': pago, 'cobrado': cobrado, 'mejoras': mejoras,
        'ultima': ultima, //
      };

  static DiasDeSparring? fromJson(Object? d) {
    if (d is! Map || d['quien'] is! num || d['total'] is! num) return null;
    int n(String k) => (d[k] as num?)?.toInt() ?? 0;
    final s = DiasDeSparring(n('quien'), n('total'),
        quedan: n('quedan'),
        pago: n('pago'),
        cobrado: n('cobrado'),
        mejoras: {
          if (d['mejoras'] is Map)
            for (final e in (d['mejoras'] as Map).entries)
              if (kSubSkillNames.containsKey(e.key)) '${e.key}': (e.value as num).toInt(),
        },
        ultima: d['ultima'] is String ? d['ultima'] as String : '');
    return s.quedan > 0 ? s : null;
  }
}

/// Lo que se puede aprender de [f]: lo suyo, no lo que tú querrías trabajar.
List<String> loQueEnsena(Fighter f) {
  final Map<String, int> suyo = {
    'striking': f.striking,
    'grappling': f.grappling,
    'submissions': f.submissions,
    'defense': f.takedownDefense,
  };
  final List<String> orden = suyo.keys.toList()..sort((a, b) => suyo[b]!.compareTo(suyo[a]!));
  return [...kSubSkillsByCategory[orden[0]]!, ...kSubSkillsByCategory[orden[1]]!.take(1)];
}
