# Plan: el universo de los deportes de combate

Especificación: `ESPECIFICACION_UNIVERSO.md`. Control: la tabla de abajo, que se marca al cerrar cada fase con su prueba.
Reglas: no se quita ni se sustituye nada; partidas de antes, compatibles; ningún nombre real dentro del juego (retocados, como la
base); texto en tres idiomas; ni apuestas ni sustancias.

## Lo que había (auditoría, 23-12-2026)

| Ya existe | Dónde | Lo que le falta |
|---|---|---|
| 14 deportes con reglas, 55 organizaciones, 2.000 atletas, récord por deporte, torneos, contratos | `disciplinas`, `deportistas`, `carrera_deportes`, `deportes_de_la_partida`, `tatami` | Solo son una actividad al lado de la jaula: no se puede empezar ni vivir en ellos. Las organizaciones no se reconocen |
| Traslado de lo que sabes de la jaula a cada deporte | `Disciplina.cuenta`, `traslado` | Entre deportes, no; de ellos a la jaula, casi nada; no se olvida ni se recuerda |
| Permiso de la promotora: un azar | `pidePermiso`, `_contestan` | Tipos de contrato, qué cubre, quién decide y por qué, cláusulas, federaciones |
| Los Juegos y una lista de selección | `hayJuegos`, `_seleccion` | Plaza, compatriotas, convocatoria, abanderado |
| Gala anual de MMA | `premios`, `_prepararGala` | Otros deportes, prensa, honores del país, polémica |
| Legado, vitrina, Eternos, película | `legado`, `vitrina`, `eternos`, `pelicula` | Salones por deporte y por país; carreras de varios deportes |
| Unas 150 decisiones con consecuencias | `historias_*` | Las de quien vive de otro deporte y las que solo dan los grandes |
| Tutorial guiado y una guía del entrenador | `tutorial`, `home_screen` | Capítulos de cada sistema y de cada deporte, enciclopedia y buscador |

## Fases

| Fase | Qué | Apartados |
|---|---|---|
| U1 | Siete deportes más, organizaciones reconocibles con su naturaleza (organismo, promotora, estadio, federación, circuito), leyendas y más deportistas | 1.1, 5, 5 bis |
| U2 | Empezar y vivir la carrera en cualquier deporte; la jaula espera | 1, 1.2 |
| U3 | Lo que pasa de un deporte a otro, adaptarse, olvidar, recordar y envejecer | 3, 11 |
| U4 | Exclusividad, permisos, cláusulas de libertad y normas de las federaciones | 2 |
| U5 | Que te llamen de otro deporte: valor deportivo y comercial, negociar el salto y volver | 2.1, 4, 5.1 |
| U6 | La selección, la plaza y Los Juegos | 8 |
| U7 | Premios de cada deporte, de la prensa y del país; salones de la fama | 6, 7, 16 |
| U8 | Situaciones que solo salen si tu historia las explica, y decisiones de vida | 4, 9, 10, 14 |
| U9 | Guía y enciclopedia, capítulos por deporte que se abren al usarlos | 12 |
| U10 | Carreras A-G enteras, décadas, tiempos y partidas de antes | 17, 18 |

## Lo que se ha investigado y cómo se usa

- **Exclusividad.** Los contratos publicados de la UFC cubren MMA, boxeo, artes marciales y lucha, grappling incluido, salvo permiso por
  escrito (Sherdog, Forbes). Otras promotoras son más abiertas. En el juego: cada promotora tiene su política y siempre se dice de
  quién depende.
- **Judo.** Quien está en el ranking mundial necesita permiso de la federación para competir fuera en otro deporte de combate
  (norma 4.1 de su reglamento, 2019).
- **Los Juegos de 2028.** Boxeo, judo, lucha (libre y grecorromana) y taekwondo; el karate no. Las plazas salen del mundial del año
  anterior, el ranking, el continental y un preolímpico; hay un cupo por país.
- **España.** La Real Orden del Mérito Deportivo tiene Gran Cruz (la concede el Consejo de Ministros) y medallas de oro, plata y bronce
  (el CSD). En el juego, equivalentes con otro nombre.
- **Grappling.** En el gran campeonato no se puntúa la primera mitad; se llega por invitación o ganando un clasificatorio. El mundial con
  kimono exige puntos.
- **Lethwei.** Sin guantes, con cabezazos, cinco asaltos de tres minutos y dos de descanso; en las reglas modernas hay jueces.
- **Edades.** No hay un estudio que compare todos los deportes. `Disciplina.declive` es una estimación de diseño: antes en taekwondo y judo,
  más tarde en boxeo profesional y jiu-jitsu.

### Repaso de cada deporte con su reglamento (23-12-2026)

| Qué | Cómo va | Fuente |
|---|---|---|
| Judo | Yuko, waza-ari a los diez segundos, ippon a los veinte; técnica de oro sin límite; tres shidos, fuera, sin puntos para el otro | ijf.org, «New rules, what to remember» |
| Taekwondo | Quince de ventaja cierran el asalto; giro a la cabeza, seis; cada falta da un punto y con cinco se pierde el asalto | Reglamento WT, 1-6-2026 |
| Karate | Ocho de ventaja; empatados, quien marcó primero | Reglamento WKF 2024 |
| Sanda | Doce de ventaja acaban el combate entero; pesos IWUF | Reglamento IWUF |
| Lucha | Diez (libre) y ocho (grecorromana); 125 y 130 kg de tope | uww.org |
| Sambo, jiu-jitsu, universitaria | La segunda y la tercera falta dan puntos al otro; a la que toca, fuera | FIAS, IBJJF, NCAA |
| Combat jiu-jitsu | Sin puntos; diez minutos y prórroga por turnos con la espalda cogida | jiujitsu-news.com |
| Lethwei | Sin jueces: de pie los dos, empate; dos minutos para volver, una vez y no en el último asalto. La promotora mundial, con jueces | en.wikipedia.org/wiki/Lethwei |
| Boxeo | De 4 asaltos (barrio) a 12 (títulos grandes); nueve meses para defender, doce en el consejo y seis en el europeo | Reglamentos IBF, WBO, WBA y EBU |
| Sin guantes | Cinco asaltos de dos minutos; pesos de las reglas unificadas | abcboxing.com, julio de 2024 |
| Kickboxing y muay thai | Tres asaltos y cinco con cinturón; cinco en los estadios | glorykickboxing.com, wbcmuaythai.com |
| Veladas de grappling | UFA BJJ: tres asaltos de cinco minutos, sin puntos, los jueces asalto por asalto; ONI: un asalto de diez, sin puntos | en.wikipedia.org/wiki/UFC_BJJ, onefc.com |
| Calendario | Mundiales de karate, taekwondo, boxeo amateur, sanda y full contact, en años impares; el gran torneo de grappling, en pares; lucha, judo, sambo, muay thai amateur y jiu-jitsu, todos los años | Calendarios de cada federación |

Aproximado, y así se queda dicho: los pesos del lethwei (cada promotora usa los suyos) y la fecha de la conferencia universitaria
(en la realidad, dos semanas antes del campeonato, las dos en marzo). Las sedes de después de 2028 van por turno, salvo Brisbane 2032.

Lo que no se ha podido confirmar no se presenta en el juego como norma: se dice «suele» o «depende de quién organice».

## Seguimiento

| Fase | Estado | Prueba |
|---|---|---|
| U1 | Hecha: 21 deportes, 166 organizaciones y unos 4.450 atletas, unos 2.300 de ellos conocidos (con el nombre retocado) | `deportistas_test`, `cinturones_de_cada_deporte_test`, `atletas_en_activo_test` |
| U2 | Hecha, desde la pantalla principal como la jaula | `universo_test`, `tu_deporte_pestanas_test` |
| U3 | Hecha | `universo_test` |
| U4 | Hecha | `universo_test`, `universo_pantalla_test` |
| U5 | Hecha | `universo_test` |
| U6 | Hecha | `universo_test`, `calendario_de_deportes_test` |
| U7 | Hecha | `universo_test`, `universo_pantalla_test` |
| U8 | Hecha | `historias_del_universo_test` |
| U9 | Hecha | `guia_test` |
| U10 | Carreras A-G y décadas, hechas; falta medir la fluidez en un móvil real | `partidas_de_realismo_test`, `tool/sim/vivir_sim_test.dart` |
| U11 | Cada deporte con su relato, sin nada ajeno; vídeo en 2D con ring donde lo hay y texto en los demás; fotos por deporte | `voz_de_deporte_test`, `deportes_pantalla_test`, `resumen_animado_test` |
| U12 | Hecha: promotoras con varias disciplinas (`ESPECIFICACION_CASAS.md`) | `casas_test`, `casas_pantalla_test`, `tool/sim/casas_sim_test.dart` |

### U12, punto por punto

| Del documento | Dónde |
|---|---|
| 1. Una promotora, varias disciplinas | `kCasasDeDeportes`; «También organiza» en su ficha |
| 2. Hablar con sus representantes | `CasaScreen` y `hablarConTuCasa`: cinco cosas que pedir |
| 3. Una noche sin dejar lo tuyo | `PideALaCasa.especial`; a una aliada también se puede |
| 4 y 5. Cambiar dentro, y lo que contestan | `Situacion` (nivel, historial, racha, tirón, sitio, puesto, contrato, edad, trato) y trece respuestas |
| 6. Clases de contrato | `TipoDeContrato`; el exclusivo de la jaula, en `permisos.dart` |
| 7. Calendario y preparación | `segundaFecha`, `encajan`, `analizarLasFechas`, y el desgaste de `_dosFrentes` |
| 8. Reputación cruzada | `loQueDejaEnTuCasa`; con dos cinturones de la casa, un 25 % más de bolsa en las dos, una vez |
| 9. Otras promotoras | `_teTientanDeFuera`: pedir permiso, decir que no y que se sepa, o irte con ellos |
| 10. Sin sistema paralelo | Las solicitudes, propuestas y contratos de antes; las partidas de antes se abren igual |

La GLORYA solo organiza kickboxing, como en la realidad: lo que tiene es una aliada, RISER, con la que se prestan gente.
