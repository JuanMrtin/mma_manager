// Las reglas de cada promotora. No todas pelean igual, y eso cambia cómo se
// prepara una pelea:
//
//  · La liga asiática (ONI) pesa por hidratación: el día del pesaje hay que
//    pasar un test de orina, así que no se puede cortar peso con agua. A
//    cambio, sus categorías van más altas (se pesa como se camina).
//  · ONI y la japonesa (Rizen) dejan dar rodillazos (y en Rizen, patadas) al
//    rival en el suelo: quedarse abajo, o disparar un derribo y quedarse a
//    medias, se paga caro.
//  · Rizen pelea en un ring: sin jaula contra la que empujar, el derribo cuesta
//    más.
//  · Las dos puntúan la pelea entera, no asalto a asalto: un último asalto
//    arrollador puede darle la vuelta a la tarjeta.
//
// Sin interfaz (test/reglas_test.dart).

class ReglasDePromotora {
  /// Pesaje por hidratación: no se corta agua y el límite es más alto.
  final bool hidratacion;

  /// Rodillazos o patadas a la cabeza del rival en el suelo.
  final bool golpesAlSuelo;

  /// Se pelea en un ring y no en una jaula.
  final bool ring;

  /// Los jueces puntúan la pelea entera, no cada asalto.
  final bool peleaCompleta;

  const ReglasDePromotora({
    this.hidratacion = false,
    this.golpesAlSuelo = false,
    this.ring = false,
    this.peleaCompleta = false,
  });

  /// Las Reglas Unificadas, sin nada especial.
  bool get unificadas => !hidratacion && !golpesAlSuelo && !ring && !peleaCompleta;

  /// Lo que se enseña en la oferta, una etiqueta por regla.
  List<String> get etiquetas => [
        if (hidratacion) 'Pesaje por hidratación',
        if (golpesAlSuelo) 'Golpes al suelo',
        if (ring) 'Ring',
        if (peleaCompleta) 'Se puntúa la pelea entera',
      ];

  /// La explicación, una frase por regla.
  List<String> get explicacion => [
        if (hidratacion)
          'Se pesa por hidratación: no se puede cortar agua, pero el límite es más alto. Hay que llegar con el '
              'peso hecho a base de dieta.',
        if (golpesAlSuelo)
          'Se permiten rodillazos al rival en el suelo: quedarse abajo, o un derribo a medias, sale caro.',
        if (ring) 'Se pelea en un ring: sin jaula, el derribo cuesta más.',
        if (peleaCompleta) 'Los jueces puntúan la pelea entera, no asalto a asalto.',
      ];
}

/// Cuánto sube el límite de cada categoría con el pesaje por hidratación.
const double kSubidaPorHidratacion = 0.055;

/// Lo que se puede tener de más en el test de hidratación sin cortar agua
/// (sobra de la ropa, de la comida del día): kilos.
const double kMargenDeHidratacion = 0.3;

/// Las reglas de la promotora [acronimo].
ReglasDePromotora reglasDe(String? acronimo) => switch (acronimo) {
      'ONI' => const ReglasDePromotora(hidratacion: true, golpesAlSuelo: true, peleaCompleta: true),
      'RIZ' => const ReglasDePromotora(golpesAlSuelo: true, ring: true, peleaCompleta: true),
      'DPT' => const ReglasDePromotora(ring: true),
      _ => const ReglasDePromotora(),
    };
