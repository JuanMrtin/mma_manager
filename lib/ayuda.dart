// Que el juego se entienda solo, sin quitarle nada. Sin interfaz (se pinta en
// lib/widgets/ayuda_ui.dart):
//
// - Los primeros pasos de una carrera nueva: qué toca ahora y por qué, uno cada
//   vez, en el Inicio. Se dan por hechos mirando la partida (`Manager.primerosPasos`).
// - Para qué sirve cada app del móvil: sale la primera vez que se abre y vuelve
//   con el «?» de su cabecera.
// - Qué es cada medidor, al tocarlo.
//
// Una app nueva del móvil, con su línea en [kParaQueSirve]
// (test/ayuda_test.dart mira que no falte ninguna).
import 'deportes_de_la_partida.dart';
import 'fighter.dart';
import 'manager.dart';
import 'realismo_config.dart';
import 'realismo_de_la_partida.dart';
import 'vivir_del_deporte.dart';

/// Un paso: qué hacer, por qué y adónde lleva tocarlo ('inicio', 'gym',
/// 'establo', 'prepelea', 'desarrollo' o 'app:<id>').
class PasoInicial {
  final String id, titulo, porque, destino;
  final bool Function(Manager m) hecho;

  /// Hoy se puede hacer.
  final bool Function(Manager m) cabe;

  const PasoInicial(this.id, this.titulo, this.porque, this.destino, this.hecho, [this.cabe = _siempre]);
  static bool _siempre(Manager m) => true;
}

bool _nunca(Manager m) => false;
bool _haPeleado(Manager m) => m.currentFighter.history.isNotEmpty;

final PasoInicial _entreno = PasoInicial('entreno', 'Elige qué entrenar', 'Una o dos habilidades. Las que marques son las que suben.', 'gym', (m) => m.selectedTrainSkills.isNotEmpty);
const PasoInicial _mejora = PasoInicial('mejora', 'Mira en qué puedes mejorar', 'Tus atributos, lo que has subido y hasta dónde puedes llegar.', 'desarrollo', _nunca);
const PasoInicial _ano = PasoInicial('ano', 'Mira qué te pide el año', 'Los objetivos pagan si los cumples. Están en la Agenda, con todo lo que tiene fecha.', 'app:agenda', _nunca);
final PasoInicial _gente = PasoInicial('gente', 'Ve a ver a los tuyos', 'Tienes unas tardes libres cada mes. Si no apareces, se nota en casa.', 'app:mi-vida', _nunca, (m) => m.activo(Sistema.familia));

/// Los del peleador, por orden.
final List<PasoInicial> kPasosDelPeleador = [
  PasoInicial('contrato', 'Firma tu primer contrato', 'Sin contrato no hay peleas. La oferta sale en Inicio; si no hay ninguna, avanza días.', 'inicio', (m) => m.currentLeague != null || _haPeleado(m)),
  _entreno,
  PasoInicial('fecha', 'Avanza hasta tener una pelea', 'Cada avance son dos días. La oferta de pelea llega sola.', 'inicio', (m) => m.scheduledFight != null || _haPeleado(m)),
  PasoInicial('rival', 'Mira a tu rival y elige un plan', 'Cómo gana, cómo pierde y por dónde entrarle.', 'prepelea', _haPeleado, (m) => m.scheduledFight != null),
  _mejora,
  PasoInicial('pelea', 'Llega al día de la pelea', 'Sigue avanzando. Descansa al final: se pelea mejor fresco.', 'inicio', _haPeleado, (m) => m.scheduledFight != null),
  PasoInicial('marca', 'Busca una marca que te pague', 'Es dinero cada mes sin pelear. Sale en la app Marcas.', 'app:marcas', (m) => m.activeSponsors.isNotEmpty, _haPeleado),
  const PasoInicial('esquina', 'Mira quién va a tu esquina', 'Te preparan, te cortan el peso y te hablan entre asaltos.', 'app:esquina', _nunca, _haPeleado),
  _ano,
  _gente,
];

/// Los de quien vive de otro deporte.
final List<PasoInicial> kPasosDeOtroDeporte = [
  _entreno,
  const PasoInicial('donde', 'Busca dónde competir', 'Se empieza por lo de casa y se sube ganando. Cada sitio dice qué pide.', 'app:deportes', _nunca),
  PasoInicial('compite', 'Compite por primera vez', 'Apúntate a algo y avanza días hasta que llegue.', 'inicio', (m) => m.deportesTocados.any((f) => f.combates.isNotEmpty)),
  _mejora,
  _ano,
  _gente,
];

/// Los del entrenador.
final List<PasoInicial> kPasosDelEntrenador = [
  PasoInicial('semana', 'Pasa tu primera semana', 'En Inicio dices qué trabaja cada uno. Luego, avanza.', 'inicio', (m) => m.trainingSessions > 0 || _haPeleado(m)),
  PasoInicial('suPelea', 'Que uno de los tuyos tenga pelea', 'Mira las ofertas en Inicio y tu establo.', 'establo', (m) => m.scheduledFight != null || m.agendaDelEstablo.isNotEmpty || _haPeleado(m)),
  PasoInicial('segundo', 'Ficha a otro peleador', 'En la pestaña Establo, abre «Fichar y ojear».', 'establo', (m) => m.companeros.isNotEmpty),
  PasoInicial('clases', 'Abre clases en tu gimnasio', 'Los socios pagan cada mes, gane o pierda tu gente.', 'app:tuGimnasio', (m) => m.clasesAbiertas),
  _ano,
];

extension PrimerosPasos on Manager {
  List<PasoInicial> get _susPasos => entrenando ? kPasosDelEntrenador : viveDeOtroDeporte ? kPasosDeOtroDeporte : kPasosDelPeleador;

  bool _estaHecho(PasoInicial p) => primerosPasos!.contains(p.id) || p.hecho(this);

  /// El que toca ahora; null, ya los has dado todos o no los quieres.
  PasoInicial? get pasoQueToca {
    if (primerosPasos == null || isRetired) return null;
    for (final p in _susPasos) {
      if (!_estaHecho(p) && p.cabe(this)) return p;
    }
    return null;
  }

  /// Por cuál vas y cuántos son.
  (int, int) get cuentaDePasos => primerosPasos == null ? (0, 0) : (_susPasos.where(_estaHecho).length, _susPasos.length);

  /// Has estado en [donde]: los pasos que eran ir a mirarlo quedan dados.
  void hasEstadoEn(String donde) {
    if (primerosPasos == null) return;
    for (final p in _susPasos) {
      if (p.destino == donde && identical(p.hecho, _nunca) || p.id == 'rival' && donde == 'prepelea') primerosPasos!.add(p.id);
    }
  }
}

/// Lo que conviene hoy, para quien juega con consejos, y si es descansar. null:
/// no hay nada que decir (de baja, sin nada elegido, o no quieres consejos).
({String texto, bool descansar})? queConvieneHoy(Manager m) {
  if (m.primerosPasos == null || m.isRetired || m.entrenando || m.injuredWeeks > 0) return null;
  final int faltan = m.scheduledFight == null ? 99 : m.weeksUntilFight();
  if (m.fatigue >= 75) return (texto: 'Hoy conviene descansar: tan cansado aprendes poco y te puedes lesionar.', descansar: true);
  if (faltan <= 3 && m.fatigue >= 25) return (texto: 'Hoy conviene descansar: la pelea está cerca y se pelea mejor fresco.', descansar: true);
  if (m.fatigue >= 45) return (texto: 'Puedes entrenar, pero ya vas cargado. Descansa pronto.', descansar: false);
  if (m.scheduledFight != null) return (texto: 'Hoy conviene entrenar: vas fresco y aún hay tiempo hasta la pelea.', descansar: false);
  return (texto: 'Hoy conviene entrenar: vas fresco.', descansar: false);
}

/// Para qué sirve cada app del móvil: una frase y lo que se hace en ella.
const Map<String, (String, List<String>)> kParaQueSirve = {
  'imagen': ('Lo que haces fuera del gimnasio.', ['Elige tu canción de entrada.', 'Firmas y apariciones: seguidores o dinero, a cambio de cansarte un poco.']),
  'video': ('Estudiar a los rivales de tu gente.', ['Mira cómo pelea el próximo rival y prepara el plan.', 'Un rival estudiado es ventaja para el tuyo en la jaula.']),
  'tuGimnasio': ('El gimnasio como negocio.', ['Abre clases: los socios pagan cada mes.', 'Haz pruebas para encontrar chavales, y cursos para saber más tú.']),
  'despacho': ('Tu promotora, a mano.', ['Patrocinador principal, derechos de fuera, la gala del año.', 'El cartel y los fichajes se llevan desde el selector de arriba.']),
  'contactos': ('A quién llamas para mover a tus clientes.', ['Cuida la relación con cada promotora: abre puertas.', 'Las pujas por tus clientes también llegan aquí.']),
  'laMesa': ('Comentar peleas en televisión.', ['Cada noche que comentas, cobras.', 'Lo que digas te gana amigos o enemigos.']),
  'cuentas': ('Lo que entra y lo que sale de tus negocios.', ['Míralo antes de gastar: el mes se paga entero.']),
  'equipo': ('Quien trabaja contigo.', ['Cada uno hace subir una cosa y cobra lo suyo.', 'Si les va mejor fuera, se pueden ir.']),
  'buzon': ('Los avisos que no corren prisa.', ['Récords, premios y lo que tu equipo ha resuelto.', 'Leerlo no cambia nada: es para enterarte.']),
  'mensajes': ('Te escribe la gente que conoces.', ['Lo que contestas cuenta: lo recuerdan.', 'El globo rojo dice cuántos esperan.']),
  'prensa': ('Lo que se cuenta del mundo y de ti.', ['Crónicas, fichajes y reportajes.', 'Toca una noticia para leerla entera.']),
  'redes': ('Tus seguidores y lo que dicen de ti.', ['Aquí se mira lo que se habla; con pelea firmada, puedes picar a tu rival o respetarle.', 'Los seguidores suben ganando y dando que hablar.']),
  'tubo': ('Vídeos del mundo de la pelea.', ['Análisis, previas y lo que opinan de ti.', 'Es para mirar: aquí no se decide nada.']),
  'marcas': ('Marcas que te pagan cada mes.', ['Firma hasta llenar los huecos.', 'Lee la letra pequeña: algunas exigen cosas a cambio.']),
  'banco': ('Tu dinero, línea a línea.', ['Lo que entra y lo que se va cada mes.', 'Si te quedas en rojo, aquí ves por qué.']),
  'inversiones': ('Dinero que trabaja por ti.', ['Negocios que pagan cada mes y devuelven lo puesto al terminar.', 'Participaciones en promotoras: caras, y rinden más si suben en popularidad.', 'Siguen siendo tuyas cuando dejes de pelear.']),
  'patrimonio': ('En qué convertir el dinero.', ['Tu casa, la de tus padres y otras compras grandes.', 'Algunas ayudan a descansar; todas cuestan mantenerlas.']),
  'mi-vida': ('Los tuyos y tu tiempo.', ['Ve a ver a tu gente con las tardes libres del mes.', 'Si faltas mucho, en casa se nota.', 'Tu bolsillo, tus deudas y cómo te ven.']),
  'promotora': ('Tu contrato y lo que piensan de ti.', ['Las peleas que te quedan y lo que cobras.', 'Mira si están contentos contigo: se nota al renovar.']),
  'agente': ('Quien te busca peleas y negocia por ti.', ['Se lleva un porcentaje de cada bolsa.', 'Uno bueno cobra más y te consigue mejores tratos.']),
  'esquina': ('Los que te preparan y te hablan entre asaltos.', ['Cada uno ayuda en algo: el peso, los cortes o la táctica.', 'La esquina cobra por pelea.']),
  'negocios': ('Lo que ganas fuera de la jaula.', ['Una academia que paga cada mes, tu marca, tus inversiones.', 'Desde aquí montas también una promotora o una agencia.']),
  'clinica': ('Tu cuerpo.', ['Tus lesiones, tu cabeza y si los médicos te dejan pelear.', 'El servicio médico frena lo que quitan la edad y los golpes.']),
  'agenda': ('Todo lo que tiene fecha.', ['Peleas, plazos y pagos, por orden.', 'Los objetivos del año y lo que te falta para cumplirlos.']),
  'cartas': ('Tu colección de cartas.', ['Se ganan peleando y con los años; tócalas para ver por qué las tienes.', 'Una vez al mes, un sobre gratis de A Sobre Limpio.', 'Con tres repetidas, otra mejor.']),
  'logros': ('Lo que has conseguido.', ['Cada logro dice cómo se saca.']),
  'deportes': ('Los otros deportes.', ['Mira qué pide cada sitio para competir y apúntate.', 'Puedes hacerlo de vez en cuando o vivir de ello.']),
  'vitrina': ('Tus cinturones y tu historia.', ['Cada cinturón, con sus noches.', 'Tu carrera contada desde el principio.']),
  'archivo': ('Tus números y los récords de cada promotora.', ['Para mirar cómo vas y a quién persigues.']),
  'guia': ('El juego explicado, por capítulos.', ['Busca cualquier palabra que no entiendas.']),
  'vestuario': ('Has encontrado el vestuario.', ['Lo que hay aquí no lo sabe todo el mundo.']),
};

/// Qué es cada habilidad que se entrena, sin dar nada por sabido.
const Map<String, String> kQueHaceCadaHabilidad = {
  kJab: 'El golpe recto y rápido con la mano de delante.',
  kCruzado: 'El golpe fuerte con la mano de atrás.',
  kGancho: 'Golpes curvos, de cerca.',
  kPatadas: 'A la pierna, al cuerpo y a la cabeza.',
  kMovimiento: 'Moverte para que no te alcancen.',
  kDerribo: 'Llevar al otro al suelo.',
  kClinch: 'Pelear agarrados, de pie.',
  kControlSuelo: 'Mantenerle debajo una vez en el suelo.',
  kGuardWork: 'Defenderte y atacar con la espalda en el suelo.',
  kEstrang: 'Acabar la pelea por el cuello.',
  kLlaves: 'Acabar la pelea por un brazo o una pierna.',
  kDefSub: 'Que no te acaben a ti con una llave o una estrangulación.',
  kSprawl: 'Echar las piernas atrás para que no te derriben.',
  kDefClinch: 'Soltarte cuando te agarran de pie.',
};

/// Qué es cada medidor del Inicio.
const Map<String, (String, List<String>)> kQueEs = {
  'fatiga': ('Fatiga', ['Lo cansado que estás. Sube al entrenar y baja al descansar.', 'Cuanta más tienes, menos aprendes en cada sesión.', 'Con pelea firmada, no pases del 85 %: los médicos te la quitan. Y llega fresco.']),
  'moral': ('Moral', ['Tus ganas. Sube al ganar y con lo que te va bien; baja al perder y con los disgustos.', 'Con la moral baja peleas peor.', 'Tu gente, los descansos y las victorias la levantan.']),
};
