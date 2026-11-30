// El campeonato nacional: cada septiembre, los cuatro mejores de un país y de
// un peso que aún no están en las grandes se juegan el título de campeón de su
// país. Semifinal y final, peleas oficiales que cuentan en el récord; un premio
// y la fama en casa antes de dar el salto.
//
// Sin interfaz (test/nacional_test.dart).

/// Mes del campeonato.
const int kMesNacional = 9;

/// Prestigio máximo de tu liga para que te inviten: los de las grandes no
/// vuelven a pelear en casa.
const int kPrestigioMaxNacional = 48;

/// Premio al campeón: el triple de la bolsa de su liga, entre 2.000 y 15.000.
/// En la AFL es dinero de liga regional; en una liga europea grande, más.
int premioNacional(int bolsaDeSuLiga) => ((bolsaDeSuLiga * 3).clamp(2000, 15000) / 50).round() * 50;

class CampeonatoNacional {
  final int ano;
  final String pais;
  final String peso;

  /// 0, semifinal; 1, final.
  int fase;

  /// Los cuatro: tú y tu rival de semifinal; los otros dos semifinalistas.
  final String rivalSemifinal;
  final String otroA;
  final String otroB;

  /// Quién ganó la otra semifinal (se sabe al acabar la tuya).
  String finalista;

  CampeonatoNacional({
    required this.ano,
    required this.pais,
    required this.peso,
    required this.rivalSemifinal,
    required this.otroA,
    required this.otroB,
    this.fase = 0,
    this.finalista = '',
  });

  String get nombre => 'Campeonato de $pais';

  String get nombreFase => fase == 0 ? 'Semifinal' : 'Final';

  Map<String, dynamic> toJson() => {
        'ano': ano, 'pais': pais, 'peso': peso, 'fase': fase, 'rival': rivalSemifinal,
        'a': otroA, 'b': otroB, 'finalista': finalista,
      };

  static CampeonatoNacional? fromJson(Object? raw) {
    if (raw is! Map) return null;
    return CampeonatoNacional(
      ano: (raw['ano'] as num?)?.toInt() ?? 0,
      pais: raw['pais'] as String? ?? '',
      peso: raw['peso'] as String? ?? '',
      rivalSemifinal: raw['rival'] as String? ?? '',
      otroA: raw['a'] as String? ?? '',
      otroB: raw['b'] as String? ?? '',
      fase: (raw['fase'] as num?)?.toInt() ?? 0,
      finalista: raw['finalista'] as String? ?? '',
    );
  }
}
