# Ampliación de BeStar MMA: diagnóstico y plan por fases

*22 de diciembre de 2026. Fase 0 (auditoría) de `BESTAR_MMA_MASTER_SPEC_COMPLETO.md`, leída entera (§1-53).
No se ha modificado código del juego. Los números de fase son los de la especificación (§21).*

---

## 1. Resumen

1. **La base es mucho más completa de lo que la especificación supone.** De los 25 sistemas de la tabla (§5), 5 están
   hechos y solo se amplían, 15 están a medias y 5 no existen (configuración por perfiles, identidad persistente,
   aficionados con comunidades, vitrina de cinturones y Hall of Fame del mundo).
2. **Lo que falta casi siempre es lo mismo, y es de cimientos:** los personajes se identifican por su nombre, el
   mundo recuerda muy poco, los NPC no tienen personalidad ni objetivos propios y los acontecimientos no se
   encadenan. Por eso la Fase 2 es la que más condiciona el resto.
3. **Hay un fallo que conviene arreglar antes de nada:** fuera de tu categoría de peso, los cinturones se van
   quedando sin campeón y nadie los hereda. A los 20 años de partida solo tu peso conserva campeones (§3).
4. **Nada obliga a rehacer el juego.** El plan conserva `Manager`, el guardado, el motor de pelea y todas las
   pantallas. Los sistemas nuevos entran como módulos sin interfaz, igual que los que ya hay.

---

## 2. Qué se ha comprobado

| Comprobación | Resultado |
|---|---|
| Analizador | 0 errores, 0 avisos, 47 notas de estilo |
| Batería de pruebas (173 entradas en `test/`) | 1.181 pasan, 48 se omiten, 2 fallan (falta el último tramo por terminar) |
| Un avance (2 días), media de 30 años | 11-14 ms |
| Cierre de año | 320-580 ms |
| Guardar la partida | 210-320 ms |
| Tamaño del guardado, año 1 → año 30 | partida 123 → 279 KB; mundo 0,9 → 1,3 MB |
| Peleadores en el mundo, año 1 → año 30 | 14.486 → 14.611 (estable) |

Las medidas de tiempo son de este ordenador y en modo de pruebas. Sirven para comparar antes y después; en un
móvil hay que volver a medir. El mundo no se degrada con los años: es un buen punto de partida para la Fase 9.

**Las tres pruebas que fallaban al empezar** (resueltas en la Fase 1):
- `momentos_en_video_test`: mi causa probable no era la única. El vídeo se abría tarde y, mientras tanto, la pantalla ya
  contaba el final: un fallo del juego, corregido.
- `peso_test`: azar, y la multa que sube por reincidir. Ahora va con semilla y sin la memoria de la promotora.
- `todas_las_ligas_test`: no contaba con el título de la CWL que empieza vacante a propósito.

---

## 3. Fallo encontrado: los cinturones de los otros pesos desaparecen

Campeones por categoría, con 36 ligas que reparten título y el jugador en peso ligero:

| Año | Ligero (el tuyo) | Los otros siete pesos |
|---|---|---|
| 0 | 36 | 34-36 cada uno |
| 5 | 33 | 12-18 |
| 10 | 31 | 2-8 |
| 15 | 31 | 0-3 |
| 20 | 31 | 0, salvo un campeón en el mosca |

En la UFA, el pluma se queda sin campeón el primer año y al año 15 solo hay campeón en el ligero.

**Por qué:**
- Las peleas por el título entre NPC solo se simulan en el peso del jugador
  ([manager.dart:18795](lib/manager.dart:18795)). Las de ranking, igual ([manager.dart:21282](lib/manager.dart:21282)).
- El cierre de año reparte los puestos del 1 al 15 y aparta a quien ya es campeón, pero no corona a nadie cuando
  el campeón se retira o se marcha ([world_sim.dart:1455](lib/world_sim.dart:1455)).
- El hueco solo se rellena en la división que se está mirando, que es siempre la tuya
  ([manager.dart:18646](lib/manager.dart:18646)).

**A qué afecta:** historia de los cinturones (solo la tuya se registra), libra por libra, peleadores de tu establo,
clientes de tu agencia y, si cambias de peso, un campeón que aparece de golpe sin haber peleado.

**Por qué va primero:** la vitrina, el Hall of Fame, los récords y las eras históricas se construyen sobre esos
datos. Sin campeones no hay historia que archivar.

---

## 4. Diagnóstico de la arquitectura

### 4.1. Lo que funciona y se conserva

- **Reglas separadas de la interfaz.** Más de 60 módulos en `lib/*.dart` sin UI, con sus pruebas. Es el patrón que
  seguirán todos los sistemas nuevos.
- **Guardado sólido:** versión, copia de seguridad, mundo aparte comprimido, tres ranuras y pelea interrumpida.
- **Mundo real:** retiradas, promesas, ascensos, cortes, fichajes, quiebras y fusiones de promotoras.
- **Profesiones completas:** peleador, entrenador, promotor, agente y comentarista, también desde cero.
- **Otras disciplinas con motor propio:** boxeo, kickboxing y grappling, con récord aparte.

### 4.2. Los seis límites que condicionan el plan

| # | Límite | Consecuencia | Dónde |
|---|---|---|---|
| L1 | **La identidad es el nombre.** `Fighter` no tiene id; relaciones, contratos, reinados y clientes guardan texto. El rival firmado es una copia. | No se puede dar memoria fiable a nadie. Dos homónimos se confunden. | `fighter.dart`, `manager.dart`, `save_game.dart` |
| L2 | **La historia se recorta.** Un NPC recuerda 5 peleas; hay 300 leyendas con una línea cada una; un reinado no guarda rival, evento ni motivo del final. | Sin vitrina, Hall of Fame, linajes ni reencuentros con datos reales. | `world_sim.dart:705`, `premios.dart`, `hitos.dart` |
| L3 | **Una sola casilla para eventos** (`pendingEvent`, con 4 avances de espera). | Dos historias a la vez se pisan; no hay encadenamiento. | `manager.dart:461`, `1527-1577` |
| L4 | **El azar no se puede repetir.** 93 `Random()` en `lib/`, 76 en `manager.dart`. | Las pruebas de partidas largas no son reproducibles. | `manager.dart:434` |
| L5 | **Dos relojes.** Con los negocios y sin gimnasio, `pasarElMes` no mueve mercado, vida, patrimonio ni títulos. | El mundo se para a medias tras retirarte (contra §16.2). | `manager.dart:8731` frente a `1334` |
| L6 | **Gimnasio, esquina y personal se guardan por posición en la lista.** | Insertar o reordenar uno cambia el de partidas ya empezadas. | `save_game.dart:741-748`, `1275-1278` |

A eso se suma el tamaño de `manager.dart` (22.067 líneas). No propongo partirlo de golpe: lo nuevo nace fuera y
`Manager` solo lo engancha.

---

## 5. Tabla de seguimiento

Estado: ● hecho (se amplía) · ◐ a medias · ○ no existe. Riesgo de tocarlo: bajo, medio o alto.

| Sistema (spec) | Estado | Qué hay | Qué falta | Archivos principales | Depende de | Riesgo | Fase |
|---|---|---|---|---|---|---|---|
| Configuración de realismo (§2, 20.1, 52) | ○ | `OpcionesDePartida`: 6 opciones, solo al crear | Perfiles, automatización, cambio en partida, presets | `opciones_partida.dart`, `main.dart`, `save_game.dart` | — | Medio | 1 y 10 |
| Identidad persistente (§44) | ○ | Solo `idDeCarrera` | Id de peleador, técnico, gimnasio, organización y cinturón | `fighter.dart`, `save_game.dart`, `manager.dart` | — | **Alto** | 2 |
| Archivo histórico (§15) | ◐ | Hitos, reinados, leyendas, historial corto | Registro único de hechos con causa y participantes | `hitos.dart`, `premios.dart`, `records.dart`, `world_sim.dart` | Identidad | Medio | 2 y 7 |
| Personalidad (§4) | ◐ | `caracterDe` (4 tipos, solo lectura), carácter del equipo técnico | Rasgos graduales que evolucionan | `entrenador.dart`, `equipo_tecnico.dart`, `mente.dart` | Identidad | Bajo | 2 y 4 |
| Objetivos (§5) | ◐ | Metas de temporada del jugador | Objetivos de NPC, ocultos y en conflicto | `objetivos.dart` | Personalidad | Bajo | 2 y 4 |
| Relaciones y memoria (§6) | ◐ | Varias cifras sueltas: rivalidad, lealtad, confianza, promotoras, clientes | Modelo común con recuerdo de hechos | `nemesis.dart`, `equipo_tecnico.dart`, `manager.dart` | Identidad, archivo | Medio | 2 y 4 |
| Acontecimientos encadenados (§10) | ◐ | Unos 40 eventos sueltos con efecto real | Causas, etapas, varios desenlaces, enfriamiento | `random_events.dart`, `eventos_texto.dart` | Relaciones, archivo | Medio | 2 y 7 |
| Vida y familia (§3) | ◐ | Pareja, boda, hijos, tensión, hijo peleador | Padres, hermanos y amigos como personas; vida fuera del modo peleador | `vida.dart`, `mensajes.dart` | Relaciones | Bajo | 4 |
| Agenda y delegación (§11) | ◐ | Días, campamento, agenda del móvil | Tiempo limitado entre actividades, delegar | `manager.dart`, `home/movil.dart` | Configuración | Medio | 4 |
| Reputaciones (§7, 35) | ◐ | Reputación, prensa, tirón, promotoras, seguidores | Separar fama, legado, prestigio y nivel | `fighter.dart:909`, `manager.dart` | Archivo | Medio | 4 y 7 |
| Gimnasios (§28) | ◐ | 14 fijos sin historia; el tuyo sí evoluciona | Plantilla, dinero, prestigio, cierres y aperturas | `gym.dart`, `tu_gimnasio.dart`, `equipo.dart` | Identidad | **Alto** (L6) | 5A |
| Entrenadores (§29) | ◐ | 11 contratables; los rivales salen de un cálculo, sin estado | Biografía, docencia separada de fama, alumnos, mudanzas | `gym.dart`, `entrenadores_rivales.dart`, `equipo_tecnico.dart` | Identidad, relaciones | Medio | 3 y 5A |
| Dinámica interna (§30) | ◐ | Química, normas, sparring, cruce de dos del establo | Conflictos entre compañeros sin el jugador, con memoria | `entrenador_pro.dart`, `realismo.dart`, `equipo.dart` | Relaciones | Bajo | 5A |
| Potencial dinámico (§31, 50) | ◐ | Techo fijo que solo sube al jugador; estimación por rango | Que suba y baje con causa, también en NPC; ojeadores que fallan | `fighter.dart`, `techo.dart`, `desarrollo.dart`, `world_sim.dart:676` | Entrenadores | **Alto** (equilibrio) | 5A |
| Representantes (§32, 51) | ◐ | 7 agentes; llega siempre el mejor posible. La negociación es profunda | Elegir entre candidatos, comisión negociable, otros clientes, historial | `agent.dart`, `negociacion.dart` | Relaciones | Medio | 5B |
| Carrera de agente (§33) | ● | Contratos, patrocinios, ojeo, crisis, licencias, venta | Agencias rivales estables, contactos heredados al retirarte | `agencia_pro.dart`, `despues.dart` | Representantes | Bajo | 5B y 6 |
| Carrera de promotor (§34) | ● | Tele, PPV, personal, banco, torneos, venta | Poco: reaccionar a rivales con dinero y estrategia | `promotora_pro.dart`, `noche.dart` | Organizaciones | Bajo | 5C y 6 |
| Organizaciones autónomas (§14, 27) | ◐ | Quiebras, compras y fusiones al azar (3,5 % al mes) | Dinero y estrategia que expliquen lo que pasa; títulos en todos los pesos | `mercado.dart`, `world_sim.dart` | Arreglo del §3 | Medio | 5C |
| Aficionados (§13, 49) | ○ | Cifra de seguidores y tirón | Perfiles, fidelidad, comunidades, memoria | `manager.dart:17877`, `actuacion.dart` | Archivo, reputaciones | Bajo | 5D |
| Medios (§15) | ● | Prensa, Tubo, Redes, rueda de prensa | Alimentarse del archivo; rumores que pueden ser falsos | `prensa.dart`, `videos.dart`, `tool/bancos/` | Archivo | Bajo | 5D y 7 |
| Economía y patrimonio (§8) | ● | Cuentas, casa, fundación, impuestos, inversiones | Vehículos, deuda de verdad, malas decisiones que pesan | `patrimonio.dart`, `base.dart`, `manager.dart:1462` | Vida | Medio | 6 |
| Segunda carrera (§16) | ● | Entrenador, mesa, promotora, agencia | Un solo reloj; que experiencia y contactos cuenten | `despues.dart`, `retirement_screen.dart` | L5 | Medio | 2 y 6 |
| Vitrina (§37) | ○ | — | Ficha por cinturón, defensas, cómo se ganó y se perdió | nuevo sobre `premios.dart` | Archivo, identidad | Bajo | 7 |
| Hall of Fame (§38) | ○ | El salón actual guarda **tus** carreras en el móvil | Inducciones del mundo por organización, con criterios | nuevo; `salon_de_la_fama.dart` no se toca | Archivo, legado | Bajo | 7 |
| Multidisciplina (§39-43) | ◐ | Boxeo, kickboxing y grappling; ofertas espontáneas; récords de boxeo y kickboxing | Búsqueda activa, historial por combate, rankings, adaptación | `boxeo.dart`, `kickboxing.dart`, `grappling.dart`, `fight_engine.dart` | Identidad, archivo | Medio | 7M |

---

## 6. Choques entre la especificación y las reglas del juego

Cómo propongo resolver cada uno. Donde no digas nada, sigo la propuesta.

| Tema | Especificación | Regla o decisión actual | Propuesta |
|---|---|---|---|
| Hall of Fame «con historia real» (§38) | Incluir miembros reales | Ningún nombre real dentro del juego | Empieza vacío o con leyendas retocadas de la base, marcadas como tales. Los reales, solo en el paquete de la comunidad |
| Realismo configurable | §21 lo pone en la Fase 10; §52, desde el principio | — | El núcleo de datos en la Fase 1; perfiles, pantallas y validación completa en la 10 |
| Realismo no es dificultad (§2.10) | Separarlos | `lesiones`, `economia` y `carreraLarga` sí dan ventaja | Se quedan como dificultad. `mercadoVivo`, `eventos` y `tentaciones` pasan a realismo |
| Potencial visible (§50) | Siete conceptos separados | Nunca enseñar el techo real | Se enseña siempre la evaluación de alguien, con su margen y su posible error |
| Evaluaciones que se equivocan | Sí | El rango de `techo.dart` siempre contiene el valor real | El error entra solo en ojeadores y entrenadores con mal criterio, y se avisa de su fiabilidad |
| Legado tras una derrota (§35) | Perder no borra legado | `legacyScore` incluye racha, carisma y seguidores | Se añade un legado nuevo e independiente. El actual sigue donde se usa (bolsas, cuenta, logros) hasta migrar cada uso |
| Conflictos delicados (§3, 10) | Escándalos, malas decisiones | Ni apuestas ni sustancias | Se excluyen; `sin_apuestas_test.dart` lo vigila |
| Descendencia (§36) | No obligatoria | Hijo peleador, opcional | Se conserva; el legado también va por alumnos |
| Agencia para peleador activo (§32, 51) | Prohibida | Los negocios se abren al retirarse; el entrenador sí puede tenerlos | Se mantiene, con una prueba que lo asegure |

**Aviso aparte:** varios rivales de kickboxing se parecen mucho a peleadores reales (`Saenchai Por Kiatphet`,
`Superbon Kaewsamrit`, `Rico Verhagen`, `Badr Hamadi`; [kickboxing.dart:16](lib/kickboxing.dart:16)). Conviene
retocarlos más, como el resto de la base.

---

## 7. Arquitectura propuesta

### 7.1. Contratos de datos

| Pieza | Contenido | Dónde se guarda |
|---|---|---|
| **Id de persona** | Número único por peleador, técnico o agente. Nunca se reutiliza ni cambia al renombrar | Al final de cada fila del mundo |
| **Hecho** | Id, fecha, tipo, participantes, lugar, organización, causa (otro hecho) e importancia | Clave nueva `mma_manager_archivo_v1`, comprimida, por ranura y con copia |
| **Persona** | Rasgos base calculados a partir del id + solo lo que ha cambiado; objetivos | En la partida, solo si hay cambios |
| **Relación** | Dos ids, afecto, confianza, respeto, rivalidad y los hechos que la explican | En la partida, solo personajes relevantes |
| **Historia abierta** | Tipo, etapa, participantes, hechos de origen, próxima fecha, desenlaces posibles | En la partida |
| **Reinado ampliado** | Id de cinturón, campeón, a quién se lo ganó, evento, defensas, cómo terminó | En el archivo |
| **Ajuste de sistema** | Activo, profundidad, gestión (manual, asistida, automática), avisos y frecuencia | En la partida |

Tres reglas:
- **Un hecho se escribe una vez.** Prensa, hitos, vitrina, récords y Hall of Fame lo leen; no guardan su copia.
- **Los rasgos base se calculan, no se guardan.** Así 14.600 peleadores no engordan la partida y las partidas
  antiguas los reciben sin inventar pasado.
- **Una partida antigua empieza a recordar desde hoy.** Lo anterior se importa solo si ya estaba guardado.

### 7.2. Niveles de simulación

| Nivel | Quiénes | Qué se simula | Tamaño orientativo |
|---|---|---|---|
| Principal | Tú, tu equipo, pareja, agente, rival | Todo, cada avance | hasta 30 |
| Relevante | Compañeros, top 15 de tu liga y peso, campeones, clientes | Personalidad, relaciones y objetivos, cada mes | hasta 300 |
| Secundario | El resto de ranking de las ligas grandes | Carrera e hitos, cada trimestre | hasta 2.000 |
| Periférico | Los demás | Lo de hoy, al cierre de año | unos 12.000 |

Los tamaños se ajustan con medidas en un móvil en la Fase 2.

### 7.3. Mapa de dependencias

```
F1  Red de seguridad · cinturones · núcleo de configuración
 └─ F2  Identidad → Archivo de hechos → Relaciones / Personalidad / Objetivos → Historias encadenadas
     └─ F3  Escenario completo: tu entrenador recibe una oferta
         ├─ F4   Vida, agenda y decisiones ───────────┐
         └─ F5A  Gimnasios, entrenadores y potencial  │
             ├─ F5B  Representantes y agencias        ├─ F6  Economía y profesiones
             └─ F5C  Organizaciones autónomas ────────┘
                 └─ F5D  Aficionados y medios
                      └─ F7   Legado, vitrina, Hall of Fame, documentales
                           └─ F7M  Multidisciplina
                                └─ F8 Optimización → F9 Décadas → F10 Realismo completo
```

F4 y F5A pueden ir en cualquier orden. F7M solo necesita F2 y la vitrina: se puede adelantar si te interesa antes.

---

## 8. Plan por fases

### Fase 1. Red de seguridad, cinturones y núcleo de configuración — HECHA (22-12-2026)

**Objetivo.** Poder cambiar los cimientos sin romper partidas y dejar sano el dato del que sale la historia.

| | |
|---|---|
| **Trabajo** | 1) Coronar en todos los pesos: disputa entre los mejores al quedar vacante y títulos durante el año. 2) Partidas de muestra de la versión 8 (peleador, entrenador, promotor, agente y retirado) para probar cada migración. 3) Azar con semilla en `Manager` para las pruebas. 4) Medidas fijas de tiempo, tamaño y campeones por peso. 5) Modelo de configuración sin pantalla nueva, leyendo las opciones de hoy. 6) Dejar en verde las dos pruebas que fallan (§2) |
| **Archivos** | `manager.dart`, `world_sim.dart`, `premios.dart`, `opciones_partida.dart`, `save_game.dart`; nuevos `lib/realismo_config.dart`, `test/partidas_antiguas_test.dart`, `tool/sim/mundo_largo_test.dart` |
| **Dependencias** | Ninguna |
| **Riesgos** | Coronar de más o repetir campeón: `perdioPorElTituloHacePoco` y el título vacante de salida se respetan. Más noticias de la cuenta: los otros pesos solo salen si son de una liga grande |
| **Pruebas** | Tras 20 años, todas las divisiones con peleadores suficientes tienen campeón. Cada cambio deja su reinado. Las cinco partidas de muestra cargan, guardan y vuelven a cargar igual. `champion_integrity`, `campeones_del_ano`, `titulo_vacante_de_salida`, `world_sim` y `save_*` siguen verdes |
| **Terminado** | Lo anterior y un avance que no cueste más de un 20 % extra |

### Fase 2. Fundamentos de simulación — HECHA (22-12-2026)

**Objetivo.** Que cada persona sea alguien, que el mundo recuerde y que lo que pasa tenga causa. Sin pantallas nuevas.

| | |
|---|---|
| **Trabajo** | 2.1 Id de persona y búsqueda directa en vez de recorrer la lista. 2.2 Gimnasio, esquina y personal guardados por clave. 2.3 Archivo de hechos. 2.4 Rasgos, objetivos y relaciones. 2.5 Cola de historias que alimenta `pendingEvent`. 2.6 Un solo reloj: `pasarElMes` y `advanceWeek` comparten el mes del mundo |
| **Archivos** | `fighter.dart`, `save_game.dart` (versión 10), `manager.dart`, `world_sim.dart`, `gym.dart`; nuevos `lib/persona.dart`, `lib/archivo.dart`, `lib/relaciones.dart`, `lib/historias.dart` |
| **Dependencias** | Fase 1 completa |
| **Riesgos** | **El mayor del plan:** migrar de nombre a id. Se hace por partes: primero se escriben los dos, luego se lee el id con el nombre de respaldo y al final se retira cada uso del nombre. También el rival copiado (debe llevar el mismo id) y los paquetes de nombres |
| **Pruebas** | Dos homónimos no se mezclan. Renombrar a alguien conserva su historia. Quitar o poner un paquete de nombres no cambia ids. Una partida v8 pasa a v9 sin perder nada. Un hecho no se registra dos veces. Un mes en los negocios mueve lo mismo que un mes en el gimnasio. Escenario F |
| **Terminado** | Todo probado sin interfaz; el guardado crece menos de un 25 % en 30 años |

Si hay que repartirla en entregas: 2.1-2.2, 2.3, 2.4-2.5 y 2.6.

**Cómo ha quedado.** El número es lo que no cambia; lo que ya se guardaba por nombre sigue así (el nombre es único en
la partida y, al renombrar, se cambia en toda ella), porque pasarlo todo a números era mucho riesgo y no arreglaba nada
más. Lo nuevo, siempre por número. El guardado es la versión 10. Lo que se ve: los reencuentros y «Vuestra historia» en
el centro de prepelea. Las historias aún no salen llevando solo negocios.

**Añadido a petición:** diez historias más (`lib/historias_escenas.dart`): te llaman para un campamento, un compañero en
mala racha, un préstamo, la despedida de un rival, pedir la revancha, un chaval que quiere aprender, a quien noqueaste no
vuelve, la charla ante las cámaras, el que conoce a tu rival y el pacto de no pelear. Aceptar ir de sparring son ocho
días sin entrenar lo tuyo, con cansancio y riesgo de lesión (`lib/de_sparring.dart`).

### Fase 3. Primer escenario completo: a tu entrenador le hacen una oferta — HECHA (22-12-2026)

**Hecha (22-12-2026).** `lib/tecnico*.dart` y `lib/oferta*.dart`; lo medido, al final de `DATABASE_AUDIT.md`.

**Objetivo.** Un caso pequeño que atraviese todo (§21): personalidad → oferta → decisión → consecuencias → historia.

| | |
|---|---|
| **Trabajo** | Tu técnico tiene carácter, objetivos y dotes para enseñar. Otro gimnasio le tienta por una causa que se puede consultar. Puedes igualar, dejarle ir bien, enfrentarte o no enterarte a tiempo. Si se va, te cuesta en deporte, dinero y ambiente; los compañeros reaccionan; queda archivado, y años después puede estar en la esquina de un rival |
| **Archivos** | `equipo_tecnico.dart`, `entrenadores_rivales.dart`, `equipo.dart`, `mensajes.dart`, `home/tab_gym.dart`, `random_events.dart`, `tool/bancos/`, `tool/traduccion/` |
| **Dependencias** | 2.1 a 2.5 |
| **Riesgos** | Duplicar los eventos de robo y subida que ya existen: se convierten en etapas de esta historia, no se añaden al lado |
| **Pruebas** | Mil partidas con semilla: aparecen todos los desenlaces y ninguno domina. Sin causa no hay oferta. Con el sistema en automático se resuelve solo; desactivado, el equipo funciona como hoy. Escenarios H y P. Partida real en el emulador |
| **Terminado** | Se juega de principio a fin en los tres idiomas. **Aquí conviene que lo pruebes antes de seguir** |

### Fase 4. Vida, personalidad y decisiones — HECHA (23-12-2026)

**Hecha (22-12-2026).** `lib/cercanos.dart`, `lib/tu_gente.dart`, `lib/tu_tiempo.dart`, `lib/reputaciones.dart`,
`lib/historias_de_casa.dart` y `lib/mi_vida_screen.dart`; lo medido, al final de `DATABASE_AUDIT.md`.

| | |
|---|---|
| **Trabajo** | Padres, hermanos y amigos como personas; objetivos que cambian y chocan; personalidad que evoluciona con lo vivido; agenda con tiempo limitado y delegación; reputaciones por contexto; vida también como entrenador, promotor o agente |
| **Archivos** | `vida.dart`, `objetivos.dart`, `mente.dart`, `mensajes.dart`, `hitos.dart`, `home/movil.dart`, `phone/apps_utiles.dart`, `manager.dart` |
| **Dependencias** | Fases 2 y 3 |
| **Riesgos** | Saturar de avisos: tope mensual por perfil y todo lo menor, al buzón. La elección de pareja de hoy no se cambia |
| **Pruebas** | En 10 años, ningún evento se repite antes de su enfriamiento. Con la vida desactivada no hay efectos personales. Escenarios B, I y K |
| **Terminado** | Dos carreras con decisiones opuestas dan vidas visiblemente distintas |

**Decisiones de película (petición del dueño del juego, 22-12-2026).** Elecciones difíciles y polémicas, con familia,
amigos y traiciones, que hacen a tu peleador mejor o peor. Se hacen en su fase y por orden:

| Fase | Qué decisiones |
|---|---|
| 3 | La primera traición: tu entrenador y quien se lo lleva. Igualar, dejarle ir, enfrentarte; y años después, en la otra esquina |
| 4 | El grueso. Familia: un padre enfermo la semana de la pelea, un hermano que te pide dinero o vive de tu nombre, tu pareja o el campamento, un hijo que quiere pelear. Amigos: el de siempre que te vende a la prensa, el que te pide que mientas por él, pelear contra tu amigo por el título. Polémicas: tapar una lesión, contar algo que hunde a otro, aceptar una pelea que nadie ve limpia |
| 5A y 5B | Traiciones del oficio: el compañero que se va con tu rival y le cuenta tu plan, el agente que cobra por los dos lados, el gimnasio que te echa |
| 6 | Dinero: el socio que te engaña, la familia que depende de ti, arruinarte por ayudar |
| 7 | Lo que hiciste, contado: vuelve en reencuentros, documentales y despedidas |

Reglas: ninguna opción es la buena evidente; lo que se gana y lo que se pierde se ve en sitios distintos (nivel, cuerpo,
cabeza, dinero, gente); una parte llega meses o años después y se puede consultar por qué; nadie traiciona sin un motivo
que estuviera a la vista; el nivel que se gana o se pierde así tiene tope al año. Ni apuestas ni sustancias, y ninguna
persona real en una traición o un escándalo inventado sobre su vida.

**Adelantadas (22-12-2026, petición del dueño).** Las 54 que te hacen mejor o peor ya están, incluidas las traiciones de
la 5A y la 5B, con `lib/consecuencias.dart` (techo, ritmo, gimnasios, bajas, pagos, días sin entrenar) y el medio año en
las montañas. En esas fases queda lo demás: la plantilla y el dinero de los gimnasios, el potencial de los NPC con causa y
los representantes.

**Las 50 del dueño (23-12-2026).** También hechas: `lib/historias_de_la_carrera.dart` y `_dos.dart`. **La Fase 4 está
cerrada.** El dueño dio el visto bueno para seguir con la 5 y las siguientes, sin parar entre fases.

### Fase 5. Ecosistema MMA — HECHA (23-12-2026)

**5A. Gimnasios, entrenadores, equipo y potencial**

| | |
|---|---|
| **Trabajo** | Gimnasios con plantilla, dinero, prestigio e historia; cada NPC relevante sabe dónde entrena; fama y docencia separadas; conflictos entre compañeros; potencial que sube o baja con causa registrada |
| **Archivos** | `gym.dart`, `equipo.dart`, `tu_gimnasio.dart`, `sparring_del_gimnasio.dart`, `entrenadores_rivales.dart`, `entrenador_pro.dart`, `techo.dart`, `desarrollo.dart`, `world_sim.dart` |
| **Riesgos** | Romper el equilibrio medido en `DATABASE_AUDIT.md`: el cambio de potencial va limitado por edad y por año, y la media del mundo no debe moverse. Los prospectos fijos conservan su techo |
| **Pruebas** | Escenarios A, B, C, M, N, O y P. Comparar nivel por liga antes y después con `tool/sim/records_test.dart` y `prospectos_espanoles_test.dart` |

*Por dónde se empezó.* Leído el código y los apartados 28-31 y 50:
- Los 14 gimnasios son una lista fija sin estado (`gym.dart`), y las esquinas rivales salen de un cálculo
  (`entrenadorDe`, `entrenadores_rivales.dart`). Falta su estado en la partida, por `Gym.clave`: dinero, prestigio de hoy
  y de siempre, plantilla por número de persona y hechos en el archivo. Los cierres ya existen (`cerrarGimnasio`).
- Quien te entrena ya separa fama y docencia (`tecnico.dart`): usar el mismo modelo para los demás, no otro.
- `estimarTecho` contiene siempre el techo real. El error entra solo por quien evalúa, y se avisa de lo fiable que es.
- El techo de los NPC, con causa archivada y tope por edad y año; medir antes con `tool/sim/records_test.dart`.

**5B. Representantes y agencias**

| | |
|---|---|
| **Trabajo** | Elegir entre varios candidatos, negociar comisión y duración, sus otros clientes, conflictos de interés e historial. Agencias rivales estables |
| **Archivos** | `agent.dart`, `agencia_pro.dart`, `negociacion.dart`, `mesa_negociacion.dart`, `phone/apps_de_oficio.dart` |
| **Riesgos** | Los siete agentes de hoy deben seguir existiendo con sus condiciones en partidas empezadas |
| **Pruebas** | Escenario Q. Un peleador activo no puede abrir agencia. `agente_pro`, `agencia_pro` y `negociacion` siguen verdes |

**5C. Organizaciones autónomas**

| | |
|---|---|
| **Trabajo** | Cada promotora con caja, estrategia y memoria; quiebras y fusiones con motivo; fichajes por necesidad |
| **Archivos** | `mercado.dart`, `league.dart`, `world_sim.dart`, `promotora_pro.dart`, `reglas.dart` |
| **Riesgos** | Que desaparezcan demasiadas ligas: se mantienen las protegidas y un mínimo por región. `acronym` no cambia nunca |
| **Pruebas** | Escenario E. En 20 años el número de ligas activas se mantiene dentro de un rango y toda quiebra tiene su causa archivada |

**5D. Aficionados, medios y patrocinadores**

| | |
|---|---|
| **Trabajo** | Perfiles de aficionado, fidelidad separada de popularidad, comunidades por país y estilo, reacción a lo que haces, efecto en taquilla y patrocinios. Rumores que pueden ser falsos |
| **Archivos** | nuevo `lib/aficion.dart`; `actuacion.dart`, `prensa.dart`, `medios.dart`, `clausulas.dart`, `imagen.dart`, `noche.dart` |
| **Riesgos** | Alterar el dinero: los seguidores de hoy siguen siendo la cifra base. Los creadores reales no difunden rumores falsos |
| **Pruebas** | Perder con honor puede subir la fidelidad. Un peleador popular y mediocre no gana nivel |

### Fase 6. Economía y profesiones — HECHA (23-12-2026)

| | |
|---|---|
| **Trabajo** | Deuda real con salida (hoy se perdona por debajo de −5.000), vehículos, gastos que siguen al nivel de vida, inversiones con causa; retirada que traslada contactos y prestigio; progresión propia de cada oficio |
| **Archivos** | `patrimonio.dart`, `base.dart`, `cuerpo.dart`, `despues.dart`, `metas_de_negocio.dart`, `retirement_screen.dart`, `home/app_patrimonio.dart` |
| **Dependencias** | 2.6, 4, 5B y 5C |
| **Riesgos** | Bloquear a quien se arruina: el rescate por anuncio y por `_showDebtRescueDialog` se mantiene |
| **Pruebas** | Escenarios D, G, R y S. Medir con `tool/sim/carrera_dinero_test.dart` y `estrella_dinero_test.dart` |

### Fase 7. Historia, legado y narrativa — HECHA (23-12-2026)

| | |
|---|---|
| **Trabajo** | Vitrina con una ficha por cinturón; legado separado de fama y prestigio; Hall of Fame por organización con criterios y ceremonia; linajes maestro-alumno; eras; documentales y cronologías hechos con hechos del archivo; historias encadenadas con más variedad |
| **Archivos** | nuevos `lib/vitrina.dart`, `lib/hall_of_fame.dart`, `lib/legado.dart`; `premios.dart`, `records.dart`, `hitos.dart`, `prensa.dart`, `videos.dart`, `phone/`, `tool/bancos/` |
| **Dependencias** | Archivo (2.3), 5A, 5C y 5D |
| **Riesgos** | Confundirlo con el salón de la fama actual: ese es de tus carreras y se queda igual; el nuevo necesita otro nombre |
| **Pruebas** | Escenarios T, U, V y F. Ganar, defender y perder un título deja un cinturón, no dos ni ninguno |

### Fase 7M. Carrera multidisciplinar — HECHA (23-12-2026)

| | |
|---|---|
| **Trabajo** | Registro de disciplinas con sus reglas; historial combate a combate y récord por disciplina; buscar pelea sin oferta previa; organizaciones y ranking; adaptación que se entrena. Primero boxeo y kickboxing, después grappling |
| **Archivos** | `boxeo.dart`, `kickboxing.dart`, `grappling.dart`, `fight_engine.dart`, `manager.dart`; nuevo `lib/disciplinas.dart` |
| **Dependencias** | 2.1, 2.3 y la vitrina |
| **Riesgos** | Tocar el motor de MMA: los modos boxeo y kickboxing siguen por su rama. Solo se enseñan disciplinas que funcionen de verdad |
| **Pruebas** | Escenarios W, X, Y y Z. `_quizaBoxeo` y `_quizaKickboxing` siguen saltando con la misma frecuencia |

**Petición del dueño (23-12-2026):** bastantes peleadores y ligas en cada deporte, para que quede bien cubierto. No tantos
como en el MMA. Los nombres, retocados como toda la base.

### Fase 8. Optimización y equilibrio — HECHA (23-12-2026)

Medir en un móvil real tiempo por avance, cierre de año, memoria y arranque; compactar el archivo por importancia
(nunca títulos, inducciones ni lo que te afecte a ti); decidir con datos si el mundo y el archivo pasan de
`shared_preferences` a un fichero propio. **Archivos:** `save_game.dart`, `archivo.dart`, `world_sim.dart`.
**Riesgo:** perder partidas al cambiar de almacén; se escribe en los dos durante una versión.

*Decidido con datos:* se queda en `shared_preferences`. A los 40 años son 1,1-1,4 MB y guardar cuesta 54-60 ms (medidas en
`DATABASE_AUDIT.md`). No se ha podido medir en un móvil: no había ninguno conectado.

### Fase 9. Partidas largas — HECHA (23-12-2026)

Cuarenta años con varias semillas y los cinco modos de juego. Comprobar generaciones, campeones en todos los pesos,
gimnasios y organizaciones que cambian, dinero coherente y ningún personaje bloqueado. **Escenarios** E y AA.
**Archivos:** `tool/sim/`, y los que haya que corregir.

### Fase 10. Realismo configurable completo — HECHA (23-12-2026)

| | |
|---|---|
| **Trabajo** | Los cuatro perfiles y el personalizado; presets con nombre; cambio en partida con aviso de dependencias; frecuencia y automatización por sistema; todo desde la creación y desde Ajustes |
| **Archivos** | `realismo_config.dart`, `opciones_partida.dart`, `main.dart`, pantalla nueva con el kit, `save_game.dart` |
| **Riesgos** | Demasiadas combinaciones: se prueban los perfiles, cada sistema apagado por separado y combinaciones al azar con semilla |
| **Pruebas** | Escenarios I, J, K y L. Ningún perfil da ventaja deportiva medible. Desactivar y reactivar no borra historia |

Hasta la Fase 10 no se enseñan perfiles vacíos: cada interruptor aparece cuando su sistema existe.

---

## 9. Escenarios de la especificación y fase que los cubre

| Fase | Escenarios |
|---|---|
| 2 | F (primera versión) |
| 3 | H, P (primera versión) |
| 4 | B, primeras versiones de I y K |
| 5 | A, C, E, M, N, O, P, Q |
| 6 | D, G, R, S |
| 7 y 7M | F, T, U, V, W, X, Y, Z |
| 9 | E, AA |
| 10 | I, J, K, L |

---

## 10. Riesgos generales

| Riesgo | Gravedad | Cómo se controla |
|---|---|---|
| Romper partidas de jugadores | Alta | Partidas de muestra desde la Fase 1, copia antes de migrar, campos nuevos al final de la fila |
| Migrar de nombre a id | Alta | Doble escritura y respaldo por nombre; se retira uso a uso |
| Desequilibrar niveles, bolsas o récords ya medidos | Alta | Medir antes y después con `tool/sim/`; apuntarlo en `DATABASE_AUDIT.md` |
| Guardado que crece sin fin | Media | Presupuesto por fase, compactación por importancia |
| Lentitud en móviles modestos | Media | Niveles de simulación; medir en móvil al acabar 2, 5 y 8 |
| Saturación de eventos | Media | Enfriamientos, topes por perfil, buzón para lo menor |
| Volumen de texto en tres idiomas | Media | Bancos generados y `traduccion_test.dart`; es buena parte del trabajo de 3, 4 y 7 |
| Pruebas que fallan por azar | Media | Semilla inyectable en la Fase 1 |
| `manager.dart` aún mayor | Media | Lo nuevo, en módulos; en `Manager` solo el enganche |

---

## 11. Cómo se trabaja cada fase

1. Antes: objetivo, archivos, criterio de terminado y pruebas, como en este documento.
2. Durante: cambios pequeños, un commit por pieza, texto nuevo con `Tx` y sus tres idiomas, acciones con
   `_postActionChecks()`, avisos con `avisar()`.
3. Cada función declara su perfil, si admite modo automático o simple, qué pasa al desactivarla, de qué depende y
   cómo llega a las partidas empezadas.
4. Al cerrar: analizador, batería completa, partidas de muestra, medida comparada, prueba en el emulador, registro
   en `DATABASE_AUDIT.md` y lista de requisitos hechos y pendientes.
5. Una fase no empieza si la anterior no cumple su criterio de terminado.
