// Las portadas de la revista LONA (inventada): una por cada título que ganas.
// Se guardan con la partida y se miran en la vitrina. Guardan el aspecto que
// tenías ese día: si luego te cambias, la portada no.
//
// Sin UI: la pinta widgets/portada_ui.dart.
import 'aspecto.dart';
import 'disciplinas.dart' show Deporte;

class Portada {
  const Portada({
    required this.nombre,
    required this.titular,
    required this.detalle,
    required this.ano,
    required this.mes,
    this.numero = 1,
    this.org = '',
    this.siglas = '',
    this.peso = '',
    this.interino = false,
    this.aspecto,
    this.deporte,
  });

  final String nombre;

  /// El titular gordo y la línea de debajo, en español.
  final String titular, detalle;

  final int ano, mes, numero;
  final String org, siglas, peso;
  final bool interino;
  final AspectoElegido? aspecto;
  final Deporte? deporte;

  Map<String, dynamic> toJson() => {
        'n': nombre,
        't': titular,
        'd': detalle,
        'a': ano,
        'm': mes,
        'u': numero,
        if (org.isNotEmpty) 'o': org,
        if (siglas.isNotEmpty) 's': siglas,
        if (peso.isNotEmpty) 'p': peso,
        if (interino) 'i': true,
        if (aspecto != null) 'as': aspecto!.toJson(),
        if (deporte != null) 'dp': deporte!.name,
      };

  static Portada? fromJson(Object? j) {
    if (j is! Map) return null;
    final Object? n = j['n'];
    if (n is! String) return null;
    String s(String k) => j[k] is String ? j[k] as String : '';
    int i(String k) => (j[k] as num?)?.toInt() ?? 0;
    return Portada(
      nombre: n,
      titular: s('t'),
      detalle: s('d'),
      ano: i('a'),
      mes: i('m'),
      numero: i('u'),
      org: s('o'),
      siglas: s('s'),
      peso: s('p'),
      interino: j['i'] == true,
      aspecto: AspectoElegido.fromJson(j['as']),
      deporte: Deporte.values.where((d) => d.name == j['dp']).firstOrNull,
    );
  }
}
