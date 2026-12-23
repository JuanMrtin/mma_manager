// Lo que se dice cuando quieren llevarse a alguien de tu equipo
// (lib/oferta_al_tecnico.dart). Cada cual habla a su manera, en un sitio
// distinto y por su motivo: dos carreras no cuentan la misma escena.
//
// Una frase, un texto: se traducen enteras (tool/traduccion/tecnicos.txt).
// Aquí no se dice nunca una probabilidad: se ve en la cara.
import 'fighter.dart' show cifraCorta;
import 'oferta_al_tecnico.dart';
import 'tecnico.dart';

/// Un sueldo se dice entero mientras quepa: de $1.600 a $1.650 hay diferencia.
String cifraClara(int n) => n.abs() < 10000 ? '$n' : cifraCorta(n);

T _uno<T>(List<T> l, int voz) => l[voz.abs() % l.length];

/// Dónde habláis.
String dondeHablais(int voz) => _uno(const [
      'El gimnasio se ha quedado vacío. Solo hay una luz encendida, la del ring.',
      'Una cafetería enfrente del gimnasio. Dos cafés que nadie toca.',
      'El aparcamiento, de noche. Tiene las llaves del coche en la mano.',
      'El vestuario, después de entrenar. Se sienta en el banco de enfrente.',
      'Te pide que le ayudes a recoger las manoplas. Sabes que no es por las manoplas.',
      'Llueve. Os resguardáis bajo la marquesina de la entrada.',
      'Las seis de la mañana. Ha llegado antes que tú, y nunca llega antes que tú.',
      'La grada de un pabellón vacío, el día después de una velada.',
      'En el coche, a la vuelta. Baja la radio y no arranca la conversación.',
      'La lavandería de al lado. Las toallas dan vueltas y nadie habla.',
      'Un banco del parque donde corréis. Hoy no lleva el cronómetro.',
      'La azotea del gimnasio. Nunca habíais subido.',
      'El pasillo de un hotel, de madrugada. Tampoco puede dormir.',
      'Su casa. Es la primera vez que te invita a su casa.',
      'La sala de vídeo. En la pantalla, parada, tu última pelea.',
      'Un tren con retraso. Tenéis una hora y ninguna excusa.',
    ], voz);

/// Lo primero que te dice.
String loPrimero(Motivo m, int voz) => _uno(switch (m) {
      Motivo.dinero => const [
          'No me gusta hablar de esto. Pero hago cuentas a fin de mes y no salen.',
          'Me han puesto un número delante. Llevo dos noches sin dormir por ese número.',
          '¿Sabes lo que cobra la gente que hace mi trabajo? Yo no lo sabía. Ahora sí.',
          'Tú has subido. Me alegro. Pero yo sigo cobrando como el primer día.',
        ],
      Motivo.techo => const [
          'Llevo años preparando a gente para noches grandes. Quiero estar en una antes de que se me pase.',
          'Aquí ya sé cómo es cada día. Y me asusta que me dé igual.',
          'Me ofrecen entrenar para cinturones. No sé cuántas veces más me van a llamar.',
          'No sé si te puedo llevar más arriba. Y no sé si tú quieres subir.',
        ],
      Motivo.reconocimiento => const [
          'Cuando ganas, sale tu foto. Cuando pierdes, preguntan por mí.',
          'No pido un monumento. Pero en todo este tiempo no te he oído decir mi nombre delante de un micrófono.',
          'El otro día un periodista me preguntó a qué me dedico. Estaba en tu esquina.',
          'En la foto de la última pelea me han cortado. Sale mi mano.',
        ],
      Motivo.local => const [
          'Hay un local vacío cerca de mi casa. He ido a verlo tres veces.',
          'No me voy con nadie. Quiero ser quien abra la puerta por las mañanas.',
          'Toda la vida he puesto las toallas en el gimnasio de otra gente.',
        ],
      Motivo.familia => const [
          'En casa me necesitan. Y yo estoy aquí, contándote los asaltos.',
          'Me he perdido demasiadas cosas. No quiero perderme lo que queda.',
          'Anoche me llamaron de casa. No contesté porque estaba viendo a tu rival.',
        ],
      Motivo.cansancio => const [
          'El cuerpo ya no me aguanta las manoplas. Y no sé entrenar desde una silla.',
          'Cada campamento me cuesta un poco más que el anterior. Me ofrecen algo tranquilo.',
          'Ayer me quedé en el coche veinte minutos antes de entrar. No me apetecía. Nunca me había pasado.',
        ],
      Motivo.choque => const [
          'Hay una cosa que no se me va. Lo he intentado, y no se me va.',
          'Aquel día me dejaste sin palabra delante de todos. Desde entonces vengo a trabajar, nada más.',
          'Podemos hacer como que no pasó. Yo lo he hecho durante meses.',
        ],
      Motivo.impagos => const [
          'Hubo meses en que el dinero no llegó. No dije nada. Ahora tengo que decirlo.',
          'Yo también tengo recibos. Y hubo un mes que los pagué con lo de otro.',
        ],
      Motivo.miedo => const [
          'La última vez que caíste conté hasta doce antes de que abrieras los ojos. Todavía los cuento.',
          'No tengo miedo de que pierdas. Tengo miedo de estar ahí cuando no te levantes.',
          'Te vendo las manos y me tiemblan las mías. Así no se puede estar en una esquina.',
        ],
      Motivo.celos => const [
          'Me he enterado de lo que le das a otra gente de este equipo. Por el pasillo me he enterado.',
          'Yo llegué antes. No sé si eso cuenta para algo.',
          'Cuando hay que decidir algo, preguntas. Pero no me preguntas a mí.',
        ],
      Motivo.amor => const [
          'Le han dado un trabajo lejos. Y no quiero ver esa mudanza desde la ventana.',
          'He conocido a alguien. Vive a novecientos kilómetros. Ya sé lo que vas a decir.',
          'La última vez elegí el gimnasio. Me quedé con el gimnasio y nada más.',
        ],
      Motivo.salud => const [
          'El martes no fue un atasco. Fue urgencias.',
          'Me han dicho que baje el ritmo. Me lo han dicho con esa voz.',
          'Tengo que contarte algo y no quiero que me mires raro después.',
        ],
      Motivo.pupilo => const [
          'Hay alguien de diecisiete años. No he visto nada igual desde que te vi a ti.',
          'He estado entrenando a alguien los domingos. Debí decírtelo.',
          'Contigo ya sé cómo acaba la historia. Con esa persona, está en la primera página.',
        ],
      Motivo.television => const [
          'Me han hecho una prueba con una cámara delante. No lo hice mal, por lo visto.',
          'Quieren que comente las peleas. Con traje. No te rías.',
        ],
      Motivo.seleccion => const [
          'Me ha llamado la federación. Quieren que lleve la selección.',
          'Un chándal con la bandera. Mi padre lo habría enmarcado.',
        ],
      Motivo.mundo => const [
          'Llevo veinte años enseñando lo mismo. Quiero volver a no saber nada.',
          'Hay un gimnasio en una playa donde nadie me conoce. No me lo quito de la cabeza.',
        ],
    }, voz);

/// Lo que le ofrecen, contado por quien lo ha recibido.
String loQueOfrecen(OfertaAlTecnico o, String sitio, String peleador) => switch (o.destino) {
      Destino.suLocal => 'Se llamaría $sitio. Ya sé hasta dónde iría el ring.',
      _ when o.fachada != null => 'Tengo otra cosa. Prefiero no entrar en detalles.',
      Destino.conLosSuyos => o.motivo == Motivo.amor
          ? 'Allí hay un gimnasio, $sitio. Pagan menos. Ya lo sé.'
          : 'Hay un sitio para mí en $sitio. Se gana menos. Me da igual.',
      Destino.dejarlo => _uno(const [
          'Un despacho, un horario y ningún saco. Eso es lo que me ofrecen.',
          'No me voy a otro sitio. Me voy a casa.',
        ], o.voz),
      Destino.conSuPupilo => 'No hay contrato ni gimnasio. Un garaje, un saco y ganas.',
      Destino.television => 'Dos veladas al mes, un hotel y un micrófono. Y pagan bien.',
      Destino.seleccion => 'Es para cuatro años. No se puede hacer a ratos, dicen.',
      Destino.viajar => 'No me paga nadie. Tengo algo ahorrado y una maleta.',
      Destino.otroGimnasio => o.farol
          ? 'Es un sitio grande. Prefiero no decir cuál todavía.'
          : switch (o.gancho) {
              Gancho.elDeTuRival when peleador.isNotEmpty => '$sitio. Sí: el gimnasio de $peleador. Por eso quería que lo oyeras de mí.',
              Gancho.elDeQuienTeGano when peleador.isNotEmpty =>
                '$sitio. Quieren que lleve a $peleador. Ya sé quién es. Estaba allí aquella noche.',
              Gancho.unViejoConocido => '$sitio. Me llamó alguien que ya trabajó contigo. Dice que es otro mundo.',
              Gancho.unMillonario => '$sitio. Hay alguien con mucho dinero comprando a medio deporte. Ahora me quiere a mí.',
              _ => peleador.isEmpty ? '$sitio. Me quieren allí el mes que viene.' : '$sitio. Llevaría a $peleador.',
            },
    };

/// Lo que ves mientras hablas, según cómo lo va viendo.
String loQueVes(Animo a, int voz) => _uno(switch (a) {
      Animo.cerrado => const [
          'No se ha quitado la chaqueta.',
          'Mira la hora.',
          'Asiente, pero ya no te está escuchando.',
          'Contesta sin levantar la vista del suelo.',
          'Se cruza de brazos.',
        ],
      Animo.dudando => const [
          'Da vueltas a las llaves entre los dedos.',
          'Mira el saco, no a ti.',
          'Abre la boca y la vuelve a cerrar.',
          'Se queda un rato sin decir nada.',
          'Se pasa la mano por la nuca, como cuando pierdes un asalto.',
        ],
      Animo.cerca => const [
          'Deja la chaqueta en la silla.',
          'Se le escapa media sonrisa.',
          'Por primera vez en toda la charla, te mira a los ojos.',
          'Coge una manopla sin darse cuenta.',
          'Respira hondo. Se le han bajado los hombros.',
        ],
    }, voz);

/// Lo que contesta a lo que pones sobre la mesa.
String loQueContesta(OfertaAlTecnico o, Animo a, FormaDeHablar h, {required bool nada, required bool arreglaLoSuyo, required bool masDinero, required int voz}) {
  if (nada) return 'Eso es lo mismo que ya tenía.';
  if (o.farol && masDinero) return 'Eso... sí. Con eso les digo que no.';
  if (arreglaLoSuyo) {
    return _uno(const [
      'Eso no me lo esperaba.',
      '¿Cómo sabías que era eso?',
      'Llevaba meses esperando que alguien lo dijera.',
      'Espera. Repítelo.',
    ], voz);
  }
  // Te dijo que era el dinero, se lo pones y no sirve: hay algo más.
  if (masDinero && o.fachada == Motivo.dinero) {
    return _uno(const [
      'Es lo que te había pedido. No sé por qué no me alegro.',
      'Sí. Eso es lo que dije. Ya.',
    ], voz);
  }
  if (masDinero && o.motivo != Motivo.dinero) {
    return _uno(const [
      'Te lo agradezco. Pero no es el dinero.',
      'Podrías doblarlo y seguiría pensando lo mismo por la noche.',
      'Es mucho. Y no arregla lo que me pasa.',
      'Guárdalo. Te va a hacer más falta a ti.',
    ], voz);
  }
  return switch ((a, h)) {
    (Animo.cerrado, FormaDeHablar.seca) => _uno(const ['No llega.', 'No.'], voz),
    (Animo.cerrado, FormaDeHablar.calida) => _uno(const ['Sé que lo intentas. Pero no llega.', 'No me lo pongas más difícil.'], voz),
    (Animo.cerrado, FormaDeHablar.ironica) => _uno(const ['Con eso me da para el autobús.', 'Has peleado mejor otras veces.'], voz),
    (Animo.cerrado, FormaDeHablar.directa) => _uno(const ['Los otros me quieren ya.', 'Prefiero decírtelo claro: así no.'], voz),
    (Animo.dudando, FormaDeHablar.seca) => _uno(const ['Ya es algo.', 'Sigue.'], voz),
    (Animo.dudando, FormaDeHablar.calida) => _uno(const ['Me lo estás poniendo difícil, y te lo agradezco.', 'No sé qué decirte. De verdad que no lo sé.'], voz),
    (Animo.dudando, FormaDeHablar.ironica) => _uno(const ['Vaya. Hoy vienes con los deberes hechos.', 'Eso lo has ensayado en el espejo.'], voz),
    (Animo.dudando, FormaDeHablar.directa) => _uno(const ['Con esto ya puedo pensarlo.', 'Es mejor de lo que esperaba. No es un sí.'], voz),
    (Animo.cerca, FormaDeHablar.seca) => _uno(const ['Eso está bien.', 'Bien.'], voz),
    (Animo.cerca, FormaDeHablar.calida) => _uno(const ['Dormiría mucho mejor con esto.', 'No sabes lo que significa que lo hayas pensado.'], voz),
    (Animo.cerca, FormaDeHablar.ironica) => _uno(const ['Ahora solo falta que subas las manos.', 'Y yo que traía un discurso de despedida.'], voz),
    (Animo.cerca, FormaDeHablar.directa) => _uno(const ['Con esto les puedo decir que no a la cara.', 'Esto sí es hablar.'], voz),
  };
}

/// Lo que dices tú al ofrecer algo: lo que ha cambiado de verdad.
/// [veces]: por cuánto se multiplica lo de un mes si cobra por pelea.
List<String> loQueDices(Trato antes, Trato ahora, {int veces = 1}) => [
      if (ahora.plus > antes.plus)
        'Te pongo \$${cifraClara((ahora.plus - antes.plus) * veces)} más ${veces > 1 ? 'por pelea' : 'al mes'}, de mi bolsillo.',
      if (ahora.porcentaje > antes.porcentaje) 'Un ${ahora.porcentaje}% de cada bolsa, ganemos o perdamos.',
      for (final g in ahora.gestos.difference(antes.gestos)) dichoDelGesto(g),
    ];

String dichoDelGesto(Gesto g) => switch (g) {
      Gesto.mando => 'En el campamento mandas tú. Y si hay que decirme que no, me lo dices.',
      Gesto.menosHoras => 'Trabaja menos horas. Lo pesado que lo haga otra persona.',
      Gesto.viajes => 'Los viajes a casa los pago yo. Todos los meses.',
      Gesto.socio => 'Abre tu gimnasio. Pongo dinero yo, y sigues en mi esquina.',
      Gesto.perdon => 'Me equivoqué contigo. Te pido perdón.',
      Gesto.adelanto => 'Te pago medio año por adelantado. Mañana.',
      Gesto.promesaPromotora => 'Dame un año. Te llevo a una promotora más grande.',
      Gesto.promesaNombre => 'La próxima que gane, tu nombre es lo primero que digo.',
      Gesto.cuidarte => 'Me hago las pruebas esta semana. Y en el gimnasio, ni un golpe de más.',
      Gesto.traerPupilo => 'Tráelo. Que entrene con nosotros desde mañana.',
      Gesto.compartir => 'Haz las dos cosas. Prefiero la mitad de ti que nada.',
      Gesto.escapada => 'Haz la maleta. Nos vamos un mes los dos, y aprendemos de quien sea.',
      Gesto.traerPareja => 'Que venga aquí. Le buscamos trabajo entre todos.',
      Gesto.medicos => 'Los mejores médicos. Los pago yo, y no se discute.',
    };

String nombreDelGesto(Gesto g) => switch (g) {
      Gesto.mando => 'El mando del campamento',
      Gesto.menosHoras => 'Menos horas',
      Gesto.viajes => 'Los viajes a casa',
      Gesto.socio => 'Dinero para su gimnasio',
      Gesto.perdon => 'Pedirle perdón',
      Gesto.adelanto => 'Medio año por adelantado',
      Gesto.promesaPromotora => 'Prometerle una promotora mayor',
      Gesto.promesaNombre => 'Prometerle el micrófono',
      Gesto.cuidarte => 'Cuidarte más',
      Gesto.traerPupilo => 'Que se traiga a su pupilo',
      Gesto.compartir => 'Que haga las dos cosas',
      Gesto.escapada => 'Un mes fuera, los dos',
      Gesto.traerPareja => 'Traer a su pareja',
      Gesto.medicos => 'Pagarle los médicos',
    };

String detalleDelGesto(Gesto g) => switch (g) {
      Gesto.mando => 'Al resto del equipo no le va a gustar.',
      Gesto.menosHoras => 'Tus sesiones rinden algo menos.',
      Gesto.viajes => 'Se paga cada mes.',
      Gesto.socio || Gesto.adelanto || Gesto.escapada || Gesto.traerPareja || Gesto.medicos => 'Se paga de una vez, si se queda.',
      Gesto.perdon => 'No cuesta dinero. Cuesta decirlo.',
      Gesto.promesaPromotora => 'Tienes un año para cumplirlo.',
      Gesto.promesaNombre => 'Tienes medio año para darle las gracias en público.',
      Gesto.cuidarte => 'Pruebas médicas, y sesiones que rinden algo menos.',
      Gesto.traerPupilo => 'Entrará en tu gimnasio.',
      Gesto.compartir => 'Se queda, pero solo a medias.',
    };

/// Le recuerdas lo vuestro.
String contestaAlRecuerdo(bool bien, int voz) => bien
    ? _uno(const [
        'Me acuerdo de cada asalto de aquella noche.',
        'Eso es jugar sucio. Claro que me acuerdo.',
        'Todavía guardo la venda. No se lo digas a nadie.',
      ], voz)
    : _uno(const [
        'Eso fue entonces.',
        'Yo también me acuerdo. De otra manera.',
      ], voz);

const String kTePlantas = 'Sin mí, nadie te habría llamado.';

String contestaAlPlante(bool bien) => bien
    ? 'Puede que lleves razón. Me fastidia, pero puede.'
    : 'Ahí está. Eso era lo que esperaba no oír.';

const String kTuBendicion = 'Vete si tienes que irte. No te voy a guardar rencor.';
const String kContestaALaBendicion = 'No sabes el peso que me quitas de encima.';
const String kSeLoPiensa = 'Dame unos días. Te lo diré a la cara.';

// ── Lo que puedes hacer además de ofrecer ───────────────────────────────────

const String kQuePasaDeVerdad = 'Eso es lo que me cuentas. Ahora dime qué te pasa.';

/// Lo que contesta si se abre.
String loQueEraDeVerdad(Motivo m) => switch (m) {
      Motivo.dinero => 'Es el dinero. Me daba vergüenza que fuera solo el dinero.',
      Motivo.techo => 'Que no creo que lleguemos. Eso me pasa. Y me odio por pensarlo.',
      Motivo.reconocimiento => 'Que quiero que alguien sepa que existo. Dicho así suena fatal.',
      Motivo.local => 'Que quiero algo mío. Con una puerta. Con mi apellido.',
      Motivo.familia => 'Es mi casa. Me necesitan allí, y me da miedo que lo sepas y me digas que vaya.',
      Motivo.cansancio => 'Que no puedo más. Eso. No puedo más.',
      Motivo.choque => 'Lo de aquel día. Ya sé que hace tiempo. Lo sé.',
      Motivo.impagos => 'Que no me fío. De ti sí. De fin de mes, no.',
      Motivo.miedo => 'Que te van a hacer daño. Y yo te habré dicho que salieras.',
      Motivo.celos => 'Que me siento de segunda. En mi propio equipo.',
      Motivo.amor => 'Hay alguien. No te lo decía porque sabía que lo ibas a entender.',
      Motivo.salud => 'No estoy bien. Médicos, pruebas. No quería que entrenaras pensando en eso.',
      Motivo.pupilo => 'Estoy entrenando a alguien. A escondidas. Y es muy bueno lo que hace.',
      Motivo.television => 'Que me gustó. La cámara, el traje, todo. Me gustó, y me sentí fatal.',
      Motivo.seleccion => 'La selección. No te lo dije porque a eso no sé decir que no.',
      Motivo.mundo => 'Que me aburro. No de ti. De mí.',
    };

const String kNoHayMasQueContar = 'No hay más. Es lo que te he dicho.';
const String kNoTeLoCuenta = 'Ya te lo he dicho. No le des más vueltas.';

const String kTePidoTiempo = 'Dame hasta la pelea. Después hablamos de lo que quieras.';
String contestaALaEspera(bool si) =>
    si ? 'Hasta la pelea. Ni un día más. Y a esa subimos a ganar.' : 'No me pidas eso. Necesitan una respuesta, y yo también.';

const String kMeVoyContigo = 'Entonces me voy contigo.';
String contestaATuMarcha(FormaDeHablar h) => switch (h) {
      FormaDeHablar.seca => '¿Tú? ¿Allí? Bueno. Haz la maleta.',
      FormaDeHablar.calida => 'No sabes las veces que he querido pedírtelo.',
      FormaDeHablar.ironica => 'Eso sí que no lo había ensayado.',
      FormaDeHablar.directa => 'Hecho. Llamo ahora mismo.',
    };

const String kRecogeTusCosas = 'No hace falta que lo pienses. Recoge tus cosas.';
String contestaAlDespido(FormaDeHablar h) => switch (h) {
      FormaDeHablar.seca => 'Ya.',
      FormaDeHablar.calida => 'No era así como quería que acabara.',
      FormaDeHablar.ironica => 'Qué fácil. Me habría ahorrado tres noches sin dormir.',
      FormaDeHablar.directa => 'De acuerdo. Pero que conste que lo has dicho tú.',
    };

/// Lo que dice al decidir.
String loQueDecide(OfertaAlTecnico o, Final f, FormaDeHablar h) => switch (f) {
      Final.rechaza => _uno(const [
          'Me llamaron de otro sitio. Les dije que no. Pensé que tenías que saberlo.',
          'Tenía una oferta. La he tirado a la basura esta mañana. ¿Entrenamos?',
          'Me han preguntado cuánto quiero por dejarte. Les he dicho que preguntaran otra cosa.',
          'Si alguien te cuenta que me iba, es verdad. Durante diez minutos.',
        ], o.voz),
      Final.seQueda => switch (h) {
          FormaDeHablar.seca => _uno(const ['Me quedo. Mañana a las ocho.', 'Me quedo. No hagas un discurso.'], o.voz),
          FormaDeHablar.calida =>
            _uno(const ['Me quedo. Esto no lo iba a encontrar en otra parte.', 'Me quedo. Ya había colgado el teléfono antes de darme cuenta.'], o.voz),
          FormaDeHablar.ironica =>
            _uno(const ['Me quedo. Alguien tiene que decirte que bajas la izquierda.', 'Me quedo. Allí no aguantan mis chistes.'], o.voz),
          FormaDeHablar.directa => _uno(const ['Les he dicho que no. A trabajar.', 'Me quedo, y sé por qué. Vamos.'], o.voz),
        },
      Final.seQuedaAvisando => _uno(const [
          'Me quedo. Pero no me hagas volver a tener esta conversación.',
          'Por ahora me quedo. Por ahora.',
          'Sigo contigo. Que no se te olvide lo que hemos hablado.',
          'Les he pedido que me guarden el número. Me quedo.',
        ], o.voz),
      Final.eraUnFarol => _uno(const [
          'No había otro gimnasio. Quería saber cuánto valgo para ti. Ya lo sé.',
          'Tengo que confesarte algo: no me había llamado nadie.',
        ], o.voz),
      Final.aMedias => _uno(const [
          'Las dos cosas. No sé si voy a poder, pero quiero intentarlo.',
          'Tres días contigo y tres allí. El domingo duermo.',
        ], o.voz),
      Final.seCae => _uno(const [
          'Se han echado atrás. Han encontrado a otra persona. Así que aquí estoy.',
          'Ya no hay oferta. No sé si me alegro. Dame un par de días.',
        ], o.voz),
      Final.osVaisJuntos => contestaATuMarcha(h),
      Final.leEchas => contestaAlDespido(h),
      Final.seVaBien => switch (o.motivo) {
          Motivo.dinero => 'Es mucho dinero para decir que no. Gracias por pelearlo.',
          Motivo.techo => 'Si no lo pruebo ahora, no lo pruebo nunca.',
          Motivo.reconocimiento => 'Necesito saber si valgo algo sin tu nombre al lado.',
          Motivo.local => 'Ya tengo las llaves. Quiero que seas la primera persona que lo vea.',
          Motivo.familia => 'Me vuelvo a casa. No es por ti, y lo sabes.',
          Motivo.cansancio => 'Se acabó. Cuelgo las manoplas. Ha sido un honor.',
          Motivo.choque => 'No puedo trabajar con esto dentro. Prefiero irme antes de estropearlo.',
          Motivo.impagos => 'Necesito saber que a fin de mes el dinero llega. Aquí no lo sé.',
          Motivo.miedo => 'No puedo volver a verte en el suelo. Perdóname.',
          Motivo.celos => 'Aquí ya hay alguien en mi sitio. No pasa nada. Me busco otro.',
          Motivo.amor => 'Esta vez elijo lo otro. Espero que lo entiendas.',
          Motivo.salud => 'Me toca cuidarme a mí. Qué raro se me hace decirlo.',
          Motivo.pupilo => 'Tú ya sabes andar. Alguien tiene que enseñar a esa criatura a caerse.',
          Motivo.television => 'Prometo no decir en antena que bajas la izquierda.',
          Motivo.seleccion => 'Es la bandera. No sé decirle que no a la bandera.',
          Motivo.mundo => 'Te mandaré una postal. Una de verdad, con sello.',
        },
      Final.seVaMal => _uno(const [
          'Ya está firmado. He recogido mis cosas antes de que llegaras.',
          'No tengo nada más que decir. Me voy hoy.',
          'Suerte. La vas a necesitar.',
          'Te habrías enterado antes si me hubieras preguntado alguna vez.',
          'Las llaves están en recepción.',
        ], o.voz),
      Final.traicion => _uno(const [
          'Iba a decírtelo. De verdad que iba a decírtelo.',
          'Firmé la misma semana que te di la mano.',
          'Necesitaba unos meses. No voy a decir que lo siento.',
        ], o.voz),
    };

/// Lo que era en el fondo, cuando ya da igual.
String loQueEra(Motivo m) => switch (m) {
      Motivo.dinero => 'Era el dinero.',
      Motivo.techo => 'Quería pelear por cinturones, y no los veía cerca.',
      Motivo.reconocimiento => 'Quería que alguien dijera su nombre.',
      Motivo.local => 'Quería un gimnasio con su apellido.',
      Motivo.familia => 'Quería estar con los suyos.',
      Motivo.cansancio => 'Quería parar.',
      Motivo.choque => 'Nunca se le pasó aquella discusión.',
      Motivo.impagos => 'Nunca olvidó los meses sin cobrar.',
      Motivo.miedo => 'No soportaba verte caer.',
      Motivo.celos => 'Sentía que en el equipo había favoritos.',
      Motivo.amor => 'Eligió a quien le esperaba lejos.',
      Motivo.salud => 'Su cuerpo le dio un aviso.',
      Motivo.pupilo => 'Tenía a alguien joven a quien entrenar.',
      Motivo.television => 'Le gustó el micrófono.',
      Motivo.seleccion => 'No supo decirle que no a una selección.',
      Motivo.mundo => 'Quería volver a aprender.',
    };

/// Lo que te cuenta si le preguntas cómo está y se fía de ti.
String loQueLePasa(Motivo m) => switch (m) {
      Motivo.dinero => 'Siente que cobra menos de lo que vale.',
      Motivo.techo => 'Cree que contigo no va a llegar a las noches grandes.',
      Motivo.reconocimiento => 'Le duele que nadie sepa lo que hace por ti.',
      Motivo.local => 'Piensa en abrir su propio gimnasio.',
      Motivo.familia => 'Echa de menos a los suyos.',
      Motivo.cansancio => 'El cuerpo le pide parar.',
      Motivo.choque => 'No olvida que le quitaste la razón.',
      Motivo.impagos => 'No olvida los meses en que no cobró.',
      Motivo.miedo => 'Lo pasa mal cuando te noquean. Peor que tú.',
      Motivo.celos => 'Cree que a otra gente del equipo la cuidas más.',
      Motivo.amor => 'Tiene a alguien lejos, y cada domingo le cuesta más volver.',
      Motivo.salud => 'Ha tenido un susto con la salud y no quiere que se sepa.',
      Motivo.pupilo => 'Entrena a alguien muy joven los domingos. Se le ilumina la cara al contarlo.',
      Motivo.television => 'Le han ofrecido comentar peleas y le tienta.',
      Motivo.seleccion => 'La federación le ha preguntado si tiene planes.',
      Motivo.mundo => 'Habla de gimnasios al otro lado del mundo como quien habla de vacaciones.',
    };

/// Pistas de que algo pasa, antes de que lo cuente.
String laPista(Motivo m, Destino d, String quien, int voz) => _uno([
      '$quien sale del gimnasio a contestar al teléfono. Antes contestaba dentro.',
      switch (d) {
        Destino.otroGimnasio => 'Alguien ha visto a $quien comiendo con gente de otro gimnasio.',
        Destino.suLocal => '$quien pregunta a todo el mundo cuánto cuesta alquilar un local.',
        Destino.conLosSuyos => '$quien ha pedido irse antes tres veces este mes.',
        Destino.dejarlo => '$quien se sienta entre asalto y asalto. Nunca se sentaba.',
        Destino.conSuPupilo => 'Hay unas manoplas pequeñas en la bolsa de $quien.',
        Destino.television => '$quien se ha comprado un traje. Nadie se atreve a preguntar.',
        Destino.seleccion => 'Un coche de la federación espera a $quien en la puerta.',
        Destino.viajar => '$quien tiene un mapa abierto en el móvil. Lo cierra al verte.',
      },
      if (m == Motivo.miedo) '$quien se ha ido del gimnasio en mitad de tu sparring.',
      if (m == Motivo.salud) '$quien ha llegado tarde dos veces. Dice que era el tráfico.',
      if (m == Motivo.celos) '$quien ya no come con el resto del equipo.',
      if (m == Motivo.amor) '$quien se ríe con el móvil. Nadie había visto eso.',
      'Ves una carpeta en el coche de $quien con un logotipo que no es el tuyo.',
      'Hoy $quien no te ha corregido nada. Eso no pasa nunca.',
      '$quien ha vaciado media taquilla. «Limpieza», dice.',
      '$quien te mira entrenar desde la puerta, sin entrar.',
    ], voz);

String nombreDelFinal(Final f) => switch (f) {
      Final.rechaza => 'Les ha dicho que no',
      Final.seQueda => 'Se queda',
      Final.seQuedaAvisando => 'Se queda, por ahora',
      Final.seVaBien => 'Se va',
      Final.seVaMal => 'Se va dando un portazo',
      Final.traicion => 'Ya había firmado',
      Final.eraUnFarol => 'No había otra oferta',
      Final.aMedias => 'Se queda, a medias',
      Final.seCae => 'La oferta se ha caído',
      Final.osVaisJuntos => 'Os vais juntos',
      Final.leEchas => 'Se acabó',
    };
