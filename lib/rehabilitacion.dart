// La rehabilitación de una lesión grave, por fases. Sin UI.
//
// En cada fase eliges: con paciencia, como toca, o apretando, que acorta la
// baja. Sin sorteo: apretar una vez te hace llegar peor un tiempo; dos o más,
// la lesión se queda contigo.
import 'lesion_pelea.dart';

/// Las tres fases, en orden.
const List<String> kFasesDeRehab = ['Reposo y movilidad', 'Fuerza', 'Vuelta al gimnasio'];

/// A partir de estos avances de baja, la lesión se rehabilita por fases.
const int kBajaConRehab = 25;

class Rehabilitacion {
  final ZonaLesionPelea zona;

  /// Lo que dura la baja entera (crece si se opera).
  int total;

  /// Las fases ya decididas y cuántas se han apretado.
  final Set<int> decididas;
  int prisas;

  Rehabilitacion({required this.zona, required this.total, Set<int>? decididas, this.prisas = 0})
      : decididas = decididas ?? {};

  /// La fase en la que se está, con [queda] avances de baja por delante.
  int fase(int queda) {
    if (queda > total) total = queda;
    return ((total - queda) * 3 ~/ total).clamp(0, 2);
  }

  /// Lo que se ahorra apretando una fase.
  int get atajo => (total * 0.35 / 3).round().clamp(1, 99);

  Map<String, dynamic> toJson() =>
      {'zona': zona.name, 'total': total, 'decididas': decididas.toList(), 'prisas': prisas};

  static Rehabilitacion? fromJson(Object? d) {
    if (d is! Map) return null;
    final ZonaLesionPelea? z = ZonaLesionPelea.values.asNameMap()[d['zona']];
    if (z == null) return null;
    return Rehabilitacion(
      zona: z,
      total: (d['total'] as int? ?? 1).clamp(1, 999),
      decididas: {for (final v in (d['decididas'] as List? ?? const [])) v as int},
      prisas: d['prisas'] as int? ?? 0,
    );
  }
}
