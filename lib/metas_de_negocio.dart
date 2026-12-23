// Las metas de tus negocios: lo que te propones como promotor y como agente, y
// lo que te da cumplirlas. Sin UI: el Manager las revisa cada mes y tras cada
// evento, y las cumplidas se guardan en `SegundaVida.logros`.
//
// Propuesta elegida por el jugador (diciembre de 2026): "metas y logros del
// promotor y del agente, con recompensa".
import 'despues.dart';
import 'entrenador.dart';

enum OficioDeMeta { promotora, agencia, mesa, entrenador }

/// Lo que miran las metas: tus dos negocios y lo que hay que buscar en el
/// mundo (los clientes que pelean en la UFA).
class EstadoDeLosNegocios {
  final Promotora? promotora;
  final Agencia? agencia;
  final int clientesEnLaUfa;

  /// La mesa de comentaristas y tu carrera de entrenador.
  final MesaDeComentarista? mesa;
  final CarreraDeEntrenador? entrenador;
  const EstadoDeLosNegocios({this.promotora, this.agencia, this.clientesEnLaUfa = 0, this.mesa, this.entrenador});

  /// Noches narradas.
  int get noches => (mesa?.aciertos ?? 0) + (mesa?.fallos ?? 0);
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
  // La mesa.
  MetaDeNegocio('m_noche1', OficioDeMeta.mesa, 'Probando, probando', 'Narra tu primera estelar.', (e) => (e.noches, 1), dinero: 1000),
  MetaDeNegocio('m_noches10', OficioDeMeta.mesa, 'Sin guion', 'Narra diez estelares.', (e) => (e.noches, 10), dinero: 5000, nombre: 2),
  MetaDeNegocio('m_noches50', OficioDeMeta.mesa, 'De la casa', 'Narra cincuenta estelares.', (e) => (e.noches, 50), dinero: 25000, nombre: 3),
  MetaDeNegocio('m_noches120', OficioDeMeta.mesa, 'Media vida al micro', 'Narra ciento veinte estelares.', (e) => (e.noches, 120),
      dinero: 60000, nombre: 4),
  MetaDeNegocio('m_aciertos25', OficioDeMeta.mesa, 'Ojo clínico', 'Acierta veinticinco pronósticos.', (e) => (e.mesa?.aciertos ?? 0, 25),
      dinero: 12000, nombre: 2),
  MetaDeNegocio('m_aciertos80', OficioDeMeta.mesa, 'Lo dijo antes', 'Acierta ochenta pronósticos.', (e) => (e.mesa?.aciertos ?? 0, 80),
      dinero: 40000, nombre: 3),
  MetaDeNegocio('m_cree70', OficioDeMeta.mesa, 'Te creen', 'Llega a 70 de credibilidad.', (e) => (e.mesa?.credibilidad ?? 0, 70),
      dinero: 8000, nombre: 2),
  MetaDeNegocio('m_cree90', OficioDeMeta.mesa, 'Palabra de comentarista', 'Llega a 90 de credibilidad.',
      (e) => (e.mesa?.credibilidad ?? 0, 90), dinero: 30000, nombre: 3),
  MetaDeNegocio('m_casa85', OficioDeMeta.mesa, 'Silla con tu nombre', 'Llega a 85 con la promotora que retransmites.',
      (e) => (e.mesa?.relacion ?? 0, 85), dinero: 15000, nombre: 2),
  MetaDeNegocio('m_ufa', OficioDeMeta.mesa, 'La mesa grande', 'Siéntate en la mesa de la UFA.',
      (e) => (_si(e.mesa?.cadena == 'UFA'), 1), dinero: 30000, nombre: 3),
  // Entrenar.
  MetaDeNegocio('e_gana1', OficioDeMeta.entrenador, 'La otra esquina', 'Gana tu primera pelea como entrenador.',
      (e) => (e.entrenador?.victorias ?? 0, 1), dinero: 1000),
  MetaDeNegocio('e_gana10', OficioDeMeta.entrenador, 'Diez manos levantadas', 'Gana diez peleas con tus pupilos.',
      (e) => (e.entrenador?.victorias ?? 0, 10), dinero: 6000, nombre: 2),
  MetaDeNegocio('e_gana40', OficioDeMeta.entrenador, 'Un método', 'Gana cuarenta peleas con tus pupilos.',
      (e) => (e.entrenador?.victorias ?? 0, 40), dinero: 30000, nombre: 3),
  MetaDeNegocio('e_campeon', OficioDeMeta.entrenador, 'Cinturón ajeno', 'Haz campeón a uno de los tuyos.',
      (e) => (e.entrenador?.campeones.length ?? 0, 1), dinero: 15000, nombre: 4),
  MetaDeNegocio('e_campeones3', OficioDeMeta.entrenador, 'No fue suerte', 'Haz campeones a tres de los tuyos.',
      (e) => (e.entrenador?.campeones.length ?? 0, 3), dinero: 50000, nombre: 5),
  MetaDeNegocio('e_nivel4', OficioDeMeta.entrenador, 'Te preguntan a ti', 'Llega al nivel 4 de entrenador.',
      (e) => (e.entrenador?.nivel ?? 0, 4), dinero: 8000, nombre: 2),
  MetaDeNegocio('e_nivel8', OficioDeMeta.entrenador, 'Se cita tu nombre', 'Llega al nivel 8 de entrenador.',
      (e) => (e.entrenador?.nivel ?? 0, 8), dinero: 40000, nombre: 4),
  MetaDeNegocio('e_premio', OficioDeMeta.entrenador, 'Entrenador del año', 'Gana el premio al entrenador del año.',
      (e) => (e.entrenador?.premios.length ?? 0, 1), dinero: 20000, nombre: 3),
  MetaDeNegocio('e_establo25', OficioDeMeta.entrenador, 'La pared llena', 'Que tu establo gane veinticinco peleas.',
      (e) => (e.entrenador?.victoriasDelEstablo ?? 0, 25), dinero: 15000, nombre: 2),
  MetaDeNegocio('e_escuela3', OficioDeMeta.entrenador, 'Los tuyos enseñan', 'Que tres de los que entrenaste sean entrenadores.',
      (e) => (e.entrenador?.escuela.length ?? 0, 3), dinero: 20000, nombre: 3),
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
