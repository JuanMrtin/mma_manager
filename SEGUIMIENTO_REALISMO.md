# Registro de requisitos de la ampliación de realismo

*Sale de `ESPECIFICACION_REALISMO.md`, apartado por apartado. Al cerrar cada fase se repasa entero: ningún requisito
puede quedarse sin estado, sin fase y sin prueba. El plan está en `PLAN_REALISMO.md`.*

**Estados:** ○ no existe · ◐ a medias · ● ya estaba, se amplía · ✔ cumplido (con su prueba en la última columna)

**Ahora:** 57 sin empezar, 71 a medias, 9 que ya estaban, 2 cumplido(s) según la especificación (contando los escenarios).

## 1. Fases

| Fase | Estado |
|---|---|
| 0. Auditoría | ✔ |
| 1. Red de seguridad, cinturones y configuración | ✔ |
| 2. Identidad, memoria, relaciones, historias y un solo reloj | ✔ |
| 3 a 10 | Pendientes |

## 2. Requisitos

| § | Requisito | Fase | Estado | Nota o prueba |
|---|---|---|---|---|
| **2** | **Sistema de realismo configurable: cada jugador elige su experiencia** | | | |
| 2.1 | Perfiles de realismo predefinidos | 1 → 10 | ◐ | Cuatro perfiles en `realismo_config.dart` (`realismo_config_test`); sin pantalla y con tres sistemas que obedecen |
| 2.2 | Configuración personalizada | 1 → 10 | ◐ | `realismo_config.dart` (`realismo_config_test`); falta la pantalla |
| 2.3 | Opciones individuales de simulación | 1 → 10 | ◐ | 24 sistemas con activo, profundidad, gestión y avisos; obedecen mercado, eventos, escándalos, archivo y relaciones |
| 2.3.A | Vida personal | 1 → 10 | ○ | La clave existe; cada fase conecta la suya |
| 2.3.B | Relaciones | 1 → 10 | ◐ | Apagadas: nadie cambia, ni metas ni historias (`caracter_test`, `historias_test`); falta la pantalla |
| 2.3.C | Carrera deportiva | 1 → 10 | ○ | La clave existe; cada fase conecta la suya |
| 2.3.D | Mundo MMA | 1 → 10 | ○ | La clave existe; cada fase conecta la suya |
| 2.3.E | Economía | 1 → 10 | ○ | La clave existe; cada fase conecta la suya |
| 2.3.F | Medios y popularidad | 1 → 10 | ○ | La clave existe; cada fase conecta la suya |
| 2.3.G | Historia | 1 → 10 | ○ | La clave existe; cada fase conecta la suya |
| 2.4 | No confundir desactivar con automatizar | 1 → 10 | ◐ | `modoDe`: apagado, automático, simplificado o completo; cada sistema lo aplicará en su fase |
| 2.5 | Compatibilidad entre opciones | 1 → 10 | ◐ | `kDependencias` y `loQueArrastra` (mil cambios al azar sin romper ninguna); falta el aviso en pantalla |
| 2.6 | Presets editables | 1 → 10 | ◐ | El perfil es un punto de partida y la configuración lleva nombre; falta guardar varias |
| 2.7 | Cambiar opciones durante una partida | 1 → 10 | ◐ | `cambiar` apunta la fecha y no borra nada; falta la pantalla |
| 2.8 | Configuración de frecuencia y ritmo | 1 → 10 | ◐ | Cuatro frecuencias; la usan los eventos con decisión |
| 2.9 | Automatización inteligente | 1 → 10 | ◐ | Manual, asistida y automática en el modelo; ningún sistema las usa aún |
| 2.10 | El realismo no debe modificar arbitrariamente la dificultad | 1 → 10 | ◐ | Lesiones, economía y carrera larga van aparte; probado que ningún perfil las toca |
| **3** | **Simulación de vida y paso del tiempo** | | | |
| 3.1 | Etapas de la vida | 4 | ◐ | `vida.dart`, solo peleando |
| 3.2 | Acontecimientos vitales | 4 | ◐ | `vida.dart`, solo peleando |
| 3.3 | Vida personal y equilibrio | 4 | ◐ | `vida.dart`, solo peleando |
| 3.4 | Familia y entorno cercano | 4 | ◐ | `vida.dart`, solo peleando |
| **4** | **Sistema de personalidad profundo y evolutivo** | | | |
| 4.1 | Rasgos de personalidad | 2 → 4 | ◐ | 20 rasgos graduales en `caracter.dart` (`caracter_test`); falta que se vayan conociendo en pantalla |
| 4.2 | La personalidad debe cambiar | 2 → 4 | ◐ | Con la edad y lo vivido, distinto en cada uno (`caracter_test`) |
| 4.3 | Personalidad y comportamiento autónomo | 2 → 4 | ◐ | Decide cómo te contestan en las historias; el resto de decisiones, en las fases 3 y 4 |
| **5** | **Sistema de objetivos, sueños y motivaciones** | | | |
| 5.1 | Objetivos personales | 2 → 4 | ◐ | 17 metas (`caracter_test`); falta que muevan decisiones |
| 5.2 | Objetivos cambiantes | 2 → 4 | ◐ | Cambian con la situación y queda apuntado por qué (`Manager.mesDeLaGente`) |
| 5.3 | Objetivos ocultos | 2 → 4 | ◐ | `metaQueSeCalla`; falta poder descubrirlas |
| 5.4 | Conflictos entre objetivos | 2 → 4 | ◐ | `choquesDeMetas` los encuentra (`caracter_test`); faltan sus consecuencias |
| **6** | **Sistema de relaciones y memoria social** | | | |
| 6.1 | Tipos de relaciones | 2 → 4 | ◐ | 13 tipos, en una dirección, en `relaciones.dart` (`caracter_test`) |
| 6.2 | Memoria de acontecimientos | 2 → 4 | ◐ | La relación sale de los hechos del archivo (`archivo_test`); más tipos de hecho, en cada fase |
| 6.3 | Reencuentros | 2 → 4 | ◐ | Antiguo rival y antiguo compañero de trabajo (`historias_test`); solo peleando o entrenando, aún no desde los negocios |
| **7** | **Sistema de reputación y percepción social** | | | |
| 7.1 | Reputaciones | 4 → 7 | ◐ | Reputación, prensa, tirón, promotoras |
| 7.2 | Percepción y realidad | 4 → 7 | ◐ | Reputación, prensa, tirón, promotoras |
| 7.3 | Consecuencias | 4 → 7 | ◐ | Reputación, prensa, tirón, promotoras |
| **8** | **Sistema de economía personal y patrimonio** | | | |
| 8.1 | Ingresos | 6 | ● | `patrimonio.dart`; falta deuda real y malas decisiones |
| 8.2 | Gastos | 6 | ● | `patrimonio.dart`; falta deuda real y malas decisiones |
| 8.3 | Patrimonio y decisiones económicas | 6 | ● | `patrimonio.dart`; falta deuda real y malas decisiones |
| 8.4 | Mala gestión económica | 6 | ● | `patrimonio.dart`; falta deuda real y malas decisiones |
| **9** | **Sistema de hitos, logros y recuerdos** | | | |
| 9.1 | Hitos deportivos | 7 | ◐ | `hitos.dart`, sin lugar ni personajes |
| 9.2 | Hitos personales y profesionales | 7 | ◐ | `hitos.dart`, sin lugar ni personajes |
| 9.3 | Recuerdos destacados | 7 | ◐ | `hitos.dart`, sin lugar ni personajes |
| **10** | **Sistema de narrativa emergente y acontecimientos encadenados** | | | |
| 10.1 | Causas antes que acontecimientos | 2 → 7 | ◐ | Cada hecho guarda su causa y las historias nacen de uno; los unos 40 eventos sueltos de antes siguen sin causa |
| 10.2 | Historias con múltiples desenlaces | 2 → 7 | ◐ | Doce historias por etapas; lo que sigue depende de lo que hiciste, de cómo es el otro y de lo que pasó (`historias_test`, `historias_escenas_test`) |
| 10.3 | Narrador contextual | 2 → 7 | ◐ | El reencuentro cuenta cuándo fue, quién ganó y qué había en juego |
| 10.4 | Variedad narrativa | 2 → 7 | ◐ | Enfriamiento por persona, por tipo y entre historias; doce tipos; sale 2,8 al año (`tool/sim/historias_sim_test.dart`). Falta más texto |
| **11** | **Sistema de calendario, rutinas y gestión del tiempo** | | | |
| 11.1 | Agenda | 4 | ◐ | Días y campamento; sin delegación |
| 11.2 | Tiempo limitado | 4 | ◐ | Días y campamento; sin delegación |
| 11.3 | Delegación | 4 | ◐ | Días y campamento; sin delegación |
| **12** | **Sistema de información, investigación y descubrimiento** | | | |
| 12.1 | Información imperfecta | 5A | ◐ | `techo.dart`, ojeadores |
| 12.2 | Scouting | 5A | ◐ | `techo.dart`, ojeadores |
| 12.3 | Descubrimiento de historias | 7 | ○ |  |
| **13** | **Sistema de aficionados, comunidades y cultura deportiva** | | | |
| 13.1 | Tipos de aficionados | 5D | ○ | Solo seguidores y tirón |
| 13.2 | Comportamiento colectivo | 5D | ○ | Solo seguidores y tirón |
| 13.3 | Evolución generacional | 5D | ○ | Solo seguidores y tirón |
| 13.4 | Popularidad no equivale a nivel deportivo | 5D | ○ | Solo seguidores y tirón |
| **14** | **Sistema de eventos y vida del ecosistema MMA** | | | |
| 14.1 | Eventos autónomos | 1 → 5C | ◐ | Los títulos se pelean en todos los pesos (`cinturones_test`); lo demás, en 5C |
| 14.2 | Consecuencias de los eventos | 1 → 5C | ◐ | Los títulos se pelean en todos los pesos (`cinturones_test`); lo demás, en 5C |
| 14.3 | Mundo independiente | 1 → 5C | ◐ | Los títulos se pelean en todos los pesos (`cinturones_test`); lo demás, en 5C |
| 15 | Sistema de documentales, medios y archivo histórico | 5D → 7 | ● | Prensa y Tubo; falta beber del archivo |
| **16** | **Sistema de legado y continuidad después de la retirada** | | | |
| 16.1 | Profesiones posteriores | 2 → 6 | ● | Cuatro oficios |
| 16.2 | Continuidad del mundo | 2 → 6 | ● | Un solo reloj: retirado, el mundo sigue igual (`historias_test`); faltan tu familia y los sucesos |
| 16.3 | Legado generacional | 7 | ◐ | Hijo peleador, pupilos |
| 17 | Sistema de personalización y construcción de identidad | 4 → 7 | ◐ | `imagen.dart`, estilo, base |
| 18 | Sistema de progresión y desbloqueo natural | 6 | ◐ | Metas de negocio, logros |
| 19 | Sistema de decisiones con consecuencias reales | 2 → 4 | ◐ | Las historias por etapas se acuerdan de lo que hiciste (`historias_escenas_test`); ir de sparring cuesta ocho días, cansa y puede lesionar (`de_sparring_test`); lo que da un suceso ya no se borra al entrenar; faltan las decisiones de película (familia, amigos, traiciones): fases 3 a 7, en `PLAN_REALISMO.md` |
| **20** | **Arquitectura: sistemas interconectados** | | | |
| 20.1 | Arquitectura de configuración | 1 | ✔ | `realismo_config_test`, `partidas_antiguas_test` |
| 20.2 | Compatibilidad y rendimiento | 1 → 8 | ◐ | `tool/sim/mundo_largo_test.dart`: el avance no se nota y el guardado crece un 24 % en 30 años con el archivo. Solo quien tiene trato contigo lleva metas; los niveles de simulación, en la Fase 8 |
| 27 | Mundo MMA autónomo: una simulación que no gira alrededor del jugador | 1 → 5C | ◐ | Títulos de todos los pesos sin mirar al jugador (`cinturones_test`) |
| 28 | Gimnasios como instituciones con historia y personalidad | 5A | ◐ | 14 gimnasios fijos; el tuyo evoluciona |
| 29 | Entrenadores: biografía, capacidad docente y relaciones | 3 → 5A | ◐ | Sin estado ni biografía |
| 30 | Equipo técnico, compañeros y dinámica interna del gimnasio | 5A | ◐ | Química y normas del establo |
| 31 | Desarrollo individual y potencial dinámico del peleador | 5A | ◐ | Techo casi fijo |
| 32 | Representantes individuales y agencias | 5B | ◐ | 7 agentes |
| 33 | Carrera de agente y gestión de agencias como profesión | 5B → 6 | ● | `agencia_pro.dart` |
| 34 | Carrera de promotor y gestión de organizaciones | 5C → 6 | ● | `promotora_pro.dart` |
| 35 | Fama, legado, prestigio y estatus: dimensiones independientes | 7 | ◐ | `legacyScore` lo mezcla todo |
| 36 | Legado generacional y continuidad de las eras deportivas | 7 | ◐ | Alumnos e hijos sin linaje |
| 37 | Vitrina de trofeos, cinturones y distinciones | 7 | ○ |  |
| 38 | Hall of Fame: historia real y futuras inducciones simuladas | 7 | ○ | El salón actual es de tus carreras |
| 39 | Carrera multidisciplinar: el peleador puede competir en otros deportes | 7M | ◐ | Boxeo, kickboxing y grappling |
| 40 | Récords independientes para cada disciplina | 7M | ◐ | Boxeo y kickboxing van aparte |
| 41 | Adaptación entre disciplinas y desarrollo transferible | 7M | ○ |  |
| 42 | Organizaciones, mercado y ecosistema autónomo multidisciplinar | 7M | ○ |  |
| 43 | Interfaz de carrera multidisciplinar | 7M | ○ |  |
| 44 | Arquitectura técnica de la ampliación | 2 → 7M | ◐ | Identidad, archivo, relaciones e historias, sin interfaz y cada uno con sus pruebas; falta lo de las disciplinas |
| **49** | **Sistema avanzado de aficionados, comunidades y cultura del MMA** | | | |
| 49.1 | Diferentes perfiles de aficionados | 5D | ○ |  |
| 49.2 | Fidelidad, identificación y abandono | 5D | ○ |  |
| 49.3 | Comunidades y grupos de seguidores | 5D | ○ |  |
| 49.4 | Rivalidades entre aficionados | 5D | ○ |  |
| 49.5 | Cambios generacionales | 5D | ○ |  |
| 49.6 | Reacción colectiva ante acontecimientos | 5D | ○ |  |
| 49.7 | Influencia de los aficionados en el negocio | 5D | ○ |  |
| 49.8 | Memoria cultural del universo | 5D | ○ |  |
| **50** | **Sistema avanzado de potencial dinámico y descubrimiento del talento** | | | |
| 50.1 | Separación de conceptos | 5A | ◐ | Techo casi fijo; el rango nunca falla |
| 50.2 | El potencial debe poder cambiar | 5A | ◐ | Techo casi fijo; el rango nunca falla |
| 50.3 | Descubrimiento tardío del talento | 5A | ◐ | Techo casi fijo; el rango nunca falla |
| 50.4 | Potencial desaprovechado | 5A | ◐ | Techo casi fijo; el rango nunca falla |
| 50.5 | Entrenadores, scouts y errores de evaluación | 5A | ◐ | Techo casi fijo; el rango nunca falla |
| 50.6 | Decisiones que condicionan el desarrollo | 5A | ◐ | Techo casi fijo; el rango nunca falla |
| 50.7 | Evolución irregular y trayectorias diferentes | 5A | ◐ | Techo casi fijo; el rango nunca falla |
| **51** | **Separación estricta entre ser peleador, tener representante y ser agente** | | | |
| 51.1 | Funciones del representante del peleador | 5B | ◐ |  |
| 51.2 | Personalidad y calidad del representante | 5B | ◐ |  |
| 51.3 | Conflictos de interés | 5B | ◐ |  |
| 51.4 | Carrera independiente de agente | 5B | ◐ |  |
| 51.5 | Transición después de la retirada | 5B | ◐ |  |
| **52** | **Arquitectura de realismo configurable y profundidad independiente** | | | |
| 52.1 | Separar profundidad, automatización, activación y visibilidad | 1 → 10 | ○ |  |
| 52.2 | Perfiles de experiencia | 1 → 10 | ○ |  |
| 52.3 | Configuración individual de sistemas | 1 → 10 | ○ |  |
| 52.4 | Dependencias entre sistemas | 1 → 10 | ○ |  |
| 52.5 | Cambios de configuración durante la partida | 1 → 10 | ○ |  |
| 52.6 | Equilibrio y ausencia de ventajas injustas | 1 → 10 | ○ |  |
| 52.7 | Rendimiento y escalabilidad | 1 → 10 | ○ |  |

## 3. Escenarios obligatorios (§23 y §46)

| Escenario | Qué comprueba | Fase | Estado |
|---|---|---|---|
| A | Evolución de un prospecto | 5 | ○ |
| B | Carrera irregular | 4 | ○ |
| C | Conflicto de gimnasio | 5 | ○ |
| D | Retirada y segunda carrera | 6 | ○ |
| E | Mundo autónomo | 1 → 5 | ○ |
| F | Memoria histórica | 2 → 7 | ✔ |
| G | Economía | 6 | ○ |
| H | Narrativa emergente | 3 | ○ |
| I | Experiencia rápida | 4 → 10 | ○ |
| J | Experiencia hiperrealista | 10 | ○ |
| K | Configuración híbrida | 4 → 10 | ○ |
| L | Cambio de configuración | 10 | ○ |
| M | Prospecto que cambia de potencial | 5 | ○ |
| N | Entrenador con pasado de campeón pero poca capacidad docente | 5 | ○ |
| O | Conflicto interno de gimnasio | 5 | ○ |
| P | Cambio de gimnasio y reencuentro | 3 → 5 | ○ |
| Q | Peleador activo con representante | 5 | ○ |
| R | Carrera de agente | 6 | ○ |
| S | Carrera de promotor | 6 | ○ |
| T | Legado sin campeonato | 7 | ○ |
| U | Vitrina histórica | 7 | ○ |
| V | Hall of Fame | 7 | ○ |
| W | Cambio voluntario de disciplina sin oferta previa | 7M | ○ |
| X | Oferta espontánea conservada | 7M | ○ |
| Y | Récords independientes | 7M | ○ |
| Z | Adaptación entre deportes | 7M | ○ |
| AA | Varias décadas de generaciones | 9 | ○ |

## 4. Reglas no negociables

Se repasan todas al cerrar cada fase. Una regla incumplida bloquea el cierre.

### §24
- [ ] 1. No convertir BeStar MMA en una colección de menús independientes.
- [ ] 2. No hacer que todo gire alrededor del jugador.
- [ ] 3. No generar acontecimientos sin causas.
- [ ] 4. No utilizar azar arbitrario para explicar la evolución.
- [ ] 5. No hacer que todos los NPC se comporten igual.
- [ ] 6. No convertir los rasgos de personalidad en simples etiquetas.
- [ ] 7. No hacer que todas las decisiones tengan una recompensa inmediata.
- [ ] 8. No repetir acontecimientos constantemente.
- [ ] 9. No eliminar la historia de personajes que cambian de organización.
- [ ] 10. No hacer que la fama equivalga automáticamente a nivel deportivo.
- [ ] 11. No hacer que ser campeón garantice ser un buen entrenador.
- [ ] 12. No hacer que un gran entrenador garantice desarrollar campeones.
- [ ] 13. No hacer que todos los personajes tengan potencial de élite.
- [ ] 14. No hacer que todos los peleadores progresen al mismo ritmo.
- [ ] 15. No hacer que la retirada signifique terminar la partida.
- [ ] 16. No obligar al jugador activo a gestionar una agencia o promotora completa.
- [ ] 17. No permitir que el dinero elimine todas las decisiones económicas.
- [ ] 18. No crear eventos que contradigan la historia.
- [ ] 19. No crear sistemas que no afecten al juego.
- [ ] 20. No romper funcionalidades existentes.
- [ ] 21. No implementar todas las fases de golpe.
- [ ] 22. No declarar terminado un sistema sin pruebas.
- [ ] 23. No llenar la interfaz de indicadores innecesarios.
- [ ] 24. No mostrar al jugador información que todavía no conoce.
- [ ] 25. No sacrificar rendimiento por simular cada detalle de cada NPC.
- [ ] 26. No obligar a todos los jugadores a utilizar el perfil hiperrealista.
- [ ] 27. No confundir realismo con dificultad.
- [ ] 28. No confundir simplificación con eliminación de coherencia.
- [ ] 29. No hacer que las opciones de configuración generen ventajas deportivas injustas.
- [ ] 30. No crear sistemas que dependan de otros que el jugador ha desactivado sin gestionar esa dependencia.
- [ ] 31. No borrar datos históricos al cambiar la configuración.
- [ ] 32. No imponer una configuración personalizada al jugador.
- [ ] 33. No saturar al jugador con acontecimientos por tener activada la simulación profunda.
- [ ] 34. No hacer que el modo rápido parezca una versión incompleta del juego.
- [ ] 35. No hacer que el hiperrealismo se convierta en trabajo administrativo sin decisiones interesantes.

### §47
- [ ] 36. No eliminar ni resumir los requisitos de los apartados originales.
- [ ] 37. No reemplazar un sistema existente por una implementación paralela sin justificarlo y migrar sus datos.
- [ ] 38. No convertir los gimnasios en simples multiplicadores de estadísticas.
- [ ] 39. No asumir que un excampeón será automáticamente un gran entrenador.
- [ ] 40. No hacer que todos los entrenadores tengan la misma filosofía, personalidad o capacidad docente.
- [ ] 41. No tratar a los compañeros de gimnasio como personajes decorativos sin carrera propia.
- [ ] 42. No borrar la historia de un gimnasio cuando el jugador se marcha o cuando el gimnasio cierra.
- [ ] 43. No hacer que cambiar de gimnasio sea siempre positivo ni siempre negativo.
- [ ] 44. No fijar el potencial como un destino inmutable.
- [ ] 45. No confundir potencial estimado con capacidad actual o rendimiento reciente.
- [ ] 46. No hacer que el entrenamiento mejore todas las habilidades de forma automática.
- [ ] 47. No obligar al peleador activo a gestionar una agencia o promotora completa.
- [ ] 48. No convertir a los clientes de una agencia en personajes obedientes sin objetivos propios.
- [ ] 49. No permitir que un agente represente clientes incompatibles sin contemplar posibles conflictos de interés.
- [ ] 50. No permitir que una promotora tenga recursos infinitos ni que organice eventos sin costes.
- [ ] 51. No confundir fama, nivel actual, legado y prestigio histórico.
- [ ] 52. No borrar el legado de un campeón cuando pierde el cinturón.
- [ ] 53. No reiniciar el historial de un peleador al cambiar de organización.
- [ ] 54. No generar trofeos, cinturones, defensas o premios que no se hayan conseguido.
- [ ] 55. No duplicar títulos al cargar partidas, recalcular resultados o migrar datos.
- [ ] 56. No copiar diseños, logotipos o marcas protegidas sin derechos.
- [ ] 57. No inventar miembros reales de un Hall of Fame.
- [ ] 58. No presentar una futura inducción simulada como un hecho histórico real.
- [ ] 59. No hacer que el jugador entre automáticamente en un Hall of Fame por una única estadística.
- [ ] 60. No exigir descendencia jugable para que exista legado generacional.
- [ ] 61. No crear parentescos o linajes artificiales sin una base coherente.
- [ ] 62. No eliminar las ofertas espontáneas de otras disciplinas al añadir la búsqueda activa.
- [ ] 63. No exigir que llegue una oferta para que el jugador pueda explorar otra modalidad.
- [ ] 64. No garantizar que una organización acepte al jugador solo porque este quiera competir.
- [ ] 65. No mezclar los récords de disciplinas diferentes.
- [ ] 66. No copiar reglas de MMA en todos los deportes.
- [ ] 67. No presentar como jugable una disciplina que solo tiene una pantalla o un nombre.
- [ ] 68. No convertir la experiencia en una disciplina en dominio automático de otra.
- [ ] 69. No permitir calendarios deportivos incompatibles o preparación imposible.
- [ ] 70. No duplicar al mismo peleador al crear una carrera en otra modalidad.
- [ ] 71. No perder títulos, combates ni estadísticas al cambiar de deporte.
- [ ] 72. No comparar directamente récords de modalidades diferentes sin contexto.
- [ ] 73. No crear organizaciones vacías únicamente para aparentar amplitud de contenido.
- [ ] 74. No mostrar información confidencial como si fuera pública.
- [ ] 75. No saturar al jugador con tareas administrativas cuando ha elegido automatización.
- [ ] 76. No utilizar datos ficticios para aparentar que una función está terminada.
- [ ] 77. No marcar una fase como completada sin pruebas funcionales.
- [ ] 78. No sacrificar la compatibilidad de partidas guardadas por acelerar una implementación.
- [ ] 79. No permitir que una opción de realismo desactive silenciosamente dependencias necesarias.
- [ ] 80. No dejar que la ampliación multidisciplinar rompa el sistema de carrera principal de MMA.

### §53
- [ ] 53.1. No reducir los aficionados a una cifra de seguidores.
- [ ] 53.2. No confundir popularidad con fidelidad.
- [ ] 53.3. No hacer que todos los aficionados reaccionen igual.
- [ ] 53.4. No generar comunidades sin identidad ni motivos.
- [ ] 53.5. No hacer que las rivalidades entre aficionados aparezcan sin contexto.
- [ ] 53.6. No olvidar la memoria histórica de las comunidades.
- [ ] 53.7. No hacer que los aficionados desaparezcan cuando se retira su peleador favorito.
- [ ] 53.8. No hacer que una derrota destruya automáticamente una comunidad.
- [ ] 53.9. No hacer que la popularidad garantice oportunidades deportivas.
- [ ] 53.10. No hacer que todos los peleadores tengan una progresión predecible.
- [ ] 53.11. No tratar el potencial como una cifra inmutable.
- [ ] 53.12. No confundir potencial estimado con techo real.
- [ ] 53.13. No hacer que todos los entrenadores evalúen correctamente el talento.
- [ ] 53.14. No hacer que entrenar siempre produzca mejoras.
- [ ] 53.15. No hacer que cambiar de gimnasio sea siempre positivo.
- [ ] 53.16. No hacer que el potencial aumente sin causas justificables.
- [ ] 53.17. No hacer que los prospectos más prometedores tengan garantizado el éxito.
- [ ] 53.18. No hacer que los peleadores modestos tengan prohibido convertirse en grandes deportistas.
- [ ] 53.19. No obligar al peleador activo a administrar una agencia.
- [ ] 53.20. No mezclar las responsabilidades de un representante con las de un promotor.
- [ ] 53.21. No convertir la carrera de agente en una simple pantalla secundaria.
- [ ] 53.22. No hacer que todos los representantes tengan la misma calidad y personalidad.
- [ ] 53.23. No hacer que los representantes sean completamente obedientes.
- [ ] 53.24. No eliminar los conflictos de interés entre clientes.
- [ ] 53.25. No convertir la configuración de realismo en simples opciones visuales.
- [ ] 53.26. No confundir profundidad con cantidad de menús.
- [ ] 53.27. No hacer que la experiencia simplificada sea una versión incompleta.
- [ ] 53.28. No hacer que el hiperrealismo obligue a realizar tareas administrativas sin interés.
- [ ] 53.29. No borrar datos al modificar la configuración.
- [ ] 53.30. No crear dependencias que rompan sistemas cuando se desactiva una funcionalidad.
- [ ] 53.31. No conceder ventajas deportivas artificiales por elegir un perfil de simulación.
- [ ] 53.32. No sacrificar rendimiento por simular constantemente cada detalle.
- [ ] 53.33. No crear acontecimientos históricos que contradigan la información previamente registrada.
- [ ] 53.34. No implementar estos apartados como sistemas aislados: deben conectarse con los sistemas existentes de reputación, economía, personajes, relaciones, organizaciones, medios y archivo histórico.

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
