// Los momentos grandes que se ven como una escena: salir a la jaula (y el cara a
// cara con el rival), ganar un cinturón, el segundo peso, defenderlo, el oro, el
// debut, firmar, retirarte, volver, abrir tu gimnasio, tu pupilo campeón, tu
// hijo peleador, el más rico, casarte y tener un hijo. El jugador (diciembre de 2026): "animaciones como
// cuando ganas un cinturón... cinemáticas chulas, nada cutre y que vayan
// fluidas".
//
// Sin UI: aquí solo está qué pasó. La partida los deja en una cola
// (`Manager.cinesPendientes`, que no se guarda) y la pantalla los enseña
// (widgets/cinematica_ui.dart). No deciden nada: solo se ven.
import 'disciplinas.dart' show Deporte;
import 'imagen.dart' show EfectoDeSalida;
import 'portadas.dart';

enum TipoDeCine {
  salida,
  campeon,
  retenido,
  interino,
  oro,
  debut,
  fichaje,
  retirada,
  gimnasio,
  boda,
  hijo,
  portada,
  doble,
  pupilo,
  heredero,
  rico,
  regreso,
  salon,
}

/// Las de ganar algo: de la misma noche, una sola.
bool esCineDeTitulo(TipoDeCine t) =>
    t == TipoDeCine.campeon ||
    t == TipoDeCine.doble ||
    t == TipoDeCine.retenido ||
    t == TipoDeCine.interino ||
    t == TipoDeCine.oro;

class Cine {
  const Cine({
    required this.tipo,
    required this.nombre,
    this.detalle = '',
    this.rival = '',
    this.record = '',
    this.apodo = '',
    this.lugar = '',
    this.org = '',
    this.siglas = '',
    this.peso = '',
    this.deporte,
    this.porTitulo = false,
    this.portada,
    this.junto = '',
    this.recordRival = '',
    this.apodoRival = '',
    this.antes,
    this.bandera = '',
    this.capucha = false,
    this.efecto = EfectoDeSalida.deSiempre,
    this.camiseta = -1,
    this.publico = 0,
  });

  final TipoDeCine tipo;

  /// De quién es la escena (lo que escribió el jugador: no se traduce).
  final String nombre;

  /// La línea de abajo, en español (la traduce la pantalla).
  final String detalle;

  final String rival, record, apodo, lugar;

  /// Para pintar el cinturón: clave de la promotora, sus siglas y el peso.
  final String org, siglas, peso;

  /// Para el fondo, cuando no es MMA.
  final Deporte? deporte;

  /// La salida a la jaula de una pelea por un título.
  final bool porTitulo;

  /// La portada de revista de ese título (lib/portadas.dart).
  final Portada? portada;

  /// Quien sale a su lado: tú, junto a tu pupilo o a tu hijo.
  final String junto;

  /// Para el cara a cara de la salida a la jaula.
  final String recordRival, apodoRival;

  /// El cinturón que ya tenías, al ser campeón de dos pesos.
  final Portada? antes;

  /// Tu manera de salir (lib/imagen.dart): con la bandera de este país ('' sin
  /// ella), con capucha y con qué luces.
  final String bandera;
  final bool capucha;
  final EfectoDeSalida efecto;

  /// El color de tu camiseta en la grada (índice de [kColoresDeRopa], -1 si no
  /// la vendes) y qué parte del público la lleva.
  final int camiseta;
  final double publico;
}

/// Lo que se junta en la cola: como mucho unas pocas, y de ganar un título una.
void apuntarCine(List<Cine> cola, Cine c, {bool manda = false}) {
  if (esCineDeTitulo(c.tipo)) {
    final int i = cola.indexWhere((x) => esCineDeTitulo(x.tipo));
    if (i >= 0) {
      if (manda) cola[i] = c;
      return;
    }
  } else if (cola.any((x) => x.tipo == c.tipo)) {
    return;
  }
  cola.add(c);
  if (cola.length > 4) cola.removeAt(0);
}
