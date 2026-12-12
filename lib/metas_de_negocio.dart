// Las metas de tus negocios: lo que te propones como promotor y como agente, y
// lo que te da cumplirlas. Sin UI: el Manager las revisa cada mes y tras cada
// evento, y las cumplidas se guardan en `SegundaVida.logros`.
//
// Propuesta elegida por el jugador (diciembre de 2026): "metas y logros del
// promotor y del agente, con recompensa".
import 'despues.dart';

enum OficioDeMeta { promotora, agencia }

/// Lo que miran las metas: tus dos negocios y lo que hay que buscar en el
/// mundo (los clientes que pelean en la UFA).
class EstadoDeLosNegocios {
  final Promotora? promotora;
  final Agencia? agencia;
  final int clientesEnLaUfa;
  const EstadoDeLosNegocios({this.promotora, this.agencia, this.clientesEnLaUfa = 0});
}

class MetaDeNegocio {
  final String id;
  final OficioDeMeta oficio;
  final String titulo;
  final String texto;

  /// Lo que llevas y lo que hace falta.
  final (int, int) Function(EstadoDeLosNegocios e) progreso;

  /// Dinero (a la caja de la promotora, o a tu cuenta si eres agente) y
  /// prestigio o fama.
  final int dinero;
  final int nombre;

  const MetaDeNegocio(this.id, this.oficio, this.titulo, this.texto, this.progreso,
      {this.dinero = 0, this.nombre = 1});

  bool cumplida(EstadoDeLosNegocios e) {
    final (int llevas, int hace) = progreso(e);
    return llevas >= hace;
  }
}

int _si(bool b) => b ? 1 : 0;

final List<MetaDeNegocio> kMetasDeNegocio = [
  // La promotora.
  MetaDeNegocio('p_evento1', OficioDeMeta.promotora, 'Se abren las puertas', 'Celebra tu primer evento.',
      (e) => (e.promotora?.eventos ?? 0, 1), dinero: 5000),
  MetaDeNegocio('p_eventos10', OficioDeMeta.promotora, 'Diez noches', 'Celebra diez eventos.',
      (e) => (e.promotora?.eventos ?? 0, 10), dinero: 20000, nombre: 2),
  MetaDeNegocio('p_eventos50', OficioDeMeta.promotora, 'Una institución', 'Celebra cincuenta eventos.',
      (e) => (e.promotora?.eventos ?? 0, 50), dinero: 150000, nombre: 3),
  MetaDeNegocio('p_publico1k', OficioDeMeta.promotora, 'Mil gargantas', 'Mete a mil personas en una noche.',
      (e) => (e.promotora?.mejorEntrada ?? 0, 1000), dinero: 10000),
  MetaDeNegocio('p_publico5k', OficioDeMeta.promotora, 'Pabellón lleno', 'Mete a cinco mil personas en una noche.',
      (e) => (e.promotora?.mejorEntrada ?? 0, 5000), dinero: 40000, nombre: 2),
  MetaDeNegocio('p_publico15k', OficioDeMeta.promotora, 'Noche de estadio', 'Mete a quince mil personas en una noche.',
      (e) => (e.promotora?.mejorEntrada ?? 0, 15000), dinero: 150000, nombre: 3),
  MetaDeNegocio('p_campeones3', OficioDeMeta.promotora, 'Tres cinturones', 'Ten tres campeones a la vez.',
      (e) => (e.promotora?.masCampeones ?? 0, 3), dinero: 30000, nombre: 2),
  MetaDeNegocio('p_tele', OficioDeMeta.promotora, 'En la tele', 'Firma con una cadena.',
      (e) => (_si(e.promotora?.tele != null), 1), dinero: 15000),
  MetaDeNegocio('p_ppv', OficioDeMeta.promotora, 'Pago por visión', 'Haz un evento en PPV.',
      (e) => (_si(e.promotora?.cuentas.any((c) => c.concepto == 'PPV' && c.importe > 0) ?? false), 1),
      dinero: 50000, nombre: 2),
  MetaDeNegocio('p_fans10k', OficioDeMeta.promotora, 'Diez mil fieles', 'Llega a diez mil aficionados.',
      (e) => (e.promotora?.fans ?? 0, 10000), dinero: 20000),
  MetaDeNegocio('p_fans100k', OficioDeMeta.promotora, 'Marca global', 'Llega a cien mil aficionados.',
      (e) => (e.promotora?.fans ?? 0, 100000), dinero: 200000, nombre: 3),
  MetaDeNegocio('p_ufa', OficioDeMeta.promotora, 'Escaparate de la UFA', 'Vende a uno de los tuyos a la UFA.',
      (e) => (e.promotora?.vendidosALaUfa ?? 0, 1), dinero: 25000, nombre: 2),
  MetaDeNegocio('p_torneo', OficioDeMeta.promotora, 'Cuadro cerrado', 'Termina un torneo de tu promotora.',
      (e) => (e.promotora?.torneosCelebrados ?? 0, 1), dinero: 20000, nombre: 2),
  MetaDeNegocio('p_superar', OficioDeMeta.promotora, 'Por encima de la UFA', 'Supera a la UFA.',
      (e) => (_si(e.promotora?.superasteALaUfa ?? false), 1), dinero: 1000000, nombre: 5),
  MetaDeNegocio('p_caja1m', OficioDeMeta.promotora, 'Caja de un millón', 'Ten un millón en la caja.',
      (e) => (e.promotora?.caja ?? 0, 1000000), nombre: 2),
  // La agencia.
  MetaDeNegocio('a_cliente1', OficioDeMeta.agencia, 'Primer cliente', 'Representa a tu primer peleador.',
      (e) => (e.agencia?.representados.length ?? 0, 1), dinero: 2000),
  MetaDeNegocio('a_clientes5', OficioDeMeta.agencia, 'Cartera', 'Representa a cinco peleadores a la vez.',
      (e) => (e.agencia?.representados.length ?? 0, 5), dinero: 10000, nombre: 3),
  MetaDeNegocio('a_titulo', OficioDeMeta.agencia, 'Tu primer cinturón', 'Que uno de los tuyos gane un título.',
      (e) => (e.agencia?.titulos ?? 0, 1), dinero: 15000, nombre: 4),
  MetaDeNegocio('a_titulos5', OficioDeMeta.agencia, 'Fábrica de campeones', 'Que los tuyos ganen cinco títulos.',
      (e) => (e.agencia?.titulos ?? 0, 5), dinero: 60000, nombre: 6),
  MetaDeNegocio('a_ufa', OficioDeMeta.agencia, 'En la UFA', 'Ten a un cliente peleando en la UFA.',
      (e) => (e.clientesEnLaUfa, 1), dinero: 20000, nombre: 4),
  MetaDeNegocio('a_ganado100k', OficioDeMeta.agencia, 'Cien mil en comisiones', 'Gana cien mil en comisiones.',
      (e) => (e.agencia?.ganado ?? 0, 100000), dinero: 10000, nombre: 2),
  MetaDeNegocio('a_ganado1m', OficioDeMeta.agencia, 'Agente de estrellas', 'Gana un millón en comisiones.',
      (e) => (e.agencia?.ganado ?? 0, 1000000), dinero: 100000, nombre: 5),
  MetaDeNegocio('a_patrocinios3', OficioDeMeta.agencia, 'Buen vendedor', 'Ten tres patrocinios para tus clientes a la vez.',
      (e) => (e.agencia?.patrocinios.length ?? 0, 3), dinero: 10000, nombre: 2),
  MetaDeNegocio('a_fama50', OficioDeMeta.agencia, 'Un nombre en el oficio', 'Llega a 50 de fama como agente.',
      (e) => (e.agencia?.fama ?? 0, 50), dinero: 25000),
  MetaDeNegocio('a_fama80', OficioDeMeta.agencia, 'El agente que todos quieren', 'Llega a 80 de fama como agente.',
      (e) => (e.agencia?.fama ?? 0, 80), dinero: 100000),
];

/// El valor de una promotora si la vendes: la caja menos lo que debe, los
/// aficionados, el nombre, la tele y los contratos de los suyos ([plantilla]:
/// lo que vale en el mercado cada uno, por pelea).
int valorDePromotora(Promotora p, {required int plantilla}) {
  final int nombre = p.prestigio * p.prestigio * 100;
  final int tele = (p.tele?.porEvento ?? 0) * 4;
  return (p.caja - p.deuda + p.fans * 2 + nombre + tele + plantilla * 3 + p.campeones.length * 20000)
      .clamp(0, 1 << 40);
}

/// El valor de una agencia si la vendes: la fama y lo que sacas a tus
/// clientes ([cartera]: la suma de sus bolsas de mercado).
int valorDeAgencia(Agencia a, {required int cartera}) =>
    (a.fama * a.fama * 150 + cartera * a.comision * 6 ~/ 100 * 4 + a.titulos * 15000 + a.patrocinios.length * 10000)
        .clamp(0, 1 << 40);
