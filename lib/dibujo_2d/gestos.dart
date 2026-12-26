// Cada frase del relato que cuenta un gesto concreto («arco y flecha», «barre
// el pie», «con el pie en el hombro») tiene aquí su movimiento, para que lo que
// se ve sea lo que se lee. Solo es cómo se ve: quién lo hace, cuánto suma y
// dónde quedan lo sigue diciendo el combate.
part of 'escena.dart';

/// Un movimiento propio de una frase. [accion] es lo que es para el resto de la
/// pelea (marcador, daño, cámara); [ms] lo que dura y [momento] en qué parte
/// pasa lo que cuenta.
enum Gesto {
  // ── Caídas por golpe, con su cuenta ──
  cruceQueTumba(Accion.caida, 2400, 0.14),
  rodillaQueTumba(Accion.caida, 2400, 0.18, zona: Zona.cuerpo),
  ganchoQueTumba(Accion.caida, 2400, 0.14),
  patadaQueTumba(Accion.caida, 2400, 0.2),
  lateralQueTumba(Accion.caida, 2400, 0.2, zona: Zona.cuerpo),
  cuentaDePie(Accion.caida, 2600, 0.12),

  // ── Golpes ──
  unoDos(Accion.directo, 950, 0.58),
  unoDosGancho(Accion.gancho, 1350, 0.74),
  tresYSalir(Accion.gancho, 1750, 0.6),
  cuatroEnLaEsquina(Accion.gancho, 2000, 0.72),
  jabAlAvanzar(Accion.jab, 850, 0.5),
  dobleJab(Accion.jab, 900, 0.72),
  entraYSale(Accion.jab, 1300, 0.74),
  dosManosYPatada(Accion.patadaCuerpo, 1600, 0.76, zona: Zona.cuerpo),
  patadaYPuno(Accion.directo, 1300, 0.68),
  ganchoBajoElCodo(Accion.gancho, 800, 0.56, zona: Zona.cuerpo),
  punoGiratorio(Accion.directo, 950, 0.58),
  lateralConPaso(Accion.patadaCuerpo, 1100, 0.62, zona: Zona.cuerpo),
  lateralQueDespide(Accion.patadaCuerpo, 1300, 0.4, zona: Zona.cuerpo),
  lateralAlQueEntra(Accion.patadaCuerpo, 1200, 0.5, zona: Zona.cuerpo),
  lateralFueraDeLaPlataforma(Accion.empujonFuera, 1700, 0.45, zona: Zona.cuerpo),
  dobleCostado(Accion.patadaCuerpo, 1400, 0.72, zona: Zona.cuerpo),
  patadaHacha(Accion.patadaAlta, 1100, 0.64),
  amagoYCabeza(Accion.patadaAlta, 1350, 0.72),
  patadaDeGancho(Accion.patadaAlta, 1150, 0.62),
  empujonDePierna(Accion.patadaCuerpo, 950, 0.45, zona: Zona.cuerpo),
  altaSinMoverse(Accion.patadaAlta, 800, 0.5),

  // ── Kárate ──
  gyaku(Accion.directo, 950, 0.52, zona: Zona.cuerpo),
  kizami(Accion.jab, 750, 0.5),
  marcaAbajoDeLejos(Accion.directo, 1100, 0.56, zona: Zona.cuerpo),
  aLaVez(Accion.directo, 900, 0.5),
  yaLoTenia(Accion.jab, 900, 0.56),
  barridoYRemate(Accion.derribo, 2300, 0.66),

  // ── La patada atrapada ──
  atrapaYBarre(Accion.derriboParado, 2300, 0.66),
  andaConElPie(Accion.derriboParado, 2700, 0.76),
  levantaLaPierna(Accion.derriboParado, 2200, 0.64),

  // ── Agarrados de pie ──
  rodillaTirando(Accion.rodilla, 1400, 0.58, zona: Zona.cuerpo),
  dosRodillas(Accion.rodilla, 1700, 0.68, zona: Zona.cuerpo),
  descolocaYRodilla(Accion.rodilla, 1800, 0.72, zona: Zona.cuerpo),
  tironYSolo(Accion.derribo, 1900, 0.6),
  codoAlSalir(Accion.codo, 1300, 0.62),
  codoPorElCentro(Accion.codo, 850, 0.52),

  // ── Derribos ──
  seoiDePie(Accion.derribo, 2400, 0.66, en: FightState.groundSideControl),
  barridoDeTobillo(Accion.derribo, 1900, 0.6, en: FightState.groundSideControl),
  kouchi(Accion.derribo, 1900, 0.6, en: FightState.groundGuard),
  manoAlTapiz(Accion.derribo, 1700, 0.6),
  porElCinturon(Accion.derribo, 2400, 0.7, en: FightState.groundSideControl),
  giroDeChaqueta(Accion.derribo, 2200, 0.66, en: FightState.groundSideControl),
  tironDeLaNuca(Accion.derribo, 2400, 0.55, en: FightState.groundBack),
  arrastreDeBrazo(Accion.derribo, 2300, 0.66, en: FightState.groundBack),
  alTobillo(Accion.derribo, 2000, 0.62, en: FightState.groundGuard),
  piernaYDetras(Accion.derribo, 2500, 0.74, en: FightState.groundBack),
  amagoArribaYAbajo(Accion.derribo, 2400, 0.72, en: FightState.groundGuard),
  sacoAlHombro(Accion.derribo, 2600, 0.72, en: FightState.groundSideControl),
  cinturaQueDobla(Accion.derribo, 2200, 0.64, en: FightState.groundSideControl),
  seCuelaBajoLaDerecha(Accion.derribo, 2200, 0.66, en: FightState.groundGuard),
  barreMientrasPega(Accion.derribo, 2000, 0.62, en: FightState.groundGuard),
  saltandoHastaSacarlo(Accion.empujonFuera, 2400, 0.84),
  pechoQueEmpuja(Accion.empujonFuera, 1500, 0.78),

  // ── Sumisiones ──
  arcoYFlecha(Accion.intentoDeSumision, 2500, 0.5, en: FightState.groundBack, enSuelo: true),
  porLaNuca(Accion.intentoDeSumision, 2200, 0.5, en: FightState.groundBack, enSuelo: true),
  brazoYCabeza(Accion.intentoDeSumision, 2000, 0.45, en: FightState.groundSideControl, enSuelo: true),
  mataleonConSolapa(Accion.intentoDeSumision, 2000, 0.45, en: FightState.groundBack, enSuelo: true),
  cerrarPorLaEspalda(Accion.intentoDeSumision, 2000, 0.45, en: FightState.groundBack, enSuelo: true),
  trianguloDesdeAbajo(Accion.intentoDeSumision, 2000, 0.45,
      en: FightState.groundGuard, enSuelo: true, desdeAbajo: true, quedaDebajo: true),
  llaveDeRodilla(Accion.intentoDeSumision, 2200, 0.45, en: FightState.groundGuard, enSuelo: true),
  kimura(Accion.intentoDeSumision, 2000, 0.45, en: FightState.groundSideControl, enSuelo: true),
  entradaALasPiernas(Accion.derribo, 2200, 0.55, en: FightState.groundGuard, quedaDebajo: true),
  rodandoALasPiernas(Accion.derribo, 2400, 0.7, en: FightState.groundGuard, quedaDebajo: true),
  talonAlQueSeLevanta(Accion.intentoDeSumision, 2800, 0.55,
      en: FightState.groundGuard, enSuelo: true, desdeAbajo: true, quedaDebajo: true),

  // ── Desde abajo ──
  tijera(Accion.raspado, 1900, 0.66, en: FightState.groundMount, enSuelo: true, desdeAbajo: true),
  deLaRiva(Accion.raspado, 2100, 0.64, en: FightState.groundGuard, enSuelo: true, desdeAbajo: true),
  mariposa(Accion.raspado, 1900, 0.64, en: FightState.groundSideControl, enSuelo: true, desdeAbajo: true),
  levantarseConElPie(Accion.raspado, 2300, 0.72, en: FightState.groundGuard, enSuelo: true, desdeAbajo: true),
  rodarPorDebajo(Accion.raspado, 2000, 0.66, en: FightState.groundSideControl, enSuelo: true, desdeAbajo: true),
  cambiaLaCadera(Accion.raspado, 1900, 0.66, en: FightState.groundBack, enSuelo: true, desdeAbajo: true),
  saleBajoElBrazo(Accion.raspado, 2000, 0.6, enSuelo: true, desdeAbajo: true),

  // ── Pases ──
  toreo(Accion.pase, 1900, 0.66, en: FightState.groundSideControl, enSuelo: true),
  apilar(Accion.pase, 2000, 0.68, en: FightState.groundSideControl, enSuelo: true),
  aplastaYPasa(Accion.pase, 1800, 0.66, en: FightState.groundSideControl, enSuelo: true),
  saleDelNudo(Accion.pase, 1800, 0.64, en: FightState.groundSideControl, enSuelo: true),

  // ── Aguantar en el tapiz ──
  montaDeslizando(Accion.inmovilizacion, 2200, 0.34, en: FightState.groundMount, enSuelo: true),
  saltaLaValla(Accion.inmovilizacion, 2100, 0.42, en: FightState.groundMount, enSuelo: true),
  montadaAlta(Accion.inmovilizacion, 2100, 0.4, en: FightState.groundMount, enSuelo: true),
  puente(Accion.inmovilizacion, 2400, 0.25, en: FightState.groundSideControl, enSuelo: true),
  atrapaLaPierna(Accion.inmovilizacion, 2300, 0.3, en: FightState.groundSideControl, enSuelo: true),
  saleDeCabeza(Accion.inmovilizacion, 2400, 0.3, en: FightState.groundSideControl, enSuelo: true),
  medioNelson(Accion.inmovilizacion, 2300, 0.35, en: FightState.groundSideControl, enSuelo: true),
  cuna(Accion.inmovilizacion, 2300, 0.35, en: FightState.groundSideControl, enSuelo: true),
  cruzaLosTobillos(Accion.volteo, 2100, 0.6, en: FightState.groundBack, enSuelo: true),

  // ── Sin punto: lo que se prueba y no sale ──
  agarres(Accion.separacion, 1600, 0.5),
  frenteAFrente(Accion.separacion, 1700, 0.5),
  amagoDePie(Accion.separacion, 1100, 0.4),
  frenaConLaCadera(Accion.separacion, 1600, 0.45),
  tiraYNoMueve(Accion.separacion, 1400, 0.45),
  saltaElBarrido(Accion.separacion, 1200, 0.5),
  esquivaLaPierna(Accion.separacion, 1400, 0.48),
  tobilloQueSeEscapa(Accion.separacion, 1400, 0.45),
  leAplastaLaEntrada(Accion.separacion, 1800, 0.5),
  saltaYSeSuelta(Accion.separacion, 2000, 0.55),
  seSienta(Accion.separacion, 1700, 0.4),
  saltaALaGuardia(Accion.separacion, 1500, 0.45),
  deRodillas(Accion.separacion, 1700, 0.4),
  seTumba(Accion.separacion, 1900, 0.4),
  seArreglanLosDos(Accion.separacion, 1600, 0.4),
  seArregla(Accion.separacion, 1500, 0.4),
  vuelvenAlCentro(Accion.separacion, 1600, 0.3),
  agachaLaCabeza(Accion.separacion, 1300, 0.48),
  porLaCintura(Accion.separacion, 1600, 0.45),
  tiraDelBrazo(Accion.separacion, 1400, 0.45),
  jabAlAire(Accion.separacion, 900, 0.45),
  tresALaGuardia(Accion.separacion, 1300, 0.6),
  rodillaEnElAire(Accion.separacion, 1300, 0.5),
  teepAlAire(Accion.separacion, 1100, 0.48),
  frenaLaPatada(Accion.separacion, 1100, 0.48),
  patadaQuePasa(Accion.separacion, 1100, 0.5),
  giroQuePasa(Accion.separacion, 1300, 0.52),
  patadaEnganchada(Accion.separacion, 1400, 0.4),
  botando(Accion.separacion, 1600, 0.5),
  amagoDeMano(Accion.separacion, 1000, 0.4),
  cambianDeSitio(Accion.separacion, 1400, 0.4),
  seCruzan(Accion.separacion, 1100, 0.5),
  porDebajoYFuera(Accion.separacion, 1100, 0.45),
  miranElMarcador(Accion.separacion, 1400, 0.3),
  caenLosDos(Accion.separacion, 1900, 0.45),

  // ── Sin aire ──
  manosEnLasRodillas(Accion.separacion, 1700, 0.35),
  frenteEnElPecho(Accion.separacion, 1700, 0.35),
  bajaLosBrazos(Accion.separacion, 1500, 0.35),
  vieneAndando(Accion.separacion, 1700, 0.3),

  // ── Trabajo en el suelo ──
  tortuga(Accion.separacion, 2000, 0.4, enSuelo: true),
  planchado(Accion.separacion, 1900, 0.4, enSuelo: true),
  casiSeLevanta(Accion.separacion, 1900, 0.45, enSuelo: true),
  levantaUnPalmo(Accion.separacion, 1600, 0.4, enSuelo: true),
  levantaLaCadera(Accion.separacion, 1700, 0.45, enSuelo: true),
  tiraDeLaPierna(Accion.separacion, 1800, 0.45, enSuelo: true),
  aprietaElCuello(Accion.separacion, 1800, 0.45, enSuelo: true),
  ruedanJuntos(Accion.separacion, 2000, 0.45, enSuelo: true),
  piernasEnredadas(Accion.separacion, 1900, 0.45, enSuelo: true),
  pesaEncima(Accion.separacion, 1700, 0.45, enSuelo: true),
  leSujetaElBrazo(Accion.separacion, 1700, 0.45, enSuelo: true),
  manoDesdeArriba(Accion.separacion, 1500, 0.5, enSuelo: true),
  manoDesdeAbajo(Accion.separacion, 1400, 0.5, enSuelo: true),
  miraAlArbitro(Accion.separacion, 1600, 0.4, enSuelo: true),

  // ── Los que acaban ──
  finUppercut(Accion.directo, 900, 0.5),
  finCodo(Accion.codo, 1300, 0.6),
  finGancho(Accion.gancho, 800, 0.52),
  finPatada(Accion.patadaAlta, 850, 0.52),
  finSeSienta(Accion.directo, 700, 0.52),
  finNoSigue(Accion.directo, 700, 0.52);

  const Gesto(this.accion, this.ms, this.momento,
      {this.zona = Zona.cabeza, this.en, this.enSuelo = false, this.desdeAbajo = false, this.quedaDebajo = false});
  final Accion accion;
  final int ms;
  final double momento;
  final Zona zona;

  /// En qué posición del suelo acaban (null, de pie).
  final FightState? en;

  /// Solo tiene sentido si ya están en el suelo.
  final bool enSuelo;

  /// Y además con quien lo hace debajo.
  final bool desdeAbajo;

  /// Quien lo hace acaba debajo (las entradas a las piernas).
  final bool quedaDebajo;

  bool get acaba => index >= Gesto.finUppercut.index;
}

/// Qué trozo de qué frase se dibuja con qué movimiento: (técnica, trozo,
/// gesto). El trozo es del banco en español; `test/deportes_2d_test.dart`
/// comprueba que cada uno sigue estando.
const List<(String, String, Gesto)> kGestos = [
  // Judo.
  ('un seoi-nage', 'se mete debajo y se carga', Gesto.seoiDePie),
  ('un seoi-nage perfecto', 'cae plano y suena', Gesto.seoiDePie),
  ('un seoi-nage perfecto', 'mirando los focos', Gesto.seoiDePie),
  ('un barrido que lo sienta', 'De-ashi-barai', Gesto.barridoDeTobillo),
  ('un barrido que lo sienta', 'barre el pie justo', Gesto.barridoDeTobillo),
  ('un barrido que lo sienta', 'Ko-uchi', Gesto.kouchi),
  ('una inmovilización de veinte segundos', 'patalea hasta', Gesto.puente),
  ('una inmovilización de diez segundos', 'atrapa una pierna', Gesto.atrapaLaPierna),
  ('una inmovilización de diez segundos', 'sale por la cabeza', Gesto.saleDeCabeza),
  ('una inmovilización de cinco segundos', 'hace el puente', Gesto.puente),
  // Sambo.
  ('una proyección que lo deja de lado', 'por la chaqueta', Gesto.giroDeChaqueta),
  ('una proyección que lo deja de lado', 'por el cinturón', Gesto.porElCinturon),
  ('una proyección sobre la espalda', 'Por encima del hombro', Gesto.seoiDePie),
  ('un desequilibrio', 'apoya la mano', Gesto.manoAlTapiz),
  ('un desequilibrio', 'le pisa el paso', Gesto.barridoDeTobillo),
  ('una inmovilización de veinte segundos', 'hace el puente cuatro', Gesto.puente),
  ('una llave de pierna', 'Llave de rodilla', Gesto.llaveDeRodilla),
  // Sambo de combate.
  ('un derribo', 'se cuela bajo la derecha', Gesto.seCuelaBajoLaDerecha),
  ('un derribo', 'le barre mientras le pega', Gesto.barreMientrasPega),
  ('un golpe que lo tumba', 'Derecha de', Gesto.cruceQueTumba),
  ('un golpe que lo tumba', 'Rodillazo de', Gesto.rodillaQueTumba),
  ('una combinación limpia', 'Dos manos y una patada', Gesto.dosManosYPatada),
  ('una combinación limpia', 'pega, sale y vuelve', Gesto.entraYSale),
  ('un golpe del que no se levanta', 'barbilla por debajo', Gesto.finUppercut),
  ('un golpe del que no se levanta', 'al romper el agarre', Gesto.finCodo),
  ('una estrangulación', 'cruza la solapa por debajo', Gesto.mataleonConSolapa),
  ('una estrangulación', 'le coge la espalda', Gesto.cerrarPorLaEspalda),
  // Jiu-jitsu.
  ('un derribo', 'corre el pie', Gesto.kouchi),
  ('un derribo', 'arrastra por la manga', Gesto.arrastreDeBrazo),
  ('un pase de guardia', 'Toreo de', Gesto.toreo),
  ('un pase de guardia', 'sobre sí mismo', Gesto.apilar),
  ('un pase de guardia', 'aplasta la media guardia', Gesto.aplastaYPasa),
  ('un raspado', 'Raspado de tijera', Gesto.tijera),
  ('un raspado', 'con el gancho y sube', Gesto.mariposa),
  ('un raspado', 'De la Riva', Gesto.deLaRiva),
  ('la montada', 'por la barriga', Gesto.montaDeslizando),
  ('una estrangulación con la solapa', 'Arco y flecha', Gesto.arcoYFlecha),
  ('una estrangulación con la solapa', 'por detrás de la nuca', Gesto.porLaNuca),
  // Sin kimono.
  ('un derribo', 'le tira de la nuca', Gesto.tironDeLaNuca),
  ('un derribo', 'de una pierna a las dos', Gesto.amagoArribaYAbajo),
  ('un pase de guardia', 'junta las rodillas', Gesto.toreo),
  ('un pase de guardia', 'cabeza en el pecho', Gesto.aplastaYPasa),
  ('un pase de guardia', 'sale del nudo', Gesto.saleDelNudo),
  ('un raspado', 'Mariposa de', Gesto.mariposa),
  ('un raspado', 'bajo el brazo', Gesto.levantarseConElPie),
  ('un raspado', 'rueda por debajo', Gesto.rodarPorDebajo),
  ('la montada', 'hasta las axilas', Gesto.montadaAlta),
  ('la montada', 'salta una valla', Gesto.saltaLaValla),
  // Solo sumisión y combate de suelo.
  ('una entrada a las piernas', 'entre las piernas', Gesto.entradaALasPiernas),
  ('una entrada a las piernas', 'encierra la rodilla', Gesto.entradaALasPiernas),
  ('una entrada a las piernas', 'rueda, engancha', Gesto.rodandoALasPiernas),
  ('un pase de guardia', 'busca el brazo de lejos', Gesto.aplastaYPasa),
  ('una llave de brazo', 'Kimura de', Gesto.kimura),
  ('una estrangulación', 'mete el brazo por debajo', Gesto.brazoYCabeza),
  ('una estrangulación', 'Triángulo de', Gesto.trianguloDesdeAbajo),
  ('una llave de talón', 'se levantó para pegar', Gesto.talonAlQueSeLevanta),
  // Lucha.
  ('un derribo a una pierna', 'cambio de lado', Gesto.piernaYDetras),
  ('un derribo a una pierna', 'al tobillo', Gesto.alTobillo),
  ('un derribo a dos piernas', 'Amago arriba', Gesto.amagoArribaYAbajo),
  ('un paso atrás que lo saca del círculo', 'saltando hasta sacarlo', Gesto.saltandoHastaSacarlo),
  ('un volteo', 'cruza los tobillos', Gesto.cruzaLosTobillos),
  ('una cadena de volteos', 'Candado de tobillos', Gesto.cruzaLosTobillos),
  ('una proyección de cuatro', 'como un saco', Gesto.sacoAlHombro),
  ('la espalda pegada al tapiz', 'aguanta el puente', Gesto.puente),
  ('un derribo con agarre al cuerpo', 'Tirón de brazo', Gesto.arrastreDeBrazo),
  ('un derribo con agarre al cuerpo', 'se dobla', Gesto.cinturaQueDobla),
  ('un empujón que lo saca del círculo', 'empuja con el pecho', Gesto.pechoQueEmpuja),
  // Universitaria.
  ('un derribo', 'giro por detrás', Gesto.piernaYDetras),
  ('un derribo', 'le baja la cabeza', Gesto.tironDeLaNuca),
  ('una escapada', 'por debajo del brazo', Gesto.saleBajoElBrazo),
  ('una inversión', 'cambia la cadera', Gesto.cambiaLaCadera),
  ('un control casi con la espalda en el tapiz', 'Medio nelson', Gesto.medioNelson),
  ('un control casi con la espalda en el tapiz', 'inclina a', Gesto.medioNelson),
  ('la espalda pegada al tapiz', 'cierra la cuna', Gesto.cuna),
  // Kárate.
  ('un puño que nadie ve salir', 'Gyaku-zuki', Gesto.gyaku),
  ('un puño que nadie ve salir', 'mano adelantada', Gesto.kizami),
  ('un puño que nadie ve salir', 'Kizami-zuki', Gesto.kizami),
  ('un puño que nadie ve salir', 'marca abajo', Gesto.marcaAbajoDeLejos),
  ('un puño a la contra', 'ya tenía el puño', Gesto.yaLoTenia),
  ('un puño a la contra', 'Los dos a la vez', Gesto.aLaVez),
  ('una patada a la cabeza', 'Ura-mawashi', Gesto.patadaDeGancho),
  ('un barrido con remate', 'barre', Gesto.barridoYRemate),
  ('un barrido con remate', 'Ashi-barai', Gesto.barridoYRemate),
  // Taekwondo.
  ('una patada al peto', 'pierna adelantada', Gesto.empujonDePierna),
  ('una patada al peto', 'Doble al costado', Gesto.dobleCostado),
  ('una patada a la cabeza', 'sin moverse del sitio', Gesto.altaSinMoverse),
  ('una patada a la cabeza', 'baja el talón', Gesto.patadaHacha),
  ('una patada a la cabeza', 'Amago al peto', Gesto.amagoYCabeza),
  // Sanda.
  ('una patada al cuerpo', 'retrocede tres pasos', Gesto.lateralQueDespide),
  ('un puño limpio', 'Puño giratorio', Gesto.punoGiratorio),
  ('un puño limpio', 'entre los guantes y sale', Gesto.entraYSale),
  ('una proyección agarrando la pierna', 'atrapa la patada', Gesto.atrapaYBarre),
  ('una proyección agarrando la pierna', 'en el hombro', Gesto.andaConElPie),
  ('una proyección agarrando la pierna', 'le han regalado', Gesto.levantaLaPierna),
  ('un empujón que saca al otro de la plataforma', 'Lateral de', Gesto.lateralFueraDeLaPlataforma),
  ('una patada lateral que lo tumba', 'boca del estómago', Gesto.lateralQueTumba),
  ('una patada lateral que lo tumba', 'entra corriendo', Gesto.lateralAlQueEntra),
  // Boxeo amateur.
  ('un jab que marca el ritmo', 'al avanzar', Gesto.jabAlAvanzar),
  ('un jab que marca el ritmo', 'Otro.', Gesto.dobleJab),
  ('un directo limpio', 'el dos de', Gesto.unoDos),
  ('una combinación de tres', 'sale girando', Gesto.tresYSalir),
  ('un gancho al cuerpo', 'se agacha', Gesto.ganchoBajoElCodo),
  ('un golpe que obliga a contar', 'se le doblan las piernas', Gesto.cruceQueTumba),
  ('un golpe que obliga a contar', 'Cuenta de protección', Gesto.cuentaDePie),
  ('un golpe del que no se levanta', 'a los nueve', Gesto.finNoSigue),
  ('un golpe del que no se levanta', 'Gancho corto', Gesto.finGancho),
  // Muay thai amateur.
  ('una patada al costado', 'y otra igual', Gesto.dobleCostado),
  ('una rodilla en el agarre', 'tira de la nuca', Gesto.rodillaTirando),
  ('una rodilla en el agarre', 'Dos rodillas', Gesto.dosRodillas),
  ('una rodilla en el agarre', 'descoloca', Gesto.descolocaYRodilla),
  ('un barrido que lo tumba', 'coge la patada', Gesto.atrapaYBarre),
  ('un barrido que lo tumba', 'se cae solo', Gesto.tironYSolo),
  ('un codo', 'al salir del agarre', Gesto.codoAlSalir),
  ('un codo', 'por el centro', Gesto.codoPorElCentro),
  ('una patada a la cabeza', 'amaga abajo', Gesto.amagoYCabeza),
  // Full contact.
  ('una patada lateral al cuerpo', 'sale despedido', Gesto.lateralQueDespide),
  ('una patada lateral al cuerpo', 'salta un paso', Gesto.lateralConPaso),
  ('un puño limpio', 'mismo movimiento', Gesto.patadaYPuno),
  ('una combinación de manos', 'Uno-dos y gancho', Gesto.unoDosGancho),
  ('una combinación de manos', 'en la esquina', Gesto.cuatroEnLaEsquina),
  ('una patada a la cabeza', 'Gancho con la pierna', Gesto.patadaDeGancho),
  ('un golpe que obliga a contar', 'contra las cuerdas', Gesto.ganchoQueTumba),
  ('un golpe que obliga a contar', 'Mano y pierna', Gesto.patadaQueTumba),
  ('un golpe del que no se levanta', 'no oye la cuenta', Gesto.finPatada),
  ('un golpe del que no se levanta', 'en el siete', Gesto.finSeSienta),
  // Sin punto, en cualquier deporte: lo que se prueba y no sale.
  ('', 'Pelea de agarres.', Gesto.agarres),
  ('', 'amaga el ashi-waza', Gesto.amagoDePie),
  ('', 'entra a seoi-nage y', Gesto.frenaConLaCadera),
  ('', 'Manga y solapa para', Gesto.tiraYNoMueve),
  ('', 'salta por encima del barrido', Gesto.saltaElBarrido),
  ('', 'para el uchi-mata y', Gesto.esquivaLaPierna),
  ('', 'que se arreglen el judogi', Gesto.seArreglanLosDos),
  ('', 'soplándose los dedos', Gesto.vuelvenAlCentro),
  ('', 'busca la espalda por encima', Gesto.agachaLaCabeza),
  ('', 'entra corto a proyectar', Gesto.frenaConLaCadera),
  ('', 'antes de tener el agarre', Gesto.frenaConLaCadera),
  ('', 'Kaeshi.', Gesto.esquivaLaPierna),
  ('', 'se hace bola en el tatami', Gesto.tortuga),
  ('', 'sacar la pierna que', Gesto.tiraDeLaPierna),
  ('', 'aprieta la solapa contra el cuello', Gesto.aprietaElCuello),
  ('', 'para que no le pongan la espalda', Gesto.ruedanJuntos),
  ('', 'recolocan la chaqueta', Gesto.seArreglanLosDos),
  ('', 'En el suelo ya no avanzaba', Gesto.vuelvenAlCentro),
  ('', 'se le abren los dedos', Gesto.bajaLosBrazos),
  ('', 'se ata el cinturón muy despacio', Gesto.seArregla),
  ('', 'se lo arranca de las manos', Gesto.tiraYNoMueve),
  ('', 'de las hombreras, frente', Gesto.frenteAFrente),
  ('', 'a por el tobillo y', Gesto.tobilloQueSeEscapa),
  ('', 'prueba la cadera', Gesto.frenaConLaCadera),
  ('', 'amaga a la pierna para subir', Gesto.amagoDePie),
  ('', 'Salen del círculo agarrados', Gesto.vuelvenAlCentro),
  ('', 'cruza los brazos y no le deja', Gesto.agarres),
  ('', 'engancha la pierna por dentro', Gesto.saltaYSeSuelta),
  ('', 'a la pierna con la cabeza baja', Gesto.leAplastaLaEntrada),
  ('', 'un segundo de más y', Gesto.tiraYNoMueve),
  ('', 'quiere cargarlo y es', Gesto.porLaCintura),
  ('', 'el brazo bajo la rodilla', Gesto.tiraDeLaPierna),
  ('', 'se enrosca para que no', Gesto.tortuga),
  ('', 'una pierna del otro cogida', Gesto.piernasEnredadas),
  ('', 'pesa sobre el pecho y', Gesto.pesaEncima),
  ('', 'En el suelo no sale nada', Gesto.vuelvenAlCentro),
  ('', 'da dos palmadas', Gesto.vuelvenAlCentro),
  ('', 'mira el reloj con las manos', Gesto.frenteEnElPecho),
  ('', 'ya no le cierra la mano', Gesto.bajaLosBrazos),
  ('', 'tira la derecha para agarrar', Gesto.agarres),
  ('', 'frena con la espinillera', Gesto.frenaLaPatada),
  ('', 'pega con la otra mano', Gesto.porDebajoYFuera),
  ('', 'Se les giran los cascos', Gesto.seArreglanLosDos),
  ('', 'amaga arriba para entrar a la cintura', Gesto.amagoDeMano),
  ('', 'de su cinturón y sale por el lado', Gesto.agarres),
  ('', 'se tocan la misma ceja', Gesto.vuelvenAlCentro),
  ('', 'busca la rodilla en el agarre', Gesto.rodillaEnElAire),
  ('', 'entra a golpear y se encuentra', Gesto.frenaConLaCadera),
  ('', 'baja la mano para agarrar', Gesto.agarres),
  ('', 'se queda con la pierna', Gesto.patadaEnganchada),
  ('', 'golpea por encima del casco', Gesto.manoDesdeArriba),
  ('', 'para que no pueda levantar el brazo', Gesto.leSujetaElBrazo),
  ('', 'El casco estorba', Gesto.aprietaElCuello),
  ('', 'le sigue enganchado al cinturón', Gesto.ruedanJuntos),
  ('', 'y a pegar otra vez', Gesto.vuelvenAlCentro),
  ('', 'les señala el centro', Gesto.vuelvenAlCentro),
  ('', 'respira dentro del casco', Gesto.manosEnLasRodillas),
  ('', 'Le pesan los guantes', Gesto.bajaLosBrazos),
  ('', 'se piensa si tirar a guardia', Gesto.agarres),
  ('', 'Nadie se sienta el primero', Gesto.frenteAFrente),
  ('', 'le aplasta con el pecho', Gesto.leAplastaLaEntrada),
  ('', 'Suena a tela', Gesto.agarres),
  ('', 'pide un momento para atarse', Gesto.seArregla),
  ('', 'salta a la guardia y', Gesto.saltaALaGuardia),
  ('', 'Pelea de mangas', Gesto.agarres),
  ('', 'le lee el peso', Gesto.tiraYNoMueve),
  ('', 'estira el brazo para pasar', Gesto.leSujetaElBrazo),
  ('', 'suelta la manga un instante', Gesto.agarres),
  ('', 'la guardia de araña', Gesto.levantaUnPalmo),
  ('', 'para partir la media guardia', Gesto.tiraDeLaPierna),
  ('', 'Un nudo de kimonos', Gesto.piernasEnredadas),
  ('', 'torea a un lado', Gesto.tiraDeLaPierna),
  ('', 'busca la cruz en el cuello', Gesto.aprietaElCuello),
  ('', 'se queda de tortuga', Gesto.tortuga),
  ('', 'Se salen del área', Gesto.vuelvenAlCentro),
  ('', 'Vuelta a empezar', Gesto.vuelvenAlCentro),
  ('', 'Los antebrazos, como piedras', Gesto.bajaLosBrazos),
  ('', 'apoya la frente en el pecho', Gesto.frenteEnElPecho),
  ('', 'Pelea por la nuca', Gesto.frenteAFrente),
  ('', 'se le escurre', Gesto.tobilloQueSeEscapa),
  ('', 'avanza a saltitos', Gesto.seSienta),
  ('', 'le corta el agarre de la muñeca', Gesto.agarres),
  ('', 'busca el brazo por dentro', Gesto.agarres),
  ('', 'Arrastre de brazo de', Gesto.tiraDelBrazo),
  ('', 'amaga la guillotina', Gesto.agachaLaCabeza),
  ('', 'un palmo de más y', Gesto.amagoDePie),
  ('', 'deja la cabeza fuera al entrar', Gesto.leAplastaLaEntrada),
  ('', 'le enreda las piernas', Gesto.piernasEnredadas),
  ('', 'Las cuatro piernas enredadas', Gesto.piernasEnredadas),
  ('', 'le pesa en la cadera', Gesto.pesaEncima),
  ('', 'va soltando los dedos', Gesto.leSujetaElBrazo),
  ('', 'el triángulo con las piernas en la cintura', Gesto.pesaEncima),
  ('', 'mete la mariposa y levanta', Gesto.levantaUnPalmo),
  ('', 'con las manos en el tapiz', Gesto.vuelvenAlCentro),
  ('', 'Fuera del círculo. De pie', Gesto.vuelvenAlCentro),
  ('', 'manos en las rodillas un segundo', Gesto.manosEnLasRodillas),
  ('', 'le resbala todo', Gesto.bajaLosBrazos),
  ('', 'se sienta sin más', Gesto.seSienta),
  ('', 'el pie de cebo', Gesto.seSienta),
  ('', 'de rodillas, a un palmo', Gesto.deRodillas),
  ('', 'buscando la rodilla', Gesto.leAplastaLaEntrada),
  ('', 'limpia el agarre del tobillo', Gesto.tobilloQueSeEscapa),
  ('', 'mete la mano hacia el cuello', Gesto.agarres),
  ('', 'Nada, y nada otra vez', Gesto.amagoDeMano),
  ('', 'se lanza al pie y deja el suyo', Gesto.tobilloQueSeEscapa),
  ('', 'aprieta donde no es', Gesto.leSujetaElBrazo),
  ('', 'para cambiar de agarre', Gesto.agarres),
  ('', 'para salvar la rodilla', Gesto.ruedanJuntos),
  ('', 'tiene medio brazo dentro', Gesto.leSujetaElBrazo),
  ('', 'del cuello al brazo', Gesto.aprietaElCuello),
  ('', 'pega el codo a las costillas', Gesto.leSujetaElBrazo),
  ('', 'pone el pulgar arriba', Gesto.miraAlArbitro),
  ('', 'sale del enredo', Gesto.vuelvenAlCentro),
  ('', 'Se separan solos', Gesto.vuelvenAlCentro),
  ('', 'de tanto apretar para nada', Gesto.bajaLosBrazos),
  ('', 'como en la playa', Gesto.seTumba),
  ('', 'con prisa por ir abajo', Gesto.frenteAFrente),
  ('', 'le aplasta la cara contra el tapiz', Gesto.leAplastaLaEntrada),
  ('', 'ganas de entrar en ese lío', Gesto.seSienta),
  ('', 'no llega a la cintura', Gesto.agachaLaCabeza),
  ('', 'de pie, nada de manos', Gesto.vuelvenAlCentro),
  ('', 'se suelta a saltos', Gesto.saltaYSeSuelta),
  ('', 'cogiendo aire', Gesto.seArreglanLosDos),
  ('', 'levanta el brazo para pegar y', Gesto.agarres),
  ('', 'una palma en la oreja', Gesto.tobilloQueSeEscapa),
  ('', 'se incorpora demasiado', Gesto.levantaUnPalmo),
  ('', 'abraza la cabeza de', Gesto.leSujetaElBrazo),
  ('', 'pone la palma en la cara', Gesto.manoDesdeArriba),
  ('', 'busca el pie mientras se tapa', Gesto.manoDesdeAbajo),
  ('', 'suelta dos palmas para que', Gesto.manoDesdeArriba),
  ('', 'responde desde abajo', Gesto.manoDesdeAbajo),
  ('', 'Se acabaron las palmas', Gesto.vuelvenAlCentro),
  ('', 'De pie otra vez', Gesto.vuelvenAlCentro),
  ('', 'sin levantar el codo', Gesto.bajaLosBrazos),
  ('', 'dedos marcados en la cara', Gesto.manosEnLasRodillas),
  ('', 'Pelea de manos.', Gesto.agarres),
  ('', 'le deja caer la cadera encima', Gesto.leAplastaLaEntrada),
  ('', 'hasta el borde y se libra', Gesto.saltaYSeSuelta),
  ('', 'cambia el pie adelantado', Gesto.amagoDePie),
  ('', 'en la sien de', Gesto.frenteAFrente),
  ('', 'Cruce de brazos en la cintura', Gesto.porLaCintura),
  ('', 'y se queda con el aire', Gesto.tobilloQueSeEscapa),
  ('', 'se la aplasta y le rodea', Gesto.leAplastaLaEntrada),
  ('', 'en recuperar la postura', Gesto.amagoDePie),
  ('', 'demasiado de la nuca y', Gesto.frenteAFrente),
  ('', 'abierto en cruz', Gesto.planchado),
  ('', 'los tobillos para el candado', Gesto.tiraDeLaPierna),
  ('', 'aprieta las costillas', Gesto.pesaEncima),
  ('', 'para mirar al árbitro', Gesto.miraAlArbitro),
  ('', 'Sin acción abajo', Gesto.vuelvenAlCentro),
  ('', 'se sube la malla', Gesto.seArregla),
  ('', 'el hombro del otro para respirar', Gesto.frenteEnElPecho),
  ('', 'un segundo después que la idea', Gesto.vieneAndando),
  ('', 'mete un brazo por dentro', Gesto.agarres),
  ('', 'Frente con frente, empujando', Gesto.frenteAFrente),
  ('', 'Le faltan dos dedos', Gesto.porLaCintura),
  ('', 'tira del brazo para pasar detrás', Gesto.tiraDelBrazo),
  ('', 'baja la cadera justo cuando', Gesto.frenaConLaCadera),
  ('', 'Agarre de cabeza y brazo', Gesto.frenteAFrente),
  ('', 'Los brazos por dentro, ahora', Gesto.agarres),
  ('', 'se arquea hacia atrás', Gesto.porLaCintura),
  ('', 'un brazo tonto', Gesto.tiraDelBrazo),
  ('', 'cierra las manos altas', Gesto.porLaCintura),
  ('', 'como una alfombra', Gesto.planchado),
  ('', 'para el levantamiento', Gesto.levantaLaCadera),
  ('', 'se le vuelve a caer', Gesto.levantaLaCadera),
  ('', 'abre los codos y aguanta', Gesto.planchado),
  ('', 'suelta el aire que llevaba', Gesto.vuelvenAlCentro),
  ('', 'pecho con pecho en el centro', Gesto.frenteAFrente),
  ('', 'se le caen los brazos', Gesto.bajaLosBrazos),
  ('', 'el cuello rojo', Gesto.manosEnLasRodillas),
  ('', 'protector de orejas de un manotazo', Gesto.agarres),
  ('', 'lío de rodillas', Gesto.leAplastaLaEntrada),
  ('', 'en el borde del círculo grande', Gesto.cambianDeSitio),
  ('', 'amaga tres veces', Gesto.amagoDePie),
  ('', 'Pelea de manos larga', Gesto.agarres),
  ('', 'los dos vuelven a levantarse', Gesto.frenaConLaCadera),
  ('', 'se agarra a su cintura y se sale', Gesto.saltaYSeSuelta),
  ('', 'entra desde muy lejos', Gesto.tobilloQueSeEscapa),
  ('', 'mira al banquillo', Gesto.miranElMarcador),
  ('', 'con los brazos sueltos', Gesto.agarres),
  ('', 'le aplasta el tobillo', Gesto.pesaEncima),
  ('', 'a cuatro patas', Gesto.casiSeLevanta),
  ('', 'cuelga todo el peso', Gesto.pesaEncima),
  ('', 'las muñecas dedo a dedo', Gesto.leSujetaElBrazo),
  ('', 'busca el medio nelson', Gesto.planchado),
  ('', 'prefiere otro derribo', Gesto.vuelvenAlCentro),
  ('', 'para por el protector de orejas', Gesto.vuelvenAlCentro),
  ('', 'sin que le haga falta', Gesto.seArregla),
  ('', 'y se coloca el protector', Gesto.seArregla),
  ('', 'botan a dos metros', Gesto.botando),
  ('', 'Ninguna bandera se mueve', Gesto.jabAlAire),
  ('', 'Kiai de', Gesto.jabAlAire),
  ('', 'avanza medio pie', Gesto.cambianDeSitio),
  ('', 'se cruzan sin tocarse', Gesto.seCruzan),
  ('', 'con la mano adelantada y', Gesto.amagoDeMano),
  ('', 'con el antebrazo y sale por el lado', Gesto.frenaLaPatada),
  ('', 'Una bandera sola en alto', Gesto.miranElMarcador),
  ('', 'El árbitro dice yame', Gesto.vuelvenAlCentro),
  ('', 'lo ve venir desde la salida', Gesto.jabAlAire),
  ('', 'deja el pecho abierto', Gesto.rodillaEnElAire),
  ('', 'marca corto y no sale', Gesto.jabAlAire),
  ('', 'Los talones ya tocan', Gesto.bajaLosBrazos),
  ('', 'en volver la mano', Gesto.bajaLosBrazos),
  ('', 'la deja en el aire', Gesto.rodillaEnElAire),
  ('', 'Pie contra pie', Gesto.botando),
  ('', 'el sensor no se entera', Gesto.frenaLaPatada),
  ('', 'aparta la cara un palmo', Gesto.patadaQuePasa),
  ('', 'ya no estaba. La grada', Gesto.giroQuePasa),
  ('', 'dice kalyeo', Gesto.vuelvenAlCentro),
  ('', 'Suena a espinillera', Gesto.frenaLaPatada),
  ('', 'La primera, corta', Gesto.frenaLaPatada),
  ('', 'Los dos miran el marcador', Gesto.miranElMarcador),
  ('', 'le espera girando', Gesto.teepAlAire),
  ('', 'falla y se queda de lado', Gesto.giroQuePasa),
  ('', 'tarda en recoger la pierna', Gesto.patadaQuePasa),
  ('', 'apoya el pie antes', Gesto.manosEnLasRodillas),
  ('', 'tira de las espinilleras', Gesto.seArregla),
  ('', 'mide el borde de reojo', Gesto.cambianDeSitio),
  ('', 'la aparta con el guante', Gesto.frenaLaPatada),
  ('', 'baila a un pie hasta soltarse', Gesto.saltaYSeSuelta),
  ('', 'Se agarran por la cintura dos', Gesto.porLaCintura),
  ('', 'amaga el puño para bajar', Gesto.amagoDeMano),
  ('', 'Caen los dos a la vez', Gesto.caenLosDos),
  ('', 'esquiva por debajo y vuelve', Gesto.porDebajoYFuera),
  ('', 'el casco del otro sin limpieza', Gesto.tresALaGuardia),
  ('', 'arriba un instante de más', Gesto.patadaEnganchada),
  ('', 'carga hacia el borde', Gesto.cambianDeSitio),
  ('', 'entra a agarrar con las manos bajas', Gesto.porLaCintura),
  ('', 'en vez de correr', Gesto.vieneAndando),
  ('', 'las patadas en la cadera', Gesto.manosEnLasRodillas),
  ('', 'el jab al aire', Gesto.jabAlAire),
  ('', 'rueda por debajo de la derecha', Gesto.porDebajoYFuera),
  ('', 'Mucho pie y poca mano', Gesto.botando),
  ('', 'se queda corto por un guante', Gesto.jabAlAire),
  ('', '«¡break!»', Gesto.vuelvenAlCentro),
  ('', 'tira tres. Las tres', Gesto.tresALaGuardia),
  ('', 'tiene que volver a empezar', Gesto.cambianDeSitio),
  ('', 'Doble amago de', Gesto.amagoDeMano),
  ('', 'baja la izquierda al volver', Gesto.jabAlAire),
  ('', 'le espera con un paso al lado', Gesto.cambianDeSitio),
  ('', 'Se ve desde la última fila', Gesto.jabAlAire),
  ('', 'en vez de salir', Gesto.bajaLosBrazos),
  ('', 'de diez onzas', Gesto.bajaLosBrazos),
  ('', 'la rodilla dos veces sin tirar', Gesto.rodillaEnElAire),
  ('', 'Teep de', Gesto.teepAlAire),
  ('', 'con la espinilla. Suena seco', Gesto.frenaLaPatada),
  ('', 'Agarre largo', Gesto.frenteAFrente),
  ('', 'La música va subiendo', Gesto.botando),
  ('', 'la engancha con el brazo', Gesto.patadaEnganchada),
  ('', 'Se queja la codera', Gesto.tresALaGuardia),
  ('', 'pasa por delante de la cara', Gesto.patadaQuePasa),
  ('', 'sin preparar nada', Gesto.teepAlAire),
  ('', 'Mala idea contra', Gesto.frenteAFrente),
  ('', 'deja la pierna muerta', Gesto.patadaEnganchada),
  ('', 'para descansar encima del otro', Gesto.frenteEnElPecho),
  ('', 'pero ya no suenan', Gesto.manosEnLasRodillas),
  ('', 'la pierna de lado y', Gesto.frenaLaPatada),
  ('', 'Cuenta para las seis', Gesto.frenaLaPatada),
  ('', 'amaga con la rodilla', Gesto.rodillaEnElAire),
  ('', 'El juez de patadas', Gesto.miranElMarcador),
  ('', 'pasa silbando', Gesto.giroQuePasa),
  ('', 'Parece esgrima', Gesto.botando),
  ('', 'con el pie en el estómago', Gesto.agarres),
  ('', 'Separados por el árbitro', Gesto.seArregla),
  ('', 'gira para la patada y', Gesto.giroQuePasa),
  ('', 'con los brazos abiertos', Gesto.patadaQuePasa),
  ('', 'sin tapar el costado', Gesto.cambianDeSitio),
  ('', 'le cuesta ya subir la pierna', Gesto.manosEnLasRodillas),
  ('', 'las patadas que le faltan', Gesto.patadaQuePasa),
];

/// El movimiento propio de [frase], contando [tecnica]; null, el de siempre.
Gesto? gestoDe(String tecnica, String frase) {
  for (final (String t, String trozo, Gesto g) in kGestos) {
    if (t == tecnica && frase.contains(trozo)) return g;
  }
  return null;
}

extension _Gestos on _Montador {
  void gesto(Suceso s, bool cierra) {
    final Gesto g = s.gesto!;
    final int q = s.quien, o = 1 - q;
    final double ini = s.ms.toDouble(), d = s.dura.toDouble();
    // De pie se mueven por el tapiz; en el suelo, donde están.
    final bool enPie = !g.enSuelo;
    // Lo que acaba en el suelo, va donde se queda el suelo.
    final double x = enPie && g.en == null ? rumbo * (q == 0 ? 1 : -1) : 0;

    /// Una clave en el marco del que actúa: él a la izquierda, mirando a la
    /// derecha; [a] es él y [b] el otro.
    /// [delante]: el otro se pinta por delante (la pierna que le tienen cogida
    /// se ve entera, con las manos por encima).
    void k(double f, _Postura a, _Postura b, {Curve curva = Curves.easeInOut, bool delante = false}) =>
        clave(ini + d * f, _lados(q, _mover(a, x), _mover(b, x)),
            curva: curva, capas: delante ? (q == 0 ? _Capas.receptorDelante : _Capas.normal) : null);
    void pega(double f, _Parte parte, double fuerza, [int? quien]) {
      golpe(ini + d * f, parte, fuerza, quien ?? q);
      if (parte == _Parte.manoT || parte == _Parte.codoT) suelta = q;
    }

    void cae(double f, double fuerza, [int? quien]) => porrazo(ini + d * f, fuerza, quien ?? o);
    void ruido(double f, Sfx sfx, {bool vibra = false}) => sonido(ini + d * f, sfx, vibra: vibra);
    void coge(double a, double b, List<_Agarre> l) => agarres.add(_Agarres(_t(ini + d * a), _t(ini + d * b), q == 0 ? l : _delOtro(l)));

    /// El árbitro en [px] del marco del que actúa, mirando a [mira].
    void arbitroEn(_Postura p, double px, [double mira = -1]) =>
        arbitro = p.en(q == 0 ? px + x : -px - x, q == 0 ? mira : -mira);
    final _Postura? arbitroDeAntes = arbitro;

    /// Desde aquí están en el suelo con [quien] encima.
    void encimaDe(int quien) {
      sitio = _Sitio.suelo;
      arriba = quien;
    }

    final _Postura ya = _base(-0.30), otro = _base(0.30, -1);
    _Postura guardia(double px) => _guardia(px);
    _Postura rival(double px, [double rebote = 0]) => _guardia(px, -1, rebote);

    /// La cuenta: el árbitro a su lado, subiendo y bajando el brazo.
    void cuenta(double desde, double hasta, _Postura a, _Postura b, {double px = 0.82, double mira = -1}) {
      const int veces = 4;
      for (int i = 0; i <= veces * 2; i++) {
        final double f = desde + (hasta - desde) * i / (veces * 2);
        arbitroEn(i.isEven ? _esperaP.con(tronco: 8, hD: 158, cD: 178) : _esperaP.con(tronco: 16, hD: 84, cD: 96), px, mira);
        k(f, a, b);
        if (i.isOdd) ruido(f, Sfx.whoosh);
      }
    }

    /// Llega un golpe en [f] y se va a la lona; el árbitro le cuenta.
    void tumbado(double f, _Postura golpeando, _Parte parte, _Postura queda, {Zona zona = Zona.cabeza}) {
      k(f * 0.55, guardia(-0.24), rival(0.30));
      k(f, golpeando, zona == Zona.cuerpo ? _dobladoP.en(0.34, -1) : _tocado(0.34, -1), curva: Curves.easeIn);
      pega(f, parte, 1);
      k(f + 0.07, golpeando, zona == Zona.cuerpo ? _dobladoP.con(tronco: 84).en(0.36, -1) : _tambaleoP.en(0.38, -1));
      k(f + 0.18, guardia(-0.18), _cayendoP.con(y: 0.34, tronco: -30).en(0.40, -1), curva: Curves.easeIn);
      k(f + 0.30, guardia(-0.26), queda, curva: Curves.easeIn);
      cae(f + 0.30, 0.6);
      plano(ini + d * f, zoom: 1.24);
      // A la esquina neutral mientras le cuentan.
      cuenta(f + 0.38, 0.90, guardia(-0.66), queda);
      k(0.97, guardia(-0.50), _rodillaP.en(0.44, -1));
      ruido(f + 0.3, Sfx.crowd, vibra: true);
    }

    /// Al suelo y quien actúa encima, asentándose.
    void encima(double f, {double fuerza = 0.9}) {
      encimaDe(q);
      k(f, _caeEncimaP.en(0.12), _lonaP.con(mD: 140, rD: 60, mT: 124, rT: 50).en(0.32, -1), curva: Curves.easeIn);
      cae(f, fuerza);
      ruido(f, Sfx.crowd);
    }

    /// Sumisión: se agarran, aprieta dos veces.
    void llave(_Llave l) => _llave(q, l, ini, d, fin: cierra);

    clave(ini, neutro());
    // Para lo que se trabaja en el suelo sin cambiar de posición: el de
    // arriba y el de abajo como están.
    final _Par quietos = _enElSuelo(posSuelo, ver);
    final _Postura sobre = quietos.$1, abajo = quietos.$2;
    abrazando = enPie &&
        (g.accion == Accion.derribo || g.accion == Accion.derriboParado || g == Gesto.pechoQueEmpuja || g == Gesto.saltandoHastaSacarlo);
    if (enPie && g.accion != Accion.intentoDeSumision) sitio = _Sitio.pie;

    switch (g) {
      // ── Caídas por golpe ──
      case Gesto.cruceQueTumba:
        tumbado(0.14, _directoP.en(-0.10), _Parte.manoT, _arrodilladoP.con(tronco: 40, cabeza: 44).en(0.44, -1));
      case Gesto.rodillaQueTumba:
        k(0.08, guardia(-0.24), _agacheP.en(0.22, -1));
        k(0.18, _rodillazoP.con(tronco: -8, mT: 106).en(-0.08), _shootP.con(tronco: 52, y: 0.34).en(0.14, -1), curva: Curves.easeIn);
        pega(0.18, _Parte.rodillaT, 1);
        k(0.30, _rodillazoP.en(-0.10), _cayendoP.en(0.36, -1));
        k(0.46, guardia(-0.28), _sentadoP.con(tronco: -16, cabeza: -26).en(0.44, -1), curva: Curves.easeIn);
        cae(0.46, 0.6);
        cuenta(0.54, 0.90, guardia(-0.62), _sentadoP.con(tronco: 6, cabeza: 26).en(0.44, -1));
        k(0.97, guardia(-0.50), _rodillaP.en(0.44, -1));
        ruido(0.4, Sfx.crowd, vibra: true);
      case Gesto.ganchoQueTumba:
        // Se queda sentado, con la espalda en las cuerdas.
        tumbado(0.14, _ganchoP.en(-0.08), _Parte.manoT, _sentadoP.con(tronco: -30, cabeza: 34, hD: -60, cD: -30).en(0.52, -1));
      case Gesto.patadaQueTumba:
        k(0.09, _directoP.en(-0.14), _bloqueoP.en(0.34, -1));
        tumbado(0.2, _patadaAltaP.en(-0.10), _Parte.pieT, _sentadoP.con(tronco: -24, cabeza: 30).en(0.46, -1));
        pega(0.09, _Parte.manoT, 0.6);
      case Gesto.lateralQueTumba:
        tumbado(0.2, _ladoP.en(-0.14), _Parte.pieT, _arrodilladoP.con(tronco: 76, cabeza: 34, hD: 20, cD: 140).en(0.46, -1),
            zona: Zona.cuerpo);
      case Gesto.cuentaDePie:
        k(0.06, guardia(-0.24), rival(0.30));
        k(0.12, _directoP.en(-0.10), _tocado(0.34, -1), curva: Curves.easeIn);
        pega(0.12, _Parte.manoT, 0.9);
        k(0.22, guardia(-0.30), _tambaleoP.en(0.38, -1));
        // El árbitro se mete en medio y le cuenta de pie.
        arbitroEn(_paraP, -0.12, 1);
        k(0.34, guardia(-0.56), _tambaleoP.con(cabeza: 14).en(0.40, -1));
        cuenta(0.42, 0.84, guardia(-0.72), _guardia(0.38, -1).con(hD: 70, cD: 170, hT: 60, cT: 172), px: -0.12, mira: 1);
        k(0.93, guardia(-0.50), rival(0.34, 1));
        ruido(0.14, Sfx.crowd, vibra: true);

      // ── Golpes ──
      case Gesto.unoDos:
        k(0.24, _jabP.en(-0.14), rival(0.30), curva: Curves.easeIn);
        pega(0.24, _Parte.manoD, 0.4);
        k(0.40, guardia(-0.16), _tocado(0.33, -1, 0.5));
        k(0.58, _directoP.en(-0.08), _tocado(0.35, -1), curva: Curves.easeIn);
        pega(0.58, _Parte.manoT, 0.75);
        k(0.74, _directoP.en(-0.08), _tambaleoP.en(0.40, -1));
        k(0.93, ya, otro);
      case Gesto.unoDosGancho:
        k(0.18, _jabP.en(-0.14), rival(0.30), curva: Curves.easeIn);
        pega(0.18, _Parte.manoD, 0.4);
        k(0.30, guardia(-0.15), _tocado(0.32, -1, 0.5));
        k(0.44, _directoP.en(-0.09), _tocado(0.34, -1), curva: Curves.easeIn);
        pega(0.44, _Parte.manoT, 0.65);
        k(0.60, _cargaP.en(-0.10), _guardia(0.36, -1).con(cabeza: -20));
        k(0.74, _ganchoP.en(-0.04), _caraGiradaP.en(0.36, -1), curva: Curves.easeIn);
        pega(0.74, _Parte.manoT, 0.85);
        k(0.93, guardia(-0.26), _tambaleoP.en(0.40, -1));
      case Gesto.tresYSalir:
        k(0.14, _jabP.en(-0.14), _bloqueoP.en(0.32, -1), curva: Curves.easeIn);
        pega(0.14, _Parte.manoD, 0.4);
        k(0.24, guardia(-0.15), rival(0.32));
        k(0.36, _directoP.en(-0.09), _tocado(0.34, -1, 0.6), curva: Curves.easeIn);
        pega(0.36, _Parte.manoT, 0.6);
        k(0.48, guardia(-0.12), rival(0.34));
        k(0.60, _ganchoP.en(-0.06), _caraGiradaP.en(0.35, -1), curva: Curves.easeIn);
        pega(0.60, _Parte.manoT, 0.75);
        // Sale girando, fuera de su alcance.
        k(0.74, _cargaP.en(-0.22, -1), rival(0.34));
        k(0.86, _cargaP.en(-0.46), _jabP.con(hD: 80).en(0.30, -1));
        k(0.96, ya.en(-0.42), otro);
        ruido(0.72, Sfx.whoosh);
      case Gesto.cuatroEnLaEsquina:
        k(0.14, guardia(-0.04), _atrasP.en(0.58, -1));
        k(0.26, _jabP.en(0.14), _bloqueoP.en(0.60, -1), curva: Curves.easeIn);
        pega(0.26, _Parte.manoD, 0.4);
        k(0.42, _directoP.en(0.18), _tocado(0.62, -1, 0.7), curva: Curves.easeIn);
        pega(0.42, _Parte.manoT, 0.6);
        k(0.57, _ganchoP.en(0.22), _caraGiradaP.en(0.62, -1), curva: Curves.easeIn);
        pega(0.57, _Parte.manoT, 0.7);
        k(0.72, _upperDelanteP.en(0.22), _tambaleoP.en(0.62, -1), curva: Curves.easeIn);
        pega(0.72, _Parte.manoD, 0.85);
        k(0.86, guardia(0.02), _bloqueoP.con(tronco: 26, y: 0.42).en(0.62, -1));
        ruido(0.75, Sfx.crowd);
      case Gesto.jabAlAvanzar:
        // El otro avanza y se lo encuentra.
        k(0.30, guardia(-0.32), _guardia(0.40, -1).con(mD: 34, mT: -36));
        k(0.50, _jabLargoP.en(-0.18), _tocado(0.24, -1, 0.7), curva: Curves.easeIn);
        pega(0.50, _Parte.manoD, 0.55);
        k(0.68, _jabLargoP.en(-0.18), _atrasP.en(0.34, -1));
        k(0.92, ya, otro);
      case Gesto.dobleJab:
        k(0.26, _jabP.en(-0.14), _tocado(0.32, -1, 0.5), curva: Curves.easeIn);
        pega(0.26, _Parte.manoD, 0.4);
        k(0.48, guardia(-0.17), rival(0.32));
        k(0.72, _jabLargoP.en(-0.14), _tocado(0.35, -1, 0.7), curva: Curves.easeIn);
        pega(0.72, _Parte.manoD, 0.5);
        k(0.93, ya, otro);
      case Gesto.entraYSale:
        k(0.22, _jabLargoP.en(-0.14), _tocado(0.32, -1, 0.5), curva: Curves.easeIn);
        pega(0.22, _Parte.manoD, 0.45);
        k(0.44, _atrasP.en(-0.54), _jabP.con(hD: 80).en(0.28, -1));
        k(0.58, _cargaP.en(-0.46), rival(0.30));
        k(0.74, _directoP.en(-0.12), _tocado(0.34, -1), curva: Curves.easeIn);
        pega(0.74, _Parte.manoT, 0.65);
        k(0.93, guardia(-0.38), otro);
        ruido(0.4, Sfx.whoosh);
      case Gesto.dosManosYPatada:
        k(0.20, _jabP.en(-0.14), _bloqueoP.en(0.32, -1), curva: Curves.easeIn);
        pega(0.20, _Parte.manoD, 0.4);
        k(0.42, _directoP.en(-0.10), _bloqueoP.con(cabeza: 24).en(0.34, -1), curva: Curves.easeIn);
        pega(0.42, _Parte.manoT, 0.55);
        k(0.58, _cargaP.en(-0.14), rival(0.36));
        k(0.76, _patadaP.en(-0.12), _dobladoP.con(tronco: 44).en(0.40, -1), curva: Curves.easeIn);
        pega(0.76, _Parte.pieT, 0.8);
        k(0.93, guardia(-0.28), _dolorP.en(0.40, -1));
      case Gesto.patadaYPuno:
        k(0.28, _frontalDelanteP.en(-0.24), _guardia(0.28, -1).con(hD: 20, cD: 110), curva: Curves.easeIn);
        pega(0.30, _Parte.pieD, 0.55);
        k(0.46, _patadaBajaP.con(mT: 20, rT: 0, mD: 30).en(-0.18), _dobladoP.con(tronco: 30).en(0.32, -1));
        k(0.68, _directoP.en(-0.07), _tocado(0.34, -1), curva: Curves.easeIn);
        pega(0.68, _Parte.manoT, 0.75);
        k(0.93, ya, otro);
      case Gesto.ganchoBajoElCodo:
        k(0.30, _agacheP.con(y: 0.36, tronco: 34).en(-0.22), _guardia(0.30, -1).con(hD: 66, cD: 160));
        k(0.56, _higadoP.en(-0.13), _dobladoP.con(tronco: 40, hD: 40, cD: 150).en(0.32, -1), curva: Curves.easeIn);
        pega(0.56, _Parte.manoT, 0.8);
        k(0.76, _higadoP.en(-0.14), _dolorP.en(0.34, -1));
        k(0.93, ya, otro);
      case Gesto.punoGiratorio:
        // Da la espalda y sale el puño con la vuelta entera.
        k(0.22, _cargaP.en(-0.20), rival(0.30));
        k(0.36, _cargaP.con(tronco: 6).en(-0.16, -1), rival(0.30), curva: Curves.easeIn);
        k(0.58, _revesP.en(-0.10), _caraGiradaP.en(0.34, -1), curva: Curves.easeIn);
        pega(0.58, _Parte.manoT, 0.75);
        k(0.76, _revesP.en(-0.08), _tambaleoP.en(0.38, -1));
        k(0.94, ya, otro);
        ruido(0.4, Sfx.whoosh);
      case Gesto.lateralConPaso:
        k(0.20, _perfilP.en(-0.44), rival(0.34));
        k(0.36, _perfilP.con(y: 0.54, mD: 46, rD: -30, mT: 10, rT: -60).en(-0.30), rival(0.34), curva: Curves.easeIn);
        k(0.62, _ladoP.en(-0.14), _dobladoP.con(tronco: 56).en(0.38, -1), curva: Curves.easeIn);
        pega(0.62, _Parte.pieT, 0.85);
        k(0.78, _ladoP.en(-0.12), _atrasP.en(0.56, -1));
        k(0.94, ya, _dolorP.en(0.42, -1));
        ruido(0.36, Sfx.whoosh);
      case Gesto.lateralQueDespide:
        k(0.22, _perfilP.con(mT: 40, rT: -50).en(-0.26), rival(0.30));
        k(0.40, _ladoP.en(-0.14), _dobladoP.con(tronco: 46).en(0.34, -1), curva: Curves.easeIn);
        pega(0.40, _Parte.pieT, 0.9);
        k(0.56, _ladoP.en(-0.12), _atrasP.con(tronco: -30).en(0.56, -1), curva: Curves.easeOut);
        k(0.72, _perfilP.en(-0.20), _atrasP.con(mD: 50, rD: 30).en(0.74, -1));
        k(0.88, _perfilP.en(-0.20), _guardia(0.86, -1).con(tronco: 22));
        plano(ini + d * 0.4, zoom: 1.2);
      case Gesto.lateralAlQueEntra:
        k(0.20, _perfilP.en(-0.36), _shootP.con(y: 0.45, tronco: 22, hD: 80, cD: 110).en(0.42, -1));
        k(0.36, _perfilP.con(mT: 70, rT: -40, tronco: -10).en(-0.30), _shootP.con(y: 0.45, tronco: 26).en(0.24, -1), curva: Curves.easeIn);
        k(0.50, _ladoP.en(-0.24), _dobladoP.con(tronco: 80, y: 0.42).en(0.24, -1), curva: Curves.easeIn);
        pega(0.50, _Parte.pieT, 1);
        k(0.70, _perfilP.en(-0.28), _dolorP.con(y: 0.34, tronco: 56).en(0.34, -1));
        k(0.92, _perfilP.en(-0.30), _arrodilladoP.en(0.36, -1));
        ruido(0.5, Sfx.crowd, vibra: true);
      case Gesto.lateralFueraDeLaPlataforma:
        k(0.24, _perfilP.en(0.04), _atrasP.en(0.64, -1));
        k(0.45, _ladoP.en(0.22), _dobladoP.con(tronco: 36).en(0.72, -1), curva: Curves.easeIn);
        pega(0.45, _Parte.pieT, 0.9);
        k(0.66, _perfilP.en(0.20), _cayendoP.con(y: 0.50).en(0.90, -1));
        k(0.86, _perfilP.en(0.14), _lonaP.en(1.02, -1), curva: Curves.easeIn);
        cae(0.86, 0.8);
        ruido(0.88, Sfx.crowd, vibra: true);
      case Gesto.dobleCostado:
        k(0.14, _cargaP.en(-0.18), rival(0.30));
        k(0.32, _patadaP.en(-0.12), _dobladoP.con(tronco: 34).en(0.36, -1), curva: Curves.easeIn);
        pega(0.32, _Parte.pieT, 0.6);
        // Recoge sin apoyar y la suelta otra vez.
        k(0.50, _frenaPataP.con(mD: -6, rD: 0, mT: 66, rT: -30, tronco: -10).en(-0.16), rival(0.36));
        k(0.72, _patadaP.con(tronco: -32, mT: 102, rT: 102).en(-0.11), _dobladoP.con(tronco: 50).en(0.40, -1), curva: Curves.easeIn);
        pega(0.72, _Parte.pieT, 0.8);
        k(0.93, guardia(-0.28), _dolorP.en(0.40, -1));
      case Gesto.patadaHacha:
        k(0.20, _cargaP.en(-0.18), rival(0.30));
        // Arriba del todo, por encima de la cabeza, y cae el talón.
        k(0.38, _hachaP.con(mT: 170, rT: 170).en(-0.14), rival(0.30), curva: Curves.easeOut);
        k(0.52, _hachaP.con(mT: 172, rT: 172).en(-0.11), rival(0.30), curva: Curves.easeOut);
        k(0.64, _hachaP.con(mT: 126, rT: 118, tronco: -16).en(-0.09), _tocadoP.con(tronco: 10, cabeza: 42).en(0.33, -1), curva: Curves.easeIn);
        pega(0.64, _Parte.pieT, 0.85);
        k(0.80, _patadaBajaP.con(mT: 40, rT: 30).en(-0.12), _tambaleoP.en(0.36, -1));
        k(0.94, ya, otro);
        ruido(0.4, Sfx.whoosh);
      case Gesto.amagoYCabeza:
        // Enseña abajo, el otro baja las manos, y sube arriba.
        k(0.20, _patadaP.con(tronco: -12, mT: 62, rT: 20).en(-0.16), _guardia(0.30, -1).con(tronco: 26, hD: 14, cD: 70, hT: 8, cT: 60));
        k(0.44, _frenaPataP.con(mD: -6, rD: 0, mT: 76, rT: -30).en(-0.18), _guardia(0.30, -1).con(tronco: 20, hD: 14, cD: 60));
        k(0.72, _patadaAltaP.en(-0.10), _tocado(0.34, -1), curva: Curves.easeIn);
        pega(0.72, _Parte.pieT, 0.9);
        k(0.86, _patadaAltaP.con(mT: 110, rT: 90).en(-0.12), _tambaleoP.en(0.38, -1));
        k(0.96, ya, otro);
        ruido(0.14, Sfx.whoosh);
      case Gesto.patadaDeGancho:
        k(0.18, _cargaP.en(-0.20), rival(0.30));
        // Pasa la pierna estirada por delante y vuelve con el talón.
        k(0.40, _altaDelanteP.con(mD: 98, rD: 102, tronco: -24).en(-0.30), rival(0.30), curva: Curves.easeOut);
        k(0.62, _altaDelanteP.con(mD: 134, rD: 64, tronco: -34).en(-0.10), _caraGiradaP.con(cabeza: -54).en(0.34, -1), curva: Curves.easeIn);
        pega(0.62, _Parte.pieD, 0.85);
        k(0.80, _altaDelanteP.con(mD: 90, rD: -10, tronco: -12).en(-0.14), _tambaleoP.en(0.38, -1));
        k(0.95, ya, otro);
        ruido(0.36, Sfx.whoosh);
      case Gesto.empujonDePierna:
        k(0.24, _frenaPataP.con(mD: 96, rD: -10, tronco: 0).en(-0.20), rival(0.30));
        k(0.45, _frontalDelanteP.con(tronco: -24, mD: 90, rD: 84).en(-0.16), _dobladoP.con(tronco: 26).en(0.36, -1), curva: Curves.easeIn);
        pega(0.45, _Parte.pieD, 0.65);
        k(0.66, _frontalDelanteP.en(-0.14), _atrasP.con(tronco: -26).en(0.52, -1));
        k(0.92, ya, otro);
      case Gesto.altaSinMoverse:
        k(0.24, _frenaPataP.con(mD: 90, rD: -20).en(-0.20), rival(0.30));
        k(0.50, _altaDelanteP.en(-0.16), _tocado(0.32, -1, 0.7), curva: Curves.easeIn);
        pega(0.50, _Parte.pieD, 0.7);
        k(0.70, _frenaPataP.con(mD: 100, rD: -10).en(-0.20), _atrasP.en(0.36, -1));
        k(0.94, ya, otro);

      // ── Kárate ──
      case Gesto.gyaku:
        k(0.28, _estocadaP.con(y: 0.42, hD: 60, cD: 120, hT: -10, cT: 110).en(-0.26), _perfilP.en(0.30, -1));
        k(0.52, _directoBajoP.con(tronco: 20, hT: 88, cT: 90, hD: -20, cD: 100).en(-0.07), _dobladoP.con(tronco: 30).en(0.32, -1),
            curva: Curves.easeIn);
        pega(0.52, _Parte.manoT, 0.65);
        k(0.74, _directoBajoP.con(tronco: 18, hT: 88, cT: 90, hD: -20, cD: 100).en(-0.08), _perfilP.en(0.34, -1));
        k(0.94, _perfilP.en(-0.32), _perfilP.en(0.32, -1));
      case Gesto.kizami:
        k(0.30, _perfilP.con(y: 0.42).en(-0.28), _perfilP.en(0.30, -1));
        k(0.50, _jabLargoP.con(hD: 112, cD: 108, hT: -10, cT: 90).en(-0.12), _tocado(0.32, -1, 0.35), curva: Curves.easeIn);
        pega(0.50, _Parte.manoD, 0.35);
        // Y fuera, tan rápido como entró.
        k(0.72, _perfilP.en(-0.46), _perfilP.en(0.32, -1), curva: Curves.easeOut);
        k(0.95, _perfilP.en(-0.32), _perfilP.en(0.32, -1));
      case Gesto.marcaAbajoDeLejos:
        k(0.22, _perfilP.con(y: 0.40).en(-0.62), _perfilP.en(0.30, -1));
        k(0.40, _estocadaP.con(y: 0.34, hD: 40, cD: 120).en(-0.36), _perfilP.en(0.30, -1), curva: Curves.easeIn);
        k(0.56, _estocadaP.con(y: 0.31, tronco: 24, hD: 72, cD: 74).en(-0.10), _dobladoP.con(tronco: 24).en(0.31, -1), curva: Curves.easeIn);
        pega(0.56, _Parte.manoD, 0.55);
        k(0.78, _estocadaP.con(y: 0.33, tronco: 22, hD: 72, cD: 74).en(-0.11), _perfilP.en(0.34, -1));
        k(0.95, _perfilP.en(-0.32), _perfilP.en(0.32, -1));
        ruido(0.3, Sfx.whoosh);
      case Gesto.aLaVez:
        k(0.26, _perfilP.en(-0.26), _perfilP.en(0.28, -1));
        // Salen los dos, pero el suyo llega y el otro se queda a medias.
        k(0.50, _directoP.en(-0.08), _jabP.con(hD: 68, cD: 108, cabeza: -30).en(0.32, -1), curva: Curves.easeIn);
        pega(0.50, _Parte.manoT, 0.6);
        k(0.70, _directoP.en(-0.08), _tocado(0.36, -1, 0.5));
        k(0.95, _perfilP.en(-0.32), _perfilP.en(0.32, -1));
      case Gesto.yaLoTenia:
        k(0.26, _jabP.con(hD: 92, cD: 92, tronco: 8).en(-0.22), _perfilP.en(0.46, -1));
        k(0.56, _jabP.con(hD: 92, cD: 92, tronco: 12).en(-0.20), _tocado(0.17, -1, 0.6), curva: Curves.easeIn);
        pega(0.56, _Parte.manoD, 0.6);
        k(0.76, _jabP.con(hD: 92, cD: 92).en(-0.20), _atrasP.en(0.30, -1));
        k(0.95, _perfilP.en(-0.32), _perfilP.en(0.32, -1));
      case Gesto.barridoYRemate:
        k(0.16, _perfilP.en(-0.18), _perfilP.en(0.24, -1));
        k(0.30, _patadaBajaP.con(y: 0.45, mT: 44, rT: 50, tronco: -8).en(-0.10), _perfilP.con(mD: 60, rD: 40).en(0.24, -1),
            curva: Curves.easeIn);
        pega(0.30, _Parte.pieT, 0.6);
        k(0.46, _perfilP.en(-0.12), _cayendoP.con(y: 0.34).en(0.36, -1), curva: Curves.easeIn);
        k(0.54, _perfilP.en(-0.08), _lonaP.en(0.40, -1), curva: Curves.easeIn);
        cae(0.54, 0.7);
        // El puño abajo, antes de que se entere.
        k(0.66, _estocadaP.con(y: 0.30, tronco: 40, cabeza: 14, hD: 26, cD: 22, hT: -30, cT: 100).en(0.06), _lonaP.en(0.40, -1),
            curva: Curves.easeIn);
        pega(0.66, _Parte.manoD, 0.45);
        k(0.82, _estocadaP.con(y: 0.32, tronco: 36, hD: 30, cD: 30).en(0.05), _lonaP.en(0.40, -1));
        k(0.95, _perfilP.en(-0.30), _rodillaP.en(0.40, -1));
        ruido(0.66, Sfx.crowd, vibra: true);

      // ── La patada atrapada ──
      case Gesto.atrapaYBarre:
        k(0.20, _empujaP.con(hD: 62, cD: 96, hT: 50, cT: 108).en(-0.14), _patadaP.en(0.18, -1), curva: Curves.easeIn, delante: true);
        coge(0.20, 0.62, const [_Agarre(_Parte.manoD, _Blanco.muslo), _Agarre(_Parte.manoT, _Blanco.muslo, encima: false)]);
        k(0.40, _empujaP.con(hD: 62, cD: 96, hT: 50, cT: 108, tronco: 4).en(-0.14), _patadaP.con(tronco: -14, hD: 110, cD: 120).en(0.18, -1), delante: true);
        k(0.54, _patadaBajaP.con(y: 0.45, mT: 52, rT: 58, hD: 70, cD: 96, hT: 56, cT: 108).en(-0.10),
            _patadaP.con(tronco: -30, mD: 30, rD: 40).en(0.22, -1), curva: Curves.easeIn, delante: true);
        k(0.66, _perfilP.en(-0.14), _cayendoP.con(y: 0.30, mT: 90, rT: 70).en(0.34, -1), curva: Curves.easeIn);
        k(0.76, _perfilP.en(-0.18), _lonaP.en(0.40, -1), curva: Curves.easeIn);
        cae(0.76, 0.8);
        k(0.94, _perfilP.en(-0.30), _sentadoP.en(0.40, -1));
        ruido(0.2, Sfx.whoosh);
        ruido(0.76, Sfx.crowd);
      case Gesto.andaConElPie:
        k(0.14, _empujaP.con(hD: 80, cD: 110).en(-0.14), _patadaAltaP.con(mT: 100, rT: 96).en(0.20, -1), curva: Curves.easeIn, delante: true);
        // La pierna al hombro y camina: el otro, a la pata coja.
        coge(0.16, 0.66, const [_Agarre(_Parte.manoD, _Blanco.muslo), _Agarre(_Parte.manoT, _Blanco.muslo, encima: false)]);
        k(0.30, _levantarP.con(tronco: 8, hD: 100, cD: 150, hT: 92, cT: 140).en(-0.12),
            _patadaAltaP.con(mT: 124, rT: 118, tronco: -16, y: 0.47).en(0.24, -1), delante: true);
        k(0.42, _levantarP.con(mD: 40, rD: 6, mT: -20, rT: -24).en(0.02),
            _patadaAltaP.con(mT: 124, rT: 118, tronco: -20, y: 0.52).en(0.38, -1), delante: true);
        k(0.54, _levantarP.con(mD: -14, rD: -20, mT: 36, rT: 4).en(0.16),
            _patadaAltaP.con(mT: 124, rT: 118, tronco: -22, y: 0.47).en(0.52, -1), delante: true);
        k(0.66, _levantarP.con(mD: 40, rD: 6, mT: -20, rT: -24).en(0.28),
            _patadaAltaP.con(mT: 126, rT: 120, tronco: -28, y: 0.52).en(0.64, -1), delante: true);
        k(0.78, _levantarP.con(tronco: 26).en(0.34), _cayendoP.con(y: 0.34, mT: 110, rT: 90).en(0.80, -1), curva: Curves.easeIn);
        k(0.86, _perfilP.en(0.28), _lonaP.en(0.86, -1), curva: Curves.easeIn);
        cae(0.86, 0.9);
        k(0.95, _perfilP.en(0.10), _sentadoP.en(0.80, -1));
        ruido(0.86, Sfx.crowd, vibra: true);
      case Gesto.levantaLaPierna:
        k(0.18, _empujaP.con(hD: 50, cD: 90, hT: 40, cT: 100, y: 0.42).en(-0.14), _patadaP.en(0.18, -1), curva: Curves.easeIn, delante: true);
        coge(0.18, 0.62, const [_Agarre(_Parte.manoD, _Blanco.muslo), _Agarre(_Parte.manoT, _Blanco.muslo, encima: false)]);
        k(0.40, _levantarP.con(tronco: -6, hD: 112, cD: 160, hT: 100, cT: 150).en(-0.10),
            _patadaAltaP.con(mT: 140, rT: 134, tronco: -40).en(0.22, -1), delante: true);
        k(0.56, _levantarP.con(tronco: -14, hD: 140, cD: 170, hT: 130, cT: 160).en(-0.06),
            _cayendoP.con(y: 0.50, tronco: -70, mT: 130, rT: 110).en(0.30, -1), delante: true);
        k(0.66, _perfilP.en(-0.10), _lonaP.en(0.40, -1), curva: Curves.easeIn);
        cae(0.66, 0.9);
        k(0.93, _perfilP.en(-0.30), _sentadoP.en(0.40, -1));
        ruido(0.66, Sfx.crowd);

      // ── Agarrados de pie ──
      case Gesto.rodillaTirando || Gesto.dosRodillas || Gesto.descolocaYRodilla:
        abrazando = true;
        sitio = _Sitio.clinch;
        coge(0.16, 0.90, const [_Agarre(_Parte.manoD, _Blanco.nuca), _Agarre(_Parte.manoT, _Blanco.nuca, encima: false)]);
        k(0.18, _clinchP.en(-0.17), _clinchP.en(0.19, -1), curva: Curves.easeIn);
        final _Postura baja = _clinchP.con(y: 0.42, tronco: 50, cabeza: 34).en(0.23, -1);
        final _Postura rod = _rodillazoP.con(tronco: -6, mT: 108).en(-0.15);
        final _Postura golpeado = _dobladoP.con(tronco: 68, y: 0.45).en(0.23, -1);
        if (g == Gesto.rodillaTirando) {
          k(0.40, _clinchP.con(tronco: 2, hD: 60, cD: 150, hT: 50, cT: 150).en(-0.14), baja);
          k(0.58, rod, golpeado, curva: Curves.easeIn);
          pega(0.58, _Parte.rodillaT, 0.9);
          k(0.78, _clinchP.en(-0.14), baja);
        } else if (g == Gesto.dosRodillas) {
          k(0.34, rod, golpeado, curva: Curves.easeIn);
          pega(0.34, _Parte.rodillaT, 0.75);
          k(0.52, _clinchP.en(-0.14), baja);
          k(0.68, rod.con(mT: 116), golpeado, curva: Curves.easeIn);
          pega(0.68, _Parte.rodillaT, 0.85);
          k(0.82, _clinchP.en(-0.14), baja);
        } else {
          // Le gira de lado y ahí le entra por el costado.
          k(0.40, _clinchP.con(tronco: -6, mD: 40, rD: 10, mT: -40, rT: -20).en(-0.28), _clinchP.con(tronco: 40).en(0.0, -1));
          k(0.56, _clinchP.en(-0.24), _clinchP.con(tronco: 30, mD: -10, rD: -20).en(0.02, -1));
          k(0.72, _rodillazoP.con(tronco: -12, mT: 96, rT: -30).en(-0.24), _dobladoP.con(tronco: 60).en(0.04, -1), curva: Curves.easeIn);
          pega(0.72, _Parte.rodillaT, 0.9);
          k(0.86, _clinchP.en(-0.20), baja.en(0.08, -1));
        }
        sitio = _Sitio.pie;
        abrazando = false;
      case Gesto.tironYSolo:
        coge(0.16, 0.56, const [_Agarre(_Parte.manoD, _Blanco.nuca), _Agarre(_Parte.manoT, _Blanco.brazoD)]);
        k(0.18, _clinchP.en(-0.10), _clinchP.en(0.18, -1), curva: Curves.easeIn);
        k(0.38, _clinchP.con(tronco: -14, mT: -46, rT: -30).en(-0.30), _clinchP.con(tronco: 44, mD: 56, rD: 30).en(0.06, -1));
        k(0.52, _perfilP.con(y: 0.44).en(-0.46), _dobladoP.con(tronco: 84, y: 0.36).en(-0.04, -1), curva: Curves.easeIn);
        k(0.62, _perfilP.en(-0.52), _bocaAbajoP.en(0.02, -1), curva: Curves.easeIn);
        cae(0.62, 0.7);
        k(0.90, _perfilP.en(-0.52), _tortugaP.en(0.06, -1));
        ruido(0.62, Sfx.crowd);
      case Gesto.codoAlSalir:
        abrazando = true;
        k(0.16, _clinchP.en(-0.14), _clinchP.en(0.16, -1), curva: Curves.easeIn);
        k(0.36, _empujaP.en(-0.24), _atrasP.en(0.30, -1));
        abrazando = false;
        k(0.62, _codoP.en(-0.08), _caraGiradaP.en(0.28, -1), curva: Curves.easeIn);
        pega(0.62, _Parte.codoT, 0.85);
        k(0.78, _codoP.con(hT: 130, cT: 300).en(-0.06), _tambaleoP.en(0.34, -1));
        k(0.95, ya, otro);
      case Gesto.codoPorElCentro:
        k(0.28, _cargaP.en(-0.14), rival(0.28));
        k(0.52, _codoSubeP.con(hT: 146, cT: 274).en(-0.04), _tocadoP.con(cabeza: -46).en(0.30, -1), curva: Curves.easeIn);
        pega(0.52, _Parte.codoT, 0.85);
        k(0.74, _codoSubeP.en(-0.05), _tambaleoP.en(0.34, -1));
        k(0.94, ya, otro);

      // ── Derribos ──
      case Gesto.seoiDePie:
        coge(0.14, 0.48, const [_Agarre(_Parte.manoD, _Blanco.pecho), _Agarre(_Parte.manoT, _Blanco.brazoD)]);
        k(0.16, _agarreP.en(-0.06), _agarreP.en(0.20, -1), curva: Curves.easeIn);
        // Gira, mete la cadera por debajo y se lo echa a la espalda.
        k(0.30, _agarreP.con(y: 0.40, tronco: 20).en(0.04, -1), _agarreP.con(tronco: 28).en(0.16, -1));
        k(0.44, _dobladoP.con(tronco: 40, y: 0.34, hD: 110, cD: 150, hT: 100, cT: 140).en(0.04, -1),
            _alzadoP.con(tronco: 30, y: 0.60, mD: 10, rD: -30, mT: -10, rT: -50).en(0.10, -1));
        k(0.56, _dobladoP.con(tronco: 66, y: 0.36).en(0.04, -1),
            _alzadoP.con(tronco: 110, y: 0.82, mD: -100, rD: -120, mT: -130, rT: -150).en(0.02, -1));
        k(0.66, _dobladoP.con(tronco: 80, y: 0.36).en(0.02, -1), _lonaP.con(mD: 130, rD: 80).en(0.30, -1), curva: Curves.easeIn);
        cae(0.66, 1);
        ruido(0.66, Sfx.crowd, vibra: true);
        encima(0.84, fuerza: 0.5);
      case Gesto.barridoDeTobillo:
        coge(0.14, 0.52, const [_Agarre(_Parte.manoD, _Blanco.pecho), _Agarre(_Parte.manoT, _Blanco.brazoD)]);
        k(0.18, _agarreP.en(-0.08), _agarreP.en(0.22, -1), curva: Curves.easeIn);
        k(0.34, _agarreP.con(mD: -10, rD: -20, mT: 8, rT: -10).en(-0.04), _agarreP.con(mD: 44, rD: 10).en(0.20, -1));
        // La planta del pie por detrás del tobillo, justo cuando apoya.
        k(0.46, _agarreP.con(tronco: -6, mD: 46, rD: 56, mT: -8, rT: -6).en(-0.05),
            _agarreP.con(tronco: -8, mD: 70, rD: 74).en(0.22, -1), curva: Curves.easeIn);
        pega(0.46, _Parte.pieD, 0.45);
        k(0.60, _agarreP.con(tronco: 30).en(-0.04), _sentadoP.con(tronco: -30, mD: 110, rD: 90).en(0.32, -1), curva: Curves.easeIn);
        cae(0.60, 0.8);
        ruido(0.60, Sfx.crowd);
        encima(0.82, fuerza: 0.4);
      case Gesto.kouchi:
        coge(0.14, 0.52, const [_Agarre(_Parte.manoD, _Blanco.pecho), _Agarre(_Parte.manoT, _Blanco.brazoD)]);
        k(0.18, _agarreP.en(-0.06), _agarreP.en(0.20, -1), curva: Curves.easeIn);
        k(0.34, _agarreP.con(y: 0.43, mD: 30, rD: 0).en(0.00), _agarreP.en(0.21, -1));
        // Entra con la pierna por dentro, engancha y tira hacia él.
        k(0.46, _agarreP.con(tronco: 30, y: 0.44, mD: 66, rD: 30, mT: -30, rT: -30).en(0.00),
            _agarreP.con(tronco: -18, mD: 50, rD: 56).en(0.24, -1), curva: Curves.easeIn);
        pega(0.46, _Parte.pieD, 0.4);
        k(0.60, _agarreP.con(tronco: 46, y: 0.40).en(0.04), _cayendoP.con(y: 0.28, tronco: -40).en(0.32, -1), curva: Curves.easeIn);
        cae(0.60, 0.8);
        ruido(0.60, Sfx.crowd);
        encima(0.82, fuerza: 0.4);
      case Gesto.manoAlTapiz:
        coge(0.14, 0.60, const [_Agarre(_Parte.manoD, _Blanco.brazoD), _Agarre(_Parte.manoT, _Blanco.brazoD, encima: false)]);
        k(0.20, _agarreP.en(-0.08), _agarreP.en(0.22, -1), curva: Curves.easeIn);
        k(0.42, _agarreP.con(tronco: -10, mD: 46, rD: 0, mT: -30, rT: -40).en(-0.28), _agarreP.con(tronco: 56, mD: 50, rD: 0).en(0.10, -1));
        k(0.60, _agarreP.con(tronco: 26, y: 0.40).en(-0.28),
            _arrodilladoP.con(tronco: 84, cabeza: 10, hD: -6, cD: 4).en(0.08, -1), curva: Curves.easeIn);
        cae(0.60, 0.4);
        k(0.84, _agarreP.en(-0.28), _arrodilladoP.con(tronco: 70).en(0.10, -1));
      case Gesto.porElCinturon:
        coge(0.14, 0.64, const [_Agarre(_Parte.manoD, _Blanco.higado), _Agarre(_Parte.manoT, _Blanco.higado, encima: false)]);
        k(0.18, _clinchP.con(y: 0.38, tronco: 26).en(-0.04), _clinchP.en(0.16, -1), curva: Curves.easeIn);
        // Lo despega del suelo agarrado del cinturón y lo tumba de costado.
        k(0.40, _levantarP.con(y: 0.45, tronco: -16, hD: 70, cD: 130, hT: 66, cT: 120).en(0.00),
            _alzadoP.con(y: 0.66, tronco: -20, mD: 30, rD: -20, mT: 10, rT: -40).en(0.14, -1));
        k(0.54, _levantarP.con(y: 0.44, tronco: -10).en(0.00), _alzadoP.con(y: 0.72, tronco: -84, mD: 90, rD: 70).en(0.12, -1));
        k(0.70, _shootP.con(y: 0.28, tronco: 56, hD: 60, cD: 50).en(0.02), _lonaP.con(mD: 100, rD: 40).en(0.30, -1), curva: Curves.easeIn);
        cae(0.70, 1);
        ruido(0.70, Sfx.crowd, vibra: true);
        encima(0.86, fuerza: 0.3);
      case Gesto.giroDeChaqueta:
        coge(0.14, 0.60, const [_Agarre(_Parte.manoD, _Blanco.pecho), _Agarre(_Parte.manoT, _Blanco.brazoD)]);
        k(0.18, _agarreP.en(-0.06), _agarreP.en(0.20, -1), curva: Curves.easeIn);
        // Pivota y se lo lleva girando.
        k(0.36, _agarreP.con(y: 0.42, tronco: -8, mD: 40, rD: 0, mT: -36, rT: -20).en(-0.16), _agarreP.con(tronco: 36, mD: 46).en(0.04, -1));
        k(0.50, _agarreP.con(y: 0.38, tronco: 10).en(-0.04, -1),
            _cayendoP.con(y: 0.50, tronco: 50, mD: -30, rD: -50, mT: -60, rT: -80).en(-0.04, -1));
        k(0.66, _agarreP.con(tronco: 40, y: 0.36).en(0.04), _lonaP.con(mD: 90, rD: 50).en(0.32, -1), curva: Curves.easeIn);
        cae(0.66, 0.9);
        ruido(0.66, Sfx.crowd);
        encima(0.84, fuerza: 0.3);
      case Gesto.tironDeLaNuca:
        coge(0.14, 0.44, const [_Agarre(_Parte.manoD, _Blanco.nuca), _Agarre(_Parte.manoT, _Blanco.brazoD)]);
        k(0.16, _luchaP.en(-0.10), _luchaP.en(0.20, -1), curva: Curves.easeIn);
        // Le baja la cabeza de un tirón, se abre atrás...
        k(0.36, _luchaP.con(y: 0.36, tronco: 46, hD: 30, cD: 60, mT: -50, rT: -40).en(-0.22),
            _dobladoP.con(tronco: 90, cabeza: 34, y: 0.34).en(0.14, -1), curva: Curves.easeIn);
        k(0.52, _luchaP.con(y: 0.32, tronco: 56).en(-0.24), _tortugaP.en(0.08, -1), curva: Curves.easeIn);
        cae(0.54, 0.6);
        // ...y le da la vuelta hasta ponerse detrás.
        encimaDe(q);
        k(0.70, _porEncimaP.con(tronco: 60).en(-0.02), _tortugaP.en(0.08, -1));
        k(0.84, _porLaEspaldaP.con(y: 0.36, tronco: 40).en(-0.06), _tortugaP.con(y: 0.22).en(0.06));
        ruido(0.34, Sfx.whoosh);
        ruido(0.84, Sfx.crowd);
      case Gesto.arrastreDeBrazo:
        coge(0.14, 0.50, const [_Agarre(_Parte.manoD, _Blanco.brazoD), _Agarre(_Parte.manoT, _Blanco.brazoD, encima: false)]);
        k(0.18, _luchaP.en(-0.10), _luchaP.en(0.20, -1), curva: Curves.easeIn);
        // Le arrastra del brazo hacia un lado y el otro pasa de largo.
        k(0.36, _luchaP.con(tronco: 10, hD: 20, cD: 70, hT: 10, cT: 90).en(-0.16), _luchaP.con(tronco: 56, mD: 62).en(0.02, -1),
            curva: Curves.easeIn);
        k(0.50, _clinchP.con(tronco: 26).en(0.10), _clinchP.con(tronco: 30).en(-0.10, -1));
        k(0.66, _clinchP.con(y: 0.44, tronco: 34, hD: 80, cD: 90, hT: 70, cT: 100).en(0.02, -1),
            _clinchP.con(tronco: 30).en(-0.20, -1));
        encimaDe(q);
        k(0.82, _porLaEspaldaP.con(y: 0.36, tronco: 44).en(-0.06), _tortugaP.con(y: 0.22).en(0.06), curva: Curves.easeIn);
        cae(0.82, 0.6);
        ruido(0.3, Sfx.whoosh);
        ruido(0.82, Sfx.crowd);
      case Gesto.alTobillo:
        k(0.22, _luchaP.con(y: 0.36, tronco: 54).en(-0.36), _luchaP.en(0.30, -1));
        // Se tira lejos, a ras de tapiz, y le coge el tobillo.
        k(0.40, _shootP.con(y: 0.16, tronco: 86, cabeza: -30, hD: 96, cD: 92, hT: 88, cT: 84, mD: 60, rD: -60, mT: -70, rT: -86).en(-0.14),
            _luchaP.con(mD: 40).en(0.28, -1), curva: Curves.easeIn);
        coge(0.40, 0.78, const [_Agarre(_Parte.manoD, _Blanco.muslo), _Agarre(_Parte.manoT, _Blanco.muslo, encima: false)]);
        k(0.54, _shootP.con(y: 0.20, tronco: 66).en(-0.08), _atrasP.con(tronco: -26, mD: 92, rD: 60).en(0.30, -1));
        k(0.68, _shootP.con(y: 0.24, tronco: 56).en(0.02), _cayendoP.con(y: 0.22, tronco: -74, mD: 100).en(0.34, -1), curva: Curves.easeIn);
        cae(0.66, 0.7);
        ruido(0.36, Sfx.whoosh);
        ruido(0.68, Sfx.crowd);
        encima(0.86, fuerza: 0.3);
      case Gesto.piernaYDetras:
        k(0.12, _luchaP.con(y: 0.36, tronco: 50).en(-0.22), _luchaP.en(0.28, -1));
        k(0.24, _shootP.con(y: 0.32, tronco: 46, hD: 100, cD: 90, hT: 84, cT: 70).en(-0.02), _guardia(0.26, -1).con(tronco: 20),
            curva: Curves.easeIn);
        coge(0.24, 0.52, const [_Agarre(_Parte.manoD, _Blanco.muslo), _Agarre(_Parte.manoT, _Blanco.muslo, encima: false)]);
        k(0.40, _clinchP.con(y: 0.40, tronco: 24, hD: 72, cD: 84, hT: 62, cT: 74).en(-0.02), _guardia(0.28, -1).con(mD: 80, rD: 44, tronco: -10));
        // Suelta la pierna, cambia de lado y aparece por detrás.
        k(0.54, _clinchP.con(tronco: 30).en(0.12), _dobladoP.con(tronco: 56).en(-0.06, -1));
        k(0.66, _clinchP.con(tronco: 34, hD: 82, cD: 86, hT: 74, cT: 96).en(0.04, -1), _dobladoP.con(tronco: 66).en(-0.18, -1));
        encimaDe(q);
        k(0.80, _porLaEspaldaP.con(y: 0.36, tronco: 44).en(-0.06), _tortugaP.con(y: 0.22).en(0.06), curva: Curves.easeIn);
        cae(0.80, 0.8);
        ruido(0.24, Sfx.whoosh);
        ruido(0.80, Sfx.crowd);
      case Gesto.amagoArribaYAbajo:
        // Enseña las manos arriba, el otro se estira, y ataca las piernas.
        k(0.14, _luchaP.con(y: 0.46, tronco: 10, hD: 130, cD: 150, hT: 120, cT: 140).en(-0.18),
            _luchaP.con(y: 0.47, tronco: 6, hD: 130, cD: 160, hT: 120, cT: 150).en(0.26, -1));
        k(0.28, _agacheP.con(y: 0.34, tronco: 36).en(-0.16), _guardia(0.28, -1).con(hD: 110, cD: 140), curva: Curves.easeIn);
        k(0.42, _shootP.con(y: 0.30, tronco: 58, cabeza: 30).en(0.00), _guardia(0.27, -1).con(tronco: 20), curva: Curves.easeIn);
        coge(0.42, 0.70, const [_Agarre(_Parte.manoD, _Blanco.muslo), _Agarre(_Parte.manoT, _Blanco.muslo, encima: false)]);
        k(0.58, _shootP.con(y: 0.30, tronco: 62, mD: 54, rD: -30).en(0.10), _atrasP.con(y: 0.40, tronco: -36, mD: 80, rD: 40).en(0.34, -1));
        k(0.72, _shootP.con(y: 0.26, tronco: 70).en(0.14), _cayendoP.con(y: 0.22, tronco: -76).en(0.40, -1), curva: Curves.easeIn);
        cae(0.72, 0.8);
        ruido(0.28, Sfx.whoosh);
        ruido(0.74, Sfx.crowd);
        encima(0.86, fuerza: 0.3);
      case Gesto.sacoAlHombro:
        k(0.14, _agacheP.con(y: 0.36, tronco: 30).en(-0.14), _luchaP.en(0.24, -1));
        // Se mete debajo, se lo cruza en los hombros y se levanta con él.
        k(0.28, _rodillaP.con(tronco: 36, hD: 120, cD: 130, hT: 60, cT: 80).en(0.00), _dobladoP.con(tronco: 74).en(0.14, -1),
            curva: Curves.easeIn);
        coge(0.28, 0.66, const [_Agarre(_Parte.manoD, _Blanco.brazoD), _Agarre(_Parte.manoT, _Blanco.muslo, encima: false)]);
        k(0.42, _agacheP.con(y: 0.34, tronco: 26, hD: 130, cD: 150).en(0.00),
            _bocaAbajoP.con(y: 0.62, tronco: 92, mD: -96, rD: -60, mT: -86, rT: -50).en(0.00, -1));
        k(0.56, _levantarP.con(y: 0.47, tronco: 4, hD: 140, cD: 160, hT: 110, cT: 140).en(0.00),
            _bocaAbajoP.con(y: 0.86, tronco: 92, mD: -96, rD: -60, mT: -86, rT: -50).en(0.00, -1));
        k(0.72, _rodillaP.con(tronco: 40, hD: 80, cD: 70).en(0.02), _lonaP.con(mD: 150, rD: 100).en(0.32, -1), curva: Curves.easeIn);
        cae(0.72, 1);
        ruido(0.72, Sfx.crowd, vibra: true);
        encima(0.88, fuerza: 0.3);
      case Gesto.cinturaQueDobla:
        coge(0.14, 0.62, const [_Agarre(_Parte.manoD, _Blanco.higado), _Agarre(_Parte.manoT, _Blanco.higado, encima: false)]);
        k(0.18, _clinchP.con(y: 0.40, tronco: 22).en(-0.04), _clinchP.en(0.14, -1), curva: Curves.easeIn);
        // Aprieta la cintura y lo parte hacia atrás.
        k(0.38, _clinchP.con(y: 0.40, tronco: 38, hD: 90, cD: 60).en(0.02), _clinchP.con(tronco: -30, cabeza: -30, mD: 30, rD: 10).en(0.16, -1));
        k(0.52, _clinchP.con(y: 0.34, tronco: 52).en(0.08), _atrasP.con(y: 0.34, tronco: -62, cabeza: -30, mD: 70, rD: -20).en(0.22, -1));
        k(0.66, _caeEncimaP.en(0.12), _cayendoP.con(y: 0.14, tronco: -86).en(0.32, -1), curva: Curves.easeIn);
        cae(0.66, 0.9);
        ruido(0.66, Sfx.crowd);
        encima(0.84, fuerza: 0.2);
      case Gesto.seCuelaBajoLaDerecha:
        k(0.12, guardia(-0.30), rival(0.28));
        // El otro suelta la derecha y él pasa por debajo.
        k(0.28, _agacheP.con(y: 0.32, tronco: 50, cabeza: 30).en(-0.20), _directoP.en(0.14, -1), curva: Curves.easeIn);
        k(0.44, _shootP.con(y: 0.32, tronco: 56).en(0.00), _directoP.con(tronco: 12).en(0.22, -1), curva: Curves.easeIn);
        coge(0.44, 0.68, const [_Agarre(_Parte.manoD, _Blanco.muslo), _Agarre(_Parte.manoT, _Blanco.higado, encima: false)]);
        k(0.66, _shootP.con(y: 0.28, tronco: 66).en(0.14), _cayendoP.con(y: 0.22, tronco: -76).en(0.38, -1), curva: Curves.easeIn);
        cae(0.66, 0.8);
        ruido(0.26, Sfx.whoosh);
        ruido(0.66, Sfx.crowd);
        encima(0.84, fuerza: 0.3);
      case Gesto.barreMientrasPega:
        k(0.20, guardia(-0.16), rival(0.26));
        // La mano y la pierna a la vez.
        k(0.42, _jabP.con(mT: 36, rT: 44, mD: 10, rD: -6).en(-0.10), _tocado(0.30, -1, 0.7), curva: Curves.easeIn);
        pega(0.42, _Parte.manoD, 0.6);
        k(0.54, _jabP.con(mT: 62, rT: 66, mD: 10, rD: -6, tronco: 26).en(-0.06), _cojeaP.con(tronco: -20, mD: 76, rD: 60).en(0.30, -1));
        k(0.64, _agacheP.en(-0.04), _cayendoP.con(y: 0.22, tronco: -72).en(0.36, -1), curva: Curves.easeIn);
        cae(0.64, 0.8);
        ruido(0.64, Sfx.crowd);
        encima(0.84, fuerza: 0.3);
      case Gesto.saltandoHastaSacarlo:
        k(0.14, _shootP.con(y: 0.34, tronco: 44, hD: 100, cD: 90).en(-0.06), _guardia(0.24, -1), curva: Curves.easeIn, delante: true);
        coge(0.14, 0.78, const [_Agarre(_Parte.manoD, _Blanco.muslo), _Agarre(_Parte.manoT, _Blanco.muslo, encima: false)]);
        final _Postura coge0 = _clinchP.con(y: 0.42, tronco: 20, hD: 72, cD: 84, hT: 62, cT: 74);
        final _Postura cojo = _guardia(0, -1).con(mD: 84, rD: 46, tronco: -12, hD: 100, cD: 130);
        k(0.30, coge0.en(-0.02), cojo.en(0.30, -1), delante: true);
        k(0.44, coge0.con(mD: 40, rD: 0, mT: -30, rT: -30).en(0.16), cojo.con(y: 0.54).en(0.48, -1), delante: true);
        k(0.58, coge0.en(0.34), cojo.con(y: 0.47).en(0.66, -1), delante: true);
        k(0.70, coge0.con(mD: 40, rD: 0, mT: -30, rT: -30).en(0.50), cojo.con(y: 0.54).en(0.82, -1), delante: true);
        k(0.84, _empujaP.en(0.58), _cayendoP.en(1.00, -1), curva: Curves.easeIn);
        k(0.94, _perfilP.en(0.50), _sentadoP.en(1.06, -1));
        cae(0.92, 0.5);
        ruido(0.86, Sfx.crowd);
      case Gesto.pechoQueEmpuja:
        coge(0.14, 0.76, const [_Agarre(_Parte.manoD, _Blanco.higado), _Agarre(_Parte.manoT, _Blanco.higado, encima: false)]);
        final _Postura empuja = _clinchP.con(y: 0.43, tronco: 30, cabeza: 6, hD: 64, cD: 100, hT: 56, cT: 108);
        k(0.18, empuja.en(-0.12), _clinchP.en(0.16, -1), curva: Curves.easeIn);
        k(0.36, empuja.con(mD: 46, rD: -6, mT: -34, rT: -30).en(0.10), _clinchP.con(tronco: 4).en(0.36, -1));
        k(0.52, empuja.con(mD: -8, rD: -24, mT: 36, rT: 6).en(0.30), _clinchP.con(tronco: -6).en(0.56, -1));
        k(0.68, empuja.con(mD: 46, rD: -6, mT: -34, rT: -30).en(0.50), _clinchP.con(tronco: -14).en(0.76, -1));
        k(0.80, _empujaP.en(0.56), _atrasP.con(tronco: -30).en(0.98, -1), curva: Curves.easeOut);
        k(0.93, _perfilP.en(0.44), _atrasP.en(1.02, -1));
        ruido(0.78, Sfx.crowd);

      // ── Sumisiones ──
      case Gesto.arcoYFlecha:
        sitio = _Sitio.suelo;
        posSuelo = FightState.groundBack;
        arriba = q;
        llave(_llaveArco);
        abrazando = false;
        return;
      case Gesto.porLaNuca || Gesto.cerrarPorLaEspalda || Gesto.mataleonConSolapa || Gesto.brazoYCabeza || Gesto.kimura:
        sitio = _Sitio.suelo;
        posSuelo = g.en!;
        arriba = q;
        llave(switch (g) {
          Gesto.porLaNuca => _llaveNuca,
          Gesto.brazoYCabeza => _llaveBrazoYCabeza,
          Gesto.kimura => _llaveDe(ArmaDeFinal.kimura),
          Gesto.mataleonConSolapa => _llaveNuca,
          _ => _llaveDe(ArmaDeFinal.mataleon),
        });
        abrazando = false;
        return;
      case Gesto.trianguloDesdeAbajo:
        sitio = _Sitio.suelo;
        posSuelo = FightState.groundGuard;
        arriba = o;
        llave(_llaveDe(ArmaDeFinal.triangulo));
        abrazando = false;
        return;
      case Gesto.llaveDeRodilla:
        sitio = _Sitio.suelo;
        posSuelo = FightState.groundGuard;
        arriba = q;
        llave(_llaveRodilla);
        abrazando = false;
        return;
      case Gesto.talonAlQueSeLevanta:
        // El de arriba se levanta a pegar y deja el talón.
        k(0.14, _guardiaAbajoP.en(-0.10), _agacheP.con(tronco: 30, hD: 90, cD: 60).en(0.28, -1));
        pega(0.18, _Parte.manoD, 0.4, o);
        coge(0.20, 0.98, const [_Agarre(_Parte.manoD, _Blanco.muslo), _Agarre(_Parte.manoT, _Blanco.muslo, encima: false)]);
        k(0.34, _sentadoP.con(tronco: -30, hD: 70, cD: 110, mD: 110, rD: 40).en(-0.08), _atrasP.con(mD: 66, rD: 40).en(0.30, -1),
            curva: Curves.easeIn);
        k(0.50, _llaveTalon.agarrado.$1, _cayendoP.con(y: 0.20, tronco: -66).en(0.36, -1), curva: Curves.easeIn);
        cae(0.50, 0.7);
        k(0.64, _llaveTalon.agarrado.$1, _llaveTalon.agarrado.$2);
        k(0.78, _llaveTalon.apretando.$1, _llaveTalon.apretando.$2);
        k(0.88, _llaveTalon.agarrado.$1, _llaveTalon.agarrado.$2);
        k(0.98, _llaveTalon.apretando.$1, _llaveTalon.apretando.$2);
        apuro.addAll([(_t(ini + d * 0.6), 0), (_t(ini + d * 0.78), 0.7), (_t(ini + d * 0.98), 0.9)]);
        apretones.add((desde: _t(ini + d * 0.6), hasta: _t(ini + d), junta: _Junta.codo, quien: q));
        sitio = _Sitio.suelo;
        posSuelo = FightState.groundGuard;
        arriba = o;
        plano(ini + d * 0.6, zoom: 1.3);
        abrazando = false;
        return;

      // ── A por las piernas, acabando debajo ──
      case Gesto.entradaALasPiernas:
        k(0.16, _agacheP.con(y: 0.34).en(-0.16), _luchaP.en(0.26, -1));
        // Se sienta entre sus piernas y se queda con una.
        k(0.34, _sentadoP.con(tronco: 6, hD: 80, cD: 90, mD: 100, rD: 70).en(-0.02), _guardia(0.24, -1), curva: Curves.easeIn);
        coge(0.34, 0.96, const [_Agarre(_Parte.manoD, _Blanco.muslo), _Agarre(_Parte.manoT, _Blanco.muslo, encima: false)]);
        k(0.52, _sentadoP.con(tronco: -46, hD: 70, cD: 120, mD: 124, rD: 60, mT: 100, rT: 40).en(0.02),
            _atrasP.con(mD: 84, rD: 50, tronco: -20).en(0.30, -1));
        encimaDe(o);
        k(0.68, _llaveDePierna.agarrado.$1, _cayendoP.con(y: 0.20, tronco: -70, mD: 80, rD: 60).en(0.36, -1), curva: Curves.easeIn);
        cae(0.68, 0.7);
        k(0.86, _llaveDePierna.apretando.$1, _llaveDePierna.apretando.$2);
        ruido(0.68, Sfx.crowd);
      case Gesto.rodandoALasPiernas:
        k(0.14, _agacheP.con(y: 0.32, tronco: 50).en(-0.34), _luchaP.en(0.28, -1));
        // Rueda por el suelo y aparece enganchado a la pierna.
        k(0.26, _tortugaP.con(y: 0.22, tronco: 110, cabeza: 50).en(-0.22), _luchaP.en(0.28, -1), curva: Curves.easeIn);
        k(0.38, _lonaP.con(tronco: -150, mD: 160, rD: 100, mT: 130, rT: 70, y: 0.20).en(-0.10), _luchaP.en(0.28, -1), curva: Curves.linear);
        k(0.52, _sentadoP.con(tronco: -40, hD: 80, cD: 100, mD: 130, rD: 100, mT: 96, rT: 50).en(0.00), _guardia(0.28, -1),
            curva: Curves.easeOut);
        coge(0.52, 0.96, const [_Agarre(_Parte.manoD, _Blanco.muslo), _Agarre(_Parte.manoT, _Blanco.muslo, encima: false)]);
        encimaDe(o);
        k(0.70, _llaveDePierna.agarrado.$1.con(mD: 116, rD: 96), _cayendoP.con(y: 0.20, tronco: -70).en(0.36, -1), curva: Curves.easeIn);
        cae(0.70, 0.7);
        k(0.86, _llaveDePierna.apretando.$1.con(mD: 116, rD: 96), _llaveDePierna.apretando.$2);
        ruido(0.26, Sfx.whoosh);
        ruido(0.70, Sfx.crowd);

      // ── Desde abajo ──
      case Gesto.tijera:
        final (_Postura abajo, _Postura sobre) = _abajoYEncima();
        k(0.14, abajo, sobre);
        coge(0.14, 0.60, const [_Agarre(_Parte.manoD, _Blanco.pecho), _Agarre(_Parte.manoT, _Blanco.brazoD)]);
        // Una espinilla cruzada en la barriga y la otra pierna pegada al suelo.
        k(0.34, abajo.con(mD: 106, rD: 6, mT: 70, rT: 92, hD: 110, cD: 120), sobre.con(tronco: 30), curva: Curves.easeIn);
        k(0.50, abajo.con(mD: 130, rD: 40, mT: 40, rT: 96), _alzadoP.con(y: 0.42, tronco: 40, mD: 40, rD: -40).en(0.20, -1),
            curva: Curves.easeIn);
        // Cierra las tijeras: se va de lado y él se sube encima.
        encimaDe(q);
        k(0.66, _rodillaP.con(tronco: 20, hD: 80, cD: 70).en(0.00), _cayendoP.con(y: 0.18, tronco: -90).en(0.34, -1), curva: Curves.easeIn);
        cae(0.66, 0.8);
        k(0.84, _montadoP.en(0.34), _abajoP.en(0.30, -1));
        ruido(0.5, Sfx.whoosh);
        ruido(0.66, Sfx.crowd);
      case Gesto.deLaRiva:
        // El de arriba está de pie; él, sentado, enganchado a su pierna.
        k(0.18, _sentadoP.con(tronco: -20, hD: 90, cD: 90, mD: 110, rD: 30, mT: 90, rT: 80).en(-0.14), _agacheP.con(y: 0.44, tronco: 24).en(0.22, -1));
        coge(0.20, 0.58, const [_Agarre(_Parte.manoD, _Blanco.muslo), _Agarre(_Parte.manoT, _Blanco.brazoD)]);
        k(0.38, _sentadoP.con(tronco: -54, hD: 100, cD: 100, mD: 126, rD: 50, mT: 118, rT: 90).en(-0.08),
            _guardia(0.22, -1).con(tronco: -16, mD: 80, rD: 60), curva: Curves.easeIn);
        k(0.54, _sentadoP.con(tronco: 0, hD: 80, cD: 90, mD: 96, rD: 40).en(-0.04), _cayendoP.con(y: 0.34, tronco: -56, mD: 90, rD: 50).en(0.32, -1),
            curva: Curves.easeIn);
        k(0.64, _rodillaP.con(tronco: 30).en(0.00), _lonaP.con(mD: 100, rD: 40).en(0.34, -1), curva: Curves.easeIn);
        cae(0.64, 0.8);
        encimaDe(q);
        k(0.84, _caeEncimaP.en(0.10), _lonaP.con(mD: 140, rD: 60, mT: 124, rT: 50).en(0.32, -1));
        ruido(0.64, Sfx.crowd);
      case Gesto.mariposa:
        coge(0.14, 0.58, const [_Agarre(_Parte.manoD, _Blanco.higado), _Agarre(_Parte.manoT, _Blanco.brazoD)]);
        // Sentado, pecho con pecho, los pies de gancho por dentro.
        k(0.18, _mariposaP.con(tronco: 30, hD: 80, cD: 80).en(-0.06), _rodillaP.con(tronco: 40, hD: 80, cD: 70).en(0.18, -1));
        k(0.36, _lonaP.con(tronco: -70, mD: 110, rD: 20, mT: 90, rT: 60, hD: 80, cD: 100).en(-0.04),
            _rodillaP.con(tronco: 64).en(0.10, -1), curva: Curves.easeIn);
        // Levanta con un gancho y lo vuelca por encima.
        k(0.52, _lonaP.con(tronco: -80, mD: 160, rD: 150, mT: 90, rT: 60, hD: 90, cD: 90).en(0.00),
            _alzadoP.con(y: 0.50, tronco: 70, mD: -20, rD: -60, mT: -50, rT: -80).en(0.14, -1));
        encimaDe(q);
        k(0.64, _cayendoP.con(y: 0.20, tronco: -30).en(0.02), _lonaP.con(mD: 90, rD: 30).en(0.34, -1), curva: Curves.easeIn);
        cae(0.64, 0.8);
        k(0.84, _lateralP.en(0.16), _lateralAbajoP.en(0.28, -1));
        ruido(0.52, Sfx.whoosh);
        ruido(0.64, Sfx.crowd);
      case Gesto.levantarseConElPie:
        final (_Postura abajo, _Postura sobre) = _abajoYEncima();
        k(0.14, abajo, sobre);
        k(0.30, _sentadoP.con(tronco: 30, hD: 80, cD: 80).en(-0.08), _agacheP.con(y: 0.40).en(0.24, -1));
        coge(0.30, 0.76, const [_Agarre(_Parte.manoD, _Blanco.muslo), _Agarre(_Parte.manoT, _Blanco.muslo, encima: false)]);
        // Se pone de pie con la pierna del otro bajo el brazo.
        k(0.46, _rodillaP.con(tronco: 26, hD: 60, cD: 110, hT: 50, cT: 120).en(-0.06), _guardia(0.26, -1).con(mD: 70, rD: 30));
        k(0.60, _clinchP.con(y: 0.44, tronco: 4, hD: 60, cD: 110, hT: 50, cT: 120).en(-0.06), _guardia(0.28, -1).con(mD: 92, rD: 60, tronco: -14));
        k(0.74, _shootP.con(y: 0.30, tronco: 50).en(0.08), _cayendoP.con(y: 0.22, tronco: -76, mD: 90, rD: 50).en(0.38, -1), curva: Curves.easeIn);
        cae(0.74, 0.8);
        encimaDe(q);
        k(0.88, _caeEncimaP.en(0.10), _lonaP.con(mD: 140, rD: 60, mT: 124, rT: 50).en(0.32, -1));
        ruido(0.60, Sfx.whoosh);
        ruido(0.74, Sfx.crowd);
      case Gesto.rodarPorDebajo:
        final (_Postura abajo, _Postura sobre) = _abajoYEncima();
        k(0.14, abajo, sobre);
        coge(0.16, 0.60, const [_Agarre(_Parte.manoD, _Blanco.muslo), _Agarre(_Parte.manoT, _Blanco.higado)]);
        // Se mete por debajo, rueda y sale por el otro lado.
        k(0.32, _bocaAbajoP.con(y: 0.12, tronco: 110).en(0.10), _porEncimaP.con(tronco: 40).en(0.20, -1), curva: Curves.easeIn);
        k(0.48, _lonaP.con(tronco: -140, mD: 170, rD: 130, y: 0.18).en(0.24), _alzadoP.con(y: 0.46, tronco: 40, mD: 30, rD: -60).en(0.08, -1),
            curva: Curves.linear);
        encimaDe(q);
        k(0.66, _tortugaP.con(y: 0.26).en(0.14, -1), _cayendoP.con(y: 0.16, tronco: -86).en(0.06, -1), curva: Curves.easeOut);
        cae(0.66, 0.7);
        k(0.84, _lateralP.en(0.16), _lateralAbajoP.en(0.28, -1));
        ruido(0.32, Sfx.whoosh);
        ruido(0.66, Sfx.crowd);
      case Gesto.cambiaLaCadera:
        k(0.18, _tortugaP.con(y: 0.28).en(0.02), _porLaEspaldaP.con(y: 0.40).en(-0.04));
        // Saca la cadera de lado, se sienta y pivota hasta quedar detrás.
        k(0.38, _sentadoP.con(tronco: 36, hD: 40, cD: 60, mD: 108, rD: 60).en(0.14), _porLaEspaldaP.con(y: 0.34, tronco: 60).en(-0.04),
            curva: Curves.easeIn);
        k(0.54, _sentadoP.con(tronco: -16, hD: 120, cD: 130, mD: 70, rD: 90).en(0.10), _tortugaP.con(y: 0.26, tronco: 90).en(-0.04));
        encimaDe(q);
        k(0.70, _rodillaP.con(tronco: 46, hD: 80, cD: 80).en(-0.14), _tortugaP.con(y: 0.24).en(0.06), curva: Curves.easeIn);
        cae(0.70, 0.5);
        k(0.86, _porLaEspaldaP.con(y: 0.36, tronco: 40).en(-0.06), _tortugaP.con(y: 0.22).en(0.06));
        ruido(0.38, Sfx.whoosh);
        ruido(0.70, Sfx.crowd);
      case Gesto.saleBajoElBrazo:
        k(0.16, _tortugaP.con(y: 0.30).en(0.02), _porLaEspaldaP.con(y: 0.40).en(-0.04));
        // Levanta el codo del otro, pasa la cabeza por debajo y se suelta.
        k(0.36, _rodillaP.con(tronco: 56, cabeza: 34, hD: 130, cD: 160).en(0.04), _porLaEspaldaP.con(y: 0.40, hT: 130, cT: 150).en(-0.06),
            curva: Curves.easeIn);
        k(0.52, _rodillaP.con(tronco: 30, hD: 90, cD: 120).en(-0.16), _tortugaP.con(y: 0.30, tronco: 70).en(0.10, -1));
        sitio = _Sitio.pie;
        k(0.72, _agacheP.en(-0.36), _rodillaP.con(tronco: 26).en(0.26, -1));
        k(0.90, _luchaP.en(-0.34), _luchaP.en(0.32, -1));
        ruido(0.36, Sfx.whoosh);
        ruido(0.60, Sfx.crowd);

      // ── Pases ──
      case Gesto.toreo:
        // De pie, le coge los pantalones, le tira las piernas a un lado y rodea.
        final _Postura tumbado0 = _lonaP.con(mD: 130, rD: 60, mT: 116, rT: 50, hD: 110, cD: 90, hT: 100, cT: 90);
        k(0.18, _agacheP.con(y: 0.38, tronco: 46, hD: 64, cD: 40, hT: 56, cT: 36).en(-0.02), tumbado0.en(0.34, -1), delante: true);
        coge(0.20, 0.56, const [_Agarre(_Parte.manoD, _Blanco.muslo), _Agarre(_Parte.manoT, _Blanco.muslo, encima: false)]);
        k(0.36, _agacheP.con(y: 0.40, tronco: 30, hD: 100, cD: 90, hT: 90, cT: 90).en(-0.10), tumbado0.con(mD: 170, rD: 120, mT: 156, rT: 110).en(0.34, -1),
            curva: Curves.easeIn, delante: true);
        k(0.52, _agacheP.con(y: 0.38, tronco: 40, hD: 20, cD: 30, hT: 10, cT: 20).en(0.04), tumbado0.con(mD: 70, rD: 20, mT: 56, rT: 10).en(0.34, -1),
            curva: Curves.easeIn, delante: true);
        ruido(0.44, Sfx.whoosh);
        k(0.66, _caeEncimaP.en(0.28), _lateralAbajoP.en(0.28, -1), curva: Curves.easeIn);
        cae(0.66, 0.5);
        k(0.86, _lateralP.en(0.16), _lateralAbajoP.en(0.28, -1));
        ruido(0.66, Sfx.crowd);
      case Gesto.apilar:
        final _Postura tumbado1 = _lonaP.con(mD: 130, rD: 60, mT: 116, rT: 50, hD: 110, cD: 90);
        k(0.16, _shootP.con(y: 0.30, tronco: 50, hD: 90, cD: 60).en(-0.04), tumbado1.en(0.34, -1));
        coge(0.18, 0.62, const [_Agarre(_Parte.manoD, _Blanco.muslo), _Agarre(_Parte.manoT, _Blanco.higado, encima: false)]);
        // Se echa adelante y le dobla las piernas por encima de la cabeza.
        k(0.36, _shootP.con(y: 0.36, tronco: 64, hD: 80, cD: 80).en(0.04), tumbado1.con(y: 0.24, tronco: -96, mD: 190, rD: 230, mT: 176, rT: 214).en(0.30, -1),
            curva: Curves.easeIn);
        k(0.52, _shootP.con(y: 0.38, tronco: 72, mD: 20, rD: -20, mT: -60, rT: -40).en(0.10),
            tumbado1.con(y: 0.30, tronco: -104, cabeza: 40, mD: 206, rD: 250, mT: 190, rT: 232).en(0.28, -1));
        k(0.68, _caeEncimaP.en(0.24), _lateralAbajoP.con(mD: 90, rD: 40).en(0.28, -1), curva: Curves.easeIn);
        cae(0.68, 0.6);
        k(0.86, _lateralP.en(0.16), _lateralAbajoP.en(0.28, -1));
        ruido(0.68, Sfx.crowd);
      case Gesto.aplastaYPasa:
        coge(0.16, 0.76, const [_Agarre(_Parte.manoD, _Blanco.nuca), _Agarre(_Parte.manoT, _Blanco.muslo, encima: false)]);
        final _Postura debajo = _lonaP.con(mD: 112, rD: 30, mT: 90, rT: 20, hD: 100, cD: 130);
        k(0.18, _porEncimaP.con(tronco: 54).en(0.02), debajo.en(0.32, -1));
        // El hombro en la cara y arrastra las caderas hasta pasar.
        k(0.38, _shootP.con(y: 0.19, tronco: 80, cabeza: 30, mD: 20, rD: -80, mT: -66, rT: -84).en(0.16), debajo.con(cabeza: -34).en(0.32, -1),
            curva: Curves.easeIn);
        k(0.54, _shootP.con(y: 0.16, tronco: 84, cabeza: 30, mD: -10, rD: -86, mT: -80, rT: -86).en(0.20), debajo.con(mD: 70, rD: 10, cabeza: -34).en(0.32, -1));
        k(0.68, _pechoAPechoP.en(0.26), _lateralAbajoP.en(0.28, -1), curva: Curves.easeIn);
        cae(0.68, 0.35);
        k(0.86, _lateralP.en(0.16), _lateralAbajoP.en(0.28, -1));
        ruido(0.68, Sfx.crowd);
      case Gesto.saleDelNudo:
        final _Postura enredado = _lonaP.con(mD: 96, rD: 20, mT: 70, rT: 0, hD: 100, cD: 100);
        k(0.16, _rodillaP.con(tronco: 40, hD: 50, cD: 30, mD: 70, rD: 30, mT: -20, rT: -80).en(0.06), enredado.en(0.32, -1));
        coge(0.16, 0.60, const [_Agarre(_Parte.manoD, _Blanco.muslo), _Agarre(_Parte.manoT, _Blanco.muslo, encima: false)]);
        // Saca un pie, luego el otro, y cae al costado bueno.
        k(0.34, _agacheP.con(y: 0.40, tronco: 40, mD: 64, rD: -10, mT: -20, rT: -70).en(0.00), enredado.con(mD: 130, rD: 50).en(0.32, -1));
        k(0.50, _agacheP.con(y: 0.44, tronco: 36, mD: -30, rD: -50, mT: -50, rT: -60).en(-0.02), enredado.con(mD: 140, rD: 80, mT: 110, rT: 40).en(0.32, -1));
        k(0.66, _caeEncimaP.en(0.26), _lateralAbajoP.en(0.28, -1), curva: Curves.easeIn);
        cae(0.66, 0.4);
        k(0.86, _lateralP.en(0.16), _lateralAbajoP.en(0.28, -1));
        ruido(0.66, Sfx.crowd);

      // ── Aguantar en el tapiz ──
      case Gesto.montaDeslizando:
        k(0.12, _lateralP.en(0.16), _lateralAbajoP.en(0.28, -1));
        // La rodilla resbala por la barriga y monta.
        k(0.26, _rodillaPechoP.en(0.20), _lateralAbajoP.con(hD: 40, cD: 120).en(0.28, -1));
        k(0.36, _montadoP.con(y: 0.30, tronco: 30, mT: 50, rT: -60).en(0.30), _abajoP.en(0.30, -1), curva: Curves.easeIn);
        cae(0.36, 0.45);
        k(0.52, _montadoP.en(0.34), _abajoP.con(mD: 160, rD: 90).en(0.30, -1));
        k(0.66, _montadoP.con(tronco: 36).en(0.34), _abajoP.en(0.30, -1));
        k(0.80, _montadoP.con(tronco: 14).en(0.34), _abajoP.con(mD: 160, rD: 100).en(0.30, -1));
        k(0.94, _montadoP.en(0.34), _abajoP.en(0.30, -1));
      case Gesto.saltaLaValla:
        k(0.12, _lateralP.en(0.16), _lateralAbajoP.en(0.28, -1));
        // Se incorpora, pasa la pierna por arriba de golpe y se sienta encima.
        k(0.28, _rodillaP.con(tronco: 36, hD: 30, cD: 20).en(0.18), _lateralAbajoP.en(0.28, -1));
        k(0.40, _montadoP.con(y: 0.42, tronco: 14, mT: 110, rT: 70, hD: 90, cD: 100).en(0.28), _lateralAbajoP.con(hD: 100, cD: 130).en(0.28, -1),
            curva: Curves.easeOut);
        k(0.52, _montadoP.en(0.34), _abajoP.en(0.30, -1), curva: Curves.easeIn);
        cae(0.52, 0.6);
        ruido(0.40, Sfx.whoosh);
        k(0.68, _montadoP.con(tronco: 38).en(0.34), _abajoP.con(mD: 160, rD: 90).en(0.30, -1));
        k(0.82, _montadoP.con(tronco: 16).en(0.34), _abajoP.en(0.30, -1));
        k(0.95, _montadoP.en(0.34), _abajoP.en(0.30, -1));
      case Gesto.montadaAlta:
        k(0.16, _montadoP.en(0.34), _abajoP.en(0.30, -1));
        // Sube las rodillas hasta las axilas: ya no hay manera de tirarlo.
        k(0.32, _montadoP.con(y: 0.24, tronco: 46, mD: 52, rD: -80).en(0.28), _abajoP.en(0.30, -1));
        k(0.44, _montadoP.con(y: 0.21, tronco: 14, mD: 96, rD: -88, mT: 70, rT: -86, hD: 80, cD: 120, hT: 70, cT: 130).en(0.20),
            _abajoP.con(hD: 176, cD: 150, hT: 166, cT: 140).en(0.30, -1), curva: Curves.easeIn);
        cae(0.44, 0.45);
        k(0.60, _montadoP.con(y: 0.21, tronco: -4, mD: 96, rD: -88, mT: 70, rT: -86, hD: 130, cD: 160).en(0.20),
            _abajoP.con(hD: 176, cD: 150, mD: 165, rD: 100).en(0.30, -1));
        k(0.76, _montadoP.con(y: 0.21, tronco: 30, mD: 96, rD: -88, mT: 70, rT: -86).en(0.20), _abajoP.con(hD: 150, cD: 120).en(0.30, -1));
        k(0.95, _montadoP.con(y: 0.21, tronco: 16, mD: 90, rD: -88, mT: 66, rT: -86).en(0.22), _abajoP.en(0.30, -1));
      case Gesto.puente:
        coge(0.10, 0.96, const [_Agarre(_Parte.manoD, _Blanco.nuca, encima: false), _Agarre(_Parte.manoT, _Blanco.higado)]);
        final _Postura aplasta = _pechoAPechoP.con(tronco: 84, y: 0.16, mD: -30, mT: -50).en(0.24);
        final _Postura pegado = _abajo2P.en(0.30, -1);
        // Arquea la espalda una y otra vez, y el de arriba cabalga sin despegarse.
        final _Postura arqueado = _abajoP.con(y: 0.26, tronco: -120, cabeza: 34, mD: 116, rD: 10, mT: 100, rT: 0).en(0.30, -1);
        k(0.12, aplasta, pegado);
        for (int i = 0; i < 3; i++) {
          final double f = 0.26 + 0.24 * i;
          k(f, aplasta.con(y: 0.33, tronco: 72, mD: -14, mT: -34), arqueado, curva: Curves.easeIn);
          ruido(f, Sfx.whoosh);
          k(f + 0.12, aplasta, pegado, curva: Curves.easeIn);
          cae(f + 0.12, 0.35);
        }
      case Gesto.atrapaLaPierna:
        coge(0.10, 0.96, const [_Agarre(_Parte.manoD, _Blanco.nuca, encima: false), _Agarre(_Parte.manoT, _Blanco.higado)]);
        final _Postura aguanta = _pechoAPechoP.con(tronco: 82, y: 0.17).en(0.24);
        k(0.14, aguanta, _abajo2P.en(0.30, -1));
        // Sus piernas buscan la del otro y la encierran.
        k(0.30, aguanta.con(mD: -20, rD: -84, mT: -40, rT: -86), _abajoP.con(mD: 60, rD: 10, mT: 40, rT: 20).en(0.30, -1), curva: Curves.easeIn);
        k(0.46, aguanta.con(y: 0.20, mD: 10, rD: -80, mT: -50), _abajoP.con(mD: 40, rD: -20, mT: 66, rT: 90).en(0.30, -1));
        k(0.62, aguanta.con(y: 0.24, mD: 30, rD: -60, mT: -60, tronco: 70), _abajoP.con(mD: 50, rD: -10, mT: 80, rT: 100).en(0.30, -1));
        k(0.80, aguanta.con(y: 0.20, mD: 20, rD: -60, mT: -60), _abajoP.con(mD: 44, rD: -16, mT: 74, rT: 96).en(0.30, -1));
        k(0.96, aguanta.con(mD: 14, rD: -70), _abajoP.con(mD: 40, rD: -20, mT: 70, rT: 90).en(0.30, -1));
      case Gesto.saleDeCabeza:
        coge(0.10, 0.60, const [_Agarre(_Parte.manoD, _Blanco.higado), _Agarre(_Parte.manoT, _Blanco.muslo, encima: false)]);
        final _Postura cuatro = _pechoAPechoP.con(tronco: 80, y: 0.18).en(0.24);
        k(0.14, cuatro, _abajo2P.en(0.30, -1));
        k(0.34, cuatro.con(y: 0.22), _abajoP.con(y: 0.14, tronco: -104, hD: 20, cD: 80).en(0.30, -1), curva: Curves.easeIn);
        // Empuja con los pies y va sacando la cabeza hasta escaparse.
        k(0.52, cuatro.con(y: 0.24), _abajoP.con(y: 0.12, mD: 150, rD: 30).en(0.46, -1));
        k(0.68, cuatro.con(y: 0.22).en(0.18), _abajoP.con(tronco: -76, hD: 40, cD: 100, mD: 140, rD: 40).en(0.60, -1));
        k(0.84, _rodillaP.con(tronco: 50).en(0.10), _sentadoP.con(tronco: 20).en(0.56, -1));
        k(0.96, _rodillaP.con(tronco: 30).en(0.02), _rodillaP.con(tronco: 30).en(0.48, -1));
        ruido(0.68, Sfx.crowd);
      case Gesto.medioNelson:
        coge(0.14, 0.96, const [
          _Agarre(_Parte.manoD, _Blanco.nuca, codo: _Blanco.pecho),
          _Agarre(_Parte.manoT, _Blanco.higado, encima: false),
        ]);
        k(0.14, _lateralP.en(0.16), _bocaAbajoP.en(0.28, -1));
        // El brazo bajo la axila, la mano a la nuca, y lo va volcando.
        final _Postura mete = _pechoAPechoP.con(tronco: 66, y: 0.19, hD: 50, cD: 140).en(0.14);
        k(0.32, mete, _bocaAbajoP.con(tronco: 84, y: 0.13, hD: 130, cD: 150, cabeza: 26).en(0.30, -1), curva: Curves.easeIn);
        k(0.50, mete.con(tronco: 76), _lonaP.con(tronco: -130, y: 0.17, cabeza: 30, hD: 150, cD: 170, mD: 40, rD: 10).en(0.32, -1));
        k(0.66, mete.con(tronco: 82), _lonaP.con(tronco: -124, y: 0.16, cabeza: 36, hD: 160, cD: 150, mD: 90, rD: 20).en(0.32, -1));
        k(0.80, mete.con(tronco: 78), _lonaP.con(tronco: -132, y: 0.18, cabeza: 30, hD: 140, cD: 170, mD: 40, rD: -10).en(0.32, -1));
        arbitroEn(_arrodilladoP.con(tronco: 70, hD: 100, cD: 70), 0.82);
        k(0.95, mete.con(tronco: 82), _lonaP.con(tronco: -122, y: 0.16, cabeza: 36, hD: 160, cD: 150, mD: 100, rD: 30).en(0.32, -1));
        cae(0.50, 0.4);
        ruido(0.50, Sfx.crowd);
      case Gesto.cuna:
        coge(0.20, 0.96, const [
          _Agarre(_Parte.manoD, _Blanco.nuca),
          _Agarre(_Parte.manoT, _Blanco.muslo, encima: false),
        ]);
        k(0.14, _lateralP.en(0.16), _lateralAbajoP.en(0.28, -1));
        // Coge la cabeza y la rodilla y las junta: el otro queda hecho una bola.
        final _Postura cierra = _lateralP.con(tronco: 76, y: 0.20, cabeza: 30, hD: 70, cD: 20, hT: 100, cT: 60).en(0.16);
        final _Postura bola = _lonaP.con(tronco: -108, y: 0.14, cabeza: 52, mD: 196, rD: 120, mT: 176, rT: 100, hD: 30, cD: 110);
        k(0.34, cierra, bola.en(0.28, -1), curva: Curves.easeIn);
        k(0.52, cierra.con(tronco: 60, y: 0.22), bola.con(tronco: -96, mD: 204, rD: 130).en(0.28, -1));
        arbitroEn(_arrodilladoP.con(tronco: 80, hD: 40, cD: 10), 0.80);
        k(0.68, cierra, bola.en(0.28, -1));
        k(0.82, cierra.con(tronco: 66), bola.con(mD: 188, rD: 112).en(0.28, -1));
        k(0.95, cierra, bola.en(0.28, -1));
        cae(0.68, 0.7);
        ruido(0.68, Sfx.crowd, vibra: true);
      case Gesto.cruzaLosTobillos:
        final _Postura tendido = _bocaAbajoP.en(0.14);
        final _Postura cogeTobillos = _rodillaP.con(tronco: 56, cabeza: 10, hD: 60, cD: 80, hT: 50, cT: 90).en(-0.50);
        k(0.18, cogeTobillos, tendido);
        coge(0.20, 0.94, const [_Agarre(_Parte.manoD, _Blanco.muslo), _Agarre(_Parte.manoT, _Blanco.muslo, encima: false)]);
        // Le cruza los tobillos y rueda con él: dos vueltas.
        for (int i = 0; i < 2; i++) {
          final double f = 0.26 + 0.32 * i;
          k(f + 0.08, _cayendoP.con(y: 0.22, tronco: -30, hD: 70, cD: 90).en(-0.40), tendido.con(y: 0.14, tronco: 110).en(0.14),
              curva: Curves.easeIn);
          k(f + 0.16, _lonaP.con(hD: 80, cD: 100).en(-0.30), _lonaP.en(0.14), curva: Curves.linear);
          cae(f + 0.16, 0.5);
          k(f + 0.28, cogeTobillos, tendido, curva: Curves.easeOut);
          ruido(f + 0.08, Sfx.whoosh);
        }
        ruido(0.90, Sfx.crowd);

      // ── Los que acaban ──
      case Gesto.finUppercut:
        k(0.30, _agacheP.con(y: 0.36).en(-0.12), rival(0.28));
        k(0.50, _uppercutP.en(-0.04), _tocadoP.con(cabeza: -52, tronco: -26).en(0.32, -1), curva: Curves.easeIn);
        pega(0.50, _Parte.manoT, 1);
        k(0.75, _uppercutP.con(hT: 176, cT: 110).en(-0.04), _tambaleoP.en(0.38, -1));
        k(1.0, guardia(-0.20), _tambaleoP.en(0.38, -1));
        plano(ini + d * 0.5, zoom: 1.3);
      case Gesto.finCodo:
        abrazando = true;
        k(0.18, _clinchP.en(-0.14), _clinchP.en(0.16, -1), curva: Curves.easeIn);
        k(0.38, _empujaP.en(-0.22), _atrasP.en(0.28, -1));
        abrazando = false;
        k(0.60, _codoP.en(-0.08), _caraGiradaP.con(cabeza: -56).en(0.28, -1), curva: Curves.easeIn);
        pega(0.60, _Parte.codoT, 1);
        k(0.82, _codoP.con(hT: 134, cT: 304).en(-0.06), _tambaleoP.en(0.34, -1));
        k(1.0, guardia(-0.20), _tambaleoP.en(0.36, -1));
        plano(ini + d * 0.6, zoom: 1.3);
      case Gesto.finGancho || Gesto.finPatada || Gesto.finSeSienta || Gesto.finNoSigue:
        final (_Postura golpeando, _Parte parte) = switch (g) {
          Gesto.finPatada => (_patadaAltaP.en(-0.10), _Parte.pieT),
          Gesto.finGancho => (_ganchoP.en(-0.06), _Parte.manoT),
          _ => (_directoP.en(-0.10), _Parte.manoT),
        };
        k(0.28, guardia(-0.24), rival(0.30));
        k(0.52, golpeando, _tocado(0.34, -1), curva: Curves.easeIn);
        pega(0.52, parte, 1);
        k(0.76, golpeando, _tambaleoP.en(0.38, -1));
        k(1.0, guardia(-0.20), _tambaleoP.en(0.38, -1));
        plano(ini + d * 0.52, zoom: 1.3);

      // ── Sin punto: lo que se prueba y no sale ──
      case Gesto.agarres:
        // La mano va a la solapa, se la quitan y vuelve con la otra.
        final _Postura va = ya.con(hD: 92, cD: 98);
        final _Postura quita = otro.con(hD: 100, cD: 62);
        k(0.18, va.en(-0.16), otro.en(0.20, -1), curva: Curves.easeIn);
        k(0.32, ya.con(hD: 58, cD: 60).en(-0.17), quita.en(0.17, -1), curva: Curves.easeOut);
        ruido(0.30, Sfx.whoosh);
        k(0.50, ya.con(hT: 90, cT: 98).en(-0.15), otro.con(hD: 94, cD: 100).en(0.17, -1));
        k(0.66, ya.con(hT: 56, cT: 60).en(-0.17), otro.con(hT: 104, cT: 64).en(0.18, -1), curva: Curves.easeOut);
        ruido(0.64, Sfx.whoosh);
        k(0.84, va.en(-0.18), otro.con(hD: 90, cD: 96).en(0.19, -1));
      case Gesto.frenteAFrente:
        // Las cabezas juntas, cada uno con la mano en la nuca del otro, empujando.
        final _Postura empuja = ya.con(tronco: 38, cabeza: -12, hD: 92, cD: 124, hT: 66, cT: 100);
        const List<_Agarre> nucas = [_Agarre(_Parte.manoD, _Blanco.nuca)];
        coge(0.16, 0.82, nucas);
        coge(0.16, 0.82, _delOtro(nucas));
        k(0.18, empuja.en(-0.24), empuja.en(0.24, -1));
        k(0.38, empuja.con(mD: 40, rD: -20).en(-0.14), empuja.con(tronco: 30).en(0.32, -1));
        k(0.60, empuja.con(tronco: 30).en(-0.32), empuja.con(mD: 40, rD: -20).en(0.14, -1));
        k(0.80, empuja.en(-0.24), empuja.en(0.24, -1));
      case Gesto.amagoDePie:
        k(0.28, ya.con(mD: 58, rD: 40, tronco: 0).en(-0.18), otro.en(0.26, -1), curva: Curves.easeOut);
        k(0.46, ya.en(-0.22), otro.en(0.26, -1));
        k(0.66, ya.con(mD: 50, rD: 24, tronco: 4).en(-0.18), otro.con(cabeza: -6).en(0.26, -1), curva: Curves.easeOut);
        k(0.84, ya.en(-0.26), otro.en(0.28, -1));
        ruido(0.28, Sfx.whoosh);
      case Gesto.frenaConLaCadera:
        // Se gira para cargar y el otro le planta la cadera.
        coge(0.18, 0.78, const [_Agarre(_Parte.manoD, _Blanco.pecho), _Agarre(_Parte.manoT, _Blanco.brazoD)]);
        k(0.18, _agarreP.en(-0.10), _agarreP.en(0.20, -1), curva: Curves.easeIn);
        k(0.42, _agarreP.con(y: 0.38, tronco: 24).en(0.00, -1), _agarreP.con(y: 0.40, tronco: -14, mD: 30, mT: -40).en(0.17, -1),
            curva: Curves.easeIn);
        k(0.62, _agarreP.con(y: 0.36, tronco: 36).en(0.02, -1), _agarreP.con(y: 0.38, tronco: -20).en(0.18, -1));
        k(0.82, _agarreP.en(-0.18), _agarreP.en(0.22, -1));
        ruido(0.42, Sfx.whoosh);
      case Gesto.tiraYNoMueve:
        coge(0.16, 0.76, const [_Agarre(_Parte.manoD, _Blanco.pecho), _Agarre(_Parte.manoT, _Blanco.brazoD)]);
        k(0.20, ya.con(hD: 92, cD: 100).en(-0.15), otro.en(0.19, -1));
        k(0.44, ya.con(tronco: -8, hD: 52, cD: 104, hT: 34, cT: 112).en(-0.23), otro.con(tronco: 26).en(0.16, -1),
            curva: Curves.easeOut);
        k(0.62, ya.con(tronco: -14, hD: 46, cD: 100, hT: 30, cT: 108).en(-0.24), otro.con(tronco: 22).en(0.17, -1));
        k(0.82, ya.en(-0.20), otro.en(0.21, -1));
        ruido(0.44, Sfx.whoosh);
      case Gesto.saltaElBarrido:
        k(0.26, ya.en(-0.14), otro.en(0.20, -1));
        k(0.50, ya.con(tronco: -6, mD: 52, rD: 62).en(-0.09), otro.con(y: 0.60, mD: 72, rD: -34, mT: 14, rT: -66).en(0.22, -1),
            curva: Curves.easeOut);
        k(0.74, ya.en(-0.16), otro.en(0.23, -1), curva: Curves.easeIn);
        ruido(0.48, Sfx.whoosh);
        cae(0.74, 0.15);
      case Gesto.esquivaLaPierna:
        // La pierna de atrás barre por dentro y el otro ya no está.
        k(0.22, _agarreP.en(-0.12), _agarreP.en(0.18, -1));
        k(0.48, _agarreP.con(tronco: 48, mT: -64, rT: -74).en(-0.02, -1), _agarreP.con(tronco: 4, mD: 40, mT: -40).en(0.42, -1),
            curva: Curves.easeIn);
        k(0.66, _agarreP.con(tronco: 52, mT: -72, rT: -82).en(-0.02, -1), _agarreP.en(0.44, -1));
        k(0.86, ya.en(-0.18), otro.en(0.30, -1));
        ruido(0.44, Sfx.whoosh);
      case Gesto.tobilloQueSeEscapa:
        k(0.20, ya.con(y: 0.36).en(-0.24), otro.en(0.22, -1));
        k(0.46, _shootP.con(y: 0.24, tronco: 80, hD: 84, cD: 74, hT: 74, cT: 66).en(-0.06),
            otro.con(tronco: 34, mD: -30, rD: -42, mT: -54, rT: -60).en(0.36, -1),
            curva: Curves.easeIn);
        k(0.66, _shootP.con(y: 0.24, tronco: 82, hD: 72, cD: 60, hT: 62, cT: 52).en(-0.04), otro.con(tronco: 30).en(0.44, -1));
        k(0.86, ya.con(y: 0.34).en(-0.20), otro.en(0.34, -1));
        ruido(0.42, Sfx.whoosh);
      case Gesto.leAplastaLaEntrada:
        // Entra abajo y el otro echa las piernas atrás y le cae encima.
        k(0.18, ya.con(y: 0.36).en(-0.24), otro.en(0.24, -1));
        k(0.40, _shootP.con(y: 0.26, tronco: 76).en(-0.04),
            _estampaP.con(y: 0.34, tronco: 62, mD: -34, rD: -66, mT: -52, rT: -78).en(0.14, -1),
            curva: Curves.easeIn);
        k(0.56, _tortugaP.con(y: 0.20).en(-0.06), _estampaP.con(y: 0.30, tronco: 72, mD: -40, rD: -72, mT: -58, rT: -82).en(0.10, -1));
        cae(0.54, 0.5, q);
        k(0.74, _tortugaP.con(y: 0.22).en(-0.08), _estampaP.con(y: 0.32, tronco: 66).en(0.12, -1));
        k(0.88, ya.con(y: 0.30).en(-0.22), otro.con(y: 0.36).en(0.24, -1));
        ruido(0.18, Sfx.whoosh);
      case Gesto.saltaYSeSuelta:
        coge(0.14, 0.68, const [_Agarre(_Parte.manoD, _Blanco.muslo), _Agarre(_Parte.manoT, _Blanco.muslo, encima: false)]);
        final _Postura coge0 = _clinchP.con(y: 0.42, tronco: 22, hD: 72, cD: 84, hT: 62, cT: 74);
        final _Postura cojo = _guardia(0, -1).con(mD: 84, rD: 46, tronco: -12, hD: 100, cD: 130);
        k(0.14, _shootP.con(y: 0.34, tronco: 40, hD: 100, cD: 90).en(-0.08), _guardia(0.24, -1), curva: Curves.easeIn);
        k(0.28, coge0.en(-0.04), cojo.en(0.30, -1), delante: true);
        k(0.40, coge0.en(0.00), cojo.con(y: 0.55).en(0.36, -1), delante: true);
        k(0.52, coge0.en(-0.02), cojo.con(y: 0.46).en(0.32, -1), delante: true);
        k(0.64, coge0.en(0.02), cojo.con(y: 0.55).en(0.38, -1), delante: true);
        k(0.74, coge0.con(tronco: 34).en(-0.04), cojo.con(mD: 66, rD: 16).en(0.46, -1), delante: true);
        k(0.88, ya.en(-0.20), otro.en(0.34, -1));
        for (final double f in const [0.40, 0.64]) {
          ruido(f, Sfx.whoosh);
        }
      case Gesto.seSienta:
        k(0.30, _sentadoP.con(tronco: 2, cabeza: 8, hD: 62, cD: 108, hT: 50, cT: 96).en(-0.16), otro.en(0.28, -1),
            curva: Curves.easeIn);
        cae(0.30, 0.3, q);
        k(0.50, _sentadoP.con(tronco: 16, cabeza: 0, hD: 86, cD: 90, mD: 112).en(-0.06), otro.en(0.30, -1));
        k(0.64, _sentadoP.con(tronco: 4, cabeza: 8, hD: 60, cD: 110, mD: 94, rD: 60).en(-0.01), otro.con(cabeza: 16).en(0.32, -1));
        k(0.80, _sentadoP.con(tronco: 14, cabeza: 4, hD: 80, cD: 100).en(-0.01), otro.con(cabeza: 10).en(0.34, -1));
        k(0.92, ya.con(y: 0.26).en(-0.14), otro.en(0.30, -1));
      case Gesto.saltaALaGuardia:
        // Salta y le rodea la cintura con las piernas, colgado de las solapas.
        final _Postura colgado =
            _sentadoP.con(y: 0.50, tronco: -12, cabeza: 18, hD: 104, cD: 112, hT: 92, cT: 104, mD: 100, rD: 46, mT: 88, rT: 34);
        coge(0.34, 0.70, const [_Agarre(_Parte.manoD, _Blanco.nuca), _Agarre(_Parte.manoT, _Blanco.pecho)]);
        k(0.18, ya.con(y: 0.34).en(-0.16), otro.en(0.16, -1));
        k(0.40, colgado.en(-0.02), otro.con(tronco: 4, hD: 70, cD: 80, hT: 60, cT: 70).en(0.17, -1), curva: Curves.easeOut);
        k(0.58, colgado.con(y: 0.44, tronco: -20).en(-0.02), otro.con(tronco: 22, cabeza: 12).en(0.17, -1));
        k(0.74, _sentadoP.con(tronco: -24, mD: 108, rD: 70).en(-0.08), otro.con(cabeza: 14).en(0.34, -1), curva: Curves.easeIn);
        cae(0.74, 0.6, q);
        k(0.88, ya.con(y: 0.28).en(-0.20), otro.en(0.34, -1));
        ruido(0.2, Sfx.whoosh);
      case Gesto.deRodillas:
        final _Postura aDos = _rodillaP.con(y: 0.26, mD: 4, rD: -90, mT: -4, rT: -90, tronco: 20, hD: 62, cD: 108, hT: 48, cT: 100);
        k(0.26, aDos.en(-0.17), aDos.en(0.19, -1), curva: Curves.easeIn);
        k(0.44, aDos.con(hD: 90, cD: 96).en(-0.16), aDos.con(hD: 72, cD: 60).en(0.19, -1));
        k(0.62, aDos.en(-0.18), aDos.con(hD: 88, cD: 94).en(0.17, -1));
        k(0.80, aDos.con(hT: 84, cT: 90).en(-0.16), aDos.en(0.19, -1));
      case Gesto.seTumba:
        k(0.24, _sentadoP.con(tronco: -10).en(-0.22), otro.en(0.30, -1), curva: Curves.easeIn);
        k(0.42, _lonaP.con(mD: 130, rD: 60).en(-0.14), otro.con(cabeza: 20).en(0.32, -1));
        cae(0.40, 0.3, q);
        k(0.70, _lonaP.con(mD: 126, rD: 56, hD: -60, cD: -90).en(-0.14), otro.con(cabeza: 24).en(0.30, -1));
        k(0.86, _sentadoP.en(-0.20), otro.en(0.30, -1));
      case Gesto.seArreglanLosDos:
        // Los dos derechos, mirándose la cintura, atándose.
        final _Postura ata = _esperaP.con(tronco: 8, cabeza: 34, hD: 16, cD: 104, hT: 8, cT: 96);
        arbitroEn(_esperaP, 0.02);
        k(0.18, ata.en(-0.40), ata.en(0.40, -1));
        k(0.36, ata.con(cD: 80, cT: 120).en(-0.40), ata.en(0.40, -1));
        k(0.54, ata.en(-0.40), ata.con(cD: 80, cT: 120).en(0.40, -1));
        k(0.72, ata.con(cD: 118, cT: 74).en(-0.40), ata.en(0.40, -1));
        k(0.86, ata.con(cabeza: 4).en(-0.38), ata.con(cabeza: 4).en(0.38, -1));
      case Gesto.seArregla:
        final _Postura ata = _esperaP.con(tronco: 14, cabeza: 36, hD: 18, cD: 106, hT: 10, cT: 96);
        k(0.18, ata.en(-0.36), otro.en(0.38, -1));
        k(0.36, ata.con(cD: 78, cT: 122).en(-0.36), otro.en(0.36, -1));
        k(0.54, ata.en(-0.36), otro.con(cabeza: 6).en(0.38, -1));
        k(0.72, ata.con(cD: 120, cT: 70).en(-0.36), otro.en(0.36, -1));
        k(0.88, ata.con(cabeza: 0, tronco: 4).en(-0.34), otro.en(0.36, -1));
      case Gesto.vuelvenAlCentro:
        // El árbitro en medio y cada uno a su marca.
        arbitroEn(_paraP, 0.02);
        k(0.16, _esperaP.con(mD: 24, rD: 4, mT: -18, rT: -30).en(-0.40), _esperaP.con(mD: 24, rD: 4, mT: -18, rT: -30).en(0.40, -1));
        k(0.34, _esperaP.en(-0.54), _esperaP.en(0.54, -1));
        arbitroEn(_esperaP.con(hD: 84, cD: 96), 0.02);
        k(0.56, _esperaP.con(cabeza: 24, hD: 20, cD: 60).en(-0.54), _esperaP.con(cabeza: 18).en(0.54, -1));
        k(0.74, _esperaP.en(-0.52), _esperaP.en(0.52, -1));
        k(0.92, ya, otro);
      case Gesto.agachaLaCabeza:
        k(0.24, ya.con(hD: 118, cD: 112, tronco: 26).en(-0.14), otro.en(0.20, -1));
        k(0.46, ya.con(hD: 126, cD: 80, tronco: 36, hT: 100, cT: 60).en(-0.08), otro.con(tronco: 66, cabeza: 36, y: 0.36).en(0.20, -1),
            curva: Curves.easeOut);
        k(0.68, ya.con(hD: 96, cD: 60).en(-0.14), otro.con(tronco: 56, y: 0.38).en(0.26, -1));
        k(0.86, ya.en(-0.22), otro.en(0.26, -1));
        ruido(0.4, Sfx.whoosh);
      case Gesto.porLaCintura:
        coge(0.18, 0.80, const [_Agarre(_Parte.manoD, _Blanco.higado), _Agarre(_Parte.manoT, _Blanco.higado, encima: false)]);
        final _Postura abraza = _clinchP.con(y: 0.40, tronco: 30, hD: 56, cD: 96, hT: 50, cT: 100);
        k(0.20, abraza.en(-0.13), _clinchP.con(tronco: 20).en(0.14, -1), curva: Curves.easeIn);
        k(0.44, abraza.con(y: 0.45, tronco: -8).en(-0.10), _clinchP.con(y: 0.38, tronco: 34).en(0.14, -1));
        k(0.64, abraza.con(y: 0.38, tronco: 36).en(-0.14), _clinchP.con(y: 0.42, tronco: 4).en(0.12, -1));
        k(0.82, abraza.en(-0.16), _clinchP.en(0.17, -1));
      case Gesto.tiraDelBrazo:
        coge(0.16, 0.62, const [_Agarre(_Parte.manoD, _Blanco.munecaD), _Agarre(_Parte.manoT, _Blanco.brazoD)]);
        k(0.18, ya.con(hD: 86, cD: 96).en(-0.14), otro.con(hD: 84, cD: 92).en(0.18, -1));
        k(0.44, ya.con(tronco: 14, hD: 36, cD: 58, hT: 30, cT: 66).en(-0.26), otro.con(tronco: 54, hD: 92, cD: 82).en(0.04, -1),
            curva: Curves.easeIn);
        k(0.66, ya.con(tronco: 30).en(-0.18), otro.con(tronco: 36).en(0.16, -1));
        k(0.86, ya.en(-0.22), otro.en(0.24, -1));
        ruido(0.3, Sfx.whoosh);
      case Gesto.jabAlAire:
        // Lanza y se queda corto.
        k(0.22, guardia(-0.28), rival(0.38, 1));
        k(0.46, _jabP.en(-0.22), rival(0.42), curva: Curves.easeIn);
        ruido(0.44, Sfx.whoosh);
        k(0.60, _jabP.con(hD: 90).en(-0.22), rival(0.42));
        k(0.86, guardia(-0.28), rival(0.38, 1));
      case Gesto.tresALaGuardia:
        k(0.18, _jabP.en(-0.13), _bloqueoP.en(0.31, -1), curva: Curves.easeIn);
        pega(0.18, _Parte.manoD, 0.2);
        k(0.30, guardia(-0.16), _bloqueoP.en(0.32, -1));
        k(0.42, _directoP.en(-0.09), _bloqueoP.con(tronco: 6).en(0.33, -1), curva: Curves.easeIn);
        pega(0.42, _Parte.manoT, 0.25);
        k(0.60, _ganchoP.en(-0.07), _bloqueoP.en(0.33, -1), curva: Curves.easeIn);
        pega(0.60, _Parte.manoT, 0.25);
        k(0.84, guardia(-0.24), rival(0.34));
      case Gesto.rodillaEnElAire:
        final _Postura arriba0 = guardia(-0.22).con(tronco: -8, mD: 104, rD: -4);
        k(0.22, arriba0, rival(0.32), curva: Curves.easeOut);
        k(0.38, guardia(-0.24), rival(0.32));
        k(0.56, arriba0.con(mD: 112), _bloqueoP.con(tronco: 26, hD: 30, cD: 110, hT: 24, cT: 116).en(0.34, -1), curva: Curves.easeOut);
        k(0.74, arriba0.con(mD: 70, rD: -20), _bloqueoP.en(0.34, -1));
        k(0.90, guardia(-0.24), rival(0.32));
        ruido(0.22, Sfx.whoosh);
        ruido(0.56, Sfx.whoosh);
      case Gesto.teepAlAire:
        k(0.24, guardia(-0.24), rival(0.30, 1));
        k(0.48, _frontalP.en(-0.18), rival(0.48).con(tronco: 2), curva: Curves.easeIn);
        ruido(0.44, Sfx.whoosh);
        k(0.66, _frontalP.en(-0.17), rival(0.50));
        k(0.88, guardia(-0.24), rival(0.36, 1));
      case Gesto.frenaLaPatada:
        k(0.22, guardia(-0.22), rival(0.30));
        k(0.48, _patadaBajaP.en(-0.12), _frenaPataP.en(0.30, -1), curva: Curves.easeIn);
        pega(0.48, _Parte.pieT, 0.3);
        k(0.66, _patadaBajaP.con(mT: 46).en(-0.14), _frenaPataP.en(0.32, -1));
        k(0.88, guardia(-0.24), rival(0.32));
      case Gesto.patadaQuePasa:
        k(0.22, guardia(-0.24), rival(0.30));
        k(0.50, _patadaAltaP.en(-0.18), _atrasP.con(tronco: -32, cabeza: -10).en(0.40, -1), curva: Curves.easeIn);
        ruido(0.46, Sfx.whoosh);
        k(0.66, _patadaP.en(-0.16), _atrasP.con(tronco: -26).en(0.40, -1));
        k(0.88, guardia(-0.24), rival(0.34));
      case Gesto.giroQuePasa:
        // Da la espalda, suelta la pierna y no hay nadie.
        k(0.24, guardia(-0.18).en(-0.18, -1), rival(0.32), curva: Curves.easeIn);
        k(0.50, _ladoP.en(-0.16), rival(0.54).con(tronco: -8), curva: Curves.easeIn);
        ruido(0.44, Sfx.whoosh);
        k(0.66, _ladoP.en(-0.15), rival(0.56));
        k(0.86, guardia(-0.22), rival(0.42, 1));
      case Gesto.patadaEnganchada:
        coge(0.36, 0.60, _delOtro(const [_Agarre(_Parte.manoD, _Blanco.muslo)]));
        k(0.18, guardia(-0.22), rival(0.30));
        k(0.38, _patadaP.en(-0.08), _guardia(0.26, -1).con(hD: 56, cD: 84), curva: Curves.easeIn);
        pega(0.38, _Parte.pieT, 0.35);
        k(0.58, _patadaP.con(mT: 88, rT: 88, tronco: -20).en(-0.06), _guardia(0.28, -1).con(hD: 52, cD: 90, tronco: 16));
        k(0.74, _patadaP.con(mT: 40, rT: 0).en(-0.20), rival(0.30), curva: Curves.easeOut);
        k(0.90, guardia(-0.26), rival(0.32));
      case Gesto.botando:
        // De puntas, a distancia, sin que nadie se decida.
        for (int i = 1; i <= 7; i++) {
          final double cerca = i == 3 || i == 4 ? 0.04 : 0.0;
          k(i * 0.125, _base(-0.34 + cerca, 1, i.isOdd ? 1 : 0), _base(0.34 - cerca, -1, i.isOdd ? 0 : 1));
        }
      case Gesto.amagoDeMano:
        // Dos veces arriba, el otro se tapa, y entonces baja a la cintura.
        final _Postura alto1 = _jabP.con(hD: 100, cD: 126);
        final _Postura seTapa = _bloqueoP.con(tronco: -8);
        k(0.16, alto1.en(-0.20), seTapa.en(0.30, -1), curva: Curves.easeOut);
        k(0.30, ya.en(-0.30), rival(0.30));
        k(0.46, alto1.con(tronco: 18).en(-0.17), seTapa.en(0.31, -1), curva: Curves.easeOut);
        k(0.68, _agacheP.con(y: 0.30, tronco: 48, hD: 86, cD: 92, hT: 72, cT: 84).en(-0.08), seTapa.en(0.29, -1),
            curva: Curves.easeIn);
        k(0.86, ya.en(-0.28), rival(0.30));
        ruido(0.16, Sfx.whoosh);
        ruido(0.46, Sfx.whoosh);
      case Gesto.cambianDeSitio:
        // Le lleva hacia el borde, el otro sale por el lado y quedan cambiados.
        final _Postura paso = ya.con(mD: 46, rD: -6, mT: -40, rT: -52);
        final _Postura cruza = ya.con(y: 0.38, mD: -14, rD: -34, mT: 34, rT: 6, tronco: 30);
        k(0.20, paso.en(-0.06), otro.en(0.50, -1));
        k(0.42, ya.en(0.10), cruza.en(0.06, -1), delante: true);
        k(0.60, ya.en(0.34, -1), otro.en(-0.34), curva: Curves.easeOut);
        k(0.76, ya.con(tronco: 22).en(0.30, -1), otro.con(tronco: 22).en(-0.30));
        k(0.90, ya.en(-0.30), otro.en(0.30, -1));
        ruido(0.42, Sfx.whoosh);
      case Gesto.seCruzan:
        k(0.24, guardia(-0.34), rival(0.34));
        k(0.50, _directoP.en(-0.02), _directoP.con(tronco: 40, cabeza: 6).en(0.04, -1), curva: Curves.easeIn);
        ruido(0.46, Sfx.whoosh);
        k(0.66, _directoP.en(0.04), _directoP.con(tronco: 40).en(-0.02, -1));
        k(0.88, guardia(-0.30), rival(0.30));
      case Gesto.porDebajoYFuera:
        k(0.22, _cargaP.en(-0.18), rival(0.28));
        k(0.46, _ganchoP.en(-0.10), _agacheP.con(y: 0.34, tronco: 46, cabeza: 24).en(0.22, -1), curva: Curves.easeIn);
        ruido(0.42, Sfx.whoosh);
        k(0.68, _ganchoP.con(tronco: 20).en(-0.10), _agacheP.con(y: 0.40).en(0.42, -1));
        k(0.88, guardia(-0.22), rival(0.40, 1));
      case Gesto.miranElMarcador:
        final _Postura mira = _esperaP.con(cabeza: -34, tronco: -4);
        k(0.24, mira.en(-0.34), mira.en(0.34, -1));
        k(0.54, mira.con(hD: 60, cD: 150).en(-0.34), mira.en(0.34, -1));
        k(0.78, mira.en(-0.34), mira.con(cabeza: -20).en(0.34, -1));
        ruido(0.3, Sfx.crowd);
      case Gesto.caenLosDos:
        coge(0.14, 0.56, const [_Agarre(_Parte.manoD, _Blanco.pecho)]);
        k(0.20, _clinchP.en(-0.17), _clinchP.en(0.17, -1));
        k(0.46, _sentadoP.con(tronco: -34, mD: 110, rD: 70).en(-0.22), _sentadoP.con(tronco: -34, mD: 110, rD: 70).en(0.22, -1),
            curva: Curves.easeIn);
        cae(0.46, 0.7, q);
        cae(0.46, 0.7);
        k(0.64, _sentadoP.en(-0.24), _sentadoP.en(0.24, -1));
        k(0.84, ya.con(y: 0.30).en(-0.28), otro.con(y: 0.30).en(0.28, -1));
        ruido(0.46, Sfx.crowd);

      // ── Sin aire ──
      case Gesto.manosEnLasRodillas:
        final _Postura hundido = _dobladoP.con(y: 0.43, tronco: 52, cabeza: -6, hD: 22, cD: 16, hT: 14, cT: 10, mD: 26, rD: -16, mT: -6, rT: -30);
        k(0.22, hundido.en(-0.30), otro.en(0.30, -1));
        k(0.40, hundido.con(tronco: 58, cabeza: 8).en(-0.30), otro.con(cabeza: -4).en(0.30, -1));
        k(0.58, hundido.con(tronco: 48).en(-0.30), otro.en(0.28, -1));
        k(0.76, hundido.con(tronco: 58, cabeza: 8).en(-0.30), otro.en(0.28, -1));
      case Gesto.frenteEnElPecho:
        final _Postura cuelga = _clinchP.con(y: 0.40, tronco: 58, cabeza: 30, hD: 34, cD: 46, hT: 28, cT: 40);
        k(0.24, cuelga.en(-0.14), _clinchP.con(tronco: -4).en(0.14, -1));
        k(0.44, cuelga.con(tronco: 64).en(-0.14), _clinchP.con(tronco: -10).en(0.15, -1));
        k(0.62, cuelga.con(tronco: 54).en(-0.14), _clinchP.con(tronco: -4).en(0.14, -1));
        k(0.82, cuelga.con(tronco: 64).en(-0.14), _clinchP.con(tronco: -10).en(0.15, -1));
      case Gesto.bajaLosBrazos:
        // Deja caer los brazos y los sacude.
        final _Postura flojo = _esperaP.con(tronco: 10, cabeza: 26, hD: 6, cD: 8, hT: -4, cT: 2);
        k(0.20, flojo.en(-0.32), otro.en(0.32, -1));
        k(0.34, flojo.con(cD: 26, cT: -16).en(-0.32), otro.en(0.32, -1));
        k(0.48, flojo.con(cD: -12, cT: 20).en(-0.32), otro.con(cabeza: -4).en(0.30, -1));
        k(0.62, flojo.con(cD: 26, cT: -16).en(-0.32), otro.en(0.30, -1));
        k(0.78, flojo.con(cD: -8, cT: 14, cabeza: 10).en(-0.32), otro.en(0.30, -1));
      case Gesto.vieneAndando:
        final _Postura paso = _esperaP.con(tronco: 8, cabeza: 24, mD: 24, rD: 4, mT: -18, rT: -28);
        final _Postura otroPaso = _esperaP.con(tronco: 8, cabeza: 24, mD: -16, rD: -28, mT: 22, rT: 2);
        k(0.12, paso.en(-0.66), otro.en(0.30, -1));
        k(0.30, otroPaso.en(-0.56), otro.en(0.30, -1));
        k(0.48, paso.en(-0.46), otro.en(0.30, -1));
        k(0.66, otroPaso.en(-0.37), otro.con(cabeza: -4).en(0.30, -1));
        k(0.84, paso.con(cabeza: 10).en(-0.30), otro.en(0.30, -1));

      // ── Trabajo en el suelo ──
      case Gesto.tortuga:
        // El de abajo se hace bola y el de arriba busca por dónde meter la mano.
        final _Postura bola = _tortugaP.con(y: 0.21, cabeza: 42).en(0.08);
        final _Postura busca = _porLaEspaldaP.con(y: 0.36, tronco: 42).en(-0.08);
        k(0.22, busca, bola);
        k(0.38, busca.con(tronco: 60, hD: 72, cD: 40).en(-0.04), bola.con(y: 0.20));
        k(0.52, busca, bola);
        k(0.66, busca.con(tronco: 58, hT: 80, cT: 44).en(-0.05), bola.con(y: 0.20));
        k(0.80, busca, bola);
      case Gesto.planchado:
        // Barriga al tapiz, abierto, y el de arriba no encuentra el agarre.
        final _Postura plano0 = _bocaAbajoP.con(y: 0.08, hD: 120, cD: 100).en(0.14);
        final _Postura encima0 = _porLaEspaldaP.con(y: 0.26, tronco: 72).en(-0.04);
        k(0.22, encima0, plano0, curva: Curves.easeIn);
        cae(0.22, 0.3);
        k(0.42, encima0.con(tronco: 82, hD: 40, cD: 30).en(0.00), plano0.con(cabeza: -10, hD: 134, cD: 118));
        k(0.60, encima0.con(hT: 40, cT: 34).en(-0.02), plano0.con(hD: 100, cD: 80));
        k(0.80, encima0.con(tronco: 80, hD: 44, cD: 20).en(0.02), plano0);
      case Gesto.casiSeLevanta:
        // Se pone a cuatro patas, hace por salir y vuelve al tapiz.
        k(0.22, _porEncimaP.con(y: 0.36).en(-0.12), _tortugaP.con(y: 0.26).en(0.08));
        k(0.44, _porEncimaP.con(y: 0.44, tronco: 30).en(-0.04), _tortugaP.con(y: 0.40, tronco: 56, cabeza: 4).en(0.16),
            curva: Curves.easeOut);
        k(0.62, _caeEncimaP.en(0.00), _tortugaP.con(y: 0.16, tronco: 96).en(0.10), curva: Curves.easeIn);
        cae(0.62, 0.45);
        k(0.80, _porLaEspaldaP.con(y: 0.26, tronco: 72).en(-0.04), _bocaAbajoP.en(0.14));
      case Gesto.levantaUnPalmo:
        // Desde abajo le levanta con las piernas, dos veces, y no llega.
        final double alto = sobre.y ?? sobre.alto;
        final _Postura piernas = abajo.con(mD: 156, rD: 74, mT: 142, rT: 66, hD: 112, cD: 130);
        final _Postura estira = piernas.con(mD: 176, rD: 128, mT: 166, rT: 118);
        final _Postura vuela = sobre.con(y: alto + 0.24, tronco: 46, hD: 128, cD: 108, hT: 116, cT: 96);
        k(0.16, sobre, piernas);
        k(0.34, vuela, estira, curva: Curves.easeOut);
        k(0.48, sobre, piernas, curva: Curves.easeIn);
        cae(0.48, 0.3, q);
        k(0.66, vuela.con(y: alto + 0.18), estira, curva: Curves.easeOut);
        k(0.82, sobre, piernas.con(mD: 140, rD: 64), curva: Curves.easeIn);
        cae(0.82, 0.3, q);
      case Gesto.levantaLaCadera:
        // Lo abraza por la cintura, lo despega un palmo y se le vuelve a caer.
        final double base0 = sobre.y ?? sobre.alto;
        final _Postura bola = _tortugaP.con(y: 0.20).en(0.10);
        final _Postura tira = _porLaEspaldaP.con(y: max(base0, 0.30), tronco: 62, hD: 30, cD: 50, hT: 26, cT: 60).en(-0.10);
        coge(0.20, 0.80, const [_Agarre(_Parte.manoD, _Blanco.higado), _Agarre(_Parte.manoT, _Blanco.higado, encima: false)]);
        k(0.22, tira, bola);
        k(0.46, tira.con(y: 0.44, tronco: 20), bola.con(y: 0.34, tronco: 96), curva: Curves.easeOut);
        k(0.62, tira.con(y: 0.42, tronco: 28), bola.con(y: 0.31, tronco: 96));
        k(0.76, tira, bola, curva: Curves.easeIn);
        cae(0.76, 0.5);
      case Gesto.tiraDeLaPierna:
        // Se echa atrás tirando con las dos manos de la pierna, que sale y vuelve.
        final double base1 = sobre.y ?? sobre.alto;
        coge(0.16, 0.84, const [_Agarre(_Parte.manoD, _Blanco.muslo), _Agarre(_Parte.manoT, _Blanco.muslo, encima: false)]);
        final _Postura agarra = sobre.con(tronco: 40, cabeza: 24, hD: 44, cD: 56, hT: 36, cT: 48);
        final _Postura tiraAtras = agarra.con(y: base1 + 0.14, tronco: -20);
        final _Postura cerrado = abajo.con(mD: 112, rD: 30, mT: 96, rT: 18, hD: 110, cD: 140);
        final _Postura estirada = cerrado.con(mD: 150, rD: 122, mT: 130, rT: 90);
        k(0.20, agarra, cerrado);
        k(0.40, tiraAtras, estirada, curva: Curves.easeOut);
        k(0.56, agarra, cerrado.con(mD: 100, rD: 8), curva: Curves.easeIn);
        k(0.74, tiraAtras.con(tronco: -28), estirada, curva: Curves.easeOut);
        ruido(0.4, Sfx.whoosh);
        ruido(0.74, Sfx.whoosh);
      case Gesto.aprietaElCuello:
        coge(0.18, 0.84, const [_Agarre(_Parte.manoD, _Blanco.garganta), _Agarre(_Parte.manoT, _Blanco.pecho)]);
        final _Postura aprieta = sobre.con(tronco: sobre.tronco + 22, cabeza: sobre.cabeza + 10);
        final _Postura aguanta = abajo.con(cabeza: 48, hD: 104, cD: 168, hT: 96, cT: 170);
        k(0.22, aprieta, aguanta);
        k(0.40, aprieta.con(tronco: sobre.tronco + 32), aguanta.con(mD: 140, rD: 40));
        k(0.56, aprieta, aguanta.con(mD: 120, rD: 66));
        k(0.72, aprieta.con(tronco: sobre.tronco + 32), aguanta.con(mT: 130, rT: 30));
        k(0.88, aprieta.con(tronco: sobre.tronco + 10), aguanta);
      case Gesto.ruedanJuntos:
        // Se van rodando los dos sin soltarse.
        coge(0.14, 0.82, const [_Agarre(_Parte.manoD, _Blanco.higado)]);
        k(0.20, _porEncimaP.con(tronco: 56).en(-0.02), _bocaAbajoP.en(0.14), curva: Curves.easeIn);
        k(0.38, _porLaEspaldaP.con(y: 0.30, tronco: 50).en(0.06), _tortugaP.con(y: 0.24).en(0.18));
        cae(0.38, 0.3);
        k(0.56, _lonaP.con(mD: 122, rD: 60).en(0.18), _caeEncimaP.con(tronco: 74).en(0.02), curva: Curves.easeInOut);
        cae(0.56, 0.3, q);
        k(0.72, _porLaEspaldaP.con(y: 0.34, tronco: 48).en(0.00), _tortugaP.con(y: 0.22).en(0.12));
        ruido(0.56, Sfx.whoosh);
      case Gesto.piernasEnredadas:
        // Sentados los dos, cada uno con la pierna del otro.
        final _Postura uno = _sentadoP.con(tronco: -28, cabeza: 30, hD: 64, cD: 86, hT: 50, cT: 74, mD: 104, rD: 64, mT: 84, rT: 92);
        coge(0.22, 0.84, const [_Agarre(_Parte.manoD, _Blanco.muslo)]);
        k(0.22, uno.en(-0.20), uno.en(0.22, -1), curva: Curves.easeIn);
        k(0.40, uno.con(tronco: 4, hD: 80, cD: 76).en(-0.16), uno.con(tronco: -44).en(0.24, -1));
        k(0.58, uno.con(tronco: -42).en(-0.22), uno.con(tronco: 2, hD: 80, cD: 76).en(0.18, -1));
        k(0.76, uno.con(tronco: -6, mD: 118, rD: 46).en(-0.18), uno.con(tronco: -30).en(0.22, -1));
      case Gesto.pesaEncima:
        final double peso = sobre.y ?? sobre.alto;
        final _Postura pesa = sobre.con(y: max(peso - 0.04, 0.10), tronco: sobre.tronco + 18);
        final _Postura empuja = abajo.con(hD: 112, cD: 116, hT: 100, cT: 104);
        k(0.20, pesa, empuja);
        k(0.38, sobre.con(y: peso + 0.04), empuja.con(hD: 126, cD: 130, mD: 140), curva: Curves.easeOut);
        k(0.54, pesa.con(tronco: sobre.tronco + 26), empuja.con(hD: 96, cD: 150), curva: Curves.easeIn);
        k(0.70, sobre.con(y: peso + 0.02), empuja.con(mD: 120, rD: 40), curva: Curves.easeOut);
        k(0.86, pesa, empuja.con(hD: 100, cD: 140));
        ruido(0.54, Sfx.whoosh);
      case Gesto.leSujetaElBrazo:
        // El de abajo le coge la muñeca y no se la suelta.
        coge(0.18, 0.86, _delOtro(const [_Agarre(_Parte.manoD, _Blanco.munecaD), _Agarre(_Parte.manoT, _Blanco.antebrazoD)]));
        final _Postura tira = sobre.con(hD: 68, cD: 72);
        final _Postura sujeta = abajo.con(hD: 126, cD: 150, hT: 116, cT: 140, cabeza: 34);
        k(0.20, tira, sujeta);
        k(0.38, tira.con(tronco: sobre.tronco - 20, hD: 96, cD: 130), sujeta.con(hD: 140, cD: 160), curva: Curves.easeOut);
        k(0.54, tira.con(tronco: sobre.tronco + 10), sujeta);
        k(0.72, tira.con(tronco: sobre.tronco - 24, hD: 104, cD: 140), sujeta.con(hD: 146, cD: 166), curva: Curves.easeOut);
        k(0.88, tira, sujeta);
        ruido(0.38, Sfx.whoosh);
      case Gesto.manoDesdeArriba:
        // Arma la mano, la baja abierta y el de abajo se tapa.
        final _Postura armada = sobre.con(tronco: sobre.tronco - 14, hT: 168, cT: 214);
        final _Postura baja = sobre.con(tronco: sobre.tronco + 14, hT: 44, cT: 26);
        final _Postura tapado = abajo.con(hD: 134, cD: 196, hT: 128, cT: 204, cabeza: 36);
        k(0.20, armada, tapado);
        k(0.36, baja, tapado.con(cabeza: 24), curva: Curves.easeIn);
        ruido(0.36, Sfx.punch);
        k(0.52, armada, tapado);
        k(0.68, baja.con(hT: 56, cT: 40), tapado.con(cabeza: 24), curva: Curves.easeIn);
        ruido(0.68, Sfx.punch);
        k(0.86, sobre, tapado);
      case Gesto.manoDesdeAbajo:
        final _Postura sube = abajo.con(hD: 112, cD: 104, hT: 96, cT: 150);
        k(0.22, sobre, sube.con(hD: 150, cD: 190));
        k(0.46, sobre.con(tronco: sobre.tronco - 18, cabeza: -30), sube, curva: Curves.easeIn);
        ruido(0.46, Sfx.punch);
        k(0.64, sobre.con(hD: 90, cD: 150, hT: 84, cT: 156), sube.con(hD: 138, cD: 180));
        k(0.84, sobre, sube.con(hD: 126, cD: 130));
      case Gesto.miraAlArbitro:
        // Levanta la cabeza y la mano: el árbitro, agachado, lo mira.
        arbitroEn(_rodillaP.con(tronco: 34, cabeza: 16), 0.72);
        final _Postura mira = abajo.con(cabeza: 56, hD: 168, cD: 182);
        k(0.26, sobre, mira);
        k(0.50, sobre.con(cabeza: sobre.cabeza - 26), mira.con(hD: 160, cD: 176));
        k(0.70, sobre, mira);
        k(0.86, sobre, abajo);
    }

    abrazando = false;
    arbitro = arbitroDeAntes;
    final FightState? quedan = g.en;
    if (quedan != null) {
      sitio = _Sitio.suelo;
      posicion(quedan);
      arriba = g.quedaDebajo ? o : q;
    } else if (!g.acaba && !g.enSuelo) {
      sitio = _Sitio.pie;
    }
    // Los que acaban dejan al otro tocado: lo que sigue lo pone el final.
    if (!g.acaba) clave(ini + d, neutro());
    plano(ini + d);
    if (quedan != null) apoyar(ini + d * 0.96, s.fin.toDouble());
  }

  /// Quien actúa debajo y el otro encima, en guardia, en el marco del que actúa.
  (_Postura, _Postura) _abajoYEncima() {
    final _Par p = _enElSuelo(FightState.groundGuard, 0);
    return (p.$2.espejo(), p.$1.espejo());
  }
}

/// El arco y flecha: por detrás, una mano en el cuello del kimono y la otra en
/// el pantalón, y se estira hacia atrás.
final _Llave _llaveArco = _Llave(
    (_sentadoP.con(tronco: -24, cabeza: 10, hD: 80, cD: 100, hT: 50, cT: 70, mD: 108, rD: 50).en(-0.08), _atrapadoP.en(0.22)),
    (_sentadoP.con(tronco: -70, cabeza: 26, hD: 112, cD: 124, hT: 40, cT: 130, mD: 124, rD: 84, mT: 92, rT: 92).en(-0.10),
        _atrapado2P.con(tronco: -44, cabeza: -44, mD: 150, rD: 96, mT: 70, rT: 40).en(0.16)),
    _Capas.receptorDelante,
    _Junta.cuello,
    const [_Agarre(_Parte.manoD, _Blanco.garganta, encima: false), _Agarre(_Parte.manoT, _Blanco.muslo)]);

/// La de la solapa por detrás de la nuca: los dos brazos al cuello y espera.
final _Llave _llaveNuca = _Llave(
    (_estrangulaP.con(hD: 84, cD: -80, hT: 130, cT: -96).en(0.10), _atrapadoP.en(0.24)),
    (_estrangulaP.con(tronco: -30, cabeza: 30, hD: 92, cD: -96, hT: 120, cT: -120).en(0.06), _atrapado2P.con(cabeza: -36).en(0.22)),
    _Capas.receptorDelante,
    _Junta.cuello,
    const [_Agarre(_Parte.manoD, _Blanco.garganta, encima: false), _Agarre(_Parte.manoT, _Blanco.nuca)]);

/// La llave de rodilla: cruzado a la pierna, la abraza y estira el cuerpo.
final _Llave _llaveRodilla = _Llave(
    (_sentadoP.con(tronco: -40, hD: 80, cD: 110, hT: 70, cT: 120, mD: 110, rD: 40).en(-0.14),
        _lonaP.con(mD: 108, rD: 102, mT: 60, rT: 10).en(0.36, -1)),
    (_lonaP.con(y: 0.09, tronco: -88, cabeza: 30, hD: 96, cD: 150, hT: 84, cT: 160, mD: 118, rD: 50, mT: 96, rT: 30).en(-0.14),
        _lonaP.con(tronco: -96, cabeza: 34, hD: 130, cD: 100, mD: 126, rD: 124, mT: 70, rT: 0).en(0.36, -1)),
    _Capas.normal,
    _Junta.codo,
    const [_Agarre(_Parte.manoD, _Blanco.muslo), _Agarre(_Parte.manoT, _Blanco.muslo, encima: false)]);
