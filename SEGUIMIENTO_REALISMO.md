# Registro de requisitos de la ampliación de realismo

*Sale de `ESPECIFICACION_REALISMO.md`, apartado por apartado. Al cerrar cada fase se repasa entero: ningún requisito
puede quedarse sin estado, sin fase y sin prueba. El plan está en `PLAN_REALISMO.md`.*

**Estados:** ○ no existe · ◐ a medias · ● ya estaba, se amplía · ✔ cumplido (con su prueba en la última columna)

**Ahora:** los 112 requisitos, los 27 escenarios y las fases, cumplidos. Queda por medir el rendimiento en un móvil de verdad.

## 1. Fases

| Fase | Estado |
|---|---|
| 0. Auditoría | ✔ |
| 1. Red de seguridad, cinturones y configuración | ✔ |
| 2. Identidad, memoria, relaciones, historias y un solo reloj | ✔ |
| 3. A tu entrenador le hacen una oferta | ✔ |
| 4. Vida, personalidad y decisiones | ✔ |
| 5. Gimnasios, representantes, promotoras y afición | ✔ |
| 6. Economía y profesiones | ✔ |
| 7. Historia, legado y narrativa | ✔ |
| 7M. Otros deportes | ✔ |
| 8. Optimización y equilibrio | ✔ (sin móvil conectado) |
| 9. Partidas largas | ✔ |
| 10. Realismo configurable | ✔ |

## 2. Requisitos

| § | Requisito | Fase | Estado | Nota o prueba |
|---|---|---|---|---|
| **2** | **Sistema de realismo configurable: cada jugador elige su experiencia** | | | |
| 2.1 | Perfiles de realismo predefinidos | 1 → 10 | ✔ | Rápida, equilibrada, avanzada e hiperrealista, al crear la partida y en Ajustes (`realismo_config_test`, `realismo_pantalla_test`) |
| 2.2 | Configuración personalizada | 1 → 10 | ✔ | Cada sistema por separado, con su pantalla (`realismo_pantalla_test`) |
| 2.3 | Opciones individuales de simulación | 1 → 10 | ✔ | 24 sistemas con activo, profundidad, gestión y avisos; todos obedecen (cada uno apagado, jugado, guardado y encendido otra vez: `realismo_partida_test`) |
| 2.3.A | Vida personal | 1 → 10 | ✔ | Se apaga, se automatiza o se lleva: vida, familia y agenda (`realismo_partida_test`) |
| 2.3.B | Relaciones | 1 → 10 | ✔ | Se apaga, se automatiza o se lleva: compañeros, rivalidades e historias (`realismo_partida_test`) |
| 2.3.C | Carrera deportiva | 1 → 10 | ✔ | Se apaga, se automatiza o se lleva: entrenamiento, equipo, representantes y peso (`realismo_partida_test`) |
| 2.3.D | Mundo MMA | 1 → 10 | ✔ | Se apaga, se automatiza o se lleva: promotoras, gimnasios, afición y mercado (`realismo_partida_test`) |
| 2.3.E | Economía | 1 → 10 | ✔ | Se apaga, se automatiza o se lleva: bolsillo, marcas y negocios (`realismo_partida_test`) |
| 2.3.F | Medios y popularidad | 1 → 10 | ✔ | Se apaga, se automatiza o se lleva: prensa, redes y rumores (`realismo_partida_test`) |
| 2.3.G | Historia | 1 → 10 | ✔ | Se apaga, se automatiza o se lleva: archivo, récords, premios y vitrina (`realismo_partida_test`) |
| 2.4 | No confundir desactivar con automatizar | 1 → 10 | ✔ | Apagado, solo, simplificado o completo (`modoDe`). Lo que va solo pasa igual y te lo cuentan (`realismo_partida_test`) |
| 2.5 | Compatibilidad entre opciones | 1 → 10 | ✔ | `kDependencias`: la pantalla dice qué se lleva por delante antes de apagarlo (`realismo_config_test`, `realismo_pantalla_test`) |
| 2.6 | Presets editables | 1 → 10 | ✔ | Un perfil es un punto de partida; las tuyas se guardan con nombre y valen para cualquier partida (`realismo_pantalla_test`) |
| 2.7 | Cambiar opciones durante una partida | 1 → 10 | ✔ | Se cambia desde Ajustes, con la fecha apuntada y sin borrar nada (`realismo_partida_test`, `realismo_pantalla_test`) |
| 2.8 | Configuración de frecuencia y ritmo | 1 → 10 | ✔ | Cuatro ritmos; mueven cada cuánto te piden algo (`realismo_partida_test`, `tool/sim/perfiles_test.dart`: de 15 a 34 decisiones al año) |
| 2.9 | Automatización inteligente | 1 → 10 | ✔ | Manual, con consejo (te lo da alguien de los tuyos, y puede equivocarse) o automática (`realismo_partida_test`) |
| 2.10 | El realismo no debe modificar arbitrariamente la dificultad | 1 → 10 | ✔ | Cuatro años con seis semillas: nivel +6,7 / +7,1 / +7,0 / +7,0 y el dinero, dentro de lo que varía (`tool/sim/perfiles_test.dart`) |
| **3** | **Simulación de vida y paso del tiempo** | | | |
| 3.1 | Etapas de la vida | 4 | ✔ | Ocho etapas según edad, nivel y oficio (`cercanos.dart`, `cercanos_test`) |
| 3.2 | Acontecimientos vitales | 4 | ✔ | Dieciséis historias de casa, en todos los oficios (`historias_de_casa_test`) |
| 3.3 | Vida personal y equilibrio | 4 | ✔ | Lo que dedicas a cada cosa cambia lo cerca que estáis (`cercanos_test`) |
| 3.4 | Familia y entorno cercano | 4 | ✔ | Padres, hermanos, amigos, mentor, pareja e hijos como personas; envejecen, se jubilan y faltan (`cercanos_test`) |
| **4** | **Sistema de personalidad profundo y evolutivo** | | | |
| 4.1 | Rasgos de personalidad | 2 → 4 | ✔ | 20 rasgos graduales (`caracter_test`); se conocen con el trato, en Mi vida y en Tus compañeros (`mi_vida_pantalla_test`) |
| 4.2 | La personalidad debe cambiar | 2 → 4 | ✔ | Con la edad y lo vivido, distinto en cada uno (`caracter_test`); la tuya, con lo que decides (`vidas_distintas_test`) |
| 4.3 | Personalidad y comportamiento autónomo | 2 → 4 | ✔ | Decide cómo te contestan, si tu entrenador se queda (`tecnicos_mil_historias_test`), si un compañero se atreve a irse o se enfada contigo (`metas_de_la_gente_test`, `historias_de_la_carrera_test`), cómo negocia un representante (`representantes_test`) y qué hace un gimnasio (`gimnasios_mundo_test`) |
| **5** | **Sistema de objetivos, sueños y motivaciones** | | | |
| 5.1 | Objetivos personales | 2 → 4 | ✔ | 17 metas, y cada una mueve algo: cambian de gimnasio o de promotora, ayudan, trabajan o te buscan (`metas_de_la_gente_test`) |
| 5.2 | Objetivos cambiantes | 2 → 4 | ✔ | Cambian con la situación y queda apuntado por qué (`Manager.mesDeLaGente`, `caracter_test`) |
| 5.3 | Objetivos ocultos | 2 → 4 | ✔ | Hay quien se lo calla: se sabe con la confianza, por lo que hace o porque te lo cuenta (`metas_de_la_gente_test`) |
| 5.4 | Conflictos entre objetivos | 2 → 4 | ✔ | Un solo cinturón para dos, el que aprende de ti para ganarte, el guion de la promotora y quien se marcha a escondidas (`historias_de_la_carrera_test`) |
| **6** | **Sistema de relaciones y memoria social** | | | |
| 6.1 | Tipos de relaciones | 2 → 4 | ✔ | 13 tipos, en una dirección cada uno (`relaciones.dart`, `caracter_test`) |
| 6.2 | Memoria de acontecimientos | 2 → 4 | ✔ | La relación sale de los hechos del archivo (`archivo_test`): peleas, ayudas, desplantes, traiciones, gimnasios, contratos y deportes |
| 6.3 | Reencuentros | 2 → 4 | ✔ | Antiguo rival y antiguo compañero, en los cinco modos (`historias_test`); alumnos, mentores y quien echaste, en sus historias |
| **7** | **Sistema de reputación y percepción social** | | | |
| 7.1 | Reputaciones | 4 → 7 | ✔ | Diez miradas con su porqué (`reputaciones.dart`) y, para cualquiera, nueve medidas por separado (`legado.dart`) |
| 7.2 | Percepción y realidad | 4 → 7 | ✔ | Tu fama y tu nivel van aparte y se dice cuál va delante |
| 7.3 | Consecuencias | 4 → 7 | ✔ | Inclinan marcas, bolsas y lo que piden los entrenadores, con tope (`cercanos_test`) |
| **8** | **Sistema de economía personal y patrimonio** | | | |
| 8.1 | Ingresos | 6 | ✔ | `economia.dart`: de qué vives, siete niveles de vida y lo que sale cada mes (`economia_personal_test`) |
| 8.2 | Gastos | 6 | ✔ | `economia.dart`: de qué vives, siete niveles de vida y lo que sale cada mes (`economia_personal_test`) |
| 8.3 | Patrimonio y decisiones económicas | 6 | ✔ | Coche, papeles y seis negocios a medias que van bien o mal por algo que se ve (`economia_personal_test`) |
| 8.4 | Mala gestión económica | 6 | ✔ | Deuda real con cuotas, impagos y embargo en un orden; nunca acaba la partida (`economia_personal_test`) |
| **9** | **Sistema de hitos, logros y recuerdos** | | | |
| 9.1 | Hitos deportivos | 7 | ✔ | Cada hito, con sitio, gente y fecha del archivo (`pelicula.dart`, `pelicula_test`, `historia_partida_test`) |
| 9.2 | Hitos personales y profesionales | 7 | ✔ | Familia, gimnasios y oficios también tienen capítulo (`pelicula.dart`, `pelicula_test`, `historia_partida_test`) |
| 9.3 | Recuerdos destacados | 7 | ✔ | «Tu película»: solo lo que pasó de verdad (`pelicula.dart`, `pelicula_test`, `historia_partida_test`) |
| **10** | **Sistema de narrativa emergente y acontecimientos encadenados** | | | |
| 10.1 | Causas antes que acontecimientos | 2 → 7 | ✔ | Las historias nacen de un hecho y cada una tiene su situación (`historias_test`, `historias_de_la_carrera_test`); los sucesos sueltos de antes se conservan con sus condiciones |
| 10.2 | Historias con múltiples desenlaces | 2 → 7 | ✔ | Más de 200 decisiones por etapas, con finales distintos (`historias_*_test`) |
| 10.3 | Narrador contextual | 2 → 7 | ✔ | Reencuentros, crónica, épocas y película salen del archivo (`historia_partida_test`, `pelicula_test`) |
| 10.4 | Variedad narrativa | 2 → 7 | ✔ | Enfriamiento por persona y tipo, y lo irrepetible una vez por carrera (`tool/sim/historias_sim_test.dart`) |
| **11** | **Sistema de calendario, rutinas y gestión del tiempo** | | | |
| 11.1 | Agenda | 4 | ✔ | Catorce tardes al mes en la app Mi vida (`tu_tiempo.dart`) |
| 11.2 | Tiempo limitado | 4 | ✔ | El campamento, las marcas, los hijos y los negocios se llevan tardes; el resto se reparte (`cercanos_test`) |
| 11.3 | Delegación | 4 | ✔ | Lo llevas tú, tu representante o en casa, y cada uno tira para lo suyo (`cercanos_test`) |
| **12** | **Sistema de información, investigación y descubrimiento** | | | |
| 12.1 | Información imperfecta | 5A | ✔ | Quien mira se equivoca y no coinciden; nadie dice un número (`opiniones.dart`, `gimnasios_mundo_test`) |
| 12.2 | Scouting | 5A | ✔ | Entrenadores, ojeadores y prensa opinan de cada uno, cada cual con su acierto (`gimnasios_mundo_test`) |
| 12.3 | Descubrimiento de historias | 7 | ✔ | Mirando el archivo se descubren rachas, revanchas pendientes y a quién ganaste antes de que fuera alguien (`historia_partida_test`) |
| **13** | **Sistema de aficionados, comunidades y cultura deportiva** | | | |
| 13.1 | Tipos de aficionados | 5D | ✔ | Diez públicos distintos: `aficion.dart` (`aficion_test`) |
| 13.2 | Comportamiento colectivo | 5D | ✔ | Reaccionan a lo que pasa, cada uno a su manera: `aficion.dart` (`aficion_test`) |
| 13.3 | Evolución generacional | 5D | ✔ | La peña envejece y llega gente nueva: `aficion.dart` (`aficion_test`) |
| 13.4 | Popularidad no equivale a nivel deportivo | 5D | ✔ | Ser querido no sube nivel ni ranking: `aficion.dart` (`aficion_test`) |
| **14** | **Sistema de eventos y vida del ecosistema MMA** | | | |
| 14.1 | Eventos autónomos | 1 → 5C | ✔ | Títulos en todos los pesos (`cinturones_test`) y promotoras con caja y carácter (`promotoras_mundo_test`) |
| 14.2 | Consecuencias de los eventos | 1 → 5C | ✔ | Quiebras y fusiones con motivo escrito; la bolsa aplazada, si cierran, no se cobra (`promotoras_mundo_test`) |
| 14.3 | Mundo independiente | 1 → 5C | ✔ | El mundo se mueve sin ti: gimnasios, agencias y promotoras (`promotoras_mundo_test`, `gimnasios_mundo_test`) |
| 15 | Sistema de documentales, medios y archivo histórico | 5D → 7 | ✔ | Prensa y Tubo cuentan lo que hay en el archivo; crónica año a año (`historia_partida_test`) |
| **16** | **Sistema de legado y continuidad después de la retirada** | | | |
| 16.1 | Profesiones posteriores | 2 → 6 | ✔ | Cuatro oficios con escalones, metas, aptitud y 30 decisiones propias (`oficios_test`) |
| 16.2 | Continuidad del mundo | 2 → 6 | ✔ | Un solo reloj; tu familia y los sucesos siguen tras la retirada (`historias_test`, `oficios_test`) |
| 16.3 | Legado generacional | 7 | ✔ | Hijo peleador, alumnos y escuelas, con quién enseñó a quién (`eras.dart`, `historia_partida_test`) |
| 17 | Sistema de personalización y construcción de identidad | 4 → 7 | ✔ | Lo que decides te va haciendo (`vidas_distintas_test`), tu imagen y cómo te recuerdan (`legado.dart`) |
| 18 | Sistema de progresión y desbloqueo natural | 6 | ✔ | Escalones y metas en los cuatro oficios; puertas que abre lo que viviste (`oficios_test`) |
| 19 | Sistema de decisiones con consecuencias reales | 2 → 4 | ✔ | Más de 200 decisiones por etapas que cambian la partida de verdad: cada frase se lee y se comprueba (`loQueNoSeCumple`: `historias_de_la_carrera_test`, `historias_del_oficio_test`, `historias_que_vuelven_test`) |
| **20** | **Arquitectura: sistemas interconectados** | | | |
| 20.1 | Arquitectura de configuración | 1 | ✔ | `realismo_config_test`, `partidas_antiguas_test` |
| 20.2 | Compatibilidad y rendimiento | 1 → 8 | ✔ | Compilado, a los 40 años: un día 1 ms, un mes 5-9 ms, el cierre de año 92-137 ms y guardar 54-60 ms (`tool/sim/compilado.dart`). Solo quien tiene trato contigo lleva metas; el resto del mundo se resuelve en rápido. Falta medirlo en un móvil de verdad |
| 27 | Mundo MMA autónomo: una simulación que no gira alrededor del jugador | 1 → 5C | ✔ | Nada gira alrededor del jugador (`promotoras_mundo_test`, `gimnasios_mundo_test`, `cinturones_test`) |
| 28 | Gimnasios como instituciones con historia y personalidad | 5A | ✔ | Dueño, dinero, plantilla, historia, auge y cierre (`gimnasios_mundo_test`) |
| 29 | Entrenadores: biografía, capacidad docente y relaciones | 3 → 5A | ✔ | Todos los gimnasios tienen quien enseñe, con fama y docencia aparte (`gimnasios_mundo_test`, `tecnicos_partida_test`) |
| 30 | Equipo técnico, compañeros y dinámica interna del gimnasio | 5A | ✔ | Conflictos entre compañeros que acaban de formas distintas (`gimnasios_mundo_test`) |
| 31 | Desarrollo individual y potencial dinámico del peleador | 5A | ✔ | El techo sube o baja con causa, con topes por año y carrera (`gimnasios_mundo_test`) |
| 32 | Representantes individuales y agencias | 5B | ✔ | Oficinas que abren, crecen y cierran, cada una con carácter y mercado (`representantes_test`) |
| 33 | Carrera de agente y gestión de agencias como profesión | 5B → 6 | ✔ | Entrar en una agencia, hacerse socio o irse con quien quiera seguirte (`oficios_test`) |
| 34 | Carrera de promotor y gestión de organizaciones | 5C → 6 | ✔ | Fundar, comprar el nombre de una cerrada o venderla (`oficios_test`, `promotora_mas_test`) |
| 35 | Fama, legado, prestigio y estatus: dimensiones independientes | 7 | ✔ | Nivel, fama, legado, respeto y taquilla, por separado y sin sumarse (`legado.dart`, `historia_partida_test`) |
| 36 | Legado generacional y continuidad de las eras deportivas | 7 | ✔ | Épocas de cada cinturón y escuelas (`eras.dart`, `historia_partida_test`, `tool/sim/historia_sim_test.dart`) |
| 37 | Vitrina de trofeos, cinturones y distinciones | 7 | ✔ | Una ficha por cinturón con sus reinados y sus noches; nada se duplica ni se borra (`vitrina_test`, `historia_partida_test`) |
| 38 | Hall of Fame: historia real y futuras inducciones simuladas | 7 | ✔ | Los Eternos: muro por promotora y del MMA, votación anual y ceremonia. Empieza vacío (`historia_partida_test`) |
| 39 | Carrera multidisciplinar: el peleador puede competir en otros deportes | 7M | ✔ | 14 deportes y 55 organizaciones; se busca sin esperar a que llamen (`deportes_partida_test`, `deportes_pantalla_test`) |
| 40 | Récords independientes para cada disciplina | 7M | ✔ | Un récord por deporte, combate a combate; el de MMA no se toca (`deportes_partida_test`) |
| 41 | Adaptación entre disciplinas y desarrollo transferible | 7M | ✔ | La base de MMA ayuda, pero sus reglas se aprenden; el tiempo se le quita a la jaula (`deportes_partida_test`, `tatami_test`) |
| 42 | Organizaciones, mercado y ecosistema autónomo multidisciplinar | 7M | ✔ | Campeones, relevos, retiradas y gente que cruza a la jaula sin ti (`deportistas_test`, `tool/sim/deportes_sim_test.dart`) |
| 43 | Interfaz de carrera multidisciplinar | 7M | ✔ | App Otros deportes: lo tuyo, dónde competir, conversaciones, quién manda y todo junto (`deportes_pantalla_test`) |
| 44 | Arquitectura técnica de la ampliación | 2 → 7M | ✔ | `disciplinas.dart` es un registro: un deporte nuevo entra ahí. Una persona, un número (`deportes_partida_test`, `deportistas_test`) |
| **49** | **Sistema avanzado de aficionados, comunidades y cultura del MMA** | | | |
| 49.1 | Diferentes perfiles de aficionados | 5D | ✔ | Diez públicos distintos: `aficion.dart` (`aficion_test`) |
| 49.2 | Fidelidad, identificación y abandono | 5D | ✔ | Fidelidad aparte de los seguidores: se gana y se pierde: `aficion.dart` (`aficion_test`) |
| 49.3 | Comunidades y grupos de seguidores | 5D | ✔ | Peñas por país y estilo, con su vida: `aficion.dart` (`aficion_test`) |
| 49.4 | Rivalidades entre aficionados | 5D | ✔ | Peñas enfrentadas: `aficion.dart` (`aficion_test`) |
| 49.5 | Cambios generacionales | 5D | ✔ | La gente cambia con los años: `aficion.dart` (`aficion_test`) |
| 49.6 | Reacción colectiva ante acontecimientos | 5D | ✔ | Reaccionan a peleas, fichajes, promesas y mentiras: `aficion.dart` (`aficion_test`) |
| 49.7 | Influencia de los aficionados en el negocio | 5D | ✔ | Se nota en taquilla, marcas y tu promotora: `aficion.dart` (`aficion_test`) |
| 49.8 | Memoria cultural del universo | 5D | ✔ | Lo que recuerdan sale del archivo: `aficion.dart` (`aficion_test`) |
| **50** | **Sistema avanzado de potencial dinámico y descubrimiento del talento** | | | |
| 50.1 | Separación de conceptos | 5A | ✔ | `opiniones.dart` y `gimnasios_del_mundo.dart` (`gimnasios_mundo_test`) |
| 50.2 | El potencial debe poder cambiar | 5A | ✔ | `opiniones.dart` y `gimnasios_del_mundo.dart` (`gimnasios_mundo_test`) |
| 50.3 | Descubrimiento tardío del talento | 5A | ✔ | `opiniones.dart` y `gimnasios_del_mundo.dart` (`gimnasios_mundo_test`) |
| 50.4 | Potencial desaprovechado | 5A | ✔ | `opiniones.dart` y `gimnasios_del_mundo.dart` (`gimnasios_mundo_test`) |
| 50.5 | Entrenadores, scouts y errores de evaluación | 5A | ✔ | `opiniones.dart` y `gimnasios_del_mundo.dart` (`gimnasios_mundo_test`) |
| 50.6 | Decisiones que condicionan el desarrollo | 5A | ✔ | `opiniones.dart` y `gimnasios_del_mundo.dart` (`gimnasios_mundo_test`) |
| 50.7 | Evolución irregular y trayectorias diferentes | 5A | ✔ | `opiniones.dart` y `gimnasios_del_mundo.dart` (`gimnasios_mundo_test`) |
| **51** | **Separación estricta entre ser peleador, tener representante y ser agente** | | | |
| 51.1 | Funciones del representante del peleador | 5B | ✔ | Lo que hace por ti se nota y no cambia cada semana (`representantes_test`) |
| 51.2 | Personalidad y calidad del representante | 5B | ✔ | Cada uno con su manera de trabajar (`representantes_test`) |
| 51.3 | Conflictos de interés | 5B | ✔ | Si el rival también es suyo, decides tú (`representantes_test`) |
| 51.4 | Carrera independiente de agente | 5B | ✔ | Un peleador en activo no abre agencia (`representantes_test`) |
| 51.5 | Transición después de la retirada | 5B | ✔ | Quien te llevó te deja su agenda (`representantes_test`) |
| **52** | **Arquitectura de realismo configurable y profundidad independiente** | | | |
| 52.1 | Separar profundidad, automatización, activación y visibilidad | 1 → 10 | ✔ | Son cuatro ajustes distintos de cada sistema (`realismo_config_test`) |
| 52.2 | Perfiles de experiencia | 1 → 10 | ✔ | Ver 2.1 (`realismo_pantalla_test`) |
| 52.3 | Configuración individual de sistemas | 1 → 10 | ✔ | Ver 2.3 (`realismo_partida_test`) |
| 52.4 | Dependencias entre sistemas | 1 → 10 | ✔ | Ver 2.5; mil combinaciones al azar sin romper ninguna dependencia (`realismo_config_test`) |
| 52.5 | Cambios de configuración durante la partida | 1 → 10 | ✔ | Ver 2.7: tres cambios en mitad de una carrera, y la historia entera (`realismo_partida_test`) |
| 52.6 | Equilibrio y ausencia de ventajas injustas | 1 → 10 | ✔ | Ver 2.10 |
| 52.7 | Rendimiento y escalabilidad | 1 → 10 | ✔ | Ver 20.2; compilado, a los 40 años la partida ocupa 1,1-1,4 MB y 150 MB de memoria |

## 3. Escenarios obligatorios (§23 y §46)

| Escenario | Qué comprueba | Fase | Estado |
|---|---|---|---|
| A | Evolución de un prospecto | 5 | ✔ `gimnasios_mundo_test`: con quien enseña sube, sin cabeza baja, y siempre hay un porqué |
| B | Carrera irregular | 4 → 5 | ✔ `vidas_distintas_test` y `gimnasios_mundo_test` |
| C | Conflicto de gimnasio | 5 | ✔ `gimnasios_mundo_test`: el conflicto acaba de formas distintas y deja recuerdo |
| D | Retirada y segunda carrera | 6 | ✔ `oficios_test`: el mismo campeón puede servir para enseñar o no; los contactos ayudan |
| E | Mundo autónomo | 1 → 5 | ✔ `promotoras_mundo_test`, `gimnasios_mundo_test`, `representantes_test` y cuarenta años sin tocar nada (`tool/sim/decadas_test.dart`, `decadas_test`) |
| F | Memoria histórica | 2 → 7 | ✔ |
| G | Economía | 6 | ✔ `economia_personal_test` |
| H | Narrativa emergente | 3 | ✔ `tecnicos_partida_test`: una marcha hace dudar a otros |
| I | Experiencia rápida | 4 → 10 | ✔ Quince decisiones al año y el resto solo, sin perder el hilo (`realismo_partida_test`, `tool/sim/perfiles_test.dart`) |
| J | Experiencia hiperrealista | 10 | ✔ 24 sistemas a fondo y 34 decisiones al año, sin una diaria obligatoria (`realismo_partida_test`, `tool/sim/perfiles_test.dart`) |
| K | Configuración híbrida | 4 → 10 | ✔ `vidas_distintas_test`, `realismo_pantalla_test` |
| L | Cambio de configuración | 10 | ✔ De rápida a hiperrealista y vuelta, en mitad de una carrera y sin perder un hecho (`realismo_partida_test`, `realismo_pantalla_test`) |
| M | Prospecto que cambia de potencial | 5 | ✔ `gimnasios_mundo_test` |
| N | Entrenador con pasado de campeón pero poca capacidad docente | 5 | ✔ `tecnicos_partida_test` y `gimnasios_mundo_test` |
| O | Conflicto interno de gimnasio | 5 | ✔ `gimnasios_mundo_test`: si son los tuyos decides tú |
| P | Cambio de gimnasio y reencuentro | 3 → 5 | ✔ `tecnicos_partida_test`, `historias_test`: maestro, compañeros y rivales te recuerdan |
| Q | Peleador activo con representante | 5 | ✔ `representantes_test` |
| R | Carrera de agente | 6 | ✔ `oficios_test`: los clientes deciden si se quedan |
| S | Carrera de promotor | 6 | ✔ `oficios_test`, `promotora_mas_test`: crece o cierra |
| T | Legado sin campeonato | 7 | ✔ `historia_partida_test`: sin cinturón se puede entrar en el muro y ser respetado |
| U | Vitrina histórica | 7 | ✔ `vitrina_test`, `historia_partida_test`: ganar, defender, perder y mirar años después |
| V | Hall of Fame | 7 | ✔ `historia_partida_test`: criterios, votación, ceremonia y nadie inventado |
| W | Cambio voluntario de disciplina sin oferta previa | 7M | ✔ `deportes_partida_test`, `deportes_pantalla_test`: buscar, que te digan que no y por qué, o firmar |
| X | Oferta espontánea conservada | 7M | ✔ `boxeo_test`, `kickboxing_test`: llaman como antes |
| Y | Récords independientes | 7M | ✔ `deportes_partida_test` |
| Z | Adaptación entre deportes | 7M | ✔ `deportes_partida_test`, `tatami_test`, `tool/sim/deportes_sim_test.dart`: nadie llega y es élite |
| AA | Varias décadas de generaciones | 9 | ✔ Cuarenta años, siete partidas y los cinco modos: gente, edades, niveles y cinturones estables (`tool/sim/decadas_test.dart`) |

## 4. Reglas no negociables

Se repasan todas al cerrar cada fase. Una regla incumplida bloquea el cierre.

### §24
- [x] 1. No convertir BeStar MMA en una colección de menús independientes.
- [x] 2. No hacer que todo gire alrededor del jugador.
- [x] 3. No generar acontecimientos sin causas.
- [x] 4. No utilizar azar arbitrario para explicar la evolución.
- [x] 5. No hacer que todos los NPC se comporten igual.
- [x] 6. No convertir los rasgos de personalidad en simples etiquetas.
- [x] 7. No hacer que todas las decisiones tengan una recompensa inmediata.
- [x] 8. No repetir acontecimientos constantemente.
- [x] 9. No eliminar la historia de personajes que cambian de organización.
- [x] 10. No hacer que la fama equivalga automáticamente a nivel deportivo.
- [x] 11. No hacer que ser campeón garantice ser un buen entrenador.
- [x] 12. No hacer que un gran entrenador garantice desarrollar campeones.
- [x] 13. No hacer que todos los personajes tengan potencial de élite.
- [x] 14. No hacer que todos los peleadores progresen al mismo ritmo.
- [x] 15. No hacer que la retirada signifique terminar la partida.
- [x] 16. No obligar al jugador activo a gestionar una agencia o promotora completa.
- [x] 17. No permitir que el dinero elimine todas las decisiones económicas.
- [x] 18. No crear eventos que contradigan la historia.
- [x] 19. No crear sistemas que no afecten al juego.
- [x] 20. No romper funcionalidades existentes.
- [x] 21. No implementar todas las fases de golpe.
- [x] 22. No declarar terminado un sistema sin pruebas.
- [x] 23. No llenar la interfaz de indicadores innecesarios.
- [x] 24. No mostrar al jugador información que todavía no conoce.
- [x] 25. No sacrificar rendimiento por simular cada detalle de cada NPC.
- [x] 26. No obligar a todos los jugadores a utilizar el perfil hiperrealista.
- [x] 27. No confundir realismo con dificultad.
- [x] 28. No confundir simplificación con eliminación de coherencia.
- [x] 29. No hacer que las opciones de configuración generen ventajas deportivas injustas.
- [x] 30. No crear sistemas que dependan de otros que el jugador ha desactivado sin gestionar esa dependencia.
- [x] 31. No borrar datos históricos al cambiar la configuración.
- [x] 32. No imponer una configuración personalizada al jugador.
- [x] 33. No saturar al jugador con acontecimientos por tener activada la simulación profunda.
- [x] 34. No hacer que el modo rápido parezca una versión incompleta del juego.
- [x] 35. No hacer que el hiperrealismo se convierta en trabajo administrativo sin decisiones interesantes.

### §47
- [x] 36. No eliminar ni resumir los requisitos de los apartados originales.
- [x] 37. No reemplazar un sistema existente por una implementación paralela sin justificarlo y migrar sus datos.
- [x] 38. No convertir los gimnasios en simples multiplicadores de estadísticas.
- [x] 39. No asumir que un excampeón será automáticamente un gran entrenador.
- [x] 40. No hacer que todos los entrenadores tengan la misma filosofía, personalidad o capacidad docente.
- [x] 41. No tratar a los compañeros de gimnasio como personajes decorativos sin carrera propia.
- [x] 42. No borrar la historia de un gimnasio cuando el jugador se marcha o cuando el gimnasio cierra.
- [x] 43. No hacer que cambiar de gimnasio sea siempre positivo ni siempre negativo.
- [x] 44. No fijar el potencial como un destino inmutable.
- [x] 45. No confundir potencial estimado con capacidad actual o rendimiento reciente.
- [x] 46. No hacer que el entrenamiento mejore todas las habilidades de forma automática.
- [x] 47. No obligar al peleador activo a gestionar una agencia o promotora completa.
- [x] 48. No convertir a los clientes de una agencia en personajes obedientes sin objetivos propios.
- [x] 49. No permitir que un agente represente clientes incompatibles sin contemplar posibles conflictos de interés.
- [x] 50. No permitir que una promotora tenga recursos infinitos ni que organice eventos sin costes.
- [x] 51. No confundir fama, nivel actual, legado y prestigio histórico.
- [x] 52. No borrar el legado de un campeón cuando pierde el cinturón.
- [x] 53. No reiniciar el historial de un peleador al cambiar de organización.
- [x] 54. No generar trofeos, cinturones, defensas o premios que no se hayan conseguido.
- [x] 55. No duplicar títulos al cargar partidas, recalcular resultados o migrar datos.
- [x] 56. No copiar diseños, logotipos o marcas protegidas sin derechos.
- [x] 57. No inventar miembros reales de un Hall of Fame.
- [x] 58. No presentar una futura inducción simulada como un hecho histórico real.
- [x] 59. No hacer que el jugador entre automáticamente en un Hall of Fame por una única estadística.
- [x] 60. No exigir descendencia jugable para que exista legado generacional.
- [x] 61. No crear parentescos o linajes artificiales sin una base coherente.
- [x] 62. No eliminar las ofertas espontáneas de otras disciplinas al añadir la búsqueda activa.
- [x] 63. No exigir que llegue una oferta para que el jugador pueda explorar otra modalidad.
- [x] 64. No garantizar que una organización acepte al jugador solo porque este quiera competir.
- [x] 65. No mezclar los récords de disciplinas diferentes.
- [x] 66. No copiar reglas de MMA en todos los deportes.
- [x] 67. No presentar como jugable una disciplina que solo tiene una pantalla o un nombre.
- [x] 68. No convertir la experiencia en una disciplina en dominio automático de otra.
- [x] 69. No permitir calendarios deportivos incompatibles o preparación imposible.
- [x] 70. No duplicar al mismo peleador al crear una carrera en otra modalidad.
- [x] 71. No perder títulos, combates ni estadísticas al cambiar de deporte.
- [x] 72. No comparar directamente récords de modalidades diferentes sin contexto.
- [x] 73. No crear organizaciones vacías únicamente para aparentar amplitud de contenido.
- [x] 74. No mostrar información confidencial como si fuera pública.
- [x] 75. No saturar al jugador con tareas administrativas cuando ha elegido automatización.
- [x] 76. No utilizar datos ficticios para aparentar que una función está terminada.
- [x] 77. No marcar una fase como completada sin pruebas funcionales.
- [x] 78. No sacrificar la compatibilidad de partidas guardadas por acelerar una implementación.
- [x] 79. No permitir que una opción de realismo desactive silenciosamente dependencias necesarias.
- [x] 80. No dejar que la ampliación multidisciplinar rompa el sistema de carrera principal de MMA.

### §53
- [x] 53.1. No reducir los aficionados a una cifra de seguidores.
- [x] 53.2. No confundir popularidad con fidelidad.
- [x] 53.3. No hacer que todos los aficionados reaccionen igual.
- [x] 53.4. No generar comunidades sin identidad ni motivos.
- [x] 53.5. No hacer que las rivalidades entre aficionados aparezcan sin contexto.
- [x] 53.6. No olvidar la memoria histórica de las comunidades.
- [x] 53.7. No hacer que los aficionados desaparezcan cuando se retira su peleador favorito.
- [x] 53.8. No hacer que una derrota destruya automáticamente una comunidad.
- [x] 53.9. No hacer que la popularidad garantice oportunidades deportivas.
- [x] 53.10. No hacer que todos los peleadores tengan una progresión predecible.
- [x] 53.11. No tratar el potencial como una cifra inmutable.
- [x] 53.12. No confundir potencial estimado con techo real.
- [x] 53.13. No hacer que todos los entrenadores evalúen correctamente el talento.
- [x] 53.14. No hacer que entrenar siempre produzca mejoras.
- [x] 53.15. No hacer que cambiar de gimnasio sea siempre positivo.
- [x] 53.16. No hacer que el potencial aumente sin causas justificables.
- [x] 53.17. No hacer que los prospectos más prometedores tengan garantizado el éxito.
- [x] 53.18. No hacer que los peleadores modestos tengan prohibido convertirse en grandes deportistas.
- [x] 53.19. No obligar al peleador activo a administrar una agencia.
- [x] 53.20. No mezclar las responsabilidades de un representante con las de un promotor.
- [x] 53.21. No convertir la carrera de agente en una simple pantalla secundaria.
- [x] 53.22. No hacer que todos los representantes tengan la misma calidad y personalidad.
- [x] 53.23. No hacer que los representantes sean completamente obedientes.
- [x] 53.24. No eliminar los conflictos de interés entre clientes.
- [x] 53.25. No convertir la configuración de realismo en simples opciones visuales.
- [x] 53.26. No confundir profundidad con cantidad de menús.
- [x] 53.27. No hacer que la experiencia simplificada sea una versión incompleta.
- [x] 53.28. No hacer que el hiperrealismo obligue a realizar tareas administrativas sin interés.
- [x] 53.29. No borrar datos al modificar la configuración.
- [x] 53.30. No crear dependencias que rompan sistemas cuando se desactiva una funcionalidad.
- [x] 53.31. No conceder ventajas deportivas artificiales por elegir un perfil de simulación.
- [x] 53.32. No sacrificar rendimiento por simular constantemente cada detalle.
- [x] 53.33. No crear acontecimientos históricos que contradigan la información previamente registrada.
- [x] 53.34. No implementar estos apartados como sistemas aislados: deben conectarse con los sistemas existentes de reputación, economía, personajes, relaciones, organizaciones, medios y archivo histórico.

## 5. Control de cambios

### Fase 1 (22-12-2026)

Lo que ha cambiado del juego, además de lo previsto en el plan:

| Qué | Por qué | Prueba |
|---|---|---|
| `getChampion` de otro peso ya no apunta al campeón del tuyo | Fallo que salió al revivir los cinturones | `cinturones_test` |
| Nadie pelea dos veces el mismo mes | Regla 53.33: 146 casos en 70.000 peleas | `cinturones_test` |
| Dos apellidos antes que «Novato 180» | Al cabo de 15 años había campeones sin nombre | `nombres_agotados_test` |
| El marcador espera al vídeo del final | El resultado se leía antes de verlo | `momentos_en_video_test` |
| La oferta en el peso de al lado no repite a tus tres últimos rivales | Salía el 8 % de las veces y no lo miraba | `elite_matchmaking_test` |
| Tu puesto no baja por abrir la partida y mirar el ranking | Al cargar, empatabas con quien cerraba tu hueco | `partidas_antiguas_test` |
| En enero vuelven las promotoras quebradas y se acaba el dinero de los fondos | Lo de cada mes corre con enero como «mes 13»: con la carrera en marcha no pasaba nunca | `mercado_test` |
| Las noticias y el mercado ya no dicen «mes 13» | Lo mismo | `mercado_test` |
| Las ventajas de cada estilo y el «contra» del resultado se traducen | Salían en español en inglés y portugués | Visto en el emulador |
| Un cinturón vacante espera seis meses como mucho | A alguno le tocaban trece | `cinturones_test` |
| El país por el apellido, con un índice | Montar el mundo: de 0,37 s a 0,04 s, con 52.506 resultados idénticos | `nacionalidad_test` |
| Seis kickboxers cambian de nombre | Regla 56: se parecían a peleadores reales | `partidas_antiguas_test` |

**Reglas repasadas.** De las del apartado 4, la Fase 1 toca estas, y las cumple:

- 2, 25 y 53.32: los demás pesos tienen su propia historia, una vez al mes y sin coste apreciable por avance.
- 18, 53, 54, 55 y 53.33: un solo campeón por división, reinados que no se duplican al guardar ni al cargar.
- 20, 78 y 53.29: seis partidas de verdad de la versión 8 se abren, siguen y se guardan sin perder nada.
- 22, 76 y 77: cada cosa con su prueba. Lo que solo es un modelo de datos está a medias (◐), no cumplido.
- 27, 29, 53.25 y 53.31: la dificultad va aparte y ningún perfil la toca.
- 28, 30, 31, 79 y 53.30: apagar algo dice qué arrastra, y cambiar una opción apunta la fecha y no borra nada.
- 32 y 26: por defecto, el juego de siempre.

Las demás son de sistemas que aún no existen. Las casillas se marcan al acabar la ampliación, no fase a fase.

### Fase 3 (22-12-2026)

| Qué | Por qué | Prueba |
|---|---|---|
| El robo de antes (un aviso con dos botones) pasa a ser la historia entera | Riesgo del plan: no duplicar. Con el sistema apagado sigue el de antes | `tecnicos_partida_test`, `equipo_tecnico_test` |
| Sin capítulos a la vista, y cada carrera distinta | Petición del dueño del juego | `tecnicos_mil_historias_test` |
| Nunca se enseña una probabilidad | Se decide por lo que dice y cómo lo dice | `tecnicos_pantallas_test` |
| Con el sistema en automático se resuelve solo y va al buzón; en simplificado, dos botones | §2.4 | `tecnicos_partida_test` |

### Fase 4, más decisiones (22-12-2026)

| Qué | Por qué | Prueba |
|---|---|---|
| 54 decisiones que mueven tu techo, tu ritmo, tu gente o tu bolsillo | Petición del dueño: muchas, difíciles y de muchos tipos | `historias_del_oficio_test` |
| Si tu gimnasio cierra te vas a otro, y no vuelves salvo que lo salves; al de tu barrio le pasa una sola vez | Petición del dueño: nunca se pierde la partida | `historias_del_oficio_test` |
| Medio año en las montañas es estar allí: otro gimnasio, otra gente, sin peleas ni nada de casa | Petición del dueño: coherencia en cada detalle | `fuera_de_casa_test` |
| Las 80, repasadas una a una: ausencias, bajas, pagos al mes y gimnasios lejos | Varias frases contaban algo que luego no pasaba | `fuera_de_casa_test`, `historias_del_oficio_test` |
| Algo más de frecuencia sin repetir en la misma carrera | Petición del dueño | `tool/sim/historias_sim_test.dart` |
| Durante un rodaje el Inicio ya no espera la llamada de los promotores | Se vio en las capturas | `mi_vida_pantalla_test` |
| Las 50 decisiones del dueño, cada una en su situación y con cadenas a años vista | Petición del dueño: ninguna opción es siempre la buena | `historias_de_la_carrera_test` |
| Lo que dice cada respuesta, comprobado contra la partida | Petición del dueño: que las consecuencias pasen siempre | `test/apoyo/decisiones.dart` |
| El rival se rompe algo en la jaula: ir a por él o pedir que le miren | Decisión 42 | `historias_de_la_carrera_test` |
| Al retirarte, cómo te recuerdan: el cinturón y el cariño van por separado | Petición del dueño: campeón sin amigos o leyenda sin cinturón | `historias_de_la_carrera_test` |
| Si cambias de gimnasio mientras tu entrenador se lo piensa, la charla se cierra en el momento y te escribe | Visto en el emulador: seguía «pensándoselo» hasta el día siguiente | `tecnicos_partida_test` |
| En la lista de tu gente, quién paga a tu entrenador: su gimnasio, y tú solo la subida | Visto en el emulador: su sueldo no cuadraba a la vista con el Banco | `pantallas_360_test` |
| Con una baja, el Inicio no dice «Entrenando duro» | Visto en el emulador | `pantallas_360_test` |
| El diálogo del rival roto, en la pantalla de la pelea | Faltaba probar la pantalla, no solo el motor | `momentos_en_video_test` |
| Auditadas las 50 una a una: situación, consecuencias, cadenas e incertidumbre | Petición del dueño: que pasen todas | `historias_de_la_carrera_test` |
| Una pelea prometida es la próxima oferta. Antes salía seis de cada diez veces, y nunca si era la revancha contra tu último rival | Fallo encontrado en la auditoría | `historias_que_vuelven_test` |
| Esperar a la revancha cuesta: él te adelanta en el ranking | La decisión 18 no tenía precio | `historias_que_vuelven_test` |
| Diez decisiones que solo se abren por lo que hiciste años antes, y un contrato con letra pequeña | Petición del dueño: unas desbloquean otras | `historias_que_vuelven_test` |
| Los botones de una decisión, iguales y en orden variable | El primero salía en dorado y pulsarlo siempre daba más techo | `historias_que_vuelven_test` |

### Fase 5 (23-12-2026)

| Qué | Por qué | Prueba |
|---|---|---|
| Los gimnasios, las agencias y las promotoras tienen dinero, gente e historia, y abren o cierran por algo | §27-§34 | `gimnasios_mundo_test`, `representantes_test`, `promotoras_mundo_test` |
| El techo de cualquiera se mueve con causa y tope; quien opina se equivoca | §50 | `gimnasios_mundo_test` |
| La afición se separa de los seguidores; los creadores reales nunca difunden un rumor | §13 y §49 | `aficion_test` |
| Apagado, cada sistema deja la partida como iba | §2.4 | Las cuatro pruebas |

### Fase 6 (23-12-2026)

| Qué | Por qué | Prueba |
|---|---|---|
| El descubierto ya no se perdona: se debe, con cuotas y salida | §8.4 y el plan | `economia_personal_test` |
| Haber sido campeón no asegura ser buen entrenador, comentarista, promotor ni agente; se dice con palabras, nunca con una cifra | Escenario D | `oficios_test` |
| Trabajar en la agencia de otro y rescatar una promotora cerrada | §33 y §34 | `oficios_test` |
| 30 decisiones de oficio, nueve meses entre dos del mismo: eran 20 y se gastaban en año y medio | Medido con `tool/sim/oficios_sim_test.dart` | `oficios_test` |
| La pelea que consigues a un cliente se pelea, y la pierna tocada se nota en la jaula | Petición del dueño: lo que dice la frase, pasa | `oficios_test` |

### Fase 7 (23-12-2026)

| Qué | Por qué | Prueba |
|---|---|---|
| Perder el cinturón no lo quita de la pared; recuperarlo es otro reinado del mismo | §37 y escenario U | `vitrina_test` |
| El muro del mundo se llama los Eternos: el salón de la fama de siempre es el de tus carreras y sigue igual | §38 y el plan | `historia_partida_test` |
| Lo que prestas, vendes o regalas no está en casa hasta que vuelve | Petición del dueño: lo que dice la frase, pasa | `historia_partida_test` |

### Fase 7M (23-12-2026)

| Qué | Por qué | Prueba |
|---|---|---|
| 14 deportes con sus reglas, 55 organizaciones inventadas y unos 2.000 deportistas, 429 de ellos los mejores de cada deporte con el nombre retocado | Petición del dueño: que cada deporte quede bien cubierto | `deportistas_test`, `nombres_y_paquetes_test` |
| Los de tapiz tienen su propio combate: marcador, amonestaciones y torneo en un día | §47, regla 66: no copiar las reglas del MMA | `tatami_test`, `deportes_pantalla_test` |
| Una sola fecha a la vez, y un torneo no se aplaza: o llegas o va otro | Reglas 69 y 71 | `deportes_partida_test` |
| 15 decisiones: tu entrenador, la selección, la rodilla, el compañero en tu primera ronda, competir sin permiso... | Petición del dueño: difíciles y con consecuencias | `deportes_partida_test` |
| Con un torneo firmado, agenda, gimnasio y campamento hablan del torneo, sin pesaje ni rival que estudiar | Visto al repasar las pantallas | `deportes_pantalla_test` |

### Metas, fases 8 a 10 (23-12-2026)

| Qué | Por qué | Prueba |
|---|---|---|
| La gente de tu entorno persigue lo que quiere: se va, ficha, ayuda, trabaja o te nombra | §5.1: las metas existían y casi no movían nada | `metas_de_la_gente_test` |
| Cuatro decisiones cuando lo suyo choca con lo tuyo | §5.4 | `historias_de_la_carrera_test` |
| En Tus compañeros se lee lo que vas sabiendo de cada uno; quien se lo calla, tarda más | §5.3 y regla 24 | `metas_de_la_gente_test`, `mi_vida_pantalla_test` |
| Las plazas de una liga que cierra se quedan en su escalón | A cuarenta años el mundo perdía una quinta parte de su gente | `decadas_test` |
| Tu equipo renueva y ficha si la promotora la lleva él | En automático cerraba antes de dos años | `decadas_test` |
| Quedarte sin promotora, gimnasio, equipo o la persona a mitad de una historia no rompe nada | La grada y una exhibición cerraban el juego en casos raros | `a_mitad_de_todo_test` |
| Antes de cambiar de perfil se lee qué cambia, en grupos | Era una lista de 25 nombres | `realismo_pantalla_test` |

### Repaso de todas las fases y añadidos (23-12-2026)

| Qué | Por qué | Prueba |
|---|---|---|
| Los del mundo cambian de peso (y dejan el cinturón) y alguno vuelve de la retirada | Faltaba en las fases 1 y 9: en doce años, 75 cambios y 14 regresos | `idas_y_vueltas_test`, `decadas_test` |
| «Qué fue de…»: dónde está cada uno que se cruzó contigo, y los aniversarios de lo tuyo | §51 y regla 9 | `reportajes_test`, `historia_pantalla_test` |
| «A fondo» en Prensa: nueve clases de reportaje con lo que pasó de verdad | Documentales del mundo, que solo existían para ti | `reportajes_test`, `historia_pantalla_test` |
| La vitrina se filtra por deporte, peso, año y lo grande | §51 | `historia_pantalla_test` |
| La Agenda enseña todo lo que tiene fecha: cuotas, avales, exclusivas, préstamos, vetos, bajas y peleas habladas | Cada sistema guardaba su plazo sin decirlo | `agenda_test`, `pantallas_realismo_test` |
| Ocho decisiones con tu nombre y el de los tuyos (`historias_con_nombre.dart`); cada carrera trae las suyas | Petición del dueño: más cosas, y que cada carrera sea distinta | `historias_de_la_carrera_test`, `historias_que_vuelven_test`, `a_mitad_de_todo_test` |
| Opciones de la §44: con disciplinas o generaciones apagadas, la configuración dice qué pasa y qué se conserva | Repaso de la especificación | `realismo_config_test` |

## 6. Repaso final de las reglas (23-12-2026)

- **Causas y azar** (3, 4, 18, 53.5, 53.16): nada nace sin un hecho o una situación, y queda en el archivo con su causa.
  `historias_test`, `archivo_test`, `gimnasios_mundo_test`, `promotoras_mundo_test`.
- **Cada uno es distinto** (5, 6, 13, 14, 40, 41, 48, 53.3, 53.10, 53.22, 53.23): rasgos, metas y techos propios que deciden
  lo que hacen. `caracter_test`, `metas_de_la_gente_test`, `representantes_test`, `aficion_test`.
- **La afición** (53.1, 53.2, 53.4, 53.6-53.9): fidelidad aparte de los seguidores, peñas con motivo y memoria, y que te
  quieran no te sube en el ranking. `aficion_test`, `aficion_pantalla_test`.
- **Nada garantizado** (10-12, 39, 43, 53.15, 53.17, 53.18, 64, 68): `oficios_test`, `gimnasios_mundo_test`,
  `tecnicos_partida_test`, `deportes_partida_test`.
- **Techo y opinión** (38, 44-46, 53.11-53.14): el techo se mueve, cada uno lo ve a su manera y se equivoca, y entrenar sube lo
  que se entrena, si sube. `gimnasios_mundo_test`, `historias_del_oficio_test`.
- **Lo que decides** (7, 8, 33): ninguna opción dice lo que da, casi todas siguen después y las de una vez no se repiten.
  `historias_*_test`, `tool/sim/historias_sim_test.dart`.
- **Dinero** (17, 50): `economia_personal_test`, `promotoras_mundo_test`.
- **Activo, retirado o representante** (15, 16, 47, 49, 53.19-53.21, 53.24): `representantes_test`, `oficios_test`.
- **La historia no se pierde ni se inventa** (9, 42, 51-61): `historia_partida_test`, `vitrina_test`, `partidas_antiguas_test`,
  `nombres_y_paquetes_test`. Los Eternos empiezan vacíos.
- **Otros deportes** (62, 63, 65-67, 69-73, 80): `deportes_partida_test`, `deportistas_test`, `tatami_test`, `boxeo_test`,
  `kickboxing_test`.
- **Realismo elegido** (26-32, 34, 35, 75, 79, 53.25, 53.27-53.34): `realismo_config_test`, `realismo_partida_test`,
  `realismo_pantalla_test`, `tool/sim/perfiles_test.dart`.
- **Pantallas y lo que se sabe** (1, 2, 23, 24, 74, 53.26): el mundo se mueve sin ti, y cada ficha enseña lo que tú sabrías.
  `decadas_test`, `gimnasios_pantalla_test`, `metas_de_la_gente_test`.
- **El trabajo como se pidió** (19-22, 25, 36, 37, 76-78): por fases, cada requisito con su prueba, partidas de la versión 8
  abiertas y seguidas, y los tiempos medidos. `partidas_antiguas_test`, `tool/sim/compilado.dart`.
