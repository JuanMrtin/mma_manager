// Participaciones en promotoras: se compra un trozo de una liga y paga cada mes
// según cómo vaya en popularidad. Si sube puestos desde que entraste, vale más
// al venderla y rinde un porcentaje mayor; si baja, vale menos y rinde menos.
// Son caras. Siguen siendo tuyas cuando dejas de pelear. Aquí las reglas; lo aplica el Manager
// (sección "PARTICIPACIONES EN PROMOTORAS"). (test/participaciones_test.dart)

/// En cuántas promotoras se puede estar a la vez.
const int kParticipacionesALaVez = 4;

/// Lo que se queda la venta.
const double kComisionDeVenta = 0.05;

/// Lo que cuesta, como poco.
const int kPrecioMinimoDeParticipacion = 100000;

/// La renta al año, en %, si sigue en el mismo puesto; lo que mueve cada puesto
/// ganado o perdido, y el tope.
const double kRentaBase = 8, kRentaPorPuesto = 2, kRentaMaxima = 30;

/// Lo que sube o baja el valor de tu parte por cada puesto ganado o perdido, y
/// entre qué se mueve.
const double kValorPorPuesto = 0.08, kValorMinimo = 0.25, kValorMaximo = 3;

/// Lo que te devuelven (sobre lo que pagaste) si la compra otra o si cierra.
const double kCobroSiLaCompran = 0.6, kCobroSiCierra = 0.15;

/// Cuántos puestos tiene que moverse para que te avisen.
const int kPuestosParaAvisar = 2;

/// Lo que cuesta una participación de una promotora con esa popularidad (0-100).
int precioDeParticipacion(double popularidad) {
  final double p = popularidad.clamp(0, 100).toDouble();
  return ((kPrecioMinimoDeParticipacion + p * p * p * 2) / 5000).round() * 5000;
}

/// La renta al año con [ganados] puestos ganados desde la compra (negativo si
/// ha bajado).
double rentaAnual(int ganados) => (kRentaBase + kRentaPorPuesto * ganados).clamp(0, kRentaMaxima).toDouble();

/// Lo que vale hoy tu parte: [hoy] es lo que costaría comprarla ahora, y
/// [ganados] los puestos subidos desde que entraste. Si has subido, nunca vale
/// menos de lo que pagaste más la subida; si has bajado, nunca más de lo que
/// pagaste menos la bajada.
int valorDeLaParte({required int pagado, required int hoy, required int ganados}) {
  final double f = (1 + kValorPorPuesto * ganados).clamp(kValorMinimo, kValorMaximo).toDouble();
  final int porPopularidad = (hoy * f).round(), porPuestos = (pagado * f).round();
  if (ganados > 0) return porPopularidad > porPuestos ? porPopularidad : porPuestos;
  if (ganados < 0) return porPopularidad < porPuestos ? porPopularidad : porPuestos;
  return porPopularidad;
}

int dividendoDelMes(int valor, double renta) => (valor * renta / 100 / 12).round();

class Participacion {
  /// `League.acronym`.
  final String liga;

  /// Lo que pagaste, el puesto en popularidad que tenía y el año.
  final int pagado, puestoCompra, ano;

  /// El último puesto del que te avisaron.
  int puestoAvisado;

  /// Lo cobrado en dividendos.
  int cobrado;

  Participacion({
    required this.liga,
    required this.pagado,
    required this.puestoCompra,
    required this.ano,
    int? puestoAvisado,
    this.cobrado = 0,
  }) : puestoAvisado = puestoAvisado ?? puestoCompra;

  List<Object> toRow() => [liga, pagado, puestoCompra, ano, puestoAvisado, cobrado];

  static Participacion? fromRow(Object? r) {
    if (r is! List || r.length < 6 || r[0] is! String) return null;
    int n(int i) => (r[i] as num?)?.toInt() ?? 0;
    return Participacion(
        liga: r[0] as String, pagado: n(1), puestoCompra: n(2), ano: n(3), puestoAvisado: n(4), cobrado: n(5));
  }
}
