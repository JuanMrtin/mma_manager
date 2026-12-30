// Las historias: lo que pasa por algo y no acaba en un botón. Cada una nace de
// un hecho de verdad (lib/archivo.dart), tiene etapas separadas por semanas y
// termina de varias maneras según lo que hagas y cómo sea el otro.
//
// Aquí, las reglas: cuándo nace una, qué viene después y cómo acaba. Lo que se
// lee y sus efectos, en Manager, sección "LAS HISTORIAS". Una historia va en la partida, así que cerrar el juego a
// medias no la pierde. Sin interfaz (test/historias_test.dart).
import 'archivo.dart';
import 'caracter.dart';
import 'relaciones.dart';

enum TipoDeHistoria {
  /// Te cruzas años después con alguien contra quien peleaste.
  viejoRival,

  /// Alguien que trabajó contigo y se fue vuelve a aparecer.
  viejoCompanero,

  // Las de lib/historias_escenas.dart.
  /// Alguien del ranking te llama para entrenar con él.
  campamento(soloPeleando: true),

  /// Alguien de tu gimnasio encadena derrotas.
  malaRacha,

  /// Alguien de confianza te pide dinero.
  prestamo,

  /// Un antiguo rival cuelga los guantes y quiere que vayas.
  despedida(soloPeleando: true),

  /// Quien te ganó presume de ello.
  revancha(soloPeleando: true),

  /// Alguien que empieza quiere entrenar contigo. Sigue un año después.
  chaval,

  /// Alguien a quien noqueaste no vuelve al gimnasio.
  trasElKo(soloPeleando: true),

  /// Os quieren sentar juntos delante de las cámaras.
  charla(soloPeleando: true),

  /// Un conocido ya peleó con tu próximo rival.
  favor(soloPeleando: true),

  /// No pelear nunca con alguien de tu gimnasio.
  pacto(soloPeleando: true),

  // Las de lib/historias_de_casa.dart: los tuyos y lo que te pone a prueba.
  /// Uno de tus padres, en el hospital.
  hospital(cada: 84),

  /// Un hermano (o el amigo de siempre) quiere montar algo con tu dinero.
  negocioAMedias(cada: kUnaVez),

  /// Alguien de los tuyos vende cosas con tu nombre.
  tuNombre(cada: kUnaVez),

  /// Algo que solo sabía uno de los tuyos sale en la prensa.
  exclusiva(cada: kUnaVez),

  /// Te piden que mientas por alguien.
  coartada(cada: kUnaVez),

  /// Tus padres quieren que lo dejes después de un KO.
  prometeme(soloPeleando: true, cada: 96),

  /// Tu pareja tiene una oportunidad en otra ciudad.
  otraCiudad(cada: kUnaVez),

  /// Tu hijo y lo que haces para ganarte la vida.
  enElColegio(cada: 96),

  /// El amigo de siempre quiere trabajar contigo.
  amigoEnElEquipo(cada: kUnaVez),

  /// Uno de los tuyos del gimnasio va a pelear roto y te pide silencio.
  secreto(cada: 96),

  /// Un periodista quiere que cuentes lo de otro.
  loQueSabes(cada: 84),

  /// Tu rival no debería pelear esta vez.
  nadieLoVeLimpio(soloPeleando: true, cada: 84),

  /// Cierra el gimnasio donde empezaste.
  elPrimerGimnasio(cada: kUnaVez),

  /// ¿Para qué sigues? Eliges lo que persigues.
  paraQue(cada: 72),

  /// Uno de tus padres ya no puede vivir solo.
  vivirSolo(cada: kUnaVez),

  /// El cinturón es de alguien de tu gimnasio.
  amigoCampeon(soloPeleando: true, cada: 84),

  // Las de lib/historias_del_oficio.dart: lo que te hace mejor o peor, y lo que
  // cuesta. Primero, tu gimnasio.
  /// Cierra: lo salvas o te vas a otro.
  cierraTuGimnasio.oficio(cada: kUnaVez),
  nuevoDueno.oficio(cada: kUnaVez),
  teEchan.oficio(cada: kUnaVez),

  /// Ya no aprendes, pero están los tuyos.
  estancado.oficio(cada: 60),

  /// Un gimnasio mejor te quiere, si vas solo.
  teFichan.oficio(cada: 120),
  rivalEnCasa.oficio(cada: 96),
  seInunda.oficio(cada: 120),

  // Tu gente y tu oficio.
  seVaConTuPlan.oficio(cada: 96),
  sparringRoto.oficio(cada: 84),
  vestuario.oficio(cada: kUnaVez),
  duermeEnElGimnasio.oficio(cada: kUnaVez),
  marcaYAmigo.oficio(cada: 96),
  noLePagan.oficio(cada: kUnaVez),
  agenteDosLados.oficio(cada: kUnaVez),
  victoriaDiscutida.oficio(cada: 48),

  // Tu disciplina y tu tiempo.
  malasCostumbres.oficio(cada: 72),
  rehacerse.oficio(cada: kUnaVez),
  doblando.oficio(cada: 72),
  pelicula.oficio(cada: kUnaVez),

  // Y en casa.
  /// Si no estás, se rompe.
  crisis(cada: 60),
  trasLaRuptura(cada: kUnaVez),

  /// Medio año fuera, entrenando.
  lejos(soloPeleando: true, cada: kUnaVez),
  deudaDeCasa(cada: kUnaVez),
  peleaTuHermano(soloPeleando: true, cada: kUnaVez),
  elSofa(cada: kUnaVez),
  laBoda(soloPeleando: true, cada: 84),
  videoViejo(cada: kUnaVez),
  accidente(cada: kUnaVez),

  // Las de lib/historias_del_camino.dart. En el gimnasio.
  dosVoces.oficio(cada: 96),
  elProdigio.oficio(cada: kUnaVez),
  losNumeros.oficio(cada: kUnaVez),
  pesoPeligroso.oficio(cada: kUnaVez),
  capitan.oficio(cada: kUnaVez),
  deBlanco.oficio(cada: kUnaVez),
  nueveHoras.oficio(cada: kUnaVez),
  victoriaFacil.oficio(cada: 72),
  clasesDeNoche.oficio(cada: kUnaVez),
  laMano.oficio(cada: kUnaVez),
  teHanGrabado.oficio(cada: kUnaVez),
  ultimoCampamento.oficio(cada: kUnaVez),
  puertaCerrada.oficio(cada: 96),

  // Y fuera.
  directos(soloPeleando: true, cada: kUnaVez),
  contratoFijo(soloPeleando: true, cada: kUnaVez),
  fiebre(soloPeleando: true, cada: 96),
  suegros(soloPeleando: true, cada: kUnaVez),
  telefono(cada: 96),
  unPerro(cada: kUnaVez),
  laParte(cada: kUnaVez),
  aLaSombra(cada: kUnaVez),
  enLaCalle(soloPeleando: true, cada: kUnaVez),
  noMira(soloPeleando: true, cada: kUnaVez),
  seLeOlvida(cada: kUnaVez),
  estudios(soloPeleando: true, cada: kUnaVez),
  alGramo(soloPeleando: true, cada: kUnaVez),

  // Las de lib/historias_de_la_carrera.dart: salen por tu situación y no
  // cuentan todo lo que puede pasar.
  entrenadorDuro.oficio(cada: kUnaVez),
  teSupera.oficio(cada: kUnaVez),
  luchaFloja.oficio(cada: kUnaVez),
  unAnoFuera(soloPeleando: true, cada: kUnaVez),
  seJubila.oficio(cada: 120),
  acapara.oficio(cada: kUnaVez),
  nidoDeCampeones.oficio(cada: kUnaVez),
  elGrecorromano.oficio(cada: kUnaVez),
  elMaestro.oficio(cada: kUnaVez),
  contratoDeTuVida.oficio(cada: kUnaVez),
  elInvicto.oficio(cada: 96),
  elPesoPuede.oficio(cada: kUnaVez),

  /// Aspirante, con el título firmado, y una lesión.
  tituloRoto.oficio(cada: kUnaVez),
  otroContinente.oficio(cada: kUnaVez),
  ultimoTren.oficio(cada: kUnaVez),

  /// Parece un rival fácil, y hace justo lo que peor llevas.
  rivalFacil.oficio(cada: 96),
  primerKo.oficio(cada: kUnaVez),
  conTuFamilia.oficio(cada: kUnaVez),
  sinGanas.oficio(cada: kUnaVez),
  teHacesViral.oficio(cada: kUnaVez),
  elAmigoPeleador(soloPeleando: true, cada: kUnaVez),
  elTurnoDeCasa(soloPeleando: true, cada: kUnaVez),

  /// Alguien de arriba necesita que gane el otro.
  noGanes.oficio(cada: kUnaVez),

  /// Campeón y con años: un joven quiere tu cinturón.
  elJovenAspira.oficio(cada: kUnaVez),
  justoAntes.oficio(cada: 96),
  alLimite.oficio(cada: 84),
  loCronico.oficio(cada: 60),
  masMusculo.oficio(cada: kUnaVez),
  elDeLaVelocidad.oficio(cada: kUnaVez),
  cambiarDeEstilo.oficio(cada: kUnaVez),
  noSubeMas.oficio(cada: kUnaVez),
  demasiadosGolpes.oficio(cada: kUnaVez),
  experimento.oficio(cada: kUnaVez),
  marcaConPasado.oficio(cada: kUnaVez),
  soloUnaMarca.oficio(cada: kUnaVez),
  escandaloDelEntrenador.oficio(cada: kUnaVez),
  talentoDeOtro.oficio(cada: kUnaVez),
  lejosDeCasa.oficio(cada: 96),
  antiguoRival.oficio(cada: kUnaVez),
  otraBandera.oficio(cada: kUnaVez),
  laDeTuVida.oficio(cada: kUnaVez),

  // Las de lib/historias_que_vuelven.dart. Un contrato con letra pequeña, y lo
  // que hiciste hace años: cada una sale solo si decidiste aquello.
  letraPequena.oficio(cada: kUnaVez),

  // Las de lib/historias_de_metas.dart: lo que quiere otro choca con lo tuyo.
  soloUnHueco.oficio(cada: kUnaVez),
  elCuaderno.oficio(cada: kUnaVez),
  elGuion.oficio(cada: kUnaVez),
  seMarcha.oficio(cada: kUnaVez),

  // Las de lib/historias_con_nombre.dart: tu nombre y el de los que se cruzaron
  // contigo.
  laCarta.oficio(cada: kUnaVez),
  elMote.oficio(cada: kUnaVez),
  laMania.oficio(cada: kUnaVez),
  hablaDeEl.oficio(cada: kUnaVez),
  vuelvePorTi.oficio(cada: kUnaVez),
  subeATuPeso.oficio(cada: kUnaVez),
  loQueLeHiciste.oficio(cada: kUnaVez),
  elVideoDelPasillo.oficio(cada: kUnaVez),
  otroSobre.oficio(cada: kUnaVez),
  elQueEchaste.oficio(cada: kUnaVez),
  hijoDelRival.oficio(cada: kUnaVez),
  seleccionDeLucha.oficio(cada: kUnaVez),
  sinSuelo.oficio(cada: kUnaVez),
  laPuertaVetada.oficio(cada: kUnaVez),
  dosHimnos.oficio(cada: kUnaVez),
  laMemoria.oficio(cada: kUnaVez),
  alumnoDeAlli.oficio(cada: kUnaVez),

  /// La que te escribiste al empezar.
  laCartaAbierta.oficio(cada: kUnaVez),

  // Las de lib/historias_de_la_vida.dart.
  /// Os habéis separado: con quién viven tus hijos (lib/separacion.dart).
  laCustodia(cada: 60),
  losPapeles(cada: kUnaVez),

  /// Dejó el trabajo por los niños y tenéis separación de bienes.
  sinNomina(cada: kUnaVez),
  seMudaCon(cada: kUnaVez),
  elOtro(cada: kUnaVez),

  /// No llega para la manutención.
  elEmbargo(cada: kUnaVez),
  vivirContigo(cada: kUnaVez),
  laExEnferma(cada: kUnaVez),
  donante(soloPeleando: true, cada: kUnaVez),
  elSobrino(cada: kUnaVez),
  tuPadreEnLaEsquina(soloPeleando: true, cada: kUnaVez),
  reposo(soloPeleando: true, cada: kUnaVez),
  noLlega(cada: kUnaVez),
  mensajes(soloPeleando: true, cada: kUnaVez),
  dejaElInstituto(cada: kUnaVez),
  entranEnCasa(cada: kUnaVez),
  elLibro(cada: kUnaVez),
  elPabellon(cada: kUnaVez),
  losInsultos(cada: kUnaVez),
  tuCaraFalsa(cada: kUnaVez),
  enLaOtraEsquina(soloPeleando: true, cada: kUnaVez),
  tocaste.oficio(cada: kUnaVez),
  elVendaje.oficio(cada: kUnaVez),
  elPanico.oficio(cada: kUnaVez),
  laPromesa.oficio(cada: kUnaVez),
  laCuneta.oficio(cada: kUnaVez),
  laFirma.oficio(cada: kUnaVez),
  laRetina.oficio(cada: kUnaVez),
  aTrozos.oficio(cada: kUnaVez),
  elQueSale.oficio(cada: kUnaVez),
  tuExYTuCompanero.oficio(cada: kUnaVez),
  soloUnaBeca.oficio(cada: kUnaVez),
  laFiesta.oficio(cada: kUnaVez),

  // Las que se pagan mucho después (lib/historias_a_la_larga.dart).
  medioHermano(cada: kUnaVez),
  laCasaDelPueblo(cada: kUnaVez),
  unaCamaDeMas(cada: kUnaVez),
  elCorazon(soloPeleando: true, cada: kUnaVez),
  tuMadreYEl(soloPeleando: true, cada: kUnaVez),
  noOye(cada: kUnaVez),
  elQueSeFue(cada: kUnaVez),
  novecientosKm(cada: kUnaVez),
  cierraLaFabrica(cada: kUnaVez),
  suPaciente(soloPeleando: true, cada: kUnaVez),
  unPlatoMas(soloPeleando: true, cada: kUnaVez),
  laJaulaRota.oficio(cada: kUnaVez),
  elBrazo.oficio(cada: kUnaVez),
  doscientasCamaras.oficio(cada: kUnaVez),
  elSeguro.oficio(cada: kUnaVez),
  doceVideos.oficio(cada: kUnaVez),
  seQuemaSuGimnasio.oficio(cada: kUnaVez),
  noDuermes.oficio(cada: kUnaVez),
  laRiada.oficio(cada: kUnaVez),
  deLuto.oficio(cada: kUnaVez),
  laLibreta.oficio(cada: kUnaVez),
  sinFotos.oficio(cada: kUnaVez),
  quinceDias.oficio(cada: kUnaVez),
  suHijoNoSirve.oficio(cada: kUnaVez),
  desdeUnaCama.oficio(cada: kUnaVez),
  laServilleta.oficio(cada: kUnaVez),
  loVioEnTuVideo.oficio(cada: kUnaVez),
  elAdelanto.oficio(cada: kUnaVez),
  diezCentimetros.oficio(cada: kUnaVez),
  // Y las que solo salen por una de esas, años después.
  elDesmayo.oficio(cada: kUnaVez),
  laCicatriz.oficio(cada: kUnaVez),
  tuDoble.oficio(cada: kUnaVez),
  laFactura.oficio(cada: kUnaVez),
  videoSiete.oficio(cada: kUnaVez),
  laEspalda.oficio(cada: kUnaVez),
  laPlaza.oficio(cada: kUnaVez),

  // Las que mueven hasta dónde llegas (lib/historias_del_techo.dart).
  desaprender.oficio(cada: kUnaVez),
  elHombro.oficio(cada: kUnaVez),
  elQueTeZurra.oficio(cada: kUnaVez),
  laGira.oficio(cada: kUnaVez),
  lasHoras.oficio(cada: kUnaVez),
  pideParar.oficio(cada: kUnaVez);

  const TipoDeHistoria({this.soloPeleando = false, this.cada = 0}) : delOficio = false;
  const TipoDeHistoria.oficio({required this.cada})
      : soloPeleando = true,
        delOficio = true;

  /// De tu vida de peleador, no de la de casa: sale aunque la vida esté apagada.
  final bool delOficio;

  /// Lo que en una vida pasa una vez: no vuelve a salir en esa carrera.
  bool get unaVez => cada == kUnaVez;

  /// Las de lib/historias_del_oficio.dart, también las de casa.
  bool get nueva => index >= TipoDeHistoria.cierraTuGimnasio.index && !_deDespues;

  /// Las de lib/historias_de_la_vida.dart.
  bool get deLaVida => _deDespues && !aLaLarga && !delTecho;

  /// Las de lib/historias_a_la_larga.dart, y las siete que salen años después
  /// por lo que decidiste en una de ellas.
  bool get aLaLarga => index >= TipoDeHistoria.medioHermano.index && !delTecho;
  bool get vuelveALaLarga => index >= TipoDeHistoria.elDesmayo.index && !delTecho;

  /// Las de lib/historias_del_techo.dart: suben o bajan hasta dónde llegas.
  bool get delTecho => index >= TipoDeHistoria.desaprender.index;

  /// Las que vinieron después de las del oficio y la carrera: con su archivo.
  bool get _deDespues => index >= TipoDeHistoria.laCustodia.index;

  /// Se llevan tus noches: solo cabe una a la vez.
  bool get ocupaTusNoches => const {directos, contratoFijo, clasesDeNoche, estudios}.contains(this);

  /// Pasan en el tatami, con los que entrenan contigo: ni con una lesión ni
  /// estando en otro sitio.
  bool get enElTatami => const {
        malaRacha, chaval, pacto, estancado, sparringRoto, vestuario, duermeEnElGimnasio, malasCostumbres, rehacerse,
        doblando, dosVoces, elProdigio, losNumeros, pesoPeligroso, capitan, deBlanco, clasesDeNoche, teHanGrabado,
        ultimoCampamento, puertaCerrada, rivalEnCasa, nuevoDueno, cierraTuGimnasio, teEchan, alGramo, directos,
        entrenadorDuro, teSupera, luchaFloja, acapara, elGrecorromano, elPesoPuede, alLimite, masMusculo,
        elDeLaVelocidad, cambiarDeEstilo, noSubeMas, demasiadosGolpes, experimento, otroSobre, seleccionDeLucha,
        sinSuelo, laMemoria, alumnoDeAlli, soloUnHueco, elCuaderno, subeATuPeso, laCarta,
        elVendaje, elPanico, laRetina, elQueSale, tuExYTuCompanero,
        elBrazo, doceVideos, seQuemaSuGimnasio, noDuermes, quinceDias, suHijoNoSirve, elDesmayo,
        desaprender, elHombro, elQueTeZurra, pideParar,
      }.contains(this);

  /// Si uno de los dos ya no entrena allí, no hay segunda parte.
  bool get entreCompaneros => const {
        dosVoces, elProdigio, losNumeros, pesoPeligroso, capitan, deBlanco, clasesDeNoche, laMano, teHanGrabado,
        ultimoCampamento, elQueTeZurra,
      }.contains(this);

  /// Las de lib/historias_del_camino.dart.
  bool get delCamino => index >= TipoDeHistoria.dosVoces.index && !deLaCarrera && !_deDespues;

  /// Las de lib/historias_de_la_carrera.dart.
  bool get deLaCarrera => index >= TipoDeHistoria.entrenadorDuro.index && !_deDespues;

  /// Solo sale por algo que decidiste hace años.
  bool get vuelve => index >= TipoDeHistoria.elVideoDelPasillo.index && !_deDespues;
  bool get conTuEntrenador =>
      const {seJubila, elMaestro, ultimoTren, experimento, escandaloDelEntrenador}.contains(this);
  bool get conTuRival => const {conTuFamilia, noGanes}.contains(this);
  bool get conAlguien => deLaCarrera && !deCasa && !conTuEntrenador && !conUnoDeEntonces;

  /// Con alguien de hace años, que puede haberlo dejado: no hace falta que siga
  /// peleando.
  bool get conUnoDeEntonces => const {hablaDeEl, vuelvePorTi, loQueLeHiciste}.contains(this);

  /// Las de lib/historias_con_nombre.dart.
  bool get conNombre => const {laCarta, laCartaAbierta, elMote, laMania, hablaDeEl, vuelvePorTi, subeATuPeso, loQueLeHiciste}.contains(this);

  /// Va de esa persona en concreto. En las demás es quien estaba delante: si se
  /// ha ido del gimnasio, está otro.
  bool get deEsaPersona => const {
        soloUnHueco, elCuaderno, elGuion, seMarcha, hablaDeEl, vuelvePorTi, subeATuPeso, loQueLeHiciste,
        teSupera, acapara, nidoDeCampeones, elInvicto, rivalFacil, conTuFamilia, noGanes, elJovenAspira, talentoDeOtro,
        lejosDeCasa, antiguoRival, elQueEchaste, seleccionDeLucha, dosHimnos, alumnoDeAlli, elQueTeZurra,
      }.contains(this);

  /// Van de dónde entrenas: viviendo en otro país no salen.
  bool get deTuGimnasio => const {
        estancado, teFichan, cierraTuGimnasio, nuevoDueno, teEchan, seInunda, lejos, nidoDeCampeones, acapara,
        duermeEnElGimnasio, hijoDelRival, laPuertaVetada, alumnoDeAlli,
      }.contains(this);

  /// Pasa estando en otro país.
  bool get deFuera => this == unAnoFuera;

  /// Meses entre dos como esta. Con más de cero, es de las de casa.
  final int cada;

  bool get deCasa => cada > 0 && !delOficio;

  /// Va de tu carrera como peleador: entrenando no sale.
  final bool soloPeleando;

  /// Solo encaja un rato: si no sale ahora, ya no sale.
  bool get deAhora => const {trasElKo, favor, despedida, charla, pacto, revancha, prometeme, nadieLoVeLimpio, amigoCampeon, seVaConTuPlan, laBoda, victoriaDiscutida, crisis, teEchan, noMira, contratoFijo,
        primerKo, teHacesViral, tituloRoto, justoAntes, conTuFamilia, noGanes, elJovenAspira, tocaste, elVendaje, elPanico, laPromesa, laCuneta, tuPadreEnLaEsquina, enLaOtraEsquina, reposo, elEmbargo, laCustodia, seJubila, laDeTuVida, unAnoFuera, sinSuelo, elQueEchaste, laCarta, laMania, vuelvePorTi,
        suPaciente, deLuto, laLibreta, laFactura}.contains(this);

  /// Piden un momento que muchas carreras no tienen, o tienen una vez (aspirar al
  /// título con una rodilla rota, que llame la grande): cuando toca, van delante.
  bool get deUnMomento => vuelve || vuelveALaLarga || const {
        tituloRoto, elJovenAspira, primerKo, contratoDeTuVida, otroContinente, ultimoTren, elInvicto, laDeTuVida, sinGanas, loCronico,
        reposo, elEmbargo, losPapeles, sinNomina, seMudaCon, elOtro, vivirContigo, laExEnferma, dejaElInstituto, tuExYTuCompanero, //
        alLimite, demasiadosGolpes, laCarta, elMote, subeATuPeso, //
        unaCamaDeMas, tuMadreYEl, elQueSeFue, suPaciente, desdeUnaCama, deLuto, laLibreta, noOye, //
        pideParar, //
      }.contains(this);

  bool get reencuentro => this == viejoRival || this == viejoCompanero;
}

/// Dónde va. [encuentro] espera tu decisión; las demás son su respuesta.
/// [sigue] es la de las escenas: lo que pasó antes va en [Historia.datos].
enum Etapa { encuentro, propone, contesta, seEnfria, sigue }

/// Cómo acabó.
enum Desenlace { amistad, respeto, reavivada, distancia, pasado }

/// Años sin veros para que sea un reencuentro.
const int kAnosDeReencuentro = 4;

/// Lo mismo con quien trabajó contigo.
const int kAnosDeReencuentroConLosTuyos = 2;

/// Meses entre dos historias con la misma persona (un reencuentro, y las
/// demás), entre dos del mismo tipo y entre dos cualesquiera.
const int kMesesEntreHistoriasIguales = 60;
const int kMesesConLaMismaPersona = 24;
const int kMesesEntreElMismoTipo = 36;

/// Para [TipoDeHistoria.cada]: una vez en la carrera y ninguna más.
const int kUnaVez = 9999;
const int kMesesEntreHistorias = 1;

/// Las que pueden estar abiertas a la vez.
const int kHistoriasAbiertas = 4;

class Historia {
  final TipoDeHistoria tipo;

  /// El número del otro (lib/persona.dart).
  final int quien;

  /// El hecho del que nace.
  final int origen;
  Etapa etapa;

  /// El avance a partir del que toca la etapa.
  int toca;

  /// Lo que hiciste y lo que hay que recordar para la etapa siguiente.
  final Map<String, int> datos;

  Historia(this.tipo, this.quien, this.origen,
      {this.etapa = Etapa.encuentro, required this.toca, Map<String, int>? datos})
      : datos = datos ?? {};

  List<Object> toRow() => [tipo.name, quien, origen, etapa.name, toca, if (datos.isNotEmpty) datos];

  static Historia? fromRow(Object? r) {
    if (r is! List || r.length < 5) return null;
    final TipoDeHistoria? t = TipoDeHistoria.values.where((x) => x.name == r[0]).firstOrNull;
    final Etapa? e = Etapa.values.where((x) => x.name == r[3]).firstOrNull;
    if (t == null || e == null || r[1] is! num || r[2] is! num || r[4] is! num) return null;
    return Historia(t, (r[1] as num).toInt(), (r[2] as num).toInt(), etapa: e, toca: (r[4] as num).toInt(), datos: {
      if (r.length > 5 && r[5] is Map)
        for (final x in (r[5] as Map).entries)
          if (x.value is num) '${x.key}': (x.value as num).toInt(),
    });
  }
}

class Historias {
  final List<Historia> abiertas = [];

  /// El mes en que empezó la última con cada uno: no se repite antes de su
  /// enfriamiento.
  final Map<int, int> ultima = {};
  int _ultimaDeTodas = -1000;

  /// El mes de la última de cada tipo.
  final Map<TipoDeHistoria, int> porTipo = {};

  /// Con quién ha pasado ya cada una: la misma escena no se repite con la misma
  /// persona. Tu pareja es una, y las crisis vuelven.
  final Map<TipoDeHistoria, Set<int>> conQuien = {};

  /// Si hoy cabe otra: no hay muchas abiertas ni ha empezado una hace nada.
  bool cabeOtra(int mes) => abiertas.length < kHistoriasAbiertas && mes - _ultimaDeTodas >= kMesesEntreHistorias;

  bool puedeEmpezar(int quien, int mes, {TipoDeHistoria tipo = TipoDeHistoria.viejoRival}) =>
      cabeOtra(mes) &&
      mes - (ultima[quien] ?? -1000) >= (tipo.reencuentro ? kMesesEntreHistoriasIguales : kMesesConLaMismaPersona) &&
      (tipo.reencuentro || mes - (porTipo[tipo] ?? -100000) >= (tipo.cada > 0 ? tipo.cada : kMesesEntreElMismoTipo)) &&
      (tipo.reencuentro || tipo == TipoDeHistoria.crisis || !(conQuien[tipo]?.contains(quien) ?? false)) &&
      !abiertas.any((h) => h.quien == quien);

  void empezar(Historia h, int mes) {
    abiertas.add(h);
    ultima[h.quien] = mes;
    porTipo[h.tipo] = mes;
    (conQuien[h.tipo] ??= {}).add(h.quien);
    _ultimaDeTodas = mes;
  }

  Historia? laQueToca(int avance, {bool Function(TipoDeHistoria)? cabe}) =>
      abiertas.where((h) => avance >= h.toca && (cabe == null || cabe(h.tipo))).firstOrNull;

  Map<String, dynamic> toJson() => {
        'abiertas': [for (final h in abiertas) h.toRow()],
        'ultima': {for (final e in ultima.entries) '${e.key}': e.value},
        'mes': _ultimaDeTodas,
        'tipos': {for (final e in porTipo.entries) e.key.name: e.value},
        'con': {for (final e in conQuien.entries) e.key.name: [...e.value]},
      };

  static Historias fromJson(Object? raw) {
    final h = Historias();
    if (raw is! Map) return h;
    if (raw['abiertas'] is List) {
      h.abiertas.addAll((raw['abiertas'] as List).map(Historia.fromRow).whereType<Historia>());
    }
    if (raw['ultima'] is Map) {
      (raw['ultima'] as Map).forEach((k, v) {
        final int? id = int.tryParse('$k');
        if (id != null && v is num) h.ultima[id] = v.toInt();
      });
    }
    if (raw['tipos'] is Map) {
      for (final t in TipoDeHistoria.values) {
        if ((raw['tipos'] as Map)[t.name] case final num v) h.porTipo[t] = v.toInt();
      }
    }
    if (raw['con'] is Map) {
      for (final t in TipoDeHistoria.values) {
        if ((raw['con'] as Map)[t.name] case final List l) h.conQuien[t] = {for (final x in l) if (x is num) x.toInt()};
      }
    }
    h._ultimaDeTodas = (raw['mes'] as num?)?.toInt() ?? -1000;
    return h;
  }
}

/// Si lo vivido con alguien da para un reencuentro hoy: el tipo y el hecho del
/// que sale. Null si no hay historia o si os visteis hace poco.
(TipoDeHistoria, Hecho)? reencuentroPosible(List<Hecho> juntos, {required int tu, required int otro, required int ahora}) {
  if (juntos.isEmpty) return null;
  final int sinVeros = ahora - juntos.last.cuando;
  final Hecho? trabajo =
      juntos.where((h) => (h.tipo == TipoDeHecho.juntos || h.tipo == TipoDeHecho.separados) && esDePersonas(h)).lastOrNull;
  if (trabajo?.tipo == TipoDeHecho.juntos) return null;
  if (trabajo != null) {
    return sinVeros >= kAnosDeReencuentroConLosTuyos * 12 ? (TipoDeHistoria.viejoCompanero, trabajo) : null;
  }
  if (sinVeros < kAnosDeReencuentro * 12) return null;
  final Hecho? pelea = juntos.where((h) => h.tipo == TipoDeHecho.pelea && h.quien.contains(tu)).lastOrNull;
  return pelea == null ? null : (TipoDeHistoria.viejoRival, pelea);
}

/// Una agencia, un rol de esquina o un puesto del personal no son nadie con
/// quien reencontrarse: no escriben ni se toman algo contigo.
bool esDePersonas(Hecho h) => !const {'agente', 'esquina'}.contains(h.datos['que']);

/// Lo último que os hicisteis: una pelea o un gesto. Un título o un contrato
/// que llegue después no lo tapa.
Hecho? ultimoGesto(List<Hecho> juntos) => juntos
    .where((h) => const {
          TipoDeHecho.pelea,
          TipoDeHecho.respeto,
          TipoDeHecho.provocacion,
          TipoDeHecho.desplante,
        }.contains(h.tipo))
    .lastOrNull;

/// Cómo contesta el otro a que le tiendas la mano (o a que le busques las
/// cosquillas): lo suyo, lo que siente por ti y un poco de azar ([dado], 0-1).
Etapa respuestaDelOtro({required bool tendisteLaMano, required Personalidad suya, required Relacion siente, required double dado}) {
  if (tendisteLaMano) {
    final double abre = 0.45 +
        (siente.afecto - 50) / 100 +
        (siente.respeto - 50) / 100 +
        (suya[Rasgo.generosidad] + suya[Rasgo.sociabilidad] - suya[Rasgo.ego] - 50) / 250 -
        siente.rivalidad / 400;
    return dado < abre.clamp(0.1, 0.9) ? Etapa.propone : Etapa.seEnfria;
  }
  final double salta = 0.4 + (suya[Rasgo.impulsividad] + suya[Rasgo.ego] - 100) / 200 + siente.rivalidad / 300;
  return dado < salta.clamp(0.1, 0.9) ? Etapa.contesta : Etapa.seEnfria;
}
