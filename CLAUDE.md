# DOCUMENTO DE TRASPASO — BeStar MMA, antes MMA Manager (Flutter/Dart)
*Actualizado: noviembre de 2026*

---

## 1. OBJETIVO DEL PROYECTO

Juego móvil Android de gestión de carrera MMA, desarrollado en **Flutter/Dart**. El jugador crea un luchador, gestiona su carrera desde amateur hasta campeón mundial, firmando contratos, entrenando, peleando y manejando patrocinadores, agentes y su propio gimnasio.

**Repositorio local:** `C:/Users/JUANM/OneDrive/Documentos/GitHub/MMALife/mma_manager/lib/`

---

## 2. ARCHIVOS DEL PROYECTO

### 📌 EL REGISTRO DE VERDAD ESTÁ EN `DATABASE_AUDIT.md`
Este documento describe la arquitectura y las convenciones. Todo lo medido
—auditoría de la base, calibración del motor contra medias reales de UFC,
sistema de fin de carrera, economía, progresión— está en `DATABASE_AUDIT.md`.
**Leerlo antes de tocar nada.**

| Archivo | Qué hay |
|---------|---------|
| `lib/main.dart` | Arranque, `AdService`, menú, creación, `FightScreen`, Ajustes |
| `lib/home_screen.dart` | `_HomeScreenState`: estado de la carrera, acciones, pesaje, cierre de peleas |
| `lib/judges.dart` | Jueces con criterio propio, puntuación por Reglas Unificadas, faltas y `Veredicto` |
| `lib/salon_de_la_fama.dart`, `lib/salon_de_la_fama_screen.dart`, `lib/career_legacy.dart` | El salón de la fama: al retirarse, la ficha entera de la carrera (`DetalleDeCarrera.de`: peleas, ligas, cinturones, estadísticas, rivales, premios, dinero de `Manager.cuentasDeLaCarrera`, historia) se guarda aparte de la partida; la lista (trofeo del menú), la ficha de cada carrera y las secciones plegables que también usa la pantalla de la retirada |
| `lib/pospelea.dart`, `lib/widgets/pospelea_ui.dart`, `lib/home/resultado.dart` | El centro de pospelea: el resultado oficial con tres pestañas (Resumen, Datos, Asaltos). Lo bueno y lo malo sale de lo que pasó (`analizarPelea`); el motor cuenta los golpes limpios por zona (`zonasDe`) y deja ver el asalto cortado (`asaltoSinTerminar`), pero solo cuenta: no decide nada. La nota, la entrevista y los momentos siguen en Resumen |
| `lib/home/prepelea.dart`, `lib/widgets/prepelea_ui.dart` | El centro de prepelea: todo lo de la pelea firmada en una pantalla con tres pestañas (Rival, Tu plan, La noche). Se abre desde el cartel del Inicio y desde el campamento (`Key('detallesDelCamp')`); el cartel sube y las pestañas se quedan fijas. El plan, el campamento fuera, el equipo del campamento, los expertos, la rivalidad, la noche, el vídeo del rival y la rueda de prensa viven aquí y ya no en el panel del campamento; el estudio completo del rival, con anuncio, queda abierto hasta la pelea (`_fichaDelRivalVista`). Los textos del cartel salen de `_textosDelCartel`, el mismo para el Inicio y el centro |
| `lib/desarrollo.dart`, `lib/home/desarrollo.dart`, `lib/widgets/desarrollo_ui.dart` | El centro de desarrollo: atributos (con lo que ha cambiado este mes) y habilidades pasivas, la evolución (media mes a mes, cambios en un año, nivel en cada pelea) y el potencial (la curva de la carrera, el informe del techo y el reloj de la retirada). Se abre desde la ficha del Peleador (`Key('entradaDesarrollo')`); nada de eso sigue en la ficha. Cada mes `Manager` apunta una foto del peleador (`fotosDelMes`, se guarda; diez años como mucho). La etapa sale de `Fighter.edadDelDeclive`, la misma edad a la que empieza `applyAgeDecline`. El techo solo se enseña con el informe firmado |
| `lib/premios.dart`, `lib/rueda_prensa.dart` | Gala anual, reinados y rueda de prensa: datos sin UI |
| `lib/home/*.dart` | `part`s de `home_screen`, cada uno una extensión de `_HomeScreenState`: `marco` (barras), `tab_inicio`, `tab_peleador`, `tab_gym`, `tab_ranking`, `tarjetas` (ofertas y decisiones), `movil` (apps del móvil), `resultado` |
| `lib/phone/phone_hub_screen.dart` | El móvil: `PhoneApp`, `PhoneHubScreen`, `phoneRoute`, barra de navegación (Atrás, Inicio, Guardar) |
| `lib/mensajes.dart`, `lib/phone/app_mensajes.dart`, `lib/variador.dart` | Los mensajes (quién escribe, cuándo, qué puedes contestar y su efecto, `Manager.responderMensaje`) y la app con aspecto de mensajería. El `Variador` no repite frases de un banco |
| `tool/bancos/`, `lib/mensajes_banco.dart`, `lib/prensa_banco.dart` | Los bancos de frases de mensajes y prensa en tres idiomas. **Texto nuevo de mensajes o noticias: en `tool/bancos/*.py`, luego `python tool/bancos/generar.py` y `python tool/traduccion/generar.py`.** Los `_banco.dart` son generados |
| `lib/phone/app_prensa.dart`, `lib/phone/estilo_apps.dart` | La app Prensa como app de noticias, y los colores de las apps que imitan a otras (mensajería, noticias, redes, vídeos: `VideoColors`) |
| `lib/videos.dart`, `lib/videos_banco.dart`, `tool/bancos/videos.py` | Tubo, la app de vídeos, sin UI: los canales (`kCanales`: MMARC y los creadores reales de `lib/creadores.dart`; los inventados se quitaron en diciembre de 2026 y `Tubo.fromJson` borra sus vídeos de las partidas de antes; cada creador sube como mucho `_topeAlMes`, menos que MMARC; cada uno titula, tuitea y rotula sus miniaturas a su manera: `v./x./c./m.<canal>` en `tool/bancos/videos.py`, que imitan cómo escribe de verdad sin copiar nada suyo; A Sobre Limpio solo sube cartas y openings, `kSoloLoSuyo`: siempre sus títulos, sus `m.` y su `d.`, y casi siempre la miniatura con el peleador dentro de una carta, `_Molde.carta`; en Redes opina de todo), los vídeos con sus visitas que crecen (`Video.visitasA`), los temas que anota `Manager` (sección "LOS VÍDEOS": tu pelea, tu previa, tu fichaje, las peleas del mundo) y el mes (`Tubo.mes`: análisis, listas, rankings, MMARC de cuatro a seis vídeos, las cuentas de cada canal). Se guarda en `SaveGame` (`tubo`); una partida de antes se siembra al abrir o al pasar el mes (`asegurarVideos`). Títulos, miniaturas, descripciones, comentarios, los tuits de MMARC y su columna, en el banco |
| `lib/phone/app_tubo.dart`, `lib/widgets/canal_ui.dart`, `assets/canales/` | La app Tubo (inicio con filtros y la estantería de MMARC, página del vídeo con capítulos y comentarios, página del canal) y sus piezas: `Miniatura`, `AvatarDeCanal`, `CabeceraDeCanal`, `PortadaDeMmarc`, `FotoDeMmarc`, `LogoTubo`. Las miniaturas (`lib/widgets/miniatura_ui.dart`): una foto de escena (`FotoDeEscena`) y peleadores recortados con contorno blanco (`assets/imagenes/recorte_N.webp` y `recortes_datos.dart`, de `tool/imagenes/recortes.py`; la flecha y el círculo van a su cabeza). Para que Tubo vaya fluido, nada de filtros, desenfoques ni capas en una miniatura: el color y el brillo de cada peleador vienen hechos (`brillo_N.webp`), el de la foto se aplica al dibujarla y las sombras son duras (`test/miniaturas_test.dart` lo vigila). Guardarlas como imagen con `toImageSync` se midió y costaba más; no volver a eso; la cara de MMARC, que sale de su cabecera y nunca se enseña a más de 64 puntos (`kLadoMaximoFotoMmarc`): nada la estira. MMARC también firma en Redes (`_buildFeedPostCard`) y en Prensa (`LogoDeMedio`, `FotoDeNoticia`, la firma) |
| `lib/widgets/imagenes_apps.dart`, `tool/imagenes/ia.py`, `tool/imagenes/elegir.py` | Las fotos de Tubo, Prensa y Redes: escenas de pelea (`Escena`, `FotoDeEscena`), caras de peleador y retratos de quien no pelea (`CaraDePersona`). Generadas en local con Stable Diffusion XL (`ia.py`, gratis, fuera del repositorio) y pasadas a `assets/imagenes/` en WebP con `elegir.py`, que también escribe `imagenes_cuentas.dart` (cuántas hay de cada una). A cada nombre, siempre la misma foto. Revisar cada tanda en grande y una a una: fuera las que tengan una marca real o un cuerpo mal hecho (`DESCARTADAS`). Pedir siempre un solo deportista (`DE_UNO`): con dos agarrados salen brazos de más. `--deportes` y `--escenas` rehacen solo esas |
| `lib/aspecto.dart` | El aspecto que eliges al crear tu peleador (piel, color de pelo, peinado, barba y tatuajes; página "Tu aspecto" de la creación, con `FiguraDeLuchador` de `resumen_animado.dart`). Se guarda en `Fighter.aspecto` y el resumen animado lo usa en vez del que sale del nombre (`AspectoElegido.registro`) |
| `lib/sparring_del_gimnasio.dart` | Los sparrings de pago de cada gimnasio: de su región (España, Asia, Latam, EE.UU., Canadá) y hasta donde llega su nivel; cada dos meses unos se van y llegan otros (`Manager.sparringsDePagoDelGimnasio`). Los compañeros de un gimnasio de fuera también se relevan (`_relevoEnElGimnasio`) |
| `lib/phone/perfil_redes.dart` | El perfil de un creador en Redes (sus publicaciones y el paso a su canal de Tubo). Los enlaces de los canales de Tubo llevan aquí: nada de enlaces a redes reales |
| `lib/pelea_rapida.dart` | Las peleas del mundo que no pasan por el motor: quién gana (nivel, estilo, cardio, edad, racha, mandíbula, óxido), cómo y en qué asalto. Todas las peleas de NPC rápidas pasan por aquí |
| `lib/noche.dart`, `lib/noche_screen.dart` | El evento de tu promotora con fecha y la noche pelea a pelea (programar, avanzar días, esquina de los tuyos, cuentas). En `Manager`, sección "LA NOCHE DEL EVENTO"; el tiempo de los negocios y el del gimnasio es el mismo (`avanzarDosDias`) |
| `lib/phone/apps_utiles.dart` | Piezas de las apps que imitan a las de verdad: tarjeta y movimientos del banco, calendario de la agenda, anillo e insignias de logros |
| `lib/phone/apps_de_oficio.dart`, `lib/imagen.dart` | Las apps de cada oficio: Imagen (peleador), Vídeo y Tu negocio (entrenador), Contactos (agente), Despacho (promotor), Diario, Cuentas y el acceso a otro oficio. Las usan el móvil del gimnasio (`_appsDeOficio` en `home/movil.dart`) y el de los negocios (`despues_screen.dart`). `imagen.dart`: canción de entrada y lo demás de la imagen del peleador |
| `lib/medios.dart`, `lib/prensa.dart`, `lib/widgets/prensa_ui.dart` | Medios y cuentas inventados de las redes; noticias al estilo de BeStar (crónica, previa, fichaje, breve) y su portada y página. La foto de cada noticia es una escena según el tipo (celebra, careo, firma...) que le toca a sus peleadores (`Noticia.quien`: primero el que gana); cada medio tiene su logo (`LogoDeMedio`) y quien firma, su cara (`FirmaDeNoticia`). En Redes, las personas salen con su cara, los medios con su logo y las promotoras con su escudo |
| `lib/theme/` | `app_theme.dart` (tokens, `OctagonBorder`, `AppTheme`), `promo_skin.dart` (colores por promotora), `app_transitions.dart` |
| `lib/widgets/kit.dart` | Componentes: `OctaCard`, `PanelCard`, `CtaButton`, `GhostButton`, `FilaLinea`, `TagChip`, `StatLine`, `DuelRow`, `FightPoster`, `TaleOfTheTape`, `SeccionPlegable` (capítulos plegables con resumen), `TarjetaDeOpcion` (elegir un camino: creación, retirada), `SelectorDeOpcion` y `MarcaDeEleccion` (elegir de una lista corta y el botón de radio de la casa), `fmtDinero`, `nombrePeso` |
| `lib/widgets/` | `anim.dart` (`Pressable`, `EntranceFade`), `glow_bar.dart`, `confetti_overlay.dart`, `sfx_hooks.dart`, `mma_fighter_card.dart` (`MmaColors` y el radar) |
| `lib/manager.dart` | Lógica de juego central |
| `lib/negociacion.dart`, `lib/mesa_negociacion.dart` | La mesa de negociación de contratos: términos, palanca, rondas y agente (sin UI), y su pantalla |
| `lib/comision.dart`, `lib/sede.dart`, `lib/mente.dart`, `lib/equipo.dart` | Realismo, sin UI: suspensiones médicas; ciudad de cada pelea, viaje y público; dudas tras un KO y confianza; compañeros de gimnasio. Se enganchan en `Manager` (secciones con el mismo nombre) |
| `lib/lesion_pelea.dart`, `lib/estadisticas.dart`, `lib/grand_prix.dart`, `lib/reality.dart`, `lib/boxeo.dart`, `lib/nacionalidad.dart` | Segunda tanda de realismo, sin UI: lesiones en la jaula, estadísticas oficiales, el torneo de la PFC y Rizen, el reality de la UFA, el cruce al boxeo y la nacionalidad. También en `Manager`: elegir rival, superpeleas, volver de la retirada y el cara a cara |
| `lib/reglas.dart`, `lib/plan_de_pelea.dart`, `lib/favoritos.dart`, `lib/libra_por_libra.dart`, `lib/entrenador.dart`, `lib/nacional.dart`, `lib/elegir_pupilo_screen.dart` | Tercera tanda: reglas de cada promotora, plan de pelea del campamento, favorito, libra por libra, carrera de entrenador (con su pantalla) y campeonato nacional (retirado: ya no se invita; solo acaba el de una partida a medias). La carrera de entrenador es uno de los cuatro modos de la creación de carrera en `main.dart`, sin desbloquear (peleador, entrenador, promotor y mánager). En `Manager` también: puja entre promotoras, cirugía y escándalos |
| `lib/esquina.dart`, `lib/objetivos.dart`, `lib/deberes.dart` | Para los dos modos: el minuto de descanso entre asaltos (lo aplica la pantalla de la pelea), los objetivos de cada temporada y los deberes que deja cada pelea. En `Manager`, sección "Objetivos de la temporada" |
| `lib/llegada.dart`, `lib/records.dart`, `lib/mentores.dart` | También para los dos modos: cómo llegas a la pelea según la fatiga, el libro de récords de cada promotora, las leyendas de visita y apadrinar a una promesa (que luego puede ser tu primer pupilo) |
| `lib/informe.dart`, `lib/actuacion.dart`, `lib/widgets/informe_rival.dart` | El informe del rival (cómo gana y pierde, forma, choque de estilos) y la nota de cada actuación con el tirón con el público y la taquilla |
| `lib/cuerpo.dart`, `lib/campamento_de_elite.dart` | En qué se gasta el dinero quien ya lo tiene: el servicio médico (al mes, rinde con la continuidad; frena el declive de la edad y lo que deja cada nocaut), los tratamientos (con baja, cada vez más caros y con tope) y el presupuesto del campamento de cada pelea (parte de la bolsa; forma de la noche, estudio y llegada). En `Manager`, secciones "CUIDAR EL CUERPO" y "EL PRESUPUESTO DEL CAMPAMENTO"; la clínica del móvil y la tarjeta de la pelea. Las bolsas de las promotoras pequeñas siguen a las reales (`lib/league.dart`) |
| `lib/patrimonio.dart`, `lib/home/app_patrimonio.dart` | Más usos del dinero, cada uno con efecto: tu casa (de alquiler a mansión: descanso, calma en casa, coste de vida sin alquiler, mantenimiento al mes, se vende al 85%), sauna, cámara hiperbárica y jaula en casa, la casa de tus padres, el viaje en pareja y el fondo de tus hijos, la fundación (una donación de cada tamaño al año) y el documental (se paga antes y devuelve según tus seguidores). La lista de los más ricos del MMA (`Manager.listaDeLosMasRicos`, `patrimonioNeto`). En `Manager`, sección "PATRIMONIO"; la app Patrimonio del móvil |
| `lib/tu_gimnasio.dart`, `lib/home/tu_gimnasio.dart`, `lib/widgets/tu_gimnasio_ui.dart` | El atractivo de tu gimnasio propio (0-100): el local (nivel, instalaciones, técnicos) y tú (nivel, liga, ranking, récord). De él salen cuántos entrenan contigo (2-10), su nivel, las estrellas de su sparring (gratis) y de dónde vienen. En `Manager`, sección "TU GIMNASIO ATRAE GENTE": se pone al día cada mes y al mejorar el local (`_renovarTuGimnasio`); tus hijos peleadores entrenan siempre en casa. Solo peleando: entrenando manda el establo. El centro de tu gimnasio (pestañas Gente, Local y Técnicos, como el de prepelea) se abre desde su tarjeta en la pestaña Gimnasio (`Key('tuAcademia')`); con gimnasio propio, quién entrena contigo solo está ahí |
| `lib/merito.dart` | El cartel con el que llegas a una promotora: cinturones, récord, nivel y techo dan crédito en la escalera de rivales sin ranking (`Manager.creditoDeLlegada`) |
| `lib/establo.dart`, `lib/home/tab_establo.dart`, `lib/widgets/selector_de_rol.dart` | El modo entrenador desde tu lado: el calendario del establo (peleas con fecha, esquina tuya o de tu ayudante, tu 10%), la pestaña ESTABLO y el selector de rol de la barra superior (gimnasio, resumen, mesa, promotora, agencia) |
| `lib/entrenador_pro.dart` | El oficio de entrenador a fondo: cuerpo técnico, normas, química del vestuario, sparring de equipo, plan por rival, peso, campamento y sparring del establo, BJJ, cancelar y retirada. El agente (cláusulas, relaciones, plan de carrera, crisis...) va en `lib/agencia_pro.dart`; el promotor (semana de pelea, entradas, programa de salud, interinos, plataforma...), en `lib/promotora_pro.dart` |
| `lib/techo_vivo.dart` | **Tu techo, sin sorteo** (el dueño: «nada de suerte»): toda carrera sale igual (`Fighter.empezarCarrera`: talento, techo, cuerpo y base fijos; los apodos con premio aparte) y con 8 peleas y 80 sesiones se calcula de `cuentasDelTecho` (primeras peleas, cinturones, edad, lo que entrenas, disciplina, gimnasio, juego completo, cuidado y nivel) más lo que hayan movido las decisiones; de ahí salen también el talento y el cuerpo. Después lo mueven las grandes noches, cada año de trabajo y romperlo finalizando (suma fija, sin dados). Nada nuevo del jugador puede depender de la suerte. **Es secreto: la pantalla no enseña el desglose** (`cuentasDelTecho` es para las pruebas). Viviendo de otro deporte se mira lo suyo (habilidades de `Disciplina.cuenta`, `nivelEn`, edades) y sus noches y finales lo mueven (`_lasNochesDelTapiz`, `romperElTecho`) |
| `lib/techo.dart` | El techo de los demás se estima: un rango que se estrecha al ojearles, tenerles en el establo o entrenarles. Nunca enseñar `potentialCap` de otro peleador sin pasar por `Manager.techoDe` |
| `lib/mensajes.dart`, `lib/hitos.dart`, `lib/cartelera.dart` | Inmersión: los mensajes del móvil (app Mensajes), tu historia (línea del tiempo en la ficha) y la cartelera (nombre de la noche y sitio en el cartel) |
| `lib/vida.dart`, `lib/entrevista.dart` | La vida fuera de la jaula (pareja, boda, hijos, tensión en casa), vivas de lo que vivas (`Manager._tickVida`, también en los negocios): casi toda carrera tiene que poder casarse y tener hijos, y se mide con `tool/sim/historias_sim_test.dart` (línea VIDA) y la entrevista en la jaula tras cada victoria. Al cumplir 18, un hijo puede hacerse peleador (`Manager.tuHijoSeHacePeleador`): nace abajo con 0-0 y puedes ser su entrenador (`entrenarATuHijo`; si ya entrenas, entra en tu establo). El entrenador de cero también tiene un hijo que crece (`_familiaDelEntrenador`); tus hijos salen los primeros al elegir pupilo |
| `lib/campamento.dart`, `lib/pronostico.dart`, `lib/momentos.dart` | El campamento fuera (Tailandia, Daguestán, Brasil, altura), el pronóstico de los expertos y los momentos clave del resultado (con su `TipoDeMomento`, para el resumen animado de `lib/widgets/resumen_animado.dart`: luchadores con esqueleto y un guion de posturas por tipo; una postura nueva es un `_Postura` con sus ángulos, y un momento nuevo, un `_Guion` con claves, golpes, planos y rótulo. El final va con `arma` (`armaDelFinal`): cada llave y cada golpe tiene su guion; el anillo de la llave sale de `_Guion.junta` y `apuro`. Las claves no se pintan tal cual: `_Movimiento` les pone muelles, pasos con los pies clavados y el tirón de cada golpe; el aspecto de cada luchador sale de su nombre, `_Aspecto.de`; se ve como una retransmisión con la marca: placas, rótulo, pabellón y la cortinilla entre momentos; los luchadores, ilustrados como un cartel: cada capa una forma con contorno variable, sombra fundida y luz de contra, `_capa`; la cabeza, un perfil con pelo de mechones, `_cabeza`; los golpes llegan a lo que tocan con `_Toque.llevar` y cada llave coge lo suyo con su lista de `_Agarre`). Para que vaya fluido: lo que no se mueve (pabellón, lona y reja) es una imagen por tamaño de pantalla (`_Escena.prepararLoQuieto`, desde `prepararElFondo`) y el movimiento de cada momento se calcula en otro hilo antes de abrirlo (`ResumenAnimado.prepararElMovimiento`, desde el resultado); no volver a pintar esas capas como vectores en cada fotograma. |
| `lib/kickboxing.dart` | El cruce al kickboxing (la tubería del boxeo con `ScheduledFight.kick` y `FightEngine.kick`: tres asaltos, con patadas, récord aparte). Los retos de la semana se quitaron (diciembre de 2026): no reintroducirlos |
| `lib/metas_de_negocio.dart` | Las metas del promotor y del agente (`SegundaVida.logros`, se cobran solas con `Manager.revisarLasMetas`) y el valor de vender la promotora o la agencia (`venderPromotora`, `venderAgencia`; queda en `SegundaVida.legado`) |
| `lib/entrenadores_rivales.dart` | La esquina de cada peleador del mundo (élite en las grandes) y los duelos de entrenadores. En `Manager`: la noche después de la pelea y la pared del gimnasio |
| `lib/huevos.dart` | Huevos de Pascua: apodos y nombres con premio, inocentadas y logros secretos (enganches marcados con "Huevo de Pascua") |
| `lib/realismo.dart`, `lib/phone/apps_realismo.dart` | Veinte más de realismo, sin UI y sus paneles: estatura, envergadura y guardia (salen del nombre; en el pesaje, el cara a cara y el mundo), pelear lesionado a escondidas, el peso con memoria por promotora (castigos que suben; solo el quinto rescinde), la ropa de la UFA y la PFC, el idioma; el cruce de dos del establo, el amateur, becas, marca del gimnasio y visados; asociación y huelga, piratería, ranking que votan los periodistas, la estelar que se cae y el acuerdo de ropa; agencias rivales que tientan, licencia por país, ley de protección, tu agenda y la retirada del cliente. En `Manager`, sección "VEINTE MÁS DE REALISMO"; los paneles van en Imagen, Tu negocio, Despacho y Contactos |
| `lib/firma.dart`, `lib/estudio.dart`, `lib/escenario.dart` | Para los dos modos, sin UI: el golpe de firma (con qué acabas las peleas), los rivales que te estudian (lo previsible se paga) y los nervios de las grandes noches (rodaje) |
| `lib/clausulas.dart`, `lib/grappling.dart`, `lib/base.dart`, `lib/equipo_tecnico.dart`, `lib/nemesis.dart` | Las cláusulas de los patrocinios, los torneos de grappling, mudarse de base (impuestos, coste de vida, público), el carácter y la lealtad del equipo técnico, y las rivalidades con calor (némesis; entre gimnasios entrenando) |
| `lib/cinturones.dart` | Los títulos de todos los pesos entre peleadores del mundo, sin UI: quién opta, cuándo se pelea y cómo quedan los puestos. En `Manager`, sección "LOS CINTURONES DE LOS OTROS PESOS" (`_mesDeLosCinturones`, también en los negocios) |
| `lib/persona.dart`, `lib/catalogo.dart` | Quién es quién, sin UI: el número de cada persona (`Fighter.id`, `Manager.persona`, `idDe`), que no cambia al renombrar, y las claves de gimnasios, técnicos, agentes y esquinas (lo que se guarda, no su puesto en la lista). El nombre sigue siendo único en la partida; al cargar o renombrar, `renombrarTodo` cambia la partida entera. Lo nuevo, por número |
| `lib/archivo.dart`, `lib/memoria.dart` | La memoria del mundo: cada hecho con fecha, protagonistas (por número), causa e importancia, y una ficha de quien ya no está. Se apunta con `Manager.recordar(...)` y se lee con `archivo.de`, `entre` y `porQue`. Aparte de la partida (`mma_manager_archivo_v1`), que guarda hasta qué hecho llega. Quién entra y sale de tu equipo se ve solo (`mirarTuGente`) |
| `lib/caracter.dart`, `lib/relaciones.dart` | Veinte rasgos por persona (salen de su número y de lo vivido; no se guardan), sus metas y lo que cada uno siente por otro, calculado del archivo. Donde ya había una cifra (lealtad del equipo, calor de una rivalidad), manda ella |
| `lib/historias.dart`, `lib/historias_escenas.dart` | Historias por etapas que nacen de un hecho: las reglas y los topes, el reencuentro (en `Manager`, sección "LAS HISTORIAS") y las diez escenas (te llaman para entrenar, el compañero en mala racha, el préstamo, la revancha...). Una nueva: su `TipoDeHistoria`, quién encaja (`candidatoPara`), la primera etapa y la de después según lo que hiciste (`Historia.datos`) y lo que pasó en el mundo; y `tool/sim/historias_sim_test.dart` para ver cada cuánto sale. Un suceso que llega con otro sin contestar espera su turno (`pendingEvent`) |
| `lib/de_sparring.dart` | Ir de sparring con otro: unos días sin entrenar lo tuyo, y cada sesión a tope (se aprende el doble, cansa y puede lesionar) o con cabeza. Empieza con `Manager.irDeSparring` (un campamento, un antiguo rival); cualquier otro avance lo acaba. El panel, `_panelDeSparring` en `home/tab_inicio.dart`. Lo que da un suceso va a una habilidad concreta (`Fighter.moverUnaHabilidad`), nunca al atributo: el atributo sale de las habilidades y se recalcula; tres al año como mucho (`kMejorasDeSucesosAlAno`) |
| `lib/tecnico.dart`, `lib/tecnicos_de_la_partida.dart`, `lib/oferta_al_tecnico.dart`, `lib/oferta_giros.dart`, `lib/oferta_frases.dart`, `lib/tecnicos_despues.dart`, `lib/tecnico_screen.dart` | Quien te entrena, como persona, y cuando se lo quieren llevar. `tecnico.dart`: quién es (pasado, lo que lleva encima, cómo habla, lo que enseña y lo que suena). `oferta_al_tecnico.dart`: las reglas (por qué se iría, adónde, qué le convence, `inclinacion` y `decide`); sin causa no hay oferta, y subirle el sueldo ayuda pero nunca lo asegura. `oferta_giros.dart`: lo que se tuerce entremedias. `tecnicos_despues.dart`: las escenas del día a día y lo que vuelve años después. `tecnicos_de_la_partida.dart`: todo ello en `Manager` (`tecnicos`, se guarda), los tres modos y quién llega. La pantalla no enseña probabilidades ni capítulos: la conversación sale frase a frase. Mientras `elEquipoTeEspera`, nada salta días. La clave de un entrenador es `entrenador.3`: **no es la persona número 3**. **Lo que cobra cada uno sale siempre de `Manager.pagaDe` y `textoDeLaPaga`** (y las sumas, de `costeDeTuGimnasio`, `costeDeTuEquipo` y `pagaDeTuEsquina`), nunca de la lista: ahí no está la subida. La esquina cobra por pelea; los demás, al mes. Los entrenadores son hombres (petición del dueño). Una cosa nueva: su `Motivo`, `Gesto`, giro, escena o eco, y sus frases; luego `tool/sim/tecnicos_sim_test.dart` para ver cada cuánto sale |
| `lib/cercanos.dart`, `lib/cercanos_nombres.dart`, `lib/tu_gente.dart`, `lib/tu_tiempo.dart`, `lib/reputaciones.dart`, `lib/mi_vida_screen.dart` | Tu vida fuera, en los cuatro oficios (app Mi vida, `Manager.casa`, se guarda). Los tuyos son personas: clave, edad, oficio, carácter (de su semilla), salud y lo cerca que estáis; envejecen y se mueren. Tu pareja y tus hijos los manda `vida.dart`; aquí solo se reflejan. Las catorce tardes del mes: lo que cogen el campamento, las marcas, los hijos y los negocios, y el resto se reparte (tú, tu representante o en casa). El reparto de siempre no mueve nada más que lo cerca que estáis. Cómo te ven, por contexto y con el porqué; `empujonDe` inclina hasta un 8 % lo que te ofrecen y solo cuenta tus gestos (lo demás ya cuenta en cada oferta). Lo que decides te va haciendo (`asi`, `casa.manera`) |
| `lib/historias_de_casa.dart` | Las dieciséis decisiones de película (`part` de `historias_escenas.dart`): el hospital la semana de la pelea, el amigo que te vende, la coartada, la promesa, el secreto... Ninguna es la buena evidente, lo que se gana y se pierde está en sitios distintos y parte llega meses o años después. Quien te falla tenía un motivo a la vista. Lo de tu peleador (moral, fatiga, habilidades), con `_deja`, que no lo aplica si no peleas tú. Las etapas ya decididas se guardan en `Historia.datos`. Con solo tus negocios salen al pasar el mes (`ensenarDecision`). Ni sustancias ni apuestas, y nadie real en una traición |
| `lib/historias_del_oficio.dart`, `lib/historias_del_camino.dart` | Las 54 decisiones que te hacen mejor o peor: tu gimnasio cierra o te estancas en él, el rodaje, el divorcio, la mano rota, un trabajo fijo, el mentor que olvida... Quién encaja, `_candidatoDelOficio`. Casi todas, una vez por carrera (`cada: kUnaVez`). **Lo que dice la frase, pasa**: si uno se lesiona, falta; si se paga cada mes, se paga cada mes; si te vas, no estás. `test/historias_del_oficio_test.dart` las recorre enteras y falla si una opción no cambia nada |
| `lib/historias_de_la_carrera.dart`, `lib/historias_de_la_carrera_dos.dart` | Las 50 decisiones que mandó el dueño (diciembre de 2026): 41 historias nuevas y el resto, terceras opciones en las que ya había. **Cada una sale solo en su situación** (`_candidatoDeLaCarrera`: la rodilla rota, de aspirante con el título firmado; el joven que te reta, de campeón con 33 o más), casi todas siguen meses o años después y unas llevan a otras. Las de un momento raro (`TipoDeHistoria.deUnMomento`) van delante cuando toca. La del rival lesionado sale en plena pelea (`FightEngine.pedirQueLoParen` e `irAPorLaLesion`, preguntado en `FightScreen`). Nunca se dice en el botón lo que vas a ganar o perder. `test/apoyo/decisiones.dart` lee cada frase y mira que la partida la cumpla (`loQueNoSeCumple`): **una frase nueva que promete algo, con su comprobación ahí**. Al retirarte, `comoTeRecuerdan` separa el cinturón del cariño |
| `lib/historias_que_vuelven.dart` | Lo que decidiste hace años y vuelve: diez historias que solo salen si hiciste aquello (`Manager.dejarHuella` y `huellaDe`, con su mes): coger el sobre o denunciarlo, echar a alguien, aprender a luchar, dar un portazo, cambiar de bandera... Una nueva: su huella en la decisión de antes, su candidato y su escena. Y la letra pequeña, un contrato que no se conoce hasta firmarlo. Una pelea prometida (`prometerPelea`) llega siempre: es la próxima oferta, y nada la pisa. Los botones de una decisión van iguales y en orden variable (`RandomEvent.orden`) |
| `lib/consecuencias.dart` | Lo que deja cada decisión, y que la partida respeta en todas partes (`Manager.consecuencias`, se guarda): gimnasios cerrados, vetados o a horas de tu casa (`sePuedeEntrenarEn`), compañeros que se van o están de baja (`quedaDeBaja`), pagos al mes, tu techo (`moverTecho`, con tope al año y en la carrera), tu ritmo (`cambiarElRitmo`), días sin entrenar (`parar`: retrasa la pelea o enfría las ofertas) y llegar peor a las peleas (`pelearPeor`). Quedarte sin gimnasio nunca acaba la partida: te vas a otro |
| `lib/fuera_de_casa.dart`, `lib/historias_de_las_montanas.dart` | Medio año en las montañas: otro gimnasio (`kEscuelaDeLasMontanas`), otra gente y otro maestro, sin equipo, sin peleas ni ofertas y con nueve escenas propias. Lo de aquí espera (`cabeHoy`), y al volver te esperan los tuyos menos uno. Solo sale sin nada a medias (`puedesIrteLejos`) |
| `lib/realismo_config.dart`, `lib/realismo_de_la_partida.dart`, `lib/realismo_guardado.dart`, `lib/realismo_screen.dart` | El realismo que eliges, al crear la partida y en Ajustes: cuatro perfiles o cada `Sistema` por separado (activo, profundidad, gestión y avisos; `kDependencias` dice qué arrastra) y configuraciones tuyas con nombre. **Un sistema pregunta con `modoDe`** (apagado, automático, simplificado, completo) y no mira nada más: apagar no borra y automático decide como tú y lo cuenta en el buzón. Ningún perfil da ventaja (`tool/sim/perfiles_test.dart`). Lo que la da (lesiones, economía, carrera larga) va en `OpcionesDePartida`. Plan en `PLAN_REALISMO.md`, requisitos en `SEGUIMIENTO_REALISMO.md` |
| `lib/metas_de_la_gente.dart`, `lib/historias_de_metas.dart` | Lo que quiere la gente de tu entorno (`kLoQueQuiere`) y lo que hace por ello: una cosa cada tres meses como mucho (`daElPaso`: cambia de gimnasio, ficha fuera, ayuda a un chico, coge un trabajo, te nombra). Lo que sabes de cada uno sale de la confianza (`loQueSeVeDe`, en Tus compañeros); nunca enseñar `metaDe` sin pasar por `sabesLoQueQuiere`. Cuatro decisiones cuando choca con lo tuyo |
| `lib/gimnasios_del_mundo.dart`, `lib/gimnasios_de_la_partida.dart`, `lib/gimnasios_screen.dart`, `lib/opiniones.dart` | Los gimnasios como sitios con dueño, cuentas, gente e historia (`Manager.gimnasios`): se llenan, se vacían, cierran y abren por algo que queda en el archivo, y quién hereda la escuela de quién. `opiniones.dart`: lo que cada uno cree que puede ser un peleador; se equivocan y no coinciden |
| `lib/representantes.dart`, `lib/representantes_de_la_partida.dart`, `lib/representantes_screen.dart` | Las oficinas de representantes: a quién llevan, cuánto caso te hacen, conflictos de interés, la mesa y lo que prometen. Los siete de `agent.dart` siguen con su clave |
| `lib/promotoras_del_mundo.dart`, `lib/promotoras_de_la_partida.dart`, `lib/promotoras_screen.dart` | Las promotoras por dentro: dueño, estrategia, caja, con quién se llevan y lo que recuerdan de ti; cierran, se venden o se juntan con causa. Las plazas de una liga cerrada pasan a otra de su mismo escalón (`esLigaDeEntrada`, que mira el prestigio de fábrica y no el de hoy): si no, el mundo se encoge |
| `lib/aficion.dart`, `lib/aficion_de_la_partida.dart`, `lib/aficion_screen.dart` | La afición: fidelidad aparte de seguidores, a quién gustas y por qué, las peñas con sus piques y su memoria, y los rumores (los creadores reales no difunden falsos) |
| `lib/economia.dart`, `lib/economia_de_la_partida.dart`, `lib/bolsillo_screen.dart` | Tu bolsillo: tren de vida que cuesta soltar, deudas con nombre y plazos, coche, negocios con otros y quién te lleva los papeles. El rescate por deuda sigue igual |
| `lib/oficios.dart`, `lib/oficios_de_la_partida.dart`, `lib/oficios_screen.dart` | Después de pelear: lo que te llevas a cada oficio y lo que no, trabajar para otro, levantar una promotora cerrada. Haber sido campeón abre puertas, no enseña |
| `lib/vitrina.dart`, `lib/legado.dart`, `lib/eternos.dart`, `lib/eras.dart`, `lib/pelicula.dart`, `lib/historia_de_la_partida.dart`, `lib/historia_escenas.dart`, `lib/vitrina_screen.dart`, `lib/historia_del_mma_screen.dart`, `lib/widgets/cinturon_ui.dart` | La historia, sacada del archivo y sin inventar nada: una ficha por cinturón con sus noches; nivel, fama, legado, respeto y taquilla por separado; los Eternos (el muro del mundo, que no es tu salón de la fama; empieza vacío); épocas, escuelas, crónica y tu carrera como película |
| `lib/idas_y_vueltas.dart`, `lib/que_fue_de.dart`, `lib/reportajes.dart`, `lib/phone/reportaje_ui.dart`, `lib/agenda.dart` | El mundo que va y viene: cambios de peso (el campeón deja el cinturón; `Manager.moverDePeso`) y regresos de la retirada (`Manager.reserva`, `vuelveALaJaula`); qué fue de cada uno que se cruzó contigo (su vida sale de su número: siempre la misma) y los aniversarios; los reportajes de «A fondo» en Prensa, nueve clases, solo con hechos del archivo; y todo lo que tiene fecha (`loQueTieneFecha`), que pinta la Agenda: **un sistema nuevo con plazo, ahí** |
| `lib/historias_con_nombre.dart` | Ocho decisiones con tu nombre: la carta (se abre años después, o sola al retirarte), el mote, la manía, el reportaje de un rival, el que vuelve por ti, el que se pasa a tu peso y el que enseña lo que le hiciste. No salen todas en cada carrera (`Manager.esDeEstaCarrera`). Retirar a uno del mundo de verdad: `Manager.cuelgaLosGuantes` |
| `kRingDeTorneo` (`lib/disciplinas.dart`), `lib/tatami_screen.dart` (`_pelearEnLaJaula`), `paraElRing` y `apuntarLoDeLaJaula` | Boxeo amateur, muay thai amateur, full contact y sanda: el cuadro es el de torneo, pero cada combate se pelea en `FightScreen` con el motor de la jaula y sus reglas (cinco jueces en boxeo amateur, proyecciones en sanda). La voz del motor la prestan boxeo, muay thai y kickboxing, filtrada (`VozDeDeporte._prestada`). Si se cierra la app, se resuelve como tapiz |
| `lib/disciplinas.dart`, `lib/deportistas.dart`, `lib/atletas_banco.dart`, `lib/carrera_deportes.dart`, `lib/deportes_de_la_partida.dart`, `lib/deportes_screen.dart`, `lib/tatami.dart`, `lib/tatami_screen.dart`, `lib/historias_de_deportes.dart`, `tool/deportes/` | Los otros 21 deportes, con sus reglas, categorías y 166 organizaciones: cinturones y campeonatos nacionales, continentales y mundiales. Un deporte nuevo entra en `disciplinas.dart`; **una organización nueva, al final de `kOrgsDeDeporte`** (se guardan por puesto), y nunca se cambia el número de pesos de un deporte (sí sus kilos). Récord por deporte, combate a combate, y el de MMA no se toca. Los atletas, en `tool/deportes/atletas.txt` (reales, con dónde compiten y quién es campeón; **una hornada nueva, tras un `%% N` más**, que así entra también en las partidas empezadas) y `retocados.tsv`; se generan con `generar.py` (luego `retocar.py paquete`) y salen retocados. Las veladas del tapiz (UFA BJJ...), con `OrgDeporte.porVeladas`, `tapizPropio` y `reglas` |
| `lib/sedes_de_deportes.dart`, `lib/continentes.dart` | **Todo va como en la vida real, con el reglamento de cada federación delante** (diciembre de 2026): puntos, faltas que dan puntos al otro, desempates, pesos, asaltos según lo que haya en juego (`OrgDeporte.asaltos`), plazo para defender un cinturón (`plazoDeDefensa`), mundiales cada dos años (`cada`, `enPares`) y sedes que cambian. El año de Los Juegos, el mundial olímpico son ellos, en julio. Antes de tocar una regla, buscarla: las fuentes, en `PLAN_UNIVERSO.md`. Lo vigila `test/calendario_de_deportes_test.dart` |
| `lib/universo.dart`, `lib/vivir_del_deporte.dart`, `lib/home/tu_deporte.dart`, `lib/widgets/tu_deporte_ui.dart`, `lib/widgets/ofertas_de_deporte.dart`, `lib/momentos_de_deporte.dart` | Vivir de otro deporte: se empieza en él o se cambia, y **se maneja desde las mismas pestañas que la jaula** (oferta, cartel, ficha, gimnasio, ranking); la app Deportes queda para cambiarse, buscar y mirar. De qué vives, `Manager.deportePrincipal`; mientras no es la jaula, la jaula no llama sola |
| `lib/voz_de_deporte.dart`, `lib/deportes_banco.dart`, `tool/bancos/deportes/*.txt` | **Cada deporte habla solo de lo suyo.** Las frases de los 21, en `tool/bancos/deportes/` (`ES \| EN \| PT` por línea; luego los dos `generar.py`), y las leen el motor (`FightEngine.deporte`), el narrador, la esquina y `Tatami`. En MMA, `voz` es null y no cambia nada. `ajenaA` dice qué palabra sobra: la usa `test/voz_de_deporte_test.dart` con el banco entero y con combates simulados. Una frase no cuenta nada que no haya pasado (ni minutos, ni marcador, ni postura). **Los 16 de tapiz se siguen por texto, sin vídeo; los 5 de ring, con el resumen en 2D y su ring** (`ResumenAnimado.lugar`, `LugarDelVideo`), nunca la jaula ni el 3D. Las fotos, las de su deporte: a `FotoDeEscena` se le pasa el `Deporte` como clave (`dep_*.webp`, `ia.py --solo dep-` y `elegir.py --deportes`) |
| `lib/transferencias.dart`, `lib/cambio_de_deporte.dart`, `lib/permisos.dart`, `lib/seleccion.dart` | Lo que se lleva uno de un deporte a otro (sale de las reglas), quién te llama y cómo se negocia el salto, a quién hay que pedirle permiso y qué contesta (siempre con motivo), y tu país: dos por peso a un mundial, uno a Los Juegos |
| `lib/regreso.dart`, `tool/sim/coherencia_test.dart` | Volver a una promotora: `Manager.apuntarTuSitio` guarda cómo estabas al irte y `sitioDeQuienVuelve` decide dónde vuelves (campeón sin perder el cinturón: tu primera pelea es por él; los demás, cerca de donde estaban, según lo hecho fuera y el tiempo), con su bolsa. Quien ya estuvo en la UFA no pasa por la Contender ni por el reality. Los del mundo, con `puestoAlLlegar`. El simulador juega carreras y lista lo que no cuadra |
| `lib/dibujo_2d/` | El combate en 2D de los deportes de tapiz (y de sanda): `Combate2D` (`pelea_tatami.dart`) anima cada línea del relato y avisa para que el texto salga a la vez; `dibujoDe` (`tipos.dart`) dice con qué movimiento se ve cada técnica: **una técnica nueva en `disciplinas.dart`, con el suyo** (`test/deportes_2d_test.dart` falla si no). **Lo que una frase cuenta con detalle** (arco y flecha, raspado de tijera, la patada atrapada) tiene su propio movimiento en `gestos.dart`: `kGestos` une técnica + trozo de la frase con un `Gesto`; una frase nueva así, con su línea (la prueba falla si el trozo deja de estar en el banco). Cada deporte, su guardia, su ropa y su tapiz. Copiado del online (`escena.dart`); no depende de `resumen_animado.dart` **Contra la reja, las cuerdas o la valla** (`borde.dart`): a quien le encadenan tres golpes se le arrincona (también derribos, levantadas y caídas contra ella); cada pelea empieza distinta (guardia y orden salen de los nombres), lo gordo va a cámara lenta y con rótulo (`_Montador.cartel`; en el tapiz no). Nada de esto decide nada: solo se ve. |
| `lib/recintos.dart` | El escenario de cada pelea, sin estado: UFA y Contender (pantallas gigantes, leds), PFC (jaula de diez, neón), las medianas (el de siempre), las pequeñas y el amateur (polideportivo) y el K.O.T.S. (calle, sin jaula). En otros deportes sale del nivel de la organización (`Recinto.deOrg`). Lo pintan el 2D (`dibujo_2d`) y los vídeos (`resumen_animado.dart`) una vez por tamaño; las láminas, en `test/guion_2d_test.dart` |
| `lib/widgets/pospelea_tatami.dart` | La pospelea de un torneo (Resumen, Datos, Asaltos); la de los deportes de ring está en `PantallaBoxeo` (`home_screen.dart`) |
| `lib/historicos.dart`, `lib/historicos_screen.dart`, `tool/nombres/historicos.py` | «Los más grandes»: el ranking de siempre de cada deporte y los salones de la fama que existen de verdad (no se inventa ninguno; **solo hombres**, lo pidió el dueño), con el puesto en el que te deja tu carrera. `historicos.dart` es generado: los datos, con su nombre real, en `historicos.py`; al juego salen retocados y los reales, al paquete (`retocar.py paquete`) |
| `lib/casas.dart`, `lib/tu_casa.dart`, `lib/casa_screen.dart` | Las promotoras con varias disciplinas (`kCasasDeDeportes`: la UFA con UFA BJJ y Zufa Boxing, ONI con muay thai, kickboxing y grappling) y lo que se habla con la tuya (`Manager.laCasa`): que te estudien, una noche suelta, las dos cosas, un contrato aparte o cambiarte. Lo que contesta sale de `Situacion` y `loQueDiceLaCasa`, siempre con motivo, y lo prometido se cumple (`_loQueQuedoPendiente`). **No hay otra mesa:** son las `Solicitud`, `PropuestaDeporte` y `ContratoDeporte` de siempre, con `pide`, `dice` y `TipoDeContrato`. Para lo de tu casa no se pide permiso (`pidePermisoPara`). **Dos fechas:** `scheduledFight` es siempre la próxima y la otra espera en `segundaFecha` (`ponerLaFecha`, `pasaLaSegundaFecha`); a quien tengas firmado no se le mueve: `rivalesFirmados`, no `scheduledFight?.opponent`. Al cambiarte, el contrato de la jaula queda en `universo.pausa` dos años |
| `lib/honores.dart`, `lib/widgets/honores_ui.dart`, `lib/historias_del_universo.dart` | Los premios de cada deporte, de la prensa y del país, los salones y los homenajes (nunca los garantiza un título), y las situaciones que solo salen si tu historia las explica |
| `lib/guia.dart`, `lib/guia_screen.dart` | La guía: un capítulo por sistema y por deporte, con buscador y glosario. Un sistema nuevo, con su capítulo; y si cambia una regla, su línea en `kDeCadaDeporte` |
| `lib/azar.dart` | `nuevoAzar()`, siempre en vez de `Random()`; `sembrarAzar(n)` para repetir una prueba o una simulación |
| `lib/mercado.dart`, `lib/opciones_partida.dart` | Opciones avanzadas de la partida (creación): mercado de promotoras vivo (quiebras, compras, fusiones), lesiones, eventos, economía, tentaciones y carrera larga. Las ligas inactivas se filtran con `Manager.ligaActiva` |
| `lib/despues.dart`, `lib/despues_screen.dart` | Fuera de la jaula: la mesa de comentaristas, tu promotora (con caja, cuentas, equipo y carteles) y tu agencia de mánager, a la vez y junto al gimnasio (`Manager.segundaVida`; sin gimnasio el mes se pasa a mano con `pasarElMes`, entrenando lo mueve el mes del gimnasio). Cada oficio tiene páginas abajo y, las cargadas, subpáginas arriba (`_subpaginasDe`: Cartel/Promoción, Tu plantilla/Fichar, Promesas/Viajes); abajo, fijo, el siguiente paso (`_loSiguiente`, te lleva a su página y lo trae a la vista con `_traer`) y Pasar el mes. Un paso nuevo: su `_Paso` y una `Key` en lo que tiene que enseñar |
| `lib/promotora_pro.dart`, `lib/agencia_pro.dart` | La promotora y la agencia a fondo (sin UI): ciudades y países, contratos e interés en firmar, tele, PPV, marcas, personal, banco, series de aspirantes, superar a la UFA, retener o despedir a quien quiere una grande (`despedidas`), la cara de la promotora (`cara`) y el torneo propio (`TorneoDePromotora`, en `despues.dart`); ofertas de pelea, pedir más, campaña por el título, patrocinios, campamentos, ojeadores fijos. Son también modos de juego desde cero: la promotora nace con sus categorías de peso (`Promotora.pesos`) y, si se quiere, una plantilla inicial (`montarPlantillaInicial`); la agencia, con dos clientes. En `Manager`, sección "Las categorías de tu promotora" |
| `lib/tutorial.dart`, `lib/widgets/tutorial_ui.dart` | El tutorial guiado (el de BeStar Football): el guion y su estado, y las anclas (`TutorialAncla`) con la capa que las enfoca, montada en `MaterialApp.builder`. Sale una vez (`AppPrefs.tutorialVisto`, con `Manager.carreraNueva`) y al empezar solo enseña lo justo (firmar, elegir qué entrenar, avanzar); **cada pestaña y el móvil, la primera vez que se abren** (`quizaPestana`), y lo demás en vivo la primera vez (oferta de pelea, negociación, quedarse sin contrato, suspensión, suceso, campamento, pesaje y pelea; y la primera lesión, los números rojos, la separación y la primera pelea por un título); se repite desde Ajustes. La promotora, la agencia y la mesa tienen su pase (`kPasesDeOficio`) la primera vez que se abren, con `pagina`/`subpagina` en cada paso; se repite desde "Cómo funciona". Al mover un widget enfocado, llevarse su ancla |
| `lib/ayuda.dart`, `lib/widgets/ayuda_ui.dart` | Que se entienda solo, sin quitar nada: los primeros pasos de una carrera nueva (uno cada vez, en el Inicio; se dan por hechos mirando la partida; `Manager.primerosPasos`, se guarda y es null en las de antes), para qué sirve cada app del móvil (la primera vez arriba y siempre en el «?»: **una app nueva, con su línea en `kParaQueSirve`**) qué es cada medidor y cada habilidad (`kQueHaceCadaHabilidad`), y qué conviene hoy, entrenar o descansar (`queConvieneHoy`). Las apps del móvil van por grupos (`kGruposDeApps`: **una app nueva, en el suyo**). En la creación, «¿Cuánta ayuda quieres?» (la primera carrera ya viene con consejos), «Repartirlos por mí» y «Empezar ya» |
| `lib/familias.dart` | Los deportes por familias (jiu-jitsu, y dentro con kimono, sin él...): lo primero que se elige al empezar fuera de la jaula. En las modalidades hermanas se compite a la vez, con dos fechas (`segundaFecha`) |
| `lib/separacion.dart` | Lo que cuesta separarse: gananciales (la mitad de lo ganado desde la boda) o separación de bienes, la casa que se vende, los plazos, la custodia y la manutención (14, 21 o 26 % de lo que ganas; la mitad en compartida; se revisa cada enero). Toda ruptura pasa por `Manager.separarse`. La confianza (`vida.confianza`) va aparte de la tensión: pedir la separación de bienes la mueve según quién sea (`pedirSeparacionDeBienes`, sale de su semilla), puede acabar sin boda, y con poca una ruptura va con abogados. Quien dejó su trabajo por la casa tiene derecho a algo (`loDeLaCasa`) |
| `lib/historias_de_la_vida.dart` | Otras 33 decisiones difíciles, una vez por carrera: la custodia, el embargo, la ex enferma, el donante, el pánico, la cuneta, la retina... Lo que promete cada frase lo comprueba `test/historias_de_la_vida_test.dart` |
| `lib/historias_a_la_larga.dart` | Otras 36 decisiones, una vez por carrera, que se pagan (o se agradecen) mucho después: el medio hermano, el niño de acogida (`Manager.adoptar`: es tu hijo de verdad), el corazón de familia, tu madre y tu entrenador, el seguro (`kSeguroMedico`, un pago al mes mientras peleas), la libreta del rival, el adelanto a cambio de peleas... Siete solo salen años después, por la huella que dejó una de ellas (`TipoDeHistoria.vuelveALaLarga`: el volante guardado, el chico del brazo, tu doble, la factura, el vídeo siete, la espalda, la plaza). Lo que promete cada frase, en `test/historias_a_la_larga_test.dart`. Un tipo nuevo, al final del enum y con su familia excluida de las demás |
| `lib/cicatrices.dart`, `lib/cuerpo_de_la_partida.dart` | El cuerpo cuenta tu carrera: cada marca con quién te la hizo y cuándo (`Fighter.cicatrices`, se guarda). Se ven en la cara (`Senales`, `CaraDeLuchador`; en listas, `CaraGuardada`, que la dibuja una vez) y pesan: la ceja se abre antes, la nariz quita aire, lo roto se rompe más fácil. El rival va a por ellas |
| `lib/arbitros.dart` | Los dieciséis árbitros, inventados, con su manera (`RefereeStyle`, también `estricto`) y su memoria de ti (`Manager.arbitros`): puntos quitados, si pediste otro. La tarjeta, en «La noche» del centro de prepelea |
| `lib/vestuario.dart`, `lib/vestuario_screen.dart` | La hora antes de salir: lo que ha visto tu equipo (`calidadDelEstudio`: entrenador, esquina, campamento, vídeo; con poca, puede equivocarse), una charla y como mucho una escena. **Una sola pantalla y un botón: que no se alargue.** Lo elegido es la táctica y el consejo del primer asalto (`FightScreen.salida`). Se quita en Ajustes (`AppPrefs.vestuario`); en los tests, apagado |
| `lib/ultima_pelea.dart`, `lib/ultima_pelea_screen.dart` | Anunciar tu última pelea (desde Retirarte): rival, ciudad y quién va contigo, tres meses con lo que pase en medio, y al acabar, cumplir, una más o seguir. No es ni por el título ni para el ranking (`ScheduledFight.fueraDeLiga`) |
| `lib/cartas.dart`, `lib/cartas_screen.dart` | Las cartas (app del móvil): se ganan en las noches que importan (`cartasDeLaPelea`), por los títulos de otros deportes y cada enero; un sobre gratis al mes con sus probabilidades a la vista, y en la tienda se compra **la carta que se ve**. Nunca vender un sobre a ciegas: parecería una apuesta |
| `lib/novedades_base.dart` | Altas y mudanzas de la base que llegan a las partidas ya empezadas (una vez, al cargar) |
| `lib/fight_engine.dart` | Motor de pelea, incluida la IA táctica (`decidirTactica`) |
| `lib/world_sim.dart` | Simulación anual del mundo: retiradas, promesas, ascensos; proyección (`asignarProyeccion`, `evolucionar`, `kTechoDelMundo`). Las ligas grandes se llenan fichando de otras, no con inventados: `Fighter.creado` marca a quien no viene de la base. La Contender no tiene plantilla: cada año llama a los prospectos que se la ganan (`meritoParaLaContender`, lo mismo que al jugador) y el ganador firma con la UFA si su liga puede soltarlo (`temporadaDeLaContender`); `sacarDeLaContender` devuelve a su nivel a quien la base tenía en ella. El jugador puede volver tras perderla, con una racha más larga |
| `lib/name_overrides.dart` | La capa de nombres: editor del jugador y paquetes (peleadores, apodos, nombre y siglas de promotoras, `textoVisible`) |
| `lib/paquetes.dart`, `lib/paquetes_screen.dart` | Paquetes de la comunidad (formato `mma-manager-pack`, el sistema de BeStar): archivo (`file_selector`), enlace (`enlaceDirecto` entiende los de compartir) o pegado; "Aplicar a mi partida" la guarda y la recarga. En Ajustes |
| `lib/pesaje_screen.dart` | El pesaje: elegir método sobre la báscula, la báscula decidiendo y el resultado con lo que quede por decidir. La mecánica sigue en `Manager` (`planDeCorte`, `attemptWeightCut`); cada frase, en su línea |
| `lib/buzon.dart`, `lib/phone/app_buzon.dart` | El buzón (`Manager.alBuzon`): récords, prensa sobre ti, premios de los medios, deberes, el mercado y los expertos llegan aquí sin aviso. Lo que pide atención baja con `avisar()` (`widgets/aviso_movil.dart`), el único aviso del juego: nada de `SnackBar` |
| `lib/widgets/desplazar.dart` | Que la página se mueva sola: `aLaVista`, `AlAparecer`, `alPrincipio`, `alFinal` y `PistaDeMas` (la flecha de que hay más abajo). El Inicio sube solo con `_llevarALoQueToca` |
| `lib/save_game.dart` | Guardado: versión, copia de seguridad, mundo aparte, marca de pelea en marcha |
| `lib/traduccion/`, `lib/widgets/tx.dart` | La traducción al pintarse: `traducir()`, los diccionarios generados (`es_en.dart`, `es_pt.dart`, no editar a mano) y `Tx`, el `Text` que traduce. Fuentes en `tool/traduccion/` |
| `lib/sfx_service.dart`, `lib/app_prefs.dart`, `lib/crash_log.dart` | Sonido y vibración, preferencias, registro de errores |
| `lib/cuenta.dart`, `lib/mi_perfil_screen.dart`, `lib/amigos_screen.dart` | Mi perfil: la cuenta del móvil, aparte de las partidas (`mma_cuenta_v1`; `SaveGame.delete` no la toca). Una foto por carrera (`FotoDeCarrera`, por `Manager.idDeCarrera`) que se pone al día en cada `SaveGame.save` y al retirarse; la primera vez se siembra del salón de la fama y de las ranuras. De ahí salen las estadísticas de todas las carreras, los logros de cuenta (`kLogrosDeCuenta`, de una carrera y de varias), el nivel, la racha de días (perdona un día por semana), títulos y marcos, y las ventajas de salida (+$5.000 y +1.000 seguidores al crear un peleador; interruptor en la página de dificultad). Invitar: **solo el código** (con dígito de control), sin enlaces (lo pidió el dueño); el QR es solo para comparar y recibir el premio; comparar: el perfil en un código con suma (`BSM1.…`), por QR (`mobile_scanner`) o pegado. Sin servidor: un amigo cuenta como invitado cuando os comparáis y su perfil dice que canjeó tu código. El alias lo escribe el jugador: se pinta con `Text`/`TituloMarca(literal: true)`, nunca traducido |
| `lib/compras.dart`, `lib/tienda_screen.dart`, `lib/partidas_screen.dart`, `lib/editor_peleador_screen.dart` | Las compras de la tienda (permanentes y de usar, con saldo en el móvil; `PasarelaDeCompras` para probarlas), su pantalla, las tres ranuras y el editor. La segunda oportunidad vale en todos los deportes: la partida de antes se escribe al sonar la campana (aguanta que se cierre la app), y si no se puede recuperar no se gasta. Lo que hace cada una, en `Manager`, sección COMPRAS; ranuras y segunda oportunidad, en `SaveGame`. Con VIP, `AdService` da la recompensa sin anuncio; los botones usan `AdService.etiqueta` |
| `tool/` | `sfx/build_sfx.py` (efectos), `icon/build_icon.py` (icono) |
| `tool/sim/mundo_largo_test.dart` | La medida fija de una partida larga: tiempo, tamaño y campeones (`ANOS`, `SEMILLA`). Correrla antes y después de tocar el mundo |
| `lib/theme/sin_tiron.dart` | Las transiciones sin saltos: `SinTiron` no deja avanzar la animación hasta que el primer fotograma de la pantalla nueva está pintado, en los dos sentidos. **Toda ruta con transición propia pasa por él** (`app_transitions.dart`, `phoneRoute`, `_rutaApp`) |
| `lib/widgets/foto_fundida.dart`, `lib/widgets/por_partes.dart` | Para que nada se pinte dos veces: `FotoFundida`, la foto que se desvanece hacia un lado, en una malla con la transparencia puesta (**nada de `ShaderMask`**: era una capa por foto en cada fotograma); `ColumnaPorPartes` construye una página larga en varios fotogramas. **Una página larga va con `ListaPorPartes`, no con `ListView` a secas:** abre con lo que se ve y prepara lo de debajo con la pantalla ya quieta (`AlcancePorPartes`, si la lista es propia). El fondo de `FondoMarca` se pinta una vez y se guarda como imagen (`_FondoGuardado`). Apagar algo en una lista: mezclar el color, no `Opacity`. **Convertir en imagen (`toImageSync`) la pantalla que se mueve en una transición se midió y es peor:** 30-65 ms de golpe al empezar, contra 5-10 pintándola |
| `tool/sim/fluidez.dart` | El juego compilado que se recorre solo (pestañas, todas las apps del móvil, Mi perfil, Deportes, entrenador y promotor) y apunta lo que cuesta construir y pintar cada paso. Correrlo sin nada más en marcha, antes y después de tocar algo que se pinte. En Android: APK `--profile` con `-t` a él, partidas por `python -m http.server 8099 -d test/partidas/v8` y `adb reverse tcp:8099 tcp:8099`; sale por `adb logcat -s flutter`, y un `solo.txt` servido dice qué medir (`dias`, `videos`, `pantallas`, `resto`, `creacion`, `centros`, `negocios`, `noche`, `veterana` y `veterano`, `enfrio`; con `directo`, sin calentar; con `fotogramas`, uno a uno; en el PC, por las variables SOLO, SALIDA y PARTIDAS). En la web, `tool/sim/web/medir.mjs`. Lo que manda es Android e iOS; la web es para probar: se compila con `--wasm` (cuatro veces más rápida pintando) y `web/_headers` le da su hilo en Netlify |
| `tool/sim/lector_test.dart`, `lector_pantallas_test.dart`, `test/coherencia_de_deportes_test.dart` | Todo lo que se le dice a quien vive de otro deporte, para leerlo de seguido, con la palabra que no es suya marcada. Cómo de grande es alguien sale de `Manager.escaparate`, nunca de `currentLeague?.prestige`; un torneo no es contra nadie (`torneoDe`); una frase con versión por deporte, `clave@tapiz`, `@golpeo`, `@torneo`, `@velada` u `@otro` en `tool/bancos/*.py` (`sufijosDe`) |
| `tool/sim/vivir_sim_test.dart` | Carreras enteras en cualquier deporte, jugadas solas: hasta dónde se llega, de qué se vive y quién llama (`DEPORTE`, `ANOS`, `CARRERAS`, `EDAD`) |
| `tool/sim/decadas_test.dart`, `perfiles_test.dart`, `rendimiento_test.dart`, `compilado.dart` | Cuarenta años en cualquiera de los cinco modos con el estado del mundo cada diez (`PARTIDA`, `SEMILLA`, `ANOS`, `CADA`, `TRAZA`, `CUENTAS`); los cuatro perfiles comparados; y tiempos y tamaños, en pruebas y con el juego compilado |
| `test/partidas/v8/` | Partidas de verdad de versiones anteriores. No se regeneran: si cambia el formato, carpeta nueva |
| `tool/ligero/` | Los rosters reales, peso a peso: Fight Matrix, Sherdog, `aplicar.py` y `<peso>.py`; `carteles_altas.py` (quien pelea en cada promotora), `gimnasios.py` (españoles), `al_reves.py` (repetidos). Uso y criterio, en `DATABASE_AUDIT.md` |
| `tool/nombres/retocar.py` | Nombres de la base: `cambiar` (reales → retocados, los que se publican), `reales` (para peinar), `paquete` |
| `paquetes/nombres_reales.json` | El paquete de la comunidad con los nombres reales de peleadores y promotoras. **No va dentro del juego** |
| `docs/` | Publicación: `release_checklist.md`, `privacy_policy.md`, `store_listing.md` |

---

## 3. IDENTIDAD VISUAL — "FUEGO Y ORO"

La del icono y las capturas de la tienda (diciembre de 2026; sustituye a "Noche de
velada"). La base es la tinta vino de sus contornos; el fuego es la acción y el oro,
lo que se gana. Oswald cursiva para titulares y Roboto para el texto.

- **Lo llamativo, solo en los momentos grandes**, con las piezas de
  `lib/theme/marca.dart`: `FondoMarca` (fuego, rayos y malla; con `piel:` para una
  cabecera), `Emblema` (el puño y la jaula de oro), `TituloMarca` (titular con
  contorno de tinta, de 24 para arriba) y `CintaMarca`. Hoy: el inicio, la creación,
  la presentación de la pelea, el telón, el resultado, la retirada y el salón de la fama
  (`CabeceraDeCarrera`). Para jugar, sereno.
- **Relleno de los botones:** `AppTheme.relieve` (luz arriba, canto abajo). Barra de
  abajo: `CeldaNav`; rótulo de promotora u oficio: `RotuloInclinado`.
- **Contraste:** `test/aspecto_test.dart` mide el texto sobre cada superficie y el botón
  de cada promotora.
- **Emblema y nombre:** el emblema (el puño con guantilla en la jaula de oro) sale de
  `tool/icon/emblema_fuente.jpg`: `build_marca.py` (el del juego y el de arranque),
  `build_icon.py` (iconos de Android, iOS, web y tienda) y `build_feature.py` (gráfico de
  Google Play). Donde salga el nombre del juego, `LogoDelNombre` (`assets/marca/logo_nombre.webp`).
  El inicio y la creación van en `FondoMarca(noche: true)`: el pabellón en grises. Los botones
  de la marca, en `AppColors.oroLogo` (el amarillo de «MMA»); los de la promotora, con su piel.

- **Colores:** siempre `AppColors` (`lib/theme/app_theme.dart`). `MmaColors` son
  alias históricos; en código nuevo se usa `AppColors`.
- **Piel de promotora:** el color principal lo da `AppTheme.skin` (`PromoSkin`).
  `skin.primary` para rellenos y `skin.ink` para texto, iconos y barras sobre
  fondo oscuro. El rival es siempre `AppTheme.rival`: azul, o rojo si la
  promotora del jugador ya viste de azul.
- **Forma:** `CorteBorder` para tarjetas y diálogos (dos esquinas enfrentadas
  cortadas, tamaños en `AppCut`); `CintaBorder` (paralelogramo) para botones,
  etiquetas, selectores y barras. Nada de esquinas redondeadas. `OctagonBorder`,
  solo para el emblema del peleador, el botón del móvil y los iconos de opción.
- **Arranque:** `lib/arranque.dart`, del emblema de la pantalla nativa al inicio
  (1,75 s, se salta tocando). El emblema nativo y `Emblema` miden lo mismo:
  `kEmblemaDeArranque` y `tool/icon/build_marca.py` van juntos.
- **Barra de arriba con una cabecera debajo** (`extendBodyBehindAppBar`): `barraSobreCabecera()`, que se vuelve sólida al bajar.
- **Transición:** el corte (`theme/app_transitions.dart`), para toda
  `MaterialPageRoute`.
- **Botones:** siempre `CtaButton` y `GhostButton`, nunca `ElevatedButton` suelto. Para elegir de una lista,
  `SelectorDeOpcion` (hoja de opciones) y `MarcaDeEleccion`, no `DropdownButton` ni el radio de Material.
  Encender o apagar: `Interruptor`, no `Switch`; marcar varias: `CasillaDeMarca`; elegir entre pocas a la vista: `ChipCinta`, no `ChoiceChip`. Subir o bajar una cantidad: `Contador` (o un `BotonDePaso` suelto), no `IconButton` con círculos. Elegida o no: `MarcaDeEleccion`, no los iconos `radio_button`/`check_circle`. Los botones de un diálogo: `BotonesDeDialogo` (apilados, el que decide arriba; `peligro` si no tiene vuelta atrás), no `TextButton`.
  `siguiente: true` pone la flecha detrás del texto. Las filas de menú son
  `FilaLinea`, con la línea de color en el lado.
- **Texto:** `AppTheme.display`, `.body`, `.stat`, `.label`, `.sectionHeader`.
- **Movimiento:** duraciones de `AppMotion`, pasadas por `AppMotion.of(context, d)`
  para que "reducir movimiento" las deje a cero.
- **Comodidad:** la acción principal, fija abajo si la página se desliza (gimnasio, mesa, pesaje, noche); lo que se abre o
  llega se trae a la vista (`AlAparecer`); los avisos, fijos arriba, no dentro de la lista. Nunca `animateTo` ni
  `AnimatedSize` con duración cero (reducir movimiento).
- **Feedback:** sonido con `sfx(Sfx.x)` y vibración con `Haptics.x()`. Nunca
  `HapticFeedback` directo: un solo interruptor y un mapa de intensidades.

---

## 4. ARQUITECTURA DE LA UI

### Pestañas (`IndexedStack`) y móvil
```
0 - Inicio     decisiones, ofertas, cartel de la próxima pelea y acción del día
1 - Peleador   ficha con radar, legado, historial, atributos, habilidades
               (entrenando: ESTABLO, tú y todos tus peleadores; la ficha del principal se abre desde ahí)
2 - Gimnasio   entrenamiento y campamento
3 - Ranking    por ligas, con las más importantes primero
Centro: móvil  16 apps (mensajes, prensa, redes, tubo, marcas, banco, patrimonio, promotora, agente, esquina,
               negocios, clínica, agenda, logros, archivo, guía)
Arriba: la bolsa de la Tienda y el engranaje de Ajustes, en la barra superior de todas las
               pestañas y de los negocios (ya no están en el móvil)
Rol: peleando o entrenando con un negocio abierto, la etiqueta de la izquierda es el
               selector de rol (`ChipDeRol`); la partida se abre en los negocios solo si ya no peleas ni entrenas
```
Lo que está en el móvil no se repite en las pestañas. Las apps viven en otra ruta:
se repintan escuchando `_revision`, que sube con cada `setState` de `_HomeScreenState`.

### Flujo de una pelea
`_showWeighInDialog` → `_launchFight` → `FightScreen` (cartel, campana, combate,
telón) → `_asentarPelea` → `_mostrarResultado`. Una pelea empezada solo se abandona
tirando la toalla, que cuenta como derrota. Si la app se cierra a mitad de combate,
`_revisarPeleaInterrumpida` lo resuelve al volver: la disputa sin el jugador, o
respeta el desenlace si la pelea ya había terminado (`SaveGame.guardarDesenlace`).
Con `momentosEnVideo` (encendido en el juego, apagado en los tests de la pantalla), el final,
las caídas y, una vez por asalto, una llave o un intercambio muy desigual se ven primero en
`ResumenAnimado` con `avance` (la frase no destripa) y se cuentan al cerrarlo (`_contarElMinuto`).
El resumen se pinta con contorno fino, sombra en degradado y texturas de verdad en piel, pantalón y
guantes (`_Texturas`, `assets/texturas/`, generadas con `tool/imagenes/texturas.py`): que parezca un juego,
no un dibujo. **El 3D está aparcado** (diciembre de 2026, petición del dueño): `AppPrefs.hay3d` es falso, sus
imágenes no van en el juego y la opción no sale en Ajustes; cómo volver, en `tool/sprites3d/LEEME.md`.
Lo pequeño que se pinta a docenas (músculos, sudor, polvo, gotas, confeti) va en una sola malla (`_Malla`) y las cabezas
son imágenes ya hechas (`_cabezas`): un trazado suelto por hebra era lo que hacía ir a tirones el vídeo en un móvil.

### Métodos de acción
- `_postActionChecks()` → **llamar tras toda acción** (también lleva a lo que no se salta de hoy)
- `_paraEnElMomentoClave()` → **al principio de todo botón que pase el día**: si hay `Manager.algoDeHoy`
  (la noche de tu evento, la esquina de los tuyos, tu pelea), lleva a ello y no avanza
- `_recarga(fn)` → `setState` para las extensiones de `home/`
- `_showDebtRescueDialog()` → diálogo bloqueante si `money <= -5000`

---

## 5. SISTEMA DE ANUNCIOS (main.dart)

`AdService` usa AdMob con mediación de AppLovin, Unity Ads y Pangle (diciembre de 2026). Los ID de los
bloques, en `lib/config_anuncios.dart` (fuera de lo publicado, los de prueba de Google); el de la aplicación, en
Gradle y en `Info.plist`. Las redes y sus claves se ponen en el panel de AdMob, nunca en el código. Lo que cada
red puede hacer con los datos sale de `lib/consentimiento_redes.dart`, que lee la respuesta real del formulario
de Google, y se pasa antes de `initialize`: **nunca un `true` a mano, y `canRequestAds` no vale para eso.** Los
cuatro paquetes se suben de versión a la vez.

```dart
AdService.initialize()   // tras runApp: consentimiento UMP y carga
AdService.showRewarded(ctx, title:, description:, rewardLabel:, onRewarded:)
AdService.showInterstitialIfNeeded(ctx, probabilidad: n)  // 4 minutos desde cualquier otro anuncio
AdService.coinsReward(rep)               // $5K/$10K/$15K/$20K
```

Reglas:
- Sin anuncio no hay recompensa. La simulación `_AdPreviewDialog` solo existe en
  depuración.
- `imprescindible: true` concede la recompensa aunque no haya anuncio. Solo para
  lo que bloquearía la partida (rescate por deuda).
- El intersticial tras una pelea se enseña al cerrar el resultado, no encima, y solo
  si se ha ganado y no es de las dos primeras (`pideAnuncioTrasPelear`; ring y tapiz igual, con oro en un torneo). También al cerrar tu evento y al pasar el mes.
- El ritmo y las cantidades están en `lib/anuncios.dart` (sin interfaz). Una recompensa
  que no se ha pedido va con `BotonDeAnuncio`; sus límites, en `Manager.recompensasDelMes`.

---

## 6. CURVA DE STATS (manager.dart)

```dart
// _subSkillImproveChance(int value):
// Techo global: clamp(1.0, 28.0) — nunca supera 28%
// Gym bonus: (gq * 2).clamp(0, 8) — gym 5★ da +8%
// Fatiga: rawChance *= (1 - fatigue/200).clamp(0.1, 1.0)
// Dificultad: rawChance *= difficultyGrowthMult (1.0/0.85/0.60)

// Curva por tramos:
< 58:  0.85  < 62:  0.65  < 66:  0.48  < 70:  0.34
< 73:  0.23  < 76:  0.16  < 79:  0.11  < 82:  0.07
< 85:  0.045 < 88:  0.028 < 91:  0.016 91+:   0.008

// Stats principales:
baseChance = sparring ? 11 : camp ? 7 : 4
camp: clamp(1,35) con x1.15 sobre base
```

---

## 7. CAMPOS IMPORTANTES EN MANAGER

```dart
double difficultyGrowthMult = 0.85; // fácil:1.0 normal:0.85 difícil:0.60
int bonusReputation = 0;            // bonus por anuncios (sumado en get reputation)
bool agentRenewalRejected = false;
Set<String> selectedTrainSkills = {};   // persistido en save
Set<String> campTrainSkills = {};       // persistido en save

// CRÍTICO: Fighter.reputation es un GETTER CALCULADO, no tiene setter
// Para añadir rep: manager.bonusReputation += X  (NO currentFighter.reputation = X)
// get reputation => currentFighter.reputation + currentAgent.reputationBonus + bonusReputation
```

---

## 8. ERRORES CRÍTICOS — LISTA NEGRA

### ❌ Border no uniforme + borderRadius → CRASH runtime
```dart
// MAL (crash: "A borderRadius can only be given on borders with uniform colors"):
BoxDecoration(borderRadius: BorderRadius.circular(14),
  border: Border(top: BorderSide(color: cyan), left: BorderSide(color: grey)))

// BIEN:
BoxDecoration(borderRadius: BorderRadius.circular(14),
  border: Border.all(color: grey))
```

### ❌ const TextStyle con variable local → widget invisible
```dart
const Color accent = Color(0xFF00E5FF); // variable local en build()
Text('x', style: const TextStyle(color: accent)) // crash silencioso en runtime

// BIEN: usar literal directo o quitar const de TextStyle
Text('x', style: const TextStyle(color: Color(0xFF00E5FF)))
Text('x', style: TextStyle(color: accent)) // sin const
```

### ❌ Expanded dentro de Wrap → Stack Overflow
```dart
Wrap(children: [Row(children: [Expanded(...)])]) // Wrap da ancho infinito → crash

// BIEN: usar Column de Rows
Column(children: [Row(children: [Expanded(...)])])
```

### ❌ Fighter.reputation no tiene setter
```dart
widget.manager.currentFighter.reputation = valor; // ERROR de compilación
// BIEN:
widget.manager.bonusReputation += valor;
```

### ❌ const Text(t('key')) → const_eval_method_invocation
```dart
const Text(t('key'))  // t() no es const
// BIEN:
Text(t('key'))
```

### ❌ Interpolación de string en SnackBarAction label
```dart
// Aparece literal sin procesar:
label: '+\$${(reward/1000).toStringAsFixed(0)}K'
// BIEN: pre-calcular en variable:
final rewardLabel = '+\$${(reward/1000).toStringAsFixed(0)}K';
label: rewardLabel,
```

### ❌ GridView.count dentro de ListView → Stack Overflow
```dart
// BIEN: usar Column de Rows explícitas para listas de 2 columnas
```

---

## 9. SETTINGS SCREEN

Un engranaje en la barra de arriba (gimnasio: `_abrirAjustes` en `home/marco.dart`;
negocios: `ajustesNegocios` en `despues_screen.dart`) y otro en el menú. Ya no es
una app del móvil. Sonido, Vibración y Animaciones van a `AppPrefs` y se aplican en
toda la app. Para salir de la carrera se usa el `rootNavigator`.

---

## 10. SISTEMA DE TRADUCCIÓN

Tres idiomas (`kIdiomas`: es, en, pt), todo el juego traducido. Dos sistemas:

- `lib/app_lang.dart`: `t('clave')`, `tf('clave', {...})`, `setLang` y
  `cargarIdioma` (la primera vez, el idioma del móvil). Lo antiguo: menús y
  textos legales. `eventos_texto.dart` y `narrativa.dart` traen sus propias
  versiones en tres idiomas.
- **Todo lo demás se traduce al pintarse.** El código escribe en español y
  `Tx` (lib/widgets/tx.dart), que sustituye a `Text` en toda la UI, pasa el
  texto por `traducir()` (lib/traduccion/traducir.dart) con los diccionarios
  generados `es_en.dart` y `es_pt.dart` (las frases con huecos, por un índice: nada de recorrerlas todas). La lógica y las partidas siguen en
  español. `IdiomaScope` repinta los `Tx` al cambiar de idioma.
  **Texto nuevo: escribir `Tx`, no `Text`, y añadir su bloque ES/EN/PT en
  `tool/traduccion/*.txt` y correr `python tool/traduccion/generar.py`.**
  `test/traduccion_test.dart` falla si falta alguno. Todo en
  `tool/traduccion/LEEME.md`.

La narración del combate se genera en español y `_checkFinalization` reconoce el
final por sus palabras. Si se traduce en origen, el motor sigue cerrando la pelea
gracias a la red de seguridad de ese método, pero el método se vería como TKO.

---

## 11. ESTADO ACTUAL (NOVIEMBRE 2026)

Funciona y está probado: carrera completa, mundo que evoluciona, rediseño, móvil,
guardado con copia de seguridad, sonido y vibración. Los ocho pesos peinados con
peleadores reales (11.659, noviembre de 2026), **publicados con los nombres
retocados**: los reales van en el paquete de la comunidad. Móvil con barra de
navegación, seguidores realistas, prensa al estilo de BeStar, elegir un peleador
existente al crear la carrera, proyección de los peleadores y paquetes de la
comunidad. Ver el final de `DATABASE_AUDIT.md` para lo medido.

Traducido entero al inglés y al portugués (noviembre de 2026). Pendiente: lo que solo puede hacer el dueño del
juego (`docs/release_checklist.md`): clave de firma, cuenta de AdMob, política de
privacidad publicada y Play Console.

---

## 12. REGLAS DE TRABAJO

1. **Verificar balance** siempre: `{` count == `}` count, `(` == `)`
2. **Leer líneas exactas** con `sed -n 'X,Yp'` antes de modificar
3. **Line endings `\r\n`** (Windows) — normalizar si hay mezcla
4. **Border.all() siempre** cuando hay borderRadius
5. **No usar `const` en TextStyle si el color viene de variable local**
6. **Fighter.reputation** → solo lectura; usar `manager.bonusReputation`
7. **`_postActionChecks()`** llamar tras toda acción que modifica manager
8. **Texto en pantalla con `Tx`, nunca `Text`**, y su bloque en `tool/traduccion/*.txt` (luego `generar.py`). Si un trozo traducible se pega a otro sin separador, pasarlo por `traducir()`
9. **Una historia o un suceso nuevo tiene que aguantar que te quedes sin promotora, gimnasio, equipo o la persona a medias:** lo recorre `test/a_mitad_de_todo_test.dart`.
   **Y nadie puede quedarse sin pelear:** una condición nueva para que llamen o programen, con su salida (`_laUltimaPuerta`, `test/nunca_sin_pelear_test.dart`).
   **Ver lo que se pinta:** un test que renderiza widgets reales con las fuentes reales y guarda PNG detecta más que el analizador
10. **Probar en el emulador antes de dar algo por bueno:** el texto con `\$` en 135 frases, los diálogos legales vacíos, azul contra azul y el reloj descolocado pasaban todos los tests
11. **Una prueba larga no mueve el mundo entero:** `test/apoyo/mundo.dart` (`mundoDe`) da solo los pesos que mira, y si no mira a nadie, un mundo vacío. Si tira los sucesos sin contestarlos, que vacíe también `historias.abiertas`: una historia sin respuesta vuelve a preguntar en cada avance. **`flutter test` usa una fuente ancha:** un desborde ahí suele ser real con textos largos. `test/pantallas_360_test.dart` recorre todas las pantallas a 360 dp
12. **Ni un nombre real dentro del juego:** la base va retocada. Para peinarla, `tool/nombres/retocar.py reales`, peinar y `retocar.py cambiar`. Los tests corren con el paquete de los reales puesto (`test/flutter_test_config.dart`); lo publicado se prueba en `test/nombres_y_paquetes_test.dart`. **Las únicas excepciones son los creadores de `lib/creadores.dart`** (MMARC, MMA Sin Límites, Diego Ortiz, Cesar Alonso, Luis Rodríguez, El_doberdan, Plátano (cuenta parodia; su canal de Tubo es inventado), SPANISH MMA (información del MMA español; su canal de Tubo, inventado), UFACombis (solo Redes y Tubo y solo opinión: nada de sus apuestas; `prensa: false`; su canal de Tubo, inventado), el periodista Gonzalo Campos (`kPeriodista`: escribe para las exclusivas, pregunta en la rueda de prensa y firma noticias; en la rueda preguntan solo los de `kMedios`), David de A Sobre Limpio (en Tubo, solo cartas y openings; en Redes, cartas y su opinión; `prensa: false`; su canal de Tubo, inventado; ni marcas de cartas ni la promotora real en su cabecera), Desde La Jaula MMA (Alberto; Redes y Tubo, `prensa: false`; su canal de Tubo, inventado), El Rookie de las MMA (solo Redes: ni canal ni prensa; su foto es un dibujo hecho para el juego) y el aficionado Alexandre Zurawski), reales y con permiso expreso para salir con su nombre, su foto, su canal y sus cifras: canal en Tubo, cuenta en Redes y firma en Prensa (`kMedios` sale de ellos; los medios y cuentas inventados de antes llevan a uno con `kAliasDeMedio` y `creadorDeCuenta`). Solo se inventa quien comenta en Tubo. Ningún otro canal, medio o firma real; en sus fotos, ninguna marca
13. **Las siglas que se enseñan son `League.siglas`**; `acronym` es la clave interna (`UFA_peso`, rankings) y no cambia nunca
14. **Nada de apuestas ni de sustancias** (dopaje, drogas, alcohol, tabaco, cripto; tampoco en patrocinios ni frases): es lo que se declara en Google Play. `test/sin_apuestas_test.dart` lo vigila

---

## 13. PRÓXIMOS PASOS

- [x] Traducir los textos nuevos de las pantallas rediseñadas (inglés y portugués)
- [ ] Publicación: `docs/release_checklist.md`
- [ ] Publicar el paquete de los nombres reales fuera del juego (`paquetes/nombres_reales.json`)
