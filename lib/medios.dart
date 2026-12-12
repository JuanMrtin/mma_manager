import 'creadores.dart';

export 'creadores.dart';

// Los medios y las cuentas que hablan de MMA en el juego: la prensa (app
// Prensa) y las redes (app Redes). Son creadores reales con su permiso
// (lib/creadores.dart); antes eran inventados. El jugador (noviembre de
// 2026): "mejores noticias de prensa, como en BeStar Football", y en las redes
// salían cuentas reales (ESPN, Ariel Helwani, Joe Rogan, Tapology, Sherdog).
//
// Cada medio tiene su forma de contar: el diario lo cuenta todo, la revista
// analiza, la de opinión critica, la de datos solo da cifras, la internacional
// mira desde fuera y la local te sigue desde el primer día.

/// Un medio de comunicación con cuenta en las redes.
class Medio {
  final String id;
  final String nombre;
  final String handle;
  final int seguidores;

  /// diario | revista | web | opinion | datos | internacional | tv | local | agencia
  final String tipo;

  /// Quién firma sus piezas.
  final List<String> firmas;

  const Medio(this.id, this.nombre, this.handle, this.seguidores, this.tipo, this.firmas);
}

/// Los medios son los creadores reales (lib/creadores.dart): cada uno firma
/// lo suyo. Diciembre de 2026: el jugador pidió que en la prensa y en las
/// redes no hubiera medios inventados.
final List<Medio> kMedios = [
  for (final c in kCreadores)
    if (c.tieneMedio) Medio(c.id, c.medio, c.handleX, c.seguidoresX, c.tipo, [c.firma]),
];

/// Un medio por su id; los de antes (La Jaula, Octágono...) llevan al creador
/// que ocupa su sitio (`kAliasDeMedio`).
Medio medioDe(String id) {
  final String real = kAliasDeMedio[id] ?? id;
  return kMedios.firstWhere((m) => m.id == real, orElse: () => kMedios.first);
}

/// Una cuenta de las redes que no es un medio: el periodista que da las
/// exclusivas, el pódcast, el analista, el presidente de la UFA.
class Cuenta {
  final String nombre;
  final String handle;
  final int seguidores;
  const Cuenta(this.nombre, this.handle, this.seguidores);
}

// Quien da las exclusivas, quien hace los vídeos de la previa y quien hace
// los hilos: creadores reales (lib/creadores.dart), con su @ y sus seguidores.
const Cuenta kInsider = Cuenta('Luis Rodríguez MMA', '@luisrguez_mma', 1083);
const Cuenta kPodcast = Cuenta('El_doberdan', '@eldoberdanMMA', 1385);
const Cuenta kAnalista = Cuenta('Cristian', '@MMASINLIMITES', 20695);
const Cuenta kPresidenteUfa = Cuenta('Dana Blanco', '@danablanco_ufa', 8200000);

/// El aficionado que comenta en las redes: real, con su permiso
/// (lib/creadores.dart). Su @ de verdad la pone `creadorDeCuenta` al pintarla.
const List<String> kAficionados = ['Alexandre Zurawski'];

/// Me gusta de una publicación de una cuenta con [seguidores]: entre el 0,4%
/// y el 3% de quienes la siguen, más si es viral. Nada de cifras al azar que no
/// tienen que ver con quién publica.
int meGustaDe(int seguidores, int azar, {bool viral = false}) {
  final double tasa = 0.004 + (azar % 1000) / 1000 * 0.026;
  final int base = (seguidores * tasa * (viral ? 3 : 1)).round();
  return base < 2 ? 2 + azar % 5 : base;
}
